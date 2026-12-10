(** The callback installed for one object and event, and the handler slot it
    reads. The native callback is installed once and never cleared before
    shutdown; disposing a subscription only empties the slot. *)

type key =
  | Widget of Raven_common.Types.rid * string
  | Window of Raven_common.Types.rid * string
  | Global of string

type entry = {
  mutable token : int;
  slot : Obj.t option Atomic.t;
  callback : Obj.t;
  install : Obj.t -> unit;
}

val rebind :
  key ->
  make_callback:(Obj.t option Atomic.t -> Obj.t) ->
  install:(Obj.t -> unit) ->
  Obj.t ->
  Subscription.t

(** Drops the cached callback for every widget or window that Raven no longer
    knows. Global callbacks stay until [clear]. *)
val prune : unit -> unit

(** Forgets every callback. Call after [Rshutdown]. *)
val clear : unit -> unit

(** The number of retained callback entries; for tests. *)
val count : unit -> int

(** The native callback installed for [key]; for tests. *)
val callback : key -> Obj.t option
