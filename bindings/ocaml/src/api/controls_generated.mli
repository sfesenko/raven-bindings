(* Generated from the C headers by tools/bindgen (Raven 0.3): do not edit. *)
[@@@warning "-33"]

(** Shortcut for Rwidget_create(R_WIDGET_LABEL) + Rlabel_set_text. *)
val label_create : string -> (Types.widget, Error.t) result

(** Sets the text. '\n' starts a new line. *)
val label_set_text : Types.widget -> string -> unit

val label_get_text : Types.widget -> string

(** R_INVALID_ID uses the theme font. *)
val label_set_font : label:Types.widget -> font:Types.font option -> unit

(** Font size in logical units. 0 uses R_METRIC_FONT_SIZE. *)
val label_set_text_size : Types.widget -> float -> unit

val label_set_text_align : Types.widget -> Types.Text_align.t -> unit

(** R_TRUE wraps the text on the width given by the parent. *)
val label_set_wrap : Types.widget -> bool -> unit

(** Text color (R_COLOR_TEXT of this widget). *)
val label_set_color : Types.widget -> r:float -> g:float -> b:float -> a:float -> unit

(** R_TRUE reads the text as Markdown and shows it formatted
    (Markdown="true" in XML):

      # titles, **strong**, *emphasis*, `code`, ~~struck~~, [links](url),
      lists and lists in lists, - [x] task lists, > quotes, --- rules,
      | tables |, images alone on their line, and ``` blocks of code with
      the colors of their language (```c, ```python...: the languages of
      the text editor, raven_text_editor.h).

    The text wraps on the width of the label unless Rlabel_set_wrap said
    otherwise; put the label in a scroll box for a long document. Strong
    and emphasized text use the bold and italic of the font
    (Rfont_set_variant), which Raven derives from the font itself when it
    was given none. The colors come from the theme: R_COLOR_LINK,
    R_COLOR_CODE, R_COLOR_SEPARATOR, R_COLOR_ACCENT.
*)
val label_set_markdown : Types.widget -> bool -> unit

val label_get_markdown : Types.widget -> bool

(** Markdown: draws the blocks of code whose language is "mermaid"
    as diagrams (on by default; see MERMAID VIEW in raven_tools.h). Off,
    they are shown as code. A diagram wider than the label is scaled down.
*)
val label_set_mermaid : Types.widget -> bool -> unit

val label_get_mermaid : Types.widget -> bool

(** Markdown: shows a floating copy button in the top-right corner
    of fenced code blocks (on by default; CodeCopy="false" in XML turns it
    off). Clicking it copies the raw code of the block to the clipboard.
*)
val label_set_code_copy : Types.widget -> bool -> unit

val label_get_code_copy : Types.widget -> bool

(** The text of a Markdown label without its marks, as a reader sees it. Valid until the next call. *)
val label_get_plain_text : Types.widget -> string

(** R_TRUE lets the user select the text of the label with the
    mouse, as on a web page (Selectable="true" in XML): drag to select, a
    double click selects a word, a triple click a paragraph, Shift + click
    extends the selection; then Ctrl+C (Cmd+C) copies it and Ctrl+A selects
    everything. A click elsewhere takes the selection away. Plain and
    Markdown labels alike: a copy of a Markdown label is its text without
    the marks, and its links are still clicked, not selected. The label
    takes the mouse (what holds it no longer receives the clicks on it) and
    the keyboard after a click; Tab passes it by. Default R_FALSE.
*)
val label_set_selectable : Types.widget -> bool -> unit

val label_get_selectable : Types.widget -> bool

(** The text selected, as Ctrl+C copies it ("" when nothing is). Valid until the next call. *)
val label_get_selected_text : Types.widget -> string

(** Selects the whole text of a selectable label. *)
val label_select_all : Types.widget -> unit

val label_clear_selection : Types.widget -> unit

(** Shortcut for Rwidget_create(R_WIDGET_BUTTON) + Rbutton_set_text. *)
val button_create : string -> (Types.widget, Error.t) result

(** Sets the content of the button to a label. A button can instead
    hold any single child widget (Rwidget_add_child), e.g. an HBox with an icon.
*)
val button_set_text : Types.widget -> string -> unit

val button_set_style : Types.widget -> Types.Button_style.t -> unit

val checkbox_create : string -> (Types.widget, Error.t) result

val checkbox_set_text : Types.widget -> string -> unit

val checkbox_get_text : Types.widget -> string

val checkbox_set_checked : Types.widget -> bool -> unit

val checkbox_is_checked : Types.widget -> bool

val checkbox_set_style : Types.widget -> Types.Checkbox_style.t -> unit

val slider_set_range : Types.widget -> minimum:float -> maximum:float -> unit

val slider_set_value : Types.widget -> float -> unit

val slider_get_value : Types.widget -> float

(** The range given with Rslider_set_range and the step (NULL for what is not wanted). *)
val slider_get_range : Types.widget -> float * float * float

(** Snaps the value to multiples of `step`. 0 = continuous (default). *)
val slider_set_step : Types.widget -> float -> unit

val slider_set_orientation : Types.widget -> Types.Orientation.t -> unit

(** Progress between 0 and 1. *)
val progress_bar_set_value : Types.widget -> float -> unit

val progress_bar_get_value : Types.widget -> float

val image_set_texture : image:Types.widget -> texture:Types.texture option -> unit

(** Color the image is multiplied by (white by default). An SVG in
    currentColor (Ricon_get, Rtexture_create_from_svg) is drawn in the color of
    the text around it until a tint is given; then in the tint. XML: Tint.
*)
val image_set_tint_color : Types.widget -> r:float -> g:float -> b:float -> a:float -> unit

(** R_TRUE: the image is tinted with the text color around it (white icons that follow the theme). XML: TintText. *)
val image_set_tint_text : Types.widget -> bool -> unit

val image_set_stretch : Types.widget -> Types.Stretch.t -> unit

(** Part of the texture to show, in UV coordinates. Default: 0, 0, 1, 1. *)
val image_set_region : Types.widget -> min_u:float -> min_v:float -> max_u:float -> max_v:float -> unit

val image_set_corner_radius : Types.widget -> float -> unit

(** R_TRUE when the texture of the image is an animated GIF or APNG (two frames or more). *)
val image_is_animated : Types.widget -> bool

(** Returns: The frames of its animation; 1 for a still image, 0 without a texture. *)
val image_get_frame_count : Types.widget -> int

(** Returns: The seconds one play of its animation lasts (0 for a still image). *)
val image_get_duration : Types.widget -> float

(** Returns: The seconds a frame of its animation is shown (0 for a frame that does not exist). *)
val image_get_frame_delay : Types.widget -> int -> float

(** Plays the animation from the frame it is on (from the first
    again when it had finished). An Image plays as soon as it is given an
    animated texture, unless XML says Animate="false".
*)
val image_play : Types.widget -> unit

(** Stops the animation on the frame it is on. *)
val image_pause : Types.widget -> unit

(** Stops the animation and shows its first frame. *)
val image_stop : Types.widget -> unit

val image_is_playing : Types.widget -> bool

(** Shows a frame (from 0), playing on from it if it plays. *)
val image_set_frame : Types.widget -> int -> unit

val image_get_frame : Types.widget -> int

(** How many times the animation plays before it stops on its last
    frame: 0 forever, -1 what the file says (the default). XML: Loop
    (a number; also Forever, Once).
*)
val image_set_loop_count : Types.widget -> int -> unit

(** Returns: The plays of the animation (0: forever), the file's unless it was set. *)
val image_get_loop_count : Types.widget -> int

(** A LottieView with no animation; it plays the one it is given (Rlottie_view_load_file). *)
val lottie_view_create : unit -> (Types.widget, Error.t) result

(** Loads a Lottie file (.json) and plays it from its start unless
    autoplay is off. XML: Source (relative to the XML file).
    Returns: R_FALSE when it cannot be read or is not a Lottie animation (Rlottie_view_get_error); the view is then empty.
*)
val lottie_view_load_file : Types.widget -> string -> bool

(** R_TRUE when the view holds an animation. *)
val lottie_view_is_loaded : Types.widget -> bool

(** Returns: Why the last load failed (with the byte of the JSON where it went wrong), or "". *)
val lottie_view_get_error : Types.widget -> string

(** Returns: The name the file gives the animation ("nm"), or "". *)
val lottie_view_get_name : Types.widget -> string

(** Plays from the frame it is on (from the start of its segment again when it had completed). *)
val lottie_view_play : Types.widget -> unit

(** Stops on the frame it is on. *)
val lottie_view_pause : Types.widget -> unit

(** Stops and goes back to the start of its segment (its end, played backwards). *)
val lottie_view_stop : Types.widget -> unit

val lottie_view_is_playing : Types.widget -> bool

(** R_FALSE: an animation loaded waits for Rlottie_view_play (default R_TRUE). XML: AutoPlay. *)
val lottie_view_set_autoplay : Types.widget -> bool -> unit

(** Shows a frame (from 0 to Rlottie_view_get_frame_count; fractions allowed), playing on from it if it plays. XML: Frame. *)
val lottie_view_set_frame : Types.widget -> float -> unit

val lottie_view_get_frame : Types.widget -> float

(** Shows the frame at `progress` (0..1) of its segment. XML: Progress. *)
val lottie_view_set_progress : Types.widget -> float -> unit

val lottie_view_get_progress : Types.widget -> float

(** R_TRUE (the default): it starts its segment again when it reaches its end; R_FALSE: it stops there. XML: Loop. *)
val lottie_view_set_loop : Types.widget -> bool -> unit

val lottie_view_get_loop : Types.widget -> bool

(** Speed of the playback (1: as the file says, 2: twice as fast, negative: backwards). XML: Speed. *)
val lottie_view_set_speed : Types.widget -> float -> unit

val lottie_view_get_speed : Types.widget -> float

(** Plays only the frames from `from_frame` to `to_frame` (an intro,
    then a loop of its middle). `to_frame` <= `from_frame` plays the whole
    animation again. XML: Segment="from, to".
*)
val lottie_view_set_segment : Types.widget -> from_frame:float -> to_frame:float -> unit

val lottie_view_get_segment : Types.widget -> float * float

(** Returns: The frames of the animation (its end frame); 0 without an animation. *)
val lottie_view_get_frame_count : Types.widget -> float

(** Returns: The frames per second of the animation. *)
val lottie_view_get_frame_rate : Types.widget -> float

(** Returns: The seconds one play of the whole animation lasts at speed 1. *)
val lottie_view_get_duration : Types.widget -> float

(** The size of the animation, in its units (the size the view asks for unless it is given one). *)
val lottie_view_get_size : Types.widget -> float * float

(** How the animation fits the view (default R_STRETCH_FIT), as an Image. XML: Stretch. *)
val lottie_view_set_stretch : Types.widget -> Types.Stretch.t -> unit

val text_input_set_text : Types.widget -> string -> unit

val text_input_get_text : Types.widget -> string

(** Dimmed text shown while the input is empty. *)
val text_input_set_placeholder : Types.widget -> string -> unit

val text_input_set_password : Types.widget -> bool -> unit

val text_input_is_password : Types.widget -> bool

val text_input_is_read_only : Types.widget -> bool

val text_input_set_read_only : Types.widget -> bool -> unit

(** Maximum number of characters. 0 = no limit (default). *)
val text_input_set_max_length : Types.widget -> int -> unit

val text_input_select_all : Types.widget -> unit

(** What it holds: picks the on-screen keyboard on mobile. Default: R_TEXT_INPUT_TYPE_TEXT. *)
val text_input_set_input_type : Types.widget -> Types.Text_input_type.t -> unit

val text_input_get_input_type : Types.widget -> Types.Text_input_type.t

(** The return key of the on-screen keyboard (Done, Next, Search...). Default: R_RETURN_KEY_DEFAULT. *)
val text_input_set_return_key : Types.widget -> Types.Return_key.t -> unit

val text_input_get_return_key : Types.widget -> Types.Return_key.t

(** Underlines the misspelled words with a wavy line (R_COLOR_SPELLING);
    a right click on one offers corrections (see SPELL CHECKING). Off by
    default. A password is never checked.
*)
val text_input_set_spell_check : Types.widget -> bool -> unit

val text_input_get_spell_check : Types.widget -> bool

(** Language of the spell checking ("en_US", "fr"...). NULL: the default (Rspell_set_language). *)
val text_input_set_spell_language : Types.widget -> string option -> unit

(** R_TRUE when the system has a spell checker that Raven can use. *)
val spell_is_supported : unit -> bool

(** The languages the checker has dictionaries for. *)
val spell_get_language_count : unit -> int

val spell_get_language_at : int -> string option

(** The language used when a widget or a call gives none. NULL
    follows the locale again.
    Returns: R_FALSE when the checker has no dictionary for it (the default
    of the system is then used).
*)
val spell_set_language : string option -> bool

(** The code of the language used by default, as the checker names it; "" when there is no checker. *)
val spell_get_language : unit -> string

(** Checks a text. `language` NULL: the default.
    Returns: The number of misspelled words, read with Rspell_get_misspelling.
*)
val spell_check : string -> string option -> int

(** A misspelled word found by the last Rspell_check: bytes [start, end) of its text. *)
val spell_get_misspelling : int -> int * int * int

(** Returns: The number of corrections for a word (best first), read with Rspell_get_suggestion. *)
val spell_suggest : word:string -> language:string -> int

(** A correction found by the last Rspell_suggest; valid until the next call. *)
val spell_get_suggestion : int -> string option

(** Adds a word to the dictionary of the user, which the system keeps (with Hunspell alone: for the session). *)
val spell_learn : word:string -> language:string -> unit

(** The word is no longer a misspelling, in every language, until the application quits. *)
val spell_ignore : string -> unit

val spin_box_set_range : Types.widget -> minimum:float -> maximum:float -> unit

val spin_box_set_value : Types.widget -> float -> unit

val spin_box_get_value : Types.widget -> float

(** The range and the step (NULL for what is not wanted). *)
val spin_box_get_range : Types.widget -> float * float * float

val spin_box_set_step : Types.widget -> float -> unit

(** Digits shown after the decimal point. Default: 2. *)
val spin_box_set_decimals : Types.widget -> int -> unit

(** Step buttons in the looks of Raven too: a down button at the left
    end and an up button at the right end, the value between them (XML
    `Buttons="True"`). A click steps once; holding a button repeats its step.
    The platform looks (Windows, GNOME, macOS) always draw their own buttons.
    Default: R_FALSE (drag to scrub, arrows / wheel to step).
*)
val spin_box_set_buttons : Types.widget -> bool -> unit

val spin_box_get_buttons : Types.widget -> bool

(** Returns: The index of the new item. *)
val combo_box_add_item : Types.widget -> string -> int

val combo_box_clear_items : Types.widget -> unit

val combo_box_get_item_count : Types.widget -> int

val combo_box_get_item_text : Types.widget -> int -> string

(** Selects an item. -1 selects nothing. *)
val combo_box_set_selected : Types.widget -> int -> unit

val combo_box_get_selected : Types.widget -> int

(** R_TRUE: the combo box is a text field with its list: the user
    may type a text that is not one of the items (Editable="true"). The text
    is Rcombo_box_get_text; choosing an item puts its text there. A typed
    text equal to an item selects it, any other selects nothing (-1).
*)
val combo_box_set_editable : Types.widget -> bool -> unit

val combo_box_is_editable : Types.widget -> bool

(** R_TRUE: typing in the combo box filters its list (Searchable="true"):
    the items that contain what was typed, without regard to case or
    accents ("zoe" finds "Zoë", "sao" finds "São Paulo"), or a row saying that nothing
    matches. Up and Down move in the list, Enter chooses, Escape closes it.
    A searchable combo box that is not editable comes back to the item
    chosen when nothing is.
*)
val combo_box_set_searchable : Types.widget -> bool -> unit

val combo_box_is_searchable : Types.widget -> bool

(** The text shown: what was typed in an editable combo box, else the text of the selected item ("" for none). *)
val combo_box_get_text : Types.widget -> string

(** Editable combo box: sets the text of the field (the item equal to it is selected); otherwise selects the item with this text. *)
val combo_box_set_text : Types.widget -> string -> unit

(** Opens (R_TRUE) or closes the list. *)
val combo_box_set_open : Types.widget -> bool -> unit

val combo_box_is_open : Types.widget -> bool

(** R_HORIZONTAL draws a horizontal line (default). *)
val separator_set_orientation : Types.widget -> Types.Orientation.t -> unit

(** Returns: The index of the new item. *)
val list_view_add_item : Types.widget -> string -> int

val list_view_set_item_text : Types.widget -> int -> string -> unit

val list_view_get_item_text : Types.widget -> int -> string

val list_view_remove_item : Types.widget -> int -> unit

val list_view_clear_items : Types.widget -> unit

val list_view_get_item_count : Types.widget -> int

(** Selects a row. -1 selects nothing. *)
val list_view_set_selected : Types.widget -> int -> unit

val list_view_get_selected : Types.widget -> int

val list_view_scroll_to_item : Types.widget -> int -> unit

(** Adds an item.
    parent_item Item to add under, or R_INVALID_ID for a top-level item.
    Returns: The handle of the new item.
*)
val tree_view_add_item : tree_view:Types.widget -> parent_item:Types.widget option -> string -> (Types.widget, Error.t) result

(** Deletes an item and its descendants. *)
val tree_item_destroy : Types.widget -> unit

val tree_view_clear_items : Types.widget -> unit

val tree_item_is_valid : Types.widget -> bool

val tree_item_set_text : Types.widget -> string -> unit

val tree_item_get_text : Types.widget -> string

val tree_item_set_expanded : Types.widget -> bool -> unit

val tree_item_is_expanded : Types.widget -> bool

(** Top-level items of a tree. *)
val tree_view_get_item_count : Types.widget -> int

val tree_view_get_item : Types.widget -> int -> Types.widget option

(** Returns: The parent item, or R_INVALID_ID for a top-level item. *)
val tree_item_get_parent : Types.widget -> Types.widget option

val tree_item_get_child_count : Types.widget -> int

val tree_item_get_child : Types.widget -> int -> Types.widget option

(** Selects an item. R_INVALID_ID selects nothing. *)
val tree_view_set_selected_item : tree_view:Types.widget -> item:Types.widget option -> unit

val tree_view_get_selected_item : Types.widget -> Types.widget option

(** Icon drawn before the text of the item (a region u0,v0,u1,v1 of the texture). R_INVALID_ID removes it.
    An SVG in currentColor (Ricon_get) takes the color of the text. XML: Icon on an Item.
*)
val tree_item_set_icon : item:Types.widget -> texture:Types.texture option -> u0:float -> v0:float -> u1:float -> v1:float -> unit

(** Color of the text of the item; alpha 0 goes back to the theme. *)
val tree_item_set_text_color : Types.widget -> r:float -> g:float -> b:float -> a:float -> unit

(** Several items can be selected: Ctrl + click adds or removes one,
    Shift + click selects a range. The selection callback receives the item
    clicked last (the primary one, Rtree_view_get_selected_item).
*)
val tree_view_set_multi_select : Types.widget -> bool -> unit

val tree_item_set_selected : Types.widget -> bool -> unit

val tree_item_is_selected : Types.widget -> bool

val tree_view_clear_selection : Types.widget -> unit

(** Selected items, top to bottom. *)
val tree_view_get_selection_count : Types.widget -> int

val tree_view_get_selection : Types.widget -> int -> Types.widget option

val tree_view_scroll_to_item : tree_view:Types.widget -> item:Types.widget -> unit

(** Items can be dragged: the selection is given to Rdrag_begin with
    this type and, as data, the handles of the items in decimal separated
    by spaces. NULL: no drag (default).

    [None] disables dragging.
*)
val tree_view_set_drag_type : Types.widget -> string option -> unit

(** Item at a point relative to the tree (drop callbacks give local_x, local_y), or R_INVALID_ID. *)
val tree_view_get_item_at : Types.widget -> local_x:float -> local_y:float -> Types.widget option

(** Highlights where a drop would go: an item, or the whole tree (`whole_tree`). R_INVALID_ID, 0 removes it. *)
val tree_view_set_drop_highlight : tree_view:Types.widget -> item:Types.widget option -> bool -> unit

(** The menu bar of the system. On macOS, the first MenuBar of a
    window is shown in the bar at the top of the screen while the window is
    the active one, after the menu of the application (About, Hide, Quit);
    it then takes no room in the window. Its shortcuts are those of the
    system: R_MOD_SUPER is Command, R_MOD_CTRL is Control. Elsewhere it is
    drawn in the window. On by default; R_FALSE keeps it in the window
    everywhere. In XML: <MenuBar Native="false">.
*)
val menu_bar_set_native : Types.widget -> bool -> unit

(** Returns: R_TRUE while the menu bar is shown by the system instead of the window. *)
val menu_bar_is_native : Types.widget -> bool

(** Creates a menu inside a menu bar or as a sub-menu of another menu. *)
val menu_add_menu : Types.widget -> string -> (Types.widget, Error.t) result

val menu_set_title : Types.widget -> string -> unit

val menu_add_item : Types.widget -> string -> (Types.widget, Error.t) result

val menu_add_separator : Types.widget -> (Types.widget, Error.t) result

(** A noninteractive caption row, skipped by keyboard navigation. *)
val menu_add_header : Types.widget -> string -> (Types.widget, Error.t) result

(** A vertical divider between titles of an in-window MenuBar. Ignored by native macOS bars. *)
val menu_bar_add_divider : Types.widget -> (Types.widget, Error.t) result

(** Title color in an in-window bar; alpha 0 restores the theme. Ignored by native macOS bars. *)
val menu_set_title_color : Types.widget -> r:float -> g:float -> b:float -> a:float -> unit

val menu_item_set_text : Types.widget -> string -> unit

val menu_item_get_text : Types.widget -> string

(** Shows a shortcut next to the item and triggers the item when the
    keys are pressed in the window of its menu bar.
*)
val menu_item_set_shortcut : Types.widget -> key:Types.Key.t -> modifiers:Types.Modifier.t -> unit

(** Display-only shortcut hint; copied, never binds a key. Overrides
    the formatted shortcut without changing its binding. NULL restores the
    formatted shortcut; an empty string hides it. XML: ShortcutText.
*)
val menu_item_set_shortcut_text : Types.widget -> string option -> unit

val menu_item_set_checkable : Types.widget -> bool -> unit

val menu_item_set_checked : Types.widget -> bool -> unit

(** Icon drawn before the text of a menu item (after the check mark column).
    texture R_INVALID_ID removes it. u0, v0, u1, v1 : region of the texture.
    tint    R_TRUE: the texture is a mask drawn in the text color (monochrome icons).
                   An SVG in currentColor (Ricon_get) always is. XML: Icon.
*)
val menu_item_set_icon : item:Types.widget -> texture:Types.texture option -> u0:float -> v0:float -> u1:float -> v1:float -> bool -> unit

val menu_item_is_checked : Types.widget -> bool

(** Opens a menu as a popup at a position of the window (logical units). *)
val menu_open : menu:Types.widget -> window:Types.window -> x:float -> y:float -> unit

(** Closes every open menu and popup of the window. *)
val window_close_popups : Types.window -> unit

(** Draws the tiles again (their description changed, not their number). *)
val tile_view_refresh : Types.widget -> unit

val tile_view_get_count : Types.widget -> int

(** Size of a tile (its name included) and of its icon. Default 112 x 112, icon 64. *)
val tile_view_set_tile_size : Types.widget -> width:float -> height:float -> icon_size:float -> unit

val tile_view_set_empty_text : Types.widget -> string -> unit

(** Layout="Rows": width of the box the icon is drawn in (its height is the
    icon size), for icons that are not square; 0 = square (default). XML: IconWidth.
*)
val tile_view_set_icon_width : Types.widget -> float -> unit

val tile_view_get_section_count : Types.widget -> int

(** The section of a tile, or -1 (before the first section). *)
val tile_view_get_section_of : Types.widget -> int -> int

(** Folds or unfolds a section (the toggled callback is not called). *)
val tile_view_set_section_folded : Types.widget -> int -> bool -> unit

val tile_view_is_section_folded : Types.widget -> int -> bool

(** The section whose header is at a point relative to the widget, or -1. *)
val tile_view_get_section_at : Types.widget -> local_x:float -> local_y:float -> int

val tile_view_set_selected : Types.widget -> int -> bool -> unit

val tile_view_is_selected : Types.widget -> int -> bool

val tile_view_clear_selection : Types.widget -> unit

val tile_view_select_only : Types.widget -> int -> unit

(** The tile clicked last, or -1. *)
val tile_view_get_current : Types.widget -> int

val tile_view_get_selection_count : Types.widget -> int

(** Index of the nth selected tile, in order. *)
val tile_view_get_selection : Types.widget -> int -> int

val tile_view_scroll_to : Types.widget -> int -> unit

(** Tile at a point relative to the widget (drop callbacks give local_x, local_y), or -1. *)
val tile_view_get_item_at : Types.widget -> local_x:float -> local_y:float -> int

(** Highlights the tile a drop would go to; -1 removes it. *)
val tile_view_set_drop_highlight : Types.widget -> int -> unit

(** Tiles can be dragged: the selected tiles are given to Rdrag_begin
    with this type and, as data, their indices separated by spaces.
*)
val tile_view_set_drag_type : Types.widget -> string -> unit

(** Adds a column.
    width Width in logical units; 0 or less gives the default (120).
    Returns: The index of the column. The stored rows get an empty cell in it.
*)
val table_add_column : Types.widget -> string -> float -> int

val table_get_column_count : Types.widget -> int

(** Removes the columns and the stored rows. *)
val table_clear_columns : Types.widget -> unit

val table_set_column_header : Types.widget -> int -> string -> unit

val table_get_column_header : Types.widget -> int -> string

val table_set_column_width : Types.widget -> int -> float -> unit

(** The width the column has on screen (a filling column takes more than its width). *)
val table_get_column_width : Types.widget -> int -> float

(** > 0: the column takes this share of the room the others leave; 0: its width only. *)
val table_set_column_fill : Types.widget -> int -> float -> unit

(** R_FALSE: a click on the header does not sort (default R_TRUE). *)
val table_set_column_sortable : Types.widget -> int -> bool -> unit

(** Where the texts sit in the cells: 0 left, 0.5 center, 1 right. *)
val table_set_column_align : Types.widget -> int -> float -> unit

(** Adds a row.
    cells The texts of the cells, separated by '|' ("Ada|36|London"),
                 or NULL for an empty row; Rtable_set_cell gives a text holding a '|'.
    Returns: The index of the row.
*)
val table_add_row : Types.widget -> string option -> int

val table_set_cell : Types.widget -> row:int -> column:int -> string -> unit

val table_get_cell : Types.widget -> row:int -> column:int -> string

val table_remove_row : Types.widget -> int -> unit

val table_clear_rows : Types.widget -> unit

val table_get_row_count : Types.widget -> int

(** Stored rows: a fixed text color; column -1 colors the row; cells override it.
    Alpha 0 restores the inherited/theme color. A color from the cell color callback wins over it.
*)
val table_set_cell_text_color : Types.widget -> row:int -> column:int -> r:float -> g:float -> b:float -> a:float -> unit

(** Opt into Ctrl/Cmd toggles and Shift ranges; single selection is the default. Same as Rtable_set_selection_mode(MULTIPLE or SINGLE). *)
val table_set_multi_select : Types.widget -> bool -> unit

(** Single (default), multiple or no selection (SelectionMode="Multiple" in XML).
    Going to single keeps the selected row, going to none clears the selection.
*)
val table_set_selection_mode : Types.widget -> Types.Table_selection_mode.t -> unit

val table_get_selection_mode : Types.widget -> Types.Table_selection_mode.t

val table_set_row_selected : Types.widget -> int -> bool -> unit

val table_is_row_selected : Types.widget -> int -> bool

(** Selects (`selected` R_TRUE) or deselects the rows first..last, both
    included, keeping the others: multiple selection only (in single
    selection, selecting a range selects `last`).
*)
val table_select_range : Types.widget -> first:int -> last:int -> bool -> unit

(** Multiple selection: selects every row (Ctrl/Cmd+A). Nothing in the other modes. *)
val table_select_all : Types.widget -> unit

val table_clear_selection : Types.widget -> unit

val table_get_selection_count : Types.widget -> int

(** Selected row at index, top to bottom; -1 outside the selection. *)
val table_get_selection : Types.widget -> int -> int

(** The selection as runs of consecutive rows, top to bottom: the
    fast way to go through a large selection (select all of a million rows
    is one range).
*)
val table_get_selection_range_count : Types.widget -> int

(** The rows first..last (both included) of a range of the selection. Returns: R_FALSE outside the ranges. *)
val table_get_selection_range : Types.widget -> int -> bool * int * int

(** Replaces the selection with one row. -1 selects nothing, including in multi-select mode. *)
val table_set_selected : Types.widget -> int -> unit

(** The selected row (-1: none). In multiple selection, the one
    selected last, or else the first one; the selection changed callback
    receives it.
*)
val table_get_selected : Types.widget -> int

(** The row the keyboard is on: the selected row in single
    selection; in multiple selection the row last clicked or reached with
    the arrows, which Space toggles (it may be unselected). -1: none.
*)
val table_get_current_row : Types.widget -> int

val table_scroll_to_row : Types.widget -> int -> unit

(** Sorts by a column (stored rows are moved); -1 shows no sorted column. *)
val table_sort : Types.widget -> int -> bool -> unit

val table_get_sort_column : Types.widget -> int

val table_is_sort_descending : Types.widget -> bool

val table_set_header_visible : Types.widget -> bool -> unit

val table_set_grid_lines : Types.widget -> bool -> unit

(** Every other row a little darker. *)
val table_set_striped : Types.widget -> bool -> unit

(** R_TRUE: the cells of the column are edited in place by the user (default R_FALSE). *)
val table_set_column_editable : Types.widget -> int -> bool -> unit

val table_is_column_editable : Types.widget -> int -> bool

(** Opens the editor on a cell, its text selected, as F2 does (the
    row is selected and scrolled into view). Any column can be edited this
    way, editable or not. Returns: R_TRUE when the editor is open.
*)
val table_edit_cell : Types.widget -> row:int -> column:int -> bool

val table_is_editing : Types.widget -> bool

(** Closes the editor: `commit` R_TRUE keeps the text (through the
    cell edited callback), R_FALSE forgets it. Returns: R_FALSE when the text
    was refused (the editor then stays open), R_TRUE otherwise.
*)
val table_end_edit : Types.widget -> bool -> bool

(** The first `count` columns stay in place when the table scrolls
    sideways; a thin shadow marks where the others pass under them. 0 (the
    default): every column scrolls.
*)
val table_set_frozen_columns : Types.widget -> int -> unit

val table_get_frozen_columns : Types.widget -> int

(** Text (default), check box or progress bar: how the cells of the
    column are drawn from their texts. A check column is made editable (the
    user toggles it; Rtable_set_column_editable(R_FALSE) after this shows it
    only) and centered. For anything else, a cell color callback and the
    texts are what the table offers: it draws no other widget in its cells.
*)
val table_set_column_kind : Types.widget -> column:int -> kind:Types.Table_column_kind.t -> unit

val table_get_column_kind : Types.widget -> int -> Types.Table_column_kind.t

(** A cell of a check column: R_TRUE when its text is "1", "true" or "yes". Any cell can be asked. *)
val table_is_cell_checked : Types.widget -> row:int -> column:int -> bool

(** Stored rows: writes "1" or "0" in the cell (no callback is called). *)
val table_set_cell_checked : Types.widget -> row:int -> column:int -> bool -> unit

(** Adds a node at the end of the children of `parent` (0: the top
    level), with its cells separated by '|' as in Rtable_add_row (NULL:
    empty). Returns: The number naming the node (> 0), or 0 on error.
*)
val tree_table_add_node : Types.widget -> int -> string option -> int

(** Adds a node among the children of `parent` at `index` (from 0; -1 or past the end: last). *)
val tree_table_insert_node : Types.widget -> parent:int -> index:int -> string option -> int

(** Removes a node and every node under it. *)
val tree_table_remove_node : Types.widget -> int -> unit

(** Moves a node, with its subtree, among the children of `parent` at
    `index` (-1: last). A node cannot go under itself. Returns: R_TRUE when moved.
*)
val tree_table_move_node : Types.widget -> node:int -> parent:int -> index:int -> bool

(** R_TRUE for a node of the tree table (0, the root, included). Virtual: a node expanded or shown. *)
val tree_table_is_node_valid : Types.widget -> int -> bool

(** Stored nodes, shown or not (the root not counted). *)
val tree_table_get_node_count : Types.widget -> int

(** The parent of a node (0 at the top level), -1 for none. Virtual: of a node expanded or shown. *)
val tree_table_get_parent : Types.widget -> int -> int

(** Children of a node (0: the top-level nodes). Virtual: asks the application. *)
val tree_table_get_child_count : Types.widget -> int -> int

(** The child of a node at `index`, or 0. Virtual: asks the application. *)
val tree_table_get_child : Types.widget -> node:int -> index:int -> int

(** Level of a node: 0 at the top, -1 for none. Virtual: of a node expanded or shown. *)
val tree_table_get_depth : Types.widget -> int -> int

(** The text of a cell of a stored node, shown or not. *)
val tree_table_set_node_cell : Types.widget -> node:int -> column:int -> string -> unit

(** The text of a cell of a node (virtual: asks the application). "" for none. *)
val tree_table_get_node_cell : Types.widget -> node:int -> column:int -> string

(** An icon before the text of the first column (Ricon_get("folder"), any texture), R_INVALID_ID for none. *)
val tree_table_set_node_icon : Types.widget -> int -> Types.texture option -> unit

val tree_table_get_node_icon : Types.widget -> int -> Types.texture option

(** A stored node shows a chevron before it has children
    (HasChildren="true"): opening it calls the expanded callback, where the
    application adds them (now, or later when they are loaded).
*)
val tree_table_set_node_has_children : Types.widget -> int -> bool -> unit

(** Opens or closes a node (a node inside a closed one keeps the state it is given). *)
val tree_table_set_expanded : Types.widget -> int -> bool -> unit

val tree_table_is_expanded : Types.widget -> int -> bool

(** Opens a node and every node under it (0: the whole tree). Virtual: asks for every node under it. *)
val tree_table_expand_all : Types.widget -> int -> unit

(** Closes a node and every node under it (0: the whole tree). *)
val tree_table_collapse_all : Types.widget -> int -> unit

(** The node shown at a row, 0 for none. *)
val tree_table_get_row_node : Types.widget -> int -> int

(** The row a node is shown at, -1 when it is inside a closed node (or does not exist). *)
val tree_table_get_node_row : Types.widget -> int -> int

(** Opens the parents of a stored node and scrolls to it. *)
val tree_table_reveal_node : Types.widget -> int -> unit

(** Reveals a node and makes it the selection (0: none); the selection callback is not called. *)
val tree_table_select_node : Types.widget -> int -> unit

(** The node of the selected row (the last one clicked in multiple selection), 0 for none. *)
val tree_table_get_selected_node : Types.widget -> int

(** Virtual tree: the children of `node` changed (0: anything, after a
    sort for instance). Their counts are asked again; the nodes that were
    open stay open, found again by their numbers.
*)
val tree_table_refresh : Types.widget -> int -> unit

(** Vertical lines that join the children of a node (GuideLines="true"). *)
val tree_table_set_guide_lines : Types.widget -> bool -> unit

val tree_table_get_guide_lines : Types.widget -> bool

(** Typing the first letters of a name goes to it (TypeSearch, on by default). *)
val tree_table_set_type_search : Types.widget -> bool -> unit

(** Sets the date (today when the picker is created). An invalid date is refused. *)
val date_picker_set_date : Types.widget -> year:int -> month:int -> day:int -> unit

val date_picker_get_date : Types.widget -> int * int * int

(** The earliest and the latest dates that can be chosen; 0 for year leaves that side open. *)
val date_picker_set_range : Types.widget -> min_year:int -> min_month:int -> min_day:int -> max_year:int -> max_month:int -> max_day:int -> unit

(** 0 = Sunday (default), 1 = Monday... *)
val date_picker_set_first_day_of_week : Types.widget -> int -> unit

(** How the field writes the date: YYYY, MM, M, DD, D, MMMM (the name
    of the month), MMM (its first three letters), dddd (the name of the day),
    ddd; anything else is kept. Default "YYYY-MM-DD"; "D MMMM YYYY" gives "3 November 2026".
*)
val date_picker_set_format : Types.widget -> string -> unit

(** The date as the field shows it (valid until the next call). *)
val date_picker_get_text : Types.widget -> string

(** Opens or closes the calendar. *)
val date_picker_set_open : Types.widget -> bool -> unit

val date_picker_is_open : Types.widget -> bool

(** The time zone of the date, for the instants below; NULL or "" (default): the zone of the system. TimeZone="..." in XML. *)
val date_picker_set_time_zone : Types.widget -> string option -> unit

val date_picker_get_time_zone : Types.widget -> string

(** Shows the date an instant (seconds since 1970, UTC) has in the zone of the picker. *)
val date_picker_set_instant : Types.widget -> float -> unit

(** The first instant of the date in the zone: its midnight (or, where the clocks skip midnight, the time they go to). *)
val date_picker_get_instant : Types.widget -> float

(** One date (default) or a range of two. In the range mode the field
    shows "first – last" in the Format of the picker (the placeholder while
    there is no range) and the calendar shows two months unless
    Rdate_picker_set_month_count says another number.
*)
val date_picker_set_selection_mode : Types.widget -> Types.Date_selection_mode.t -> unit

val date_picker_get_selection_mode : Types.widget -> Types.Date_selection_mode.t

(** Sets the range (no callback is called): the ends are swapped if the
    first is the later, and kept inside the bounds of Rdate_picker_set_range.
    The date (Rdate_picker_get_date) becomes the first day. Selection="YYYY-MM-DD/YYYY-MM-DD" in XML.
*)
val date_picker_set_selection : Types.widget -> start_year:int -> start_month:int -> start_day:int -> end_year:int -> end_month:int -> end_day:int -> unit

(** The range, first and last day included; R_FALSE (and zeros) when there is none. Any pointer may be NULL. *)
val date_picker_get_selection : Types.widget -> bool * int * int * int * int * int * int

(** No range any more: the field shows its placeholder. *)
val date_picker_clear_selection : Types.widget -> unit

(** The range as instants of the time zone of the picker: the first
    instant of the first day, and the first instant of the day after the
    last one (an end excluded, so that the range holds its last day whole).
    R_FALSE (and zeros) when there is no range.
*)
val date_picker_get_selection_instants : Types.widget -> bool * float * float

(** The months the calendar shows side by side, 1 to 3; 0 (default): 2 for a range, 1 for a date. Months="2" in XML. *)
val date_picker_set_month_count : Types.widget -> int -> unit

(** The months the calendar shows (the default resolved). *)
val date_picker_get_month_count : Types.widget -> int

(** The fewest and the most days a range chosen by the user can have,
    both ends counted (2 days = 1 night); 0: no limit. The days that would
    break them cannot be clicked as the second end. MinDays, MaxDays in XML.
*)
val date_picker_set_selection_limits : Types.widget -> min_days:int -> max_days:int -> unit

(** Shown, dimmed, while a range picker has no range; NULL: "Start date – End date" (Raven.DateRangePlaceholder). *)
val date_picker_set_placeholder : Types.widget -> string option -> unit

(** Adds a preset to the column at the left of the calendar: a click
    chooses its range at once. Presets="Today|Yesterday|Last7Days|Last30Days|ThisMonth|LastMonth"
    in XML adds those computed from the day they are used (their names: Raven.DatePresetToday...).
*)
val date_picker_add_preset : Types.widget -> string -> start_year:int -> start_month:int -> start_day:int -> end_year:int -> end_month:int -> end_day:int -> unit

val date_picker_clear_presets : Types.widget -> unit

val date_picker_get_preset_count : Types.widget -> int

val time_picker_set_time : Types.widget -> hour:int -> minute:int -> second:int -> unit

val time_picker_get_time : Types.widget -> int * int * int

val time_picker_set_seconds_visible : Types.widget -> bool -> unit

(** Step of the minutes for the arrows and the wheel (default 1). *)
val time_picker_set_minute_step : Types.widget -> int -> unit

(** 12 or 24 hours for this picker; R_CLOCK_AUTO (default): the clock of the locale. Clock="Auto|12|24" in XML. *)
val time_picker_set_clock : Types.widget -> Types.Clock.t -> unit

val time_picker_get_clock : Types.widget -> Types.Clock.t

(** The time as the field shows it: "3:05 PM", "15:05", with the zone when it is shown (valid until the next call). *)
val time_picker_get_text : Types.widget -> string

(** The time zone of the time ("America/New_York", see
    Rtimezone_is_valid); NULL or "" (default): the zone of the system. An
    unknown zone is refused. TimeZone="..." in XML.
*)
val time_picker_set_time_zone : Types.widget -> string option -> unit

(** The zone set, "" for none. *)
val time_picker_get_time_zone : Types.widget -> string

(** Writes the zone after the time ("EST", "CET", "UTC+3"). ShowTimeZone="true" in XML. *)
val time_picker_set_time_zone_visible : Types.widget -> bool -> unit

(** The day of the time, for its zone (month 1 to 12); year 0: today (default). Date="YYYY-MM-DD" in XML. *)
val time_picker_set_date : Types.widget -> year:int -> month:int -> day:int -> unit

val time_picker_get_date : Types.widget -> int * int * int

(** Shows an instant (seconds since 1970, UTC) in the zone of the picker: its day and its time. *)
val time_picker_set_instant : Types.widget -> float -> unit

(** The instant the day and the time are in the zone. A time the
    clocks skipped is moved forward, a time they repeated is the first
    (see Rtimezone_from_local).
*)
val time_picker_get_instant : Types.widget -> float

(** Shows a message for `seconds` (0 or less: until Rtoast_hide), with the kind and button set now. *)
val toast_show : Types.widget -> string -> float -> unit

(** Same, with a kind of its own (the kind set by Rtoast_set_kind is left as it is). *)
val toast_show_kind : Types.widget -> string -> Types.Toast_kind.t -> float -> unit

(** Hides the newest message shown; the next one waiting comes. *)
val toast_hide : Types.widget -> unit

(** Hides every message, and forgets those waiting. *)
val toast_clear : Types.widget -> unit

val toast_is_shown : Types.widget -> bool

(** Returns: The messages shown and waiting. *)
val toast_get_count : Types.widget -> int

(** Returns: The newest message shown (the last one, once hidden; the clicked one in the action callback). *)
val toast_get_text : Types.widget -> string

val toast_set_queue : Types.widget -> Types.Toast_queue.t -> unit

val toast_get_queue : Types.widget -> Types.Toast_queue.t

(** How many messages a R_TOAST_STACK shows at once (default 3). *)
val toast_set_max_visible : Types.widget -> int -> unit

(** The kind of the next messages (and of the message shown, with R_TOAST_REPLACE). *)
val toast_set_kind : Types.widget -> Types.Toast_kind.t -> unit

(** A button at the end of the next messages ("Undo"); NULL or "" removes it. *)
val toast_set_action_text : Types.widget -> string option -> unit

(** Replaces the items: their texts separated by '|'. *)
val breadcrumb_set_items : Types.widget -> string -> unit

(** Returns: The index of the new item, at the end. *)
val breadcrumb_add_item : Types.widget -> string -> int

(** Keeps the first `count` items: Rbreadcrumb_truncate(b, index + 1) goes back to the item clicked. *)
val breadcrumb_truncate : Types.widget -> int -> unit

val breadcrumb_get_item_count : Types.widget -> int

val breadcrumb_get_item_text : Types.widget -> int -> string

(** The score, from 0 to the number of stars. *)
val rating_set_value : Types.widget -> float -> unit

val rating_get_value : Types.widget -> float

(** Number of stars (default 5, at most 20). *)
val rating_set_max : Types.widget -> int -> unit

val rating_get_max : Types.widget -> int

(** Half stars can be chosen (a whole star by default). *)
val rating_set_allow_half : Types.widget -> bool -> unit

(** Shown only, the user cannot change it. *)
val rating_set_read_only : Types.widget -> bool -> unit

(** Size of a star (default 18). *)
val rating_set_star_size : Types.widget -> float -> unit

val pagination_set_page_count : Types.widget -> int -> unit

val pagination_get_page_count : Types.widget -> int

val pagination_set_page : Types.widget -> int -> unit

val pagination_get_page : Types.widget -> int

(** Page numbers shown around the current one (default 1). *)
val pagination_set_siblings : Types.widget -> int -> unit

val plot_set_title : Types.widget -> string -> unit

val plot_get_title : Types.widget -> string

(** Adds a series (its name in the legend; NULL or "": not in the legend). Returns its index. *)
val plot_add_series : Types.widget -> string option -> int

val plot_remove_series : Types.widget -> int -> unit

(** Removes every series and every drag line. *)
val plot_clear : Types.widget -> unit

val plot_get_series_count : Types.widget -> int

val plot_set_series_name : Types.widget -> int -> string -> unit

val plot_get_series_name : Types.widget -> int -> string

(** Adds one point after those of a series. *)
val plot_add_point : Types.widget -> int -> x:float -> y:float -> unit

val plot_clear_series_data : Types.widget -> int -> unit

val plot_get_point_count : Types.widget -> int -> int

(** One point of a series. Returns R_FALSE when there is no such point. *)
val plot_get_point : Types.widget -> series:int -> index:int -> bool * float * float

(** Keeps only the last `max` points of a series, for data that streams in (0: all of them, the default). *)
val plot_set_series_max_points : Types.widget -> series:int -> max:int -> unit

(** The color of a series (by default the next one of a palette of ten). *)
val plot_set_series_color : Types.widget -> int -> r:float -> g:float -> b:float -> a:float -> unit

(** How the line is drawn and how wide (default solid, 1.75; width 0 keeps the width). *)
val plot_set_series_line : Types.widget -> series:int -> line:Types.Plot_line.t -> float -> unit

(** The mark on each point and its radius (default none, 4; size 0 keeps the size). *)
val plot_set_series_marker : Types.widget -> series:int -> marker:Types.Plot_marker.t -> float -> unit

(** Filled markers (the default) or only their outline. *)
val plot_set_series_marker_filled : Types.widget -> int -> bool -> unit

(** Draws the line in steps: along at the height of a point, then up or down to the next. *)
val plot_set_series_step : Types.widget -> series:int -> step:int -> unit

(** Shades the area between the line and zero, at this opacity (0: none, the default). *)
val plot_set_series_fill : Types.widget -> int -> float -> unit

(** The axes a series is drawn against: R_PLOT_X or R_PLOT_X2, R_PLOT_Y or R_PLOT_Y2. *)
val plot_set_series_axes : Types.widget -> series:int -> x_axis:Types.Plot_axis.t -> y_axis:Types.Plot_axis.t -> unit

(** Shows or hides a series (the user does it with a click on its name in the legend). *)
val plot_set_series_visible : Types.widget -> int -> bool -> unit

val plot_is_series_visible : Types.widget -> int -> bool

(** The name written along an axis. *)
val plot_set_axis_label : Types.widget -> Types.Plot_axis.t -> string -> unit

val plot_get_axis_label : Types.widget -> Types.Plot_axis.t -> string

val plot_set_axis_scale : Types.widget -> axis:Types.Plot_axis.t -> scale:Types.Plot_scale.t -> unit

val plot_get_axis_scale : Types.widget -> Types.Plot_axis.t -> Types.Plot_scale.t

(** R_PLOT_SCALE_SYMLOG: the axis is linear from -threshold to threshold (default 1). *)
val plot_set_axis_linear_threshold : Types.widget -> Types.Plot_axis.t -> float -> unit

(** Shows this range of an axis; the axis then stops following the data. *)
val plot_set_axis_range : Types.widget -> Types.Plot_axis.t -> min:float -> max:float -> unit

(** The range an axis shows now (after the user moved or zoomed it). *)
val plot_get_axis_range : Types.widget -> Types.Plot_axis.t -> float * float

(** The axis is fitted to the data whenever it changes (the default, until the view is moved; a double click turns it on again). *)
val plot_set_axis_auto_fit : Types.widget -> Types.Plot_axis.t -> bool -> unit

val plot_is_axis_auto_fit : Types.widget -> Types.Plot_axis.t -> bool

(** How the labels of an axis are written: a printf format for one double ("%.1f s", "%g"), NULL: chosen from the ticks. *)
val plot_set_axis_format : Types.widget -> Types.Plot_axis.t -> string option -> unit

(** 1: shown, 0: hidden, -1: R_PLOT_X and R_PLOT_Y always, the second axes when something uses them (the default). *)
val plot_set_axis_visible : Types.widget -> axis:Types.Plot_axis.t -> visible:int -> unit

(** Lines across the data at the ticks of an axis (on for R_PLOT_X and R_PLOT_Y). *)
val plot_set_axis_grid : Types.widget -> Types.Plot_axis.t -> bool -> unit

(** The values grow the other way (to the left, or down). *)
val plot_set_axis_inverted : Types.widget -> Types.Plot_axis.t -> bool -> unit

(** The user cannot move or zoom this axis (the application still can). *)
val plot_set_axis_locked : Types.widget -> Types.Plot_axis.t -> bool -> unit

(** Fits every axis that is not locked to the data, and has them follow it again (what a double click does). *)
val plot_fit : Types.widget -> unit

(** Where the legend is (default R_PLOT_LEGEND_TOP_RIGHT). *)
val plot_set_legend : Types.widget -> Types.Plot_legend.t -> unit

(** Lines across the data through the pointer. *)
val plot_set_crosshair : Types.widget -> bool -> unit

(** The coordinates of the pointer in a corner of the data (on by default). *)
val plot_set_mouse_text : Types.widget -> bool -> unit

(** The values of the point under the pointer, written next to it (on by default). *)
val plot_set_tooltips : Types.widget -> bool -> unit

(** Where the pointer is, in the units of R_PLOT_X and R_PLOT_Y. Returns R_TRUE when it is over the data. *)
val plot_get_mouse_position : Types.widget -> bool * float * float

(** Where a point of the data (R_PLOT_X, R_PLOT_Y) is in the widget, in logical units from its corner. *)
val plot_data_to_point : Types.widget -> x:float -> y:float -> float * float

(** The data (R_PLOT_X, R_PLOT_Y) at a point of the widget, in logical units from its corner. *)
val plot_point_to_data : Types.widget -> point_x:float -> point_y:float -> float * float

(** Adds a line across the data that the user drags: vertical at an X
    (axis R_PLOT_X or R_PLOT_X2), horizontal at a Y (R_PLOT_Y or R_PLOT_Y2).
    Its value is written on it, after `label` (may be NULL). Returns its index.
*)
val plot_add_drag_line : Types.widget -> Types.Plot_axis.t -> float -> string option -> int

val plot_remove_drag_line : Types.widget -> int -> unit

val plot_get_drag_line_count : Types.widget -> int

val plot_set_drag_line_value : Types.widget -> int -> float -> unit

val plot_get_drag_line_value : Types.widget -> int -> float

(** The color of a drag line (by default the accent of the theme). *)
val plot_set_drag_line_color : Types.widget -> int -> r:float -> g:float -> b:float -> a:float -> unit

(** A chart of a kind (Rwidget_create(R_WIDGET_CHART) makes a pie). *)
val chart_create : Types.Chart_kind.t -> (Types.widget, Error.t) result

val chart_set_kind : Types.widget -> Types.Chart_kind.t -> unit

val chart_get_kind : Types.widget -> Types.Chart_kind.t

(** The title over a pie, a donut or a heatmap, under the value of a gauge (a sparkline only tells it to screen readers). *)
val chart_set_title : Types.widget -> string -> unit

val chart_get_title : Types.widget -> string

(** How the values are written (the gauge, the middle of a donut, what
    the pointer shows): a printf format for one double with its unit, "%.0f%%",
    "$%.2f". NULL: whole numbers as they are, others with up to two decimals.
*)
val chart_set_format : Types.widget -> string option -> unit

(** The color of the arc of a gauge outside any band, and of the line of a sparkline (default: the accent). *)
val chart_set_color : Types.widget -> r:float -> g:float -> b:float -> a:float -> unit

(** The legend: the slices beside a pie or a donut, the scale of colors under a heatmap (shown by default). *)
val chart_set_legend : Types.widget -> bool -> unit

(** Removes the slices, the bands, the grid and the values. *)
val chart_clear : Types.widget -> unit

(** What is under the pointer: a slice, a point of a sparkline, or a
    cell of a heatmap as row * columns + column; -1 for nothing.
*)
val chart_get_hovered : Types.widget -> int

(** Adds a slice (a value of 0 or more). Returns its index, -1 when the value is not valid. *)
val chart_add_slice : Types.widget -> string -> float -> int

val chart_remove_slice : Types.widget -> int -> unit

val chart_get_slice_count : Types.widget -> int

val chart_set_slice_value : Types.widget -> int -> float -> unit

val chart_get_slice_value : Types.widget -> int -> float

val chart_set_slice_label : Types.widget -> int -> string -> unit

val chart_get_slice_label : Types.widget -> int -> string

(** The color of a slice; an alpha of 0 gives it back its color of the palette. *)
val chart_set_slice_color : Types.widget -> int -> r:float -> g:float -> b:float -> a:float -> unit

(** The sum of the values of the slices. *)
val chart_get_total : Types.widget -> float

(** The slice lifted as selected, or -1 for none (the user selects one with a click). *)
val chart_set_selected : Types.widget -> int -> unit

val chart_get_selected : Types.widget -> int

(** The hole of a donut, as a part of its radius, from 0.2 to 0.9 (default 0.62). *)
val chart_set_hole : Types.widget -> float -> unit

(** What the middle of a donut shows when the pointer is not over a
    slice: `text` in large (NULL or "": the total) over `caption` in small
    (NULL or "": none).
*)
val chart_set_center_text : Types.widget -> text:string option -> caption:string option -> unit

(** The range of a gauge (default 0 to 100), and a fixed range for the
    colors of a heatmap and the height of a sparkline, which otherwise follow
    their values. min == max goes back to these defaults.
*)
val chart_set_range : Types.widget -> min:float -> max:float -> unit

(** The range in use now (a gauge's, or the one of the values of a heatmap or a sparkline). *)
val chart_get_range : Types.widget -> float * float

(** The value of a gauge, kept within its range when drawn. *)
val chart_set_value : Types.widget -> float -> unit

val chart_get_value : Types.widget -> float

(** Colors a part of the range of a gauge (an alpha of 0: the success,
    warning and danger colors of the theme, one after the other). The arc
    takes the color of the band its value is in. Returns the index of the band.
*)
val chart_add_band : Types.widget -> from:float -> to_:float -> r:float -> g:float -> b:float -> a:float -> int

val chart_clear_bands : Types.widget -> unit

val chart_get_band_count : Types.widget -> int

val chart_get_row_count : Types.widget -> int

val chart_get_column_count : Types.widget -> int

val chart_set_cell : Types.widget -> row:int -> column:int -> float -> unit

val chart_get_cell : Types.widget -> row:int -> column:int -> float

(** The names of the rows, separated by '|': "Mon|Tue|Wed" (shown at their left). *)
val chart_set_row_labels : Types.widget -> string -> unit

(** The names of the columns, separated by '|' (shown over them, as many as fit). *)
val chart_set_column_labels : Types.widget -> string -> unit

(** The name of a row or of a column, "" when it has none. *)
val chart_get_row_label : Types.widget -> int -> string

val chart_get_column_label : Types.widget -> int -> string

(** The colors of the lowest and of the highest values of a heatmap (default: a tint of the accent, the accent). *)
val chart_set_color_scale : Types.widget -> low_r:float -> low_g:float -> low_b:float -> low_a:float -> high_r:float -> high_g:float -> high_b:float -> high_a:float -> unit

(** Adds a value after the others, for live data; only the last `max_count` are kept (0: all of them). *)
val chart_push_value : Types.widget -> float -> int -> unit

val chart_get_value_count : Types.widget -> int

val chart_get_value_at : Types.widget -> int -> float

(** Shades the area under the line of a sparkline (on by default). *)
val chart_set_fill : Types.widget -> bool -> unit

(** A dot on the last value of a sparkline (on by default). *)
val chart_set_marker : Types.widget -> bool -> unit

(** R_TRUE when PDFium can be loaded (it is, the first time this is asked). *)
val pdf_is_available : unit -> bool

(** Shows a PDF file. `password` may be NULL. Returns R_FALSE when it
    cannot: Rpdf_view_get_status tells why (a password is needed, not a
    PDF, no PDFium). The view then shows that instead of pages.
*)
val pdf_view_load_file : Types.widget -> string -> string option -> bool

(** Same as Rpdf_view_load_file, from bytes in memory (copied). *)
val pdf_view_load_memory : Types.widget -> string -> string option -> bool

(** Closes the document: the view is empty. *)
val pdf_view_close : Types.widget -> unit

val pdf_view_get_status : Types.widget -> Types.Pdf_status.t

val pdf_view_get_page_count : Types.widget -> int

(** Size of a page in points (1/72 inch), as it is shown (its rotation applied). *)
val pdf_view_get_page_size : Types.widget -> int -> float * float

(** Scrolls to the top of a page; it becomes the current page. *)
val pdf_view_set_page : Types.widget -> int -> unit

(** The current page: the one a third down the view. *)
val pdf_view_get_page : Types.widget -> int

(** A zoom of its own (1: the printed size): the fit becomes R_PDF_FIT_NONE. *)
val pdf_view_set_zoom : Types.widget -> float -> unit

(** The zoom the pages show at, the one a fit gives included. *)
val pdf_view_get_zoom : Types.widget -> float

val pdf_view_set_fit : Types.widget -> Types.Pdf_fit.t -> unit

val pdf_view_get_fit : Types.widget -> Types.Pdf_fit.t

(** The title of the document (its information), "" when it has none. *)
val pdf_view_get_title : Types.widget -> string

(** The text of a page (UTF-8), to search it or copy it. Valid until
    the next call for this view.
*)
val pdf_view_get_page_text : Types.widget -> int -> string

val carousel_create : unit -> (Types.widget, Error.t) result

(** Shows a page, gliding to it when `animated` (and the animations
    are on), at once otherwise. The page changed callback is not called.
*)
val carousel_set_page : Types.widget -> int -> bool -> unit

(** The page shown, -1 when the carousel has none. *)
val carousel_get_page : Types.widget -> int

(** Its children. *)
val carousel_get_page_count : Types.widget -> int

(** Glides to the next / previous page; nothing at the last / first one unless it loops. *)
val carousel_next : Types.widget -> unit

val carousel_prev : Types.widget -> unit

(** R_TRUE: after the last page comes the first one, and before the first the last (default R_FALSE). *)
val carousel_set_loop : Types.widget -> bool -> unit

val carousel_get_loop : Types.widget -> bool

(** Goes to the next page by itself every `seconds` (0: never, the
    default); after the last page it comes back to the first. It waits
    while the pointer is on the carousel, while the pages are dragged and
    while the keyboard is in it; a page chosen by the user starts the
    interval again.
*)
val carousel_set_autoplay : Types.widget -> float -> unit

val carousel_get_autoplay : Types.widget -> float

(** The dots along the bottom edge (the right edge when vertical), one per page (default R_TRUE). *)
val carousel_set_indicators_visible : Types.widget -> bool -> unit

val carousel_get_indicators_visible : Types.widget -> bool

(** The previous / next buttons shown while the pointer is on the carousel (default R_TRUE). *)
val carousel_set_arrows_visible : Types.widget -> bool -> unit

val carousel_get_arrows_visible : Types.widget -> bool

(** R_HORIZONTAL: the pages side by side (default); R_VERTICAL: one above the other. *)
val carousel_set_orientation : Types.widget -> Types.Orientation.t -> unit

val carousel_get_orientation : Types.widget -> Types.Orientation.t

val map_view_create : unit -> (Types.widget, Error.t) result

(** Centers the map on a place. The latitude is held within +/-85.0511; the longitude wraps. *)
val map_view_set_center : Types.widget -> latitude:float -> longitude:float -> unit

(** The place at the middle of the map (longitude from -180 to 180). *)
val map_view_get_center : Types.widget -> float * float

(** The zoom: 0 shows the whole world in one tile, each step doubles the scale. Fractions are allowed. *)
val map_view_set_zoom : Types.widget -> float -> unit

val map_view_get_zoom : Types.widget -> float

(** The zooms the user can reach (default 0 to 19, at most 0 to 24). Tiles are asked for at whole zooms of this range. *)
val map_view_set_zoom_range : Types.widget -> min_zoom:float -> max_zoom:float -> unit

val map_view_get_zoom_range : Types.widget -> float * float

(** Glides to a place and a zoom (at once when animations are off). *)
val map_view_animate_to : Types.widget -> latitude:float -> longitude:float -> zoom:float -> unit

(** The place at a point of the widget. *)
val map_view_screen_to_latlon : Types.widget -> x:float -> y:float -> float * float

(** Where a place is in the widget (of the copies of the world side by side, the one nearest the middle). *)
val map_view_latlon_to_screen : Types.widget -> latitude:float -> longitude:float -> float * float

(** A tile as the bytes of an image file (PNG, JPEG...), decoded on the calling thread. Thread-safe. *)
val map_view_set_tile_data : Types.widget -> z:int -> x:int -> y:int -> string -> unit

(** There is no such tile: the coarser one stays shown in its place. Thread-safe. *)
val map_view_set_tile_failed : Types.widget -> z:int -> x:int -> y:int -> unit

(** Reads the tiles from files instead of asking for them: a path
    where {z}, {x} and {y} are replaced ({-y}: the row counted from the
    south, as in TMS and MBTiles). The files are read and decoded on a
    worker thread; a missing file is a tile that failed. NULL or "": the
    tile callback again. Local files only.
*)
val map_view_set_tile_path : Types.widget -> string option -> unit

val map_view_get_tile_path : Types.widget -> string

(** Logical size of a tile at a whole zoom (default 256, from 16 to 1024): larger tiles show the map larger. *)
val map_view_set_tile_size : Types.widget -> int -> unit

val map_view_get_tile_size : Types.widget -> int

(** Memory the decoded tiles may take, in bytes (default 64 MiB). The tiles on screen are always kept. *)
val map_view_set_cache_size : Types.widget -> int -> unit

(** Memory the decoded tiles take now, in bytes. *)
val map_view_get_cache_usage : Types.widget -> int

(** Forgets every tile (they are asked for again): the tiles of the source changed. *)
val map_view_clear_tiles : Types.widget -> unit

val map_view_get_tile_state : Types.widget -> z:int -> x:int -> y:int -> Types.Map_tile_state.t

(** Adds a pin at a place, with a label written next to it (may be NULL). Returns its id (from 1), or -1. *)
val map_view_add_marker : Types.widget -> latitude:float -> longitude:float -> string option -> int

val map_view_remove_marker : Types.widget -> int -> unit

val map_view_clear_markers : Types.widget -> unit

val map_view_get_marker_count : Types.widget -> int

val map_view_set_marker_position : Types.widget -> int -> latitude:float -> longitude:float -> unit

val map_view_set_marker_label : Types.widget -> int -> string -> unit

(** The color of a pin (by default the accent of the theme). *)
val map_view_set_marker_color : Types.widget -> int -> r:float -> g:float -> b:float -> a:float -> unit

(** A line written in the bottom right corner: the credit most tile
    licences ask for, such as "(c) OpenStreetMap contributors". NULL or "": none.
*)
val map_view_set_attribution : Types.widget -> string option -> unit

val map_view_get_attribution : Types.widget -> string

(** Returns: R_TRUE when web views show pages here (the system has an engine Raven can embed, and Raven runs with a window system). *)
val system_web_view_is_supported : unit -> bool

val system_web_view_create : unit -> (Types.widget, Error.t) result

(** Goes to an address ("https://...", "file:///...", "about:blank"). A file: address may read the files of its folder. *)
val system_web_view_load_url : Types.widget -> string -> unit

(** Shows a file of the computer (an .html file, and what it refers to in its folder). *)
val system_web_view_load_file : Types.widget -> string -> unit

(** Shows HTML given as text.
    base_url Where the relative addresses of the text are looked
    for ("file:///Users/me/app/pages/", "https://example.org/"), or NULL.
*)
val system_web_view_load_html : Types.widget -> string -> string option -> unit

val system_web_view_reload : Types.widget -> unit

val system_web_view_stop : Types.widget -> unit

val system_web_view_go_back : Types.widget -> unit

val system_web_view_go_forward : Types.widget -> unit

val system_web_view_can_go_back : Types.widget -> bool

val system_web_view_can_go_forward : Types.widget -> bool

(** Returns: The address of the page shown (the one asked for, where unsupported). Valid until it changes. *)
val system_web_view_get_url : Types.widget -> string

(** Returns: The title of the page, "" when it has none. Valid until it changes. *)
val system_web_view_get_title : Types.widget -> string

val system_web_view_is_loading : Types.widget -> bool

(** Returns: Why the last page could not be shown, or "" when all is well. *)
val system_web_view_get_error : Types.widget -> string

(** Returns: R_TRUE when the system can play media here (the framework is there). *)
val media_is_supported : unit -> bool

(** Returns: The framework that plays: "AVFoundation", "Media Foundation", "GStreamer"; "" where none. *)
val media_get_backend_name : unit -> string

(** A player with nothing loaded, for sound or for pictures drawn by the application. *)
val media_player_create : unit -> (Types.media_player, Error.t) result

(** Stops and deletes a player made by Rmedia_player_create (the one of a VideoView goes with it). *)
val media_player_destroy : Types.media_player -> unit

(** Returns: R_TRUE while the player exists (a sound of Rsound_play is gone once it ended). *)
val media_player_is_valid : Types.media_player -> bool

(** Opens a file; it is then paused at its start (R_MEDIA_LOADING,
    then R_MEDIA_PAUSED). What was loaded before is stopped.
    Returns: R_FALSE when it cannot even be opened (the state is then R_MEDIA_ERROR).
*)
val media_player_load_file : Types.media_player -> string -> bool

(** Opens an address ("https://...", "file:///..."), where the system streams it. *)
val media_player_load_url : Types.media_player -> string -> bool

(** Stops and lets go of what is loaded (R_MEDIA_EMPTY). *)
val media_player_close : Types.media_player -> unit

(** Returns: The file or address loaded, "" when none. *)
val media_player_get_source : Types.media_player -> string

(** Plays. While it loads, it plays as soon as it can; at its end, it starts again. *)
val media_player_play : Types.media_player -> unit

val media_player_pause : Types.media_player -> unit

(** Pauses and goes back to the start. *)
val media_player_stop : Types.media_player -> unit

(** Goes to a time, in seconds from the start (playing or paused, it stays so). *)
val media_player_seek : Types.media_player -> float -> unit

val media_player_get_state : Types.media_player -> Types.Media_state.t

(** Returns: Seconds from the start. *)
val media_player_get_position : Types.media_player -> float

(** Returns: Seconds; 0 while it loads, and for a live stream. *)
val media_player_get_duration : Types.media_player -> float

(** Returns: R_TRUE when it has a picture; `width` and `height` (may be NULL) receive its size in pixels. *)
val media_player_get_video_size : Types.media_player -> bool * int * int

val media_player_has_audio : Types.media_player -> bool

(** Returns: Why it cannot be played, "" when all is well. *)
val media_player_get_error : Types.media_player -> string

(** The loudness, 0 (silent) to 1 (as recorded, the default). *)
val media_player_set_volume : Types.media_player -> float -> unit

val media_player_get_volume : Types.media_player -> float

val media_player_set_muted : Types.media_player -> bool -> unit

val media_player_is_muted : Types.media_player -> bool

(** R_TRUE: at its end it starts again (R_MEDIA_EVENT_ENDED is not sent). *)
val media_player_set_loop : Types.media_player -> bool -> unit

val media_player_get_loop : Types.media_player -> bool

(** The speed: 1 normal, 0.5 half, 2 twice (0.25 to 4; the sound follows where the system can). *)
val media_player_set_rate : Types.media_player -> float -> unit

val media_player_get_rate : Types.media_player -> float

(** The picture of now, as a texture to draw (Rdraw_image, an
    Image): brought up to date by this call, so call it each time you
    draw, from the UI thread. The same texture all along, while the size of
    the picture stays the same. R_INVALID_ID before the first picture.
*)
val media_player_get_texture : Types.media_player -> Types.texture option

(** Returns: The pictures taken from the stream since it was loaded (a measure of the frame rate, a test). *)
val media_player_get_frame_count : Types.media_player -> int

(** Plays a sound once, for the interface (a click, a chime), and
    forgets it: the player it makes deletes itself at the end, or on an
    error. Several play at once.
    volume 0 to 1.
    Returns: That player, valid until the sound ends (to stop it sooner);
    R_INVALID_ID when it cannot be played.
*)
val sound_play : string -> float -> (Types.media_player, Error.t) result

(** Stops every sound of Rsound_play. *)
val sound_stop_all : unit -> unit

(** VideoView: the picture of a media player, fitted in the widget as an
    Image (Rvideo_view_set_stretch), with controls over it when asked:
    play / pause, the time, a bar to go anywhere in it, the sound and its
    loudness, and full screen when the application handles it. The
    keyboard: Space or K plays and pauses, Left / Right go 5 seconds back
    and forth, Home / End to the start and the end, Up / Down change the
    loudness, M turns the sound off and on. A sound without picture shows
    its name. Where media cannot be played (Rmedia_is_supported) it shows
    why.

    The action of the widget (Rwidget_set_action, OnChanged in XML) is
    fired each time its state changes.
*)
val video_view_create : unit -> (Types.widget, Error.t) result

(** Returns: Its player, for every Rmedia_player_* function (they also take the VideoView itself). *)
val video_view_get_player : Types.widget -> Types.media_player option

(** Shortcuts for Rmedia_player_load_file / _load_url on its player; with AutoPlay, it plays. *)
val video_view_load_file : Types.widget -> string -> bool

val video_view_load_url : Types.widget -> string -> bool

(** R_TRUE: what is loaded plays at once (XML AutoPlay). Default R_FALSE. *)
val video_view_set_autoplay : Types.widget -> bool -> unit

val video_view_get_autoplay : Types.widget -> bool

(** How the picture fills the widget, as an Image: R_STRETCH_FIT (the default) keeps all of it. *)
val video_view_set_stretch : Types.widget -> Types.Stretch.t -> unit

val video_view_get_stretch : Types.widget -> Types.Stretch.t

(** R_TRUE shows the controls over the bottom of the picture (XML
    Controls): always while it does not play, while the pointer moves
    over it or the keyboard uses them; they hide 3 seconds after. Default R_FALSE.
*)
val video_view_set_controls : Types.widget -> bool -> unit

val video_view_get_controls : Types.widget -> bool

(** Returns: R_TRUE while the controls are shown (they hide while it plays). *)
val video_view_are_controls_visible : Types.widget -> bool

(** The state the button shows (also set by its clicks). *)
val video_view_set_fullscreen : Types.widget -> bool -> unit

val video_view_is_fullscreen : Types.widget -> bool

val pdf_document_create : unit -> (Types.resource, Error.t) result

val pdf_document_delete : Types.resource -> unit

(** The information of the document, shown by readers (the title in their window). *)
val pdf_document_set_title : Types.resource -> string -> unit

val pdf_document_set_author : Types.resource -> string -> unit

val pdf_document_set_subject : Types.resource -> string -> unit

(** Adds a page of a size in points; drawing goes to it. Returns its index, -1 for an invalid size. *)
val pdf_document_add_page : Types.resource -> width:float -> height:float -> int

val pdf_document_get_page_count : Types.resource -> int

val pdf_document_set_fill_color : Types.resource -> r:float -> g:float -> b:float -> a:float -> unit

val pdf_document_set_stroke_color : Types.resource -> r:float -> g:float -> b:float -> a:float -> unit

(** Width of the lines and outlines, in points (default 1). *)
val pdf_document_set_line_width : Types.resource -> float -> unit

(** A rectangle, its corners rounded by `radius`; `paint` is a bitmask of RPdfPaint. *)
val pdf_document_draw_rect : Types.resource -> x:float -> y:float -> width:float -> height:float -> radius:float -> Types.Pdf_paint.t -> unit

(** The ellipse inside a rectangle. *)
val pdf_document_draw_ellipse : Types.resource -> x:float -> y:float -> width:float -> height:float -> Types.Pdf_paint.t -> unit

(** A line in the stroke color. *)
val pdf_document_draw_line : Types.resource -> x1:float -> y1:float -> x2:float -> y2:float -> unit

(** Adds a TrueType font (.ttf) to the document (the data is
    copied, and embedded in the file). Returns its number for
    Rpdf_document_set_font, -1 when it is not a TrueType font.
*)
val pdf_document_add_font : Types.resource -> string -> int

val pdf_document_add_font_from_file : Types.resource -> string -> int

(** The font of the text drawn next: an RPdfFont or a number of Rpdf_document_add_font, a size in points, a bitmask of RPdfTextStyle. *)
val pdf_document_set_font : Types.resource -> int -> float -> Types.Pdf_text_style.t -> unit

(** Distance between two lines of text in the current font. *)
val pdf_document_get_line_height : Types.resource -> float

(** Width of a text in the current font, in points (of its widest line). *)
val pdf_document_measure_text : Types.resource -> string -> float

(** Text in the fill color, the top of its first line at y ('\n'
    starts a line below). Returns its width.
*)
val pdf_document_draw_text : Types.resource -> x:float -> y:float -> string -> float

(** Text wrapped at the spaces to fit `width`, each line placed by
    `align` (R_HALIGN_LEFT, R_HALIGN_CENTER or R_HALIGN_RIGHT). Returns the
    height it took.
*)
val pdf_document_draw_paragraph : Types.resource -> x:float -> y:float -> width:float -> string -> Types.Rh_align.t -> float

(** What a window shows (Rwindow_capture), as a picture: a report of
    the screen, a chart. A width and height of 0: the size it has on the
    screen. Returns R_FALSE when the window cannot be captured.
*)
val pdf_document_draw_window : document:Types.resource -> window:Types.window -> x:float -> y:float -> width:float -> height:float -> bool

(** Writes the file. Returns R_FALSE when it cannot be written. *)
val pdf_document_save : Types.resource -> string -> bool
