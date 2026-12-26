(* Generated from the C headers by tools/bindgen (Raven 0.3): do not edit. *)
[@@@warning "-33"]

(** text Initial content, or NULL. *)
val create : string option -> (Types.widget, Error.t) result

(** Replaces the whole text. The history of undo is cleared; the changed callback is not called. *)
val set_text : Types.widget -> string -> unit

(** Returns: The whole text, lines separated by '\n'. Valid until the next call or the next edit. *)
val get_text : Types.widget -> string

(** Returns: The number of bytes of Rtext_editor_get_text. *)
val get_length : Types.widget -> int

val get_line_count : Types.widget -> int

(** Returns: One line, without its line break. Valid until the next edit. NULL when `line` is out of range. *)
val get_line : Types.widget -> int -> string option

(** Types a text at the cursor, replacing the selection, as the user
    would (at every cursor when there are several): it can be undone and
    the changed callback is called.
*)
val insert_text : Types.widget -> string -> unit

val set_cursor : Types.widget -> line:int -> column:int -> unit

val get_cursor : Types.widget -> int * int

(** Selects from one position to another; the cursor is on the second. *)
val select : Types.widget -> from_line:int -> from_column:int -> to_line:int -> to_column:int -> unit

val select_all : Types.widget -> unit

(** Start and end of the selection, in the order of the text. Returns R_FALSE when nothing is selected. *)
val get_selection : Types.widget -> bool * int * int * int * int

(** Returns: The selected text, "" when there is none. Valid until the next call or the next edit. *)
val get_selected_text : Types.widget -> string

(** Scrolls so that a line is visible. *)
val scroll_to_line : Types.widget -> int -> unit

(** Adds a cursor (a caret) to the editor; the main cursor stays
    the main one. A cursor over another one, or at the place of another
    caret, becomes one with it. Rtext_editor_set_cursor,
    Rtext_editor_select and Rtext_editor_set_text go back to one cursor.
*)
val add_cursor : Types.widget -> line:int -> column:int -> unit

(** Adds a cursor that selects from one position to another (its caret on the second). *)
val add_selection : Types.widget -> from_line:int -> from_column:int -> to_line:int -> to_column:int -> unit

(** Returns: The number of cursors, the main one included (1 at least). *)
val get_cursor_count : Types.widget -> int

(** A cursor by its index, in the order of the text (0 for the
    first): its caret and the anchor of its selection (the same position
    when nothing is selected). Returns R_FALSE when `index` is out of range.
*)
val get_cursor_at : Types.widget -> int -> bool * int * int * int * int

(** Returns: The index of the main cursor, in the order of Rtext_editor_get_cursor_at. *)
val get_main_cursor : Types.widget -> int

(** Back to the main cursor alone, as Escape does. *)
val clear_cursors : Types.widget -> unit

(** What Ctrl+D does: with nothing selected, selects the word at
    each caret; else adds a cursor on the next occurrence of the main
    selection (with its case, a whole word when it was selected so) that no
    cursor selects, going on from the start of the text. Returns R_FALSE
    when there is none.
*)
val add_next_occurrence : Types.widget -> bool

(** What Ctrl+Shift+L does: a cursor on every occurrence of the main selection (or of the word at the caret). Returns their number. *)
val select_all_occurrences : Types.widget -> int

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
val fold : Types.widget -> int -> bool

(** Unfolds the region that starts at a line, or what hides it. Returns R_FALSE when nothing was folded there. *)
val unfold : Types.widget -> int -> bool

(** Folds every region, those inside others too. *)
val fold_all : Types.widget -> unit

val unfold_all : Types.widget -> unit

(** Returns: R_TRUE when a folded region starts at this line. *)
val is_folded : Types.widget -> int -> bool

(** Returns: R_TRUE when the line is hidden in a folded region. *)
val is_line_hidden : Types.widget -> int -> bool

(** Returns: The last line of the region that starts at a line (folded or not), -1 when it starts none. *)
val get_fold_end : Types.widget -> int -> int

(** R_FALSE unfolds everything and stops folding: no markers, and
    Ctrl+Shift+[ / ] go to the shortcuts of the window. On by default.
    XML: Folding="false".
*)
val set_folding : Types.widget -> bool -> unit

val get_folding : Types.widget -> bool

val undo : Types.widget -> unit

val redo : Types.widget -> unit

val can_undo : Types.widget -> bool

val can_redo : Types.widget -> bool

(** A read-only editor can still be scrolled, selected and copied. *)
val set_read_only : Types.widget -> bool -> unit

(** Long lines continue on the next row instead of scrolling sideways. Off by default. *)
val set_word_wrap : Types.widget -> bool -> unit

(** Shows the line numbers in a margin. Off by default. *)
val set_line_numbers : Types.widget -> bool -> unit

(** Width of a tab, in spaces (4 by default). *)
val set_tab_size : Types.widget -> int -> unit

(** R_TRUE makes the Tab key insert spaces instead of a tab character. Off by default. *)
val set_tab_inserts_spaces : Types.widget -> bool -> unit

(** The same as Rtext_editor_set_language with "XML", "C" or NULL. *)
val set_syntax : Types.widget -> Types.Syntax.t -> unit

(** font R_INVALID_ID uses the font of the theme (or the fixed-width
    font, with a language).
    size 0 uses the font size of the theme.
*)
val set_font : editor:Types.widget -> font:Types.font option -> float -> unit

(** Text shown, dimmed, while the editor is empty. *)
val set_placeholder : Types.widget -> string -> unit

(** Zoom of the text: a factor of its font size, 1 = 100 % (0.5 .. 4).
    The user zooms with Ctrl + wheel (around the pointer), Ctrl + '+',
    Ctrl + '-' and Ctrl + 0 (back to 100 %), keypad included. Set by the
    program, the top of the view stays and the zoom callback is not called.
    XML: Zoom="1.25".
*)
val set_zoom : Types.widget -> float -> unit

val get_zoom : Types.widget -> float

(** R_FALSE: Ctrl + wheel and the keys do not zoom (the wheel scrolls). On by default. XML: Zoomable="false". *)
val set_zoomable : Types.widget -> bool -> unit

val language_get_count : unit -> int

val language_get_name : int -> string option

(** Returns: The name of the language of a file, from its extension, or NULL. *)
val language_for_file : string -> string option

(** Gives the editor a language, by name ("C++", "Python"...), by
    another usual name ("cpp", "js") or by the extension of its files
    ("rs"). NULL or "" removes it. An editor with a language uses the
    fixed-width font unless it was given a font.
*)
val set_language : Types.widget -> string option -> unit

(** Returns: The name of the language of the editor, or "". *)
val get_language : Types.widget -> string

(** R_TRUE makes the editor an editor of Markdown (the "Markdown"
    language; Markdown="true" in XML): the text stays as it is written,
    and what it formats shows while typing, strong text in bold,
    emphasized text in italic, titles in bold, code, links and marks in
    their colors. A label with Rlabel_set_markdown shows the same text
    formatted. R_FALSE removes the language.
*)
val set_markdown : Types.widget -> bool -> unit

val get_markdown : Types.widget -> bool

(** Underlines the misspelled words with a wavy line (R_COLOR_SPELLING);
    a right click on one offers corrections (see SPELL CHECKING in
    raven_controls.h). Only the lines shown are checked, again when they
    change. Off by default: it is meant for prose, not for code.
*)
val set_spell_check : Types.widget -> bool -> unit

val get_spell_check : Types.widget -> bool

(** Language of the spell checking ("en_US", "fr"...). NULL: the default (Rspell_set_language). *)
val set_spell_language : Types.widget -> string option -> unit

(** What the language of the editor makes of the character at a
    position: the colors come from it. R_TOKEN_TEXT without a language.
*)
val get_token : Types.widget -> line:int -> column:int -> Types.Token.t

(** R_FALSE stops the editor from proposing words by itself; Ctrl+Space still does. On by default. *)
val set_completion : Types.widget -> bool -> unit

(** Proposes words for what is before the cursor, as Ctrl+Space does. *)
val show_completions : Types.widget -> unit

val is_completing : Types.widget -> bool

(** Adds a proposal. Only from a completion callback. Proposals that
    do not start with the prefix are left out; the others keep the order
    they were added in.
    detail A few words shown beside it ("function", "int"), or NULL.
*)
val add_completion : Types.widget -> string -> string option -> unit

(** Adds a proposal that writes another text than the one it shows
    and is matched on: "Threshold", listed and filtered as such, that
    writes "Threshold(" when chosen. Only from a completion callback.
    insert What replaces the word being typed; NULL or "" is `text`.
*)
val add_completion_insert : Types.widget -> string -> detail:string option -> insert:string option -> unit

(** R_FALSE leaves the words of the language and the names of the
    text out of the proposals: only the completion callback's are listed
    (a language server that knows better). On by default.
*)
val set_completion_words : Types.widget -> bool -> unit

(** R_FALSE stops the editor from closing brackets and quotes and
    from indenting after them. On by default; it only acts with a language.
*)
val set_auto_pairs : Types.widget -> bool -> unit

(** Underlines a part of a line and attaches a message to it, shown
    when the pointer rests there: an error of a compiler, a warning.
    Markers follow their line when text is added or removed above it, and
    go away when their own line is edited.
    to_column -1 for the end of the line.
*)
val add_marker : Types.widget -> line:int -> from_column:int -> to_column:int -> kind:Types.Marker_kind.t -> string -> unit

val clear_markers : Types.widget -> unit

val get_marker_count : Types.widget -> int

(** Sets what is searched for, with RSearchFlags, and shows every
    match of the visible text (theme colors R_COLOR_SEARCH_MATCH and
    R_COLOR_SEARCH_CURRENT). A match lies on one line: a query with a line
    break finds nothing. NULL or "" clears the search. The selection does
    not move; Rtext_editor_find_next goes to a match.
*)
val set_search : Types.widget -> string option -> Types.Search_flags.t -> unit

(** Returns: The text searched for, "" when there is none. *)
val get_search : Types.widget -> string

(** Returns: The RSearchFlags of the search. *)
val get_search_flags : Types.widget -> Types.Search_flags.t

(** Returns: What is wrong with the regular expression searched for (R_SEARCH_REGEX), in English; "" when it is valid. An expression that is not valid finds nothing. *)
val get_search_error : Types.widget -> string

(** Selects the next match after the selection (or the cursor),
    going on from the start of the text after its end, and scrolls to it.
    Returns R_FALSE when the text has no match.
*)
val find_next : Types.widget -> bool

(** The same, toward the start: the match before the selection, from the end of the text after its start. *)
val find_previous : Types.widget -> bool

(** Returns: The number of matches in the whole text. Counted once per change of the text or of the search. *)
val get_match_count : Types.widget -> int

(** Returns: The index of the selected match (0 for the first in the text), -1 when the selection is not a match. *)
val get_match_index : Types.widget -> int

(** Where a match is: its line and the columns of its first byte and
    of the byte after it. Returns R_FALSE when `index` is out of range.
*)
val get_match : Types.widget -> int -> bool * int * int * int

(** Selects a match by its index and scrolls to it. Returns R_FALSE when `index` is out of range. *)
val select_match : Types.widget -> int -> bool

(** Replaces the selected match by `replacement` (where $1 is a
    group of a regular expression: R_SEARCH_REGEX), as one step of the
    history, then selects the next match. When the selection is not a
    match, only selects the next one (the user sees what will be replaced).
    Returns R_TRUE when something was replaced. As with
    Rtext_editor_insert_text, the changed callback is called.
*)
val replace : Types.widget -> string -> bool

(** Replaces every match by `replacement`, as a single step of the
    history (one undo puts them all back). Returns the number of matches
    replaced.
*)
val replace_all : Types.widget -> string -> int

(** Opens the find bar of the editor (Ctrl+F), with the row to
    replace when `replace` is R_TRUE (Ctrl+H), and gives it the keyboard.
    Text selected on one line becomes the text searched for.
    Its texts are English unless the locale has the keys Raven.Find,
    Raven.Replace, Raven.ReplaceAll, Raven.FindNoResults, Raven.FindCount
    ("{0} of {1}"), Raven.FindMatchCase, Raven.FindWholeWord,
    Raven.FindPrevious, Raven.FindNext, Raven.FindClose and
    Raven.FindToggleReplace.
*)
val show_find : Types.widget -> bool -> unit

(** Closes the find bar; the matches are no longer shown, F3 still goes to the next one. *)
val hide_find : Types.widget -> unit

val is_find_shown : Types.widget -> bool

(** R_FALSE removes the find bar and its keys (Ctrl+F, Ctrl+H, F3,
    Cmd+G), which then go to the shortcuts of the window: for an
    application with its own search, built on Rtext_editor_set_search. On
    by default. XML: FindBar="false".
*)
val set_find_bar : Types.widget -> bool -> unit

(** Color of a kind of token in the theme in use, instead of the
    one Raven picks for dark and for light themes. Theme files set them
    with <Syntax Keyword="#FF7AB2" String="..."/>.
*)
val theme_set_token_color : Types.Token.t -> r:float -> g:float -> b:float -> a:float -> unit

val theme_get_token_color : Types.Token.t -> float * float * float * float

(** Back to the colors Raven picks. *)
val theme_clear_token_colors : unit -> unit

val rich_text_editor_create : unit -> (Types.widget, Error.t) result

(** Replaces the document with Markdown (CommonMark: titles, lists, quotes, code, emphasis, links; <u> for underlined). Clears the history. XML: the text inside the element, or Markdown. *)
val rich_text_editor_set_markdown : Types.widget -> string -> unit

(** The document as Markdown; set_markdown gives the same document back. Valid until the next call. *)
val rich_text_editor_get_markdown : Types.widget -> string

(** Replaces the document with HTML, keeping what it can hold. Clears the history. XML: Html. *)
val rich_text_editor_set_html : Types.widget -> string -> unit

(** The document as HTML (a fragment: h1-h3, p, ul / ol / li, blockquote, pre, strong, em, u, s, code, a). Valid until the next call. *)
val rich_text_editor_get_html : Types.widget -> string

(** Replaces the document with plain text: a paragraph per line. Clears the history. *)
val rich_text_editor_set_text : Types.widget -> string -> unit

(** The text without its looks, a line per paragraph. Valid until the next call. *)
val rich_text_editor_get_text : Types.widget -> string

(** Types plain text in place of the selection, as one step of the history (the changed callback is called). *)
val rich_text_editor_insert_text : Types.widget -> string -> unit

(** Puts HTML in place of the selection, as pasting it would (one step of the history). *)
val rich_text_editor_insert_html : Types.widget -> string -> unit

(** Puts Markdown in place of the selection (one step of the history). *)
val rich_text_editor_insert_markdown : Types.widget -> string -> unit

val rich_text_editor_get_paragraph_count : Types.widget -> int

(** The text of a paragraph, without its looks. Valid until the next call. *)
val rich_text_editor_get_paragraph_text : Types.widget -> int -> string

val rich_text_editor_get_paragraph_block : Types.widget -> int -> Types.Rich_text_block.t

(** How deep an item of a list is (0: not in another list). *)
val rich_text_editor_get_paragraph_indent : Types.widget -> int -> int

(** The looks (RRichTextStyle) of the character at `offset` of a paragraph. *)
val rich_text_editor_get_style_at : Types.widget -> paragraph:int -> offset:int -> Types.Rich_text_style.t

(** Selects from the anchor to the caret (equal: no selection, the caret there). *)
val rich_text_editor_set_selection : Types.widget -> anchor_paragraph:int -> anchor_offset:int -> caret_paragraph:int -> caret_offset:int -> unit

val rich_text_editor_get_selection : Types.widget -> int * int * int * int

val rich_text_editor_select_all : Types.widget -> unit

(** The selected text, without its looks. Valid until the next call. *)
val rich_text_editor_get_selected_text : Types.widget -> string

(** Turns looks (RRichTextStyle, R_RICH_TEXT_LINK aside) on or off
    over the selection; with no selection, for what is typed next at the
    caret.
*)
val rich_text_editor_set_style : Types.widget -> Types.Rich_text_style.t -> bool -> unit

(** Turns a look off where all the selection has it, else on (Ctrl+B...). *)
val rich_text_editor_toggle_style : Types.widget -> Types.Rich_text_style.t -> unit

(** The looks the whole selection has (with no selection: those
    that what is typed will have), R_RICH_TEXT_LINK when some of it is a link.
*)
val rich_text_editor_get_style : Types.widget -> Types.Rich_text_style.t

(** Makes the paragraphs of the selection of a kind. Lines of code lose their looks. *)
val rich_text_editor_set_block : Types.widget -> Types.Rich_text_block.t -> unit

(** The kind of the paragraph of the caret. *)
val rich_text_editor_get_block : Types.widget -> Types.Rich_text_block.t

(** Indents (`levels` > 0) or outdents the items of lists of the selection (Tab, Shift+Tab). *)
val rich_text_editor_indent : Types.widget -> int -> unit

(** Makes the selection a link to `url` (NULL or "": no link any
    more). With no selection: the link the caret is in; outside of any, the
    address is typed as a link.
*)
val rich_text_editor_set_link : Types.widget -> string option -> unit

(** The address of the link at the caret (or at the start of the selection), NULL when there is none. *)
val rich_text_editor_get_link : Types.widget -> string option

(** Opens the bar where the address of the link of the selection is typed (Ctrl+K). *)
val rich_text_editor_edit_link : Types.widget -> unit

val rich_text_editor_undo : Types.widget -> bool

val rich_text_editor_redo : Types.widget -> bool

val rich_text_editor_can_undo : Types.widget -> bool

val rich_text_editor_can_redo : Types.widget -> bool

val rich_text_editor_clear_history : Types.widget -> unit

(** The text can be selected and copied, not changed; links follow on a plain click. XML: ReadOnly. *)
val rich_text_editor_set_read_only : Types.widget -> bool -> unit

val rich_text_editor_is_read_only : Types.widget -> bool

(** Text shown while the document is empty. XML: Placeholder. *)
val rich_text_editor_set_placeholder : Types.widget -> string -> unit

(** Shows or hides the toolbar (shown by default). XML: Toolbar. *)
val rich_text_editor_set_toolbar : Types.widget -> bool -> unit

val rich_text_editor_get_toolbar : Types.widget -> bool

(** Formats what is typed as Markdown ("# ", "- ", **bold**...), on by default. XML: MarkdownShortcuts. *)
val rich_text_editor_set_markdown_shortcuts : Types.widget -> bool -> unit

(** Underlines the misspelled words (off by default; widgets/spelling.c, as TextEditor). XML: SpellCheck, SpellLanguage. *)
val rich_text_editor_set_spell_check : Types.widget -> bool -> unit

val rich_text_editor_set_spell_language : Types.widget -> string -> unit

(** The font of the text (titles are made from it, code is in the monospace font) and its size (0: the theme's). XML: Font, TextSize. *)
val rich_text_editor_set_font : editor:Types.widget -> font:Types.font option -> float -> unit

(** Scrolls so that the caret is seen. *)
val rich_text_editor_scroll_to_caret : Types.widget -> unit
