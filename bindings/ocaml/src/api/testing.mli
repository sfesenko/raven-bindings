(* The idiomatic Testing module: the generated wrappers. *)
include module type of Testing_generated

(** Invoke the callback installed by [Events.Window.on_close], if any.
    [true] lets the close through, which is also the answer when no
    subscription is installed. *)
val test_event_close : Types.window -> bool

(** Invoke the callback installed by [Events.Core.on_device_reset], if any. *)
val test_event_device_reset : unit -> unit

(** Invoke the callback installed by [Events.Xml.on_reload], if any. *)
val test_event_reload : string -> bool -> unit

(** The number of retained callback entries; for pruning tests. *)
val test_event_count : unit -> int

(** Runs the event registry prune now on the UI thread; for tests. *)
val test_event_prune : unit -> unit
