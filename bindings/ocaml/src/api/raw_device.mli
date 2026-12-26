(* Generated from the C headers by tools/bindgen (Raven 0.3): do not edit. *)
[@@@warning "-33"]

open Ctypes
open Raven_common.Types

(** What the user answered, without asking. Cheap: the platform
    remembers it. On iOS the status of notifications is known shortly after
    the start (R_PERMISSION_NOT_ASKED until then).
*)
val rpermission_get_status : int -> int

(** Asks the user, with the question of the system, when the status
    is R_PERMISSION_NOT_ASKED or R_PERMISSION_DENIED; otherwise only answers
    with the status. Several requests for the same permission share one
    question. `callback` may be NULL.
*)
val rpermission_request : int -> r_permission_callback option -> unit ptr -> unit

(** Opens the page of the application in the Settings of the system,
    where the user changes what was refused for good (R_PERMISSION_BLOCKED).
    Returns: R_FALSE when the platform has no such page.
*)
val rpermission_open_settings : unit -> bool

(** Returns: The name of a permission or a status ("camera", "granted"...), for logs. *)
val rpermission_to_string : int -> string

val rpermission_status_to_string : int -> string

(** Asks for one file to read (several with R_FILE_DIALOG_MULTIPLE). `desc` may be NULL. *)
val rfile_open_async : r_file_dialog_desc structure ptr -> r_device_callback option -> unit ptr -> unit

(** Saves `size` bytes (copied: `data` may be freed at once) as a
    file where the user chooses, proposed under `desc->file_name`. The
    callback gives the file as saved: its name, and its path on desktops.

    The length of [data] is used.
*)
val rfile_save_async : r_file_dialog_desc structure ptr -> string -> r_device_callback option -> unit ptr -> unit

(** Same as Rfile_save_async, for a file that already exists (a path Raven can read), copied where the user chooses. *)
val rfile_export_async : r_file_dialog_desc structure ptr -> string -> r_device_callback option -> unit ptr -> unit

(** Asks for a folder: desktops only for now (R_DEVICE_UNSUPPORTED on iOS and Android). *)
val rfile_select_folder_async : r_file_dialog_desc structure ptr -> r_device_callback option -> unit ptr -> unit

(** Returns: R_TRUE when Rcamera_take_photo can show a camera (none on desktops, nor in the iOS Simulator). *)
val rcamera_is_available : unit -> bool

(** Shows the camera of the system to take one photo. It asks for
    R_PERMISSION_CAMERA first when needed (R_DEVICE_DENIED when refused).
    The photo is a JPEG file in the cache of the application, with its
    size in pixels, upright.
*)
val rcamera_take_photo : r_device_callback option -> unit ptr -> unit

(** Shows the photo picker of the system (desktops: a file dialog for
    images). No permission is needed: the application only sees what the
    user picks. Each photo is a file Raven can load (iOS: converted to JPEG
    when it is HEIC).
    max_count How many photos may be picked; 0: no limit.
*)
val rphoto_pick : int -> r_device_callback option -> unit ptr -> unit

(** Returns: R_TRUE when the device can play haptics (a phone; never a desktop). *)
val rhaptic_is_supported : unit -> bool

(** A short vibration, as the controls of the system play when
    touched. Nothing happens where there are none, or when the user turned
    them off. Returns: R_TRUE when it was handed to the system.
*)
val rhaptic_play : int -> bool

(** Shows the share sheet of the system with a text and / or a file,
    to send them to another application (mail, chat, Files...). The
    callback says R_DEVICE_DONE once something was chosen (Android: once the
    sheet was shown; it does not tell more), R_DEVICE_CANCELLED when it was
    closed. R_DEVICE_UNSUPPORTED on desktops.
*)
val rshare_show : r_share_desc structure ptr -> r_device_callback option -> unit ptr -> unit

(** Sets the function that gets the answers to requests made before
    a restart. Set it at the start, after Rinit: the answers waiting are
    then given to it, and those that come later too, on the UI thread at a
    later frame (never inside this call), each once. Until a callback is
    set they are kept (Android: also across further restarts, for a day).
    `callback` NULL keeps them again. Forgotten by Rshutdown.
*)
val rdevice_set_restored_callback : r_device_restored_callback option -> unit ptr -> unit
