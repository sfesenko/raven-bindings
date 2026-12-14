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

  let actions : (string, rid -> string -> unit) Hashtbl.t = Hashtbl.create 16

  (* Ctypes closures are ordinary OCaml values: keep the one passed to C alive
     until the action is unbound, or the GC may collect it while C still calls it. *)
  let callbacks : (string, r_action_callback) Hashtbl.t = Hashtbl.create 16
  let parameter_callbacks : (string, r_action_parameters_callback) Hashtbl.t =
    Hashtbl.create 8

  let action_bind name handler =
    if String.trim name = "" then
      invalid_arg "action_bind: empty action name";
    let callback sender action _ =
      Helpers.protect ("action " ^ name) (fun () -> handler sender action)
    in
    if not (on_ui_thread ()) then
      (* Raven refuses it and reports why; keep no table entry. *)
      C.raction_bind name (Some callback) null
    else begin
      (* [raction_bind] stores the pointer: keep the closure reachable before
         Raven can call it. The call itself is outside the lock. *)
      with_lock (fun () ->
          Hashtbl.replace actions name handler;
          Hashtbl.replace callbacks name callback);
      C.raction_bind name (Some callback) null
    end

  let action_bind_with_parameters name signature handler =
    if String.trim name = "" then
      invalid_arg "action_bind_with_parameters: empty action name";
    let callback context _user =
      Helpers.protect ("action " ^ name) (fun () -> handler context)
    in
    if not (on_ui_thread ()) then begin
      ignore (C.raction_bind_with_parameters name signature (Some callback) null);
      invalid_arg ("action_bind_with_parameters: " ^ name)
    end else begin
      (* A refused signature reports through the error callback. Call it
         outside the lock; only an accepted binding is retained. *)
      let accepted =
        C.raction_bind_with_parameters name signature (Some callback) null
      in
      if accepted then
        with_lock (fun () -> Hashtbl.replace parameter_callbacks name callback)
      else
        invalid_arg ("action_bind_with_parameters: " ^ name)
    end

  let action_unbind name =
    if not (on_ui_thread ()) then
      C.raction_unbind name
    else begin
      C.raction_unbind name;
      with_lock (fun () ->
          Hashtbl.remove actions name;
          Hashtbl.remove callbacks name;
          Hashtbl.remove parameter_callbacks name)
    end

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
    match handler with
    | None ->
        (* The installed callback reads the slot, so there is nothing to
           uninstall. *)
        Atomic.set default_slot None
    | Some _ when not (on_ui_thread ()) ->
        (* Report the wrong thread outside the lock and keep the old slot. *)
        C.raction_set_default_handler (Some default_callback) null
    | Some _ ->
        Atomic.set default_slot handler;
        if Atomic.compare_and_set default_installed false true then
          C.raction_set_default_handler (Some default_callback) null

  type timer = {
    timer_handler : unit -> unit;
    (* The Ctypes closure given to Raven: a closure collected while Raven may
       still call it is a CallToExpiredClosure (or worse). *)
    timer_callback : r_timer_callback;
    repeating : bool;
  }

  let timers : (rid, timer) Hashtbl.t = Hashtbl.create 16

  (* Raven destroys a one-shot timer before it calls its callback, so the
     entry of a timer that fired is only retaining its closure. It is dropped
     here, never from inside the callback, where freeing the closure under its
     own feet while it runs would be unsafe. *)
  let prune_timers () =
    let candidates =
      with_lock (fun () ->
          Hashtbl.fold
            (fun id timer candidates -> (id, timer.repeating) :: candidates)
            timers [])
    in
    let stale =
      List.filter_map
        (fun (id, repeating) ->
           if repeating || C.rtimer_is_valid id then None else Some id)
        candidates
    in
    if stale <> [] then
      with_lock (fun () -> List.iter (Hashtbl.remove timers) stale)

  let timer_start seconds ~repeating handler =
    if Float.is_nan seconds || seconds < 0.0 then
      invalid_arg "timer_start: invalid interval";
    let callback _id _user = Helpers.protect "timer" handler in
    if not (on_ui_thread ()) then begin
      ignore (C.rtimer_create seconds repeating None null);
      invalid_arg "timer_start: Raven is not initialized or not on the UI thread"
    end else begin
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
      with_lock (fun () -> Hashtbl.remove timers id)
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
        Hashtbl.reset actions;
        Hashtbl.reset callbacks;
        Hashtbl.reset parameter_callbacks;
        Hashtbl.reset timers);
    Atomic.set default_slot None;
    Atomic.set error_slot None;
    Atomic.set default_installed false;
    Atomic.set error_installed false
end
