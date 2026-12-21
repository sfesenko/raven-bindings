(** The callback installed for one object and event, and the handler slot it
    reads. The stable callback value is created once per key and installed
    once; rebinding replaces only the handler slot and disposing a
    subscription only empties it. *)

type key =
  | Widget of Raven_common.Types.rid * string
  | Window of Raven_common.Types.rid * string
  | Global of string

type entry

type slot

(** The handler currently installed in [slot], if any. *)
val get : slot -> Obj.t option

(** Runs [function_] as an active callback of [slot]. While active, the
    registry never drops the native callback wrapper, even if the subscription
    is disposed or the registry is cleared or pruned from inside the handler. *)
val with_active : slot -> (unit -> 'a) -> 'a

(** Installs [handler] for [key]. The event name in the key must identify one
    callback shape: binding the same key again replaces its handler and
    reuses the stable callback value without calling the raw setter again. A
    key whose widget or window is already gone returns an inert subscription.
    When [widget_type] is given, a live widget of another type raises
    [Invalid_argument] instead of installing a callback Raven would refuse.

    Typed event and custom-widget subscriptions must be created on the UI
    thread after {!Core.init}; otherwise this raises [Invalid_argument].
    {!Subscription.dispose} remains callable from any thread. *)
val rebind :
  ?widget_type:Types.Widget_type.t ->
  key ->
  make_callback:(slot -> Obj.t) ->
  install:(Obj.t -> unit) ->
  Obj.t ->
  Subscription.t

(** Drops the cached callback for every widget or window that Raven no longer
    knows. Global callbacks stay until [clear]. Runs on the UI thread with the
    rest of the widget tree, so the validity checks cannot race a destroy. *)
val prune : unit -> unit

(** Drops the entries of one widget that was just destroyed, without scanning
    or natively validating unrelated entries. Active callbacks are retired, not
    freed under themselves. *)
val forget_widget : Raven_common.Types.rid -> unit

(** [forget_window rid] is {!forget_widget} for a window's keys. *)
val forget_window : Raven_common.Types.rid -> unit

(** Forgets every callback. Call after [Rshutdown]. *)
val clear : unit -> unit

(** The number of retained callback entries; for tests. *)
val count : unit -> int

(** The native callback installed for [key]; for tests. *)
val callback : key -> Obj.t option
