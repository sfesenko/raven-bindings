(* Generated from the C headers by tools/bindgen: do not edit. *)

open Ctypes

module Raw = struct
  module Impl = Raven_static_desc.Raven_static_core_desc.Functions (Raven_static_core_bindings)

  module Implementation = struct
    include Impl
    include Raven_static_core_direct
  end
  include Implementation
end

include Raw
include Raven_common.Core_helpers.Make (Raw)

let rmemory_get_stats () =
  let stats_out = Raven_common.Helpers.make_zeroed Raven_common.Types.r_memory_stats in
  Raw.rmemory_get_stats (addr stats_out);
  stats_out

let rparallel_for ~count ~grain function_ user_data =
  Raw.rparallel_for count grain function_ user_data

let raction_bind_with_parameters ~name ~signature callback user_data =
  Raw.raction_bind_with_parameters name signature callback user_data

let raction_get_name context =
  let result = Raw.raction_get_name context in
  Raven_common.Helpers.text_of_opt result

let raction_get_string context index =
  let result = Raw.raction_get_string context index in
  Raven_common.Helpers.text_of_opt result

let rclipboard_get_text () =
  let result = Raw.rclipboard_get_text () in
  Raven_common.Helpers.text_of_opt result

let rclipboard_get_data mime =
  let size_out = allocate size_t (Unsigned.Size_t.of_int 0) in
  let result = Raw.rclipboard_get_data mime size_out in
  (result, !@size_out)

let rclipboard_set_image rgba ~width ~height ~stride =
  Raw.rclipboard_set_image rgba width height stride

let rclipboard_get_image () =
  let width_out = allocate int (0) in
  let height_out = allocate int (0) in
  let result = Raw.rclipboard_get_image width_out height_out in
  (result, !@width_out, !@height_out)

let rerror_get_last () =
  let detail_out = allocate (ptr char) (from_voidp char null) in
  let severity_out = allocate int (0) in
  let result = Raw.rerror_get_last detail_out severity_out in
  (result, (match !@detail_out with pointer when is_null pointer -> None | pointer -> Some (Raven_common.Helpers.text pointer)), !@severity_out)

let rerror_to_string error =
  let result = Raw.rerror_to_string error in
  Raven_common.Helpers.text_of_opt result

let rseverity_to_string severity =
  let result = Raw.rseverity_to_string severity in
  Raven_common.Helpers.text_of_opt result

let rwindow_get_frame_stats window =
  let stats_out = Raven_common.Helpers.make_zeroed Raven_common.Types.r_frame_stats in
  Raw.rwindow_get_frame_stats window (addr stats_out);
  stats_out
