(* Generated from the C headers by tools/bindgen (Raven 0.3): do not edit. *)
[@@@warning "-33"]

open Ctypes
open Raven_common.Types

(* The C calls, with the C shape: the public values below wrap them. *)
module Raw = struct
  let rlabel_create = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rlabel_create" (string @-> returning (rid))
  let rlabel_set_text = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rlabel_set_text" (rid @-> string @-> returning (void))
  let rlabel_get_text = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rlabel_get_text" (rid @-> returning (string_opt))
  let rlabel_set_font = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rlabel_set_font" (rid @-> rid @-> returning (void))
  let rlabel_set_text_size = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rlabel_set_text_size" (rid @-> float @-> returning (void))
  let rlabel_set_text_align = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rlabel_set_text_align" (rid @-> int @-> returning (void))
  let rlabel_set_wrap = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rlabel_set_wrap" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rlabel_set_color = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rlabel_set_color" (rid @-> float @-> float @-> float @-> float @-> returning (void))
  let rlabel_set_markdown = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rlabel_set_markdown" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rlabel_get_markdown = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rlabel_get_markdown" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rlabel_set_mermaid = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rlabel_set_mermaid" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rlabel_get_mermaid = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rlabel_get_mermaid" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rlabel_set_code_copy = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rlabel_set_code_copy" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rlabel_get_code_copy = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rlabel_get_code_copy" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rlabel_set_link_callback = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rlabel_set_link_callback" (rid @-> r_label_link_callback @-> ptr void @-> returning (void))
  let rlabel_get_plain_text = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rlabel_get_plain_text" (rid @-> returning (string_opt))
  let rlabel_set_selectable = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rlabel_set_selectable" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rlabel_get_selectable = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rlabel_get_selectable" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rlabel_get_selected_text = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rlabel_get_selected_text" (rid @-> returning (string_opt))
  let rlabel_select_all = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rlabel_select_all" (rid @-> returning (void))
  let rlabel_clear_selection = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rlabel_clear_selection" (rid @-> returning (void))
  let rbutton_create = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rbutton_create" (string @-> returning (rid))
  let rbutton_set_text = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rbutton_set_text" (rid @-> string @-> returning (void))
  let rbutton_set_style = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rbutton_set_style" (rid @-> int @-> returning (void))
  let rbutton_set_clicked_callback = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rbutton_set_clicked_callback" (rid @-> r_button_clicked_callback @-> ptr void @-> returning (void))
  let rcheckbox_create = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rcheckbox_create" (string @-> returning (rid))
  let rcheckbox_set_text = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rcheckbox_set_text" (rid @-> string @-> returning (void))
  let rcheckbox_get_text = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rcheckbox_get_text" (rid @-> returning (string_opt))
  let rcheckbox_set_checked = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rcheckbox_set_checked" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rcheckbox_is_checked = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rcheckbox_is_checked" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rcheckbox_set_style = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rcheckbox_set_style" (rid @-> int @-> returning (void))
  let rcheckbox_set_changed_callback = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rcheckbox_set_changed_callback" (rid @-> r_checkbox_changed_callback @-> ptr void @-> returning (void))
  let rslider_set_range = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rslider_set_range" (rid @-> float @-> float @-> returning (void))
  let rslider_set_value = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rslider_set_value" (rid @-> float @-> returning (void))
  let rslider_get_value = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rslider_get_value" (rid @-> returning (float))
  let rslider_get_range = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rslider_get_range" (rid @-> ptr float @-> ptr float @-> ptr float @-> returning (void))
  let rslider_set_step = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rslider_set_step" (rid @-> float @-> returning (void))
  let rslider_set_orientation = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rslider_set_orientation" (rid @-> int @-> returning (void))
  let rslider_set_changed_callback = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rslider_set_changed_callback" (rid @-> r_slider_changed_callback @-> ptr void @-> returning (void))
  let rprogress_bar_set_value = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rprogress_bar_set_value" (rid @-> float @-> returning (void))
  let rprogress_bar_get_value = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rprogress_bar_get_value" (rid @-> returning (float))
  let rimage_set_texture = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rimage_set_texture" (rid @-> rid @-> returning (void))
  let rimage_set_tint_color = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rimage_set_tint_color" (rid @-> float @-> float @-> float @-> float @-> returning (void))
  let rimage_set_tint_text = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rimage_set_tint_text" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rimage_set_stretch = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rimage_set_stretch" (rid @-> int @-> returning (void))
  let rimage_set_region = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rimage_set_region" (rid @-> float @-> float @-> float @-> float @-> returning (void))
  let rimage_set_corner_radius = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rimage_set_corner_radius" (rid @-> float @-> returning (void))
  let rimage_is_animated = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rimage_is_animated" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rimage_get_frame_count = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rimage_get_frame_count" (rid @-> returning (int))
  let rimage_get_duration = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rimage_get_duration" (rid @-> returning (double))
  let rimage_get_frame_delay = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rimage_get_frame_delay" (rid @-> int @-> returning (double))
  let rimage_play = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rimage_play" (rid @-> returning (void))
  let rimage_pause = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rimage_pause" (rid @-> returning (void))
  let rimage_stop = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rimage_stop" (rid @-> returning (void))
  let rimage_is_playing = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rimage_is_playing" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rimage_set_frame = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rimage_set_frame" (rid @-> int @-> returning (void))
  let rimage_get_frame = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rimage_get_frame" (rid @-> returning (int))
  let rimage_set_loop_count = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rimage_set_loop_count" (rid @-> int @-> returning (void))
  let rimage_get_loop_count = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rimage_get_loop_count" (rid @-> returning (int))
  let rimage_set_finished_callback = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rimage_set_finished_callback" (rid @-> r_image_finished_callback @-> ptr void @-> returning (void))
  let rlottie_view_create = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rlottie_view_create" (void @-> returning (rid))
  let rlottie_view_load_file = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rlottie_view_load_file" (rid @-> string @-> returning (Raven_common.Helpers.bool_typ))
  let rlottie_view_load_data = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rlottie_view_load_data" (rid @-> ptr void @-> size_t @-> returning (Raven_common.Helpers.bool_typ))
  let rlottie_view_is_loaded = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rlottie_view_is_loaded" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rlottie_view_get_error = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rlottie_view_get_error" (rid @-> returning (string_opt))
  let rlottie_view_get_name = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rlottie_view_get_name" (rid @-> returning (string_opt))
  let rlottie_view_play = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rlottie_view_play" (rid @-> returning (void))
  let rlottie_view_pause = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rlottie_view_pause" (rid @-> returning (void))
  let rlottie_view_stop = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rlottie_view_stop" (rid @-> returning (void))
  let rlottie_view_is_playing = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rlottie_view_is_playing" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rlottie_view_set_autoplay = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rlottie_view_set_autoplay" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rlottie_view_set_frame = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rlottie_view_set_frame" (rid @-> double @-> returning (void))
  let rlottie_view_get_frame = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rlottie_view_get_frame" (rid @-> returning (double))
  let rlottie_view_set_progress = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rlottie_view_set_progress" (rid @-> double @-> returning (void))
  let rlottie_view_get_progress = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rlottie_view_get_progress" (rid @-> returning (double))
  let rlottie_view_set_loop = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rlottie_view_set_loop" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rlottie_view_get_loop = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rlottie_view_get_loop" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rlottie_view_set_speed = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rlottie_view_set_speed" (rid @-> float @-> returning (void))
  let rlottie_view_get_speed = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rlottie_view_get_speed" (rid @-> returning (float))
  let rlottie_view_set_segment = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rlottie_view_set_segment" (rid @-> double @-> double @-> returning (void))
  let rlottie_view_get_segment = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rlottie_view_get_segment" (rid @-> ptr double @-> ptr double @-> returning (void))
  let rlottie_view_get_frame_count = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rlottie_view_get_frame_count" (rid @-> returning (double))
  let rlottie_view_get_frame_rate = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rlottie_view_get_frame_rate" (rid @-> returning (float))
  let rlottie_view_get_duration = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rlottie_view_get_duration" (rid @-> returning (double))
  let rlottie_view_get_size = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rlottie_view_get_size" (rid @-> ptr float @-> ptr float @-> returning (void))
  let rlottie_view_set_stretch = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rlottie_view_set_stretch" (rid @-> int @-> returning (void))
  let rlottie_view_set_callback = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rlottie_view_set_callback" (rid @-> r_lottie_callback @-> ptr void @-> returning (void))
  let rlottie_view_render = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rlottie_view_render" (rid @-> double @-> int @-> int @-> returning (ptr uint8_t))
  let rlottie_render = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rlottie_render" (ptr void @-> size_t @-> double @-> int @-> int @-> returning (ptr uint8_t))
  let rlottie_get_info = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rlottie_get_info" (ptr void @-> size_t @-> ptr float @-> ptr float @-> ptr float @-> ptr double @-> returning (Raven_common.Helpers.bool_typ))
  let rtext_input_set_text = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtext_input_set_text" (rid @-> string @-> returning (void))
  let rtext_input_get_text = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtext_input_get_text" (rid @-> returning (string_opt))
  let rtext_input_set_placeholder = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtext_input_set_placeholder" (rid @-> string @-> returning (void))
  let rtext_input_set_password = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtext_input_set_password" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rtext_input_is_password = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtext_input_is_password" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rtext_input_is_read_only = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtext_input_is_read_only" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rtext_input_set_read_only = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtext_input_set_read_only" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rtext_input_set_max_length = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtext_input_set_max_length" (rid @-> int @-> returning (void))
  let rtext_input_select_all = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtext_input_select_all" (rid @-> returning (void))
  let rtext_input_set_input_type = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtext_input_set_input_type" (rid @-> int @-> returning (void))
  let rtext_input_get_input_type = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtext_input_get_input_type" (rid @-> returning (int))
  let rtext_input_set_return_key = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtext_input_set_return_key" (rid @-> int @-> returning (void))
  let rtext_input_get_return_key = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtext_input_get_return_key" (rid @-> returning (int))
  let rtext_input_set_changed_callback = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtext_input_set_changed_callback" (rid @-> r_text_changed_callback @-> ptr void @-> returning (void))
  let rtext_input_set_committed_callback = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtext_input_set_committed_callback" (rid @-> r_text_changed_callback @-> ptr void @-> returning (void))
  let rtext_input_set_spell_check = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtext_input_set_spell_check" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rtext_input_get_spell_check = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtext_input_get_spell_check" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rtext_input_set_spell_language = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtext_input_set_spell_language" (rid @-> string_opt @-> returning (void))
  let rspell_is_supported = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rspell_is_supported" (void @-> returning (Raven_common.Helpers.bool_typ))
  let rspell_get_language_count = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rspell_get_language_count" (void @-> returning (int))
  let rspell_get_language_at = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rspell_get_language_at" (int @-> returning (string_opt))
  let rspell_set_language = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rspell_set_language" (string_opt @-> returning (Raven_common.Helpers.bool_typ))
  let rspell_get_language = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rspell_get_language" (void @-> returning (string_opt))
  let rspell_check = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rspell_check" (string @-> string_opt @-> returning (int))
  let rspell_get_misspelling = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rspell_get_misspelling" (int @-> ptr int @-> ptr int @-> returning (int))
  let rspell_suggest = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rspell_suggest" (string @-> string @-> returning (int))
  let rspell_get_suggestion = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rspell_get_suggestion" (int @-> returning (string_opt))
  let rspell_learn = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rspell_learn" (string @-> string @-> returning (void))
  let rspell_ignore = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rspell_ignore" (string @-> returning (void))
  let rspin_box_set_range = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rspin_box_set_range" (rid @-> double @-> double @-> returning (void))
  let rspin_box_set_value = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rspin_box_set_value" (rid @-> double @-> returning (void))
  let rspin_box_get_value = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rspin_box_get_value" (rid @-> returning (double))
  let rspin_box_get_range = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rspin_box_get_range" (rid @-> ptr double @-> ptr double @-> ptr double @-> returning (void))
  let rspin_box_set_step = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rspin_box_set_step" (rid @-> double @-> returning (void))
  let rspin_box_set_decimals = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rspin_box_set_decimals" (rid @-> int @-> returning (void))
  let rspin_box_set_buttons = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rspin_box_set_buttons" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rspin_box_get_buttons = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rspin_box_get_buttons" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rspin_box_set_changed_callback = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rspin_box_set_changed_callback" (rid @-> r_spin_box_changed_callback @-> ptr void @-> returning (void))
  let rcombo_box_add_item = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rcombo_box_add_item" (rid @-> string @-> returning (int))
  let rcombo_box_clear_items = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rcombo_box_clear_items" (rid @-> returning (void))
  let rcombo_box_get_item_count = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rcombo_box_get_item_count" (rid @-> returning (int))
  let rcombo_box_get_item_text = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rcombo_box_get_item_text" (rid @-> int @-> returning (string_opt))
  let rcombo_box_set_selected = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rcombo_box_set_selected" (rid @-> int @-> returning (void))
  let rcombo_box_get_selected = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rcombo_box_get_selected" (rid @-> returning (int))
  let rcombo_box_set_changed_callback = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rcombo_box_set_changed_callback" (rid @-> r_combo_box_changed_callback @-> ptr void @-> returning (void))
  let rcombo_box_set_editable = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rcombo_box_set_editable" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rcombo_box_is_editable = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rcombo_box_is_editable" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rcombo_box_set_searchable = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rcombo_box_set_searchable" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rcombo_box_is_searchable = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rcombo_box_is_searchable" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rcombo_box_get_text = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rcombo_box_get_text" (rid @-> returning (string_opt))
  let rcombo_box_set_text = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rcombo_box_set_text" (rid @-> string @-> returning (void))
  let rcombo_box_set_text_changed_callback = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rcombo_box_set_text_changed_callback" (rid @-> r_combo_box_text_callback @-> ptr void @-> returning (void))
  let rcombo_box_set_open = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rcombo_box_set_open" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rcombo_box_is_open = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rcombo_box_is_open" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rseparator_set_orientation = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rseparator_set_orientation" (rid @-> int @-> returning (void))
  let rlist_view_add_item = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rlist_view_add_item" (rid @-> string @-> returning (int))
  let rlist_view_set_item_text = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rlist_view_set_item_text" (rid @-> int @-> string @-> returning (void))
  let rlist_view_get_item_text = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rlist_view_get_item_text" (rid @-> int @-> returning (string_opt))
  let rlist_view_remove_item = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rlist_view_remove_item" (rid @-> int @-> returning (void))
  let rlist_view_clear_items = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rlist_view_clear_items" (rid @-> returning (void))
  let rlist_view_get_item_count = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rlist_view_get_item_count" (rid @-> returning (int))
  let rlist_view_set_virtual_items = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rlist_view_set_virtual_items" (rid @-> int @-> r_list_item_text_callback @-> ptr void @-> returning (void))
  let rlist_view_set_item_color_callback = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rlist_view_set_item_color_callback" (rid @-> r_list_item_color_callback @-> ptr void @-> returning (void))
  let rlist_view_set_selected = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rlist_view_set_selected" (rid @-> int @-> returning (void))
  let rlist_view_get_selected = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rlist_view_get_selected" (rid @-> returning (int))
  let rlist_view_scroll_to_item = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rlist_view_scroll_to_item" (rid @-> int @-> returning (void))
  let rlist_view_set_selection_changed_callback = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rlist_view_set_selection_changed_callback" (rid @-> r_list_event_callback @-> ptr void @-> returning (void))
  let rlist_view_set_activated_callback = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rlist_view_set_activated_callback" (rid @-> r_list_event_callback @-> ptr void @-> returning (void))
  let rtree_view_add_item = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtree_view_add_item" (rid @-> rid @-> string @-> returning (rid))
  let rtree_item_destroy = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtree_item_destroy" (rid @-> returning (void))
  let rtree_view_clear_items = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtree_view_clear_items" (rid @-> returning (void))
  let rtree_item_is_valid = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtree_item_is_valid" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rtree_item_set_text = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtree_item_set_text" (rid @-> string @-> returning (void))
  let rtree_item_get_text = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtree_item_get_text" (rid @-> returning (string_opt))
  let rtree_item_set_expanded = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtree_item_set_expanded" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rtree_item_is_expanded = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtree_item_is_expanded" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rtree_item_set_user_handle = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtree_item_set_user_handle" (rid @-> ptr void @-> returning (void))
  let rtree_item_get_user_handle = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtree_item_get_user_handle" (rid @-> returning (ptr void))
  let rtree_view_get_item_count = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtree_view_get_item_count" (rid @-> returning (int))
  let rtree_view_get_item = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtree_view_get_item" (rid @-> int @-> returning (rid))
  let rtree_item_get_parent = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtree_item_get_parent" (rid @-> returning (rid))
  let rtree_item_get_child_count = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtree_item_get_child_count" (rid @-> returning (int))
  let rtree_item_get_child = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtree_item_get_child" (rid @-> int @-> returning (rid))
  let rtree_view_set_selected_item = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtree_view_set_selected_item" (rid @-> rid @-> returning (void))
  let rtree_view_get_selected_item = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtree_view_get_selected_item" (rid @-> returning (rid))
  let rtree_view_set_selection_changed_callback = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtree_view_set_selection_changed_callback" (rid @-> r_tree_event_callback @-> ptr void @-> returning (void))
  let rtree_view_set_activated_callback = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtree_view_set_activated_callback" (rid @-> r_tree_event_callback @-> ptr void @-> returning (void))
  let rtree_item_set_icon = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtree_item_set_icon" (rid @-> rid @-> float @-> float @-> float @-> float @-> returning (void))
  let rtree_item_set_text_color = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtree_item_set_text_color" (rid @-> float @-> float @-> float @-> float @-> returning (void))
  let rtree_view_set_multi_select = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtree_view_set_multi_select" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rtree_item_set_selected = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtree_item_set_selected" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rtree_item_is_selected = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtree_item_is_selected" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rtree_view_clear_selection = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtree_view_clear_selection" (rid @-> returning (void))
  let rtree_view_get_selection_count = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtree_view_get_selection_count" (rid @-> returning (int))
  let rtree_view_get_selection = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtree_view_get_selection" (rid @-> int @-> returning (rid))
  let rtree_view_scroll_to_item = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtree_view_scroll_to_item" (rid @-> rid @-> returning (void))
  let rtree_view_set_context_callback = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtree_view_set_context_callback" (rid @-> r_tree_context_callback @-> ptr void @-> returning (void))
  let rtree_view_set_drag_type = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtree_view_set_drag_type" (rid @-> string_opt @-> returning (void))
  let rtree_view_get_item_at = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtree_view_get_item_at" (rid @-> float @-> float @-> returning (rid))
  let rtree_view_set_drop_highlight = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtree_view_set_drop_highlight" (rid @-> rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rmenu_bar_set_native = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rmenu_bar_set_native" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rmenu_bar_is_native = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rmenu_bar_is_native" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rmenu_add_menu = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rmenu_add_menu" (rid @-> string @-> returning (rid))
  let rmenu_set_title = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rmenu_set_title" (rid @-> string @-> returning (void))
  let rmenu_add_item = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rmenu_add_item" (rid @-> string @-> returning (rid))
  let rmenu_add_separator = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rmenu_add_separator" (rid @-> returning (rid))
  let rmenu_add_header = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rmenu_add_header" (rid @-> string @-> returning (rid))
  let rmenu_bar_add_divider = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rmenu_bar_add_divider" (rid @-> returning (rid))
  let rmenu_set_title_color = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rmenu_set_title_color" (rid @-> float @-> float @-> float @-> float @-> returning (void))
  let rmenu_item_set_text = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rmenu_item_set_text" (rid @-> string @-> returning (void))
  let rmenu_item_get_text = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rmenu_item_get_text" (rid @-> returning (string_opt))
  let rmenu_item_set_shortcut = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rmenu_item_set_shortcut" (rid @-> int @-> Raven_common.Helpers.bits_typ @-> returning (void))
  let rmenu_item_set_shortcut_text = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rmenu_item_set_shortcut_text" (rid @-> string_opt @-> returning (void))
  let rmenu_item_set_checkable = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rmenu_item_set_checkable" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rmenu_item_set_checked = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rmenu_item_set_checked" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rmenu_item_set_icon = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rmenu_item_set_icon" (rid @-> rid @-> float @-> float @-> float @-> float @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rmenu_item_is_checked = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rmenu_item_is_checked" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rmenu_item_set_clicked_callback = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rmenu_item_set_clicked_callback" (rid @-> r_menu_item_clicked_callback @-> ptr void @-> returning (void))
  let rmenu_open = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rmenu_open" (rid @-> rid @-> float @-> float @-> returning (void))
  let rwindow_close_popups = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwindow_close_popups" (rid @-> returning (void))
  let rtile_view_set_items = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtile_view_set_items" (rid @-> int @-> r_tile_item_callback @-> ptr void @-> returning (void))
  let rtile_view_refresh = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtile_view_refresh" (rid @-> returning (void))
  let rtile_view_get_count = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtile_view_get_count" (rid @-> returning (int))
  let rtile_view_set_tile_size = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtile_view_set_tile_size" (rid @-> float @-> float @-> float @-> returning (void))
  let rtile_view_set_empty_text = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtile_view_set_empty_text" (rid @-> string @-> returning (void))
  let rtile_view_set_icon_width = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtile_view_set_icon_width" (rid @-> float @-> returning (void))
  let rtile_view_set_sections = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtile_view_set_sections" (rid @-> int @-> r_tile_section_callback @-> ptr void @-> returning (void))
  let rtile_view_get_section_count = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtile_view_get_section_count" (rid @-> returning (int))
  let rtile_view_get_section_of = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtile_view_get_section_of" (rid @-> int @-> returning (int))
  let rtile_view_set_section_folded = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtile_view_set_section_folded" (rid @-> int @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rtile_view_is_section_folded = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtile_view_is_section_folded" (rid @-> int @-> returning (Raven_common.Helpers.bool_typ))
  let rtile_view_get_section_at = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtile_view_get_section_at" (rid @-> float @-> float @-> returning (int))
  let rtile_view_set_section_toggled_callback = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtile_view_set_section_toggled_callback" (rid @-> r_tile_event_callback @-> ptr void @-> returning (void))
  let rtile_view_set_selected = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtile_view_set_selected" (rid @-> int @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rtile_view_is_selected = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtile_view_is_selected" (rid @-> int @-> returning (Raven_common.Helpers.bool_typ))
  let rtile_view_clear_selection = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtile_view_clear_selection" (rid @-> returning (void))
  let rtile_view_select_only = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtile_view_select_only" (rid @-> int @-> returning (void))
  let rtile_view_get_current = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtile_view_get_current" (rid @-> returning (int))
  let rtile_view_get_selection_count = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtile_view_get_selection_count" (rid @-> returning (int))
  let rtile_view_get_selection = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtile_view_get_selection" (rid @-> int @-> returning (int))
  let rtile_view_scroll_to = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtile_view_scroll_to" (rid @-> int @-> returning (void))
  let rtile_view_get_item_at = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtile_view_get_item_at" (rid @-> float @-> float @-> returning (int))
  let rtile_view_set_drop_highlight = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtile_view_set_drop_highlight" (rid @-> int @-> returning (void))
  let rtile_view_set_drag_type = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtile_view_set_drag_type" (rid @-> string @-> returning (void))
  let rtile_view_set_drag_data_callback = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtile_view_set_drag_data_callback" (rid @-> r_tile_drag_data_callback @-> ptr void @-> returning (void))
  let rtile_view_set_drag_out_callback = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtile_view_set_drag_out_callback" (rid @-> r_tile_event_callback @-> ptr void @-> returning (void))
  let rtile_view_set_selection_changed_callback = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtile_view_set_selection_changed_callback" (rid @-> r_tile_event_callback @-> ptr void @-> returning (void))
  let rtile_view_set_activated_callback = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtile_view_set_activated_callback" (rid @-> r_tile_event_callback @-> ptr void @-> returning (void))
  let rtile_view_set_context_callback = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtile_view_set_context_callback" (rid @-> r_tile_context_callback @-> ptr void @-> returning (void))
  let rtable_add_column = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtable_add_column" (rid @-> string @-> float @-> returning (int))
  let rtable_get_column_count = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtable_get_column_count" (rid @-> returning (int))
  let rtable_clear_columns = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtable_clear_columns" (rid @-> returning (void))
  let rtable_set_column_header = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtable_set_column_header" (rid @-> int @-> string @-> returning (void))
  let rtable_get_column_header = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtable_get_column_header" (rid @-> int @-> returning (string_opt))
  let rtable_set_column_width = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtable_set_column_width" (rid @-> int @-> float @-> returning (void))
  let rtable_get_column_width = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtable_get_column_width" (rid @-> int @-> returning (float))
  let rtable_set_column_fill = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtable_set_column_fill" (rid @-> int @-> float @-> returning (void))
  let rtable_set_column_sortable = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtable_set_column_sortable" (rid @-> int @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rtable_set_column_align = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtable_set_column_align" (rid @-> int @-> float @-> returning (void))
  let rtable_add_row = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtable_add_row" (rid @-> string_opt @-> returning (int))
  let rtable_set_cell = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtable_set_cell" (rid @-> int @-> int @-> string @-> returning (void))
  let rtable_get_cell = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtable_get_cell" (rid @-> int @-> int @-> returning (string_opt))
  let rtable_remove_row = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtable_remove_row" (rid @-> int @-> returning (void))
  let rtable_clear_rows = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtable_clear_rows" (rid @-> returning (void))
  let rtable_get_row_count = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtable_get_row_count" (rid @-> returning (int))
  let rtable_set_virtual_rows = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtable_set_virtual_rows" (rid @-> int @-> r_table_cell_text_callback @-> ptr void @-> returning (void))
  let rtable_set_cell_color_callback = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtable_set_cell_color_callback" (rid @-> r_table_cell_color_callback @-> ptr void @-> returning (void))
  let rtable_set_cell_text_color = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtable_set_cell_text_color" (rid @-> int @-> int @-> float @-> float @-> float @-> float @-> returning (void))
  let rtable_set_multi_select = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtable_set_multi_select" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rtable_set_selection_mode = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtable_set_selection_mode" (rid @-> int @-> returning (void))
  let rtable_get_selection_mode = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtable_get_selection_mode" (rid @-> returning (int))
  let rtable_set_row_selected = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtable_set_row_selected" (rid @-> int @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rtable_is_row_selected = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtable_is_row_selected" (rid @-> int @-> returning (Raven_common.Helpers.bool_typ))
  let rtable_select_range = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtable_select_range" (rid @-> int @-> int @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rtable_select_all = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtable_select_all" (rid @-> returning (void))
  let rtable_clear_selection = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtable_clear_selection" (rid @-> returning (void))
  let rtable_get_selection_count = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtable_get_selection_count" (rid @-> returning (int))
  let rtable_get_selection = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtable_get_selection" (rid @-> int @-> returning (int))
  let rtable_get_selection_range_count = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtable_get_selection_range_count" (rid @-> returning (int))
  let rtable_get_selection_range = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtable_get_selection_range" (rid @-> int @-> ptr int @-> ptr int @-> returning (Raven_common.Helpers.bool_typ))
  let rtable_set_selected = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtable_set_selected" (rid @-> int @-> returning (void))
  let rtable_get_selected = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtable_get_selected" (rid @-> returning (int))
  let rtable_get_current_row = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtable_get_current_row" (rid @-> returning (int))
  let rtable_scroll_to_row = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtable_scroll_to_row" (rid @-> int @-> returning (void))
  let rtable_sort = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtable_sort" (rid @-> int @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rtable_get_sort_column = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtable_get_sort_column" (rid @-> returning (int))
  let rtable_is_sort_descending = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtable_is_sort_descending" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rtable_set_header_visible = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtable_set_header_visible" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rtable_set_grid_lines = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtable_set_grid_lines" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rtable_set_striped = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtable_set_striped" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rtable_set_selection_changed_callback = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtable_set_selection_changed_callback" (rid @-> r_table_event_callback @-> ptr void @-> returning (void))
  let rtable_set_activated_callback = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtable_set_activated_callback" (rid @-> r_table_event_callback @-> ptr void @-> returning (void))
  let rtable_set_sort_callback = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtable_set_sort_callback" (rid @-> r_table_sort_callback @-> ptr void @-> returning (void))
  let rtable_set_column_editable = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtable_set_column_editable" (rid @-> int @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rtable_is_column_editable = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtable_is_column_editable" (rid @-> int @-> returning (Raven_common.Helpers.bool_typ))
  let rtable_set_cell_edited_callback = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtable_set_cell_edited_callback" (rid @-> r_table_cell_edited_callback @-> ptr void @-> returning (void))
  let rtable_edit_cell = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtable_edit_cell" (rid @-> int @-> int @-> returning (Raven_common.Helpers.bool_typ))
  let rtable_is_editing = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtable_is_editing" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rtable_end_edit = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtable_end_edit" (rid @-> Raven_common.Helpers.bool_typ @-> returning (Raven_common.Helpers.bool_typ))
  let rtable_set_frozen_columns = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtable_set_frozen_columns" (rid @-> int @-> returning (void))
  let rtable_get_frozen_columns = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtable_get_frozen_columns" (rid @-> returning (int))
  let rtable_set_column_kind = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtable_set_column_kind" (rid @-> int @-> int @-> returning (void))
  let rtable_get_column_kind = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtable_get_column_kind" (rid @-> int @-> returning (int))
  let rtable_is_cell_checked = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtable_is_cell_checked" (rid @-> int @-> int @-> returning (Raven_common.Helpers.bool_typ))
  let rtable_set_cell_checked = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtable_set_cell_checked" (rid @-> int @-> int @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rtree_table_add_node = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtree_table_add_node" (rid @-> int @-> string_opt @-> returning (int))
  let rtree_table_insert_node = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtree_table_insert_node" (rid @-> int @-> int @-> string_opt @-> returning (int))
  let rtree_table_remove_node = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtree_table_remove_node" (rid @-> int @-> returning (void))
  let rtree_table_move_node = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtree_table_move_node" (rid @-> int @-> int @-> int @-> returning (Raven_common.Helpers.bool_typ))
  let rtree_table_is_node_valid = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtree_table_is_node_valid" (rid @-> int @-> returning (Raven_common.Helpers.bool_typ))
  let rtree_table_get_node_count = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtree_table_get_node_count" (rid @-> returning (int))
  let rtree_table_get_parent = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtree_table_get_parent" (rid @-> int @-> returning (int))
  let rtree_table_get_child_count = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtree_table_get_child_count" (rid @-> int @-> returning (int))
  let rtree_table_get_child = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtree_table_get_child" (rid @-> int @-> int @-> returning (int))
  let rtree_table_get_depth = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtree_table_get_depth" (rid @-> int @-> returning (int))
  let rtree_table_set_node_cell = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtree_table_set_node_cell" (rid @-> int @-> int @-> string @-> returning (void))
  let rtree_table_get_node_cell = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtree_table_get_node_cell" (rid @-> int @-> int @-> returning (string_opt))
  let rtree_table_set_node_icon = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtree_table_set_node_icon" (rid @-> int @-> rid @-> returning (void))
  let rtree_table_get_node_icon = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtree_table_get_node_icon" (rid @-> int @-> returning (rid))
  let rtree_table_set_node_has_children = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtree_table_set_node_has_children" (rid @-> int @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rtree_table_set_expanded = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtree_table_set_expanded" (rid @-> int @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rtree_table_is_expanded = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtree_table_is_expanded" (rid @-> int @-> returning (Raven_common.Helpers.bool_typ))
  let rtree_table_expand_all = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtree_table_expand_all" (rid @-> int @-> returning (void))
  let rtree_table_collapse_all = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtree_table_collapse_all" (rid @-> int @-> returning (void))
  let rtree_table_get_row_node = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtree_table_get_row_node" (rid @-> int @-> returning (int))
  let rtree_table_get_node_row = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtree_table_get_node_row" (rid @-> int @-> returning (int))
  let rtree_table_reveal_node = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtree_table_reveal_node" (rid @-> int @-> returning (void))
  let rtree_table_select_node = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtree_table_select_node" (rid @-> int @-> returning (void))
  let rtree_table_get_selected_node = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtree_table_get_selected_node" (rid @-> returning (int))
  let rtree_table_set_expanded_callback = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtree_table_set_expanded_callback" (rid @-> r_tree_table_expand_callback @-> ptr void @-> returning (void))
  let rtree_table_set_virtual = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtree_table_set_virtual" (rid @-> r_tree_table_child_count_callback @-> r_tree_table_child_callback @-> r_tree_table_has_children_callback @-> r_tree_table_node_text_callback @-> ptr void @-> returning (void))
  let rtree_table_set_icon_callback = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtree_table_set_icon_callback" (rid @-> r_tree_table_node_icon_callback @-> ptr void @-> returning (void))
  let rtree_table_refresh = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtree_table_refresh" (rid @-> int @-> returning (void))
  let rtree_table_set_guide_lines = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtree_table_set_guide_lines" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rtree_table_get_guide_lines = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtree_table_get_guide_lines" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rtree_table_set_type_search = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtree_table_set_type_search" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rdate_picker_set_date = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rdate_picker_set_date" (rid @-> int @-> int @-> int @-> returning (void))
  let rdate_picker_get_date = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rdate_picker_get_date" (rid @-> ptr int @-> ptr int @-> ptr int @-> returning (void))
  let rdate_picker_set_range = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rdate_picker_set_range" (rid @-> int @-> int @-> int @-> int @-> int @-> int @-> returning (void))
  let rdate_picker_set_first_day_of_week = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rdate_picker_set_first_day_of_week" (rid @-> int @-> returning (void))
  let rdate_picker_set_format = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rdate_picker_set_format" (rid @-> string @-> returning (void))
  let rdate_picker_get_text = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rdate_picker_get_text" (rid @-> returning (string_opt))
  let rdate_picker_set_open = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rdate_picker_set_open" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rdate_picker_is_open = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rdate_picker_is_open" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rdate_picker_set_changed_callback = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rdate_picker_set_changed_callback" (rid @-> r_date_changed_callback @-> ptr void @-> returning (void))
  let rdate_picker_set_time_zone = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rdate_picker_set_time_zone" (rid @-> string_opt @-> returning (void))
  let rdate_picker_get_time_zone = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rdate_picker_get_time_zone" (rid @-> returning (string_opt))
  let rdate_picker_set_instant = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rdate_picker_set_instant" (rid @-> double @-> returning (void))
  let rdate_picker_get_instant = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rdate_picker_get_instant" (rid @-> returning (double))
  let rdate_picker_set_selection_mode = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rdate_picker_set_selection_mode" (rid @-> int @-> returning (void))
  let rdate_picker_get_selection_mode = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rdate_picker_get_selection_mode" (rid @-> returning (int))
  let rdate_picker_set_selection = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rdate_picker_set_selection" (rid @-> int @-> int @-> int @-> int @-> int @-> int @-> returning (void))
  let rdate_picker_get_selection = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rdate_picker_get_selection" (rid @-> ptr int @-> ptr int @-> ptr int @-> ptr int @-> ptr int @-> ptr int @-> returning (Raven_common.Helpers.bool_typ))
  let rdate_picker_clear_selection = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rdate_picker_clear_selection" (rid @-> returning (void))
  let rdate_picker_get_selection_instants = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rdate_picker_get_selection_instants" (rid @-> ptr double @-> ptr double @-> returning (Raven_common.Helpers.bool_typ))
  let rdate_picker_set_selection_callback = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rdate_picker_set_selection_callback" (rid @-> r_date_selection_callback @-> ptr void @-> returning (void))
  let rdate_picker_set_month_count = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rdate_picker_set_month_count" (rid @-> int @-> returning (void))
  let rdate_picker_get_month_count = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rdate_picker_get_month_count" (rid @-> returning (int))
  let rdate_picker_set_selection_limits = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rdate_picker_set_selection_limits" (rid @-> int @-> int @-> returning (void))
  let rdate_picker_set_placeholder = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rdate_picker_set_placeholder" (rid @-> string_opt @-> returning (void))
  let rdate_picker_add_preset = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rdate_picker_add_preset" (rid @-> string @-> int @-> int @-> int @-> int @-> int @-> int @-> returning (void))
  let rdate_picker_clear_presets = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rdate_picker_clear_presets" (rid @-> returning (void))
  let rdate_picker_get_preset_count = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rdate_picker_get_preset_count" (rid @-> returning (int))
  let rtime_picker_set_time = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtime_picker_set_time" (rid @-> int @-> int @-> int @-> returning (void))
  let rtime_picker_get_time = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtime_picker_get_time" (rid @-> ptr int @-> ptr int @-> ptr int @-> returning (void))
  let rtime_picker_set_seconds_visible = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtime_picker_set_seconds_visible" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rtime_picker_set_minute_step = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtime_picker_set_minute_step" (rid @-> int @-> returning (void))
  let rtime_picker_set_changed_callback = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtime_picker_set_changed_callback" (rid @-> r_time_changed_callback @-> ptr void @-> returning (void))
  let rtime_picker_set_clock = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtime_picker_set_clock" (rid @-> int @-> returning (void))
  let rtime_picker_get_clock = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtime_picker_get_clock" (rid @-> returning (int))
  let rtime_picker_get_text = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtime_picker_get_text" (rid @-> returning (string_opt))
  let rtime_picker_set_time_zone = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtime_picker_set_time_zone" (rid @-> string_opt @-> returning (void))
  let rtime_picker_get_time_zone = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtime_picker_get_time_zone" (rid @-> returning (string_opt))
  let rtime_picker_set_time_zone_visible = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtime_picker_set_time_zone_visible" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rtime_picker_set_date = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtime_picker_set_date" (rid @-> int @-> int @-> int @-> returning (void))
  let rtime_picker_get_date = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtime_picker_get_date" (rid @-> ptr int @-> ptr int @-> ptr int @-> returning (void))
  let rtime_picker_set_instant = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtime_picker_set_instant" (rid @-> double @-> returning (void))
  let rtime_picker_get_instant = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtime_picker_get_instant" (rid @-> returning (double))
  let rtoast_show = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtoast_show" (rid @-> string @-> double @-> returning (void))
  let rtoast_show_kind = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtoast_show_kind" (rid @-> string @-> int @-> double @-> returning (void))
  let rtoast_hide = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtoast_hide" (rid @-> returning (void))
  let rtoast_clear = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtoast_clear" (rid @-> returning (void))
  let rtoast_is_shown = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtoast_is_shown" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rtoast_get_count = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtoast_get_count" (rid @-> returning (int))
  let rtoast_get_text = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtoast_get_text" (rid @-> returning (string_opt))
  let rtoast_set_queue = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtoast_set_queue" (rid @-> int @-> returning (void))
  let rtoast_get_queue = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtoast_get_queue" (rid @-> returning (int))
  let rtoast_set_max_visible = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtoast_set_max_visible" (rid @-> int @-> returning (void))
  let rtoast_set_kind = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtoast_set_kind" (rid @-> int @-> returning (void))
  let rtoast_set_action_text = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtoast_set_action_text" (rid @-> string_opt @-> returning (void))
  let rtoast_set_action_callback = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtoast_set_action_callback" (rid @-> r_toast_callback @-> ptr void @-> returning (void))
  let rbreadcrumb_set_items = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rbreadcrumb_set_items" (rid @-> string @-> returning (void))
  let rbreadcrumb_add_item = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rbreadcrumb_add_item" (rid @-> string @-> returning (int))
  let rbreadcrumb_truncate = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rbreadcrumb_truncate" (rid @-> int @-> returning (void))
  let rbreadcrumb_get_item_count = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rbreadcrumb_get_item_count" (rid @-> returning (int))
  let rbreadcrumb_get_item_text = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rbreadcrumb_get_item_text" (rid @-> int @-> returning (string_opt))
  let rbreadcrumb_set_clicked_callback = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rbreadcrumb_set_clicked_callback" (rid @-> r_breadcrumb_callback @-> ptr void @-> returning (void))
  let rrating_set_value = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rrating_set_value" (rid @-> float @-> returning (void))
  let rrating_get_value = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rrating_get_value" (rid @-> returning (float))
  let rrating_set_max = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rrating_set_max" (rid @-> int @-> returning (void))
  let rrating_get_max = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rrating_get_max" (rid @-> returning (int))
  let rrating_set_allow_half = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rrating_set_allow_half" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rrating_set_read_only = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rrating_set_read_only" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rrating_set_star_size = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rrating_set_star_size" (rid @-> float @-> returning (void))
  let rrating_set_changed_callback = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rrating_set_changed_callback" (rid @-> r_rating_changed_callback @-> ptr void @-> returning (void))
  let rpagination_set_page_count = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rpagination_set_page_count" (rid @-> int @-> returning (void))
  let rpagination_get_page_count = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rpagination_get_page_count" (rid @-> returning (int))
  let rpagination_set_page = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rpagination_set_page" (rid @-> int @-> returning (void))
  let rpagination_get_page = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rpagination_get_page" (rid @-> returning (int))
  let rpagination_set_siblings = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rpagination_set_siblings" (rid @-> int @-> returning (void))
  let rpagination_set_changed_callback = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rpagination_set_changed_callback" (rid @-> r_page_changed_callback @-> ptr void @-> returning (void))
  let rplot_set_title = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rplot_set_title" (rid @-> string @-> returning (void))
  let rplot_get_title = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rplot_get_title" (rid @-> returning (string_opt))
  let rplot_add_series = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rplot_add_series" (rid @-> string_opt @-> returning (int))
  let rplot_remove_series = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rplot_remove_series" (rid @-> int @-> returning (void))
  let rplot_clear = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rplot_clear" (rid @-> returning (void))
  let rplot_get_series_count = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rplot_get_series_count" (rid @-> returning (int))
  let rplot_set_series_name = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rplot_set_series_name" (rid @-> int @-> string @-> returning (void))
  let rplot_get_series_name = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rplot_get_series_name" (rid @-> int @-> returning (string_opt))
  let rplot_set_series_data = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rplot_set_series_data" (rid @-> int @-> ptr double @-> ptr double @-> int @-> returning (void))
  let rplot_append_series_data = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rplot_append_series_data" (rid @-> int @-> ptr double @-> ptr double @-> int @-> returning (void))
  let rplot_add_point = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rplot_add_point" (rid @-> int @-> double @-> double @-> returning (void))
  let rplot_clear_series_data = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rplot_clear_series_data" (rid @-> int @-> returning (void))
  let rplot_get_point_count = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rplot_get_point_count" (rid @-> int @-> returning (int))
  let rplot_get_point = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rplot_get_point" (rid @-> int @-> int @-> ptr double @-> ptr double @-> returning (Raven_common.Helpers.bool_typ))
  let rplot_set_series_max_points = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rplot_set_series_max_points" (rid @-> int @-> int @-> returning (void))
  let rplot_set_series_color = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rplot_set_series_color" (rid @-> int @-> float @-> float @-> float @-> float @-> returning (void))
  let rplot_set_series_line = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rplot_set_series_line" (rid @-> int @-> int @-> float @-> returning (void))
  let rplot_set_series_marker = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rplot_set_series_marker" (rid @-> int @-> int @-> float @-> returning (void))
  let rplot_set_series_marker_filled = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rplot_set_series_marker_filled" (rid @-> int @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rplot_set_series_step = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rplot_set_series_step" (rid @-> int @-> int @-> returning (void))
  let rplot_set_series_fill = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rplot_set_series_fill" (rid @-> int @-> float @-> returning (void))
  let rplot_set_series_axes = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rplot_set_series_axes" (rid @-> int @-> int @-> int @-> returning (void))
  let rplot_set_series_visible = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rplot_set_series_visible" (rid @-> int @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rplot_is_series_visible = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rplot_is_series_visible" (rid @-> int @-> returning (Raven_common.Helpers.bool_typ))
  let rplot_set_axis_label = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rplot_set_axis_label" (rid @-> int @-> string @-> returning (void))
  let rplot_get_axis_label = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rplot_get_axis_label" (rid @-> int @-> returning (string_opt))
  let rplot_set_axis_scale = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rplot_set_axis_scale" (rid @-> int @-> int @-> returning (void))
  let rplot_get_axis_scale = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rplot_get_axis_scale" (rid @-> int @-> returning (int))
  let rplot_set_axis_linear_threshold = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rplot_set_axis_linear_threshold" (rid @-> int @-> double @-> returning (void))
  let rplot_set_axis_range = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rplot_set_axis_range" (rid @-> int @-> double @-> double @-> returning (void))
  let rplot_get_axis_range = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rplot_get_axis_range" (rid @-> int @-> ptr double @-> ptr double @-> returning (void))
  let rplot_set_axis_auto_fit = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rplot_set_axis_auto_fit" (rid @-> int @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rplot_is_axis_auto_fit = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rplot_is_axis_auto_fit" (rid @-> int @-> returning (Raven_common.Helpers.bool_typ))
  let rplot_set_axis_format = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rplot_set_axis_format" (rid @-> int @-> string_opt @-> returning (void))
  let rplot_set_axis_visible = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rplot_set_axis_visible" (rid @-> int @-> int @-> returning (void))
  let rplot_set_axis_grid = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rplot_set_axis_grid" (rid @-> int @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rplot_set_axis_inverted = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rplot_set_axis_inverted" (rid @-> int @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rplot_set_axis_locked = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rplot_set_axis_locked" (rid @-> int @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rplot_fit = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rplot_fit" (rid @-> returning (void))
  let rplot_set_legend = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rplot_set_legend" (rid @-> int @-> returning (void))
  let rplot_set_crosshair = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rplot_set_crosshair" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rplot_set_mouse_text = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rplot_set_mouse_text" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rplot_set_tooltips = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rplot_set_tooltips" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rplot_get_mouse_position = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rplot_get_mouse_position" (rid @-> ptr double @-> ptr double @-> returning (Raven_common.Helpers.bool_typ))
  let rplot_data_to_point = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rplot_data_to_point" (rid @-> double @-> double @-> ptr float @-> ptr float @-> returning (void))
  let rplot_point_to_data = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rplot_point_to_data" (rid @-> float @-> float @-> ptr double @-> ptr double @-> returning (void))
  let rplot_add_drag_line = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rplot_add_drag_line" (rid @-> int @-> double @-> string_opt @-> returning (int))
  let rplot_remove_drag_line = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rplot_remove_drag_line" (rid @-> int @-> returning (void))
  let rplot_get_drag_line_count = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rplot_get_drag_line_count" (rid @-> returning (int))
  let rplot_set_drag_line_value = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rplot_set_drag_line_value" (rid @-> int @-> double @-> returning (void))
  let rplot_get_drag_line_value = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rplot_get_drag_line_value" (rid @-> int @-> returning (double))
  let rplot_set_drag_line_color = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rplot_set_drag_line_color" (rid @-> int @-> float @-> float @-> float @-> float @-> returning (void))
  let rplot_set_view_changed_callback = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rplot_set_view_changed_callback" (rid @-> r_plot_view_callback @-> ptr void @-> returning (void))
  let rplot_set_drag_line_callback = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rplot_set_drag_line_callback" (rid @-> r_plot_drag_line_callback @-> ptr void @-> returning (void))
  let rplot_set_series_toggled_callback = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rplot_set_series_toggled_callback" (rid @-> r_plot_series_callback @-> ptr void @-> returning (void))
  let rchart_create = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rchart_create" (int @-> returning (rid))
  let rchart_set_kind = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rchart_set_kind" (rid @-> int @-> returning (void))
  let rchart_get_kind = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rchart_get_kind" (rid @-> returning (int))
  let rchart_set_title = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rchart_set_title" (rid @-> string @-> returning (void))
  let rchart_get_title = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rchart_get_title" (rid @-> returning (string_opt))
  let rchart_set_format = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rchart_set_format" (rid @-> string_opt @-> returning (void))
  let rchart_set_color = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rchart_set_color" (rid @-> float @-> float @-> float @-> float @-> returning (void))
  let rchart_set_legend = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rchart_set_legend" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rchart_clear = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rchart_clear" (rid @-> returning (void))
  let rchart_get_hovered = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rchart_get_hovered" (rid @-> returning (int))
  let rchart_add_slice = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rchart_add_slice" (rid @-> string @-> double @-> returning (int))
  let rchart_remove_slice = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rchart_remove_slice" (rid @-> int @-> returning (void))
  let rchart_get_slice_count = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rchart_get_slice_count" (rid @-> returning (int))
  let rchart_set_slice_value = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rchart_set_slice_value" (rid @-> int @-> double @-> returning (void))
  let rchart_get_slice_value = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rchart_get_slice_value" (rid @-> int @-> returning (double))
  let rchart_set_slice_label = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rchart_set_slice_label" (rid @-> int @-> string @-> returning (void))
  let rchart_get_slice_label = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rchart_get_slice_label" (rid @-> int @-> returning (string_opt))
  let rchart_set_slice_color = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rchart_set_slice_color" (rid @-> int @-> float @-> float @-> float @-> float @-> returning (void))
  let rchart_get_total = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rchart_get_total" (rid @-> returning (double))
  let rchart_set_selected = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rchart_set_selected" (rid @-> int @-> returning (void))
  let rchart_get_selected = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rchart_get_selected" (rid @-> returning (int))
  let rchart_set_hole = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rchart_set_hole" (rid @-> float @-> returning (void))
  let rchart_set_center_text = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rchart_set_center_text" (rid @-> string_opt @-> string_opt @-> returning (void))
  let rchart_set_slice_clicked_callback = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rchart_set_slice_clicked_callback" (rid @-> r_chart_slice_callback @-> ptr void @-> returning (void))
  let rchart_set_range = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rchart_set_range" (rid @-> double @-> double @-> returning (void))
  let rchart_get_range = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rchart_get_range" (rid @-> ptr double @-> ptr double @-> returning (void))
  let rchart_set_value = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rchart_set_value" (rid @-> double @-> returning (void))
  let rchart_get_value = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rchart_get_value" (rid @-> returning (double))
  let rchart_add_band = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rchart_add_band" (rid @-> double @-> double @-> float @-> float @-> float @-> float @-> returning (int))
  let rchart_clear_bands = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rchart_clear_bands" (rid @-> returning (void))
  let rchart_get_band_count = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rchart_get_band_count" (rid @-> returning (int))
  let rchart_set_grid = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rchart_set_grid" (rid @-> int @-> int @-> ptr float @-> returning (void))
  let rchart_get_row_count = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rchart_get_row_count" (rid @-> returning (int))
  let rchart_get_column_count = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rchart_get_column_count" (rid @-> returning (int))
  let rchart_set_cell = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rchart_set_cell" (rid @-> int @-> int @-> float @-> returning (void))
  let rchart_get_cell = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rchart_get_cell" (rid @-> int @-> int @-> returning (float))
  let rchart_set_row_labels = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rchart_set_row_labels" (rid @-> string @-> returning (void))
  let rchart_set_column_labels = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rchart_set_column_labels" (rid @-> string @-> returning (void))
  let rchart_get_row_label = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rchart_get_row_label" (rid @-> int @-> returning (string_opt))
  let rchart_get_column_label = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rchart_get_column_label" (rid @-> int @-> returning (string_opt))
  let rchart_set_color_scale = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rchart_set_color_scale" (rid @-> float @-> float @-> float @-> float @-> float @-> float @-> float @-> float @-> returning (void))
  let rchart_set_cell_clicked_callback = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rchart_set_cell_clicked_callback" (rid @-> r_chart_cell_callback @-> ptr void @-> returning (void))
  let rchart_set_values = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rchart_set_values" (rid @-> ptr float @-> int @-> returning (void))
  let rchart_push_value = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rchart_push_value" (rid @-> float @-> int @-> returning (void))
  let rchart_get_value_count = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rchart_get_value_count" (rid @-> returning (int))
  let rchart_get_value_at = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rchart_get_value_at" (rid @-> int @-> returning (float))
  let rchart_set_fill = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rchart_set_fill" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rchart_set_marker = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rchart_set_marker" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rpdf_is_available = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rpdf_is_available" (void @-> returning (Raven_common.Helpers.bool_typ))
  let rpdf_view_load_file = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rpdf_view_load_file" (rid @-> string @-> string_opt @-> returning (Raven_common.Helpers.bool_typ))
  let rpdf_view_load_memory = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rpdf_view_load_memory" (rid @-> string @-> size_t @-> string_opt @-> returning (Raven_common.Helpers.bool_typ))
  let rpdf_view_close = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rpdf_view_close" (rid @-> returning (void))
  let rpdf_view_get_status = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rpdf_view_get_status" (rid @-> returning (int))
  let rpdf_view_get_page_count = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rpdf_view_get_page_count" (rid @-> returning (int))
  let rpdf_view_get_page_size = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rpdf_view_get_page_size" (rid @-> int @-> ptr float @-> ptr float @-> returning (void))
  let rpdf_view_set_page = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rpdf_view_set_page" (rid @-> int @-> returning (void))
  let rpdf_view_get_page = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rpdf_view_get_page" (rid @-> returning (int))
  let rpdf_view_set_zoom = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rpdf_view_set_zoom" (rid @-> float @-> returning (void))
  let rpdf_view_get_zoom = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rpdf_view_get_zoom" (rid @-> returning (float))
  let rpdf_view_set_fit = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rpdf_view_set_fit" (rid @-> int @-> returning (void))
  let rpdf_view_get_fit = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rpdf_view_get_fit" (rid @-> returning (int))
  let rpdf_view_get_title = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rpdf_view_get_title" (rid @-> returning (string_opt))
  let rpdf_view_get_page_text = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rpdf_view_get_page_text" (rid @-> int @-> returning (string_opt))
  let rpdf_view_set_page_changed_callback = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rpdf_view_set_page_changed_callback" (rid @-> r_pdf_page_changed_callback @-> ptr void @-> returning (void))
  let rcarousel_create = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rcarousel_create" (void @-> returning (rid))
  let rcarousel_set_page = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rcarousel_set_page" (rid @-> int @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rcarousel_get_page = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rcarousel_get_page" (rid @-> returning (int))
  let rcarousel_get_page_count = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rcarousel_get_page_count" (rid @-> returning (int))
  let rcarousel_next = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rcarousel_next" (rid @-> returning (void))
  let rcarousel_prev = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rcarousel_prev" (rid @-> returning (void))
  let rcarousel_set_loop = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rcarousel_set_loop" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rcarousel_get_loop = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rcarousel_get_loop" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rcarousel_set_autoplay = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rcarousel_set_autoplay" (rid @-> double @-> returning (void))
  let rcarousel_get_autoplay = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rcarousel_get_autoplay" (rid @-> returning (double))
  let rcarousel_set_indicators_visible = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rcarousel_set_indicators_visible" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rcarousel_get_indicators_visible = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rcarousel_get_indicators_visible" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rcarousel_set_arrows_visible = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rcarousel_set_arrows_visible" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rcarousel_get_arrows_visible = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rcarousel_get_arrows_visible" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rcarousel_set_orientation = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rcarousel_set_orientation" (rid @-> int @-> returning (void))
  let rcarousel_get_orientation = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rcarousel_get_orientation" (rid @-> returning (int))
  let rcarousel_set_page_changed_callback = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rcarousel_set_page_changed_callback" (rid @-> r_carousel_page_changed_callback @-> ptr void @-> returning (void))
  let rpdf_view_print = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rpdf_view_print" (rid @-> ptr r_pdf_print_desc @-> returning (int))
  let rmap_view_create = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rmap_view_create" (void @-> returning (rid))
  let rmap_view_set_center = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rmap_view_set_center" (rid @-> double @-> double @-> returning (void))
  let rmap_view_get_center = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rmap_view_get_center" (rid @-> ptr double @-> ptr double @-> returning (void))
  let rmap_view_set_zoom = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rmap_view_set_zoom" (rid @-> double @-> returning (void))
  let rmap_view_get_zoom = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rmap_view_get_zoom" (rid @-> returning (double))
  let rmap_view_set_zoom_range = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rmap_view_set_zoom_range" (rid @-> double @-> double @-> returning (void))
  let rmap_view_get_zoom_range = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rmap_view_get_zoom_range" (rid @-> ptr double @-> ptr double @-> returning (void))
  let rmap_view_animate_to = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rmap_view_animate_to" (rid @-> double @-> double @-> double @-> returning (void))
  let rmap_view_screen_to_latlon = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rmap_view_screen_to_latlon" (rid @-> float @-> float @-> ptr double @-> ptr double @-> returning (void))
  let rmap_view_latlon_to_screen = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rmap_view_latlon_to_screen" (rid @-> double @-> double @-> ptr float @-> ptr float @-> returning (void))
  let rmap_view_set_tile_callback = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rmap_view_set_tile_callback" (rid @-> r_map_tile_callback @-> ptr void @-> returning (void))
  let rmap_view_set_tile_cancel_callback = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rmap_view_set_tile_cancel_callback" (rid @-> r_map_tile_callback @-> ptr void @-> returning (void))
  let rmap_view_set_tile = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rmap_view_set_tile" (rid @-> int @-> int @-> int @-> ptr uint8_t @-> int @-> int @-> returning (void))
  let rmap_view_set_tile_data = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rmap_view_set_tile_data" (rid @-> int @-> int @-> int @-> string @-> size_t @-> returning (void))
  let rmap_view_set_tile_failed = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rmap_view_set_tile_failed" (rid @-> int @-> int @-> int @-> returning (void))
  let rmap_view_set_tile_path = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rmap_view_set_tile_path" (rid @-> string_opt @-> returning (void))
  let rmap_view_get_tile_path = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rmap_view_get_tile_path" (rid @-> returning (string_opt))
  let rmap_view_set_tile_size = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rmap_view_set_tile_size" (rid @-> int @-> returning (void))
  let rmap_view_get_tile_size = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rmap_view_get_tile_size" (rid @-> returning (int))
  let rmap_view_set_cache_size = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rmap_view_set_cache_size" (rid @-> size_t @-> returning (void))
  let rmap_view_get_cache_usage = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rmap_view_get_cache_usage" (rid @-> returning (size_t))
  let rmap_view_clear_tiles = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rmap_view_clear_tiles" (rid @-> returning (void))
  let rmap_view_get_tile_state = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rmap_view_get_tile_state" (rid @-> int @-> int @-> int @-> returning (int))
  let rmap_view_add_marker = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rmap_view_add_marker" (rid @-> double @-> double @-> string_opt @-> returning (int))
  let rmap_view_remove_marker = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rmap_view_remove_marker" (rid @-> int @-> returning (void))
  let rmap_view_clear_markers = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rmap_view_clear_markers" (rid @-> returning (void))
  let rmap_view_get_marker_count = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rmap_view_get_marker_count" (rid @-> returning (int))
  let rmap_view_set_marker_position = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rmap_view_set_marker_position" (rid @-> int @-> double @-> double @-> returning (void))
  let rmap_view_set_marker_label = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rmap_view_set_marker_label" (rid @-> int @-> string @-> returning (void))
  let rmap_view_set_marker_color = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rmap_view_set_marker_color" (rid @-> int @-> float @-> float @-> float @-> float @-> returning (void))
  let rmap_view_set_marker_clicked_callback = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rmap_view_set_marker_clicked_callback" (rid @-> r_map_marker_callback @-> ptr void @-> returning (void))
  let rmap_view_set_view_changed_callback = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rmap_view_set_view_changed_callback" (rid @-> r_map_view_callback @-> ptr void @-> returning (void))
  let rmap_view_set_attribution = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rmap_view_set_attribution" (rid @-> string_opt @-> returning (void))
  let rmap_view_get_attribution = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rmap_view_get_attribution" (rid @-> returning (string_opt))
  let rsystem_web_view_is_supported = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rsystem_web_view_is_supported" (void @-> returning (Raven_common.Helpers.bool_typ))
  let rsystem_web_view_create = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rsystem_web_view_create" (void @-> returning (rid))
  let rsystem_web_view_load_url = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rsystem_web_view_load_url" (rid @-> string @-> returning (void))
  let rsystem_web_view_load_file = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rsystem_web_view_load_file" (rid @-> string @-> returning (void))
  let rsystem_web_view_load_html = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rsystem_web_view_load_html" (rid @-> string @-> string_opt @-> returning (void))
  let rsystem_web_view_reload = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rsystem_web_view_reload" (rid @-> returning (void))
  let rsystem_web_view_stop = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rsystem_web_view_stop" (rid @-> returning (void))
  let rsystem_web_view_go_back = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rsystem_web_view_go_back" (rid @-> returning (void))
  let rsystem_web_view_go_forward = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rsystem_web_view_go_forward" (rid @-> returning (void))
  let rsystem_web_view_can_go_back = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rsystem_web_view_can_go_back" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rsystem_web_view_can_go_forward = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rsystem_web_view_can_go_forward" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rsystem_web_view_get_url = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rsystem_web_view_get_url" (rid @-> returning (string_opt))
  let rsystem_web_view_get_title = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rsystem_web_view_get_title" (rid @-> returning (string_opt))
  let rsystem_web_view_is_loading = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rsystem_web_view_is_loading" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rsystem_web_view_get_error = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rsystem_web_view_get_error" (rid @-> returning (string_opt))
  let rsystem_web_view_run_javascript = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rsystem_web_view_run_javascript" (rid @-> string @-> r_system_web_view_result_callback @-> ptr void @-> returning (void))
  let rsystem_web_view_set_message_callback = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rsystem_web_view_set_message_callback" (rid @-> r_system_web_view_message_callback @-> ptr void @-> returning (void))
  let rsystem_web_view_set_event_callback = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rsystem_web_view_set_event_callback" (rid @-> r_system_web_view_event_callback @-> ptr void @-> returning (void))
  let rsystem_web_view_get_native_handle = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rsystem_web_view_get_native_handle" (rid @-> returning (ptr void))
  let rmedia_is_supported = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rmedia_is_supported" (void @-> returning (Raven_common.Helpers.bool_typ))
  let rmedia_get_backend_name = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rmedia_get_backend_name" (void @-> returning (string_opt))
  let rmedia_player_create = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rmedia_player_create" (void @-> returning (rid))
  let rmedia_player_destroy = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rmedia_player_destroy" (rid @-> returning (void))
  let rmedia_player_is_valid = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rmedia_player_is_valid" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rmedia_player_load_file = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rmedia_player_load_file" (rid @-> string @-> returning (Raven_common.Helpers.bool_typ))
  let rmedia_player_load_url = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rmedia_player_load_url" (rid @-> string @-> returning (Raven_common.Helpers.bool_typ))
  let rmedia_player_close = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rmedia_player_close" (rid @-> returning (void))
  let rmedia_player_get_source = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rmedia_player_get_source" (rid @-> returning (string_opt))
  let rmedia_player_play = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rmedia_player_play" (rid @-> returning (void))
  let rmedia_player_pause = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rmedia_player_pause" (rid @-> returning (void))
  let rmedia_player_stop = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rmedia_player_stop" (rid @-> returning (void))
  let rmedia_player_seek = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rmedia_player_seek" (rid @-> double @-> returning (void))
  let rmedia_player_get_state = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rmedia_player_get_state" (rid @-> returning (int))
  let rmedia_player_get_position = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rmedia_player_get_position" (rid @-> returning (double))
  let rmedia_player_get_duration = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rmedia_player_get_duration" (rid @-> returning (double))
  let rmedia_player_get_video_size = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rmedia_player_get_video_size" (rid @-> ptr int @-> ptr int @-> returning (Raven_common.Helpers.bool_typ))
  let rmedia_player_has_audio = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rmedia_player_has_audio" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rmedia_player_get_error = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rmedia_player_get_error" (rid @-> returning (string_opt))
  let rmedia_player_set_volume = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rmedia_player_set_volume" (rid @-> float @-> returning (void))
  let rmedia_player_get_volume = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rmedia_player_get_volume" (rid @-> returning (float))
  let rmedia_player_set_muted = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rmedia_player_set_muted" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rmedia_player_is_muted = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rmedia_player_is_muted" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rmedia_player_set_loop = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rmedia_player_set_loop" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rmedia_player_get_loop = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rmedia_player_get_loop" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rmedia_player_set_rate = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rmedia_player_set_rate" (rid @-> float @-> returning (void))
  let rmedia_player_get_rate = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rmedia_player_get_rate" (rid @-> returning (float))
  let rmedia_player_get_texture = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rmedia_player_get_texture" (rid @-> returning (rid))
  let rmedia_player_get_frame_count = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rmedia_player_get_frame_count" (rid @-> returning (int))
  let rmedia_player_set_event_callback = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rmedia_player_set_event_callback" (rid @-> r_media_event_callback @-> ptr void @-> returning (void))
  let rsound_play = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rsound_play" (string @-> float @-> returning (rid))
  let rsound_stop_all = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rsound_stop_all" (void @-> returning (void))
  let rvideo_view_create = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rvideo_view_create" (void @-> returning (rid))
  let rvideo_view_get_player = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rvideo_view_get_player" (rid @-> returning (rid))
  let rvideo_view_load_file = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rvideo_view_load_file" (rid @-> string @-> returning (Raven_common.Helpers.bool_typ))
  let rvideo_view_load_url = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rvideo_view_load_url" (rid @-> string @-> returning (Raven_common.Helpers.bool_typ))
  let rvideo_view_set_autoplay = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rvideo_view_set_autoplay" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rvideo_view_get_autoplay = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rvideo_view_get_autoplay" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rvideo_view_set_stretch = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rvideo_view_set_stretch" (rid @-> int @-> returning (void))
  let rvideo_view_get_stretch = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rvideo_view_get_stretch" (rid @-> returning (int))
  let rvideo_view_set_controls = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rvideo_view_set_controls" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rvideo_view_get_controls = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rvideo_view_get_controls" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rvideo_view_are_controls_visible = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rvideo_view_are_controls_visible" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rvideo_view_set_fullscreen_callback = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rvideo_view_set_fullscreen_callback" (rid @-> r_video_view_fullscreen_callback @-> ptr void @-> returning (void))
  let rvideo_view_set_fullscreen = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rvideo_view_set_fullscreen" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rvideo_view_is_fullscreen = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rvideo_view_is_fullscreen" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rpdf_document_create = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rpdf_document_create" (void @-> returning (rid))
  let rpdf_document_delete = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rpdf_document_delete" (rid @-> returning (void))
  let rpdf_document_set_title = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rpdf_document_set_title" (rid @-> string @-> returning (void))
  let rpdf_document_set_author = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rpdf_document_set_author" (rid @-> string @-> returning (void))
  let rpdf_document_set_subject = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rpdf_document_set_subject" (rid @-> string @-> returning (void))
  let rpdf_document_add_page = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rpdf_document_add_page" (rid @-> float @-> float @-> returning (int))
  let rpdf_document_get_page_count = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rpdf_document_get_page_count" (rid @-> returning (int))
  let rpdf_document_set_fill_color = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rpdf_document_set_fill_color" (rid @-> float @-> float @-> float @-> float @-> returning (void))
  let rpdf_document_set_stroke_color = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rpdf_document_set_stroke_color" (rid @-> float @-> float @-> float @-> float @-> returning (void))
  let rpdf_document_set_line_width = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rpdf_document_set_line_width" (rid @-> float @-> returning (void))
  let rpdf_document_draw_rect = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rpdf_document_draw_rect" (rid @-> float @-> float @-> float @-> float @-> float @-> Raven_common.Helpers.bits_typ @-> returning (void))
  let rpdf_document_draw_ellipse = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rpdf_document_draw_ellipse" (rid @-> float @-> float @-> float @-> float @-> Raven_common.Helpers.bits_typ @-> returning (void))
  let rpdf_document_draw_line = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rpdf_document_draw_line" (rid @-> float @-> float @-> float @-> float @-> returning (void))
  let rpdf_document_add_font = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rpdf_document_add_font" (rid @-> string @-> size_t @-> returning (int))
  let rpdf_document_add_font_from_file = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rpdf_document_add_font_from_file" (rid @-> string @-> returning (int))
  let rpdf_document_set_font = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rpdf_document_set_font" (rid @-> int @-> float @-> Raven_common.Helpers.bits_typ @-> returning (void))
  let rpdf_document_get_line_height = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rpdf_document_get_line_height" (rid @-> returning (float))
  let rpdf_document_measure_text = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rpdf_document_measure_text" (rid @-> string @-> returning (float))
  let rpdf_document_draw_text = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rpdf_document_draw_text" (rid @-> float @-> float @-> string @-> returning (float))
  let rpdf_document_draw_paragraph = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rpdf_document_draw_paragraph" (rid @-> float @-> float @-> float @-> string @-> int @-> returning (float))
  let rpdf_document_draw_image = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rpdf_document_draw_image" (rid @-> float @-> float @-> float @-> float @-> ptr uint8_t @-> int @-> int @-> returning (void))
  let rpdf_document_draw_window = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rpdf_document_draw_window" (rid @-> rid @-> float @-> float @-> float @-> float @-> returning (Raven_common.Helpers.bool_typ))
  let rpdf_document_save = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rpdf_document_save" (rid @-> string @-> returning (Raven_common.Helpers.bool_typ))
  let rpdf_document_save_memory = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rpdf_document_save_memory" (rid @-> ptr size_t @-> returning (ptr char))
  let rpdf_print = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rpdf_print" (ptr r_pdf_print_desc @-> string @-> size_t @-> returning (Raven_common.Helpers.bool_typ))
  let rpdf_print_file = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rpdf_print_file" (ptr r_pdf_print_desc @-> string @-> returning (int))
  let rpdf_document_print = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rpdf_document_print" (rid @-> ptr r_pdf_print_desc @-> returning (int))
end

include Raw

let rlabel_get_text label =
  let result = Raw.rlabel_get_text label in
  Raven_common.Helpers.text_of_opt result

let rlabel_set_font ~label ~font =
  Raw.rlabel_set_font label font

let rlabel_set_color label ~r ~g ~b ~a =
  Raw.rlabel_set_color label r g b a

let rlabel_get_plain_text label =
  let result = Raw.rlabel_get_plain_text label in
  Raven_common.Helpers.text_of_opt result

let rlabel_get_selected_text label =
  let result = Raw.rlabel_get_selected_text label in
  Raven_common.Helpers.text_of_opt result

let rcheckbox_get_text checkbox =
  let result = Raw.rcheckbox_get_text checkbox in
  Raven_common.Helpers.text_of_opt result

let rslider_set_range slider ~minimum ~maximum =
  Raw.rslider_set_range slider minimum maximum

let rslider_get_range slider =
  let minimum_out = allocate float (0.0) in
  let maximum_out = allocate float (0.0) in
  let step_out = allocate float (0.0) in
  Raw.rslider_get_range slider minimum_out maximum_out step_out;
  (!@minimum_out, !@maximum_out, !@step_out)

let rimage_set_texture ~image ~texture =
  Raw.rimage_set_texture image texture

let rimage_set_tint_color image ~r ~g ~b ~a =
  Raw.rimage_set_tint_color image r g b a

let rimage_set_region image ~min_u ~min_v ~max_u ~max_v =
  Raw.rimage_set_region image min_u min_v max_u max_v

let rlottie_view_get_error view =
  let result = Raw.rlottie_view_get_error view in
  Raven_common.Helpers.text_of_opt result

let rlottie_view_get_name view =
  let result = Raw.rlottie_view_get_name view in
  Raven_common.Helpers.text_of_opt result

let rlottie_view_set_segment view ~from_frame ~to_frame =
  Raw.rlottie_view_set_segment view from_frame to_frame

let rlottie_view_get_segment view =
  let from_frame_out = allocate double (0.0) in
  let to_frame_out = allocate double (0.0) in
  Raw.rlottie_view_get_segment view from_frame_out to_frame_out;
  (!@from_frame_out, !@to_frame_out)

let rlottie_view_get_size view =
  let width_out = allocate float (0.0) in
  let height_out = allocate float (0.0) in
  Raw.rlottie_view_get_size view width_out height_out;
  (!@width_out, !@height_out)

let rlottie_view_render view frame ~width ~height =
  Raw.rlottie_view_render view frame width height

let rlottie_render data size frame ~width ~height =
  Raw.rlottie_render data size frame width height

let rlottie_get_info data size =
  let width_out = allocate float (0.0) in
  let height_out = allocate float (0.0) in
  let frame_rate_out = allocate float (0.0) in
  let frame_count_out = allocate double (0.0) in
  let result = Raw.rlottie_get_info data size width_out height_out frame_rate_out frame_count_out in
  (result, !@width_out, !@height_out, !@frame_rate_out, !@frame_count_out)

let rtext_input_get_text text_input =
  let result = Raw.rtext_input_get_text text_input in
  Raven_common.Helpers.text_of_opt result

let rspell_get_language () =
  let result = Raw.rspell_get_language () in
  Raven_common.Helpers.text_of_opt result

let rspell_get_misspelling index =
  let start_out = allocate int (0) in
  let end__out = allocate int (0) in
  let result = Raw.rspell_get_misspelling index start_out end__out in
  (result, !@start_out, !@end__out)

let rspell_suggest ~word ~language =
  Raw.rspell_suggest word language

let rspell_learn ~word ~language =
  Raw.rspell_learn word language

let rspin_box_set_range spin_box ~minimum ~maximum =
  Raw.rspin_box_set_range spin_box minimum maximum

let rspin_box_get_range spin_box =
  let minimum_out = allocate double (0.0) in
  let maximum_out = allocate double (0.0) in
  let step_out = allocate double (0.0) in
  Raw.rspin_box_get_range spin_box minimum_out maximum_out step_out;
  (!@minimum_out, !@maximum_out, !@step_out)

let rcombo_box_get_item_text combo_box index =
  let result = Raw.rcombo_box_get_item_text combo_box index in
  Raven_common.Helpers.text_of_opt result

let rcombo_box_get_text combo_box =
  let result = Raw.rcombo_box_get_text combo_box in
  Raven_common.Helpers.text_of_opt result

let rlist_view_get_item_text list_view index =
  let result = Raw.rlist_view_get_item_text list_view index in
  Raven_common.Helpers.text_of_opt result

let rtree_view_add_item ~tree_view ~parent_item text =
  Raw.rtree_view_add_item tree_view parent_item text

let rtree_item_get_text item =
  let result = Raw.rtree_item_get_text item in
  Raven_common.Helpers.text_of_opt result

let rtree_view_set_selected_item ~tree_view ~item =
  Raw.rtree_view_set_selected_item tree_view item

let rtree_item_set_icon ~item ~texture ~u0 ~v0 ~u1 ~v1 =
  Raw.rtree_item_set_icon item texture u0 v0 u1 v1

let rtree_item_set_text_color item ~r ~g ~b ~a =
  Raw.rtree_item_set_text_color item r g b a

let rtree_view_scroll_to_item ~tree_view ~item =
  Raw.rtree_view_scroll_to_item tree_view item

let rtree_view_get_item_at tree_view ~local_x ~local_y =
  Raw.rtree_view_get_item_at tree_view local_x local_y

let rtree_view_set_drop_highlight ~tree_view ~item whole_tree =
  Raw.rtree_view_set_drop_highlight tree_view item whole_tree

let rmenu_set_title_color menu ~r ~g ~b ~a =
  Raw.rmenu_set_title_color menu r g b a

let rmenu_item_get_text item =
  let result = Raw.rmenu_item_get_text item in
  Raven_common.Helpers.text_of_opt result

let rmenu_item_set_shortcut item ~key ~modifiers =
  Raw.rmenu_item_set_shortcut item key modifiers

let rmenu_item_set_icon ~item ~texture ~u0 ~v0 ~u1 ~v1 tint =
  Raw.rmenu_item_set_icon item texture u0 v0 u1 v1 tint

let rmenu_open ~menu ~window ~x ~y =
  Raw.rmenu_open menu window x y

let rtile_view_set_tile_size tile_view ~width ~height ~icon_size =
  Raw.rtile_view_set_tile_size tile_view width height icon_size

let rtile_view_get_section_at tile_view ~local_x ~local_y =
  Raw.rtile_view_get_section_at tile_view local_x local_y

let rtile_view_get_item_at tile_view ~local_x ~local_y =
  Raw.rtile_view_get_item_at tile_view local_x local_y

let rtable_get_column_header table column =
  let result = Raw.rtable_get_column_header table column in
  Raven_common.Helpers.text_of_opt result

let rtable_set_cell table ~row ~column text =
  Raw.rtable_set_cell table row column text

let rtable_get_cell table ~row ~column =
  let result = Raw.rtable_get_cell table row column in
  Raven_common.Helpers.text_of_opt result

let rtable_set_cell_text_color table ~row ~column ~r ~g ~b ~a =
  Raw.rtable_set_cell_text_color table row column r g b a

let rtable_select_range table ~first ~last selected =
  Raw.rtable_select_range table first last selected

let rtable_get_selection_range table index =
  let first_out = allocate int (0) in
  let last_out = allocate int (0) in
  let result = Raw.rtable_get_selection_range table index first_out last_out in
  (result, !@first_out, !@last_out)

let rtable_edit_cell table ~row ~column =
  Raw.rtable_edit_cell table row column

let rtable_set_column_kind table ~column ~kind =
  Raw.rtable_set_column_kind table column kind

let rtable_is_cell_checked table ~row ~column =
  Raw.rtable_is_cell_checked table row column

let rtable_set_cell_checked table ~row ~column checked =
  Raw.rtable_set_cell_checked table row column checked

let rtree_table_insert_node tree_table ~parent ~index cells =
  Raw.rtree_table_insert_node tree_table parent index cells

let rtree_table_move_node tree_table ~node ~parent ~index =
  Raw.rtree_table_move_node tree_table node parent index

let rtree_table_get_child tree_table ~node ~index =
  Raw.rtree_table_get_child tree_table node index

let rtree_table_set_node_cell tree_table ~node ~column text =
  Raw.rtree_table_set_node_cell tree_table node column text

let rtree_table_get_node_cell tree_table ~node ~column =
  let result = Raw.rtree_table_get_node_cell tree_table node column in
  Raven_common.Helpers.text_of_opt result

let rdate_picker_set_date date_picker ~year ~month ~day =
  Raw.rdate_picker_set_date date_picker year month day

let rdate_picker_get_date date_picker =
  let year_out = allocate int (0) in
  let month_out = allocate int (0) in
  let day_out = allocate int (0) in
  Raw.rdate_picker_get_date date_picker year_out month_out day_out;
  (!@year_out, !@month_out, !@day_out)

let rdate_picker_set_range date_picker ~min_year ~min_month ~min_day ~max_year ~max_month ~max_day =
  Raw.rdate_picker_set_range date_picker min_year min_month min_day max_year max_month max_day

let rdate_picker_get_text date_picker =
  let result = Raw.rdate_picker_get_text date_picker in
  Raven_common.Helpers.text_of_opt result

let rdate_picker_get_time_zone date_picker =
  let result = Raw.rdate_picker_get_time_zone date_picker in
  Raven_common.Helpers.text_of_opt result

let rdate_picker_set_selection date_picker ~start_year ~start_month ~start_day ~end_year ~end_month ~end_day =
  Raw.rdate_picker_set_selection date_picker start_year start_month start_day end_year end_month end_day

let rdate_picker_get_selection date_picker =
  let start_year_out = allocate int (0) in
  let start_month_out = allocate int (0) in
  let start_day_out = allocate int (0) in
  let end_year_out = allocate int (0) in
  let end_month_out = allocate int (0) in
  let end_day_out = allocate int (0) in
  let result = Raw.rdate_picker_get_selection date_picker start_year_out start_month_out start_day_out end_year_out end_month_out end_day_out in
  (result, !@start_year_out, !@start_month_out, !@start_day_out, !@end_year_out, !@end_month_out, !@end_day_out)

let rdate_picker_get_selection_instants date_picker =
  let start_utc_out = allocate double (0.0) in
  let end_utc_out = allocate double (0.0) in
  let result = Raw.rdate_picker_get_selection_instants date_picker start_utc_out end_utc_out in
  (result, !@start_utc_out, !@end_utc_out)

let rdate_picker_set_selection_limits date_picker ~min_days ~max_days =
  Raw.rdate_picker_set_selection_limits date_picker min_days max_days

let rdate_picker_add_preset date_picker label ~start_year ~start_month ~start_day ~end_year ~end_month ~end_day =
  Raw.rdate_picker_add_preset date_picker label start_year start_month start_day end_year end_month end_day

let rtime_picker_set_time time_picker ~hour ~minute ~second =
  Raw.rtime_picker_set_time time_picker hour minute second

let rtime_picker_get_time time_picker =
  let hour_out = allocate int (0) in
  let minute_out = allocate int (0) in
  let second_out = allocate int (0) in
  Raw.rtime_picker_get_time time_picker hour_out minute_out second_out;
  (!@hour_out, !@minute_out, !@second_out)

let rtime_picker_get_text time_picker =
  let result = Raw.rtime_picker_get_text time_picker in
  Raven_common.Helpers.text_of_opt result

let rtime_picker_get_time_zone time_picker =
  let result = Raw.rtime_picker_get_time_zone time_picker in
  Raven_common.Helpers.text_of_opt result

let rtime_picker_set_date time_picker ~year ~month ~day =
  Raw.rtime_picker_set_date time_picker year month day

let rtime_picker_get_date time_picker =
  let year_out = allocate int (0) in
  let month_out = allocate int (0) in
  let day_out = allocate int (0) in
  Raw.rtime_picker_get_date time_picker year_out month_out day_out;
  (!@year_out, !@month_out, !@day_out)

let rtoast_get_text toast =
  let result = Raw.rtoast_get_text toast in
  Raven_common.Helpers.text_of_opt result

let rbreadcrumb_get_item_text breadcrumb index =
  let result = Raw.rbreadcrumb_get_item_text breadcrumb index in
  Raven_common.Helpers.text_of_opt result

let rplot_get_title plot =
  let result = Raw.rplot_get_title plot in
  Raven_common.Helpers.text_of_opt result

let rplot_get_series_name plot series =
  let result = Raw.rplot_get_series_name plot series in
  Raven_common.Helpers.text_of_opt result

let rplot_set_series_data plot series ~x ~y count =
  Raw.rplot_set_series_data plot series x y count

let rplot_append_series_data plot series ~x ~y count =
  Raw.rplot_append_series_data plot series x y count

let rplot_add_point plot series ~x ~y =
  Raw.rplot_add_point plot series x y

let rplot_get_point plot ~series ~index =
  let x_out = allocate double (0.0) in
  let y_out = allocate double (0.0) in
  let result = Raw.rplot_get_point plot series index x_out y_out in
  (result, !@x_out, !@y_out)

let rplot_set_series_max_points plot ~series ~max =
  Raw.rplot_set_series_max_points plot series max

let rplot_set_series_color plot series ~r ~g ~b ~a =
  Raw.rplot_set_series_color plot series r g b a

let rplot_set_series_line plot ~series ~line width =
  Raw.rplot_set_series_line plot series line width

let rplot_set_series_marker plot ~series ~marker size =
  Raw.rplot_set_series_marker plot series marker size

let rplot_set_series_step plot ~series ~step =
  Raw.rplot_set_series_step plot series step

let rplot_set_series_axes plot ~series ~x_axis ~y_axis =
  Raw.rplot_set_series_axes plot series x_axis y_axis

let rplot_get_axis_label plot axis =
  let result = Raw.rplot_get_axis_label plot axis in
  Raven_common.Helpers.text_of_opt result

let rplot_set_axis_scale plot ~axis ~scale =
  Raw.rplot_set_axis_scale plot axis scale

let rplot_set_axis_range plot axis ~min ~max =
  Raw.rplot_set_axis_range plot axis min max

let rplot_get_axis_range plot axis =
  let min_out = allocate double (0.0) in
  let max_out = allocate double (0.0) in
  Raw.rplot_get_axis_range plot axis min_out max_out;
  (!@min_out, !@max_out)

let rplot_set_axis_visible plot ~axis ~visible =
  Raw.rplot_set_axis_visible plot axis visible

let rplot_get_mouse_position plot =
  let x_out = allocate double (0.0) in
  let y_out = allocate double (0.0) in
  let result = Raw.rplot_get_mouse_position plot x_out y_out in
  (result, !@x_out, !@y_out)

let rplot_data_to_point plot ~x ~y =
  let point_x_out = allocate float (0.0) in
  let point_y_out = allocate float (0.0) in
  Raw.rplot_data_to_point plot x y point_x_out point_y_out;
  (!@point_x_out, !@point_y_out)

let rplot_point_to_data plot ~point_x ~point_y =
  let x_out = allocate double (0.0) in
  let y_out = allocate double (0.0) in
  Raw.rplot_point_to_data plot point_x point_y x_out y_out;
  (!@x_out, !@y_out)

let rplot_set_drag_line_color plot line ~r ~g ~b ~a =
  Raw.rplot_set_drag_line_color plot line r g b a

let rchart_get_title chart =
  let result = Raw.rchart_get_title chart in
  Raven_common.Helpers.text_of_opt result

let rchart_set_color chart ~r ~g ~b ~a =
  Raw.rchart_set_color chart r g b a

let rchart_get_slice_label chart slice =
  let result = Raw.rchart_get_slice_label chart slice in
  Raven_common.Helpers.text_of_opt result

let rchart_set_slice_color chart slice ~r ~g ~b ~a =
  Raw.rchart_set_slice_color chart slice r g b a

let rchart_set_center_text chart ~text ~caption =
  Raw.rchart_set_center_text chart text caption

let rchart_set_range chart ~min ~max =
  Raw.rchart_set_range chart min max

let rchart_get_range chart =
  let min_out = allocate double (0.0) in
  let max_out = allocate double (0.0) in
  Raw.rchart_get_range chart min_out max_out;
  (!@min_out, !@max_out)

let rchart_add_band chart ~from ~to_ ~r ~g ~b ~a =
  Raw.rchart_add_band chart from to_ r g b a

let rchart_set_grid chart ~rows ~columns values =
  Raw.rchart_set_grid chart rows columns values

let rchart_set_cell chart ~row ~column value =
  Raw.rchart_set_cell chart row column value

let rchart_get_cell chart ~row ~column =
  Raw.rchart_get_cell chart row column

let rchart_get_row_label chart row =
  let result = Raw.rchart_get_row_label chart row in
  Raven_common.Helpers.text_of_opt result

let rchart_get_column_label chart column =
  let result = Raw.rchart_get_column_label chart column in
  Raven_common.Helpers.text_of_opt result

let rchart_set_color_scale chart ~low_r ~low_g ~low_b ~low_a ~high_r ~high_g ~high_b ~high_a =
  Raw.rchart_set_color_scale chart low_r low_g low_b low_a high_r high_g high_b high_a

let rpdf_view_load_memory view data password =
  Raw.rpdf_view_load_memory view data (Unsigned.Size_t.of_int (String.length data)) password

let rpdf_view_get_page_size view page =
  let width_out = allocate float (0.0) in
  let height_out = allocate float (0.0) in
  Raw.rpdf_view_get_page_size view page width_out height_out;
  (!@width_out, !@height_out)

let rpdf_view_get_title view =
  let result = Raw.rpdf_view_get_title view in
  Raven_common.Helpers.text_of_opt result

let rpdf_view_get_page_text view page =
  let result = Raw.rpdf_view_get_page_text view page in
  Raven_common.Helpers.text_of_opt result

let rmap_view_set_center map ~latitude ~longitude =
  Raw.rmap_view_set_center map latitude longitude

let rmap_view_get_center map =
  let latitude_out = allocate double (0.0) in
  let longitude_out = allocate double (0.0) in
  Raw.rmap_view_get_center map latitude_out longitude_out;
  (!@latitude_out, !@longitude_out)

let rmap_view_set_zoom_range map ~min_zoom ~max_zoom =
  Raw.rmap_view_set_zoom_range map min_zoom max_zoom

let rmap_view_get_zoom_range map =
  let min_zoom_out = allocate double (0.0) in
  let max_zoom_out = allocate double (0.0) in
  Raw.rmap_view_get_zoom_range map min_zoom_out max_zoom_out;
  (!@min_zoom_out, !@max_zoom_out)

let rmap_view_animate_to map ~latitude ~longitude ~zoom =
  Raw.rmap_view_animate_to map latitude longitude zoom

let rmap_view_screen_to_latlon map ~x ~y =
  let latitude_out = allocate double (0.0) in
  let longitude_out = allocate double (0.0) in
  Raw.rmap_view_screen_to_latlon map x y latitude_out longitude_out;
  (!@latitude_out, !@longitude_out)

let rmap_view_latlon_to_screen map ~latitude ~longitude =
  let x_out = allocate float (0.0) in
  let y_out = allocate float (0.0) in
  Raw.rmap_view_latlon_to_screen map latitude longitude x_out y_out;
  (!@x_out, !@y_out)

let rmap_view_set_tile map ~z ~x ~y rgba ~width ~height =
  Raw.rmap_view_set_tile map z x y rgba width height

let rmap_view_set_tile_data map ~z ~x ~y data =
  Raw.rmap_view_set_tile_data map z x y data (Unsigned.Size_t.of_int (String.length data))

let rmap_view_set_tile_failed map ~z ~x ~y =
  Raw.rmap_view_set_tile_failed map z x y

let rmap_view_get_tile_path map =
  let result = Raw.rmap_view_get_tile_path map in
  Raven_common.Helpers.text_of_opt result

let rmap_view_get_tile_state map ~z ~x ~y =
  Raw.rmap_view_get_tile_state map z x y

let rmap_view_add_marker map ~latitude ~longitude label =
  Raw.rmap_view_add_marker map latitude longitude label

let rmap_view_set_marker_position map marker ~latitude ~longitude =
  Raw.rmap_view_set_marker_position map marker latitude longitude

let rmap_view_set_marker_color map marker ~r ~g ~b ~a =
  Raw.rmap_view_set_marker_color map marker r g b a

let rmap_view_get_attribution map =
  let result = Raw.rmap_view_get_attribution map in
  Raven_common.Helpers.text_of_opt result

let rsystem_web_view_get_url view =
  let result = Raw.rsystem_web_view_get_url view in
  Raven_common.Helpers.text_of_opt result

let rsystem_web_view_get_title view =
  let result = Raw.rsystem_web_view_get_title view in
  Raven_common.Helpers.text_of_opt result

let rsystem_web_view_get_error view =
  let result = Raw.rsystem_web_view_get_error view in
  Raven_common.Helpers.text_of_opt result

let rmedia_get_backend_name () =
  let result = Raw.rmedia_get_backend_name () in
  Raven_common.Helpers.text_of_opt result

let rmedia_player_get_source player =
  let result = Raw.rmedia_player_get_source player in
  Raven_common.Helpers.text_of_opt result

let rmedia_player_get_video_size player =
  let width_out = allocate int (0) in
  let height_out = allocate int (0) in
  let result = Raw.rmedia_player_get_video_size player width_out height_out in
  (result, !@width_out, !@height_out)

let rmedia_player_get_error player =
  let result = Raw.rmedia_player_get_error player in
  Raven_common.Helpers.text_of_opt result

let rpdf_document_add_page document ~width ~height =
  Raw.rpdf_document_add_page document width height

let rpdf_document_set_fill_color document ~r ~g ~b ~a =
  Raw.rpdf_document_set_fill_color document r g b a

let rpdf_document_set_stroke_color document ~r ~g ~b ~a =
  Raw.rpdf_document_set_stroke_color document r g b a

let rpdf_document_draw_rect document ~x ~y ~width ~height ~radius paint =
  Raw.rpdf_document_draw_rect document x y width height radius paint

let rpdf_document_draw_ellipse document ~x ~y ~width ~height paint =
  Raw.rpdf_document_draw_ellipse document x y width height paint

let rpdf_document_draw_line document ~x1 ~y1 ~x2 ~y2 =
  Raw.rpdf_document_draw_line document x1 y1 x2 y2

let rpdf_document_add_font document data =
  Raw.rpdf_document_add_font document data (Unsigned.Size_t.of_int (String.length data))

let rpdf_document_draw_text document ~x ~y text =
  Raw.rpdf_document_draw_text document x y text

let rpdf_document_draw_paragraph document ~x ~y ~width text align =
  Raw.rpdf_document_draw_paragraph document x y width text align

let rpdf_document_draw_image document ~x ~y ~width ~height rgba ~pixels_width ~pixels_height =
  Raw.rpdf_document_draw_image document x y width height rgba pixels_width pixels_height

let rpdf_document_draw_window ~document ~window ~x ~y ~width ~height =
  Raw.rpdf_document_draw_window document window x y width height

let rpdf_document_save_memory document =
  let size_out = allocate size_t (Unsigned.Size_t.of_int 0) in
  let result = Raw.rpdf_document_save_memory document size_out in
  (result, !@size_out)

let rpdf_print desc data =
  Raw.rpdf_print desc data (Unsigned.Size_t.of_int (String.length data))
