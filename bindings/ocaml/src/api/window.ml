open Ctypes

include Window_generated

let register_window rid =
  let window = Internal.window_of_rid rid in
  Internal.install_window_close_hook window;
  window

let create ?(flags = Types.Window_flags.default) title ~width ~height =
  let rid =
    Raw_window.rwindow_create title ~width ~height
      ~flags:(Types.Window_flags.to_int flags)
  in
  if Internal.is_valid_rid rid then Ok (register_window rid)
  else Error (Error.last_or "Window.create")

let create_from_xml xml =
  let rid = Raw_xml.rwindow_create_from_xml xml in
  if Internal.is_valid_rid rid then Ok (register_window rid)
  else Error (Error.last_or "Window.create_from_xml")

let create_from_xml_file path =
  let rid = Raw_xml.rwindow_create_from_xml_file path in
  if Internal.is_valid_rid rid then Ok (register_window rid)
  else Error (Error.last_or "Window.create_from_xml_file")

let size window =
  get_size window

let clear_content window =
  Internal.clear_window_content window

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
