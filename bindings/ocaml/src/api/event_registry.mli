(** The callback installed for one object and event, and the handler slot it
    reads. The native callback is installed once and never cleared before
    shutdown; disposing a subscription only empties the slot. *)

type key =
  | Widget of Raven_common.Types.rid * string
  | Window of Raven_common.Types.rid * string
  | Global of string

type entry

(** Installs [handler] for [key]. The event name in the key must identify one
    callback shape: binding the same key again replaces its handler and reuses
    the native callback the first binding installed. A key whose widget or
    window is already gone returns an inert subscription.

    Typed event and custom-widget subscriptions must be created on the UI
    thread after {!Core.init}; otherwise this raises [Invalid_argument].
    {!Subscription.dispose} remains callable from any thread. *)
val rebind :
  key ->
  make_callback:(Obj.t option Atomic.t -> Obj.t) ->
  install:(Obj.t -> unit) ->
  Obj.t ->
  Subscription.t

(** Drops the cached callback for every widget or window that Raven no longer
    knows. Global callbacks stay until [clear]. Runs on the UI thread with the
    rest of the widget tree, so the validity checks cannot race a destroy. *)
val prune : unit -> unit

(** Forgets every callback. Call after [Rshutdown]. *)
val clear : unit -> unit

(** The number of retained callback entries; for tests. *)
val count : unit -> int

(** The native callback installed for [key]; for tests. *)
val callback : key -> Obj.t option
