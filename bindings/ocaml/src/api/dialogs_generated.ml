(* Generated from the C headers by tools/bindgen (Raven 0.3): do not edit. *)


let dialog_close widget result =
  Raw_dialogs.rdialog_close (Internal.widget_to_rid widget) (result)

let dialog_run ~window ~content =
  Raw_dialogs.rdialog_run ~window:(Internal.window_to_rid window) ~content:(Internal.widget_to_rid content)

let popup_close widget result =
  Raw_dialogs.rpopup_close (Internal.widget_to_rid widget) (result)

let popup_is_open content =
  Raw_dialogs.rpopup_is_open (Internal.widget_to_rid content)

let window_has_dialog window =
  Raw_dialogs.rwindow_has_dialog (Internal.window_to_rid window)

let message_box window title text buttons =
  let raw_value = Raw_dialogs.rmessage_box ((match window with None -> Raven_common.Types.r_invalid_id | Some value -> Internal.window_to_rid value)) (title) (text) (Types.Message_buttons.to_int buttons) in
  Types.Message_result.of_int raw_value

let file_dialog_get_result_count () =
  Raw_dialogs.rfile_dialog_get_result_count ()

let file_dialog_get_result index =
  Raw_dialogs.rfile_dialog_get_result (index)

let file_unregister_memory path =
  Raw_dialogs.rfile_unregister_memory (path)

let file_is_memory path =
  Raw_dialogs.rfile_is_memory (path)

let file_write ~path ~data =
  Raw_dialogs.rfile_write ~path:(path) ~data:(data)

let file_browser_create () =
  let rid = Raw_dialogs.rfile_browser_create () in
  if Internal.is_valid_rid rid then
    Ok (Internal.widget_of_rid rid)
  else Error (Error.last_or "Rfile_browser_create")

let file_browser_set_mode browser mode =
  Raw_dialogs.rfile_browser_set_mode (Internal.widget_to_rid browser) (Types.File_browser_mode.to_int mode)

let file_browser_set_directory browser path =
  Raw_dialogs.rfile_browser_set_directory (Internal.widget_to_rid browser) (path)

let file_browser_get_directory browser =
  Raw_dialogs.rfile_browser_get_directory (Internal.widget_to_rid browser)

let file_browser_refresh browser =
  Raw_dialogs.rfile_browser_refresh (Internal.widget_to_rid browser)

let file_browser_set_show_hidden browser show =
  Raw_dialogs.rfile_browser_set_show_hidden (Internal.widget_to_rid browser) (show)

let file_browser_set_multiple browser multiple =
  Raw_dialogs.rfile_browser_set_multiple (Internal.widget_to_rid browser) (multiple)

let file_browser_set_controls_visible browser visible =
  Raw_dialogs.rfile_browser_set_controls_visible (Internal.widget_to_rid browser) (visible)

let file_browser_set_places_visible browser visible =
  Raw_dialogs.rfile_browser_set_places_visible (Internal.widget_to_rid browser) (visible)

let file_browser_set_file_name browser name =
  Raw_dialogs.rfile_browser_set_file_name (Internal.widget_to_rid browser) (name)

let file_browser_set_default_extension browser extension =
  Raw_dialogs.rfile_browser_set_default_extension (Internal.widget_to_rid browser) (extension)

let file_browser_get_selection_count browser =
  Raw_dialogs.rfile_browser_get_selection_count (Internal.widget_to_rid browser)

let file_browser_get_selection browser index =
  Raw_dialogs.rfile_browser_get_selection (Internal.widget_to_rid browser) (index)

let file_browser_select browser name =
  Raw_dialogs.rfile_browser_select (Internal.widget_to_rid browser) (name)

let notification_show ~title ~body urgency =
  Raw_dialogs.rnotification_show ~title:(title) ~body:(body) (Types.Notification_urgency.to_int urgency)

let notification_is_supported () =
  Raw_dialogs.rnotification_is_supported ()

let notification_close tag =
  Raw_dialogs.rnotification_close (tag)

let notification_set_bring_to_front enabled =
  Raw_dialogs.rnotification_set_bring_to_front (enabled)

let notification_set_fallback_toast toast =
  Raw_dialogs.rnotification_set_fallback_toast ((match toast with None -> Raven_common.Types.r_invalid_id | Some value -> Internal.widget_to_rid value))

let notification_supports feature =
  Raw_dialogs.rnotification_supports (Types.Notification_feature.to_int feature)
