(* Generated from the C headers by tools/bindgen (Raven 0.3): do not edit. *)


let is_initialized () =
  Raw_core.ris_initialized ()

let get_version () =
  Raw_core.rget_version ()

let memory_check () =
  Raw_core.rmemory_check ()

let memory_trim () =
  Raw_core.rmemory_trim ()

let draw_frame () =
  Raw_core.rdraw_frame ()

let wait_frame timeout_seconds =
  Raw_core.rwait_frame (timeout_seconds)

let quit exit_code =
  Raw_core.rquit (exit_code)

let get_exit_code () =
  Raw_core.rget_exit_code ()

let is_running () =
  Raw_core.ris_running ()

let poll_events () =
  Raw_core.rpoll_events ()

let wait_events timeout_seconds =
  Raw_core.rwait_events (timeout_seconds)

let get_delta_time () =
  Raw_core.rget_delta_time ()

let get_time () =
  Raw_core.rget_time ()

let is_app_paused () =
  Raw_core.ris_app_paused ()

let inject_app_event event =
  let __popup_snapshots = Internal.snapshot_known_popups () in
  Fun.protect
    ~finally:(fun () -> Internal.finish_popup_snapshots __popup_snapshots)
    (fun () ->
      Raw_core.rinject_app_event (Types.App_event.to_int event)
  )

let set_ui_scale scale =
  let __popup_snapshots = Internal.snapshot_known_popups () in
  Fun.protect
    ~finally:(fun () -> Internal.finish_popup_snapshots __popup_snapshots)
    (fun () ->
      Raw_core.rset_ui_scale (scale)
  )

let set_vsync enabled =
  Raw_core.rset_vsync (enabled)

let get_vsync () =
  Raw_core.rget_vsync ()

let get_ui_scale () =
  Raw_core.rget_ui_scale ()

let set_animations_enabled enabled =
  Raw_core.rset_animations_enabled (enabled)

let get_animations_enabled () =
  Raw_core.rget_animations_enabled ()

let set_animation_speed speed =
  Raw_core.rset_animation_speed (speed)

let get_animation_speed () =
  Raw_core.rget_animation_speed ()

let set_animation_time_step seconds =
  Raw_core.rset_animation_time_step (seconds)

let wake_up () =
  Raw_core.rwake_up ()

let get_worker_thread_count () =
  Raw_core.rget_worker_thread_count ()

let is_ui_thread () =
  Raw_core.ris_ui_thread ()

let open_url url =
  Raw_core.ropen_url (url)

let clipboard_set_text text =
  Raw_core.rclipboard_set_text (text)

let clipboard_set_html text html =
  Raw_core.rclipboard_set_html (text) (html)

let clipboard_get_text () =
  Raw_core.rclipboard_get_text ()

let clipboard_has_text () =
  Raw_core.rclipboard_has_text ()

let clipboard_has_data mime =
  Raw_core.rclipboard_has_data (mime)

let clipboard_has_image () =
  Raw_core.rclipboard_has_image ()

let error_to_string error =
  Raw_core.rerror_to_string (Types.Error.to_int error)

let severity_to_string severity =
  Raw_core.rseverity_to_string (Types.Severity.to_int severity)
