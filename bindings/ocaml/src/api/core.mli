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
    the one Raven recorded, or a synthetic one. Handles from an earlier
    session are stale; do not use them after another [init]. *)
val init : ?desc:init_desc -> unit -> (unit, Error.t) result

(** Destroys every window, widget and resource and releases the backend.

    Must run on the UI thread when Raven is initialized. Raises
    [Invalid_argument] when called off the UI thread after init; calls
    before [Core.init] only clear the binding state. Handles obtained in the
    session are invalid afterwards; Raven restarts its id pools on the next
    [init], so an old handle may even compare equal to a new one. *)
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

(** The animation time step last set through [Core.set_animation_time_step]
    (the binding mirrors the clamped non-negative value; the C API has no
    getter). *)
val get_animation_time_step : unit -> float

(** [timer_start seconds ~repeating handler] creates a timer whose handler
    the binding keeps alive while the timer may fire. A one-shot handler is
    released on the next [timer_start], on [timer_stop] of that timer while
    it is not running, or at shutdown. A running callback is never freed
    under itself: if it stops or reschedules its timer, releasing its entry
    is deferred to the next [timer_start] or shutdown, not done immediately
    by a self [timer_stop]. The interval must be a non-negative number that
    is not [NaN]; an invalid interval returns [Error_invalid_value] without
    reaching C or clearing Raven's last error. Other failures report Raven's
    error. Must run on the UI thread after [Core.init]. *)
val timer_start :
  float -> repeating:bool -> (unit -> unit) -> (Types.timer, Error.t) result

(** Stops and removes a timer. A stale handle (already stopped, or a one-shot
    timer that has fired) is inert, even off-thread. A live timer must be
    stopped on the UI thread after [Core.init]; a call from another thread or
    before init raises [Invalid_argument] without touching Raven. *)
val timer_stop : Types.timer -> unit

(** [dispose_timer timer] is [timer_stop timer]. *)
val dispose_timer : Types.timer -> unit
