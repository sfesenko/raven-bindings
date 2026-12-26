(* Generated from the C headers by tools/bindgen: do not edit. *)

open Ctypes

module Raw = struct
  module Impl = Raven_static_desc.Raven_static_tools_desc.Functions (Raven_static_tools_bindings)
  include Impl
end

include Raw

let rcolor_picker_set_color picker ~r ~g ~b ~a =
  Raw.rcolor_picker_set_color picker r g b a

let rcolor_picker_get_color picker =
  let r_out = allocate float (0.0) in
  let g_out = allocate float (0.0) in
  let b_out = allocate float (0.0) in
  let a_out = allocate float (0.0) in
  Raw.rcolor_picker_get_color picker r_out g_out b_out a_out;
  (!@r_out, !@g_out, !@b_out, !@a_out)

let rcolor_picker_set_hsv picker ~hue ~saturation ~value =
  Raw.rcolor_picker_set_hsv picker hue saturation value

let rcolor_picker_get_hsv picker =
  let hue_out = allocate float (0.0) in
  let saturation_out = allocate float (0.0) in
  let value_out = allocate float (0.0) in
  Raw.rcolor_picker_get_hsv picker hue_out saturation_out value_out;
  (!@hue_out, !@saturation_out, !@value_out)

let rcolor_picker_get_hex picker =
  let result = Raw.rcolor_picker_get_hex picker in
  Raven_common.Helpers.text_of_opt result

let rcolor_picker_set_previous_color picker ~r ~g ~b ~a =
  Raw.rcolor_picker_set_previous_color picker r g b a

let rcolor_picker_add_swatch picker ~r ~g ~b ~a =
  Raw.rcolor_picker_add_swatch picker r g b a

let rcolor_rgb_to_hsv ~r ~g ~b =
  let hue_out = allocate float (0.0) in
  let saturation_out = allocate float (0.0) in
  let value_out = allocate float (0.0) in
  Raw.rcolor_rgb_to_hsv r g b hue_out saturation_out value_out;
  (!@hue_out, !@saturation_out, !@value_out)

let rcolor_hsv_to_rgb ~hue ~saturation ~value =
  let r_out = allocate float (0.0) in
  let g_out = allocate float (0.0) in
  let b_out = allocate float (0.0) in
  Raw.rcolor_hsv_to_rgb hue saturation value r_out g_out b_out;
  (!@r_out, !@g_out, !@b_out)

let rtimeline_set_view timeline ~start ~end_ =
  Raw.rtimeline_set_view timeline start end_

let rtimeline_get_view timeline =
  let start_out = allocate double (0.0) in
  let end__out = allocate double (0.0) in
  Raw.rtimeline_get_view timeline start_out end__out;
  (!@start_out, !@end__out)

let rtimeline_get_track_name timeline track =
  let result = Raw.rtimeline_get_track_name timeline track in
  Raven_common.Helpers.text_of_opt result

let rtimeline_set_track_color timeline track ~r ~g ~b =
  Raw.rtimeline_set_track_color timeline track r g b

let rtimeline_set_track_style timeline track ~property ~value =
  Raw.rtimeline_set_track_style timeline track property value

let rtimeline_add_clip timeline track ~start ~length label =
  Raw.rtimeline_add_clip timeline track start length label

let rtimeline_set_item timeline ~item ~track ~start ~length =
  Raw.rtimeline_set_item timeline item track start length

let rtimeline_get_item_label timeline item =
  let result = Raw.rtimeline_get_item_label timeline item in
  Raven_common.Helpers.text_of_opt result

let rtimeline_set_item_color timeline item ~r ~g ~b =
  Raw.rtimeline_set_item_color timeline item r g b

let rtimeline_set_item_style timeline item ~property ~value =
  Raw.rtimeline_set_item_style timeline item property value

let rnode_graph_add_node graph title ~x ~y =
  Raw.rnode_graph_add_node graph title x y

let rnode_graph_get_node_title graph node =
  let result = Raw.rnode_graph_get_node_title graph node in
  Raven_common.Helpers.text_of_opt result

let rnode_graph_set_node_position graph node ~x ~y =
  Raw.rnode_graph_set_node_position graph node x y

let rnode_graph_get_node_position graph node =
  let x_out = allocate float (0.0) in
  let y_out = allocate float (0.0) in
  Raw.rnode_graph_get_node_position graph node x_out y_out;
  (!@x_out, !@y_out)

let rnode_graph_get_node_size graph node =
  let width_out = allocate float (0.0) in
  let height_out = allocate float (0.0) in
  Raw.rnode_graph_get_node_size graph node width_out height_out;
  (!@width_out, !@height_out)

let rnode_graph_set_node_color graph node ~r ~g ~b =
  Raw.rnode_graph_set_node_color graph node r g b

let rnode_graph_set_node_style graph node ~property ~value =
  Raw.rnode_graph_set_node_style graph node property value

let rnode_graph_get_node_name graph node =
  let result = Raw.rnode_graph_get_node_name graph node in
  Raven_common.Helpers.text_of_opt result

let rnode_graph_get_pin_label graph pin =
  let result = Raw.rnode_graph_get_pin_label graph pin in
  Raven_common.Helpers.text_of_opt result

let rnode_graph_get_pin_type graph pin =
  let result = Raw.rnode_graph_get_pin_type graph pin in
  Raven_common.Helpers.text_of_opt result

let rnode_graph_get_pin_position graph pin =
  let x_out = allocate float (0.0) in
  let y_out = allocate float (0.0) in
  Raw.rnode_graph_get_pin_position graph pin x_out y_out;
  (!@x_out, !@y_out)

let rnode_graph_get_input graph ~node ~index =
  Raw.rnode_graph_get_input graph node index

let rnode_graph_get_output graph ~node ~index =
  Raw.rnode_graph_get_output graph node index

let rnode_graph_set_type_color graph type_ ~r ~g ~b =
  Raw.rnode_graph_set_type_color graph type_ r g b

let rnode_graph_set_type_style graph ~type_ ~property ~value =
  Raw.rnode_graph_set_type_style graph type_ property value

let rnode_graph_set_pin_style graph pin ~property ~value =
  Raw.rnode_graph_set_pin_style graph pin property value

let rnode_graph_connect graph ~output_pin ~input_pin =
  Raw.rnode_graph_connect graph output_pin input_pin

let rnode_graph_add_group graph title ~x ~y ~width ~height =
  Raw.rnode_graph_add_group graph title x y width height

let rnode_graph_get_group_title graph group =
  let result = Raw.rnode_graph_get_group_title graph group in
  Raven_common.Helpers.text_of_opt result

let rnode_graph_set_group_rect graph group ~x ~y ~width ~height =
  Raw.rnode_graph_set_group_rect graph group x y width height

let rnode_graph_get_group_rect graph group =
  let x_out = allocate float (0.0) in
  let y_out = allocate float (0.0) in
  let width_out = allocate float (0.0) in
  let height_out = allocate float (0.0) in
  Raw.rnode_graph_get_group_rect graph group x_out y_out width_out height_out;
  (!@x_out, !@y_out, !@width_out, !@height_out)

let rnode_graph_set_group_color graph group ~r ~g ~b =
  Raw.rnode_graph_set_group_color graph group r g b

let rnode_graph_get_group_at graph ~x ~y =
  Raw.rnode_graph_get_group_at graph x y

let rnode_graph_set_view graph ~center_x ~center_y ~zoom =
  Raw.rnode_graph_set_view graph center_x center_y zoom

let rnode_graph_get_view graph =
  let center_x_out = allocate float (0.0) in
  let center_y_out = allocate float (0.0) in
  let zoom_out = allocate float (0.0) in
  Raw.rnode_graph_get_view graph center_x_out center_y_out zoom_out;
  (!@center_x_out, !@center_y_out, !@zoom_out)

let rnode_graph_to_canvas graph ~x ~y =
  let canvas_x_out = allocate float (0.0) in
  let canvas_y_out = allocate float (0.0) in
  Raw.rnode_graph_to_canvas graph x y canvas_x_out canvas_y_out;
  (!@canvas_x_out, !@canvas_y_out)

let rnode_graph_from_canvas graph ~canvas_x ~canvas_y =
  let x_out = allocate float (0.0) in
  let y_out = allocate float (0.0) in
  Raw.rnode_graph_from_canvas graph canvas_x canvas_y x_out y_out;
  (!@x_out, !@y_out)

let rnode_graph_get_node_at graph ~x ~y =
  Raw.rnode_graph_get_node_at graph x y

let rnode_graph_get_pin_at graph ~x ~y =
  Raw.rnode_graph_get_pin_at graph x y

let rnode_graph_get_link_at graph ~x ~y =
  Raw.rnode_graph_get_link_at graph x y

let rnode_graph_set_node_active_color graph node ~r ~g ~b =
  Raw.rnode_graph_set_node_active_color graph node r g b

let rnode_graph_set_pin_emphasis graph ~pin ~emphasis =
  Raw.rnode_graph_set_pin_emphasis graph pin emphasis

let rnode_graph_get_tag_at graph ~x ~y =
  Raw.rnode_graph_get_tag_at graph x y

let rnode_graph_set_node_badge_color graph node ~r ~g ~b =
  Raw.rnode_graph_set_node_badge_color graph node r g b

let rblock_editor_add_kind editor ~name ~label shape category =
  Raw.rblock_editor_add_kind editor name label shape category

let rblock_editor_set_category_color editor category ~r ~g ~b =
  Raw.rblock_editor_set_category_color editor category r g b

let rblock_editor_add_block editor kind ~x ~y =
  Raw.rblock_editor_add_block editor kind x y

let rblock_editor_attach editor ~block ~target ~place ~index =
  Raw.rblock_editor_attach editor block target place index

let rblock_editor_detach editor block ~x ~y =
  Raw.rblock_editor_detach editor block x y

let rblock_editor_get_body editor ~block ~mouth =
  Raw.rblock_editor_get_body editor block mouth

let rblock_editor_get_input editor ~block ~slot =
  Raw.rblock_editor_get_input editor block slot

let rblock_editor_get_value editor ~block ~slot =
  Raw.rblock_editor_get_value editor block slot

let rblock_editor_set_value editor ~block ~slot value =
  Raw.rblock_editor_set_value editor block slot value

let rblock_editor_get_parent editor block =
  let place_out = allocate int (0) in
  let index_out = allocate int (0) in
  let result = Raw.rblock_editor_get_parent editor block place_out index_out in
  (result, !@place_out, !@index_out)

let rblock_editor_get_position editor block =
  let x_out = allocate float (0.0) in
  let y_out = allocate float (0.0) in
  Raw.rblock_editor_get_position editor block x_out y_out;
  (!@x_out, !@y_out)

let rblock_editor_save editor =
  let result = Raw.rblock_editor_save editor in
  Raven_common.Helpers.text_of_opt result

let rblock_editor_set_kind_label editor ~kind ~label =
  Raw.rblock_editor_set_kind_label editor kind label

let rblock_editor_get_view editor =
  let x_out = allocate float (0.0) in
  let y_out = allocate float (0.0) in
  let zoom_out = allocate float (0.0) in
  Raw.rblock_editor_get_view editor x_out y_out zoom_out;
  (!@x_out, !@y_out, !@zoom_out)

let rblock_editor_set_view editor ~x ~y ~zoom =
  Raw.rblock_editor_set_view editor x y zoom

let rdiff_unified ~left ~right ~left_name ~right_name ~context ~flags =
  let size_out = allocate size_t (Unsigned.Size_t.of_int 0) in
  let result = Raw.rdiff_unified left right left_name right_name context flags size_out in
  (result, !@size_out)

let rdiff_count_changes ~left ~right flags =
  Raw.rdiff_count_changes left right flags

let rdiff_view_set_texts diff_view ~left ~right =
  Raw.rdiff_view_set_texts diff_view left right

let rdiff_view_set_names diff_view ~left_name ~right_name =
  Raw.rdiff_view_set_names diff_view left_name right_name

let rdiff_view_load_files diff_view ~left_path ~right_path =
  Raw.rdiff_view_load_files diff_view left_path right_path

let rdiff_view_get_change diff_view change =
  let left_line_out = allocate int (0) in
  let left_count_out = allocate int (0) in
  let right_line_out = allocate int (0) in
  let right_count_out = allocate int (0) in
  let result = Raw.rdiff_view_get_change diff_view change left_line_out left_count_out right_line_out right_count_out in
  (result, !@left_line_out, !@left_count_out, !@right_line_out, !@right_count_out)

let rdiff_view_get_row diff_view row =
  let left_line_out = allocate int (0) in
  let right_line_out = allocate int (0) in
  let result = Raw.rdiff_view_get_row diff_view row left_line_out right_line_out in
  (result, !@left_line_out, !@right_line_out)

let rdiff_view_get_row_text diff_view ~row ~side =
  let result = Raw.rdiff_view_get_row_text diff_view row side in
  Raven_common.Helpers.text_of_opt result

let rdiff_view_add_annotation diff_view ~side ~line text =
  Raw.rdiff_view_add_annotation diff_view side line text

let rdiff_view_get_selected_text diff_view =
  let result = Raw.rdiff_view_get_selected_text diff_view in
  Raven_common.Helpers.text_of_opt result

let rmermaid_view_get_source view =
  let result = Raw.rmermaid_view_get_source view in
  Raven_common.Helpers.text_of_opt result

let rmermaid_view_get_error view =
  let result = Raw.rmermaid_view_get_error view in
  Raven_common.Helpers.text_of_opt result

let rmermaid_view_get_summary view =
  let result = Raw.rmermaid_view_get_summary view in
  Raven_common.Helpers.text_of_opt result

let rmermaid_view_get_node view index =
  let id_out = allocate (ptr char) (from_voidp char null) in
  let label_out = allocate (ptr char) (from_voidp char null) in
  let x_out = allocate float (0.0) in
  let y_out = allocate float (0.0) in
  let width_out = allocate float (0.0) in
  let height_out = allocate float (0.0) in
  let result = Raw.rmermaid_view_get_node view index id_out label_out x_out y_out width_out height_out in
  (result, (match !@id_out with pointer when is_null pointer -> None | pointer -> Some (Raven_common.Helpers.text pointer)), (match !@label_out with pointer when is_null pointer -> None | pointer -> Some (Raven_common.Helpers.text pointer)), !@x_out, !@y_out, !@width_out, !@height_out)

let rmermaid_view_get_edge view index =
  let from_out = allocate int (0) in
  let to__out = allocate int (0) in
  let label_out = allocate (ptr char) (from_voidp char null) in
  let result = Raw.rmermaid_view_get_edge view index from_out to__out label_out in
  (result, !@from_out, !@to__out, (match !@label_out with pointer when is_null pointer -> None | pointer -> Some (Raven_common.Helpers.text pointer)))

let rmermaid_view_get_diagram_size view =
  let width_out = allocate float (0.0) in
  let height_out = allocate float (0.0) in
  Raw.rmermaid_view_get_diagram_size view width_out height_out;
  (!@width_out, !@height_out)

let rmermaid_view_to_svg view =
  let size_out = allocate size_t (Unsigned.Size_t.of_int 0) in
  let result = Raw.rmermaid_view_to_svg view size_out in
  (result, !@size_out)

let rmermaid_check source =
  let error_line_out = allocate int (0) in
  let result = Raw.rmermaid_check source error_line_out in
  (result, !@error_line_out)

let rmermaid_check_message source =
  let size_out = allocate size_t (Unsigned.Size_t.of_int 0) in
  let result = Raw.rmermaid_check_message source size_out in
  (result, !@size_out)
