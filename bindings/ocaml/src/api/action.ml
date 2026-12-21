let mutex = Mutex.create ()

let with_lock function_ =
  Mutex.lock mutex;
  Fun.protect ~finally:(fun () -> Mutex.unlock mutex) function_

let tokens : (string, int) Hashtbl.t = Hashtbl.create 16
let next_token = ref 0
let default_token = ref 0
let next_default_token = ref 0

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

(* The native call runs outside [mutex]: an error callback it triggers may
   bind/unbind another action. The token map changes only after the native
   call returns, guarded by the token snapshot (compare-and-set). *)
let unbind_if_current name token =
  match with_lock (fun () -> Hashtbl.find_opt tokens name) with
  | Some current when current = token ->
      Raw_core.action_unbind name;
      with_lock (fun () ->
          match Hashtbl.find_opt tokens name with
          | Some current when current = token -> Hashtbl.remove tokens name
          | _ -> ())
  | _ -> ()

let post_unbind name token =
  if Raw_core.ris_initialized () then begin
    let task =
      with_lock (fun () ->
          incr next_pending;
          let key = !next_pending in
          let task (_ : unit Ctypes.ptr) =
            with_lock (fun () -> begin_pending_locked key);
            unbind_if_current name token
          in
          Hashtbl.replace pending key task;
          task)
    in
    post_task task
  end

let unbind_default_if_current token =
  if with_lock (fun () -> !default_token) = token then begin
    Raw_core.action_set_default_handler None;
    with_lock (fun () ->
        if !default_token = token then begin
          incr next_default_token;
          default_token := !next_default_token
        end)
  end

let post_default_unbind token =
  if Raw_core.ris_initialized () then begin
    let task =
      with_lock (fun () ->
          incr next_pending;
          let key = !next_pending in
          let task (_ : unit Ctypes.ptr) =
            with_lock (fun () -> begin_pending_locked key);
            unbind_default_if_current token
          in
          Hashtbl.replace pending key task;
          task)
    in
    post_task task
  end

let on_ui_thread () = Raw_core.ris_ui_thread ()

module Context = struct
  type t = {
    context : Raven_common.Types.r_action_context Ctypes.structure Ctypes.ptr;
    active : bool Atomic.t;
  }

  let check context what =
    if not (Atomic.get context.active) then
      invalid_arg
        ("Action.Context." ^ what
         ^ ": used after the action callback returned")

  let create context = { context; active = Atomic.make true }
  let deactivate context = Atomic.set context.active false

  let sender context =
    check context "sender";
    Internal.widget_of_rid (Raw_core.raction_get_sender context.context)

  let name context =
    check context "name";
    Raw_core.raction_get_name context.context

  let argument_count context =
    check context "argument_count";
    Raw_core.raction_get_argument_count context.context

  let get_number context index =
    check context "get_number";
    Raw_core.raction_get_number context.context index

  let get_text context index =
    check context "get_text";
    Raw_core.raction_get_string context.context index

  let get_flag context index =
    check context "get_flag";
    Raw_core.raction_get_bool context.context index <> 0

  let return_number context value =
    check context "return_number";
    Raw_core.raction_return_number context.context value

  let return_text context value =
    check context "return_text";
    Raw_core.raction_return_string context.context value

  let return_flag context value =
    check context "return_flag";
    Raw_core.raction_return_bool context.context (if value then 1 else 0)

  let fail context message =
    check context "fail";
    Raw_core.raction_fail context.context message
end

let bind name handler =
  if String.trim name = "" then
    Error (Error.invalid_value "Action.bind: empty action name")
  else if not (on_ui_thread ()) then
    invalid_arg
      "Action.bind: must be called on the UI thread after Core.init"
  else begin
    (* Snapshot the old token before the FFI call, then compare-and-set after
       it succeeds: a reentrant error-callback bind of the same name wins
       (leaving this older subscription stale) instead of being overwritten. *)
    let old_token, token =
      with_lock (fun () ->
          let old_token = Hashtbl.find_opt tokens name in
          incr next_token;
          (old_token, !next_token))
    in
    Raw_core.action_bind name (fun sender action ->
      handler (Internal.widget_of_rid sender) action);
    with_lock (fun () ->
        if Hashtbl.find_opt tokens name = old_token then
          Hashtbl.replace tokens name token);
    Ok (Subscription.create (fun () ->
        if not (on_ui_thread ()) then
          (* Raven refuses to unbind from a worker thread: post the disposal
             to the UI thread. *)
          post_unbind name token
        else unbind_if_current name token))
  end

let bind_with_parameters name ~signature handler =
  if String.trim name = "" then
    Error (Error.invalid_value "Action.bind_with_parameters: empty action name")
  else if not (on_ui_thread ()) then
    invalid_arg
      "Action.bind_with_parameters: must be called on the UI thread after Core.init"
  else begin
    let old_token, token =
      with_lock (fun () ->
          let old_token = Hashtbl.find_opt tokens name in
          incr next_token;
          (old_token, !next_token))
    in
    let callback raw_context =
      let context = Context.create raw_context in
      Fun.protect
        ~finally:(fun () -> Context.deactivate context)
        (fun () ->
           try handler context with
           | exception_ ->
               Raven_common.Helpers.log_exception ("action " ^ name) exception_;
               (try
                  let message = Printexc.to_string exception_ in
                  Raw_core.raction_fail raw_context
                    (if message = "" then "action handler failed" else message)
                with _ -> ()))
    in
    let accepted =
      try
        Raw_core.action_bind_with_parameters name signature callback;
        Ok ()
      with Invalid_argument _ ->
        (* The callback is not retained on refusal and Raven's error is the
           invalid signature reported by the native call immediately before. *)
        Error (Error.last_or "Action.bind_with_parameters")
    in
    match accepted with
    | Error error -> Error error
    | Ok () ->
        with_lock (fun () ->
            if Hashtbl.find_opt tokens name = old_token then
              Hashtbl.replace tokens name token);
        Ok (Subscription.create (fun () ->
            if not (on_ui_thread ()) then
              (* Raven refuses to unbind from a worker thread: post the disposal
                 to the UI thread. *)
              post_unbind name token
            else unbind_if_current name token))
  end

let set_default_handler handler =
  if not (on_ui_thread ()) then
    invalid_arg
      "Action.set_default_handler: must be called on the UI thread after Core.init"
  else begin
    let previous, token =
      with_lock (fun () ->
          let previous = !default_token in
          incr next_default_token;
          (previous, !next_default_token))
    in
    Raw_core.action_set_default_handler
      (Some (fun sender action ->
           handler (Internal.widget_of_rid sender) action));
    with_lock (fun () ->
        if !default_token = previous then default_token := token);
    Subscription.create (fun () ->
        if not (on_ui_thread ()) then
          post_default_unbind token
        else
          unbind_default_if_current token)
  end

let clear () =
  with_lock (fun () ->
      Hashtbl.reset tokens;
      Hashtbl.reset pending;
      Hashtbl.reset started_pending;
      (* The native slot is cleared by [Core.shutdown] before this. Bumping
         the token, like the monotonic named tokens, keeps subscriptions from
         a previous session stale after a new init. *)
      incr next_default_token;
      default_token := !next_default_token)

let fire ?(sender = Internal.invalid_widget) name () =
  if not (on_ui_thread ()) then
    invalid_arg "Action.fire: must be called on the UI thread after Core.init";
  let sender =
    if Internal.is_valid_widget sender then Internal.widget_to_rid sender
    else Raven_common.Types.r_invalid_id
  in
  Raw_core.raction_fire name sender

let is_builtin name =
  Raw_core.raction_is_builtin name

let set_builtins enabled =
  if not (on_ui_thread ()) then
    invalid_arg
      "Action.set_builtins: must be called on the UI thread after Core.init";
  Raw_core.raction_set_builtins enabled
