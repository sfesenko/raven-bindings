(* Generated from the C headers by tools/bindgen (Raven 0.3): do not edit. *)
[@@@warning "-33"]

open Ctypes
open Raven_common.Types

module Chunk1 (F : Ctypes.FOREIGN) = struct
  open F
  let rhost_platform_register = foreign "Rhost_platform_register" (ptr r_host_platform_desc @-> returning (void))
  let rhost_platform_is_active = foreign "Rhost_platform_is_active" (void @-> returning (Raven_common.Helpers.bool_typ))
  let rhost_window_set_size = foreign "Rhost_window_set_size" (rid @-> int @-> int @-> float @-> returning (void))
  let rhost_window_set_insets = foreign "Rhost_window_set_insets" (rid @-> ptr r_insets @-> int @-> returning (void))
  let rhost_set_system_dark = foreign "Rhost_set_system_dark" (int @-> returning (void))
  let rhost_inject_mouse_move = foreign "Rhost_inject_mouse_move" (rid @-> int @-> int @-> Raven_common.Helpers.bits_typ @-> returning (void))
  let rhost_inject_mouse_button = foreign "Rhost_inject_mouse_button" (rid @-> int @-> int @-> int @-> Raven_common.Helpers.bool_typ @-> Raven_common.Helpers.bits_typ @-> returning (void))
  let rhost_inject_mouse_wheel = foreign "Rhost_inject_mouse_wheel" (rid @-> float @-> float @-> Raven_common.Helpers.bits_typ @-> returning (void))
  let rhost_inject_mouse_leave = foreign "Rhost_inject_mouse_leave" (rid @-> returning (void))
  let rhost_inject_key = foreign "Rhost_inject_key" (rid @-> int @-> Raven_common.Helpers.bool_typ @-> Raven_common.Helpers.bits_typ @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rhost_inject_text = foreign "Rhost_inject_text" (rid @-> uint32_t @-> returning (void))
  let rhost_inject_composition = foreign "Rhost_inject_composition" (rid @-> string_opt @-> int @-> int @-> returning (void))
  let rhost_inject_focus = foreign "Rhost_inject_focus" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rhost_inject_close = foreign "Rhost_inject_close" (rid @-> returning (void))
  let rhost_permission_answer = foreign "Rhost_permission_answer" (int @-> int @-> returning (void))
  let rhost_service_complete = foreign "Rhost_service_complete" (uint32_t @-> int @-> ptr r_picked_file @-> int @-> returning (void))
end

module Chunk2 (F : Ctypes.FOREIGN) = struct
  open F
  let rhost_service_restored = foreign "Rhost_service_restored" (int @-> int @-> ptr r_picked_file @-> int @-> returning (void))
end

module Functions (F : Ctypes.FOREIGN) = struct
  module Part1 = Chunk1(F)
  include Part1
  module Part2 = Chunk2(F)
  include Part2
end
