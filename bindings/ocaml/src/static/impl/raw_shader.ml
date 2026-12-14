(* Generated from the C headers by tools/bindgen: do not edit. *)

open Ctypes

module Raw = struct
  module Impl = Raven_static_desc.Raven_static_shader_desc.Functions (Raven_static_shader_bindings)
  include Impl
end

include Raw

let rshader_create spirv flags =
  Raw.rshader_create spirv (Unsigned.Size_t.of_int (String.length spirv)) flags

let reffect_get_name effect_ =
  let result = Raw.reffect_get_name effect_ in
  Raven_common.Helpers.text_of_opt result

let reffect_get_defaults effect_ =
  let look_out = Raven_common.Helpers.make_zeroed Raven_common.Types.r_shader_look in
  Raw.reffect_get_defaults effect_ (addr look_out);
  look_out

let rdraw_shader painter shader ~x ~y ~width ~height look =
  Raw.rdraw_shader painter shader x y width height look

let rborder_set_effect ~border ~shader look =
  Raw.rborder_set_effect border shader look
