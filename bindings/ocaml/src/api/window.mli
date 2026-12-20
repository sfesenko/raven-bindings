(** Windows. *)

include module type of Window_generated

(** [create title ~width ~height ?flags] opens a window. [flags] defaults to
    [Types.Window_flags.default]. *)
val create :
  ?flags:Types.Window_flags.t -> string -> width:int -> height:int ->
  (Types.window, Error.t) result

(** Builds the window an XML text or file describes. *)
val create_from_xml : string -> (Types.window, Error.t) result
val create_from_xml_file : string -> (Types.window, Error.t) result

(** The size of the window, in logical pixels. *)
val size : Types.window -> int * int

(** Destroys the content of the window; the window shows nothing. *)
val clear_content : Types.window -> unit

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

(** What the last frame of the window cost. *)
val frame_stats : Types.window -> frame_stats

(** [dispose window] is [destroy window], for symmetry with the other owning
    handles. Calling it twice is safe. *)
val dispose : Types.window -> unit
