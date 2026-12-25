(** Typed subscriptions for the common widget and lifecycle callbacks.

    Subscribing off the UI thread or before [Core.init], or subscribing to a
    live widget of the wrong kind, raises [Invalid_argument]. Subscribing to an
    already-destroyed widget returns an inert subscription. *)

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
      that raises is reported and also keeps it open. Installing it replaces
      and detaches the binding's default close hook. Disposing the
      subscription leaves the wrapper's allow callback installed
      (it does not restore Raven's original native close callback, if any):
      the window is allowed to close and its typed tree and event entries are
      pruned once native validity confirms the destruction. *)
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
