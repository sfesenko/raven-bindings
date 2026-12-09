(* Generated from the C headers by tools/bindgen (Raven 0.3): do not edit. *)
[@@@warning "-33"]

open Ctypes
open Raven_common.Types

module Chunk1 (F : Ctypes.FOREIGN) = struct
  open F
  let rwindow_create_from_xml = foreign "Rwindow_create_from_xml" (string @-> size_t @-> returning (rid))
  let rwindow_create_from_xml_file = foreign "Rwindow_create_from_xml_file" (string @-> returning (rid))
  let rwidget_create_from_xml = foreign "Rwidget_create_from_xml" (string @-> size_t @-> returning (rid))
  let rwidget_create_from_xml_file = foreign "Rwidget_create_from_xml_file" (string @-> returning (rid))
  let rxml_set_base_path = foreign "Rxml_set_base_path" (string_opt @-> returning (void))
  let rxml_set_auto_load = foreign "Rxml_set_auto_load" (Raven_common.Helpers.bool_typ @-> returning (void))
  let rxml_get_auto_load = foreign "Rxml_get_auto_load" (void @-> returning (Raven_common.Helpers.bool_typ))
  let rxml_set_live_reload = foreign "Rxml_set_live_reload" (Raven_common.Helpers.bool_typ @-> returning (void))
  let rxml_get_live_reload = foreign "Rxml_get_live_reload" (void @-> returning (Raven_common.Helpers.bool_typ))
  let rxml_set_reload_callback = foreign "Rxml_set_reload_callback" (r_xml_reload_callback @-> ptr void @-> returning (void))
  let rxml_check_files = foreign "Rxml_check_files" (void @-> returning (int))
  let rxml_register_widgets = foreign "Rxml_register_widgets" (string @-> size_t @-> returning (int))
  let rxml_register_widgets_from_file = foreign "Rxml_register_widgets_from_file" (string @-> returning (int))
  let rxml_unregister_widget = foreign "Rxml_unregister_widget" (string @-> returning (void))
  let rxml_is_widget_registered = foreign "Rxml_is_widget_registered" (string @-> returning (Raven_common.Helpers.bool_typ))
  let rxml_get_registered_widget_count = foreign "Rxml_get_registered_widget_count" (void @-> returning (int))
end

module Chunk2 (F : Ctypes.FOREIGN) = struct
  open F
  let rxml_get_registered_widget_name = foreign "Rxml_get_registered_widget_name" (int @-> returning (string_opt))
  let rxml_register_tag = foreign "Rxml_register_tag" (string @-> r_xml_tag_create_callback @-> r_xml_tag_attribute_callback @-> ptr void @-> returning (Raven_common.Helpers.bool_typ))
  let rxml_unregister_tag = foreign "Rxml_unregister_tag" (string @-> returning (void))
  let rxml_is_tag_registered = foreign "Rxml_is_tag_registered" (string @-> returning (Raven_common.Helpers.bool_typ))
  let rxml_resolve_path = foreign "Rxml_resolve_path" (string @-> returning (Raven_common.Helpers.text_typ))
  let rwidget_set_attribute = foreign "Rwidget_set_attribute" (rid @-> string @-> string @-> returning (Raven_common.Helpers.bool_typ))
  let rxml_document_create = foreign "Rxml_document_create" (string @-> returning (rid))
  let rxml_document_parse = foreign "Rxml_document_parse" (string @-> size_t @-> ptr r_xml_error @-> returning (rid))
  let rxml_document_load = foreign "Rxml_document_load" (string @-> returning (rid))
  let rxml_document_destroy = foreign "Rxml_document_destroy" (rid @-> returning (void))
  let rxml_document_is_valid = foreign "Rxml_document_is_valid" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rxml_document_get_root = foreign "Rxml_document_get_root" (rid @-> returning (rid))
  let rxml_document_to_string = foreign "Rxml_document_to_string" (rid @-> returning (string_opt))
  let rxml_document_save = foreign "Rxml_document_save" (rid @-> string @-> returning (int))
  let rxml_document_create_widget = foreign "Rxml_document_create_widget" (rid @-> returning (rid))
  let rxml_document_create_window = foreign "Rxml_document_create_window" (rid @-> returning (rid))
end

module Chunk3 (F : Ctypes.FOREIGN) = struct
  open F
  let rxml_node_is_valid = foreign "Rxml_node_is_valid" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rxml_node_get_document = foreign "Rxml_node_get_document" (rid @-> returning (rid))
  let rxml_node_get_tag = foreign "Rxml_node_get_tag" (rid @-> returning (Raven_common.Helpers.text_typ))
  let rxml_node_set_tag = foreign "Rxml_node_set_tag" (rid @-> string @-> returning (void))
  let rxml_node_is_comment = foreign "Rxml_node_is_comment" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rxml_node_get_text = foreign "Rxml_node_get_text" (rid @-> returning (Raven_common.Helpers.text_typ))
  let rxml_node_set_text = foreign "Rxml_node_set_text" (rid @-> string @-> returning (void))
  let rxml_node_get_parent = foreign "Rxml_node_get_parent" (rid @-> returning (rid))
  let rxml_node_get_child_count = foreign "Rxml_node_get_child_count" (rid @-> returning (int))
  let rxml_node_get_child = foreign "Rxml_node_get_child" (rid @-> int @-> returning (rid))
  let rxml_node_get_index = foreign "Rxml_node_get_index" (rid @-> returning (int))
  let rxml_node_add_child = foreign "Rxml_node_add_child" (rid @-> string @-> int @-> returning (rid))
  let rxml_node_add_comment = foreign "Rxml_node_add_comment" (rid @-> string @-> int @-> returning (rid))
  let rxml_node_add_xml = foreign "Rxml_node_add_xml" (rid @-> string @-> size_t @-> int @-> returning (rid))
  let rxml_node_remove = foreign "Rxml_node_remove" (rid @-> returning (void))
  let rxml_node_move = foreign "Rxml_node_move" (rid @-> rid @-> int @-> returning (Raven_common.Helpers.bool_typ))
end

module Chunk4 (F : Ctypes.FOREIGN) = struct
  open F
  let rxml_node_duplicate = foreign "Rxml_node_duplicate" (rid @-> returning (rid))
  let rxml_node_to_string = foreign "Rxml_node_to_string" (rid @-> returning (Raven_common.Helpers.text_typ))
  let rxml_node_get_attribute_count = foreign "Rxml_node_get_attribute_count" (rid @-> returning (int))
  let rxml_node_get_attribute_name = foreign "Rxml_node_get_attribute_name" (rid @-> int @-> returning (string_opt))
  let rxml_node_get_attribute_value = foreign "Rxml_node_get_attribute_value" (rid @-> int @-> returning (string_opt))
  let rxml_node_get_attribute = foreign "Rxml_node_get_attribute" (rid @-> string @-> returning (string_opt))
  let rxml_node_set_attribute = foreign "Rxml_node_set_attribute" (rid @-> string @-> string_opt @-> returning (void))
  let rxml_node_get_line = foreign "Rxml_node_get_line" (rid @-> returning (int))
  let rxml_node_get_widget = foreign "Rxml_node_get_widget" (rid @-> returning (rid))
  let rwidget_get_xml_node = foreign "Rwidget_get_xml_node" (rid @-> returning (rid))
  let rxml_get_tag_count = foreign "Rxml_get_tag_count" (void @-> returning (int))
  let rxml_get_tag_name = foreign "Rxml_get_tag_name" (int @-> returning (string_opt))
  let rxml_get_tag_description = foreign "Rxml_get_tag_description" (string @-> returning (Raven_common.Helpers.text_typ))
  let rxml_get_tag_children = foreign "Rxml_get_tag_children" (string @-> returning (int))
  let rxml_get_attribute_count = foreign "Rxml_get_attribute_count" (string @-> returning (int))
  let rxml_get_attribute_info = foreign "Rxml_get_attribute_info" (string @-> int @-> ptr r_xml_attribute_info @-> returning (int))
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
