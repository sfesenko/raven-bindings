(** Widgets: the tree, the common properties and lookup by name. *)

include module type of Widget_generated

(** Whether two handles name the same widget. *)
val equal : Types.widget -> Types.widget -> bool
