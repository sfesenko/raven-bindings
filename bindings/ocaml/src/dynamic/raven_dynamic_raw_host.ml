(* Generated from the C headers by tools/bindgen (Raven 0.3): do not edit. *)
[@@@warning "-33"]

open Ctypes
open Raven_common.Types

(* The C calls, with the C shape: the public values below wrap them. *)
module Raw = struct
  let rhost_platform_register = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rhost_platform_register" (ptr r_host_platform_desc @-> returning (void))
  let rhost_platform_is_active = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rhost_platform_is_active" (void @-> returning (Raven_common.Helpers.bool_typ))
  let rhost_window_set_size = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rhost_window_set_size" (rid @-> int @-> int @-> float @-> returning (void))
  let rhost_window_set_insets = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rhost_window_set_insets" (rid @-> ptr r_insets @-> int @-> returning (void))
  let rhost_set_system_dark = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rhost_set_system_dark" (int @-> returning (void))
  let rhost_inject_mouse_move = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rhost_inject_mouse_move" (rid @-> int @-> int @-> Raven_common.Helpers.bits_typ @-> returning (void))
  let rhost_inject_mouse_button = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rhost_inject_mouse_button" (rid @-> int @-> int @-> int @-> Raven_common.Helpers.bool_typ @-> Raven_common.Helpers.bits_typ @-> returning (void))
  let rhost_inject_mouse_wheel = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rhost_inject_mouse_wheel" (rid @-> float @-> float @-> Raven_common.Helpers.bits_typ @-> returning (void))
  let rhost_inject_mouse_leave = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rhost_inject_mouse_leave" (rid @-> returning (void))
  let rhost_inject_key = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rhost_inject_key" (rid @-> int @-> Raven_common.Helpers.bool_typ @-> Raven_common.Helpers.bits_typ @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rhost_inject_text = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rhost_inject_text" (rid @-> uint32_t @-> returning (void))
  let rhost_inject_composition = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rhost_inject_composition" (rid @-> string_opt @-> int @-> int @-> returning (void))
  let rhost_inject_focus = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rhost_inject_focus" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rhost_inject_close = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rhost_inject_close" (rid @-> returning (void))
  let rhost_permission_answer = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rhost_permission_answer" (int @-> int @-> returning (void))
  let rhost_service_complete = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rhost_service_complete" (uint32_t @-> int @-> ptr r_picked_file @-> int @-> returning (void))
  let rhost_service_restored = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rhost_service_restored" (int @-> int @-> ptr r_picked_file @-> int @-> returning (void))
end

include Raw

let rhost_window_set_size window ~width ~height scale =
  Raw.rhost_window_set_size window width height scale

let rhost_inject_mouse_move window ~x ~y ~modifiers =
  Raw.rhost_inject_mouse_move window x y modifiers

let rhost_inject_mouse_button window ~x ~y ~button pressed modifiers =
  Raw.rhost_inject_mouse_button window x y button pressed modifiers

let rhost_inject_mouse_wheel window ~wheel_x ~wheel_y modifiers =
  Raw.rhost_inject_mouse_wheel window wheel_x wheel_y modifiers

let rhost_inject_composition window text ~selection_start ~selection_end =
  Raw.rhost_inject_composition window text selection_start selection_end

let rhost_permission_answer ~permission ~status =
  Raw.rhost_permission_answer permission status

let rhost_service_restored ~service ~result files count =
  Raw.rhost_service_restored service result files count
