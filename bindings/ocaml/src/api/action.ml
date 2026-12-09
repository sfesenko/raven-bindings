type subscription = { name : string; token : int }

let tokens : (string, int) Hashtbl.t = Hashtbl.create 16
let next_token = ref 0

let bind name handler =
  if String.trim name = "" then
    Error (Error.last_or "Action.bind")
  else begin
    incr next_token;
    let token = !next_token in
    Hashtbl.replace tokens name token;
    Raw_core.action_bind name (fun sender action ->
      handler (Internal.widget_of_rid sender) action);
    Ok { name; token }
  end

let unbind subscription =
  match Hashtbl.find_opt tokens subscription.name with
  | Some token when token = subscription.token ->
      Hashtbl.remove tokens subscription.name;
      Raw_core.action_unbind subscription.name
  | _ -> ()

let clear () =
  Hashtbl.reset tokens

let fire ?(sender = Internal.invalid_widget) name () =
  Raw_core.raction_fire name (Internal.widget_to_rid sender)

let set_default_handler handler =
  Raw_core.action_set_default_handler
    (Option.map
       (fun handler sender action ->
          handler (Internal.widget_of_rid sender) action)
       handler)

let is_builtin name =
  Raw_core.raction_is_builtin name

let set_builtins enabled =
  Raw_core.raction_set_builtins enabled
