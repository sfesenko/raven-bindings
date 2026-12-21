(* Core helpers shared by the dynamic and static implementations. *)

open Ctypes
open Types

module Make (C : sig
  val ris_ui_thread : unit -> bool
  val raction_bind : string -> r_action_callback option -> unit ptr -> unit
  val raction_unbind : string -> unit
  val raction_set_default_handler : r_action_callback option -> unit ptr -> unit
  val raction_bind_with_parameters :
    string -> string -> r_action_parameters_callback option -> unit ptr -> bool
  val raction_fail : r_action_context structure ptr -> string -> unit
  val rtimer_create : float -> bool -> r_timer_callback option -> unit ptr -> rid
  val rtimer_is_valid : rid -> bool
  val rtimer_destroy : rid -> unit
  val rerror_set_callback : r_error_callback option -> unit
end) = struct
  let mutex = Mutex.create ()

  let with_lock function_ =
    Mutex.lock mutex;
    Fun.protect ~finally:(fun () -> Mutex.unlock mutex) function_

  (* Raven rejects every mutating call from a thread other than its UI thread,
     and reports the error through the callback before returning. Call that
     path outside [mutex]: a user error handler that binds an action or starts
     a timer must not deadlock on a lock this thread already holds. *)
  let on_ui_thread () = C.ris_ui_thread ()

  (* Ctypes closures are ordinary OCaml values: keep each one passed to C alive
     until it is retired and no longer running, or the GC may collect it while
     C still calls it. They are keyed by unique callback id, not by action
     name: the same name can be rebound while the old callback is running. *)
  let retained_callbacks : (int, Obj.t) Hashtbl.t = Hashtbl.create 16
  let active_callbacks : (int, int) Hashtbl.t = Hashtbl.create 8
  let retired_callbacks : (int, unit) Hashtbl.t = Hashtbl.create 8
  let callback_owners : (string, int) Hashtbl.t = Hashtbl.create 16
  let next_callback_id = ref 0

  let allocate_callback_id_locked () =
    incr next_callback_id;
    !next_callback_id

  let begin_callback id =
    with_lock (fun () ->
        let count =
          Option.value ~default:0 (Hashtbl.find_opt active_callbacks id)
        in
        Hashtbl.replace active_callbacks id (count + 1))

  let end_callback id =
    with_lock (fun () ->
        match Hashtbl.find_opt active_callbacks id with
        | Some count when count > 1 ->
            Hashtbl.replace active_callbacks id (count - 1)
        | Some _ -> Hashtbl.remove active_callbacks id
        | None -> ())

  let sweep_retired_locked () =
    Hashtbl.filter_map_inplace
      (fun id () ->
         if Hashtbl.mem active_callbacks id then Some ()
         else begin
           Hashtbl.remove retained_callbacks id;
           None
         end)
      retired_callbacks

  let retire_locked id =
    Hashtbl.replace retired_callbacks id ();
    if not (Hashtbl.mem active_callbacks id) then
      Hashtbl.remove retained_callbacks id

  (* The owner map is changed only after the native call returns. If a
     reentrant error callback bound the same name while the foreign call was
     running, the owner changed and this call is the stale one: retire its
     callback instead of overwriting the newer owner. *)
  let commit_owner_locked name ~old_owner ~new_id =
    if Hashtbl.find_opt callback_owners name = old_owner then begin
      Hashtbl.replace callback_owners name new_id;
      match old_owner with
      | Some old when old <> new_id -> retire_locked old
      | _ -> ()
    end else
      retire_locked new_id

  let action_bind name handler =
    if String.trim name = "" then
      invalid_arg "action_bind: empty action name";
    if not (on_ui_thread ()) then
      invalid_arg "action_bind: Raven is not initialized or not on the UI thread";
    (* Keep both the old owner and the new callback rooted across the foreign
       call. The old one is retired only after the native replacement has
       returned; the native call itself runs without [mutex] so an error
       callback may bind another action. *)
    let old_owner, callback =
      with_lock (fun () ->
          sweep_retired_locked ();
          let old_owner = Hashtbl.find_opt callback_owners name in
          let id = allocate_callback_id_locked () in
          let callback sender action _ =
            begin_callback id;
            Fun.protect
              ~finally:(fun () -> end_callback id)
              (fun () ->
                 Helpers.protect ("action " ^ name)
                   (fun () -> handler sender action))
          in
          Hashtbl.replace retained_callbacks id (Obj.repr callback);
          (old_owner, (id, callback)))
    in
    let id, callback = callback in
    begin
      try C.raction_bind name (Some callback) null
      with exception_ ->
        with_lock (fun () -> retire_locked id);
        raise exception_
    end;
    with_lock (fun () ->
        sweep_retired_locked ();
        commit_owner_locked name ~old_owner ~new_id:id)

  let action_bind_with_parameters name signature handler =
    if String.trim name = "" then
      invalid_arg "action_bind_with_parameters: empty action name";
    if not (on_ui_thread ()) then
      invalid_arg
        "action_bind_with_parameters: Raven is not initialized or not on the UI thread";
    let old_owner, id, callback =
      with_lock (fun () ->
          sweep_retired_locked ();
          let old_owner = Hashtbl.find_opt callback_owners name in
          let id = allocate_callback_id_locked () in
          let callback context _user =
            begin_callback id;
            Fun.protect
              ~finally:(fun () -> end_callback id)
              (fun () ->
                 try handler context with
                 | exception_ ->
                     Helpers.log_exception "action_bind_with_parameters"
                       exception_;
                     (try
                        let message = Printexc.to_string exception_ in
                        C.raction_fail context
                          (if message = "" then "action handler failed"
                           else message)
                      with _ -> ()))
          in
          Hashtbl.replace retained_callbacks id (Obj.repr callback);
          (old_owner, id, callback))
    in
    let accepted =
      try
        C.raction_bind_with_parameters name signature (Some callback) null
      with exception_ ->
        with_lock (fun () -> retire_locked id);
        raise exception_
    in
    if accepted then
      with_lock (fun () ->
          sweep_retired_locked ();
          commit_owner_locked name ~old_owner ~new_id:id)
    else begin
      with_lock (fun () -> retire_locked id);
      invalid_arg ("action_bind_with_parameters: " ^ name)
    end

  let action_unbind name =
    if not (on_ui_thread ()) then
      invalid_arg "action_unbind: Raven is not initialized or not on the UI thread";
    let old_owner = with_lock (fun () -> Hashtbl.find_opt callback_owners name) in
    begin
      try C.raction_unbind name
      with exception_ -> raise exception_
    end;
    with_lock (fun () ->
        sweep_retired_locked ();
        if Hashtbl.find_opt callback_owners name = old_owner then begin
          Hashtbl.remove callback_owners name;
          match old_owner with
          | Some old -> retire_locked old
          | None -> ()
        end)

  (* The native default-action callback is installed once and reads this slot:
     clearing the handler must not free the closure a worker may still call.
     Reinstalling the same closure on every slot swap would allocate a new
     Ctypes trampoline each time. *)
  let default_slot : (rid -> string -> unit) option Atomic.t = Atomic.make None
  let default_installed = Atomic.make false

  let default_callback sender action _user =
    match Atomic.get default_slot with
    | None -> ()
    | Some handler ->
        Helpers.protect "default action" (fun () -> handler sender action)

  let action_set_default_handler handler =
    if not (on_ui_thread ()) then
      invalid_arg
        "action_set_default_handler: Raven is not initialized or not on the UI thread";
    match handler with
    | None ->
        (* The installed callback reads the slot, so there is nothing to
           uninstall. *)
        Atomic.set default_slot None
    | Some _ ->
        (* Install the stable native trampoline first; publish the managed
           handler only after the install succeeded. *)
        if not (Atomic.get default_installed) then begin
          C.raction_set_default_handler (Some default_callback) null;
          Atomic.set default_installed true
        end;
        Atomic.set default_slot handler

  type timer = {
    timer_handler : unit -> unit;
    (* The Ctypes closure given to Raven: a closure collected while Raven may
       still call it is a CallToExpiredClosure (or worse). *)
    timer_callback : r_timer_callback;
    repeating : bool;
  }

  let timers : (rid, timer) Hashtbl.t = Hashtbl.create 16
  (* Timer callbacks currently running, with their nesting count. An entry
     whose timer is gone from C stays in [timers] until its callback returns:
     dropping it from inside the callback could free the Ctypes closure while
     C is still calling it. *)
  let active_timers : (rid, int) Hashtbl.t = Hashtbl.create 8

  let begin_timer_callback id =
    with_lock (fun () ->
        let count =
          Option.value ~default:0 (Hashtbl.find_opt active_timers id)
        in
        Hashtbl.replace active_timers id (count + 1))

  let finish_timer_callback id =
    with_lock (fun () ->
        match Hashtbl.find_opt active_timers id with
        | Some count when count > 1 ->
            Hashtbl.replace active_timers id (count - 1)
        | Some _ -> Hashtbl.remove active_timers id
        | None -> ())

  (* Raven destroys a one-shot timer before it calls its callback and a
     repeating timer can be stopped from inside its own callback. The entry of
     a timer that is gone is dropped here, never while its callback is active. *)
  let prune_timers () =
    let candidates =
      with_lock (fun () ->
          Hashtbl.fold
            (fun id _timer candidates ->
               (id, Hashtbl.mem active_timers id) :: candidates)
            timers [])
    in
    let stale =
      List.filter_map
        (fun (id, active) ->
           if active || C.rtimer_is_valid id then None else Some id)
        candidates
    in
    if stale <> [] then
      with_lock (fun () ->
          List.iter
            (fun id ->
               if not (Hashtbl.mem active_timers id) then
                 Hashtbl.remove timers id)
            stale)

  let timer_start seconds ~repeating handler =
    if Float.is_nan seconds || seconds < 0.0 then
      invalid_arg "timer_start: invalid interval";
    let callback id _user =
      begin_timer_callback id;
      Fun.protect
        ~finally:(fun () -> finish_timer_callback id)
        (fun () -> Helpers.protect "timer" handler)
    in
    if not (on_ui_thread ()) then
      invalid_arg "timer_start: Raven is not initialized or not on the UI thread"
    else begin
      prune_timers ();
      let id = C.rtimer_create seconds repeating (Some callback) null in
      if Unsigned.UInt32.compare id r_invalid_id = 0 then
        invalid_arg "timer_start: Raven could not create the timer";
      with_lock (fun () ->
          Hashtbl.replace timers id
            { timer_handler = handler;
              timer_callback = callback;
              repeating });
      id
    end

  let timer_stop id =
    if not (on_ui_thread ()) then
      C.rtimer_destroy id
    else begin
      if C.rtimer_is_valid id then C.rtimer_destroy id;
      with_lock (fun () ->
          if not (Hashtbl.mem active_timers id) then
            Hashtbl.remove timers id)
    end

  (* Errors may be reported from any thread. The native callback is installed
     once; replacing or clearing the handler only swaps this slot. *)
  let error_slot : (int -> int -> string -> unit) option Atomic.t = Atomic.make None
  let error_installed = Atomic.make false

  let error_callback code severity detail =
    match Atomic.get error_slot with
    | None -> ()
    | Some handler ->
        Helpers.protect "error callback" (fun () -> handler code severity detail)

  let error_set_callback handler =
    Atomic.set error_slot handler;
    match handler with
    | None -> ()
    | Some _ ->
        if Atomic.compare_and_set error_installed false true then
          C.rerror_set_callback (Some error_callback)

  (* Raven is going away: release every closure the binding retained, so a
     later init starts clean instead of keeping the old handlers alive. *)
  let clear_callbacks () =
    with_lock (fun () ->
        Hashtbl.reset callback_owners;
        let active_callbacks_ids =
          Hashtbl.fold (fun id _ ids -> id :: ids) active_callbacks []
        in
        Hashtbl.filter_map_inplace
          (fun id callback ->
             if List.mem id active_callbacks_ids then Some callback else None)
          retained_callbacks;
        Hashtbl.reset retired_callbacks;
        List.iter
          (fun id -> Hashtbl.replace retired_callbacks id ())
          active_callbacks_ids;
        let active =
          Hashtbl.fold (fun id _ ids -> id :: ids) active_timers []
        in
        if active = [] then Hashtbl.reset timers
        else
          Hashtbl.filter_map_inplace
            (fun id timer -> if List.mem id active then Some timer else None)
            timers);
    Atomic.set default_slot None;
    Atomic.set error_slot None;
    Atomic.set default_installed false;
    Atomic.set error_installed false
end
