(* Generated from the C headers by tools/bindgen: do not edit. *)

open Ctypes

module Raw = struct
  module Impl = Raven_static_desc.Raven_static_resources_desc.Functions (Raven_static_resources_bindings)
  include Impl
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
