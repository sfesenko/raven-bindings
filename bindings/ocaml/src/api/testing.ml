(* The idiomatic Testing module: the generated wrappers. *)
include Testing_generated

(* Invoke a callback the null backend cannot produce. *)
let test_event_close window =
  if not (Internal.is_valid_window window) then true
  else
    match
      Event_registry.callback
        (Event_registry.Window (Internal.window_to_rid window, Internal.event_window_close))
    with
    | None -> true
    | Some callback ->
        let callback : Raw.Types.r_window_close_callback = Obj.obj callback in
        callback (Internal.window_to_rid window) Ctypes.null <> 0

let test_event_device_reset () =
  match Event_registry.callback (Event_registry.Global Internal.event_core_device_reset) with
  | None -> ()
  | Some callback ->
      let callback : Raw.Types.r_device_reset_callback = Obj.obj callback in
      callback Ctypes.null

let test_event_reload path ok =
  match Event_registry.callback (Event_registry.Global Internal.event_xml_reload) with
  | None -> ()
  | Some callback ->
      let callback : Raw.Types.r_xml_reload_callback = Obj.obj callback in
      callback path (if ok then 1 else 0) Ctypes.null

let test_event_count () = Event_registry.count ()

let test_event_prune () = Event_registry.prune ()
