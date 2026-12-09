(* Generated from the C headers by tools/bindgen: do not edit. *)

open Ctypes

module Raw = struct
  module Impl = Raven_static_desc.Raven_static_touch_desc.Functions (Raven_static_touch_bindings)
  include Impl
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
