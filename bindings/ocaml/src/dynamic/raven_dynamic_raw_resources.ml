(* Generated from the C headers by tools/bindgen (Raven 0.3): do not edit. *)
[@@@warning "-33"]

open Ctypes
open Raven_common.Types

(* The C calls, with the C shape: the public values below wrap them. *)
module Raw = struct
  let rfont_create = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rfont_create" (string @-> size_t @-> returning (rid))
  let rfont_create_from_file = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rfont_create_from_file" (string @-> returning (rid))
  let rfont_destroy = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rfont_destroy" (rid @-> returning (void))
  let rfont_is_valid = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rfont_is_valid" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rfont_get_default = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rfont_get_default" (void @-> returning (rid))
  let rfont_get_monospace = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rfont_get_monospace" (void @-> returning (rid))
  let rfont_set_fallback = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rfont_set_fallback" (rid @-> rid @-> returning (void))
  let rfont_set_variant = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rfont_set_variant" (rid @-> int @-> rid @-> returning (void))
  let rfont_get_variant = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rfont_get_variant" (rid @-> int @-> returning (rid))
  let rfont_measure_text = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rfont_measure_text" (rid @-> float @-> string @-> ptr float @-> ptr float @-> returning (void))
  let rtexture_create = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtexture_create" (string @-> size_t @-> returning (rid))
  let rtexture_create_async = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtexture_create_async" (string @-> size_t @-> returning (rid))
  let rtexture_create_from_svg = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtexture_create_from_svg" (string @-> size_t @-> float @-> returning (rid))
  let rtexture_uses_current_color = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtexture_uses_current_color" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rtexture_get_density = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtexture_get_density" (rid @-> returning (float))
  let rtexture_create_from_file = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtexture_create_from_file" (string @-> returning (rid))
  let rtexture_create_from_file_async = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtexture_create_from_file_async" (string @-> returning (rid))
  let rtexture_create_from_url_async = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtexture_create_from_url_async" (string @-> returning (rid))
  let rtexture_create_from_pixels = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtexture_create_from_pixels" (ptr uint8_t @-> int @-> int @-> returning (rid))
  let rtexture_update = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtexture_update" (rid @-> ptr uint8_t @-> int @-> int @-> returning (void))
  let rimage_decode = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rimage_decode" (string @-> size_t @-> ptr int @-> ptr int @-> returning (ptr uint8_t))
  let rimage_decode_info = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rimage_decode_info" (string @-> size_t @-> ptr int @-> ptr int @-> ptr int @-> ptr int @-> returning (Raven_common.Helpers.bool_typ))
  let rimage_decode_frame = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rimage_decode_frame" (string @-> size_t @-> int @-> ptr int @-> ptr int @-> ptr double @-> returning (ptr uint8_t))
  let rpixels_free = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rpixels_free" (ptr uint8_t @-> returning (void))
  let rimage_encode_png = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rimage_encode_png" (ptr uint8_t @-> int @-> int @-> ptr size_t @-> returning (ptr uint8_t))
  let rimage_save_png = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rimage_save_png" (string @-> ptr uint8_t @-> int @-> int @-> returning (Raven_common.Helpers.bool_typ))
  let rtexture_is_ready = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtexture_is_ready" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rtexture_wait = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtexture_wait" (rid @-> returning (void))
  let rtexture_destroy = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtexture_destroy" (rid @-> returning (void))
  let rtexture_is_valid = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtexture_is_valid" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rtexture_get_size = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtexture_get_size" (rid @-> ptr int @-> ptr int @-> returning (void))
  let rtexture_set_filter = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtexture_set_filter" (rid @-> int @-> returning (void))
  let ricon_get = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Ricon_get" (string @-> returning (rid))
  let ricon_get_count = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Ricon_get_count" (void @-> returning (int))
  let ricon_get_name = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Ricon_get_name" (int @-> returning (string_opt))
end

include Raw

let rfont_create data =
  Raw.rfont_create data (Unsigned.Size_t.of_int (String.length data))

let rfont_set_fallback ~font ~fallback =
  Raw.rfont_set_fallback font fallback

let rfont_measure_text font size text =
  let width_out = allocate float (0.0) in
  let height_out = allocate float (0.0) in
  Raw.rfont_measure_text font size text width_out height_out;
  (!@width_out, !@height_out)

let rtexture_create data =
  Raw.rtexture_create data (Unsigned.Size_t.of_int (String.length data))

let rtexture_create_async data =
  Raw.rtexture_create_async data (Unsigned.Size_t.of_int (String.length data))

let rtexture_create_from_svg svg scale =
  Raw.rtexture_create_from_svg svg (Unsigned.Size_t.of_int (String.length svg)) scale

let rtexture_create_from_pixels rgba ~width ~height =
  Raw.rtexture_create_from_pixels rgba width height

let rtexture_update texture rgba ~width ~height =
  Raw.rtexture_update texture rgba width height

let rimage_decode data =
  let width_out = allocate int (0) in
  let height_out = allocate int (0) in
  let result = Raw.rimage_decode data (Unsigned.Size_t.of_int (String.length data)) width_out height_out in
  (result, !@width_out, !@height_out)

let rimage_decode_info data =
  let width_out = allocate int (0) in
  let height_out = allocate int (0) in
  let frame_count_out = allocate int (0) in
  let loop_count_out = allocate int (0) in
  let result = Raw.rimage_decode_info data (Unsigned.Size_t.of_int (String.length data)) width_out height_out frame_count_out loop_count_out in
  (result, !@width_out, !@height_out, !@frame_count_out, !@loop_count_out)

let rimage_decode_frame data frame =
  let width_out = allocate int (0) in
  let height_out = allocate int (0) in
  let delay_out = allocate double (0.0) in
  let result = Raw.rimage_decode_frame data (Unsigned.Size_t.of_int (String.length data)) frame width_out height_out delay_out in
  (result, !@width_out, !@height_out, !@delay_out)

let rimage_encode_png rgba ~width ~height =
  let size_out = allocate size_t (Unsigned.Size_t.of_int 0) in
  let result = Raw.rimage_encode_png rgba width height size_out in
  (result, !@size_out)

let rimage_save_png path rgba ~width ~height =
  Raw.rimage_save_png path rgba width height

let rtexture_get_size texture =
  let width_out = allocate int (0) in
  let height_out = allocate int (0) in
  Raw.rtexture_get_size texture width_out height_out;
  (!@width_out, !@height_out)
