(* Generated from the C headers by tools/bindgen (Raven 0.3): do not edit. *)
[@@@warning "-33"]

(** Shows a texture. R_INVALID_ID shows nothing. *)
val set_texture : viewport:Types.widget -> texture:Types.resource option -> unit

(** How the texture is fitted in the widget. Default: R_STRETCH_FILL. *)
val set_stretch : Types.widget -> Types.Stretch.t -> unit

(** R_TRUE flips the texture vertically (OpenGL framebuffers are bottom-up). *)
val set_flip_y : Types.widget -> bool -> unit

(** Creates (or destroys) the native child window of the viewport.
    The viewport must already be in a window.
    Returns: R_TRUE on success.
*)
val set_native : Types.widget -> bool -> bool

(** Size of the viewport in pixels after the last layout. *)
val get_pixel_size : Types.widget -> int * int

(** R_TRUE redraws the window every frame while the viewport is
    visible (game view). R_FALSE redraws only on Rwidget_invalidate (default).
*)
val set_realtime : Types.widget -> bool -> unit
