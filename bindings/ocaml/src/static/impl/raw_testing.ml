(* Generated from the C headers by tools/bindgen: do not edit. *)

open Ctypes

module Raw = struct
  module Impl = Raven_static_desc.Raven_static_testing_desc.Functions (Raven_static_testing_bindings)
  include Impl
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
