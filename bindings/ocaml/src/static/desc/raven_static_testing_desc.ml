(* Generated from the C headers by tools/bindgen (Raven 0.3): do not edit. *)
[@@@warning "-33"]

open Ctypes
open Raven_common.Types

module Chunk1 (F : Ctypes.FOREIGN) = struct
  open F
  let rtest_set_deterministic = foreign "Rtest_set_deterministic" (Raven_common.Helpers.bool_typ @-> returning (void))
  let rtest_is_deterministic = foreign "Rtest_is_deterministic" (void @-> returning (Raven_common.Helpers.bool_typ))
  let rtest_set_fake_media = foreign "Rtest_set_fake_media" (double @-> int @-> int @-> double @-> returning (void))
  let rtest_get_platform_tag = foreign "Rtest_get_platform_tag" (void @-> returning (string_opt))
  let rtest_find = foreign "Rtest_find" (rid @-> string @-> returning (rid))
  let rtest_click = foreign "Rtest_click" (rid @-> returning (int))
  let rtest_double_click = foreign "Rtest_double_click" (rid @-> returning (int))
  let rtest_right_click = foreign "Rtest_right_click" (rid @-> returning (int))
  let rtest_click_at = foreign "Rtest_click_at" (rid @-> float @-> float @-> int @-> int @-> Raven_common.Helpers.bits_typ @-> returning (int))
  let rtest_hover = foreign "Rtest_hover" (rid @-> returning (int))
  let rtest_hover_at = foreign "Rtest_hover_at" (rid @-> float @-> float @-> returning (int))
  let rtest_drag = foreign "Rtest_drag" (rid @-> float @-> float @-> returning (int))
  let rtest_drag_to = foreign "Rtest_drag_to" (rid @-> rid @-> returning (int))
  let rtest_scroll = foreign "Rtest_scroll" (rid @-> float @-> float @-> returning (int))
  let rtest_key = foreign "Rtest_key" (rid @-> int @-> Raven_common.Helpers.bits_typ @-> returning (int))
  let rtest_type_text = foreign "Rtest_type_text" (rid @-> string @-> returning (int))
end

module Chunk2 (F : Ctypes.FOREIGN) = struct
  open F
  let rtest_tap = foreign "Rtest_tap" (rid @-> returning (int))
  let rtest_swipe = foreign "Rtest_swipe" (rid @-> float @-> float @-> double @-> returning (int))
  let rtest_pump = foreign "Rtest_pump" (int @-> returning (Raven_common.Helpers.bool_typ))
  let rtest_is_idle = foreign "Rtest_is_idle" (void @-> returning (Raven_common.Helpers.bool_typ))
  let rtest_settle = foreign "Rtest_settle" (double @-> returning (Raven_common.Helpers.bool_typ))
  let rtest_get_text = foreign "Rtest_get_text" (rid @-> returning (string_opt))
  let rtest_is_shown = foreign "Rtest_is_shown" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rtest_is_checked = foreign "Rtest_is_checked" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rtest_expect_golden = foreign "Rtest_expect_golden" (rid @-> string @-> ptr r_golden_options @-> ptr r_golden_result @-> returning (Raven_common.Helpers.bool_typ))
  let rtest_compare_pixels = foreign "Rtest_compare_pixels" (ptr uint8_t @-> ptr uint8_t @-> int @-> int @-> int @-> ptr int @-> ptr uint8_t @-> returning (int))
  let rtest_dump_tree = foreign "Rtest_dump_tree" (rid @-> returning (string_opt))
  let rtest_save_tree = foreign "Rtest_save_tree" (rid @-> string @-> returning (Raven_common.Helpers.bool_typ))
  let rtest_save_png = foreign "Rtest_save_png" (rid @-> string @-> returning (Raven_common.Helpers.bool_typ))
  let rtest_run_script = foreign "Rtest_run_script" (string @-> string_opt @-> returning (Raven_common.Helpers.bool_typ))
  let rtest_get_script_error = foreign "Rtest_get_script_error" (void @-> returning (string_opt))
end

module Functions (F : Ctypes.FOREIGN) = struct
  module Part1 = Chunk1(F)
  include Part1
  module Part2 = Chunk2(F)
  include Part2
end
