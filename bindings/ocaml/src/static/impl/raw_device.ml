(* Generated from the C headers by tools/bindgen: do not edit. *)

module Raw = struct
  module Impl = Raven_static_desc.Raven_static_device_desc.Functions (Raven_static_device_bindings)
  include Impl
end

include Raw

let rpermission_to_string permission =
  let result = Raw.rpermission_to_string permission in
  Raven_common.Helpers.text_of_opt result

let rpermission_status_to_string status =
  let result = Raw.rpermission_status_to_string status in
  Raven_common.Helpers.text_of_opt result

let rfile_save_async desc data callback user_data =
  Raw.rfile_save_async desc data (Unsigned.Size_t.of_int (String.length data)) callback user_data
