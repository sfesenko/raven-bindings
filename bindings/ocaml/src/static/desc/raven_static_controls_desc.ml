(* Generated from the C headers by tools/bindgen (Raven 0.3): do not edit. *)
[@@@warning "-33"]

open Ctypes
open Raven_common.Types

module Chunk1 (F : Ctypes.FOREIGN) = struct
  open F
  let rlabel_create = foreign "Rlabel_create" (string @-> returning (rid))
  let rlabel_set_text = foreign "Rlabel_set_text" (rid @-> string @-> returning (void))
  let rlabel_get_text = foreign "Rlabel_get_text" (rid @-> returning (string_opt))
  let rlabel_set_font = foreign "Rlabel_set_font" (rid @-> rid @-> returning (void))
  let rlabel_set_text_size = foreign "Rlabel_set_text_size" (rid @-> float @-> returning (void))
  let rlabel_set_text_align = foreign "Rlabel_set_text_align" (rid @-> int @-> returning (void))
  let rlabel_set_wrap = foreign "Rlabel_set_wrap" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rlabel_set_color = foreign "Rlabel_set_color" (rid @-> float @-> float @-> float @-> float @-> returning (void))
  let rlabel_set_markdown = foreign "Rlabel_set_markdown" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rlabel_get_markdown = foreign "Rlabel_get_markdown" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rlabel_set_mermaid = foreign "Rlabel_set_mermaid" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rlabel_get_mermaid = foreign "Rlabel_get_mermaid" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rlabel_set_code_copy = foreign "Rlabel_set_code_copy" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rlabel_get_code_copy = foreign "Rlabel_get_code_copy" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rlabel_set_link_callback = foreign "Rlabel_set_link_callback" (rid @-> r_label_link_callback @-> ptr void @-> returning (void))
  let rlabel_get_plain_text = foreign "Rlabel_get_plain_text" (rid @-> returning (string_opt))
end

module Chunk2 (F : Ctypes.FOREIGN) = struct
  open F
  let rlabel_set_selectable = foreign "Rlabel_set_selectable" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rlabel_get_selectable = foreign "Rlabel_get_selectable" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rlabel_get_selected_text = foreign "Rlabel_get_selected_text" (rid @-> returning (string_opt))
  let rlabel_select_all = foreign "Rlabel_select_all" (rid @-> returning (void))
  let rlabel_clear_selection = foreign "Rlabel_clear_selection" (rid @-> returning (void))
  let rbutton_create = foreign "Rbutton_create" (string @-> returning (rid))
  let rbutton_set_text = foreign "Rbutton_set_text" (rid @-> string @-> returning (void))
  let rbutton_set_style = foreign "Rbutton_set_style" (rid @-> int @-> returning (void))
  let rbutton_set_clicked_callback = foreign "Rbutton_set_clicked_callback" (rid @-> r_button_clicked_callback @-> ptr void @-> returning (void))
  let rcheckbox_create = foreign "Rcheckbox_create" (string @-> returning (rid))
  let rcheckbox_set_text = foreign "Rcheckbox_set_text" (rid @-> string @-> returning (void))
  let rcheckbox_get_text = foreign "Rcheckbox_get_text" (rid @-> returning (string_opt))
  let rcheckbox_set_checked = foreign "Rcheckbox_set_checked" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rcheckbox_is_checked = foreign "Rcheckbox_is_checked" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rcheckbox_set_style = foreign "Rcheckbox_set_style" (rid @-> int @-> returning (void))
  let rcheckbox_set_changed_callback = foreign "Rcheckbox_set_changed_callback" (rid @-> r_checkbox_changed_callback @-> ptr void @-> returning (void))
end

module Chunk3 (F : Ctypes.FOREIGN) = struct
  open F
  let rslider_set_range = foreign "Rslider_set_range" (rid @-> float @-> float @-> returning (void))
  let rslider_set_value = foreign "Rslider_set_value" (rid @-> float @-> returning (void))
  let rslider_get_value = foreign "Rslider_get_value" (rid @-> returning (float))
  let rslider_get_range = foreign "Rslider_get_range" (rid @-> ptr float @-> ptr float @-> ptr float @-> returning (void))
  let rslider_set_step = foreign "Rslider_set_step" (rid @-> float @-> returning (void))
  let rslider_set_orientation = foreign "Rslider_set_orientation" (rid @-> int @-> returning (void))
  let rslider_set_changed_callback = foreign "Rslider_set_changed_callback" (rid @-> r_slider_changed_callback @-> ptr void @-> returning (void))
  let rprogress_bar_set_value = foreign "Rprogress_bar_set_value" (rid @-> float @-> returning (void))
  let rprogress_bar_get_value = foreign "Rprogress_bar_get_value" (rid @-> returning (float))
  let rimage_set_texture = foreign "Rimage_set_texture" (rid @-> rid @-> returning (void))
  let rimage_set_tint_color = foreign "Rimage_set_tint_color" (rid @-> float @-> float @-> float @-> float @-> returning (void))
  let rimage_set_tint_text = foreign "Rimage_set_tint_text" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rimage_set_stretch = foreign "Rimage_set_stretch" (rid @-> int @-> returning (void))
  let rimage_set_region = foreign "Rimage_set_region" (rid @-> float @-> float @-> float @-> float @-> returning (void))
  let rimage_set_corner_radius = foreign "Rimage_set_corner_radius" (rid @-> float @-> returning (void))
  let rimage_is_animated = foreign "Rimage_is_animated" (rid @-> returning (Raven_common.Helpers.bool_typ))
end

module Chunk4 (F : Ctypes.FOREIGN) = struct
  open F
  let rimage_get_frame_count = foreign "Rimage_get_frame_count" (rid @-> returning (int))
  let rimage_get_duration = foreign "Rimage_get_duration" (rid @-> returning (double))
  let rimage_get_frame_delay = foreign "Rimage_get_frame_delay" (rid @-> int @-> returning (double))
  let rimage_play = foreign "Rimage_play" (rid @-> returning (void))
  let rimage_pause = foreign "Rimage_pause" (rid @-> returning (void))
  let rimage_stop = foreign "Rimage_stop" (rid @-> returning (void))
  let rimage_is_playing = foreign "Rimage_is_playing" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rimage_set_frame = foreign "Rimage_set_frame" (rid @-> int @-> returning (void))
  let rimage_get_frame = foreign "Rimage_get_frame" (rid @-> returning (int))
  let rimage_set_loop_count = foreign "Rimage_set_loop_count" (rid @-> int @-> returning (void))
  let rimage_get_loop_count = foreign "Rimage_get_loop_count" (rid @-> returning (int))
  let rimage_set_finished_callback = foreign "Rimage_set_finished_callback" (rid @-> r_image_finished_callback @-> ptr void @-> returning (void))
  let rlottie_view_create = foreign "Rlottie_view_create" (void @-> returning (rid))
  let rlottie_view_load_file = foreign "Rlottie_view_load_file" (rid @-> string @-> returning (Raven_common.Helpers.bool_typ))
  let rlottie_view_load_data = foreign "Rlottie_view_load_data" (rid @-> ptr void @-> size_t @-> returning (Raven_common.Helpers.bool_typ))
  let rlottie_view_is_loaded = foreign "Rlottie_view_is_loaded" (rid @-> returning (Raven_common.Helpers.bool_typ))
end

module Chunk5 (F : Ctypes.FOREIGN) = struct
  open F
  let rlottie_view_get_error = foreign "Rlottie_view_get_error" (rid @-> returning (string_opt))
  let rlottie_view_get_name = foreign "Rlottie_view_get_name" (rid @-> returning (string_opt))
  let rlottie_view_play = foreign "Rlottie_view_play" (rid @-> returning (void))
  let rlottie_view_pause = foreign "Rlottie_view_pause" (rid @-> returning (void))
  let rlottie_view_stop = foreign "Rlottie_view_stop" (rid @-> returning (void))
  let rlottie_view_is_playing = foreign "Rlottie_view_is_playing" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rlottie_view_set_autoplay = foreign "Rlottie_view_set_autoplay" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rlottie_view_set_frame = foreign "Rlottie_view_set_frame" (rid @-> double @-> returning (void))
  let rlottie_view_get_frame = foreign "Rlottie_view_get_frame" (rid @-> returning (double))
  let rlottie_view_set_progress = foreign "Rlottie_view_set_progress" (rid @-> double @-> returning (void))
  let rlottie_view_get_progress = foreign "Rlottie_view_get_progress" (rid @-> returning (double))
  let rlottie_view_set_loop = foreign "Rlottie_view_set_loop" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rlottie_view_get_loop = foreign "Rlottie_view_get_loop" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rlottie_view_set_speed = foreign "Rlottie_view_set_speed" (rid @-> float @-> returning (void))
  let rlottie_view_get_speed = foreign "Rlottie_view_get_speed" (rid @-> returning (float))
  let rlottie_view_set_segment = foreign "Rlottie_view_set_segment" (rid @-> double @-> double @-> returning (void))
end

module Chunk6 (F : Ctypes.FOREIGN) = struct
  open F
  let rlottie_view_get_segment = foreign "Rlottie_view_get_segment" (rid @-> ptr double @-> ptr double @-> returning (void))
  let rlottie_view_get_frame_count = foreign "Rlottie_view_get_frame_count" (rid @-> returning (double))
  let rlottie_view_get_frame_rate = foreign "Rlottie_view_get_frame_rate" (rid @-> returning (float))
  let rlottie_view_get_duration = foreign "Rlottie_view_get_duration" (rid @-> returning (double))
  let rlottie_view_get_size = foreign "Rlottie_view_get_size" (rid @-> ptr float @-> ptr float @-> returning (void))
  let rlottie_view_set_stretch = foreign "Rlottie_view_set_stretch" (rid @-> int @-> returning (void))
  let rlottie_view_set_callback = foreign "Rlottie_view_set_callback" (rid @-> r_lottie_callback @-> ptr void @-> returning (void))
  let rlottie_view_render = foreign "Rlottie_view_render" (rid @-> double @-> int @-> int @-> returning (ptr uint8_t))
  let rlottie_render = foreign "Rlottie_render" (ptr void @-> size_t @-> double @-> int @-> int @-> returning (ptr uint8_t))
  let rlottie_get_info = foreign "Rlottie_get_info" (ptr void @-> size_t @-> ptr float @-> ptr float @-> ptr float @-> ptr double @-> returning (Raven_common.Helpers.bool_typ))
  let rtext_input_set_text = foreign "Rtext_input_set_text" (rid @-> string @-> returning (void))
  let rtext_input_get_text = foreign "Rtext_input_get_text" (rid @-> returning (string_opt))
  let rtext_input_set_placeholder = foreign "Rtext_input_set_placeholder" (rid @-> string @-> returning (void))
  let rtext_input_set_password = foreign "Rtext_input_set_password" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rtext_input_is_password = foreign "Rtext_input_is_password" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rtext_input_is_read_only = foreign "Rtext_input_is_read_only" (rid @-> returning (Raven_common.Helpers.bool_typ))
end

module Chunk7 (F : Ctypes.FOREIGN) = struct
  open F
  let rtext_input_set_read_only = foreign "Rtext_input_set_read_only" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rtext_input_set_max_length = foreign "Rtext_input_set_max_length" (rid @-> int @-> returning (void))
  let rtext_input_select_all = foreign "Rtext_input_select_all" (rid @-> returning (void))
  let rtext_input_set_input_type = foreign "Rtext_input_set_input_type" (rid @-> int @-> returning (void))
  let rtext_input_get_input_type = foreign "Rtext_input_get_input_type" (rid @-> returning (int))
  let rtext_input_set_return_key = foreign "Rtext_input_set_return_key" (rid @-> int @-> returning (void))
  let rtext_input_get_return_key = foreign "Rtext_input_get_return_key" (rid @-> returning (int))
  let rtext_input_set_changed_callback = foreign "Rtext_input_set_changed_callback" (rid @-> r_text_changed_callback @-> ptr void @-> returning (void))
  let rtext_input_set_committed_callback = foreign "Rtext_input_set_committed_callback" (rid @-> r_text_changed_callback @-> ptr void @-> returning (void))
  let rtext_input_set_spell_check = foreign "Rtext_input_set_spell_check" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rtext_input_get_spell_check = foreign "Rtext_input_get_spell_check" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rtext_input_set_spell_language = foreign "Rtext_input_set_spell_language" (rid @-> string_opt @-> returning (void))
  let rspell_is_supported = foreign "Rspell_is_supported" (void @-> returning (Raven_common.Helpers.bool_typ))
  let rspell_get_language_count = foreign "Rspell_get_language_count" (void @-> returning (int))
  let rspell_get_language_at = foreign "Rspell_get_language_at" (int @-> returning (string_opt))
  let rspell_set_language = foreign "Rspell_set_language" (string_opt @-> returning (Raven_common.Helpers.bool_typ))
end

module Chunk8 (F : Ctypes.FOREIGN) = struct
  open F
  let rspell_get_language = foreign "Rspell_get_language" (void @-> returning (string_opt))
  let rspell_check = foreign "Rspell_check" (string @-> string_opt @-> returning (int))
  let rspell_get_misspelling = foreign "Rspell_get_misspelling" (int @-> ptr int @-> ptr int @-> returning (int))
  let rspell_suggest = foreign "Rspell_suggest" (string @-> string @-> returning (int))
  let rspell_get_suggestion = foreign "Rspell_get_suggestion" (int @-> returning (string_opt))
  let rspell_learn = foreign "Rspell_learn" (string @-> string @-> returning (void))
  let rspell_ignore = foreign "Rspell_ignore" (string @-> returning (void))
  let rspin_box_set_range = foreign "Rspin_box_set_range" (rid @-> double @-> double @-> returning (void))
  let rspin_box_set_value = foreign "Rspin_box_set_value" (rid @-> double @-> returning (void))
  let rspin_box_get_value = foreign "Rspin_box_get_value" (rid @-> returning (double))
  let rspin_box_get_range = foreign "Rspin_box_get_range" (rid @-> ptr double @-> ptr double @-> ptr double @-> returning (void))
  let rspin_box_set_step = foreign "Rspin_box_set_step" (rid @-> double @-> returning (void))
  let rspin_box_set_decimals = foreign "Rspin_box_set_decimals" (rid @-> int @-> returning (void))
  let rspin_box_set_buttons = foreign "Rspin_box_set_buttons" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rspin_box_get_buttons = foreign "Rspin_box_get_buttons" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rspin_box_set_changed_callback = foreign "Rspin_box_set_changed_callback" (rid @-> r_spin_box_changed_callback @-> ptr void @-> returning (void))
end

module Chunk9 (F : Ctypes.FOREIGN) = struct
  open F
  let rcombo_box_add_item = foreign "Rcombo_box_add_item" (rid @-> string @-> returning (int))
  let rcombo_box_clear_items = foreign "Rcombo_box_clear_items" (rid @-> returning (void))
  let rcombo_box_get_item_count = foreign "Rcombo_box_get_item_count" (rid @-> returning (int))
  let rcombo_box_get_item_text = foreign "Rcombo_box_get_item_text" (rid @-> int @-> returning (string_opt))
  let rcombo_box_set_selected = foreign "Rcombo_box_set_selected" (rid @-> int @-> returning (void))
  let rcombo_box_get_selected = foreign "Rcombo_box_get_selected" (rid @-> returning (int))
  let rcombo_box_set_changed_callback = foreign "Rcombo_box_set_changed_callback" (rid @-> r_combo_box_changed_callback @-> ptr void @-> returning (void))
  let rcombo_box_set_editable = foreign "Rcombo_box_set_editable" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rcombo_box_is_editable = foreign "Rcombo_box_is_editable" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rcombo_box_set_searchable = foreign "Rcombo_box_set_searchable" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rcombo_box_is_searchable = foreign "Rcombo_box_is_searchable" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rcombo_box_get_text = foreign "Rcombo_box_get_text" (rid @-> returning (string_opt))
  let rcombo_box_set_text = foreign "Rcombo_box_set_text" (rid @-> string @-> returning (void))
  let rcombo_box_set_text_changed_callback = foreign "Rcombo_box_set_text_changed_callback" (rid @-> r_combo_box_text_callback @-> ptr void @-> returning (void))
  let rcombo_box_set_open = foreign "Rcombo_box_set_open" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rcombo_box_is_open = foreign "Rcombo_box_is_open" (rid @-> returning (Raven_common.Helpers.bool_typ))
end

module Chunk10 (F : Ctypes.FOREIGN) = struct
  open F
  let rseparator_set_orientation = foreign "Rseparator_set_orientation" (rid @-> int @-> returning (void))
  let rlist_view_add_item = foreign "Rlist_view_add_item" (rid @-> string @-> returning (int))
  let rlist_view_set_item_text = foreign "Rlist_view_set_item_text" (rid @-> int @-> string @-> returning (void))
  let rlist_view_get_item_text = foreign "Rlist_view_get_item_text" (rid @-> int @-> returning (string_opt))
  let rlist_view_remove_item = foreign "Rlist_view_remove_item" (rid @-> int @-> returning (void))
  let rlist_view_clear_items = foreign "Rlist_view_clear_items" (rid @-> returning (void))
  let rlist_view_get_item_count = foreign "Rlist_view_get_item_count" (rid @-> returning (int))
  let rlist_view_set_virtual_items = foreign "Rlist_view_set_virtual_items" (rid @-> int @-> r_list_item_text_callback @-> ptr void @-> returning (void))
  let rlist_view_set_item_color_callback = foreign "Rlist_view_set_item_color_callback" (rid @-> r_list_item_color_callback @-> ptr void @-> returning (void))
  let rlist_view_set_selected = foreign "Rlist_view_set_selected" (rid @-> int @-> returning (void))
  let rlist_view_get_selected = foreign "Rlist_view_get_selected" (rid @-> returning (int))
  let rlist_view_scroll_to_item = foreign "Rlist_view_scroll_to_item" (rid @-> int @-> returning (void))
  let rlist_view_set_selection_changed_callback = foreign "Rlist_view_set_selection_changed_callback" (rid @-> r_list_event_callback @-> ptr void @-> returning (void))
  let rlist_view_set_activated_callback = foreign "Rlist_view_set_activated_callback" (rid @-> r_list_event_callback @-> ptr void @-> returning (void))
  let rtree_view_add_item = foreign "Rtree_view_add_item" (rid @-> rid @-> string @-> returning (rid))
  let rtree_item_destroy = foreign "Rtree_item_destroy" (rid @-> returning (void))
end

module Chunk11 (F : Ctypes.FOREIGN) = struct
  open F
  let rtree_view_clear_items = foreign "Rtree_view_clear_items" (rid @-> returning (void))
  let rtree_item_is_valid = foreign "Rtree_item_is_valid" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rtree_item_set_text = foreign "Rtree_item_set_text" (rid @-> string @-> returning (void))
  let rtree_item_get_text = foreign "Rtree_item_get_text" (rid @-> returning (string_opt))
  let rtree_item_set_expanded = foreign "Rtree_item_set_expanded" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rtree_item_is_expanded = foreign "Rtree_item_is_expanded" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rtree_item_set_user_handle = foreign "Rtree_item_set_user_handle" (rid @-> ptr void @-> returning (void))
  let rtree_item_get_user_handle = foreign "Rtree_item_get_user_handle" (rid @-> returning (ptr void))
  let rtree_view_get_item_count = foreign "Rtree_view_get_item_count" (rid @-> returning (int))
  let rtree_view_get_item = foreign "Rtree_view_get_item" (rid @-> int @-> returning (rid))
  let rtree_item_get_parent = foreign "Rtree_item_get_parent" (rid @-> returning (rid))
  let rtree_item_get_child_count = foreign "Rtree_item_get_child_count" (rid @-> returning (int))
  let rtree_item_get_child = foreign "Rtree_item_get_child" (rid @-> int @-> returning (rid))
  let rtree_view_set_selected_item = foreign "Rtree_view_set_selected_item" (rid @-> rid @-> returning (void))
  let rtree_view_get_selected_item = foreign "Rtree_view_get_selected_item" (rid @-> returning (rid))
  let rtree_view_set_selection_changed_callback = foreign "Rtree_view_set_selection_changed_callback" (rid @-> r_tree_event_callback @-> ptr void @-> returning (void))
end

module Chunk12 (F : Ctypes.FOREIGN) = struct
  open F
  let rtree_view_set_activated_callback = foreign "Rtree_view_set_activated_callback" (rid @-> r_tree_event_callback @-> ptr void @-> returning (void))
  let rtree_item_set_icon = foreign "Rtree_item_set_icon" (rid @-> rid @-> float @-> float @-> float @-> float @-> returning (void))
  let rtree_item_set_text_color = foreign "Rtree_item_set_text_color" (rid @-> float @-> float @-> float @-> float @-> returning (void))
  let rtree_view_set_multi_select = foreign "Rtree_view_set_multi_select" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rtree_item_set_selected = foreign "Rtree_item_set_selected" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rtree_item_is_selected = foreign "Rtree_item_is_selected" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rtree_view_clear_selection = foreign "Rtree_view_clear_selection" (rid @-> returning (void))
  let rtree_view_get_selection_count = foreign "Rtree_view_get_selection_count" (rid @-> returning (int))
  let rtree_view_get_selection = foreign "Rtree_view_get_selection" (rid @-> int @-> returning (rid))
  let rtree_view_scroll_to_item = foreign "Rtree_view_scroll_to_item" (rid @-> rid @-> returning (void))
  let rtree_view_set_context_callback = foreign "Rtree_view_set_context_callback" (rid @-> r_tree_context_callback @-> ptr void @-> returning (void))
  let rtree_view_set_drag_type = foreign "Rtree_view_set_drag_type" (rid @-> string_opt @-> returning (void))
  let rtree_view_get_item_at = foreign "Rtree_view_get_item_at" (rid @-> float @-> float @-> returning (rid))
  let rtree_view_set_drop_highlight = foreign "Rtree_view_set_drop_highlight" (rid @-> rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rmenu_bar_set_native = foreign "Rmenu_bar_set_native" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rmenu_bar_is_native = foreign "Rmenu_bar_is_native" (rid @-> returning (Raven_common.Helpers.bool_typ))
end

module Chunk13 (F : Ctypes.FOREIGN) = struct
  open F
  let rmenu_add_menu = foreign "Rmenu_add_menu" (rid @-> string @-> returning (rid))
  let rmenu_set_title = foreign "Rmenu_set_title" (rid @-> string @-> returning (void))
  let rmenu_add_item = foreign "Rmenu_add_item" (rid @-> string @-> returning (rid))
  let rmenu_add_separator = foreign "Rmenu_add_separator" (rid @-> returning (rid))
  let rmenu_add_header = foreign "Rmenu_add_header" (rid @-> string @-> returning (rid))
  let rmenu_bar_add_divider = foreign "Rmenu_bar_add_divider" (rid @-> returning (rid))
  let rmenu_set_title_color = foreign "Rmenu_set_title_color" (rid @-> float @-> float @-> float @-> float @-> returning (void))
  let rmenu_item_set_text = foreign "Rmenu_item_set_text" (rid @-> string @-> returning (void))
  let rmenu_item_get_text = foreign "Rmenu_item_get_text" (rid @-> returning (string_opt))
  let rmenu_item_set_shortcut = foreign "Rmenu_item_set_shortcut" (rid @-> int @-> Raven_common.Helpers.bits_typ @-> returning (void))
  let rmenu_item_set_shortcut_text = foreign "Rmenu_item_set_shortcut_text" (rid @-> string_opt @-> returning (void))
  let rmenu_item_set_checkable = foreign "Rmenu_item_set_checkable" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rmenu_item_set_checked = foreign "Rmenu_item_set_checked" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rmenu_item_set_icon = foreign "Rmenu_item_set_icon" (rid @-> rid @-> float @-> float @-> float @-> float @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rmenu_item_is_checked = foreign "Rmenu_item_is_checked" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rmenu_item_set_clicked_callback = foreign "Rmenu_item_set_clicked_callback" (rid @-> r_menu_item_clicked_callback @-> ptr void @-> returning (void))
end

module Chunk14 (F : Ctypes.FOREIGN) = struct
  open F
  let rmenu_open = foreign "Rmenu_open" (rid @-> rid @-> float @-> float @-> returning (void))
  let rwindow_close_popups = foreign "Rwindow_close_popups" (rid @-> returning (void))
  let rtile_view_set_items = foreign "Rtile_view_set_items" (rid @-> int @-> r_tile_item_callback @-> ptr void @-> returning (void))
  let rtile_view_refresh = foreign "Rtile_view_refresh" (rid @-> returning (void))
  let rtile_view_get_count = foreign "Rtile_view_get_count" (rid @-> returning (int))
  let rtile_view_set_tile_size = foreign "Rtile_view_set_tile_size" (rid @-> float @-> float @-> float @-> returning (void))
  let rtile_view_set_empty_text = foreign "Rtile_view_set_empty_text" (rid @-> string @-> returning (void))
  let rtile_view_set_icon_width = foreign "Rtile_view_set_icon_width" (rid @-> float @-> returning (void))
  let rtile_view_set_sections = foreign "Rtile_view_set_sections" (rid @-> int @-> r_tile_section_callback @-> ptr void @-> returning (void))
  let rtile_view_get_section_count = foreign "Rtile_view_get_section_count" (rid @-> returning (int))
  let rtile_view_get_section_of = foreign "Rtile_view_get_section_of" (rid @-> int @-> returning (int))
  let rtile_view_set_section_folded = foreign "Rtile_view_set_section_folded" (rid @-> int @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rtile_view_is_section_folded = foreign "Rtile_view_is_section_folded" (rid @-> int @-> returning (Raven_common.Helpers.bool_typ))
  let rtile_view_get_section_at = foreign "Rtile_view_get_section_at" (rid @-> float @-> float @-> returning (int))
  let rtile_view_set_section_toggled_callback = foreign "Rtile_view_set_section_toggled_callback" (rid @-> r_tile_event_callback @-> ptr void @-> returning (void))
  let rtile_view_set_selected = foreign "Rtile_view_set_selected" (rid @-> int @-> Raven_common.Helpers.bool_typ @-> returning (void))
end

module Chunk15 (F : Ctypes.FOREIGN) = struct
  open F
  let rtile_view_is_selected = foreign "Rtile_view_is_selected" (rid @-> int @-> returning (Raven_common.Helpers.bool_typ))
  let rtile_view_clear_selection = foreign "Rtile_view_clear_selection" (rid @-> returning (void))
  let rtile_view_select_only = foreign "Rtile_view_select_only" (rid @-> int @-> returning (void))
  let rtile_view_get_current = foreign "Rtile_view_get_current" (rid @-> returning (int))
  let rtile_view_get_selection_count = foreign "Rtile_view_get_selection_count" (rid @-> returning (int))
  let rtile_view_get_selection = foreign "Rtile_view_get_selection" (rid @-> int @-> returning (int))
  let rtile_view_scroll_to = foreign "Rtile_view_scroll_to" (rid @-> int @-> returning (void))
  let rtile_view_get_item_at = foreign "Rtile_view_get_item_at" (rid @-> float @-> float @-> returning (int))
  let rtile_view_set_drop_highlight = foreign "Rtile_view_set_drop_highlight" (rid @-> int @-> returning (void))
  let rtile_view_set_drag_type = foreign "Rtile_view_set_drag_type" (rid @-> string @-> returning (void))
  let rtile_view_set_drag_data_callback = foreign "Rtile_view_set_drag_data_callback" (rid @-> r_tile_drag_data_callback @-> ptr void @-> returning (void))
  let rtile_view_set_drag_out_callback = foreign "Rtile_view_set_drag_out_callback" (rid @-> r_tile_event_callback @-> ptr void @-> returning (void))
  let rtile_view_set_selection_changed_callback = foreign "Rtile_view_set_selection_changed_callback" (rid @-> r_tile_event_callback @-> ptr void @-> returning (void))
  let rtile_view_set_activated_callback = foreign "Rtile_view_set_activated_callback" (rid @-> r_tile_event_callback @-> ptr void @-> returning (void))
  let rtile_view_set_context_callback = foreign "Rtile_view_set_context_callback" (rid @-> r_tile_context_callback @-> ptr void @-> returning (void))
  let rtable_add_column = foreign "Rtable_add_column" (rid @-> string @-> float @-> returning (int))
end

module Chunk16 (F : Ctypes.FOREIGN) = struct
  open F
  let rtable_get_column_count = foreign "Rtable_get_column_count" (rid @-> returning (int))
  let rtable_clear_columns = foreign "Rtable_clear_columns" (rid @-> returning (void))
  let rtable_set_column_header = foreign "Rtable_set_column_header" (rid @-> int @-> string @-> returning (void))
  let rtable_get_column_header = foreign "Rtable_get_column_header" (rid @-> int @-> returning (string_opt))
  let rtable_set_column_width = foreign "Rtable_set_column_width" (rid @-> int @-> float @-> returning (void))
  let rtable_get_column_width = foreign "Rtable_get_column_width" (rid @-> int @-> returning (float))
  let rtable_set_column_fill = foreign "Rtable_set_column_fill" (rid @-> int @-> float @-> returning (void))
  let rtable_set_column_sortable = foreign "Rtable_set_column_sortable" (rid @-> int @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rtable_set_column_align = foreign "Rtable_set_column_align" (rid @-> int @-> float @-> returning (void))
  let rtable_add_row = foreign "Rtable_add_row" (rid @-> string_opt @-> returning (int))
  let rtable_set_cell = foreign "Rtable_set_cell" (rid @-> int @-> int @-> string @-> returning (void))
  let rtable_get_cell = foreign "Rtable_get_cell" (rid @-> int @-> int @-> returning (string_opt))
  let rtable_remove_row = foreign "Rtable_remove_row" (rid @-> int @-> returning (void))
  let rtable_clear_rows = foreign "Rtable_clear_rows" (rid @-> returning (void))
  let rtable_get_row_count = foreign "Rtable_get_row_count" (rid @-> returning (int))
  let rtable_set_virtual_rows = foreign "Rtable_set_virtual_rows" (rid @-> int @-> r_table_cell_text_callback @-> ptr void @-> returning (void))
end

module Chunk17 (F : Ctypes.FOREIGN) = struct
  open F
  let rtable_set_cell_color_callback = foreign "Rtable_set_cell_color_callback" (rid @-> r_table_cell_color_callback @-> ptr void @-> returning (void))
  let rtable_set_cell_text_color = foreign "Rtable_set_cell_text_color" (rid @-> int @-> int @-> float @-> float @-> float @-> float @-> returning (void))
  let rtable_set_multi_select = foreign "Rtable_set_multi_select" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rtable_set_selection_mode = foreign "Rtable_set_selection_mode" (rid @-> int @-> returning (void))
  let rtable_get_selection_mode = foreign "Rtable_get_selection_mode" (rid @-> returning (int))
  let rtable_set_row_selected = foreign "Rtable_set_row_selected" (rid @-> int @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rtable_is_row_selected = foreign "Rtable_is_row_selected" (rid @-> int @-> returning (Raven_common.Helpers.bool_typ))
  let rtable_select_range = foreign "Rtable_select_range" (rid @-> int @-> int @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rtable_select_all = foreign "Rtable_select_all" (rid @-> returning (void))
  let rtable_clear_selection = foreign "Rtable_clear_selection" (rid @-> returning (void))
  let rtable_get_selection_count = foreign "Rtable_get_selection_count" (rid @-> returning (int))
  let rtable_get_selection = foreign "Rtable_get_selection" (rid @-> int @-> returning (int))
  let rtable_get_selection_range_count = foreign "Rtable_get_selection_range_count" (rid @-> returning (int))
  let rtable_get_selection_range = foreign "Rtable_get_selection_range" (rid @-> int @-> ptr int @-> ptr int @-> returning (Raven_common.Helpers.bool_typ))
  let rtable_set_selected = foreign "Rtable_set_selected" (rid @-> int @-> returning (void))
  let rtable_get_selected = foreign "Rtable_get_selected" (rid @-> returning (int))
end

module Chunk18 (F : Ctypes.FOREIGN) = struct
  open F
  let rtable_get_current_row = foreign "Rtable_get_current_row" (rid @-> returning (int))
  let rtable_scroll_to_row = foreign "Rtable_scroll_to_row" (rid @-> int @-> returning (void))
  let rtable_sort = foreign "Rtable_sort" (rid @-> int @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rtable_get_sort_column = foreign "Rtable_get_sort_column" (rid @-> returning (int))
  let rtable_is_sort_descending = foreign "Rtable_is_sort_descending" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rtable_set_header_visible = foreign "Rtable_set_header_visible" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rtable_set_grid_lines = foreign "Rtable_set_grid_lines" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rtable_set_striped = foreign "Rtable_set_striped" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rtable_set_selection_changed_callback = foreign "Rtable_set_selection_changed_callback" (rid @-> r_table_event_callback @-> ptr void @-> returning (void))
  let rtable_set_activated_callback = foreign "Rtable_set_activated_callback" (rid @-> r_table_event_callback @-> ptr void @-> returning (void))
  let rtable_set_sort_callback = foreign "Rtable_set_sort_callback" (rid @-> r_table_sort_callback @-> ptr void @-> returning (void))
  let rtable_set_column_editable = foreign "Rtable_set_column_editable" (rid @-> int @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rtable_is_column_editable = foreign "Rtable_is_column_editable" (rid @-> int @-> returning (Raven_common.Helpers.bool_typ))
  let rtable_set_cell_edited_callback = foreign "Rtable_set_cell_edited_callback" (rid @-> r_table_cell_edited_callback @-> ptr void @-> returning (void))
  let rtable_edit_cell = foreign "Rtable_edit_cell" (rid @-> int @-> int @-> returning (Raven_common.Helpers.bool_typ))
  let rtable_is_editing = foreign "Rtable_is_editing" (rid @-> returning (Raven_common.Helpers.bool_typ))
end

module Chunk19 (F : Ctypes.FOREIGN) = struct
  open F
  let rtable_end_edit = foreign "Rtable_end_edit" (rid @-> Raven_common.Helpers.bool_typ @-> returning (Raven_common.Helpers.bool_typ))
  let rtable_set_frozen_columns = foreign "Rtable_set_frozen_columns" (rid @-> int @-> returning (void))
  let rtable_get_frozen_columns = foreign "Rtable_get_frozen_columns" (rid @-> returning (int))
  let rtable_set_column_kind = foreign "Rtable_set_column_kind" (rid @-> int @-> int @-> returning (void))
  let rtable_get_column_kind = foreign "Rtable_get_column_kind" (rid @-> int @-> returning (int))
  let rtable_is_cell_checked = foreign "Rtable_is_cell_checked" (rid @-> int @-> int @-> returning (Raven_common.Helpers.bool_typ))
  let rtable_set_cell_checked = foreign "Rtable_set_cell_checked" (rid @-> int @-> int @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rtree_table_add_node = foreign "Rtree_table_add_node" (rid @-> int @-> string_opt @-> returning (int))
  let rtree_table_insert_node = foreign "Rtree_table_insert_node" (rid @-> int @-> int @-> string_opt @-> returning (int))
  let rtree_table_remove_node = foreign "Rtree_table_remove_node" (rid @-> int @-> returning (void))
  let rtree_table_move_node = foreign "Rtree_table_move_node" (rid @-> int @-> int @-> int @-> returning (Raven_common.Helpers.bool_typ))
  let rtree_table_is_node_valid = foreign "Rtree_table_is_node_valid" (rid @-> int @-> returning (Raven_common.Helpers.bool_typ))
  let rtree_table_get_node_count = foreign "Rtree_table_get_node_count" (rid @-> returning (int))
  let rtree_table_get_parent = foreign "Rtree_table_get_parent" (rid @-> int @-> returning (int))
  let rtree_table_get_child_count = foreign "Rtree_table_get_child_count" (rid @-> int @-> returning (int))
  let rtree_table_get_child = foreign "Rtree_table_get_child" (rid @-> int @-> int @-> returning (int))
end

module Chunk20 (F : Ctypes.FOREIGN) = struct
  open F
  let rtree_table_get_depth = foreign "Rtree_table_get_depth" (rid @-> int @-> returning (int))
  let rtree_table_set_node_cell = foreign "Rtree_table_set_node_cell" (rid @-> int @-> int @-> string @-> returning (void))
  let rtree_table_get_node_cell = foreign "Rtree_table_get_node_cell" (rid @-> int @-> int @-> returning (string_opt))
  let rtree_table_set_node_icon = foreign "Rtree_table_set_node_icon" (rid @-> int @-> rid @-> returning (void))
  let rtree_table_get_node_icon = foreign "Rtree_table_get_node_icon" (rid @-> int @-> returning (rid))
  let rtree_table_set_node_has_children = foreign "Rtree_table_set_node_has_children" (rid @-> int @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rtree_table_set_expanded = foreign "Rtree_table_set_expanded" (rid @-> int @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rtree_table_is_expanded = foreign "Rtree_table_is_expanded" (rid @-> int @-> returning (Raven_common.Helpers.bool_typ))
  let rtree_table_expand_all = foreign "Rtree_table_expand_all" (rid @-> int @-> returning (void))
  let rtree_table_collapse_all = foreign "Rtree_table_collapse_all" (rid @-> int @-> returning (void))
  let rtree_table_get_row_node = foreign "Rtree_table_get_row_node" (rid @-> int @-> returning (int))
  let rtree_table_get_node_row = foreign "Rtree_table_get_node_row" (rid @-> int @-> returning (int))
  let rtree_table_reveal_node = foreign "Rtree_table_reveal_node" (rid @-> int @-> returning (void))
  let rtree_table_select_node = foreign "Rtree_table_select_node" (rid @-> int @-> returning (void))
  let rtree_table_get_selected_node = foreign "Rtree_table_get_selected_node" (rid @-> returning (int))
  let rtree_table_set_expanded_callback = foreign "Rtree_table_set_expanded_callback" (rid @-> r_tree_table_expand_callback @-> ptr void @-> returning (void))
end

module Chunk21 (F : Ctypes.FOREIGN) = struct
  open F
  let rtree_table_set_virtual = foreign "Rtree_table_set_virtual" (rid @-> r_tree_table_child_count_callback @-> r_tree_table_child_callback @-> r_tree_table_has_children_callback @-> r_tree_table_node_text_callback @-> ptr void @-> returning (void))
  let rtree_table_set_icon_callback = foreign "Rtree_table_set_icon_callback" (rid @-> r_tree_table_node_icon_callback @-> ptr void @-> returning (void))
  let rtree_table_refresh = foreign "Rtree_table_refresh" (rid @-> int @-> returning (void))
  let rtree_table_set_guide_lines = foreign "Rtree_table_set_guide_lines" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rtree_table_get_guide_lines = foreign "Rtree_table_get_guide_lines" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rtree_table_set_type_search = foreign "Rtree_table_set_type_search" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rdate_picker_set_date = foreign "Rdate_picker_set_date" (rid @-> int @-> int @-> int @-> returning (void))
  let rdate_picker_get_date = foreign "Rdate_picker_get_date" (rid @-> ptr int @-> ptr int @-> ptr int @-> returning (void))
  let rdate_picker_set_range = foreign "Rdate_picker_set_range" (rid @-> int @-> int @-> int @-> int @-> int @-> int @-> returning (void))
  let rdate_picker_set_first_day_of_week = foreign "Rdate_picker_set_first_day_of_week" (rid @-> int @-> returning (void))
  let rdate_picker_set_format = foreign "Rdate_picker_set_format" (rid @-> string @-> returning (void))
  let rdate_picker_get_text = foreign "Rdate_picker_get_text" (rid @-> returning (string_opt))
  let rdate_picker_set_open = foreign "Rdate_picker_set_open" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rdate_picker_is_open = foreign "Rdate_picker_is_open" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rdate_picker_set_changed_callback = foreign "Rdate_picker_set_changed_callback" (rid @-> r_date_changed_callback @-> ptr void @-> returning (void))
  let rdate_picker_set_time_zone = foreign "Rdate_picker_set_time_zone" (rid @-> string_opt @-> returning (void))
end

module Chunk22 (F : Ctypes.FOREIGN) = struct
  open F
  let rdate_picker_get_time_zone = foreign "Rdate_picker_get_time_zone" (rid @-> returning (string_opt))
  let rdate_picker_set_instant = foreign "Rdate_picker_set_instant" (rid @-> double @-> returning (void))
  let rdate_picker_get_instant = foreign "Rdate_picker_get_instant" (rid @-> returning (double))
  let rdate_picker_set_selection_mode = foreign "Rdate_picker_set_selection_mode" (rid @-> int @-> returning (void))
  let rdate_picker_get_selection_mode = foreign "Rdate_picker_get_selection_mode" (rid @-> returning (int))
  let rdate_picker_set_selection = foreign "Rdate_picker_set_selection" (rid @-> int @-> int @-> int @-> int @-> int @-> int @-> returning (void))
  let rdate_picker_get_selection = foreign "Rdate_picker_get_selection" (rid @-> ptr int @-> ptr int @-> ptr int @-> ptr int @-> ptr int @-> ptr int @-> returning (Raven_common.Helpers.bool_typ))
  let rdate_picker_clear_selection = foreign "Rdate_picker_clear_selection" (rid @-> returning (void))
  let rdate_picker_get_selection_instants = foreign "Rdate_picker_get_selection_instants" (rid @-> ptr double @-> ptr double @-> returning (Raven_common.Helpers.bool_typ))
  let rdate_picker_set_selection_callback = foreign "Rdate_picker_set_selection_callback" (rid @-> r_date_selection_callback @-> ptr void @-> returning (void))
  let rdate_picker_set_month_count = foreign "Rdate_picker_set_month_count" (rid @-> int @-> returning (void))
  let rdate_picker_get_month_count = foreign "Rdate_picker_get_month_count" (rid @-> returning (int))
  let rdate_picker_set_selection_limits = foreign "Rdate_picker_set_selection_limits" (rid @-> int @-> int @-> returning (void))
  let rdate_picker_set_placeholder = foreign "Rdate_picker_set_placeholder" (rid @-> string_opt @-> returning (void))
  let rdate_picker_add_preset = foreign "Rdate_picker_add_preset" (rid @-> string @-> int @-> int @-> int @-> int @-> int @-> int @-> returning (void))
  let rdate_picker_clear_presets = foreign "Rdate_picker_clear_presets" (rid @-> returning (void))
end

module Chunk23 (F : Ctypes.FOREIGN) = struct
  open F
  let rdate_picker_get_preset_count = foreign "Rdate_picker_get_preset_count" (rid @-> returning (int))
  let rtime_picker_set_time = foreign "Rtime_picker_set_time" (rid @-> int @-> int @-> int @-> returning (void))
  let rtime_picker_get_time = foreign "Rtime_picker_get_time" (rid @-> ptr int @-> ptr int @-> ptr int @-> returning (void))
  let rtime_picker_set_seconds_visible = foreign "Rtime_picker_set_seconds_visible" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rtime_picker_set_minute_step = foreign "Rtime_picker_set_minute_step" (rid @-> int @-> returning (void))
  let rtime_picker_set_changed_callback = foreign "Rtime_picker_set_changed_callback" (rid @-> r_time_changed_callback @-> ptr void @-> returning (void))
  let rtime_picker_set_clock = foreign "Rtime_picker_set_clock" (rid @-> int @-> returning (void))
  let rtime_picker_get_clock = foreign "Rtime_picker_get_clock" (rid @-> returning (int))
  let rtime_picker_get_text = foreign "Rtime_picker_get_text" (rid @-> returning (string_opt))
  let rtime_picker_set_time_zone = foreign "Rtime_picker_set_time_zone" (rid @-> string_opt @-> returning (void))
  let rtime_picker_get_time_zone = foreign "Rtime_picker_get_time_zone" (rid @-> returning (string_opt))
  let rtime_picker_set_time_zone_visible = foreign "Rtime_picker_set_time_zone_visible" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rtime_picker_set_date = foreign "Rtime_picker_set_date" (rid @-> int @-> int @-> int @-> returning (void))
  let rtime_picker_get_date = foreign "Rtime_picker_get_date" (rid @-> ptr int @-> ptr int @-> ptr int @-> returning (void))
  let rtime_picker_set_instant = foreign "Rtime_picker_set_instant" (rid @-> double @-> returning (void))
  let rtime_picker_get_instant = foreign "Rtime_picker_get_instant" (rid @-> returning (double))
end

module Chunk24 (F : Ctypes.FOREIGN) = struct
  open F
  let rtoast_show = foreign "Rtoast_show" (rid @-> string @-> double @-> returning (void))
  let rtoast_show_kind = foreign "Rtoast_show_kind" (rid @-> string @-> int @-> double @-> returning (void))
  let rtoast_hide = foreign "Rtoast_hide" (rid @-> returning (void))
  let rtoast_clear = foreign "Rtoast_clear" (rid @-> returning (void))
  let rtoast_is_shown = foreign "Rtoast_is_shown" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rtoast_get_count = foreign "Rtoast_get_count" (rid @-> returning (int))
  let rtoast_get_text = foreign "Rtoast_get_text" (rid @-> returning (string_opt))
  let rtoast_set_queue = foreign "Rtoast_set_queue" (rid @-> int @-> returning (void))
  let rtoast_get_queue = foreign "Rtoast_get_queue" (rid @-> returning (int))
  let rtoast_set_max_visible = foreign "Rtoast_set_max_visible" (rid @-> int @-> returning (void))
  let rtoast_set_kind = foreign "Rtoast_set_kind" (rid @-> int @-> returning (void))
  let rtoast_set_action_text = foreign "Rtoast_set_action_text" (rid @-> string_opt @-> returning (void))
  let rtoast_set_action_callback = foreign "Rtoast_set_action_callback" (rid @-> r_toast_callback @-> ptr void @-> returning (void))
  let rbreadcrumb_set_items = foreign "Rbreadcrumb_set_items" (rid @-> string @-> returning (void))
  let rbreadcrumb_add_item = foreign "Rbreadcrumb_add_item" (rid @-> string @-> returning (int))
  let rbreadcrumb_truncate = foreign "Rbreadcrumb_truncate" (rid @-> int @-> returning (void))
end

module Chunk25 (F : Ctypes.FOREIGN) = struct
  open F
  let rbreadcrumb_get_item_count = foreign "Rbreadcrumb_get_item_count" (rid @-> returning (int))
  let rbreadcrumb_get_item_text = foreign "Rbreadcrumb_get_item_text" (rid @-> int @-> returning (string_opt))
  let rbreadcrumb_set_clicked_callback = foreign "Rbreadcrumb_set_clicked_callback" (rid @-> r_breadcrumb_callback @-> ptr void @-> returning (void))
  let rrating_set_value = foreign "Rrating_set_value" (rid @-> float @-> returning (void))
  let rrating_get_value = foreign "Rrating_get_value" (rid @-> returning (float))
  let rrating_set_max = foreign "Rrating_set_max" (rid @-> int @-> returning (void))
  let rrating_get_max = foreign "Rrating_get_max" (rid @-> returning (int))
  let rrating_set_allow_half = foreign "Rrating_set_allow_half" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rrating_set_read_only = foreign "Rrating_set_read_only" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rrating_set_star_size = foreign "Rrating_set_star_size" (rid @-> float @-> returning (void))
  let rrating_set_changed_callback = foreign "Rrating_set_changed_callback" (rid @-> r_rating_changed_callback @-> ptr void @-> returning (void))
  let rpagination_set_page_count = foreign "Rpagination_set_page_count" (rid @-> int @-> returning (void))
  let rpagination_get_page_count = foreign "Rpagination_get_page_count" (rid @-> returning (int))
  let rpagination_set_page = foreign "Rpagination_set_page" (rid @-> int @-> returning (void))
  let rpagination_get_page = foreign "Rpagination_get_page" (rid @-> returning (int))
  let rpagination_set_siblings = foreign "Rpagination_set_siblings" (rid @-> int @-> returning (void))
end

module Chunk26 (F : Ctypes.FOREIGN) = struct
  open F
  let rpagination_set_changed_callback = foreign "Rpagination_set_changed_callback" (rid @-> r_page_changed_callback @-> ptr void @-> returning (void))
  let rplot_set_title = foreign "Rplot_set_title" (rid @-> string @-> returning (void))
  let rplot_get_title = foreign "Rplot_get_title" (rid @-> returning (string_opt))
  let rplot_add_series = foreign "Rplot_add_series" (rid @-> string_opt @-> returning (int))
  let rplot_remove_series = foreign "Rplot_remove_series" (rid @-> int @-> returning (void))
  let rplot_clear = foreign "Rplot_clear" (rid @-> returning (void))
  let rplot_get_series_count = foreign "Rplot_get_series_count" (rid @-> returning (int))
  let rplot_set_series_name = foreign "Rplot_set_series_name" (rid @-> int @-> string @-> returning (void))
  let rplot_get_series_name = foreign "Rplot_get_series_name" (rid @-> int @-> returning (string_opt))
  let rplot_set_series_data = foreign "Rplot_set_series_data" (rid @-> int @-> ptr double @-> ptr double @-> int @-> returning (void))
  let rplot_append_series_data = foreign "Rplot_append_series_data" (rid @-> int @-> ptr double @-> ptr double @-> int @-> returning (void))
  let rplot_add_point = foreign "Rplot_add_point" (rid @-> int @-> double @-> double @-> returning (void))
  let rplot_clear_series_data = foreign "Rplot_clear_series_data" (rid @-> int @-> returning (void))
  let rplot_get_point_count = foreign "Rplot_get_point_count" (rid @-> int @-> returning (int))
  let rplot_get_point = foreign "Rplot_get_point" (rid @-> int @-> int @-> ptr double @-> ptr double @-> returning (Raven_common.Helpers.bool_typ))
  let rplot_set_series_max_points = foreign "Rplot_set_series_max_points" (rid @-> int @-> int @-> returning (void))
end

module Chunk27 (F : Ctypes.FOREIGN) = struct
  open F
  let rplot_set_series_color = foreign "Rplot_set_series_color" (rid @-> int @-> float @-> float @-> float @-> float @-> returning (void))
  let rplot_set_series_line = foreign "Rplot_set_series_line" (rid @-> int @-> int @-> float @-> returning (void))
  let rplot_set_series_marker = foreign "Rplot_set_series_marker" (rid @-> int @-> int @-> float @-> returning (void))
  let rplot_set_series_marker_filled = foreign "Rplot_set_series_marker_filled" (rid @-> int @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rplot_set_series_step = foreign "Rplot_set_series_step" (rid @-> int @-> int @-> returning (void))
  let rplot_set_series_fill = foreign "Rplot_set_series_fill" (rid @-> int @-> float @-> returning (void))
  let rplot_set_series_axes = foreign "Rplot_set_series_axes" (rid @-> int @-> int @-> int @-> returning (void))
  let rplot_set_series_visible = foreign "Rplot_set_series_visible" (rid @-> int @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rplot_is_series_visible = foreign "Rplot_is_series_visible" (rid @-> int @-> returning (Raven_common.Helpers.bool_typ))
  let rplot_set_axis_label = foreign "Rplot_set_axis_label" (rid @-> int @-> string @-> returning (void))
  let rplot_get_axis_label = foreign "Rplot_get_axis_label" (rid @-> int @-> returning (string_opt))
  let rplot_set_axis_scale = foreign "Rplot_set_axis_scale" (rid @-> int @-> int @-> returning (void))
  let rplot_get_axis_scale = foreign "Rplot_get_axis_scale" (rid @-> int @-> returning (int))
  let rplot_set_axis_linear_threshold = foreign "Rplot_set_axis_linear_threshold" (rid @-> int @-> double @-> returning (void))
  let rplot_set_axis_range = foreign "Rplot_set_axis_range" (rid @-> int @-> double @-> double @-> returning (void))
  let rplot_get_axis_range = foreign "Rplot_get_axis_range" (rid @-> int @-> ptr double @-> ptr double @-> returning (void))
end

module Chunk28 (F : Ctypes.FOREIGN) = struct
  open F
  let rplot_set_axis_auto_fit = foreign "Rplot_set_axis_auto_fit" (rid @-> int @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rplot_is_axis_auto_fit = foreign "Rplot_is_axis_auto_fit" (rid @-> int @-> returning (Raven_common.Helpers.bool_typ))
  let rplot_set_axis_format = foreign "Rplot_set_axis_format" (rid @-> int @-> string_opt @-> returning (void))
  let rplot_set_axis_visible = foreign "Rplot_set_axis_visible" (rid @-> int @-> int @-> returning (void))
  let rplot_set_axis_grid = foreign "Rplot_set_axis_grid" (rid @-> int @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rplot_set_axis_inverted = foreign "Rplot_set_axis_inverted" (rid @-> int @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rplot_set_axis_locked = foreign "Rplot_set_axis_locked" (rid @-> int @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rplot_fit = foreign "Rplot_fit" (rid @-> returning (void))
  let rplot_set_legend = foreign "Rplot_set_legend" (rid @-> int @-> returning (void))
  let rplot_set_crosshair = foreign "Rplot_set_crosshair" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rplot_set_mouse_text = foreign "Rplot_set_mouse_text" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rplot_set_tooltips = foreign "Rplot_set_tooltips" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rplot_get_mouse_position = foreign "Rplot_get_mouse_position" (rid @-> ptr double @-> ptr double @-> returning (Raven_common.Helpers.bool_typ))
  let rplot_data_to_point = foreign "Rplot_data_to_point" (rid @-> double @-> double @-> ptr float @-> ptr float @-> returning (void))
  let rplot_point_to_data = foreign "Rplot_point_to_data" (rid @-> float @-> float @-> ptr double @-> ptr double @-> returning (void))
  let rplot_add_drag_line = foreign "Rplot_add_drag_line" (rid @-> int @-> double @-> string_opt @-> returning (int))
end

module Chunk29 (F : Ctypes.FOREIGN) = struct
  open F
  let rplot_remove_drag_line = foreign "Rplot_remove_drag_line" (rid @-> int @-> returning (void))
  let rplot_get_drag_line_count = foreign "Rplot_get_drag_line_count" (rid @-> returning (int))
  let rplot_set_drag_line_value = foreign "Rplot_set_drag_line_value" (rid @-> int @-> double @-> returning (void))
  let rplot_get_drag_line_value = foreign "Rplot_get_drag_line_value" (rid @-> int @-> returning (double))
  let rplot_set_drag_line_color = foreign "Rplot_set_drag_line_color" (rid @-> int @-> float @-> float @-> float @-> float @-> returning (void))
  let rplot_set_view_changed_callback = foreign "Rplot_set_view_changed_callback" (rid @-> r_plot_view_callback @-> ptr void @-> returning (void))
  let rplot_set_drag_line_callback = foreign "Rplot_set_drag_line_callback" (rid @-> r_plot_drag_line_callback @-> ptr void @-> returning (void))
  let rplot_set_series_toggled_callback = foreign "Rplot_set_series_toggled_callback" (rid @-> r_plot_series_callback @-> ptr void @-> returning (void))
  let rchart_create = foreign "Rchart_create" (int @-> returning (rid))
  let rchart_set_kind = foreign "Rchart_set_kind" (rid @-> int @-> returning (void))
  let rchart_get_kind = foreign "Rchart_get_kind" (rid @-> returning (int))
  let rchart_set_title = foreign "Rchart_set_title" (rid @-> string @-> returning (void))
  let rchart_get_title = foreign "Rchart_get_title" (rid @-> returning (string_opt))
  let rchart_set_format = foreign "Rchart_set_format" (rid @-> string_opt @-> returning (void))
  let rchart_set_color = foreign "Rchart_set_color" (rid @-> float @-> float @-> float @-> float @-> returning (void))
  let rchart_set_legend = foreign "Rchart_set_legend" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
end

module Chunk30 (F : Ctypes.FOREIGN) = struct
  open F
  let rchart_clear = foreign "Rchart_clear" (rid @-> returning (void))
  let rchart_get_hovered = foreign "Rchart_get_hovered" (rid @-> returning (int))
  let rchart_add_slice = foreign "Rchart_add_slice" (rid @-> string @-> double @-> returning (int))
  let rchart_remove_slice = foreign "Rchart_remove_slice" (rid @-> int @-> returning (void))
  let rchart_get_slice_count = foreign "Rchart_get_slice_count" (rid @-> returning (int))
  let rchart_set_slice_value = foreign "Rchart_set_slice_value" (rid @-> int @-> double @-> returning (void))
  let rchart_get_slice_value = foreign "Rchart_get_slice_value" (rid @-> int @-> returning (double))
  let rchart_set_slice_label = foreign "Rchart_set_slice_label" (rid @-> int @-> string @-> returning (void))
  let rchart_get_slice_label = foreign "Rchart_get_slice_label" (rid @-> int @-> returning (string_opt))
  let rchart_set_slice_color = foreign "Rchart_set_slice_color" (rid @-> int @-> float @-> float @-> float @-> float @-> returning (void))
  let rchart_get_total = foreign "Rchart_get_total" (rid @-> returning (double))
  let rchart_set_selected = foreign "Rchart_set_selected" (rid @-> int @-> returning (void))
  let rchart_get_selected = foreign "Rchart_get_selected" (rid @-> returning (int))
  let rchart_set_hole = foreign "Rchart_set_hole" (rid @-> float @-> returning (void))
  let rchart_set_center_text = foreign "Rchart_set_center_text" (rid @-> string_opt @-> string_opt @-> returning (void))
  let rchart_set_slice_clicked_callback = foreign "Rchart_set_slice_clicked_callback" (rid @-> r_chart_slice_callback @-> ptr void @-> returning (void))
end

module Chunk31 (F : Ctypes.FOREIGN) = struct
  open F
  let rchart_set_range = foreign "Rchart_set_range" (rid @-> double @-> double @-> returning (void))
  let rchart_get_range = foreign "Rchart_get_range" (rid @-> ptr double @-> ptr double @-> returning (void))
  let rchart_set_value = foreign "Rchart_set_value" (rid @-> double @-> returning (void))
  let rchart_get_value = foreign "Rchart_get_value" (rid @-> returning (double))
  let rchart_add_band = foreign "Rchart_add_band" (rid @-> double @-> double @-> float @-> float @-> float @-> float @-> returning (int))
  let rchart_clear_bands = foreign "Rchart_clear_bands" (rid @-> returning (void))
  let rchart_get_band_count = foreign "Rchart_get_band_count" (rid @-> returning (int))
  let rchart_set_grid = foreign "Rchart_set_grid" (rid @-> int @-> int @-> ptr float @-> returning (void))
  let rchart_get_row_count = foreign "Rchart_get_row_count" (rid @-> returning (int))
  let rchart_get_column_count = foreign "Rchart_get_column_count" (rid @-> returning (int))
  let rchart_set_cell = foreign "Rchart_set_cell" (rid @-> int @-> int @-> float @-> returning (void))
  let rchart_get_cell = foreign "Rchart_get_cell" (rid @-> int @-> int @-> returning (float))
  let rchart_set_row_labels = foreign "Rchart_set_row_labels" (rid @-> string @-> returning (void))
  let rchart_set_column_labels = foreign "Rchart_set_column_labels" (rid @-> string @-> returning (void))
  let rchart_get_row_label = foreign "Rchart_get_row_label" (rid @-> int @-> returning (string_opt))
  let rchart_get_column_label = foreign "Rchart_get_column_label" (rid @-> int @-> returning (string_opt))
end

module Chunk32 (F : Ctypes.FOREIGN) = struct
  open F
  let rchart_set_color_scale = foreign "Rchart_set_color_scale" (rid @-> float @-> float @-> float @-> float @-> float @-> float @-> float @-> float @-> returning (void))
  let rchart_set_cell_clicked_callback = foreign "Rchart_set_cell_clicked_callback" (rid @-> r_chart_cell_callback @-> ptr void @-> returning (void))
  let rchart_set_values = foreign "Rchart_set_values" (rid @-> ptr float @-> int @-> returning (void))
  let rchart_push_value = foreign "Rchart_push_value" (rid @-> float @-> int @-> returning (void))
  let rchart_get_value_count = foreign "Rchart_get_value_count" (rid @-> returning (int))
  let rchart_get_value_at = foreign "Rchart_get_value_at" (rid @-> int @-> returning (float))
  let rchart_set_fill = foreign "Rchart_set_fill" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rchart_set_marker = foreign "Rchart_set_marker" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rpdf_is_available = foreign "Rpdf_is_available" (void @-> returning (Raven_common.Helpers.bool_typ))
  let rpdf_view_load_file = foreign "Rpdf_view_load_file" (rid @-> string @-> string_opt @-> returning (Raven_common.Helpers.bool_typ))
  let rpdf_view_load_memory = foreign "Rpdf_view_load_memory" (rid @-> string @-> size_t @-> string_opt @-> returning (Raven_common.Helpers.bool_typ))
  let rpdf_view_close = foreign "Rpdf_view_close" (rid @-> returning (void))
  let rpdf_view_get_status = foreign "Rpdf_view_get_status" (rid @-> returning (int))
  let rpdf_view_get_page_count = foreign "Rpdf_view_get_page_count" (rid @-> returning (int))
  let rpdf_view_get_page_size = foreign "Rpdf_view_get_page_size" (rid @-> int @-> ptr float @-> ptr float @-> returning (void))
  let rpdf_view_set_page = foreign "Rpdf_view_set_page" (rid @-> int @-> returning (void))
end

module Chunk33 (F : Ctypes.FOREIGN) = struct
  open F
  let rpdf_view_get_page = foreign "Rpdf_view_get_page" (rid @-> returning (int))
  let rpdf_view_set_zoom = foreign "Rpdf_view_set_zoom" (rid @-> float @-> returning (void))
  let rpdf_view_get_zoom = foreign "Rpdf_view_get_zoom" (rid @-> returning (float))
  let rpdf_view_set_fit = foreign "Rpdf_view_set_fit" (rid @-> int @-> returning (void))
  let rpdf_view_get_fit = foreign "Rpdf_view_get_fit" (rid @-> returning (int))
  let rpdf_view_get_title = foreign "Rpdf_view_get_title" (rid @-> returning (string_opt))
  let rpdf_view_get_page_text = foreign "Rpdf_view_get_page_text" (rid @-> int @-> returning (string_opt))
  let rpdf_view_set_page_changed_callback = foreign "Rpdf_view_set_page_changed_callback" (rid @-> r_pdf_page_changed_callback @-> ptr void @-> returning (void))
  let rcarousel_create = foreign "Rcarousel_create" (void @-> returning (rid))
  let rcarousel_set_page = foreign "Rcarousel_set_page" (rid @-> int @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rcarousel_get_page = foreign "Rcarousel_get_page" (rid @-> returning (int))
  let rcarousel_get_page_count = foreign "Rcarousel_get_page_count" (rid @-> returning (int))
  let rcarousel_next = foreign "Rcarousel_next" (rid @-> returning (void))
  let rcarousel_prev = foreign "Rcarousel_prev" (rid @-> returning (void))
  let rcarousel_set_loop = foreign "Rcarousel_set_loop" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rcarousel_get_loop = foreign "Rcarousel_get_loop" (rid @-> returning (Raven_common.Helpers.bool_typ))
end

module Chunk34 (F : Ctypes.FOREIGN) = struct
  open F
  let rcarousel_set_autoplay = foreign "Rcarousel_set_autoplay" (rid @-> double @-> returning (void))
  let rcarousel_get_autoplay = foreign "Rcarousel_get_autoplay" (rid @-> returning (double))
  let rcarousel_set_indicators_visible = foreign "Rcarousel_set_indicators_visible" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rcarousel_get_indicators_visible = foreign "Rcarousel_get_indicators_visible" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rcarousel_set_arrows_visible = foreign "Rcarousel_set_arrows_visible" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rcarousel_get_arrows_visible = foreign "Rcarousel_get_arrows_visible" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rcarousel_set_orientation = foreign "Rcarousel_set_orientation" (rid @-> int @-> returning (void))
  let rcarousel_get_orientation = foreign "Rcarousel_get_orientation" (rid @-> returning (int))
  let rcarousel_set_page_changed_callback = foreign "Rcarousel_set_page_changed_callback" (rid @-> r_carousel_page_changed_callback @-> ptr void @-> returning (void))
  let rpdf_view_print = foreign "Rpdf_view_print" (rid @-> ptr r_pdf_print_desc @-> returning (int))
  let rmap_view_create = foreign "Rmap_view_create" (void @-> returning (rid))
  let rmap_view_set_center = foreign "Rmap_view_set_center" (rid @-> double @-> double @-> returning (void))
  let rmap_view_get_center = foreign "Rmap_view_get_center" (rid @-> ptr double @-> ptr double @-> returning (void))
  let rmap_view_set_zoom = foreign "Rmap_view_set_zoom" (rid @-> double @-> returning (void))
  let rmap_view_get_zoom = foreign "Rmap_view_get_zoom" (rid @-> returning (double))
  let rmap_view_set_zoom_range = foreign "Rmap_view_set_zoom_range" (rid @-> double @-> double @-> returning (void))
end

module Chunk35 (F : Ctypes.FOREIGN) = struct
  open F
  let rmap_view_get_zoom_range = foreign "Rmap_view_get_zoom_range" (rid @-> ptr double @-> ptr double @-> returning (void))
  let rmap_view_animate_to = foreign "Rmap_view_animate_to" (rid @-> double @-> double @-> double @-> returning (void))
  let rmap_view_screen_to_latlon = foreign "Rmap_view_screen_to_latlon" (rid @-> float @-> float @-> ptr double @-> ptr double @-> returning (void))
  let rmap_view_latlon_to_screen = foreign "Rmap_view_latlon_to_screen" (rid @-> double @-> double @-> ptr float @-> ptr float @-> returning (void))
  let rmap_view_set_tile_callback = foreign "Rmap_view_set_tile_callback" (rid @-> r_map_tile_callback @-> ptr void @-> returning (void))
  let rmap_view_set_tile_cancel_callback = foreign "Rmap_view_set_tile_cancel_callback" (rid @-> r_map_tile_callback @-> ptr void @-> returning (void))
  let rmap_view_set_tile = foreign "Rmap_view_set_tile" (rid @-> int @-> int @-> int @-> ptr uint8_t @-> int @-> int @-> returning (void))
  let rmap_view_set_tile_data = foreign "Rmap_view_set_tile_data" (rid @-> int @-> int @-> int @-> string @-> size_t @-> returning (void))
  let rmap_view_set_tile_failed = foreign "Rmap_view_set_tile_failed" (rid @-> int @-> int @-> int @-> returning (void))
  let rmap_view_set_tile_path = foreign "Rmap_view_set_tile_path" (rid @-> string_opt @-> returning (void))
  let rmap_view_get_tile_path = foreign "Rmap_view_get_tile_path" (rid @-> returning (string_opt))
  let rmap_view_set_tile_size = foreign "Rmap_view_set_tile_size" (rid @-> int @-> returning (void))
  let rmap_view_get_tile_size = foreign "Rmap_view_get_tile_size" (rid @-> returning (int))
  let rmap_view_set_cache_size = foreign "Rmap_view_set_cache_size" (rid @-> size_t @-> returning (void))
  let rmap_view_get_cache_usage = foreign "Rmap_view_get_cache_usage" (rid @-> returning (size_t))
  let rmap_view_clear_tiles = foreign "Rmap_view_clear_tiles" (rid @-> returning (void))
end

module Chunk36 (F : Ctypes.FOREIGN) = struct
  open F
  let rmap_view_get_tile_state = foreign "Rmap_view_get_tile_state" (rid @-> int @-> int @-> int @-> returning (int))
  let rmap_view_add_marker = foreign "Rmap_view_add_marker" (rid @-> double @-> double @-> string_opt @-> returning (int))
  let rmap_view_remove_marker = foreign "Rmap_view_remove_marker" (rid @-> int @-> returning (void))
  let rmap_view_clear_markers = foreign "Rmap_view_clear_markers" (rid @-> returning (void))
  let rmap_view_get_marker_count = foreign "Rmap_view_get_marker_count" (rid @-> returning (int))
  let rmap_view_set_marker_position = foreign "Rmap_view_set_marker_position" (rid @-> int @-> double @-> double @-> returning (void))
  let rmap_view_set_marker_label = foreign "Rmap_view_set_marker_label" (rid @-> int @-> string @-> returning (void))
  let rmap_view_set_marker_color = foreign "Rmap_view_set_marker_color" (rid @-> int @-> float @-> float @-> float @-> float @-> returning (void))
  let rmap_view_set_marker_clicked_callback = foreign "Rmap_view_set_marker_clicked_callback" (rid @-> r_map_marker_callback @-> ptr void @-> returning (void))
  let rmap_view_set_view_changed_callback = foreign "Rmap_view_set_view_changed_callback" (rid @-> r_map_view_callback @-> ptr void @-> returning (void))
  let rmap_view_set_attribution = foreign "Rmap_view_set_attribution" (rid @-> string_opt @-> returning (void))
  let rmap_view_get_attribution = foreign "Rmap_view_get_attribution" (rid @-> returning (string_opt))
  let rsystem_web_view_is_supported = foreign "Rsystem_web_view_is_supported" (void @-> returning (Raven_common.Helpers.bool_typ))
  let rsystem_web_view_create = foreign "Rsystem_web_view_create" (void @-> returning (rid))
  let rsystem_web_view_load_url = foreign "Rsystem_web_view_load_url" (rid @-> string @-> returning (void))
  let rsystem_web_view_load_file = foreign "Rsystem_web_view_load_file" (rid @-> string @-> returning (void))
end

module Chunk37 (F : Ctypes.FOREIGN) = struct
  open F
  let rsystem_web_view_load_html = foreign "Rsystem_web_view_load_html" (rid @-> string @-> string_opt @-> returning (void))
  let rsystem_web_view_reload = foreign "Rsystem_web_view_reload" (rid @-> returning (void))
  let rsystem_web_view_stop = foreign "Rsystem_web_view_stop" (rid @-> returning (void))
  let rsystem_web_view_go_back = foreign "Rsystem_web_view_go_back" (rid @-> returning (void))
  let rsystem_web_view_go_forward = foreign "Rsystem_web_view_go_forward" (rid @-> returning (void))
  let rsystem_web_view_can_go_back = foreign "Rsystem_web_view_can_go_back" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rsystem_web_view_can_go_forward = foreign "Rsystem_web_view_can_go_forward" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rsystem_web_view_get_url = foreign "Rsystem_web_view_get_url" (rid @-> returning (string_opt))
  let rsystem_web_view_get_title = foreign "Rsystem_web_view_get_title" (rid @-> returning (string_opt))
  let rsystem_web_view_is_loading = foreign "Rsystem_web_view_is_loading" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rsystem_web_view_get_error = foreign "Rsystem_web_view_get_error" (rid @-> returning (string_opt))
  let rsystem_web_view_run_javascript = foreign "Rsystem_web_view_run_javascript" (rid @-> string @-> r_system_web_view_result_callback @-> ptr void @-> returning (void))
  let rsystem_web_view_set_message_callback = foreign "Rsystem_web_view_set_message_callback" (rid @-> r_system_web_view_message_callback @-> ptr void @-> returning (void))
  let rsystem_web_view_set_event_callback = foreign "Rsystem_web_view_set_event_callback" (rid @-> r_system_web_view_event_callback @-> ptr void @-> returning (void))
  let rsystem_web_view_get_native_handle = foreign "Rsystem_web_view_get_native_handle" (rid @-> returning (ptr void))
  let rmedia_is_supported = foreign "Rmedia_is_supported" (void @-> returning (Raven_common.Helpers.bool_typ))
end

module Chunk38 (F : Ctypes.FOREIGN) = struct
  open F
  let rmedia_get_backend_name = foreign "Rmedia_get_backend_name" (void @-> returning (string_opt))
  let rmedia_player_create = foreign "Rmedia_player_create" (void @-> returning (rid))
  let rmedia_player_destroy = foreign "Rmedia_player_destroy" (rid @-> returning (void))
  let rmedia_player_is_valid = foreign "Rmedia_player_is_valid" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rmedia_player_load_file = foreign "Rmedia_player_load_file" (rid @-> string @-> returning (Raven_common.Helpers.bool_typ))
  let rmedia_player_load_url = foreign "Rmedia_player_load_url" (rid @-> string @-> returning (Raven_common.Helpers.bool_typ))
  let rmedia_player_close = foreign "Rmedia_player_close" (rid @-> returning (void))
  let rmedia_player_get_source = foreign "Rmedia_player_get_source" (rid @-> returning (string_opt))
  let rmedia_player_play = foreign "Rmedia_player_play" (rid @-> returning (void))
  let rmedia_player_pause = foreign "Rmedia_player_pause" (rid @-> returning (void))
  let rmedia_player_stop = foreign "Rmedia_player_stop" (rid @-> returning (void))
  let rmedia_player_seek = foreign "Rmedia_player_seek" (rid @-> double @-> returning (void))
  let rmedia_player_get_state = foreign "Rmedia_player_get_state" (rid @-> returning (int))
  let rmedia_player_get_position = foreign "Rmedia_player_get_position" (rid @-> returning (double))
  let rmedia_player_get_duration = foreign "Rmedia_player_get_duration" (rid @-> returning (double))
  let rmedia_player_get_video_size = foreign "Rmedia_player_get_video_size" (rid @-> ptr int @-> ptr int @-> returning (Raven_common.Helpers.bool_typ))
end

module Chunk39 (F : Ctypes.FOREIGN) = struct
  open F
  let rmedia_player_has_audio = foreign "Rmedia_player_has_audio" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rmedia_player_get_error = foreign "Rmedia_player_get_error" (rid @-> returning (string_opt))
  let rmedia_player_set_volume = foreign "Rmedia_player_set_volume" (rid @-> float @-> returning (void))
  let rmedia_player_get_volume = foreign "Rmedia_player_get_volume" (rid @-> returning (float))
  let rmedia_player_set_muted = foreign "Rmedia_player_set_muted" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rmedia_player_is_muted = foreign "Rmedia_player_is_muted" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rmedia_player_set_loop = foreign "Rmedia_player_set_loop" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rmedia_player_get_loop = foreign "Rmedia_player_get_loop" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rmedia_player_set_rate = foreign "Rmedia_player_set_rate" (rid @-> float @-> returning (void))
  let rmedia_player_get_rate = foreign "Rmedia_player_get_rate" (rid @-> returning (float))
  let rmedia_player_get_texture = foreign "Rmedia_player_get_texture" (rid @-> returning (rid))
  let rmedia_player_get_frame_count = foreign "Rmedia_player_get_frame_count" (rid @-> returning (int))
  let rmedia_player_set_event_callback = foreign "Rmedia_player_set_event_callback" (rid @-> r_media_event_callback @-> ptr void @-> returning (void))
  let rsound_play = foreign "Rsound_play" (string @-> float @-> returning (rid))
  let rsound_stop_all = foreign "Rsound_stop_all" (void @-> returning (void))
  let rvideo_view_create = foreign "Rvideo_view_create" (void @-> returning (rid))
end

module Chunk40 (F : Ctypes.FOREIGN) = struct
  open F
  let rvideo_view_get_player = foreign "Rvideo_view_get_player" (rid @-> returning (rid))
  let rvideo_view_load_file = foreign "Rvideo_view_load_file" (rid @-> string @-> returning (Raven_common.Helpers.bool_typ))
  let rvideo_view_load_url = foreign "Rvideo_view_load_url" (rid @-> string @-> returning (Raven_common.Helpers.bool_typ))
  let rvideo_view_set_autoplay = foreign "Rvideo_view_set_autoplay" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rvideo_view_get_autoplay = foreign "Rvideo_view_get_autoplay" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rvideo_view_set_stretch = foreign "Rvideo_view_set_stretch" (rid @-> int @-> returning (void))
  let rvideo_view_get_stretch = foreign "Rvideo_view_get_stretch" (rid @-> returning (int))
  let rvideo_view_set_controls = foreign "Rvideo_view_set_controls" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rvideo_view_get_controls = foreign "Rvideo_view_get_controls" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rvideo_view_are_controls_visible = foreign "Rvideo_view_are_controls_visible" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rvideo_view_set_fullscreen_callback = foreign "Rvideo_view_set_fullscreen_callback" (rid @-> r_video_view_fullscreen_callback @-> ptr void @-> returning (void))
  let rvideo_view_set_fullscreen = foreign "Rvideo_view_set_fullscreen" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rvideo_view_is_fullscreen = foreign "Rvideo_view_is_fullscreen" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rpdf_document_create = foreign "Rpdf_document_create" (void @-> returning (rid))
  let rpdf_document_delete = foreign "Rpdf_document_delete" (rid @-> returning (void))
  let rpdf_document_set_title = foreign "Rpdf_document_set_title" (rid @-> string @-> returning (void))
end

module Chunk41 (F : Ctypes.FOREIGN) = struct
  open F
  let rpdf_document_set_author = foreign "Rpdf_document_set_author" (rid @-> string @-> returning (void))
  let rpdf_document_set_subject = foreign "Rpdf_document_set_subject" (rid @-> string @-> returning (void))
  let rpdf_document_add_page = foreign "Rpdf_document_add_page" (rid @-> float @-> float @-> returning (int))
  let rpdf_document_get_page_count = foreign "Rpdf_document_get_page_count" (rid @-> returning (int))
  let rpdf_document_set_fill_color = foreign "Rpdf_document_set_fill_color" (rid @-> float @-> float @-> float @-> float @-> returning (void))
  let rpdf_document_set_stroke_color = foreign "Rpdf_document_set_stroke_color" (rid @-> float @-> float @-> float @-> float @-> returning (void))
  let rpdf_document_set_line_width = foreign "Rpdf_document_set_line_width" (rid @-> float @-> returning (void))
  let rpdf_document_draw_rect = foreign "Rpdf_document_draw_rect" (rid @-> float @-> float @-> float @-> float @-> float @-> Raven_common.Helpers.bits_typ @-> returning (void))
  let rpdf_document_draw_ellipse = foreign "Rpdf_document_draw_ellipse" (rid @-> float @-> float @-> float @-> float @-> Raven_common.Helpers.bits_typ @-> returning (void))
  let rpdf_document_draw_line = foreign "Rpdf_document_draw_line" (rid @-> float @-> float @-> float @-> float @-> returning (void))
  let rpdf_document_add_font = foreign "Rpdf_document_add_font" (rid @-> string @-> size_t @-> returning (int))
  let rpdf_document_add_font_from_file = foreign "Rpdf_document_add_font_from_file" (rid @-> string @-> returning (int))
  let rpdf_document_set_font = foreign "Rpdf_document_set_font" (rid @-> int @-> float @-> Raven_common.Helpers.bits_typ @-> returning (void))
  let rpdf_document_get_line_height = foreign "Rpdf_document_get_line_height" (rid @-> returning (float))
  let rpdf_document_measure_text = foreign "Rpdf_document_measure_text" (rid @-> string @-> returning (float))
  let rpdf_document_draw_text = foreign "Rpdf_document_draw_text" (rid @-> float @-> float @-> string @-> returning (float))
end

module Chunk42 (F : Ctypes.FOREIGN) = struct
  open F
  let rpdf_document_draw_paragraph = foreign "Rpdf_document_draw_paragraph" (rid @-> float @-> float @-> float @-> string @-> int @-> returning (float))
  let rpdf_document_draw_image = foreign "Rpdf_document_draw_image" (rid @-> float @-> float @-> float @-> float @-> ptr uint8_t @-> int @-> int @-> returning (void))
  let rpdf_document_draw_window = foreign "Rpdf_document_draw_window" (rid @-> rid @-> float @-> float @-> float @-> float @-> returning (Raven_common.Helpers.bool_typ))
  let rpdf_document_save = foreign "Rpdf_document_save" (rid @-> string @-> returning (Raven_common.Helpers.bool_typ))
  let rpdf_document_save_memory = foreign "Rpdf_document_save_memory" (rid @-> ptr size_t @-> returning (ptr char))
  let rpdf_print = foreign "Rpdf_print" (ptr r_pdf_print_desc @-> string @-> size_t @-> returning (Raven_common.Helpers.bool_typ))
  let rpdf_print_file = foreign "Rpdf_print_file" (ptr r_pdf_print_desc @-> string @-> returning (int))
  let rpdf_document_print = foreign "Rpdf_document_print" (rid @-> ptr r_pdf_print_desc @-> returning (int))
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
  module Part9 = Chunk9(F)
  include Part9
  module Part10 = Chunk10(F)
  include Part10
  module Part11 = Chunk11(F)
  include Part11
  module Part12 = Chunk12(F)
  include Part12
  module Part13 = Chunk13(F)
  include Part13
  module Part14 = Chunk14(F)
  include Part14
  module Part15 = Chunk15(F)
  include Part15
  module Part16 = Chunk16(F)
  include Part16
  module Part17 = Chunk17(F)
  include Part17
  module Part18 = Chunk18(F)
  include Part18
  module Part19 = Chunk19(F)
  include Part19
  module Part20 = Chunk20(F)
  include Part20
  module Part21 = Chunk21(F)
  include Part21
  module Part22 = Chunk22(F)
  include Part22
  module Part23 = Chunk23(F)
  include Part23
  module Part24 = Chunk24(F)
  include Part24
  module Part25 = Chunk25(F)
  include Part25
  module Part26 = Chunk26(F)
  include Part26
  module Part27 = Chunk27(F)
  include Part27
  module Part28 = Chunk28(F)
  include Part28
  module Part29 = Chunk29(F)
  include Part29
  module Part30 = Chunk30(F)
  include Part30
  module Part31 = Chunk31(F)
  include Part31
  module Part32 = Chunk32(F)
  include Part32
  module Part33 = Chunk33(F)
  include Part33
  module Part34 = Chunk34(F)
  include Part34
  module Part35 = Chunk35(F)
  include Part35
  module Part36 = Chunk36(F)
  include Part36
  module Part37 = Chunk37(F)
  include Part37
  module Part38 = Chunk38(F)
  include Part38
  module Part39 = Chunk39(F)
  include Part39
  module Part40 = Chunk40(F)
  include Part40
  module Part41 = Chunk41(F)
  include Part41
  module Part42 = Chunk42(F)
  include Part42
end
