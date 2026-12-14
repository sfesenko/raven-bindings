(* Generated from the C headers by tools/bindgen: do not edit. *)

open Ctypes

module Raw = struct
  module Impl = Raven_static_desc.Raven_static_xml_desc.Functions (Raven_static_xml_bindings)
  include Impl
end

include Raw
include Raven_common.Xml_helpers.Make (Raw)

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
