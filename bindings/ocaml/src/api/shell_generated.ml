(* Generated from the C headers by tools/bindgen (Raven 0.3): do not edit. *)


let header_bar_create title =
  let rid = Raw_shell.rheader_bar_create (title) in
  if Internal.is_valid_rid rid then
    Ok (Internal.widget_of_rid rid)
  else Error (Error.last_or "Rheader_bar_create")

let header_bar_set_title bar title =
  Raw_shell.rheader_bar_set_title (Internal.widget_to_rid bar) (title)

let header_bar_set_buttons bar buttons =
  Raw_shell.rheader_bar_set_buttons (Internal.widget_to_rid bar) (Types.Header_buttons.to_int buttons)

let header_bar_set_button_side bar side =
  Raw_shell.rheader_bar_set_button_side (Internal.widget_to_rid bar) (Types.Rh_align.to_int side)

let header_bar_set_title_align bar align =
  Raw_shell.rheader_bar_set_title_align (Internal.widget_to_rid bar) (Types.Rh_align.to_int align)

let header_bar_set_title_notch bar notch =
  Raw_shell.rheader_bar_set_title_notch (Internal.widget_to_rid bar) (notch)

let header_bar_set_background bar enabled =
  Raw_shell.rheader_bar_set_background (Internal.widget_to_rid bar) (enabled)

let dock_area_create () =
  let rid = Raw_shell.rdock_area_create () in
  if Internal.is_valid_rid rid then
    Ok (Internal.widget_of_rid rid)
  else Error (Error.last_or "Rdock_area_create")

let dock_area_add_panel ~area ~panel title side relative size =
  Raw_shell.rdock_area_add_panel ~area:(Internal.widget_to_rid area) ~panel:(Internal.widget_to_rid panel) (title) (Types.Dock_side.to_int side) ((match relative with None -> Raven_common.Types.r_invalid_id | Some value -> Internal.widget_to_rid value)) (size)

let dock_area_move_panel ~area ~panel side relative size =
  Raw_shell.rdock_area_move_panel ~area:(Internal.widget_to_rid area) ~panel:(Internal.widget_to_rid panel) (Types.Dock_side.to_int side) ((match relative with None -> Raven_common.Types.r_invalid_id | Some value -> Internal.widget_to_rid value)) (size)

let dock_area_close_panel ~area ~panel =
  Raw_shell.rdock_area_close_panel ~area:(Internal.widget_to_rid area) ~panel:(Internal.widget_to_rid panel)

let dock_area_set_panel_title ~area ~panel title =
  Raw_shell.rdock_area_set_panel_title ~area:(Internal.widget_to_rid area) ~panel:(Internal.widget_to_rid panel) (title)

let dock_area_set_panel_icon ~area ~panel ~texture ~u0 ~v0 ~u1 ~v1 tint =
  Raw_shell.rdock_area_set_panel_icon ~area:(Internal.widget_to_rid area) ~panel:(Internal.widget_to_rid panel) ~texture:((match texture with None -> Raven_common.Types.r_invalid_id | Some value -> Internal.texture_to_rid value)) ~u0:(u0) ~v0:(v0) ~u1:(u1) ~v1:(v1) (tint)

let dock_area_set_panel_closable ~area ~panel closable =
  Raw_shell.rdock_area_set_panel_closable ~area:(Internal.widget_to_rid area) ~panel:(Internal.widget_to_rid panel) (closable)

let dock_area_hide_panel ~area ~panel =
  Raw_shell.rdock_area_hide_panel ~area:(Internal.widget_to_rid area) ~panel:(Internal.widget_to_rid panel)

let dock_area_open_panel ~area ~panel =
  Raw_shell.rdock_area_open_panel ~area:(Internal.widget_to_rid area) ~panel:(Internal.widget_to_rid panel)

let dock_area_is_panel_open ~area ~panel =
  Raw_shell.rdock_area_is_panel_open ~area:(Internal.widget_to_rid area) ~panel:(Internal.widget_to_rid panel)

let dock_area_set_close_hides area hides =
  Raw_shell.rdock_area_set_close_hides (Internal.widget_to_rid area) (hides)

let dock_area_show_panel ~area ~panel =
  Raw_shell.rdock_area_show_panel ~area:(Internal.widget_to_rid area) ~panel:(Internal.widget_to_rid panel)

let dock_area_is_panel_shown ~area ~panel =
  Raw_shell.rdock_area_is_panel_shown ~area:(Internal.widget_to_rid area) ~panel:(Internal.widget_to_rid panel)

let dock_area_set_movable area movable =
  Raw_shell.rdock_area_set_movable (Internal.widget_to_rid area) (movable)

let dock_area_save_layout area =
  Raw_shell.rdock_area_save_layout (Internal.widget_to_rid area)

let dock_area_load_layout area layout =
  Raw_shell.rdock_area_load_layout (Internal.widget_to_rid area) (layout)

let dock_area_set_tearable area tearable =
  Raw_shell.rdock_area_set_tearable (Internal.widget_to_rid area) (tearable)

let dock_area_is_tearable area =
  Raw_shell.rdock_area_is_tearable (Internal.widget_to_rid area)

let dock_area_set_float_mode area mode =
  Raw_shell.rdock_area_set_float_mode (Internal.widget_to_rid area) (Types.Dock_float_mode.to_int mode)

let dock_area_float_panel ~area ~panel ~x ~y =
  let rid = Raw_shell.rdock_area_float_panel ~area:(Internal.widget_to_rid area) ~panel:(Internal.widget_to_rid panel) ~x:(x) ~y:(y) in
  if Internal.is_valid_rid rid then
    Ok (Internal.window_of_rid rid)
  else Error (Error.last_or "Rdock_area_float_panel")

let dock_area_dock_panel ~area ~panel =
  Raw_shell.rdock_area_dock_panel ~area:(Internal.widget_to_rid area) ~panel:(Internal.widget_to_rid panel)

let dock_area_get_panel_window ~area ~panel =
  let rid = Raw_shell.rdock_area_get_panel_window ~area:(Internal.widget_to_rid area) ~panel:(Internal.widget_to_rid panel) in
  if Internal.is_valid_rid rid then
    Some (Internal.window_of_rid rid)
  else None

let island_create () =
  let rid = Raw_shell.risland_create () in
  if Internal.is_valid_rid rid then
    Ok (Internal.widget_of_rid rid)
  else Error (Error.last_or "Risland_create")

let island_set_expanded island expanded =
  Raw_shell.risland_set_expanded (Internal.widget_to_rid island) (expanded)

let island_is_expanded island =
  Raw_shell.risland_is_expanded (Internal.widget_to_rid island)

let island_expand_for island seconds =
  Raw_shell.risland_expand_for (Internal.widget_to_rid island) (seconds)

let island_set_expand_on_hover island enabled =
  Raw_shell.risland_set_expand_on_hover (Internal.widget_to_rid island) (enabled)

let island_set_expand_on_click island enabled =
  Raw_shell.risland_set_expand_on_click (Internal.widget_to_rid island) (enabled)

let island_set_attached island attached =
  Raw_shell.risland_set_attached (Internal.widget_to_rid island) (attached)

let island_set_notch island enabled =
  Raw_shell.risland_set_notch (Internal.widget_to_rid island) (enabled)

let island_get_notch island =
  Raw_shell.risland_get_notch (Internal.widget_to_rid island)

let island_is_in_notch island =
  Raw_shell.risland_is_in_notch (Internal.widget_to_rid island)

let window_set_island ~window ~widget =
  Raw_shell.rwindow_set_island ~window:(Internal.window_to_rid window) ~widget:((match widget with None -> Raven_common.Types.r_invalid_id | Some value -> Internal.widget_to_rid value))

let window_get_island window =
  let rid = Raw_shell.rwindow_get_island (Internal.window_to_rid window) in
  if Internal.is_valid_rid rid then
    Some (Internal.widget_of_rid rid)
  else None

let window_set_taskbar_progress window state value =
  Raw_shell.rwindow_set_taskbar_progress (Internal.window_to_rid window) (Types.Taskbar_progress.to_int state) (value)

let window_request_attention window critical =
  Raw_shell.rwindow_request_attention (Internal.window_to_rid window) (critical)

let taskbar_set_badge text =
  Raw_shell.rtaskbar_set_badge (text)

let taskbar_set_menu menu =
  Raw_shell.rtaskbar_set_menu ((match menu with None -> Raven_common.Types.r_invalid_id | Some value -> Internal.widget_to_rid value))

let tray_is_supported () =
  Raw_shell.rtray_is_supported ()

let tray_create () =
  let rid = Raw_shell.rtray_create () in
  if Internal.is_valid_rid rid then
    Ok (Internal.resource_of_rid rid)
  else Error (Error.last_or "Rtray_create")

let tray_destroy tray =
  Raw_shell.rtray_destroy (Internal.resource_to_rid tray)

let tray_is_valid tray =
  Raw_shell.rtray_is_valid (Internal.resource_to_rid tray)

let tray_set_tooltip tray text =
  Raw_shell.rtray_set_tooltip (Internal.resource_to_rid tray) (text)

let tray_set_menu ~tray ~menu =
  Raw_shell.rtray_set_menu ~tray:(Internal.resource_to_rid tray) ~menu:((match menu with None -> Raven_common.Types.r_invalid_id | Some value -> Internal.widget_to_rid value))

let tray_set_title tray text =
  Raw_shell.rtray_set_title (Internal.resource_to_rid tray) (text)

let tray_get_rect tray =
  Raw_shell.rtray_get_rect (Internal.resource_to_rid tray)
