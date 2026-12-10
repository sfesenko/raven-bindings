type t = {
  window : Types.window;
  name : string;
  mutable cached : Types.widget option;
}

let create window name = { window; name; cached = None }

let get reference =
  match reference.cached with
  | Some widget when Widget.is_valid widget -> Some widget
  | _ ->
      let found = Widget.find reference.window reference.name in
      reference.cached <- found;
      found

let get_exn reference =
  match get reference with
  | Some widget -> widget
  | None ->
      failwith
        (Printf.sprintf "Raven widget '%s' was not found" reference.name)

let invalidate reference = reference.cached <- None

let window reference = reference.window
let name reference = reference.name
