(* Generated from the C headers by tools/bindgen (Raven 0.3): do not edit. *)
[@@@warning "-33"]

open Ctypes
open Raven_common.Types

(** Starts the library with default settings on the given backend.
    The calling thread becomes the UI thread.
    Returns: R_TRUE on success. On failure, see Rerror_get_last.
*)
val rinit : int -> bool

(** Starts the library with explicit settings.
    desc Settings, or NULL for the defaults.
*)
val rinit_ex : r_init_desc structure ptr -> bool

(** Destroys every window, widget and resource, stops the worker and
    render threads and releases the backend.
*)
val rshutdown : unit -> unit

val ris_initialized : unit -> bool

(** Returns: The library version, e.g. "0.1.0". *)
val rget_version : unit -> string

(** Replaces the allocator of Raven with the functions of the
    application (an engine allocator, a tracker...). NULL selects the
    allocator of Raven again. Must be called before Rinit, and before any
    other function that allocates. The functions are called from several
    threads; alloc must return memory aligned for any type (16 bytes).
*)
val rset_allocator : r_allocator structure ptr -> unit

(** Returns: An allocator that forwards to malloc, realloc and free of the C
    runtime: Rset_allocator(Rallocator_get_system()) is how memory tools
    that follow malloc (Valgrind, heap profilers) see the blocks of Raven.
    The environment variable RAVEN_ALLOCATOR=system does the same without
    recompiling, and it is the default in a build with AddressSanitizer.
*)
val rallocator_get_system : unit -> r_allocator structure ptr

(** Memory from the allocator of Raven (or from the one given to
    Rset_allocator), for the application: custom widgets, pixel buffers.
    Aligned on 16 bytes. Never returns NULL: running out of memory is a
    fatal error. Thread-safe.
*)
val rmemory_alloc : Unsigned.size_t -> unit ptr

(** Resizes a block, keeping its content. A NULL block is allocated. Thread-safe. *)
val rmemory_realloc : unit ptr -> Unsigned.size_t -> unit ptr

(** Frees a block. NULL is ignored. Thread-safe.

    The [char ptr] results ([rfile_read], [rclipboard_get_data],
    [rpdf_document_save_memory], [rdiff_unified], [rmermaid_view_to_svg]...)
    reach it through [Ctypes.to_voidp]. A text that may be NULL is a
    [string option] instead, and needs no free.
*)
val rmemory_free : unit ptr -> unit

(** What the library holds right now. Thread-safe. *)
val rmemory_get_stats : unit -> r_memory_stats structure

(** Walks the whole heap of Raven and verifies its structure.
    Returns: R_FALSE when it is corrupted (a buffer overrun wrote over a block
    header). Slow: for tests and for hunting a bug. Thread-safe.
*)
val rmemory_check : unit -> bool

(** Returns to the OS the regions of the heap that hold nothing. Thread-safe. *)
val rmemory_trim : unit -> unit

(** Produces one frame: processes the pending OS events without
    waiting, runs the posted tasks and the timers, then lays out, paints and
    submits every window that changed. A window in which nothing changed is
    not drawn again, so the call is cheap when the UI is idle.
    Returns: R_FALSE once Rquit was called or the last window is closed.
*)
val rdraw_frame : unit -> bool

(** Same as Rdraw_frame, but first sleeps until there is something to
    do: an OS event, a posted task, a timer, an animation, a pending redraw.
    timeout_seconds Longest sleep. Negative sleeps without limit, 0
    does not sleep.
*)
val rwait_frame : float -> bool

(** Makes Rdraw_frame and Rwait_frame return R_FALSE. Thread-safe. *)
val rquit : int -> unit

(** Returns: The code given to Rquit, 0 when the last window was closed. *)
val rget_exit_code : unit -> int

(** Returns: R_FALSE once Rquit was called or every window is closed. *)
val ris_running : unit -> bool

(** Processes the pending OS events without producing a frame.
    Rdraw_frame does it already: only useful to keep the windows responsive
    during a long operation.
*)
val rpoll_events : unit -> unit

(** Sleeps until an OS event, a posted task, a timer or a pending
    redraw, and processes the OS events. Rwait_frame does it already.
    timeout_seconds Maximum wait. Negative waits without limit.
*)
val rwait_events : float -> unit

(** Not retained: keep the closure reachable, and wrap it in
    [Raven.Raw.Helpers.protect] so that an exception does not unwind into C.
*)
val rset_frame_callback : r_frame_callback option -> unit ptr -> unit

(** Returns: Seconds between the last two frames. *)
val rget_delta_time : unit -> float

(** Returns: Seconds elapsed since Rinit, from a monotonic clock. Thread-safe. *)
val rget_time : unit -> float

(** Not retained: keep the closure reachable, and wrap it in
    [Raven.Raw.Helpers.protect] so that an exception does not unwind into C.
*)
val rset_app_event_callback : r_app_event_callback option -> unit ptr -> unit

(** Returns: R_TRUE between R_APP_DID_PAUSE and R_APP_WILL_RESUME: the application is in the background. *)
val ris_app_paused : unit -> bool

(** Handles an RAppEvent as if the system had sent it: for tests,
    and for a host application (raven_host.h) that knows the lifecycle.
    UI thread.
*)
val rinject_app_event : int -> unit

(** Scale of the whole interface, on top of the one of the monitor
    (RInitDesc.ui_scale at start): every window is laid out again. 0.25 .. 4.
*)
val rset_ui_scale : float -> unit

(** R_TRUE: every frame waits for the vertical synchronization of the
    screen (no tearing, no wasted frames); R_FALSE: as fast as possible
    (RInitDesc.disable_vsync at start). Takes effect at the next frame.
*)
val rset_vsync : bool -> unit

val rget_vsync : unit -> bool

val rget_ui_scale : unit -> float

(** R_FALSE makes every change immediate: for users who ask for
    reduced motion (Raccessibility_set_reduce_motion), and for tests that
    read the state right after an input.
*)
val rset_animations_enabled : bool -> unit

val rget_animations_enabled : unit -> bool

(** Multiplies the speed of every animation. 1 is the default, 0.25 a slow motion. *)
val rset_animation_speed : float -> unit

val rget_animation_speed : unit -> float

(** When positive, each frame advances the animations by exactly this
    many seconds instead of the time really elapsed: frames rendered one by
    one for a video or a screenshot, deterministic tests. 0 follows the clock.
*)
val rset_animation_time_step : float -> unit

(** Queues a function to run on the UI thread during the next frame
    and wakes Rwait_frame. Thread-safe: this is how worker threads touch the UI.
*)
val rtask_post : r_task_callback option -> unit ptr -> unit

(** Runs a function on a worker thread of the job system. Thread-safe. *)
val rtask_run_async : r_task_callback option -> unit ptr -> unit

(** Splits [0, count) into ranges of at most `grain` items and runs them
    on the worker threads and the calling thread. Returns when all are done.
*)
val rparallel_for : count:Unsigned.uint32 -> grain:Unsigned.uint32 -> r_parallel_range_callback option -> unit ptr -> unit

(** Wakes Rwait_frame and Rwait_events from any thread. *)
val rwake_up : unit -> unit

val rget_worker_thread_count : unit -> int

val ris_ui_thread : unit -> bool

(** Calls a function on the UI thread after `interval_seconds`.
    repeat R_TRUE to fire repeatedly, R_FALSE to fire once and delete itself.

    Not retained: use [timer_start], which keeps the closure for you.
*)
val rtimer_create : float -> bool -> r_timer_callback option -> unit ptr -> rid

val rtimer_destroy : rid -> unit

val rtimer_is_valid : rid -> bool

(** Not retained: the closure must stay reachable while the action is
    bound. [action_bind] keeps it for you.
*)
val raction_bind : string -> r_action_callback option -> unit ptr -> unit

val raction_unbind : string -> unit

(** Fires an action as a widget would: the function bound to the
    name is called, or the default handler. What a tool bar button, a
    script or a test uses to do what a menu item does.
    sender Passed to the function; R_INVALID_ID when there is none.
*)
val raction_fire : string -> rid -> unit

(** Receives every action that has no bound function and is not one of the built-in actions (e.g. a script bridge).

    Not retained: [action_set_default_handler] keeps it for you.
*)
val raction_set_default_handler : r_action_callback option -> unit ptr -> unit

(** Not retained: [action_bind_with_parameters] keeps it for you. *)
val raction_bind_with_parameters : name:string -> signature:string -> r_action_parameters_callback option -> unit ptr -> bool

(** Returns: The widget whose event fired the action, R_INVALID_ID when a script calls it. *)
val raction_get_sender : r_action_context structure ptr -> rid

val raction_get_name : r_action_context structure ptr -> string

(** Returns: The number of arguments given: the parameters of the signature, fewer when an event gives fewer... never more. *)
val raction_get_argument_count : r_action_context structure ptr -> int

(** The arguments, by position from 0. A wrong index or type reports an error and gives 0, "" or R_FALSE. *)
val raction_get_number : r_action_context structure ptr -> int -> float

(** Returns: Valid until the function returns. *)
val raction_get_string : r_action_context structure ptr -> int -> string

val raction_get_bool : r_action_context structure ptr -> int -> int

(** The value returned to the script; of the type of the signature (what is set last counts). *)
val raction_return_number : r_action_context structure ptr -> float -> unit

val raction_return_string : r_action_context structure ptr -> string -> unit

val raction_return_bool : r_action_context structure ptr -> int -> unit

(** The function failed: the script that called it stops with error
    RS205 and this message (the application goes on; so does the next event).
*)
val raction_fail : r_action_context structure ptr -> string -> unit

(** The actions Raven knows by itself: an interface written in XML
    uses them with no C at all (OnClicked="app.quit").

      app.quit                          quits (Rquit(0))
      window.close, window.minimize,    the window of the widget
      window.maximize, window.restore   (maximize goes back when it already is)
      window.picture_in_picture         in and out of picture in picture
      island.expand, island.fold,       the island of that window
      island.toggle
      theme.dark, theme.light,          the look of Raven, dark or light
      theme.toggle
      theme:NAME                        Rtheme_use(NAME): a theme loaded or built in
      language:CODE                     Rlocale_set_language(CODE)
      open:ADDRESS                      Ropen_url (https:, mailto:, a file)
      copy:TEXT                         the text to the clipboard
      show:NAME, hide:NAME, toggle:NAME the widget named NAME in the window (hidden: Collapsed)
      enable:NAME, disable:NAME
      focus:NAME
      page:NAME=2, page:NAME=+1         what a Switcher, a TabView, a ComboBox or a ListView
                                        shows; +1 and -1 step, and go round

    A function bound to one of these names (Raction_bind) replaces it; the
    default handler receives the others only.
    enabled R_FALSE turns them all off: a design tool that shows
    interfaces without running them. On by default.
*)
val raction_set_builtins : bool -> unit

(** Returns: R_TRUE when the name is one of the built-in actions (Raction_set_builtins), whether they are on or not. *)
val raction_is_builtin : string -> bool

(** Opens an address with the program the user has for it: a web
    page in the browser, a mailto: in the mail program, a file in its
    application. Returns at once. On iOS and Android the system opens it
    (a web page, a tel:, a mailto:; not a file: share it with Rshare_show),
    and Raven must be initialized and this be called on the UI thread.
    Returns: R_FALSE when the OS could not be asked (nothing tells whether
    a program then really opened it).
*)
val ropen_url : string -> bool

val rclipboard_set_text : string -> unit

(** Copies one content in two formats: `html` for the programs that
    paste formatting (word processors, chat, mail) and `text` for the
    others (editors, terminals). Each program takes the format it prefers.
    Where the window system has no clipboard formats, or `html` is NULL,
    it is Rclipboard_set_text(text).
*)
val rclipboard_set_html : string -> string option -> unit

(** Returns: The clipboard text, or "" when empty. Valid until the next call.
    On iOS a read that does not follow a paste of the user (the Paste of a
    menu, a button, Command-V) shows the system's question "Allow Paste?",
    and on Android 12+ the system says that the application pasted: read it
    when the user pastes, not to look at it. Android lets only the
    application in front read it.
*)
val rclipboard_get_text : unit -> string

(** Returns: R_TRUE when the clipboard holds text, without reading it (no
    question of the system on iOS): to enable a Paste button.
*)
val rclipboard_has_text : unit -> bool

(** Replaces what the clipboard holds with one content in several
    formats (RDataItem): each program pastes the one it prefers.
    Returns: R_TRUE when every format was put on the clipboard; R_FALSE when
    some could not be (a window system that only takes text: X11 and
    Wayland for now, where the text/plain item, if any, still is).
*)
val rclipboard_set_data : r_data_item structure ptr -> int -> bool

(** Returns: R_TRUE when the clipboard holds this format (Rclipboard_set_data), or one Raven converts to it. *)
val rclipboard_has_data : string -> bool

(** What the clipboard holds in one format, converted from the
    native one when needed (a bitmap given as image/png...).
    Returns: The bytes, followed by a '\0' that `size` does not count, to
    release with Rmemory_free; NULL when the clipboard does not hold it.

    Returns (result, size).
*)
val rclipboard_get_data : string -> char ptr * Unsigned.size_t

(** Copies a picture: RGBA8 pixels, straight alpha, rows `stride`
    bytes apart (0: width * 4). It goes on the clipboard as image/png
    (and as the bitmaps of the system), so that image editors, documents
    and mail paste it.
    Returns: R_FALSE when it could not be put there.
*)
val rclipboard_set_image : Unsigned.uint8 ptr -> width:int -> height:int -> stride:int -> bool

(** Returns: R_TRUE when the clipboard holds a picture Rclipboard_get_image can read. *)
val rclipboard_has_image : unit -> bool

(** The picture on the clipboard (copied from any program: PNG,
    TIFF, a bitmap...), as tightly packed RGBA8 pixels, straight alpha.
    Returns: The pixels, to release with Rpixels_free; NULL when there is
    none (or no decoder: RAVEN_WITH_STB_IMAGE off).

    Returns (result, width, height).
*)
val rclipboard_get_image : unit -> Unsigned.uint8 ptr * int * int

(** Retrieves and clears the last recorded error.
    detail   Optional output: human-readable description.
    severity Optional output: severity of the error.
    Returns: R_NO_ERROR when nothing was recorded.

    Returns (result, detail, severity).
*)
val rerror_get_last : unit -> int * string option * int

val rerror_to_string : int -> string

val rseverity_to_string : int -> string

(** Not retained: use [error_set_callback], which keeps the closure for you. *)
val rerror_set_callback : r_error_callback option -> unit

(** Not retained: keep the closure reachable, and wrap it in
    [Raven.Raw.Helpers.protect] so that an exception does not unwind into C.
*)
val rset_device_reset_callback : r_device_reset_callback option -> unit ptr -> unit

val rwindow_get_frame_stats : rid -> r_frame_stats structure


(** Binds a named action to an OCaml handler, kept alive until
    [action_unbind] of that name. Raises [Invalid_argument] when the
    name is empty or whitespace-only. UI thread. *)
val action_bind : string -> (rid -> string -> unit) -> unit

(** Removes an action previously bound with [action_bind]. UI thread. *)
val action_unbind : string -> unit

(** Installs the handler of the actions that have no bound function,
    kept alive until it is replaced or cleared with [None]. UI thread. *)
val action_set_default_handler : (rid -> string -> unit) option -> unit

(** Binds an action with a parameter signature ([action_bind], for the
    actions of scripts that take arguments). The handler is kept alive
    until [action_unbind]. Raises [Invalid_argument] when the name is
    empty or whitespace-only, or when Raven refuses the signature. UI
    thread. *)
val action_bind_with_parameters : string -> string -> (r_action_context structure ptr -> unit) -> unit

(** Creates a timer whose handler is kept alive by the binding while
    the timer may fire. A one-shot handler is released on the next
    [timer_start], on [timer_stop] of that timer while it is not
    running, or at shutdown. A running callback is never freed under
    itself: if it stops or reschedules its timer, releasing its entry
    is deferred to the next [timer_start] or shutdown, not done
    immediately by a self [timer_stop]. Raises [Invalid_argument] when
    [seconds] is negative or [NaN], or when Raven cannot create the
    timer. UI thread. *)
val timer_start : float -> repeating:bool -> (unit -> unit) -> rid

(** Stops and removes a timer created with [timer_start]. UI thread. *)
val timer_stop : rid -> unit

(** Installs an error callback, kept alive by the binding until it is
    replaced or cleared with [None]. The callback receives the code, the
    severity and the detail of the error. *)
val error_set_callback : (int -> int -> string -> unit) option -> unit

(** Releases every closure the binding keeps for Raven (actions, timers,
    the error callback). [Core.shutdown] calls it; call it yourself only
    after Raven has stopped. *)
val clear_callbacks : unit -> unit
