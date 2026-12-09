(* Generated from the C headers by tools/bindgen (Raven 0.3): do not edit. *)
[@@@warning "-33"]

open Ctypes
open Raven_common.Types

(** The settings every window follows, unless it has its own. *)
val rtouch_get_settings : unit -> r_touch_settings structure

(** Changes them; NULL puts back the defaults. *)
val rtouch_set_settings : r_touch_settings structure ptr -> unit

(** The defaults, to start from. *)
val rtouch_get_default_settings : unit -> r_touch_settings structure

(** Settings of one window; NULL: it follows Rtouch_set_settings again. *)
val rwindow_set_touch_settings : rid -> r_touch_settings structure ptr -> unit

(** The settings the window follows (its own, or those of the application). *)
val rwindow_get_touch_settings : rid -> r_touch_settings structure

(** What a finger does on the widget and what it contains (default R_TOUCH_MODE_AUTO: as its parent says). *)
val rwidget_set_touch_mode : rid -> int -> unit

val rwidget_get_touch_mode : rid -> int

(** R_FALSE: two fingers (on the screen or a trackpad) neither zoom nor pan the widget (default R_TRUE). *)
val rwidget_set_touch_gestures : rid -> bool -> unit

val rwidget_get_touch_gestures : rid -> bool

(** R_FALSE: the pen is not a mouse on the widget and what it contains; only its pen callback sees it (default R_TRUE). *)
val rwidget_set_pen_mouse : rid -> bool -> unit

val rwidget_get_pen_mouse : rid -> bool

val rwidget_set_touch_callback : rid -> r_touch_callback option -> unit ptr -> unit

val rwidget_set_pen_callback : rid -> r_pen_callback option -> unit ptr -> unit

val rwidget_set_gesture_callback : rid -> r_gesture_callback option -> unit ptr -> unit

(** Fingers on the window now. *)
val rwindow_get_touch_count : rid -> int

(** R_TRUE while a pen is near the screen over the window. *)
val rwindow_is_pen_in_range : rid -> bool

(** R_TRUE when the pointer last used in the window was a finger (the interface may then be made larger). *)
val rwindow_is_touch_active : rid -> bool

(** A finger: R_TOUCH_DOWN, then R_TOUCH_MOVE..., then R_TOUCH_UP, with the same `id`. *)
val rwindow_inject_touch : rid -> id:int -> phase:int -> x:float -> y:float -> unit

(** A pen: `pressure` 0..1 as the pen would give it, `buttons` a bitmask of RPenButton. *)
val rwindow_inject_pen : rid -> int -> x:float -> y:float -> pressure:float -> tilt_x:float -> tilt_y:float -> int -> bool -> unit

(** A gesture of a trackpad, as the system recognizes it: R_GESTURE_BEGIN,
    R_GESTURE_UPDATE..., then R_GESTURE_END. (x, y) is the pointer, `scale_delta`
    and `rotation_delta` (degrees, clockwise) what changed since the previous
    event, `pan_x`, `pan_y` how far the fingers moved since then.
*)
val rwindow_inject_trackpad_gesture : rid -> kind:int -> phase:int -> x:float -> y:float -> scale_delta:float -> rotation_delta:float -> pan_x:float -> pan_y:float -> int -> unit

(** Two fingers scrolling on a trackpad: (dx, dy) is how far they moved
    (logical units), the content following them. Sent as a precise wheel
    (REvent::wheel_precise) at the pointer.
*)
val rwindow_inject_trackpad_scroll : rid -> dx:float -> dy:float -> unit

(** The fingers that scrolled left the trackpad, on a system that
    leaves the inertia to the application (Wayland): flicked content keeps
    going (Touch.Inertia).
*)
val rwindow_inject_trackpad_scroll_end : rid -> unit

(** Advances the inertia of flicked content by `seconds` at once,
    and fires a long press that is due, without waiting (tests).
*)
val rwindow_advance_touch : rid -> float -> unit
