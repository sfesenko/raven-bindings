(* Generated from the C headers by tools/bindgen (Raven 0.3): do not edit. *)


let permission_get_status permission =
  let raw_value = Raw_device.rpermission_get_status (Types.Permission.to_int permission) in
  Types.Permission_status.of_int raw_value

let permission_open_settings () =
  Raw_device.rpermission_open_settings ()

let permission_to_string permission =
  Raw_device.rpermission_to_string (Types.Permission.to_int permission)

let permission_status_to_string status =
  Raw_device.rpermission_status_to_string (Types.Permission_status.to_int status)

let camera_is_available () =
  Raw_device.rcamera_is_available ()

let haptic_is_supported () =
  Raw_device.rhaptic_is_supported ()

let haptic_play haptic =
  Raw_device.rhaptic_play (Types.Haptic.to_int haptic)
