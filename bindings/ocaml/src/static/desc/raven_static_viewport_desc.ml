(* Generated from the C headers by tools/bindgen (Raven 0.3): do not edit. *)
[@@@warning "-33"]

open Ctypes
open Raven_common.Types

module Chunk1 (F : Ctypes.FOREIGN) = struct
  open F
  let rviewport_set_texture = foreign "Rviewport_set_texture" (rid @-> rid @-> returning (void))
  let rviewport_set_stretch = foreign "Rviewport_set_stretch" (rid @-> int @-> returning (void))
  let rviewport_set_flip_y = foreign "Rviewport_set_flip_y" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rviewport_set_draw_callback = foreign "Rviewport_set_draw_callback" (rid @-> r_viewport_draw_callback @-> ptr void @-> returning (void))
  let rviewport_set_native = foreign "Rviewport_set_native" (rid @-> Raven_common.Helpers.bool_typ @-> returning (Raven_common.Helpers.bool_typ))
  let rviewport_get_native_handle = foreign "Rviewport_get_native_handle" (rid @-> ptr r_native_window @-> returning (Raven_common.Helpers.bool_typ))
  let rviewport_get_pixel_size = foreign "Rviewport_get_pixel_size" (rid @-> ptr int @-> ptr int @-> returning (void))
  let rviewport_set_resize_callback = foreign "Rviewport_set_resize_callback" (rid @-> r_viewport_resize_callback @-> ptr void @-> returning (void))
  let rviewport_set_realtime = foreign "Rviewport_set_realtime" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
end

module Functions (F : Ctypes.FOREIGN) = struct
  module Part1 = Chunk1(F)
  include Part1
end
