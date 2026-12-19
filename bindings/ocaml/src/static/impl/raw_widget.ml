(* Generated from the C headers by tools/bindgen: do not edit. *)

open Ctypes

module Raw = struct
  module Impl = Raven_static_desc.Raven_static_widget_desc.Functions (Raven_static_widget_bindings)

  module Implementation = struct
    include Impl
    include Raven_static_widget_direct
  end
  include Implementation
end

include Raw

let rwidget_add_child ~parent ~child =
  Raw.rwidget_add_child parent child

let rwidget_insert_child ~parent ~child index =
  Raw.rwidget_insert_child parent child index

let rwidget_remove_child ~parent ~child =
  Raw.rwidget_remove_child parent child

let rwidget_get_name widget =
  let result = Raw.rwidget_get_name widget in
  Raven_common.Helpers.text_of_opt result

let rslot_set_padding child ~left ~top ~right ~bottom =
  Raw.rslot_set_padding child left top right bottom

let rslot_set_grid child ~column ~row =
  Raw.rslot_set_grid child column row

let rslot_set_grid_span child ~column_span ~row_span =
  Raw.rslot_set_grid_span child column_span row_span

let rslot_set_anchors child ~min_x ~min_y ~max_x ~max_y =
  Raw.rslot_set_anchors child min_x min_y max_x max_y

let rslot_set_position child ~x ~y =
  Raw.rslot_set_position child x y

let rslot_set_size child ~width ~height =
  Raw.rslot_set_size child width height

let rslot_set_alignment child ~x ~y =
  Raw.rslot_set_alignment child x y

let rwidget_get_tooltip widget =
  let result = Raw.rwidget_get_tooltip widget in
  Raven_common.Helpers.text_of_opt result

let rwidget_set_size widget ~width ~height =
  Raw.rwidget_set_size widget width height

let rwidget_set_min_size widget ~width ~height =
  Raw.rwidget_set_min_size widget width height

let rwidget_set_max_size widget ~width ~height =
  Raw.rwidget_set_max_size widget width height

let rwidget_get_rect widget =
  let x_out = allocate float (0.0) in
  let y_out = allocate float (0.0) in
  let width_out = allocate float (0.0) in
  let height_out = allocate float (0.0) in
  Raw.rwidget_get_rect widget x_out y_out width_out height_out;
  (!@x_out, !@y_out, !@width_out, !@height_out)

let rwidget_get_desired_size widget =
  let width_out = allocate float (0.0) in
  let height_out = allocate float (0.0) in
  Raw.rwidget_get_desired_size widget width_out height_out;
  (!@width_out, !@height_out)

let rwidget_get_action widget =
  let result = Raw.rwidget_get_action widget in
  Raven_common.Helpers.text_of_opt result

let rwidget_hit_test root ~x ~y =
  Raw.rwidget_hit_test root x y

let rwidget_pick root ~x ~y =
  Raw.rwidget_pick root x y

let rwidget_set_context_menu ~widget ~menu =
  Raw.rwidget_set_context_menu widget menu

let rwidget_set_color widget role ~r ~g ~b ~a =
  Raw.rwidget_set_color widget role r g b a

let rwidget_get_color widget role =
  let r_out = allocate float (0.0) in
  let g_out = allocate float (0.0) in
  let b_out = allocate float (0.0) in
  let a_out = allocate float (0.0) in
  Raw.rwidget_get_color widget role r_out g_out b_out a_out;
  (!@r_out, !@g_out, !@b_out, !@a_out)

let rwidget_get_class widget =
  let result = Raw.rwidget_get_class widget in
  Raven_common.Helpers.text_of_opt result

let rwidget_get_theme widget =
  let result = Raw.rwidget_get_theme widget in
  Raven_common.Helpers.text_of_opt result

let rwidget_set_font ~widget ~font =
  Raw.rwidget_set_font widget font
