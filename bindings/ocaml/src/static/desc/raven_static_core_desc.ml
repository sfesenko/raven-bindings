(* Generated from the C headers by tools/bindgen (Raven 0.3): do not edit. *)
[@@@warning "-33"]

open Ctypes
open Raven_common.Types

module Chunk1 (F : Ctypes.FOREIGN) = struct
  open F
  let rinit = foreign "Rinit" (int @-> returning (Raven_common.Helpers.bool_typ))
  let rinit_ex = foreign "Rinit_ex" (ptr r_init_desc @-> returning (Raven_common.Helpers.bool_typ))
  let rshutdown = foreign "Rshutdown" (void @-> returning (void))
  let ris_initialized = foreign "Ris_initialized" (void @-> returning (Raven_common.Helpers.bool_typ))
  let rget_version = foreign "Rget_version" (void @-> returning (Raven_common.Helpers.text_typ))
  let rset_allocator = foreign "Rset_allocator" (ptr r_allocator @-> returning (void))
  let rallocator_get_system = foreign "Rallocator_get_system" (void @-> returning (ptr r_allocator))
  let rmemory_alloc = foreign "Rmemory_alloc" (size_t @-> returning (ptr void))
  let rmemory_realloc = foreign "Rmemory_realloc" (ptr void @-> size_t @-> returning (ptr void))
  let rmemory_free = foreign "Rmemory_free" (ptr void @-> returning (void))
  let rmemory_get_stats = foreign "Rmemory_get_stats" (ptr r_memory_stats @-> returning (void))
  let rmemory_check = foreign "Rmemory_check" (void @-> returning (Raven_common.Helpers.bool_typ))
  let rmemory_trim = foreign "Rmemory_trim" (void @-> returning (void))
  let rdraw_frame = foreign "Rdraw_frame" (void @-> returning (Raven_common.Helpers.bool_typ))
  let rwait_frame = foreign "Rwait_frame" (double @-> returning (Raven_common.Helpers.bool_typ))
  let rquit = foreign "Rquit" (int @-> returning (void))
end

module Chunk2 (F : Ctypes.FOREIGN) = struct
  open F
  let rget_exit_code = foreign "Rget_exit_code" (void @-> returning (int))
  let ris_running = foreign "Ris_running" (void @-> returning (Raven_common.Helpers.bool_typ))
  let rpoll_events = foreign "Rpoll_events" (void @-> returning (void))
  let rwait_events = foreign "Rwait_events" (double @-> returning (void))
  let rset_frame_callback = foreign "Rset_frame_callback" (r_frame_callback @-> ptr void @-> returning (void))
  let rget_delta_time = foreign "Rget_delta_time" (void @-> returning (double))
  let rget_time = foreign "Rget_time" (void @-> returning (double))
  let rset_app_event_callback = foreign "Rset_app_event_callback" (r_app_event_callback @-> ptr void @-> returning (void))
  let ris_app_paused = foreign "Ris_app_paused" (void @-> returning (Raven_common.Helpers.bool_typ))
  let rinject_app_event = foreign "Rinject_app_event" (int @-> returning (void))
  let rset_ui_scale = foreign "Rset_ui_scale" (float @-> returning (void))
  let rset_vsync = foreign "Rset_vsync" (Raven_common.Helpers.bool_typ @-> returning (void))
  let rget_vsync = foreign "Rget_vsync" (void @-> returning (Raven_common.Helpers.bool_typ))
  let rget_ui_scale = foreign "Rget_ui_scale" (void @-> returning (float))
  let rset_animations_enabled = foreign "Rset_animations_enabled" (Raven_common.Helpers.bool_typ @-> returning (void))
  let rget_animations_enabled = foreign "Rget_animations_enabled" (void @-> returning (Raven_common.Helpers.bool_typ))
end

module Chunk3 (F : Ctypes.FOREIGN) = struct
  open F
  let rset_animation_speed = foreign "Rset_animation_speed" (float @-> returning (void))
  let rget_animation_speed = foreign "Rget_animation_speed" (void @-> returning (float))
  let rset_animation_time_step = foreign "Rset_animation_time_step" (double @-> returning (void))
  let rtask_post = foreign "Rtask_post" (r_task_callback @-> ptr void @-> returning (void))
  let rtask_run_async = foreign "Rtask_run_async" (r_task_callback @-> ptr void @-> returning (void))
  let rparallel_for = foreign "Rparallel_for" (uint32_t @-> uint32_t @-> r_parallel_range_callback @-> ptr void @-> returning (void))
  let rwake_up = foreign "Rwake_up" (void @-> returning (void))
  let rget_worker_thread_count = foreign "Rget_worker_thread_count" (void @-> returning (int))
  let ris_ui_thread = foreign "Ris_ui_thread" (void @-> returning (Raven_common.Helpers.bool_typ))
  let rtimer_create = foreign "Rtimer_create" (double @-> Raven_common.Helpers.bool_typ @-> r_timer_callback @-> ptr void @-> returning (rid))
  let rtimer_destroy = foreign "Rtimer_destroy" (rid @-> returning (void))
  let rtimer_is_valid = foreign "Rtimer_is_valid" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let raction_bind = foreign "Raction_bind" (string @-> r_action_callback @-> ptr void @-> returning (void))
  let raction_unbind = foreign "Raction_unbind" (string @-> returning (void))
  let raction_fire = foreign "Raction_fire" (string @-> rid @-> returning (void))
  let raction_set_default_handler = foreign "Raction_set_default_handler" (r_action_callback @-> ptr void @-> returning (void))
end

module Chunk4 (F : Ctypes.FOREIGN) = struct
  open F
  let raction_bind_with_parameters = foreign "Raction_bind_with_parameters" (string @-> string @-> r_action_parameters_callback @-> ptr void @-> returning (Raven_common.Helpers.bool_typ))
  let raction_get_sender = foreign "Raction_get_sender" (ptr r_action_context @-> returning (rid))
  let raction_get_name = foreign "Raction_get_name" (ptr r_action_context @-> returning (Raven_common.Helpers.text_typ))
  let raction_get_argument_count = foreign "Raction_get_argument_count" (ptr r_action_context @-> returning (int))
  let raction_get_number = foreign "Raction_get_number" (ptr r_action_context @-> int @-> returning (double))
  let raction_get_string = foreign "Raction_get_string" (ptr r_action_context @-> int @-> returning (Raven_common.Helpers.text_typ))
  let raction_get_bool = foreign "Raction_get_bool" (ptr r_action_context @-> int @-> returning (int))
  let raction_return_number = foreign "Raction_return_number" (ptr r_action_context @-> double @-> returning (void))
  let raction_return_string = foreign "Raction_return_string" (ptr r_action_context @-> string @-> returning (void))
  let raction_return_bool = foreign "Raction_return_bool" (ptr r_action_context @-> int @-> returning (void))
  let raction_fail = foreign "Raction_fail" (ptr r_action_context @-> string @-> returning (void))
  let raction_set_builtins = foreign "Raction_set_builtins" (Raven_common.Helpers.bool_typ @-> returning (void))
  let raction_is_builtin = foreign "Raction_is_builtin" (string @-> returning (Raven_common.Helpers.bool_typ))
  let ropen_url = foreign "Ropen_url" (string @-> returning (Raven_common.Helpers.bool_typ))
  let rclipboard_set_text = foreign "Rclipboard_set_text" (string @-> returning (void))
  let rclipboard_set_html = foreign "Rclipboard_set_html" (string @-> string_opt @-> returning (void))
end

module Chunk5 (F : Ctypes.FOREIGN) = struct
  open F
  let rclipboard_get_text = foreign "Rclipboard_get_text" (void @-> returning (Raven_common.Helpers.text_typ))
  let rclipboard_has_text = foreign "Rclipboard_has_text" (void @-> returning (Raven_common.Helpers.bool_typ))
  let rclipboard_set_data = foreign "Rclipboard_set_data" (ptr r_data_item @-> int @-> returning (Raven_common.Helpers.bool_typ))
  let rclipboard_has_data = foreign "Rclipboard_has_data" (string @-> returning (Raven_common.Helpers.bool_typ))
  let rclipboard_get_data = foreign "Rclipboard_get_data" (string @-> ptr size_t @-> returning (ptr char))
  let rclipboard_set_image = foreign "Rclipboard_set_image" (ptr uint8_t @-> int @-> int @-> int @-> returning (Raven_common.Helpers.bool_typ))
  let rclipboard_has_image = foreign "Rclipboard_has_image" (void @-> returning (Raven_common.Helpers.bool_typ))
  let rclipboard_get_image = foreign "Rclipboard_get_image" (ptr int @-> ptr int @-> returning (ptr uint8_t))
  let rerror_get_last = foreign "Rerror_get_last" (ptr (ptr char) @-> ptr int @-> returning (int))
  let rerror_to_string = foreign "Rerror_to_string" (int @-> returning (Raven_common.Helpers.text_typ))
  let rseverity_to_string = foreign "Rseverity_to_string" (int @-> returning (Raven_common.Helpers.text_typ))
  let rerror_set_callback = foreign "Rerror_set_callback" (r_error_callback @-> returning (void))
  let rset_device_reset_callback = foreign "Rset_device_reset_callback" (r_device_reset_callback @-> ptr void @-> returning (void))
  let rwindow_get_frame_stats = foreign "Rwindow_get_frame_stats" (rid @-> ptr r_frame_stats @-> returning (void))
end

module Functions (F : Ctypes.FOREIGN) = struct
  module Part1 = Chunk1(F)
  include Part1
  module Part2 = Chunk2(F)
  include Part2
  module Part3 = Chunk3(F)
  include Part3
  module Part4 = Chunk4(F)
  include Part4
  module Part5 = Chunk5(F)
  include Part5
end
