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

(** The argument and return context of [bind_with_parameters]. A value is
    valid only while its handler runs; using it afterwards raises
    [Invalid_argument] locally without calling Raven. *)
module Context : sig
  type t

  (** The widget whose event fired the action, or an invalid handle when a
      script fired it. *)
  val sender : t -> Types.widget

  val name : t -> string

  (** How many arguments the caller supplied. *)
  val argument_count : t -> int

  (** Argument [index] (0-based) as a number. A wrong index or type is
      reported by Raven and yields the C default 0. *)
  val get_number : t -> int -> float

  (** Argument [index] (0-based) as text. A wrong index or type is reported
      by Raven and yields the C default [""]. *)
  val get_text : t -> int -> string

  (** Argument [index] (0-based) as a flag. A wrong index or type is
      reported by Raven and yields the C default [false]. *)
  val get_flag : t -> int -> bool

  val return_number : t -> float -> unit
  val return_text : t -> string -> unit
  val return_flag : t -> bool -> unit

  (** Reports that the handler failed with [message]. *)
  val fail : t -> string -> unit
end

(** [bind_with_parameters name ~signature handler] binds an action with a
    typed parameter signature, as [bind] does, and calls [handler] with a
    [Context.t] valid only during the call. A handler exception is logged
    once and reported to Raven with [Context.fail]. A blank name returns
    [Error_invalid_value] without calling Raven or clearing its last error;
    a signature Raven refuses returns the error from Raven. Wrong-thread or
    uninitialized calls raise [Invalid_argument]. *)
val bind_with_parameters :
  string -> signature:string -> (Context.t -> unit)
  -> (Subscription.t, Error.t) result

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
