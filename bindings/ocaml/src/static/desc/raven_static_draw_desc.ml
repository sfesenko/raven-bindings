(* Generated from the C headers by tools/bindgen (Raven 0.3): do not edit. *)
[@@@warning "-33"]

open Ctypes
open Raven_common.Types

module Chunk1 (F : Ctypes.FOREIGN) = struct
  open F
  let rcustom_set_paint_callback = foreign "Rcustom_set_paint_callback" (rid @-> r_paint_callback @-> ptr void @-> returning (void))
  let rcustom_set_measure_callback = foreign "Rcustom_set_measure_callback" (rid @-> r_measure_callback @-> ptr void @-> returning (void))
  let rdraw_rect = foreign "Rdraw_rect" (ptr r_painter @-> float @-> float @-> float @-> float @-> float @-> float @-> float @-> float @-> float @-> returning (void))
  let rdraw_shadow = foreign "Rdraw_shadow" (ptr r_painter @-> float @-> float @-> float @-> float @-> float @-> float @-> float @-> float @-> float @-> float @-> returning (void))
  let rdraw_rect_outline = foreign "Rdraw_rect_outline" (ptr r_painter @-> float @-> float @-> float @-> float @-> float @-> float @-> float @-> float @-> float @-> float @-> returning (void))
  let rdraw_circle = foreign "Rdraw_circle" (ptr r_painter @-> float @-> float @-> float @-> float @-> float @-> float @-> float @-> returning (void))
  let rdraw_line = foreign "Rdraw_line" (ptr r_painter @-> float @-> float @-> float @-> float @-> float @-> float @-> float @-> float @-> float @-> returning (void))
  let rdraw_curve = foreign "Rdraw_curve" (ptr r_painter @-> float @-> float @-> float @-> float @-> float @-> float @-> float @-> float @-> float @-> float @-> float @-> float @-> float @-> returning (void))
  let rdraw_triangle = foreign "Rdraw_triangle" (ptr r_painter @-> float @-> float @-> float @-> float @-> float @-> float @-> float @-> float @-> float @-> float @-> returning (void))
  let rdraw_image = foreign "Rdraw_image" (ptr r_painter @-> rid @-> float @-> float @-> float @-> float @-> float @-> float @-> float @-> float @-> returning (void))
  let rdraw_text = foreign "Rdraw_text" (ptr r_painter @-> rid @-> float @-> float @-> float @-> string @-> float @-> float @-> float @-> float @-> returning (void))
  let rdraw_glass = foreign "Rdraw_glass" (ptr r_painter @-> float @-> float @-> float @-> float @-> float @-> float @-> float @-> float @-> float @-> returning (void))
  let rdraw_spring = foreign "Rdraw_spring" (ptr r_painter @-> ptr r_spring @-> float @-> int @-> returning (float))
  let rspring_kick = foreign "Rspring_kick" (ptr r_spring @-> float @-> returning (void))
  let rspring_set = foreign "Rspring_set" (ptr r_spring @-> float @-> returning (void))
  let rdraw_push_clip_rect = foreign "Rdraw_push_clip_rect" (ptr r_painter @-> float @-> float @-> float @-> float @-> returning (void))
end

module Chunk2 (F : Ctypes.FOREIGN) = struct
  open F
  let rdraw_pop_clip_rect = foreign "Rdraw_pop_clip_rect" (ptr r_painter @-> returning (void))
end

module Functions (F : Ctypes.FOREIGN) = struct
  module Part1 = Chunk1(F)
  include Part1
  module Part2 = Chunk2(F)
  include Part2
end
