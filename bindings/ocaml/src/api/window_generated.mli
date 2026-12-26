(* Generated from the C headers by tools/bindgen (Raven 0.3): do not edit. *)
[@@@warning "-33"]

(** Closes a window and deletes its content widgets. *)
val destroy : Types.window -> unit

val is_valid : Types.window -> bool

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
val get_count : unit -> int

(** Returns: The index-th window, from 0 to Rwindow_get_count() - 1, in the
    order they were created; R_INVALID_ID out of range. Destroying a window
    moves the ones after it down, and takes the windows it owns with it:
    to destroy several, read the handles first, then destroy the ones that
    are still valid (Rwindow_is_valid).
*)
val get_at : int -> Types.window option

(** Sets the root widget of the window. The window takes ownership of
    the widget; the previous content is deleted.
*)
val set_content : window:Types.window -> widget:Types.widget -> unit

val get_content : Types.window -> Types.widget option

val set_title : Types.window -> string -> unit

val get_title : Types.window -> string

val set_size : Types.window -> width:int -> height:int -> unit

val get_size : Types.window -> int * int

(** No widget of the window has the keyboard focus any more: on mobile, the on-screen keyboard goes away. *)
val clear_focus : Types.window -> unit

(** R_TRUE while the application has somewhere to go back to (a page
    under the one shown). Android 13 and later ask for Back only while the
    window wants it (predictive back): at the root page the system handles
    Back itself and animates back to the home screen. Default R_FALSE.
*)
val set_back_enabled : Types.window -> bool -> unit

(** Returns: R_TRUE while Back would be taken: a popup or dialog is open, or Rwindow_set_back_enabled said so. *)
val wants_back : Types.window -> bool

val set_min_size : Types.window -> width:int -> height:int -> unit

val set_position : Types.window -> x:int -> y:int -> unit

val get_position : Types.window -> int * int

(** Size of the drawable area in pixels. *)
val get_framebuffer_size : Types.window -> int * int

(** Returns: Pixels per logical unit (monitor scale x global UI scale). *)
val get_scale : Types.window -> float

val show : Types.window -> unit

val hide : Types.window -> unit

(** Shows the window in front of the others with the keyboard, and
    makes the application the active one. Rwindow_show alone does not take
    the keyboard from another application (a prompt that appears while the
    user types elsewhere); this is for a window the user just asked for (a
    card opened from a tray icon). Where the system has no such request,
    the same as Rwindow_show.
*)
val focus : Types.window -> unit

val maximize : Types.window -> unit

val minimize : Types.window -> unit

val restore : Types.window -> unit

val is_maximized : Types.window -> bool

val is_minimized : Types.window -> bool

(** Returns: R_TRUE while the window is the one the user is working in. *)
val is_active : Types.window -> bool

(** Asks to close the window, as the close button of its title bar
    does: the close callback is asked first and may refuse.
*)
val close : Types.window -> unit

(** Custom headers. Call these from a mouse-down handler, while the left
    button is held: the window follows the pointer until the button is
    released (the widget does not receive the release). A
    R_WIDGET_HEADER_BAR and the widgets given to Rwidget_set_window_drag do
    it by themselves.
*)
val begin_move : Types.window -> unit

val begin_resize : Types.window -> Types.Window_edge.t -> unit

val set_clear_color : Types.window -> r:float -> g:float -> b:float -> a:float -> unit

(** Image drawn behind the content, scaled to cover the window:
    what the glass of a glass theme looks through. R_INVALID_ID removes it.
*)
val set_background : window:Types.window -> texture:Types.texture option -> unit

(** Chooses what shows behind a window created with
    R_WINDOW_TRANSPARENT (see RBackdrop). With anything but
    R_BACKDROP_NONE the window is not cleared with its color and the
    wallpaper of the theme is not drawn: only what the widgets draw hides
    the screen. In XML: <Window Backdrop="Blur">.
    Returns: R_TRUE when the window system does it; R_FALSE (the window
    then stays as it was) without R_WINDOW_TRANSPARENT, or when it cannot.
*)
val set_backdrop : Types.window -> Types.Backdrop.t -> bool

val get_backdrop : Types.window -> Types.Backdrop.t

(** Gives the window a theme of its own, by name ("Dark",
    "WindowsLight", or a theme of Rtheme_load): everything inside it (its
    content, its island, its menus, lists and dialogs, its background) is
    drawn with that theme, while the other windows keep the one of the
    application (Rtheme_use). A widget given Rwidget_set_theme keeps its own.
    In XML: <Window Theme="...">.
    name NULL or "": the theme of the application again.
    Returns: R_FALSE, after reporting an error, when no theme has that name.
*)
val set_theme : Types.window -> string option -> bool

(** Returns: Name of the theme the window is drawn with (the one of the application when it has none of its own). *)
val get_theme : Types.window -> string

(** Returns: R_TRUE when the window has a theme of its own (Rwindow_set_theme). *)
val has_own_theme : Types.window -> bool

(** Opacity of the whole window, its frame included, from 0 to 1:
    a window that fades, a tool that lets what is under it show.
    Returns: R_FALSE when the window system cannot do it.
*)
val set_opacity : Types.window -> float -> bool

val get_opacity : Types.window -> float

(** Keeps the window above the other windows (splash screens, tools).
    Returns: R_FALSE when the window system cannot do it.
*)
val set_topmost : Types.window -> bool -> bool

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
val set_owner : window:Types.window -> owner:Types.window option -> bool

(** Returns: The owner of the window (Rwindow_set_owner), or R_INVALID_ID. *)
val get_owner : Types.window -> Types.window option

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
val set_picture_in_picture : Types.window -> bool -> bool

val is_picture_in_picture : Types.window -> bool

(** Size (logical units) and corner of the window in picture in
    picture, for the next time it goes in (now, when it is in). 0, 0 (the
    default): 320 wide, with the proportions the content has when it goes
    in. The proportions of width / height are kept while the user resizes.
*)
val set_picture_in_picture_layout : Types.window -> width:int -> height:int -> corner:Types.Picture_in_picture_corner.t -> unit

(** Centers the window on the work area of its monitor (no task bar). *)
val center : Types.window -> unit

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
val set_inspector : Types.window -> bool -> unit

val is_inspector_shown : Types.window -> bool

(** Returns: The window of the inspector of a window (to place it), or R_INVALID_ID when it is hidden. *)
val get_inspector : Types.window -> Types.window option

(** Returns: R_TRUE for a window created with R_WINDOW_SPLASH_SCREEN (IsSplashScreen in XML). *)
val is_splash_screen : Types.window -> bool

(** Asks for a new frame even if no widget changed. Thread-safe. *)
val request_redraw : Types.window -> unit

(** R_TRUE redraws the window every frame (games, live viewports). *)
val set_continuous_redraw : Types.window -> bool -> unit

(** During R_DROP_ENTER / R_DROP_MOVE only: choose Raven's highlight
    in target-local logical units (window-local for a window callback).
    Clipped to the target; zero width or height hides it without refusing
    the drop. Each callback starts with the default highlight again.
    Dimensions must be finite and nonnegative; coordinates must be finite.
*)
val drop_set_highlight_rect : x:float -> y:float -> width:float -> height:float -> unit

(** Widget that has the keyboard focus in the window, or R_INVALID_ID. *)
val get_focused_widget : Types.window -> Types.widget option

(** Deepest widget under the cursor, or R_INVALID_ID. *)
val get_hovered_widget : Types.window -> Types.widget option

val get_mouse_position : Types.window -> float * float

(** Inject input as if it came from the OS. Positions are in logical units.
    Useful for automated tests, replays and when Raven is driven by a host
    application.
*)
val inject_mouse_move : Types.window -> x:float -> y:float -> unit

val inject_mouse_button : Types.window -> Types.Mouse_button.t -> bool -> unit

val inject_mouse_wheel : Types.window -> wheel_x:float -> wheel_y:float -> unit

val inject_key : Types.window -> Types.Key.t -> bool -> Types.Modifier.t -> unit

val inject_text : Types.window -> string -> unit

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
val inject_composition : Types.window -> string option -> selection_start:int -> selection_end:int -> unit

(** A drag from another application moves over the window
    (`inside` R_TRUE) or leaves it.
    Returns: R_TRUE when a drop at this position would be accepted.
*)
val inject_drag : Types.window -> x:float -> y:float -> bool -> bool

(** The end of the drag out of the window that the window system
    holds (Rdrag_begin_external), as it reports it: `operation` is what the
    target did (an RDragOperation). Returns R_FALSE when no such drag is in
    progress.
*)
val inject_drag_end : Types.window -> Types.Drag_operation.t -> bool

(** Back, as the system sends it (Rwindow_set_back_callback). Returns R_TRUE when something took it. *)
val inject_back : Types.window -> bool

(** R_TRUE while the key is held down in the window (cleared when the window loses the keyboard). *)
val is_key_down : Types.window -> Types.Key.t -> bool

(** R_TRUE while the mouse button is held down over (or captured by) the window. *)
val is_mouse_button_down : Types.window -> Types.Mouse_button.t -> bool

(** Modifiers (RModifier) of the last input event. *)
val get_modifiers : Types.window -> Types.Modifier.t

(** R_TRUE while the pointer is over the client area. *)
val is_mouse_inside : Types.window -> bool

(** R_TRUE when the keyboard focus is in a text input, spin box or text editor. *)
val wants_text_input : Types.window -> bool

(** Its text (UTF-8), valid until it changes; NULL when there is none. *)
val get_text_input_text : Types.window -> string option

(** Its selection: start == end is the caret. R_FALSE when there is none. *)
val get_text_input_selection : Types.window -> bool * int * int

(** Selects bytes [start, end) of it (end before start puts the caret at end). *)
val set_text_input_selection : Types.window -> start:int -> end_:int -> bool

(** Replaces bytes [start, end) of it with `text` and puts the caret
    after it, as typing would (the changed callback runs; MaxLength
    applies). R_FALSE when there is none or it is read-only.
*)
val replace_text_input : Types.window -> start:int -> end_:int -> string -> bool

(** The composition of the input method in progress (UTF-8, valid
    until it changes) and its selection in bytes; NULL when there is none.
    Any output pointer may be NULL.
*)
val get_text_composition : Types.window -> string option * int * int

(** R_TRUE while a menu, list or dialog is open over the window. *)
val has_popup : Types.window -> bool

(** Last painted caret in window pixels (x, y, width, height), including scrolling and scale.
    Call after Rdraw_frame. Independent of the blink phase. Returns R_FALSE and zeros the
    outputs when there is no visible editable caret, the window is inactive, or focus changed
    since painting. Any output pointer may be NULL. While an input method
    composes, it is the caret inside the composition: where its candidate
    window goes.
*)
val get_text_input_rect : Types.window -> bool * int * int * int * int

(** Returns: Number of open in-window popups (menus, combo lists, pickers), bottom to top. *)
val get_popup_count : Types.window -> int

(** Returns: Root widget of popup `index`, whose rect is in window coordinates; R_INVALID_ID out of range. *)
val get_popup : Types.window -> int -> Types.widget option

(** R_FALSE: Tab no longer moves the keyboard focus (the application uses it as a shortcut). Default R_TRUE. *)
val set_tab_navigation : Types.window -> bool -> unit

(** Starts dragging `data` from `source` (call it while a mouse button
    is held, typically from a mouse-move event once the pointer has moved
    a few units). Until the button is released, the widgets with a drop
    callback (Rwidget_set_drop_callback) under the pointer receive
    R_DROP_ENTER / MOVE / LEAVE and, on release, R_DROP_DROPPED, with
    `drag_type` set and `text` = `data`. Returning R_FALSE from the callback
    refuses the drop there. Escape cancels. `label` follows the pointer.
    Returns: R_FALSE when the widget is not in a window.
*)
val drag_begin : Types.widget -> type_:string -> data:string -> label:string -> bool

(** R_TRUE while a drag started by Rdrag_begin is in progress in the window. *)
val drag_is_active : Types.window -> bool

(** Type of the drag in progress, or NULL. *)
val drag_get_type : Types.window -> string option

(** Data of the drag in progress, or NULL. *)
val drag_get_data : Types.window -> string option

(** Ends the drag in progress without dropping (the target receives R_DROP_LEAVE). *)
val drag_cancel : Types.window -> unit

(** R_TRUE when the window system lets Raven drag data out of its windows (Rdrag_begin_external). *)
val drag_external_supported : unit -> bool

(** R_TRUE from Rdrag_begin_external until its callback was called. *)
val drag_external_is_active : unit -> bool

val register_shortcut : Types.window -> key:Types.Key.t -> modifiers:Types.Modifier.t -> string -> unit

val unregister_shortcut : Types.window -> key:Types.Key.t -> modifiers:Types.Modifier.t -> unit

(** The name of the application, as a reverse domain name
    ("com.example.notes"): the folder of its remembered state. May be
    called before Rinit. Without it, RInitDesc::app_name is used, else
    "raven". Characters other than letters, digits, '.', '-' and '_'
    become '_'.
*)
val app_set_id : string -> unit

(** Returns: The id given to Rapp_set_id, else RInitDesc::app_name, else "raven". *)
val app_get_id : unit -> string

(** Remembers the window under `key` (several windows take
    different keys): what was saved under that key is put back now, the
    size and place at once and the state of the widgets at the next
    layout, then the window is saved as it changes. NULL stops remembering
    it (what was saved stays). To see no jump from the default size,
    create the window with R_WINDOW_HIDDEN, call this, then Rwindow_show
    (XML does that for Remember="key").
*)
val set_remember : Types.window -> string option -> unit

(** Returns: The key given to Rwindow_set_remember, or NULL. *)
val get_remember : Types.window -> string option

(** Saves the window and its widgets now and writes the file.
    Returns: R_FALSE when the window is not remembered or the file cannot be written.
*)
val save_state : Types.window -> bool

(** Puts back what was saved for the window now (its widgets
    included): after the application has built content that was not there
    at Rwindow_set_remember. Returns: R_FALSE when nothing was saved for it.
*)
val restore_state : Types.window -> bool

(** Whether a widget, and what it contains, is remembered with its window. Default: R_REMEMBER_DEFAULT. *)
val widget_set_remember : Types.widget -> Types.Remember.t -> unit

val widget_get_remember : Types.widget -> Types.Remember.t

(** Keeps a value of the application in the same file (the last
    file opened, a choice of the user): it is there at the next launch.
    NULL removes it. Written with the rest (Rstate_save to write now).
*)
val state_set_string : string -> string option -> unit

(** Returns: The value kept under `key`, or `fallback`. Valid until that value changes. *)
val state_get_string : string -> string option -> string option

(** Forgets everything remembered (windows, widgets and values); the
    file is emptied at the next save. A window still remembered is saved
    again when it changes or closes: Rwindow_set_remember(window, NULL)
    first for a next launch that starts from the defaults.
*)
val state_clear : unit -> unit

(** Writes what changed now. Returns: R_FALSE when the file cannot be written. *)
val state_save : unit -> bool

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
val state_set_path : string option -> unit

(** Returns: The file of the remembered state (it may not exist yet). *)
val state_get_path : unit -> string

(** Seconds a change has to settle before it is written. Default: 1. *)
val state_set_save_delay : float -> unit
