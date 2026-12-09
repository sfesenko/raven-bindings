(* Generated from the C headers by tools/bindgen (Raven 0.3): do not edit. *)
[@@@warning "-33"]

open Ctypes
open Raven_common.Types

(* The C calls, with the C shape: the public values below wrap them. *)
module Raw = struct
  let rtouch_get_settings = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtouch_get_settings" (ptr r_touch_settings @-> returning (void))
  let rtouch_set_settings = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtouch_set_settings" (ptr r_touch_settings @-> returning (void))
  let rtouch_get_default_settings = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtouch_get_default_settings" (ptr r_touch_settings @-> returning (void))
  let rwindow_set_touch_settings = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwindow_set_touch_settings" (rid @-> ptr r_touch_settings @-> returning (void))
  let rwindow_get_touch_settings = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwindow_get_touch_settings" (rid @-> ptr r_touch_settings @-> returning (void))
  let rwidget_set_touch_mode = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwidget_set_touch_mode" (rid @-> int @-> returning (void))
  let rwidget_get_touch_mode = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwidget_get_touch_mode" (rid @-> returning (int))
  let rwidget_set_touch_gestures = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwidget_set_touch_gestures" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rwidget_get_touch_gestures = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwidget_get_touch_gestures" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rwidget_set_pen_mouse = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwidget_set_pen_mouse" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rwidget_get_pen_mouse = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwidget_get_pen_mouse" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rwidget_set_touch_callback = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwidget_set_touch_callback" (rid @-> r_touch_callback @-> ptr void @-> returning (void))
  let rwidget_set_pen_callback = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwidget_set_pen_callback" (rid @-> r_pen_callback @-> ptr void @-> returning (void))
  let rwidget_set_gesture_callback = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwidget_set_gesture_callback" (rid @-> r_gesture_callback @-> ptr void @-> returning (void))
  let rwindow_get_touch_count = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwindow_get_touch_count" (rid @-> returning (int))
  let rwindow_is_pen_in_range = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwindow_is_pen_in_range" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rwindow_is_touch_active = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwindow_is_touch_active" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rwindow_inject_touch = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwindow_inject_touch" (rid @-> int @-> int @-> float @-> float @-> returning (void))
  let rwindow_inject_pen = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwindow_inject_pen" (rid @-> int @-> float @-> float @-> float @-> float @-> float @-> Raven_common.Helpers.bits_typ @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rwindow_inject_trackpad_gesture = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwindow_inject_trackpad_gesture" (rid @-> int @-> int @-> float @-> float @-> float @-> float @-> float @-> float @-> int @-> returning (void))
  let rwindow_inject_trackpad_scroll = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwindow_inject_trackpad_scroll" (rid @-> float @-> float @-> returning (void))
  let rwindow_inject_trackpad_scroll_end = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwindow_inject_trackpad_scroll_end" (rid @-> returning (void))
  let rwindow_advance_touch = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwindow_advance_touch" (rid @-> double @-> returning (void))
end

include Raw

let rtouch_get_settings () =
  let settings_out = Raven_common.Helpers.make_zeroed Raven_common.Types.r_touch_settings in
  Raw.rtouch_get_settings (addr settings_out);
  settings_out

let rtouch_get_default_settings () =
  let settings_out = Raven_common.Helpers.make_zeroed Raven_common.Types.r_touch_settings in
  Raw.rtouch_get_default_settings (addr settings_out);
  settings_out

let rwindow_get_touch_settings window =
  let settings_out = Raven_common.Helpers.make_zeroed Raven_common.Types.r_touch_settings in
  Raw.rwindow_get_touch_settings window (addr settings_out);
  settings_out

let rwindow_inject_touch window ~id ~phase ~x ~y =
  Raw.rwindow_inject_touch window id phase x y

let rwindow_inject_pen window phase ~x ~y ~pressure ~tilt_x ~tilt_y buttons eraser =
  Raw.rwindow_inject_pen window phase x y pressure tilt_x tilt_y buttons eraser

let rwindow_inject_trackpad_gesture window ~kind ~phase ~x ~y ~scale_delta ~rotation_delta ~pan_x ~pan_y fingers =
  Raw.rwindow_inject_trackpad_gesture window kind phase x y scale_delta rotation_delta pan_x pan_y fingers

let rwindow_inject_trackpad_scroll window ~dx ~dy =
  Raw.rwindow_inject_trackpad_scroll window dx dy
