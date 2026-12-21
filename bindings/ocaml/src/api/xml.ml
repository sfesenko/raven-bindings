include Xml_generated

let install_window_hook window =
  Internal.install_window_close_hook window;
  window

let window_from_xml xml =
  let rid = Raw_xml.rwindow_create_from_xml xml in
  if Internal.is_valid_rid rid then
    Ok (install_window_hook (Internal.window_of_rid rid))
  else Error (Error.last_or "Xml.window_from_xml")

let window_from_xml_file path =
  let rid = Raw_xml.rwindow_create_from_xml_file path in
  if Internal.is_valid_rid rid then
    Ok (install_window_hook (Internal.window_of_rid rid))
  else Error (Error.last_or "Xml.window_from_xml_file")

let widget_from_xml xml =
  let rid = Raw_xml.rwidget_create_from_xml xml in
  if Internal.is_valid_rid rid then Ok (Internal.widget_of_rid rid)
  else Error (Error.last_or "Xml.widget_from_xml")

let document_create_window document =
  if not (Internal.is_valid_document document) then
    Error (Error.invalid_handle "Rxml_document_create_window")
  else
    let rid =
      Raw_xml.rxml_document_create_window (Internal.document_raw_rid document)
    in
    if Internal.is_valid_rid rid then
      Ok (install_window_hook (Internal.window_of_rid rid))
    else Error (Error.last_or "Rxml_document_create_window")

let node_get_widget node =
  if not (Internal.is_valid_xml_node node) then None
  else
    let rid = Raw_xml.rxml_node_get_widget (Internal.xml_node_to_rid node) in
    if not (Internal.is_valid_rid rid) then None
    else if Raw_window.rwindow_is_valid rid then
      Some (Types.Window_target (Internal.window_of_rid rid))
    else
      Some (Types.Widget_target (Internal.widget_of_rid rid))

(** Alias of [document_destroy], returning [unit]. *)
let document_dispose document = document_destroy document
