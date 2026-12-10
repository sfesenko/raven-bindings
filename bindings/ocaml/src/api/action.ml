let mutex = Mutex.create ()

let with_lock function_ =
  Mutex.lock mutex;
  Fun.protect ~finally:(fun () -> Mutex.unlock mutex) function_

let tokens : (string, int) Hashtbl.t = Hashtbl.create 16
let next_token = ref 0

let bind name handler =
  if String.trim name = "" then
    Error (Error.last_or "Action.bind")
  else begin
    let token =
      with_lock (fun () ->
          incr next_token;
          Hashtbl.replace tokens name !next_token;
          !next_token)
    in
    Raw_core.action_bind name (fun sender action ->
      handler (Internal.widget_of_rid sender) action);
    Ok (Subscription.create (fun () ->
        with_lock (fun () ->
            match Hashtbl.find_opt tokens name with
            | Some current when current = token ->
                Hashtbl.remove tokens name;
                Raw_core.action_unbind name
            | _ -> ())))
  end

let default_token = ref 0

let set_default_handler handler =
  let token =
    with_lock (fun () ->
        incr default_token;
        !default_token)
  in
  Raw_core.action_set_default_handler
    (Some (fun sender action ->
         handler (Internal.widget_of_rid sender) action));
  Subscription.create (fun () ->
      with_lock (fun () ->
          if !default_token = token then begin
            incr default_token;
            Raw_core.action_set_default_handler None
          end))

let clear () =
  with_lock (fun () ->
      Hashtbl.reset tokens;
      default_token := 0)

let fire ?(sender = Internal.invalid_widget) name () =
  Raw_core.raction_fire name (Internal.widget_to_rid sender)

let is_builtin name =
  Raw_core.raction_is_builtin name

let set_builtins enabled =
  Raw_core.raction_set_builtins enabled
