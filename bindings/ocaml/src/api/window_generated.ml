(* Generated from the C headers by tools/bindgen (Raven 0.3): do not edit. *)


let destroy window =
  if not ((Internal.is_valid_window window)) then ()
  else
    let () = Internal.note_window_raw (Internal.window_raw_rid window) in
    Internal.destroy_window window

let is_valid window =
  if not ((Internal.is_valid_window window)) then false
  else
    let () = Internal.note_window_raw (Internal.window_raw_rid window) in
    Raw_window.rwindow_is_valid (Internal.window_raw_rid window)

let get_count () =
  Raw_window.rwindow_get_count ()

let get_at index =
  let rid = Raw_window.rwindow_get_at (index) in
  if Internal.is_valid_rid rid then
    Some (Internal.window_of_rid (Internal.track_window_rid rid))
  else None

let set_content ~window ~widget =
  if not ((Internal.is_valid_window window) && (Internal.is_valid_widget widget)) then ()
  else
    let () = Internal.note_window_raw (Internal.window_raw_rid window) in
    Internal.set_window_content ~window ~widget

let get_content window =
  if not ((Internal.is_valid_window window)) then None
  else
    let () = Internal.note_window_raw (Internal.window_raw_rid window) in
    let rid = Raw_window.rwindow_get_content (Internal.window_raw_rid window) in
    if Internal.is_valid_rid rid then
      Some (Internal.widget_of_rid rid)
    else None

let set_title window title =
  if not ((Internal.is_valid_window window)) then ()
  else
    let () = Internal.note_window_raw (Internal.window_raw_rid window) in
    Raw_window.rwindow_set_title (Internal.window_raw_rid window) (title)

let get_title window =
  if not ((Internal.is_valid_window window)) then ""
  else
    let () = Internal.note_window_raw (Internal.window_raw_rid window) in
    Raw_window.rwindow_get_title (Internal.window_raw_rid window)

let set_size window ~width ~height =
  if not ((Internal.is_valid_window window)) then ()
  else
    let () = Internal.note_window_raw (Internal.window_raw_rid window) in
    let __popup_snapshots = Internal.snapshot_popups_of_window window in
    Fun.protect
      ~finally:(fun () -> Internal.finish_popup_snapshots __popup_snapshots)
      (fun () ->
        Raw_window.rwindow_set_size (Internal.window_raw_rid window) ~width:(width) ~height:(height)
    )

let get_size window =
  if not ((Internal.is_valid_window window)) then (0, 0)
  else
    let () = Internal.note_window_raw (Internal.window_raw_rid window) in
    Raw_window.rwindow_get_size (Internal.window_raw_rid window)

let clear_focus window =
  if not ((Internal.is_valid_window window)) then ()
  else
    let () = Internal.note_window_raw (Internal.window_raw_rid window) in
    Raw_window.rwindow_clear_focus (Internal.window_raw_rid window)

let set_back_enabled window enabled =
  if not ((Internal.is_valid_window window)) then ()
  else
    let () = Internal.note_window_raw (Internal.window_raw_rid window) in
    Raw_window.rwindow_set_back_enabled (Internal.window_raw_rid window) (enabled)

let wants_back window =
  if not ((Internal.is_valid_window window)) then false
  else
    let () = Internal.note_window_raw (Internal.window_raw_rid window) in
    Raw_window.rwindow_wants_back (Internal.window_raw_rid window)

let set_min_size window ~width ~height =
  if not ((Internal.is_valid_window window)) then ()
  else
    let () = Internal.note_window_raw (Internal.window_raw_rid window) in
    Raw_window.rwindow_set_min_size (Internal.window_raw_rid window) ~width:(width) ~height:(height)

let set_position window ~x ~y =
  if not ((Internal.is_valid_window window)) then ()
  else
    let () = Internal.note_window_raw (Internal.window_raw_rid window) in
    Raw_window.rwindow_set_position (Internal.window_raw_rid window) ~x:(x) ~y:(y)

let get_position window =
  if not ((Internal.is_valid_window window)) then (0, 0)
  else
    let () = Internal.note_window_raw (Internal.window_raw_rid window) in
    Raw_window.rwindow_get_position (Internal.window_raw_rid window)

let get_framebuffer_size window =
  if not ((Internal.is_valid_window window)) then (0, 0)
  else
    let () = Internal.note_window_raw (Internal.window_raw_rid window) in
    Raw_window.rwindow_get_framebuffer_size (Internal.window_raw_rid window)

let get_scale window =
  if not ((Internal.is_valid_window window)) then 0.0
  else
    let () = Internal.note_window_raw (Internal.window_raw_rid window) in
    Raw_window.rwindow_get_scale (Internal.window_raw_rid window)

let show window =
  if not ((Internal.is_valid_window window)) then ()
  else
    let () = Internal.note_window_raw (Internal.window_raw_rid window) in
    Raw_window.rwindow_show (Internal.window_raw_rid window)

let hide window =
  if not ((Internal.is_valid_window window)) then ()
  else
    let () = Internal.note_window_raw (Internal.window_raw_rid window) in
    Raw_window.rwindow_hide (Internal.window_raw_rid window)

let focus window =
  if not ((Internal.is_valid_window window)) then ()
  else
    let () = Internal.note_window_raw (Internal.window_raw_rid window) in
    Raw_window.rwindow_focus (Internal.window_raw_rid window)

let maximize window =
  if not ((Internal.is_valid_window window)) then ()
  else
    let () = Internal.note_window_raw (Internal.window_raw_rid window) in
    Raw_window.rwindow_maximize (Internal.window_raw_rid window)

let minimize window =
  if not ((Internal.is_valid_window window)) then ()
  else
    let () = Internal.note_window_raw (Internal.window_raw_rid window) in
    Raw_window.rwindow_minimize (Internal.window_raw_rid window)

let restore window =
  if not ((Internal.is_valid_window window)) then ()
  else
    let () = Internal.note_window_raw (Internal.window_raw_rid window) in
    Raw_window.rwindow_restore (Internal.window_raw_rid window)

let is_maximized window =
  if not ((Internal.is_valid_window window)) then false
  else
    let () = Internal.note_window_raw (Internal.window_raw_rid window) in
    Raw_window.rwindow_is_maximized (Internal.window_raw_rid window)

let is_minimized window =
  if not ((Internal.is_valid_window window)) then false
  else
    let () = Internal.note_window_raw (Internal.window_raw_rid window) in
    Raw_window.rwindow_is_minimized (Internal.window_raw_rid window)

let is_active window =
  if not ((Internal.is_valid_window window)) then false
  else
    let () = Internal.note_window_raw (Internal.window_raw_rid window) in
    Raw_window.rwindow_is_active (Internal.window_raw_rid window)

let close window =
  if not ((Internal.is_valid_window window)) then ()
  else
    let () = Internal.note_window_raw (Internal.window_raw_rid window) in
    Internal.close_window window

let begin_move window =
  if not ((Internal.is_valid_window window)) then ()
  else
    let () = Internal.note_window_raw (Internal.window_raw_rid window) in
    Raw_window.rwindow_begin_move (Internal.window_raw_rid window)

let begin_resize window edge =
  if not ((Internal.is_valid_window window)) then ()
  else
    let () = Internal.note_window_raw (Internal.window_raw_rid window) in
    Raw_window.rwindow_begin_resize (Internal.window_raw_rid window) (Types.Window_edge.to_int edge)

let set_clear_color window ~r ~g ~b ~a =
  if not ((Internal.is_valid_window window)) then ()
  else
    let () = Internal.note_window_raw (Internal.window_raw_rid window) in
    Raw_window.rwindow_set_clear_color (Internal.window_raw_rid window) ~r:(r) ~g:(g) ~b:(b) ~a:(a)

let set_background ~window ~texture =
  if not ((Internal.is_valid_window window) && ((match texture with None -> true | Some value -> Internal.is_valid_texture value))) then ()
  else
    let () = Internal.note_window_raw (Internal.window_raw_rid window) in
    Raw_window.rwindow_set_background ~window:(Internal.window_raw_rid window) ~texture:((match texture with None -> Raven_common.Types.r_invalid_id | Some value -> Internal.texture_raw_rid value))

let set_backdrop window backdrop =
  if not ((Internal.is_valid_window window)) then false
  else
    let () = Internal.note_window_raw (Internal.window_raw_rid window) in
    Raw_window.rwindow_set_backdrop (Internal.window_raw_rid window) (Types.Backdrop.to_int backdrop)

let get_backdrop window =
  if not ((Internal.is_valid_window window)) then Types.Backdrop.of_int 0
  else
    let () = Internal.note_window_raw (Internal.window_raw_rid window) in
    let raw_value = Raw_window.rwindow_get_backdrop (Internal.window_raw_rid window) in
    Types.Backdrop.of_int raw_value

let set_theme window name =
  if not ((Internal.is_valid_window window)) then false
  else
    let () = Internal.note_window_raw (Internal.window_raw_rid window) in
    Raw_window.rwindow_set_theme (Internal.window_raw_rid window) (name)

let get_theme window =
  if not ((Internal.is_valid_window window)) then ""
  else
    let () = Internal.note_window_raw (Internal.window_raw_rid window) in
    Raw_window.rwindow_get_theme (Internal.window_raw_rid window)

let has_own_theme window =
  if not ((Internal.is_valid_window window)) then false
  else
    let () = Internal.note_window_raw (Internal.window_raw_rid window) in
    Raw_window.rwindow_has_own_theme (Internal.window_raw_rid window)

let set_opacity window opacity =
  if not ((Internal.is_valid_window window)) then false
  else
    let () = Internal.note_window_raw (Internal.window_raw_rid window) in
    Raw_window.rwindow_set_opacity (Internal.window_raw_rid window) (opacity)

let get_opacity window =
  if not ((Internal.is_valid_window window)) then 0.0
  else
    let () = Internal.note_window_raw (Internal.window_raw_rid window) in
    Raw_window.rwindow_get_opacity (Internal.window_raw_rid window)

let set_topmost window topmost =
  if not ((Internal.is_valid_window window)) then false
  else
    let () = Internal.note_window_raw (Internal.window_raw_rid window) in
    Raw_window.rwindow_set_topmost (Internal.window_raw_rid window) (topmost)

let set_owner ~window ~owner =
  if not ((Internal.is_valid_window window) && ((match owner with None -> true | Some value -> Internal.is_valid_window value))) then false
  else
    let () = Internal.note_window_raw (Internal.window_raw_rid window) in
    let () = match owner with None -> () | Some value -> Internal.note_window_raw (Internal.window_raw_rid value) in
    Internal.set_window_owner ~window ~owner

let get_owner window =
  if not ((Internal.is_valid_window window)) then None
  else
    let () = Internal.note_window_raw (Internal.window_raw_rid window) in
    let rid = Raw_window.rwindow_get_owner (Internal.window_raw_rid window) in
    if Internal.is_valid_rid rid then
      Some (Internal.window_of_rid (Internal.track_window_rid rid))
    else None

let set_picture_in_picture window enabled =
  if not ((Internal.is_valid_window window)) then false
  else
    let () = Internal.note_window_raw (Internal.window_raw_rid window) in
    let __popup_snapshots = Internal.snapshot_popups_of_window window in
    Fun.protect
      ~finally:(fun () -> Internal.finish_popup_snapshots __popup_snapshots)
      (fun () ->
        Raw_window.rwindow_set_picture_in_picture (Internal.window_raw_rid window) (enabled)
    )

let is_picture_in_picture window =
  if not ((Internal.is_valid_window window)) then false
  else
    let () = Internal.note_window_raw (Internal.window_raw_rid window) in
    Raw_window.rwindow_is_picture_in_picture (Internal.window_raw_rid window)

let set_picture_in_picture_layout window ~width ~height ~corner =
  if not ((Internal.is_valid_window window)) then ()
  else
    let () = Internal.note_window_raw (Internal.window_raw_rid window) in
    Raw_window.rwindow_set_picture_in_picture_layout (Internal.window_raw_rid window) ~width:(width) ~height:(height) ~corner:(Types.Picture_in_picture_corner.to_int corner)

let center window =
  if not ((Internal.is_valid_window window)) then ()
  else
    let () = Internal.note_window_raw (Internal.window_raw_rid window) in
    Raw_window.rwindow_center (Internal.window_raw_rid window)

let set_inspector window shown =
  if not ((Internal.is_valid_window window)) then ()
  else
    let () = Internal.note_window_raw (Internal.window_raw_rid window) in
    Raw_window.rwindow_set_inspector (Internal.window_raw_rid window) (shown)

let is_inspector_shown window =
  if not ((Internal.is_valid_window window)) then false
  else
    let () = Internal.note_window_raw (Internal.window_raw_rid window) in
    Raw_window.rwindow_is_inspector_shown (Internal.window_raw_rid window)

let get_inspector window =
  if not ((Internal.is_valid_window window)) then None
  else
    let () = Internal.note_window_raw (Internal.window_raw_rid window) in
    let rid = Raw_window.rwindow_get_inspector (Internal.window_raw_rid window) in
    if Internal.is_valid_rid rid then
      Some (Internal.window_of_rid (Internal.track_window_rid rid))
    else None

let is_splash_screen window =
  if not ((Internal.is_valid_window window)) then false
  else
    let () = Internal.note_window_raw (Internal.window_raw_rid window) in
    Raw_window.rwindow_is_splash_screen (Internal.window_raw_rid window)

let request_redraw window =
  if not ((Internal.is_valid_window window)) then ()
  else
    let () = Internal.note_window_raw (Internal.window_raw_rid window) in
    Raw_window.rwindow_request_redraw (Internal.window_raw_rid window)

let set_continuous_redraw window enabled =
  if not ((Internal.is_valid_window window)) then ()
  else
    let () = Internal.note_window_raw (Internal.window_raw_rid window) in
    Raw_window.rwindow_set_continuous_redraw (Internal.window_raw_rid window) (enabled)

let drop_set_highlight_rect ~x ~y ~width ~height =
  Raw_window.rdrop_set_highlight_rect ~x:(x) ~y:(y) ~width:(width) ~height:(height)

let get_focused_widget window =
  if not ((Internal.is_valid_window window)) then None
  else
    let () = Internal.note_window_raw (Internal.window_raw_rid window) in
    let rid = Raw_window.rwindow_get_focused_widget (Internal.window_raw_rid window) in
    if Internal.is_valid_rid rid then
      Some (Internal.widget_of_rid rid)
    else None

let get_hovered_widget window =
  if not ((Internal.is_valid_window window)) then None
  else
    let () = Internal.note_window_raw (Internal.window_raw_rid window) in
    let rid = Raw_window.rwindow_get_hovered_widget (Internal.window_raw_rid window) in
    if Internal.is_valid_rid rid then
      Some (Internal.widget_of_rid rid)
    else None

let get_mouse_position window =
  if not ((Internal.is_valid_window window)) then (0.0, 0.0)
  else
    let () = Internal.note_window_raw (Internal.window_raw_rid window) in
    Raw_window.rwindow_get_mouse_position (Internal.window_raw_rid window)

let inject_mouse_move window ~x ~y =
  if not ((Internal.is_valid_window window)) then ()
  else
    let () = Internal.note_window_raw (Internal.window_raw_rid window) in
    let __popup_snapshots = Internal.snapshot_popups_of_window window in
    Fun.protect
      ~finally:(fun () -> Internal.finish_popup_snapshots __popup_snapshots)
      (fun () ->
        Raw_window.rwindow_inject_mouse_move (Internal.window_raw_rid window) ~x:(x) ~y:(y)
    )

let inject_mouse_button window button pressed =
  if not ((Internal.is_valid_window window)) then ()
  else
    let () = Internal.note_window_raw (Internal.window_raw_rid window) in
    let __popup_snapshots = Internal.snapshot_popups_of_window window in
    Fun.protect
      ~finally:(fun () -> Internal.finish_popup_snapshots __popup_snapshots)
      (fun () ->
        Raw_window.rwindow_inject_mouse_button (Internal.window_raw_rid window) (Types.Mouse_button.to_int button) (pressed)
    )

let inject_mouse_wheel window ~wheel_x ~wheel_y =
  if not ((Internal.is_valid_window window)) then ()
  else
    let () = Internal.note_window_raw (Internal.window_raw_rid window) in
    let __popup_snapshots = Internal.snapshot_popups_of_window window in
    Fun.protect
      ~finally:(fun () -> Internal.finish_popup_snapshots __popup_snapshots)
      (fun () ->
        Raw_window.rwindow_inject_mouse_wheel (Internal.window_raw_rid window) ~wheel_x:(wheel_x) ~wheel_y:(wheel_y)
    )

let inject_key window key pressed modifiers =
  if not ((Internal.is_valid_window window)) then ()
  else
    let () = Internal.note_window_raw (Internal.window_raw_rid window) in
    let __popup_snapshots = Internal.snapshot_popups_of_window window in
    Fun.protect
      ~finally:(fun () -> Internal.finish_popup_snapshots __popup_snapshots)
      (fun () ->
        Raw_window.rwindow_inject_key (Internal.window_raw_rid window) (Types.Key.to_int key) (pressed) (Types.Modifier.to_int modifiers)
    )

let inject_text window text =
  if not ((Internal.is_valid_window window)) then ()
  else
    let () = Internal.note_window_raw (Internal.window_raw_rid window) in
    let __popup_snapshots = Internal.snapshot_popups_of_window window in
    Fun.protect
      ~finally:(fun () -> Internal.finish_popup_snapshots __popup_snapshots)
      (fun () ->
        Raw_window.rwindow_inject_text (Internal.window_raw_rid window) (text)
    )

let inject_composition window text ~selection_start ~selection_end =
  if not ((Internal.is_valid_window window)) then ()
  else
    let () = Internal.note_window_raw (Internal.window_raw_rid window) in
    let __popup_snapshots = Internal.snapshot_popups_of_window window in
    Fun.protect
      ~finally:(fun () -> Internal.finish_popup_snapshots __popup_snapshots)
      (fun () ->
        Raw_window.rwindow_inject_composition (Internal.window_raw_rid window) (text) ~selection_start:(selection_start) ~selection_end:(selection_end)
    )

let inject_drag window ~x ~y inside =
  if not ((Internal.is_valid_window window)) then false
  else
    let () = Internal.note_window_raw (Internal.window_raw_rid window) in
    let __popup_snapshots = Internal.snapshot_popups_of_window window in
    Fun.protect
      ~finally:(fun () -> Internal.finish_popup_snapshots __popup_snapshots)
      (fun () ->
        Raw_window.rwindow_inject_drag (Internal.window_raw_rid window) ~x:(x) ~y:(y) (inside)
    )

let inject_drag_end window operation =
  if not ((Internal.is_valid_window window)) then false
  else
    let () = Internal.note_window_raw (Internal.window_raw_rid window) in
    let __popup_snapshots = Internal.snapshot_popups_of_window window in
    Fun.protect
      ~finally:(fun () -> Internal.finish_popup_snapshots __popup_snapshots)
      (fun () ->
        Raw_window.rwindow_inject_drag_end (Internal.window_raw_rid window) (Types.Drag_operation.to_int operation)
    )

let inject_back window =
  if not ((Internal.is_valid_window window)) then false
  else
    let () = Internal.note_window_raw (Internal.window_raw_rid window) in
    let __popup_snapshots = Internal.snapshot_popups_of_window window in
    Fun.protect
      ~finally:(fun () -> Internal.finish_popup_snapshots __popup_snapshots)
      (fun () ->
        Raw_window.rwindow_inject_back (Internal.window_raw_rid window)
    )

let is_key_down window key =
  if not ((Internal.is_valid_window window)) then false
  else
    let () = Internal.note_window_raw (Internal.window_raw_rid window) in
    Raw_window.rwindow_is_key_down (Internal.window_raw_rid window) (Types.Key.to_int key)

let is_mouse_button_down window button =
  if not ((Internal.is_valid_window window)) then false
  else
    let () = Internal.note_window_raw (Internal.window_raw_rid window) in
    Raw_window.rwindow_is_mouse_button_down (Internal.window_raw_rid window) (Types.Mouse_button.to_int button)

let get_modifiers window =
  if not ((Internal.is_valid_window window)) then Types.Modifier.of_int 0
  else
    let () = Internal.note_window_raw (Internal.window_raw_rid window) in
    let raw_value = Raw_window.rwindow_get_modifiers (Internal.window_raw_rid window) in
    Types.Modifier.of_int raw_value

let is_mouse_inside window =
  if not ((Internal.is_valid_window window)) then false
  else
    let () = Internal.note_window_raw (Internal.window_raw_rid window) in
    Raw_window.rwindow_is_mouse_inside (Internal.window_raw_rid window)

let wants_text_input window =
  if not ((Internal.is_valid_window window)) then false
  else
    let () = Internal.note_window_raw (Internal.window_raw_rid window) in
    Raw_window.rwindow_wants_text_input (Internal.window_raw_rid window)

let get_text_input_text window =
  if not ((Internal.is_valid_window window)) then None
  else
    let () = Internal.note_window_raw (Internal.window_raw_rid window) in
    Raw_window.rwindow_get_text_input_text (Internal.window_raw_rid window)

let get_text_input_selection window =
  if not ((Internal.is_valid_window window)) then (false, 0, 0)
  else
    let () = Internal.note_window_raw (Internal.window_raw_rid window) in
    Raw_window.rwindow_get_text_input_selection (Internal.window_raw_rid window)

let set_text_input_selection window ~start ~end_ =
  if not ((Internal.is_valid_window window)) then false
  else
    let () = Internal.note_window_raw (Internal.window_raw_rid window) in
    Raw_window.rwindow_set_text_input_selection (Internal.window_raw_rid window) ~start:(start) ~end_:(end_)

let replace_text_input window ~start ~end_ text =
  if not ((Internal.is_valid_window window)) then false
  else
    let () = Internal.note_window_raw (Internal.window_raw_rid window) in
    Raw_window.rwindow_replace_text_input (Internal.window_raw_rid window) ~start:(start) ~end_:(end_) (text)

let get_text_composition window =
  if not ((Internal.is_valid_window window)) then (None, 0, 0)
  else
    let () = Internal.note_window_raw (Internal.window_raw_rid window) in
    Raw_window.rwindow_get_text_composition (Internal.window_raw_rid window)

let has_popup window =
  if not ((Internal.is_valid_window window)) then false
  else
    let () = Internal.note_window_raw (Internal.window_raw_rid window) in
    Raw_window.rwindow_has_popup (Internal.window_raw_rid window)

let get_text_input_rect window =
  if not ((Internal.is_valid_window window)) then (false, 0, 0, 0, 0)
  else
    let () = Internal.note_window_raw (Internal.window_raw_rid window) in
    Raw_window.rwindow_get_text_input_rect (Internal.window_raw_rid window)

let get_popup_count window =
  if not ((Internal.is_valid_window window)) then 0
  else
    let () = Internal.note_window_raw (Internal.window_raw_rid window) in
    Raw_window.rwindow_get_popup_count (Internal.window_raw_rid window)

let get_popup window index =
  if not ((Internal.is_valid_window window)) then None
  else
    let () = Internal.note_window_raw (Internal.window_raw_rid window) in
    let rid = Raw_window.rwindow_get_popup (Internal.window_raw_rid window) (index) in
    if Internal.is_valid_rid rid then
      Some (Internal.widget_of_rid rid)
    else None

let set_tab_navigation window enabled =
  if not ((Internal.is_valid_window window)) then ()
  else
    let () = Internal.note_window_raw (Internal.window_raw_rid window) in
    Raw_window.rwindow_set_tab_navigation (Internal.window_raw_rid window) (enabled)

let drag_begin source ~type_ ~data ~label =
  if not ((Internal.is_valid_widget source)) then false
  else
    Raw_window.rdrag_begin (Internal.widget_raw_rid source) ~type_:(type_) ~data:(data) ~label:(label)

let drag_is_active window =
  if not ((Internal.is_valid_window window)) then false
  else
    let () = Internal.note_window_raw (Internal.window_raw_rid window) in
    Raw_window.rdrag_is_active (Internal.window_raw_rid window)

let drag_get_type window =
  if not ((Internal.is_valid_window window)) then None
  else
    let () = Internal.note_window_raw (Internal.window_raw_rid window) in
    Raw_window.rdrag_get_type (Internal.window_raw_rid window)

let drag_get_data window =
  if not ((Internal.is_valid_window window)) then None
  else
    let () = Internal.note_window_raw (Internal.window_raw_rid window) in
    Raw_window.rdrag_get_data (Internal.window_raw_rid window)

let drag_cancel window =
  if not ((Internal.is_valid_window window)) then ()
  else
    let () = Internal.note_window_raw (Internal.window_raw_rid window) in
    Raw_window.rdrag_cancel (Internal.window_raw_rid window)

let drag_external_supported () =
  Raw_window.rdrag_external_supported ()

let drag_external_is_active () =
  Raw_window.rdrag_external_is_active ()

let register_shortcut window ~key ~modifiers action =
  if not ((Internal.is_valid_window window)) then ()
  else
    let () = Internal.note_window_raw (Internal.window_raw_rid window) in
    Raw_window.rwindow_register_shortcut (Internal.window_raw_rid window) ~key:(Types.Key.to_int key) ~modifiers:(Types.Modifier.to_int modifiers) (action)

let unregister_shortcut window ~key ~modifiers =
  if not ((Internal.is_valid_window window)) then ()
  else
    let () = Internal.note_window_raw (Internal.window_raw_rid window) in
    Raw_window.rwindow_unregister_shortcut (Internal.window_raw_rid window) ~key:(Types.Key.to_int key) ~modifiers:(Types.Modifier.to_int modifiers)

let app_set_id id =
  Raw_window.rapp_set_id (id)

let app_get_id () =
  Raw_window.rapp_get_id ()

let set_remember window key =
  if not ((Internal.is_valid_window window)) then ()
  else
    let () = Internal.note_window_raw (Internal.window_raw_rid window) in
    Raw_window.rwindow_set_remember (Internal.window_raw_rid window) (key)

let get_remember window =
  if not ((Internal.is_valid_window window)) then None
  else
    let () = Internal.note_window_raw (Internal.window_raw_rid window) in
    Raw_window.rwindow_get_remember (Internal.window_raw_rid window)

let save_state window =
  if not ((Internal.is_valid_window window)) then false
  else
    let () = Internal.note_window_raw (Internal.window_raw_rid window) in
    Raw_window.rwindow_save_state (Internal.window_raw_rid window)

let restore_state window =
  if not ((Internal.is_valid_window window)) then false
  else
    let () = Internal.note_window_raw (Internal.window_raw_rid window) in
    Raw_window.rwindow_restore_state (Internal.window_raw_rid window)

let widget_set_remember widget mode =
  if not ((Internal.is_valid_widget widget)) then ()
  else
    Raw_window.rwidget_set_remember (Internal.widget_raw_rid widget) (Types.Remember.to_int mode)

let widget_get_remember widget =
  if not ((Internal.is_valid_widget widget)) then Types.Remember.of_int 0
  else
    let raw_value = Raw_window.rwidget_get_remember (Internal.widget_raw_rid widget) in
    Types.Remember.of_int raw_value

let state_set_string key value =
  Raw_window.rstate_set_string (key) (value)

let state_get_string key fallback =
  Raw_window.rstate_get_string (key) (fallback)

let state_clear () =
  Raw_window.rstate_clear ()

let state_save () =
  Raw_window.rstate_save ()

let state_set_path path =
  Raw_window.rstate_set_path (path)

let state_get_path () =
  Raw_window.rstate_get_path ()

let state_set_save_delay seconds =
  Raw_window.rstate_set_save_delay (seconds)
