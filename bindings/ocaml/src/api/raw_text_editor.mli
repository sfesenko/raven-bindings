(* Generated from the C headers by tools/bindgen (Raven 0.3): do not edit. *)
[@@@warning "-33"]

open Ctypes
open Raven_common.Types

(** text Initial content, or NULL. *)
val rtext_editor_create : string option -> rid

(** Replaces the whole text. The history of undo is cleared; the changed callback is not called. *)
val rtext_editor_set_text : rid -> string -> unit

(** Returns: The whole text, lines separated by '\n'. Valid until the next call or the next edit. *)
val rtext_editor_get_text : rid -> string

(** Returns: The number of bytes of Rtext_editor_get_text. *)
val rtext_editor_get_length : rid -> int

val rtext_editor_get_line_count : rid -> int

(** Returns: One line, without its line break. Valid until the next edit. NULL when `line` is out of range. *)
val rtext_editor_get_line : rid -> int -> string option

(** Types a text at the cursor, replacing the selection, as the user
    would (at every cursor when there are several): it can be undone and
    the changed callback is called.
*)
val rtext_editor_insert_text : rid -> string -> unit

val rtext_editor_set_cursor : rid -> line:int -> column:int -> unit

(** Returns (line, column). *)
val rtext_editor_get_cursor : rid -> int * int

(** Selects from one position to another; the cursor is on the second. *)
val rtext_editor_select : rid -> from_line:int -> from_column:int -> to_line:int -> to_column:int -> unit

val rtext_editor_select_all : rid -> unit

(** Start and end of the selection, in the order of the text. Returns R_FALSE when nothing is selected.

    Returns (result, from_line, from_column, to_line, to_column).
*)
val rtext_editor_get_selection : rid -> bool * int * int * int * int

(** Returns: The selected text, "" when there is none. Valid until the next call or the next edit. *)
val rtext_editor_get_selected_text : rid -> string

(** Scrolls so that a line is visible. *)
val rtext_editor_scroll_to_line : rid -> int -> unit

(** Adds a cursor (a caret) to the editor; the main cursor stays
    the main one. A cursor over another one, or at the place of another
    caret, becomes one with it. Rtext_editor_set_cursor,
    Rtext_editor_select and Rtext_editor_set_text go back to one cursor.
*)
val rtext_editor_add_cursor : rid -> line:int -> column:int -> unit

(** Adds a cursor that selects from one position to another (its caret on the second). *)
val rtext_editor_add_selection : rid -> from_line:int -> from_column:int -> to_line:int -> to_column:int -> unit

(** Returns: The number of cursors, the main one included (1 at least). *)
val rtext_editor_get_cursor_count : rid -> int

(** A cursor by its index, in the order of the text (0 for the
    first): its caret and the anchor of its selection (the same position
    when nothing is selected). Returns R_FALSE when `index` is out of range.

    Returns (result, line, column, anchor_line, anchor_column).
*)
val rtext_editor_get_cursor_at : rid -> int -> bool * int * int * int * int

(** Returns: The index of the main cursor, in the order of Rtext_editor_get_cursor_at. *)
val rtext_editor_get_main_cursor : rid -> int

(** Back to the main cursor alone, as Escape does. *)
val rtext_editor_clear_cursors : rid -> unit

(** What Ctrl+D does: with nothing selected, selects the word at
    each caret; else adds a cursor on the next occurrence of the main
    selection (with its case, a whole word when it was selected so) that no
    cursor selects, going on from the start of the text. Returns R_FALSE
    when there is none.
*)
val rtext_editor_add_next_occurrence : rid -> bool

(** What Ctrl+Shift+L does: a cursor on every occurrence of the main selection (or of the word at the caret). Returns their number. *)
val rtext_editor_select_all_occurrences : rid -> int

(** Folds the region that starts at a line: the lines after it, up
    to the one before the bracket that closes it (or to the last one more
    indented), are hidden. When the line starts none, or it is folded
    already, the nearest region around the line is folded. Cursors in it
    go to the end of its first line. Returns R_FALSE when there is none.
    Line numbers stay those of the text. Folds follow the lines when text
    is added or removed elsewhere; editing a hidden line (or the line break
    of the first line) unfolds its region, and so does a match of the
    search or a cursor that goes into it.
*)
val rtext_editor_fold : rid -> int -> bool

(** Unfolds the region that starts at a line, or what hides it. Returns R_FALSE when nothing was folded there. *)
val rtext_editor_unfold : rid -> int -> bool

(** Folds every region, those inside others too. *)
val rtext_editor_fold_all : rid -> unit

val rtext_editor_unfold_all : rid -> unit

(** Returns: R_TRUE when a folded region starts at this line. *)
val rtext_editor_is_folded : rid -> int -> bool

(** Returns: R_TRUE when the line is hidden in a folded region. *)
val rtext_editor_is_line_hidden : rid -> int -> bool

(** Returns: The last line of the region that starts at a line (folded or not), -1 when it starts none. *)
val rtext_editor_get_fold_end : rid -> int -> int

(** R_FALSE unfolds everything and stops folding: no markers, and
    Ctrl+Shift+[ / ] go to the shortcuts of the window. On by default.
    XML: Folding="false".
*)
val rtext_editor_set_folding : rid -> bool -> unit

val rtext_editor_get_folding : rid -> bool

val rtext_editor_undo : rid -> unit

val rtext_editor_redo : rid -> unit

val rtext_editor_can_undo : rid -> bool

val rtext_editor_can_redo : rid -> bool

(** A read-only editor can still be scrolled, selected and copied. *)
val rtext_editor_set_read_only : rid -> bool -> unit

(** Long lines continue on the next row instead of scrolling sideways. Off by default. *)
val rtext_editor_set_word_wrap : rid -> bool -> unit

(** Shows the line numbers in a margin. Off by default. *)
val rtext_editor_set_line_numbers : rid -> bool -> unit

(** Width of a tab, in spaces (4 by default). *)
val rtext_editor_set_tab_size : rid -> int -> unit

(** R_TRUE makes the Tab key insert spaces instead of a tab character. Off by default. *)
val rtext_editor_set_tab_inserts_spaces : rid -> bool -> unit

(** The same as Rtext_editor_set_language with "XML", "C" or NULL. *)
val rtext_editor_set_syntax : rid -> int -> unit

(** font R_INVALID_ID uses the font of the theme (or the fixed-width
    font, with a language).
    size 0 uses the font size of the theme.
*)
val rtext_editor_set_font : editor:rid -> font:rid -> float -> unit

(** Text shown, dimmed, while the editor is empty. *)
val rtext_editor_set_placeholder : rid -> string -> unit

(** Zoom of the text: a factor of its font size, 1 = 100 % (0.5 .. 4).
    The user zooms with Ctrl + wheel (around the pointer), Ctrl + '+',
    Ctrl + '-' and Ctrl + 0 (back to 100 %), keypad included. Set by the
    program, the top of the view stays and the zoom callback is not called.
    XML: Zoom="1.25".
*)
val rtext_editor_set_zoom : rid -> float -> unit

val rtext_editor_get_zoom : rid -> float

(** R_FALSE: Ctrl + wheel and the keys do not zoom (the wheel scrolls). On by default. XML: Zoomable="false". *)
val rtext_editor_set_zoomable : rid -> bool -> unit

val rtext_editor_set_zoom_callback : rid -> r_text_editor_zoom_callback option -> unit ptr -> unit

(** Declares a language, or replaces the one that has this name: to
    add words to a built-in language, read it with Rlanguage_get, change
    what you want and register it again. The strings are copied.
*)
val rlanguage_register : r_language_desc structure ptr -> bool

(** Reads the description of a language. The strings belong to the library. Returns R_FALSE when it is unknown.

    Returns (result, desc).
*)
val rlanguage_get : string -> bool * r_language_desc structure

val rlanguage_get_count : unit -> int

val rlanguage_get_name : int -> string option

(** Returns: The name of the language of a file, from its extension, or NULL. *)
val rlanguage_for_file : string -> string option

(** Gives the editor a language, by name ("C++", "Python"...), by
    another usual name ("cpp", "js") or by the extension of its files
    ("rs"). NULL or "" removes it. An editor with a language uses the
    fixed-width font unless it was given a font.
*)
val rtext_editor_set_language : rid -> string option -> unit

(** Returns: The name of the language of the editor, or "". *)
val rtext_editor_get_language : rid -> string

(** R_TRUE makes the editor an editor of Markdown (the "Markdown"
    language; Markdown="true" in XML): the text stays as it is written,
    and what it formats shows while typing, strong text in bold,
    emphasized text in italic, titles in bold, code, links and marks in
    their colors. A label with Rlabel_set_markdown shows the same text
    formatted. R_FALSE removes the language.
*)
val rtext_editor_set_markdown : rid -> bool -> unit

val rtext_editor_get_markdown : rid -> bool

(** Underlines the misspelled words with a wavy line (R_COLOR_SPELLING);
    a right click on one offers corrections (see SPELL CHECKING in
    raven_controls.h). Only the lines shown are checked, again when they
    change. Off by default: it is meant for prose, not for code.
*)
val rtext_editor_set_spell_check : rid -> bool -> unit

val rtext_editor_get_spell_check : rid -> bool

(** Language of the spell checking ("en_US", "fr"...). NULL: the default (Rspell_set_language). *)
val rtext_editor_set_spell_language : rid -> string option -> unit

(** What the language of the editor makes of the character at a
    position: the colors come from it. R_TOKEN_TEXT without a language.
*)
val rtext_editor_get_token : rid -> line:int -> column:int -> int

(** R_FALSE stops the editor from proposing words by itself; Ctrl+Space still does. On by default. *)
val rtext_editor_set_completion : rid -> bool -> unit

(** Proposes words for what is before the cursor, as Ctrl+Space does. *)
val rtext_editor_show_completions : rid -> unit

val rtext_editor_is_completing : rid -> bool

val rtext_editor_set_completion_callback : rid -> r_completion_callback option -> unit ptr -> unit

(** Adds a proposal. Only from a completion callback. Proposals that
    do not start with the prefix are left out; the others keep the order
    they were added in.
    detail A few words shown beside it ("function", "int"), or NULL.
*)
val rtext_editor_add_completion : rid -> string -> string option -> unit

(** Adds a proposal that writes another text than the one it shows
    and is matched on: "Threshold", listed and filtered as such, that
    writes "Threshold(" when chosen. Only from a completion callback.
    insert What replaces the word being typed; NULL or "" is `text`.
*)
val rtext_editor_add_completion_insert : rid -> string -> detail:string option -> insert:string option -> unit

(** R_FALSE leaves the words of the language and the names of the
    text out of the proposals: only the completion callback's are listed
    (a language server that knows better). On by default.
*)
val rtext_editor_set_completion_words : rid -> bool -> unit

(** R_FALSE stops the editor from closing brackets and quotes and
    from indenting after them. On by default; it only acts with a language.
*)
val rtext_editor_set_auto_pairs : rid -> bool -> unit

(** Underlines a part of a line and attaches a message to it, shown
    when the pointer rests there: an error of a compiler, a warning.
    Markers follow their line when text is added or removed above it, and
    go away when their own line is edited.
    to_column -1 for the end of the line.
*)
val rtext_editor_add_marker : rid -> line:int -> from_column:int -> to_column:int -> kind:int -> string -> unit

val rtext_editor_clear_markers : rid -> unit

val rtext_editor_get_marker_count : rid -> int

val rtext_editor_set_hover_callback : rid -> r_text_editor_hover_callback option -> unit ptr -> unit

(** Sets what is searched for, with RSearchFlags, and shows every
    match of the visible text (theme colors R_COLOR_SEARCH_MATCH and
    R_COLOR_SEARCH_CURRENT). A match lies on one line: a query with a line
    break finds nothing. NULL or "" clears the search. The selection does
    not move; Rtext_editor_find_next goes to a match.
*)
val rtext_editor_set_search : rid -> string option -> int -> unit

(** Returns: The text searched for, "" when there is none. *)
val rtext_editor_get_search : rid -> string

(** Returns: The RSearchFlags of the search.

    Compare with [land] and the [Types.r_search_*] constants.
*)
val rtext_editor_get_search_flags : rid -> int

(** Returns: What is wrong with the regular expression searched for (R_SEARCH_REGEX), in English; "" when it is valid. An expression that is not valid finds nothing. *)
val rtext_editor_get_search_error : rid -> string

(** Selects the next match after the selection (or the cursor),
    going on from the start of the text after its end, and scrolls to it.
    Returns R_FALSE when the text has no match.
*)
val rtext_editor_find_next : rid -> bool

(** The same, toward the start: the match before the selection, from the end of the text after its start. *)
val rtext_editor_find_previous : rid -> bool

(** Returns: The number of matches in the whole text. Counted once per change of the text or of the search. *)
val rtext_editor_get_match_count : rid -> int

(** Returns: The index of the selected match (0 for the first in the text), -1 when the selection is not a match. *)
val rtext_editor_get_match_index : rid -> int

(** Where a match is: its line and the columns of its first byte and
    of the byte after it. Returns R_FALSE when `index` is out of range.

    Returns (result, line, from_column, to_column).
*)
val rtext_editor_get_match : rid -> int -> bool * int * int * int

(** Selects a match by its index and scrolls to it. Returns R_FALSE when `index` is out of range. *)
val rtext_editor_select_match : rid -> int -> bool

(** Replaces the selected match by `replacement` (where $1 is a
    group of a regular expression: R_SEARCH_REGEX), as one step of the
    history, then selects the next match. When the selection is not a
    match, only selects the next one (the user sees what will be replaced).
    Returns R_TRUE when something was replaced. As with
    Rtext_editor_insert_text, the changed callback is called.
*)
val rtext_editor_replace : rid -> string -> bool

(** Replaces every match by `replacement`, as a single step of the
    history (one undo puts them all back). Returns the number of matches
    replaced.
*)
val rtext_editor_replace_all : rid -> string -> int

(** Opens the find bar of the editor (Ctrl+F), with the row to
    replace when `replace` is R_TRUE (Ctrl+H), and gives it the keyboard.
    Text selected on one line becomes the text searched for.
    Its texts are English unless the locale has the keys Raven.Find,
    Raven.Replace, Raven.ReplaceAll, Raven.FindNoResults, Raven.FindCount
    ("{0} of {1}"), Raven.FindMatchCase, Raven.FindWholeWord,
    Raven.FindPrevious, Raven.FindNext, Raven.FindClose and
    Raven.FindToggleReplace.
*)
val rtext_editor_show_find : rid -> bool -> unit

(** Closes the find bar; the matches are no longer shown, F3 still goes to the next one. *)
val rtext_editor_hide_find : rid -> unit

val rtext_editor_is_find_shown : rid -> bool

(** R_FALSE removes the find bar and its keys (Ctrl+F, Ctrl+H, F3,
    Cmd+G), which then go to the shortcuts of the window: for an
    application with its own search, built on Rtext_editor_set_search. On
    by default. XML: FindBar="false".
*)
val rtext_editor_set_find_bar : rid -> bool -> unit

(** Color of a kind of token in the theme in use, instead of the
    one Raven picks for dark and for light themes. Theme files set them
    with <Syntax Keyword="#FF7AB2" String="..."/>.
*)
val rtheme_set_token_color : int -> r:float -> g:float -> b:float -> a:float -> unit

(** Returns (r, g, b, a). *)
val rtheme_get_token_color : int -> float * float * float * float

(** Back to the colors Raven picks. *)
val rtheme_clear_token_colors : unit -> unit

val rtext_editor_set_changed_callback : rid -> r_text_editor_changed_callback option -> unit ptr -> unit

val rrich_text_editor_create : unit -> rid

(** Replaces the document with Markdown (CommonMark: titles, lists, quotes, code, emphasis, links; <u> for underlined). Clears the history. XML: the text inside the element, or Markdown. *)
val rrich_text_editor_set_markdown : rid -> string -> unit

(** The document as Markdown; set_markdown gives the same document back. Valid until the next call. *)
val rrich_text_editor_get_markdown : rid -> string

(** Replaces the document with HTML, keeping what it can hold. Clears the history. XML: Html. *)
val rrich_text_editor_set_html : rid -> string -> unit

(** The document as HTML (a fragment: h1-h3, p, ul / ol / li, blockquote, pre, strong, em, u, s, code, a). Valid until the next call. *)
val rrich_text_editor_get_html : rid -> string

(** Replaces the document with plain text: a paragraph per line. Clears the history. *)
val rrich_text_editor_set_text : rid -> string -> unit

(** The text without its looks, a line per paragraph. Valid until the next call. *)
val rrich_text_editor_get_text : rid -> string

(** Types plain text in place of the selection, as one step of the history (the changed callback is called). *)
val rrich_text_editor_insert_text : rid -> string -> unit

(** Puts HTML in place of the selection, as pasting it would (one step of the history). *)
val rrich_text_editor_insert_html : rid -> string -> unit

(** Puts Markdown in place of the selection (one step of the history). *)
val rrich_text_editor_insert_markdown : rid -> string -> unit

val rrich_text_editor_get_paragraph_count : rid -> int

(** The text of a paragraph, without its looks. Valid until the next call. *)
val rrich_text_editor_get_paragraph_text : rid -> int -> string

val rrich_text_editor_get_paragraph_block : rid -> int -> int

(** How deep an item of a list is (0: not in another list). *)
val rrich_text_editor_get_paragraph_indent : rid -> int -> int

(** The looks (RRichTextStyle) of the character at `offset` of a paragraph. *)
val rrich_text_editor_get_style_at : rid -> paragraph:int -> offset:int -> int

(** Selects from the anchor to the caret (equal: no selection, the caret there). *)
val rrich_text_editor_set_selection : rid -> anchor_paragraph:int -> anchor_offset:int -> caret_paragraph:int -> caret_offset:int -> unit

(** Returns (anchor_paragraph, anchor_offset, caret_paragraph, caret_offset). *)
val rrich_text_editor_get_selection : rid -> int * int * int * int

val rrich_text_editor_select_all : rid -> unit

(** The selected text, without its looks. Valid until the next call. *)
val rrich_text_editor_get_selected_text : rid -> string

(** Turns looks (RRichTextStyle, R_RICH_TEXT_LINK aside) on or off
    over the selection; with no selection, for what is typed next at the
    caret.
*)
val rrich_text_editor_set_style : rid -> int -> bool -> unit

(** Turns a look off where all the selection has it, else on (Ctrl+B...). *)
val rrich_text_editor_toggle_style : rid -> int -> unit

(** The looks the whole selection has (with no selection: those
    that what is typed will have), R_RICH_TEXT_LINK when some of it is a link.
*)
val rrich_text_editor_get_style : rid -> int

(** Makes the paragraphs of the selection of a kind. Lines of code lose their looks. *)
val rrich_text_editor_set_block : rid -> int -> unit

(** The kind of the paragraph of the caret. *)
val rrich_text_editor_get_block : rid -> int

(** Indents (`levels` > 0) or outdents the items of lists of the selection (Tab, Shift+Tab). *)
val rrich_text_editor_indent : rid -> int -> unit

(** Makes the selection a link to `url` (NULL or "": no link any
    more). With no selection: the link the caret is in; outside of any, the
    address is typed as a link.
*)
val rrich_text_editor_set_link : rid -> string option -> unit

(** The address of the link at the caret (or at the start of the selection), NULL when there is none. *)
val rrich_text_editor_get_link : rid -> string option

(** Opens the bar where the address of the link of the selection is typed (Ctrl+K). *)
val rrich_text_editor_edit_link : rid -> unit

val rrich_text_editor_undo : rid -> bool

val rrich_text_editor_redo : rid -> bool

val rrich_text_editor_can_undo : rid -> bool

val rrich_text_editor_can_redo : rid -> bool

val rrich_text_editor_clear_history : rid -> unit

(** The text can be selected and copied, not changed; links follow on a plain click. XML: ReadOnly. *)
val rrich_text_editor_set_read_only : rid -> bool -> unit

val rrich_text_editor_is_read_only : rid -> bool

(** Text shown while the document is empty. XML: Placeholder. *)
val rrich_text_editor_set_placeholder : rid -> string -> unit

(** Shows or hides the toolbar (shown by default). XML: Toolbar. *)
val rrich_text_editor_set_toolbar : rid -> bool -> unit

val rrich_text_editor_get_toolbar : rid -> bool

(** Formats what is typed as Markdown ("# ", "- ", **bold**...), on by default. XML: MarkdownShortcuts. *)
val rrich_text_editor_set_markdown_shortcuts : rid -> bool -> unit

(** Underlines the misspelled words (off by default; widgets/spelling.c, as TextEditor). XML: SpellCheck, SpellLanguage. *)
val rrich_text_editor_set_spell_check : rid -> bool -> unit

val rrich_text_editor_set_spell_language : rid -> string -> unit

(** The font of the text (titles are made from it, code is in the monospace font) and its size (0: the theme's). XML: Font, TextSize. *)
val rrich_text_editor_set_font : editor:rid -> font:rid -> float -> unit

(** Scrolls so that the caret is seen. *)
val rrich_text_editor_scroll_to_caret : rid -> unit

val rrich_text_editor_set_changed_callback : rid -> r_rich_text_changed_callback option -> unit ptr -> unit

(** Called when the selection or the caret moved (to update a toolbar of the application). *)
val rrich_text_editor_set_selection_callback : rid -> r_rich_text_changed_callback option -> unit ptr -> unit

val rrich_text_editor_set_link_callback : rid -> r_rich_text_link_callback option -> unit ptr -> unit
