(** Widgets: the tree, the common properties and lookup by name. *)

include module type of Widget_generated

(** Whether two handles name the same widget in the same session. *)
val equal : Types.widget -> Types.widget -> bool

(** Hash of a widget handle (session included). *)
val hash : Types.widget -> int
