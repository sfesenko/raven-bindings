(* Generated from the C headers by tools/bindgen (Raven 0.3): do not edit. *)
[@@@warning "-33"]

open Ctypes
open Raven_common.Types

module Chunk1 (F : Ctypes.FOREIGN) = struct
  open F
  let rtext_editor_create = foreign "Rtext_editor_create" (string_opt @-> returning (rid))
  let rtext_editor_set_text = foreign "Rtext_editor_set_text" (rid @-> string @-> returning (void))
  let rtext_editor_get_text = foreign "Rtext_editor_get_text" (rid @-> returning (string_opt))
  let rtext_editor_get_length = foreign "Rtext_editor_get_length" (rid @-> returning (int))
  let rtext_editor_get_line_count = foreign "Rtext_editor_get_line_count" (rid @-> returning (int))
  let rtext_editor_get_line = foreign "Rtext_editor_get_line" (rid @-> int @-> returning (string_opt))
  let rtext_editor_insert_text = foreign "Rtext_editor_insert_text" (rid @-> string @-> returning (void))
  let rtext_editor_set_cursor = foreign "Rtext_editor_set_cursor" (rid @-> int @-> int @-> returning (void))
  let rtext_editor_get_cursor = foreign "Rtext_editor_get_cursor" (rid @-> ptr int @-> ptr int @-> returning (void))
  let rtext_editor_select = foreign "Rtext_editor_select" (rid @-> int @-> int @-> int @-> int @-> returning (void))
  let rtext_editor_select_all = foreign "Rtext_editor_select_all" (rid @-> returning (void))
  let rtext_editor_get_selection = foreign "Rtext_editor_get_selection" (rid @-> ptr int @-> ptr int @-> ptr int @-> ptr int @-> returning (Raven_common.Helpers.bool_typ))
  let rtext_editor_get_selected_text = foreign "Rtext_editor_get_selected_text" (rid @-> returning (string_opt))
  let rtext_editor_scroll_to_line = foreign "Rtext_editor_scroll_to_line" (rid @-> int @-> returning (void))
  let rtext_editor_add_cursor = foreign "Rtext_editor_add_cursor" (rid @-> int @-> int @-> returning (void))
  let rtext_editor_add_selection = foreign "Rtext_editor_add_selection" (rid @-> int @-> int @-> int @-> int @-> returning (void))
end

module Chunk2 (F : Ctypes.FOREIGN) = struct
  open F
  let rtext_editor_get_cursor_count = foreign "Rtext_editor_get_cursor_count" (rid @-> returning (int))
  let rtext_editor_get_cursor_at = foreign "Rtext_editor_get_cursor_at" (rid @-> int @-> ptr int @-> ptr int @-> ptr int @-> ptr int @-> returning (Raven_common.Helpers.bool_typ))
  let rtext_editor_get_main_cursor = foreign "Rtext_editor_get_main_cursor" (rid @-> returning (int))
  let rtext_editor_clear_cursors = foreign "Rtext_editor_clear_cursors" (rid @-> returning (void))
  let rtext_editor_add_next_occurrence = foreign "Rtext_editor_add_next_occurrence" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rtext_editor_select_all_occurrences = foreign "Rtext_editor_select_all_occurrences" (rid @-> returning (int))
  let rtext_editor_fold = foreign "Rtext_editor_fold" (rid @-> int @-> returning (Raven_common.Helpers.bool_typ))
  let rtext_editor_unfold = foreign "Rtext_editor_unfold" (rid @-> int @-> returning (Raven_common.Helpers.bool_typ))
  let rtext_editor_fold_all = foreign "Rtext_editor_fold_all" (rid @-> returning (void))
  let rtext_editor_unfold_all = foreign "Rtext_editor_unfold_all" (rid @-> returning (void))
  let rtext_editor_is_folded = foreign "Rtext_editor_is_folded" (rid @-> int @-> returning (Raven_common.Helpers.bool_typ))
  let rtext_editor_is_line_hidden = foreign "Rtext_editor_is_line_hidden" (rid @-> int @-> returning (Raven_common.Helpers.bool_typ))
  let rtext_editor_get_fold_end = foreign "Rtext_editor_get_fold_end" (rid @-> int @-> returning (int))
  let rtext_editor_set_folding = foreign "Rtext_editor_set_folding" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rtext_editor_get_folding = foreign "Rtext_editor_get_folding" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rtext_editor_undo = foreign "Rtext_editor_undo" (rid @-> returning (void))
end

module Chunk3 (F : Ctypes.FOREIGN) = struct
  open F
  let rtext_editor_redo = foreign "Rtext_editor_redo" (rid @-> returning (void))
  let rtext_editor_can_undo = foreign "Rtext_editor_can_undo" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rtext_editor_can_redo = foreign "Rtext_editor_can_redo" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rtext_editor_set_read_only = foreign "Rtext_editor_set_read_only" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rtext_editor_set_word_wrap = foreign "Rtext_editor_set_word_wrap" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rtext_editor_set_line_numbers = foreign "Rtext_editor_set_line_numbers" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rtext_editor_set_tab_size = foreign "Rtext_editor_set_tab_size" (rid @-> int @-> returning (void))
  let rtext_editor_set_tab_inserts_spaces = foreign "Rtext_editor_set_tab_inserts_spaces" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rtext_editor_set_syntax = foreign "Rtext_editor_set_syntax" (rid @-> int @-> returning (void))
  let rtext_editor_set_font = foreign "Rtext_editor_set_font" (rid @-> rid @-> float @-> returning (void))
  let rtext_editor_set_placeholder = foreign "Rtext_editor_set_placeholder" (rid @-> string @-> returning (void))
  let rtext_editor_set_zoom = foreign "Rtext_editor_set_zoom" (rid @-> float @-> returning (void))
  let rtext_editor_get_zoom = foreign "Rtext_editor_get_zoom" (rid @-> returning (float))
  let rtext_editor_set_zoomable = foreign "Rtext_editor_set_zoomable" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rtext_editor_set_zoom_callback = foreign "Rtext_editor_set_zoom_callback" (rid @-> r_text_editor_zoom_callback @-> ptr void @-> returning (void))
  let rlanguage_register = foreign "Rlanguage_register" (ptr r_language_desc @-> returning (Raven_common.Helpers.bool_typ))
end

module Chunk4 (F : Ctypes.FOREIGN) = struct
  open F
  let rlanguage_get = foreign "Rlanguage_get" (string @-> ptr r_language_desc @-> returning (Raven_common.Helpers.bool_typ))
  let rlanguage_get_count = foreign "Rlanguage_get_count" (void @-> returning (int))
  let rlanguage_get_name = foreign "Rlanguage_get_name" (int @-> returning (string_opt))
  let rlanguage_for_file = foreign "Rlanguage_for_file" (string @-> returning (string_opt))
  let rtext_editor_set_language = foreign "Rtext_editor_set_language" (rid @-> string_opt @-> returning (void))
  let rtext_editor_get_language = foreign "Rtext_editor_get_language" (rid @-> returning (string_opt))
  let rtext_editor_set_markdown = foreign "Rtext_editor_set_markdown" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rtext_editor_get_markdown = foreign "Rtext_editor_get_markdown" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rtext_editor_set_spell_check = foreign "Rtext_editor_set_spell_check" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rtext_editor_get_spell_check = foreign "Rtext_editor_get_spell_check" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rtext_editor_set_spell_language = foreign "Rtext_editor_set_spell_language" (rid @-> string_opt @-> returning (void))
  let rtext_editor_get_token = foreign "Rtext_editor_get_token" (rid @-> int @-> int @-> returning (int))
  let rtext_editor_set_completion = foreign "Rtext_editor_set_completion" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rtext_editor_show_completions = foreign "Rtext_editor_show_completions" (rid @-> returning (void))
  let rtext_editor_is_completing = foreign "Rtext_editor_is_completing" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rtext_editor_set_completion_callback = foreign "Rtext_editor_set_completion_callback" (rid @-> r_completion_callback @-> ptr void @-> returning (void))
end

module Chunk5 (F : Ctypes.FOREIGN) = struct
  open F
  let rtext_editor_add_completion = foreign "Rtext_editor_add_completion" (rid @-> string @-> string_opt @-> returning (void))
  let rtext_editor_add_completion_insert = foreign "Rtext_editor_add_completion_insert" (rid @-> string @-> string_opt @-> string_opt @-> returning (void))
  let rtext_editor_set_completion_words = foreign "Rtext_editor_set_completion_words" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rtext_editor_set_auto_pairs = foreign "Rtext_editor_set_auto_pairs" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rtext_editor_add_marker = foreign "Rtext_editor_add_marker" (rid @-> int @-> int @-> int @-> int @-> string @-> returning (void))
  let rtext_editor_clear_markers = foreign "Rtext_editor_clear_markers" (rid @-> returning (void))
  let rtext_editor_get_marker_count = foreign "Rtext_editor_get_marker_count" (rid @-> returning (int))
  let rtext_editor_set_hover_callback = foreign "Rtext_editor_set_hover_callback" (rid @-> r_text_editor_hover_callback @-> ptr void @-> returning (void))
  let rtext_editor_set_search = foreign "Rtext_editor_set_search" (rid @-> string_opt @-> Raven_common.Helpers.bits_typ @-> returning (void))
  let rtext_editor_get_search = foreign "Rtext_editor_get_search" (rid @-> returning (string_opt))
  let rtext_editor_get_search_flags = foreign "Rtext_editor_get_search_flags" (rid @-> returning (Raven_common.Helpers.bits_typ))
  let rtext_editor_get_search_error = foreign "Rtext_editor_get_search_error" (rid @-> returning (string_opt))
  let rtext_editor_find_next = foreign "Rtext_editor_find_next" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rtext_editor_find_previous = foreign "Rtext_editor_find_previous" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rtext_editor_get_match_count = foreign "Rtext_editor_get_match_count" (rid @-> returning (int))
  let rtext_editor_get_match_index = foreign "Rtext_editor_get_match_index" (rid @-> returning (int))
end

module Chunk6 (F : Ctypes.FOREIGN) = struct
  open F
  let rtext_editor_get_match = foreign "Rtext_editor_get_match" (rid @-> int @-> ptr int @-> ptr int @-> ptr int @-> returning (Raven_common.Helpers.bool_typ))
  let rtext_editor_select_match = foreign "Rtext_editor_select_match" (rid @-> int @-> returning (Raven_common.Helpers.bool_typ))
  let rtext_editor_replace = foreign "Rtext_editor_replace" (rid @-> string @-> returning (Raven_common.Helpers.bool_typ))
  let rtext_editor_replace_all = foreign "Rtext_editor_replace_all" (rid @-> string @-> returning (int))
  let rtext_editor_show_find = foreign "Rtext_editor_show_find" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rtext_editor_hide_find = foreign "Rtext_editor_hide_find" (rid @-> returning (void))
  let rtext_editor_is_find_shown = foreign "Rtext_editor_is_find_shown" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rtext_editor_set_find_bar = foreign "Rtext_editor_set_find_bar" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rtheme_set_token_color = foreign "Rtheme_set_token_color" (int @-> float @-> float @-> float @-> float @-> returning (void))
  let rtheme_get_token_color = foreign "Rtheme_get_token_color" (int @-> ptr float @-> ptr float @-> ptr float @-> ptr float @-> returning (void))
  let rtheme_clear_token_colors = foreign "Rtheme_clear_token_colors" (void @-> returning (void))
  let rtext_editor_set_changed_callback = foreign "Rtext_editor_set_changed_callback" (rid @-> r_text_editor_changed_callback @-> ptr void @-> returning (void))
  let rrich_text_editor_create = foreign "Rrich_text_editor_create" (void @-> returning (rid))
  let rrich_text_editor_set_markdown = foreign "Rrich_text_editor_set_markdown" (rid @-> string @-> returning (void))
  let rrich_text_editor_get_markdown = foreign "Rrich_text_editor_get_markdown" (rid @-> returning (string_opt))
  let rrich_text_editor_set_html = foreign "Rrich_text_editor_set_html" (rid @-> string @-> returning (void))
end

module Chunk7 (F : Ctypes.FOREIGN) = struct
  open F
  let rrich_text_editor_get_html = foreign "Rrich_text_editor_get_html" (rid @-> returning (string_opt))
  let rrich_text_editor_set_text = foreign "Rrich_text_editor_set_text" (rid @-> string @-> returning (void))
  let rrich_text_editor_get_text = foreign "Rrich_text_editor_get_text" (rid @-> returning (string_opt))
  let rrich_text_editor_insert_text = foreign "Rrich_text_editor_insert_text" (rid @-> string @-> returning (void))
  let rrich_text_editor_insert_html = foreign "Rrich_text_editor_insert_html" (rid @-> string @-> returning (void))
  let rrich_text_editor_insert_markdown = foreign "Rrich_text_editor_insert_markdown" (rid @-> string @-> returning (void))
  let rrich_text_editor_get_paragraph_count = foreign "Rrich_text_editor_get_paragraph_count" (rid @-> returning (int))
  let rrich_text_editor_get_paragraph_text = foreign "Rrich_text_editor_get_paragraph_text" (rid @-> int @-> returning (string_opt))
  let rrich_text_editor_get_paragraph_block = foreign "Rrich_text_editor_get_paragraph_block" (rid @-> int @-> returning (int))
  let rrich_text_editor_get_paragraph_indent = foreign "Rrich_text_editor_get_paragraph_indent" (rid @-> int @-> returning (int))
  let rrich_text_editor_get_style_at = foreign "Rrich_text_editor_get_style_at" (rid @-> int @-> int @-> returning (Raven_common.Helpers.bits_typ))
  let rrich_text_editor_set_selection = foreign "Rrich_text_editor_set_selection" (rid @-> int @-> int @-> int @-> int @-> returning (void))
  let rrich_text_editor_get_selection = foreign "Rrich_text_editor_get_selection" (rid @-> ptr int @-> ptr int @-> ptr int @-> ptr int @-> returning (void))
  let rrich_text_editor_select_all = foreign "Rrich_text_editor_select_all" (rid @-> returning (void))
  let rrich_text_editor_get_selected_text = foreign "Rrich_text_editor_get_selected_text" (rid @-> returning (string_opt))
  let rrich_text_editor_set_style = foreign "Rrich_text_editor_set_style" (rid @-> Raven_common.Helpers.bits_typ @-> Raven_common.Helpers.bool_typ @-> returning (void))
end

module Chunk8 (F : Ctypes.FOREIGN) = struct
  open F
  let rrich_text_editor_toggle_style = foreign "Rrich_text_editor_toggle_style" (rid @-> Raven_common.Helpers.bits_typ @-> returning (void))
  let rrich_text_editor_get_style = foreign "Rrich_text_editor_get_style" (rid @-> returning (Raven_common.Helpers.bits_typ))
  let rrich_text_editor_set_block = foreign "Rrich_text_editor_set_block" (rid @-> int @-> returning (void))
  let rrich_text_editor_get_block = foreign "Rrich_text_editor_get_block" (rid @-> returning (int))
  let rrich_text_editor_indent = foreign "Rrich_text_editor_indent" (rid @-> int @-> returning (void))
  let rrich_text_editor_set_link = foreign "Rrich_text_editor_set_link" (rid @-> string_opt @-> returning (void))
  let rrich_text_editor_get_link = foreign "Rrich_text_editor_get_link" (rid @-> returning (string_opt))
  let rrich_text_editor_edit_link = foreign "Rrich_text_editor_edit_link" (rid @-> returning (void))
  let rrich_text_editor_undo = foreign "Rrich_text_editor_undo" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rrich_text_editor_redo = foreign "Rrich_text_editor_redo" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rrich_text_editor_can_undo = foreign "Rrich_text_editor_can_undo" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rrich_text_editor_can_redo = foreign "Rrich_text_editor_can_redo" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rrich_text_editor_clear_history = foreign "Rrich_text_editor_clear_history" (rid @-> returning (void))
  let rrich_text_editor_set_read_only = foreign "Rrich_text_editor_set_read_only" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rrich_text_editor_is_read_only = foreign "Rrich_text_editor_is_read_only" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rrich_text_editor_set_placeholder = foreign "Rrich_text_editor_set_placeholder" (rid @-> string @-> returning (void))
end

module Chunk9 (F : Ctypes.FOREIGN) = struct
  open F
  let rrich_text_editor_set_toolbar = foreign "Rrich_text_editor_set_toolbar" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rrich_text_editor_get_toolbar = foreign "Rrich_text_editor_get_toolbar" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rrich_text_editor_set_markdown_shortcuts = foreign "Rrich_text_editor_set_markdown_shortcuts" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rrich_text_editor_set_spell_check = foreign "Rrich_text_editor_set_spell_check" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rrich_text_editor_set_spell_language = foreign "Rrich_text_editor_set_spell_language" (rid @-> string @-> returning (void))
  let rrich_text_editor_set_font = foreign "Rrich_text_editor_set_font" (rid @-> rid @-> float @-> returning (void))
  let rrich_text_editor_scroll_to_caret = foreign "Rrich_text_editor_scroll_to_caret" (rid @-> returning (void))
  let rrich_text_editor_set_changed_callback = foreign "Rrich_text_editor_set_changed_callback" (rid @-> r_rich_text_changed_callback @-> ptr void @-> returning (void))
  let rrich_text_editor_set_selection_callback = foreign "Rrich_text_editor_set_selection_callback" (rid @-> r_rich_text_changed_callback @-> ptr void @-> returning (void))
  let rrich_text_editor_set_link_callback = foreign "Rrich_text_editor_set_link_callback" (rid @-> r_rich_text_link_callback @-> ptr void @-> returning (void))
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
end
