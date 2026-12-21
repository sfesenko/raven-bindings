(** Widgets: the tree, the common properties and lookup by name. *)

include module type of Widget_generated

(** Whether two handles name the same widget in the same session. *)
val equal : Types.widget -> Types.widget -> bool

(** Hash of a widget handle (session included). *)
val hash : Types.widget -> int

(** [dispose widget] is [destroy widget], for symmetry with the other owning
    handles. Calling it twice is safe. Tree item handles share [Types.widget];
    [destroy], [dispose] and [is_valid] dispatch by the native handle tag. *)
val dispose : Types.widget -> unit
