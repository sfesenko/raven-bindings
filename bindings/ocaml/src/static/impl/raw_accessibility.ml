(* Generated from the C headers by tools/bindgen: do not edit. *)

open Ctypes

module Raw = struct
  module Impl = Raven_static_desc.Raven_static_accessibility_desc.Functions (Raven_static_accessibility_bindings)
  include Impl
end

include Raw

let raccessibility_get_system_settings () =
  let settings_out = Raven_common.Helpers.make_zeroed Raven_common.Types.r_accessibility_settings in
  Raw.raccessibility_get_system_settings (addr settings_out);
  settings_out

let rwidget_get_accessible_name widget =
  let result = Raw.rwidget_get_accessible_name widget in
  Raven_common.Helpers.text_of_opt result

let rwidget_set_accessible_labelled_by ~widget ~label =
  Raw.rwidget_set_accessible_labelled_by widget label
