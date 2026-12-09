(* Generated from the C headers by tools/bindgen (Raven 0.3): do not edit. *)
[@@@warning "-33"]

open Ctypes
open Raven_common.Types

module Chunk1 (F : Ctypes.FOREIGN) = struct
  open F
  let rtouch_get_settings = foreign "Rtouch_get_settings" (ptr r_touch_settings @-> returning (void))
  let rtouch_set_settings = foreign "Rtouch_set_settings" (ptr r_touch_settings @-> returning (void))
  let rtouch_get_default_settings = foreign "Rtouch_get_default_settings" (ptr r_touch_settings @-> returning (void))
  let rwindow_set_touch_settings = foreign "Rwindow_set_touch_settings" (rid @-> ptr r_touch_settings @-> returning (void))
  let rwindow_get_touch_settings = foreign "Rwindow_get_touch_settings" (rid @-> ptr r_touch_settings @-> returning (void))
  let rwidget_set_touch_mode = foreign "Rwidget_set_touch_mode" (rid @-> int @-> returning (void))
  let rwidget_get_touch_mode = foreign "Rwidget_get_touch_mode" (rid @-> returning (int))
  let rwidget_set_touch_gestures = foreign "Rwidget_set_touch_gestures" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rwidget_get_touch_gestures = foreign "Rwidget_get_touch_gestures" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rwidget_set_pen_mouse = foreign "Rwidget_set_pen_mouse" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rwidget_get_pen_mouse = foreign "Rwidget_get_pen_mouse" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rwidget_set_touch_callback = foreign "Rwidget_set_touch_callback" (rid @-> r_touch_callback @-> ptr void @-> returning (void))
  let rwidget_set_pen_callback = foreign "Rwidget_set_pen_callback" (rid @-> r_pen_callback @-> ptr void @-> returning (void))
  let rwidget_set_gesture_callback = foreign "Rwidget_set_gesture_callback" (rid @-> r_gesture_callback @-> ptr void @-> returning (void))
  let rwindow_get_touch_count = foreign "Rwindow_get_touch_count" (rid @-> returning (int))
  let rwindow_is_pen_in_range = foreign "Rwindow_is_pen_in_range" (rid @-> returning (Raven_common.Helpers.bool_typ))
end

module Chunk2 (F : Ctypes.FOREIGN) = struct
  open F
  let rwindow_is_touch_active = foreign "Rwindow_is_touch_active" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rwindow_inject_touch = foreign "Rwindow_inject_touch" (rid @-> int @-> int @-> float @-> float @-> returning (void))
  let rwindow_inject_pen = foreign "Rwindow_inject_pen" (rid @-> int @-> float @-> float @-> float @-> float @-> float @-> Raven_common.Helpers.bits_typ @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rwindow_inject_trackpad_gesture = foreign "Rwindow_inject_trackpad_gesture" (rid @-> int @-> int @-> float @-> float @-> float @-> float @-> float @-> float @-> int @-> returning (void))
  let rwindow_inject_trackpad_scroll = foreign "Rwindow_inject_trackpad_scroll" (rid @-> float @-> float @-> returning (void))
  let rwindow_inject_trackpad_scroll_end = foreign "Rwindow_inject_trackpad_scroll_end" (rid @-> returning (void))
  let rwindow_advance_touch = foreign "Rwindow_advance_touch" (rid @-> double @-> returning (void))
end

module Functions (F : Ctypes.FOREIGN) = struct
  module Part1 = Chunk1(F)
  include Part1
  module Part2 = Chunk2(F)
  include Part2
end
