(* Generated from the C headers by tools/bindgen (Raven 0.3): do not edit. *)
[@@@warning "-33"]

open Ctypes
open Raven_common.Types

(* The C calls, with the C shape: the public values below wrap them. *)
module Raw = struct
  let rshader_create = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rshader_create" (string @-> size_t @-> Raven_common.Helpers.bits_typ @-> returning (rid))
  let rshader_create_from_file = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rshader_create_from_file" (string @-> Raven_common.Helpers.bits_typ @-> returning (rid))
  let rshader_destroy = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rshader_destroy" (rid @-> returning (void))
  let rshader_is_valid = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rshader_is_valid" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rshader_get_flags = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rshader_get_flags" (rid @-> returning (Raven_common.Helpers.bits_typ))
  let reffect_get = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Reffect_get" (int @-> returning (rid))
  let reffect_find = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Reffect_find" (string @-> returning (rid))
  let reffect_get_name = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Reffect_get_name" (int @-> returning (string_opt))
  let reffect_get_defaults = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Reffect_get_defaults" (int @-> ptr r_shader_look @-> returning (void))
  let rshader_look_init = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rshader_look_init" (ptr r_shader_look @-> returning (void))
  let rshader_look_defaults = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rshader_look_defaults" (rid @-> ptr r_shader_look @-> returning (void))
  let rdraw_shader = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rdraw_shader" (ptr r_painter @-> rid @-> float @-> float @-> float @-> float @-> ptr r_shader_look @-> returning (void))
  let rborder_set_effect = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rborder_set_effect" (rid @-> rid @-> ptr r_shader_look @-> returning (void))
  let rborder_get_effect = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rborder_get_effect" (rid @-> returning (rid))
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
