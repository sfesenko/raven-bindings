(* Generated from the C headers by tools/bindgen (Raven 0.3): do not edit. *)


let widget_set_touch_mode widget mode =
  if not ((Internal.is_valid_widget widget)) then ()
  else
    Raw_touch.rwidget_set_touch_mode (Internal.widget_raw_rid widget) (Types.Touch_mode.to_int mode)

let widget_get_touch_mode widget =
  if not ((Internal.is_valid_widget widget)) then Types.Touch_mode.of_int 0
  else
    let raw_value = Raw_touch.rwidget_get_touch_mode (Internal.widget_raw_rid widget) in
    Types.Touch_mode.of_int raw_value

let widget_set_touch_gestures widget enabled =
  if not ((Internal.is_valid_widget widget)) then ()
  else
    Raw_touch.rwidget_set_touch_gestures (Internal.widget_raw_rid widget) (enabled)

let widget_get_touch_gestures widget =
  if not ((Internal.is_valid_widget widget)) then false
  else
    Raw_touch.rwidget_get_touch_gestures (Internal.widget_raw_rid widget)

let widget_set_pen_mouse widget enabled =
  if not ((Internal.is_valid_widget widget)) then ()
  else
    Raw_touch.rwidget_set_pen_mouse (Internal.widget_raw_rid widget) (enabled)

let widget_get_pen_mouse widget =
  if not ((Internal.is_valid_widget widget)) then false
  else
    Raw_touch.rwidget_get_pen_mouse (Internal.widget_raw_rid widget)

let window_get_touch_count window =
  if not ((Internal.is_valid_window window)) then 0
  else
    let () = Internal.note_window_raw (Internal.window_raw_rid window) in
    Raw_touch.rwindow_get_touch_count (Internal.window_raw_rid window)

let window_is_pen_in_range window =
  if not ((Internal.is_valid_window window)) then false
  else
    let () = Internal.note_window_raw (Internal.window_raw_rid window) in
    Raw_touch.rwindow_is_pen_in_range (Internal.window_raw_rid window)

let window_is_touch_active window =
  if not ((Internal.is_valid_window window)) then false
  else
    let () = Internal.note_window_raw (Internal.window_raw_rid window) in
    Raw_touch.rwindow_is_touch_active (Internal.window_raw_rid window)

let window_inject_touch window ~id ~phase ~x ~y =
  if not ((Internal.is_valid_window window)) then ()
  else
    let () = Internal.note_window_raw (Internal.window_raw_rid window) in
    let __popup_snapshots = Internal.snapshot_popups_of_window window in
    Fun.protect
      ~finally:(fun () -> Internal.finish_popup_snapshots __popup_snapshots)
      (fun () ->
        Raw_touch.rwindow_inject_touch (Internal.window_raw_rid window) ~id:(id) ~phase:(Types.Touch_phase.to_int phase) ~x:(x) ~y:(y)
    )

let window_inject_pen window phase ~x ~y ~pressure ~tilt_x ~tilt_y buttons eraser =
  if not ((Internal.is_valid_window window)) then ()
  else
    let () = Internal.note_window_raw (Internal.window_raw_rid window) in
    let __popup_snapshots = Internal.snapshot_popups_of_window window in
    Fun.protect
      ~finally:(fun () -> Internal.finish_popup_snapshots __popup_snapshots)
      (fun () ->
        Raw_touch.rwindow_inject_pen (Internal.window_raw_rid window) (Types.Pen_phase.to_int phase) ~x:(x) ~y:(y) ~pressure:(pressure) ~tilt_x:(tilt_x) ~tilt_y:(tilt_y) (Types.Pen_button.to_int buttons) (eraser)
    )

let window_inject_trackpad_gesture window ~kind ~phase ~x ~y ~scale_delta ~rotation_delta ~pan_x ~pan_y fingers =
  if not ((Internal.is_valid_window window)) then ()
  else
    let () = Internal.note_window_raw (Internal.window_raw_rid window) in
    let __popup_snapshots = Internal.snapshot_popups_of_window window in
    Fun.protect
      ~finally:(fun () -> Internal.finish_popup_snapshots __popup_snapshots)
      (fun () ->
        Raw_touch.rwindow_inject_trackpad_gesture (Internal.window_raw_rid window) ~kind:(Types.Gesture_kind.to_int kind) ~phase:(Types.Gesture_phase.to_int phase) ~x:(x) ~y:(y) ~scale_delta:(scale_delta) ~rotation_delta:(rotation_delta) ~pan_x:(pan_x) ~pan_y:(pan_y) (fingers)
    )

let window_inject_trackpad_scroll window ~dx ~dy =
  if not ((Internal.is_valid_window window)) then ()
  else
    let () = Internal.note_window_raw (Internal.window_raw_rid window) in
    let __popup_snapshots = Internal.snapshot_popups_of_window window in
    Fun.protect
      ~finally:(fun () -> Internal.finish_popup_snapshots __popup_snapshots)
      (fun () ->
        Raw_touch.rwindow_inject_trackpad_scroll (Internal.window_raw_rid window) ~dx:(dx) ~dy:(dy)
    )

let window_inject_trackpad_scroll_end window =
  if not ((Internal.is_valid_window window)) then ()
  else
    let () = Internal.note_window_raw (Internal.window_raw_rid window) in
    let __popup_snapshots = Internal.snapshot_popups_of_window window in
    Fun.protect
      ~finally:(fun () -> Internal.finish_popup_snapshots __popup_snapshots)
      (fun () ->
        Raw_touch.rwindow_inject_trackpad_scroll_end (Internal.window_raw_rid window)
    )

let window_advance_touch window seconds =
  if not ((Internal.is_valid_window window)) then ()
  else
    let () = Internal.note_window_raw (Internal.window_raw_rid window) in
    Raw_touch.rwindow_advance_touch (Internal.window_raw_rid window) (seconds)
