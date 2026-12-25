(* Generated from the C headers by tools/bindgen (Raven 0.3): do not edit. *)
[@@@warning "-33"]

open Ctypes
open Raven_common.Types

(* The C calls, with the C shape: the public values below wrap them. *)
module Raw = struct
  let rpanel_set_spacing = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rpanel_set_spacing" (rid @-> float @-> returning (void))
  let rpanel_get_spacing = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rpanel_get_spacing" (rid @-> returning (float))
  let rgrid_set_column_fill = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rgrid_set_column_fill" (rid @-> int @-> float @-> returning (void))
  let rgrid_set_row_fill = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rgrid_set_row_fill" (rid @-> int @-> float @-> returning (void))
  let runiform_grid_set_columns = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Runiform_grid_set_columns" (rid @-> int @-> returning (void))
  let runiform_grid_set_min_cell_size = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Runiform_grid_set_min_cell_size" (rid @-> float @-> float @-> returning (void))
  let rborder_set_padding = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rborder_set_padding" (rid @-> float @-> float @-> float @-> float @-> returning (void))
  let rborder_set_background = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rborder_set_background" (rid @-> float @-> float @-> float @-> float @-> returning (void))
  let rborder_set_outline = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rborder_set_outline" (rid @-> float @-> float @-> float @-> float @-> float @-> returning (void))
  let rborder_set_corner_radius = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rborder_set_corner_radius" (rid @-> float @-> float @-> float @-> float @-> returning (void))
  let rborder_set_shadow = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rborder_set_shadow" (rid @-> float @-> float @-> float @-> returning (void))
  let rborder_set_material = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rborder_set_material" (rid @-> int @-> returning (void))
  let rsize_box_set_aspect_ratio = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rsize_box_set_aspect_ratio" (rid @-> float @-> returning (void))
  let rspacer_set_size = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rspacer_set_size" (rid @-> float @-> float @-> returning (void))
  let rscroll_box_set_orientation = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rscroll_box_set_orientation" (rid @-> int @-> returning (void))
  let rscroll_box_set_scroll_both = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rscroll_box_set_scroll_both" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rscroll_box_set_offset = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rscroll_box_set_offset" (rid @-> float @-> float @-> returning (void))
  let rscroll_box_get_offset = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rscroll_box_get_offset" (rid @-> ptr float @-> ptr float @-> returning (void))
  let rscroll_box_scroll_to_end = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rscroll_box_scroll_to_end" (rid @-> returning (void))
  let rwidget_scroll_into_view = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwidget_scroll_into_view" (rid @-> returning (void))
  let rsplitter_set_orientation = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rsplitter_set_orientation" (rid @-> int @-> returning (void))
  let rsplitter_set_min_pane_size = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rsplitter_set_min_pane_size" (rid @-> float @-> returning (void))
  let rbackground_blur_create = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rbackground_blur_create" (void @-> returning (rid))
  let rbackground_blur_set_style = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rbackground_blur_set_style" (rid @-> int @-> returning (void))
  let rbackground_blur_get_style = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rbackground_blur_get_style" (rid @-> returning (int))
  let rbackground_blur_set_radius = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rbackground_blur_set_radius" (rid @-> float @-> returning (void))
  let rbackground_blur_get_radius = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rbackground_blur_get_radius" (rid @-> returning (float))
  let rbackground_blur_set_tint = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rbackground_blur_set_tint" (rid @-> float @-> float @-> float @-> float @-> returning (void))
  let rbackground_blur_clear_tint = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rbackground_blur_clear_tint" (rid @-> returning (void))
  let rbackground_blur_set_saturation = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rbackground_blur_set_saturation" (rid @-> float @-> returning (void))
  let rbackground_blur_set_grain = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rbackground_blur_set_grain" (rid @-> float @-> returning (void))
  let rbackground_blur_set_corner_radius = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rbackground_blur_set_corner_radius" (rid @-> float @-> float @-> float @-> float @-> returning (void))
  let rbackground_blur_set_padding = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rbackground_blur_set_padding" (rid @-> float @-> float @-> float @-> float @-> returning (void))
  let rbackground_blur_set_shadow = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rbackground_blur_set_shadow" (rid @-> float @-> returning (void))
  let rswitcher_set_index = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rswitcher_set_index" (rid @-> int @-> returning (void))
  let rswitcher_get_index = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rswitcher_get_index" (rid @-> returning (int))
  let rtab_view_add_tab = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtab_view_add_tab" (rid @-> string @-> rid @-> returning (int))
  let rtab_view_set_active = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtab_view_set_active" (rid @-> int @-> returning (void))
  let rtab_view_get_active = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtab_view_get_active" (rid @-> returning (int))
  let rtab_view_set_changed_callback = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtab_view_set_changed_callback" (rid @-> r_tab_changed_callback @-> ptr void @-> returning (void))
  let rtab_view_set_documents = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtab_view_set_documents" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rtab_view_get_tab_count = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtab_view_get_tab_count" (rid @-> returning (int))
  let rtab_view_get_tab = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtab_view_get_tab" (rid @-> int @-> returning (rid))
  let rtab_view_find_tab = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtab_view_find_tab" (rid @-> rid @-> returning (int))
  let rtab_view_set_tab_title = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtab_view_set_tab_title" (rid @-> rid @-> string @-> returning (void))
  let rtab_view_set_tab_icon = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtab_view_set_tab_icon" (rid @-> rid @-> rid @-> float @-> float @-> float @-> float @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rtab_view_set_tab_closable = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtab_view_set_tab_closable" (rid @-> rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rtab_view_show_tab = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtab_view_show_tab" (rid @-> rid @-> returning (void))
  let rtab_view_set_close_callback = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtab_view_set_close_callback" (rid @-> r_tab_close_callback @-> ptr void @-> returning (void))
  let rexpander_set_title = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rexpander_set_title" (rid @-> string @-> returning (void))
  let rexpander_get_title = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rexpander_get_title" (rid @-> returning (string_opt))
  let rexpander_set_expanded = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rexpander_set_expanded" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rexpander_is_expanded = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rexpander_is_expanded" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rexpander_set_changed_callback = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rexpander_set_changed_callback" (rid @-> r_expander_changed_callback @-> ptr void @-> returning (void))
  let rset_layout_direction = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rset_layout_direction" (int @-> returning (void))
  let rget_layout_direction = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rget_layout_direction" (void @-> returning (int))
  let rwidget_set_direction = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwidget_set_direction" (rid @-> int @-> returning (void))
  let rwidget_get_direction = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwidget_get_direction" (rid @-> returning (int))
end

include Raw

let runiform_grid_set_min_cell_size grid ~width ~height =
  Raw.runiform_grid_set_min_cell_size grid width height

let rborder_set_padding border ~left ~top ~right ~bottom =
  Raw.rborder_set_padding border left top right bottom

let rborder_set_background border ~r ~g ~b ~a =
  Raw.rborder_set_background border r g b a

let rborder_set_outline border ~width ~r ~g ~b ~a =
  Raw.rborder_set_outline border width r g b a

let rborder_set_corner_radius border ~top_left ~top_right ~bottom_right ~bottom_left =
  Raw.rborder_set_corner_radius border top_left top_right bottom_right bottom_left

let rborder_set_shadow border ~blur ~offset_x ~offset_y =
  Raw.rborder_set_shadow border blur offset_x offset_y

let rspacer_set_size spacer ~width ~height =
  Raw.rspacer_set_size spacer width height

let rscroll_box_set_offset scroll_box ~x ~y =
  Raw.rscroll_box_set_offset scroll_box x y

let rscroll_box_get_offset scroll_box =
  let x_out = allocate float (0.0) in
  let y_out = allocate float (0.0) in
  Raw.rscroll_box_get_offset scroll_box x_out y_out;
  (!@x_out, !@y_out)

let rbackground_blur_set_tint blur ~r ~g ~b ~a =
  Raw.rbackground_blur_set_tint blur r g b a

let rbackground_blur_set_corner_radius blur ~top_left ~top_right ~bottom_right ~bottom_left =
  Raw.rbackground_blur_set_corner_radius blur top_left top_right bottom_right bottom_left

let rbackground_blur_set_padding blur ~left ~top ~right ~bottom =
  Raw.rbackground_blur_set_padding blur left top right bottom

let rtab_view_find_tab ~tab_view ~content =
  Raw.rtab_view_find_tab tab_view content

let rtab_view_set_tab_title ~tab_view ~content title =
  Raw.rtab_view_set_tab_title tab_view content title

let rtab_view_set_tab_icon ~tab_view ~content ~texture ~u0 ~v0 ~u1 ~v1 tint =
  Raw.rtab_view_set_tab_icon tab_view content texture u0 v0 u1 v1 tint

let rtab_view_set_tab_closable ~tab_view ~content closable =
  Raw.rtab_view_set_tab_closable tab_view content closable

let rtab_view_show_tab ~tab_view ~content =
  Raw.rtab_view_show_tab tab_view content

let rexpander_get_title expander =
  let result = Raw.rexpander_get_title expander in
  Raven_common.Helpers.text_of_opt result
