(* Generated from the C headers by tools/bindgen (Raven 0.3): do not edit. *)
[@@@warning "-33"]

(** What a finger does on the widget and what it contains (default R_TOUCH_MODE_AUTO: as its parent says). *)
val widget_set_touch_mode : Types.widget -> Types.Touch_mode.t -> unit

val widget_get_touch_mode : Types.widget -> Types.Touch_mode.t

(** R_FALSE: two fingers (on the screen or a trackpad) neither zoom nor pan the widget (default R_TRUE). *)
val widget_set_touch_gestures : Types.widget -> bool -> unit

val widget_get_touch_gestures : Types.widget -> bool

(** R_FALSE: the pen is not a mouse on the widget and what it contains; only its pen callback sees it (default R_TRUE). *)
val widget_set_pen_mouse : Types.widget -> bool -> unit

val widget_get_pen_mouse : Types.widget -> bool

(** Fingers on the window now. *)
val window_get_touch_count : Types.window -> int

(** R_TRUE while a pen is near the screen over the window. *)
val window_is_pen_in_range : Types.window -> bool

(** R_TRUE when the pointer last used in the window was a finger (the interface may then be made larger). *)
val window_is_touch_active : Types.window -> bool

(** A finger: R_TOUCH_DOWN, then R_TOUCH_MOVE..., then R_TOUCH_UP, with the same `id`. *)
val window_inject_touch : Types.window -> id:int -> phase:Types.Touch_phase.t -> x:float -> y:float -> unit

(** A pen: `pressure` 0..1 as the pen would give it, `buttons` a bitmask of RPenButton. *)
val window_inject_pen : Types.window -> Types.Pen_phase.t -> x:float -> y:float -> pressure:float -> tilt_x:float -> tilt_y:float -> Types.Pen_button.t -> bool -> unit

(** A gesture of a trackpad, as the system recognizes it: R_GESTURE_BEGIN,
    R_GESTURE_UPDATE..., then R_GESTURE_END. (x, y) is the pointer, `scale_delta`
    and `rotation_delta` (degrees, clockwise) what changed since the previous
    event, `pan_x`, `pan_y` how far the fingers moved since then.
*)
val window_inject_trackpad_gesture : Types.window -> kind:Types.Gesture_kind.t -> phase:Types.Gesture_phase.t -> x:float -> y:float -> scale_delta:float -> rotation_delta:float -> pan_x:float -> pan_y:float -> int -> unit

(** Two fingers scrolling on a trackpad: (dx, dy) is how far they moved
    (logical units), the content following them. Sent as a precise wheel
    (REvent::wheel_precise) at the pointer.
*)
val window_inject_trackpad_scroll : Types.window -> dx:float -> dy:float -> unit

(** The fingers that scrolled left the trackpad, on a system that
    leaves the inertia to the application (Wayland): flicked content keeps
    going (Touch.Inertia).
*)
val window_inject_trackpad_scroll_end : Types.window -> unit

(** Advances the inertia of flicked content by `seconds` at once,
    and fires a long press that is due, without waiting (tests).
*)
val window_advance_touch : Types.window -> float -> unit
