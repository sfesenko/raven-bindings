(* Generated from the C headers by tools/bindgen (Raven 0.3): do not edit. *)
[@@@warning "-33"]

open Ctypes
open Raven_common.Types

(** Shows a texture. R_INVALID_ID shows nothing. *)
val rviewport_set_texture : viewport:rid -> texture:rid -> unit

(** How the texture is fitted in the widget. Default: R_STRETCH_FILL. *)
val rviewport_set_stretch : rid -> int -> unit

(** R_TRUE flips the texture vertically (OpenGL framebuffers are bottom-up). *)
val rviewport_set_flip_y : rid -> bool -> unit

val rviewport_set_draw_callback : rid -> r_viewport_draw_callback option -> unit ptr -> unit

(** Creates (or destroys) the native child window of the viewport.
    The viewport must already be in a window.
    Returns: R_TRUE on success.
*)
val rviewport_set_native : rid -> bool -> bool

(** Fills `native` with the handles of the child window.

    Returns (result, native).
*)
val rviewport_get_native_handle : rid -> bool * r_native_window structure

(** Size of the viewport in pixels after the last layout.

    Returns (width, height).
*)
val rviewport_get_pixel_size : rid -> int * int

val rviewport_set_resize_callback : rid -> r_viewport_resize_callback option -> unit ptr -> unit

(** R_TRUE redraws the window every frame while the viewport is
    visible (game view). R_FALSE redraws only on Rwidget_invalidate (default).
*)
val rviewport_set_realtime : rid -> bool -> unit
