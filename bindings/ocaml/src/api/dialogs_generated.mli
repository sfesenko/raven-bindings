(* Generated from the C headers by tools/bindgen (Raven 0.3): do not edit. *)
[@@@warning "-33"]

(** Closes the dialog that contains a widget (the content itself or
    anything inside it: the button that was clicked).
    result Passed to the closed callback and returned by Rdialog_run.
*)
val dialog_close : Types.widget -> int -> unit

(** Shows a dialog and waits until it closes. Returns its result. *)
val dialog_run : window:Types.window -> content:Types.widget -> int

(** Closes the popup that contains a widget (the content or anything inside it). *)
val popup_close : Types.widget -> int -> unit

(** Returns: R_TRUE while the widget is shown as a popup. *)
val popup_is_open : Types.widget -> bool

(** Returns: R_TRUE while a dialog is shown in the window. *)
val window_has_dialog : Types.window -> bool

(** Shows a message with buttons and waits for the answer.
    window R_INVALID_ID: the first window of the application.
    title  May be NULL.
*)
val message_box : Types.window option -> string option -> string -> Types.Message_buttons.t -> Types.Message_result.t

(** What the last file dialog returned: several paths with R_FILE_DIALOG_MULTIPLE. *)
val file_dialog_get_result_count : unit -> int

val file_dialog_get_result : int -> string option

val file_unregister_memory : string -> unit

(** R_TRUE when `path` is a file registered with Rfile_register_memory. *)
val file_is_memory : string -> bool

val file_write : path:string -> data:string -> int

val file_browser_create : unit -> (Types.widget, Error.t) result

val file_browser_set_mode : Types.widget -> Types.File_browser_mode.t -> unit

(** Shows a folder. "~" is the home of the user. Returns R_FALSE when it cannot be read. *)
val file_browser_set_directory : Types.widget -> string -> bool

val file_browser_get_directory : Types.widget -> string

(** Reads the folder again. *)
val file_browser_refresh : Types.widget -> unit

val file_browser_set_show_hidden : Types.widget -> bool -> unit

(** R_TRUE lets several files be selected (Ctrl and Shift with a click). *)
val file_browser_set_multiple : Types.widget -> bool -> unit

(** R_FALSE hides the name field, the filter list and the buttons:
    what remains is an explorer to put in a side panel. Shown by default.
*)
val file_browser_set_controls_visible : Types.widget -> bool -> unit

(** R_FALSE hides the list of places on the left. *)
val file_browser_set_places_visible : Types.widget -> bool -> unit

(** Name typed in the name field (save mode). *)
val file_browser_set_file_name : Types.widget -> string -> unit

(** Added to a name typed without extension, in save mode. *)
val file_browser_set_default_extension : Types.widget -> string -> unit

(** Paths of the selected entries. The strings are valid until the selection or the folder changes. *)
val file_browser_get_selection_count : Types.widget -> int

val file_browser_get_selection : Types.widget -> int -> string option

(** Selects an entry of the folder by its name. *)
val file_browser_select : Types.widget -> string -> unit

(** Returns: R_TRUE when the system took the notification. *)
val notification_show : title:string -> body:string -> Types.Notification_urgency.t -> bool

(** R_FALSE when the system shows no notifications here (Rnotification_show then always uses
    the fallback): the null platform, no notification server on Linux, an executable outside of a
    bundle on macOS.
*)
val notification_is_supported : unit -> bool

(** Takes away the notification of that tag, shown by the system or by the fallback toast. The callback is not called. *)
val notification_close : string -> unit

(** R_TRUE (the default): a click on a notification (not on one of
    its buttons) brings its window back before the callback is called:
    shown again if it was hidden or minimized, in front, with the keyboard.
    R_FALSE: the application does what it wants in the callback.
*)
val notification_set_bring_to_front : bool -> unit

(** A Toast that shows the notifications the system could not show,
    with their title, icon and buttons; a click on one, or on a button, is
    reported to Rnotification_set_callback as for the system's. Put it in
    an Overlay (Queue="Stack" shows several at once). It takes the place
    of the fallback callback (Rnotification_set_fallback). R_INVALID_ID: none.
*)
val notification_set_fallback_toast : Types.widget option -> unit

(** Whether the notifications of the system have that feature here (R_FALSE where there are none). *)
val notification_supports : Types.Notification_feature.t -> bool
