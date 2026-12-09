(* Generated from the C headers by tools/bindgen (Raven 0.3): do not edit. *)
[@@@warning "-33"]

open Ctypes
open Raven_common.Types

(** Creates a window from a document whose root element is <Window>.
    xml  UTF-8 text. It does not need to be null-terminated.
    size Size of the text in bytes.
    Returns: The window, or R_INVALID_ID. Parse errors are reported with
            their line and column through the error callback (R_ERROR_XML).

    The length of [xml] is used.
*)
val rwindow_create_from_xml : string -> rid

val rwindow_create_from_xml_file : string -> rid

(** Creates a widget tree from a document whose root element is a
    widget. The caller owns the returned widget until it is added to a parent.

    The length of [xml] is used.
*)
val rwidget_create_from_xml : string -> rid

val rwidget_create_from_xml_file : string -> rid

(** A folder looked into after the one of the document (see above),
    and the first one for the documents given from memory. NULL or "": none.
*)
val rxml_set_base_path : string option -> unit

(** Turns auto-loading on or off (see above). It is on by default;
    the environment variable RAVEN_AUTO_LOAD=0 turns it off without
    rebuilding. Turned off, the register functions are the only way in;
    the places where paths are looked for stay the same.
*)
val rxml_set_auto_load : bool -> unit

val rxml_get_auto_load : unit -> bool

(** Turns live reload on or off. It is on by default, except in
    the browser (Emscripten), where watching files would keep the page
    drawing; the environment variable RAVEN_LIVE_RELOAD=0 or 1 changes the
    default without rebuilding. When off, files are never looked at again.
*)
val rxml_set_live_reload : bool -> unit

val rxml_get_live_reload : unit -> bool

val rxml_set_reload_callback : r_xml_reload_callback option -> unit ptr -> unit

(** Looks at the files now, without waiting for the next look
    (there are five per second), even when live reload is off.
    Returns: The number of files found changed.
*)
val rxml_check_files : unit -> int

(** Reads the <Widget Name="..."> declarations of a document (its
    root, or the children of a <Widgets> root) so that the tags they
    declare can be used in the documents loaded afterwards.
    Returns: The number of tags declared.

    The length of [xml] is used.
*)
val rxml_register_widgets : string -> int

val rxml_register_widgets_from_file : string -> int

val rxml_unregister_widget : string -> unit

val rxml_is_widget_registered : string -> bool

(** The declared tags, for tools that list them. *)
val rxml_get_registered_widget_count : unit -> int

val rxml_get_registered_widget_name : int -> string option

(** Registers a tag (or replaces what it was registered with).
    Returns: R_FALSE when the name is the one of a widget of Raven, or when too many tags are registered (64).
*)
val rxml_register_tag : string -> r_xml_tag_create_callback option -> r_xml_tag_attribute_callback option -> unit ptr -> bool

val rxml_unregister_tag : string -> unit

val rxml_is_tag_registered : string -> bool

(** The path of a file named in a document: as the attributes
    Source of Raven read it, looked for where files are looked for (see
    Rxml_set_base_path): the folder of the document being loaded (while it
    loads) and its subfolders, the base path, the current folder, PATH.
    When no place holds it, the path it would have next to the document
    (else in the base path). For the attributes of the tags made by code
    that name files.
    Returns: The path; valid until the next call.
*)
val rxml_resolve_path : string -> string

(** Sets a property from text, with the names and value syntax of the
    XML attributes. Handy for scripting and data-driven tools.
    Returns: R_TRUE when the attribute exists for this widget and the value is valid.
*)
val rwidget_set_attribute : rid -> name:string -> value:string -> bool

(** A new document with one element. *)
val rxml_document_create : string -> rid

(** Reads a text into a document. Comments are kept.
    error When not NULL, a mistake in the text is described there
    and nothing is reported; when NULL it goes to the error callback.
    Returns: The document, or R_INVALID_ID.

    Returns (result, error).
    The length of [xml] is used.
    In OCaml the error is always returned, so a text that cannot be parsed
    does not reach [Core.error_set_callback]: read the second component.
*)
val rxml_document_parse : string -> rid * r_xml_error structure

(** Reads a file. The paths written in it are relative to its folder. *)
val rxml_document_load : string -> rid

(** Releases a document and its nodes. What was built from it lives on. *)
val rxml_document_destroy : rid -> unit

val rxml_document_is_valid : rid -> bool

val rxml_document_get_root : rid -> rid

(** Writes the document as text, one element per line, indented
    with tabs. Rxml_node_get_line then says where each node was written.
    Returns: The text, valid until the next call for this document or its destruction.
*)
val rxml_document_to_string : rid -> string option

val rxml_document_save : rid -> string -> int

(** Builds the widgets the document describes, as
    Rwidget_create_from_xml does. When the root is a <Window>, builds what
    the window would show (R_INVALID_ID when it is empty).
*)
val rxml_document_create_widget : rid -> rid

(** Builds the window the document describes, as Rwindow_create_from_xml does. *)
val rxml_document_create_window : rid -> rid

val rxml_node_is_valid : rid -> bool

val rxml_node_get_document : rid -> rid

(** Returns: The tag of an element, "" for a comment. *)
val rxml_node_get_tag : rid -> string

val rxml_node_set_tag : rid -> string -> unit

val rxml_node_is_comment : rid -> bool

(** The text inside an element (<Label>this</Label>), or the text of a comment. *)
val rxml_node_get_text : rid -> string

val rxml_node_set_text : rid -> string -> unit

val rxml_node_get_parent : rid -> rid

val rxml_node_get_child_count : rid -> int

val rxml_node_get_child : rid -> int -> rid

(** Returns: The place of a node among the children of its parent; 0 for the root. *)
val rxml_node_get_index : rid -> int

(** index Where among the children; -1 for the end.
    Returns: The new node; R_INVALID_ID (R_ERROR_XML) when it would be nested
            deeper than a document can be: 256 levels under the root, as
            when a text is read. The same holds for the functions below.
*)
val rxml_node_add_child : rid -> string -> int -> rid

val rxml_node_add_comment : rid -> string -> int -> rid

(** Reads a piece of XML (one element and what it contains) and
    adds it: what a palette, a paste or a template inserts.

    The length of [xml] is used.
*)
val rxml_node_add_xml : rid -> string -> int -> rid

(** Removes a node and what it contains. The root stays. *)
val rxml_node_remove : rid -> unit

(** Moves a node, with what it contains, under another parent of
    the same document or elsewhere under its own.
    index Where among the children of the new parent, counted once the node has left its place; -1 for the end.
    Returns: R_FALSE when it cannot be done (the root, a parent that is inside the node, or a place too deep).
*)
val rxml_node_move : node:rid -> new_parent:rid -> int -> bool

(** Copies a node and what it contains, right after it. Returns the copy. *)
val rxml_node_duplicate : rid -> rid

(** The node as text. Valid until the next call for this document. *)
val rxml_node_to_string : rid -> string

val rxml_node_get_attribute_count : rid -> int

val rxml_node_get_attribute_name : rid -> int -> string option

val rxml_node_get_attribute_value : rid -> int -> string option

(** Returns: The value of an attribute (names are compared without case), or NULL when the node does not have it. *)
val rxml_node_get_attribute : rid -> string -> string option

(** Sets an attribute, added after the others when it is new. A NULL value removes it. *)
val rxml_node_set_attribute : rid -> string -> string option -> unit

(** Returns: The line of the node, starting at 1, in the text the document
    was read from or last written to; 0 for a node added since.
*)
val rxml_node_get_line : rid -> int

(** Returns: The widget (the window, for a <Window>) the node became the
    last time the document was built, or R_INVALID_ID: never built,
    destroyed since, or not a widget (an <Item>, a comment). A tag declared
    with <Widget> gives the widget it stands for.
*)
val rxml_node_get_widget : rid -> rid

(** Returns: The node a widget was built from, or R_INVALID_ID: not built
    from a document, or the document is gone. The widgets inside a tag
    declared with <Widget> all come from the node where the tag is used.
*)
val rwidget_get_xml_node : rid -> rid

(** The tags of the library, <Window> included. Those declared with <Widget> are listed by Rxml_get_registered_widget_name. *)
val rxml_get_tag_count : unit -> int

val rxml_get_tag_name : int -> string option

(** Returns: One line about a tag, "" when there is nothing to say. *)
val rxml_get_tag_description : string -> string

(** Returns: 0: no child widget; 1: a single one; 2: any number. Declared and unknown tags give 2. *)
val rxml_get_tag_children : string -> int

(** The attributes of a tag: its own first, then those every widget
    has, then those of its place in its parent. For a tag declared with
    <Widget>, its own are its parameters.
*)
val rxml_get_attribute_count : string -> int

(** Returns (result, info). *)
val rxml_get_attribute_info : string -> int -> int * r_xml_attribute_info structure


(** Creates a window from an XML string. *)
val window_from_xml : string -> rid

(** Creates a widget from an XML string. *)
val widget_from_xml : string -> rid
