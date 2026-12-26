(* Generated from the C headers by tools/bindgen (Raven 0.3): do not edit. *)
[@@@warning "-33"]

open Ctypes
open Raven_common.Types

module Chunk1 (F : Ctypes.FOREIGN) = struct
  open F
  let rpermission_get_status = foreign "Rpermission_get_status" (int @-> returning (int))
  let rpermission_request = foreign "Rpermission_request" (int @-> r_permission_callback @-> ptr void @-> returning (void))
  let rpermission_open_settings = foreign "Rpermission_open_settings" (void @-> returning (Raven_common.Helpers.bool_typ))
  let rpermission_to_string = foreign "Rpermission_to_string" (int @-> returning (string_opt))
  let rpermission_status_to_string = foreign "Rpermission_status_to_string" (int @-> returning (string_opt))
  let rfile_open_async = foreign "Rfile_open_async" (ptr r_file_dialog_desc @-> r_device_callback @-> ptr void @-> returning (void))
  let rfile_save_async = foreign "Rfile_save_async" (ptr r_file_dialog_desc @-> string @-> size_t @-> r_device_callback @-> ptr void @-> returning (void))
  let rfile_export_async = foreign "Rfile_export_async" (ptr r_file_dialog_desc @-> string @-> r_device_callback @-> ptr void @-> returning (void))
  let rfile_select_folder_async = foreign "Rfile_select_folder_async" (ptr r_file_dialog_desc @-> r_device_callback @-> ptr void @-> returning (void))
  let rcamera_is_available = foreign "Rcamera_is_available" (void @-> returning (Raven_common.Helpers.bool_typ))
  let rcamera_take_photo = foreign "Rcamera_take_photo" (r_device_callback @-> ptr void @-> returning (void))
  let rphoto_pick = foreign "Rphoto_pick" (int @-> r_device_callback @-> ptr void @-> returning (void))
  let rhaptic_is_supported = foreign "Rhaptic_is_supported" (void @-> returning (Raven_common.Helpers.bool_typ))
  let rhaptic_play = foreign "Rhaptic_play" (int @-> returning (Raven_common.Helpers.bool_typ))
  let rshare_show = foreign "Rshare_show" (ptr r_share_desc @-> r_device_callback @-> ptr void @-> returning (void))
  let rdevice_set_restored_callback = foreign "Rdevice_set_restored_callback" (r_device_restored_callback @-> ptr void @-> returning (void))
end

module Functions (F : Ctypes.FOREIGN) = struct
  module Part1 = Chunk1(F)
  include Part1
end
