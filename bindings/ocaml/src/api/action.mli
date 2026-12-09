(** Named actions, and the handlers bound to them. *)

type subscription

(** [bind name handler] binds [name] to [handler], which receives the widget
    that fired the action and the action name. The sender is an invalid
    handle ([Widget.is_valid] is false) when a script fires the action. The
    binding keeps the handler alive until [unbind]. *)
val bind : string -> (Types.widget -> string -> unit) -> (subscription, Error.t) result

(** Removes the binding of [subscription]. *)
val unbind : subscription -> unit

(** Releases the subscription identities. [Core.shutdown] calls it; a later
    init starts clean. *)
val clear : unit -> unit

(** [fire name ~sender ()] runs the handler bound to [name], or the default
    handler, as a widget would. *)
val fire : ?sender:Types.widget -> string -> unit -> unit

(** Replaces the handler of the actions that have no binding of their own.
    The binding keeps it alive until the next call. *)
val set_default_handler : (Types.widget -> string -> unit) option -> unit

(** Whether [name] is one of the actions Raven handles itself. *)
val is_builtin : string -> bool

(** Whether the built-in actions run. *)
val set_builtins : bool -> unit
