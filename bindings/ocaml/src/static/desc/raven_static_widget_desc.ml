(* Generated from the C headers by tools/bindgen (Raven 0.3): do not edit. *)
[@@@warning "-33"]

open Ctypes
open Raven_common.Types

module Chunk1 (F : Ctypes.FOREIGN) = struct
  open F
  let rwidget_create = foreign "Rwidget_create" (int @-> returning (rid))
  let rwidget_destroy = foreign "Rwidget_destroy" (rid @-> returning (void))
  let rwidget_is_valid = foreign "Rwidget_is_valid" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rwidget_get_type = foreign "Rwidget_get_type" (rid @-> returning (int))
  let rwidget_add_child = foreign "Rwidget_add_child" (rid @-> rid @-> returning (rid))
  let rwidget_insert_child = foreign "Rwidget_insert_child" (rid @-> rid @-> int @-> returning (rid))
  let rwidget_remove_child = foreign "Rwidget_remove_child" (rid @-> rid @-> returning (void))
  let rwidget_clear_children = foreign "Rwidget_clear_children" (rid @-> returning (void))
  let rwidget_get_parent = foreign "Rwidget_get_parent" (rid @-> returning (rid))
  let rwidget_get_child_count = foreign "Rwidget_get_child_count" (rid @-> returning (int))
  let rwidget_get_child = foreign "Rwidget_get_child" (rid @-> int @-> returning (rid))
  let rwidget_get_window = foreign "Rwidget_get_window" (rid @-> returning (rid))
  let rwidget_set_name = foreign "Rwidget_set_name" (rid @-> string @-> returning (void))
  let rwidget_get_name = foreign "Rwidget_get_name" (rid @-> returning (Raven_common.Helpers.text_typ))
  let rwidget_find = foreign "Rwidget_find" (rid @-> string @-> returning (rid))
  let rslot_set_padding = foreign "Rslot_set_padding" (rid @-> float @-> float @-> float @-> float @-> returning (void))
end

module Chunk2 (F : Ctypes.FOREIGN) = struct
  open F
  let rslot_set_halign = foreign "Rslot_set_halign" (rid @-> int @-> returning (void))
  let rslot_set_valign = foreign "Rslot_set_valign" (rid @-> int @-> returning (void))
  let rslot_set_auto = foreign "Rslot_set_auto" (rid @-> returning (void))
  let rslot_set_fill = foreign "Rslot_set_fill" (rid @-> float @-> returning (void))
  let rslot_set_max_size = foreign "Rslot_set_max_size" (rid @-> float @-> returning (void))
  let rslot_set_grid = foreign "Rslot_set_grid" (rid @-> int @-> int @-> returning (void))
  let rslot_set_grid_span = foreign "Rslot_set_grid_span" (rid @-> int @-> int @-> returning (void))
  let rslot_set_anchors = foreign "Rslot_set_anchors" (rid @-> float @-> float @-> float @-> float @-> returning (void))
  let rslot_set_position = foreign "Rslot_set_position" (rid @-> float @-> float @-> returning (void))
  let rslot_set_size = foreign "Rslot_set_size" (rid @-> float @-> float @-> returning (void))
  let rslot_set_alignment = foreign "Rslot_set_alignment" (rid @-> float @-> float @-> returning (void))
  let rslot_set_title = foreign "Rslot_set_title" (rid @-> string @-> returning (void))
  let rwidget_set_visibility = foreign "Rwidget_set_visibility" (rid @-> int @-> returning (void))
  let rwidget_get_visibility = foreign "Rwidget_get_visibility" (rid @-> returning (int))
  let rwidget_set_enabled = foreign "Rwidget_set_enabled" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rwidget_is_enabled = foreign "Rwidget_is_enabled" (rid @-> returning (Raven_common.Helpers.bool_typ))
end

module Chunk3 (F : Ctypes.FOREIGN) = struct
  open F
  let rwidget_set_hit_testable = foreign "Rwidget_set_hit_testable" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rwidget_set_opacity = foreign "Rwidget_set_opacity" (rid @-> float @-> returning (void))
  let rwidget_set_transition = foreign "Rwidget_set_transition" (rid @-> int @-> float @-> returning (void))
  let rwidget_play_transition = foreign "Rwidget_play_transition" (rid @-> int @-> float @-> returning (void))
  let rwidget_set_clipping = foreign "Rwidget_set_clipping" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rwidget_set_tooltip = foreign "Rwidget_set_tooltip" (rid @-> string_opt @-> returning (void))
  let rwidget_get_tooltip = foreign "Rwidget_get_tooltip" (rid @-> returning (Raven_common.Helpers.text_typ))
  let rwidget_set_cursor = foreign "Rwidget_set_cursor" (rid @-> int @-> returning (void))
  let rwidget_set_size = foreign "Rwidget_set_size" (rid @-> float @-> float @-> returning (void))
  let rwidget_set_min_size = foreign "Rwidget_set_min_size" (rid @-> float @-> float @-> returning (void))
  let rwidget_set_max_size = foreign "Rwidget_set_max_size" (rid @-> float @-> float @-> returning (void))
  let rwidget_get_rect = foreign "Rwidget_get_rect" (rid @-> ptr float @-> ptr float @-> ptr float @-> ptr float @-> returning (void))
  let rwidget_get_desired_size = foreign "Rwidget_get_desired_size" (rid @-> ptr float @-> ptr float @-> returning (void))
  let rwidget_is_hovered = foreign "Rwidget_is_hovered" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rwidget_set_focusable = foreign "Rwidget_set_focusable" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rwidget_focus = foreign "Rwidget_focus" (rid @-> returning (void))
end

module Chunk4 (F : Ctypes.FOREIGN) = struct
  open F
  let rwidget_is_focused = foreign "Rwidget_is_focused" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rwidget_set_user_handle = foreign "Rwidget_set_user_handle" (rid @-> ptr void @-> returning (void))
  let rwidget_get_user_handle = foreign "Rwidget_get_user_handle" (rid @-> returning (ptr void))
  let rwidget_set_destroy_callback = foreign "Rwidget_set_destroy_callback" (rid @-> r_widget_destroy_callback @-> ptr void @-> returning (void))
  let rwidget_set_event_callback = foreign "Rwidget_set_event_callback" (rid @-> r_widget_event_callback @-> ptr void @-> returning (void))
  let rwidget_set_action = foreign "Rwidget_set_action" (rid @-> string @-> returning (void))
  let rwidget_get_action = foreign "Rwidget_get_action" (rid @-> returning (Raven_common.Helpers.text_typ))
  let rwidget_set_drop_callback = foreign "Rwidget_set_drop_callback" (rid @-> r_drop_callback @-> ptr void @-> returning (void))
  let rwidget_set_window_drag = foreign "Rwidget_set_window_drag" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rwidget_hit_test = foreign "Rwidget_hit_test" (rid @-> float @-> float @-> returning (rid))
  let rwidget_pick = foreign "Rwidget_pick" (rid @-> float @-> float @-> returning (rid))
  let rwidget_set_context_menu = foreign "Rwidget_set_context_menu" (rid @-> rid @-> returning (void))
  let rwidget_invalidate = foreign "Rwidget_invalidate" (rid @-> returning (void))
  let rwidget_set_color = foreign "Rwidget_set_color" (rid @-> int @-> float @-> float @-> float @-> float @-> returning (void))
  let rwidget_clear_color = foreign "Rwidget_clear_color" (rid @-> int @-> returning (void))
  let rwidget_get_color = foreign "Rwidget_get_color" (rid @-> int @-> ptr float @-> ptr float @-> ptr float @-> ptr float @-> returning (void))
end

module Chunk5 (F : Ctypes.FOREIGN) = struct
  open F
  let rwidget_set_material = foreign "Rwidget_set_material" (rid @-> int @-> returning (void))
  let rwidget_get_material = foreign "Rwidget_get_material" (rid @-> returning (int))
  let rwidget_set_metric = foreign "Rwidget_set_metric" (rid @-> int @-> float @-> returning (void))
  let rwidget_clear_metric = foreign "Rwidget_clear_metric" (rid @-> int @-> returning (void))
  let rwidget_get_metric = foreign "Rwidget_get_metric" (rid @-> int @-> returning (float))
  let rwidget_set_class = foreign "Rwidget_set_class" (rid @-> string_opt @-> returning (void))
  let rwidget_get_class = foreign "Rwidget_get_class" (rid @-> returning (Raven_common.Helpers.text_typ))
  let rwidget_add_class = foreign "Rwidget_add_class" (rid @-> string @-> returning (void))
  let rwidget_remove_class = foreign "Rwidget_remove_class" (rid @-> string @-> returning (void))
  let rwidget_has_class = foreign "Rwidget_has_class" (rid @-> string @-> returning (Raven_common.Helpers.bool_typ))
  let rwidget_set_theme = foreign "Rwidget_set_theme" (rid @-> string_opt @-> returning (Raven_common.Helpers.bool_typ))
  let rwidget_get_theme = foreign "Rwidget_get_theme" (rid @-> returning (Raven_common.Helpers.text_typ))
  let rwidget_set_font = foreign "Rwidget_set_font" (rid @-> rid @-> returning (void))
  let rwidget_get_font = foreign "Rwidget_get_font" (rid @-> returning (rid))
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
  module Part5 = Chunk5(F)
  include Part5
end
