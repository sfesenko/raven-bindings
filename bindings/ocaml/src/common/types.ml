(* Generated from the C headers by tools/bindgen (Raven 0.3): do not edit. *)
[@@@warning "-32-50"]

open Ctypes

type rid = Unsigned.uint32
and ruint = Unsigned.uint32
and r_backend = int
and r_error = int
and r_severity = int
and r_app_event = int
and r_window_flags = int
and r_picture_in_picture_corner = int
and r_backdrop = int
and r_window_system = int
and r_remember = int
and r_text_input_type = int
and r_return_key = int
and r_window_edge = int
and r_mouse_button = int
and r_modifier = int
and r_cursor = int
and r_key = int
and r_event_type = int
and r_drop_phase = int
and r_drag_operation = int
and r_touch_mode = int
and r_touch_phase = int
and r_pen_phase = int
and r_pen_button = int
and r_gesture_phase = int
and r_gesture_kind = int
and r_gesture_device = int
and r_look = int
and r_theme = int
and r_material = int
and r_color_role = int
and r_metric = int
and r_font_style = int
and r_filter_type = int
and r_widget_type = int
and rh_align = int
and rv_align = int
and r_visibility = int
and r_transition = int
and r_orientation = int
and r_blur_style = int
and r_direction = int
and r_text_align = int
and r_toast_kind = int
and r_toast_queue = int
and r_button_style = int
and r_checkbox_style = int
and r_stretch = int
and r_plot_axis = int
and r_pdf_fit = int
and r_pdf_status = int
and r_pdf_font = int
and r_pdf_paint = int
and r_pdf_text_style = int
and r_pdf_print_flags = int
and r_map_tile_state = int
and r_plot_scale = int
and r_plot_line = int
and r_plot_marker = int
and r_plot_legend = int
and r_chart_kind = int
and r_system_web_view_event = int
and r_media_state = int
and r_media_event = int
and r_lottie_event = int
and r_table_selection_mode = int
and r_table_column_kind = int
and r_date_selection_mode = int
and r_syntax = int
and r_language_flags = int
and r_token = int
and r_search_flags = int
and r_marker_kind = int
and r_rich_text_style = int
and r_rich_text_block = int
and r_header_buttons = int
and r_taskbar_progress = int
and r_dock_side = int
and r_dock_float_mode = int
and r_visual_preset = int
and r_timeline_item = int
and r_block_shape = int
and r_block_place = int
and r_diff_view_mode = int
and r_diff_side = int
and r_diff_row_kind = int
and r_diff_flags = int
and r_mermaid_kind = int
and r_mermaid_fit = int
and r_notification_urgency = int
and r_notification_event = int
and r_notification_feature = int
and r_file_dialog_flags = int
and r_file_browser_mode = int
and r_message_buttons = int
and r_message_result = int
and r_permission = int
and r_permission_status = int
and r_device_result = int
and r_haptic = int
and r_device_request = int
and r_motion = int
and r_effect = int
and r_shader_flags = int
and r_xml_value_type = int
and r_clock = int
and r_color_filter = int
and r_accessible_role = int
and r_host_service = int
and r_golden_status = int
and r_action_context
and r_painter
and r_init_desc
and r_allocator
and r_memory_stats
and r_frame_stats
and r_data_item
and r_insets
and r_text_input_info
and r_native_window
and r_event
and r_drop_event
and r_touch_settings
and r_touch_event
and r_pen_event
and r_gesture_event
and r_pdf_print_desc
and r_tile_item
and r_tile_section
and r_language_desc
and r_jump_task
and r_notification_action
and r_notification_desc
and r_file_filter
and r_file_dialog_desc
and r_picked_file
and r_share_desc
and r_viewport_draw_info
and r_spring
and r_shader_look
and r_xml_error
and r_xml_attribute_info
and r_accessibility_settings
and r_host_service_request
and r_host_platform_desc
and r_golden_options
and r_golden_result

(* Raven calls callbacks from the thread that drives it, from its render
   thread and from worker threads: each callback type below takes the
   OCaml runtime lock and registers its thread, so an OCaml closure may
   be called from any of them. The binding retains the closures given to
   Core.action_bind, Core.action_bind_with_parameters,
   Core.action_set_default_handler, Core.timer_start and
   Core.error_set_callback; the value given to any other callback setter
   must be kept reachable by the caller while Raven may call it. An
   exception that escapes a raw callback unwinds into Raven's C frames:
   wrap its handler in Raven.Raw.Helpers.protect. *)
and r_frame_callback = float -> unit ptr -> unit
and r_app_event_callback = int -> unit ptr -> unit
and r_task_callback = unit ptr -> unit
and r_parallel_range_callback = Unsigned.uint32 -> Unsigned.uint32 -> unit ptr -> unit
and r_timer_callback = rid -> unit ptr -> unit
and r_action_callback = rid -> string -> unit ptr -> unit
and r_action_parameters_callback = r_action_context structure ptr -> unit ptr -> unit
and r_error_callback = int -> int -> string -> unit
and r_device_reset_callback = unit ptr -> unit
and r_keyboard_callback = rid -> int -> float -> unit ptr -> unit
and r_drop_callback = rid -> r_drop_event structure ptr -> unit ptr -> int
and r_drag_finished_callback = rid -> int -> unit ptr -> unit
and r_back_callback = rid -> unit ptr -> int
and r_window_close_callback = rid -> unit ptr -> int
and r_window_resize_callback = rid -> int -> int -> unit ptr -> unit
and r_window_event_hook = rid -> r_event structure ptr -> unit ptr -> int
and r_touch_callback = rid -> r_touch_event structure ptr -> unit ptr -> int
and r_pen_callback = rid -> r_pen_event structure ptr -> unit ptr -> int
and r_gesture_callback = rid -> r_gesture_event structure ptr -> unit ptr -> int
and r_widget_destroy_callback = rid -> unit ptr -> unit
and r_widget_event_callback = rid -> r_event structure ptr -> unit ptr -> int
and r_tab_changed_callback = rid -> int -> unit ptr -> unit
and r_tab_close_callback = rid -> int -> rid -> unit ptr -> int
and r_expander_changed_callback = rid -> int -> unit ptr -> unit
and r_label_link_callback = rid -> string -> unit ptr -> unit
and r_button_clicked_callback = rid -> unit ptr -> unit
and r_checkbox_changed_callback = rid -> int -> unit ptr -> unit
and r_slider_changed_callback = rid -> float -> unit ptr -> unit
and r_image_finished_callback = rid -> unit ptr -> unit
and r_lottie_callback = rid -> int -> unit ptr -> unit
and r_text_changed_callback = rid -> string -> unit ptr -> unit
and r_spin_box_changed_callback = rid -> float -> unit ptr -> unit
and r_combo_box_changed_callback = rid -> int -> unit ptr -> unit
and r_combo_box_text_callback = rid -> string -> unit ptr -> unit
and r_list_item_text_callback = rid -> int -> unit ptr -> char ptr
and r_list_item_color_callback = rid -> int -> float ptr -> float ptr -> float ptr -> float ptr -> unit ptr -> int
and r_list_event_callback = rid -> int -> unit ptr -> unit
and r_tree_event_callback = rid -> rid -> unit ptr -> unit
and r_tree_context_callback = rid -> rid -> float -> float -> unit ptr -> unit
and r_menu_item_clicked_callback = rid -> unit ptr -> unit
and r_tile_section_callback = rid -> int -> r_tile_section structure ptr -> unit ptr -> unit
and r_tile_item_callback = rid -> int -> r_tile_item structure ptr -> unit ptr -> unit
and r_tile_event_callback = rid -> int -> unit ptr -> unit
and r_tile_context_callback = rid -> int -> float -> float -> unit ptr -> unit
and r_tile_drag_data_callback = rid -> unit ptr -> char ptr
and r_table_cell_text_callback = rid -> int -> int -> unit ptr -> char ptr
and r_table_cell_color_callback = rid -> int -> int -> float ptr -> float ptr -> float ptr -> float ptr -> unit ptr -> int
and r_table_event_callback = rid -> int -> unit ptr -> unit
and r_table_sort_callback = rid -> int -> int -> unit ptr -> unit
and r_table_cell_edited_callback = rid -> int -> int -> string -> unit ptr -> int
and r_tree_table_expand_callback = rid -> int -> int -> unit ptr -> unit
and r_tree_table_child_count_callback = rid -> int -> unit ptr -> int
and r_tree_table_child_callback = rid -> int -> int -> unit ptr -> int
and r_tree_table_has_children_callback = rid -> int -> unit ptr -> int
and r_tree_table_node_text_callback = rid -> int -> int -> unit ptr -> char ptr
and r_tree_table_node_icon_callback = rid -> int -> unit ptr -> rid
and r_date_changed_callback = rid -> int -> int -> int -> unit ptr -> unit
and r_date_selection_callback = rid -> int -> int -> int -> int -> int -> int -> unit ptr -> unit
and r_time_changed_callback = rid -> int -> int -> int -> unit ptr -> unit
and r_toast_callback = rid -> unit ptr -> unit
and r_breadcrumb_callback = rid -> int -> unit ptr -> unit
and r_rating_changed_callback = rid -> float -> unit ptr -> unit
and r_page_changed_callback = rid -> int -> unit ptr -> unit
and r_plot_view_callback = rid -> unit ptr -> unit
and r_plot_drag_line_callback = rid -> int -> float -> unit ptr -> unit
and r_plot_series_callback = rid -> int -> int -> unit ptr -> unit
and r_chart_slice_callback = rid -> int -> int -> unit ptr -> unit
and r_chart_cell_callback = rid -> int -> int -> float -> unit ptr -> unit
and r_pdf_page_changed_callback = rid -> int -> unit ptr -> unit
and r_carousel_page_changed_callback = rid -> int -> unit ptr -> unit
and r_map_tile_callback = rid -> int -> int -> int -> unit ptr -> unit
and r_map_marker_callback = rid -> int -> unit ptr -> unit
and r_map_view_callback = rid -> float -> float -> float -> unit ptr -> unit
and r_system_web_view_result_callback = rid -> string option -> string option -> unit ptr -> unit
and r_system_web_view_message_callback = rid -> string -> unit ptr -> unit
and r_system_web_view_event_callback = rid -> int -> unit ptr -> unit
and r_media_event_callback = rid -> int -> unit ptr -> unit
and r_video_view_fullscreen_callback = rid -> int -> unit ptr -> unit
and r_text_editor_zoom_callback = rid -> float -> unit ptr -> unit
and r_completion_callback = rid -> string -> unit ptr -> unit
and r_text_editor_hover_callback = rid -> int -> int -> unit ptr -> char ptr
and r_text_editor_changed_callback = rid -> unit ptr -> unit
and r_rich_text_changed_callback = rid -> unit ptr -> unit
and r_rich_text_link_callback = rid -> string -> unit ptr -> unit
and r_tray_clicked_callback = rid -> int -> unit ptr -> unit
and r_dock_close_callback = rid -> rid -> unit ptr -> int
and r_dock_float_window_callback = rid -> rid -> rid -> rid -> unit ptr -> rid
and r_dock_changed_callback = rid -> unit ptr -> unit
and r_island_changed_callback = rid -> int -> unit ptr -> unit
and r_color_changed_callback = rid -> float -> float -> float -> float -> unit ptr -> unit
and r_timeline_time_callback = rid -> float -> unit ptr -> unit
and r_timeline_item_callback = rid -> int -> unit ptr -> unit
and r_node_graph_connect_callback = rid -> int -> int -> unit ptr -> int
and r_node_graph_item_callback = rid -> int -> unit ptr -> unit
and r_node_graph_context_callback = rid -> int -> float -> float -> unit ptr -> unit
and r_node_graph_point_callback = rid -> int -> float -> float -> unit ptr -> unit
and r_block_editor_callback = rid -> int -> unit ptr -> unit
and r_block_editor_context_callback = rid -> int -> float -> float -> unit ptr -> unit
and r_diff_view_line_callback = rid -> int -> int -> int -> unit ptr -> unit
and r_dialog_closed_callback = rid -> int -> unit ptr -> unit
and r_file_browser_callback = rid -> string -> unit ptr -> unit
and r_notification_fallback = string -> string -> int -> unit ptr -> unit
and r_notification_clicked_callback = unit ptr -> unit
and r_notification_callback = string -> int -> string option -> unit ptr -> unit
and r_permission_callback = int -> int -> unit ptr -> unit
and r_device_callback = int -> r_picked_file structure ptr -> int -> unit ptr -> unit
and r_device_restored_callback = int -> int -> r_picked_file structure ptr -> int -> unit ptr -> unit
and r_viewport_draw_callback = r_viewport_draw_info structure ptr -> unit ptr -> unit
and r_viewport_resize_callback = rid -> int -> int -> unit ptr -> unit
and r_paint_callback = rid -> r_painter structure ptr -> float -> float -> unit ptr -> unit
and r_measure_callback = rid -> float ptr -> float ptr -> unit ptr -> unit
and r_xml_reload_callback = string -> int -> unit ptr -> unit
and r_xml_tag_create_callback = string -> unit ptr -> rid
and r_xml_tag_attribute_callback = rid -> string -> string -> unit ptr -> int
and r_script_log_callback = string -> unit ptr -> unit
and r_script_diagnostic_callback = int -> string -> string option -> int -> int -> string -> unit ptr -> unit
and r_locale_changed_callback = string -> unit ptr -> unit
and r_accessible_press_callback = rid -> unit ptr -> unit

let rid : rid typ = uint32_t
let ruint : ruint typ = uint32_t

let r_backend : r_backend typ = int
let r_backend_default : r_backend = 0
let r_backend_vulkan : r_backend = 1
let r_backend_null : r_backend = 2
let r_backend_custom : r_backend = 3
let r_backend_webgl : r_backend = 4
let r_backend_metal : r_backend = 5

let r_error : r_error typ = int
let r_no_error : r_error = 112
let r_error_invalid_id : r_error = 113
let r_error_invalid_enum : r_error = 114
let r_error_invalid_value : r_error = 115
let r_error_invalid_operation : r_error = 116
let r_error_backend : r_error = 117
let r_error_platform : r_error = 118
let r_error_out_of_memory : r_error = 119
let r_error_invalid_file_format : r_error = 120
let r_error_file_not_found : r_error = 121
let r_error_xml : r_error = 122
let r_error_wrong_thread : r_error = 123
let r_error_script : r_error = 124

let r_severity : r_severity typ = int
let r_severity_weak_warning : r_severity = 128
let r_severity_warning : r_severity = 129
let r_severity_error : r_severity = 130
let r_severity_fatal : r_severity = 131

let r_app_event : r_app_event typ = int
let r_app_will_pause : r_app_event = 2944
let r_app_did_pause : r_app_event = 2945
let r_app_will_resume : r_app_event = 2946
let r_app_did_resume : r_app_event = 2947
let r_app_low_memory : r_app_event = 2948
let r_app_will_terminate : r_app_event = 2949

let r_window_flags : r_window_flags typ = int
let r_window_default : r_window_flags = 0
let r_window_no_resize : r_window_flags = 1
let r_window_hidden : r_window_flags = 2
let r_window_borderless : r_window_flags = 4
let r_window_maximized : r_window_flags = 8
let r_window_custom_header : r_window_flags = 16
let r_window_transparent : r_window_flags = 32
let r_window_splash_screen : r_window_flags = 64

let r_picture_in_picture_corner : r_picture_in_picture_corner typ = int
let r_pip_bottom_right : r_picture_in_picture_corner = 1920
let r_pip_bottom_left : r_picture_in_picture_corner = 1921
let r_pip_top_right : r_picture_in_picture_corner = 1922
let r_pip_top_left : r_picture_in_picture_corner = 1923

let r_backdrop : r_backdrop typ = int
let r_backdrop_none : r_backdrop = 1024
let r_backdrop_transparent : r_backdrop = 1025
let r_backdrop_blur : r_backdrop = 1026
let r_backdrop_acrylic : r_backdrop = 1027
let r_backdrop_mica : r_backdrop = 1028

let r_window_system : r_window_system typ = int
let r_window_system_none : r_window_system = 144
let r_window_system_win32 : r_window_system = 145
let r_window_system_x11 : r_window_system = 146
let r_window_system_wayland : r_window_system = 147
let r_window_system_cocoa : r_window_system = 148
let r_window_system_emscripten : r_window_system = 149
let r_window_system_android : r_window_system = 150
let r_window_system_uikit : r_window_system = 151

let r_remember : r_remember typ = int
let r_remember_default : r_remember = 3344
let r_remember_always : r_remember = 3345
let r_remember_never : r_remember = 3346

let r_text_input_type : r_text_input_type typ = int
let r_text_input_type_text : r_text_input_type = 2912
let r_text_input_type_email : r_text_input_type = 2913
let r_text_input_type_number : r_text_input_type = 2914
let r_text_input_type_decimal : r_text_input_type = 2915
let r_text_input_type_phone : r_text_input_type = 2916
let r_text_input_type_url : r_text_input_type = 2917
let r_text_input_type_search : r_text_input_type = 2918

let r_return_key : r_return_key typ = int
let r_return_key_default : r_return_key = 2928
let r_return_key_done : r_return_key = 2929
let r_return_key_go : r_return_key = 2930
let r_return_key_next : r_return_key = 2931
let r_return_key_search : r_return_key = 2932
let r_return_key_send : r_return_key = 2933

let r_window_edge : r_window_edge typ = int
let r_edge_left : r_window_edge = 208
let r_edge_right : r_window_edge = 209
let r_edge_top : r_window_edge = 210
let r_edge_bottom : r_window_edge = 211
let r_edge_top_left : r_window_edge = 212
let r_edge_top_right : r_window_edge = 213
let r_edge_bottom_left : r_window_edge = 214
let r_edge_bottom_right : r_window_edge = 215

let r_mouse_button : r_mouse_button typ = int
let r_mouse_left : r_mouse_button = 0
let r_mouse_right : r_mouse_button = 1
let r_mouse_middle : r_mouse_button = 2
let r_mouse_x1 : r_mouse_button = 3
let r_mouse_x2 : r_mouse_button = 4

let r_modifier : r_modifier typ = int
let r_mod_shift : r_modifier = 1
let r_mod_ctrl : r_modifier = 2
let r_mod_alt : r_modifier = 4
let r_mod_super : r_modifier = 8

let r_cursor : r_cursor typ = int
let r_cursor_arrow : r_cursor = 176
let r_cursor_ibeam : r_cursor = 177
let r_cursor_hand : r_cursor = 178
let r_cursor_crosshair : r_cursor = 179
let r_cursor_resize_h : r_cursor = 180
let r_cursor_resize_v : r_cursor = 181
let r_cursor_resize_nwse : r_cursor = 182
let r_cursor_resize_nesw : r_cursor = 183
let r_cursor_move : r_cursor = 184
let r_cursor_not_allowed : r_cursor = 185
let r_cursor_none : r_cursor = 186

let r_key : r_key typ = int
let r_key_unknown : r_key = 0
let r_key_space : r_key = 32
let r_key_apostrophe : r_key = 39
let r_key_comma : r_key = 44
let r_key_minus : r_key = 45
let r_key_period : r_key = 46
let r_key_slash : r_key = 47
let r_key_0 : r_key = 48
let r_key_1 : r_key = 49
let r_key_2 : r_key = 50
let r_key_3 : r_key = 51
let r_key_4 : r_key = 52
let r_key_5 : r_key = 53
let r_key_6 : r_key = 54
let r_key_7 : r_key = 55
let r_key_8 : r_key = 56
let r_key_9 : r_key = 57
let r_key_semicolon : r_key = 59
let r_key_equal : r_key = 61
let r_key_a : r_key = 65
let r_key_b : r_key = 66
let r_key_c : r_key = 67
let r_key_d : r_key = 68
let r_key_e : r_key = 69
let r_key_f : r_key = 70
let r_key_g : r_key = 71
let r_key_h : r_key = 72
let r_key_i : r_key = 73
let r_key_j : r_key = 74
let r_key_k : r_key = 75
let r_key_l : r_key = 76
let r_key_m : r_key = 77
let r_key_n : r_key = 78
let r_key_o : r_key = 79
let r_key_p : r_key = 80
let r_key_q : r_key = 81
let r_key_r : r_key = 82
let r_key_s : r_key = 83
let r_key_t : r_key = 84
let r_key_u : r_key = 85
let r_key_v : r_key = 86
let r_key_w : r_key = 87
let r_key_x : r_key = 88
let r_key_y : r_key = 89
let r_key_z : r_key = 90
let r_key_left_bracket : r_key = 91
let r_key_backslash : r_key = 92
let r_key_right_bracket : r_key = 93
let r_key_grave : r_key = 96
let r_key_escape : r_key = 256
let r_key_enter : r_key = 257
let r_key_tab : r_key = 258
let r_key_backspace : r_key = 259
let r_key_insert : r_key = 260
let r_key_delete : r_key = 261
let r_key_right : r_key = 262
let r_key_left : r_key = 263
let r_key_down : r_key = 264
let r_key_up : r_key = 265
let r_key_page_up : r_key = 266
let r_key_page_down : r_key = 267
let r_key_home : r_key = 268
let r_key_end : r_key = 269
let r_key_caps_lock : r_key = 270
let r_key_print_screen : r_key = 271
let r_key_pause : r_key = 272
let r_key_f1 : r_key = 273
let r_key_f2 : r_key = 274
let r_key_f3 : r_key = 275
let r_key_f4 : r_key = 276
let r_key_f5 : r_key = 277
let r_key_f6 : r_key = 278
let r_key_f7 : r_key = 279
let r_key_f8 : r_key = 280
let r_key_f9 : r_key = 281
let r_key_f10 : r_key = 282
let r_key_f11 : r_key = 283
let r_key_f12 : r_key = 284
let r_key_kp_0 : r_key = 285
let r_key_kp_1 : r_key = 286
let r_key_kp_2 : r_key = 287
let r_key_kp_3 : r_key = 288
let r_key_kp_4 : r_key = 289
let r_key_kp_5 : r_key = 290
let r_key_kp_6 : r_key = 291
let r_key_kp_7 : r_key = 292
let r_key_kp_8 : r_key = 293
let r_key_kp_9 : r_key = 294
let r_key_kp_decimal : r_key = 295
let r_key_kp_divide : r_key = 296
let r_key_kp_multiply : r_key = 297
let r_key_kp_subtract : r_key = 298
let r_key_kp_add : r_key = 299
let r_key_kp_enter : r_key = 300
let r_key_left_shift : r_key = 301
let r_key_left_ctrl : r_key = 302
let r_key_left_alt : r_key = 303
let r_key_left_super : r_key = 304
let r_key_right_shift : r_key = 305
let r_key_right_ctrl : r_key = 306
let r_key_right_alt : r_key = 307
let r_key_right_super : r_key = 308
let r_key_menu : r_key = 309
let r_key_count : r_key = 310

let r_event_type : r_event_type typ = int
let r_event_none : r_event_type = 192
let r_event_mouse_move : r_event_type = 193
let r_event_mouse_down : r_event_type = 194
let r_event_mouse_up : r_event_type = 195
let r_event_mouse_wheel : r_event_type = 196
let r_event_mouse_enter : r_event_type = 197
let r_event_mouse_leave : r_event_type = 198
let r_event_key_down : r_event_type = 199
let r_event_key_up : r_event_type = 200
let r_event_text : r_event_type = 201
let r_event_focus_gained : r_event_type = 202
let r_event_focus_lost : r_event_type = 203

let r_drop_phase : r_drop_phase typ = int
let r_drop_enter : r_drop_phase = 224
let r_drop_move : r_drop_phase = 225
let r_drop_leave : r_drop_phase = 226
let r_drop_dropped : r_drop_phase = 227

let r_drag_operation : r_drag_operation typ = int
let r_drag_operation_none : r_drag_operation = 0
let r_drag_operation_copy : r_drag_operation = 1
let r_drag_operation_move : r_drag_operation = 2
let r_drag_operation_link : r_drag_operation = 4

let r_touch_mode : r_touch_mode typ = int
let r_touch_mode_auto : r_touch_mode = 1152
let r_touch_mode_scroll : r_touch_mode = 1153
let r_touch_mode_mouse : r_touch_mode = 1154
let r_touch_mode_none : r_touch_mode = 1155

let r_touch_phase : r_touch_phase typ = int
let r_touch_down : r_touch_phase = 1168
let r_touch_move : r_touch_phase = 1169
let r_touch_up : r_touch_phase = 1170
let r_touch_cancel : r_touch_phase = 1171

let r_pen_phase : r_pen_phase typ = int
let r_pen_down : r_pen_phase = 1184
let r_pen_move : r_pen_phase = 1185
let r_pen_up : r_pen_phase = 1186
let r_pen_hover : r_pen_phase = 1187
let r_pen_leave : r_pen_phase = 1188

let r_pen_button : r_pen_button typ = int
let r_pen_button_barrel : r_pen_button = 1
let r_pen_button_barrel2 : r_pen_button = 2

let r_gesture_phase : r_gesture_phase typ = int
let r_gesture_begin : r_gesture_phase = 1200
let r_gesture_update : r_gesture_phase = 1201
let r_gesture_end : r_gesture_phase = 1202

let r_gesture_kind : r_gesture_kind typ = int
let r_gesture_pinch : r_gesture_kind = 1216
let r_gesture_swipe : r_gesture_kind = 1217

let r_gesture_device : r_gesture_device typ = int
let r_gesture_device_touchscreen : r_gesture_device = 1232
let r_gesture_device_trackpad : r_gesture_device = 1233

let r_look : r_look typ = int
let r_look_raven_dark : r_look = 224
let r_look_raven_light : r_look = 225
let r_look_raven_glass_dark : r_look = 226
let r_look_raven_glass_light : r_look = 227
let r_look_raven_high_contrast_dark : r_look = 228
let r_look_raven_high_contrast_light : r_look = 229
let r_look_windows_dark : r_look = 230
let r_look_windows_light : r_look = 231
let r_look_macos_dark : r_look = 232
let r_look_macos_light : r_look = 233
let r_look_gnome_dark : r_look = 234
let r_look_gnome_light : r_look = 235
let r_look_native_dark : r_look = 236
let r_look_native_light : r_look = 237
let r_look_macos_glass_dark : r_look = 238
let r_look_macos_glass_light : r_look = 239

let r_theme : r_theme typ = int
let r_theme_dark : r_theme = 224
let r_theme_light : r_theme = 225
let r_theme_glass_dark : r_theme = 226
let r_theme_glass_light : r_theme = 227
let r_theme_high_contrast_dark : r_theme = 228
let r_theme_high_contrast_light : r_theme = 229

let r_material : r_material typ = int
let r_material_solid : r_material = 736
let r_material_glass : r_material = 737
let r_material_frosted_glass : r_material = 738
let r_material_tinted_glass : r_material = 739
let r_material_default : r_material = 740

let r_color_role : r_color_role typ = int
let r_color_window : r_color_role = 256
let r_color_panel : r_color_role = 257
let r_color_border : r_color_role = 258
let r_color_text : r_color_role = 259
let r_color_text_disabled : r_color_role = 260
let r_color_text_placeholder : r_color_role = 261
let r_color_accent : r_color_role = 262
let r_color_accent_hovered : r_color_role = 263
let r_color_accent_pressed : r_color_role = 264
let r_color_accent_text : r_color_role = 265
let r_color_control : r_color_role = 266
let r_color_control_hovered : r_color_role = 267
let r_color_control_pressed : r_color_role = 268
let r_color_control_border : r_color_role = 269
let r_color_input : r_color_role = 270
let r_color_focus : r_color_role = 271
let r_color_selection : r_color_role = 272
let r_color_row_hovered : r_color_role = 273
let r_color_track : r_color_role = 274
let r_color_handle : r_color_role = 275
let r_color_handle_hovered : r_color_role = 276
let r_color_separator : r_color_role = 277
let r_color_header : r_color_role = 278
let r_color_header_hovered : r_color_role = 279
let r_color_tab_active : r_color_role = 280
let r_color_popup : r_color_role = 281
let r_color_popup_border : r_color_role = 282
let r_color_shadow : r_color_role = 283
let r_color_tooltip : r_color_role = 284
let r_color_tooltip_text : r_color_role = 285
let r_color_switch : r_color_role = 286
let r_color_success : r_color_role = 287
let r_color_warning : r_color_role = 288
let r_color_danger : r_color_role = 289
let r_color_link : r_color_role = 290
let r_color_code : r_color_role = 291
let r_color_search_match : r_color_role = 292
let r_color_search_current : r_color_role = 293
let r_color_spelling : r_color_role = 294
let r_color_diff_added : r_color_role = 295
let r_color_diff_removed : r_color_role = 296
let r_color_diff_added_word : r_color_role = 297
let r_color_diff_removed_word : r_color_role = 298

let r_metric : r_metric typ = int
let r_metric_font_size : r_metric = 320
let r_metric_corner_radius : r_metric = 321
let r_metric_border_width : r_metric = 322
let r_metric_control_height : r_metric = 323
let r_metric_padding_x : r_metric = 324
let r_metric_padding_y : r_metric = 325
let r_metric_spacing : r_metric = 326
let r_metric_scrollbar_size : r_metric = 327
let r_metric_row_height : r_metric = 328
let r_metric_indent : r_metric = 329
let r_metric_splitter_size : r_metric = 330
let r_metric_check_size : r_metric = 331
let r_metric_slider_handle_size : r_metric = 332
let r_metric_popup_radius : r_metric = 333
let r_metric_glass_frost : r_metric = 334
let r_metric_glass_refraction : r_metric = 335
let r_metric_glass_saturation : r_metric = 336
let r_metric_glass_rim : r_metric = 337
let r_metric_glass_shadow : r_metric = 338
let r_metric_blur_radius : r_metric = 339

let r_font_style : r_font_style typ = int
let r_font_regular : r_font_style = 1056
let r_font_bold : r_font_style = 1057
let r_font_italic : r_font_style = 1058
let r_font_bold_italic : r_font_style = 1059

let r_filter_type : r_filter_type typ = int
let r_filter_linear : r_filter_type = 704
let r_filter_nearest : r_filter_type = 705
let r_filter_mipmap : r_filter_type = 706

let r_widget_type : r_widget_type typ = int
let r_widget_vbox : r_widget_type = 512
let r_widget_hbox : r_widget_type = 513
let r_widget_grid : r_widget_type = 514
let r_widget_uniform_grid : r_widget_type = 515
let r_widget_overlay : r_widget_type = 516
let r_widget_border : r_widget_type = 517
let r_widget_size_box : r_widget_type = 518
let r_widget_spacer : r_widget_type = 519
let r_widget_scroll_box : r_widget_type = 520
let r_widget_splitter : r_widget_type = 521
let r_widget_wrap_box : r_widget_type = 522
let r_widget_canvas : r_widget_type = 523
let r_widget_switcher : r_widget_type = 524
let r_widget_tab_view : r_widget_type = 525
let r_widget_expander : r_widget_type = 526
let r_widget_label : r_widget_type = 527
let r_widget_button : r_widget_type = 528
let r_widget_checkbox : r_widget_type = 529
let r_widget_slider : r_widget_type = 530
let r_widget_progressbar : r_widget_type = 531
let r_widget_image : r_widget_type = 532
let r_widget_text_input : r_widget_type = 533
let r_widget_spin_box : r_widget_type = 534
let r_widget_combo_box : r_widget_type = 535
let r_widget_separator : r_widget_type = 536
let r_widget_list_view : r_widget_type = 537
let r_widget_tree_view : r_widget_type = 538
let r_widget_menu_bar : r_widget_type = 539
let r_widget_menu : r_widget_type = 540
let r_widget_menu_item : r_widget_type = 541
let r_widget_viewport : r_widget_type = 542
let r_widget_custom : r_widget_type = 543
let r_widget_text_editor : r_widget_type = 544
let r_widget_header_bar : r_widget_type = 545
let r_widget_dock_area : r_widget_type = 546
let r_widget_island : r_widget_type = 547
let r_widget_file_browser : r_widget_type = 548
let r_widget_background_blur : r_widget_type = 549
let r_widget_color_picker : r_widget_type = 550
let r_widget_timeline : r_widget_type = 551
let r_widget_node_graph : r_widget_type = 552
let r_widget_tile_view : r_widget_type = 553
let r_widget_block_editor : r_widget_type = 554
let r_widget_table : r_widget_type = 555
let r_widget_date_picker : r_widget_type = 556
let r_widget_time_picker : r_widget_type = 557
let r_widget_toast : r_widget_type = 558
let r_widget_breadcrumb : r_widget_type = 559
let r_widget_rating : r_widget_type = 560
let r_widget_pagination : r_widget_type = 561
let r_widget_plot : r_widget_type = 562
let r_widget_pdf_view : r_widget_type = 563
let r_widget_chart : r_widget_type = 564
let r_widget_map_view : r_widget_type = 565
let r_widget_carousel : r_widget_type = 566
let r_widget_system_web_view : r_widget_type = 567
let r_widget_diff_view : r_widget_type = 568
let r_widget_mermaid_view : r_widget_type = 569
let r_widget_tree_table : r_widget_type = 570
let r_widget_rich_text_editor : r_widget_type = 571
let r_widget_video_view : r_widget_type = 572
let r_widget_lottie_view : r_widget_type = 573

let rh_align : rh_align typ = int
let r_halign_fill : rh_align = 576
let r_halign_left : rh_align = 577
let r_halign_center : rh_align = 578
let r_halign_right : rh_align = 579

let rv_align : rv_align typ = int
let r_valign_fill : rv_align = 592
let r_valign_top : rv_align = 593
let r_valign_center : rv_align = 594
let r_valign_bottom : rv_align = 595

let r_visibility : r_visibility typ = int
let r_visible : r_visibility = 608
let r_hidden : r_visibility = 609
let r_collapsed : r_visibility = 610

let r_transition : r_transition typ = int
let r_transition_none : r_transition = 768
let r_transition_fade : r_transition = 769
let r_transition_pop : r_transition = 770
let r_transition_zoom : r_transition = 771
let r_transition_fly_up : r_transition = 772
let r_transition_fly_down : r_transition = 773
let r_transition_fly_left : r_transition = 774
let r_transition_fly_right : r_transition = 775
let r_transition_drop : r_transition = 776
let r_transition_slide_left : r_transition = 777
let r_transition_slide_right : r_transition = 778

let r_orientation : r_orientation typ = int
let r_horizontal : r_orientation = 624
let r_vertical : r_orientation = 625

let r_blur_style : r_blur_style typ = int
let r_blur_plain : r_blur_style = 1088
let r_blur_frosted : r_blur_style = 1089
let r_blur_glass : r_blur_style = 1090
let r_blur_native : r_blur_style = 1091

let r_direction : r_direction typ = int
let r_direction_inherit : r_direction = 0
let r_direction_ltr : r_direction = 1824
let r_direction_rtl : r_direction = 1825
let r_direction_auto : r_direction = 1826

let r_text_align : r_text_align typ = int
let r_text_align_left : r_text_align = 640
let r_text_align_center : r_text_align = 641
let r_text_align_right : r_text_align = 642

let r_toast_kind : r_toast_kind typ = int
let r_toast_info : r_toast_kind = 1248
let r_toast_success : r_toast_kind = 1249
let r_toast_warning : r_toast_kind = 1250
let r_toast_error : r_toast_kind = 1251

let r_toast_queue : r_toast_queue typ = int
let r_toast_replace : r_toast_queue = 1280
let r_toast_sequence : r_toast_queue = 1281
let r_toast_stack : r_toast_queue = 1282

let r_button_style : r_button_style typ = int
let r_button_default : r_button_style = 656
let r_button_primary : r_button_style = 657
let r_button_flat : r_button_style = 658

let r_checkbox_style : r_checkbox_style typ = int
let r_checkbox_check : r_checkbox_style = 672
let r_checkbox_radio : r_checkbox_style = 673
let r_checkbox_switch : r_checkbox_style = 674

let r_stretch : r_stretch typ = int
let r_stretch_fill : r_stretch = 688
let r_stretch_fit : r_stretch = 689
let r_stretch_cover : r_stretch = 690
let r_stretch_none : r_stretch = 691

let r_plot_axis : r_plot_axis typ = int
let r_plot_x : r_plot_axis = 1312
let r_plot_y : r_plot_axis = 1313
let r_plot_x2 : r_plot_axis = 1314
let r_plot_y2 : r_plot_axis = 1315

let r_pdf_fit : r_pdf_fit typ = int
let r_pdf_fit_width : r_pdf_fit = 1472
let r_pdf_fit_page : r_pdf_fit = 1473
let r_pdf_fit_none : r_pdf_fit = 1474

let r_pdf_status : r_pdf_status typ = int
let r_pdf_empty : r_pdf_status = 1488
let r_pdf_loaded : r_pdf_status = 1489
let r_pdf_needs_password : r_pdf_status = 1490
let r_pdf_error : r_pdf_status = 1491
let r_pdf_unavailable : r_pdf_status = 1492

let r_pdf_font : r_pdf_font typ = int
let r_pdf_font_sans : r_pdf_font = 0
let r_pdf_font_mono : r_pdf_font = 1

let r_pdf_paint : r_pdf_paint typ = int
let r_pdf_fill : r_pdf_paint = 1
let r_pdf_stroke : r_pdf_paint = 2

let r_pdf_text_style : r_pdf_text_style typ = int
let r_pdf_text_bold : r_pdf_text_style = 1
let r_pdf_text_italic : r_pdf_text_style = 2
let r_pdf_text_underline : r_pdf_text_style = 4

let r_pdf_print_flags : r_pdf_print_flags typ = int
let r_pdf_print_no_dialog : r_pdf_print_flags = 1

let r_map_tile_state : r_map_tile_state typ = int
let r_map_tile_none : r_map_tile_state = 1536
let r_map_tile_pending : r_map_tile_state = 1537
let r_map_tile_loaded : r_map_tile_state = 1538
let r_map_tile_failed : r_map_tile_state = 1539

let r_plot_scale : r_plot_scale typ = int
let r_plot_scale_linear : r_plot_scale = 1328
let r_plot_scale_log : r_plot_scale = 1329
let r_plot_scale_symlog : r_plot_scale = 1330

let r_plot_line : r_plot_line typ = int
let r_plot_line_solid : r_plot_line = 1344
let r_plot_line_dashed : r_plot_line = 1345
let r_plot_line_dotted : r_plot_line = 1346
let r_plot_line_dash_dot : r_plot_line = 1347
let r_plot_line_none : r_plot_line = 1348

let r_plot_marker : r_plot_marker typ = int
let r_plot_marker_none : r_plot_marker = 1360
let r_plot_marker_circle : r_plot_marker = 1361
let r_plot_marker_square : r_plot_marker = 1362
let r_plot_marker_diamond : r_plot_marker = 1363
let r_plot_marker_triangle_up : r_plot_marker = 1364
let r_plot_marker_triangle_down : r_plot_marker = 1365
let r_plot_marker_cross : r_plot_marker = 1366
let r_plot_marker_plus : r_plot_marker = 1367
let r_plot_marker_asterisk : r_plot_marker = 1368

let r_plot_legend : r_plot_legend typ = int
let r_plot_legend_hidden : r_plot_legend = 1376
let r_plot_legend_top_left : r_plot_legend = 1377
let r_plot_legend_top : r_plot_legend = 1378
let r_plot_legend_top_right : r_plot_legend = 1379
let r_plot_legend_right : r_plot_legend = 1380
let r_plot_legend_bottom_right : r_plot_legend = 1381
let r_plot_legend_bottom : r_plot_legend = 1382
let r_plot_legend_bottom_left : r_plot_legend = 1383
let r_plot_legend_left : r_plot_legend = 1384
let r_plot_legend_outside : r_plot_legend = 1385

let r_chart_kind : r_chart_kind typ = int
let r_chart_pie : r_chart_kind = 1424
let r_chart_donut : r_chart_kind = 1425
let r_chart_gauge : r_chart_kind = 1426
let r_chart_heatmap : r_chart_kind = 1427
let r_chart_sparkline : r_chart_kind = 1428

let r_system_web_view_event : r_system_web_view_event typ = int
let r_system_web_view_navigated : r_system_web_view_event = 2960
let r_system_web_view_title : r_system_web_view_event = 2961
let r_system_web_view_loading : r_system_web_view_event = 2962
let r_system_web_view_loaded : r_system_web_view_event = 2963
let r_system_web_view_failed : r_system_web_view_event = 2964

let r_media_state : r_media_state typ = int
let r_media_empty : r_media_state = 3280
let r_media_loading : r_media_state = 3281
let r_media_paused : r_media_state = 3282
let r_media_playing : r_media_state = 3283
let r_media_ended : r_media_state = 3284
let r_media_error : r_media_state = 3285

let r_media_event : r_media_event typ = int
let r_media_event_state : r_media_event = 3288
let r_media_event_loaded : r_media_event = 3289
let r_media_event_time : r_media_event = 3290
let r_media_event_ended : r_media_event = 3291
let r_media_event_error : r_media_event = 3292

let r_lottie_event : r_lottie_event typ = int
let r_lottie_complete : r_lottie_event = 3712
let r_lottie_loop : r_lottie_event = 3713

let r_table_selection_mode : r_table_selection_mode typ = int
let r_table_selection_single : r_table_selection_mode = 3008
let r_table_selection_multiple : r_table_selection_mode = 3009
let r_table_selection_none : r_table_selection_mode = 3010

let r_table_column_kind : r_table_column_kind typ = int
let r_table_column_text : r_table_column_kind = 3024
let r_table_column_check : r_table_column_kind = 3025
let r_table_column_progress : r_table_column_kind = 3026

let r_date_selection_mode : r_date_selection_mode typ = int
let r_date_selection_single : r_date_selection_mode = 3328
let r_date_selection_range : r_date_selection_mode = 3329

let r_syntax : r_syntax typ = int
let r_syntax_none : r_syntax = 832
let r_syntax_xml : r_syntax = 833
let r_syntax_c : r_syntax = 834

let r_language_flags : r_language_flags typ = int
let r_language_markup : r_language_flags = 1
let r_language_style_sheet : r_language_flags = 2
let r_language_nested_comments : r_language_flags = 4
let r_language_char_literals : r_language_flags = 8
let r_language_indent_on_colon : r_language_flags = 16
let r_language_ignore_case : r_language_flags = 32
let r_language_embeds : r_language_flags = 64
let r_language_formatted_text : r_language_flags = 128

let r_token : r_token typ = int
let r_token_text : r_token = 928
let r_token_comment : r_token = 929
let r_token_string : r_token = 930
let r_token_number : r_token = 931
let r_token_keyword : r_token = 932
let r_token_type : r_token = 933
let r_token_function : r_token = 934
let r_token_tag : r_token = 935
let r_token_attribute : r_token = 936
let r_token_punctuation : r_token = 937
let r_token_directive : r_token = 938
let r_token_heading : r_token = 939
let r_token_strong : r_token = 940
let r_token_emphasis : r_token = 941
let r_token_link : r_token = 942

let r_search_flags : r_search_flags typ = int
let r_search_match_case : r_search_flags = 1
let r_search_whole_word : r_search_flags = 2
let r_search_regex : r_search_flags = 4

let r_marker_kind : r_marker_kind typ = int
let r_marker_error : r_marker_kind = 848
let r_marker_warning : r_marker_kind = 849
let r_marker_info : r_marker_kind = 850

let r_rich_text_style : r_rich_text_style typ = int
let r_rich_text_bold : r_rich_text_style = 1
let r_rich_text_italic : r_rich_text_style = 2
let r_rich_text_underline : r_rich_text_style = 4
let r_rich_text_strikethrough : r_rich_text_style = 8
let r_rich_text_code : r_rich_text_style = 16
let r_rich_text_link : r_rich_text_style = 32

let r_rich_text_block : r_rich_text_block typ = int
let r_rich_text_paragraph : r_rich_text_block = 3264
let r_rich_text_heading_1 : r_rich_text_block = 3265
let r_rich_text_heading_2 : r_rich_text_block = 3266
let r_rich_text_heading_3 : r_rich_text_block = 3267
let r_rich_text_bullet_list : r_rich_text_block = 3268
let r_rich_text_numbered_list : r_rich_text_block = 3269
let r_rich_text_quote : r_rich_text_block = 3270
let r_rich_text_code_block : r_rich_text_block = 3271

let r_header_buttons : r_header_buttons typ = int
let r_header_no_buttons : r_header_buttons = 0
let r_header_close : r_header_buttons = 1
let r_header_minimize : r_header_buttons = 2
let r_header_maximize : r_header_buttons = 4
let r_header_all_buttons : r_header_buttons = 7

let r_taskbar_progress : r_taskbar_progress typ = int
let r_taskbar_progress_none : r_taskbar_progress = 1952
let r_taskbar_progress_normal : r_taskbar_progress = 1953
let r_taskbar_progress_paused : r_taskbar_progress = 1954
let r_taskbar_progress_error : r_taskbar_progress = 1955
let r_taskbar_progress_indeterminate : r_taskbar_progress = 1956

let r_dock_side : r_dock_side typ = int
let r_dock_left : r_dock_side = 864
let r_dock_right : r_dock_side = 865
let r_dock_top : r_dock_side = 866
let r_dock_bottom : r_dock_side = 867
let r_dock_tab : r_dock_side = 868

let r_dock_float_mode : r_dock_float_mode typ = int
let r_dock_float_window : r_dock_float_mode = 0
let r_dock_float_in_window : r_dock_float_mode = 1

let r_visual_preset : r_visual_preset typ = int
let r_preset_auto : r_visual_preset = 1296
let r_preset_modern : r_visual_preset = 1297
let r_preset_blueprint : r_visual_preset = 1298
let r_preset_blender : r_visual_preset = 1299
let r_preset_neon : r_visual_preset = 1300

let r_timeline_item : r_timeline_item typ = int
let r_timeline_none : r_timeline_item = 1120
let r_timeline_clip : r_timeline_item = 1121
let r_timeline_key : r_timeline_item = 1122
let r_timeline_marker : r_timeline_item = 1123

let r_block_shape : r_block_shape typ = int
let r_block_statement : r_block_shape = 1792
let r_block_hat : r_block_shape = 1793
let r_block_cap : r_block_shape = 1794
let r_block_c : r_block_shape = 1795
let r_block_reporter : r_block_shape = 1796
let r_block_boolean : r_block_shape = 1797

let r_block_place : r_block_place typ = int
let r_block_next : r_block_place = 1808
let r_block_body : r_block_place = 1809
let r_block_input : r_block_place = 1810

let r_diff_view_mode : r_diff_view_mode typ = int
let r_diff_view_unified : r_diff_view_mode = 3152
let r_diff_view_split : r_diff_view_mode = 3153

let r_diff_side : r_diff_side typ = int
let r_diff_left : r_diff_side = 3156
let r_diff_right : r_diff_side = 3157

let r_diff_row_kind : r_diff_row_kind typ = int
let r_diff_row_same : r_diff_row_kind = 3160
let r_diff_row_removed : r_diff_row_kind = 3161
let r_diff_row_added : r_diff_row_kind = 3162
let r_diff_row_changed : r_diff_row_kind = 3163
let r_diff_row_fold : r_diff_row_kind = 3164
let r_diff_row_hunk : r_diff_row_kind = 3165
let r_diff_row_file : r_diff_row_kind = 3166
let r_diff_row_note : r_diff_row_kind = 3167

let r_diff_flags : r_diff_flags typ = int
let r_diff_ignore_trailing_space : r_diff_flags = 1
let r_diff_ignore_space : r_diff_flags = 2
let r_diff_ignore_case : r_diff_flags = 4

let r_mermaid_kind : r_mermaid_kind typ = int
let r_mermaid_none : r_mermaid_kind = 3312
let r_mermaid_flowchart : r_mermaid_kind = 3313
let r_mermaid_sequence : r_mermaid_kind = 3314
let r_mermaid_state : r_mermaid_kind = 3315
let r_mermaid_pie : r_mermaid_kind = 3316

let r_mermaid_fit : r_mermaid_fit typ = int
let r_mermaid_fit_width : r_mermaid_fit = 3320
let r_mermaid_fit_none : r_mermaid_fit = 3321
let r_mermaid_fit_contain : r_mermaid_fit = 3322

let r_notification_urgency : r_notification_urgency typ = int
let r_notification_low : r_notification_urgency = 1264
let r_notification_normal : r_notification_urgency = 1265
let r_notification_critical : r_notification_urgency = 1266

let r_notification_event : r_notification_event typ = int
let r_notification_activated : r_notification_event = 3104
let r_notification_action_invoked : r_notification_event = 3105
let r_notification_dismissed : r_notification_event = 3106

let r_notification_feature : r_notification_feature typ = int
let r_notification_feature_actions : r_notification_feature = 1
let r_notification_feature_replace : r_notification_feature = 2
let r_notification_feature_close : r_notification_feature = 4
let r_notification_feature_icon : r_notification_feature = 8
let r_notification_feature_activated : r_notification_feature = 16
let r_notification_feature_dismissed : r_notification_feature = 32

let r_file_dialog_flags : r_file_dialog_flags typ = int
let r_file_dialog_multiple : r_file_dialog_flags = 1
let r_file_dialog_raven : r_file_dialog_flags = 2
let r_file_dialog_show_hidden : r_file_dialog_flags = 4

let r_file_browser_mode : r_file_browser_mode typ = int
let r_file_browser_open : r_file_browser_mode = 896
let r_file_browser_save : r_file_browser_mode = 897
let r_file_browser_folder : r_file_browser_mode = 898

let r_message_buttons : r_message_buttons typ = int
let r_message_ok : r_message_buttons = 912
let r_message_ok_cancel : r_message_buttons = 913
let r_message_yes_no : r_message_buttons = 914
let r_message_yes_no_cancel : r_message_buttons = 915

let r_message_result : r_message_result typ = int
let r_message_result_cancel : r_message_result = 0
let r_message_result_ok : r_message_result = 1
let r_message_result_yes : r_message_result = 2
let r_message_result_no : r_message_result = 3

let r_permission : r_permission typ = int
let r_permission_camera : r_permission = 3072
let r_permission_notifications : r_permission = 3073
let r_permission_photos : r_permission = 3074
let r_permission_microphone : r_permission = 3075
let r_permission_location : r_permission = 3076

let r_permission_status : r_permission_status typ = int
let r_permission_unsupported : r_permission_status = 3088
let r_permission_not_asked : r_permission_status = 3089
let r_permission_granted : r_permission_status = 3090
let r_permission_limited : r_permission_status = 3091
let r_permission_denied : r_permission_status = 3092
let r_permission_blocked : r_permission_status = 3093

let r_device_result : r_device_result typ = int
let r_device_done : r_device_result = 3104
let r_device_cancelled : r_device_result = 3105
let r_device_denied : r_device_result = 3106
let r_device_unsupported : r_device_result = 3107
let r_device_busy : r_device_result = 3108
let r_device_failed : r_device_result = 3109

let r_haptic : r_haptic typ = int
let r_haptic_light : r_haptic = 3120
let r_haptic_medium : r_haptic = 3121
let r_haptic_heavy : r_haptic = 3122
let r_haptic_selection : r_haptic = 3123
let r_haptic_success : r_haptic = 3124
let r_haptic_warning : r_haptic = 3125
let r_haptic_error : r_haptic = 3126

let r_device_request : r_device_request typ = int
let r_device_request_open_files : r_device_request = 3152
let r_device_request_save_file : r_device_request = 3153
let r_device_request_select_folder : r_device_request = 3154
let r_device_request_take_photo : r_device_request = 3155
let r_device_request_pick_photos : r_device_request = 3156

let r_motion : r_motion typ = int
let r_motion_snappy : r_motion = 800
let r_motion_smooth : r_motion = 801
let r_motion_bouncy : r_motion = 802
let r_motion_wobbly : r_motion = 803

let r_effect : r_effect typ = int
let r_effect_aurora : r_effect = 2880
let r_effect_shimmer : r_effect = 2881
let r_effect_neon : r_effect = 2882
let r_effect_ripple : r_effect = 2883
let r_effect_plasma : r_effect = 2884
let r_effect_grain : r_effect = 2885
let r_effect_spotlight : r_effect = 2886
let r_effect_mesh : r_effect = 2887

let r_shader_flags : r_shader_flags typ = int
let r_shader_backdrop : r_shader_flags = 1
let r_shader_animated : r_shader_flags = 2

let r_xml_value_type : r_xml_value_type typ = int
let r_xml_text : r_xml_value_type = 960
let r_xml_bool : r_xml_value_type = 961
let r_xml_number : r_xml_value_type = 962
let r_xml_choice : r_xml_value_type = 963
let r_xml_color : r_xml_value_type = 964
let r_xml_action : r_xml_value_type = 965
let r_xml_file : r_xml_value_type = 966
let r_xml_numbers : r_xml_value_type = 967
let r_xml_list : r_xml_value_type = 968

let r_clock : r_clock typ = int
let r_clock_auto : r_clock = 3120
let r_clock_12_hour : r_clock = 3121
let r_clock_24_hour : r_clock = 3122

let r_color_filter : r_color_filter typ = int
let r_color_filter_none : r_color_filter = 1856
let r_color_filter_protanopia : r_color_filter = 1857
let r_color_filter_deuteranopia : r_color_filter = 1858
let r_color_filter_tritanopia : r_color_filter = 1859
let r_color_filter_grayscale : r_color_filter = 1860
let r_color_filter_invert : r_color_filter = 1861
let r_color_filter_simulate_protanopia : r_color_filter = 1862
let r_color_filter_simulate_deuteranopia : r_color_filter = 1863
let r_color_filter_simulate_tritanopia : r_color_filter = 1864
let r_color_filter_simulate_achromatopsia : r_color_filter = 1865

let r_accessible_role : r_accessible_role typ = int
let r_role_auto : r_accessible_role = 0
let r_role_none : r_accessible_role = 1888
let r_role_window : r_accessible_role = 1889
let r_role_group : r_accessible_role = 1890
let r_role_text : r_accessible_role = 1891
let r_role_heading : r_accessible_role = 1892
let r_role_link : r_accessible_role = 1893
let r_role_button : r_accessible_role = 1894
let r_role_toggle_button : r_accessible_role = 1895
let r_role_checkbox : r_accessible_role = 1896
let r_role_radio_button : r_accessible_role = 1897
let r_role_slider : r_accessible_role = 1898
let r_role_progress_bar : r_accessible_role = 1899
let r_role_spin_button : r_accessible_role = 1900
let r_role_text_field : r_accessible_role = 1901
let r_role_document : r_accessible_role = 1902
let r_role_combo_box : r_accessible_role = 1903
let r_role_list : r_accessible_role = 1904
let r_role_list_item : r_accessible_role = 1905
let r_role_tree : r_accessible_role = 1906
let r_role_tree_item : r_accessible_role = 1907
let r_role_table : r_accessible_role = 1908
let r_role_menu_bar : r_accessible_role = 1909
let r_role_menu : r_accessible_role = 1910
let r_role_menu_item : r_accessible_role = 1911
let r_role_tab_list : r_accessible_role = 1912
let r_role_tab : r_accessible_role = 1913
let r_role_tab_panel : r_accessible_role = 1914
let r_role_toolbar : r_accessible_role = 1915
let r_role_status_bar : r_accessible_role = 1916
let r_role_dialog : r_accessible_role = 1917
let r_role_alert : r_accessible_role = 1918
let r_role_image : r_accessible_role = 1919
let r_role_canvas : r_accessible_role = 1920
let r_role_separator : r_accessible_role = 1921
let r_role_scroll_bar : r_accessible_role = 1922
let r_role_pane : r_accessible_role = 1923

let r_host_service : r_host_service typ = int
let r_host_service_open_files : r_host_service = 3136
let r_host_service_save_file : r_host_service = 3137
let r_host_service_select_folder : r_host_service = 3138
let r_host_service_take_photo : r_host_service = 3139
let r_host_service_pick_photos : r_host_service = 3140
let r_host_service_share : r_host_service = 3141

let r_golden_status : r_golden_status typ = int
let r_golden_match : r_golden_status = 2976
let r_golden_updated : r_golden_status = 2977
let r_golden_mismatch : r_golden_status = 2978
let r_golden_size_mismatch : r_golden_status = 2979
let r_golden_missing : r_golden_status = 2980
let r_golden_failed : r_golden_status = 2981

let r_action_context : r_action_context structure typ = structure "RActionContext"

let r_painter : r_painter structure typ = structure "RPainter"

let r_init_desc : r_init_desc structure typ = structure "RInitDesc"
let r_init_desc_backend = field r_init_desc "backend" (int)
let r_init_desc_app_name = field r_init_desc "app_name" (ptr char)
let r_init_desc_worker_threads = field r_init_desc "worker_threads" (int)
let r_init_desc_disable_render_thread = field r_init_desc "disable_render_thread" (int)
let r_init_desc_disable_vsync = field r_init_desc "disable_vsync" (int)
let r_init_desc_enable_validation = field r_init_desc "enable_validation" (int)
let r_init_desc_headless = field r_init_desc "headless" (int)
let r_init_desc_ui_scale = field r_init_desc "ui_scale" (float)
let () = seal r_init_desc

let r_allocator : r_allocator structure typ = structure "RAllocator"
let r_allocator_alloc = field r_allocator "alloc" (static_funptr (size_t @-> ptr void @-> returning (ptr void)))
let r_allocator_realloc = field r_allocator "realloc" (static_funptr (ptr void @-> size_t @-> ptr void @-> returning (ptr void)))
let r_allocator_free = field r_allocator "free" (static_funptr (ptr void @-> ptr void @-> returning (void)))
let r_allocator_user_data = field r_allocator "user_data" (ptr void)
let () = seal r_allocator

let r_memory_stats : r_memory_stats structure typ = structure "RMemoryStats"
let r_memory_stats_used_bytes = field r_memory_stats "used_bytes" (size_t)
let r_memory_stats_peak_bytes = field r_memory_stats "peak_bytes" (size_t)
let r_memory_stats_reserved_bytes = field r_memory_stats "reserved_bytes" (size_t)
let r_memory_stats_allocation_count = field r_memory_stats "allocation_count" (size_t)
let r_memory_stats_total_allocations = field r_memory_stats "total_allocations" (uint64_t)
let () = seal r_memory_stats

let r_frame_stats : r_frame_stats structure typ = structure "RFrameStats"
let r_frame_stats_layout_ms = field r_frame_stats "layout_ms" (double)
let r_frame_stats_paint_ms = field r_frame_stats "paint_ms" (double)
let r_frame_stats_render_ms = field r_frame_stats "render_ms" (double)
let r_frame_stats_widget_count = field r_frame_stats "widget_count" (uint32_t)
let r_frame_stats_instance_count = field r_frame_stats "instance_count" (uint32_t)
let r_frame_stats_draw_call_count = field r_frame_stats "draw_call_count" (uint32_t)
let r_frame_stats_backdrop_count = field r_frame_stats "backdrop_count" (uint32_t)
let r_frame_stats_paint_job_count = field r_frame_stats "paint_job_count" (uint32_t)
let r_frame_stats_frame_index = field r_frame_stats "frame_index" (uint64_t)
let () = seal r_frame_stats

let r_data_item : r_data_item structure typ = structure "RDataItem"
let r_data_item_mime = field r_data_item "mime" (ptr char)
let r_data_item_data = field r_data_item "data" (ptr void)
let r_data_item_size = field r_data_item "size" (size_t)
let () = seal r_data_item

let r_insets : r_insets structure typ = structure "RInsets"
let r_insets_top = field r_insets "top" (float)
let r_insets_right = field r_insets "right" (float)
let r_insets_bottom = field r_insets "bottom" (float)
let r_insets_left = field r_insets "left" (float)
let () = seal r_insets

let r_text_input_info : r_text_input_info structure typ = structure "RTextInputInfo"
let r_text_input_info_type = field r_text_input_info "type" (int)
let r_text_input_info_return_key = field r_text_input_info "return_key" (int)
let r_text_input_info_password = field r_text_input_info "password" (int)
let r_text_input_info_read_only = field r_text_input_info "read_only" (int)
let r_text_input_info_max_length = field r_text_input_info "max_length" (int)
let () = seal r_text_input_info

let r_native_window : r_native_window structure typ = structure "RNativeWindow"
let r_native_window_system = field r_native_window "system" (int)
let r_native_window_display = field r_native_window "display" (ptr void)
let r_native_window_window = field r_native_window "window" (uintptr_t)
let r_native_window_visual = field r_native_window "visual" (uintptr_t)
let r_native_window_transparent = field r_native_window "transparent" (int)
let () = seal r_native_window

let r_event : r_event structure typ = structure "REvent"
let r_event_type = field r_event "type" (int)
let r_event_window = field r_event "window" (rid)
let r_event_target = field r_event "target" (rid)
let r_event_x = field r_event "x" (float)
let r_event_y = field r_event "y" (float)
let r_event_local_x = field r_event "local_x" (float)
let r_event_local_y = field r_event "local_y" (float)
let r_event_delta_x = field r_event "delta_x" (float)
let r_event_delta_y = field r_event "delta_y" (float)
let r_event_wheel_x = field r_event "wheel_x" (float)
let r_event_wheel_y = field r_event "wheel_y" (float)
let r_event_button = field r_event "button" (int)
let r_event_clicks = field r_event "clicks" (int)
let r_event_key = field r_event "key" (int)
let r_event_modifiers = field r_event "modifiers" (uint32_t)
let r_event_repeat = field r_event "repeat" (int)
let r_event_codepoint = field r_event "codepoint" (uint32_t)
let r_event_wheel_precise = field r_event "wheel_precise" (int)
let () = seal r_event

let r_drop_event : r_drop_event structure typ = structure "RDropEvent"
let r_drop_event_phase = field r_drop_event "phase" (int)
let r_drop_event_window = field r_drop_event "window" (rid)
let r_drop_event_x = field r_drop_event "x" (float)
let r_drop_event_y = field r_drop_event "y" (float)
let r_drop_event_local_x = field r_drop_event "local_x" (float)
let r_drop_event_local_y = field r_drop_event "local_y" (float)
let r_drop_event_paths = field r_drop_event "paths" (ptr (ptr char))
let r_drop_event_path_count = field r_drop_event "path_count" (int)
let r_drop_event_text = field r_drop_event "text" (ptr char)
let r_drop_event_drag_type = field r_drop_event "drag_type" (ptr char)
let r_drop_event_drag_source = field r_drop_event "drag_source" (rid)
let () = seal r_drop_event

let r_touch_settings : r_touch_settings structure typ = structure "RTouchSettings"
let r_touch_settings_mouse_emulation = field r_touch_settings "mouse_emulation" (int)
let r_touch_settings_slop = field r_touch_settings "slop" (float)
let r_touch_settings_long_press = field r_touch_settings "long_press" (float)
let r_touch_settings_inertia = field r_touch_settings "inertia" (int)
let r_touch_settings_deceleration = field r_touch_settings "deceleration" (float)
let r_touch_settings_gestures = field r_touch_settings "gestures" (int)
let r_touch_settings_pen_mouse_emulation = field r_touch_settings "pen_mouse_emulation" (int)
let r_touch_settings_pressure_curve = field r_touch_settings "pressure_curve" (float)
let r_touch_settings_pressure_threshold = field r_touch_settings "pressure_threshold" (float)
let r_touch_settings_palm_rejection = field r_touch_settings "palm_rejection" (int)
let r_touch_settings_trackpad_gestures = field r_touch_settings "trackpad_gestures" (int)
let r_touch_settings_swipe_navigation = field r_touch_settings "swipe_navigation" (int)
let r_touch_settings_swipe_distance = field r_touch_settings "swipe_distance" (float)
let r_touch_settings_min_touch_size = field r_touch_settings "min_touch_size" (float)
let () = seal r_touch_settings

let r_touch_event : r_touch_event structure typ = structure "RTouchEvent"
let r_touch_event_phase = field r_touch_event "phase" (int)
let r_touch_event_window = field r_touch_event "window" (rid)
let r_touch_event_target = field r_touch_event "target" (rid)
let r_touch_event_id = field r_touch_event "id" (int)
let r_touch_event_x = field r_touch_event "x" (float)
let r_touch_event_y = field r_touch_event "y" (float)
let r_touch_event_local_x = field r_touch_event "local_x" (float)
let r_touch_event_local_y = field r_touch_event "local_y" (float)
let r_touch_event_pressure = field r_touch_event "pressure" (float)
let r_touch_event_width = field r_touch_event "width" (float)
let r_touch_event_height = field r_touch_event "height" (float)
let r_touch_event_count = field r_touch_event "count" (int)
let r_touch_event_modifiers = field r_touch_event "modifiers" (uint32_t)
let () = seal r_touch_event

let r_pen_event : r_pen_event structure typ = structure "RPenEvent"
let r_pen_event_phase = field r_pen_event "phase" (int)
let r_pen_event_window = field r_pen_event "window" (rid)
let r_pen_event_target = field r_pen_event "target" (rid)
let r_pen_event_x = field r_pen_event "x" (float)
let r_pen_event_y = field r_pen_event "y" (float)
let r_pen_event_local_x = field r_pen_event "local_x" (float)
let r_pen_event_local_y = field r_pen_event "local_y" (float)
let r_pen_event_pressure = field r_pen_event "pressure" (float)
let r_pen_event_raw_pressure = field r_pen_event "raw_pressure" (float)
let r_pen_event_tilt_x = field r_pen_event "tilt_x" (float)
let r_pen_event_tilt_y = field r_pen_event "tilt_y" (float)
let r_pen_event_rotation = field r_pen_event "rotation" (float)
let r_pen_event_eraser = field r_pen_event "eraser" (int)
let r_pen_event_buttons = field r_pen_event "buttons" (uint32_t)
let r_pen_event_modifiers = field r_pen_event "modifiers" (uint32_t)
let () = seal r_pen_event

let r_gesture_event : r_gesture_event structure typ = structure "RGestureEvent"
let r_gesture_event_phase = field r_gesture_event "phase" (int)
let r_gesture_event_window = field r_gesture_event "window" (rid)
let r_gesture_event_target = field r_gesture_event "target" (rid)
let r_gesture_event_x = field r_gesture_event "x" (float)
let r_gesture_event_y = field r_gesture_event "y" (float)
let r_gesture_event_local_x = field r_gesture_event "local_x" (float)
let r_gesture_event_local_y = field r_gesture_event "local_y" (float)
let r_gesture_event_scale = field r_gesture_event "scale" (float)
let r_gesture_event_scale_delta = field r_gesture_event "scale_delta" (float)
let r_gesture_event_pan_x = field r_gesture_event "pan_x" (float)
let r_gesture_event_pan_y = field r_gesture_event "pan_y" (float)
let r_gesture_event_rotation = field r_gesture_event "rotation" (float)
let r_gesture_event_kind = field r_gesture_event "kind" (int)
let r_gesture_event_device = field r_gesture_event "device" (int)
let r_gesture_event_fingers = field r_gesture_event "fingers" (int)
let r_gesture_event_total_x = field r_gesture_event "total_x" (float)
let r_gesture_event_total_y = field r_gesture_event "total_y" (float)
let r_gesture_event_rotation_delta = field r_gesture_event "rotation_delta" (float)
let r_gesture_event_cancelled = field r_gesture_event "cancelled" (int)
let () = seal r_gesture_event

let r_pdf_print_desc : r_pdf_print_desc structure typ = structure "RPdfPrintDesc"
let r_pdf_print_desc_window = field r_pdf_print_desc "window" (rid)
let r_pdf_print_desc_title = field r_pdf_print_desc "title" (ptr char)
let r_pdf_print_desc_printer = field r_pdf_print_desc "printer" (ptr char)
let r_pdf_print_desc_copies = field r_pdf_print_desc "copies" (int)
let r_pdf_print_desc_flags = field r_pdf_print_desc "flags" (uint32_t)
let r_pdf_print_desc_output = field r_pdf_print_desc "output" (ptr char)
let r_pdf_print_desc_password = field r_pdf_print_desc "password" (ptr char)
let () = seal r_pdf_print_desc

let r_tile_item : r_tile_item structure typ = structure "RTileItem"
let r_tile_item_text = field r_tile_item "text" (ptr char)
let r_tile_item_detail = field r_tile_item "detail" (ptr char)
let r_tile_item_badge = field r_tile_item "badge" (ptr char)
let r_tile_item_icon = field r_tile_item "icon" (rid)
let r_tile_item_uv = field r_tile_item "uv" (array 4 (float))
let r_tile_item_tint = field r_tile_item "tint" (array 4 (float))
let r_tile_item_icon_radius = field r_tile_item "icon_radius" (float)
let r_tile_item_text_color = field r_tile_item "text_color" (array 4 (float))
let r_tile_item_note = field r_tile_item "note" (ptr char)
let r_tile_item_detail_color = field r_tile_item "detail_color" (array 4 (float))
let () = seal r_tile_item

let r_tile_section : r_tile_section structure typ = structure "RTileSection"
let r_tile_section_first = field r_tile_section "first" (int)
let r_tile_section_text = field r_tile_section "text" (ptr char)
let r_tile_section_detail = field r_tile_section "detail" (ptr char)
let () = seal r_tile_section

let r_language_desc : r_language_desc structure typ = structure "RLanguageDesc"
let r_language_desc_name = field r_language_desc "name" (ptr char)
let r_language_desc_extensions = field r_language_desc "extensions" (ptr char)
let r_language_desc_keywords = field r_language_desc "keywords" (ptr char)
let r_language_desc_types = field r_language_desc "types" (ptr char)
let r_language_desc_constants = field r_language_desc "constants" (ptr char)
let r_language_desc_line_comment = field r_language_desc "line_comment" (ptr char)
let r_language_desc_block_comment_start = field r_language_desc "block_comment_start" (ptr char)
let r_language_desc_block_comment_end = field r_language_desc "block_comment_end" (ptr char)
let r_language_desc_string_quotes = field r_language_desc "string_quotes" (ptr char)
let r_language_desc_multiline_strings = field r_language_desc "multiline_strings" (ptr char)
let r_language_desc_directive = field r_language_desc "directive" (ptr char)
let r_language_desc_annotation = field r_language_desc "annotation" (ptr char)
let r_language_desc_flags = field r_language_desc "flags" (uint32_t)
let r_language_desc_script_language = field r_language_desc "script_language" (ptr char)
let () = seal r_language_desc

let r_jump_task : r_jump_task structure typ = structure "RJumpTask"
let r_jump_task_title = field r_jump_task "title" (ptr char)
let r_jump_task_arguments = field r_jump_task "arguments" (ptr char)
let r_jump_task_description = field r_jump_task "description" (ptr char)
let () = seal r_jump_task

let r_notification_action : r_notification_action structure typ = structure "RNotificationAction"
let r_notification_action_id = field r_notification_action "id" (ptr char)
let r_notification_action_label = field r_notification_action "label" (ptr char)
let () = seal r_notification_action

let r_notification_desc : r_notification_desc structure typ = structure "RNotificationDesc"
let r_notification_desc_size = field r_notification_desc "size" (uint32_t)
let r_notification_desc_tag = field r_notification_desc "tag" (ptr char)
let r_notification_desc_title = field r_notification_desc "title" (ptr char)
let r_notification_desc_body = field r_notification_desc "body" (ptr char)
let r_notification_desc_urgency = field r_notification_desc "urgency" (int)
let r_notification_desc_icon = field r_notification_desc "icon" (ptr char)
let r_notification_desc_actions = field r_notification_desc "actions" (ptr r_notification_action)
let r_notification_desc_action_count = field r_notification_desc "action_count" (int)
let r_notification_desc_window = field r_notification_desc "window" (rid)
let () = seal r_notification_desc

let r_file_filter : r_file_filter structure typ = structure "RFileFilter"
let r_file_filter_name = field r_file_filter "name" (ptr char)
let r_file_filter_patterns = field r_file_filter "patterns" (ptr char)
let () = seal r_file_filter

let r_file_dialog_desc : r_file_dialog_desc structure typ = structure "RFileDialogDesc"
let r_file_dialog_desc_parent = field r_file_dialog_desc "parent" (rid)
let r_file_dialog_desc_title = field r_file_dialog_desc "title" (ptr char)
let r_file_dialog_desc_directory = field r_file_dialog_desc "directory" (ptr char)
let r_file_dialog_desc_file_name = field r_file_dialog_desc "file_name" (ptr char)
let r_file_dialog_desc_filters = field r_file_dialog_desc "filters" (ptr r_file_filter)
let r_file_dialog_desc_filter_count = field r_file_dialog_desc "filter_count" (int)
let r_file_dialog_desc_default_extension = field r_file_dialog_desc "default_extension" (ptr char)
let r_file_dialog_desc_flags = field r_file_dialog_desc "flags" (uint32_t)
let () = seal r_file_dialog_desc

let r_picked_file : r_picked_file structure typ = structure "RPickedFile"
let r_picked_file_path = field r_picked_file "path" (ptr char)
let r_picked_file_name = field r_picked_file "name" (ptr char)
let r_picked_file_mime_type = field r_picked_file "mime_type" (ptr char)
let r_picked_file_size = field r_picked_file "size" (uint64_t)
let r_picked_file_width = field r_picked_file "width" (int)
let r_picked_file_height = field r_picked_file "height" (int)
let () = seal r_picked_file

let r_share_desc : r_share_desc structure typ = structure "RShareDesc"
let r_share_desc_text = field r_share_desc "text" (ptr char)
let r_share_desc_path = field r_share_desc "path" (ptr char)
let r_share_desc_mime_type = field r_share_desc "mime_type" (ptr char)
let r_share_desc_title = field r_share_desc "title" (ptr char)
let r_share_desc_anchor = field r_share_desc "anchor" (rid)
let () = seal r_share_desc

let r_viewport_draw_info : r_viewport_draw_info structure typ = structure "RViewportDrawInfo"
let r_viewport_draw_info_backend = field r_viewport_draw_info "backend" (int)
let r_viewport_draw_info_viewport = field r_viewport_draw_info "viewport" (rid)
let r_viewport_draw_info_window = field r_viewport_draw_info "window" (rid)
let r_viewport_draw_info_x = field r_viewport_draw_info "x" (int)
let r_viewport_draw_info_y = field r_viewport_draw_info "y" (int)
let r_viewport_draw_info_width = field r_viewport_draw_info "width" (int)
let r_viewport_draw_info_height = field r_viewport_draw_info "height" (int)
let r_viewport_draw_info_clip_x = field r_viewport_draw_info "clip_x" (int)
let r_viewport_draw_info_clip_y = field r_viewport_draw_info "clip_y" (int)
let r_viewport_draw_info_clip_width = field r_viewport_draw_info "clip_width" (int)
let r_viewport_draw_info_clip_height = field r_viewport_draw_info "clip_height" (int)
let r_viewport_draw_info_framebuffer_width = field r_viewport_draw_info "framebuffer_width" (int)
let r_viewport_draw_info_framebuffer_height = field r_viewport_draw_info "framebuffer_height" (int)
let r_viewport_draw_info_frame_index = field r_viewport_draw_info "frame_index" (uint64_t)
let r_viewport_draw_info_command_buffer = field r_viewport_draw_info "command_buffer" (ptr void)
let r_viewport_draw_info_render_pass = field r_viewport_draw_info "render_pass" (ptr void)
let r_viewport_draw_info_color_format = field r_viewport_draw_info "color_format" (uint32_t)
let r_viewport_draw_info_metal_encoder = field r_viewport_draw_info "metal_encoder" (ptr void)
let r_viewport_draw_info_metal_command_buffer = field r_viewport_draw_info "metal_command_buffer" (ptr void)
let r_viewport_draw_info_metal_device = field r_viewport_draw_info "metal_device" (ptr void)
let () = seal r_viewport_draw_info

let r_spring : r_spring structure typ = structure "RSpring"
let r_spring_value = field r_spring "value" (float)
let r_spring_velocity = field r_spring "velocity" (float)
let r_spring_started = field r_spring "started" (int)
let () = seal r_spring

let r_shader_look : r_shader_look structure typ = structure "RShaderLook"
let r_shader_look_color = field r_shader_look "color" (array 4 (float))
let r_shader_look_color2 = field r_shader_look "color2" (array 4 (float))
let r_shader_look_params = field r_shader_look "params" (array 4 (float))
let r_shader_look_radius = field r_shader_look "radius" (float)
let r_shader_look_texture = field r_shader_look "texture" (rid)
let r_shader_look_animate = field r_shader_look "animate" (int)
let r_shader_look_pointer = field r_shader_look "pointer" (int)
let r_shader_look_hover = field r_shader_look "hover" (float)
let r_shader_look_press = field r_shader_look "press" (float)
let () = seal r_shader_look

let r_xml_error : r_xml_error structure typ = structure "RXmlError"
let r_xml_error_line = field r_xml_error "line" (int)
let r_xml_error_column = field r_xml_error "column" (int)
let r_xml_error_message = field r_xml_error "message" (array 160 (char))
let () = seal r_xml_error

let r_xml_attribute_info : r_xml_attribute_info structure typ = structure "RXmlAttributeInfo"
let r_xml_attribute_info_name = field r_xml_attribute_info "name" (ptr char)
let r_xml_attribute_info_type = field r_xml_attribute_info "type" (int)
let r_xml_attribute_info_choices = field r_xml_attribute_info "choices" (ptr char)
let r_xml_attribute_info_group = field r_xml_attribute_info "group" (ptr char)
let r_xml_attribute_info_description = field r_xml_attribute_info "description" (ptr char)
let () = seal r_xml_attribute_info

let r_accessibility_settings : r_accessibility_settings structure typ = structure "RAccessibilitySettings"
let r_accessibility_settings_text_scale = field r_accessibility_settings "text_scale" (float)
let r_accessibility_settings_high_contrast = field r_accessibility_settings "high_contrast" (int)
let r_accessibility_settings_reduce_motion = field r_accessibility_settings "reduce_motion" (int)
let r_accessibility_settings_screen_reader = field r_accessibility_settings "screen_reader" (int)
let () = seal r_accessibility_settings

let r_host_service_request : r_host_service_request structure typ = structure "RHostServiceRequest"
let r_host_service_request_id = field r_host_service_request "id" (uint32_t)
let r_host_service_request_service = field r_host_service_request "service" (int)
let r_host_service_request_window = field r_host_service_request "window" (rid)
let r_host_service_request_anchor_x = field r_host_service_request "anchor_x" (float)
let r_host_service_request_anchor_y = field r_host_service_request "anchor_y" (float)
let r_host_service_request_anchor_width = field r_host_service_request "anchor_width" (float)
let r_host_service_request_anchor_height = field r_host_service_request "anchor_height" (float)
let r_host_service_request_title = field r_host_service_request "title" (ptr char)
let r_host_service_request_filters = field r_host_service_request "filters" (ptr r_file_filter)
let r_host_service_request_filter_count = field r_host_service_request "filter_count" (int)
let r_host_service_request_flags = field r_host_service_request "flags" (uint32_t)
let r_host_service_request_file_name = field r_host_service_request "file_name" (ptr char)
let r_host_service_request_default_extension = field r_host_service_request "default_extension" (ptr char)
let r_host_service_request_data = field r_host_service_request "data" (ptr void)
let r_host_service_request_size = field r_host_service_request "size" (size_t)
let r_host_service_request_path = field r_host_service_request "path" (ptr char)
let r_host_service_request_max_count = field r_host_service_request "max_count" (int)
let r_host_service_request_text = field r_host_service_request "text" (ptr char)
let r_host_service_request_mime_type = field r_host_service_request "mime_type" (ptr char)
let r_host_service_request_share_title = field r_host_service_request "share_title" (ptr char)
let () = seal r_host_service_request

let r_host_platform_desc : r_host_platform_desc structure typ = structure "RHostPlatformDesc"
let r_host_platform_desc_set_cursor = field r_host_platform_desc "set_cursor" (static_funptr (rid @-> int @-> ptr void @-> returning (void)))
let r_host_platform_desc_clipboard_set = field r_host_platform_desc "clipboard_set" (static_funptr (Helpers.text_typ @-> ptr void @-> returning (void)))
let r_host_platform_desc_clipboard_get = field r_host_platform_desc "clipboard_get" (static_funptr (ptr void @-> returning (ptr char)))
let r_host_platform_desc_wake = field r_host_platform_desc "wake" (static_funptr (ptr void @-> returning (void)))
let r_host_platform_desc_user_data = field r_host_platform_desc "user_data" (ptr void)
let r_host_platform_desc_permission_status = field r_host_platform_desc "permission_status" (static_funptr (int @-> ptr void @-> returning (int)))
let r_host_platform_desc_permission_request = field r_host_platform_desc "permission_request" (static_funptr (int @-> ptr void @-> returning (void)))
let r_host_platform_desc_service_request = field r_host_platform_desc "service_request" (static_funptr (ptr r_host_service_request @-> ptr void @-> returning (void)))
let r_host_platform_desc_has_camera = field r_host_platform_desc "has_camera" (int)
let r_host_platform_desc_open_url = field r_host_platform_desc "open_url" (static_funptr (Helpers.text_typ @-> ptr void @-> returning (int)))
let r_host_platform_desc_haptic = field r_host_platform_desc "haptic" (static_funptr (int @-> ptr void @-> returning (int)))
let r_host_platform_desc_download = field r_host_platform_desc "download" (static_funptr (Helpers.text_typ @-> ptr size_t @-> ptr void @-> returning (ptr void)))
let () = seal r_host_platform_desc

let r_golden_options : r_golden_options structure typ = structure "RGoldenOptions"
let r_golden_options_channel_tolerance = field r_golden_options "channel_tolerance" (int)
let r_golden_options_max_diff_ratio = field r_golden_options "max_diff_ratio" (float)
let r_golden_options_per_platform = field r_golden_options "per_platform" (int)
let r_golden_options_output_directory = field r_golden_options "output_directory" (ptr char)
let () = seal r_golden_options

let r_golden_result : r_golden_result structure typ = structure "RGoldenResult"
let r_golden_result_status = field r_golden_result "status" (int)
let r_golden_result_width = field r_golden_result "width" (int)
let r_golden_result_height = field r_golden_result "height" (int)
let r_golden_result_differing_pixels = field r_golden_result "differing_pixels" (int)
let r_golden_result_max_channel_difference = field r_golden_result "max_channel_difference" (int)
let r_golden_result_golden_path = field r_golden_result "golden_path" (ptr char)
let r_golden_result_message = field r_golden_result "message" (ptr char)
let () = seal r_golden_result

let r_frame_callback : r_frame_callback option typ =
  Foreign.funptr_opt ~runtime_lock:true ~thread_registration:true (double @-> ptr void @-> returning (void))

let r_app_event_callback : r_app_event_callback option typ =
  Foreign.funptr_opt ~runtime_lock:true ~thread_registration:true (int @-> ptr void @-> returning (void))

let r_task_callback : r_task_callback option typ =
  Foreign.funptr_opt ~runtime_lock:true ~thread_registration:true (ptr void @-> returning (void))

let r_parallel_range_callback : r_parallel_range_callback option typ =
  Foreign.funptr_opt ~runtime_lock:true ~thread_registration:true (uint32_t @-> uint32_t @-> ptr void @-> returning (void))

let r_timer_callback : r_timer_callback option typ =
  Foreign.funptr_opt ~runtime_lock:true ~thread_registration:true (rid @-> ptr void @-> returning (void))

let r_action_callback : r_action_callback option typ =
  Foreign.funptr_opt ~runtime_lock:true ~thread_registration:true (rid @-> Helpers.text_typ @-> ptr void @-> returning (void))

let r_action_parameters_callback : r_action_parameters_callback option typ =
  Foreign.funptr_opt ~runtime_lock:true ~thread_registration:true (ptr r_action_context @-> ptr void @-> returning (void))

let r_error_callback : r_error_callback option typ =
  Foreign.funptr_opt ~runtime_lock:true ~thread_registration:true (int @-> int @-> Helpers.text_typ @-> returning (void))

let r_device_reset_callback : r_device_reset_callback option typ =
  Foreign.funptr_opt ~runtime_lock:true ~thread_registration:true (ptr void @-> returning (void))

let r_keyboard_callback : r_keyboard_callback option typ =
  Foreign.funptr_opt ~runtime_lock:true ~thread_registration:true (rid @-> int @-> float @-> ptr void @-> returning (void))

let r_drop_callback : r_drop_callback option typ =
  Foreign.funptr_opt ~runtime_lock:true ~thread_registration:true (rid @-> ptr r_drop_event @-> ptr void @-> returning (int))

let r_drag_finished_callback : r_drag_finished_callback option typ =
  Foreign.funptr_opt ~runtime_lock:true ~thread_registration:true (rid @-> int @-> ptr void @-> returning (void))

let r_back_callback : r_back_callback option typ =
  Foreign.funptr_opt ~runtime_lock:true ~thread_registration:true (rid @-> ptr void @-> returning (int))

let r_window_close_callback : r_window_close_callback option typ =
  Foreign.funptr_opt ~runtime_lock:true ~thread_registration:true (rid @-> ptr void @-> returning (int))

let r_window_resize_callback : r_window_resize_callback option typ =
  Foreign.funptr_opt ~runtime_lock:true ~thread_registration:true (rid @-> int @-> int @-> ptr void @-> returning (void))

let r_window_event_hook : r_window_event_hook option typ =
  Foreign.funptr_opt ~runtime_lock:true ~thread_registration:true (rid @-> ptr r_event @-> ptr void @-> returning (int))

let r_touch_callback : r_touch_callback option typ =
  Foreign.funptr_opt ~runtime_lock:true ~thread_registration:true (rid @-> ptr r_touch_event @-> ptr void @-> returning (int))

let r_pen_callback : r_pen_callback option typ =
  Foreign.funptr_opt ~runtime_lock:true ~thread_registration:true (rid @-> ptr r_pen_event @-> ptr void @-> returning (int))

let r_gesture_callback : r_gesture_callback option typ =
  Foreign.funptr_opt ~runtime_lock:true ~thread_registration:true (rid @-> ptr r_gesture_event @-> ptr void @-> returning (int))

let r_widget_destroy_callback : r_widget_destroy_callback option typ =
  Foreign.funptr_opt ~runtime_lock:true ~thread_registration:true (rid @-> ptr void @-> returning (void))

let r_widget_event_callback : r_widget_event_callback option typ =
  Foreign.funptr_opt ~runtime_lock:true ~thread_registration:true (rid @-> ptr r_event @-> ptr void @-> returning (int))

let r_tab_changed_callback : r_tab_changed_callback option typ =
  Foreign.funptr_opt ~runtime_lock:true ~thread_registration:true (rid @-> int @-> ptr void @-> returning (void))

let r_tab_close_callback : r_tab_close_callback option typ =
  Foreign.funptr_opt ~runtime_lock:true ~thread_registration:true (rid @-> int @-> rid @-> ptr void @-> returning (int))

let r_expander_changed_callback : r_expander_changed_callback option typ =
  Foreign.funptr_opt ~runtime_lock:true ~thread_registration:true (rid @-> int @-> ptr void @-> returning (void))

let r_label_link_callback : r_label_link_callback option typ =
  Foreign.funptr_opt ~runtime_lock:true ~thread_registration:true (rid @-> Helpers.text_typ @-> ptr void @-> returning (void))

let r_button_clicked_callback : r_button_clicked_callback option typ =
  Foreign.funptr_opt ~runtime_lock:true ~thread_registration:true (rid @-> ptr void @-> returning (void))

let r_checkbox_changed_callback : r_checkbox_changed_callback option typ =
  Foreign.funptr_opt ~runtime_lock:true ~thread_registration:true (rid @-> int @-> ptr void @-> returning (void))

let r_slider_changed_callback : r_slider_changed_callback option typ =
  Foreign.funptr_opt ~runtime_lock:true ~thread_registration:true (rid @-> float @-> ptr void @-> returning (void))

let r_image_finished_callback : r_image_finished_callback option typ =
  Foreign.funptr_opt ~runtime_lock:true ~thread_registration:true (rid @-> ptr void @-> returning (void))

let r_lottie_callback : r_lottie_callback option typ =
  Foreign.funptr_opt ~runtime_lock:true ~thread_registration:true (rid @-> int @-> ptr void @-> returning (void))

let r_text_changed_callback : r_text_changed_callback option typ =
  Foreign.funptr_opt ~runtime_lock:true ~thread_registration:true (rid @-> Helpers.text_typ @-> ptr void @-> returning (void))

let r_spin_box_changed_callback : r_spin_box_changed_callback option typ =
  Foreign.funptr_opt ~runtime_lock:true ~thread_registration:true (rid @-> double @-> ptr void @-> returning (void))

let r_combo_box_changed_callback : r_combo_box_changed_callback option typ =
  Foreign.funptr_opt ~runtime_lock:true ~thread_registration:true (rid @-> int @-> ptr void @-> returning (void))

let r_combo_box_text_callback : r_combo_box_text_callback option typ =
  Foreign.funptr_opt ~runtime_lock:true ~thread_registration:true (rid @-> Helpers.text_typ @-> ptr void @-> returning (void))

let r_list_item_text_callback : r_list_item_text_callback option typ =
  Foreign.funptr_opt ~runtime_lock:true ~thread_registration:true (rid @-> int @-> ptr void @-> returning (ptr char))

let r_list_item_color_callback : r_list_item_color_callback option typ =
  Foreign.funptr_opt ~runtime_lock:true ~thread_registration:true (rid @-> int @-> ptr float @-> ptr float @-> ptr float @-> ptr float @-> ptr void @-> returning (int))

let r_list_event_callback : r_list_event_callback option typ =
  Foreign.funptr_opt ~runtime_lock:true ~thread_registration:true (rid @-> int @-> ptr void @-> returning (void))

let r_tree_event_callback : r_tree_event_callback option typ =
  Foreign.funptr_opt ~runtime_lock:true ~thread_registration:true (rid @-> rid @-> ptr void @-> returning (void))

let r_tree_context_callback : r_tree_context_callback option typ =
  Foreign.funptr_opt ~runtime_lock:true ~thread_registration:true (rid @-> rid @-> float @-> float @-> ptr void @-> returning (void))

let r_menu_item_clicked_callback : r_menu_item_clicked_callback option typ =
  Foreign.funptr_opt ~runtime_lock:true ~thread_registration:true (rid @-> ptr void @-> returning (void))

let r_tile_section_callback : r_tile_section_callback option typ =
  Foreign.funptr_opt ~runtime_lock:true ~thread_registration:true (rid @-> int @-> ptr r_tile_section @-> ptr void @-> returning (void))

let r_tile_item_callback : r_tile_item_callback option typ =
  Foreign.funptr_opt ~runtime_lock:true ~thread_registration:true (rid @-> int @-> ptr r_tile_item @-> ptr void @-> returning (void))

let r_tile_event_callback : r_tile_event_callback option typ =
  Foreign.funptr_opt ~runtime_lock:true ~thread_registration:true (rid @-> int @-> ptr void @-> returning (void))

let r_tile_context_callback : r_tile_context_callback option typ =
  Foreign.funptr_opt ~runtime_lock:true ~thread_registration:true (rid @-> int @-> float @-> float @-> ptr void @-> returning (void))

let r_tile_drag_data_callback : r_tile_drag_data_callback option typ =
  Foreign.funptr_opt ~runtime_lock:true ~thread_registration:true (rid @-> ptr void @-> returning (ptr char))

let r_table_cell_text_callback : r_table_cell_text_callback option typ =
  Foreign.funptr_opt ~runtime_lock:true ~thread_registration:true (rid @-> int @-> int @-> ptr void @-> returning (ptr char))

let r_table_cell_color_callback : r_table_cell_color_callback option typ =
  Foreign.funptr_opt ~runtime_lock:true ~thread_registration:true (rid @-> int @-> int @-> ptr float @-> ptr float @-> ptr float @-> ptr float @-> ptr void @-> returning (int))

let r_table_event_callback : r_table_event_callback option typ =
  Foreign.funptr_opt ~runtime_lock:true ~thread_registration:true (rid @-> int @-> ptr void @-> returning (void))

let r_table_sort_callback : r_table_sort_callback option typ =
  Foreign.funptr_opt ~runtime_lock:true ~thread_registration:true (rid @-> int @-> int @-> ptr void @-> returning (void))

let r_table_cell_edited_callback : r_table_cell_edited_callback option typ =
  Foreign.funptr_opt ~runtime_lock:true ~thread_registration:true (rid @-> int @-> int @-> Helpers.text_typ @-> ptr void @-> returning (int))

let r_tree_table_expand_callback : r_tree_table_expand_callback option typ =
  Foreign.funptr_opt ~runtime_lock:true ~thread_registration:true (rid @-> int @-> int @-> ptr void @-> returning (void))

let r_tree_table_child_count_callback : r_tree_table_child_count_callback option typ =
  Foreign.funptr_opt ~runtime_lock:true ~thread_registration:true (rid @-> int @-> ptr void @-> returning (int))

let r_tree_table_child_callback : r_tree_table_child_callback option typ =
  Foreign.funptr_opt ~runtime_lock:true ~thread_registration:true (rid @-> int @-> int @-> ptr void @-> returning (int))

let r_tree_table_has_children_callback : r_tree_table_has_children_callback option typ =
  Foreign.funptr_opt ~runtime_lock:true ~thread_registration:true (rid @-> int @-> ptr void @-> returning (int))

let r_tree_table_node_text_callback : r_tree_table_node_text_callback option typ =
  Foreign.funptr_opt ~runtime_lock:true ~thread_registration:true (rid @-> int @-> int @-> ptr void @-> returning (ptr char))

let r_tree_table_node_icon_callback : r_tree_table_node_icon_callback option typ =
  Foreign.funptr_opt ~runtime_lock:true ~thread_registration:true (rid @-> int @-> ptr void @-> returning (rid))

let r_date_changed_callback : r_date_changed_callback option typ =
  Foreign.funptr_opt ~runtime_lock:true ~thread_registration:true (rid @-> int @-> int @-> int @-> ptr void @-> returning (void))

let r_date_selection_callback : r_date_selection_callback option typ =
  Foreign.funptr_opt ~runtime_lock:true ~thread_registration:true (rid @-> int @-> int @-> int @-> int @-> int @-> int @-> ptr void @-> returning (void))

let r_time_changed_callback : r_time_changed_callback option typ =
  Foreign.funptr_opt ~runtime_lock:true ~thread_registration:true (rid @-> int @-> int @-> int @-> ptr void @-> returning (void))

let r_toast_callback : r_toast_callback option typ =
  Foreign.funptr_opt ~runtime_lock:true ~thread_registration:true (rid @-> ptr void @-> returning (void))

let r_breadcrumb_callback : r_breadcrumb_callback option typ =
  Foreign.funptr_opt ~runtime_lock:true ~thread_registration:true (rid @-> int @-> ptr void @-> returning (void))

let r_rating_changed_callback : r_rating_changed_callback option typ =
  Foreign.funptr_opt ~runtime_lock:true ~thread_registration:true (rid @-> float @-> ptr void @-> returning (void))

let r_page_changed_callback : r_page_changed_callback option typ =
  Foreign.funptr_opt ~runtime_lock:true ~thread_registration:true (rid @-> int @-> ptr void @-> returning (void))

let r_plot_view_callback : r_plot_view_callback option typ =
  Foreign.funptr_opt ~runtime_lock:true ~thread_registration:true (rid @-> ptr void @-> returning (void))

let r_plot_drag_line_callback : r_plot_drag_line_callback option typ =
  Foreign.funptr_opt ~runtime_lock:true ~thread_registration:true (rid @-> int @-> double @-> ptr void @-> returning (void))

let r_plot_series_callback : r_plot_series_callback option typ =
  Foreign.funptr_opt ~runtime_lock:true ~thread_registration:true (rid @-> int @-> int @-> ptr void @-> returning (void))

let r_chart_slice_callback : r_chart_slice_callback option typ =
  Foreign.funptr_opt ~runtime_lock:true ~thread_registration:true (rid @-> int @-> int @-> ptr void @-> returning (void))

let r_chart_cell_callback : r_chart_cell_callback option typ =
  Foreign.funptr_opt ~runtime_lock:true ~thread_registration:true (rid @-> int @-> int @-> float @-> ptr void @-> returning (void))

let r_pdf_page_changed_callback : r_pdf_page_changed_callback option typ =
  Foreign.funptr_opt ~runtime_lock:true ~thread_registration:true (rid @-> int @-> ptr void @-> returning (void))

let r_carousel_page_changed_callback : r_carousel_page_changed_callback option typ =
  Foreign.funptr_opt ~runtime_lock:true ~thread_registration:true (rid @-> int @-> ptr void @-> returning (void))

let r_map_tile_callback : r_map_tile_callback option typ =
  Foreign.funptr_opt ~runtime_lock:true ~thread_registration:true (rid @-> int @-> int @-> int @-> ptr void @-> returning (void))

let r_map_marker_callback : r_map_marker_callback option typ =
  Foreign.funptr_opt ~runtime_lock:true ~thread_registration:true (rid @-> int @-> ptr void @-> returning (void))

let r_map_view_callback : r_map_view_callback option typ =
  Foreign.funptr_opt ~runtime_lock:true ~thread_registration:true (rid @-> double @-> double @-> double @-> ptr void @-> returning (void))

let r_system_web_view_result_callback : r_system_web_view_result_callback option typ =
  Foreign.funptr_opt ~runtime_lock:true ~thread_registration:true (rid @-> string_opt @-> string_opt @-> ptr void @-> returning (void))

let r_system_web_view_message_callback : r_system_web_view_message_callback option typ =
  Foreign.funptr_opt ~runtime_lock:true ~thread_registration:true (rid @-> Helpers.text_typ @-> ptr void @-> returning (void))

let r_system_web_view_event_callback : r_system_web_view_event_callback option typ =
  Foreign.funptr_opt ~runtime_lock:true ~thread_registration:true (rid @-> int @-> ptr void @-> returning (void))

let r_media_event_callback : r_media_event_callback option typ =
  Foreign.funptr_opt ~runtime_lock:true ~thread_registration:true (rid @-> int @-> ptr void @-> returning (void))

let r_video_view_fullscreen_callback : r_video_view_fullscreen_callback option typ =
  Foreign.funptr_opt ~runtime_lock:true ~thread_registration:true (rid @-> int @-> ptr void @-> returning (void))

let r_text_editor_zoom_callback : r_text_editor_zoom_callback option typ =
  Foreign.funptr_opt ~runtime_lock:true ~thread_registration:true (rid @-> float @-> ptr void @-> returning (void))

let r_completion_callback : r_completion_callback option typ =
  Foreign.funptr_opt ~runtime_lock:true ~thread_registration:true (rid @-> Helpers.text_typ @-> ptr void @-> returning (void))

let r_text_editor_hover_callback : r_text_editor_hover_callback option typ =
  Foreign.funptr_opt ~runtime_lock:true ~thread_registration:true (rid @-> int @-> int @-> ptr void @-> returning (ptr char))

let r_text_editor_changed_callback : r_text_editor_changed_callback option typ =
  Foreign.funptr_opt ~runtime_lock:true ~thread_registration:true (rid @-> ptr void @-> returning (void))

let r_rich_text_changed_callback : r_rich_text_changed_callback option typ =
  Foreign.funptr_opt ~runtime_lock:true ~thread_registration:true (rid @-> ptr void @-> returning (void))

let r_rich_text_link_callback : r_rich_text_link_callback option typ =
  Foreign.funptr_opt ~runtime_lock:true ~thread_registration:true (rid @-> Helpers.text_typ @-> ptr void @-> returning (void))

let r_tray_clicked_callback : r_tray_clicked_callback option typ =
  Foreign.funptr_opt ~runtime_lock:true ~thread_registration:true (rid @-> int @-> ptr void @-> returning (void))

let r_dock_close_callback : r_dock_close_callback option typ =
  Foreign.funptr_opt ~runtime_lock:true ~thread_registration:true (rid @-> rid @-> ptr void @-> returning (int))

let r_dock_float_window_callback : r_dock_float_window_callback option typ =
  Foreign.funptr_opt ~runtime_lock:true ~thread_registration:true (rid @-> rid @-> rid @-> rid @-> ptr void @-> returning (rid))

let r_dock_changed_callback : r_dock_changed_callback option typ =
  Foreign.funptr_opt ~runtime_lock:true ~thread_registration:true (rid @-> ptr void @-> returning (void))

let r_island_changed_callback : r_island_changed_callback option typ =
  Foreign.funptr_opt ~runtime_lock:true ~thread_registration:true (rid @-> int @-> ptr void @-> returning (void))

let r_color_changed_callback : r_color_changed_callback option typ =
  Foreign.funptr_opt ~runtime_lock:true ~thread_registration:true (rid @-> float @-> float @-> float @-> float @-> ptr void @-> returning (void))

let r_timeline_time_callback : r_timeline_time_callback option typ =
  Foreign.funptr_opt ~runtime_lock:true ~thread_registration:true (rid @-> double @-> ptr void @-> returning (void))

let r_timeline_item_callback : r_timeline_item_callback option typ =
  Foreign.funptr_opt ~runtime_lock:true ~thread_registration:true (rid @-> int @-> ptr void @-> returning (void))

let r_node_graph_connect_callback : r_node_graph_connect_callback option typ =
  Foreign.funptr_opt ~runtime_lock:true ~thread_registration:true (rid @-> int @-> int @-> ptr void @-> returning (int))

let r_node_graph_item_callback : r_node_graph_item_callback option typ =
  Foreign.funptr_opt ~runtime_lock:true ~thread_registration:true (rid @-> int @-> ptr void @-> returning (void))

let r_node_graph_context_callback : r_node_graph_context_callback option typ =
  Foreign.funptr_opt ~runtime_lock:true ~thread_registration:true (rid @-> int @-> float @-> float @-> ptr void @-> returning (void))

let r_node_graph_point_callback : r_node_graph_point_callback option typ =
  Foreign.funptr_opt ~runtime_lock:true ~thread_registration:true (rid @-> int @-> float @-> float @-> ptr void @-> returning (void))

let r_block_editor_callback : r_block_editor_callback option typ =
  Foreign.funptr_opt ~runtime_lock:true ~thread_registration:true (rid @-> int @-> ptr void @-> returning (void))

let r_block_editor_context_callback : r_block_editor_context_callback option typ =
  Foreign.funptr_opt ~runtime_lock:true ~thread_registration:true (rid @-> int @-> float @-> float @-> ptr void @-> returning (void))

let r_diff_view_line_callback : r_diff_view_line_callback option typ =
  Foreign.funptr_opt ~runtime_lock:true ~thread_registration:true (rid @-> int @-> int @-> int @-> ptr void @-> returning (void))

let r_dialog_closed_callback : r_dialog_closed_callback option typ =
  Foreign.funptr_opt ~runtime_lock:true ~thread_registration:true (rid @-> int @-> ptr void @-> returning (void))

let r_file_browser_callback : r_file_browser_callback option typ =
  Foreign.funptr_opt ~runtime_lock:true ~thread_registration:true (rid @-> Helpers.text_typ @-> ptr void @-> returning (void))

let r_notification_fallback : r_notification_fallback option typ =
  Foreign.funptr_opt ~runtime_lock:true ~thread_registration:true (Helpers.text_typ @-> Helpers.text_typ @-> int @-> ptr void @-> returning (void))

let r_notification_clicked_callback : r_notification_clicked_callback option typ =
  Foreign.funptr_opt ~runtime_lock:true ~thread_registration:true (ptr void @-> returning (void))

let r_notification_callback : r_notification_callback option typ =
  Foreign.funptr_opt ~runtime_lock:true ~thread_registration:true (Helpers.text_typ @-> int @-> string_opt @-> ptr void @-> returning (void))

let r_permission_callback : r_permission_callback option typ =
  Foreign.funptr_opt ~runtime_lock:true ~thread_registration:true (int @-> int @-> ptr void @-> returning (void))

let r_device_callback : r_device_callback option typ =
  Foreign.funptr_opt ~runtime_lock:true ~thread_registration:true (int @-> ptr r_picked_file @-> int @-> ptr void @-> returning (void))

let r_device_restored_callback : r_device_restored_callback option typ =
  Foreign.funptr_opt ~runtime_lock:true ~thread_registration:true (int @-> int @-> ptr r_picked_file @-> int @-> ptr void @-> returning (void))

let r_viewport_draw_callback : r_viewport_draw_callback option typ =
  Foreign.funptr_opt ~runtime_lock:true ~thread_registration:true (ptr r_viewport_draw_info @-> ptr void @-> returning (void))

let r_viewport_resize_callback : r_viewport_resize_callback option typ =
  Foreign.funptr_opt ~runtime_lock:true ~thread_registration:true (rid @-> int @-> int @-> ptr void @-> returning (void))

let r_paint_callback : r_paint_callback option typ =
  Foreign.funptr_opt ~runtime_lock:true ~thread_registration:true (rid @-> ptr r_painter @-> float @-> float @-> ptr void @-> returning (void))

let r_measure_callback : r_measure_callback option typ =
  Foreign.funptr_opt ~runtime_lock:true ~thread_registration:true (rid @-> ptr float @-> ptr float @-> ptr void @-> returning (void))

let r_xml_reload_callback : r_xml_reload_callback option typ =
  Foreign.funptr_opt ~runtime_lock:true ~thread_registration:true (Helpers.text_typ @-> int @-> ptr void @-> returning (void))

let r_xml_tag_create_callback : r_xml_tag_create_callback option typ =
  Foreign.funptr_opt ~runtime_lock:true ~thread_registration:true (Helpers.text_typ @-> ptr void @-> returning (rid))

let r_xml_tag_attribute_callback : r_xml_tag_attribute_callback option typ =
  Foreign.funptr_opt ~runtime_lock:true ~thread_registration:true (rid @-> Helpers.text_typ @-> Helpers.text_typ @-> ptr void @-> returning (int))

let r_script_log_callback : r_script_log_callback option typ =
  Foreign.funptr_opt ~runtime_lock:true ~thread_registration:true (Helpers.text_typ @-> ptr void @-> returning (void))

let r_script_diagnostic_callback : r_script_diagnostic_callback option typ =
  Foreign.funptr_opt ~runtime_lock:true ~thread_registration:true (int @-> Helpers.text_typ @-> string_opt @-> int @-> int @-> Helpers.text_typ @-> ptr void @-> returning (void))

let r_locale_changed_callback : r_locale_changed_callback option typ =
  Foreign.funptr_opt ~runtime_lock:true ~thread_registration:true (Helpers.text_typ @-> ptr void @-> returning (void))

let r_accessible_press_callback : r_accessible_press_callback option typ =
  Foreign.funptr_opt ~runtime_lock:true ~thread_registration:true (rid @-> ptr void @-> returning (void))

let raven_version_major = 0

let raven_version_minor = 3

let raven_version_patch = 1

let raven_api_version = "0.3"

let r_false = 0

let r_true = 1

let r_invalid_id : rid = Unsigned.UInt32.max_int

let r_color_count = 43

let r_metric_count = 20
