(* Generated from the C headers by tools/bindgen: do not edit. *)

open Ctypes

module Raw = struct
  module Impl = Raven_static_desc.Raven_static_layout_desc.Functions (Raven_static_layout_bindings)
  include Impl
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
