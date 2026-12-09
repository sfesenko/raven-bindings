(* Generated from the C headers by tools/bindgen (Raven 0.3): do not edit. *)
[@@@warning "-33"]

(** Creates a widget tree from a document whose root element is a
    widget. The caller owns the returned widget until it is added to a parent.
*)
val widget_create_from_xml : string -> (Types.widget, Error.t) result

val widget_create_from_xml_file : string -> (Types.widget, Error.t) result

(** A folder looked into after the one of the document (see above),
    and the first one for the documents given from memory. NULL or "": none.
*)
val set_base_path : string option -> unit

(** Turns auto-loading on or off (see above). It is on by default;
    the environment variable RAVEN_AUTO_LOAD=0 turns it off without
    rebuilding. Turned off, the register functions are the only way in;
    the places where paths are looked for stay the same.
*)
val set_auto_load : bool -> unit

val get_auto_load : unit -> bool

(** Turns live reload on or off. It is on by default, except in
    the browser (Emscripten), where watching files would keep the page
    drawing; the environment variable RAVEN_LIVE_RELOAD=0 or 1 changes the
    default without rebuilding. When off, files are never looked at again.
*)
val set_live_reload : bool -> unit

val get_live_reload : unit -> bool

(** Looks at the files now, without waiting for the next look
    (there are five per second), even when live reload is off.
    Returns: The number of files found changed.
*)
val check_files : unit -> int

(** Reads the <Widget Name="..."> declarations of a document (its
    root, or the children of a <Widgets> root) so that the tags they
    declare can be used in the documents loaded afterwards.
    Returns: The number of tags declared.
*)
val register_widgets : string -> int

val register_widgets_from_file : string -> int

val unregister_widget : string -> unit

val is_widget_registered : string -> bool

(** The declared tags, for tools that list them. *)
val get_registered_widget_count : unit -> int

val get_registered_widget_name : int -> string option

val unregister_tag : string -> unit

val is_tag_registered : string -> bool

(** The path of a file named in a document: as the attributes
    Source of Raven read it, looked for where files are looked for (see
    Rxml_set_base_path): the folder of the document being loaded (while it
    loads) and its subfolders, the base path, the current folder, PATH.
    When no place holds it, the path it would have next to the document
    (else in the base path). For the attributes of the tags made by code
    that name files.
    Returns: The path; valid until the next call.
*)
val resolve_path : string -> string

(** Sets a property from text, with the names and value syntax of the
    XML attributes. Handy for scripting and data-driven tools.
    Returns: R_TRUE when the attribute exists for this widget and the value is valid.
*)
val widget_set_attribute : Types.widget -> name:string -> value:string -> bool

(** A new document with one element. *)
val document_create : string -> (Types.resource, Error.t) result

(** Reads a file. The paths written in it are relative to its folder. *)
val document_load : string -> (Types.resource, Error.t) result

(** Releases a document and its nodes. What was built from it lives on. *)
val document_destroy : Types.resource -> unit

val document_is_valid : Types.resource -> bool

val document_get_root : Types.resource -> Types.resource option

(** Writes the document as text, one element per line, indented
    with tabs. Rxml_node_get_line then says where each node was written.
    Returns: The text, valid until the next call for this document or its destruction.
*)
val document_to_string : Types.resource -> string option

val document_save : Types.resource -> string -> int

(** Builds the widgets the document describes, as
    Rwidget_create_from_xml does. When the root is a <Window>, builds what
    the window would show (R_INVALID_ID when it is empty).
*)
val document_create_widget : Types.resource -> (Types.widget, Error.t) result

(** Builds the window the document describes, as Rwindow_create_from_xml does. *)
val document_create_window : Types.resource -> (Types.window, Error.t) result

val node_is_valid : Types.resource -> bool

val node_get_document : Types.resource -> Types.resource option

(** Returns: The tag of an element, "" for a comment. *)
val node_get_tag : Types.resource -> string

val node_set_tag : Types.resource -> string -> unit

val node_is_comment : Types.resource -> bool

(** The text inside an element (<Label>this</Label>), or the text of a comment. *)
val node_get_text : Types.resource -> string

val node_set_text : Types.resource -> string -> unit

val node_get_parent : Types.resource -> Types.resource option

val node_get_child_count : Types.resource -> int

val node_get_child : Types.resource -> int -> Types.resource option

(** Returns: The place of a node among the children of its parent; 0 for the root. *)
val node_get_index : Types.resource -> int

(** index Where among the children; -1 for the end.
    Returns: The new node; R_INVALID_ID (R_ERROR_XML) when it would be nested
            deeper than a document can be: 256 levels under the root, as
            when a text is read. The same holds for the functions below.
*)
val node_add_child : Types.resource -> string -> int -> (Types.resource, Error.t) result

val node_add_comment : Types.resource -> string -> int -> (Types.resource, Error.t) result

(** Reads a piece of XML (one element and what it contains) and
    adds it: what a palette, a paste or a template inserts.
*)
val node_add_xml : Types.resource -> string -> int -> (Types.resource, Error.t) result

(** Removes a node and what it contains. The root stays. *)
val node_remove : Types.resource -> unit

(** Moves a node, with what it contains, under another parent of
    the same document or elsewhere under its own.
    index Where among the children of the new parent, counted once the node has left its place; -1 for the end.
    Returns: R_FALSE when it cannot be done (the root, a parent that is inside the node, or a place too deep).
*)
val node_move : node:Types.resource -> new_parent:Types.resource -> int -> bool

(** Copies a node and what it contains, right after it. Returns the copy. *)
val node_duplicate : Types.resource -> (Types.resource, Error.t) result

(** The node as text. Valid until the next call for this document. *)
val node_to_string : Types.resource -> string

val node_get_attribute_count : Types.resource -> int

val node_get_attribute_name : Types.resource -> int -> string option

val node_get_attribute_value : Types.resource -> int -> string option

(** Returns: The value of an attribute (names are compared without case), or NULL when the node does not have it. *)
val node_get_attribute : Types.resource -> string -> string option

(** Sets an attribute, added after the others when it is new. A NULL value removes it. *)
val node_set_attribute : Types.resource -> string -> string option -> unit

(** Returns: The line of the node, starting at 1, in the text the document
    was read from or last written to; 0 for a node added since.
*)
val node_get_line : Types.resource -> int

(** Returns: The node a widget was built from, or R_INVALID_ID: not built
    from a document, or the document is gone. The widgets inside a tag
    declared with <Widget> all come from the node where the tag is used.
*)
val widget_get_xml_node : Types.widget -> Types.resource option

(** The tags of the library, <Window> included. Those declared with <Widget> are listed by Rxml_get_registered_widget_name. *)
val get_tag_count : unit -> int

val get_tag_name : int -> string option

(** Returns: One line about a tag, "" when there is nothing to say. *)
val get_tag_description : string -> string

(** Returns: 0: no child widget; 1: a single one; 2: any number. Declared and unknown tags give 2. *)
val get_tag_children : string -> int

(** The attributes of a tag: its own first, then those every widget
    has, then those of its place in its parent. For a tag declared with
    <Widget>, its own are its parameters.
*)
val get_attribute_count : string -> int
