(** Typed subscriptions for the common widget and lifecycle callbacks. *)

module Button : sig
  val on_clicked : Types.widget -> (unit -> unit) -> Subscription.t
end

module Checkbox : sig
  val on_changed : Types.widget -> (bool -> unit) -> Subscription.t
end

module Slider : sig
  val on_changed : Types.widget -> (float -> unit) -> Subscription.t
end

module Text_input : sig
  val on_changed : Types.widget -> (string -> unit) -> Subscription.t
  val on_committed : Types.widget -> (string -> unit) -> Subscription.t
end

module Tab_view : sig
  val on_changed : Types.widget -> (int -> unit) -> Subscription.t
end

module List_view : sig
  val on_selection_changed : Types.widget -> (int -> unit) -> Subscription.t
end

module Window : sig
  (** [on_close window handler] runs [handler] when the user asks to close
      [window]. Returning [true] closes it; [false] keeps it open. A handler
      that raises is reported and also keeps it open. *)
  val on_close : Types.window -> (unit -> bool) -> Subscription.t
  val on_resize : Types.window -> (int -> int -> unit) -> Subscription.t
end

module Xml : sig
  val on_reload : (string -> bool -> unit) -> Subscription.t
end

module Core : sig
  val on_frame : (float -> unit) -> Subscription.t
  val on_device_reset : (unit -> unit) -> Subscription.t
end

(** Test hooks for callbacks the null backend cannot produce. They invoke
    the callback installed by the corresponding subscription, if any. *)
module Test : sig
  val close : Types.window -> bool
  val device_reset : unit -> unit
  val reload : string -> bool -> unit
  val entry_count : unit -> int
end
