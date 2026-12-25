(* Generated from the C headers by tools/bindgen (Raven 0.3): do not edit. *)
[@@@warning "-33"]

open Ctypes
open Raven_common.Types

(* The C calls, with the C shape: the public values below wrap them. *)
module Raw = struct
  let rheader_bar_create = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rheader_bar_create" (string_opt @-> returning (rid))
  let rheader_bar_set_title = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rheader_bar_set_title" (rid @-> string_opt @-> returning (void))
  let rheader_bar_set_buttons = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rheader_bar_set_buttons" (rid @-> Raven_common.Helpers.bits_typ @-> returning (void))
  let rheader_bar_set_button_side = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rheader_bar_set_button_side" (rid @-> int @-> returning (void))
  let rheader_bar_set_title_align = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rheader_bar_set_title_align" (rid @-> int @-> returning (void))
  let rheader_bar_set_title_notch = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rheader_bar_set_title_notch" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rheader_bar_set_background = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rheader_bar_set_background" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rdock_area_create = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rdock_area_create" (void @-> returning (rid))
  let rdock_area_add_panel = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rdock_area_add_panel" (rid @-> rid @-> string @-> int @-> rid @-> float @-> returning (void))
  let rdock_area_move_panel = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rdock_area_move_panel" (rid @-> rid @-> int @-> rid @-> float @-> returning (void))
  let rdock_area_close_panel = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rdock_area_close_panel" (rid @-> rid @-> returning (void))
  let rdock_area_set_panel_title = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rdock_area_set_panel_title" (rid @-> rid @-> string @-> returning (void))
  let rdock_area_set_panel_icon = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rdock_area_set_panel_icon" (rid @-> rid @-> rid @-> float @-> float @-> float @-> float @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rdock_area_set_panel_closable = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rdock_area_set_panel_closable" (rid @-> rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rdock_area_hide_panel = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rdock_area_hide_panel" (rid @-> rid @-> returning (void))
  let rdock_area_open_panel = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rdock_area_open_panel" (rid @-> rid @-> returning (void))
  let rdock_area_is_panel_open = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rdock_area_is_panel_open" (rid @-> rid @-> returning (Raven_common.Helpers.bool_typ))
  let rdock_area_set_close_hides = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rdock_area_set_close_hides" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rdock_area_show_panel = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rdock_area_show_panel" (rid @-> rid @-> returning (void))
  let rdock_area_is_panel_shown = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rdock_area_is_panel_shown" (rid @-> rid @-> returning (Raven_common.Helpers.bool_typ))
  let rdock_area_set_movable = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rdock_area_set_movable" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rdock_area_save_layout = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rdock_area_save_layout" (rid @-> returning (string_opt))
  let rdock_area_load_layout = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rdock_area_load_layout" (rid @-> string @-> returning (Raven_common.Helpers.bool_typ))
  let rdock_area_set_close_callback = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rdock_area_set_close_callback" (rid @-> r_dock_close_callback @-> ptr void @-> returning (void))
  let rdock_area_set_tearable = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rdock_area_set_tearable" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rdock_area_is_tearable = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rdock_area_is_tearable" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rdock_area_set_float_mode = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rdock_area_set_float_mode" (rid @-> int @-> returning (void))
  let rdock_area_set_float_window = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rdock_area_set_float_window" (rid @-> Raven_common.Helpers.bits_typ @-> r_dock_float_window_callback @-> ptr void @-> returning (void))
  let rdock_area_float_panel = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rdock_area_float_panel" (rid @-> rid @-> int @-> int @-> returning (rid))
  let rdock_area_dock_panel = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rdock_area_dock_panel" (rid @-> rid @-> returning (void))
  let rdock_area_get_panel_window = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rdock_area_get_panel_window" (rid @-> rid @-> returning (rid))
  let rdock_area_set_changed_callback = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rdock_area_set_changed_callback" (rid @-> r_dock_changed_callback @-> ptr void @-> returning (void))
  let risland_create = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Risland_create" (void @-> returning (rid))
  let risland_set_expanded = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Risland_set_expanded" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let risland_is_expanded = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Risland_is_expanded" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let risland_expand_for = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Risland_expand_for" (rid @-> double @-> returning (void))
  let risland_set_expand_on_hover = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Risland_set_expand_on_hover" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let risland_set_expand_on_click = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Risland_set_expand_on_click" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let risland_set_attached = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Risland_set_attached" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let risland_set_notch = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Risland_set_notch" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let risland_get_notch = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Risland_get_notch" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let risland_is_in_notch = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Risland_is_in_notch" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let risland_set_changed_callback = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Risland_set_changed_callback" (rid @-> r_island_changed_callback @-> ptr void @-> returning (void))
  let rwindow_set_island = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwindow_set_island" (rid @-> rid @-> returning (void))
  let rwindow_get_island = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwindow_get_island" (rid @-> returning (rid))
  let rwindow_set_taskbar_progress = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwindow_set_taskbar_progress" (rid @-> int @-> float @-> returning (Raven_common.Helpers.bool_typ))
  let rwindow_request_attention = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwindow_request_attention" (rid @-> Raven_common.Helpers.bool_typ @-> returning (Raven_common.Helpers.bool_typ))
  let rtaskbar_set_badge = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtaskbar_set_badge" (string_opt @-> returning (Raven_common.Helpers.bool_typ))
  let rtaskbar_set_menu = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtaskbar_set_menu" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rtaskbar_set_jump_list = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtaskbar_set_jump_list" (ptr r_jump_task @-> int @-> returning (Raven_common.Helpers.bool_typ))
  let rtray_is_supported = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtray_is_supported" (void @-> returning (Raven_common.Helpers.bool_typ))
  let rtray_create = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtray_create" (void @-> returning (rid))
  let rtray_destroy = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtray_destroy" (rid @-> returning (void))
  let rtray_is_valid = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtray_is_valid" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rtray_set_icon = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtray_set_icon" (rid @-> ptr uint8_t @-> int @-> int @-> returning (void))
  let rtray_set_tooltip = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtray_set_tooltip" (rid @-> string @-> returning (void))
  let rtray_set_menu = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtray_set_menu" (rid @-> rid @-> returning (void))
  let rtray_set_clicked_callback = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtray_set_clicked_callback" (rid @-> r_tray_clicked_callback @-> ptr void @-> returning (void))
  let rtray_set_title = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtray_set_title" (rid @-> string_opt @-> returning (void))
  let rtray_get_rect = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtray_get_rect" (rid @-> ptr int @-> ptr int @-> ptr int @-> ptr int @-> returning (Raven_common.Helpers.bool_typ))
end

include Raw

let rdock_area_add_panel ~area ~panel title side relative size =
  Raw.rdock_area_add_panel area panel title side relative size

let rdock_area_move_panel ~area ~panel side relative size =
  Raw.rdock_area_move_panel area panel side relative size

let rdock_area_close_panel ~area ~panel =
  Raw.rdock_area_close_panel area panel

let rdock_area_set_panel_title ~area ~panel title =
  Raw.rdock_area_set_panel_title area panel title

let rdock_area_set_panel_icon ~area ~panel ~texture ~u0 ~v0 ~u1 ~v1 tint =
  Raw.rdock_area_set_panel_icon area panel texture u0 v0 u1 v1 tint

let rdock_area_set_panel_closable ~area ~panel closable =
  Raw.rdock_area_set_panel_closable area panel closable

let rdock_area_hide_panel ~area ~panel =
  Raw.rdock_area_hide_panel area panel

let rdock_area_open_panel ~area ~panel =
  Raw.rdock_area_open_panel area panel

let rdock_area_is_panel_open ~area ~panel =
  Raw.rdock_area_is_panel_open area panel

let rdock_area_show_panel ~area ~panel =
  Raw.rdock_area_show_panel area panel

let rdock_area_is_panel_shown ~area ~panel =
  Raw.rdock_area_is_panel_shown area panel

let rdock_area_save_layout area =
  let result = Raw.rdock_area_save_layout area in
  Raven_common.Helpers.text_of_opt result

let rdock_area_float_panel ~area ~panel ~x ~y =
  Raw.rdock_area_float_panel area panel x y

let rdock_area_dock_panel ~area ~panel =
  Raw.rdock_area_dock_panel area panel

let rdock_area_get_panel_window ~area ~panel =
  Raw.rdock_area_get_panel_window area panel

let rwindow_set_island ~window ~widget =
  Raw.rwindow_set_island window widget

let rtray_set_icon tray rgba ~width ~height =
  Raw.rtray_set_icon tray rgba width height

let rtray_set_menu ~tray ~menu =
  Raw.rtray_set_menu tray menu

let rtray_get_rect tray =
  let x_out = allocate int (0) in
  let y_out = allocate int (0) in
  let width_out = allocate int (0) in
  let height_out = allocate int (0) in
  let result = Raw.rtray_get_rect tray x_out y_out width_out height_out in
  (result, !@x_out, !@y_out, !@width_out, !@height_out)
