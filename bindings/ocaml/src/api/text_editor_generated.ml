(* Generated from the C headers by tools/bindgen (Raven 0.3): do not edit. *)


let create text =
  let rid = Raw_text_editor.rtext_editor_create (text) in
  if Internal.is_valid_rid rid then
    Ok (Internal.widget_of_rid rid)
  else Error (Error.last_or "Rtext_editor_create")

let set_text editor text =
  if not ((Internal.is_valid_widget editor)) then ()
  else
    let __popup_snapshots = Internal.snapshot_popups_of_widget editor in
    Fun.protect
      ~finally:(fun () -> Internal.finish_popup_snapshots __popup_snapshots)
      (fun () ->
        Raw_text_editor.rtext_editor_set_text (Internal.widget_raw_rid editor) (text)
    )

let get_text editor =
  if not ((Internal.is_valid_widget editor)) then ""
  else
    Raw_text_editor.rtext_editor_get_text (Internal.widget_raw_rid editor)

let get_length editor =
  if not ((Internal.is_valid_widget editor)) then 0
  else
    Raw_text_editor.rtext_editor_get_length (Internal.widget_raw_rid editor)

let get_line_count editor =
  if not ((Internal.is_valid_widget editor)) then 0
  else
    Raw_text_editor.rtext_editor_get_line_count (Internal.widget_raw_rid editor)

let get_line editor line =
  if not ((Internal.is_valid_widget editor)) then None
  else
    Raw_text_editor.rtext_editor_get_line (Internal.widget_raw_rid editor) (line)

let insert_text editor text =
  if not ((Internal.is_valid_widget editor)) then ()
  else
    let __popup_snapshots = Internal.snapshot_popups_of_widget editor in
    Fun.protect
      ~finally:(fun () -> Internal.finish_popup_snapshots __popup_snapshots)
      (fun () ->
        Raw_text_editor.rtext_editor_insert_text (Internal.widget_raw_rid editor) (text)
    )

let set_cursor editor ~line ~column =
  if not ((Internal.is_valid_widget editor)) then ()
  else
    let __popup_snapshots = Internal.snapshot_popups_of_widget editor in
    Fun.protect
      ~finally:(fun () -> Internal.finish_popup_snapshots __popup_snapshots)
      (fun () ->
        Raw_text_editor.rtext_editor_set_cursor (Internal.widget_raw_rid editor) ~line:(line) ~column:(column)
    )

let get_cursor editor =
  if not ((Internal.is_valid_widget editor)) then (0, 0)
  else
    Raw_text_editor.rtext_editor_get_cursor (Internal.widget_raw_rid editor)

let select editor ~from_line ~from_column ~to_line ~to_column =
  if not ((Internal.is_valid_widget editor)) then ()
  else
    let __popup_snapshots = Internal.snapshot_popups_of_widget editor in
    Fun.protect
      ~finally:(fun () -> Internal.finish_popup_snapshots __popup_snapshots)
      (fun () ->
        Raw_text_editor.rtext_editor_select (Internal.widget_raw_rid editor) ~from_line:(from_line) ~from_column:(from_column) ~to_line:(to_line) ~to_column:(to_column)
    )

let select_all editor =
  if not ((Internal.is_valid_widget editor)) then ()
  else
    let __popup_snapshots = Internal.snapshot_popups_of_widget editor in
    Fun.protect
      ~finally:(fun () -> Internal.finish_popup_snapshots __popup_snapshots)
      (fun () ->
        Raw_text_editor.rtext_editor_select_all (Internal.widget_raw_rid editor)
    )

let get_selection editor =
  if not ((Internal.is_valid_widget editor)) then (false, 0, 0, 0, 0)
  else
    Raw_text_editor.rtext_editor_get_selection (Internal.widget_raw_rid editor)

let get_selected_text editor =
  if not ((Internal.is_valid_widget editor)) then ""
  else
    Raw_text_editor.rtext_editor_get_selected_text (Internal.widget_raw_rid editor)

let scroll_to_line editor line =
  if not ((Internal.is_valid_widget editor)) then ()
  else
    Raw_text_editor.rtext_editor_scroll_to_line (Internal.widget_raw_rid editor) (line)

let add_cursor editor ~line ~column =
  if not ((Internal.is_valid_widget editor)) then ()
  else
    let __popup_snapshots = Internal.snapshot_popups_of_widget editor in
    Fun.protect
      ~finally:(fun () -> Internal.finish_popup_snapshots __popup_snapshots)
      (fun () ->
        Raw_text_editor.rtext_editor_add_cursor (Internal.widget_raw_rid editor) ~line:(line) ~column:(column)
    )

let add_selection editor ~from_line ~from_column ~to_line ~to_column =
  if not ((Internal.is_valid_widget editor)) then ()
  else
    let __popup_snapshots = Internal.snapshot_popups_of_widget editor in
    Fun.protect
      ~finally:(fun () -> Internal.finish_popup_snapshots __popup_snapshots)
      (fun () ->
        Raw_text_editor.rtext_editor_add_selection (Internal.widget_raw_rid editor) ~from_line:(from_line) ~from_column:(from_column) ~to_line:(to_line) ~to_column:(to_column)
    )

let get_cursor_count editor =
  if not ((Internal.is_valid_widget editor)) then 0
  else
    Raw_text_editor.rtext_editor_get_cursor_count (Internal.widget_raw_rid editor)

let get_cursor_at editor index =
  if not ((Internal.is_valid_widget editor)) then (false, 0, 0, 0, 0)
  else
    Raw_text_editor.rtext_editor_get_cursor_at (Internal.widget_raw_rid editor) (index)

let get_main_cursor editor =
  if not ((Internal.is_valid_widget editor)) then 0
  else
    Raw_text_editor.rtext_editor_get_main_cursor (Internal.widget_raw_rid editor)

let clear_cursors editor =
  if not ((Internal.is_valid_widget editor)) then ()
  else
    let __popup_snapshots = Internal.snapshot_popups_of_widget editor in
    Fun.protect
      ~finally:(fun () -> Internal.finish_popup_snapshots __popup_snapshots)
      (fun () ->
        Raw_text_editor.rtext_editor_clear_cursors (Internal.widget_raw_rid editor)
    )

let add_next_occurrence editor =
  if not ((Internal.is_valid_widget editor)) then false
  else
    let __popup_snapshots = Internal.snapshot_popups_of_widget editor in
    Fun.protect
      ~finally:(fun () -> Internal.finish_popup_snapshots __popup_snapshots)
      (fun () ->
        Raw_text_editor.rtext_editor_add_next_occurrence (Internal.widget_raw_rid editor)
    )

let select_all_occurrences editor =
  if not ((Internal.is_valid_widget editor)) then 0
  else
    let __popup_snapshots = Internal.snapshot_popups_of_widget editor in
    Fun.protect
      ~finally:(fun () -> Internal.finish_popup_snapshots __popup_snapshots)
      (fun () ->
        Raw_text_editor.rtext_editor_select_all_occurrences (Internal.widget_raw_rid editor)
    )

let fold editor line =
  if not ((Internal.is_valid_widget editor)) then false
  else
    let __popup_snapshots = Internal.snapshot_popups_of_widget editor in
    Fun.protect
      ~finally:(fun () -> Internal.finish_popup_snapshots __popup_snapshots)
      (fun () ->
        Raw_text_editor.rtext_editor_fold (Internal.widget_raw_rid editor) (line)
    )

let unfold editor line =
  if not ((Internal.is_valid_widget editor)) then false
  else
    let __popup_snapshots = Internal.snapshot_popups_of_widget editor in
    Fun.protect
      ~finally:(fun () -> Internal.finish_popup_snapshots __popup_snapshots)
      (fun () ->
        Raw_text_editor.rtext_editor_unfold (Internal.widget_raw_rid editor) (line)
    )

let fold_all editor =
  if not ((Internal.is_valid_widget editor)) then ()
  else
    let __popup_snapshots = Internal.snapshot_popups_of_widget editor in
    Fun.protect
      ~finally:(fun () -> Internal.finish_popup_snapshots __popup_snapshots)
      (fun () ->
        Raw_text_editor.rtext_editor_fold_all (Internal.widget_raw_rid editor)
    )

let unfold_all editor =
  if not ((Internal.is_valid_widget editor)) then ()
  else
    let __popup_snapshots = Internal.snapshot_popups_of_widget editor in
    Fun.protect
      ~finally:(fun () -> Internal.finish_popup_snapshots __popup_snapshots)
      (fun () ->
        Raw_text_editor.rtext_editor_unfold_all (Internal.widget_raw_rid editor)
    )

let is_folded editor line =
  if not ((Internal.is_valid_widget editor)) then false
  else
    Raw_text_editor.rtext_editor_is_folded (Internal.widget_raw_rid editor) (line)

let is_line_hidden editor line =
  if not ((Internal.is_valid_widget editor)) then false
  else
    Raw_text_editor.rtext_editor_is_line_hidden (Internal.widget_raw_rid editor) (line)

let get_fold_end editor line =
  if not ((Internal.is_valid_widget editor)) then 0
  else
    Raw_text_editor.rtext_editor_get_fold_end (Internal.widget_raw_rid editor) (line)

let set_folding editor enabled =
  if not ((Internal.is_valid_widget editor)) then ()
  else
    Raw_text_editor.rtext_editor_set_folding (Internal.widget_raw_rid editor) (enabled)

let get_folding editor =
  if not ((Internal.is_valid_widget editor)) then false
  else
    Raw_text_editor.rtext_editor_get_folding (Internal.widget_raw_rid editor)

let undo editor =
  if not ((Internal.is_valid_widget editor)) then ()
  else
    let __popup_snapshots = Internal.snapshot_popups_of_widget editor in
    Fun.protect
      ~finally:(fun () -> Internal.finish_popup_snapshots __popup_snapshots)
      (fun () ->
        Raw_text_editor.rtext_editor_undo (Internal.widget_raw_rid editor)
    )

let redo editor =
  if not ((Internal.is_valid_widget editor)) then ()
  else
    let __popup_snapshots = Internal.snapshot_popups_of_widget editor in
    Fun.protect
      ~finally:(fun () -> Internal.finish_popup_snapshots __popup_snapshots)
      (fun () ->
        Raw_text_editor.rtext_editor_redo (Internal.widget_raw_rid editor)
    )

let can_undo editor =
  if not ((Internal.is_valid_widget editor)) then false
  else
    Raw_text_editor.rtext_editor_can_undo (Internal.widget_raw_rid editor)

let can_redo editor =
  if not ((Internal.is_valid_widget editor)) then false
  else
    Raw_text_editor.rtext_editor_can_redo (Internal.widget_raw_rid editor)

let set_read_only editor read_only =
  if not ((Internal.is_valid_widget editor)) then ()
  else
    Raw_text_editor.rtext_editor_set_read_only (Internal.widget_raw_rid editor) (read_only)

let set_word_wrap editor enabled =
  if not ((Internal.is_valid_widget editor)) then ()
  else
    Raw_text_editor.rtext_editor_set_word_wrap (Internal.widget_raw_rid editor) (enabled)

let set_line_numbers editor enabled =
  if not ((Internal.is_valid_widget editor)) then ()
  else
    Raw_text_editor.rtext_editor_set_line_numbers (Internal.widget_raw_rid editor) (enabled)

let set_tab_size editor spaces =
  if not ((Internal.is_valid_widget editor)) then ()
  else
    Raw_text_editor.rtext_editor_set_tab_size (Internal.widget_raw_rid editor) (spaces)

let set_tab_inserts_spaces editor enabled =
  if not ((Internal.is_valid_widget editor)) then ()
  else
    Raw_text_editor.rtext_editor_set_tab_inserts_spaces (Internal.widget_raw_rid editor) (enabled)

let set_syntax editor syntax =
  if not ((Internal.is_valid_widget editor)) then ()
  else
    let __popup_snapshots = Internal.snapshot_popups_of_widget editor in
    Fun.protect
      ~finally:(fun () -> Internal.finish_popup_snapshots __popup_snapshots)
      (fun () ->
        Raw_text_editor.rtext_editor_set_syntax (Internal.widget_raw_rid editor) (Types.Syntax.to_int syntax)
    )

let set_font ~editor ~font size =
  if not ((Internal.is_valid_widget editor) && ((match font with None -> true | Some value -> Internal.is_valid_font value))) then ()
  else
    Raw_text_editor.rtext_editor_set_font ~editor:(Internal.widget_raw_rid editor) ~font:((match font with None -> Raven_common.Types.r_invalid_id | Some value -> Internal.font_raw_rid value)) (size)

let set_placeholder editor text =
  if not ((Internal.is_valid_widget editor)) then ()
  else
    Raw_text_editor.rtext_editor_set_placeholder (Internal.widget_raw_rid editor) (text)

let set_zoom editor zoom =
  if not ((Internal.is_valid_widget editor)) then ()
  else
    let __popup_snapshots = Internal.snapshot_popups_of_widget editor in
    Fun.protect
      ~finally:(fun () -> Internal.finish_popup_snapshots __popup_snapshots)
      (fun () ->
        Raw_text_editor.rtext_editor_set_zoom (Internal.widget_raw_rid editor) (zoom)
    )

let get_zoom editor =
  if not ((Internal.is_valid_widget editor)) then 0.0
  else
    Raw_text_editor.rtext_editor_get_zoom (Internal.widget_raw_rid editor)

let set_zoomable editor zoomable =
  if not ((Internal.is_valid_widget editor)) then ()
  else
    Raw_text_editor.rtext_editor_set_zoomable (Internal.widget_raw_rid editor) (zoomable)

let language_get_count () =
  Raw_text_editor.rlanguage_get_count ()

let language_get_name index =
  Raw_text_editor.rlanguage_get_name (index)

let language_for_file path =
  Raw_text_editor.rlanguage_for_file (path)

let set_language editor name =
  if not ((Internal.is_valid_widget editor)) then ()
  else
    let __popup_snapshots = Internal.snapshot_popups_of_widget editor in
    Fun.protect
      ~finally:(fun () -> Internal.finish_popup_snapshots __popup_snapshots)
      (fun () ->
        Raw_text_editor.rtext_editor_set_language (Internal.widget_raw_rid editor) (name)
    )

let get_language editor =
  if not ((Internal.is_valid_widget editor)) then ""
  else
    Raw_text_editor.rtext_editor_get_language (Internal.widget_raw_rid editor)

let set_markdown editor enabled =
  if not ((Internal.is_valid_widget editor)) then ()
  else
    let __popup_snapshots = Internal.snapshot_popups_of_widget editor in
    Fun.protect
      ~finally:(fun () -> Internal.finish_popup_snapshots __popup_snapshots)
      (fun () ->
        Raw_text_editor.rtext_editor_set_markdown (Internal.widget_raw_rid editor) (enabled)
    )

let get_markdown editor =
  if not ((Internal.is_valid_widget editor)) then false
  else
    Raw_text_editor.rtext_editor_get_markdown (Internal.widget_raw_rid editor)

let set_spell_check editor enabled =
  if not ((Internal.is_valid_widget editor)) then ()
  else
    Raw_text_editor.rtext_editor_set_spell_check (Internal.widget_raw_rid editor) (enabled)

let get_spell_check editor =
  if not ((Internal.is_valid_widget editor)) then false
  else
    Raw_text_editor.rtext_editor_get_spell_check (Internal.widget_raw_rid editor)

let set_spell_language editor language =
  if not ((Internal.is_valid_widget editor)) then ()
  else
    Raw_text_editor.rtext_editor_set_spell_language (Internal.widget_raw_rid editor) (language)

let get_token editor ~line ~column =
  if not ((Internal.is_valid_widget editor)) then Types.Token.of_int 0
  else
    let raw_value = Raw_text_editor.rtext_editor_get_token (Internal.widget_raw_rid editor) ~line:(line) ~column:(column) in
    Types.Token.of_int raw_value

let set_completion editor enabled =
  if not ((Internal.is_valid_widget editor)) then ()
  else
    let __popup_snapshots = Internal.snapshot_popups_of_widget editor in
    Fun.protect
      ~finally:(fun () -> Internal.finish_popup_snapshots __popup_snapshots)
      (fun () ->
        Raw_text_editor.rtext_editor_set_completion (Internal.widget_raw_rid editor) (enabled)
    )

let show_completions editor =
  if not ((Internal.is_valid_widget editor)) then ()
  else
    let __popup_snapshots = Internal.snapshot_popups_of_widget editor in
    Fun.protect
      ~finally:(fun () -> Internal.finish_popup_snapshots __popup_snapshots)
      (fun () ->
        Raw_text_editor.rtext_editor_show_completions (Internal.widget_raw_rid editor)
    )

let is_completing editor =
  if not ((Internal.is_valid_widget editor)) then false
  else
    Raw_text_editor.rtext_editor_is_completing (Internal.widget_raw_rid editor)

let add_completion editor text detail =
  if not ((Internal.is_valid_widget editor)) then ()
  else
    let __popup_snapshots = Internal.snapshot_popups_of_widget editor in
    Fun.protect
      ~finally:(fun () -> Internal.finish_popup_snapshots __popup_snapshots)
      (fun () ->
        Raw_text_editor.rtext_editor_add_completion (Internal.widget_raw_rid editor) (text) (detail)
    )

let add_completion_insert editor text ~detail ~insert =
  if not ((Internal.is_valid_widget editor)) then ()
  else
    let __popup_snapshots = Internal.snapshot_popups_of_widget editor in
    Fun.protect
      ~finally:(fun () -> Internal.finish_popup_snapshots __popup_snapshots)
      (fun () ->
        Raw_text_editor.rtext_editor_add_completion_insert (Internal.widget_raw_rid editor) (text) ~detail:(detail) ~insert:(insert)
    )

let set_completion_words editor enabled =
  if not ((Internal.is_valid_widget editor)) then ()
  else
    let __popup_snapshots = Internal.snapshot_popups_of_widget editor in
    Fun.protect
      ~finally:(fun () -> Internal.finish_popup_snapshots __popup_snapshots)
      (fun () ->
        Raw_text_editor.rtext_editor_set_completion_words (Internal.widget_raw_rid editor) (enabled)
    )

let set_auto_pairs editor enabled =
  if not ((Internal.is_valid_widget editor)) then ()
  else
    Raw_text_editor.rtext_editor_set_auto_pairs (Internal.widget_raw_rid editor) (enabled)

let add_marker editor ~line ~from_column ~to_column ~kind message =
  if not ((Internal.is_valid_widget editor)) then ()
  else
    Raw_text_editor.rtext_editor_add_marker (Internal.widget_raw_rid editor) ~line:(line) ~from_column:(from_column) ~to_column:(to_column) ~kind:(Types.Marker_kind.to_int kind) (message)

let clear_markers editor =
  if not ((Internal.is_valid_widget editor)) then ()
  else
    Raw_text_editor.rtext_editor_clear_markers (Internal.widget_raw_rid editor)

let get_marker_count editor =
  if not ((Internal.is_valid_widget editor)) then 0
  else
    Raw_text_editor.rtext_editor_get_marker_count (Internal.widget_raw_rid editor)

let set_search editor query flags =
  if not ((Internal.is_valid_widget editor)) then ()
  else
    let __popup_snapshots = Internal.snapshot_popups_of_widget editor in
    Fun.protect
      ~finally:(fun () -> Internal.finish_popup_snapshots __popup_snapshots)
      (fun () ->
        Raw_text_editor.rtext_editor_set_search (Internal.widget_raw_rid editor) (query) (Types.Search_flags.to_int flags)
    )

let get_search editor =
  if not ((Internal.is_valid_widget editor)) then ""
  else
    Raw_text_editor.rtext_editor_get_search (Internal.widget_raw_rid editor)

let get_search_flags editor =
  if not ((Internal.is_valid_widget editor)) then Types.Search_flags.of_int 0
  else
    let raw_value = Raw_text_editor.rtext_editor_get_search_flags (Internal.widget_raw_rid editor) in
    Types.Search_flags.of_int raw_value

let get_search_error editor =
  if not ((Internal.is_valid_widget editor)) then ""
  else
    Raw_text_editor.rtext_editor_get_search_error (Internal.widget_raw_rid editor)

let find_next editor =
  if not ((Internal.is_valid_widget editor)) then false
  else
    let __popup_snapshots = Internal.snapshot_popups_of_widget editor in
    Fun.protect
      ~finally:(fun () -> Internal.finish_popup_snapshots __popup_snapshots)
      (fun () ->
        Raw_text_editor.rtext_editor_find_next (Internal.widget_raw_rid editor)
    )

let find_previous editor =
  if not ((Internal.is_valid_widget editor)) then false
  else
    let __popup_snapshots = Internal.snapshot_popups_of_widget editor in
    Fun.protect
      ~finally:(fun () -> Internal.finish_popup_snapshots __popup_snapshots)
      (fun () ->
        Raw_text_editor.rtext_editor_find_previous (Internal.widget_raw_rid editor)
    )

let get_match_count editor =
  if not ((Internal.is_valid_widget editor)) then 0
  else
    Raw_text_editor.rtext_editor_get_match_count (Internal.widget_raw_rid editor)

let get_match_index editor =
  if not ((Internal.is_valid_widget editor)) then 0
  else
    Raw_text_editor.rtext_editor_get_match_index (Internal.widget_raw_rid editor)

let get_match editor index =
  if not ((Internal.is_valid_widget editor)) then (false, 0, 0, 0)
  else
    Raw_text_editor.rtext_editor_get_match (Internal.widget_raw_rid editor) (index)

let select_match editor index =
  if not ((Internal.is_valid_widget editor)) then false
  else
    let __popup_snapshots = Internal.snapshot_popups_of_widget editor in
    Fun.protect
      ~finally:(fun () -> Internal.finish_popup_snapshots __popup_snapshots)
      (fun () ->
        Raw_text_editor.rtext_editor_select_match (Internal.widget_raw_rid editor) (index)
    )

let replace editor replacement =
  if not ((Internal.is_valid_widget editor)) then false
  else
    let __popup_snapshots = Internal.snapshot_popups_of_widget editor in
    Fun.protect
      ~finally:(fun () -> Internal.finish_popup_snapshots __popup_snapshots)
      (fun () ->
        Raw_text_editor.rtext_editor_replace (Internal.widget_raw_rid editor) (replacement)
    )

let replace_all editor replacement =
  if not ((Internal.is_valid_widget editor)) then 0
  else
    let __popup_snapshots = Internal.snapshot_popups_of_widget editor in
    Fun.protect
      ~finally:(fun () -> Internal.finish_popup_snapshots __popup_snapshots)
      (fun () ->
        Raw_text_editor.rtext_editor_replace_all (Internal.widget_raw_rid editor) (replacement)
    )

let show_find editor replace =
  if not ((Internal.is_valid_widget editor)) then ()
  else
    let __popup_snapshots = Internal.snapshot_popups_of_widget editor in
    Fun.protect
      ~finally:(fun () -> Internal.finish_popup_snapshots __popup_snapshots)
      (fun () ->
        Raw_text_editor.rtext_editor_show_find (Internal.widget_raw_rid editor) (replace)
    )

let hide_find editor =
  if not ((Internal.is_valid_widget editor)) then ()
  else
    let __popup_snapshots = Internal.snapshot_popups_of_widget editor in
    Fun.protect
      ~finally:(fun () -> Internal.finish_popup_snapshots __popup_snapshots)
      (fun () ->
        Raw_text_editor.rtext_editor_hide_find (Internal.widget_raw_rid editor)
    )

let is_find_shown editor =
  if not ((Internal.is_valid_widget editor)) then false
  else
    Raw_text_editor.rtext_editor_is_find_shown (Internal.widget_raw_rid editor)

let set_find_bar editor enabled =
  if not ((Internal.is_valid_widget editor)) then ()
  else
    Raw_text_editor.rtext_editor_set_find_bar (Internal.widget_raw_rid editor) (enabled)

let theme_set_token_color token ~r ~g ~b ~a =
  Raw_text_editor.rtheme_set_token_color (Types.Token.to_int token) ~r:(r) ~g:(g) ~b:(b) ~a:(a)

let theme_get_token_color token =
  Raw_text_editor.rtheme_get_token_color (Types.Token.to_int token)

let theme_clear_token_colors () =
  Raw_text_editor.rtheme_clear_token_colors ()

let rich_text_editor_create () =
  let rid = Raw_text_editor.rrich_text_editor_create () in
  if Internal.is_valid_rid rid then
    Ok (Internal.widget_of_rid rid)
  else Error (Error.last_or "Rrich_text_editor_create")

let rich_text_editor_set_markdown editor markdown =
  if not ((Internal.is_valid_widget editor)) then ()
  else
    Raw_text_editor.rrich_text_editor_set_markdown (Internal.widget_raw_rid editor) (markdown)

let rich_text_editor_get_markdown editor =
  if not ((Internal.is_valid_widget editor)) then ""
  else
    Raw_text_editor.rrich_text_editor_get_markdown (Internal.widget_raw_rid editor)

let rich_text_editor_set_html editor html =
  if not ((Internal.is_valid_widget editor)) then ()
  else
    Raw_text_editor.rrich_text_editor_set_html (Internal.widget_raw_rid editor) (html)

let rich_text_editor_get_html editor =
  if not ((Internal.is_valid_widget editor)) then ""
  else
    Raw_text_editor.rrich_text_editor_get_html (Internal.widget_raw_rid editor)

let rich_text_editor_set_text editor text =
  if not ((Internal.is_valid_widget editor)) then ()
  else
    Raw_text_editor.rrich_text_editor_set_text (Internal.widget_raw_rid editor) (text)

let rich_text_editor_get_text editor =
  if not ((Internal.is_valid_widget editor)) then ""
  else
    Raw_text_editor.rrich_text_editor_get_text (Internal.widget_raw_rid editor)

let rich_text_editor_insert_text editor text =
  if not ((Internal.is_valid_widget editor)) then ()
  else
    Raw_text_editor.rrich_text_editor_insert_text (Internal.widget_raw_rid editor) (text)

let rich_text_editor_insert_html editor html =
  if not ((Internal.is_valid_widget editor)) then ()
  else
    Raw_text_editor.rrich_text_editor_insert_html (Internal.widget_raw_rid editor) (html)

let rich_text_editor_insert_markdown editor markdown =
  if not ((Internal.is_valid_widget editor)) then ()
  else
    Raw_text_editor.rrich_text_editor_insert_markdown (Internal.widget_raw_rid editor) (markdown)

let rich_text_editor_get_paragraph_count editor =
  if not ((Internal.is_valid_widget editor)) then 0
  else
    Raw_text_editor.rrich_text_editor_get_paragraph_count (Internal.widget_raw_rid editor)

let rich_text_editor_get_paragraph_text editor paragraph =
  if not ((Internal.is_valid_widget editor)) then ""
  else
    Raw_text_editor.rrich_text_editor_get_paragraph_text (Internal.widget_raw_rid editor) (paragraph)

let rich_text_editor_get_paragraph_block editor paragraph =
  if not ((Internal.is_valid_widget editor)) then Types.Rich_text_block.of_int 0
  else
    let raw_value = Raw_text_editor.rrich_text_editor_get_paragraph_block (Internal.widget_raw_rid editor) (paragraph) in
    Types.Rich_text_block.of_int raw_value

let rich_text_editor_get_paragraph_indent editor paragraph =
  if not ((Internal.is_valid_widget editor)) then 0
  else
    Raw_text_editor.rrich_text_editor_get_paragraph_indent (Internal.widget_raw_rid editor) (paragraph)

let rich_text_editor_get_style_at editor ~paragraph ~offset =
  if not ((Internal.is_valid_widget editor)) then Types.Rich_text_style.of_int 0
  else
    let raw_value = Raw_text_editor.rrich_text_editor_get_style_at (Internal.widget_raw_rid editor) ~paragraph:(paragraph) ~offset:(offset) in
    Types.Rich_text_style.of_int raw_value

let rich_text_editor_set_selection editor ~anchor_paragraph ~anchor_offset ~caret_paragraph ~caret_offset =
  if not ((Internal.is_valid_widget editor)) then ()
  else
    Raw_text_editor.rrich_text_editor_set_selection (Internal.widget_raw_rid editor) ~anchor_paragraph:(anchor_paragraph) ~anchor_offset:(anchor_offset) ~caret_paragraph:(caret_paragraph) ~caret_offset:(caret_offset)

let rich_text_editor_get_selection editor =
  if not ((Internal.is_valid_widget editor)) then (0, 0, 0, 0)
  else
    Raw_text_editor.rrich_text_editor_get_selection (Internal.widget_raw_rid editor)

let rich_text_editor_select_all editor =
  if not ((Internal.is_valid_widget editor)) then ()
  else
    Raw_text_editor.rrich_text_editor_select_all (Internal.widget_raw_rid editor)

let rich_text_editor_get_selected_text editor =
  if not ((Internal.is_valid_widget editor)) then ""
  else
    Raw_text_editor.rrich_text_editor_get_selected_text (Internal.widget_raw_rid editor)

let rich_text_editor_set_style editor style enabled =
  if not ((Internal.is_valid_widget editor)) then ()
  else
    Raw_text_editor.rrich_text_editor_set_style (Internal.widget_raw_rid editor) (Types.Rich_text_style.to_int style) (enabled)

let rich_text_editor_toggle_style editor style =
  if not ((Internal.is_valid_widget editor)) then ()
  else
    Raw_text_editor.rrich_text_editor_toggle_style (Internal.widget_raw_rid editor) (Types.Rich_text_style.to_int style)

let rich_text_editor_get_style editor =
  if not ((Internal.is_valid_widget editor)) then Types.Rich_text_style.of_int 0
  else
    let raw_value = Raw_text_editor.rrich_text_editor_get_style (Internal.widget_raw_rid editor) in
    Types.Rich_text_style.of_int raw_value

let rich_text_editor_set_block editor block =
  if not ((Internal.is_valid_widget editor)) then ()
  else
    Raw_text_editor.rrich_text_editor_set_block (Internal.widget_raw_rid editor) (Types.Rich_text_block.to_int block)

let rich_text_editor_get_block editor =
  if not ((Internal.is_valid_widget editor)) then Types.Rich_text_block.of_int 0
  else
    let raw_value = Raw_text_editor.rrich_text_editor_get_block (Internal.widget_raw_rid editor) in
    Types.Rich_text_block.of_int raw_value

let rich_text_editor_indent editor levels =
  if not ((Internal.is_valid_widget editor)) then ()
  else
    Raw_text_editor.rrich_text_editor_indent (Internal.widget_raw_rid editor) (levels)

let rich_text_editor_set_link editor url =
  if not ((Internal.is_valid_widget editor)) then ()
  else
    Raw_text_editor.rrich_text_editor_set_link (Internal.widget_raw_rid editor) (url)

let rich_text_editor_get_link editor =
  if not ((Internal.is_valid_widget editor)) then None
  else
    Raw_text_editor.rrich_text_editor_get_link (Internal.widget_raw_rid editor)

let rich_text_editor_edit_link editor =
  if not ((Internal.is_valid_widget editor)) then ()
  else
    Raw_text_editor.rrich_text_editor_edit_link (Internal.widget_raw_rid editor)

let rich_text_editor_undo editor =
  if not ((Internal.is_valid_widget editor)) then false
  else
    Raw_text_editor.rrich_text_editor_undo (Internal.widget_raw_rid editor)

let rich_text_editor_redo editor =
  if not ((Internal.is_valid_widget editor)) then false
  else
    Raw_text_editor.rrich_text_editor_redo (Internal.widget_raw_rid editor)

let rich_text_editor_can_undo editor =
  if not ((Internal.is_valid_widget editor)) then false
  else
    Raw_text_editor.rrich_text_editor_can_undo (Internal.widget_raw_rid editor)

let rich_text_editor_can_redo editor =
  if not ((Internal.is_valid_widget editor)) then false
  else
    Raw_text_editor.rrich_text_editor_can_redo (Internal.widget_raw_rid editor)

let rich_text_editor_clear_history editor =
  if not ((Internal.is_valid_widget editor)) then ()
  else
    Raw_text_editor.rrich_text_editor_clear_history (Internal.widget_raw_rid editor)

let rich_text_editor_set_read_only editor read_only =
  if not ((Internal.is_valid_widget editor)) then ()
  else
    Raw_text_editor.rrich_text_editor_set_read_only (Internal.widget_raw_rid editor) (read_only)

let rich_text_editor_is_read_only editor =
  if not ((Internal.is_valid_widget editor)) then false
  else
    Raw_text_editor.rrich_text_editor_is_read_only (Internal.widget_raw_rid editor)

let rich_text_editor_set_placeholder editor text =
  if not ((Internal.is_valid_widget editor)) then ()
  else
    Raw_text_editor.rrich_text_editor_set_placeholder (Internal.widget_raw_rid editor) (text)

let rich_text_editor_set_toolbar editor visible =
  if not ((Internal.is_valid_widget editor)) then ()
  else
    Raw_text_editor.rrich_text_editor_set_toolbar (Internal.widget_raw_rid editor) (visible)

let rich_text_editor_get_toolbar editor =
  if not ((Internal.is_valid_widget editor)) then false
  else
    Raw_text_editor.rrich_text_editor_get_toolbar (Internal.widget_raw_rid editor)

let rich_text_editor_set_markdown_shortcuts editor enabled =
  if not ((Internal.is_valid_widget editor)) then ()
  else
    Raw_text_editor.rrich_text_editor_set_markdown_shortcuts (Internal.widget_raw_rid editor) (enabled)

let rich_text_editor_set_spell_check editor enabled =
  if not ((Internal.is_valid_widget editor)) then ()
  else
    Raw_text_editor.rrich_text_editor_set_spell_check (Internal.widget_raw_rid editor) (enabled)

let rich_text_editor_set_spell_language editor language =
  if not ((Internal.is_valid_widget editor)) then ()
  else
    Raw_text_editor.rrich_text_editor_set_spell_language (Internal.widget_raw_rid editor) (language)

let rich_text_editor_set_font ~editor ~font size =
  if not ((Internal.is_valid_widget editor) && ((match font with None -> true | Some value -> Internal.is_valid_font value))) then ()
  else
    Raw_text_editor.rrich_text_editor_set_font ~editor:(Internal.widget_raw_rid editor) ~font:((match font with None -> Raven_common.Types.r_invalid_id | Some value -> Internal.font_raw_rid value)) (size)

let rich_text_editor_scroll_to_caret editor =
  if not ((Internal.is_valid_widget editor)) then ()
  else
    Raw_text_editor.rrich_text_editor_scroll_to_caret (Internal.widget_raw_rid editor)
