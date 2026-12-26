(* Generated from the C headers by tools/bindgen: do not edit. *)

module Raw = struct
  module Impl = Raven_static_desc.Raven_static_host_desc.Functions (Raven_static_host_bindings)
  include Impl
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
