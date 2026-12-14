(* Generated from the C headers by tools/bindgen: do not edit. *)

open Ctypes

module Raw = struct
  module Impl = Raven_static_desc.Raven_static_window_desc.Functions (Raven_static_window_bindings)

  module Implementation = struct
    include Impl
    include Raven_static_window_direct
  end
  include Implementation
end

include Raw

let rwindow_create title ~width ~height ~flags =
  Raw.rwindow_create title width height flags

let rwindow_set_content ~window ~widget =
  Raw.rwindow_set_content window widget

let rwindow_set_size window ~width ~height =
  Raw.rwindow_set_size window width height

let rwindow_get_size window =
  let width_out = allocate int (0) in
  let height_out = allocate int (0) in
  Raw.rwindow_get_size window width_out height_out;
  (!@width_out, !@height_out)

let rwindow_get_safe_area window =
  let insets_out = Raven_common.Helpers.make_zeroed Raven_common.Types.r_insets in
  Raw.rwindow_get_safe_area window (addr insets_out);
  insets_out

let rwindow_get_keyboard_area window =
  let insets_out = Raven_common.Helpers.make_zeroed Raven_common.Types.r_insets in
  Raw.rwindow_get_keyboard_area window (addr insets_out);
  insets_out

let rwindow_set_min_size window ~width ~height =
  Raw.rwindow_set_min_size window width height

let rwindow_set_position window ~x ~y =
  Raw.rwindow_set_position window x y

let rwindow_get_position window =
  let x_out = allocate int (0) in
  let y_out = allocate int (0) in
  Raw.rwindow_get_position window x_out y_out;
  (!@x_out, !@y_out)

let rwindow_get_framebuffer_size window =
  let width_out = allocate int (0) in
  let height_out = allocate int (0) in
  Raw.rwindow_get_framebuffer_size window width_out height_out;
  (!@width_out, !@height_out)

let rwindow_set_icon window rgba ~width ~height =
  Raw.rwindow_set_icon window rgba width height

let rwindow_set_clear_color window ~r ~g ~b ~a =
  Raw.rwindow_set_clear_color window r g b a

let rwindow_set_background ~window ~texture =
  Raw.rwindow_set_background window texture

let rwindow_get_theme window =
  let result = Raw.rwindow_get_theme window in
  Raven_common.Helpers.text_of_opt result

let rwindow_set_owner ~window ~owner =
  Raw.rwindow_set_owner window owner

let rwindow_set_picture_in_picture_layout window ~width ~height ~corner =
  Raw.rwindow_set_picture_in_picture_layout window width height corner

let rdrop_set_highlight_rect ~x ~y ~width ~height =
  Raw.rdrop_set_highlight_rect x y width height

let rwindow_get_native_handle window =
  let native_out = Raven_common.Helpers.make_zeroed Raven_common.Types.r_native_window in
  let result = Raw.rwindow_get_native_handle window (addr native_out) in
  (result, native_out)

let rwindow_capture window =
  let width_out = allocate int (0) in
  let height_out = allocate int (0) in
  let result = Raw.rwindow_capture window width_out height_out in
  (result, !@width_out, !@height_out)

let rwindow_get_mouse_position window =
  let x_out = allocate float (0.0) in
  let y_out = allocate float (0.0) in
  Raw.rwindow_get_mouse_position window x_out y_out;
  (!@x_out, !@y_out)

let rwindow_inject_mouse_move window ~x ~y =
  Raw.rwindow_inject_mouse_move window x y

let rwindow_inject_mouse_wheel window ~wheel_x ~wheel_y =
  Raw.rwindow_inject_mouse_wheel window wheel_x wheel_y

let rwindow_inject_composition window text ~selection_start ~selection_end =
  Raw.rwindow_inject_composition window text selection_start selection_end

let rwindow_inject_drag window ~x ~y inside =
  Raw.rwindow_inject_drag window x y inside

let rwindow_inject_drop window ~x ~y paths path_count text =
  Raw.rwindow_inject_drop window x y paths path_count text

let rwindow_get_text_input_info window =
  let info_out = Raven_common.Helpers.make_zeroed Raven_common.Types.r_text_input_info in
  let result = Raw.rwindow_get_text_input_info window (addr info_out) in
  (result, info_out)

let rwindow_get_text_input_selection window =
  let start_out = allocate int (0) in
  let end__out = allocate int (0) in
  let result = Raw.rwindow_get_text_input_selection window start_out end__out in
  (result, !@start_out, !@end__out)

let rwindow_set_text_input_selection window ~start ~end_ =
  Raw.rwindow_set_text_input_selection window start end_

let rwindow_replace_text_input window ~start ~end_ text =
  Raw.rwindow_replace_text_input window start end_ text

let rwindow_get_text_composition window =
  let selection_start_out = allocate int (0) in
  let selection_end_out = allocate int (0) in
  let result = Raw.rwindow_get_text_composition window selection_start_out selection_end_out in
  (result, !@selection_start_out, !@selection_end_out)

let rwindow_get_text_input_rect window =
  let x_out = allocate int (0) in
  let y_out = allocate int (0) in
  let width_out = allocate int (0) in
  let height_out = allocate int (0) in
  let result = Raw.rwindow_get_text_input_rect window x_out y_out width_out height_out in
  (result, !@x_out, !@y_out, !@width_out, !@height_out)

let rdrag_begin source ~type_ ~data ~label =
  Raw.rdrag_begin source type_ data label

let rdrag_begin_external source items ~count ~operations callback user_data =
  Raw.rdrag_begin_external source items count operations callback user_data

let rdrag_set_image rgba ~width ~height =
  Raw.rdrag_set_image rgba width height

let rwindow_register_shortcut window ~key ~modifiers action =
  Raw.rwindow_register_shortcut window key modifiers action

let rwindow_unregister_shortcut window ~key ~modifiers =
  Raw.rwindow_unregister_shortcut window key modifiers

let rapp_get_id () =
  let result = Raw.rapp_get_id () in
  Raven_common.Helpers.text_of_opt result

let rstate_get_path () =
  let result = Raw.rstate_get_path () in
  Raven_common.Helpers.text_of_opt result
