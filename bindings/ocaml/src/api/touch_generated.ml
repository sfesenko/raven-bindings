(* Generated from the C headers by tools/bindgen (Raven 0.3): do not edit. *)


let widget_set_touch_mode widget mode =
  Raw_touch.rwidget_set_touch_mode (Internal.widget_to_rid widget) (Types.Touch_mode.to_int mode)

let widget_get_touch_mode widget =
  let raw_value = Raw_touch.rwidget_get_touch_mode (Internal.widget_to_rid widget) in
  Types.Touch_mode.of_int raw_value

let widget_set_touch_gestures widget enabled =
  Raw_touch.rwidget_set_touch_gestures (Internal.widget_to_rid widget) (enabled)

let widget_get_touch_gestures widget =
  Raw_touch.rwidget_get_touch_gestures (Internal.widget_to_rid widget)

let widget_set_pen_mouse widget enabled =
  Raw_touch.rwidget_set_pen_mouse (Internal.widget_to_rid widget) (enabled)

let widget_get_pen_mouse widget =
  Raw_touch.rwidget_get_pen_mouse (Internal.widget_to_rid widget)

let window_get_touch_count window =
  Raw_touch.rwindow_get_touch_count (Internal.window_to_rid window)

let window_is_pen_in_range window =
  Raw_touch.rwindow_is_pen_in_range (Internal.window_to_rid window)

let window_is_touch_active window =
  Raw_touch.rwindow_is_touch_active (Internal.window_to_rid window)

let window_inject_touch window ~id ~phase ~x ~y =
  Raw_touch.rwindow_inject_touch (Internal.window_to_rid window) ~id:(id) ~phase:(Types.Touch_phase.to_int phase) ~x:(x) ~y:(y)

let window_inject_pen window phase ~x ~y ~pressure ~tilt_x ~tilt_y buttons eraser =
  Raw_touch.rwindow_inject_pen (Internal.window_to_rid window) (Types.Pen_phase.to_int phase) ~x:(x) ~y:(y) ~pressure:(pressure) ~tilt_x:(tilt_x) ~tilt_y:(tilt_y) (Types.Pen_button.to_int buttons) (eraser)

let window_inject_trackpad_gesture window ~kind ~phase ~x ~y ~scale_delta ~rotation_delta ~pan_x ~pan_y fingers =
  Raw_touch.rwindow_inject_trackpad_gesture (Internal.window_to_rid window) ~kind:(Types.Gesture_kind.to_int kind) ~phase:(Types.Gesture_phase.to_int phase) ~x:(x) ~y:(y) ~scale_delta:(scale_delta) ~rotation_delta:(rotation_delta) ~pan_x:(pan_x) ~pan_y:(pan_y) (fingers)

let window_inject_trackpad_scroll window ~dx ~dy =
  Raw_touch.rwindow_inject_trackpad_scroll (Internal.window_to_rid window) ~dx:(dx) ~dy:(dy)

let window_inject_trackpad_scroll_end window =
  Raw_touch.rwindow_inject_trackpad_scroll_end (Internal.window_to_rid window)

let window_advance_touch window seconds =
  Raw_touch.rwindow_advance_touch (Internal.window_to_rid window) (seconds)
