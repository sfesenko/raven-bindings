include Core_generated

open Ctypes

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

let default_init_desc = {
  app_name = "Raven application";
  backend = Types.Backend.Default;
  worker_threads = 0;
  disable_render_thread = false;
  disable_vsync = false;
  enable_validation = false;
  headless = false;
  ui_scale = 1.0;
}

let frames = ref 0
let animation_time_step = ref 0.0

let init ?(desc = default_init_desc) () =
  let settings = Raven_common.Helpers.make_zeroed Raven_common.Types.r_init_desc in
  let open Raven_common.Types in
  setf settings r_init_desc_backend (Types.Backend.to_int desc.backend);
  setf settings r_init_desc_worker_threads desc.worker_threads;
  setf settings r_init_desc_disable_render_thread (if desc.disable_render_thread then 1 else 0);
  setf settings r_init_desc_disable_vsync (if desc.disable_vsync then 1 else 0);
  setf settings r_init_desc_enable_validation (if desc.enable_validation then 1 else 0);
  setf settings r_init_desc_headless (if desc.headless then 1 else 0);
  setf settings r_init_desc_ui_scale desc.ui_scale;
  let started =
    Raven_common.Helpers.with_c_string desc.app_name (fun app_name ->
      setf settings r_init_desc_app_name app_name;
      Raw_core.rinit_ex (addr settings))
  in
  if started then begin
    Internal.begin_session ();
    Internal.clear_pending_handles ();
    frames := 0;
    animation_time_step := 0.0;
    Ok ()
  end else Error (Error.last_or "Core.init")

let clear_state () =
  Event_registry.clear ();
  Raw_core.clear_callbacks ();
  Action.clear ();
  frames := 0

let shutdown () =
  if Raw_core.ris_initialized () then begin
    if not (Raw_core.ris_ui_thread ()) then
      invalid_arg "Core.shutdown: must be called from the UI thread";
    Raw_core.rshutdown ()
  end;
  Internal.end_session ();
  Internal.clear_pending_handles ();
  clear_state ()

let set_animation_time_step seconds =
  animation_time_step := (if seconds > 0.0 then seconds else 0.0);
  Core_generated.set_animation_time_step seconds

let get_animation_time_step () = !animation_time_step

let prune_callbacks () =
  if Raw_core.ris_ui_thread () then begin
    incr frames;
    Internal.prune_pending_handles ();
    if !frames mod 60 = 0 then Event_registry.prune ()
  end;
  Internal.flush_window_close_hooks ()

let prune_after_step () =
  Internal.prune_pending_handles ();
  Internal.flush_window_close_hooks ()

let draw_frame () =
  prune_callbacks ();
  let running = Internal.with_popup_snapshot (fun () -> Core_generated.draw_frame ()) in
  prune_after_step ();
  running

let wait_frame timeout_seconds =
  let running =
    Internal.with_popup_snapshot (fun () ->
        Core_generated.wait_frame timeout_seconds)
  in
  prune_callbacks ();
  prune_after_step ();
  running

(* A loop that pumps events without drawing also passes through here: prune
   there too instead of waiting for shutdown. *)
let poll_events () =
  prune_callbacks ();
  Internal.with_popup_snapshot (fun () -> Core_generated.poll_events ());
  prune_after_step ()

let wait_events timeout_seconds =
  Internal.with_popup_snapshot (fun () ->
      Core_generated.wait_events timeout_seconds);
  prune_callbacks ();
  prune_after_step ()

type memory_stats = {
  used_bytes : int64;
  peak_bytes : int64;
  reserved_bytes : int64;
  allocation_count : int64;
  total_allocations : int64;
}

let memory_stats () =
  let stats = Raw_core.rmemory_get_stats () in
  let open Raven_common.Types in
  {
    used_bytes = Unsigned.Size_t.to_int64 (getf stats r_memory_stats_used_bytes);
    peak_bytes = Unsigned.Size_t.to_int64 (getf stats r_memory_stats_peak_bytes);
    reserved_bytes = Unsigned.Size_t.to_int64 (getf stats r_memory_stats_reserved_bytes);
    allocation_count = Unsigned.Size_t.to_int64 (getf stats r_memory_stats_allocation_count);
    total_allocations = Unsigned.UInt64.to_int64 (getf stats r_memory_stats_total_allocations);
  }
let timer_start seconds ~repeating handler =
  if Float.is_nan seconds || seconds < 0.0 then
    Error (Error.invalid_value "Core.timer_start: invalid interval")
  else if not (Raw_core.ris_ui_thread ()) then
    invalid_arg
      "Core.timer_start: must be called on the UI thread after Core.init"
  else
    try
      let timer = ref None in
      let wrapped () =
        (match !timer with
         | Some handle when not repeating ->
             Internal.mark_timer_destroyed handle
         | _ -> ());
        handler ()
      in
      let rid = Raw_core.timer_start seconds ~repeating wrapped in
      let handle = Internal.timer_of_rid rid in
      timer := Some handle;
      Ok handle
    with Invalid_argument message ->
      Error (Error.last_or ("Core.timer_start: " ^ message))

let timer_stop timer =
  if Internal.is_valid_timer timer then begin
    if not (Raw_core.ris_ui_thread ()) then
      invalid_arg
        "Core.timer_stop: must be called on the UI thread after Core.init";
    Raw_core.timer_stop (Internal.timer_to_rid timer);
    Internal.mark_timer_destroyed timer
  end

(** Alias of [timer_stop], returning [unit]; safe to call more than once. *)
let dispose_timer timer = timer_stop timer
