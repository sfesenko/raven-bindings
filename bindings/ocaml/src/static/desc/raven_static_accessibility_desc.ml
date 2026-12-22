(* Generated from the C headers by tools/bindgen (Raven 0.3): do not edit. *)
[@@@warning "-33"]

open Ctypes
open Raven_common.Types

module Chunk1 (F : Ctypes.FOREIGN) = struct
  open F
  let raccessibility_set_text_scale = foreign "Raccessibility_set_text_scale" (float @-> returning (void))
  let raccessibility_get_text_scale = foreign "Raccessibility_get_text_scale" (void @-> returning (float))
  let raccessibility_set_high_contrast = foreign "Raccessibility_set_high_contrast" (Raven_common.Helpers.bool_typ @-> returning (void))
  let raccessibility_get_high_contrast = foreign "Raccessibility_get_high_contrast" (void @-> returning (Raven_common.Helpers.bool_typ))
  let raccessibility_set_focus_always_visible = foreign "Raccessibility_set_focus_always_visible" (Raven_common.Helpers.bool_typ @-> returning (void))
  let raccessibility_get_focus_always_visible = foreign "Raccessibility_get_focus_always_visible" (void @-> returning (Raven_common.Helpers.bool_typ))
  let raccessibility_set_reduce_motion = foreign "Raccessibility_set_reduce_motion" (Raven_common.Helpers.bool_typ @-> returning (void))
  let raccessibility_get_reduce_motion = foreign "Raccessibility_get_reduce_motion" (void @-> returning (Raven_common.Helpers.bool_typ))
  let raccessibility_set_color_filter = foreign "Raccessibility_set_color_filter" (int @-> returning (void))
  let raccessibility_get_color_filter = foreign "Raccessibility_get_color_filter" (void @-> returning (int))
  let raccessibility_get_system_settings = foreign "Raccessibility_get_system_settings" (ptr r_accessibility_settings @-> returning (void))
  let raccessibility_follow_system = foreign "Raccessibility_follow_system" (void @-> returning (void))
  let rwidget_set_accessible_name = foreign "Rwidget_set_accessible_name" (rid @-> string_opt @-> returning (void))
  let rwidget_get_accessible_name = foreign "Rwidget_get_accessible_name" (rid @-> returning (string_opt))
  let rwidget_set_accessible_description = foreign "Rwidget_set_accessible_description" (rid @-> string @-> returning (void))
  let rwidget_set_accessible_role = foreign "Rwidget_set_accessible_role" (rid @-> int @-> returning (void))
end

module Chunk2 (F : Ctypes.FOREIGN) = struct
  open F
  let rwidget_get_accessible_role = foreign "Rwidget_get_accessible_role" (rid @-> returning (int))
  let rwidget_set_accessible_hidden = foreign "Rwidget_set_accessible_hidden" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rwidget_set_accessible_labelled_by = foreign "Rwidget_set_accessible_labelled_by" (rid @-> rid @-> returning (void))
  let rwidget_set_accessible_action = foreign "Rwidget_set_accessible_action" (rid @-> r_accessible_press_callback @-> ptr void @-> returning (void))
  let rwidget_set_accessible_checked = foreign "Rwidget_set_accessible_checked" (rid @-> int @-> returning (void))
  let raccessibility_announce = foreign "Raccessibility_announce" (string @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let raccessibility_is_screen_reader_active = foreign "Raccessibility_is_screen_reader_active" (void @-> returning (Raven_common.Helpers.bool_typ))
end

module Functions (F : Ctypes.FOREIGN) = struct
  module Part1 = Chunk1(F)
  include Part1
  module Part2 = Chunk2(F)
  include Part2
end
