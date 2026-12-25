(* Generated from the C headers by tools/bindgen (Raven 0.3): do not edit. *)
[@@@warning "-33"]

open Ctypes
open Raven_common.Types

module Chunk1 (F : Ctypes.FOREIGN) = struct
  open F
  let rpanel_set_spacing = foreign "Rpanel_set_spacing" (rid @-> float @-> returning (void))
  let rpanel_get_spacing = foreign "Rpanel_get_spacing" (rid @-> returning (float))
  let rgrid_set_column_fill = foreign "Rgrid_set_column_fill" (rid @-> int @-> float @-> returning (void))
  let rgrid_set_row_fill = foreign "Rgrid_set_row_fill" (rid @-> int @-> float @-> returning (void))
  let runiform_grid_set_columns = foreign "Runiform_grid_set_columns" (rid @-> int @-> returning (void))
  let runiform_grid_set_min_cell_size = foreign "Runiform_grid_set_min_cell_size" (rid @-> float @-> float @-> returning (void))
  let rborder_set_padding = foreign "Rborder_set_padding" (rid @-> float @-> float @-> float @-> float @-> returning (void))
  let rborder_set_background = foreign "Rborder_set_background" (rid @-> float @-> float @-> float @-> float @-> returning (void))
  let rborder_set_outline = foreign "Rborder_set_outline" (rid @-> float @-> float @-> float @-> float @-> float @-> returning (void))
  let rborder_set_corner_radius = foreign "Rborder_set_corner_radius" (rid @-> float @-> float @-> float @-> float @-> returning (void))
  let rborder_set_shadow = foreign "Rborder_set_shadow" (rid @-> float @-> float @-> float @-> returning (void))
  let rborder_set_material = foreign "Rborder_set_material" (rid @-> int @-> returning (void))
  let rsize_box_set_aspect_ratio = foreign "Rsize_box_set_aspect_ratio" (rid @-> float @-> returning (void))
  let rspacer_set_size = foreign "Rspacer_set_size" (rid @-> float @-> float @-> returning (void))
  let rscroll_box_set_orientation = foreign "Rscroll_box_set_orientation" (rid @-> int @-> returning (void))
  let rscroll_box_set_scroll_both = foreign "Rscroll_box_set_scroll_both" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
end

module Chunk2 (F : Ctypes.FOREIGN) = struct
  open F
  let rscroll_box_set_offset = foreign "Rscroll_box_set_offset" (rid @-> float @-> float @-> returning (void))
  let rscroll_box_get_offset = foreign "Rscroll_box_get_offset" (rid @-> ptr float @-> ptr float @-> returning (void))
  let rscroll_box_scroll_to_end = foreign "Rscroll_box_scroll_to_end" (rid @-> returning (void))
  let rwidget_scroll_into_view = foreign "Rwidget_scroll_into_view" (rid @-> returning (void))
  let rsplitter_set_orientation = foreign "Rsplitter_set_orientation" (rid @-> int @-> returning (void))
  let rsplitter_set_min_pane_size = foreign "Rsplitter_set_min_pane_size" (rid @-> float @-> returning (void))
  let rbackground_blur_create = foreign "Rbackground_blur_create" (void @-> returning (rid))
  let rbackground_blur_set_style = foreign "Rbackground_blur_set_style" (rid @-> int @-> returning (void))
  let rbackground_blur_get_style = foreign "Rbackground_blur_get_style" (rid @-> returning (int))
  let rbackground_blur_set_radius = foreign "Rbackground_blur_set_radius" (rid @-> float @-> returning (void))
  let rbackground_blur_get_radius = foreign "Rbackground_blur_get_radius" (rid @-> returning (float))
  let rbackground_blur_set_tint = foreign "Rbackground_blur_set_tint" (rid @-> float @-> float @-> float @-> float @-> returning (void))
  let rbackground_blur_clear_tint = foreign "Rbackground_blur_clear_tint" (rid @-> returning (void))
  let rbackground_blur_set_saturation = foreign "Rbackground_blur_set_saturation" (rid @-> float @-> returning (void))
  let rbackground_blur_set_grain = foreign "Rbackground_blur_set_grain" (rid @-> float @-> returning (void))
  let rbackground_blur_set_corner_radius = foreign "Rbackground_blur_set_corner_radius" (rid @-> float @-> float @-> float @-> float @-> returning (void))
end

module Chunk3 (F : Ctypes.FOREIGN) = struct
  open F
  let rbackground_blur_set_padding = foreign "Rbackground_blur_set_padding" (rid @-> float @-> float @-> float @-> float @-> returning (void))
  let rbackground_blur_set_shadow = foreign "Rbackground_blur_set_shadow" (rid @-> float @-> returning (void))
  let rswitcher_set_index = foreign "Rswitcher_set_index" (rid @-> int @-> returning (void))
  let rswitcher_get_index = foreign "Rswitcher_get_index" (rid @-> returning (int))
  let rtab_view_add_tab = foreign "Rtab_view_add_tab" (rid @-> string @-> rid @-> returning (int))
  let rtab_view_set_active = foreign "Rtab_view_set_active" (rid @-> int @-> returning (void))
  let rtab_view_get_active = foreign "Rtab_view_get_active" (rid @-> returning (int))
  let rtab_view_set_changed_callback = foreign "Rtab_view_set_changed_callback" (rid @-> r_tab_changed_callback @-> ptr void @-> returning (void))
  let rtab_view_set_documents = foreign "Rtab_view_set_documents" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rtab_view_get_tab_count = foreign "Rtab_view_get_tab_count" (rid @-> returning (int))
  let rtab_view_get_tab = foreign "Rtab_view_get_tab" (rid @-> int @-> returning (rid))
  let rtab_view_find_tab = foreign "Rtab_view_find_tab" (rid @-> rid @-> returning (int))
  let rtab_view_set_tab_title = foreign "Rtab_view_set_tab_title" (rid @-> rid @-> string @-> returning (void))
  let rtab_view_set_tab_icon = foreign "Rtab_view_set_tab_icon" (rid @-> rid @-> rid @-> float @-> float @-> float @-> float @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rtab_view_set_tab_closable = foreign "Rtab_view_set_tab_closable" (rid @-> rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rtab_view_show_tab = foreign "Rtab_view_show_tab" (rid @-> rid @-> returning (void))
end

module Chunk4 (F : Ctypes.FOREIGN) = struct
  open F
  let rtab_view_set_close_callback = foreign "Rtab_view_set_close_callback" (rid @-> r_tab_close_callback @-> ptr void @-> returning (void))
  let rexpander_set_title = foreign "Rexpander_set_title" (rid @-> string @-> returning (void))
  let rexpander_get_title = foreign "Rexpander_get_title" (rid @-> returning (string_opt))
  let rexpander_set_expanded = foreign "Rexpander_set_expanded" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rexpander_is_expanded = foreign "Rexpander_is_expanded" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rexpander_set_changed_callback = foreign "Rexpander_set_changed_callback" (rid @-> r_expander_changed_callback @-> ptr void @-> returning (void))
  let rset_layout_direction = foreign "Rset_layout_direction" (int @-> returning (void))
  let rget_layout_direction = foreign "Rget_layout_direction" (void @-> returning (int))
  let rwidget_set_direction = foreign "Rwidget_set_direction" (rid @-> int @-> returning (void))
  let rwidget_get_direction = foreign "Rwidget_get_direction" (rid @-> returning (int))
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
