(** XML interfaces: the document tree and the windows and widgets it builds. *)

include module type of Xml_generated

(** [window_from_xml xml] builds the window the XML text describes. *)
val window_from_xml : string -> (Types.window, Error.t) result

(** [window_from_xml_file path] builds the window the XML file describes. *)
val window_from_xml_file : string -> (Types.window, Error.t) result

(** [widget_from_xml xml] builds a widget subtree from XML text. *)
val widget_from_xml : string -> (Types.widget, Error.t) result

(** The window or widget a node became the last time the document was built,
    or [None]. *)
val node_get_widget : Types.xml_node -> Types.target option

(** [document_dispose document] is [document_destroy document]. *)
val document_dispose : Types.document -> unit
