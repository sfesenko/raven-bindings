(* The idiomatic Testing module: the generated wrappers. *)
include Testing_generated

(* Invoke a callback the null backend cannot produce without side effects:
   the close callback sees null user data and only returns its decision. *)
let test_event_close window =
  if not (Internal.is_valid_window window) then true
  else
    let rid = Internal.window_to_rid window in
    match
      Event_registry.callback
        (Event_registry.window_key rid Event_registry.window_close_event)
    with
    | None -> true
    | Some callback ->
        callback rid Ctypes.null <> 0

let test_event_device_reset () =
  match
    Event_registry.callback
      (Event_registry.global_key Event_registry.core_device_reset_event)
  with
  | None -> ()
  | Some callback ->
      callback Ctypes.null

let test_event_reload path ok =
  match
    Event_registry.callback
      (Event_registry.global_key Event_registry.xml_reload_event)
  with
  | None -> ()
  | Some callback ->
      callback path (if ok then 1 else 0) Ctypes.null

let test_event_count () = Event_registry.count ()

let test_pending_ghost_count () = Internal.pending_ghost_count ()

(* The typed pump helpers produce frames like Core.draw_frame, so run the
   pending close/ghost sweep after them too. Raw.Testing.rtest_pump and the
   Raw.Core frame loops still bypass it by design. *)
let test_pump frames =
  let running = Testing_generated.test_pump frames in
  Internal.prune_pending_handles ();
  Internal.flush_window_close_hooks ();
  running

let test_settle max_seconds =
  let idle = Testing_generated.test_settle max_seconds in
  Internal.prune_pending_handles ();
  Internal.flush_window_close_hooks ();
  idle

let test_event_prune () =
  Internal.prune_pending_handles ();
  Event_registry.prune ()

(* Rebind a window-close key with a distinct descriptor that has the same
   event name. Used by tests to check descriptor identity validation on a
   destroyed key before and after its retained entry is pruned. *)
let test_event_rebind_descriptor_alias window =
  let event = Event_registry.window_close_event in
  let alias =
    Event_registry.event ~name:event.name
      ~pack_handler:event.pack_handler
      ~unpack_handler:event.unpack_handler
      ~pack_callback:event.pack_callback
      ~unpack_callback:event.unpack_callback
  in
  Event_registry.rebind
    (Event_registry.window_key (Internal.window_to_rid window) alias)
    ~make_callback:(fun _ _ _ -> 1)
    ~install:(fun _ -> ())
    (fun () -> true)

let test_window_close_hook_count () = Internal.window_close_hook_count ()

let test_window_close_hook_weak window =
  let raw = Internal.window_to_rid window in
  if not (Internal.is_valid_rid raw) then None
  else
    match Internal.window_close_hook_callback_raw raw with
    | None -> None
    | Some callback ->
        let weak = Weak.create 1 in
        Weak.set weak 0 (Some (Obj.repr callback));
        Some weak
