(* Generated from the C headers by tools/bindgen (Raven 0.3): do not edit. *)
[@@@warning "-33"]

open Ctypes
open Raven_common.Types

(** Opens a top-level window.
    width,height Client size in logical units.
    flags        Bitmask of RWindowFlags.

    `flags` combines the [Types.r_window_*] constants with [lor].
*)
val rwindow_create : string -> width:int -> height:int -> flags:int -> rid

(** Closes a window and deletes its content widgets. *)
val rwindow_destroy : rid -> unit

val rwindow_is_valid : rid -> bool

(** Number of windows of the application: every window made with
    Rwindow_create or from XML that is not destroyed yet, the hidden ones,
    the splash screen, owned windows (Rwindow_set_owner), the floating
    windows of dock areas and a window Raven opened to show a dialog
    included. The window of an inspector (Rwindow_get_inspector) and the
    one that shows an island in the camera housing are not counted: they
    belong to their window. A window is no longer counted from the moment
    it starts to be destroyed (Rwindow_destroy, closed, or with its
    owner). Menus, lists and popups are inside their window
    (Rwindow_get_popup_count).
*)
val rwindow_get_count : unit -> int

(** Returns: The index-th window, from 0 to Rwindow_get_count() - 1, in the
    order they were created; R_INVALID_ID out of range. Destroying a window
    moves the ones after it down, and takes the windows it owns with it:
    to destroy several, read the handles first, then destroy the ones that
    are still valid (Rwindow_is_valid).
*)
val rwindow_get_at : int -> rid

(** Sets the root widget of the window. The window takes ownership of
    the widget; the previous content is deleted.
*)
val rwindow_set_content : window:rid -> widget:rid -> unit

val rwindow_get_content : rid -> rid

val rwindow_set_title : rid -> string -> unit

val rwindow_get_title : rid -> string

val rwindow_set_size : rid -> width:int -> height:int -> unit

(** Returns (width, height). *)
val rwindow_get_size : rid -> int * int

(** The part of the window the system covers (status bar, notch,
    home indicator, navigation bar), in logical units. The content of the
    window is laid out inside it already. All 0 on desktop.
*)
val rwindow_get_safe_area : rid -> r_insets structure

(** The part of the window the on-screen keyboard covers (only
    `bottom` is set), in logical units; 0 when it is hidden or there is
    none (desktop). The content is laid out above it already, and the
    field that has the focus is scrolled into view above it, by the
    ScrollBoxes that hold it, when the keyboard comes or changes height,
    when the window turns, and when another field takes the focus.
*)
val rwindow_get_keyboard_area : rid -> r_insets structure

(** Called when the on-screen keyboard appears, changes height or goes away (mobile). NULL removes it. *)
val rwindow_set_keyboard_callback : rid -> r_keyboard_callback option -> unit ptr -> unit

(** No widget of the window has the keyboard focus any more: on mobile, the on-screen keyboard goes away. *)
val rwindow_clear_focus : rid -> unit

val rwindow_set_back_callback : rid -> r_back_callback option -> unit ptr -> unit

(** R_TRUE while the application has somewhere to go back to (a page
    under the one shown). Android 13 and later ask for Back only while the
    window wants it (predictive back): at the root page the system handles
    Back itself and animates back to the home screen. Default R_FALSE.
*)
val rwindow_set_back_enabled : rid -> bool -> unit

(** Returns: R_TRUE while Back would be taken: a popup or dialog is open, or Rwindow_set_back_enabled said so. *)
val rwindow_wants_back : rid -> bool

val rwindow_set_min_size : rid -> width:int -> height:int -> unit

val rwindow_set_position : rid -> x:int -> y:int -> unit

(** Returns (x, y). *)
val rwindow_get_position : rid -> int * int

(** Size of the drawable area in pixels.

    Returns (width, height).
*)
val rwindow_get_framebuffer_size : rid -> int * int

(** Returns: Pixels per logical unit (monitor scale x global UI scale). *)
val rwindow_get_scale : rid -> float

val rwindow_show : rid -> unit

val rwindow_hide : rid -> unit

(** Shows the window in front of the others with the keyboard, and
    makes the application the active one. Rwindow_show alone does not take
    the keyboard from another application (a prompt that appears while the
    user types elsewhere); this is for a window the user just asked for (a
    card opened from a tray icon). Where the system has no such request,
    the same as Rwindow_show.
*)
val rwindow_focus : rid -> unit

val rwindow_maximize : rid -> unit

val rwindow_minimize : rid -> unit

val rwindow_restore : rid -> unit

val rwindow_is_maximized : rid -> bool

val rwindow_is_minimized : rid -> bool

(** Returns: R_TRUE while the window is the one the user is working in. *)
val rwindow_is_active : rid -> bool

(** Asks to close the window, as the close button of its title bar
    does: the close callback is asked first and may refuse.
*)
val rwindow_close : rid -> unit

(** Custom headers. Call these from a mouse-down handler, while the left
    button is held: the window follows the pointer until the button is
    released (the widget does not receive the release). A
    R_WIDGET_HEADER_BAR and the widgets given to Rwidget_set_window_drag do
    it by themselves.
*)
val rwindow_begin_move : rid -> unit

val rwindow_begin_resize : rid -> int -> unit

(** Icon of the window (title bar, task bar), from tightly packed
    RGBA8 pixels; NULL goes back to the default: on Windows the first icon
    of the executable, when it has one. Windows and X11.
*)
val rwindow_set_icon : rid -> Unsigned.uint8 ptr -> width:int -> height:int -> unit

val rwindow_set_clear_color : rid -> r:float -> g:float -> b:float -> a:float -> unit

(** Image drawn behind the content, scaled to cover the window:
    what the glass of a glass theme looks through. R_INVALID_ID removes it.
*)
val rwindow_set_background : window:rid -> texture:rid -> unit

(** Chooses what shows behind a window created with
    R_WINDOW_TRANSPARENT (see RBackdrop). With anything but
    R_BACKDROP_NONE the window is not cleared with its color and the
    wallpaper of the theme is not drawn: only what the widgets draw hides
    the screen. In XML: <Window Backdrop="Blur">.
    Returns: R_TRUE when the window system does it; R_FALSE (the window
    then stays as it was) without R_WINDOW_TRANSPARENT, or when it cannot.
*)
val rwindow_set_backdrop : rid -> int -> bool

val rwindow_get_backdrop : rid -> int

(** Gives the window a theme of its own, by name ("Dark",
    "WindowsLight", or a theme of Rtheme_load): everything inside it (its
    content, its island, its menus, lists and dialogs, its background) is
    drawn with that theme, while the other windows keep the one of the
    application (Rtheme_use). A widget given Rwidget_set_theme keeps its own.
    In XML: <Window Theme="...">.
    name NULL or "": the theme of the application again.
    Returns: R_FALSE, after reporting an error, when no theme has that name.
*)
val rwindow_set_theme : rid -> string option -> bool

(** Returns: Name of the theme the window is drawn with (the one of the application when it has none of its own). *)
val rwindow_get_theme : rid -> string

(** Returns: R_TRUE when the window has a theme of its own (Rwindow_set_theme). *)
val rwindow_has_own_theme : rid -> bool

(** Opacity of the whole window, its frame included, from 0 to 1:
    a window that fades, a tool that lets what is under it show.
    Returns: R_FALSE when the window system cannot do it.
*)
val rwindow_set_opacity : rid -> float -> bool

val rwindow_get_opacity : rid -> float

(** Keeps the window above the other windows (splash screens, tools).
    Returns: R_FALSE when the window system cannot do it.
*)
val rwindow_set_topmost : rid -> bool -> bool

(** Gives the window an owner (a tool window or an inspector of the
    main window): it stays above its owner, has no button of its own in the
    taskbar, is minimized and restored with it (where the window system
    does it: Windows, X11), and is destroyed with it (everywhere: Raven
    destroys the windows a window owns before the window). R_INVALID_ID
    gives the window back its independence.
    Returns: R_FALSE when the window system cannot keep the window with its
    owner (it is still destroyed with it), or when the owner is not valid
    or is owned by the window (nothing is changed then).
*)
val rwindow_set_owner : window:rid -> owner:rid -> bool

(** Returns: The owner of the window (Rwindow_set_owner), or R_INVALID_ID. *)
val rwindow_get_owner : rid -> rid

(** Picture in picture: the window becomes a small floating window
    that stays above the other windows, on every desktop (every space of
    macOS, over the applications in full screen too), in a corner of the
    work area of its monitor. It loses its title bar where the system
    allows: the empty parts of its content move it, its edges resize it,
    and its size keeps the proportions it was given. Leaving it gives back
    the size, place, frame and state the window had.

    Raven does not add a button to leave it: the content shows one, with
    the built-in action "window.picture_in_picture" (it goes in and out).
    Returns: R_FALSE when the window system cannot keep a window above the
    others (Wayland): the window is left as it is.
*)
val rwindow_set_picture_in_picture : rid -> bool -> bool

val rwindow_is_picture_in_picture : rid -> bool

(** Size (logical units) and corner of the window in picture in
    picture, for the next time it goes in (now, when it is in). 0, 0 (the
    default): 320 wide, with the proportions the content has when it goes
    in. The proportions of width / height are kept while the user resizes.
*)
val rwindow_set_picture_in_picture_layout : rid -> width:int -> height:int -> corner:int -> unit

(** Centers the window on the work area of its monitor (no task bar). *)
val rwindow_center : rid -> unit

(** Shows (R_TRUE) or hides (R_FALSE) the inspector of the window: a
    window beside it that lists its widgets as a tree, says what the
    selected one is (type, name, classes, place and size in the window,
    desired size, constraints, slot, visibility, state, style, action,
    children) and what the last frame cost (layout, paint and render
    times, widgets, instances, draw calls). The selected widget is
    outlined in the window, with its type and size. "Pick" selects the
    next widget clicked in the window (that click goes to the inspector
    only). It follows the window as it changes; closing it hides it, and
    it goes with the window. Nothing opens it but this function.
*)
val rwindow_set_inspector : rid -> bool -> unit

val rwindow_is_inspector_shown : rid -> bool

(** Returns: The window of the inspector of a window (to place it), or R_INVALID_ID when it is hidden. *)
val rwindow_get_inspector : rid -> rid

(** Returns: R_TRUE for a window created with R_WINDOW_SPLASH_SCREEN (IsSplashScreen in XML). *)
val rwindow_is_splash_screen : rid -> bool

(** Asks for a new frame even if no widget changed. Thread-safe. *)
val rwindow_request_redraw : rid -> unit

(** R_TRUE redraws the window every frame (games, live viewports). *)
val rwindow_set_continuous_redraw : rid -> bool -> unit

val rwindow_set_close_callback : rid -> r_window_close_callback option -> unit ptr -> unit

val rwindow_set_resize_callback : rid -> r_window_resize_callback option -> unit ptr -> unit

(** Takes what is dropped on the window from other applications,
    where no widget takes it (Rwidget_set_drop_callback). NULL removes it.
*)
val rwindow_set_drop_callback : rid -> r_drop_callback option -> unit ptr -> unit

(** During R_DROP_ENTER / R_DROP_MOVE only: choose Raven's highlight
    in target-local logical units (window-local for a window callback).
    Clipped to the target; zero width or height hides it without refusing
    the drop. Each callback starts with the default highlight again.
    Dimensions must be finite and nonnegative; coordinates must be finite.
*)
val rdrop_set_highlight_rect : x:float -> y:float -> width:float -> height:float -> unit

val rwindow_set_user_handle : rid -> unit ptr -> unit

val rwindow_get_user_handle : rid -> unit ptr

(** Fills `native` with the OS handles of the window.

    Returns (result, native).
*)
val rwindow_get_native_handle : rid -> bool * r_native_window structure

(** Reads back the last rendered frame as tightly packed RGBA8 pixels.
    Blocks until the frame is rendered. Free the result with Rpixels_free.
    The alpha is 255, except for a window that is seen through
    (R_WINDOW_TRANSPARENT): its pixels are then premultiplied by their
    alpha, as the window system receives them.
    Returns: NULL when the backend cannot capture.

    Returns (result, width, height).
*)
val rwindow_capture : rid -> Unsigned.uint8 ptr * int * int

(** Widget that has the keyboard focus in the window, or R_INVALID_ID. *)
val rwindow_get_focused_widget : rid -> rid

(** Deepest widget under the cursor, or R_INVALID_ID. *)
val rwindow_get_hovered_widget : rid -> rid

(** Returns (x, y). *)
val rwindow_get_mouse_position : rid -> float * float

(** Inject input as if it came from the OS. Positions are in logical units.
    Useful for automated tests, replays and when Raven is driven by a host
    application.
*)
val rwindow_inject_mouse_move : rid -> x:float -> y:float -> unit

val rwindow_inject_mouse_button : rid -> int -> bool -> unit

val rwindow_inject_mouse_wheel : rid -> wheel_x:float -> wheel_y:float -> unit

val rwindow_inject_key : rid -> int -> bool -> int -> unit

val rwindow_inject_text : rid -> string -> unit

(** The text an input method is composing (preedit: Chinese,
    Japanese, Korean, dead keys), as the platforms send it. The focused
    TextInput, SpinBox or TextEditor shows it at its caret, underlined, in
    place of its selection, but it is not in its text and no changed
    callback runs. [selection_start, selection_end) are bytes of `text`:
    the part the input method works on (underlined thicker), or the caret
    when they are equal; -1 is the end of `text`. NULL or "" ends the
    composition without typing anything (cancel). The committed text comes
    through Rwindow_inject_text, which ends the composition too, and so
    does a change of focus. Ignored when the focus takes no text.
*)
val rwindow_inject_composition : rid -> string option -> selection_start:int -> selection_end:int -> unit

(** A drag from another application moves over the window
    (`inside` R_TRUE) or leaves it.
    Returns: R_TRUE when a drop at this position would be accepted.
*)
val rwindow_inject_drag : rid -> x:float -> y:float -> bool -> bool

(** Drops files and / or text at a position. Returns R_TRUE when a target took them. *)
val rwindow_inject_drop : rid -> x:float -> y:float -> char ptr ptr -> int -> string -> bool

(** The end of the drag out of the window that the window system
    holds (Rdrag_begin_external), as it reports it: `operation` is what the
    target did (an RDragOperation). Returns R_FALSE when no such drag is in
    progress.
*)
val rwindow_inject_drag_end : rid -> int -> bool

(** Back, as the system sends it (Rwindow_set_back_callback). Returns R_TRUE when something took it. *)
val rwindow_inject_back : rid -> bool

(** R_TRUE while the key is held down in the window (cleared when the window loses the keyboard). *)
val rwindow_is_key_down : rid -> int -> bool

(** R_TRUE while the mouse button is held down over (or captured by) the window. *)
val rwindow_is_mouse_button_down : rid -> int -> bool

(** Modifiers (RModifier) of the last input event.

    Compare with [land] and the [Types.r_mod_*] constants.
*)
val rwindow_get_modifiers : rid -> int

(** R_TRUE while the pointer is over the client area. *)
val rwindow_is_mouse_inside : rid -> bool

(** R_TRUE when the keyboard focus is in a text input, spin box or text editor. *)
val rwindow_wants_text_input : rid -> bool

(** The kind of the focused text input; R_FALSE when there is none.

    Returns (result, info).
*)
val rwindow_get_text_input_info : rid -> bool * r_text_input_info structure

(** Its text (UTF-8), valid until it changes; NULL when there is none. *)
val rwindow_get_text_input_text : rid -> string option

(** Its selection: start == end is the caret. R_FALSE when there is none.

    Returns (result, start, end).
*)
val rwindow_get_text_input_selection : rid -> bool * int * int

(** Selects bytes [start, end) of it (end before start puts the caret at end). *)
val rwindow_set_text_input_selection : rid -> start:int -> end_:int -> bool

(** Replaces bytes [start, end) of it with `text` and puts the caret
    after it, as typing would (the changed callback runs; MaxLength
    applies). R_FALSE when there is none or it is read-only.
*)
val rwindow_replace_text_input : rid -> start:int -> end_:int -> string -> bool

(** The composition of the input method in progress (UTF-8, valid
    until it changes) and its selection in bytes; NULL when there is none.
    Any output pointer may be NULL.

    Returns (result, selection_start, selection_end).
*)
val rwindow_get_text_composition : rid -> string option * int * int

(** R_TRUE while a menu, list or dialog is open over the window. *)
val rwindow_has_popup : rid -> bool

(** Last painted caret in window pixels (x, y, width, height), including scrolling and scale.
    Call after Rdraw_frame. Independent of the blink phase. Returns R_FALSE and zeros the
    outputs when there is no visible editable caret, the window is inactive, or focus changed
    since painting. Any output pointer may be NULL. While an input method
    composes, it is the caret inside the composition: where its candidate
    window goes.

    Returns (result, x, y, width, height).
*)
val rwindow_get_text_input_rect : rid -> bool * int * int * int * int

(** Returns: Number of open in-window popups (menus, combo lists, pickers), bottom to top. *)
val rwindow_get_popup_count : rid -> int

(** Returns: Root widget of popup `index`, whose rect is in window coordinates; R_INVALID_ID out of range. *)
val rwindow_get_popup : rid -> int -> rid

(** R_FALSE: Tab no longer moves the keyboard focus (the application uses it as a shortcut). Default R_TRUE. *)
val rwindow_set_tab_navigation : rid -> bool -> unit

val rwindow_set_event_hook : rid -> r_window_event_hook option -> unit ptr -> unit

(** Starts dragging `data` from `source` (call it while a mouse button
    is held, typically from a mouse-move event once the pointer has moved
    a few units). Until the button is released, the widgets with a drop
    callback (Rwidget_set_drop_callback) under the pointer receive
    R_DROP_ENTER / MOVE / LEAVE and, on release, R_DROP_DROPPED, with
    `drag_type` set and `text` = `data`. Returning R_FALSE from the callback
    refuses the drop there. Escape cancels. `label` follows the pointer.
    Returns: R_FALSE when the widget is not in a window.
*)
val rdrag_begin : rid -> type_:string -> data:string -> label:string -> bool

(** R_TRUE while a drag started by Rdrag_begin is in progress in the window. *)
val rdrag_is_active : rid -> bool

(** Type of the drag in progress, or NULL. *)
val rdrag_get_type : rid -> string option

(** Data of the drag in progress, or NULL. *)
val rdrag_get_data : rid -> string option

(** Ends the drag in progress without dropping (the target receives R_DROP_LEAVE). *)
val rdrag_cancel : rid -> unit

(** Lets the user drag data out of the window, to another
    application: a picture into a document, files into the file manager,
    text into an editor. `items` is one content in several formats
    (RDataItem, copied): the target takes the one it prefers.
    `operations` is a bitmask of RDragOperation the target may do (0:
    R_DRAG_OPERATION_COPY).

    Call it as Rdrag_begin, while the mouse button is held (from a mouse
    move once the pointer has moved a few units). The window system then
    takes the drag at the next move of the pointer: it shows the picture
    that follows the pointer (Rdrag_set_image) and the cursor that tells
    what a drop there does; the button released, `callback` (may be NULL)
    is told what the target did.

    Called while a drag inside the application (Rdrag_begin) is in progress
    in the window of `source`, it gives that drag the data for outside:
    the drag stays inside the window, to its drop targets, and becomes a
    drag of the window system only when the pointer leaves the window.
    Brought back over a window of the application, it still comes to the
    drop targets with the type and data given to Rdrag_begin.

    Implemented on macOS and Windows; elsewhere it returns R_FALSE
    (Rdrag_external_supported).
    Returns: R_FALSE when the widget is not in a window or the window
    system cannot drag out of its windows.
*)
val rdrag_begin_external : rid -> r_data_item structure ptr -> count:int -> operations:int -> r_drag_finished_callback option -> unit ptr -> bool

(** The picture that follows the pointer during the drag given by
    Rdrag_begin_external (RGBA8 pixels, straight alpha, tightly packed,
    copied), held by the pointer at its center. Call it right after
    Rdrag_begin_external. Without it the system chooses: the picture
    dragged, the icons of the files, or a generic one.
*)
val rdrag_set_image : Unsigned.uint8 ptr -> width:int -> height:int -> unit

(** R_TRUE when the window system lets Raven drag data out of its windows (Rdrag_begin_external). *)
val rdrag_external_supported : unit -> bool

(** R_TRUE from Rdrag_begin_external until its callback was called. *)
val rdrag_external_is_active : unit -> bool

val rwindow_register_shortcut : rid -> key:int -> modifiers:int -> string -> unit

val rwindow_unregister_shortcut : rid -> key:int -> modifiers:int -> unit

(** The name of the application, as a reverse domain name
    ("com.example.notes"): the folder of its remembered state. May be
    called before Rinit. Without it, RInitDesc::app_name is used, else
    "raven". Characters other than letters, digits, '.', '-' and '_'
    become '_'.
*)
val rapp_set_id : string -> unit

(** Returns: The id given to Rapp_set_id, else RInitDesc::app_name, else "raven". *)
val rapp_get_id : unit -> string

(** Remembers the window under `key` (several windows take
    different keys): what was saved under that key is put back now, the
    size and place at once and the state of the widgets at the next
    layout, then the window is saved as it changes. NULL stops remembering
    it (what was saved stays). To see no jump from the default size,
    create the window with R_WINDOW_HIDDEN, call this, then Rwindow_show
    (XML does that for Remember="key").
*)
val rwindow_set_remember : rid -> string option -> unit

(** Returns: The key given to Rwindow_set_remember, or NULL. *)
val rwindow_get_remember : rid -> string option

(** Saves the window and its widgets now and writes the file.
    Returns: R_FALSE when the window is not remembered or the file cannot be written.
*)
val rwindow_save_state : rid -> bool

(** Puts back what was saved for the window now (its widgets
    included): after the application has built content that was not there
    at Rwindow_set_remember. Returns: R_FALSE when nothing was saved for it.
*)
val rwindow_restore_state : rid -> bool

(** Whether a widget, and what it contains, is remembered with its window. Default: R_REMEMBER_DEFAULT. *)
val rwidget_set_remember : rid -> int -> unit

val rwidget_get_remember : rid -> int

(** Keeps a value of the application in the same file (the last
    file opened, a choice of the user): it is there at the next launch.
    NULL removes it. Written with the rest (Rstate_save to write now).
*)
val rstate_set_string : string -> string option -> unit

(** Returns: The value kept under `key`, or `fallback`. Valid until that value changes. *)
val rstate_get_string : string -> string option -> string option

(** Forgets everything remembered (windows, widgets and values); the
    file is emptied at the next save. A window still remembered is saved
    again when it changes or closes: Rwindow_set_remember(window, NULL)
    first for a next launch that starts from the defaults.
*)
val rstate_clear : unit -> unit

(** Writes what changed now. Returns: R_FALSE when the file cannot be written. *)
val rstate_save : unit -> bool

(** The file of the remembered state. NULL (the default): state.ini
    in a folder named after Rapp_get_id in RAVEN_STATE_DIR when that
    variable is set, else in
      Windows   %APPDATA%
      macOS     ~/Library/Application Support (iOS: in the sandbox of the application)
      Linux     $XDG_STATE_HOME, else ~/.local/state
      Android   the internal storage of the application
      browsers  /persistent when the application mounted it (Rweb_mount_persistent): kept in IndexedDB
    A run driven by the environment (RAVEN_HEADLESS, RAVEN_SCRIPT...) has no
    file unless RAVEN_STATE_DIR is set or a path given here: it remembers in
    memory only, and Rstate_get_path gives "".
*)
val rstate_set_path : string option -> unit

(** Returns: The file of the remembered state (it may not exist yet). *)
val rstate_get_path : unit -> string

(** Seconds a change has to settle before it is written. Default: 1. *)
val rstate_set_save_delay : float -> unit
