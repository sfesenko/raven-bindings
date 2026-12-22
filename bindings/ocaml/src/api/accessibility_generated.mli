(* Generated from the C headers by tools/bindgen (Raven 0.3): do not edit. *)
[@@@warning "-33"]

(** Size of every text, 1 = as designed (0.5 to 4). Controls grow with their text. *)
val set_text_scale : float -> unit

val get_text_scale : unit -> float

(** Themes of high contrast: black and white, yellow focus, thick
    borders (the dark one, or the light one when the theme in use is light).
    R_FALSE goes back to the theme used before.
*)
val set_high_contrast : bool -> unit

val get_high_contrast : unit -> bool

(** R_TRUE: the focus ring is always shown (not only after the keyboard was used), and thicker. *)
val set_focus_always_visible : bool -> unit

val get_focus_always_visible : unit -> bool

(** Reduced motion, for the whole application: R_TRUE and nothing
    moves by itself. Changes are immediate (no spring, no slide, no bounce,
    no transition), and the effects (raven_shader.h) stand still; they still
    follow the pointer. Same as Rset_animations_enabled(R_FALSE).
*)
val set_reduce_motion : bool -> unit

val get_reduce_motion : unit -> bool

(** A filter on the colors of the interface (pictures and viewports keep theirs). *)
val set_color_filter : Types.Color_filter.t -> unit

val get_color_filter : unit -> Types.Color_filter.t

(** Applies the settings of the system (text size, contrast, motion). *)
val follow_system : unit -> unit

(** What the screen reader says of the widget; NULL: what it shows (or the label before it). *)
val widget_set_accessible_name : Types.widget -> string option -> unit

(** The name the screen reader uses (given, or found). Valid until the next call. *)
val widget_get_accessible_name : Types.widget -> string

(** A longer explanation, read after the name. *)
val widget_set_accessible_description : Types.widget -> string -> unit

val widget_set_accessible_role : Types.widget -> Types.Accessible_role.t -> unit

(** The role the screen reader sees (given, or the one of the type). *)
val widget_get_accessible_role : Types.widget -> Types.Accessible_role.t

(** R_TRUE: hidden from screen readers, with what it contains (decoration). *)
val widget_set_accessible_hidden : Types.widget -> bool -> unit

(** The widget is named by another one (a label): its text is the name. *)
val widget_set_accessible_labelled_by : widget:Types.widget -> label:Types.widget -> unit

(** Override the checked state: 1 checked, 0 unchecked, -1 restores the
    widget's default (not checkable for a custom widget). The application owns
    this state; a press callback updates it when appropriate.
*)
val widget_set_accessible_checked : Types.widget -> int -> unit

(** Has a message read (a save that ended, an error). `assertive`: interrupts what is being read. *)
val announce : string -> bool -> unit

(** R_TRUE when a screen reader is reading the windows of the application. *)
val is_screen_reader_active : unit -> bool
