(* Generated from the C headers by tools/bindgen (Raven 0.3): do not edit. *)
[@@@warning "-33"]

open Ctypes
open Raven_common.Types

(* The C calls, with the C shape: the public values below wrap them. *)
module Raw = struct
  let rtext_editor_create = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtext_editor_create" (string_opt @-> returning (rid))
  let rtext_editor_set_text = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtext_editor_set_text" (rid @-> string @-> returning (void))
  let rtext_editor_get_text = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtext_editor_get_text" (rid @-> returning (string_opt))
  let rtext_editor_get_length = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtext_editor_get_length" (rid @-> returning (int))
  let rtext_editor_get_line_count = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtext_editor_get_line_count" (rid @-> returning (int))
  let rtext_editor_get_line = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtext_editor_get_line" (rid @-> int @-> returning (string_opt))
  let rtext_editor_insert_text = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtext_editor_insert_text" (rid @-> string @-> returning (void))
  let rtext_editor_set_cursor = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtext_editor_set_cursor" (rid @-> int @-> int @-> returning (void))
  let rtext_editor_get_cursor = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtext_editor_get_cursor" (rid @-> ptr int @-> ptr int @-> returning (void))
  let rtext_editor_select = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtext_editor_select" (rid @-> int @-> int @-> int @-> int @-> returning (void))
  let rtext_editor_select_all = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtext_editor_select_all" (rid @-> returning (void))
  let rtext_editor_get_selection = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtext_editor_get_selection" (rid @-> ptr int @-> ptr int @-> ptr int @-> ptr int @-> returning (Raven_common.Helpers.bool_typ))
  let rtext_editor_get_selected_text = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtext_editor_get_selected_text" (rid @-> returning (string_opt))
  let rtext_editor_scroll_to_line = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtext_editor_scroll_to_line" (rid @-> int @-> returning (void))
  let rtext_editor_add_cursor = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtext_editor_add_cursor" (rid @-> int @-> int @-> returning (void))
  let rtext_editor_add_selection = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtext_editor_add_selection" (rid @-> int @-> int @-> int @-> int @-> returning (void))
  let rtext_editor_get_cursor_count = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtext_editor_get_cursor_count" (rid @-> returning (int))
  let rtext_editor_get_cursor_at = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtext_editor_get_cursor_at" (rid @-> int @-> ptr int @-> ptr int @-> ptr int @-> ptr int @-> returning (Raven_common.Helpers.bool_typ))
  let rtext_editor_get_main_cursor = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtext_editor_get_main_cursor" (rid @-> returning (int))
  let rtext_editor_clear_cursors = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtext_editor_clear_cursors" (rid @-> returning (void))
  let rtext_editor_add_next_occurrence = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtext_editor_add_next_occurrence" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rtext_editor_select_all_occurrences = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtext_editor_select_all_occurrences" (rid @-> returning (int))
  let rtext_editor_fold = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtext_editor_fold" (rid @-> int @-> returning (Raven_common.Helpers.bool_typ))
  let rtext_editor_unfold = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtext_editor_unfold" (rid @-> int @-> returning (Raven_common.Helpers.bool_typ))
  let rtext_editor_fold_all = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtext_editor_fold_all" (rid @-> returning (void))
  let rtext_editor_unfold_all = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtext_editor_unfold_all" (rid @-> returning (void))
  let rtext_editor_is_folded = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtext_editor_is_folded" (rid @-> int @-> returning (Raven_common.Helpers.bool_typ))
  let rtext_editor_is_line_hidden = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtext_editor_is_line_hidden" (rid @-> int @-> returning (Raven_common.Helpers.bool_typ))
  let rtext_editor_get_fold_end = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtext_editor_get_fold_end" (rid @-> int @-> returning (int))
  let rtext_editor_set_folding = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtext_editor_set_folding" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rtext_editor_get_folding = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtext_editor_get_folding" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rtext_editor_undo = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtext_editor_undo" (rid @-> returning (void))
  let rtext_editor_redo = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtext_editor_redo" (rid @-> returning (void))
  let rtext_editor_can_undo = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtext_editor_can_undo" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rtext_editor_can_redo = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtext_editor_can_redo" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rtext_editor_set_read_only = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtext_editor_set_read_only" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rtext_editor_set_word_wrap = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtext_editor_set_word_wrap" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rtext_editor_set_line_numbers = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtext_editor_set_line_numbers" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rtext_editor_set_tab_size = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtext_editor_set_tab_size" (rid @-> int @-> returning (void))
  let rtext_editor_set_tab_inserts_spaces = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtext_editor_set_tab_inserts_spaces" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rtext_editor_set_syntax = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtext_editor_set_syntax" (rid @-> int @-> returning (void))
  let rtext_editor_set_font = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtext_editor_set_font" (rid @-> rid @-> float @-> returning (void))
  let rtext_editor_set_placeholder = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtext_editor_set_placeholder" (rid @-> string @-> returning (void))
  let rtext_editor_set_zoom = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtext_editor_set_zoom" (rid @-> float @-> returning (void))
  let rtext_editor_get_zoom = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtext_editor_get_zoom" (rid @-> returning (float))
  let rtext_editor_set_zoomable = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtext_editor_set_zoomable" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rtext_editor_set_zoom_callback = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtext_editor_set_zoom_callback" (rid @-> r_text_editor_zoom_callback @-> ptr void @-> returning (void))
  let rlanguage_register = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rlanguage_register" (ptr r_language_desc @-> returning (Raven_common.Helpers.bool_typ))
  let rlanguage_get = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rlanguage_get" (string @-> ptr r_language_desc @-> returning (Raven_common.Helpers.bool_typ))
  let rlanguage_get_count = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rlanguage_get_count" (void @-> returning (int))
  let rlanguage_get_name = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rlanguage_get_name" (int @-> returning (string_opt))
  let rlanguage_for_file = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rlanguage_for_file" (string @-> returning (string_opt))
  let rtext_editor_set_language = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtext_editor_set_language" (rid @-> string_opt @-> returning (void))
  let rtext_editor_get_language = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtext_editor_get_language" (rid @-> returning (string_opt))
  let rtext_editor_set_markdown = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtext_editor_set_markdown" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rtext_editor_get_markdown = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtext_editor_get_markdown" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rtext_editor_set_spell_check = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtext_editor_set_spell_check" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rtext_editor_get_spell_check = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtext_editor_get_spell_check" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rtext_editor_set_spell_language = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtext_editor_set_spell_language" (rid @-> string_opt @-> returning (void))
  let rtext_editor_get_token = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtext_editor_get_token" (rid @-> int @-> int @-> returning (int))
  let rtext_editor_set_completion = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtext_editor_set_completion" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rtext_editor_show_completions = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtext_editor_show_completions" (rid @-> returning (void))
  let rtext_editor_is_completing = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtext_editor_is_completing" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rtext_editor_set_completion_callback = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtext_editor_set_completion_callback" (rid @-> r_completion_callback @-> ptr void @-> returning (void))
  let rtext_editor_add_completion = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtext_editor_add_completion" (rid @-> string @-> string_opt @-> returning (void))
  let rtext_editor_add_completion_insert = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtext_editor_add_completion_insert" (rid @-> string @-> string_opt @-> string_opt @-> returning (void))
  let rtext_editor_set_completion_words = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtext_editor_set_completion_words" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rtext_editor_set_auto_pairs = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtext_editor_set_auto_pairs" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rtext_editor_add_marker = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtext_editor_add_marker" (rid @-> int @-> int @-> int @-> int @-> string @-> returning (void))
  let rtext_editor_clear_markers = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtext_editor_clear_markers" (rid @-> returning (void))
  let rtext_editor_get_marker_count = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtext_editor_get_marker_count" (rid @-> returning (int))
  let rtext_editor_set_hover_callback = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtext_editor_set_hover_callback" (rid @-> r_text_editor_hover_callback @-> ptr void @-> returning (void))
  let rtext_editor_set_search = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtext_editor_set_search" (rid @-> string_opt @-> Raven_common.Helpers.bits_typ @-> returning (void))
  let rtext_editor_get_search = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtext_editor_get_search" (rid @-> returning (string_opt))
  let rtext_editor_get_search_flags = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtext_editor_get_search_flags" (rid @-> returning (Raven_common.Helpers.bits_typ))
  let rtext_editor_get_search_error = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtext_editor_get_search_error" (rid @-> returning (string_opt))
  let rtext_editor_find_next = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtext_editor_find_next" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rtext_editor_find_previous = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtext_editor_find_previous" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rtext_editor_get_match_count = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtext_editor_get_match_count" (rid @-> returning (int))
  let rtext_editor_get_match_index = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtext_editor_get_match_index" (rid @-> returning (int))
  let rtext_editor_get_match = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtext_editor_get_match" (rid @-> int @-> ptr int @-> ptr int @-> ptr int @-> returning (Raven_common.Helpers.bool_typ))
  let rtext_editor_select_match = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtext_editor_select_match" (rid @-> int @-> returning (Raven_common.Helpers.bool_typ))
  let rtext_editor_replace = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtext_editor_replace" (rid @-> string @-> returning (Raven_common.Helpers.bool_typ))
  let rtext_editor_replace_all = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtext_editor_replace_all" (rid @-> string @-> returning (int))
  let rtext_editor_show_find = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtext_editor_show_find" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rtext_editor_hide_find = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtext_editor_hide_find" (rid @-> returning (void))
  let rtext_editor_is_find_shown = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtext_editor_is_find_shown" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rtext_editor_set_find_bar = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtext_editor_set_find_bar" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rtheme_set_token_color = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtheme_set_token_color" (int @-> float @-> float @-> float @-> float @-> returning (void))
  let rtheme_get_token_color = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtheme_get_token_color" (int @-> ptr float @-> ptr float @-> ptr float @-> ptr float @-> returning (void))
  let rtheme_clear_token_colors = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtheme_clear_token_colors" (void @-> returning (void))
  let rtext_editor_set_changed_callback = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtext_editor_set_changed_callback" (rid @-> r_text_editor_changed_callback @-> ptr void @-> returning (void))
  let rrich_text_editor_create = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rrich_text_editor_create" (void @-> returning (rid))
  let rrich_text_editor_set_markdown = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rrich_text_editor_set_markdown" (rid @-> string @-> returning (void))
  let rrich_text_editor_get_markdown = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rrich_text_editor_get_markdown" (rid @-> returning (string_opt))
  let rrich_text_editor_set_html = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rrich_text_editor_set_html" (rid @-> string @-> returning (void))
  let rrich_text_editor_get_html = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rrich_text_editor_get_html" (rid @-> returning (string_opt))
  let rrich_text_editor_set_text = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rrich_text_editor_set_text" (rid @-> string @-> returning (void))
  let rrich_text_editor_get_text = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rrich_text_editor_get_text" (rid @-> returning (string_opt))
  let rrich_text_editor_insert_text = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rrich_text_editor_insert_text" (rid @-> string @-> returning (void))
  let rrich_text_editor_insert_html = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rrich_text_editor_insert_html" (rid @-> string @-> returning (void))
  let rrich_text_editor_insert_markdown = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rrich_text_editor_insert_markdown" (rid @-> string @-> returning (void))
  let rrich_text_editor_get_paragraph_count = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rrich_text_editor_get_paragraph_count" (rid @-> returning (int))
  let rrich_text_editor_get_paragraph_text = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rrich_text_editor_get_paragraph_text" (rid @-> int @-> returning (string_opt))
  let rrich_text_editor_get_paragraph_block = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rrich_text_editor_get_paragraph_block" (rid @-> int @-> returning (int))
  let rrich_text_editor_get_paragraph_indent = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rrich_text_editor_get_paragraph_indent" (rid @-> int @-> returning (int))
  let rrich_text_editor_get_style_at = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rrich_text_editor_get_style_at" (rid @-> int @-> int @-> returning (Raven_common.Helpers.bits_typ))
  let rrich_text_editor_set_selection = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rrich_text_editor_set_selection" (rid @-> int @-> int @-> int @-> int @-> returning (void))
  let rrich_text_editor_get_selection = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rrich_text_editor_get_selection" (rid @-> ptr int @-> ptr int @-> ptr int @-> ptr int @-> returning (void))
  let rrich_text_editor_select_all = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rrich_text_editor_select_all" (rid @-> returning (void))
  let rrich_text_editor_get_selected_text = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rrich_text_editor_get_selected_text" (rid @-> returning (string_opt))
  let rrich_text_editor_set_style = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rrich_text_editor_set_style" (rid @-> Raven_common.Helpers.bits_typ @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rrich_text_editor_toggle_style = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rrich_text_editor_toggle_style" (rid @-> Raven_common.Helpers.bits_typ @-> returning (void))
  let rrich_text_editor_get_style = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rrich_text_editor_get_style" (rid @-> returning (Raven_common.Helpers.bits_typ))
  let rrich_text_editor_set_block = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rrich_text_editor_set_block" (rid @-> int @-> returning (void))
  let rrich_text_editor_get_block = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rrich_text_editor_get_block" (rid @-> returning (int))
  let rrich_text_editor_indent = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rrich_text_editor_indent" (rid @-> int @-> returning (void))
  let rrich_text_editor_set_link = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rrich_text_editor_set_link" (rid @-> string_opt @-> returning (void))
  let rrich_text_editor_get_link = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rrich_text_editor_get_link" (rid @-> returning (string_opt))
  let rrich_text_editor_edit_link = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rrich_text_editor_edit_link" (rid @-> returning (void))
  let rrich_text_editor_undo = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rrich_text_editor_undo" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rrich_text_editor_redo = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rrich_text_editor_redo" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rrich_text_editor_can_undo = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rrich_text_editor_can_undo" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rrich_text_editor_can_redo = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rrich_text_editor_can_redo" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rrich_text_editor_clear_history = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rrich_text_editor_clear_history" (rid @-> returning (void))
  let rrich_text_editor_set_read_only = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rrich_text_editor_set_read_only" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rrich_text_editor_is_read_only = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rrich_text_editor_is_read_only" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rrich_text_editor_set_placeholder = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rrich_text_editor_set_placeholder" (rid @-> string @-> returning (void))
  let rrich_text_editor_set_toolbar = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rrich_text_editor_set_toolbar" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rrich_text_editor_get_toolbar = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rrich_text_editor_get_toolbar" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rrich_text_editor_set_markdown_shortcuts = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rrich_text_editor_set_markdown_shortcuts" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rrich_text_editor_set_spell_check = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rrich_text_editor_set_spell_check" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rrich_text_editor_set_spell_language = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rrich_text_editor_set_spell_language" (rid @-> string @-> returning (void))
  let rrich_text_editor_set_font = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rrich_text_editor_set_font" (rid @-> rid @-> float @-> returning (void))
  let rrich_text_editor_scroll_to_caret = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rrich_text_editor_scroll_to_caret" (rid @-> returning (void))
  let rrich_text_editor_set_changed_callback = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rrich_text_editor_set_changed_callback" (rid @-> r_rich_text_changed_callback @-> ptr void @-> returning (void))
  let rrich_text_editor_set_selection_callback = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rrich_text_editor_set_selection_callback" (rid @-> r_rich_text_changed_callback @-> ptr void @-> returning (void))
  let rrich_text_editor_set_link_callback = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rrich_text_editor_set_link_callback" (rid @-> r_rich_text_link_callback @-> ptr void @-> returning (void))
end

include Raw

let rtext_editor_get_text editor =
  let result = Raw.rtext_editor_get_text editor in
  Raven_common.Helpers.text_of_opt result

let rtext_editor_set_cursor editor ~line ~column =
  Raw.rtext_editor_set_cursor editor line column

let rtext_editor_get_cursor editor =
  let line_out = allocate int (0) in
  let column_out = allocate int (0) in
  Raw.rtext_editor_get_cursor editor line_out column_out;
  (!@line_out, !@column_out)

let rtext_editor_select editor ~from_line ~from_column ~to_line ~to_column =
  Raw.rtext_editor_select editor from_line from_column to_line to_column

let rtext_editor_get_selection editor =
  let from_line_out = allocate int (0) in
  let from_column_out = allocate int (0) in
  let to_line_out = allocate int (0) in
  let to_column_out = allocate int (0) in
  let result = Raw.rtext_editor_get_selection editor from_line_out from_column_out to_line_out to_column_out in
  (result, !@from_line_out, !@from_column_out, !@to_line_out, !@to_column_out)

let rtext_editor_get_selected_text editor =
  let result = Raw.rtext_editor_get_selected_text editor in
  Raven_common.Helpers.text_of_opt result

let rtext_editor_add_cursor editor ~line ~column =
  Raw.rtext_editor_add_cursor editor line column

let rtext_editor_add_selection editor ~from_line ~from_column ~to_line ~to_column =
  Raw.rtext_editor_add_selection editor from_line from_column to_line to_column

let rtext_editor_get_cursor_at editor index =
  let line_out = allocate int (0) in
  let column_out = allocate int (0) in
  let anchor_line_out = allocate int (0) in
  let anchor_column_out = allocate int (0) in
  let result = Raw.rtext_editor_get_cursor_at editor index line_out column_out anchor_line_out anchor_column_out in
  (result, !@line_out, !@column_out, !@anchor_line_out, !@anchor_column_out)

let rtext_editor_set_font ~editor ~font size =
  Raw.rtext_editor_set_font editor font size

let rlanguage_get name =
  let desc_out = Raven_common.Helpers.make_zeroed Raven_common.Types.r_language_desc in
  let result = Raw.rlanguage_get name (addr desc_out) in
  (result, desc_out)

let rtext_editor_get_language editor =
  let result = Raw.rtext_editor_get_language editor in
  Raven_common.Helpers.text_of_opt result

let rtext_editor_get_token editor ~line ~column =
  Raw.rtext_editor_get_token editor line column

let rtext_editor_add_completion_insert editor text ~detail ~insert =
  Raw.rtext_editor_add_completion_insert editor text detail insert

let rtext_editor_add_marker editor ~line ~from_column ~to_column ~kind message =
  Raw.rtext_editor_add_marker editor line from_column to_column kind message

let rtext_editor_get_search editor =
  let result = Raw.rtext_editor_get_search editor in
  Raven_common.Helpers.text_of_opt result

let rtext_editor_get_search_error editor =
  let result = Raw.rtext_editor_get_search_error editor in
  Raven_common.Helpers.text_of_opt result

let rtext_editor_get_match editor index =
  let line_out = allocate int (0) in
  let from_column_out = allocate int (0) in
  let to_column_out = allocate int (0) in
  let result = Raw.rtext_editor_get_match editor index line_out from_column_out to_column_out in
  (result, !@line_out, !@from_column_out, !@to_column_out)

let rtheme_set_token_color token ~r ~g ~b ~a =
  Raw.rtheme_set_token_color token r g b a

let rtheme_get_token_color token =
  let r_out = allocate float (0.0) in
  let g_out = allocate float (0.0) in
  let b_out = allocate float (0.0) in
  let a_out = allocate float (0.0) in
  Raw.rtheme_get_token_color token r_out g_out b_out a_out;
  (!@r_out, !@g_out, !@b_out, !@a_out)

let rrich_text_editor_get_markdown editor =
  let result = Raw.rrich_text_editor_get_markdown editor in
  Raven_common.Helpers.text_of_opt result

let rrich_text_editor_get_html editor =
  let result = Raw.rrich_text_editor_get_html editor in
  Raven_common.Helpers.text_of_opt result

let rrich_text_editor_get_text editor =
  let result = Raw.rrich_text_editor_get_text editor in
  Raven_common.Helpers.text_of_opt result

let rrich_text_editor_get_paragraph_text editor paragraph =
  let result = Raw.rrich_text_editor_get_paragraph_text editor paragraph in
  Raven_common.Helpers.text_of_opt result

let rrich_text_editor_get_style_at editor ~paragraph ~offset =
  Raw.rrich_text_editor_get_style_at editor paragraph offset

let rrich_text_editor_set_selection editor ~anchor_paragraph ~anchor_offset ~caret_paragraph ~caret_offset =
  Raw.rrich_text_editor_set_selection editor anchor_paragraph anchor_offset caret_paragraph caret_offset

let rrich_text_editor_get_selection editor =
  let anchor_paragraph_out = allocate int (0) in
  let anchor_offset_out = allocate int (0) in
  let caret_paragraph_out = allocate int (0) in
  let caret_offset_out = allocate int (0) in
  Raw.rrich_text_editor_get_selection editor anchor_paragraph_out anchor_offset_out caret_paragraph_out caret_offset_out;
  (!@anchor_paragraph_out, !@anchor_offset_out, !@caret_paragraph_out, !@caret_offset_out)

let rrich_text_editor_get_selected_text editor =
  let result = Raw.rrich_text_editor_get_selected_text editor in
  Raven_common.Helpers.text_of_opt result

let rrich_text_editor_set_font ~editor ~font size =
  Raw.rrich_text_editor_set_font editor font size
