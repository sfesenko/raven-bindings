(* Generated from the C headers by tools/bindgen: do not edit. *)

open Ctypes

module Raw = struct
  module Impl = Raven_static_desc.Raven_static_dialogs_desc.Functions (Raven_static_dialogs_bindings)
  include Impl
end

include Raw

let rdialog_open ~window ~content closed user_data =
  Raw.rdialog_open window content closed user_data

let rdialog_run ~window ~content =
  Raw.rdialog_run window content

let rpopup_open ~window ~content ~x ~y closed user_data =
  Raw.rpopup_open window content x y closed user_data

let rfile_read path =
  let size_out = allocate size_t (Unsigned.Size_t.of_int 0) in
  let result = Raw.rfile_read path size_out in
  (result, !@size_out)

let rfile_write ~path ~data =
  Raw.rfile_write path data (Unsigned.Size_t.of_int (String.length data))

let rfile_browser_get_directory browser =
  let result = Raw.rfile_browser_get_directory browser in
  Raven_common.Helpers.text_of_opt result

let rnotification_show ~title ~body urgency =
  Raw.rnotification_show title body urgency
