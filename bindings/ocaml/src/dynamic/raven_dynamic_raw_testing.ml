(* Generated from the C headers by tools/bindgen (Raven 0.3): do not edit. *)
[@@@warning "-33"]

open Ctypes
open Raven_common.Types

(* The C calls, with the C shape: the public values below wrap them. *)
module Raw = struct
  let rtest_set_deterministic = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtest_set_deterministic" (Raven_common.Helpers.bool_typ @-> returning (void))
  let rtest_is_deterministic = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtest_is_deterministic" (void @-> returning (Raven_common.Helpers.bool_typ))
  let rtest_set_fake_media = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtest_set_fake_media" (double @-> int @-> int @-> double @-> returning (void))
  let rtest_get_platform_tag = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtest_get_platform_tag" (void @-> returning (string_opt))
  let rtest_find = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtest_find" (rid @-> string @-> returning (rid))
  let rtest_click = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtest_click" (rid @-> returning (int))
  let rtest_double_click = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtest_double_click" (rid @-> returning (int))
  let rtest_right_click = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtest_right_click" (rid @-> returning (int))
  let rtest_click_at = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtest_click_at" (rid @-> float @-> float @-> int @-> int @-> Raven_common.Helpers.bits_typ @-> returning (int))
  let rtest_hover = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtest_hover" (rid @-> returning (int))
  let rtest_hover_at = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtest_hover_at" (rid @-> float @-> float @-> returning (int))
  let rtest_drag = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtest_drag" (rid @-> float @-> float @-> returning (int))
  let rtest_drag_to = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtest_drag_to" (rid @-> rid @-> returning (int))
  let rtest_scroll = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtest_scroll" (rid @-> float @-> float @-> returning (int))
  let rtest_key = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtest_key" (rid @-> int @-> Raven_common.Helpers.bits_typ @-> returning (int))
  let rtest_type_text = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtest_type_text" (rid @-> string @-> returning (int))
  let rtest_tap = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtest_tap" (rid @-> returning (int))
  let rtest_swipe = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtest_swipe" (rid @-> float @-> float @-> double @-> returning (int))
  let rtest_pump = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtest_pump" (int @-> returning (Raven_common.Helpers.bool_typ))
  let rtest_is_idle = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtest_is_idle" (void @-> returning (Raven_common.Helpers.bool_typ))
  let rtest_settle = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtest_settle" (double @-> returning (Raven_common.Helpers.bool_typ))
  let rtest_get_text = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtest_get_text" (rid @-> returning (string_opt))
  let rtest_is_shown = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtest_is_shown" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rtest_is_checked = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtest_is_checked" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rtest_expect_golden = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtest_expect_golden" (rid @-> string @-> ptr r_golden_options @-> ptr r_golden_result @-> returning (Raven_common.Helpers.bool_typ))
  let rtest_compare_pixels = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtest_compare_pixels" (ptr uint8_t @-> ptr uint8_t @-> int @-> int @-> int @-> ptr int @-> ptr uint8_t @-> returning (int))
  let rtest_dump_tree = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtest_dump_tree" (rid @-> returning (string_opt))
  let rtest_save_tree = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtest_save_tree" (rid @-> string @-> returning (Raven_common.Helpers.bool_typ))
  let rtest_save_png = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtest_save_png" (rid @-> string @-> returning (Raven_common.Helpers.bool_typ))
  let rtest_run_script = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtest_run_script" (string @-> string_opt @-> returning (Raven_common.Helpers.bool_typ))
  let rtest_get_script_error = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtest_get_script_error" (void @-> returning (string_opt))
end

include Raw

let rtest_set_fake_media duration ~width ~height fps =
  Raw.rtest_set_fake_media duration width height fps

let rtest_get_platform_tag () =
  let result = Raw.rtest_get_platform_tag () in
  Raven_common.Helpers.text_of_opt result

let rtest_click_at target ~x ~y ~button ~clicks ~modifiers =
  Raw.rtest_click_at target x y button clicks modifiers

let rtest_hover_at target ~x ~y =
  Raw.rtest_hover_at target x y

let rtest_drag widget ~dx ~dy =
  Raw.rtest_drag widget dx dy

let rtest_drag_to ~from ~to_ =
  Raw.rtest_drag_to from to_

let rtest_scroll widget ~wheel_x ~wheel_y =
  Raw.rtest_scroll widget wheel_x wheel_y

let rtest_key target ~key ~modifiers =
  Raw.rtest_key target key modifiers

let rtest_swipe widget ~dx ~dy ~seconds =
  Raw.rtest_swipe widget dx dy seconds

let rtest_get_text widget =
  let result = Raw.rtest_get_text widget in
  Raven_common.Helpers.text_of_opt result

let rtest_expect_golden target golden_path options =
  let result_out = Raven_common.Helpers.make_zeroed Raven_common.Types.r_golden_result in
  let result = Raw.rtest_expect_golden target golden_path options (addr result_out) in
  (result, result_out)

let rtest_compare_pixels ~actual ~expected ~width ~height ~channel_tolerance diff_rgba =
  let max_channel_difference_out = allocate int (0) in
  let result = Raw.rtest_compare_pixels actual expected width height channel_tolerance max_channel_difference_out diff_rgba in
  (result, !@max_channel_difference_out)

let rtest_dump_tree target =
  let result = Raw.rtest_dump_tree target in
  Raven_common.Helpers.text_of_opt result

let rtest_get_script_error () =
  let result = Raw.rtest_get_script_error () in
  Raven_common.Helpers.text_of_opt result
