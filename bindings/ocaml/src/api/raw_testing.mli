(* Generated from the C headers by tools/bindgen (Raven 0.3): do not edit. *)
[@@@warning "-33"]

open Ctypes
open Raven_common.Types

(** R_TRUE makes what is drawn depend only on what the test does:
    every frame advances the animations by 1/60 s (Rset_animation_time_step),
    and the carets of the text fields stay lit instead of blinking. R_FALSE
    gives the clock back (time step 0).
*)
val rtest_set_deterministic : bool -> unit

val rtest_is_deterministic : unit -> bool

(** Media players (raven_controls.h, VIDEO AND SOUND) made from now
    on play a fake clip instead of their file: `duration` seconds of
    `width` x `height` pictures, `fps` per second, computed from the time
    (the red channel of the top-left pixel is the number of the picture,
    modulo 256), with a sound track. It plays on the clock of the
    animations, so with Rtest_set_deterministic each frame is 1/60 s of
    it. It opens at the first frame after the load; a source whose name
    contains "invalid" fails then, one that ends in .wav, .mp3, .m4a, .aac,
    .ogg or .flac has no picture. Rmedia_is_supported is then R_TRUE.
    A duration of 0 or less gives the media of the system back.
*)
val rtest_set_fake_media : float -> width:int -> height:int -> float -> unit

(** Returns: What the goldens of this run are made with, "OS-backend":
    "macos-metal", "linux-vulkan", "windows-vulkan", "web-webgl"... and
    "null" with the null backend.
*)
val rtest_get_platform_tag : unit -> string

(** Finds a widget by name (Rwidget_set_name, Name="" in XML). The
    path may have several names separated by '/': "settings/ok" is the
    widget named "ok" inside the one named "settings". In a window, the
    open popups (menus, dialogs) are searched first, top first, then the
    content.
    scope A window or a widget.
    Returns: R_INVALID_ID when nothing has that name (no error is reported).
*)
val rtest_find : rid -> string -> rid

(** Moves the mouse to the middle of the widget, presses and releases the left button. *)
val rtest_click : rid -> int

(** Two clicks in a row on the middle of the widget, seen as a double click. *)
val rtest_double_click : rid -> int

(** A click of the right button on the middle of the widget (a context menu). *)
val rtest_right_click : rid -> int

(** Clicks at a position of a widget or a window.
    clicks 1 for a click, 2 for a double click, 3 for a triple click.
    modifiers RModifier held during the clicks (R_MOD_SHIFT...).
*)
val rtest_click_at : rid -> x:float -> y:float -> button:int -> clicks:int -> modifiers:int -> int

(** Moves the mouse over the middle of the widget, without clicking. *)
val rtest_hover : rid -> int

(** Moves the mouse to a position of a widget or a window. *)
val rtest_hover_at : rid -> x:float -> y:float -> int

(** Presses the left button on the middle of the widget, moves by
    (dx, dy) in several steps, and releases: a slider, a splitter, a
    window dragged by a widget.
*)
val rtest_drag : rid -> dx:float -> dy:float -> int

(** Drags from the middle of one widget to the middle of another (drag and drop). *)
val rtest_drag_to : from:rid -> to_:rid -> int

(** Turns the mouse wheel over the middle of the widget: `wheel_y`
    notches (positive: toward the top, as a wheel turned away from the
    user), `wheel_x` notches sideways.
*)
val rtest_scroll : rid -> wheel_x:float -> wheel_y:float -> int

(** Presses and releases a key, with RModifier held. A widget
    target gets the keyboard focus first; a window sends the key to what
    has the focus.
*)
val rtest_key : rid -> key:int -> modifiers:int -> int

(** Types UTF-8 text as a keyboard would. A widget target gets the
    keyboard focus first. '\n', '\t' and '\b' are sent as the keys Enter,
    Tab and Backspace.
*)
val rtest_type_text : rid -> string -> int

(** A finger touches the middle of the widget and leaves at once. *)
val rtest_tap : rid -> int

(** A finger put on the middle of the widget moves by (dx, dy) in
    `seconds`, and leaves: a fast swipe flicks a list, which then coasts
    (Rtest_settle lets it stop).
*)
val rtest_swipe : rid -> dx:float -> dy:float -> seconds:float -> int

(** Produces `frames` frames (Rdraw_frame). Returns: R_FALSE once the application quits. *)
val rtest_pump : int -> bool

(** Returns: R_TRUE when nothing waits for a frame: no posted task, no layout
    to do, nothing to paint, no animation, no layout spring, no inertia.
    Windows that redraw all the time (Rwindow_set_continuous_redraw, a
    realtime viewport) and the timers are not counted.
*)
val rtest_is_idle : unit -> bool

(** Produces frames until Rtest_is_idle, each advancing the
    animations by the time step (1/60 s unless Rset_animation_time_step
    gives another), for at most `max_seconds` of that time.
    Returns: R_FALSE when it was still moving at the end.
*)
val rtest_settle : float -> bool

(** Returns: What the user reads in the widget: the text of a field, else
    its label (as screen readers say it: the text of a Label, a Button, a
    Checkbox...). "" when it has none. Valid until the next call.
*)
val rtest_get_text : rid -> string

(** Returns: R_TRUE when the widget can be seen: in a window, Visible with
    all that holds it, on the page a Switcher or a TabView shows, and laid
    out with a size.
*)
val rtest_is_shown : rid -> bool

(** Returns: R_TRUE for a checked Checkbox, Switch, RadioButton, toggle Button or menu item. *)
val rtest_is_checked : rid -> bool

(** Captures a window, or the rectangle of one widget, and compares
    it with the PNG file `golden_path` (see the top of this file).
    target A window or a widget.
    options NULL for the defaults.
    result Receives the details; may be NULL.
    Returns: R_TRUE when the capture matches (or the golden was written
    because RAVEN_UPDATE_GOLDENS=1).

    Returns (result, result).
*)
val rtest_expect_golden : rid -> string -> r_golden_options structure ptr -> bool * r_golden_result structure

(** Compares two RGBA8 images of the same size as Rtest_expect_golden
    does, without files.
    diff_rgba When not NULL, receives width * height * 4 bytes: the
    expected image faded, with the different pixels in red.
    Returns: The number of pixels farther apart than `channel_tolerance`;
    -1 when an image is missing.

    Returns (result, max_channel_difference).
*)
val rtest_compare_pixels : actual:Unsigned.uint8 ptr -> expected:Unsigned.uint8 ptr -> width:int -> height:int -> channel_tolerance:int -> Unsigned.uint8 ptr -> int * int

(** The widgets as JSON, what a test, a script or an agent reads of
    the interface. Each widget gives its "type" (its XML tag), "name" and
    "path" (for Rtest_find) when it has a name, its accessibility "role",
    its "text" (Rtest_get_text), "label" and "value" when they differ,
    "bounds" [x, y, width, height] in logical units of its window,
    "shown", "enabled", and when they apply "focused", "checked",
    "selected", "expanded", "number"/"minimum"/"maximum", the rows of a
    list ("items") and its "children", in the order of the layout.
    target A window or a widget; R_INVALID_ID for every window of
    the application: {"raven": version, "backend": tag, "windows": [...]},
    each with its "title", "size", "scale", "content", "popups".
    Returns: The JSON text, valid until the next call. "" on error.
*)
val rtest_dump_tree : rid -> string

(** Rtest_dump_tree written to a file ("-": the standard output). *)
val rtest_save_tree : rid -> string -> bool

(** Captures a window, or the rectangle of a widget, into a PNG
    file. The null backend draws nothing: its picture is the clear color.
*)
val rtest_save_png : rid -> string -> bool

(** Runs a script of steps, one per line, as RAVEN_SCRIPT does (see
    "Driving any application headlessly" in README.md):

        click form/user
        type "ada"
        key Enter
        expect status text "Welcome, ada"
        snap after-login

    The frames are produced by the function (Rdraw_frame) until the script
    ends. A widget is named by its name or path, by "text:Sign in" (the
    first one shown that reads it), or a point of the window by "@x,y".
    script The text of the script.
    source_name The name its messages give it ("login.script"); may be NULL.
    Returns: R_TRUE when every step was done and every check was true;
    R_FALSE otherwise, with the reason in Rtest_get_script_error.
*)
val rtest_run_script : string -> string option -> bool

(** Returns: Why the last Rtest_run_script failed ("login.script:4: expect: ..."), "" when it passed. *)
val rtest_get_script_error : unit -> string
