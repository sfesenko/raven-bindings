(* Generated from the C headers by tools/bindgen (Raven 0.3): do not edit. *)
[@@@warning "-33"]

open Ctypes
open Raven_common.Types

(** Shortcut for Rwidget_create(R_WIDGET_LABEL) + Rlabel_set_text. *)
val rlabel_create : string -> rid

(** Sets the text. '\n' starts a new line. *)
val rlabel_set_text : rid -> string -> unit

val rlabel_get_text : rid -> string

(** R_INVALID_ID uses the theme font. *)
val rlabel_set_font : label:rid -> font:rid -> unit

(** Font size in logical units. 0 uses R_METRIC_FONT_SIZE. *)
val rlabel_set_text_size : rid -> float -> unit

val rlabel_set_text_align : rid -> int -> unit

(** R_TRUE wraps the text on the width given by the parent. *)
val rlabel_set_wrap : rid -> bool -> unit

(** Text color (R_COLOR_TEXT of this widget). *)
val rlabel_set_color : rid -> r:float -> g:float -> b:float -> a:float -> unit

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
val rlabel_set_markdown : rid -> bool -> unit

val rlabel_get_markdown : rid -> bool

(** Markdown: draws the blocks of code whose language is "mermaid"
    as diagrams (on by default; see MERMAID VIEW in raven_tools.h). Off,
    they are shown as code. A diagram wider than the label is scaled down.
*)
val rlabel_set_mermaid : rid -> bool -> unit

val rlabel_get_mermaid : rid -> bool

(** Markdown: shows a floating copy button in the top-right corner
    of fenced code blocks (on by default; CodeCopy="false" in XML turns it
    off). Clicking it copies the raw code of the block to the clipboard.
*)
val rlabel_set_code_copy : rid -> bool -> unit

val rlabel_get_code_copy : rid -> bool

val rlabel_set_link_callback : rid -> r_label_link_callback option -> unit ptr -> unit

(** The text of a Markdown label without its marks, as a reader sees it. Valid until the next call. *)
val rlabel_get_plain_text : rid -> string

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
val rlabel_set_selectable : rid -> bool -> unit

val rlabel_get_selectable : rid -> bool

(** The text selected, as Ctrl+C copies it ("" when nothing is). Valid until the next call. *)
val rlabel_get_selected_text : rid -> string

(** Selects the whole text of a selectable label. *)
val rlabel_select_all : rid -> unit

val rlabel_clear_selection : rid -> unit

(** Shortcut for Rwidget_create(R_WIDGET_BUTTON) + Rbutton_set_text. *)
val rbutton_create : string -> rid

(** Sets the content of the button to a label. A button can instead
    hold any single child widget (Rwidget_add_child), e.g. an HBox with an icon.
*)
val rbutton_set_text : rid -> string -> unit

val rbutton_set_style : rid -> int -> unit

val rbutton_set_clicked_callback : rid -> r_button_clicked_callback option -> unit ptr -> unit

val rcheckbox_create : string -> rid

val rcheckbox_set_text : rid -> string -> unit

val rcheckbox_get_text : rid -> string

val rcheckbox_set_checked : rid -> bool -> unit

val rcheckbox_is_checked : rid -> bool

val rcheckbox_set_style : rid -> int -> unit

val rcheckbox_set_changed_callback : rid -> r_checkbox_changed_callback option -> unit ptr -> unit

val rslider_set_range : rid -> minimum:float -> maximum:float -> unit

val rslider_set_value : rid -> float -> unit

val rslider_get_value : rid -> float

(** The range given with Rslider_set_range and the step (NULL for what is not wanted).

    Returns (minimum, maximum, step).
*)
val rslider_get_range : rid -> float * float * float

(** Snaps the value to multiples of `step`. 0 = continuous (default). *)
val rslider_set_step : rid -> float -> unit

val rslider_set_orientation : rid -> int -> unit

val rslider_set_changed_callback : rid -> r_slider_changed_callback option -> unit ptr -> unit

(** Progress between 0 and 1. *)
val rprogress_bar_set_value : rid -> float -> unit

val rprogress_bar_get_value : rid -> float

val rimage_set_texture : image:rid -> texture:rid -> unit

(** Color the image is multiplied by (white by default). An SVG in
    currentColor (Ricon_get, Rtexture_create_from_svg) is drawn in the color of
    the text around it until a tint is given; then in the tint. XML: Tint.
*)
val rimage_set_tint_color : rid -> r:float -> g:float -> b:float -> a:float -> unit

(** R_TRUE: the image is tinted with the text color around it (white icons that follow the theme). XML: TintText. *)
val rimage_set_tint_text : rid -> bool -> unit

val rimage_set_stretch : rid -> int -> unit

(** Part of the texture to show, in UV coordinates. Default: 0, 0, 1, 1. *)
val rimage_set_region : rid -> min_u:float -> min_v:float -> max_u:float -> max_v:float -> unit

val rimage_set_corner_radius : rid -> float -> unit

(** R_TRUE when the texture of the image is an animated GIF or APNG (two frames or more). *)
val rimage_is_animated : rid -> bool

(** Returns: The frames of its animation; 1 for a still image, 0 without a texture. *)
val rimage_get_frame_count : rid -> int

(** Returns: The seconds one play of its animation lasts (0 for a still image). *)
val rimage_get_duration : rid -> float

(** Returns: The seconds a frame of its animation is shown (0 for a frame that does not exist). *)
val rimage_get_frame_delay : rid -> int -> float

(** Plays the animation from the frame it is on (from the first
    again when it had finished). An Image plays as soon as it is given an
    animated texture, unless XML says Animate="false".
*)
val rimage_play : rid -> unit

(** Stops the animation on the frame it is on. *)
val rimage_pause : rid -> unit

(** Stops the animation and shows its first frame. *)
val rimage_stop : rid -> unit

val rimage_is_playing : rid -> bool

(** Shows a frame (from 0), playing on from it if it plays. *)
val rimage_set_frame : rid -> int -> unit

val rimage_get_frame : rid -> int

(** How many times the animation plays before it stops on its last
    frame: 0 forever, -1 what the file says (the default). XML: Loop
    (a number; also Forever, Once).
*)
val rimage_set_loop_count : rid -> int -> unit

(** Returns: The plays of the animation (0: forever), the file's unless it was set. *)
val rimage_get_loop_count : rid -> int

val rimage_set_finished_callback : rid -> r_image_finished_callback option -> unit ptr -> unit

(** A LottieView with no animation; it plays the one it is given (Rlottie_view_load_file). *)
val rlottie_view_create : unit -> rid

(** Loads a Lottie file (.json) and plays it from its start unless
    autoplay is off. XML: Source (relative to the XML file).
    Returns: R_FALSE when it cannot be read or is not a Lottie animation (Rlottie_view_get_error); the view is then empty.
*)
val rlottie_view_load_file : rid -> string -> bool

(** Loads a Lottie animation held in memory (the JSON text, `size` bytes). Returns: R_FALSE as Rlottie_view_load_file. *)
val rlottie_view_load_data : rid -> unit ptr -> Unsigned.size_t -> bool

(** R_TRUE when the view holds an animation. *)
val rlottie_view_is_loaded : rid -> bool

(** Returns: Why the last load failed (with the byte of the JSON where it went wrong), or "". *)
val rlottie_view_get_error : rid -> string

(** Returns: The name the file gives the animation ("nm"), or "". *)
val rlottie_view_get_name : rid -> string

(** Plays from the frame it is on (from the start of its segment again when it had completed). *)
val rlottie_view_play : rid -> unit

(** Stops on the frame it is on. *)
val rlottie_view_pause : rid -> unit

(** Stops and goes back to the start of its segment (its end, played backwards). *)
val rlottie_view_stop : rid -> unit

val rlottie_view_is_playing : rid -> bool

(** R_FALSE: an animation loaded waits for Rlottie_view_play (default R_TRUE). XML: AutoPlay. *)
val rlottie_view_set_autoplay : rid -> bool -> unit

(** Shows a frame (from 0 to Rlottie_view_get_frame_count; fractions allowed), playing on from it if it plays. XML: Frame. *)
val rlottie_view_set_frame : rid -> float -> unit

val rlottie_view_get_frame : rid -> float

(** Shows the frame at `progress` (0..1) of its segment. XML: Progress. *)
val rlottie_view_set_progress : rid -> float -> unit

val rlottie_view_get_progress : rid -> float

(** R_TRUE (the default): it starts its segment again when it reaches its end; R_FALSE: it stops there. XML: Loop. *)
val rlottie_view_set_loop : rid -> bool -> unit

val rlottie_view_get_loop : rid -> bool

(** Speed of the playback (1: as the file says, 2: twice as fast, negative: backwards). XML: Speed. *)
val rlottie_view_set_speed : rid -> float -> unit

val rlottie_view_get_speed : rid -> float

(** Plays only the frames from `from_frame` to `to_frame` (an intro,
    then a loop of its middle). `to_frame` <= `from_frame` plays the whole
    animation again. XML: Segment="from, to".
*)
val rlottie_view_set_segment : rid -> from_frame:float -> to_frame:float -> unit

(** Returns (from_frame, to_frame). *)
val rlottie_view_get_segment : rid -> float * float

(** Returns: The frames of the animation (its end frame); 0 without an animation. *)
val rlottie_view_get_frame_count : rid -> float

(** Returns: The frames per second of the animation. *)
val rlottie_view_get_frame_rate : rid -> float

(** Returns: The seconds one play of the whole animation lasts at speed 1. *)
val rlottie_view_get_duration : rid -> float

(** The size of the animation, in its units (the size the view asks for unless it is given one).

    Returns (width, height).
*)
val rlottie_view_get_size : rid -> float * float

(** How the animation fits the view (default R_STRETCH_FIT), as an Image. XML: Stretch. *)
val rlottie_view_set_stretch : rid -> int -> unit

val rlottie_view_set_callback : rid -> r_lottie_callback option -> unit ptr -> unit

(** Draws a frame of its animation into tightly packed RGBA8 pixels,
    fitted in `width` x `height` (at most 4096 each), whatever the view
    shows: a texture of the application, a test.
    Returns: The pixels, to release with Rpixels_free; NULL without an animation.
*)
val rlottie_view_render : rid -> float -> width:int -> height:int -> Unsigned.uint8 ptr

(** Draws a frame of a Lottie animation held in memory into tightly
    packed RGBA8 pixels, fitted in `width` x `height`, without a widget.
    Thread-safe.
    Returns: The pixels, to release with Rpixels_free; NULL when the data is not a Lottie animation.
*)
val rlottie_render : unit ptr -> Unsigned.size_t -> float -> width:int -> height:int -> Unsigned.uint8 ptr

(** Reads what a Lottie animation held in memory is: its size, its
    frames per second and its frames. Each pointer may be NULL. Thread-safe.
    Returns: R_FALSE when the data is not a Lottie animation.

    Returns (result, width, height, frame_rate, frame_count).
*)
val rlottie_get_info : unit ptr -> Unsigned.size_t -> bool * float * float * float * float

val rtext_input_set_text : rid -> string -> unit

val rtext_input_get_text : rid -> string

(** Dimmed text shown while the input is empty. *)
val rtext_input_set_placeholder : rid -> string -> unit

val rtext_input_set_password : rid -> bool -> unit

val rtext_input_is_password : rid -> bool

val rtext_input_is_read_only : rid -> bool

val rtext_input_set_read_only : rid -> bool -> unit

(** Maximum number of characters. 0 = no limit (default). *)
val rtext_input_set_max_length : rid -> int -> unit

val rtext_input_select_all : rid -> unit

(** What it holds: picks the on-screen keyboard on mobile. Default: R_TEXT_INPUT_TYPE_TEXT. *)
val rtext_input_set_input_type : rid -> int -> unit

val rtext_input_get_input_type : rid -> int

(** The return key of the on-screen keyboard (Done, Next, Search...). Default: R_RETURN_KEY_DEFAULT. *)
val rtext_input_set_return_key : rid -> int -> unit

val rtext_input_get_return_key : rid -> int

(** Called on every edit. *)
val rtext_input_set_changed_callback : rid -> r_text_changed_callback option -> unit ptr -> unit

(** Called when Enter is pressed. This also fires the action of the widget. *)
val rtext_input_set_committed_callback : rid -> r_text_changed_callback option -> unit ptr -> unit

(** Underlines the misspelled words with a wavy line (R_COLOR_SPELLING);
    a right click on one offers corrections (see SPELL CHECKING). Off by
    default. A password is never checked.
*)
val rtext_input_set_spell_check : rid -> bool -> unit

val rtext_input_get_spell_check : rid -> bool

(** Language of the spell checking ("en_US", "fr"...). NULL: the default (Rspell_set_language). *)
val rtext_input_set_spell_language : rid -> string option -> unit

(** R_TRUE when the system has a spell checker that Raven can use. *)
val rspell_is_supported : unit -> bool

(** The languages the checker has dictionaries for. *)
val rspell_get_language_count : unit -> int

val rspell_get_language_at : int -> string option

(** The language used when a widget or a call gives none. NULL
    follows the locale again.
    Returns: R_FALSE when the checker has no dictionary for it (the default
    of the system is then used).
*)
val rspell_set_language : string option -> bool

(** The code of the language used by default, as the checker names it; "" when there is no checker. *)
val rspell_get_language : unit -> string

(** Checks a text. `language` NULL: the default.
    Returns: The number of misspelled words, read with Rspell_get_misspelling.
*)
val rspell_check : string -> string option -> int

(** A misspelled word found by the last Rspell_check: bytes [start, end) of its text.

    Returns (result, start, end).
*)
val rspell_get_misspelling : int -> int * int * int

(** Returns: The number of corrections for a word (best first), read with Rspell_get_suggestion. *)
val rspell_suggest : word:string -> language:string -> int

(** A correction found by the last Rspell_suggest; valid until the next call. *)
val rspell_get_suggestion : int -> string option

(** Adds a word to the dictionary of the user, which the system keeps (with Hunspell alone: for the session). *)
val rspell_learn : word:string -> language:string -> unit

(** The word is no longer a misspelling, in every language, until the application quits. *)
val rspell_ignore : string -> unit

val rspin_box_set_range : rid -> minimum:float -> maximum:float -> unit

val rspin_box_set_value : rid -> float -> unit

val rspin_box_get_value : rid -> float

(** The range and the step (NULL for what is not wanted).

    Returns (minimum, maximum, step).
*)
val rspin_box_get_range : rid -> float * float * float

val rspin_box_set_step : rid -> float -> unit

(** Digits shown after the decimal point. Default: 2. *)
val rspin_box_set_decimals : rid -> int -> unit

(** Step buttons in the looks of Raven too: a down button at the left
    end and an up button at the right end, the value between them (XML
    `Buttons="True"`). A click steps once; holding a button repeats its step.
    The platform looks (Windows, GNOME, macOS) always draw their own buttons.
    Default: R_FALSE (drag to scrub, arrows / wheel to step).
*)
val rspin_box_set_buttons : rid -> bool -> unit

val rspin_box_get_buttons : rid -> bool

val rspin_box_set_changed_callback : rid -> r_spin_box_changed_callback option -> unit ptr -> unit

(** Returns: The index of the new item. *)
val rcombo_box_add_item : rid -> string -> int

val rcombo_box_clear_items : rid -> unit

val rcombo_box_get_item_count : rid -> int

val rcombo_box_get_item_text : rid -> int -> string

(** Selects an item. -1 selects nothing. *)
val rcombo_box_set_selected : rid -> int -> unit

val rcombo_box_get_selected : rid -> int

val rcombo_box_set_changed_callback : rid -> r_combo_box_changed_callback option -> unit ptr -> unit

(** R_TRUE: the combo box is a text field with its list: the user
    may type a text that is not one of the items (Editable="true"). The text
    is Rcombo_box_get_text; choosing an item puts its text there. A typed
    text equal to an item selects it, any other selects nothing (-1).
*)
val rcombo_box_set_editable : rid -> bool -> unit

val rcombo_box_is_editable : rid -> bool

(** R_TRUE: typing in the combo box filters its list (Searchable="true"):
    the items that contain what was typed, without regard to case or
    accents ("zoe" finds "Zoë", "sao" finds "São Paulo"), or a row saying that nothing
    matches. Up and Down move in the list, Enter chooses, Escape closes it.
    A searchable combo box that is not editable comes back to the item
    chosen when nothing is.
*)
val rcombo_box_set_searchable : rid -> bool -> unit

val rcombo_box_is_searchable : rid -> bool

(** The text shown: what was typed in an editable combo box, else the text of the selected item ("" for none). *)
val rcombo_box_get_text : rid -> string

(** Editable combo box: sets the text of the field (the item equal to it is selected); otherwise selects the item with this text. *)
val rcombo_box_set_text : rid -> string -> unit

val rcombo_box_set_text_changed_callback : rid -> r_combo_box_text_callback option -> unit ptr -> unit

(** Opens (R_TRUE) or closes the list. *)
val rcombo_box_set_open : rid -> bool -> unit

val rcombo_box_is_open : rid -> bool

(** R_HORIZONTAL draws a horizontal line (default). *)
val rseparator_set_orientation : rid -> int -> unit

(** Returns: The index of the new item. *)
val rlist_view_add_item : rid -> string -> int

val rlist_view_set_item_text : rid -> int -> string -> unit

val rlist_view_get_item_text : rid -> int -> string

val rlist_view_remove_item : rid -> int -> unit

val rlist_view_clear_items : rid -> unit

val rlist_view_get_item_count : rid -> int

val rlist_view_set_virtual_items : rid -> int -> r_list_item_text_callback option -> unit ptr -> unit

val rlist_view_set_item_color_callback : rid -> r_list_item_color_callback option -> unit ptr -> unit

(** Selects a row. -1 selects nothing. *)
val rlist_view_set_selected : rid -> int -> unit

val rlist_view_get_selected : rid -> int

val rlist_view_scroll_to_item : rid -> int -> unit

val rlist_view_set_selection_changed_callback : rid -> r_list_event_callback option -> unit ptr -> unit

(** Called on double click or Enter. This also fires the action of the widget. *)
val rlist_view_set_activated_callback : rid -> r_list_event_callback option -> unit ptr -> unit

(** Adds an item.
    parent_item Item to add under, or R_INVALID_ID for a top-level item.
    Returns: The handle of the new item.
*)
val rtree_view_add_item : tree_view:rid -> parent_item:rid -> string -> rid

(** Deletes an item and its descendants. *)
val rtree_item_destroy : rid -> unit

val rtree_view_clear_items : rid -> unit

val rtree_item_is_valid : rid -> bool

val rtree_item_set_text : rid -> string -> unit

val rtree_item_get_text : rid -> string

val rtree_item_set_expanded : rid -> bool -> unit

val rtree_item_is_expanded : rid -> bool

val rtree_item_set_user_handle : rid -> unit ptr -> unit

val rtree_item_get_user_handle : rid -> unit ptr

(** Top-level items of a tree. *)
val rtree_view_get_item_count : rid -> int

val rtree_view_get_item : rid -> int -> rid

(** Returns: The parent item, or R_INVALID_ID for a top-level item. *)
val rtree_item_get_parent : rid -> rid

val rtree_item_get_child_count : rid -> int

val rtree_item_get_child : rid -> int -> rid

(** Selects an item. R_INVALID_ID selects nothing. *)
val rtree_view_set_selected_item : tree_view:rid -> item:rid -> unit

val rtree_view_get_selected_item : rid -> rid

val rtree_view_set_selection_changed_callback : rid -> r_tree_event_callback option -> unit ptr -> unit

(** Called on double click or Enter. This also fires the action of the widget. *)
val rtree_view_set_activated_callback : rid -> r_tree_event_callback option -> unit ptr -> unit

(** Icon drawn before the text of the item (a region u0,v0,u1,v1 of the texture). R_INVALID_ID removes it.
    An SVG in currentColor (Ricon_get) takes the color of the text. XML: Icon on an Item.
*)
val rtree_item_set_icon : item:rid -> texture:rid -> u0:float -> v0:float -> u1:float -> v1:float -> unit

(** Color of the text of the item; alpha 0 goes back to the theme. *)
val rtree_item_set_text_color : rid -> r:float -> g:float -> b:float -> a:float -> unit

(** Several items can be selected: Ctrl + click adds or removes one,
    Shift + click selects a range. The selection callback receives the item
    clicked last (the primary one, Rtree_view_get_selected_item).
*)
val rtree_view_set_multi_select : rid -> bool -> unit

val rtree_item_set_selected : rid -> bool -> unit

val rtree_item_is_selected : rid -> bool

val rtree_view_clear_selection : rid -> unit

(** Selected items, top to bottom. *)
val rtree_view_get_selection_count : rid -> int

val rtree_view_get_selection : rid -> int -> rid

val rtree_view_scroll_to_item : tree_view:rid -> item:rid -> unit

val rtree_view_set_context_callback : rid -> r_tree_context_callback option -> unit ptr -> unit

(** Items can be dragged: the selection is given to Rdrag_begin with
    this type and, as data, the handles of the items in decimal separated
    by spaces. NULL: no drag (default).

    [None] disables dragging.
*)
val rtree_view_set_drag_type : rid -> string option -> unit

(** Item at a point relative to the tree (drop callbacks give local_x, local_y), or R_INVALID_ID. *)
val rtree_view_get_item_at : rid -> local_x:float -> local_y:float -> rid

(** Highlights where a drop would go: an item, or the whole tree (`whole_tree`). R_INVALID_ID, 0 removes it. *)
val rtree_view_set_drop_highlight : tree_view:rid -> item:rid -> bool -> unit

(** The menu bar of the system. On macOS, the first MenuBar of a
    window is shown in the bar at the top of the screen while the window is
    the active one, after the menu of the application (About, Hide, Quit);
    it then takes no room in the window. Its shortcuts are those of the
    system: R_MOD_SUPER is Command, R_MOD_CTRL is Control. Elsewhere it is
    drawn in the window. On by default; R_FALSE keeps it in the window
    everywhere. In XML: <MenuBar Native="false">.
*)
val rmenu_bar_set_native : rid -> bool -> unit

(** Returns: R_TRUE while the menu bar is shown by the system instead of the window. *)
val rmenu_bar_is_native : rid -> bool

(** Creates a menu inside a menu bar or as a sub-menu of another menu. *)
val rmenu_add_menu : rid -> string -> rid

val rmenu_set_title : rid -> string -> unit

val rmenu_add_item : rid -> string -> rid

val rmenu_add_separator : rid -> rid

(** A noninteractive caption row, skipped by keyboard navigation. *)
val rmenu_add_header : rid -> string -> rid

(** A vertical divider between titles of an in-window MenuBar. Ignored by native macOS bars. *)
val rmenu_bar_add_divider : rid -> rid

(** Title color in an in-window bar; alpha 0 restores the theme. Ignored by native macOS bars. *)
val rmenu_set_title_color : rid -> r:float -> g:float -> b:float -> a:float -> unit

val rmenu_item_set_text : rid -> string -> unit

val rmenu_item_get_text : rid -> string

(** Shows a shortcut next to the item and triggers the item when the
    keys are pressed in the window of its menu bar.
*)
val rmenu_item_set_shortcut : rid -> key:int -> modifiers:int -> unit

(** Display-only shortcut hint; copied, never binds a key. Overrides
    the formatted shortcut without changing its binding. NULL restores the
    formatted shortcut; an empty string hides it. XML: ShortcutText.
*)
val rmenu_item_set_shortcut_text : rid -> string option -> unit

val rmenu_item_set_checkable : rid -> bool -> unit

val rmenu_item_set_checked : rid -> bool -> unit

(** Icon drawn before the text of a menu item (after the check mark column).
    texture R_INVALID_ID removes it. u0, v0, u1, v1 : region of the texture.
    tint    R_TRUE: the texture is a mask drawn in the text color (monochrome icons).
                   An SVG in currentColor (Ricon_get) always is. XML: Icon.
*)
val rmenu_item_set_icon : item:rid -> texture:rid -> u0:float -> v0:float -> u1:float -> v1:float -> bool -> unit

val rmenu_item_is_checked : rid -> bool

val rmenu_item_set_clicked_callback : rid -> r_menu_item_clicked_callback option -> unit ptr -> unit

(** Opens a menu as a popup at a position of the window (logical units). *)
val rmenu_open : menu:rid -> window:rid -> x:float -> y:float -> unit

(** Closes every open menu and popup of the window. *)
val rwindow_close_popups : rid -> unit

(** Gives the tiles: `count` of them, described by `callback`. The selection is cleared. *)
val rtile_view_set_items : rid -> int -> r_tile_item_callback option -> unit ptr -> unit

(** Draws the tiles again (their description changed, not their number). *)
val rtile_view_refresh : rid -> unit

val rtile_view_get_count : rid -> int

(** Size of a tile (its name included) and of its icon. Default 112 x 112, icon 64. *)
val rtile_view_set_tile_size : rid -> width:float -> height:float -> icon_size:float -> unit

val rtile_view_set_empty_text : rid -> string -> unit

(** Layout="Rows": width of the box the icon is drawn in (its height is the
    icon size), for icons that are not square; 0 = square (default). XML: IconWidth.
*)
val rtile_view_set_icon_width : rid -> float -> unit

(** `count` sections, described by `callback`, all unfolded. Rtile_view_set_items removes them: give them after the tiles. *)
val rtile_view_set_sections : rid -> int -> r_tile_section_callback option -> unit ptr -> unit

val rtile_view_get_section_count : rid -> int

(** The section of a tile, or -1 (before the first section). *)
val rtile_view_get_section_of : rid -> int -> int

(** Folds or unfolds a section (the toggled callback is not called). *)
val rtile_view_set_section_folded : rid -> int -> bool -> unit

val rtile_view_is_section_folded : rid -> int -> bool

(** The section whose header is at a point relative to the widget, or -1. *)
val rtile_view_get_section_at : rid -> local_x:float -> local_y:float -> int

(** Called when the user folds or unfolds a section (`index`: the section). *)
val rtile_view_set_section_toggled_callback : rid -> r_tile_event_callback option -> unit ptr -> unit

val rtile_view_set_selected : rid -> int -> bool -> unit

val rtile_view_is_selected : rid -> int -> bool

val rtile_view_clear_selection : rid -> unit

val rtile_view_select_only : rid -> int -> unit

(** The tile clicked last, or -1. *)
val rtile_view_get_current : rid -> int

val rtile_view_get_selection_count : rid -> int

(** Index of the nth selected tile, in order. *)
val rtile_view_get_selection : rid -> int -> int

val rtile_view_scroll_to : rid -> int -> unit

(** Tile at a point relative to the widget (drop callbacks give local_x, local_y), or -1. *)
val rtile_view_get_item_at : rid -> local_x:float -> local_y:float -> int

(** Highlights the tile a drop would go to; -1 removes it. *)
val rtile_view_set_drop_highlight : rid -> int -> unit

(** Tiles can be dragged: the selected tiles are given to Rdrag_begin
    with this type and, as data, their indices separated by spaces.
*)
val rtile_view_set_drag_type : rid -> string -> unit

val rtile_view_set_drag_data_callback : rid -> r_tile_drag_data_callback option -> unit ptr -> unit

(** Tiles can be dragged out of the window, to other applications:
    when the user starts dragging the selected tiles (`index` is the one
    under the pointer), the callback gives their data by calling
    Rdrag_begin_external (the pictures, the files they stand for...), and
    Rdrag_set_image. With a drag type too (Rtile_view_set_drag_type), the
    drag first goes to the drop targets of the window and only leaves it
    with the pointer. NULL: the tiles stay in the application (default).
*)
val rtile_view_set_drag_out_callback : rid -> r_tile_event_callback option -> unit ptr -> unit

val rtile_view_set_selection_changed_callback : rid -> r_tile_event_callback option -> unit ptr -> unit

val rtile_view_set_activated_callback : rid -> r_tile_event_callback option -> unit ptr -> unit

val rtile_view_set_context_callback : rid -> r_tile_context_callback option -> unit ptr -> unit

(** Adds a column.
    width Width in logical units; 0 or less gives the default (120).
    Returns: The index of the column. The stored rows get an empty cell in it.
*)
val rtable_add_column : rid -> string -> float -> int

val rtable_get_column_count : rid -> int

(** Removes the columns and the stored rows. *)
val rtable_clear_columns : rid -> unit

val rtable_set_column_header : rid -> int -> string -> unit

val rtable_get_column_header : rid -> int -> string

val rtable_set_column_width : rid -> int -> float -> unit

(** The width the column has on screen (a filling column takes more than its width). *)
val rtable_get_column_width : rid -> int -> float

(** > 0: the column takes this share of the room the others leave; 0: its width only. *)
val rtable_set_column_fill : rid -> int -> float -> unit

(** R_FALSE: a click on the header does not sort (default R_TRUE). *)
val rtable_set_column_sortable : rid -> int -> bool -> unit

(** Where the texts sit in the cells: 0 left, 0.5 center, 1 right. *)
val rtable_set_column_align : rid -> int -> float -> unit

(** Adds a row.
    cells The texts of the cells, separated by '|' ("Ada|36|London"),
                 or NULL for an empty row; Rtable_set_cell gives a text holding a '|'.
    Returns: The index of the row.
*)
val rtable_add_row : rid -> string option -> int

val rtable_set_cell : rid -> row:int -> column:int -> string -> unit

val rtable_get_cell : rid -> row:int -> column:int -> string

val rtable_remove_row : rid -> int -> unit

val rtable_clear_rows : rid -> unit

val rtable_get_row_count : rid -> int

val rtable_set_virtual_rows : rid -> int -> r_table_cell_text_callback option -> unit ptr -> unit

val rtable_set_cell_color_callback : rid -> r_table_cell_color_callback option -> unit ptr -> unit

(** Stored rows: a fixed text color; column -1 colors the row; cells override it.
    Alpha 0 restores the inherited/theme color. A color from the cell color callback wins over it.
*)
val rtable_set_cell_text_color : rid -> row:int -> column:int -> r:float -> g:float -> b:float -> a:float -> unit

(** Opt into Ctrl/Cmd toggles and Shift ranges; single selection is the default. Same as Rtable_set_selection_mode(MULTIPLE or SINGLE). *)
val rtable_set_multi_select : rid -> bool -> unit

(** Single (default), multiple or no selection (SelectionMode="Multiple" in XML).
    Going to single keeps the selected row, going to none clears the selection.
*)
val rtable_set_selection_mode : rid -> int -> unit

val rtable_get_selection_mode : rid -> int

val rtable_set_row_selected : rid -> int -> bool -> unit

val rtable_is_row_selected : rid -> int -> bool

(** Selects (`selected` R_TRUE) or deselects the rows first..last, both
    included, keeping the others: multiple selection only (in single
    selection, selecting a range selects `last`).
*)
val rtable_select_range : rid -> first:int -> last:int -> bool -> unit

(** Multiple selection: selects every row (Ctrl/Cmd+A). Nothing in the other modes. *)
val rtable_select_all : rid -> unit

val rtable_clear_selection : rid -> unit

val rtable_get_selection_count : rid -> int

(** Selected row at index, top to bottom; -1 outside the selection. *)
val rtable_get_selection : rid -> int -> int

(** The selection as runs of consecutive rows, top to bottom: the
    fast way to go through a large selection (select all of a million rows
    is one range).
*)
val rtable_get_selection_range_count : rid -> int

(** The rows first..last (both included) of a range of the selection. Returns: R_FALSE outside the ranges.

    Returns (result, first, last).
*)
val rtable_get_selection_range : rid -> int -> bool * int * int

(** Replaces the selection with one row. -1 selects nothing, including in multi-select mode. *)
val rtable_set_selected : rid -> int -> unit

(** The selected row (-1: none). In multiple selection, the one
    selected last, or else the first one; the selection changed callback
    receives it.
*)
val rtable_get_selected : rid -> int

(** The row the keyboard is on: the selected row in single
    selection; in multiple selection the row last clicked or reached with
    the arrows, which Space toggles (it may be unselected). -1: none.
*)
val rtable_get_current_row : rid -> int

val rtable_scroll_to_row : rid -> int -> unit

(** Sorts by a column (stored rows are moved); -1 shows no sorted column. *)
val rtable_sort : rid -> int -> bool -> unit

val rtable_get_sort_column : rid -> int

val rtable_is_sort_descending : rid -> bool

val rtable_set_header_visible : rid -> bool -> unit

val rtable_set_grid_lines : rid -> bool -> unit

(** Every other row a little darker. *)
val rtable_set_striped : rid -> bool -> unit

val rtable_set_selection_changed_callback : rid -> r_table_event_callback option -> unit ptr -> unit

(** Called on double click or Enter. This also fires the action of the widget. *)
val rtable_set_activated_callback : rid -> r_table_event_callback option -> unit ptr -> unit

val rtable_set_sort_callback : rid -> r_table_sort_callback option -> unit ptr -> unit

(** R_TRUE: the cells of the column are edited in place by the user (default R_FALSE). *)
val rtable_set_column_editable : rid -> int -> bool -> unit

val rtable_is_column_editable : rid -> int -> bool

val rtable_set_cell_edited_callback : rid -> r_table_cell_edited_callback option -> unit ptr -> unit

(** Opens the editor on a cell, its text selected, as F2 does (the
    row is selected and scrolled into view). Any column can be edited this
    way, editable or not. Returns: R_TRUE when the editor is open.
*)
val rtable_edit_cell : rid -> row:int -> column:int -> bool

val rtable_is_editing : rid -> bool

(** Closes the editor: `commit` R_TRUE keeps the text (through the
    cell edited callback), R_FALSE forgets it. Returns: R_FALSE when the text
    was refused (the editor then stays open), R_TRUE otherwise.
*)
val rtable_end_edit : rid -> bool -> bool

(** The first `count` columns stay in place when the table scrolls
    sideways; a thin shadow marks where the others pass under them. 0 (the
    default): every column scrolls.
*)
val rtable_set_frozen_columns : rid -> int -> unit

val rtable_get_frozen_columns : rid -> int

(** Text (default), check box or progress bar: how the cells of the
    column are drawn from their texts. A check column is made editable (the
    user toggles it; Rtable_set_column_editable(R_FALSE) after this shows it
    only) and centered. For anything else, a cell color callback and the
    texts are what the table offers: it draws no other widget in its cells.
*)
val rtable_set_column_kind : rid -> column:int -> kind:int -> unit

val rtable_get_column_kind : rid -> int -> int

(** A cell of a check column: R_TRUE when its text is "1", "true" or "yes". Any cell can be asked. *)
val rtable_is_cell_checked : rid -> row:int -> column:int -> bool

(** Stored rows: writes "1" or "0" in the cell (no callback is called). *)
val rtable_set_cell_checked : rid -> row:int -> column:int -> bool -> unit

(** Adds a node at the end of the children of `parent` (0: the top
    level), with its cells separated by '|' as in Rtable_add_row (NULL:
    empty). Returns: The number naming the node (> 0), or 0 on error.
*)
val rtree_table_add_node : rid -> int -> string option -> int

(** Adds a node among the children of `parent` at `index` (from 0; -1 or past the end: last). *)
val rtree_table_insert_node : rid -> parent:int -> index:int -> string option -> int

(** Removes a node and every node under it. *)
val rtree_table_remove_node : rid -> int -> unit

(** Moves a node, with its subtree, among the children of `parent` at
    `index` (-1: last). A node cannot go under itself. Returns: R_TRUE when moved.
*)
val rtree_table_move_node : rid -> node:int -> parent:int -> index:int -> bool

(** R_TRUE for a node of the tree table (0, the root, included). Virtual: a node expanded or shown. *)
val rtree_table_is_node_valid : rid -> int -> bool

(** Stored nodes, shown or not (the root not counted). *)
val rtree_table_get_node_count : rid -> int

(** The parent of a node (0 at the top level), -1 for none. Virtual: of a node expanded or shown. *)
val rtree_table_get_parent : rid -> int -> int

(** Children of a node (0: the top-level nodes). Virtual: asks the application. *)
val rtree_table_get_child_count : rid -> int -> int

(** The child of a node at `index`, or 0. Virtual: asks the application. *)
val rtree_table_get_child : rid -> node:int -> index:int -> int

(** Level of a node: 0 at the top, -1 for none. Virtual: of a node expanded or shown. *)
val rtree_table_get_depth : rid -> int -> int

(** The text of a cell of a stored node, shown or not. *)
val rtree_table_set_node_cell : rid -> node:int -> column:int -> string -> unit

(** The text of a cell of a node (virtual: asks the application). "" for none. *)
val rtree_table_get_node_cell : rid -> node:int -> column:int -> string

(** An icon before the text of the first column (Ricon_get("folder"), any texture), R_INVALID_ID for none. *)
val rtree_table_set_node_icon : rid -> int -> rid -> unit

val rtree_table_get_node_icon : rid -> int -> rid

(** A stored node shows a chevron before it has children
    (HasChildren="true"): opening it calls the expanded callback, where the
    application adds them (now, or later when they are loaded).
*)
val rtree_table_set_node_has_children : rid -> int -> bool -> unit

(** Opens or closes a node (a node inside a closed one keeps the state it is given). *)
val rtree_table_set_expanded : rid -> int -> bool -> unit

val rtree_table_is_expanded : rid -> int -> bool

(** Opens a node and every node under it (0: the whole tree). Virtual: asks for every node under it. *)
val rtree_table_expand_all : rid -> int -> unit

(** Closes a node and every node under it (0: the whole tree). *)
val rtree_table_collapse_all : rid -> int -> unit

(** The node shown at a row, 0 for none. *)
val rtree_table_get_row_node : rid -> int -> int

(** The row a node is shown at, -1 when it is inside a closed node (or does not exist). *)
val rtree_table_get_node_row : rid -> int -> int

(** Opens the parents of a stored node and scrolls to it. *)
val rtree_table_reveal_node : rid -> int -> unit

(** Reveals a node and makes it the selection (0: none); the selection callback is not called. *)
val rtree_table_select_node : rid -> int -> unit

(** The node of the selected row (the last one clicked in multiple selection), 0 for none. *)
val rtree_table_get_selected_node : rid -> int

(** Called when the user or the application opens or closes a node (lazy loading). *)
val rtree_table_set_expanded_callback : rid -> r_tree_table_expand_callback option -> unit ptr -> unit

(** Makes the tree virtual: the stored nodes are removed and the
    application gives the tree with the callbacks, asked for the rows
    drawn only. `has_children` may be NULL (the count is asked then).
    `child_count` NULL makes the tree stored again, empty.
*)
val rtree_table_set_virtual : rid -> r_tree_table_child_count_callback option -> r_tree_table_child_callback option -> r_tree_table_has_children_callback option -> r_tree_table_node_text_callback option -> unit ptr -> unit

(** Virtual tree: the icons of the nodes. *)
val rtree_table_set_icon_callback : rid -> r_tree_table_node_icon_callback option -> unit ptr -> unit

(** Virtual tree: the children of `node` changed (0: anything, after a
    sort for instance). Their counts are asked again; the nodes that were
    open stay open, found again by their numbers.
*)
val rtree_table_refresh : rid -> int -> unit

(** Vertical lines that join the children of a node (GuideLines="true"). *)
val rtree_table_set_guide_lines : rid -> bool -> unit

val rtree_table_get_guide_lines : rid -> bool

(** Typing the first letters of a name goes to it (TypeSearch, on by default). *)
val rtree_table_set_type_search : rid -> bool -> unit

(** Sets the date (today when the picker is created). An invalid date is refused. *)
val rdate_picker_set_date : rid -> year:int -> month:int -> day:int -> unit

(** Returns (year, month, day). *)
val rdate_picker_get_date : rid -> int * int * int

(** The earliest and the latest dates that can be chosen; 0 for year leaves that side open. *)
val rdate_picker_set_range : rid -> min_year:int -> min_month:int -> min_day:int -> max_year:int -> max_month:int -> max_day:int -> unit

(** 0 = Sunday (default), 1 = Monday... *)
val rdate_picker_set_first_day_of_week : rid -> int -> unit

(** How the field writes the date: YYYY, MM, M, DD, D, MMMM (the name
    of the month), MMM (its first three letters), dddd (the name of the day),
    ddd; anything else is kept. Default "YYYY-MM-DD"; "D MMMM YYYY" gives "3 November 2026".
*)
val rdate_picker_set_format : rid -> string -> unit

(** The date as the field shows it (valid until the next call). *)
val rdate_picker_get_text : rid -> string

(** Opens or closes the calendar. *)
val rdate_picker_set_open : rid -> bool -> unit

val rdate_picker_is_open : rid -> bool

val rdate_picker_set_changed_callback : rid -> r_date_changed_callback option -> unit ptr -> unit

(** The time zone of the date, for the instants below; NULL or "" (default): the zone of the system. TimeZone="..." in XML. *)
val rdate_picker_set_time_zone : rid -> string option -> unit

val rdate_picker_get_time_zone : rid -> string

(** Shows the date an instant (seconds since 1970, UTC) has in the zone of the picker. *)
val rdate_picker_set_instant : rid -> float -> unit

(** The first instant of the date in the zone: its midnight (or, where the clocks skip midnight, the time they go to). *)
val rdate_picker_get_instant : rid -> float

(** One date (default) or a range of two. In the range mode the field
    shows "first – last" in the Format of the picker (the placeholder while
    there is no range) and the calendar shows two months unless
    Rdate_picker_set_month_count says another number.
*)
val rdate_picker_set_selection_mode : rid -> int -> unit

val rdate_picker_get_selection_mode : rid -> int

(** Sets the range (no callback is called): the ends are swapped if the
    first is the later, and kept inside the bounds of Rdate_picker_set_range.
    The date (Rdate_picker_get_date) becomes the first day. Selection="YYYY-MM-DD/YYYY-MM-DD" in XML.
*)
val rdate_picker_set_selection : rid -> start_year:int -> start_month:int -> start_day:int -> end_year:int -> end_month:int -> end_day:int -> unit

(** The range, first and last day included; R_FALSE (and zeros) when there is none. Any pointer may be NULL.

    Returns (result, start_year, start_month, start_day, end_year, end_month, end_day).
*)
val rdate_picker_get_selection : rid -> bool * int * int * int * int * int * int

(** No range any more: the field shows its placeholder. *)
val rdate_picker_clear_selection : rid -> unit

(** The range as instants of the time zone of the picker: the first
    instant of the first day, and the first instant of the day after the
    last one (an end excluded, so that the range holds its last day whole).
    R_FALSE (and zeros) when there is no range.

    Returns (result, start_utc, end_utc).
*)
val rdate_picker_get_selection_instants : rid -> bool * float * float

val rdate_picker_set_selection_callback : rid -> r_date_selection_callback option -> unit ptr -> unit

(** The months the calendar shows side by side, 1 to 3; 0 (default): 2 for a range, 1 for a date. Months="2" in XML. *)
val rdate_picker_set_month_count : rid -> int -> unit

(** The months the calendar shows (the default resolved). *)
val rdate_picker_get_month_count : rid -> int

(** The fewest and the most days a range chosen by the user can have,
    both ends counted (2 days = 1 night); 0: no limit. The days that would
    break them cannot be clicked as the second end. MinDays, MaxDays in XML.
*)
val rdate_picker_set_selection_limits : rid -> min_days:int -> max_days:int -> unit

(** Shown, dimmed, while a range picker has no range; NULL: "Start date – End date" (Raven.DateRangePlaceholder). *)
val rdate_picker_set_placeholder : rid -> string option -> unit

(** Adds a preset to the column at the left of the calendar: a click
    chooses its range at once. Presets="Today|Yesterday|Last7Days|Last30Days|ThisMonth|LastMonth"
    in XML adds those computed from the day they are used (their names: Raven.DatePresetToday...).
*)
val rdate_picker_add_preset : rid -> string -> start_year:int -> start_month:int -> start_day:int -> end_year:int -> end_month:int -> end_day:int -> unit

val rdate_picker_clear_presets : rid -> unit

val rdate_picker_get_preset_count : rid -> int

val rtime_picker_set_time : rid -> hour:int -> minute:int -> second:int -> unit

(** Returns (hour, minute, second). *)
val rtime_picker_get_time : rid -> int * int * int

val rtime_picker_set_seconds_visible : rid -> bool -> unit

(** Step of the minutes for the arrows and the wheel (default 1). *)
val rtime_picker_set_minute_step : rid -> int -> unit

val rtime_picker_set_changed_callback : rid -> r_time_changed_callback option -> unit ptr -> unit

(** 12 or 24 hours for this picker; R_CLOCK_AUTO (default): the clock of the locale. Clock="Auto|12|24" in XML. *)
val rtime_picker_set_clock : rid -> int -> unit

val rtime_picker_get_clock : rid -> int

(** The time as the field shows it: "3:05 PM", "15:05", with the zone when it is shown (valid until the next call). *)
val rtime_picker_get_text : rid -> string

(** The time zone of the time ("America/New_York", see
    Rtimezone_is_valid); NULL or "" (default): the zone of the system. An
    unknown zone is refused. TimeZone="..." in XML.
*)
val rtime_picker_set_time_zone : rid -> string option -> unit

(** The zone set, "" for none. *)
val rtime_picker_get_time_zone : rid -> string

(** Writes the zone after the time ("EST", "CET", "UTC+3"). ShowTimeZone="true" in XML. *)
val rtime_picker_set_time_zone_visible : rid -> bool -> unit

(** The day of the time, for its zone (month 1 to 12); year 0: today (default). Date="YYYY-MM-DD" in XML. *)
val rtime_picker_set_date : rid -> year:int -> month:int -> day:int -> unit

(** Returns (year, month, day). *)
val rtime_picker_get_date : rid -> int * int * int

(** Shows an instant (seconds since 1970, UTC) in the zone of the picker: its day and its time. *)
val rtime_picker_set_instant : rid -> float -> unit

(** The instant the day and the time are in the zone. A time the
    clocks skipped is moved forward, a time they repeated is the first
    (see Rtimezone_from_local).
*)
val rtime_picker_get_instant : rid -> float

(** Shows a message for `seconds` (0 or less: until Rtoast_hide), with the kind and button set now. *)
val rtoast_show : rid -> string -> float -> unit

(** Same, with a kind of its own (the kind set by Rtoast_set_kind is left as it is). *)
val rtoast_show_kind : rid -> string -> int -> float -> unit

(** Hides the newest message shown; the next one waiting comes. *)
val rtoast_hide : rid -> unit

(** Hides every message, and forgets those waiting. *)
val rtoast_clear : rid -> unit

val rtoast_is_shown : rid -> bool

(** Returns: The messages shown and waiting. *)
val rtoast_get_count : rid -> int

(** Returns: The newest message shown (the last one, once hidden; the clicked one in the action callback). *)
val rtoast_get_text : rid -> string

val rtoast_set_queue : rid -> int -> unit

val rtoast_get_queue : rid -> int

(** How many messages a R_TOAST_STACK shows at once (default 3). *)
val rtoast_set_max_visible : rid -> int -> unit

(** The kind of the next messages (and of the message shown, with R_TOAST_REPLACE). *)
val rtoast_set_kind : rid -> int -> unit

(** A button at the end of the next messages ("Undo"); NULL or "" removes it. *)
val rtoast_set_action_text : rid -> string option -> unit

val rtoast_set_action_callback : rid -> r_toast_callback option -> unit ptr -> unit

(** Replaces the items: their texts separated by '|'. *)
val rbreadcrumb_set_items : rid -> string -> unit

(** Returns: The index of the new item, at the end. *)
val rbreadcrumb_add_item : rid -> string -> int

(** Keeps the first `count` items: Rbreadcrumb_truncate(b, index + 1) goes back to the item clicked. *)
val rbreadcrumb_truncate : rid -> int -> unit

val rbreadcrumb_get_item_count : rid -> int

val rbreadcrumb_get_item_text : rid -> int -> string

val rbreadcrumb_set_clicked_callback : rid -> r_breadcrumb_callback option -> unit ptr -> unit

(** The score, from 0 to the number of stars. *)
val rrating_set_value : rid -> float -> unit

val rrating_get_value : rid -> float

(** Number of stars (default 5, at most 20). *)
val rrating_set_max : rid -> int -> unit

val rrating_get_max : rid -> int

(** Half stars can be chosen (a whole star by default). *)
val rrating_set_allow_half : rid -> bool -> unit

(** Shown only, the user cannot change it. *)
val rrating_set_read_only : rid -> bool -> unit

(** Size of a star (default 18). *)
val rrating_set_star_size : rid -> float -> unit

val rrating_set_changed_callback : rid -> r_rating_changed_callback option -> unit ptr -> unit

val rpagination_set_page_count : rid -> int -> unit

val rpagination_get_page_count : rid -> int

val rpagination_set_page : rid -> int -> unit

val rpagination_get_page : rid -> int

(** Page numbers shown around the current one (default 1). *)
val rpagination_set_siblings : rid -> int -> unit

val rpagination_set_changed_callback : rid -> r_page_changed_callback option -> unit ptr -> unit

val rplot_set_title : rid -> string -> unit

val rplot_get_title : rid -> string

(** Adds a series (its name in the legend; NULL or "": not in the legend). Returns its index. *)
val rplot_add_series : rid -> string option -> int

val rplot_remove_series : rid -> int -> unit

(** Removes every series and every drag line. *)
val rplot_clear : rid -> unit

val rplot_get_series_count : rid -> int

val rplot_set_series_name : rid -> int -> string -> unit

val rplot_get_series_name : rid -> int -> string

(** Replaces the points of a series with `count` points, copied.
    x The X of the points, or NULL: 0, 1, 2...
    y The Y of the points. NaN leaves a gap in the line.
*)
val rplot_set_series_data : rid -> int -> x:float ptr -> y:float ptr -> int -> unit

(** Adds points after those of a series (x NULL: numbered after the last one). *)
val rplot_append_series_data : rid -> int -> x:float ptr -> y:float ptr -> int -> unit

(** Adds one point after those of a series. *)
val rplot_add_point : rid -> int -> x:float -> y:float -> unit

val rplot_clear_series_data : rid -> int -> unit

val rplot_get_point_count : rid -> int -> int

(** One point of a series. Returns R_FALSE when there is no such point.

    Returns (result, x, y).
*)
val rplot_get_point : rid -> series:int -> index:int -> bool * float * float

(** Keeps only the last `max` points of a series, for data that streams in (0: all of them, the default). *)
val rplot_set_series_max_points : rid -> series:int -> max:int -> unit

(** The color of a series (by default the next one of a palette of ten). *)
val rplot_set_series_color : rid -> int -> r:float -> g:float -> b:float -> a:float -> unit

(** How the line is drawn and how wide (default solid, 1.75; width 0 keeps the width). *)
val rplot_set_series_line : rid -> series:int -> line:int -> float -> unit

(** The mark on each point and its radius (default none, 4; size 0 keeps the size). *)
val rplot_set_series_marker : rid -> series:int -> marker:int -> float -> unit

(** Filled markers (the default) or only their outline. *)
val rplot_set_series_marker_filled : rid -> int -> bool -> unit

(** Draws the line in steps: along at the height of a point, then up or down to the next. *)
val rplot_set_series_step : rid -> series:int -> step:int -> unit

(** Shades the area between the line and zero, at this opacity (0: none, the default). *)
val rplot_set_series_fill : rid -> int -> float -> unit

(** The axes a series is drawn against: R_PLOT_X or R_PLOT_X2, R_PLOT_Y or R_PLOT_Y2. *)
val rplot_set_series_axes : rid -> series:int -> x_axis:int -> y_axis:int -> unit

(** Shows or hides a series (the user does it with a click on its name in the legend). *)
val rplot_set_series_visible : rid -> int -> bool -> unit

val rplot_is_series_visible : rid -> int -> bool

(** The name written along an axis. *)
val rplot_set_axis_label : rid -> int -> string -> unit

val rplot_get_axis_label : rid -> int -> string

val rplot_set_axis_scale : rid -> axis:int -> scale:int -> unit

val rplot_get_axis_scale : rid -> int -> int

(** R_PLOT_SCALE_SYMLOG: the axis is linear from -threshold to threshold (default 1). *)
val rplot_set_axis_linear_threshold : rid -> int -> float -> unit

(** Shows this range of an axis; the axis then stops following the data. *)
val rplot_set_axis_range : rid -> int -> min:float -> max:float -> unit

(** The range an axis shows now (after the user moved or zoomed it).

    Returns (min, max).
*)
val rplot_get_axis_range : rid -> int -> float * float

(** The axis is fitted to the data whenever it changes (the default, until the view is moved; a double click turns it on again). *)
val rplot_set_axis_auto_fit : rid -> int -> bool -> unit

val rplot_is_axis_auto_fit : rid -> int -> bool

(** How the labels of an axis are written: a printf format for one double ("%.1f s", "%g"), NULL: chosen from the ticks. *)
val rplot_set_axis_format : rid -> int -> string option -> unit

(** 1: shown, 0: hidden, -1: R_PLOT_X and R_PLOT_Y always, the second axes when something uses them (the default). *)
val rplot_set_axis_visible : rid -> axis:int -> visible:int -> unit

(** Lines across the data at the ticks of an axis (on for R_PLOT_X and R_PLOT_Y). *)
val rplot_set_axis_grid : rid -> int -> bool -> unit

(** The values grow the other way (to the left, or down). *)
val rplot_set_axis_inverted : rid -> int -> bool -> unit

(** The user cannot move or zoom this axis (the application still can). *)
val rplot_set_axis_locked : rid -> int -> bool -> unit

(** Fits every axis that is not locked to the data, and has them follow it again (what a double click does). *)
val rplot_fit : rid -> unit

(** Where the legend is (default R_PLOT_LEGEND_TOP_RIGHT). *)
val rplot_set_legend : rid -> int -> unit

(** Lines across the data through the pointer. *)
val rplot_set_crosshair : rid -> bool -> unit

(** The coordinates of the pointer in a corner of the data (on by default). *)
val rplot_set_mouse_text : rid -> bool -> unit

(** The values of the point under the pointer, written next to it (on by default). *)
val rplot_set_tooltips : rid -> bool -> unit

(** Where the pointer is, in the units of R_PLOT_X and R_PLOT_Y. Returns R_TRUE when it is over the data.

    Returns (result, x, y).
*)
val rplot_get_mouse_position : rid -> bool * float * float

(** Where a point of the data (R_PLOT_X, R_PLOT_Y) is in the widget, in logical units from its corner.

    Returns (point_x, point_y).
*)
val rplot_data_to_point : rid -> x:float -> y:float -> float * float

(** The data (R_PLOT_X, R_PLOT_Y) at a point of the widget, in logical units from its corner.

    Returns (x, y).
*)
val rplot_point_to_data : rid -> point_x:float -> point_y:float -> float * float

(** Adds a line across the data that the user drags: vertical at an X
    (axis R_PLOT_X or R_PLOT_X2), horizontal at a Y (R_PLOT_Y or R_PLOT_Y2).
    Its value is written on it, after `label` (may be NULL). Returns its index.
*)
val rplot_add_drag_line : rid -> int -> float -> string option -> int

val rplot_remove_drag_line : rid -> int -> unit

val rplot_get_drag_line_count : rid -> int

val rplot_set_drag_line_value : rid -> int -> float -> unit

val rplot_get_drag_line_value : rid -> int -> float

(** The color of a drag line (by default the accent of the theme). *)
val rplot_set_drag_line_color : rid -> int -> r:float -> g:float -> b:float -> a:float -> unit

val rplot_set_view_changed_callback : rid -> r_plot_view_callback option -> unit ptr -> unit

val rplot_set_drag_line_callback : rid -> r_plot_drag_line_callback option -> unit ptr -> unit

val rplot_set_series_toggled_callback : rid -> r_plot_series_callback option -> unit ptr -> unit

(** A chart of a kind (Rwidget_create(R_WIDGET_CHART) makes a pie). *)
val rchart_create : int -> rid

val rchart_set_kind : rid -> int -> unit

val rchart_get_kind : rid -> int

(** The title over a pie, a donut or a heatmap, under the value of a gauge (a sparkline only tells it to screen readers). *)
val rchart_set_title : rid -> string -> unit

val rchart_get_title : rid -> string

(** How the values are written (the gauge, the middle of a donut, what
    the pointer shows): a printf format for one double with its unit, "%.0f%%",
    "$%.2f". NULL: whole numbers as they are, others with up to two decimals.
*)
val rchart_set_format : rid -> string option -> unit

(** The color of the arc of a gauge outside any band, and of the line of a sparkline (default: the accent). *)
val rchart_set_color : rid -> r:float -> g:float -> b:float -> a:float -> unit

(** The legend: the slices beside a pie or a donut, the scale of colors under a heatmap (shown by default). *)
val rchart_set_legend : rid -> bool -> unit

(** Removes the slices, the bands, the grid and the values. *)
val rchart_clear : rid -> unit

(** What is under the pointer: a slice, a point of a sparkline, or a
    cell of a heatmap as row * columns + column; -1 for nothing.
*)
val rchart_get_hovered : rid -> int

(** Adds a slice (a value of 0 or more). Returns its index, -1 when the value is not valid. *)
val rchart_add_slice : rid -> string -> float -> int

val rchart_remove_slice : rid -> int -> unit

val rchart_get_slice_count : rid -> int

val rchart_set_slice_value : rid -> int -> float -> unit

val rchart_get_slice_value : rid -> int -> float

val rchart_set_slice_label : rid -> int -> string -> unit

val rchart_get_slice_label : rid -> int -> string

(** The color of a slice; an alpha of 0 gives it back its color of the palette. *)
val rchart_set_slice_color : rid -> int -> r:float -> g:float -> b:float -> a:float -> unit

(** The sum of the values of the slices. *)
val rchart_get_total : rid -> float

(** The slice lifted as selected, or -1 for none (the user selects one with a click). *)
val rchart_set_selected : rid -> int -> unit

val rchart_get_selected : rid -> int

(** The hole of a donut, as a part of its radius, from 0.2 to 0.9 (default 0.62). *)
val rchart_set_hole : rid -> float -> unit

(** What the middle of a donut shows when the pointer is not over a
    slice: `text` in large (NULL or "": the total) over `caption` in small
    (NULL or "": none).
*)
val rchart_set_center_text : rid -> text:string option -> caption:string option -> unit

val rchart_set_slice_clicked_callback : rid -> r_chart_slice_callback option -> unit ptr -> unit

(** The range of a gauge (default 0 to 100), and a fixed range for the
    colors of a heatmap and the height of a sparkline, which otherwise follow
    their values. min == max goes back to these defaults.
*)
val rchart_set_range : rid -> min:float -> max:float -> unit

(** The range in use now (a gauge's, or the one of the values of a heatmap or a sparkline).

    Returns (min, max).
*)
val rchart_get_range : rid -> float * float

(** The value of a gauge, kept within its range when drawn. *)
val rchart_set_value : rid -> float -> unit

val rchart_get_value : rid -> float

(** Colors a part of the range of a gauge (an alpha of 0: the success,
    warning and danger colors of the theme, one after the other). The arc
    takes the color of the band its value is in. Returns the index of the band.
*)
val rchart_add_band : rid -> from:float -> to_:float -> r:float -> g:float -> b:float -> a:float -> int

val rchart_clear_bands : rid -> unit

val rchart_get_band_count : rid -> int

(** The cells of a heatmap: `rows` x `columns` values, row after row,
    copied (NULL: all 0). NaN leaves a cell empty.
*)
val rchart_set_grid : rid -> rows:int -> columns:int -> float ptr -> unit

val rchart_get_row_count : rid -> int

val rchart_get_column_count : rid -> int

val rchart_set_cell : rid -> row:int -> column:int -> float -> unit

val rchart_get_cell : rid -> row:int -> column:int -> float

(** The names of the rows, separated by '|': "Mon|Tue|Wed" (shown at their left). *)
val rchart_set_row_labels : rid -> string -> unit

(** The names of the columns, separated by '|' (shown over them, as many as fit). *)
val rchart_set_column_labels : rid -> string -> unit

(** The name of a row or of a column, "" when it has none. *)
val rchart_get_row_label : rid -> int -> string

val rchart_get_column_label : rid -> int -> string

(** The colors of the lowest and of the highest values of a heatmap (default: a tint of the accent, the accent). *)
val rchart_set_color_scale : rid -> low_r:float -> low_g:float -> low_b:float -> low_a:float -> high_r:float -> high_g:float -> high_b:float -> high_a:float -> unit

val rchart_set_cell_clicked_callback : rid -> r_chart_cell_callback option -> unit ptr -> unit

(** The values of a sparkline, copied. NaN leaves a gap. *)
val rchart_set_values : rid -> float ptr -> int -> unit

(** Adds a value after the others, for live data; only the last `max_count` are kept (0: all of them). *)
val rchart_push_value : rid -> float -> int -> unit

val rchart_get_value_count : rid -> int

val rchart_get_value_at : rid -> int -> float

(** Shades the area under the line of a sparkline (on by default). *)
val rchart_set_fill : rid -> bool -> unit

(** A dot on the last value of a sparkline (on by default). *)
val rchart_set_marker : rid -> bool -> unit

(** R_TRUE when PDFium can be loaded (it is, the first time this is asked). *)
val rpdf_is_available : unit -> bool

(** Shows a PDF file. `password` may be NULL. Returns R_FALSE when it
    cannot: Rpdf_view_get_status tells why (a password is needed, not a
    PDF, no PDFium). The view then shows that instead of pages.
*)
val rpdf_view_load_file : rid -> string -> string option -> bool

(** Same as Rpdf_view_load_file, from bytes in memory (copied).

    The length of [data] is used.
*)
val rpdf_view_load_memory : rid -> string -> string option -> bool

(** Closes the document: the view is empty. *)
val rpdf_view_close : rid -> unit

val rpdf_view_get_status : rid -> int

val rpdf_view_get_page_count : rid -> int

(** Size of a page in points (1/72 inch), as it is shown (its rotation applied).

    Returns (width, height).
*)
val rpdf_view_get_page_size : rid -> int -> float * float

(** Scrolls to the top of a page; it becomes the current page. *)
val rpdf_view_set_page : rid -> int -> unit

(** The current page: the one a third down the view. *)
val rpdf_view_get_page : rid -> int

(** A zoom of its own (1: the printed size): the fit becomes R_PDF_FIT_NONE. *)
val rpdf_view_set_zoom : rid -> float -> unit

(** The zoom the pages show at, the one a fit gives included. *)
val rpdf_view_get_zoom : rid -> float

val rpdf_view_set_fit : rid -> int -> unit

val rpdf_view_get_fit : rid -> int

(** The title of the document (its information), "" when it has none. *)
val rpdf_view_get_title : rid -> string

(** The text of a page (UTF-8), to search it or copy it. Valid until
    the next call for this view.
*)
val rpdf_view_get_page_text : rid -> int -> string

val rpdf_view_set_page_changed_callback : rid -> r_pdf_page_changed_callback option -> unit ptr -> unit

val rcarousel_create : unit -> rid

(** Shows a page, gliding to it when `animated` (and the animations
    are on), at once otherwise. The page changed callback is not called.
*)
val rcarousel_set_page : rid -> int -> bool -> unit

(** The page shown, -1 when the carousel has none. *)
val rcarousel_get_page : rid -> int

(** Its children. *)
val rcarousel_get_page_count : rid -> int

(** Glides to the next / previous page; nothing at the last / first one unless it loops. *)
val rcarousel_next : rid -> unit

val rcarousel_prev : rid -> unit

(** R_TRUE: after the last page comes the first one, and before the first the last (default R_FALSE). *)
val rcarousel_set_loop : rid -> bool -> unit

val rcarousel_get_loop : rid -> bool

(** Goes to the next page by itself every `seconds` (0: never, the
    default); after the last page it comes back to the first. It waits
    while the pointer is on the carousel, while the pages are dragged and
    while the keyboard is in it; a page chosen by the user starts the
    interval again.
*)
val rcarousel_set_autoplay : rid -> float -> unit

val rcarousel_get_autoplay : rid -> float

(** The dots along the bottom edge (the right edge when vertical), one per page (default R_TRUE). *)
val rcarousel_set_indicators_visible : rid -> bool -> unit

val rcarousel_get_indicators_visible : rid -> bool

(** The previous / next buttons shown while the pointer is on the carousel (default R_TRUE). *)
val rcarousel_set_arrows_visible : rid -> bool -> unit

val rcarousel_get_arrows_visible : rid -> bool

(** R_HORIZONTAL: the pages side by side (default); R_VERTICAL: one above the other. *)
val rcarousel_set_orientation : rid -> int -> unit

val rcarousel_get_orientation : rid -> int

val rcarousel_set_page_changed_callback : rid -> r_carousel_page_changed_callback option -> unit ptr -> unit

(** Prints the document shown (see Rpdf_print); the job is named after its title. *)
val rpdf_view_print : rid -> r_pdf_print_desc structure ptr -> int

val rmap_view_create : unit -> rid

(** Centers the map on a place. The latitude is held within +/-85.0511; the longitude wraps. *)
val rmap_view_set_center : rid -> latitude:float -> longitude:float -> unit

(** The place at the middle of the map (longitude from -180 to 180).

    Returns (latitude, longitude).
*)
val rmap_view_get_center : rid -> float * float

(** The zoom: 0 shows the whole world in one tile, each step doubles the scale. Fractions are allowed. *)
val rmap_view_set_zoom : rid -> float -> unit

val rmap_view_get_zoom : rid -> float

(** The zooms the user can reach (default 0 to 19, at most 0 to 24). Tiles are asked for at whole zooms of this range. *)
val rmap_view_set_zoom_range : rid -> min_zoom:float -> max_zoom:float -> unit

(** Returns (min_zoom, max_zoom). *)
val rmap_view_get_zoom_range : rid -> float * float

(** Glides to a place and a zoom (at once when animations are off). *)
val rmap_view_animate_to : rid -> latitude:float -> longitude:float -> zoom:float -> unit

(** The place at a point of the widget.

    Returns (latitude, longitude).
*)
val rmap_view_screen_to_latlon : rid -> x:float -> y:float -> float * float

(** Where a place is in the widget (of the copies of the world side by side, the one nearest the middle).

    Returns (x, y).
*)
val rmap_view_latlon_to_screen : rid -> latitude:float -> longitude:float -> float * float

(** Called once for each tile the map needs. Answer with
    Rmap_view_set_tile, Rmap_view_set_tile_data or Rmap_view_set_tile_failed,
    at once or later. Setting it forgets the tiles of the previous source.
*)
val rmap_view_set_tile_callback : rid -> r_map_tile_callback option -> unit ptr -> unit

(** Called when a tile asked for and not answered yet is no longer wanted (the user went elsewhere). Optional. *)
val rmap_view_set_tile_cancel_callback : rid -> r_map_tile_callback option -> unit ptr -> unit

(** The pixels of a tile: `width` x `height` RGBA8, tightly packed
    (they are copied; any size, shown at the tile size). Thread-safe: from
    another thread it is applied on the UI thread during the next frame.
*)
val rmap_view_set_tile : rid -> z:int -> x:int -> y:int -> Unsigned.uint8 ptr -> width:int -> height:int -> unit

(** A tile as the bytes of an image file (PNG, JPEG...), decoded on the calling thread. Thread-safe.

    The length of [data] is used.
*)
val rmap_view_set_tile_data : rid -> z:int -> x:int -> y:int -> string -> unit

(** There is no such tile: the coarser one stays shown in its place. Thread-safe. *)
val rmap_view_set_tile_failed : rid -> z:int -> x:int -> y:int -> unit

(** Reads the tiles from files instead of asking for them: a path
    where {z}, {x} and {y} are replaced ({-y}: the row counted from the
    south, as in TMS and MBTiles). The files are read and decoded on a
    worker thread; a missing file is a tile that failed. NULL or "": the
    tile callback again. Local files only.
*)
val rmap_view_set_tile_path : rid -> string option -> unit

val rmap_view_get_tile_path : rid -> string

(** Logical size of a tile at a whole zoom (default 256, from 16 to 1024): larger tiles show the map larger. *)
val rmap_view_set_tile_size : rid -> int -> unit

val rmap_view_get_tile_size : rid -> int

(** Memory the decoded tiles may take, in bytes (default 64 MiB). The tiles on screen are always kept. *)
val rmap_view_set_cache_size : rid -> Unsigned.size_t -> unit

(** Memory the decoded tiles take now, in bytes. *)
val rmap_view_get_cache_usage : rid -> Unsigned.size_t

(** Forgets every tile (they are asked for again): the tiles of the source changed. *)
val rmap_view_clear_tiles : rid -> unit

val rmap_view_get_tile_state : rid -> z:int -> x:int -> y:int -> int

(** Adds a pin at a place, with a label written next to it (may be NULL). Returns its id (from 1), or -1. *)
val rmap_view_add_marker : rid -> latitude:float -> longitude:float -> string option -> int

val rmap_view_remove_marker : rid -> int -> unit

val rmap_view_clear_markers : rid -> unit

val rmap_view_get_marker_count : rid -> int

val rmap_view_set_marker_position : rid -> int -> latitude:float -> longitude:float -> unit

val rmap_view_set_marker_label : rid -> int -> string -> unit

(** The color of a pin (by default the accent of the theme). *)
val rmap_view_set_marker_color : rid -> int -> r:float -> g:float -> b:float -> a:float -> unit

val rmap_view_set_marker_clicked_callback : rid -> r_map_marker_callback option -> unit ptr -> unit

val rmap_view_set_view_changed_callback : rid -> r_map_view_callback option -> unit ptr -> unit

(** A line written in the bottom right corner: the credit most tile
    licences ask for, such as "(c) OpenStreetMap contributors". NULL or "": none.
*)
val rmap_view_set_attribution : rid -> string option -> unit

val rmap_view_get_attribution : rid -> string

(** Returns: R_TRUE when web views show pages here (the system has an engine Raven can embed, and Raven runs with a window system). *)
val rsystem_web_view_is_supported : unit -> bool

val rsystem_web_view_create : unit -> rid

(** Goes to an address ("https://...", "file:///...", "about:blank"). A file: address may read the files of its folder. *)
val rsystem_web_view_load_url : rid -> string -> unit

(** Shows a file of the computer (an .html file, and what it refers to in its folder). *)
val rsystem_web_view_load_file : rid -> string -> unit

(** Shows HTML given as text.
    base_url Where the relative addresses of the text are looked
    for ("file:///Users/me/app/pages/", "https://example.org/"), or NULL.
*)
val rsystem_web_view_load_html : rid -> string -> string option -> unit

val rsystem_web_view_reload : rid -> unit

val rsystem_web_view_stop : rid -> unit

val rsystem_web_view_go_back : rid -> unit

val rsystem_web_view_go_forward : rid -> unit

val rsystem_web_view_can_go_back : rid -> bool

val rsystem_web_view_can_go_forward : rid -> bool

(** Returns: The address of the page shown (the one asked for, where unsupported). Valid until it changes. *)
val rsystem_web_view_get_url : rid -> string

(** Returns: The title of the page, "" when it has none. Valid until it changes. *)
val rsystem_web_view_get_title : rid -> string

val rsystem_web_view_is_loading : rid -> bool

(** Returns: Why the last page could not be shown, or "" when all is well. *)
val rsystem_web_view_get_error : rid -> string

(** Runs JavaScript in the page; the value of its last statement is
    the result. If it is a promise, the result is what the promise
    resolves to. The callback (may be NULL) always comes later, never
    during this call.
*)
val rsystem_web_view_run_javascript : rid -> string -> r_system_web_view_result_callback option -> unit ptr -> unit

val rsystem_web_view_set_message_callback : rid -> r_system_web_view_message_callback option -> unit ptr -> unit

(** Called when something happens in the page. The action of the
    widget (Rwidget_set_action, OnChanged in XML) is fired as well each
    time the address changes.
*)
val rsystem_web_view_set_event_callback : rid -> r_system_web_view_event_callback option -> unit ptr -> unit

(** The view of the system, to go further than these functions:
    a WKWebView* on macOS and iOS, an ICoreWebView2* on Windows (NULL
    until WebView2 has made the view, a moment after it is created). NULL
    where unsupported.
*)
val rsystem_web_view_get_native_handle : rid -> unit ptr

(** Returns: R_TRUE when the system can play media here (the framework is there). *)
val rmedia_is_supported : unit -> bool

(** Returns: The framework that plays: "AVFoundation", "Media Foundation", "GStreamer"; "" where none. *)
val rmedia_get_backend_name : unit -> string

(** A player with nothing loaded, for sound or for pictures drawn by the application. *)
val rmedia_player_create : unit -> rid

(** Stops and deletes a player made by Rmedia_player_create (the one of a VideoView goes with it). *)
val rmedia_player_destroy : rid -> unit

(** Returns: R_TRUE while the player exists (a sound of Rsound_play is gone once it ended). *)
val rmedia_player_is_valid : rid -> bool

(** Opens a file; it is then paused at its start (R_MEDIA_LOADING,
    then R_MEDIA_PAUSED). What was loaded before is stopped.
    Returns: R_FALSE when it cannot even be opened (the state is then R_MEDIA_ERROR).
*)
val rmedia_player_load_file : rid -> string -> bool

(** Opens an address ("https://...", "file:///..."), where the system streams it. *)
val rmedia_player_load_url : rid -> string -> bool

(** Stops and lets go of what is loaded (R_MEDIA_EMPTY). *)
val rmedia_player_close : rid -> unit

(** Returns: The file or address loaded, "" when none. *)
val rmedia_player_get_source : rid -> string

(** Plays. While it loads, it plays as soon as it can; at its end, it starts again. *)
val rmedia_player_play : rid -> unit

val rmedia_player_pause : rid -> unit

(** Pauses and goes back to the start. *)
val rmedia_player_stop : rid -> unit

(** Goes to a time, in seconds from the start (playing or paused, it stays so). *)
val rmedia_player_seek : rid -> float -> unit

val rmedia_player_get_state : rid -> int

(** Returns: Seconds from the start. *)
val rmedia_player_get_position : rid -> float

(** Returns: Seconds; 0 while it loads, and for a live stream. *)
val rmedia_player_get_duration : rid -> float

(** Returns: R_TRUE when it has a picture; `width` and `height` (may be NULL) receive its size in pixels.

    Returns (result, width, height).
*)
val rmedia_player_get_video_size : rid -> bool * int * int

val rmedia_player_has_audio : rid -> bool

(** Returns: Why it cannot be played, "" when all is well. *)
val rmedia_player_get_error : rid -> string

(** The loudness, 0 (silent) to 1 (as recorded, the default). *)
val rmedia_player_set_volume : rid -> float -> unit

val rmedia_player_get_volume : rid -> float

val rmedia_player_set_muted : rid -> bool -> unit

val rmedia_player_is_muted : rid -> bool

(** R_TRUE: at its end it starts again (R_MEDIA_EVENT_ENDED is not sent). *)
val rmedia_player_set_loop : rid -> bool -> unit

val rmedia_player_get_loop : rid -> bool

(** The speed: 1 normal, 0.5 half, 2 twice (0.25 to 4; the sound follows where the system can). *)
val rmedia_player_set_rate : rid -> float -> unit

val rmedia_player_get_rate : rid -> float

(** The picture of now, as a texture to draw (Rdraw_image, an
    Image): brought up to date by this call, so call it each time you
    draw, from the UI thread. The same texture all along, while the size of
    the picture stays the same. R_INVALID_ID before the first picture.
*)
val rmedia_player_get_texture : rid -> rid

(** Returns: The pictures taken from the stream since it was loaded (a measure of the frame rate, a test). *)
val rmedia_player_get_frame_count : rid -> int

(** Called when the player changes; `player` is the player itself, even for the player of a VideoView. *)
val rmedia_player_set_event_callback : rid -> r_media_event_callback option -> unit ptr -> unit

(** Plays a sound once, for the interface (a click, a chime), and
    forgets it: the player it makes deletes itself at the end, or on an
    error. Several play at once.
    volume 0 to 1.
    Returns: That player, valid until the sound ends (to stop it sooner);
    R_INVALID_ID when it cannot be played.
*)
val rsound_play : string -> float -> rid

(** Stops every sound of Rsound_play. *)
val rsound_stop_all : unit -> unit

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
val rvideo_view_create : unit -> rid

(** Returns: Its player, for every Rmedia_player_* function (they also take the VideoView itself). *)
val rvideo_view_get_player : rid -> rid

(** Shortcuts for Rmedia_player_load_file / _load_url on its player; with AutoPlay, it plays. *)
val rvideo_view_load_file : rid -> string -> bool

val rvideo_view_load_url : rid -> string -> bool

(** R_TRUE: what is loaded plays at once (XML AutoPlay). Default R_FALSE. *)
val rvideo_view_set_autoplay : rid -> bool -> unit

val rvideo_view_get_autoplay : rid -> bool

(** How the picture fills the widget, as an Image: R_STRETCH_FIT (the default) keeps all of it. *)
val rvideo_view_set_stretch : rid -> int -> unit

val rvideo_view_get_stretch : rid -> int

(** R_TRUE shows the controls over the bottom of the picture (XML
    Controls): always while it does not play, while the pointer moves
    over it or the keyboard uses them; they hide 3 seconds after. Default R_FALSE.
*)
val rvideo_view_set_controls : rid -> bool -> unit

val rvideo_view_get_controls : rid -> bool

(** Returns: R_TRUE while the controls are shown (they hide while it plays). *)
val rvideo_view_are_controls_visible : rid -> bool

(** The controls get a full screen button, which calls this with
    the state asked for: the application gives the view the room (hides
    what is around it, makes its window fill the screen) and the button
    shows the way back. NULL removes the button.
*)
val rvideo_view_set_fullscreen_callback : rid -> r_video_view_fullscreen_callback option -> unit ptr -> unit

(** The state the button shows (also set by its clicks). *)
val rvideo_view_set_fullscreen : rid -> bool -> unit

val rvideo_view_is_fullscreen : rid -> bool

val rpdf_document_create : unit -> rid

val rpdf_document_delete : rid -> unit

(** The information of the document, shown by readers (the title in their window). *)
val rpdf_document_set_title : rid -> string -> unit

val rpdf_document_set_author : rid -> string -> unit

val rpdf_document_set_subject : rid -> string -> unit

(** Adds a page of a size in points; drawing goes to it. Returns its index, -1 for an invalid size. *)
val rpdf_document_add_page : rid -> width:float -> height:float -> int

val rpdf_document_get_page_count : rid -> int

val rpdf_document_set_fill_color : rid -> r:float -> g:float -> b:float -> a:float -> unit

val rpdf_document_set_stroke_color : rid -> r:float -> g:float -> b:float -> a:float -> unit

(** Width of the lines and outlines, in points (default 1). *)
val rpdf_document_set_line_width : rid -> float -> unit

(** A rectangle, its corners rounded by `radius`; `paint` is a bitmask of RPdfPaint. *)
val rpdf_document_draw_rect : rid -> x:float -> y:float -> width:float -> height:float -> radius:float -> int -> unit

(** The ellipse inside a rectangle. *)
val rpdf_document_draw_ellipse : rid -> x:float -> y:float -> width:float -> height:float -> int -> unit

(** A line in the stroke color. *)
val rpdf_document_draw_line : rid -> x1:float -> y1:float -> x2:float -> y2:float -> unit

(** Adds a TrueType font (.ttf) to the document (the data is
    copied, and embedded in the file). Returns its number for
    Rpdf_document_set_font, -1 when it is not a TrueType font.

    The length of [data] is used.
*)
val rpdf_document_add_font : rid -> string -> int

val rpdf_document_add_font_from_file : rid -> string -> int

(** The font of the text drawn next: an RPdfFont or a number of Rpdf_document_add_font, a size in points, a bitmask of RPdfTextStyle. *)
val rpdf_document_set_font : rid -> int -> float -> int -> unit

(** Distance between two lines of text in the current font. *)
val rpdf_document_get_line_height : rid -> float

(** Width of a text in the current font, in points (of its widest line). *)
val rpdf_document_measure_text : rid -> string -> float

(** Text in the fill color, the top of its first line at y ('\n'
    starts a line below). Returns its width.
*)
val rpdf_document_draw_text : rid -> x:float -> y:float -> string -> float

(** Text wrapped at the spaces to fit `width`, each line placed by
    `align` (R_HALIGN_LEFT, R_HALIGN_CENTER or R_HALIGN_RIGHT). Returns the
    height it took.
*)
val rpdf_document_draw_paragraph : rid -> x:float -> y:float -> width:float -> string -> int -> float

(** A picture of RGBA8 pixels stretched over a rectangle. A width or
    height of 0 keeps the proportions of the picture; both 0: 96 pixels per inch.
*)
val rpdf_document_draw_image : rid -> x:float -> y:float -> width:float -> height:float -> Unsigned.uint8 ptr -> pixels_width:int -> pixels_height:int -> unit

(** What a window shows (Rwindow_capture), as a picture: a report of
    the screen, a chart. A width and height of 0: the size it has on the
    screen. Returns R_FALSE when the window cannot be captured.
*)
val rpdf_document_draw_window : document:rid -> window:rid -> x:float -> y:float -> width:float -> height:float -> bool

(** Writes the file. Returns R_FALSE when it cannot be written. *)
val rpdf_document_save : rid -> string -> bool

(** The file in memory (followed by a '\0' not counted), to release with Rmemory_free; `size` receives its length.

    Returns (result, size).
*)
val rpdf_document_save_memory : rid -> char ptr * Unsigned.size_t

(** Prints a PDF document with the print system: on macOS the print
    panel, on Windows the print dialog (the pages are drawn by PDFium, see
    PDF VIEW), on Linux and the other systems CUPS (lp or lpr) after a
    dialog of Raven that chooses the printer. It waits until the job is
    sent. `desc` may be NULL. Returns R_FALSE when cancelled or when it
    cannot print. Not in the browser.

    The length of [data] is used.
*)
val rpdf_print : r_pdf_print_desc structure ptr -> string -> bool

val rpdf_print_file : r_pdf_print_desc structure ptr -> string -> int

(** Prints a document written by the application. *)
val rpdf_document_print : rid -> r_pdf_print_desc structure ptr -> int
