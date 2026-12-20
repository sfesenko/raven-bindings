(** The immediate-mode painter handed to a custom widget. A [t] is valid only
    while the paint callback runs; do not store it or use it from another
    thread. Escaping the callback is caught by a debug assertion on every
    public operation (compiled out with [-noassert]). The spring primitive
    ([Rdraw_spring]) needs a Spring handle and is not wrapped. *)

type t

val rect : t -> Rect.t -> radius:float -> Color.t -> unit
val rect_outline : t -> Rect.t -> radius:float -> thickness:float -> Color.t -> unit
val shadow : t -> Rect.t -> radius:float -> blur:float -> Color.t -> unit
val glass : t -> Rect.t -> radius:float -> Color.t -> unit
val circle : t -> x:float -> y:float -> radius:float -> Color.t -> unit

val line :
  t -> x0:float -> y0:float -> x1:float -> y1:float -> thickness:float ->
  Color.t -> unit

val curve :
  t ->
  x0:float -> y0:float -> cx0:float -> cy0:float ->
  cx1:float -> cy1:float -> x1:float -> y1:float ->
  thickness:float -> Color.t -> unit

val triangle :
  t -> x0:float -> y0:float -> x1:float -> y1:float -> x2:float -> y2:float ->
  Color.t -> unit

val image : t -> Types.texture -> Rect.t -> tint:Color.t -> unit

val text :
  t -> Types.font option -> size:float -> x:float -> y:float -> string ->
  Color.t -> unit

val push_clip : t -> Rect.t -> unit
val pop_clip : t -> unit

(** The callbacks of a [Widget_type.Custom] widget. A live widget of another
    type raises [Invalid_argument]. *)
module Custom : sig
  val on_paint :
    Types.widget ->
    (t -> width:float -> height:float -> unit) ->
    Subscription.t

  val on_measure :
    Types.widget -> (unit -> float * float) -> Subscription.t
end
