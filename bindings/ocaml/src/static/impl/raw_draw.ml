(* Generated from the C headers by tools/bindgen: do not edit. *)

module Raw = struct
  module Impl = Raven_static_desc.Raven_static_draw_desc.Functions (Raven_static_draw_bindings)
  include Impl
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
