(* Generated from the C headers by tools/bindgen (Raven 0.3): do not edit. *)
[@@@warning "-33"]

open Ctypes
open Raven_common.Types

(* The C calls, with the C shape: the public values below wrap them. *)
module Raw = struct
  let rpermission_get_status = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rpermission_get_status" (int @-> returning (int))
  let rpermission_request = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rpermission_request" (int @-> r_permission_callback @-> ptr void @-> returning (void))
  let rpermission_open_settings = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rpermission_open_settings" (void @-> returning (Raven_common.Helpers.bool_typ))
  let rpermission_to_string = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rpermission_to_string" (int @-> returning (string_opt))
  let rpermission_status_to_string = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rpermission_status_to_string" (int @-> returning (string_opt))
  let rfile_open_async = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rfile_open_async" (ptr r_file_dialog_desc @-> r_device_callback @-> ptr void @-> returning (void))
  let rfile_save_async = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rfile_save_async" (ptr r_file_dialog_desc @-> string @-> size_t @-> r_device_callback @-> ptr void @-> returning (void))
  let rfile_export_async = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rfile_export_async" (ptr r_file_dialog_desc @-> string @-> r_device_callback @-> ptr void @-> returning (void))
  let rfile_select_folder_async = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rfile_select_folder_async" (ptr r_file_dialog_desc @-> r_device_callback @-> ptr void @-> returning (void))
  let rcamera_is_available = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rcamera_is_available" (void @-> returning (Raven_common.Helpers.bool_typ))
  let rcamera_take_photo = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rcamera_take_photo" (r_device_callback @-> ptr void @-> returning (void))
  let rphoto_pick = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rphoto_pick" (int @-> r_device_callback @-> ptr void @-> returning (void))
  let rhaptic_is_supported = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rhaptic_is_supported" (void @-> returning (Raven_common.Helpers.bool_typ))
  let rhaptic_play = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rhaptic_play" (int @-> returning (Raven_common.Helpers.bool_typ))
  let rshare_show = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rshare_show" (ptr r_share_desc @-> r_device_callback @-> ptr void @-> returning (void))
  let rdevice_set_restored_callback = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rdevice_set_restored_callback" (r_device_restored_callback @-> ptr void @-> returning (void))
end

include Raw

let rpermission_to_string permission =
  let result = Raw.rpermission_to_string permission in
  Raven_common.Helpers.text_of_opt result

let rpermission_status_to_string status =
  let result = Raw.rpermission_status_to_string status in
  Raven_common.Helpers.text_of_opt result

let rfile_save_async desc data callback user_data =
  Raw.rfile_save_async desc data (Unsigned.Size_t.of_int (String.length data)) callback user_data
