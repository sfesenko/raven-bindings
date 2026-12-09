(* Generated from the C headers by tools/bindgen (Raven 0.3): do not edit. *)
[@@@warning "-33"]

open Ctypes
open Raven_common.Types

(* The C calls, with the C shape: the public values below wrap them. *)
module Raw = struct
  let rviewport_set_texture = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rviewport_set_texture" (rid @-> rid @-> returning (void))
  let rviewport_set_stretch = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rviewport_set_stretch" (rid @-> int @-> returning (void))
  let rviewport_set_flip_y = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rviewport_set_flip_y" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rviewport_set_draw_callback = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rviewport_set_draw_callback" (rid @-> r_viewport_draw_callback @-> ptr void @-> returning (void))
  let rviewport_set_native = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rviewport_set_native" (rid @-> Raven_common.Helpers.bool_typ @-> returning (Raven_common.Helpers.bool_typ))
  let rviewport_get_native_handle = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rviewport_get_native_handle" (rid @-> ptr r_native_window @-> returning (Raven_common.Helpers.bool_typ))
  let rviewport_get_pixel_size = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rviewport_get_pixel_size" (rid @-> ptr int @-> ptr int @-> returning (void))
  let rviewport_set_resize_callback = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rviewport_set_resize_callback" (rid @-> r_viewport_resize_callback @-> ptr void @-> returning (void))
  let rviewport_set_realtime = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rviewport_set_realtime" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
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
