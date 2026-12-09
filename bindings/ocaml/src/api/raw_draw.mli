(* Generated from the C headers by tools/bindgen (Raven 0.3): do not edit. *)
[@@@warning "-33"]

open Ctypes
open Raven_common.Types

val rcustom_set_paint_callback : rid -> r_paint_callback option -> unit ptr -> unit

(** Reports the desired size of the widget. Without it the widget asks for 0 x 0. *)
val rcustom_set_measure_callback : rid -> r_measure_callback option -> unit ptr -> unit

(** Filled rectangle with rounded corners (radius 0 = sharp). *)
val rdraw_rect : r_painter structure ptr -> x:float -> y:float -> width:float -> height:float -> radius:float -> r:float -> g:float -> b:float -> a:float -> unit

(** Soft shadow or glow: a rounded rectangle blurred by `blur` logical units.
    Offset the rectangle for a drop shadow, or draw it under a shape for a glow.
    Nonpositive width, height or blur draws nothing. Uses the same primitive as Border shadows.
*)
val rdraw_shadow : r_painter structure ptr -> x:float -> y:float -> width:float -> height:float -> radius:float -> blur:float -> r:float -> g:float -> b:float -> a:float -> unit

(** Outline of a rounded rectangle, drawn inside its bounds. *)
val rdraw_rect_outline : r_painter structure ptr -> x:float -> y:float -> width:float -> height:float -> radius:float -> thickness:float -> r:float -> g:float -> b:float -> a:float -> unit

val rdraw_circle : r_painter structure ptr -> center_x:float -> center_y:float -> radius:float -> r:float -> g:float -> b:float -> a:float -> unit

(** Anti-aliased line with round caps. *)
val rdraw_line : r_painter structure ptr -> x0:float -> y0:float -> x1:float -> y1:float -> thickness:float -> r:float -> g:float -> b:float -> a:float -> unit

(** Anti-aliased cubic Bezier curve from (x0, y0) to (x1, y1), pulled by two control points. *)
val rdraw_curve : r_painter structure ptr -> x0:float -> y0:float -> cx0:float -> cy0:float -> cx1:float -> cy1:float -> x1:float -> y1:float -> thickness:float -> r:float -> g:float -> b:float -> a:float -> unit

val rdraw_triangle : r_painter structure ptr -> x0:float -> y0:float -> x1:float -> y1:float -> x2:float -> y2:float -> r:float -> g:float -> b:float -> a:float -> unit

(** Texture stretched to a rectangle and multiplied by a tint color. *)
val rdraw_image : r_painter structure ptr -> rid -> x:float -> y:float -> width:float -> height:float -> r:float -> g:float -> b:float -> a:float -> unit

(** Draws UTF-8 text; (x, y) is the top-left corner of the first line.
    font R_INVALID_ID uses the theme font.
    size 0 uses R_METRIC_FONT_SIZE.
*)
val rdraw_text : r_painter structure ptr -> rid -> size:float -> x:float -> y:float -> string -> r:float -> g:float -> b:float -> a:float -> unit

(** Rounded rectangle of glass. It shows what was drawn before it,
    frosted and bent along its rim, under a tint: (r, g, b) is the color of
    the tint and `a` its strength (0 = clear glass, 1 = opaque color).
    Works with any theme. Needs a backend that implements glass (the Vulkan
    backend does).
*)
val rdraw_glass : r_painter structure ptr -> x:float -> y:float -> width:float -> height:float -> radius:float -> r:float -> g:float -> b:float -> a:float -> unit

(** Animates a value from the paint callback of a custom widget.
    Moves the spring toward `target` by the time elapsed since the last
    frame and returns its value. While it moves, the window keeps drawing
    frames by itself. The first call puts the spring on its target.

        static RSpring size;                                  (zeroed)
        float s = Rdraw_spring(painter, &size, hovered ? 1.0f : 0.0f, R_MOTION_BOUNCY);
        Rdraw_circle(painter, cx, cy, 20.0f + 8.0f * s, ...);
*)
val rdraw_spring : r_painter structure ptr -> r_spring structure ptr -> float -> int -> float

(** Pushes a spring away from its target (units per second): it bounces back. *)
val rspring_kick : r_spring structure ptr -> float -> unit

(** Puts a spring at rest on a value, without animation. *)
val rspring_set : r_spring structure ptr -> float -> unit

(** Restricts the following draws to a rectangle, intersected with the current one. *)
val rdraw_push_clip_rect : r_painter structure ptr -> x:float -> y:float -> width:float -> height:float -> unit

val rdraw_pop_clip_rect : r_painter structure ptr -> unit
