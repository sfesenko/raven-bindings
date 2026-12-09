(* Generated from the C headers by tools/bindgen (Raven 0.3): do not edit. *)
[@@@warning "-33"]

open Ctypes
open Raven_common.Types

(* The C calls, with the C shape: the public values below wrap them. *)
module Raw = struct
  let rcustom_set_paint_callback = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rcustom_set_paint_callback" (rid @-> r_paint_callback @-> ptr void @-> returning (void))
  let rcustom_set_measure_callback = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rcustom_set_measure_callback" (rid @-> r_measure_callback @-> ptr void @-> returning (void))
  let rdraw_rect = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rdraw_rect" (ptr r_painter @-> float @-> float @-> float @-> float @-> float @-> float @-> float @-> float @-> float @-> returning (void))
  let rdraw_shadow = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rdraw_shadow" (ptr r_painter @-> float @-> float @-> float @-> float @-> float @-> float @-> float @-> float @-> float @-> float @-> returning (void))
  let rdraw_rect_outline = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rdraw_rect_outline" (ptr r_painter @-> float @-> float @-> float @-> float @-> float @-> float @-> float @-> float @-> float @-> float @-> returning (void))
  let rdraw_circle = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rdraw_circle" (ptr r_painter @-> float @-> float @-> float @-> float @-> float @-> float @-> float @-> returning (void))
  let rdraw_line = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rdraw_line" (ptr r_painter @-> float @-> float @-> float @-> float @-> float @-> float @-> float @-> float @-> float @-> returning (void))
  let rdraw_curve = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rdraw_curve" (ptr r_painter @-> float @-> float @-> float @-> float @-> float @-> float @-> float @-> float @-> float @-> float @-> float @-> float @-> float @-> returning (void))
  let rdraw_triangle = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rdraw_triangle" (ptr r_painter @-> float @-> float @-> float @-> float @-> float @-> float @-> float @-> float @-> float @-> float @-> returning (void))
  let rdraw_image = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rdraw_image" (ptr r_painter @-> rid @-> float @-> float @-> float @-> float @-> float @-> float @-> float @-> float @-> returning (void))
  let rdraw_text = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rdraw_text" (ptr r_painter @-> rid @-> float @-> float @-> float @-> string @-> float @-> float @-> float @-> float @-> returning (void))
  let rdraw_glass = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rdraw_glass" (ptr r_painter @-> float @-> float @-> float @-> float @-> float @-> float @-> float @-> float @-> float @-> returning (void))
  let rdraw_spring = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rdraw_spring" (ptr r_painter @-> ptr r_spring @-> float @-> int @-> returning (float))
  let rspring_kick = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rspring_kick" (ptr r_spring @-> float @-> returning (void))
  let rspring_set = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rspring_set" (ptr r_spring @-> float @-> returning (void))
  let rdraw_push_clip_rect = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rdraw_push_clip_rect" (ptr r_painter @-> float @-> float @-> float @-> float @-> returning (void))
  let rdraw_pop_clip_rect = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rdraw_pop_clip_rect" (ptr r_painter @-> returning (void))
end

include Raw

let rdraw_rect painter ~x ~y ~width ~height ~radius ~r ~g ~b ~a =
  Raw.rdraw_rect painter x y width height radius r g b a

let rdraw_shadow painter ~x ~y ~width ~height ~radius ~blur ~r ~g ~b ~a =
  Raw.rdraw_shadow painter x y width height radius blur r g b a

let rdraw_rect_outline painter ~x ~y ~width ~height ~radius ~thickness ~r ~g ~b ~a =
  Raw.rdraw_rect_outline painter x y width height radius thickness r g b a

let rdraw_circle painter ~center_x ~center_y ~radius ~r ~g ~b ~a =
  Raw.rdraw_circle painter center_x center_y radius r g b a

let rdraw_line painter ~x0 ~y0 ~x1 ~y1 ~thickness ~r ~g ~b ~a =
  Raw.rdraw_line painter x0 y0 x1 y1 thickness r g b a

let rdraw_curve painter ~x0 ~y0 ~cx0 ~cy0 ~cx1 ~cy1 ~x1 ~y1 ~thickness ~r ~g ~b ~a =
  Raw.rdraw_curve painter x0 y0 cx0 cy0 cx1 cy1 x1 y1 thickness r g b a

let rdraw_triangle painter ~x0 ~y0 ~x1 ~y1 ~x2 ~y2 ~r ~g ~b ~a =
  Raw.rdraw_triangle painter x0 y0 x1 y1 x2 y2 r g b a

let rdraw_image painter texture ~x ~y ~width ~height ~r ~g ~b ~a =
  Raw.rdraw_image painter texture x y width height r g b a

let rdraw_text painter font ~size ~x ~y text ~r ~g ~b ~a =
  Raw.rdraw_text painter font size x y text r g b a

let rdraw_glass painter ~x ~y ~width ~height ~radius ~r ~g ~b ~a =
  Raw.rdraw_glass painter x y width height radius r g b a

let rdraw_push_clip_rect painter ~x ~y ~width ~height =
  Raw.rdraw_push_clip_rect painter x y width height
