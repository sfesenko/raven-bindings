type t = {
  window : Types.window;
  name : string;
  epoch : int;
  cached : Types.widget option Atomic.t;
}

let create window name =
  { window; name; epoch = Internal.current_session_epoch ();
    cached = Atomic.make None }

let get reference =
  (* Shutdown/init changes the session epoch: a cache from an earlier session
     is dropped without a native call, and its window is stale as well. *)
  if Internal.current_session_epoch () <> reference.epoch then begin
    Atomic.set reference.cached None;
    None
  end else
    match Atomic.get reference.cached with
    | Some widget when Widget.is_valid widget -> Some widget
    | _ ->
        if not (Window.is_valid reference.window) then begin
          Atomic.set reference.cached None;
          None
        end else
          let found =
            Widget.find (Types.Window_target reference.window) reference.name
          in
          Atomic.set reference.cached found;
          found

let get_exn reference =
  match get reference with
  | Some widget -> widget
  | None ->
      failwith
        (Printf.sprintf "Raven widget '%s' was not found" reference.name)

let invalidate reference = Atomic.set reference.cached None

let window reference = reference.window
let name reference = reference.name
