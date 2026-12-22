(* Generated from the C headers by tools/bindgen (Raven 0.3): do not edit. *)
[@@@warning "-33"]

open Ctypes
open Raven_common.Types

(** Size of every text, 1 = as designed (0.5 to 4). Controls grow with their text. *)
val raccessibility_set_text_scale : float -> unit

val raccessibility_get_text_scale : unit -> float

(** Themes of high contrast: black and white, yellow focus, thick
    borders (the dark one, or the light one when the theme in use is light).
    R_FALSE goes back to the theme used before.
*)
val raccessibility_set_high_contrast : bool -> unit

val raccessibility_get_high_contrast : unit -> bool

(** R_TRUE: the focus ring is always shown (not only after the keyboard was used), and thicker. *)
val raccessibility_set_focus_always_visible : bool -> unit

val raccessibility_get_focus_always_visible : unit -> bool

(** Reduced motion, for the whole application: R_TRUE and nothing
    moves by itself. Changes are immediate (no spring, no slide, no bounce,
    no transition), and the effects (raven_shader.h) stand still; they still
    follow the pointer. Same as Rset_animations_enabled(R_FALSE).
*)
val raccessibility_set_reduce_motion : bool -> unit

val raccessibility_get_reduce_motion : unit -> bool

(** A filter on the colors of the interface (pictures and viewports keep theirs). *)
val raccessibility_set_color_filter : int -> unit

val raccessibility_get_color_filter : unit -> int

val raccessibility_get_system_settings : unit -> r_accessibility_settings structure

(** Applies the settings of the system (text size, contrast, motion). *)
val raccessibility_follow_system : unit -> unit

(** What the screen reader says of the widget; NULL: what it shows (or the label before it). *)
val rwidget_set_accessible_name : rid -> string option -> unit

(** The name the screen reader uses (given, or found). Valid until the next call. *)
val rwidget_get_accessible_name : rid -> string

(** A longer explanation, read after the name. *)
val rwidget_set_accessible_description : rid -> string -> unit

val rwidget_set_accessible_role : rid -> int -> unit

(** The role the screen reader sees (given, or the one of the type). *)
val rwidget_get_accessible_role : rid -> int

(** R_TRUE: hidden from screen readers, with what it contains (decoration). *)
val rwidget_set_accessible_hidden : rid -> bool -> unit

(** The widget is named by another one (a label): its text is the name. *)
val rwidget_set_accessible_labelled_by : widget:rid -> label:rid -> unit

(** Explicit screen-reader press action, including for custom widgets.
    NULL removes the override. Does not change pointer or keyboard handling.
    Disabled widgets (including disabled ancestors) cannot be pressed.
*)
val rwidget_set_accessible_action : rid -> r_accessible_press_callback option -> unit ptr -> unit

(** Override the checked state: 1 checked, 0 unchecked, -1 restores the
    widget's default (not checkable for a custom widget). The application owns
    this state; a press callback updates it when appropriate.
*)
val rwidget_set_accessible_checked : rid -> int -> unit

(** Has a message read (a save that ended, an error). `assertive`: interrupts what is being read. *)
val raccessibility_announce : string -> bool -> unit

(** R_TRUE when a screen reader is reading the windows of the application. *)
val raccessibility_is_screen_reader_active : unit -> bool
