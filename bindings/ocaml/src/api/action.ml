let mutex = Mutex.create ()

let with_lock function_ =
  Mutex.lock mutex;
  Fun.protect ~finally:(fun () -> Mutex.unlock mutex) function_

let tokens : (string, int) Hashtbl.t = Hashtbl.create 16
let next_token = ref 0
let default_token = ref 0

(* Disposals from other threads are posted to the UI thread: Raven's action
   registry refuses calls from other threads, and the subscription must still
   be removed. The posted closure is kept alive until it runs. *)
let pending : (int, unit Ctypes.ptr -> unit) Hashtbl.t = Hashtbl.create 8
(* Keys whose task callback has started. UI tasks run sequentially, so once a
   later task starts, every earlier started task has returned. The current
   task is retained until a later task starts: it is never swept from inside
   its own callback. *)
let started_pending : (int, unit) Hashtbl.t = Hashtbl.create 8
let next_pending = ref 0

let post_task task =
  if Raw_core.ris_initialized () then
    Raw_core.rtask_post (Some task) Ctypes.null

let begin_pending_locked key =
  let sweep =
    Hashtbl.fold
      (fun started_key () acc ->
         if started_key = key then acc else started_key :: acc)
      started_pending []
  in
  List.iter
    (fun started_key ->
       Hashtbl.remove pending started_key;
       Hashtbl.remove started_pending started_key)
    sweep;
  Hashtbl.replace started_pending key ()

let post_unbind name token =
  if Raw_core.ris_initialized () then begin
    let task =
      with_lock (fun () ->
          incr next_pending;
          let key = !next_pending in
          let task (_ : unit Ctypes.ptr) =
            with_lock (fun () ->
                begin_pending_locked key;
                match Hashtbl.find_opt tokens name with
                | Some current when current = token ->
                    Hashtbl.remove tokens name;
                    Raw_core.action_unbind name
                | _ -> ())
          in
          Hashtbl.replace pending key task;
          task)
    in
    post_task task
  end

let post_default_unbind token =
  if Raw_core.ris_initialized () then begin
    let task =
      with_lock (fun () ->
          incr next_pending;
          let key = !next_pending in
          let task (_ : unit Ctypes.ptr) =
            with_lock (fun () ->
                begin_pending_locked key;
                if !default_token = token then begin
                  incr default_token;
                  Raw_core.action_set_default_handler None
                end)
          in
          Hashtbl.replace pending key task;
          task)
    in
    post_task task
  end

let on_ui_thread () = Raw_core.ris_ui_thread ()

let bind name handler =
  if String.trim name = "" then
    Error (Error.invalid_value "Action.bind: empty action name")
  else if not (on_ui_thread ()) then begin
    (* Report the wrong thread outside [mutex]: the error callback may call
       back into this module. *)
    Raw_core.action_bind name (fun sender action ->
      handler (Internal.widget_of_rid sender) action);
    Error (Error.last_or "Action.bind")
  end else
    (* The token and the native binding change together: two binds of the
       same name must not install their callbacks in the reverse order of
       their tokens, or disposing the older subscription would miss. *)
    with_lock (fun () ->
        incr next_token;
        let token = !next_token in
        Hashtbl.replace tokens name token;
        Raw_core.action_bind name (fun sender action ->
          handler (Internal.widget_of_rid sender) action);
        Ok (Subscription.create (fun () ->
            if not (on_ui_thread ()) then
              (* Raven refuses to unbind from a worker thread: post the
                 disposal to the UI thread. *)
              post_unbind name token
            else
              with_lock (fun () ->
                  match Hashtbl.find_opt tokens name with
                  | Some current when current = token ->
                      Hashtbl.remove tokens name;
                      Raw_core.action_unbind name
                  | _ -> ()))))

let set_default_handler handler =
  if not (on_ui_thread ()) then begin
    (* Report the wrong thread outside the lock; do not install. *)
    Raw_core.action_set_default_handler
      (Some (fun sender action ->
           handler (Internal.widget_of_rid sender) action));
    Subscription.create (fun () -> ())
  end else
    with_lock (fun () ->
        incr default_token;
        let token = !default_token in
        Raw_core.action_set_default_handler
          (Some (fun sender action ->
               handler (Internal.widget_of_rid sender) action));
        Subscription.create (fun () ->
            if not (on_ui_thread ()) then
              post_default_unbind token
            else
              with_lock (fun () ->
                  if !default_token = token then begin
                    incr default_token;
                    Raw_core.action_set_default_handler None
                  end)))

let clear () =
  with_lock (fun () ->
      Hashtbl.reset tokens;
      Hashtbl.reset pending;
      Hashtbl.reset started_pending;
      (* The native slot is cleared by [Core.shutdown] before this. Bumping the
         counter, like the monotonic named tokens, keeps subscriptions from a
         previous session stale after a new init. *)
      incr default_token)

let fire ?(sender = Internal.invalid_widget) name () =
  let sender =
    if Internal.is_valid_widget sender then Internal.widget_to_rid sender
    else Raven_common.Types.r_invalid_id
  in
  Raw_core.raction_fire name sender

let is_builtin name =
  Raw_core.raction_is_builtin name

let set_builtins enabled =
  Raw_core.raction_set_builtins enabled
