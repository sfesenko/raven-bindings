(* Generated from the C headers by tools/bindgen (Raven 0.3): do not edit. *)
[@@@warning "-33"]

open Ctypes
open Raven_common.Types

module Chunk1 (F : Ctypes.FOREIGN) = struct
  open F
  let rwindow_create = foreign "Rwindow_create" (string @-> int @-> int @-> Raven_common.Helpers.bits_typ @-> returning (rid))
  let rwindow_destroy = foreign "Rwindow_destroy" (rid @-> returning (void))
  let rwindow_is_valid = foreign "Rwindow_is_valid" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rwindow_get_count = foreign "Rwindow_get_count" (void @-> returning (int))
  let rwindow_get_at = foreign "Rwindow_get_at" (int @-> returning (rid))
  let rwindow_set_content = foreign "Rwindow_set_content" (rid @-> rid @-> returning (void))
  let rwindow_get_content = foreign "Rwindow_get_content" (rid @-> returning (rid))
  let rwindow_set_title = foreign "Rwindow_set_title" (rid @-> string @-> returning (void))
  let rwindow_get_title = foreign "Rwindow_get_title" (rid @-> returning (string_opt))
  let rwindow_set_size = foreign "Rwindow_set_size" (rid @-> int @-> int @-> returning (void))
  let rwindow_get_size = foreign "Rwindow_get_size" (rid @-> ptr int @-> ptr int @-> returning (void))
  let rwindow_get_safe_area = foreign "Rwindow_get_safe_area" (rid @-> ptr r_insets @-> returning (void))
  let rwindow_get_keyboard_area = foreign "Rwindow_get_keyboard_area" (rid @-> ptr r_insets @-> returning (void))
  let rwindow_set_keyboard_callback = foreign "Rwindow_set_keyboard_callback" (rid @-> r_keyboard_callback @-> ptr void @-> returning (void))
  let rwindow_clear_focus = foreign "Rwindow_clear_focus" (rid @-> returning (void))
  let rwindow_set_back_callback = foreign "Rwindow_set_back_callback" (rid @-> r_back_callback @-> ptr void @-> returning (void))
end

module Chunk2 (F : Ctypes.FOREIGN) = struct
  open F
  let rwindow_set_back_enabled = foreign "Rwindow_set_back_enabled" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rwindow_wants_back = foreign "Rwindow_wants_back" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rwindow_set_min_size = foreign "Rwindow_set_min_size" (rid @-> int @-> int @-> returning (void))
  let rwindow_set_position = foreign "Rwindow_set_position" (rid @-> int @-> int @-> returning (void))
  let rwindow_get_position = foreign "Rwindow_get_position" (rid @-> ptr int @-> ptr int @-> returning (void))
  let rwindow_get_framebuffer_size = foreign "Rwindow_get_framebuffer_size" (rid @-> ptr int @-> ptr int @-> returning (void))
  let rwindow_get_scale = foreign "Rwindow_get_scale" (rid @-> returning (float))
  let rwindow_show = foreign "Rwindow_show" (rid @-> returning (void))
  let rwindow_hide = foreign "Rwindow_hide" (rid @-> returning (void))
  let rwindow_focus = foreign "Rwindow_focus" (rid @-> returning (void))
  let rwindow_maximize = foreign "Rwindow_maximize" (rid @-> returning (void))
  let rwindow_minimize = foreign "Rwindow_minimize" (rid @-> returning (void))
  let rwindow_restore = foreign "Rwindow_restore" (rid @-> returning (void))
  let rwindow_is_maximized = foreign "Rwindow_is_maximized" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rwindow_is_minimized = foreign "Rwindow_is_minimized" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rwindow_is_active = foreign "Rwindow_is_active" (rid @-> returning (Raven_common.Helpers.bool_typ))
end

module Chunk3 (F : Ctypes.FOREIGN) = struct
  open F
  let rwindow_close = foreign "Rwindow_close" (rid @-> returning (void))
  let rwindow_begin_move = foreign "Rwindow_begin_move" (rid @-> returning (void))
  let rwindow_begin_resize = foreign "Rwindow_begin_resize" (rid @-> int @-> returning (void))
  let rwindow_set_icon = foreign "Rwindow_set_icon" (rid @-> ptr uint8_t @-> int @-> int @-> returning (void))
  let rwindow_set_clear_color = foreign "Rwindow_set_clear_color" (rid @-> float @-> float @-> float @-> float @-> returning (void))
  let rwindow_set_background = foreign "Rwindow_set_background" (rid @-> rid @-> returning (void))
  let rwindow_set_backdrop = foreign "Rwindow_set_backdrop" (rid @-> int @-> returning (Raven_common.Helpers.bool_typ))
  let rwindow_get_backdrop = foreign "Rwindow_get_backdrop" (rid @-> returning (int))
  let rwindow_set_theme = foreign "Rwindow_set_theme" (rid @-> string_opt @-> returning (Raven_common.Helpers.bool_typ))
  let rwindow_get_theme = foreign "Rwindow_get_theme" (rid @-> returning (string_opt))
  let rwindow_has_own_theme = foreign "Rwindow_has_own_theme" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rwindow_set_opacity = foreign "Rwindow_set_opacity" (rid @-> float @-> returning (Raven_common.Helpers.bool_typ))
  let rwindow_get_opacity = foreign "Rwindow_get_opacity" (rid @-> returning (float))
  let rwindow_set_topmost = foreign "Rwindow_set_topmost" (rid @-> Raven_common.Helpers.bool_typ @-> returning (Raven_common.Helpers.bool_typ))
  let rwindow_set_owner = foreign "Rwindow_set_owner" (rid @-> rid @-> returning (Raven_common.Helpers.bool_typ))
  let rwindow_get_owner = foreign "Rwindow_get_owner" (rid @-> returning (rid))
end

module Chunk4 (F : Ctypes.FOREIGN) = struct
  open F
  let rwindow_set_picture_in_picture = foreign "Rwindow_set_picture_in_picture" (rid @-> Raven_common.Helpers.bool_typ @-> returning (Raven_common.Helpers.bool_typ))
  let rwindow_is_picture_in_picture = foreign "Rwindow_is_picture_in_picture" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rwindow_set_picture_in_picture_layout = foreign "Rwindow_set_picture_in_picture_layout" (rid @-> int @-> int @-> int @-> returning (void))
  let rwindow_center = foreign "Rwindow_center" (rid @-> returning (void))
  let rwindow_set_inspector = foreign "Rwindow_set_inspector" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rwindow_is_inspector_shown = foreign "Rwindow_is_inspector_shown" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rwindow_get_inspector = foreign "Rwindow_get_inspector" (rid @-> returning (rid))
  let rwindow_is_splash_screen = foreign "Rwindow_is_splash_screen" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rwindow_request_redraw = foreign "Rwindow_request_redraw" (rid @-> returning (void))
  let rwindow_set_continuous_redraw = foreign "Rwindow_set_continuous_redraw" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rwindow_set_close_callback = foreign "Rwindow_set_close_callback" (rid @-> r_window_close_callback @-> ptr void @-> returning (void))
  let rwindow_set_resize_callback = foreign "Rwindow_set_resize_callback" (rid @-> r_window_resize_callback @-> ptr void @-> returning (void))
  let rwindow_set_drop_callback = foreign "Rwindow_set_drop_callback" (rid @-> r_drop_callback @-> ptr void @-> returning (void))
  let rdrop_set_highlight_rect = foreign "Rdrop_set_highlight_rect" (float @-> float @-> float @-> float @-> returning (void))
  let rwindow_set_user_handle = foreign "Rwindow_set_user_handle" (rid @-> ptr void @-> returning (void))
  let rwindow_get_user_handle = foreign "Rwindow_get_user_handle" (rid @-> returning (ptr void))
end

module Chunk5 (F : Ctypes.FOREIGN) = struct
  open F
  let rwindow_get_native_handle = foreign "Rwindow_get_native_handle" (rid @-> ptr r_native_window @-> returning (Raven_common.Helpers.bool_typ))
  let rwindow_capture = foreign "Rwindow_capture" (rid @-> ptr int @-> ptr int @-> returning (ptr uint8_t))
  let rwindow_get_focused_widget = foreign "Rwindow_get_focused_widget" (rid @-> returning (rid))
  let rwindow_get_hovered_widget = foreign "Rwindow_get_hovered_widget" (rid @-> returning (rid))
  let rwindow_get_mouse_position = foreign "Rwindow_get_mouse_position" (rid @-> ptr float @-> ptr float @-> returning (void))
  let rwindow_inject_mouse_move = foreign "Rwindow_inject_mouse_move" (rid @-> float @-> float @-> returning (void))
  let rwindow_inject_mouse_button = foreign "Rwindow_inject_mouse_button" (rid @-> int @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rwindow_inject_mouse_wheel = foreign "Rwindow_inject_mouse_wheel" (rid @-> float @-> float @-> returning (void))
  let rwindow_inject_key = foreign "Rwindow_inject_key" (rid @-> int @-> Raven_common.Helpers.bool_typ @-> Raven_common.Helpers.bits_typ @-> returning (void))
  let rwindow_inject_text = foreign "Rwindow_inject_text" (rid @-> string @-> returning (void))
  let rwindow_inject_composition = foreign "Rwindow_inject_composition" (rid @-> string_opt @-> int @-> int @-> returning (void))
  let rwindow_inject_drag = foreign "Rwindow_inject_drag" (rid @-> float @-> float @-> Raven_common.Helpers.bool_typ @-> returning (Raven_common.Helpers.bool_typ))
  let rwindow_inject_drop = foreign "Rwindow_inject_drop" (rid @-> float @-> float @-> ptr (ptr char) @-> int @-> string @-> returning (Raven_common.Helpers.bool_typ))
  let rwindow_inject_drag_end = foreign "Rwindow_inject_drag_end" (rid @-> int @-> returning (Raven_common.Helpers.bool_typ))
  let rwindow_inject_back = foreign "Rwindow_inject_back" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rwindow_is_key_down = foreign "Rwindow_is_key_down" (rid @-> int @-> returning (Raven_common.Helpers.bool_typ))
end

module Chunk6 (F : Ctypes.FOREIGN) = struct
  open F
  let rwindow_is_mouse_button_down = foreign "Rwindow_is_mouse_button_down" (rid @-> int @-> returning (Raven_common.Helpers.bool_typ))
  let rwindow_get_modifiers = foreign "Rwindow_get_modifiers" (rid @-> returning (Raven_common.Helpers.bits_typ))
  let rwindow_is_mouse_inside = foreign "Rwindow_is_mouse_inside" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rwindow_wants_text_input = foreign "Rwindow_wants_text_input" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rwindow_get_text_input_info = foreign "Rwindow_get_text_input_info" (rid @-> ptr r_text_input_info @-> returning (Raven_common.Helpers.bool_typ))
  let rwindow_get_text_input_text = foreign "Rwindow_get_text_input_text" (rid @-> returning (string_opt))
  let rwindow_get_text_input_selection = foreign "Rwindow_get_text_input_selection" (rid @-> ptr int @-> ptr int @-> returning (Raven_common.Helpers.bool_typ))
  let rwindow_set_text_input_selection = foreign "Rwindow_set_text_input_selection" (rid @-> int @-> int @-> returning (Raven_common.Helpers.bool_typ))
  let rwindow_replace_text_input = foreign "Rwindow_replace_text_input" (rid @-> int @-> int @-> string @-> returning (Raven_common.Helpers.bool_typ))
  let rwindow_get_text_composition = foreign "Rwindow_get_text_composition" (rid @-> ptr int @-> ptr int @-> returning (string_opt))
  let rwindow_has_popup = foreign "Rwindow_has_popup" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rwindow_get_text_input_rect = foreign "Rwindow_get_text_input_rect" (rid @-> ptr int @-> ptr int @-> ptr int @-> ptr int @-> returning (Raven_common.Helpers.bool_typ))
  let rwindow_get_popup_count = foreign "Rwindow_get_popup_count" (rid @-> returning (int))
  let rwindow_get_popup = foreign "Rwindow_get_popup" (rid @-> int @-> returning (rid))
  let rwindow_set_tab_navigation = foreign "Rwindow_set_tab_navigation" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rwindow_set_event_hook = foreign "Rwindow_set_event_hook" (rid @-> r_window_event_hook @-> ptr void @-> returning (void))
end

module Chunk7 (F : Ctypes.FOREIGN) = struct
  open F
  let rdrag_begin = foreign "Rdrag_begin" (rid @-> string @-> string @-> string @-> returning (Raven_common.Helpers.bool_typ))
  let rdrag_is_active = foreign "Rdrag_is_active" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rdrag_get_type = foreign "Rdrag_get_type" (rid @-> returning (string_opt))
  let rdrag_get_data = foreign "Rdrag_get_data" (rid @-> returning (string_opt))
  let rdrag_cancel = foreign "Rdrag_cancel" (rid @-> returning (void))
  let rdrag_begin_external = foreign "Rdrag_begin_external" (rid @-> ptr r_data_item @-> int @-> Raven_common.Helpers.bits_typ @-> r_drag_finished_callback @-> ptr void @-> returning (Raven_common.Helpers.bool_typ))
  let rdrag_set_image = foreign "Rdrag_set_image" (ptr uint8_t @-> int @-> int @-> returning (void))
  let rdrag_external_supported = foreign "Rdrag_external_supported" (void @-> returning (Raven_common.Helpers.bool_typ))
  let rdrag_external_is_active = foreign "Rdrag_external_is_active" (void @-> returning (Raven_common.Helpers.bool_typ))
  let rwindow_register_shortcut = foreign "Rwindow_register_shortcut" (rid @-> int @-> Raven_common.Helpers.bits_typ @-> string @-> returning (void))
  let rwindow_unregister_shortcut = foreign "Rwindow_unregister_shortcut" (rid @-> int @-> Raven_common.Helpers.bits_typ @-> returning (void))
  let rapp_set_id = foreign "Rapp_set_id" (string @-> returning (void))
  let rapp_get_id = foreign "Rapp_get_id" (void @-> returning (string_opt))
  let rwindow_set_remember = foreign "Rwindow_set_remember" (rid @-> string_opt @-> returning (void))
  let rwindow_get_remember = foreign "Rwindow_get_remember" (rid @-> returning (string_opt))
  let rwindow_save_state = foreign "Rwindow_save_state" (rid @-> returning (Raven_common.Helpers.bool_typ))
end

module Chunk8 (F : Ctypes.FOREIGN) = struct
  open F
  let rwindow_restore_state = foreign "Rwindow_restore_state" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rwidget_set_remember = foreign "Rwidget_set_remember" (rid @-> int @-> returning (void))
  let rwidget_get_remember = foreign "Rwidget_get_remember" (rid @-> returning (int))
  let rstate_set_string = foreign "Rstate_set_string" (string @-> string_opt @-> returning (void))
  let rstate_get_string = foreign "Rstate_get_string" (string @-> string_opt @-> returning (string_opt))
  let rstate_clear = foreign "Rstate_clear" (void @-> returning (void))
  let rstate_save = foreign "Rstate_save" (void @-> returning (Raven_common.Helpers.bool_typ))
  let rstate_set_path = foreign "Rstate_set_path" (string_opt @-> returning (void))
  let rstate_get_path = foreign "Rstate_get_path" (void @-> returning (string_opt))
  let rstate_set_save_delay = foreign "Rstate_set_save_delay" (double @-> returning (void))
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
  module Part6 = Chunk6(F)
  include Part6
  module Part7 = Chunk7(F)
  include Part7
  module Part8 = Chunk8(F)
  include Part8
end
