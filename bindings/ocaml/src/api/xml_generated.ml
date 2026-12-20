(* Generated from the C headers by tools/bindgen (Raven 0.3): do not edit. *)


let widget_create_from_xml xml =
  let rid = Raw_xml.rwidget_create_from_xml (xml) in
  if Internal.is_valid_rid rid then
    Ok (Internal.widget_of_rid rid)
  else Error (Error.last_or "Rwidget_create_from_xml")

let widget_create_from_xml_file path =
  let rid = Raw_xml.rwidget_create_from_xml_file (path) in
  if Internal.is_valid_rid rid then
    Ok (Internal.widget_of_rid rid)
  else Error (Error.last_or "Rwidget_create_from_xml_file")

let set_base_path path =
  Raw_xml.rxml_set_base_path (path)

let set_auto_load enabled =
  Raw_xml.rxml_set_auto_load (enabled)

let get_auto_load () =
  Raw_xml.rxml_get_auto_load ()

let set_live_reload enabled =
  Raw_xml.rxml_set_live_reload (enabled)

let get_live_reload () =
  Raw_xml.rxml_get_live_reload ()

let check_files () =
  Raw_xml.rxml_check_files ()

let register_widgets xml =
  Raw_xml.rxml_register_widgets (xml)

let register_widgets_from_file path =
  Raw_xml.rxml_register_widgets_from_file (path)

let unregister_widget name =
  Raw_xml.rxml_unregister_widget (name)

let is_widget_registered name =
  Raw_xml.rxml_is_widget_registered (name)

let get_registered_widget_count () =
  Raw_xml.rxml_get_registered_widget_count ()

let get_registered_widget_name index =
  Raw_xml.rxml_get_registered_widget_name (index)

let unregister_tag tag =
  Raw_xml.rxml_unregister_tag (tag)

let is_tag_registered tag =
  Raw_xml.rxml_is_tag_registered (tag)

let resolve_path path =
  Raw_xml.rxml_resolve_path (path)

let widget_set_attribute widget ~name ~value =
  if not ((Internal.is_valid_widget widget)) then false
  else
    Raw_xml.rwidget_set_attribute (Internal.widget_raw_rid widget) ~name:(name) ~value:(value)

let document_create root_tag =
  let rid = Raw_xml.rxml_document_create (root_tag) in
  if Internal.is_valid_rid rid then
    Ok (Internal.document_of_rid rid)
  else Error (Error.last_or "Rxml_document_create")

let document_load path =
  let rid = Raw_xml.rxml_document_load (path) in
  if Internal.is_valid_rid rid then
    Ok (Internal.document_of_rid rid)
  else Error (Error.last_or "Rxml_document_load")

let document_destroy document =
  if not ((Internal.is_valid_document document)) then ()
  else
    begin
      Raw_xml.rxml_document_destroy (Internal.document_raw_rid document);
      Internal.mark_document_destroyed document
    end

let document_is_valid document =
  if not ((Internal.is_valid_document document)) then false
  else
    Raw_xml.rxml_document_is_valid (Internal.document_raw_rid document)

let document_get_root document =
  if not ((Internal.is_valid_document document)) then None
  else
    let rid = Raw_xml.rxml_document_get_root (Internal.document_raw_rid document) in
    if Internal.is_valid_rid rid then
      Some (Internal.xml_node_of_rid rid)
    else None

let document_to_string document =
  if not ((Internal.is_valid_document document)) then None
  else
    Raw_xml.rxml_document_to_string (Internal.document_raw_rid document)

let document_save document path =
  if not ((Internal.is_valid_document document)) then 0
  else
    Raw_xml.rxml_document_save (Internal.document_raw_rid document) (path)

let document_create_widget document =
  if not ((Internal.is_valid_document document)) then Error (Error.invalid_handle "Rxml_document_create_widget")
  else
    let rid = Raw_xml.rxml_document_create_widget (Internal.document_raw_rid document) in
    if Internal.is_valid_rid rid then
      Ok (Internal.widget_of_rid rid)
    else Error (Error.last_or "Rxml_document_create_widget")

let document_create_window document =
  if not ((Internal.is_valid_document document)) then Error (Error.invalid_handle "Rxml_document_create_window")
  else
    let rid = Raw_xml.rxml_document_create_window (Internal.document_raw_rid document) in
    if Internal.is_valid_rid rid then
      Ok (Internal.window_of_rid rid)
    else Error (Error.last_or "Rxml_document_create_window")

let node_is_valid node =
  if not ((Internal.is_valid_xml_node node)) then false
  else
    Raw_xml.rxml_node_is_valid (Internal.xml_node_raw_rid node)

let node_get_document node =
  if not ((Internal.is_valid_xml_node node)) then None
  else
    let rid = Raw_xml.rxml_node_get_document (Internal.xml_node_raw_rid node) in
    if Internal.is_valid_rid rid then
      Some (Internal.document_of_rid rid)
    else None

let node_get_tag node =
  if not ((Internal.is_valid_xml_node node)) then ""
  else
    Raw_xml.rxml_node_get_tag (Internal.xml_node_raw_rid node)

let node_set_tag node tag =
  if not ((Internal.is_valid_xml_node node)) then ()
  else
    Raw_xml.rxml_node_set_tag (Internal.xml_node_raw_rid node) (tag)

let node_is_comment node =
  if not ((Internal.is_valid_xml_node node)) then false
  else
    Raw_xml.rxml_node_is_comment (Internal.xml_node_raw_rid node)

let node_get_text node =
  if not ((Internal.is_valid_xml_node node)) then ""
  else
    Raw_xml.rxml_node_get_text (Internal.xml_node_raw_rid node)

let node_set_text node text =
  if not ((Internal.is_valid_xml_node node)) then ()
  else
    Raw_xml.rxml_node_set_text (Internal.xml_node_raw_rid node) (text)

let node_get_parent node =
  if not ((Internal.is_valid_xml_node node)) then None
  else
    let rid = Raw_xml.rxml_node_get_parent (Internal.xml_node_raw_rid node) in
    if Internal.is_valid_rid rid then
      Some (Internal.xml_node_of_rid rid)
    else None

let node_get_child_count node =
  if not ((Internal.is_valid_xml_node node)) then 0
  else
    Raw_xml.rxml_node_get_child_count (Internal.xml_node_raw_rid node)

let node_get_child node index =
  if not ((Internal.is_valid_xml_node node)) then None
  else
    let rid = Raw_xml.rxml_node_get_child (Internal.xml_node_raw_rid node) (index) in
    if Internal.is_valid_rid rid then
      Some (Internal.xml_node_of_rid rid)
    else None

let node_get_index node =
  if not ((Internal.is_valid_xml_node node)) then 0
  else
    Raw_xml.rxml_node_get_index (Internal.xml_node_raw_rid node)

let node_add_child parent tag index =
  if not ((Internal.is_valid_xml_node parent)) then Error (Error.invalid_handle "Rxml_node_add_child")
  else
    let rid = Raw_xml.rxml_node_add_child (Internal.xml_node_raw_rid parent) (tag) (index) in
    if Internal.is_valid_rid rid then
      Ok (Internal.xml_node_of_rid rid)
    else Error (Error.last_or "Rxml_node_add_child")

let node_add_comment parent text index =
  if not ((Internal.is_valid_xml_node parent)) then Error (Error.invalid_handle "Rxml_node_add_comment")
  else
    let rid = Raw_xml.rxml_node_add_comment (Internal.xml_node_raw_rid parent) (text) (index) in
    if Internal.is_valid_rid rid then
      Ok (Internal.xml_node_of_rid rid)
    else Error (Error.last_or "Rxml_node_add_comment")

let node_add_xml parent xml index =
  if not ((Internal.is_valid_xml_node parent)) then Error (Error.invalid_handle "Rxml_node_add_xml")
  else
    let rid = Raw_xml.rxml_node_add_xml (Internal.xml_node_raw_rid parent) (xml) (index) in
    if Internal.is_valid_rid rid then
      Ok (Internal.xml_node_of_rid rid)
    else Error (Error.last_or "Rxml_node_add_xml")

let node_remove node =
  if not ((Internal.is_valid_xml_node node)) then ()
  else
    Raw_xml.rxml_node_remove (Internal.xml_node_raw_rid node)

let node_move ~node ~new_parent index =
  if not ((Internal.is_valid_xml_node node) && (Internal.is_valid_xml_node new_parent)) then false
  else
    Raw_xml.rxml_node_move ~node:(Internal.xml_node_raw_rid node) ~new_parent:(Internal.xml_node_raw_rid new_parent) (index)

let node_duplicate node =
  if not ((Internal.is_valid_xml_node node)) then Error (Error.invalid_handle "Rxml_node_duplicate")
  else
    let rid = Raw_xml.rxml_node_duplicate (Internal.xml_node_raw_rid node) in
    if Internal.is_valid_rid rid then
      Ok (Internal.xml_node_of_rid rid)
    else Error (Error.last_or "Rxml_node_duplicate")

let node_to_string node =
  if not ((Internal.is_valid_xml_node node)) then ""
  else
    Raw_xml.rxml_node_to_string (Internal.xml_node_raw_rid node)

let node_get_attribute_count node =
  if not ((Internal.is_valid_xml_node node)) then 0
  else
    Raw_xml.rxml_node_get_attribute_count (Internal.xml_node_raw_rid node)

let node_get_attribute_name node index =
  if not ((Internal.is_valid_xml_node node)) then None
  else
    Raw_xml.rxml_node_get_attribute_name (Internal.xml_node_raw_rid node) (index)

let node_get_attribute_value node index =
  if not ((Internal.is_valid_xml_node node)) then None
  else
    Raw_xml.rxml_node_get_attribute_value (Internal.xml_node_raw_rid node) (index)

let node_get_attribute node name =
  if not ((Internal.is_valid_xml_node node)) then None
  else
    Raw_xml.rxml_node_get_attribute (Internal.xml_node_raw_rid node) (name)

let node_set_attribute node name value =
  if not ((Internal.is_valid_xml_node node)) then ()
  else
    Raw_xml.rxml_node_set_attribute (Internal.xml_node_raw_rid node) (name) (value)

let node_get_line node =
  if not ((Internal.is_valid_xml_node node)) then 0
  else
    Raw_xml.rxml_node_get_line (Internal.xml_node_raw_rid node)

let widget_get_xml_node widget =
  if not ((Internal.is_valid_widget widget)) then None
  else
    let rid = Raw_xml.rwidget_get_xml_node (Internal.widget_raw_rid widget) in
    if Internal.is_valid_rid rid then
      Some (Internal.xml_node_of_rid rid)
    else None

let get_tag_count () =
  Raw_xml.rxml_get_tag_count ()

let get_tag_name index =
  Raw_xml.rxml_get_tag_name (index)

let get_tag_description tag =
  Raw_xml.rxml_get_tag_description (tag)

let get_tag_children tag =
  Raw_xml.rxml_get_tag_children (tag)

let get_attribute_count tag =
  Raw_xml.rxml_get_attribute_count (tag)
