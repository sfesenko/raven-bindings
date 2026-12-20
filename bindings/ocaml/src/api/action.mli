(** Named actions, and the handlers bound to them.

    Raven's action registry belongs to the UI thread: [bind] and
    [set_default_handler] must run there after [Core.init]; a call from
    another thread or before init raises [Invalid_argument]. A subscription
    can be disposed from any thread: from another thread the unbind is posted
    to the UI thread and happens when Raven next runs its tasks (a frame or
    an event pump). *)

(** [bind name handler] binds [name] to [handler], which receives the widget
    that fired the action and the action name. The sender is an invalid
    handle ([Widget.is_valid] is false) when a script fires the action. The
    binding keeps the handler alive until [Subscription.dispose]. Binding a
    name replaces the previous handler; disposing the old subscription does
    not remove the newer one. A blank name returns [Error_invalid_value]
    without calling Raven or clearing its last error. Wrong-thread or
    uninitialized calls raise [Invalid_argument]. *)
val bind :
  string -> (Types.widget -> string -> unit) -> (Subscription.t, Error.t) result

(** [set_default_handler handler] installs the handler for the actions no
    binding takes. Raises [Invalid_argument] off the UI thread or before
    [Core.init]. Dispose the subscription to clear it, from any thread; a
    stale dispose leaves a newer handler installed. *)
val set_default_handler :
  (Types.widget -> string -> unit) -> Subscription.t

(** [fire name ~sender ()] runs the handler bound to [name], or the default
    handler, as a widget would. *)
val fire : ?sender:Types.widget -> string -> unit -> unit

(** Whether [name] is one of the actions Raven handles itself. *)
val is_builtin : string -> bool

(** Whether the built-in actions run. *)
val set_builtins : bool -> unit

(** Releases the subscription identities. [Core.shutdown] calls it after
    Raven has stopped. Do not call it while the application runs: the native
    bindings stay installed, so their handlers keep firing but can no longer
    be disposed through their subscriptions. *)
val clear : unit -> unit
