(* Generated from the C headers by tools/bindgen: do not edit. *)

open Ctypes

module Raw = struct
  module Impl = Raven_static_desc.Raven_static_viewport_desc.Functions (Raven_static_viewport_bindings)
  include Impl
end

include Raw

let rviewport_set_texture ~viewport ~texture =
  Raw.rviewport_set_texture viewport texture

let rviewport_get_native_handle viewport =
  let native_out = Raven_common.Helpers.make_zeroed Raven_common.Types.r_native_window in
  let result = Raw.rviewport_get_native_handle viewport (addr native_out) in
  (result, native_out)

let rviewport_get_pixel_size viewport =
  let width_out = allocate int (0) in
  let height_out = allocate int (0) in
  Raw.rviewport_get_pixel_size viewport width_out height_out;
  (!@width_out, !@height_out)
