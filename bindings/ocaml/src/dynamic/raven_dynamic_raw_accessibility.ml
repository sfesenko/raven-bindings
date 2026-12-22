(* Generated from the C headers by tools/bindgen (Raven 0.3): do not edit. *)
[@@@warning "-33"]

open Ctypes
open Raven_common.Types

(* The C calls, with the C shape: the public values below wrap them. *)
module Raw = struct
  let raccessibility_set_text_scale = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Raccessibility_set_text_scale" (float @-> returning (void))
  let raccessibility_get_text_scale = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Raccessibility_get_text_scale" (void @-> returning (float))
  let raccessibility_set_high_contrast = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Raccessibility_set_high_contrast" (Raven_common.Helpers.bool_typ @-> returning (void))
  let raccessibility_get_high_contrast = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Raccessibility_get_high_contrast" (void @-> returning (Raven_common.Helpers.bool_typ))
  let raccessibility_set_focus_always_visible = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Raccessibility_set_focus_always_visible" (Raven_common.Helpers.bool_typ @-> returning (void))
  let raccessibility_get_focus_always_visible = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Raccessibility_get_focus_always_visible" (void @-> returning (Raven_common.Helpers.bool_typ))
  let raccessibility_set_reduce_motion = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Raccessibility_set_reduce_motion" (Raven_common.Helpers.bool_typ @-> returning (void))
  let raccessibility_get_reduce_motion = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Raccessibility_get_reduce_motion" (void @-> returning (Raven_common.Helpers.bool_typ))
  let raccessibility_set_color_filter = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Raccessibility_set_color_filter" (int @-> returning (void))
  let raccessibility_get_color_filter = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Raccessibility_get_color_filter" (void @-> returning (int))
  let raccessibility_get_system_settings = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Raccessibility_get_system_settings" (ptr r_accessibility_settings @-> returning (void))
  let raccessibility_follow_system = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Raccessibility_follow_system" (void @-> returning (void))
  let rwidget_set_accessible_name = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwidget_set_accessible_name" (rid @-> string_opt @-> returning (void))
  let rwidget_get_accessible_name = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwidget_get_accessible_name" (rid @-> returning (string_opt))
  let rwidget_set_accessible_description = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwidget_set_accessible_description" (rid @-> string @-> returning (void))
  let rwidget_set_accessible_role = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwidget_set_accessible_role" (rid @-> int @-> returning (void))
  let rwidget_get_accessible_role = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwidget_get_accessible_role" (rid @-> returning (int))
  let rwidget_set_accessible_hidden = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwidget_set_accessible_hidden" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rwidget_set_accessible_labelled_by = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwidget_set_accessible_labelled_by" (rid @-> rid @-> returning (void))
  let rwidget_set_accessible_action = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwidget_set_accessible_action" (rid @-> r_accessible_press_callback @-> ptr void @-> returning (void))
  let rwidget_set_accessible_checked = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwidget_set_accessible_checked" (rid @-> int @-> returning (void))
  let raccessibility_announce = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Raccessibility_announce" (string @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let raccessibility_is_screen_reader_active = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Raccessibility_is_screen_reader_active" (void @-> returning (Raven_common.Helpers.bool_typ))
end

include Raw

let raccessibility_get_system_settings () =
  let settings_out = Raven_common.Helpers.make_zeroed Raven_common.Types.r_accessibility_settings in
  Raw.raccessibility_get_system_settings (addr settings_out);
  settings_out

let rwidget_get_accessible_name widget =
  let result = Raw.rwidget_get_accessible_name widget in
  Raven_common.Helpers.text_of_opt result

let rwidget_set_accessible_labelled_by ~widget ~label =
  Raw.rwidget_set_accessible_labelled_by widget label
