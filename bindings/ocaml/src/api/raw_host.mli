(* Generated from the C headers by tools/bindgen (Raven 0.3): do not edit. *)
[@@@warning "-33"]

open Ctypes
open Raven_common.Types

(** Makes the next Rinit use the host platform. The structure is copied; NULL restores the default. *)
val rhost_platform_register : r_host_platform_desc structure ptr -> unit

(** Returns: R_TRUE while the running library uses the host platform. *)
val rhost_platform_is_active : unit -> bool

(** Size of a host window in pixels, and pixels per logical unit. *)
val rhost_window_set_size : rid -> width:int -> height:int -> float -> unit

(** What covers a host window on a phone or a tablet, in pixels: the
    safe area (status bar, notch, home indicator; NULL: none) and the height
    of the on-screen keyboard over its bottom (0: hidden). The content is laid
    out inside them (Rwindow_get_safe_area, Rwindow_get_keyboard_area).
*)
val rhost_window_set_insets : rid -> r_insets structure ptr -> int -> unit

(** The application's system is in dark (R_TRUE) or light (R_FALSE)
    mode, -1 when it does not tell (the default): Rtheme_get_system_dark,
    and Rtheme_follow_system follows it.
*)
val rhost_set_system_dark : int -> unit

val rhost_inject_mouse_move : rid -> x:int -> y:int -> modifiers:int -> unit

val rhost_inject_mouse_button : rid -> x:int -> y:int -> button:int -> bool -> int -> unit

val rhost_inject_mouse_wheel : rid -> wheel_x:float -> wheel_y:float -> int -> unit

(** The pointer left the window: hover states end. *)
val rhost_inject_mouse_leave : rid -> unit

(** repeat R_TRUE for a key held down (auto-repeat). *)
val rhost_inject_key : rid -> int -> bool -> int -> bool -> unit

(** One typed Unicode code point. *)
val rhost_inject_text : rid -> Unsigned.uint32 -> unit

(** The input method of the application's system composes `text`
    (preedit), with its selection in bytes (see Rwindow_inject_composition).
    NULL or "" cancels it; the committed text then comes through
    Rhost_inject_text. Rwindow_get_text_input_rect tells where to put the
    candidate window.
*)
val rhost_inject_composition : rid -> string option -> selection_start:int -> selection_end:int -> unit

(** The window gained or lost the keyboard. Losing it closes popups and drops captures. *)
val rhost_inject_focus : rid -> bool -> unit

(** The user asked to close the window (its close callback decides). *)
val rhost_inject_close : rid -> unit

(** The user answered a permission_request (or the status changed
    by itself). The waiting Rpermission_request callbacks get it at the
    next frame. Any thread.
*)
val rhost_permission_answer : permission:int -> status:int -> unit

(** The end of a service_request: the files it gave (copied; paths
    Raven can read; size 0 is read from the file), at the next frame. Once
    per request. Any thread.
*)
val rhost_service_complete : Unsigned.uint32 -> int -> r_picked_file structure ptr -> int -> unit

(** The answer to a request made before the application was started
    again (an embedder whose process the system ended while its screen was
    in front), for the Rdevice_set_restored_callback of the application:
    `service` is the kind of request it was (not R_HOST_SERVICE_SHARE); the
    files are copied. Kept until the application sets the callback, then
    given to it at a later frame. Any thread.
*)
val rhost_service_restored : service:int -> result:int -> r_picked_file structure ptr -> int -> unit
