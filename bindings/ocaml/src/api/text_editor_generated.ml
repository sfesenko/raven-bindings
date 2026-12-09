(* Generated from the C headers by tools/bindgen (Raven 0.3): do not edit. *)


let create text =
  let rid = Raw_text_editor.rtext_editor_create (text) in
  if Internal.is_valid_rid rid then
    Ok (Internal.widget_of_rid rid)
  else Error (Error.last_or "Rtext_editor_create")

let set_text editor text =
  Raw_text_editor.rtext_editor_set_text (Internal.widget_to_rid editor) (text)

let get_text editor =
  Raw_text_editor.rtext_editor_get_text (Internal.widget_to_rid editor)

let get_length editor =
  Raw_text_editor.rtext_editor_get_length (Internal.widget_to_rid editor)

let get_line_count editor =
  Raw_text_editor.rtext_editor_get_line_count (Internal.widget_to_rid editor)

let get_line editor line =
  Raw_text_editor.rtext_editor_get_line (Internal.widget_to_rid editor) (line)

let insert_text editor text =
  Raw_text_editor.rtext_editor_insert_text (Internal.widget_to_rid editor) (text)

let set_cursor editor ~line ~column =
  Raw_text_editor.rtext_editor_set_cursor (Internal.widget_to_rid editor) ~line:(line) ~column:(column)

let get_cursor editor =
  Raw_text_editor.rtext_editor_get_cursor (Internal.widget_to_rid editor)

let select editor ~from_line ~from_column ~to_line ~to_column =
  Raw_text_editor.rtext_editor_select (Internal.widget_to_rid editor) ~from_line:(from_line) ~from_column:(from_column) ~to_line:(to_line) ~to_column:(to_column)

let select_all editor =
  Raw_text_editor.rtext_editor_select_all (Internal.widget_to_rid editor)

let get_selection editor =
  Raw_text_editor.rtext_editor_get_selection (Internal.widget_to_rid editor)

let get_selected_text editor =
  Raw_text_editor.rtext_editor_get_selected_text (Internal.widget_to_rid editor)

let scroll_to_line editor line =
  Raw_text_editor.rtext_editor_scroll_to_line (Internal.widget_to_rid editor) (line)

let add_cursor editor ~line ~column =
  Raw_text_editor.rtext_editor_add_cursor (Internal.widget_to_rid editor) ~line:(line) ~column:(column)

let add_selection editor ~from_line ~from_column ~to_line ~to_column =
  Raw_text_editor.rtext_editor_add_selection (Internal.widget_to_rid editor) ~from_line:(from_line) ~from_column:(from_column) ~to_line:(to_line) ~to_column:(to_column)

let get_cursor_count editor =
  Raw_text_editor.rtext_editor_get_cursor_count (Internal.widget_to_rid editor)

let get_cursor_at editor index =
  Raw_text_editor.rtext_editor_get_cursor_at (Internal.widget_to_rid editor) (index)

let get_main_cursor editor =
  Raw_text_editor.rtext_editor_get_main_cursor (Internal.widget_to_rid editor)

let clear_cursors editor =
  Raw_text_editor.rtext_editor_clear_cursors (Internal.widget_to_rid editor)

let add_next_occurrence editor =
  Raw_text_editor.rtext_editor_add_next_occurrence (Internal.widget_to_rid editor)

let select_all_occurrences editor =
  Raw_text_editor.rtext_editor_select_all_occurrences (Internal.widget_to_rid editor)

let fold editor line =
  Raw_text_editor.rtext_editor_fold (Internal.widget_to_rid editor) (line)

let unfold editor line =
  Raw_text_editor.rtext_editor_unfold (Internal.widget_to_rid editor) (line)

let fold_all editor =
  Raw_text_editor.rtext_editor_fold_all (Internal.widget_to_rid editor)

let unfold_all editor =
  Raw_text_editor.rtext_editor_unfold_all (Internal.widget_to_rid editor)

let is_folded editor line =
  Raw_text_editor.rtext_editor_is_folded (Internal.widget_to_rid editor) (line)

let is_line_hidden editor line =
  Raw_text_editor.rtext_editor_is_line_hidden (Internal.widget_to_rid editor) (line)

let get_fold_end editor line =
  Raw_text_editor.rtext_editor_get_fold_end (Internal.widget_to_rid editor) (line)

let set_folding editor enabled =
  Raw_text_editor.rtext_editor_set_folding (Internal.widget_to_rid editor) (enabled)

let get_folding editor =
  Raw_text_editor.rtext_editor_get_folding (Internal.widget_to_rid editor)

let undo editor =
  Raw_text_editor.rtext_editor_undo (Internal.widget_to_rid editor)

let redo editor =
  Raw_text_editor.rtext_editor_redo (Internal.widget_to_rid editor)

let can_undo editor =
  Raw_text_editor.rtext_editor_can_undo (Internal.widget_to_rid editor)

let can_redo editor =
  Raw_text_editor.rtext_editor_can_redo (Internal.widget_to_rid editor)

let set_read_only editor read_only =
  Raw_text_editor.rtext_editor_set_read_only (Internal.widget_to_rid editor) (read_only)

let set_word_wrap editor enabled =
  Raw_text_editor.rtext_editor_set_word_wrap (Internal.widget_to_rid editor) (enabled)

let set_line_numbers editor enabled =
  Raw_text_editor.rtext_editor_set_line_numbers (Internal.widget_to_rid editor) (enabled)

let set_tab_size editor spaces =
  Raw_text_editor.rtext_editor_set_tab_size (Internal.widget_to_rid editor) (spaces)

let set_tab_inserts_spaces editor enabled =
  Raw_text_editor.rtext_editor_set_tab_inserts_spaces (Internal.widget_to_rid editor) (enabled)

let set_syntax editor syntax =
  Raw_text_editor.rtext_editor_set_syntax (Internal.widget_to_rid editor) (Types.Syntax.to_int syntax)

let set_font ~editor ~font size =
  Raw_text_editor.rtext_editor_set_font ~editor:(Internal.widget_to_rid editor) ~font:((match font with None -> Raven_common.Types.r_invalid_id | Some value -> Internal.resource_to_rid value)) (size)

let set_placeholder editor text =
  Raw_text_editor.rtext_editor_set_placeholder (Internal.widget_to_rid editor) (text)

let set_zoom editor zoom =
  Raw_text_editor.rtext_editor_set_zoom (Internal.widget_to_rid editor) (zoom)

let get_zoom editor =
  Raw_text_editor.rtext_editor_get_zoom (Internal.widget_to_rid editor)

let set_zoomable editor zoomable =
  Raw_text_editor.rtext_editor_set_zoomable (Internal.widget_to_rid editor) (zoomable)

let language_get_count () =
  Raw_text_editor.rlanguage_get_count ()

let language_get_name index =
  Raw_text_editor.rlanguage_get_name (index)

let language_for_file path =
  Raw_text_editor.rlanguage_for_file (path)

let set_language editor name =
  Raw_text_editor.rtext_editor_set_language (Internal.widget_to_rid editor) (name)

let get_language editor =
  Raw_text_editor.rtext_editor_get_language (Internal.widget_to_rid editor)

let set_markdown editor enabled =
  Raw_text_editor.rtext_editor_set_markdown (Internal.widget_to_rid editor) (enabled)

let get_markdown editor =
  Raw_text_editor.rtext_editor_get_markdown (Internal.widget_to_rid editor)

let set_spell_check editor enabled =
  Raw_text_editor.rtext_editor_set_spell_check (Internal.widget_to_rid editor) (enabled)

let get_spell_check editor =
  Raw_text_editor.rtext_editor_get_spell_check (Internal.widget_to_rid editor)

let set_spell_language editor language =
  Raw_text_editor.rtext_editor_set_spell_language (Internal.widget_to_rid editor) (language)

let get_token editor ~line ~column =
  let raw_value = Raw_text_editor.rtext_editor_get_token (Internal.widget_to_rid editor) ~line:(line) ~column:(column) in
  Types.Token.of_int raw_value

let set_completion editor enabled =
  Raw_text_editor.rtext_editor_set_completion (Internal.widget_to_rid editor) (enabled)

let show_completions editor =
  Raw_text_editor.rtext_editor_show_completions (Internal.widget_to_rid editor)

let is_completing editor =
  Raw_text_editor.rtext_editor_is_completing (Internal.widget_to_rid editor)

let add_completion editor text detail =
  Raw_text_editor.rtext_editor_add_completion (Internal.widget_to_rid editor) (text) (detail)

let add_completion_insert editor text ~detail ~insert =
  Raw_text_editor.rtext_editor_add_completion_insert (Internal.widget_to_rid editor) (text) ~detail:(detail) ~insert:(insert)

let set_completion_words editor enabled =
  Raw_text_editor.rtext_editor_set_completion_words (Internal.widget_to_rid editor) (enabled)

let set_auto_pairs editor enabled =
  Raw_text_editor.rtext_editor_set_auto_pairs (Internal.widget_to_rid editor) (enabled)

let add_marker editor ~line ~from_column ~to_column ~kind message =
  Raw_text_editor.rtext_editor_add_marker (Internal.widget_to_rid editor) ~line:(line) ~from_column:(from_column) ~to_column:(to_column) ~kind:(Types.Marker_kind.to_int kind) (message)

let clear_markers editor =
  Raw_text_editor.rtext_editor_clear_markers (Internal.widget_to_rid editor)

let get_marker_count editor =
  Raw_text_editor.rtext_editor_get_marker_count (Internal.widget_to_rid editor)

let set_search editor query flags =
  Raw_text_editor.rtext_editor_set_search (Internal.widget_to_rid editor) (query) (Types.Search_flags.to_int flags)

let get_search editor =
  Raw_text_editor.rtext_editor_get_search (Internal.widget_to_rid editor)

let get_search_flags editor =
  let raw_value = Raw_text_editor.rtext_editor_get_search_flags (Internal.widget_to_rid editor) in
  Types.Search_flags.of_int raw_value

let find_next editor =
  Raw_text_editor.rtext_editor_find_next (Internal.widget_to_rid editor)

let find_previous editor =
  Raw_text_editor.rtext_editor_find_previous (Internal.widget_to_rid editor)

let get_match_count editor =
  Raw_text_editor.rtext_editor_get_match_count (Internal.widget_to_rid editor)

let get_match_index editor =
  Raw_text_editor.rtext_editor_get_match_index (Internal.widget_to_rid editor)

let get_match editor index =
  Raw_text_editor.rtext_editor_get_match (Internal.widget_to_rid editor) (index)

let select_match editor index =
  Raw_text_editor.rtext_editor_select_match (Internal.widget_to_rid editor) (index)

let replace editor replacement =
  Raw_text_editor.rtext_editor_replace (Internal.widget_to_rid editor) (replacement)

let replace_all editor replacement =
  Raw_text_editor.rtext_editor_replace_all (Internal.widget_to_rid editor) (replacement)

let show_find editor replace =
  Raw_text_editor.rtext_editor_show_find (Internal.widget_to_rid editor) (replace)

let hide_find editor =
  Raw_text_editor.rtext_editor_hide_find (Internal.widget_to_rid editor)

let is_find_shown editor =
  Raw_text_editor.rtext_editor_is_find_shown (Internal.widget_to_rid editor)

let set_find_bar editor enabled =
  Raw_text_editor.rtext_editor_set_find_bar (Internal.widget_to_rid editor) (enabled)

let theme_set_token_color token ~r ~g ~b ~a =
  Raw_text_editor.rtheme_set_token_color (Types.Token.to_int token) ~r:(r) ~g:(g) ~b:(b) ~a:(a)

let theme_get_token_color token =
  Raw_text_editor.rtheme_get_token_color (Types.Token.to_int token)

let theme_clear_token_colors () =
  Raw_text_editor.rtheme_clear_token_colors ()
