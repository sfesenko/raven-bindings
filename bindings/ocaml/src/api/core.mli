(** The library itself: start-up, the frame loop and timers. *)

include module type of Core_generated

(** The settings of [init]. A record rather than the C structure, so that an
    application never handles a pointer. *)
type init_desc = {
  app_name : string;
  backend : Types.Backend.t;
  worker_threads : int;
  disable_render_thread : bool;
  disable_vsync : bool;
  enable_validation : bool;
  headless : bool;
  ui_scale : float;
}

(** The settings of [Rinit], with behind-the-scenes defaults. *)
val default_init_desc : init_desc

(** Starts Raven. Returns [Error] when Raven refuses to start; the error is
    the one Raven recorded, or a synthetic one. *)
val init : ?desc:init_desc -> unit -> (unit, Error.t) result

(** Destroys every window, widget and resource and releases the backend.

    Must run on the UI thread when Raven is initialized; raises
    [Invalid_argument] otherwise. Calls before [Core.init] only clear the
    binding state. *)
val shutdown : unit -> unit

type memory_stats = {
  used_bytes : int64;
  peak_bytes : int64;
  reserved_bytes : int64;
  allocation_count : int64;
  total_allocations : int64;
}

(** What the library holds right now. Counters are 64-bit: byte totals can
    exceed 2^31 on large heaps. *)
val memory_stats : unit -> memory_stats

(** [timer_start seconds ~repeating handler] creates a timer whose handler
    the binding keeps alive while the timer may fire. A one-shot handler is
    pruned when the next timer starts or when [timer_stop] is called. The
    interval must be a non-negative number that is not [NaN]; an invalid
    interval is reported as [Error] without reaching C. *)
val timer_start :
  float -> repeating:bool -> (unit -> unit) -> (Types.timer, Error.t) result

(** Stops and removes a timer. *)
val timer_stop : Types.timer -> unit
