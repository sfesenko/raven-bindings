(* Generated from the C headers by tools/bindgen (Raven 0.3): do not edit. *)


let platform_is_active () =
  Raw_host.rhost_platform_is_active ()

let window_set_size window ~width ~height scale =
  if not ((Internal.is_valid_window window)) then ()
  else
    let () = Internal.note_window_raw (Internal.window_raw_rid window) in
    Raw_host.rhost_window_set_size (Internal.window_raw_rid window) ~width:(width) ~height:(height) (scale)

let set_system_dark dark =
  Raw_host.rhost_set_system_dark (dark)

let inject_mouse_move window ~x ~y ~modifiers =
  if not ((Internal.is_valid_window window)) then ()
  else
    let () = Internal.note_window_raw (Internal.window_raw_rid window) in
    let __popup_snapshots = Internal.snapshot_popups_of_window window in
    Fun.protect
      ~finally:(fun () -> Internal.finish_popup_snapshots __popup_snapshots)
      (fun () ->
        Raw_host.rhost_inject_mouse_move (Internal.window_raw_rid window) ~x:(x) ~y:(y) ~modifiers:(Types.Modifier.to_int modifiers)
    )

let inject_mouse_button window ~x ~y ~button pressed modifiers =
  if not ((Internal.is_valid_window window)) then ()
  else
    let () = Internal.note_window_raw (Internal.window_raw_rid window) in
    let __popup_snapshots = Internal.snapshot_popups_of_window window in
    Fun.protect
      ~finally:(fun () -> Internal.finish_popup_snapshots __popup_snapshots)
      (fun () ->
        Raw_host.rhost_inject_mouse_button (Internal.window_raw_rid window) ~x:(x) ~y:(y) ~button:(Types.Mouse_button.to_int button) (pressed) (Types.Modifier.to_int modifiers)
    )

let inject_mouse_wheel window ~wheel_x ~wheel_y modifiers =
  if not ((Internal.is_valid_window window)) then ()
  else
    let () = Internal.note_window_raw (Internal.window_raw_rid window) in
    let __popup_snapshots = Internal.snapshot_popups_of_window window in
    Fun.protect
      ~finally:(fun () -> Internal.finish_popup_snapshots __popup_snapshots)
      (fun () ->
        Raw_host.rhost_inject_mouse_wheel (Internal.window_raw_rid window) ~wheel_x:(wheel_x) ~wheel_y:(wheel_y) (Types.Modifier.to_int modifiers)
    )

let inject_mouse_leave window =
  if not ((Internal.is_valid_window window)) then ()
  else
    let () = Internal.note_window_raw (Internal.window_raw_rid window) in
    let __popup_snapshots = Internal.snapshot_popups_of_window window in
    Fun.protect
      ~finally:(fun () -> Internal.finish_popup_snapshots __popup_snapshots)
      (fun () ->
        Raw_host.rhost_inject_mouse_leave (Internal.window_raw_rid window)
    )

let inject_key window key pressed modifiers repeat =
  if not ((Internal.is_valid_window window)) then ()
  else
    let () = Internal.note_window_raw (Internal.window_raw_rid window) in
    let __popup_snapshots = Internal.snapshot_popups_of_window window in
    Fun.protect
      ~finally:(fun () -> Internal.finish_popup_snapshots __popup_snapshots)
      (fun () ->
        Raw_host.rhost_inject_key (Internal.window_raw_rid window) (Types.Key.to_int key) (pressed) (Types.Modifier.to_int modifiers) (repeat)
    )

let inject_text window codepoint =
  if not ((Internal.is_valid_window window)) then ()
  else
    let () = Internal.note_window_raw (Internal.window_raw_rid window) in
    let __popup_snapshots = Internal.snapshot_popups_of_window window in
    Fun.protect
      ~finally:(fun () -> Internal.finish_popup_snapshots __popup_snapshots)
      (fun () ->
        Raw_host.rhost_inject_text (Internal.window_raw_rid window) (Unsigned.UInt32.of_int codepoint)
    )

let inject_composition window text ~selection_start ~selection_end =
  if not ((Internal.is_valid_window window)) then ()
  else
    let () = Internal.note_window_raw (Internal.window_raw_rid window) in
    let __popup_snapshots = Internal.snapshot_popups_of_window window in
    Fun.protect
      ~finally:(fun () -> Internal.finish_popup_snapshots __popup_snapshots)
      (fun () ->
        Raw_host.rhost_inject_composition (Internal.window_raw_rid window) (text) ~selection_start:(selection_start) ~selection_end:(selection_end)
    )

let inject_focus window focused =
  if not ((Internal.is_valid_window window)) then ()
  else
    let () = Internal.note_window_raw (Internal.window_raw_rid window) in
    let __popup_snapshots = Internal.snapshot_popups_of_window window in
    Fun.protect
      ~finally:(fun () -> Internal.finish_popup_snapshots __popup_snapshots)
      (fun () ->
        Raw_host.rhost_inject_focus (Internal.window_raw_rid window) (focused)
    )

let inject_close window =
  if not ((Internal.is_valid_window window)) then ()
  else
    let () = Internal.note_window_raw (Internal.window_raw_rid window) in
    let __popup_snapshots = Internal.snapshot_popups_of_window window in
    Fun.protect
      ~finally:(fun () -> Internal.finish_popup_snapshots __popup_snapshots)
      (fun () ->
        Raw_host.rhost_inject_close (Internal.window_raw_rid window)
    )

let permission_answer ~permission ~status =
  Raw_host.rhost_permission_answer ~permission:(Types.Permission.to_int permission) ~status:(Types.Permission_status.to_int status)
