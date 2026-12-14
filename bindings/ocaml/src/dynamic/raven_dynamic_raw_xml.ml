(* Generated from the C headers by tools/bindgen (Raven 0.3): do not edit. *)
[@@@warning "-33"]

open Ctypes
open Raven_common.Types

(* The C calls, with the C shape: the public values below wrap them. *)
module Raw = struct
  let rwindow_create_from_xml = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwindow_create_from_xml" (string @-> size_t @-> returning (rid))
  let rwindow_create_from_xml_file = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwindow_create_from_xml_file" (string @-> returning (rid))
  let rwidget_create_from_xml = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwidget_create_from_xml" (string @-> size_t @-> returning (rid))
  let rwidget_create_from_xml_file = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwidget_create_from_xml_file" (string @-> returning (rid))
  let rxml_set_base_path = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rxml_set_base_path" (string_opt @-> returning (void))
  let rxml_set_auto_load = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rxml_set_auto_load" (Raven_common.Helpers.bool_typ @-> returning (void))
  let rxml_get_auto_load = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rxml_get_auto_load" (void @-> returning (Raven_common.Helpers.bool_typ))
  let rxml_set_live_reload = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rxml_set_live_reload" (Raven_common.Helpers.bool_typ @-> returning (void))
  let rxml_get_live_reload = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rxml_get_live_reload" (void @-> returning (Raven_common.Helpers.bool_typ))
  let rxml_set_reload_callback = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rxml_set_reload_callback" (r_xml_reload_callback @-> ptr void @-> returning (void))
  let rxml_check_files = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rxml_check_files" (void @-> returning (int))
  let rxml_register_widgets = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rxml_register_widgets" (string @-> size_t @-> returning (int))
  let rxml_register_widgets_from_file = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rxml_register_widgets_from_file" (string @-> returning (int))
  let rxml_unregister_widget = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rxml_unregister_widget" (string @-> returning (void))
  let rxml_is_widget_registered = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rxml_is_widget_registered" (string @-> returning (Raven_common.Helpers.bool_typ))
  let rxml_get_registered_widget_count = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rxml_get_registered_widget_count" (void @-> returning (int))
  let rxml_get_registered_widget_name = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rxml_get_registered_widget_name" (int @-> returning (string_opt))
  let rxml_register_tag = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rxml_register_tag" (string @-> r_xml_tag_create_callback @-> r_xml_tag_attribute_callback @-> ptr void @-> returning (Raven_common.Helpers.bool_typ))
  let rxml_unregister_tag = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rxml_unregister_tag" (string @-> returning (void))
  let rxml_is_tag_registered = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rxml_is_tag_registered" (string @-> returning (Raven_common.Helpers.bool_typ))
  let rxml_resolve_path = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rxml_resolve_path" (string @-> returning (string_opt))
  let rwidget_set_attribute = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwidget_set_attribute" (rid @-> string @-> string @-> returning (Raven_common.Helpers.bool_typ))
  let rxml_document_create = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rxml_document_create" (string @-> returning (rid))
  let rxml_document_parse = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rxml_document_parse" (string @-> size_t @-> ptr r_xml_error @-> returning (rid))
  let rxml_document_load = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rxml_document_load" (string @-> returning (rid))
  let rxml_document_destroy = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rxml_document_destroy" (rid @-> returning (void))
  let rxml_document_is_valid = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rxml_document_is_valid" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rxml_document_get_root = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rxml_document_get_root" (rid @-> returning (rid))
  let rxml_document_to_string = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rxml_document_to_string" (rid @-> returning (string_opt))
  let rxml_document_save = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rxml_document_save" (rid @-> string @-> returning (int))
  let rxml_document_create_widget = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rxml_document_create_widget" (rid @-> returning (rid))
  let rxml_document_create_window = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rxml_document_create_window" (rid @-> returning (rid))
  let rxml_node_is_valid = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rxml_node_is_valid" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rxml_node_get_document = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rxml_node_get_document" (rid @-> returning (rid))
  let rxml_node_get_tag = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rxml_node_get_tag" (rid @-> returning (string_opt))
  let rxml_node_set_tag = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rxml_node_set_tag" (rid @-> string @-> returning (void))
  let rxml_node_is_comment = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rxml_node_is_comment" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rxml_node_get_text = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rxml_node_get_text" (rid @-> returning (string_opt))
  let rxml_node_set_text = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rxml_node_set_text" (rid @-> string @-> returning (void))
  let rxml_node_get_parent = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rxml_node_get_parent" (rid @-> returning (rid))
  let rxml_node_get_child_count = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rxml_node_get_child_count" (rid @-> returning (int))
  let rxml_node_get_child = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rxml_node_get_child" (rid @-> int @-> returning (rid))
  let rxml_node_get_index = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rxml_node_get_index" (rid @-> returning (int))
  let rxml_node_add_child = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rxml_node_add_child" (rid @-> string @-> int @-> returning (rid))
  let rxml_node_add_comment = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rxml_node_add_comment" (rid @-> string @-> int @-> returning (rid))
  let rxml_node_add_xml = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rxml_node_add_xml" (rid @-> string @-> size_t @-> int @-> returning (rid))
  let rxml_node_remove = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rxml_node_remove" (rid @-> returning (void))
  let rxml_node_move = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rxml_node_move" (rid @-> rid @-> int @-> returning (Raven_common.Helpers.bool_typ))
  let rxml_node_duplicate = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rxml_node_duplicate" (rid @-> returning (rid))
  let rxml_node_to_string = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rxml_node_to_string" (rid @-> returning (string_opt))
  let rxml_node_get_attribute_count = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rxml_node_get_attribute_count" (rid @-> returning (int))
  let rxml_node_get_attribute_name = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rxml_node_get_attribute_name" (rid @-> int @-> returning (string_opt))
  let rxml_node_get_attribute_value = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rxml_node_get_attribute_value" (rid @-> int @-> returning (string_opt))
  let rxml_node_get_attribute = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rxml_node_get_attribute" (rid @-> string @-> returning (string_opt))
  let rxml_node_set_attribute = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rxml_node_set_attribute" (rid @-> string @-> string_opt @-> returning (void))
  let rxml_node_get_line = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rxml_node_get_line" (rid @-> returning (int))
  let rxml_node_get_widget = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rxml_node_get_widget" (rid @-> returning (rid))
  let rwidget_get_xml_node = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwidget_get_xml_node" (rid @-> returning (rid))
  let rxml_get_tag_count = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rxml_get_tag_count" (void @-> returning (int))
  let rxml_get_tag_name = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rxml_get_tag_name" (int @-> returning (string_opt))
  let rxml_get_tag_description = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rxml_get_tag_description" (string @-> returning (string_opt))
  let rxml_get_tag_children = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rxml_get_tag_children" (string @-> returning (int))
  let rxml_get_attribute_count = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rxml_get_attribute_count" (string @-> returning (int))
  let rxml_get_attribute_info = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rxml_get_attribute_info" (string @-> int @-> ptr r_xml_attribute_info @-> returning (int))
end

include Raw

let rwindow_create_from_xml xml =
  Raw.rwindow_create_from_xml xml (Unsigned.Size_t.of_int (String.length xml))

let rwidget_create_from_xml xml =
  Raw.rwidget_create_from_xml xml (Unsigned.Size_t.of_int (String.length xml))

let rxml_register_widgets xml =
  Raw.rxml_register_widgets xml (Unsigned.Size_t.of_int (String.length xml))

let rxml_resolve_path path =
  let result = Raw.rxml_resolve_path path in
  Raven_common.Helpers.text_of_opt result

let rwidget_set_attribute widget ~name ~value =
  Raw.rwidget_set_attribute widget name value

let rxml_document_parse xml =
  let error_out = Raven_common.Helpers.make_zeroed Raven_common.Types.r_xml_error in
  let result = Raw.rxml_document_parse xml (Unsigned.Size_t.of_int (String.length xml)) (addr error_out) in
  (result, error_out)

let rxml_node_get_tag node =
  let result = Raw.rxml_node_get_tag node in
  Raven_common.Helpers.text_of_opt result

let rxml_node_get_text node =
  let result = Raw.rxml_node_get_text node in
  Raven_common.Helpers.text_of_opt result

let rxml_node_add_xml parent xml index =
  Raw.rxml_node_add_xml parent xml (Unsigned.Size_t.of_int (String.length xml)) index

let rxml_node_move ~node ~new_parent index =
  Raw.rxml_node_move node new_parent index

let rxml_node_to_string node =
  let result = Raw.rxml_node_to_string node in
  Raven_common.Helpers.text_of_opt result

let rxml_get_tag_description tag =
  let result = Raw.rxml_get_tag_description tag in
  Raven_common.Helpers.text_of_opt result

let rxml_get_attribute_info tag index =
  let info_out = Raven_common.Helpers.make_zeroed Raven_common.Types.r_xml_attribute_info in
  let result = Raw.rxml_get_attribute_info tag index (addr info_out) in
  (result, info_out)
