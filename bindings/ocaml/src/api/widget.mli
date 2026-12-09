(** Widgets: the tree, the common properties and lookup by name. *)

include module type of Widget_generated

(** [find window name] is the widget named [name] in [window], or [None].
    This is the lookup the XML interfaces are written against. *)
val find : Types.window -> string -> Types.widget option

(** Whether two handles name the same widget. *)
val equal : Types.widget -> Types.widget -> bool
