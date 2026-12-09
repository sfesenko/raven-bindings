(* Generated from the C headers by tools/bindgen (Raven 0.3): do not edit. *)
[@@@warning "-33"]

open Ctypes
open Raven_common.Types

module Chunk1 (F : Ctypes.FOREIGN) = struct
  open F
  let rdialog_open = foreign "Rdialog_open" (rid @-> rid @-> r_dialog_closed_callback @-> ptr void @-> returning (void))
  let rdialog_close = foreign "Rdialog_close" (rid @-> int @-> returning (void))
  let rdialog_run = foreign "Rdialog_run" (rid @-> rid @-> returning (int))
  let rpopup_open = foreign "Rpopup_open" (rid @-> rid @-> float @-> float @-> r_dialog_closed_callback @-> ptr void @-> returning (void))
  let rpopup_close = foreign "Rpopup_close" (rid @-> int @-> returning (void))
  let rpopup_is_open = foreign "Rpopup_is_open" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rwindow_has_dialog = foreign "Rwindow_has_dialog" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rmessage_box = foreign "Rmessage_box" (rid @-> string_opt @-> string @-> int @-> returning (int))
  let rfile_dialog_open = foreign "Rfile_dialog_open" (ptr r_file_dialog_desc @-> returning (string_opt))
  let rfile_dialog_save = foreign "Rfile_dialog_save" (ptr r_file_dialog_desc @-> returning (string_opt))
  let rfile_dialog_select_folder = foreign "Rfile_dialog_select_folder" (ptr r_file_dialog_desc @-> returning (string_opt))
  let rfile_dialog_get_result_count = foreign "Rfile_dialog_get_result_count" (void @-> returning (int))
  let rfile_dialog_get_result = foreign "Rfile_dialog_get_result" (int @-> returning (string_opt))
  let rfile_register_memory = foreign "Rfile_register_memory" (string @-> ptr void @-> size_t @-> Raven_common.Helpers.bool_typ @-> returning (Raven_common.Helpers.bool_typ))
  let rfile_unregister_memory = foreign "Rfile_unregister_memory" (string @-> returning (void))
  let rfile_is_memory = foreign "Rfile_is_memory" (string @-> returning (Raven_common.Helpers.bool_typ))
end

module Chunk2 (F : Ctypes.FOREIGN) = struct
  open F
  let rfile_read = foreign "Rfile_read" (string @-> ptr size_t @-> returning (ptr char))
  let rfile_write = foreign "Rfile_write" (string @-> string @-> size_t @-> returning (int))
  let rfile_browser_create = foreign "Rfile_browser_create" (void @-> returning (rid))
  let rfile_browser_set_mode = foreign "Rfile_browser_set_mode" (rid @-> int @-> returning (void))
  let rfile_browser_set_directory = foreign "Rfile_browser_set_directory" (rid @-> string @-> returning (Raven_common.Helpers.bool_typ))
  let rfile_browser_get_directory = foreign "Rfile_browser_get_directory" (rid @-> returning (Raven_common.Helpers.text_typ))
  let rfile_browser_refresh = foreign "Rfile_browser_refresh" (rid @-> returning (void))
  let rfile_browser_set_filters = foreign "Rfile_browser_set_filters" (rid @-> ptr r_file_filter @-> int @-> returning (void))
  let rfile_browser_set_show_hidden = foreign "Rfile_browser_set_show_hidden" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rfile_browser_set_multiple = foreign "Rfile_browser_set_multiple" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rfile_browser_set_controls_visible = foreign "Rfile_browser_set_controls_visible" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rfile_browser_set_places_visible = foreign "Rfile_browser_set_places_visible" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rfile_browser_set_file_name = foreign "Rfile_browser_set_file_name" (rid @-> string @-> returning (void))
  let rfile_browser_set_default_extension = foreign "Rfile_browser_set_default_extension" (rid @-> string @-> returning (void))
  let rfile_browser_get_selection_count = foreign "Rfile_browser_get_selection_count" (rid @-> returning (int))
  let rfile_browser_get_selection = foreign "Rfile_browser_get_selection" (rid @-> int @-> returning (string_opt))
end

module Chunk3 (F : Ctypes.FOREIGN) = struct
  open F
  let rfile_browser_select = foreign "Rfile_browser_select" (rid @-> string @-> returning (void))
  let rfile_browser_set_accepted_callback = foreign "Rfile_browser_set_accepted_callback" (rid @-> r_file_browser_callback @-> ptr void @-> returning (void))
  let rfile_browser_set_cancelled_callback = foreign "Rfile_browser_set_cancelled_callback" (rid @-> r_file_browser_callback @-> ptr void @-> returning (void))
  let rfile_browser_set_selection_changed_callback = foreign "Rfile_browser_set_selection_changed_callback" (rid @-> r_file_browser_callback @-> ptr void @-> returning (void))
  let rnotification_show = foreign "Rnotification_show" (string @-> string @-> int @-> returning (Raven_common.Helpers.bool_typ))
  let rnotification_is_supported = foreign "Rnotification_is_supported" (void @-> returning (Raven_common.Helpers.bool_typ))
  let rnotification_set_fallback = foreign "Rnotification_set_fallback" (r_notification_fallback @-> ptr void @-> returning (void))
  let rnotification_set_clicked_callback = foreign "Rnotification_set_clicked_callback" (r_notification_clicked_callback @-> ptr void @-> returning (void))
  let rnotification_show_desc = foreign "Rnotification_show_desc" (ptr r_notification_desc @-> returning (Raven_common.Helpers.bool_typ))
  let rnotification_close = foreign "Rnotification_close" (string @-> returning (void))
  let rnotification_set_callback = foreign "Rnotification_set_callback" (r_notification_callback @-> ptr void @-> returning (void))
  let rnotification_set_bring_to_front = foreign "Rnotification_set_bring_to_front" (Raven_common.Helpers.bool_typ @-> returning (void))
  let rnotification_set_fallback_toast = foreign "Rnotification_set_fallback_toast" (rid @-> returning (void))
  let rnotification_supports = foreign "Rnotification_supports" (int @-> returning (Raven_common.Helpers.bool_typ))
end

module Functions (F : Ctypes.FOREIGN) = struct
  module Part1 = Chunk1(F)
  include Part1
  module Part2 = Chunk2(F)
  include Part2
  module Part3 = Chunk3(F)
  include Part3
end
