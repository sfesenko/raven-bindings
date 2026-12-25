(* The idiomatic Testing module: the generated wrappers. *)
include module type of Testing_generated

(** Invoke the callback installed by [Events.Window.on_close], if any, and
    return its decision without side effects: [true] lets the close through,
    which is also the answer when no subscription is installed. The window
    is not closed, pruned or otherwise mutated; a real [Window.close] or
    [Window.destroy] is still needed afterwards. *)
val test_event_close : Types.window -> bool

(** Invoke the callback installed by [Events.Core.on_device_reset], if any. *)
val test_event_device_reset : unit -> unit

(** Invoke the callback installed by [Events.Xml.on_reload], if any. *)
val test_event_reload : string -> bool -> unit

(** The number of retained callback entries; for pruning tests. *)
val test_event_count : unit -> int

(** The number of widgets and tree items still waiting for a pending ghost
    validity check; for lifecycle tests. *)
val test_pending_ghost_count : unit -> int

(** Runs the pending lifecycle sweep and event registry prune now on the UI
    thread; for tests. *)
val test_event_prune : unit -> unit

(** Rebinds [window]'s close-event key with a distinct descriptor of the same
    event name. On a destroyed window this raises [Invalid_argument] while a
    matching raw-key entry is retained, and returns an inert subscription once
    the entry is gone; for tests. *)
val test_event_rebind_descriptor_alias : Types.window -> Subscription.t

(** The number of retained default window-close hooks (installed or waiting
    for a safe release point); for tests. *)
val test_window_close_hook_count : unit -> int

(** A weak pointer to the default window-close hook closure currently
    installed for [window], or [None] when none is retained (for example after
    [Events.Window.on_close] replaced it). Lets tests observe closure identity
    and collection without keeping the closure alive; for tests. *)
val test_window_close_hook_weak : Types.window -> Obj.t Weak.t option
