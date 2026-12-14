(* Generated from the C headers by tools/bindgen (Raven 0.3): do not edit. *)
[@@@warning "-33"]

open Ctypes
open Raven_common.Types

(* The C calls, with the C shape: the public values below wrap them. *)
module Raw = struct
  let rinit = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rinit" (int @-> returning (Raven_common.Helpers.bool_typ))
  let rinit_ex = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rinit_ex" (ptr r_init_desc @-> returning (Raven_common.Helpers.bool_typ))
  let rshutdown = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rshutdown" (void @-> returning (void))
  let ris_initialized = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Ris_initialized" (void @-> returning (Raven_common.Helpers.bool_typ))
  let rget_version = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rget_version" (void @-> returning (string_opt))
  let rset_allocator = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rset_allocator" (ptr r_allocator @-> returning (void))
  let rallocator_get_system = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rallocator_get_system" (void @-> returning (ptr r_allocator))
  let rmemory_alloc = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rmemory_alloc" (size_t @-> returning (ptr void))
  let rmemory_realloc = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rmemory_realloc" (ptr void @-> size_t @-> returning (ptr void))
  let rmemory_free = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rmemory_free" (ptr void @-> returning (void))
  let rmemory_get_stats = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rmemory_get_stats" (ptr r_memory_stats @-> returning (void))
  let rmemory_check = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rmemory_check" (void @-> returning (Raven_common.Helpers.bool_typ))
  let rmemory_trim = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rmemory_trim" (void @-> returning (void))
  let rdraw_frame = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rdraw_frame" (void @-> returning (Raven_common.Helpers.bool_typ))
  let rwait_frame = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwait_frame" (double @-> returning (Raven_common.Helpers.bool_typ))
  let rquit = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rquit" (int @-> returning (void))
  let rget_exit_code = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rget_exit_code" (void @-> returning (int))
  let ris_running = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Ris_running" (void @-> returning (Raven_common.Helpers.bool_typ))
  let rpoll_events = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rpoll_events" (void @-> returning (void))
  let rwait_events = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwait_events" (double @-> returning (void))
  let rset_frame_callback = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rset_frame_callback" (r_frame_callback @-> ptr void @-> returning (void))
  let rget_delta_time = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rget_delta_time" (void @-> returning (double))
  let rget_time = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rget_time" (void @-> returning (double))
  let rset_app_event_callback = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rset_app_event_callback" (r_app_event_callback @-> ptr void @-> returning (void))
  let ris_app_paused = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Ris_app_paused" (void @-> returning (Raven_common.Helpers.bool_typ))
  let rinject_app_event = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rinject_app_event" (int @-> returning (void))
  let rset_ui_scale = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rset_ui_scale" (float @-> returning (void))
  let rset_vsync = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rset_vsync" (Raven_common.Helpers.bool_typ @-> returning (void))
  let rget_vsync = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rget_vsync" (void @-> returning (Raven_common.Helpers.bool_typ))
  let rget_ui_scale = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rget_ui_scale" (void @-> returning (float))
  let rset_animations_enabled = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rset_animations_enabled" (Raven_common.Helpers.bool_typ @-> returning (void))
  let rget_animations_enabled = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rget_animations_enabled" (void @-> returning (Raven_common.Helpers.bool_typ))
  let rset_animation_speed = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rset_animation_speed" (float @-> returning (void))
  let rget_animation_speed = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rget_animation_speed" (void @-> returning (float))
  let rset_animation_time_step = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rset_animation_time_step" (double @-> returning (void))
  let rtask_post = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtask_post" (r_task_callback @-> ptr void @-> returning (void))
  let rtask_run_async = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtask_run_async" (r_task_callback @-> ptr void @-> returning (void))
  let rparallel_for = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rparallel_for" (uint32_t @-> uint32_t @-> r_parallel_range_callback @-> ptr void @-> returning (void))
  let rwake_up = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwake_up" (void @-> returning (void))
  let rget_worker_thread_count = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rget_worker_thread_count" (void @-> returning (int))
  let ris_ui_thread = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Ris_ui_thread" (void @-> returning (Raven_common.Helpers.bool_typ))
  let rtimer_create = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtimer_create" (double @-> Raven_common.Helpers.bool_typ @-> r_timer_callback @-> ptr void @-> returning (rid))
  let rtimer_destroy = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtimer_destroy" (rid @-> returning (void))
  let rtimer_is_valid = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtimer_is_valid" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let raction_bind = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Raction_bind" (string @-> r_action_callback @-> ptr void @-> returning (void))
  let raction_unbind = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Raction_unbind" (string @-> returning (void))
  let raction_fire = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Raction_fire" (string @-> rid @-> returning (void))
  let raction_set_default_handler = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Raction_set_default_handler" (r_action_callback @-> ptr void @-> returning (void))
  let raction_bind_with_parameters = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Raction_bind_with_parameters" (string @-> string @-> r_action_parameters_callback @-> ptr void @-> returning (Raven_common.Helpers.bool_typ))
  let raction_get_sender = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Raction_get_sender" (ptr r_action_context @-> returning (rid))
  let raction_get_name = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Raction_get_name" (ptr r_action_context @-> returning (string_opt))
  let raction_get_argument_count = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Raction_get_argument_count" (ptr r_action_context @-> returning (int))
  let raction_get_number = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Raction_get_number" (ptr r_action_context @-> int @-> returning (double))
  let raction_get_string = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Raction_get_string" (ptr r_action_context @-> int @-> returning (string_opt))
  let raction_get_bool = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Raction_get_bool" (ptr r_action_context @-> int @-> returning (int))
  let raction_return_number = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Raction_return_number" (ptr r_action_context @-> double @-> returning (void))
  let raction_return_string = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Raction_return_string" (ptr r_action_context @-> string @-> returning (void))
  let raction_return_bool = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Raction_return_bool" (ptr r_action_context @-> int @-> returning (void))
  let raction_fail = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Raction_fail" (ptr r_action_context @-> string @-> returning (void))
  let raction_set_builtins = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Raction_set_builtins" (Raven_common.Helpers.bool_typ @-> returning (void))
  let raction_is_builtin = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Raction_is_builtin" (string @-> returning (Raven_common.Helpers.bool_typ))
  let ropen_url = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Ropen_url" (string @-> returning (Raven_common.Helpers.bool_typ))
  let rclipboard_set_text = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rclipboard_set_text" (string @-> returning (void))
  let rclipboard_set_html = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rclipboard_set_html" (string @-> string_opt @-> returning (void))
  let rclipboard_get_text = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rclipboard_get_text" (void @-> returning (string_opt))
  let rclipboard_has_text = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rclipboard_has_text" (void @-> returning (Raven_common.Helpers.bool_typ))
  let rclipboard_set_data = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rclipboard_set_data" (ptr r_data_item @-> int @-> returning (Raven_common.Helpers.bool_typ))
  let rclipboard_has_data = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rclipboard_has_data" (string @-> returning (Raven_common.Helpers.bool_typ))
  let rclipboard_get_data = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rclipboard_get_data" (string @-> ptr size_t @-> returning (ptr char))
  let rclipboard_set_image = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rclipboard_set_image" (ptr uint8_t @-> int @-> int @-> int @-> returning (Raven_common.Helpers.bool_typ))
  let rclipboard_has_image = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rclipboard_has_image" (void @-> returning (Raven_common.Helpers.bool_typ))
  let rclipboard_get_image = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rclipboard_get_image" (ptr int @-> ptr int @-> returning (ptr uint8_t))
  let rerror_get_last = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rerror_get_last" (ptr (ptr char) @-> ptr int @-> returning (int))
  let rerror_to_string = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rerror_to_string" (int @-> returning (string_opt))
  let rseverity_to_string = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rseverity_to_string" (int @-> returning (string_opt))
  let rerror_set_callback = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rerror_set_callback" (r_error_callback @-> returning (void))
  let rset_device_reset_callback = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rset_device_reset_callback" (r_device_reset_callback @-> ptr void @-> returning (void))
  let rwindow_get_frame_stats = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwindow_get_frame_stats" (rid @-> ptr r_frame_stats @-> returning (void))
end

include Raw

let rget_version () =
  let result = Raw.rget_version () in
  Raven_common.Helpers.text_of_opt result

let rmemory_get_stats () =
  let stats_out = Raven_common.Helpers.make_zeroed Raven_common.Types.r_memory_stats in
  Raw.rmemory_get_stats (addr stats_out);
  stats_out

let rparallel_for ~count ~grain function_ user_data =
  Raw.rparallel_for count grain function_ user_data

let raction_bind_with_parameters ~name ~signature callback user_data =
  Raw.raction_bind_with_parameters name signature callback user_data

let raction_get_name context =
  let result = Raw.raction_get_name context in
  Raven_common.Helpers.text_of_opt result

let raction_get_string context index =
  let result = Raw.raction_get_string context index in
  Raven_common.Helpers.text_of_opt result

let rclipboard_get_text () =
  let result = Raw.rclipboard_get_text () in
  Raven_common.Helpers.text_of_opt result

let rclipboard_get_data mime =
  let size_out = allocate size_t (Unsigned.Size_t.of_int 0) in
  let result = Raw.rclipboard_get_data mime size_out in
  (result, !@size_out)

let rclipboard_set_image rgba ~width ~height ~stride =
  Raw.rclipboard_set_image rgba width height stride

let rclipboard_get_image () =
  let width_out = allocate int (0) in
  let height_out = allocate int (0) in
  let result = Raw.rclipboard_get_image width_out height_out in
  (result, !@width_out, !@height_out)

let rerror_get_last () =
  let detail_out = allocate (ptr char) (from_voidp char null) in
  let severity_out = allocate int (0) in
  let result = Raw.rerror_get_last detail_out severity_out in
  (result, (match !@detail_out with pointer when is_null pointer -> None | pointer -> Some (Raven_common.Helpers.text pointer)), !@severity_out)

let rerror_to_string error =
  let result = Raw.rerror_to_string error in
  Raven_common.Helpers.text_of_opt result

let rseverity_to_string severity =
  let result = Raw.rseverity_to_string severity in
  Raven_common.Helpers.text_of_opt result

let rwindow_get_frame_stats window =
  let stats_out = Raven_common.Helpers.make_zeroed Raven_common.Types.r_frame_stats in
  Raw.rwindow_get_frame_stats window (addr stats_out);
  stats_out
