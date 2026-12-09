(* Generated from the C headers by tools/bindgen (Raven 0.3): do not edit. *)
[@@@warning "-33"]

open Ctypes
open Raven_common.Types

module Chunk1 (F : Ctypes.FOREIGN) = struct
  open F
  let rshader_create = foreign "Rshader_create" (string @-> size_t @-> Raven_common.Helpers.bits_typ @-> returning (rid))
  let rshader_create_from_file = foreign "Rshader_create_from_file" (string @-> Raven_common.Helpers.bits_typ @-> returning (rid))
  let rshader_destroy = foreign "Rshader_destroy" (rid @-> returning (void))
  let rshader_is_valid = foreign "Rshader_is_valid" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rshader_get_flags = foreign "Rshader_get_flags" (rid @-> returning (Raven_common.Helpers.bits_typ))
  let reffect_get = foreign "Reffect_get" (int @-> returning (rid))
  let reffect_find = foreign "Reffect_find" (string @-> returning (rid))
  let reffect_get_name = foreign "Reffect_get_name" (int @-> returning (Raven_common.Helpers.text_typ))
  let reffect_get_defaults = foreign "Reffect_get_defaults" (int @-> ptr r_shader_look @-> returning (void))
  let rshader_look_init = foreign "Rshader_look_init" (ptr r_shader_look @-> returning (void))
  let rshader_look_defaults = foreign "Rshader_look_defaults" (rid @-> ptr r_shader_look @-> returning (void))
  let rdraw_shader = foreign "Rdraw_shader" (ptr r_painter @-> rid @-> float @-> float @-> float @-> float @-> ptr r_shader_look @-> returning (void))
  let rborder_set_effect = foreign "Rborder_set_effect" (rid @-> rid @-> ptr r_shader_look @-> returning (void))
  let rborder_get_effect = foreign "Rborder_get_effect" (rid @-> returning (rid))
end

module Functions (F : Ctypes.FOREIGN) = struct
  module Part1 = Chunk1(F)
  include Part1
end
