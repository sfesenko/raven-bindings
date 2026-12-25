(* Generated from the C headers by tools/bindgen (Raven 0.3): do not edit. *)
[@@@warning "-33"]

open Ctypes
open Raven_common.Types

(** title Text shown in the bar; NULL shows the title of the window. *)
val rheader_bar_create : string option -> rid

(** title NULL shows the title of the window. *)
val rheader_bar_set_title : rid -> string option -> unit

(** buttons Bitmask of RHeaderButtons. All by default; the maximize button only shows on a resizable window. *)
val rheader_bar_set_buttons : rid -> int -> unit

(** side R_HALIGN_RIGHT: minimize, maximize, close, as on Windows.
    R_HALIGN_LEFT: three round colored buttons, as on macOS. Until it is
    set, the side is the one of the system the program runs on (left on
    macOS, right elsewhere), whatever the look.
*)
val rheader_bar_set_button_side : rid -> int -> unit

(** align R_HALIGN_CENTER (default) or R_HALIGN_LEFT. *)
val rheader_bar_set_title_align : rid -> int -> unit

(** R_TRUE: the title sits in a dark tab hanging from the top edge of
    the bar (slanted sides, round bottom corners). XML: TitleStyle="Notch".
*)
val rheader_bar_set_title_notch : rid -> bool -> unit

(** R_FALSE removes the background of the bar: for a header that
    floats above the content (in an Overlay) or sits inside a glass panel.
*)
val rheader_bar_set_background : rid -> bool -> unit

val rdock_area_create : unit -> rid

(** Adds a panel. The dock area takes ownership of the widget.
    title    Text of its tab.
    side     Where it goes.
    relative A panel of the area to split or to share tabs with, or
                    R_INVALID_ID for the whole area (with R_DOCK_TAB: the
                    first group of tabs).
    size     Part of the split space given to the new panel, 0..1
                    (0 = a half, or a quarter along the whole area).
*)
val rdock_area_add_panel : area:rid -> panel:rid -> string -> int -> rid -> float -> unit

(** Moves a panel of the area somewhere else in it. *)
val rdock_area_move_panel : area:rid -> panel:rid -> int -> rid -> float -> unit

(** Removes a panel and deletes it. *)
val rdock_area_close_panel : area:rid -> panel:rid -> unit

val rdock_area_set_panel_title : area:rid -> panel:rid -> string -> unit

(** Icon drawn before the title of the tab of a panel (and on the chip while it is dragged).
    texture Texture of the icon, R_INVALID_ID removes it.
    u0,v0,u1,v1 Region of the texture (0, 0, 1, 1 : all of it).
    tint    R_TRUE: the texture is a mask drawn in the text color of the tab (monochrome icons).
*)
val rdock_area_set_panel_icon : area:rid -> panel:rid -> texture:rid -> u0:float -> v0:float -> u1:float -> v1:float -> bool -> unit

(** R_FALSE removes the close button of the tab of a panel. Panels can be closed by default. *)
val rdock_area_set_panel_closable : area:rid -> panel:rid -> bool -> unit

(** Takes a panel out of the arrangement without deleting it (a
    window of an application closed from its menu). Its tab disappears
    and its neighbours take its place; the area remembers where it was.
*)
val rdock_area_hide_panel : area:rid -> panel:rid -> unit

(** Puts a hidden panel back where it was, and brings its tab to the front (also for a panel that is not hidden). *)
val rdock_area_open_panel : area:rid -> panel:rid -> unit

(** Returns: R_TRUE when the panel is in the arrangement (not hidden), shown or behind another tab. *)
val rdock_area_is_panel_open : area:rid -> panel:rid -> bool

(** R_TRUE: the close button of a tab hides its panel
    (Rdock_area_hide_panel) instead of deleting it. XML: CloseHides="true".
    The close callback is asked first either way.
*)
val rdock_area_set_close_hides : rid -> bool -> unit

(** Brings the tab of a panel to the front. *)
val rdock_area_show_panel : area:rid -> panel:rid -> unit

(** Returns: R_TRUE when the panel is the one shown in its group of tabs. *)
val rdock_area_is_panel_shown : area:rid -> panel:rid -> bool

(** R_FALSE stops the user from moving the panels (the borders can still be dragged). *)
val rdock_area_set_movable : rid -> bool -> unit

(** Describes how the panels are arranged, as a short text to keep
    in a settings file. Panels are named by their widget name
    (Rwidget_set_name): unnamed panels are not part of the description.
    Returns: A string valid until the next call.
*)
val rdock_area_save_layout : rid -> string

(** Arranges the panels as a saved description says. Panels of the
    area that the description does not name keep a place; names it has
    that match no panel are ignored in legacy descriptions. Versioned
    descriptions with floating cards reject unknown or duplicate names.
    Returns: R_FALSE when the text is not a layout (nothing is changed).
*)
val rdock_area_load_layout : rid -> string -> bool

val rdock_area_set_close_callback : rid -> r_dock_close_callback option -> unit ptr -> unit

(** Tearing: a tab dragged out of the area takes its panel to a
    window of its own (a floating area of the same family), and a tab
    dragged from such a window over the area docks it back where it is
    dropped. A double click on the tab of a floating window, or closing
    that window, puts its panels back where they were. Dragging the only
    tab of a floating window moves the window. R_TRUE by default; XML:
    Tearable="false". The functions of this area that take a panel also
    work on its panels that are in floating windows.
*)
val rdock_area_set_tearable : rid -> bool -> unit

val rdock_area_is_tearable : rid -> bool

(** Default for future floats/tears; existing floating panels keep their mode. *)
val rdock_area_set_float_mode : rid -> int -> unit

(** How the windows of torn-off panels are made (native windows,
    R_DOCK_FLOAT_WINDOW; in-window cards are not windows).
    flags    RWindowFlags they are created with: R_WINDOW_NO_RESIZE,
                    R_WINDOW_BORDERLESS, R_WINDOW_CUSTOM_HEADER and
                    R_WINDOW_TRANSPARENT (the others are ignored).
                    R_WINDOW_DEFAULT by default.
    callback May be NULL: the floating area is the whole window.
    Dragging the only tab of such a window still moves it, and closing
    it (its header bar's close button too) docks its panels back.
*)
val rdock_area_set_float_window : rid -> int -> r_dock_float_window_callback option -> unit ptr -> unit

(** Floats a panel. Native mode: screen x/y; in-window mode: window-local logical x/y. Returns its containing window. *)
val rdock_area_float_panel : area:rid -> panel:rid -> x:int -> y:int -> rid

(** A floating panel goes back where it was in the area. *)
val rdock_area_dock_panel : area:rid -> panel:rid -> unit

(** The window a floating panel is in, R_INVALID_ID when it is docked in the area. *)
val rdock_area_get_panel_window : area:rid -> panel:rid -> rid

val rdock_area_set_changed_callback : rid -> r_dock_changed_callback option -> unit ptr -> unit

val risland_create : unit -> rid

(** Unfolds or folds the island. The changed callback is not called. *)
val risland_set_expanded : rid -> bool -> unit

val risland_is_expanded : rid -> bool

(** Unfolds the island, and folds it back by itself after a while:
    to tell something to the user. It stays open while the pointer is on it.
*)
val risland_expand_for : rid -> float -> unit

(** R_TRUE (default): the island unfolds under the pointer and folds back when it leaves. *)
val risland_set_expand_on_hover : rid -> bool -> unit

(** R_TRUE (default): a click on the island unfolds or folds it. *)
val risland_set_expand_on_click : rid -> bool -> unit

(** R_TRUE gives the island square upper corners: a notch that hangs
    from the edge it touches, instead of a capsule that floats under it.
*)
val risland_set_attached : rid -> bool -> unit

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
val risland_set_notch : rid -> bool -> unit

val risland_get_notch : rid -> bool

(** R_TRUE while the island is in the camera housing of the screen. *)
val risland_is_in_notch : rid -> bool

val risland_set_changed_callback : rid -> r_island_changed_callback option -> unit ptr -> unit

(** Shows a widget (usually an island) floating at the top of a
    window, in the middle, above its content. The window takes ownership;
    the previous one is deleted. R_INVALID_ID removes it. The padding of
    its slot (Rslot_set_padding) is its distance from the top edge.
*)
val rwindow_set_island : window:rid -> widget:rid -> unit

val rwindow_get_island : rid -> rid

(** A progress bar on the icon of the application: on the button of
    the window in the taskbar (Windows), on the icon in the Dock (macOS),
    on the launcher (Linux). There is one icon for the whole application in
    the Dock and the launchers: the last window that set it is shown.
    value From 0 to 1 (not used by NONE and INDETERMINATE).
    Returns: R_FALSE where the system shows no progress.
*)
val rwindow_set_taskbar_progress : rid -> int -> float -> bool

(** Asks the user to look at the window when it is not the active
    one: its taskbar button flashes (Windows), the icon bounces in the
    Dock (macOS), the window is marked urgent (X11, the launchers of
    Linux). `critical`: until the user comes to the window; otherwise a few
    times. Nothing happens when the window is already the active one.
*)
val rwindow_request_attention : rid -> bool -> bool

(** A short text on the icon of the application: a number of unread
    messages, "!". macOS: the badge of the Dock. Windows: a small round
    icon on the taskbar buttons of the windows, drawn from the text (one
    to three characters fit). Linux: a number only (the text is read as
    one; anything else shows nothing). NULL or "": no badge.
*)
val rtaskbar_set_badge : string option -> bool

(** The menu of the icon of the application in the Dock (macOS),
    above the entries of the system. A MENU without a parent: its
    MenuItems fire as when chosen in a window (clicked callback, action),
    and what changes in it shows the next time the menu opens.
    R_INVALID_ID: none. R_FALSE where the system has no such menu.
*)
val rtaskbar_set_menu : rid -> bool

(** The tasks of the jump list of Windows (right click on the button
    of the application in the taskbar, or on its tile in the Start menu).
    Choosing one starts the application again with its arguments: the
    application reads them as any other command line. count 0: none.
    R_FALSE where there is no jump list.
*)
val rtaskbar_set_jump_list : r_jump_task structure ptr -> int -> bool

(** Returns: R_TRUE when the system shows tray icons: always on Windows and
    macOS; on Linux, when a host of StatusNotifierItem runs (the panel of
    the desktop). An icon made where none runs yet appears when one starts.
*)
val rtray_is_supported : unit -> bool

(** Puts an icon of the application beside the clock. While one
    exists, the application goes on running when its last window closes
    (Ris_running): Rquit (or the action app.quit) ends it.
    Returns: R_INVALID_ID where the system has none.
*)
val rtray_create : unit -> rid

val rtray_destroy : rid -> unit

val rtray_is_valid : rid -> bool

(** The picture, from tightly packed RGBA8 pixels (straight alpha);
    the system scales it (16 to 32 pixels square fit everywhere). Copied.
*)
val rtray_set_icon : rid -> Unsigned.uint8 ptr -> width:int -> height:int -> unit

(** The text shown when the pointer rests on the icon (and its title for the Linux panels). *)
val rtray_set_tooltip : rid -> string -> unit

(** The menu the system shows for the icon: on a right click
    (Windows, Linux), on a click (macOS). A MENU without a parent, whose
    MenuItems fire as when chosen in a window; what changes in it shows
    the next time it opens. R_INVALID_ID: none.
*)
val rtray_set_menu : tray:rid -> menu:rid -> unit

(** Called on a click: the left button (activate), the right one
    when there is no menu, the middle one. On macOS an icon with a menu
    opens it instead.
*)
val rtray_set_clicked_callback : rid -> r_tray_clicked_callback option -> unit ptr -> unit

(** A short text shown beside the icon (macOS menu bar), drawn by the
    system in its own font and colors; the item widens to fit it. NULL or
    "": the icon alone. Systems that show no text there ignore it (the
    tooltip is the place for it).
*)
val rtray_set_title : rid -> string option -> unit

(** Where the icon is on the screen, in the units and coordinates of
    Rwindow_set_position (a window can then open just under it).
    Returns: R_FALSE when the system does not tell (the outputs are then 0).

    Returns (result, x, y, width, height).
*)
val rtray_get_rect : rid -> bool * int * int * int * int
