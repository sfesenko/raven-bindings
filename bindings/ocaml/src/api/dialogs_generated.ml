(* Generated from the C headers by tools/bindgen (Raven 0.3): do not edit. *)


let dialog_close widget result =
  if not ((Internal.is_valid_widget widget)) then ()
  else
    Internal.dialog_close widget result

let dialog_run ~window ~content =
  if not ((Internal.is_valid_window window) && (Internal.is_valid_widget content)) then 0
  else
    let () = Internal.note_window_raw (Internal.window_raw_rid window) in
    let __popup_snapshots = Internal.snapshot_known_popups_with_window window in
    Fun.protect
      ~finally:(fun () -> Internal.finish_popup_snapshots __popup_snapshots)
      (fun () ->
        Raw_dialogs.rdialog_run ~window:(Internal.window_raw_rid window) ~content:(Internal.widget_raw_rid content)
    )

let popup_close widget result =
  if not ((Internal.is_valid_widget widget)) then ()
  else
    Internal.popup_close widget result

let popup_is_open content =
  if not ((Internal.is_valid_widget content)) then false
  else
    Raw_dialogs.rpopup_is_open (Internal.widget_raw_rid content)

let window_has_dialog window =
  if not ((Internal.is_valid_window window)) then false
  else
    let () = Internal.note_window_raw (Internal.window_raw_rid window) in
    Raw_dialogs.rwindow_has_dialog (Internal.window_raw_rid window)

let message_box window title text buttons =
  if not (((match window with None -> true | Some value -> Internal.is_valid_window value))) then Types.Message_result.of_int 0
  else
    let () = match window with None -> () | Some value -> Internal.note_window_raw (Internal.window_raw_rid value) in
    let __popup_snapshots = Internal.snapshot_known_popups_with_window_opt window in
    Fun.protect
      ~finally:(fun () -> Internal.finish_popup_snapshots __popup_snapshots)
      (fun () ->
        let raw_value = Raw_dialogs.rmessage_box ((match window with None -> Raven_common.Types.r_invalid_id | Some value -> Internal.window_raw_rid value)) (title) (text) (Types.Message_buttons.to_int buttons) in
        Types.Message_result.of_int raw_value
    )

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
  if not ((Internal.is_valid_widget browser)) then ()
  else
    Raw_dialogs.rfile_browser_set_mode (Internal.widget_raw_rid browser) (Types.File_browser_mode.to_int mode)

let file_browser_set_directory browser path =
  if not ((Internal.is_valid_widget browser)) then false
  else
    Raw_dialogs.rfile_browser_set_directory (Internal.widget_raw_rid browser) (path)

let file_browser_get_directory browser =
  if not ((Internal.is_valid_widget browser)) then ""
  else
    Raw_dialogs.rfile_browser_get_directory (Internal.widget_raw_rid browser)

let file_browser_refresh browser =
  if not ((Internal.is_valid_widget browser)) then ()
  else
    Raw_dialogs.rfile_browser_refresh (Internal.widget_raw_rid browser)

let file_browser_set_show_hidden browser show =
  if not ((Internal.is_valid_widget browser)) then ()
  else
    Raw_dialogs.rfile_browser_set_show_hidden (Internal.widget_raw_rid browser) (show)

let file_browser_set_multiple browser multiple =
  if not ((Internal.is_valid_widget browser)) then ()
  else
    Raw_dialogs.rfile_browser_set_multiple (Internal.widget_raw_rid browser) (multiple)

let file_browser_set_controls_visible browser visible =
  if not ((Internal.is_valid_widget browser)) then ()
  else
    Raw_dialogs.rfile_browser_set_controls_visible (Internal.widget_raw_rid browser) (visible)

let file_browser_set_places_visible browser visible =
  if not ((Internal.is_valid_widget browser)) then ()
  else
    Raw_dialogs.rfile_browser_set_places_visible (Internal.widget_raw_rid browser) (visible)

let file_browser_set_file_name browser name =
  if not ((Internal.is_valid_widget browser)) then ()
  else
    Raw_dialogs.rfile_browser_set_file_name (Internal.widget_raw_rid browser) (name)

let file_browser_set_default_extension browser extension =
  if not ((Internal.is_valid_widget browser)) then ()
  else
    Raw_dialogs.rfile_browser_set_default_extension (Internal.widget_raw_rid browser) (extension)

let file_browser_get_selection_count browser =
  if not ((Internal.is_valid_widget browser)) then 0
  else
    Raw_dialogs.rfile_browser_get_selection_count (Internal.widget_raw_rid browser)

let file_browser_get_selection browser index =
  if not ((Internal.is_valid_widget browser)) then None
  else
    Raw_dialogs.rfile_browser_get_selection (Internal.widget_raw_rid browser) (index)

let file_browser_select browser name =
  if not ((Internal.is_valid_widget browser)) then ()
  else
    Raw_dialogs.rfile_browser_select (Internal.widget_raw_rid browser) (name)

let notification_show ~title ~body urgency =
  Raw_dialogs.rnotification_show ~title:(title) ~body:(body) (Types.Notification_urgency.to_int urgency)

let notification_is_supported () =
  Raw_dialogs.rnotification_is_supported ()

let notification_close tag =
  Raw_dialogs.rnotification_close (tag)

let notification_set_bring_to_front enabled =
  Raw_dialogs.rnotification_set_bring_to_front (enabled)

let notification_set_fallback_toast toast =
  if not (((match toast with None -> true | Some value -> Internal.is_valid_widget value))) then ()
  else
    Raw_dialogs.rnotification_set_fallback_toast ((match toast with None -> Raven_common.Types.r_invalid_id | Some value -> Internal.widget_raw_rid value))

let notification_supports feature =
  Raw_dialogs.rnotification_supports (Types.Notification_feature.to_int feature)
