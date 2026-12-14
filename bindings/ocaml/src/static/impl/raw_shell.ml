(* Generated from the C headers by tools/bindgen: do not edit. *)

open Ctypes

module Raw = struct
  module Impl = Raven_static_desc.Raven_static_shell_desc.Functions (Raven_static_shell_bindings)
  include Impl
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
