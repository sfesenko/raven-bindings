(* Generated from the C headers by tools/bindgen (Raven 0.3): do not edit. *)
[@@@warning "-33"]

open Ctypes
open Raven_common.Types

(* The C calls, with the C shape: the public values below wrap them. *)
module Raw = struct
  let rdialog_open = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rdialog_open" (rid @-> rid @-> r_dialog_closed_callback @-> ptr void @-> returning (void))
  let rdialog_close = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rdialog_close" (rid @-> int @-> returning (void))
  let rdialog_run = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rdialog_run" (rid @-> rid @-> returning (int))
  let rpopup_open = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rpopup_open" (rid @-> rid @-> float @-> float @-> r_dialog_closed_callback @-> ptr void @-> returning (void))
  let rpopup_close = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rpopup_close" (rid @-> int @-> returning (void))
  let rpopup_is_open = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rpopup_is_open" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rwindow_has_dialog = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwindow_has_dialog" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rmessage_box = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rmessage_box" (rid @-> string_opt @-> string @-> int @-> returning (int))
  let rfile_dialog_open = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rfile_dialog_open" (ptr r_file_dialog_desc @-> returning (string_opt))
  let rfile_dialog_save = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rfile_dialog_save" (ptr r_file_dialog_desc @-> returning (string_opt))
  let rfile_dialog_select_folder = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rfile_dialog_select_folder" (ptr r_file_dialog_desc @-> returning (string_opt))
  let rfile_dialog_get_result_count = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rfile_dialog_get_result_count" (void @-> returning (int))
  let rfile_dialog_get_result = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rfile_dialog_get_result" (int @-> returning (string_opt))
  let rfile_register_memory = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rfile_register_memory" (string @-> ptr void @-> size_t @-> Raven_common.Helpers.bool_typ @-> returning (Raven_common.Helpers.bool_typ))
  let rfile_unregister_memory = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rfile_unregister_memory" (string @-> returning (void))
  let rfile_is_memory = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rfile_is_memory" (string @-> returning (Raven_common.Helpers.bool_typ))
  let rfile_read = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rfile_read" (string @-> ptr size_t @-> returning (ptr char))
  let rfile_write = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rfile_write" (string @-> string @-> size_t @-> returning (int))
  let rfile_browser_create = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rfile_browser_create" (void @-> returning (rid))
  let rfile_browser_set_mode = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rfile_browser_set_mode" (rid @-> int @-> returning (void))
  let rfile_browser_set_directory = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rfile_browser_set_directory" (rid @-> string @-> returning (Raven_common.Helpers.bool_typ))
  let rfile_browser_get_directory = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rfile_browser_get_directory" (rid @-> returning (string_opt))
  let rfile_browser_refresh = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rfile_browser_refresh" (rid @-> returning (void))
  let rfile_browser_set_filters = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rfile_browser_set_filters" (rid @-> ptr r_file_filter @-> int @-> returning (void))
  let rfile_browser_set_show_hidden = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rfile_browser_set_show_hidden" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rfile_browser_set_multiple = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rfile_browser_set_multiple" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rfile_browser_set_controls_visible = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rfile_browser_set_controls_visible" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rfile_browser_set_places_visible = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rfile_browser_set_places_visible" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rfile_browser_set_file_name = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rfile_browser_set_file_name" (rid @-> string @-> returning (void))
  let rfile_browser_set_default_extension = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rfile_browser_set_default_extension" (rid @-> string @-> returning (void))
  let rfile_browser_get_selection_count = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rfile_browser_get_selection_count" (rid @-> returning (int))
  let rfile_browser_get_selection = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rfile_browser_get_selection" (rid @-> int @-> returning (string_opt))
  let rfile_browser_select = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rfile_browser_select" (rid @-> string @-> returning (void))
  let rfile_browser_set_accepted_callback = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rfile_browser_set_accepted_callback" (rid @-> r_file_browser_callback @-> ptr void @-> returning (void))
  let rfile_browser_set_cancelled_callback = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rfile_browser_set_cancelled_callback" (rid @-> r_file_browser_callback @-> ptr void @-> returning (void))
  let rfile_browser_set_selection_changed_callback = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rfile_browser_set_selection_changed_callback" (rid @-> r_file_browser_callback @-> ptr void @-> returning (void))
  let rnotification_show = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rnotification_show" (string @-> string @-> int @-> returning (Raven_common.Helpers.bool_typ))
  let rnotification_is_supported = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rnotification_is_supported" (void @-> returning (Raven_common.Helpers.bool_typ))
  let rnotification_set_fallback = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rnotification_set_fallback" (r_notification_fallback @-> ptr void @-> returning (void))
  let rnotification_set_clicked_callback = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rnotification_set_clicked_callback" (r_notification_clicked_callback @-> ptr void @-> returning (void))
  let rnotification_show_desc = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rnotification_show_desc" (ptr r_notification_desc @-> returning (Raven_common.Helpers.bool_typ))
  let rnotification_close = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rnotification_close" (string @-> returning (void))
  let rnotification_set_callback = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rnotification_set_callback" (r_notification_callback @-> ptr void @-> returning (void))
  let rnotification_set_bring_to_front = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rnotification_set_bring_to_front" (Raven_common.Helpers.bool_typ @-> returning (void))
  let rnotification_set_fallback_toast = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rnotification_set_fallback_toast" (rid @-> returning (void))
  let rnotification_supports = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rnotification_supports" (int @-> returning (Raven_common.Helpers.bool_typ))
end

include Raw

let rdialog_open ~window ~content closed user_data =
  Raw.rdialog_open window content closed user_data

let rdialog_run ~window ~content =
  Raw.rdialog_run window content

let rpopup_open ~window ~content ~x ~y closed user_data =
  Raw.rpopup_open window content x y closed user_data

let rfile_read path =
  let size_out = allocate size_t (Unsigned.Size_t.of_int 0) in
  let result = Raw.rfile_read path size_out in
  (result, !@size_out)

let rfile_write ~path ~data =
  Raw.rfile_write path data (Unsigned.Size_t.of_int (String.length data))

let rfile_browser_get_directory browser =
  let result = Raw.rfile_browser_get_directory browser in
  Raven_common.Helpers.text_of_opt result

let rnotification_show ~title ~body urgency =
  Raw.rnotification_show title body urgency
