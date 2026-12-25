(* Generated from the C headers by tools/bindgen (Raven 0.3): do not edit. *)
[@@@warning "-33"]

(** title Text shown in the bar; NULL shows the title of the window. *)
val header_bar_create : string option -> (Types.widget, Error.t) result

(** title NULL shows the title of the window. *)
val header_bar_set_title : Types.widget -> string option -> unit

(** buttons Bitmask of RHeaderButtons. All by default; the maximize button only shows on a resizable window. *)
val header_bar_set_buttons : Types.widget -> Types.Header_buttons.t -> unit

(** side R_HALIGN_RIGHT: minimize, maximize, close, as on Windows.
    R_HALIGN_LEFT: three round colored buttons, as on macOS. Until it is
    set, the side is the one of the system the program runs on (left on
    macOS, right elsewhere), whatever the look.
*)
val header_bar_set_button_side : Types.widget -> Types.Rh_align.t -> unit

(** align R_HALIGN_CENTER (default) or R_HALIGN_LEFT. *)
val header_bar_set_title_align : Types.widget -> Types.Rh_align.t -> unit

(** R_TRUE: the title sits in a dark tab hanging from the top edge of
    the bar (slanted sides, round bottom corners). XML: TitleStyle="Notch".
*)
val header_bar_set_title_notch : Types.widget -> bool -> unit

(** R_FALSE removes the background of the bar: for a header that
    floats above the content (in an Overlay) or sits inside a glass panel.
*)
val header_bar_set_background : Types.widget -> bool -> unit

val dock_area_create : unit -> (Types.widget, Error.t) result

(** Adds a panel. The dock area takes ownership of the widget.
    title    Text of its tab.
    side     Where it goes.
    relative A panel of the area to split or to share tabs with, or
                    R_INVALID_ID for the whole area (with R_DOCK_TAB: the
                    first group of tabs).
    size     Part of the split space given to the new panel, 0..1
                    (0 = a half, or a quarter along the whole area).
*)
val dock_area_add_panel : area:Types.widget -> panel:Types.widget -> string -> Types.Dock_side.t -> Types.widget option -> float -> unit

(** Moves a panel of the area somewhere else in it. *)
val dock_area_move_panel : area:Types.widget -> panel:Types.widget -> Types.Dock_side.t -> Types.widget option -> float -> unit

(** Removes a panel and deletes it. *)
val dock_area_close_panel : area:Types.widget -> panel:Types.widget -> unit

val dock_area_set_panel_title : area:Types.widget -> panel:Types.widget -> string -> unit

(** Icon drawn before the title of the tab of a panel (and on the chip while it is dragged).
    texture Texture of the icon, R_INVALID_ID removes it.
    u0,v0,u1,v1 Region of the texture (0, 0, 1, 1 : all of it).
    tint    R_TRUE: the texture is a mask drawn in the text color of the tab (monochrome icons).
*)
val dock_area_set_panel_icon : area:Types.widget -> panel:Types.widget -> texture:Types.texture option -> u0:float -> v0:float -> u1:float -> v1:float -> bool -> unit

(** R_FALSE removes the close button of the tab of a panel. Panels can be closed by default. *)
val dock_area_set_panel_closable : area:Types.widget -> panel:Types.widget -> bool -> unit

(** Takes a panel out of the arrangement without deleting it (a
    window of an application closed from its menu). Its tab disappears
    and its neighbours take its place; the area remembers where it was.
*)
val dock_area_hide_panel : area:Types.widget -> panel:Types.widget -> unit

(** Puts a hidden panel back where it was, and brings its tab to the front (also for a panel that is not hidden). *)
val dock_area_open_panel : area:Types.widget -> panel:Types.widget -> unit

(** Returns: R_TRUE when the panel is in the arrangement (not hidden), shown or behind another tab. *)
val dock_area_is_panel_open : area:Types.widget -> panel:Types.widget -> bool

(** R_TRUE: the close button of a tab hides its panel
    (Rdock_area_hide_panel) instead of deleting it. XML: CloseHides="true".
    The close callback is asked first either way.
*)
val dock_area_set_close_hides : Types.widget -> bool -> unit

(** Brings the tab of a panel to the front. *)
val dock_area_show_panel : area:Types.widget -> panel:Types.widget -> unit

(** Returns: R_TRUE when the panel is the one shown in its group of tabs. *)
val dock_area_is_panel_shown : area:Types.widget -> panel:Types.widget -> bool

(** R_FALSE stops the user from moving the panels (the borders can still be dragged). *)
val dock_area_set_movable : Types.widget -> bool -> unit

(** Describes how the panels are arranged, as a short text to keep
    in a settings file. Panels are named by their widget name
    (Rwidget_set_name): unnamed panels are not part of the description.
    Returns: A string valid until the next call.
*)
val dock_area_save_layout : Types.widget -> string

(** Arranges the panels as a saved description says. Panels of the
    area that the description does not name keep a place; names it has
    that match no panel are ignored in legacy descriptions. Versioned
    descriptions with floating cards reject unknown or duplicate names.
    Returns: R_FALSE when the text is not a layout (nothing is changed).
*)
val dock_area_load_layout : Types.widget -> string -> bool

(** Tearing: a tab dragged out of the area takes its panel to a
    window of its own (a floating area of the same family), and a tab
    dragged from such a window over the area docks it back where it is
    dropped. A double click on the tab of a floating window, or closing
    that window, puts its panels back where they were. Dragging the only
    tab of a floating window moves the window. R_TRUE by default; XML:
    Tearable="false". The functions of this area that take a panel also
    work on its panels that are in floating windows.
*)
val dock_area_set_tearable : Types.widget -> bool -> unit

val dock_area_is_tearable : Types.widget -> bool

(** Default for future floats/tears; existing floating panels keep their mode. *)
val dock_area_set_float_mode : Types.widget -> Types.Dock_float_mode.t -> unit

(** Floats a panel. Native mode: screen x/y; in-window mode: window-local logical x/y. Returns its containing window. *)
val dock_area_float_panel : area:Types.widget -> panel:Types.widget -> x:int -> y:int -> (Types.window, Error.t) result

(** A floating panel goes back where it was in the area. *)
val dock_area_dock_panel : area:Types.widget -> panel:Types.widget -> unit

(** The window a floating panel is in, R_INVALID_ID when it is docked in the area. *)
val dock_area_get_panel_window : area:Types.widget -> panel:Types.widget -> Types.window option

val island_create : unit -> (Types.widget, Error.t) result

(** Unfolds or folds the island. The changed callback is not called. *)
val island_set_expanded : Types.widget -> bool -> unit

val island_is_expanded : Types.widget -> bool

(** Unfolds the island, and folds it back by itself after a while:
    to tell something to the user. It stays open while the pointer is on it.
*)
val island_expand_for : Types.widget -> float -> unit

(** R_TRUE (default): the island unfolds under the pointer and folds back when it leaves. *)
val island_set_expand_on_hover : Types.widget -> bool -> unit

(** R_TRUE (default): a click on the island unfolds or folds it. *)
val island_set_expand_on_click : Types.widget -> bool -> unit

(** R_TRUE gives the island square upper corners: a notch that hangs
    from the edge it touches, instead of a capsule that floats under it.
*)
val island_set_attached : Types.widget -> bool -> unit

(** R_TRUE: on a screen with a camera housing at its top (the notch
    of a MacBook), the island of a window (Rwindow_set_island) lives in the
    housing itself, in a window of its own anchored to the screen: it stays
    there when the window is moved, and takes the mouse and the keyboard as
    usual. Folded, it is the housing grown into two ears: the first Spacer
    of its folded content becomes the room of the camera (what is before
    it shows on the left, what is after on the right). Unfolded, its
    content starts under the camera.

    It is in the housing while its window is the last one of the
    application the user worked in, is shown, and is on that screen; it
    goes back into its window otherwise, and on the window systems and
    screens without a housing (where nothing changes). XML: Notch="true".
*)
val island_set_notch : Types.widget -> bool -> unit

val island_get_notch : Types.widget -> bool

(** R_TRUE while the island is in the camera housing of the screen. *)
val island_is_in_notch : Types.widget -> bool

(** Shows a widget (usually an island) floating at the top of a
    window, in the middle, above its content. The window takes ownership;
    the previous one is deleted. R_INVALID_ID removes it. The padding of
    its slot (Rslot_set_padding) is its distance from the top edge.
*)
val window_set_island : window:Types.window -> widget:Types.widget option -> unit

val window_get_island : Types.window -> Types.widget option

(** A progress bar on the icon of the application: on the button of
    the window in the taskbar (Windows), on the icon in the Dock (macOS),
    on the launcher (Linux). There is one icon for the whole application in
    the Dock and the launchers: the last window that set it is shown.
    value From 0 to 1 (not used by NONE and INDETERMINATE).
    Returns: R_FALSE where the system shows no progress.
*)
val window_set_taskbar_progress : Types.window -> Types.Taskbar_progress.t -> float -> bool

(** Asks the user to look at the window when it is not the active
    one: its taskbar button flashes (Windows), the icon bounces in the
    Dock (macOS), the window is marked urgent (X11, the launchers of
    Linux). `critical`: until the user comes to the window; otherwise a few
    times. Nothing happens when the window is already the active one.
*)
val window_request_attention : Types.window -> bool -> bool

(** A short text on the icon of the application: a number of unread
    messages, "!". macOS: the badge of the Dock. Windows: a small round
    icon on the taskbar buttons of the windows, drawn from the text (one
    to three characters fit). Linux: a number only (the text is read as
    one; anything else shows nothing). NULL or "": no badge.
*)
val taskbar_set_badge : string option -> bool

(** The menu of the icon of the application in the Dock (macOS),
    above the entries of the system. A MENU without a parent: its
    MenuItems fire as when chosen in a window (clicked callback, action),
    and what changes in it shows the next time the menu opens.
    R_INVALID_ID: none. R_FALSE where the system has no such menu.
*)
val taskbar_set_menu : Types.widget option -> bool

(** Returns: R_TRUE when the system shows tray icons: always on Windows and
    macOS; on Linux, when a host of StatusNotifierItem runs (the panel of
    the desktop). An icon made where none runs yet appears when one starts.
*)
val tray_is_supported : unit -> bool

(** Puts an icon of the application beside the clock. While one
    exists, the application goes on running when its last window closes
    (Ris_running): Rquit (or the action app.quit) ends it.
    Returns: R_INVALID_ID where the system has none.
*)
val tray_create : unit -> (Types.resource, Error.t) result

val tray_destroy : Types.resource -> unit

val tray_is_valid : Types.resource -> bool

(** The text shown when the pointer rests on the icon (and its title for the Linux panels). *)
val tray_set_tooltip : Types.resource -> string -> unit

(** The menu the system shows for the icon: on a right click
    (Windows, Linux), on a click (macOS). A MENU without a parent, whose
    MenuItems fire as when chosen in a window; what changes in it shows
    the next time it opens. R_INVALID_ID: none.
*)
val tray_set_menu : tray:Types.resource -> menu:Types.widget option -> unit

(** A short text shown beside the icon (macOS menu bar), drawn by the
    system in its own font and colors; the item widens to fit it. NULL or
    "": the icon alone. Systems that show no text there ignore it (the
    tooltip is the place for it).
*)
val tray_set_title : Types.resource -> string option -> unit

(** Where the icon is on the screen, in the units and coordinates of
    Rwindow_set_position (a window can then open just under it).
    Returns: R_FALSE when the system does not tell (the outputs are then 0).
*)
val tray_get_rect : Types.resource -> bool * int * int * int * int
