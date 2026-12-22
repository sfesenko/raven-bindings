open Ctypes

type scope = bool Atomic.t

type t = {
  pointer : Raw.Types.r_painter structure ptr;
  scope : scope;
}

(* An assertion, not a lock: checks compile away with [-noassert] and cost one
   atomic load otherwise, and only a painter that escaped its paint callback
   (or a wrong-thread use) can fail it. *)
let check painter =
  assert (Atomic.get painter.scope)

let of_raw painter =
  if Ctypes.is_null painter then invalid_arg "Painter: null painter";
  { pointer = painter; scope = Atomic.make true }

let close painter = Atomic.set painter.scope false

let with_painter pointer function_ =
  let painter = of_raw pointer in
  Fun.protect
    ~finally:(fun () -> close painter)
    (fun () -> function_ painter)

let components (color : Color.t) =
  (color.r, color.g, color.b, color.a)

let rect painter (rectangle : Rect.t) ~radius (color : Color.t) =
  check painter;
  let r, g, b, a = components color in
  Raw_draw.rdraw_rect painter.pointer
    ~x:rectangle.x ~y:rectangle.y ~width:rectangle.width ~height:rectangle.height
    ~radius ~r ~g ~b ~a

let rect_outline painter (rectangle : Rect.t) ~radius ~thickness
    (color : Color.t) =
  check painter;
  let r, g, b, a = components color in
  Raw_draw.rdraw_rect_outline painter.pointer
    ~x:rectangle.x ~y:rectangle.y ~width:rectangle.width ~height:rectangle.height
    ~radius ~thickness ~r ~g ~b ~a

let shadow painter (rectangle : Rect.t) ~radius ~blur (color : Color.t) =
  check painter;
  let r, g, b, a = components color in
  Raw_draw.rdraw_shadow painter.pointer
    ~x:rectangle.x ~y:rectangle.y ~width:rectangle.width ~height:rectangle.height
    ~radius ~blur ~r ~g ~b ~a

let glass painter (rectangle : Rect.t) ~radius (color : Color.t) =
  check painter;
  let r, g, b, a = components color in
  Raw_draw.rdraw_glass painter.pointer
    ~x:rectangle.x ~y:rectangle.y ~width:rectangle.width ~height:rectangle.height
    ~radius ~r ~g ~b ~a

let circle painter ~x ~y ~radius (color : Color.t) =
  check painter;
  let r, g, b, a = components color in
  Raw_draw.rdraw_circle painter.pointer ~center_x:x ~center_y:y ~radius ~r ~g ~b ~a

let line painter ~x0 ~y0 ~x1 ~y1 ~thickness (color : Color.t) =
  check painter;
  let r, g, b, a = components color in
  Raw_draw.rdraw_line painter.pointer ~x0 ~y0 ~x1 ~y1 ~thickness ~r ~g ~b ~a

let curve painter ~x0 ~y0 ~cx0 ~cy0 ~cx1 ~cy1 ~x1 ~y1 ~thickness
    (color : Color.t) =
  check painter;
  let r, g, b, a = components color in
  Raw_draw.rdraw_curve painter.pointer ~x0 ~y0 ~cx0 ~cy0 ~cx1 ~cy1 ~x1 ~y1
    ~thickness ~r ~g ~b ~a

let triangle painter ~x0 ~y0 ~x1 ~y1 ~x2 ~y2 (color : Color.t) =
  check painter;
  let r, g, b, a = components color in
  Raw_draw.rdraw_triangle painter.pointer ~x0 ~y0 ~x1 ~y1 ~x2 ~y2 ~r ~g ~b ~a

let image painter texture (rectangle : Rect.t) ~(tint : Color.t) =
  check painter;
  if Internal.is_valid_texture texture then begin
    let r, g, b, a = components tint in
    Raw_draw.rdraw_image painter.pointer (Internal.texture_to_rid texture)
      ~x:rectangle.x ~y:rectangle.y ~width:rectangle.width ~height:rectangle.height
      ~r ~g ~b ~a
  end

let text painter font ~size ~x ~y value (color : Color.t) =
  check painter;
  match font with
  | Some font when not (Internal.is_valid_font font) -> ()
  | _ ->
      let r, g, b, a = components color in
      let font_id =
        match font with
        | Some font -> Internal.font_to_rid font
        | None -> Raven_common.Types.r_invalid_id
      in
      Raw_draw.rdraw_text painter.pointer font_id ~size ~x ~y value ~r ~g ~b ~a

let push_clip painter (rectangle : Rect.t) =
  check painter;
  Raw_draw.rdraw_push_clip_rect painter.pointer
    ~x:rectangle.x ~y:rectangle.y ~width:rectangle.width ~height:rectangle.height

let pop_clip painter =
  check painter;
  Raw_draw.rdraw_pop_clip_rect painter.pointer

module Custom = struct
  type paint_handler = t -> width:float -> height:float -> unit
  type measure_handler = unit -> float * float

  type Event_registry.handler +=
    | Paint_handler of paint_handler
    | Measure_handler of measure_handler

  type Event_registry.callback +=
    | Paint_callback of Raw.Types.r_paint_callback
    | Measure_callback of Raw.Types.r_measure_callback

  let paint_event :
      (paint_handler, Raw.Types.r_paint_callback) Event_registry.event =
    Event_registry.event ~name:"custom.paint"
      ~pack_handler:(fun handler -> Paint_handler handler)
      ~unpack_handler:(function Paint_handler handler -> Some handler | _ -> None)
      ~pack_callback:(fun callback -> Paint_callback callback)
      ~unpack_callback:(function
        | Paint_callback callback -> Some callback
        | _ -> None)

  let measure_event :
      (measure_handler, Raw.Types.r_measure_callback) Event_registry.event =
    Event_registry.event ~name:"custom.measure"
      ~pack_handler:(fun handler -> Measure_handler handler)
      ~unpack_handler:(function
        | Measure_handler handler -> Some handler
        | _ -> None)
      ~pack_callback:(fun callback -> Measure_callback callback)
      ~unpack_callback:(function
        | Measure_callback callback -> Some callback
        | _ -> None)

  let on_paint widget handler =
    if not (Raw_core.ris_ui_thread ()) then
      invalid_arg "Events: subscribe on the UI thread after Core.init";
    if not (Internal.is_valid_widget widget) then
      Subscription.create (fun () -> ())
    else
    Event_registry.rebind ~widget_type:Types.Widget_type.Custom
      (Event_registry.widget_key (Internal.widget_to_rid widget) paint_event)
      ~make_callback:(fun slot ->
        fun _widget painter width height _user ->
          Event_registry.with_active slot (fun () ->
              match Event_registry.get slot with
              | None -> ()
              | Some handler ->
                  Raven_common.Helpers.protect "custom paint" (fun () ->
                      with_painter painter (fun painter ->
                          handler painter ~width ~height))))
      ~install:(fun callback ->
        Raw_draw.rcustom_set_paint_callback
          (Internal.widget_to_rid widget)
          (Some callback) Ctypes.null)
      handler

  let on_measure widget handler =
    if not (Raw_core.ris_ui_thread ()) then
      invalid_arg "Events: subscribe on the UI thread after Core.init";
    if not (Internal.is_valid_widget widget) then
      Subscription.create (fun () -> ())
    else
    Event_registry.rebind ~widget_type:Types.Widget_type.Custom
      (Event_registry.widget_key (Internal.widget_to_rid widget) measure_event)
      ~make_callback:(fun slot ->
        let last_width = ref 0.0 in
        let last_height = ref 0.0 in
        fun _widget width height _user ->
          Event_registry.with_active slot (fun () ->
              match Event_registry.get slot with
              | None ->
                  width <-@ 0.0;
                  height <-@ 0.0
              | Some handler ->
                  (* A handler that raises keeps the last size instead of
                     collapsing the widget to 0 x 0. *)
                  width <-@ !last_width;
                  height <-@ !last_height;
                  Raven_common.Helpers.protect "custom measure" (fun () ->
                      let measured_width, measured_height = handler () in
                      last_width := measured_width;
                      last_height := measured_height;
                      width <-@ measured_width;
                      height <-@ measured_height)))
      ~install:(fun callback ->
        Raw_draw.rcustom_set_measure_callback
          (Internal.widget_to_rid widget)
          (Some callback) Ctypes.null)
      handler
end
