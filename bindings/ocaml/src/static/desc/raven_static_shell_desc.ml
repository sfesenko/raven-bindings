(* Generated from the C headers by tools/bindgen (Raven 0.3): do not edit. *)
[@@@warning "-33"]

open Ctypes
open Raven_common.Types

module Chunk1 (F : Ctypes.FOREIGN) = struct
  open F
  let rheader_bar_create = foreign "Rheader_bar_create" (string_opt @-> returning (rid))
  let rheader_bar_set_title = foreign "Rheader_bar_set_title" (rid @-> string_opt @-> returning (void))
  let rheader_bar_set_buttons = foreign "Rheader_bar_set_buttons" (rid @-> Raven_common.Helpers.bits_typ @-> returning (void))
  let rheader_bar_set_button_side = foreign "Rheader_bar_set_button_side" (rid @-> int @-> returning (void))
  let rheader_bar_set_title_align = foreign "Rheader_bar_set_title_align" (rid @-> int @-> returning (void))
  let rheader_bar_set_title_notch = foreign "Rheader_bar_set_title_notch" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rheader_bar_set_background = foreign "Rheader_bar_set_background" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rdock_area_create = foreign "Rdock_area_create" (void @-> returning (rid))
  let rdock_area_add_panel = foreign "Rdock_area_add_panel" (rid @-> rid @-> string @-> int @-> rid @-> float @-> returning (void))
  let rdock_area_move_panel = foreign "Rdock_area_move_panel" (rid @-> rid @-> int @-> rid @-> float @-> returning (void))
  let rdock_area_close_panel = foreign "Rdock_area_close_panel" (rid @-> rid @-> returning (void))
  let rdock_area_set_panel_title = foreign "Rdock_area_set_panel_title" (rid @-> rid @-> string @-> returning (void))
  let rdock_area_set_panel_icon = foreign "Rdock_area_set_panel_icon" (rid @-> rid @-> rid @-> float @-> float @-> float @-> float @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rdock_area_set_panel_closable = foreign "Rdock_area_set_panel_closable" (rid @-> rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rdock_area_hide_panel = foreign "Rdock_area_hide_panel" (rid @-> rid @-> returning (void))
  let rdock_area_open_panel = foreign "Rdock_area_open_panel" (rid @-> rid @-> returning (void))
end

module Chunk2 (F : Ctypes.FOREIGN) = struct
  open F
  let rdock_area_is_panel_open = foreign "Rdock_area_is_panel_open" (rid @-> rid @-> returning (Raven_common.Helpers.bool_typ))
  let rdock_area_set_close_hides = foreign "Rdock_area_set_close_hides" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rdock_area_show_panel = foreign "Rdock_area_show_panel" (rid @-> rid @-> returning (void))
  let rdock_area_is_panel_shown = foreign "Rdock_area_is_panel_shown" (rid @-> rid @-> returning (Raven_common.Helpers.bool_typ))
  let rdock_area_set_movable = foreign "Rdock_area_set_movable" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rdock_area_save_layout = foreign "Rdock_area_save_layout" (rid @-> returning (string_opt))
  let rdock_area_load_layout = foreign "Rdock_area_load_layout" (rid @-> string @-> returning (Raven_common.Helpers.bool_typ))
  let rdock_area_set_close_callback = foreign "Rdock_area_set_close_callback" (rid @-> r_dock_close_callback @-> ptr void @-> returning (void))
  let rdock_area_set_tearable = foreign "Rdock_area_set_tearable" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rdock_area_is_tearable = foreign "Rdock_area_is_tearable" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rdock_area_set_float_mode = foreign "Rdock_area_set_float_mode" (rid @-> int @-> returning (void))
  let rdock_area_set_float_window = foreign "Rdock_area_set_float_window" (rid @-> Raven_common.Helpers.bits_typ @-> r_dock_float_window_callback @-> ptr void @-> returning (void))
  let rdock_area_float_panel = foreign "Rdock_area_float_panel" (rid @-> rid @-> int @-> int @-> returning (rid))
  let rdock_area_dock_panel = foreign "Rdock_area_dock_panel" (rid @-> rid @-> returning (void))
  let rdock_area_get_panel_window = foreign "Rdock_area_get_panel_window" (rid @-> rid @-> returning (rid))
  let rdock_area_set_changed_callback = foreign "Rdock_area_set_changed_callback" (rid @-> r_dock_changed_callback @-> ptr void @-> returning (void))
end

module Chunk3 (F : Ctypes.FOREIGN) = struct
  open F
  let risland_create = foreign "Risland_create" (void @-> returning (rid))
  let risland_set_expanded = foreign "Risland_set_expanded" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let risland_is_expanded = foreign "Risland_is_expanded" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let risland_expand_for = foreign "Risland_expand_for" (rid @-> double @-> returning (void))
  let risland_set_expand_on_hover = foreign "Risland_set_expand_on_hover" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let risland_set_expand_on_click = foreign "Risland_set_expand_on_click" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let risland_set_attached = foreign "Risland_set_attached" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let risland_set_notch = foreign "Risland_set_notch" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let risland_get_notch = foreign "Risland_get_notch" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let risland_is_in_notch = foreign "Risland_is_in_notch" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let risland_set_changed_callback = foreign "Risland_set_changed_callback" (rid @-> r_island_changed_callback @-> ptr void @-> returning (void))
  let rwindow_set_island = foreign "Rwindow_set_island" (rid @-> rid @-> returning (void))
  let rwindow_get_island = foreign "Rwindow_get_island" (rid @-> returning (rid))
  let rwindow_set_taskbar_progress = foreign "Rwindow_set_taskbar_progress" (rid @-> int @-> float @-> returning (Raven_common.Helpers.bool_typ))
  let rwindow_request_attention = foreign "Rwindow_request_attention" (rid @-> Raven_common.Helpers.bool_typ @-> returning (Raven_common.Helpers.bool_typ))
  let rtaskbar_set_badge = foreign "Rtaskbar_set_badge" (string_opt @-> returning (Raven_common.Helpers.bool_typ))
end

module Chunk4 (F : Ctypes.FOREIGN) = struct
  open F
  let rtaskbar_set_menu = foreign "Rtaskbar_set_menu" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rtaskbar_set_jump_list = foreign "Rtaskbar_set_jump_list" (ptr r_jump_task @-> int @-> returning (Raven_common.Helpers.bool_typ))
  let rtray_is_supported = foreign "Rtray_is_supported" (void @-> returning (Raven_common.Helpers.bool_typ))
  let rtray_create = foreign "Rtray_create" (void @-> returning (rid))
  let rtray_destroy = foreign "Rtray_destroy" (rid @-> returning (void))
  let rtray_is_valid = foreign "Rtray_is_valid" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rtray_set_icon = foreign "Rtray_set_icon" (rid @-> ptr uint8_t @-> int @-> int @-> returning (void))
  let rtray_set_tooltip = foreign "Rtray_set_tooltip" (rid @-> string @-> returning (void))
  let rtray_set_menu = foreign "Rtray_set_menu" (rid @-> rid @-> returning (void))
  let rtray_set_clicked_callback = foreign "Rtray_set_clicked_callback" (rid @-> r_tray_clicked_callback @-> ptr void @-> returning (void))
  let rtray_set_title = foreign "Rtray_set_title" (rid @-> string_opt @-> returning (void))
  let rtray_get_rect = foreign "Rtray_get_rect" (rid @-> ptr int @-> ptr int @-> ptr int @-> ptr int @-> returning (Raven_common.Helpers.bool_typ))
end

module Functions (F : Ctypes.FOREIGN) = struct
  module Part1 = Chunk1(F)
  include Part1
  module Part2 = Chunk2(F)
  include Part2
  module Part3 = Chunk3(F)
  include Part3
  module Part4 = Chunk4(F)
  include Part4
end
