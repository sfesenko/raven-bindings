(* Generated from the C headers by tools/bindgen (Raven 0.3): do not edit. *)
[@@@warning "-33"]

(** What the user answered, without asking. Cheap: the platform
    remembers it. On iOS the status of notifications is known shortly after
    the start (R_PERMISSION_NOT_ASKED until then).
*)
val permission_get_status : Types.Permission.t -> Types.Permission_status.t

(** Opens the page of the application in the Settings of the system,
    where the user changes what was refused for good (R_PERMISSION_BLOCKED).
    Returns: R_FALSE when the platform has no such page.
*)
val permission_open_settings : unit -> bool

(** Returns: The name of a permission or a status ("camera", "granted"...), for logs. *)
val permission_to_string : Types.Permission.t -> string

val permission_status_to_string : Types.Permission_status.t -> string

(** Returns: R_TRUE when Rcamera_take_photo can show a camera (none on desktops, nor in the iOS Simulator). *)
val camera_is_available : unit -> bool

(** Returns: R_TRUE when the device can play haptics (a phone; never a desktop). *)
val haptic_is_supported : unit -> bool

(** A short vibration, as the controls of the system play when
    touched. Nothing happens where there are none, or when the user turned
    them off. Returns: R_TRUE when it was handed to the system.
*)
val haptic_play : Types.Haptic.t -> bool
