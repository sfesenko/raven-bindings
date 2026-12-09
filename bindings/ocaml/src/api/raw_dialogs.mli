(* Generated from the C headers by tools/bindgen (Raven 0.3): do not edit. *)
[@@@warning "-33"]

open Ctypes
open Raven_common.Types

(** Shows a widget as a dialog of a window. The window takes
    ownership of `content`: it is deleted when the dialog closes, so read
    what you need from it before, or in `closed`.
    The Escape key dismisses the dialog (result 0).
*)
val rdialog_open : window:rid -> content:rid -> r_dialog_closed_callback option -> unit ptr -> unit

(** Closes the dialog that contains a widget (the content itself or
    anything inside it: the button that was clicked).
    result Passed to the closed callback and returned by Rdialog_run.
*)
val rdialog_close : rid -> int -> unit

(** Shows a dialog and waits until it closes. Returns its result. *)
val rdialog_run : window:rid -> content:rid -> int

(** Shows a widget as a popup over the window, its top-left corner at
    x, y (window coordinates; moved to stay inside the window): a search box,
    a palette, a picker. Unlike a dialog it does not block the window: a click
    outside it, or Escape, closes it. The application keeps the content (it is
    not deleted on close) and can open it again. `closed` (may be NULL) is
    called when it closes, with the result given to Rpopup_close (0 when dismissed).
    The content draws its own background (a Border with a Background...).
*)
val rpopup_open : window:rid -> content:rid -> x:float -> y:float -> r_dialog_closed_callback option -> unit ptr -> unit

(** Closes the popup that contains a widget (the content or anything inside it). *)
val rpopup_close : rid -> int -> unit

(** Returns: R_TRUE while the widget is shown as a popup. *)
val rpopup_is_open : rid -> bool

(** Returns: R_TRUE while a dialog is shown in the window. *)
val rwindow_has_dialog : rid -> bool

(** Shows a message with buttons and waits for the answer.
    window R_INVALID_ID: the first window of the application.
    title  May be NULL.
*)
val rmessage_box : rid -> string option -> string -> int -> int

(** Asks for a file to open.
    desc May be NULL.
    Returns: The path (UTF-8), valid until the next file dialog, or NULL when the user cancelled.
*)
val rfile_dialog_open : r_file_dialog_desc structure ptr -> string option

(** Asks where to save a file. An existing file was confirmed by the user. *)
val rfile_dialog_save : r_file_dialog_desc structure ptr -> string option

(** Asks for a folder. *)
val rfile_dialog_select_folder : r_file_dialog_desc structure ptr -> string option

(** What the last file dialog returned: several paths with R_FILE_DIALOG_MULTIPLE. *)
val rfile_dialog_get_result_count : unit -> int

val rfile_dialog_get_result : int -> string option

(** Registers a file held in memory under a path: every file Raven
    reads (XML documents and their Include, Source and Font attributes,
    themes, textures, fonts, Rfile_read) is looked up here first, so that
    resources embedded in the executable need no file beside it. A relative
    path names the file as it is written in the XML once joined to the
    folder of the document that names it (Rxml_set_base_path for a
    document given as text), e.g. "ui/editor.xml". Paths compare with '/'
    and '\\' alike. Memory files are not watched for live reload. Call it
    after Rinit; Rshutdown forgets every file.
    copy R_TRUE: Raven keeps a copy; R_FALSE: `data` must outlive Raven (static data).

    From OCaml, pass [true]: Raven then copies the [unit ptr] buffer,
    where [false] keeps the pointer and reads it later, so the buffer
    would have to be static and is not guaranteed to outlive the call.
*)
val rfile_register_memory : string -> unit ptr -> Unsigned.size_t -> bool -> bool

val rfile_unregister_memory : string -> unit

(** R_TRUE when `path` is a file registered with Rfile_register_memory. *)
val rfile_is_memory : string -> bool

(** Whole files, with UTF-8 paths on every platform.
    On Android and iOS, a relative path that names no file held in memory
    and no file on disk is read from the app's package (the APK's assets/,
    the bundle's resources), and so is every file Raven reads by its path.
    Returns: Rfile_read: the content followed by a '\0', to release with
    Rmemory_free; NULL when the file cannot be read. `size` may be NULL.

    Returns (result, size).
*)
val rfile_read : string -> char ptr * Unsigned.size_t

(** The length of [data] is used. *)
val rfile_write : path:string -> data:string -> int

val rfile_browser_create : unit -> rid

val rfile_browser_set_mode : rid -> int -> unit

(** Shows a folder. "~" is the home of the user. Returns R_FALSE when it cannot be read. *)
val rfile_browser_set_directory : rid -> string -> bool

val rfile_browser_get_directory : rid -> string

(** Reads the folder again. *)
val rfile_browser_refresh : rid -> unit

(** Kinds of files the user chooses from; the first one is active. The strings are copied. *)
val rfile_browser_set_filters : rid -> r_file_filter structure ptr -> int -> unit

val rfile_browser_set_show_hidden : rid -> bool -> unit

(** R_TRUE lets several files be selected (Ctrl and Shift with a click). *)
val rfile_browser_set_multiple : rid -> bool -> unit

(** R_FALSE hides the name field, the filter list and the buttons:
    what remains is an explorer to put in a side panel. Shown by default.
*)
val rfile_browser_set_controls_visible : rid -> bool -> unit

(** R_FALSE hides the list of places on the left. *)
val rfile_browser_set_places_visible : rid -> bool -> unit

(** Name typed in the name field (save mode). *)
val rfile_browser_set_file_name : rid -> string -> unit

(** Added to a name typed without extension, in save mode. *)
val rfile_browser_set_default_extension : rid -> string -> unit

(** Paths of the selected entries. The strings are valid until the selection or the folder changes. *)
val rfile_browser_get_selection_count : rid -> int

val rfile_browser_get_selection : rid -> int -> string option

(** Selects an entry of the folder by its name. *)
val rfile_browser_select : rid -> string -> unit

val rfile_browser_set_accepted_callback : rid -> r_file_browser_callback option -> unit ptr -> unit

(** Called by the Cancel button. *)
val rfile_browser_set_cancelled_callback : rid -> r_file_browser_callback option -> unit ptr -> unit

(** Called when the selection changes; `path` is the entry under the cursor, or NULL. *)
val rfile_browser_set_selection_changed_callback : rid -> r_file_browser_callback option -> unit ptr -> unit

(** Returns: R_TRUE when the system took the notification. *)
val rnotification_show : title:string -> body:string -> int -> bool

(** R_FALSE when the system shows no notifications here (Rnotification_show then always uses
    the fallback): the null platform, no notification server on Linux, an executable outside of a
    bundle on macOS.
*)
val rnotification_is_supported : unit -> bool

(** Called with the notifications the system could not show; NULL: none. *)
val rnotification_set_fallback : r_notification_fallback option -> unit ptr -> unit

(** Called when the user clicks a notification of Rnotification_show
    (on the UI thread), as R_NOTIFICATION_ACTIVATED of
    Rnotification_set_callback, which also tells which one. NULL: none.
*)
val rnotification_set_clicked_callback : r_notification_clicked_callback option -> unit ptr -> unit

(** Shows a notification described by `desc` (see RNotificationDesc).
    Returns: R_TRUE when the system took it; R_FALSE when it went to the fallback (or nowhere).
*)
val rnotification_show_desc : r_notification_desc structure ptr -> bool

(** Takes away the notification of that tag, shown by the system or by the fallback toast. The callback is not called. *)
val rnotification_close : string -> unit

val rnotification_set_callback : r_notification_callback option -> unit ptr -> unit

(** R_TRUE (the default): a click on a notification (not on one of
    its buttons) brings its window back before the callback is called:
    shown again if it was hidden or minimized, in front, with the keyboard.
    R_FALSE: the application does what it wants in the callback.
*)
val rnotification_set_bring_to_front : bool -> unit

(** A Toast that shows the notifications the system could not show,
    with their title, icon and buttons; a click on one, or on a button, is
    reported to Rnotification_set_callback as for the system's. Put it in
    an Overlay (Queue="Stack" shows several at once). It takes the place
    of the fallback callback (Rnotification_set_fallback). R_INVALID_ID: none.
*)
val rnotification_set_fallback_toast : rid -> unit

(** Whether the notifications of the system have that feature here (R_FALSE where there are none). *)
val rnotification_supports : int -> bool
