(* Generated from the C headers by tools/bindgen (Raven 0.3): do not edit. *)
[@@@warning "-33"]

open Ctypes
open Raven_common.Types

(* The C calls, with the C shape: the public values below wrap them. *)
module Raw = struct
  let rwindow_create = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwindow_create" (string @-> int @-> int @-> Raven_common.Helpers.bits_typ @-> returning (rid))
  let rwindow_destroy = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwindow_destroy" (rid @-> returning (void))
  let rwindow_is_valid = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwindow_is_valid" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rwindow_get_count = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwindow_get_count" (void @-> returning (int))
  let rwindow_get_at = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwindow_get_at" (int @-> returning (rid))
  let rwindow_set_content = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwindow_set_content" (rid @-> rid @-> returning (void))
  let rwindow_get_content = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwindow_get_content" (rid @-> returning (rid))
  let rwindow_set_title = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwindow_set_title" (rid @-> string @-> returning (void))
  let rwindow_get_title = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwindow_get_title" (rid @-> returning (string_opt))
  let rwindow_set_size = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwindow_set_size" (rid @-> int @-> int @-> returning (void))
  let rwindow_get_size = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwindow_get_size" (rid @-> ptr int @-> ptr int @-> returning (void))
  let rwindow_get_safe_area = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwindow_get_safe_area" (rid @-> ptr r_insets @-> returning (void))
  let rwindow_get_keyboard_area = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwindow_get_keyboard_area" (rid @-> ptr r_insets @-> returning (void))
  let rwindow_set_keyboard_callback = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwindow_set_keyboard_callback" (rid @-> r_keyboard_callback @-> ptr void @-> returning (void))
  let rwindow_clear_focus = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwindow_clear_focus" (rid @-> returning (void))
  let rwindow_set_back_callback = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwindow_set_back_callback" (rid @-> r_back_callback @-> ptr void @-> returning (void))
  let rwindow_set_back_enabled = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwindow_set_back_enabled" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rwindow_wants_back = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwindow_wants_back" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rwindow_set_min_size = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwindow_set_min_size" (rid @-> int @-> int @-> returning (void))
  let rwindow_set_position = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwindow_set_position" (rid @-> int @-> int @-> returning (void))
  let rwindow_get_position = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwindow_get_position" (rid @-> ptr int @-> ptr int @-> returning (void))
  let rwindow_get_framebuffer_size = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwindow_get_framebuffer_size" (rid @-> ptr int @-> ptr int @-> returning (void))
  let rwindow_get_scale = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwindow_get_scale" (rid @-> returning (float))
  let rwindow_show = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwindow_show" (rid @-> returning (void))
  let rwindow_hide = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwindow_hide" (rid @-> returning (void))
  let rwindow_focus = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwindow_focus" (rid @-> returning (void))
  let rwindow_maximize = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwindow_maximize" (rid @-> returning (void))
  let rwindow_minimize = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwindow_minimize" (rid @-> returning (void))
  let rwindow_restore = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwindow_restore" (rid @-> returning (void))
  let rwindow_is_maximized = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwindow_is_maximized" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rwindow_is_minimized = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwindow_is_minimized" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rwindow_is_active = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwindow_is_active" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rwindow_close = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwindow_close" (rid @-> returning (void))
  let rwindow_begin_move = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwindow_begin_move" (rid @-> returning (void))
  let rwindow_begin_resize = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwindow_begin_resize" (rid @-> int @-> returning (void))
  let rwindow_set_icon = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwindow_set_icon" (rid @-> ptr uint8_t @-> int @-> int @-> returning (void))
  let rwindow_set_clear_color = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwindow_set_clear_color" (rid @-> float @-> float @-> float @-> float @-> returning (void))
  let rwindow_set_background = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwindow_set_background" (rid @-> rid @-> returning (void))
  let rwindow_set_backdrop = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwindow_set_backdrop" (rid @-> int @-> returning (Raven_common.Helpers.bool_typ))
  let rwindow_get_backdrop = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwindow_get_backdrop" (rid @-> returning (int))
  let rwindow_set_theme = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwindow_set_theme" (rid @-> string_opt @-> returning (Raven_common.Helpers.bool_typ))
  let rwindow_get_theme = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwindow_get_theme" (rid @-> returning (string_opt))
  let rwindow_has_own_theme = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwindow_has_own_theme" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rwindow_set_opacity = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwindow_set_opacity" (rid @-> float @-> returning (Raven_common.Helpers.bool_typ))
  let rwindow_get_opacity = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwindow_get_opacity" (rid @-> returning (float))
  let rwindow_set_topmost = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwindow_set_topmost" (rid @-> Raven_common.Helpers.bool_typ @-> returning (Raven_common.Helpers.bool_typ))
  let rwindow_set_owner = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwindow_set_owner" (rid @-> rid @-> returning (Raven_common.Helpers.bool_typ))
  let rwindow_get_owner = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwindow_get_owner" (rid @-> returning (rid))
  let rwindow_set_picture_in_picture = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwindow_set_picture_in_picture" (rid @-> Raven_common.Helpers.bool_typ @-> returning (Raven_common.Helpers.bool_typ))
  let rwindow_is_picture_in_picture = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwindow_is_picture_in_picture" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rwindow_set_picture_in_picture_layout = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwindow_set_picture_in_picture_layout" (rid @-> int @-> int @-> int @-> returning (void))
  let rwindow_center = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwindow_center" (rid @-> returning (void))
  let rwindow_set_inspector = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwindow_set_inspector" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rwindow_is_inspector_shown = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwindow_is_inspector_shown" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rwindow_get_inspector = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwindow_get_inspector" (rid @-> returning (rid))
  let rwindow_is_splash_screen = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwindow_is_splash_screen" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rwindow_request_redraw = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwindow_request_redraw" (rid @-> returning (void))
  let rwindow_set_continuous_redraw = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwindow_set_continuous_redraw" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rwindow_set_close_callback = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwindow_set_close_callback" (rid @-> r_window_close_callback @-> ptr void @-> returning (void))
  let rwindow_set_resize_callback = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwindow_set_resize_callback" (rid @-> r_window_resize_callback @-> ptr void @-> returning (void))
  let rwindow_set_drop_callback = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwindow_set_drop_callback" (rid @-> r_drop_callback @-> ptr void @-> returning (void))
  let rdrop_set_highlight_rect = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rdrop_set_highlight_rect" (float @-> float @-> float @-> float @-> returning (void))
  let rwindow_set_user_handle = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwindow_set_user_handle" (rid @-> ptr void @-> returning (void))
  let rwindow_get_user_handle = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwindow_get_user_handle" (rid @-> returning (ptr void))
  let rwindow_get_native_handle = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwindow_get_native_handle" (rid @-> ptr r_native_window @-> returning (Raven_common.Helpers.bool_typ))
  let rwindow_capture = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwindow_capture" (rid @-> ptr int @-> ptr int @-> returning (ptr uint8_t))
  let rwindow_get_focused_widget = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwindow_get_focused_widget" (rid @-> returning (rid))
  let rwindow_get_hovered_widget = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwindow_get_hovered_widget" (rid @-> returning (rid))
  let rwindow_get_mouse_position = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwindow_get_mouse_position" (rid @-> ptr float @-> ptr float @-> returning (void))
  let rwindow_inject_mouse_move = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwindow_inject_mouse_move" (rid @-> float @-> float @-> returning (void))
  let rwindow_inject_mouse_button = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwindow_inject_mouse_button" (rid @-> int @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rwindow_inject_mouse_wheel = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwindow_inject_mouse_wheel" (rid @-> float @-> float @-> returning (void))
  let rwindow_inject_key = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwindow_inject_key" (rid @-> int @-> Raven_common.Helpers.bool_typ @-> Raven_common.Helpers.bits_typ @-> returning (void))
  let rwindow_inject_text = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwindow_inject_text" (rid @-> string @-> returning (void))
  let rwindow_inject_composition = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwindow_inject_composition" (rid @-> string_opt @-> int @-> int @-> returning (void))
  let rwindow_inject_drag = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwindow_inject_drag" (rid @-> float @-> float @-> Raven_common.Helpers.bool_typ @-> returning (Raven_common.Helpers.bool_typ))
  let rwindow_inject_drop = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwindow_inject_drop" (rid @-> float @-> float @-> ptr (ptr char) @-> int @-> string @-> returning (Raven_common.Helpers.bool_typ))
  let rwindow_inject_drag_end = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwindow_inject_drag_end" (rid @-> int @-> returning (Raven_common.Helpers.bool_typ))
  let rwindow_inject_back = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwindow_inject_back" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rwindow_is_key_down = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwindow_is_key_down" (rid @-> int @-> returning (Raven_common.Helpers.bool_typ))
  let rwindow_is_mouse_button_down = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwindow_is_mouse_button_down" (rid @-> int @-> returning (Raven_common.Helpers.bool_typ))
  let rwindow_get_modifiers = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwindow_get_modifiers" (rid @-> returning (Raven_common.Helpers.bits_typ))
  let rwindow_is_mouse_inside = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwindow_is_mouse_inside" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rwindow_wants_text_input = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwindow_wants_text_input" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rwindow_get_text_input_info = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwindow_get_text_input_info" (rid @-> ptr r_text_input_info @-> returning (Raven_common.Helpers.bool_typ))
  let rwindow_get_text_input_text = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwindow_get_text_input_text" (rid @-> returning (string_opt))
  let rwindow_get_text_input_selection = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwindow_get_text_input_selection" (rid @-> ptr int @-> ptr int @-> returning (Raven_common.Helpers.bool_typ))
  let rwindow_set_text_input_selection = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwindow_set_text_input_selection" (rid @-> int @-> int @-> returning (Raven_common.Helpers.bool_typ))
  let rwindow_replace_text_input = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwindow_replace_text_input" (rid @-> int @-> int @-> string @-> returning (Raven_common.Helpers.bool_typ))
  let rwindow_get_text_composition = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwindow_get_text_composition" (rid @-> ptr int @-> ptr int @-> returning (string_opt))
  let rwindow_has_popup = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwindow_has_popup" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rwindow_get_text_input_rect = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwindow_get_text_input_rect" (rid @-> ptr int @-> ptr int @-> ptr int @-> ptr int @-> returning (Raven_common.Helpers.bool_typ))
  let rwindow_get_popup_count = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwindow_get_popup_count" (rid @-> returning (int))
  let rwindow_get_popup = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwindow_get_popup" (rid @-> int @-> returning (rid))
  let rwindow_set_tab_navigation = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwindow_set_tab_navigation" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rwindow_set_event_hook = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwindow_set_event_hook" (rid @-> r_window_event_hook @-> ptr void @-> returning (void))
  let rdrag_begin = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rdrag_begin" (rid @-> string @-> string @-> string @-> returning (Raven_common.Helpers.bool_typ))
  let rdrag_is_active = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rdrag_is_active" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rdrag_get_type = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rdrag_get_type" (rid @-> returning (string_opt))
  let rdrag_get_data = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rdrag_get_data" (rid @-> returning (string_opt))
  let rdrag_cancel = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rdrag_cancel" (rid @-> returning (void))
  let rdrag_begin_external = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rdrag_begin_external" (rid @-> ptr r_data_item @-> int @-> Raven_common.Helpers.bits_typ @-> r_drag_finished_callback @-> ptr void @-> returning (Raven_common.Helpers.bool_typ))
  let rdrag_set_image = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rdrag_set_image" (ptr uint8_t @-> int @-> int @-> returning (void))
  let rdrag_external_supported = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rdrag_external_supported" (void @-> returning (Raven_common.Helpers.bool_typ))
  let rdrag_external_is_active = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rdrag_external_is_active" (void @-> returning (Raven_common.Helpers.bool_typ))
  let rwindow_register_shortcut = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwindow_register_shortcut" (rid @-> int @-> Raven_common.Helpers.bits_typ @-> string @-> returning (void))
  let rwindow_unregister_shortcut = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwindow_unregister_shortcut" (rid @-> int @-> Raven_common.Helpers.bits_typ @-> returning (void))
  let rapp_set_id = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rapp_set_id" (string @-> returning (void))
  let rapp_get_id = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rapp_get_id" (void @-> returning (string_opt))
  let rwindow_set_remember = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwindow_set_remember" (rid @-> string_opt @-> returning (void))
  let rwindow_get_remember = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwindow_get_remember" (rid @-> returning (string_opt))
  let rwindow_save_state = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwindow_save_state" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rwindow_restore_state = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwindow_restore_state" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rwidget_set_remember = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwidget_set_remember" (rid @-> int @-> returning (void))
  let rwidget_get_remember = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwidget_get_remember" (rid @-> returning (int))
  let rstate_set_string = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rstate_set_string" (string @-> string_opt @-> returning (void))
  let rstate_get_string = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rstate_get_string" (string @-> string_opt @-> returning (string_opt))
  let rstate_clear = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rstate_clear" (void @-> returning (void))
  let rstate_save = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rstate_save" (void @-> returning (Raven_common.Helpers.bool_typ))
  let rstate_set_path = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rstate_set_path" (string_opt @-> returning (void))
  let rstate_get_path = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rstate_get_path" (void @-> returning (string_opt))
  let rstate_set_save_delay = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rstate_set_save_delay" (double @-> returning (void))
end

include Raw

let rwindow_create title ~width ~height ~flags =
  Raw.rwindow_create title width height flags

let rwindow_set_content ~window ~widget =
  Raw.rwindow_set_content window widget

let rwindow_get_title window =
  let result = Raw.rwindow_get_title window in
  Raven_common.Helpers.text_of_opt result

let rwindow_set_size window ~width ~height =
  Raw.rwindow_set_size window width height

let rwindow_get_size window =
  let width_out = allocate int (0) in
  let height_out = allocate int (0) in
  Raw.rwindow_get_size window width_out height_out;
  (!@width_out, !@height_out)

let rwindow_get_safe_area window =
  let insets_out = Raven_common.Helpers.make_zeroed Raven_common.Types.r_insets in
  Raw.rwindow_get_safe_area window (addr insets_out);
  insets_out

let rwindow_get_keyboard_area window =
  let insets_out = Raven_common.Helpers.make_zeroed Raven_common.Types.r_insets in
  Raw.rwindow_get_keyboard_area window (addr insets_out);
  insets_out

let rwindow_set_min_size window ~width ~height =
  Raw.rwindow_set_min_size window width height

let rwindow_set_position window ~x ~y =
  Raw.rwindow_set_position window x y

let rwindow_get_position window =
  let x_out = allocate int (0) in
  let y_out = allocate int (0) in
  Raw.rwindow_get_position window x_out y_out;
  (!@x_out, !@y_out)

let rwindow_get_framebuffer_size window =
  let width_out = allocate int (0) in
  let height_out = allocate int (0) in
  Raw.rwindow_get_framebuffer_size window width_out height_out;
  (!@width_out, !@height_out)

let rwindow_set_icon window rgba ~width ~height =
  Raw.rwindow_set_icon window rgba width height

let rwindow_set_clear_color window ~r ~g ~b ~a =
  Raw.rwindow_set_clear_color window r g b a

let rwindow_set_background ~window ~texture =
  Raw.rwindow_set_background window texture

let rwindow_get_theme window =
  let result = Raw.rwindow_get_theme window in
  Raven_common.Helpers.text_of_opt result

let rwindow_set_owner ~window ~owner =
  Raw.rwindow_set_owner window owner

let rwindow_set_picture_in_picture_layout window ~width ~height ~corner =
  Raw.rwindow_set_picture_in_picture_layout window width height corner

let rdrop_set_highlight_rect ~x ~y ~width ~height =
  Raw.rdrop_set_highlight_rect x y width height

let rwindow_get_native_handle window =
  let native_out = Raven_common.Helpers.make_zeroed Raven_common.Types.r_native_window in
  let result = Raw.rwindow_get_native_handle window (addr native_out) in
  (result, native_out)

let rwindow_capture window =
  let width_out = allocate int (0) in
  let height_out = allocate int (0) in
  let result = Raw.rwindow_capture window width_out height_out in
  (result, !@width_out, !@height_out)

let rwindow_get_mouse_position window =
  let x_out = allocate float (0.0) in
  let y_out = allocate float (0.0) in
  Raw.rwindow_get_mouse_position window x_out y_out;
  (!@x_out, !@y_out)

let rwindow_inject_mouse_move window ~x ~y =
  Raw.rwindow_inject_mouse_move window x y

let rwindow_inject_mouse_wheel window ~wheel_x ~wheel_y =
  Raw.rwindow_inject_mouse_wheel window wheel_x wheel_y

let rwindow_inject_composition window text ~selection_start ~selection_end =
  Raw.rwindow_inject_composition window text selection_start selection_end

let rwindow_inject_drag window ~x ~y inside =
  Raw.rwindow_inject_drag window x y inside

let rwindow_inject_drop window ~x ~y paths path_count text =
  Raw.rwindow_inject_drop window x y paths path_count text

let rwindow_get_text_input_info window =
  let info_out = Raven_common.Helpers.make_zeroed Raven_common.Types.r_text_input_info in
  let result = Raw.rwindow_get_text_input_info window (addr info_out) in
  (result, info_out)

let rwindow_get_text_input_selection window =
  let start_out = allocate int (0) in
  let end__out = allocate int (0) in
  let result = Raw.rwindow_get_text_input_selection window start_out end__out in
  (result, !@start_out, !@end__out)

let rwindow_set_text_input_selection window ~start ~end_ =
  Raw.rwindow_set_text_input_selection window start end_

let rwindow_replace_text_input window ~start ~end_ text =
  Raw.rwindow_replace_text_input window start end_ text

let rwindow_get_text_composition window =
  let selection_start_out = allocate int (0) in
  let selection_end_out = allocate int (0) in
  let result = Raw.rwindow_get_text_composition window selection_start_out selection_end_out in
  (result, !@selection_start_out, !@selection_end_out)

let rwindow_get_text_input_rect window =
  let x_out = allocate int (0) in
  let y_out = allocate int (0) in
  let width_out = allocate int (0) in
  let height_out = allocate int (0) in
  let result = Raw.rwindow_get_text_input_rect window x_out y_out width_out height_out in
  (result, !@x_out, !@y_out, !@width_out, !@height_out)

let rdrag_begin source ~type_ ~data ~label =
  Raw.rdrag_begin source type_ data label

let rdrag_begin_external source items ~count ~operations callback user_data =
  Raw.rdrag_begin_external source items count operations callback user_data

let rdrag_set_image rgba ~width ~height =
  Raw.rdrag_set_image rgba width height

let rwindow_register_shortcut window ~key ~modifiers action =
  Raw.rwindow_register_shortcut window key modifiers action

let rwindow_unregister_shortcut window ~key ~modifiers =
  Raw.rwindow_unregister_shortcut window key modifiers

let rapp_get_id () =
  let result = Raw.rapp_get_id () in
  Raven_common.Helpers.text_of_opt result

let rstate_get_path () =
  let result = Raw.rstate_get_path () in
  Raven_common.Helpers.text_of_opt result
