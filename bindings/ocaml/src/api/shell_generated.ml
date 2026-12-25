(* Generated from the C headers by tools/bindgen (Raven 0.3): do not edit. *)


let header_bar_create title =
  let rid = Raw_shell.rheader_bar_create (title) in
  if Internal.is_valid_rid rid then
    Ok (Internal.widget_of_rid rid)
  else Error (Error.last_or "Rheader_bar_create")

let header_bar_set_title bar title =
  if not ((Internal.is_valid_widget bar)) then ()
  else
    Raw_shell.rheader_bar_set_title (Internal.widget_raw_rid bar) (title)

let header_bar_set_buttons bar buttons =
  if not ((Internal.is_valid_widget bar)) then ()
  else
    Raw_shell.rheader_bar_set_buttons (Internal.widget_raw_rid bar) (Types.Header_buttons.to_int buttons)

let header_bar_set_button_side bar side =
  if not ((Internal.is_valid_widget bar)) then ()
  else
    Raw_shell.rheader_bar_set_button_side (Internal.widget_raw_rid bar) (Types.Rh_align.to_int side)

let header_bar_set_title_align bar align =
  if not ((Internal.is_valid_widget bar)) then ()
  else
    Raw_shell.rheader_bar_set_title_align (Internal.widget_raw_rid bar) (Types.Rh_align.to_int align)

let header_bar_set_title_notch bar notch =
  if not ((Internal.is_valid_widget bar)) then ()
  else
    Raw_shell.rheader_bar_set_title_notch (Internal.widget_raw_rid bar) (notch)

let header_bar_set_background bar enabled =
  if not ((Internal.is_valid_widget bar)) then ()
  else
    Raw_shell.rheader_bar_set_background (Internal.widget_raw_rid bar) (enabled)

let dock_area_create () =
  let rid = Raw_shell.rdock_area_create () in
  if Internal.is_valid_rid rid then
    Ok (Internal.widget_of_rid rid)
  else Error (Error.last_or "Rdock_area_create")

let dock_area_add_panel ~area ~panel title side relative size =
  if not ((Internal.is_valid_widget area) && (Internal.is_valid_widget panel) && ((match relative with None -> true | Some value -> Internal.is_valid_widget value))) then ()
  else
    Raw_shell.rdock_area_add_panel ~area:(Internal.widget_raw_rid area) ~panel:(Internal.widget_raw_rid panel) (title) (Types.Dock_side.to_int side) ((match relative with None -> Raven_common.Types.r_invalid_id | Some value -> Internal.widget_raw_rid value)) (size)

let dock_area_move_panel ~area ~panel side relative size =
  if not ((Internal.is_valid_widget area) && (Internal.is_valid_widget panel) && ((match relative with None -> true | Some value -> Internal.is_valid_widget value))) then ()
  else
    Raw_shell.rdock_area_move_panel ~area:(Internal.widget_raw_rid area) ~panel:(Internal.widget_raw_rid panel) (Types.Dock_side.to_int side) ((match relative with None -> Raven_common.Types.r_invalid_id | Some value -> Internal.widget_raw_rid value)) (size)

let dock_area_close_panel ~area ~panel =
  if not ((Internal.is_valid_widget area) && (Internal.is_valid_widget panel)) then ()
  else
    Internal.dock_area_close_panel ~area ~panel

let dock_area_set_panel_title ~area ~panel title =
  if not ((Internal.is_valid_widget area) && (Internal.is_valid_widget panel)) then ()
  else
    Raw_shell.rdock_area_set_panel_title ~area:(Internal.widget_raw_rid area) ~panel:(Internal.widget_raw_rid panel) (title)

let dock_area_set_panel_icon ~area ~panel ~texture ~u0 ~v0 ~u1 ~v1 tint =
  if not ((Internal.is_valid_widget area) && (Internal.is_valid_widget panel) && ((match texture with None -> true | Some value -> Internal.is_valid_texture value))) then ()
  else
    Raw_shell.rdock_area_set_panel_icon ~area:(Internal.widget_raw_rid area) ~panel:(Internal.widget_raw_rid panel) ~texture:((match texture with None -> Raven_common.Types.r_invalid_id | Some value -> Internal.texture_raw_rid value)) ~u0:(u0) ~v0:(v0) ~u1:(u1) ~v1:(v1) (tint)

let dock_area_set_panel_closable ~area ~panel closable =
  if not ((Internal.is_valid_widget area) && (Internal.is_valid_widget panel)) then ()
  else
    Raw_shell.rdock_area_set_panel_closable ~area:(Internal.widget_raw_rid area) ~panel:(Internal.widget_raw_rid panel) (closable)

let dock_area_hide_panel ~area ~panel =
  if not ((Internal.is_valid_widget area) && (Internal.is_valid_widget panel)) then ()
  else
    Raw_shell.rdock_area_hide_panel ~area:(Internal.widget_raw_rid area) ~panel:(Internal.widget_raw_rid panel)

let dock_area_open_panel ~area ~panel =
  if not ((Internal.is_valid_widget area) && (Internal.is_valid_widget panel)) then ()
  else
    Raw_shell.rdock_area_open_panel ~area:(Internal.widget_raw_rid area) ~panel:(Internal.widget_raw_rid panel)

let dock_area_is_panel_open ~area ~panel =
  if not ((Internal.is_valid_widget area) && (Internal.is_valid_widget panel)) then false
  else
    Raw_shell.rdock_area_is_panel_open ~area:(Internal.widget_raw_rid area) ~panel:(Internal.widget_raw_rid panel)

let dock_area_set_close_hides area hides =
  if not ((Internal.is_valid_widget area)) then ()
  else
    Raw_shell.rdock_area_set_close_hides (Internal.widget_raw_rid area) (hides)

let dock_area_show_panel ~area ~panel =
  if not ((Internal.is_valid_widget area) && (Internal.is_valid_widget panel)) then ()
  else
    Raw_shell.rdock_area_show_panel ~area:(Internal.widget_raw_rid area) ~panel:(Internal.widget_raw_rid panel)

let dock_area_is_panel_shown ~area ~panel =
  if not ((Internal.is_valid_widget area) && (Internal.is_valid_widget panel)) then false
  else
    Raw_shell.rdock_area_is_panel_shown ~area:(Internal.widget_raw_rid area) ~panel:(Internal.widget_raw_rid panel)

let dock_area_set_movable area movable =
  if not ((Internal.is_valid_widget area)) then ()
  else
    Raw_shell.rdock_area_set_movable (Internal.widget_raw_rid area) (movable)

let dock_area_save_layout area =
  if not ((Internal.is_valid_widget area)) then ""
  else
    Raw_shell.rdock_area_save_layout (Internal.widget_raw_rid area)

let dock_area_load_layout area layout =
  if not ((Internal.is_valid_widget area)) then false
  else
    Raw_shell.rdock_area_load_layout (Internal.widget_raw_rid area) (layout)

let dock_area_set_tearable area tearable =
  if not ((Internal.is_valid_widget area)) then ()
  else
    Raw_shell.rdock_area_set_tearable (Internal.widget_raw_rid area) (tearable)

let dock_area_is_tearable area =
  if not ((Internal.is_valid_widget area)) then false
  else
    Raw_shell.rdock_area_is_tearable (Internal.widget_raw_rid area)

let dock_area_set_float_mode area mode =
  if not ((Internal.is_valid_widget area)) then ()
  else
    Raw_shell.rdock_area_set_float_mode (Internal.widget_raw_rid area) (Types.Dock_float_mode.to_int mode)

let dock_area_float_panel ~area ~panel ~x ~y =
  if not ((Internal.is_valid_widget area) && (Internal.is_valid_widget panel)) then Error (Error.invalid_handle "Rdock_area_float_panel")
  else
    let rid = Raw_shell.rdock_area_float_panel ~area:(Internal.widget_raw_rid area) ~panel:(Internal.widget_raw_rid panel) ~x:(x) ~y:(y) in
    if Internal.is_valid_rid rid then
      Ok (Internal.window_of_rid (Internal.track_window_rid rid))
    else Error (Error.last_or "Rdock_area_float_panel")

let dock_area_dock_panel ~area ~panel =
  if not ((Internal.is_valid_widget area) && (Internal.is_valid_widget panel)) then ()
  else
    Raw_shell.rdock_area_dock_panel ~area:(Internal.widget_raw_rid area) ~panel:(Internal.widget_raw_rid panel)

let dock_area_get_panel_window ~area ~panel =
  if not ((Internal.is_valid_widget area) && (Internal.is_valid_widget panel)) then None
  else
    let rid = Raw_shell.rdock_area_get_panel_window ~area:(Internal.widget_raw_rid area) ~panel:(Internal.widget_raw_rid panel) in
    if Internal.is_valid_rid rid then
      Some (Internal.window_of_rid (Internal.track_window_rid rid))
    else None

let island_create () =
  let rid = Raw_shell.risland_create () in
  if Internal.is_valid_rid rid then
    Ok (Internal.widget_of_rid rid)
  else Error (Error.last_or "Risland_create")

let island_set_expanded island expanded =
  if not ((Internal.is_valid_widget island)) then ()
  else
    Raw_shell.risland_set_expanded (Internal.widget_raw_rid island) (expanded)

let island_is_expanded island =
  if not ((Internal.is_valid_widget island)) then false
  else
    Raw_shell.risland_is_expanded (Internal.widget_raw_rid island)

let island_expand_for island seconds =
  if not ((Internal.is_valid_widget island)) then ()
  else
    Raw_shell.risland_expand_for (Internal.widget_raw_rid island) (seconds)

let island_set_expand_on_hover island enabled =
  if not ((Internal.is_valid_widget island)) then ()
  else
    Raw_shell.risland_set_expand_on_hover (Internal.widget_raw_rid island) (enabled)

let island_set_expand_on_click island enabled =
  if not ((Internal.is_valid_widget island)) then ()
  else
    Raw_shell.risland_set_expand_on_click (Internal.widget_raw_rid island) (enabled)

let island_set_attached island attached =
  if not ((Internal.is_valid_widget island)) then ()
  else
    Raw_shell.risland_set_attached (Internal.widget_raw_rid island) (attached)

let island_set_notch island enabled =
  if not ((Internal.is_valid_widget island)) then ()
  else
    Raw_shell.risland_set_notch (Internal.widget_raw_rid island) (enabled)

let island_get_notch island =
  if not ((Internal.is_valid_widget island)) then false
  else
    Raw_shell.risland_get_notch (Internal.widget_raw_rid island)

let island_is_in_notch island =
  if not ((Internal.is_valid_widget island)) then false
  else
    Raw_shell.risland_is_in_notch (Internal.widget_raw_rid island)

let window_set_island ~window ~widget =
  if not ((Internal.is_valid_window window) && ((match widget with None -> true | Some value -> Internal.is_valid_widget value))) then ()
  else
    let () = Internal.note_window_raw (Internal.window_raw_rid window) in
    Internal.set_window_island ~window ~widget

let window_get_island window =
  if not ((Internal.is_valid_window window)) then None
  else
    let () = Internal.note_window_raw (Internal.window_raw_rid window) in
    let rid = Raw_shell.rwindow_get_island (Internal.window_raw_rid window) in
    if Internal.is_valid_rid rid then
      Some (Internal.widget_of_rid rid)
    else None

let window_set_taskbar_progress window state value =
  if not ((Internal.is_valid_window window)) then false
  else
    let () = Internal.note_window_raw (Internal.window_raw_rid window) in
    Raw_shell.rwindow_set_taskbar_progress (Internal.window_raw_rid window) (Types.Taskbar_progress.to_int state) (value)

let window_request_attention window critical =
  if not ((Internal.is_valid_window window)) then false
  else
    let () = Internal.note_window_raw (Internal.window_raw_rid window) in
    Raw_shell.rwindow_request_attention (Internal.window_raw_rid window) (critical)

let taskbar_set_badge text =
  Raw_shell.rtaskbar_set_badge (text)

let taskbar_set_menu menu =
  if not (((match menu with None -> true | Some value -> Internal.is_valid_widget value))) then false
  else
    Raw_shell.rtaskbar_set_menu ((match menu with None -> Raven_common.Types.r_invalid_id | Some value -> Internal.widget_raw_rid value))

let tray_is_supported () =
  Raw_shell.rtray_is_supported ()

let tray_create () =
  let rid = Raw_shell.rtray_create () in
  if Internal.is_valid_rid rid then
    Ok (Internal.resource_of_rid rid)
  else Error (Error.last_or "Rtray_create")

let tray_destroy tray =
  if not ((Internal.is_valid_resource tray)) then ()
  else
    Internal.destroy_tray tray

let tray_is_valid tray =
  if not ((Internal.is_valid_resource tray)) then false
  else
    Raw_shell.rtray_is_valid (Internal.resource_raw_rid tray)

let tray_set_tooltip tray text =
  if not ((Internal.is_valid_resource tray)) then ()
  else
    Raw_shell.rtray_set_tooltip (Internal.resource_raw_rid tray) (text)

let tray_set_menu ~tray ~menu =
  if not ((Internal.is_valid_resource tray) && ((match menu with None -> true | Some value -> Internal.is_valid_widget value))) then ()
  else
    Raw_shell.rtray_set_menu ~tray:(Internal.resource_raw_rid tray) ~menu:((match menu with None -> Raven_common.Types.r_invalid_id | Some value -> Internal.widget_raw_rid value))

let tray_set_title tray text =
  if not ((Internal.is_valid_resource tray)) then ()
  else
    Raw_shell.rtray_set_title (Internal.resource_raw_rid tray) (text)

let tray_get_rect tray =
  if not ((Internal.is_valid_resource tray)) then (false, 0, 0, 0, 0)
  else
    Raw_shell.rtray_get_rect (Internal.resource_raw_rid tray)
