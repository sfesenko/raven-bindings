(* Generated from the C headers by tools/bindgen (Raven 0.3): do not edit. *)
[@@@warning "-33"]

open Ctypes
open Raven_common.Types

module Chunk1 (F : Ctypes.FOREIGN) = struct
  open F
  let rfont_create = foreign "Rfont_create" (string @-> size_t @-> returning (rid))
  let rfont_create_from_file = foreign "Rfont_create_from_file" (string @-> returning (rid))
  let rfont_destroy = foreign "Rfont_destroy" (rid @-> returning (void))
  let rfont_is_valid = foreign "Rfont_is_valid" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rfont_get_default = foreign "Rfont_get_default" (void @-> returning (rid))
  let rfont_get_monospace = foreign "Rfont_get_monospace" (void @-> returning (rid))
  let rfont_set_fallback = foreign "Rfont_set_fallback" (rid @-> rid @-> returning (void))
  let rfont_set_variant = foreign "Rfont_set_variant" (rid @-> int @-> rid @-> returning (void))
  let rfont_get_variant = foreign "Rfont_get_variant" (rid @-> int @-> returning (rid))
  let rfont_measure_text = foreign "Rfont_measure_text" (rid @-> float @-> string @-> ptr float @-> ptr float @-> returning (void))
  let rtexture_create = foreign "Rtexture_create" (string @-> size_t @-> returning (rid))
  let rtexture_create_async = foreign "Rtexture_create_async" (string @-> size_t @-> returning (rid))
  let rtexture_create_from_svg = foreign "Rtexture_create_from_svg" (string @-> size_t @-> float @-> returning (rid))
  let rtexture_uses_current_color = foreign "Rtexture_uses_current_color" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rtexture_get_density = foreign "Rtexture_get_density" (rid @-> returning (float))
  let rtexture_create_from_file = foreign "Rtexture_create_from_file" (string @-> returning (rid))
end

module Chunk2 (F : Ctypes.FOREIGN) = struct
  open F
  let rtexture_create_from_file_async = foreign "Rtexture_create_from_file_async" (string @-> returning (rid))
  let rtexture_create_from_url_async = foreign "Rtexture_create_from_url_async" (string @-> returning (rid))
  let rtexture_create_from_pixels = foreign "Rtexture_create_from_pixels" (ptr uint8_t @-> int @-> int @-> returning (rid))
  let rtexture_update = foreign "Rtexture_update" (rid @-> ptr uint8_t @-> int @-> int @-> returning (void))
  let rimage_decode = foreign "Rimage_decode" (string @-> size_t @-> ptr int @-> ptr int @-> returning (ptr uint8_t))
  let rimage_decode_info = foreign "Rimage_decode_info" (string @-> size_t @-> ptr int @-> ptr int @-> ptr int @-> ptr int @-> returning (Raven_common.Helpers.bool_typ))
  let rimage_decode_frame = foreign "Rimage_decode_frame" (string @-> size_t @-> int @-> ptr int @-> ptr int @-> ptr double @-> returning (ptr uint8_t))
  let rpixels_free = foreign "Rpixels_free" (ptr uint8_t @-> returning (void))
  let rimage_encode_png = foreign "Rimage_encode_png" (ptr uint8_t @-> int @-> int @-> ptr size_t @-> returning (ptr uint8_t))
  let rimage_save_png = foreign "Rimage_save_png" (string @-> ptr uint8_t @-> int @-> int @-> returning (Raven_common.Helpers.bool_typ))
  let rtexture_is_ready = foreign "Rtexture_is_ready" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rtexture_wait = foreign "Rtexture_wait" (rid @-> returning (void))
  let rtexture_destroy = foreign "Rtexture_destroy" (rid @-> returning (void))
  let rtexture_is_valid = foreign "Rtexture_is_valid" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rtexture_get_size = foreign "Rtexture_get_size" (rid @-> ptr int @-> ptr int @-> returning (void))
  let rtexture_set_filter = foreign "Rtexture_set_filter" (rid @-> int @-> returning (void))
end

module Chunk3 (F : Ctypes.FOREIGN) = struct
  open F
  let ricon_get = foreign "Ricon_get" (string @-> returning (rid))
  let ricon_get_count = foreign "Ricon_get_count" (void @-> returning (int))
  let ricon_get_name = foreign "Ricon_get_name" (int @-> returning (string_opt))
end

module Functions (F : Ctypes.FOREIGN) = struct
  module Part1 = Chunk1(F)
  include Part1
  module Part2 = Chunk2(F)
  include Part2
  module Part3 = Chunk3(F)
  include Part3
end
