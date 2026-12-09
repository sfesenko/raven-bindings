(* Generated from the C headers by tools/bindgen (Raven 0.3): do not edit. *)
[@@@warning "-33"]

val is_initialized : unit -> bool

(** Returns: The library version, e.g. "0.1.0". *)
val get_version : unit -> string

(** Walks the whole heap of Raven and verifies its structure.
    Returns: R_FALSE when it is corrupted (a buffer overrun wrote over a block
    header). Slow: for tests and for hunting a bug. Thread-safe.
*)
val memory_check : unit -> bool

(** Returns to the OS the regions of the heap that hold nothing. Thread-safe. *)
val memory_trim : unit -> unit

(** Produces one frame: processes the pending OS events without
    waiting, runs the posted tasks and the timers, then lays out, paints and
    submits every window that changed. A window in which nothing changed is
    not drawn again, so the call is cheap when the UI is idle.
    Returns: R_FALSE once Rquit was called or the last window is closed.
*)
val draw_frame : unit -> bool

(** Same as Rdraw_frame, but first sleeps until there is something to
    do: an OS event, a posted task, a timer, an animation, a pending redraw.
    timeout_seconds Longest sleep. Negative sleeps without limit, 0
    does not sleep.
*)
val wait_frame : float -> bool

(** Makes Rdraw_frame and Rwait_frame return R_FALSE. Thread-safe. *)
val quit : int -> unit

(** Returns: The code given to Rquit, 0 when the last window was closed. *)
val get_exit_code : unit -> int

(** Returns: R_FALSE once Rquit was called or every window is closed. *)
val is_running : unit -> bool

(** Processes the pending OS events without producing a frame.
    Rdraw_frame does it already: only useful to keep the windows responsive
    during a long operation.
*)
val poll_events : unit -> unit

(** Sleeps until an OS event, a posted task, a timer or a pending
    redraw, and processes the OS events. Rwait_frame does it already.
    timeout_seconds Maximum wait. Negative waits without limit.
*)
val wait_events : float -> unit

(** Returns: Seconds between the last two frames. *)
val get_delta_time : unit -> float

(** Returns: Seconds elapsed since Rinit, from a monotonic clock. Thread-safe. *)
val get_time : unit -> float

(** Returns: R_TRUE between R_APP_DID_PAUSE and R_APP_WILL_RESUME: the application is in the background. *)
val is_app_paused : unit -> bool

(** Handles an RAppEvent as if the system had sent it: for tests,
    and for a host application (raven_host.h) that knows the lifecycle.
    UI thread.
*)
val inject_app_event : Types.App_event.t -> unit

(** Scale of the whole interface, on top of the one of the monitor
    (RInitDesc.ui_scale at start): every window is laid out again. 0.25 .. 4.
*)
val set_ui_scale : float -> unit

(** R_TRUE: every frame waits for the vertical synchronization of the
    screen (no tearing, no wasted frames); R_FALSE: as fast as possible
    (RInitDesc.disable_vsync at start). Takes effect at the next frame.
*)
val set_vsync : bool -> unit

val get_vsync : unit -> bool

val get_ui_scale : unit -> float

(** R_FALSE makes every change immediate: for users who ask for
    reduced motion (Raccessibility_set_reduce_motion), and for tests that
    read the state right after an input.
*)
val set_animations_enabled : bool -> unit

val get_animations_enabled : unit -> bool

(** Multiplies the speed of every animation. 1 is the default, 0.25 a slow motion. *)
val set_animation_speed : float -> unit

val get_animation_speed : unit -> float

(** When positive, each frame advances the animations by exactly this
    many seconds instead of the time really elapsed: frames rendered one by
    one for a video or a screenshot, deterministic tests. 0 follows the clock.
*)
val set_animation_time_step : float -> unit

(** Wakes Rwait_frame and Rwait_events from any thread. *)
val wake_up : unit -> unit

val get_worker_thread_count : unit -> int

val is_ui_thread : unit -> bool

(** Opens an address with the program the user has for it: a web
    page in the browser, a mailto: in the mail program, a file in its
    application. Returns at once. On iOS and Android the system opens it
    (a web page, a tel:, a mailto:; not a file: share it with Rshare_show),
    and Raven must be initialized and this be called on the UI thread.
    Returns: R_FALSE when the OS could not be asked (nothing tells whether
    a program then really opened it).
*)
val open_url : string -> bool

val clipboard_set_text : string -> unit

(** Copies one content in two formats: `html` for the programs that
    paste formatting (word processors, chat, mail) and `text` for the
    others (editors, terminals). Each program takes the format it prefers.
    Where the window system has no clipboard formats, or `html` is NULL,
    it is Rclipboard_set_text(text).
*)
val clipboard_set_html : string -> string option -> unit

(** Returns: The clipboard text, or "" when empty. Valid until the next call.
    On iOS a read that does not follow a paste of the user (the Paste of a
    menu, a button, Command-V) shows the system's question "Allow Paste?",
    and on Android 12+ the system says that the application pasted: read it
    when the user pastes, not to look at it. Android lets only the
    application in front read it.
*)
val clipboard_get_text : unit -> string

(** Returns: R_TRUE when the clipboard holds text, without reading it (no
    question of the system on iOS): to enable a Paste button.
*)
val clipboard_has_text : unit -> bool

(** Returns: R_TRUE when the clipboard holds this format (Rclipboard_set_data), or one Raven converts to it. *)
val clipboard_has_data : string -> bool

(** Returns: R_TRUE when the clipboard holds a picture Rclipboard_get_image can read. *)
val clipboard_has_image : unit -> bool

val error_to_string : Types.Error.t -> string

val severity_to_string : Types.Severity.t -> string
