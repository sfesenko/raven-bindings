(** A widget name that survives live reload. *)

type t

(** [create window name] looks [name] up in [window] when [get] is called. *)
val create : Types.window -> string -> t

(** The cached widget while it is valid, otherwise a fresh [Widget.find].
    Returns [None] when the window does not contain the name, and when the
    window no longer exists; a destroyed window reports no Raven error. *)
val get : t -> Types.widget option

(** [get], raising [Failure] when the widget is missing. *)
val get_exn : t -> Types.widget

(** Drops the cached handle; the next [get] looks the name up again. *)
val invalidate : t -> unit

val window : t -> Types.window
val name : t -> string
