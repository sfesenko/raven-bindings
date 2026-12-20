open Ctypes

include Window_generated

let create ?(flags = Types.Window_flags.default) title ~width ~height =
  let rid =
    Raw_window.rwindow_create title ~width ~height
      ~flags:(Types.Window_flags.to_int flags)
  in
  if Internal.is_valid_rid rid then Ok (Internal.window_of_rid rid)
  else Error (Error.last_or "Window.create")

let create_from_xml xml =
  let rid = Raw_xml.rwindow_create_from_xml xml in
  if Internal.is_valid_rid rid then Ok (Internal.window_of_rid rid)
  else Error (Error.last_or "Window.create_from_xml")

let create_from_xml_file path =
  let rid = Raw_xml.rwindow_create_from_xml_file path in
  if Internal.is_valid_rid rid then Ok (Internal.window_of_rid rid)
  else Error (Error.last_or "Window.create_from_xml_file")

let size window =
  get_size window

(* Native window/content replacement destroys widgets. Collect the subtree
   before the call so every destroyed handle is marked inert client-side and
   its event entries are forgotten by key. *)
let rec collect_widget_tree widget =
  let count = Widget.get_child_count widget in
  let rec children index acc =
    if index >= count then acc
    else
      match Widget.get_child widget index with
      | None -> children (index + 1) acc
      | Some child -> children (index + 1) (collect_widget_tree child @ acc)
  in
  widget :: children 0 []

let forget_widget_tree widgets =
  List.iter Internal.after_widget_destroy widgets

let destroy window =
  if Internal.is_valid_window window then begin
    let content =
      match get_content window with
      | Some widget -> collect_widget_tree widget
      | None -> []
    in
    Raw_window.rwindow_destroy (Internal.window_raw_rid window);
    Internal.after_window_destroy window;
    forget_widget_tree content
  end

let set_content ~window ~widget =
  if Internal.is_valid_window window && Internal.is_valid_widget widget then begin
    let previous =
      match get_content window with
      | Some old when not (Widget.equal old widget) -> collect_widget_tree old
      | _ -> []
    in
    Raw_window.rwindow_set_content
      ~window:(Internal.window_raw_rid window)
      ~widget:(Internal.widget_raw_rid widget);
    forget_widget_tree previous
  end

let clear_content window =
  if Internal.is_valid_window window then begin
    let previous =
      match get_content window with
      | Some widget -> collect_widget_tree widget
      | None -> []
    in
    Raw_window.rwindow_set_content
      ~window:(Internal.window_to_rid window)
      ~widget:Raven_common.Types.r_invalid_id;
    forget_widget_tree previous
  end

(** Alias of [destroy], returning [unit]; safe to call more than once. *)
let dispose window = destroy window

type frame_stats = {
  layout_ms : float;
  paint_ms : float;
  render_ms : float;
  widget_count : int;
  instance_count : int;
  draw_call_count : int;
  backdrop_count : int;
  paint_job_count : int;
  frame_index : int;
}

let frame_stats window =
  if not (Internal.is_valid_window window) then
    { layout_ms = 0.0; paint_ms = 0.0; render_ms = 0.0;
      widget_count = 0; instance_count = 0; draw_call_count = 0;
      backdrop_count = 0; paint_job_count = 0; frame_index = 0 }
  else
    let stats =
      Raw_core.rwindow_get_frame_stats (Internal.window_to_rid window)
    in
    let open Raven_common.Types in
    {
      layout_ms = getf stats r_frame_stats_layout_ms;
      paint_ms = getf stats r_frame_stats_paint_ms;
      render_ms = getf stats r_frame_stats_render_ms;
      widget_count = Unsigned.UInt32.to_int (getf stats r_frame_stats_widget_count);
      instance_count = Unsigned.UInt32.to_int (getf stats r_frame_stats_instance_count);
      draw_call_count = Unsigned.UInt32.to_int (getf stats r_frame_stats_draw_call_count);
      backdrop_count = Unsigned.UInt32.to_int (getf stats r_frame_stats_backdrop_count);
      paint_job_count = Unsigned.UInt32.to_int (getf stats r_frame_stats_paint_job_count);
      frame_index = Unsigned.UInt64.to_int (getf stats r_frame_stats_frame_index);
    }
