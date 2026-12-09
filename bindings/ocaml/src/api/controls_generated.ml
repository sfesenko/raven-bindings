(* Generated from the C headers by tools/bindgen (Raven 0.3): do not edit. *)


let label_create text =
  let rid = Raw_controls.rlabel_create (text) in
  if Internal.is_valid_rid rid then
    Ok (Internal.widget_of_rid rid)
  else Error (Error.last_or "Rlabel_create")

let label_set_text label text =
  Raw_controls.rlabel_set_text (Internal.widget_to_rid label) (text)

let label_get_text label =
  Raw_controls.rlabel_get_text (Internal.widget_to_rid label)

let label_set_font ~label ~font =
  Raw_controls.rlabel_set_font ~label:(Internal.widget_to_rid label) ~font:((match font with None -> Raven_common.Types.r_invalid_id | Some value -> Internal.resource_to_rid value))

let label_set_text_size label size =
  Raw_controls.rlabel_set_text_size (Internal.widget_to_rid label) (size)

let label_set_text_align label align =
  Raw_controls.rlabel_set_text_align (Internal.widget_to_rid label) (Types.Text_align.to_int align)

let label_set_wrap label wrap =
  Raw_controls.rlabel_set_wrap (Internal.widget_to_rid label) (wrap)

let label_set_color label ~r ~g ~b ~a =
  Raw_controls.rlabel_set_color (Internal.widget_to_rid label) ~r:(r) ~g:(g) ~b:(b) ~a:(a)

let label_set_markdown label enabled =
  Raw_controls.rlabel_set_markdown (Internal.widget_to_rid label) (enabled)

let label_get_markdown label =
  Raw_controls.rlabel_get_markdown (Internal.widget_to_rid label)

let label_set_mermaid label enabled =
  Raw_controls.rlabel_set_mermaid (Internal.widget_to_rid label) (enabled)

let label_get_mermaid label =
  Raw_controls.rlabel_get_mermaid (Internal.widget_to_rid label)

let label_get_plain_text label =
  Raw_controls.rlabel_get_plain_text (Internal.widget_to_rid label)

let label_set_selectable label selectable =
  Raw_controls.rlabel_set_selectable (Internal.widget_to_rid label) (selectable)

let label_get_selectable label =
  Raw_controls.rlabel_get_selectable (Internal.widget_to_rid label)

let label_get_selected_text label =
  Raw_controls.rlabel_get_selected_text (Internal.widget_to_rid label)

let label_select_all label =
  Raw_controls.rlabel_select_all (Internal.widget_to_rid label)

let label_clear_selection label =
  Raw_controls.rlabel_clear_selection (Internal.widget_to_rid label)

let button_create text =
  let rid = Raw_controls.rbutton_create (text) in
  if Internal.is_valid_rid rid then
    Ok (Internal.widget_of_rid rid)
  else Error (Error.last_or "Rbutton_create")

let button_set_text button text =
  Raw_controls.rbutton_set_text (Internal.widget_to_rid button) (text)

let button_set_style button style =
  Raw_controls.rbutton_set_style (Internal.widget_to_rid button) (Types.Button_style.to_int style)

let checkbox_create text =
  let rid = Raw_controls.rcheckbox_create (text) in
  if Internal.is_valid_rid rid then
    Ok (Internal.widget_of_rid rid)
  else Error (Error.last_or "Rcheckbox_create")

let checkbox_set_text checkbox text =
  Raw_controls.rcheckbox_set_text (Internal.widget_to_rid checkbox) (text)

let checkbox_get_text checkbox =
  Raw_controls.rcheckbox_get_text (Internal.widget_to_rid checkbox)

let checkbox_set_checked checkbox checked =
  Raw_controls.rcheckbox_set_checked (Internal.widget_to_rid checkbox) (checked)

let checkbox_is_checked checkbox =
  Raw_controls.rcheckbox_is_checked (Internal.widget_to_rid checkbox)

let checkbox_set_style checkbox style =
  Raw_controls.rcheckbox_set_style (Internal.widget_to_rid checkbox) (Types.Checkbox_style.to_int style)

let slider_set_range slider ~minimum ~maximum =
  Raw_controls.rslider_set_range (Internal.widget_to_rid slider) ~minimum:(minimum) ~maximum:(maximum)

let slider_set_value slider value =
  Raw_controls.rslider_set_value (Internal.widget_to_rid slider) (value)

let slider_get_value slider =
  Raw_controls.rslider_get_value (Internal.widget_to_rid slider)

let slider_get_range slider =
  Raw_controls.rslider_get_range (Internal.widget_to_rid slider)

let slider_set_step slider step =
  Raw_controls.rslider_set_step (Internal.widget_to_rid slider) (step)

let slider_set_orientation slider orientation =
  Raw_controls.rslider_set_orientation (Internal.widget_to_rid slider) (Types.Orientation.to_int orientation)

let progress_bar_set_value progress_bar value =
  Raw_controls.rprogress_bar_set_value (Internal.widget_to_rid progress_bar) (value)

let progress_bar_get_value progress_bar =
  Raw_controls.rprogress_bar_get_value (Internal.widget_to_rid progress_bar)

let image_set_texture ~image ~texture =
  Raw_controls.rimage_set_texture ~image:(Internal.widget_to_rid image) ~texture:((match texture with None -> Raven_common.Types.r_invalid_id | Some value -> Internal.resource_to_rid value))

let image_set_tint_color image ~r ~g ~b ~a =
  Raw_controls.rimage_set_tint_color (Internal.widget_to_rid image) ~r:(r) ~g:(g) ~b:(b) ~a:(a)

let image_set_tint_text image enabled =
  Raw_controls.rimage_set_tint_text (Internal.widget_to_rid image) (enabled)

let image_set_stretch image stretch =
  Raw_controls.rimage_set_stretch (Internal.widget_to_rid image) (Types.Stretch.to_int stretch)

let image_set_region image ~min_u ~min_v ~max_u ~max_v =
  Raw_controls.rimage_set_region (Internal.widget_to_rid image) ~min_u:(min_u) ~min_v:(min_v) ~max_u:(max_u) ~max_v:(max_v)

let image_set_corner_radius image radius =
  Raw_controls.rimage_set_corner_radius (Internal.widget_to_rid image) (radius)

let image_is_animated image =
  Raw_controls.rimage_is_animated (Internal.widget_to_rid image)

let image_get_frame_count image =
  Raw_controls.rimage_get_frame_count (Internal.widget_to_rid image)

let image_get_duration image =
  Raw_controls.rimage_get_duration (Internal.widget_to_rid image)

let image_get_frame_delay image frame =
  Raw_controls.rimage_get_frame_delay (Internal.widget_to_rid image) (frame)

let image_play image =
  Raw_controls.rimage_play (Internal.widget_to_rid image)

let image_pause image =
  Raw_controls.rimage_pause (Internal.widget_to_rid image)

let image_stop image =
  Raw_controls.rimage_stop (Internal.widget_to_rid image)

let image_is_playing image =
  Raw_controls.rimage_is_playing (Internal.widget_to_rid image)

let image_set_frame image frame =
  Raw_controls.rimage_set_frame (Internal.widget_to_rid image) (frame)

let image_get_frame image =
  Raw_controls.rimage_get_frame (Internal.widget_to_rid image)

let image_set_loop_count image count =
  Raw_controls.rimage_set_loop_count (Internal.widget_to_rid image) (count)

let image_get_loop_count image =
  Raw_controls.rimage_get_loop_count (Internal.widget_to_rid image)

let text_input_set_text text_input text =
  Raw_controls.rtext_input_set_text (Internal.widget_to_rid text_input) (text)

let text_input_get_text text_input =
  Raw_controls.rtext_input_get_text (Internal.widget_to_rid text_input)

let text_input_set_placeholder text_input text =
  Raw_controls.rtext_input_set_placeholder (Internal.widget_to_rid text_input) (text)

let text_input_set_password text_input password =
  Raw_controls.rtext_input_set_password (Internal.widget_to_rid text_input) (password)

let text_input_is_password text_input =
  Raw_controls.rtext_input_is_password (Internal.widget_to_rid text_input)

let text_input_is_read_only text_input =
  Raw_controls.rtext_input_is_read_only (Internal.widget_to_rid text_input)

let text_input_set_read_only text_input read_only =
  Raw_controls.rtext_input_set_read_only (Internal.widget_to_rid text_input) (read_only)

let text_input_set_max_length text_input max_length =
  Raw_controls.rtext_input_set_max_length (Internal.widget_to_rid text_input) (max_length)

let text_input_select_all text_input =
  Raw_controls.rtext_input_select_all (Internal.widget_to_rid text_input)

let text_input_set_input_type text_input type_ =
  Raw_controls.rtext_input_set_input_type (Internal.widget_to_rid text_input) (Types.Text_input_type.to_int type_)

let text_input_get_input_type text_input =
  let raw_value = Raw_controls.rtext_input_get_input_type (Internal.widget_to_rid text_input) in
  Types.Text_input_type.of_int raw_value

let text_input_set_return_key text_input key =
  Raw_controls.rtext_input_set_return_key (Internal.widget_to_rid text_input) (Types.Return_key.to_int key)

let text_input_get_return_key text_input =
  let raw_value = Raw_controls.rtext_input_get_return_key (Internal.widget_to_rid text_input) in
  Types.Return_key.of_int raw_value

let text_input_set_spell_check text_input enabled =
  Raw_controls.rtext_input_set_spell_check (Internal.widget_to_rid text_input) (enabled)

let text_input_get_spell_check text_input =
  Raw_controls.rtext_input_get_spell_check (Internal.widget_to_rid text_input)

let text_input_set_spell_language text_input language =
  Raw_controls.rtext_input_set_spell_language (Internal.widget_to_rid text_input) (language)

let spell_is_supported () =
  Raw_controls.rspell_is_supported ()

let spell_get_language_count () =
  Raw_controls.rspell_get_language_count ()

let spell_get_language_at index =
  Raw_controls.rspell_get_language_at (index)

let spell_set_language language =
  Raw_controls.rspell_set_language (language)

let spell_get_language () =
  Raw_controls.rspell_get_language ()

let spell_check text language =
  Raw_controls.rspell_check (text) (language)

let spell_get_misspelling index =
  Raw_controls.rspell_get_misspelling (index)

let spell_suggest ~word ~language =
  Raw_controls.rspell_suggest ~word:(word) ~language:(language)

let spell_get_suggestion index =
  Raw_controls.rspell_get_suggestion (index)

let spell_learn ~word ~language =
  Raw_controls.rspell_learn ~word:(word) ~language:(language)

let spell_ignore word =
  Raw_controls.rspell_ignore (word)

let spin_box_set_range spin_box ~minimum ~maximum =
  Raw_controls.rspin_box_set_range (Internal.widget_to_rid spin_box) ~minimum:(minimum) ~maximum:(maximum)

let spin_box_set_value spin_box value =
  Raw_controls.rspin_box_set_value (Internal.widget_to_rid spin_box) (value)

let spin_box_get_value spin_box =
  Raw_controls.rspin_box_get_value (Internal.widget_to_rid spin_box)

let spin_box_get_range spin_box =
  Raw_controls.rspin_box_get_range (Internal.widget_to_rid spin_box)

let spin_box_set_step spin_box step =
  Raw_controls.rspin_box_set_step (Internal.widget_to_rid spin_box) (step)

let spin_box_set_decimals spin_box decimals =
  Raw_controls.rspin_box_set_decimals (Internal.widget_to_rid spin_box) (decimals)

let spin_box_set_buttons spin_box buttons =
  Raw_controls.rspin_box_set_buttons (Internal.widget_to_rid spin_box) (buttons)

let spin_box_get_buttons spin_box =
  Raw_controls.rspin_box_get_buttons (Internal.widget_to_rid spin_box)

let combo_box_add_item combo_box text =
  Raw_controls.rcombo_box_add_item (Internal.widget_to_rid combo_box) (text)

let combo_box_clear_items combo_box =
  Raw_controls.rcombo_box_clear_items (Internal.widget_to_rid combo_box)

let combo_box_get_item_count combo_box =
  Raw_controls.rcombo_box_get_item_count (Internal.widget_to_rid combo_box)

let combo_box_get_item_text combo_box index =
  Raw_controls.rcombo_box_get_item_text (Internal.widget_to_rid combo_box) (index)

let combo_box_set_selected combo_box index =
  Raw_controls.rcombo_box_set_selected (Internal.widget_to_rid combo_box) (index)

let combo_box_get_selected combo_box =
  Raw_controls.rcombo_box_get_selected (Internal.widget_to_rid combo_box)

let combo_box_set_editable combo_box editable =
  Raw_controls.rcombo_box_set_editable (Internal.widget_to_rid combo_box) (editable)

let combo_box_is_editable combo_box =
  Raw_controls.rcombo_box_is_editable (Internal.widget_to_rid combo_box)

let combo_box_set_searchable combo_box searchable =
  Raw_controls.rcombo_box_set_searchable (Internal.widget_to_rid combo_box) (searchable)

let combo_box_is_searchable combo_box =
  Raw_controls.rcombo_box_is_searchable (Internal.widget_to_rid combo_box)

let combo_box_get_text combo_box =
  Raw_controls.rcombo_box_get_text (Internal.widget_to_rid combo_box)

let combo_box_set_text combo_box text =
  Raw_controls.rcombo_box_set_text (Internal.widget_to_rid combo_box) (text)

let combo_box_set_open combo_box open_ =
  Raw_controls.rcombo_box_set_open (Internal.widget_to_rid combo_box) (open_)

let combo_box_is_open combo_box =
  Raw_controls.rcombo_box_is_open (Internal.widget_to_rid combo_box)

let separator_set_orientation separator orientation =
  Raw_controls.rseparator_set_orientation (Internal.widget_to_rid separator) (Types.Orientation.to_int orientation)

let list_view_add_item list_view text =
  Raw_controls.rlist_view_add_item (Internal.widget_to_rid list_view) (text)

let list_view_set_item_text list_view index text =
  Raw_controls.rlist_view_set_item_text (Internal.widget_to_rid list_view) (index) (text)

let list_view_get_item_text list_view index =
  Raw_controls.rlist_view_get_item_text (Internal.widget_to_rid list_view) (index)

let list_view_remove_item list_view index =
  Raw_controls.rlist_view_remove_item (Internal.widget_to_rid list_view) (index)

let list_view_clear_items list_view =
  Raw_controls.rlist_view_clear_items (Internal.widget_to_rid list_view)

let list_view_get_item_count list_view =
  Raw_controls.rlist_view_get_item_count (Internal.widget_to_rid list_view)

let list_view_set_selected list_view index =
  Raw_controls.rlist_view_set_selected (Internal.widget_to_rid list_view) (index)

let list_view_get_selected list_view =
  Raw_controls.rlist_view_get_selected (Internal.widget_to_rid list_view)

let list_view_scroll_to_item list_view index =
  Raw_controls.rlist_view_scroll_to_item (Internal.widget_to_rid list_view) (index)

let tree_view_add_item ~tree_view ~parent_item text =
  let rid = Raw_controls.rtree_view_add_item ~tree_view:(Internal.widget_to_rid tree_view) ~parent_item:((match parent_item with None -> Raven_common.Types.r_invalid_id | Some value -> Internal.widget_to_rid value)) (text) in
  if Internal.is_valid_rid rid then
    Ok (Internal.widget_of_rid rid)
  else Error (Error.last_or "Rtree_view_add_item")

let tree_item_destroy item =
  Raw_controls.rtree_item_destroy (Internal.widget_to_rid item)

let tree_view_clear_items tree_view =
  Raw_controls.rtree_view_clear_items (Internal.widget_to_rid tree_view)

let tree_item_is_valid item =
  Raw_controls.rtree_item_is_valid (Internal.widget_to_rid item)

let tree_item_set_text item text =
  Raw_controls.rtree_item_set_text (Internal.widget_to_rid item) (text)

let tree_item_get_text item =
  Raw_controls.rtree_item_get_text (Internal.widget_to_rid item)

let tree_item_set_expanded item expanded =
  Raw_controls.rtree_item_set_expanded (Internal.widget_to_rid item) (expanded)

let tree_item_is_expanded item =
  Raw_controls.rtree_item_is_expanded (Internal.widget_to_rid item)

let tree_view_get_item_count tree_view =
  Raw_controls.rtree_view_get_item_count (Internal.widget_to_rid tree_view)

let tree_view_get_item tree_view index =
  let rid = Raw_controls.rtree_view_get_item (Internal.widget_to_rid tree_view) (index) in
  if Internal.is_valid_rid rid then
    Some (Internal.widget_of_rid rid)
  else None

let tree_item_get_parent item =
  let rid = Raw_controls.rtree_item_get_parent (Internal.widget_to_rid item) in
  if Internal.is_valid_rid rid then
    Some (Internal.widget_of_rid rid)
  else None

let tree_item_get_child_count item =
  Raw_controls.rtree_item_get_child_count (Internal.widget_to_rid item)

let tree_item_get_child item index =
  let rid = Raw_controls.rtree_item_get_child (Internal.widget_to_rid item) (index) in
  if Internal.is_valid_rid rid then
    Some (Internal.widget_of_rid rid)
  else None

let tree_view_set_selected_item ~tree_view ~item =
  Raw_controls.rtree_view_set_selected_item ~tree_view:(Internal.widget_to_rid tree_view) ~item:((match item with None -> Raven_common.Types.r_invalid_id | Some value -> Internal.widget_to_rid value))

let tree_view_get_selected_item tree_view =
  let rid = Raw_controls.rtree_view_get_selected_item (Internal.widget_to_rid tree_view) in
  if Internal.is_valid_rid rid then
    Some (Internal.widget_of_rid rid)
  else None

let tree_item_set_icon ~item ~texture ~u0 ~v0 ~u1 ~v1 =
  Raw_controls.rtree_item_set_icon ~item:(Internal.widget_to_rid item) ~texture:((match texture with None -> Raven_common.Types.r_invalid_id | Some value -> Internal.resource_to_rid value)) ~u0:(u0) ~v0:(v0) ~u1:(u1) ~v1:(v1)

let tree_item_set_text_color item ~r ~g ~b ~a =
  Raw_controls.rtree_item_set_text_color (Internal.widget_to_rid item) ~r:(r) ~g:(g) ~b:(b) ~a:(a)

let tree_view_set_multi_select tree_view enabled =
  Raw_controls.rtree_view_set_multi_select (Internal.widget_to_rid tree_view) (enabled)

let tree_item_set_selected item selected =
  Raw_controls.rtree_item_set_selected (Internal.widget_to_rid item) (selected)

let tree_item_is_selected item =
  Raw_controls.rtree_item_is_selected (Internal.widget_to_rid item)

let tree_view_clear_selection tree_view =
  Raw_controls.rtree_view_clear_selection (Internal.widget_to_rid tree_view)

let tree_view_get_selection_count tree_view =
  Raw_controls.rtree_view_get_selection_count (Internal.widget_to_rid tree_view)

let tree_view_get_selection tree_view index =
  let rid = Raw_controls.rtree_view_get_selection (Internal.widget_to_rid tree_view) (index) in
  if Internal.is_valid_rid rid then
    Some (Internal.widget_of_rid rid)
  else None

let tree_view_scroll_to_item ~tree_view ~item =
  Raw_controls.rtree_view_scroll_to_item ~tree_view:(Internal.widget_to_rid tree_view) ~item:(Internal.widget_to_rid item)

let tree_view_set_drag_type tree_view type_ =
  Raw_controls.rtree_view_set_drag_type (Internal.widget_to_rid tree_view) (type_)

let tree_view_get_item_at tree_view ~local_x ~local_y =
  let rid = Raw_controls.rtree_view_get_item_at (Internal.widget_to_rid tree_view) ~local_x:(local_x) ~local_y:(local_y) in
  if Internal.is_valid_rid rid then
    Some (Internal.widget_of_rid rid)
  else None

let tree_view_set_drop_highlight ~tree_view ~item whole_tree =
  Raw_controls.rtree_view_set_drop_highlight ~tree_view:(Internal.widget_to_rid tree_view) ~item:((match item with None -> Raven_common.Types.r_invalid_id | Some value -> Internal.widget_to_rid value)) (whole_tree)

let menu_bar_set_native menu_bar native =
  Raw_controls.rmenu_bar_set_native (Internal.widget_to_rid menu_bar) (native)

let menu_bar_is_native menu_bar =
  Raw_controls.rmenu_bar_is_native (Internal.widget_to_rid menu_bar)

let menu_add_menu menu_bar_or_menu title =
  let rid = Raw_controls.rmenu_add_menu (Internal.widget_to_rid menu_bar_or_menu) (title) in
  if Internal.is_valid_rid rid then
    Ok (Internal.widget_of_rid rid)
  else Error (Error.last_or "Rmenu_add_menu")

let menu_set_title menu title =
  Raw_controls.rmenu_set_title (Internal.widget_to_rid menu) (title)

let menu_add_item menu text =
  let rid = Raw_controls.rmenu_add_item (Internal.widget_to_rid menu) (text) in
  if Internal.is_valid_rid rid then
    Ok (Internal.widget_of_rid rid)
  else Error (Error.last_or "Rmenu_add_item")

let menu_add_separator menu =
  let rid = Raw_controls.rmenu_add_separator (Internal.widget_to_rid menu) in
  if Internal.is_valid_rid rid then
    Ok (Internal.widget_of_rid rid)
  else Error (Error.last_or "Rmenu_add_separator")

let menu_add_header menu text =
  let rid = Raw_controls.rmenu_add_header (Internal.widget_to_rid menu) (text) in
  if Internal.is_valid_rid rid then
    Ok (Internal.widget_of_rid rid)
  else Error (Error.last_or "Rmenu_add_header")

let menu_bar_add_divider menu_bar =
  let rid = Raw_controls.rmenu_bar_add_divider (Internal.widget_to_rid menu_bar) in
  if Internal.is_valid_rid rid then
    Ok (Internal.widget_of_rid rid)
  else Error (Error.last_or "Rmenu_bar_add_divider")

let menu_set_title_color menu ~r ~g ~b ~a =
  Raw_controls.rmenu_set_title_color (Internal.widget_to_rid menu) ~r:(r) ~g:(g) ~b:(b) ~a:(a)

let menu_item_set_text item text =
  Raw_controls.rmenu_item_set_text (Internal.widget_to_rid item) (text)

let menu_item_get_text item =
  Raw_controls.rmenu_item_get_text (Internal.widget_to_rid item)

let menu_item_set_shortcut item ~key ~modifiers =
  Raw_controls.rmenu_item_set_shortcut (Internal.widget_to_rid item) ~key:(Types.Key.to_int key) ~modifiers:(Types.Modifier.to_int modifiers)

let menu_item_set_shortcut_text item text =
  Raw_controls.rmenu_item_set_shortcut_text (Internal.widget_to_rid item) (text)

let menu_item_set_checkable item checkable =
  Raw_controls.rmenu_item_set_checkable (Internal.widget_to_rid item) (checkable)

let menu_item_set_checked item checked =
  Raw_controls.rmenu_item_set_checked (Internal.widget_to_rid item) (checked)

let menu_item_set_icon ~item ~texture ~u0 ~v0 ~u1 ~v1 tint =
  Raw_controls.rmenu_item_set_icon ~item:(Internal.widget_to_rid item) ~texture:((match texture with None -> Raven_common.Types.r_invalid_id | Some value -> Internal.resource_to_rid value)) ~u0:(u0) ~v0:(v0) ~u1:(u1) ~v1:(v1) (tint)

let menu_item_is_checked item =
  Raw_controls.rmenu_item_is_checked (Internal.widget_to_rid item)

let menu_open ~menu ~window ~x ~y =
  Raw_controls.rmenu_open ~menu:(Internal.widget_to_rid menu) ~window:(Internal.window_to_rid window) ~x:(x) ~y:(y)

let window_close_popups window =
  Raw_controls.rwindow_close_popups (Internal.window_to_rid window)

let tile_view_refresh tile_view =
  Raw_controls.rtile_view_refresh (Internal.widget_to_rid tile_view)

let tile_view_get_count tile_view =
  Raw_controls.rtile_view_get_count (Internal.widget_to_rid tile_view)

let tile_view_set_tile_size tile_view ~width ~height ~icon_size =
  Raw_controls.rtile_view_set_tile_size (Internal.widget_to_rid tile_view) ~width:(width) ~height:(height) ~icon_size:(icon_size)

let tile_view_set_empty_text tile_view text =
  Raw_controls.rtile_view_set_empty_text (Internal.widget_to_rid tile_view) (text)

let tile_view_set_icon_width tile_view width =
  Raw_controls.rtile_view_set_icon_width (Internal.widget_to_rid tile_view) (width)

let tile_view_get_section_count tile_view =
  Raw_controls.rtile_view_get_section_count (Internal.widget_to_rid tile_view)

let tile_view_get_section_of tile_view index =
  Raw_controls.rtile_view_get_section_of (Internal.widget_to_rid tile_view) (index)

let tile_view_set_section_folded tile_view section folded =
  Raw_controls.rtile_view_set_section_folded (Internal.widget_to_rid tile_view) (section) (folded)

let tile_view_is_section_folded tile_view section =
  Raw_controls.rtile_view_is_section_folded (Internal.widget_to_rid tile_view) (section)

let tile_view_get_section_at tile_view ~local_x ~local_y =
  Raw_controls.rtile_view_get_section_at (Internal.widget_to_rid tile_view) ~local_x:(local_x) ~local_y:(local_y)

let tile_view_set_selected tile_view index selected =
  Raw_controls.rtile_view_set_selected (Internal.widget_to_rid tile_view) (index) (selected)

let tile_view_is_selected tile_view index =
  Raw_controls.rtile_view_is_selected (Internal.widget_to_rid tile_view) (index)

let tile_view_clear_selection tile_view =
  Raw_controls.rtile_view_clear_selection (Internal.widget_to_rid tile_view)

let tile_view_select_only tile_view index =
  Raw_controls.rtile_view_select_only (Internal.widget_to_rid tile_view) (index)

let tile_view_get_current tile_view =
  Raw_controls.rtile_view_get_current (Internal.widget_to_rid tile_view)

let tile_view_get_selection_count tile_view =
  Raw_controls.rtile_view_get_selection_count (Internal.widget_to_rid tile_view)

let tile_view_get_selection tile_view nth =
  Raw_controls.rtile_view_get_selection (Internal.widget_to_rid tile_view) (nth)

let tile_view_scroll_to tile_view index =
  Raw_controls.rtile_view_scroll_to (Internal.widget_to_rid tile_view) (index)

let tile_view_get_item_at tile_view ~local_x ~local_y =
  Raw_controls.rtile_view_get_item_at (Internal.widget_to_rid tile_view) ~local_x:(local_x) ~local_y:(local_y)

let tile_view_set_drop_highlight tile_view index =
  Raw_controls.rtile_view_set_drop_highlight (Internal.widget_to_rid tile_view) (index)

let tile_view_set_drag_type tile_view type_ =
  Raw_controls.rtile_view_set_drag_type (Internal.widget_to_rid tile_view) (type_)

let table_add_column table header width =
  Raw_controls.rtable_add_column (Internal.widget_to_rid table) (header) (width)

let table_get_column_count table =
  Raw_controls.rtable_get_column_count (Internal.widget_to_rid table)

let table_clear_columns table =
  Raw_controls.rtable_clear_columns (Internal.widget_to_rid table)

let table_set_column_header table column header =
  Raw_controls.rtable_set_column_header (Internal.widget_to_rid table) (column) (header)

let table_get_column_header table column =
  Raw_controls.rtable_get_column_header (Internal.widget_to_rid table) (column)

let table_set_column_width table column width =
  Raw_controls.rtable_set_column_width (Internal.widget_to_rid table) (column) (width)

let table_get_column_width table column =
  Raw_controls.rtable_get_column_width (Internal.widget_to_rid table) (column)

let table_set_column_fill table column fill =
  Raw_controls.rtable_set_column_fill (Internal.widget_to_rid table) (column) (fill)

let table_set_column_sortable table column sortable =
  Raw_controls.rtable_set_column_sortable (Internal.widget_to_rid table) (column) (sortable)

let table_set_column_align table column align =
  Raw_controls.rtable_set_column_align (Internal.widget_to_rid table) (column) (align)

let table_add_row table cells =
  Raw_controls.rtable_add_row (Internal.widget_to_rid table) (cells)

let table_set_cell table ~row ~column text =
  Raw_controls.rtable_set_cell (Internal.widget_to_rid table) ~row:(row) ~column:(column) (text)

let table_get_cell table ~row ~column =
  Raw_controls.rtable_get_cell (Internal.widget_to_rid table) ~row:(row) ~column:(column)

let table_remove_row table row =
  Raw_controls.rtable_remove_row (Internal.widget_to_rid table) (row)

let table_clear_rows table =
  Raw_controls.rtable_clear_rows (Internal.widget_to_rid table)

let table_get_row_count table =
  Raw_controls.rtable_get_row_count (Internal.widget_to_rid table)

let table_set_cell_text_color table ~row ~column ~r ~g ~b ~a =
  Raw_controls.rtable_set_cell_text_color (Internal.widget_to_rid table) ~row:(row) ~column:(column) ~r:(r) ~g:(g) ~b:(b) ~a:(a)

let table_set_multi_select table enabled =
  Raw_controls.rtable_set_multi_select (Internal.widget_to_rid table) (enabled)

let table_set_selection_mode table mode =
  Raw_controls.rtable_set_selection_mode (Internal.widget_to_rid table) (Types.Table_selection_mode.to_int mode)

let table_get_selection_mode table =
  let raw_value = Raw_controls.rtable_get_selection_mode (Internal.widget_to_rid table) in
  Types.Table_selection_mode.of_int raw_value

let table_set_row_selected table row selected =
  Raw_controls.rtable_set_row_selected (Internal.widget_to_rid table) (row) (selected)

let table_is_row_selected table row =
  Raw_controls.rtable_is_row_selected (Internal.widget_to_rid table) (row)

let table_select_range table ~first ~last selected =
  Raw_controls.rtable_select_range (Internal.widget_to_rid table) ~first:(first) ~last:(last) (selected)

let table_select_all table =
  Raw_controls.rtable_select_all (Internal.widget_to_rid table)

let table_clear_selection table =
  Raw_controls.rtable_clear_selection (Internal.widget_to_rid table)

let table_get_selection_count table =
  Raw_controls.rtable_get_selection_count (Internal.widget_to_rid table)

let table_get_selection table index =
  Raw_controls.rtable_get_selection (Internal.widget_to_rid table) (index)

let table_get_selection_range_count table =
  Raw_controls.rtable_get_selection_range_count (Internal.widget_to_rid table)

let table_get_selection_range table index =
  Raw_controls.rtable_get_selection_range (Internal.widget_to_rid table) (index)

let table_set_selected table row =
  Raw_controls.rtable_set_selected (Internal.widget_to_rid table) (row)

let table_get_selected table =
  Raw_controls.rtable_get_selected (Internal.widget_to_rid table)

let table_get_current_row table =
  Raw_controls.rtable_get_current_row (Internal.widget_to_rid table)

let table_scroll_to_row table row =
  Raw_controls.rtable_scroll_to_row (Internal.widget_to_rid table) (row)

let table_sort table column descending =
  Raw_controls.rtable_sort (Internal.widget_to_rid table) (column) (descending)

let table_get_sort_column table =
  Raw_controls.rtable_get_sort_column (Internal.widget_to_rid table)

let table_is_sort_descending table =
  Raw_controls.rtable_is_sort_descending (Internal.widget_to_rid table)

let table_set_header_visible table visible =
  Raw_controls.rtable_set_header_visible (Internal.widget_to_rid table) (visible)

let table_set_grid_lines table visible =
  Raw_controls.rtable_set_grid_lines (Internal.widget_to_rid table) (visible)

let table_set_striped table striped =
  Raw_controls.rtable_set_striped (Internal.widget_to_rid table) (striped)

let table_set_column_editable table column editable =
  Raw_controls.rtable_set_column_editable (Internal.widget_to_rid table) (column) (editable)

let table_is_column_editable table column =
  Raw_controls.rtable_is_column_editable (Internal.widget_to_rid table) (column)

let table_edit_cell table ~row ~column =
  Raw_controls.rtable_edit_cell (Internal.widget_to_rid table) ~row:(row) ~column:(column)

let table_is_editing table =
  Raw_controls.rtable_is_editing (Internal.widget_to_rid table)

let table_end_edit table commit =
  Raw_controls.rtable_end_edit (Internal.widget_to_rid table) (commit)

let table_set_frozen_columns table count =
  Raw_controls.rtable_set_frozen_columns (Internal.widget_to_rid table) (count)

let table_get_frozen_columns table =
  Raw_controls.rtable_get_frozen_columns (Internal.widget_to_rid table)

let table_set_column_kind table ~column ~kind =
  Raw_controls.rtable_set_column_kind (Internal.widget_to_rid table) ~column:(column) ~kind:(Types.Table_column_kind.to_int kind)

let table_get_column_kind table column =
  let raw_value = Raw_controls.rtable_get_column_kind (Internal.widget_to_rid table) (column) in
  Types.Table_column_kind.of_int raw_value

let table_is_cell_checked table ~row ~column =
  Raw_controls.rtable_is_cell_checked (Internal.widget_to_rid table) ~row:(row) ~column:(column)

let table_set_cell_checked table ~row ~column checked =
  Raw_controls.rtable_set_cell_checked (Internal.widget_to_rid table) ~row:(row) ~column:(column) (checked)

let date_picker_set_date date_picker ~year ~month ~day =
  Raw_controls.rdate_picker_set_date (Internal.widget_to_rid date_picker) ~year:(year) ~month:(month) ~day:(day)

let date_picker_get_date date_picker =
  Raw_controls.rdate_picker_get_date (Internal.widget_to_rid date_picker)

let date_picker_set_range date_picker ~min_year ~min_month ~min_day ~max_year ~max_month ~max_day =
  Raw_controls.rdate_picker_set_range (Internal.widget_to_rid date_picker) ~min_year:(min_year) ~min_month:(min_month) ~min_day:(min_day) ~max_year:(max_year) ~max_month:(max_month) ~max_day:(max_day)

let date_picker_set_first_day_of_week date_picker day =
  Raw_controls.rdate_picker_set_first_day_of_week (Internal.widget_to_rid date_picker) (day)

let date_picker_set_format date_picker format =
  Raw_controls.rdate_picker_set_format (Internal.widget_to_rid date_picker) (format)

let date_picker_get_text date_picker =
  Raw_controls.rdate_picker_get_text (Internal.widget_to_rid date_picker)

let date_picker_set_open date_picker open_ =
  Raw_controls.rdate_picker_set_open (Internal.widget_to_rid date_picker) (open_)

let date_picker_is_open date_picker =
  Raw_controls.rdate_picker_is_open (Internal.widget_to_rid date_picker)

let date_picker_set_time_zone date_picker zone =
  Raw_controls.rdate_picker_set_time_zone (Internal.widget_to_rid date_picker) (zone)

let date_picker_get_time_zone date_picker =
  Raw_controls.rdate_picker_get_time_zone (Internal.widget_to_rid date_picker)

let date_picker_set_instant date_picker utc =
  Raw_controls.rdate_picker_set_instant (Internal.widget_to_rid date_picker) (utc)

let date_picker_get_instant date_picker =
  Raw_controls.rdate_picker_get_instant (Internal.widget_to_rid date_picker)

let time_picker_set_time time_picker ~hour ~minute ~second =
  Raw_controls.rtime_picker_set_time (Internal.widget_to_rid time_picker) ~hour:(hour) ~minute:(minute) ~second:(second)

let time_picker_get_time time_picker =
  Raw_controls.rtime_picker_get_time (Internal.widget_to_rid time_picker)

let time_picker_set_seconds_visible time_picker visible =
  Raw_controls.rtime_picker_set_seconds_visible (Internal.widget_to_rid time_picker) (visible)

let time_picker_set_minute_step time_picker step =
  Raw_controls.rtime_picker_set_minute_step (Internal.widget_to_rid time_picker) (step)

let time_picker_set_clock time_picker clock =
  Raw_controls.rtime_picker_set_clock (Internal.widget_to_rid time_picker) (Types.Clock.to_int clock)

let time_picker_get_clock time_picker =
  let raw_value = Raw_controls.rtime_picker_get_clock (Internal.widget_to_rid time_picker) in
  Types.Clock.of_int raw_value

let time_picker_get_text time_picker =
  Raw_controls.rtime_picker_get_text (Internal.widget_to_rid time_picker)

let time_picker_set_time_zone time_picker zone =
  Raw_controls.rtime_picker_set_time_zone (Internal.widget_to_rid time_picker) (zone)

let time_picker_get_time_zone time_picker =
  Raw_controls.rtime_picker_get_time_zone (Internal.widget_to_rid time_picker)

let time_picker_set_time_zone_visible time_picker visible =
  Raw_controls.rtime_picker_set_time_zone_visible (Internal.widget_to_rid time_picker) (visible)

let time_picker_set_date time_picker ~year ~month ~day =
  Raw_controls.rtime_picker_set_date (Internal.widget_to_rid time_picker) ~year:(year) ~month:(month) ~day:(day)

let time_picker_get_date time_picker =
  Raw_controls.rtime_picker_get_date (Internal.widget_to_rid time_picker)

let time_picker_set_instant time_picker utc =
  Raw_controls.rtime_picker_set_instant (Internal.widget_to_rid time_picker) (utc)

let time_picker_get_instant time_picker =
  Raw_controls.rtime_picker_get_instant (Internal.widget_to_rid time_picker)

let toast_show toast text seconds =
  Raw_controls.rtoast_show (Internal.widget_to_rid toast) (text) (seconds)

let toast_show_kind toast text kind seconds =
  Raw_controls.rtoast_show_kind (Internal.widget_to_rid toast) (text) (Types.Toast_kind.to_int kind) (seconds)

let toast_hide toast =
  Raw_controls.rtoast_hide (Internal.widget_to_rid toast)

let toast_clear toast =
  Raw_controls.rtoast_clear (Internal.widget_to_rid toast)

let toast_is_shown toast =
  Raw_controls.rtoast_is_shown (Internal.widget_to_rid toast)

let toast_get_count toast =
  Raw_controls.rtoast_get_count (Internal.widget_to_rid toast)

let toast_get_text toast =
  Raw_controls.rtoast_get_text (Internal.widget_to_rid toast)

let toast_set_queue toast queue =
  Raw_controls.rtoast_set_queue (Internal.widget_to_rid toast) (Types.Toast_queue.to_int queue)

let toast_get_queue toast =
  let raw_value = Raw_controls.rtoast_get_queue (Internal.widget_to_rid toast) in
  Types.Toast_queue.of_int raw_value

let toast_set_max_visible toast count =
  Raw_controls.rtoast_set_max_visible (Internal.widget_to_rid toast) (count)

let toast_set_kind toast kind =
  Raw_controls.rtoast_set_kind (Internal.widget_to_rid toast) (Types.Toast_kind.to_int kind)

let toast_set_action_text toast text =
  Raw_controls.rtoast_set_action_text (Internal.widget_to_rid toast) (text)

let breadcrumb_set_items breadcrumb items =
  Raw_controls.rbreadcrumb_set_items (Internal.widget_to_rid breadcrumb) (items)

let breadcrumb_add_item breadcrumb text =
  Raw_controls.rbreadcrumb_add_item (Internal.widget_to_rid breadcrumb) (text)

let breadcrumb_truncate breadcrumb count =
  Raw_controls.rbreadcrumb_truncate (Internal.widget_to_rid breadcrumb) (count)

let breadcrumb_get_item_count breadcrumb =
  Raw_controls.rbreadcrumb_get_item_count (Internal.widget_to_rid breadcrumb)

let breadcrumb_get_item_text breadcrumb index =
  Raw_controls.rbreadcrumb_get_item_text (Internal.widget_to_rid breadcrumb) (index)

let rating_set_value rating value =
  Raw_controls.rrating_set_value (Internal.widget_to_rid rating) (value)

let rating_get_value rating =
  Raw_controls.rrating_get_value (Internal.widget_to_rid rating)

let rating_set_max rating max =
  Raw_controls.rrating_set_max (Internal.widget_to_rid rating) (max)

let rating_get_max rating =
  Raw_controls.rrating_get_max (Internal.widget_to_rid rating)

let rating_set_allow_half rating allow =
  Raw_controls.rrating_set_allow_half (Internal.widget_to_rid rating) (allow)

let rating_set_read_only rating read_only =
  Raw_controls.rrating_set_read_only (Internal.widget_to_rid rating) (read_only)

let rating_set_star_size rating size =
  Raw_controls.rrating_set_star_size (Internal.widget_to_rid rating) (size)

let pagination_set_page_count pagination count =
  Raw_controls.rpagination_set_page_count (Internal.widget_to_rid pagination) (count)

let pagination_get_page_count pagination =
  Raw_controls.rpagination_get_page_count (Internal.widget_to_rid pagination)

let pagination_set_page pagination page =
  Raw_controls.rpagination_set_page (Internal.widget_to_rid pagination) (page)

let pagination_get_page pagination =
  Raw_controls.rpagination_get_page (Internal.widget_to_rid pagination)

let pagination_set_siblings pagination siblings =
  Raw_controls.rpagination_set_siblings (Internal.widget_to_rid pagination) (siblings)

let plot_set_title plot title =
  Raw_controls.rplot_set_title (Internal.widget_to_rid plot) (title)

let plot_get_title plot =
  Raw_controls.rplot_get_title (Internal.widget_to_rid plot)

let plot_add_series plot name =
  Raw_controls.rplot_add_series (Internal.widget_to_rid plot) (name)

let plot_remove_series plot series =
  Raw_controls.rplot_remove_series (Internal.widget_to_rid plot) (series)

let plot_clear plot =
  Raw_controls.rplot_clear (Internal.widget_to_rid plot)

let plot_get_series_count plot =
  Raw_controls.rplot_get_series_count (Internal.widget_to_rid plot)

let plot_set_series_name plot series name =
  Raw_controls.rplot_set_series_name (Internal.widget_to_rid plot) (series) (name)

let plot_get_series_name plot series =
  Raw_controls.rplot_get_series_name (Internal.widget_to_rid plot) (series)

let plot_add_point plot series ~x ~y =
  Raw_controls.rplot_add_point (Internal.widget_to_rid plot) (series) ~x:(x) ~y:(y)

let plot_clear_series_data plot series =
  Raw_controls.rplot_clear_series_data (Internal.widget_to_rid plot) (series)

let plot_get_point_count plot series =
  Raw_controls.rplot_get_point_count (Internal.widget_to_rid plot) (series)

let plot_get_point plot ~series ~index =
  Raw_controls.rplot_get_point (Internal.widget_to_rid plot) ~series:(series) ~index:(index)

let plot_set_series_max_points plot ~series ~max =
  Raw_controls.rplot_set_series_max_points (Internal.widget_to_rid plot) ~series:(series) ~max:(max)

let plot_set_series_color plot series ~r ~g ~b ~a =
  Raw_controls.rplot_set_series_color (Internal.widget_to_rid plot) (series) ~r:(r) ~g:(g) ~b:(b) ~a:(a)

let plot_set_series_line plot ~series ~line width =
  Raw_controls.rplot_set_series_line (Internal.widget_to_rid plot) ~series:(series) ~line:(Types.Plot_line.to_int line) (width)

let plot_set_series_marker plot ~series ~marker size =
  Raw_controls.rplot_set_series_marker (Internal.widget_to_rid plot) ~series:(series) ~marker:(Types.Plot_marker.to_int marker) (size)

let plot_set_series_marker_filled plot series filled =
  Raw_controls.rplot_set_series_marker_filled (Internal.widget_to_rid plot) (series) (filled)

let plot_set_series_step plot ~series ~step =
  Raw_controls.rplot_set_series_step (Internal.widget_to_rid plot) ~series:(series) ~step:(step)

let plot_set_series_fill plot series opacity =
  Raw_controls.rplot_set_series_fill (Internal.widget_to_rid plot) (series) (opacity)

let plot_set_series_axes plot ~series ~x_axis ~y_axis =
  Raw_controls.rplot_set_series_axes (Internal.widget_to_rid plot) ~series:(series) ~x_axis:(Types.Plot_axis.to_int x_axis) ~y_axis:(Types.Plot_axis.to_int y_axis)

let plot_set_series_visible plot series visible =
  Raw_controls.rplot_set_series_visible (Internal.widget_to_rid plot) (series) (visible)

let plot_is_series_visible plot series =
  Raw_controls.rplot_is_series_visible (Internal.widget_to_rid plot) (series)

let plot_set_axis_label plot axis label =
  Raw_controls.rplot_set_axis_label (Internal.widget_to_rid plot) (Types.Plot_axis.to_int axis) (label)

let plot_get_axis_label plot axis =
  Raw_controls.rplot_get_axis_label (Internal.widget_to_rid plot) (Types.Plot_axis.to_int axis)

let plot_set_axis_scale plot ~axis ~scale =
  Raw_controls.rplot_set_axis_scale (Internal.widget_to_rid plot) ~axis:(Types.Plot_axis.to_int axis) ~scale:(Types.Plot_scale.to_int scale)

let plot_get_axis_scale plot axis =
  let raw_value = Raw_controls.rplot_get_axis_scale (Internal.widget_to_rid plot) (Types.Plot_axis.to_int axis) in
  Types.Plot_scale.of_int raw_value

let plot_set_axis_linear_threshold plot axis threshold =
  Raw_controls.rplot_set_axis_linear_threshold (Internal.widget_to_rid plot) (Types.Plot_axis.to_int axis) (threshold)

let plot_set_axis_range plot axis ~min ~max =
  Raw_controls.rplot_set_axis_range (Internal.widget_to_rid plot) (Types.Plot_axis.to_int axis) ~min:(min) ~max:(max)

let plot_get_axis_range plot axis =
  Raw_controls.rplot_get_axis_range (Internal.widget_to_rid plot) (Types.Plot_axis.to_int axis)

let plot_set_axis_auto_fit plot axis auto_fit =
  Raw_controls.rplot_set_axis_auto_fit (Internal.widget_to_rid plot) (Types.Plot_axis.to_int axis) (auto_fit)

let plot_is_axis_auto_fit plot axis =
  Raw_controls.rplot_is_axis_auto_fit (Internal.widget_to_rid plot) (Types.Plot_axis.to_int axis)

let plot_set_axis_format plot axis format =
  Raw_controls.rplot_set_axis_format (Internal.widget_to_rid plot) (Types.Plot_axis.to_int axis) (format)

let plot_set_axis_visible plot ~axis ~visible =
  Raw_controls.rplot_set_axis_visible (Internal.widget_to_rid plot) ~axis:(Types.Plot_axis.to_int axis) ~visible:(visible)

let plot_set_axis_grid plot ~axis ~grid =
  Raw_controls.rplot_set_axis_grid (Internal.widget_to_rid plot) ~axis:(Types.Plot_axis.to_int axis) ~grid:(grid)

let plot_set_axis_inverted plot axis inverted =
  Raw_controls.rplot_set_axis_inverted (Internal.widget_to_rid plot) (Types.Plot_axis.to_int axis) (inverted)

let plot_set_axis_locked plot axis locked =
  Raw_controls.rplot_set_axis_locked (Internal.widget_to_rid plot) (Types.Plot_axis.to_int axis) (locked)

let plot_fit plot =
  Raw_controls.rplot_fit (Internal.widget_to_rid plot)

let plot_set_legend plot legend =
  Raw_controls.rplot_set_legend (Internal.widget_to_rid plot) (Types.Plot_legend.to_int legend)

let plot_set_crosshair plot crosshair =
  Raw_controls.rplot_set_crosshair (Internal.widget_to_rid plot) (crosshair)

let plot_set_mouse_text plot shown =
  Raw_controls.rplot_set_mouse_text (Internal.widget_to_rid plot) (shown)

let plot_set_tooltips plot shown =
  Raw_controls.rplot_set_tooltips (Internal.widget_to_rid plot) (shown)

let plot_get_mouse_position plot =
  Raw_controls.rplot_get_mouse_position (Internal.widget_to_rid plot)

let plot_data_to_point plot ~x ~y =
  Raw_controls.rplot_data_to_point (Internal.widget_to_rid plot) ~x:(x) ~y:(y)

let plot_point_to_data plot ~point_x ~point_y =
  Raw_controls.rplot_point_to_data (Internal.widget_to_rid plot) ~point_x:(point_x) ~point_y:(point_y)

let plot_add_drag_line plot axis value label =
  Raw_controls.rplot_add_drag_line (Internal.widget_to_rid plot) (Types.Plot_axis.to_int axis) (value) (label)

let plot_remove_drag_line plot line =
  Raw_controls.rplot_remove_drag_line (Internal.widget_to_rid plot) (line)

let plot_get_drag_line_count plot =
  Raw_controls.rplot_get_drag_line_count (Internal.widget_to_rid plot)

let plot_set_drag_line_value plot line value =
  Raw_controls.rplot_set_drag_line_value (Internal.widget_to_rid plot) (line) (value)

let plot_get_drag_line_value plot line =
  Raw_controls.rplot_get_drag_line_value (Internal.widget_to_rid plot) (line)

let plot_set_drag_line_color plot line ~r ~g ~b ~a =
  Raw_controls.rplot_set_drag_line_color (Internal.widget_to_rid plot) (line) ~r:(r) ~g:(g) ~b:(b) ~a:(a)

let chart_create kind =
  let rid = Raw_controls.rchart_create (Types.Chart_kind.to_int kind) in
  if Internal.is_valid_rid rid then
    Ok (Internal.widget_of_rid rid)
  else Error (Error.last_or "Rchart_create")

let chart_set_kind chart kind =
  Raw_controls.rchart_set_kind (Internal.widget_to_rid chart) (Types.Chart_kind.to_int kind)

let chart_get_kind chart =
  let raw_value = Raw_controls.rchart_get_kind (Internal.widget_to_rid chart) in
  Types.Chart_kind.of_int raw_value

let chart_set_title chart title =
  Raw_controls.rchart_set_title (Internal.widget_to_rid chart) (title)

let chart_get_title chart =
  Raw_controls.rchart_get_title (Internal.widget_to_rid chart)

let chart_set_format chart format =
  Raw_controls.rchart_set_format (Internal.widget_to_rid chart) (format)

let chart_set_color chart ~r ~g ~b ~a =
  Raw_controls.rchart_set_color (Internal.widget_to_rid chart) ~r:(r) ~g:(g) ~b:(b) ~a:(a)

let chart_set_legend chart shown =
  Raw_controls.rchart_set_legend (Internal.widget_to_rid chart) (shown)

let chart_clear chart =
  Raw_controls.rchart_clear (Internal.widget_to_rid chart)

let chart_get_hovered chart =
  Raw_controls.rchart_get_hovered (Internal.widget_to_rid chart)

let chart_add_slice chart label value =
  Raw_controls.rchart_add_slice (Internal.widget_to_rid chart) (label) (value)

let chart_remove_slice chart slice =
  Raw_controls.rchart_remove_slice (Internal.widget_to_rid chart) (slice)

let chart_get_slice_count chart =
  Raw_controls.rchart_get_slice_count (Internal.widget_to_rid chart)

let chart_set_slice_value chart slice value =
  Raw_controls.rchart_set_slice_value (Internal.widget_to_rid chart) (slice) (value)

let chart_get_slice_value chart slice =
  Raw_controls.rchart_get_slice_value (Internal.widget_to_rid chart) (slice)

let chart_set_slice_label chart slice label =
  Raw_controls.rchart_set_slice_label (Internal.widget_to_rid chart) (slice) (label)

let chart_get_slice_label chart slice =
  Raw_controls.rchart_get_slice_label (Internal.widget_to_rid chart) (slice)

let chart_set_slice_color chart slice ~r ~g ~b ~a =
  Raw_controls.rchart_set_slice_color (Internal.widget_to_rid chart) (slice) ~r:(r) ~g:(g) ~b:(b) ~a:(a)

let chart_get_total chart =
  Raw_controls.rchart_get_total (Internal.widget_to_rid chart)

let chart_set_selected chart slice =
  Raw_controls.rchart_set_selected (Internal.widget_to_rid chart) (slice)

let chart_get_selected chart =
  Raw_controls.rchart_get_selected (Internal.widget_to_rid chart)

let chart_set_hole chart ratio =
  Raw_controls.rchart_set_hole (Internal.widget_to_rid chart) (ratio)

let chart_set_center_text chart ~text ~caption =
  Raw_controls.rchart_set_center_text (Internal.widget_to_rid chart) ~text:(text) ~caption:(caption)

let chart_set_range chart ~min ~max =
  Raw_controls.rchart_set_range (Internal.widget_to_rid chart) ~min:(min) ~max:(max)

let chart_get_range chart =
  Raw_controls.rchart_get_range (Internal.widget_to_rid chart)

let chart_set_value chart value =
  Raw_controls.rchart_set_value (Internal.widget_to_rid chart) (value)

let chart_get_value chart =
  Raw_controls.rchart_get_value (Internal.widget_to_rid chart)

let chart_add_band chart ~from ~to_ ~r ~g ~b ~a =
  Raw_controls.rchart_add_band (Internal.widget_to_rid chart) ~from:(from) ~to_:(to_) ~r:(r) ~g:(g) ~b:(b) ~a:(a)

let chart_clear_bands chart =
  Raw_controls.rchart_clear_bands (Internal.widget_to_rid chart)

let chart_get_band_count chart =
  Raw_controls.rchart_get_band_count (Internal.widget_to_rid chart)

let chart_get_row_count chart =
  Raw_controls.rchart_get_row_count (Internal.widget_to_rid chart)

let chart_get_column_count chart =
  Raw_controls.rchart_get_column_count (Internal.widget_to_rid chart)

let chart_set_cell chart ~row ~column value =
  Raw_controls.rchart_set_cell (Internal.widget_to_rid chart) ~row:(row) ~column:(column) (value)

let chart_get_cell chart ~row ~column =
  Raw_controls.rchart_get_cell (Internal.widget_to_rid chart) ~row:(row) ~column:(column)

let chart_set_row_labels chart labels =
  Raw_controls.rchart_set_row_labels (Internal.widget_to_rid chart) (labels)

let chart_set_column_labels chart labels =
  Raw_controls.rchart_set_column_labels (Internal.widget_to_rid chart) (labels)

let chart_get_row_label chart row =
  Raw_controls.rchart_get_row_label (Internal.widget_to_rid chart) (row)

let chart_get_column_label chart column =
  Raw_controls.rchart_get_column_label (Internal.widget_to_rid chart) (column)

let chart_set_color_scale chart ~low_r ~low_g ~low_b ~low_a ~high_r ~high_g ~high_b ~high_a =
  Raw_controls.rchart_set_color_scale (Internal.widget_to_rid chart) ~low_r:(low_r) ~low_g:(low_g) ~low_b:(low_b) ~low_a:(low_a) ~high_r:(high_r) ~high_g:(high_g) ~high_b:(high_b) ~high_a:(high_a)

let chart_push_value chart value max_count =
  Raw_controls.rchart_push_value (Internal.widget_to_rid chart) (value) (max_count)

let chart_get_value_count chart =
  Raw_controls.rchart_get_value_count (Internal.widget_to_rid chart)

let chart_get_value_at chart index =
  Raw_controls.rchart_get_value_at (Internal.widget_to_rid chart) (index)

let chart_set_fill chart fill =
  Raw_controls.rchart_set_fill (Internal.widget_to_rid chart) (fill)

let chart_set_marker chart shown =
  Raw_controls.rchart_set_marker (Internal.widget_to_rid chart) (shown)

let pdf_is_available () =
  Raw_controls.rpdf_is_available ()

let pdf_view_load_file view path password =
  Raw_controls.rpdf_view_load_file (Internal.widget_to_rid view) (path) (password)

let pdf_view_load_memory view data password =
  Raw_controls.rpdf_view_load_memory (Internal.widget_to_rid view) (data) (password)

let pdf_view_close view =
  Raw_controls.rpdf_view_close (Internal.widget_to_rid view)

let pdf_view_get_status view =
  let raw_value = Raw_controls.rpdf_view_get_status (Internal.widget_to_rid view) in
  Types.Pdf_status.of_int raw_value

let pdf_view_get_page_count view =
  Raw_controls.rpdf_view_get_page_count (Internal.widget_to_rid view)

let pdf_view_get_page_size view page =
  Raw_controls.rpdf_view_get_page_size (Internal.widget_to_rid view) (page)

let pdf_view_set_page view page =
  Raw_controls.rpdf_view_set_page (Internal.widget_to_rid view) (page)

let pdf_view_get_page view =
  Raw_controls.rpdf_view_get_page (Internal.widget_to_rid view)

let pdf_view_set_zoom view zoom =
  Raw_controls.rpdf_view_set_zoom (Internal.widget_to_rid view) (zoom)

let pdf_view_get_zoom view =
  Raw_controls.rpdf_view_get_zoom (Internal.widget_to_rid view)

let pdf_view_set_fit view fit =
  Raw_controls.rpdf_view_set_fit (Internal.widget_to_rid view) (Types.Pdf_fit.to_int fit)

let pdf_view_get_fit view =
  let raw_value = Raw_controls.rpdf_view_get_fit (Internal.widget_to_rid view) in
  Types.Pdf_fit.of_int raw_value

let pdf_view_get_title view =
  Raw_controls.rpdf_view_get_title (Internal.widget_to_rid view)

let pdf_view_get_page_text view page =
  Raw_controls.rpdf_view_get_page_text (Internal.widget_to_rid view) (page)

let carousel_create () =
  let rid = Raw_controls.rcarousel_create () in
  if Internal.is_valid_rid rid then
    Ok (Internal.widget_of_rid rid)
  else Error (Error.last_or "Rcarousel_create")

let carousel_set_page carousel page animated =
  Raw_controls.rcarousel_set_page (Internal.widget_to_rid carousel) (page) (animated)

let carousel_get_page carousel =
  Raw_controls.rcarousel_get_page (Internal.widget_to_rid carousel)

let carousel_get_page_count carousel =
  Raw_controls.rcarousel_get_page_count (Internal.widget_to_rid carousel)

let carousel_next carousel =
  Raw_controls.rcarousel_next (Internal.widget_to_rid carousel)

let carousel_prev carousel =
  Raw_controls.rcarousel_prev (Internal.widget_to_rid carousel)

let carousel_set_loop carousel loop =
  Raw_controls.rcarousel_set_loop (Internal.widget_to_rid carousel) (loop)

let carousel_get_loop carousel =
  Raw_controls.rcarousel_get_loop (Internal.widget_to_rid carousel)

let carousel_set_autoplay carousel seconds =
  Raw_controls.rcarousel_set_autoplay (Internal.widget_to_rid carousel) (seconds)

let carousel_get_autoplay carousel =
  Raw_controls.rcarousel_get_autoplay (Internal.widget_to_rid carousel)

let carousel_set_indicators_visible carousel visible =
  Raw_controls.rcarousel_set_indicators_visible (Internal.widget_to_rid carousel) (visible)

let carousel_get_indicators_visible carousel =
  Raw_controls.rcarousel_get_indicators_visible (Internal.widget_to_rid carousel)

let carousel_set_arrows_visible carousel visible =
  Raw_controls.rcarousel_set_arrows_visible (Internal.widget_to_rid carousel) (visible)

let carousel_get_arrows_visible carousel =
  Raw_controls.rcarousel_get_arrows_visible (Internal.widget_to_rid carousel)

let carousel_set_orientation carousel orientation =
  Raw_controls.rcarousel_set_orientation (Internal.widget_to_rid carousel) (Types.Orientation.to_int orientation)

let carousel_get_orientation carousel =
  let raw_value = Raw_controls.rcarousel_get_orientation (Internal.widget_to_rid carousel) in
  Types.Orientation.of_int raw_value

let map_view_create () =
  let rid = Raw_controls.rmap_view_create () in
  if Internal.is_valid_rid rid then
    Ok (Internal.widget_of_rid rid)
  else Error (Error.last_or "Rmap_view_create")

let map_view_set_center map ~latitude ~longitude =
  Raw_controls.rmap_view_set_center (Internal.widget_to_rid map) ~latitude:(latitude) ~longitude:(longitude)

let map_view_get_center map =
  Raw_controls.rmap_view_get_center (Internal.widget_to_rid map)

let map_view_set_zoom map zoom =
  Raw_controls.rmap_view_set_zoom (Internal.widget_to_rid map) (zoom)

let map_view_get_zoom map =
  Raw_controls.rmap_view_get_zoom (Internal.widget_to_rid map)

let map_view_set_zoom_range map ~min_zoom ~max_zoom =
  Raw_controls.rmap_view_set_zoom_range (Internal.widget_to_rid map) ~min_zoom:(min_zoom) ~max_zoom:(max_zoom)

let map_view_get_zoom_range map =
  Raw_controls.rmap_view_get_zoom_range (Internal.widget_to_rid map)

let map_view_animate_to map ~latitude ~longitude ~zoom =
  Raw_controls.rmap_view_animate_to (Internal.widget_to_rid map) ~latitude:(latitude) ~longitude:(longitude) ~zoom:(zoom)

let map_view_screen_to_latlon map ~x ~y =
  Raw_controls.rmap_view_screen_to_latlon (Internal.widget_to_rid map) ~x:(x) ~y:(y)

let map_view_latlon_to_screen map ~latitude ~longitude =
  Raw_controls.rmap_view_latlon_to_screen (Internal.widget_to_rid map) ~latitude:(latitude) ~longitude:(longitude)

let map_view_set_tile_data map ~z ~x ~y data =
  Raw_controls.rmap_view_set_tile_data (Internal.widget_to_rid map) ~z:(z) ~x:(x) ~y:(y) (data)

let map_view_set_tile_failed map ~z ~x ~y =
  Raw_controls.rmap_view_set_tile_failed (Internal.widget_to_rid map) ~z:(z) ~x:(x) ~y:(y)

let map_view_set_tile_path map path_template =
  Raw_controls.rmap_view_set_tile_path (Internal.widget_to_rid map) (path_template)

let map_view_get_tile_path map =
  Raw_controls.rmap_view_get_tile_path (Internal.widget_to_rid map)

let map_view_set_tile_size map size =
  Raw_controls.rmap_view_set_tile_size (Internal.widget_to_rid map) (size)

let map_view_get_tile_size map =
  Raw_controls.rmap_view_get_tile_size (Internal.widget_to_rid map)

let map_view_clear_tiles map =
  Raw_controls.rmap_view_clear_tiles (Internal.widget_to_rid map)

let map_view_get_tile_state map ~z ~x ~y =
  let raw_value = Raw_controls.rmap_view_get_tile_state (Internal.widget_to_rid map) ~z:(z) ~x:(x) ~y:(y) in
  Types.Map_tile_state.of_int raw_value

let map_view_add_marker map ~latitude ~longitude label =
  Raw_controls.rmap_view_add_marker (Internal.widget_to_rid map) ~latitude:(latitude) ~longitude:(longitude) (label)

let map_view_remove_marker map marker =
  Raw_controls.rmap_view_remove_marker (Internal.widget_to_rid map) (marker)

let map_view_clear_markers map =
  Raw_controls.rmap_view_clear_markers (Internal.widget_to_rid map)

let map_view_get_marker_count map =
  Raw_controls.rmap_view_get_marker_count (Internal.widget_to_rid map)

let map_view_set_marker_position map marker ~latitude ~longitude =
  Raw_controls.rmap_view_set_marker_position (Internal.widget_to_rid map) (marker) ~latitude:(latitude) ~longitude:(longitude)

let map_view_set_marker_label map marker label =
  Raw_controls.rmap_view_set_marker_label (Internal.widget_to_rid map) (marker) (label)

let map_view_set_marker_color map marker ~r ~g ~b ~a =
  Raw_controls.rmap_view_set_marker_color (Internal.widget_to_rid map) (marker) ~r:(r) ~g:(g) ~b:(b) ~a:(a)

let map_view_set_attribution map text =
  Raw_controls.rmap_view_set_attribution (Internal.widget_to_rid map) (text)

let map_view_get_attribution map =
  Raw_controls.rmap_view_get_attribution (Internal.widget_to_rid map)

let system_web_view_is_supported () =
  Raw_controls.rsystem_web_view_is_supported ()

let system_web_view_create () =
  let rid = Raw_controls.rsystem_web_view_create () in
  if Internal.is_valid_rid rid then
    Ok (Internal.widget_of_rid rid)
  else Error (Error.last_or "Rsystem_web_view_create")

let system_web_view_load_url view url =
  Raw_controls.rsystem_web_view_load_url (Internal.widget_to_rid view) (url)

let system_web_view_load_file view path =
  Raw_controls.rsystem_web_view_load_file (Internal.widget_to_rid view) (path)

let system_web_view_load_html view html base_url =
  Raw_controls.rsystem_web_view_load_html (Internal.widget_to_rid view) (html) (base_url)

let system_web_view_reload view =
  Raw_controls.rsystem_web_view_reload (Internal.widget_to_rid view)

let system_web_view_stop view =
  Raw_controls.rsystem_web_view_stop (Internal.widget_to_rid view)

let system_web_view_go_back view =
  Raw_controls.rsystem_web_view_go_back (Internal.widget_to_rid view)

let system_web_view_go_forward view =
  Raw_controls.rsystem_web_view_go_forward (Internal.widget_to_rid view)

let system_web_view_can_go_back view =
  Raw_controls.rsystem_web_view_can_go_back (Internal.widget_to_rid view)

let system_web_view_can_go_forward view =
  Raw_controls.rsystem_web_view_can_go_forward (Internal.widget_to_rid view)

let system_web_view_get_url view =
  Raw_controls.rsystem_web_view_get_url (Internal.widget_to_rid view)

let system_web_view_get_title view =
  Raw_controls.rsystem_web_view_get_title (Internal.widget_to_rid view)

let system_web_view_is_loading view =
  Raw_controls.rsystem_web_view_is_loading (Internal.widget_to_rid view)

let system_web_view_get_error view =
  Raw_controls.rsystem_web_view_get_error (Internal.widget_to_rid view)

let pdf_document_create () =
  let rid = Raw_controls.rpdf_document_create () in
  if Internal.is_valid_rid rid then
    Ok (Internal.widget_of_rid rid)
  else Error (Error.last_or "Rpdf_document_create")

let pdf_document_delete document =
  Raw_controls.rpdf_document_delete (Internal.resource_to_rid document)

let pdf_document_set_title document title =
  Raw_controls.rpdf_document_set_title (Internal.resource_to_rid document) (title)

let pdf_document_set_author document author =
  Raw_controls.rpdf_document_set_author (Internal.resource_to_rid document) (author)

let pdf_document_set_subject document subject =
  Raw_controls.rpdf_document_set_subject (Internal.resource_to_rid document) (subject)

let pdf_document_add_page document ~width ~height =
  Raw_controls.rpdf_document_add_page (Internal.resource_to_rid document) ~width:(width) ~height:(height)

let pdf_document_get_page_count document =
  Raw_controls.rpdf_document_get_page_count (Internal.resource_to_rid document)

let pdf_document_set_fill_color document ~r ~g ~b ~a =
  Raw_controls.rpdf_document_set_fill_color (Internal.resource_to_rid document) ~r:(r) ~g:(g) ~b:(b) ~a:(a)

let pdf_document_set_stroke_color document ~r ~g ~b ~a =
  Raw_controls.rpdf_document_set_stroke_color (Internal.resource_to_rid document) ~r:(r) ~g:(g) ~b:(b) ~a:(a)

let pdf_document_set_line_width document width =
  Raw_controls.rpdf_document_set_line_width (Internal.resource_to_rid document) (width)

let pdf_document_draw_rect document ~x ~y ~width ~height ~radius paint =
  Raw_controls.rpdf_document_draw_rect (Internal.resource_to_rid document) ~x:(x) ~y:(y) ~width:(width) ~height:(height) ~radius:(radius) (Types.Pdf_paint.to_int paint)

let pdf_document_draw_ellipse document ~x ~y ~width ~height paint =
  Raw_controls.rpdf_document_draw_ellipse (Internal.resource_to_rid document) ~x:(x) ~y:(y) ~width:(width) ~height:(height) (Types.Pdf_paint.to_int paint)

let pdf_document_draw_line document ~x1 ~y1 ~x2 ~y2 =
  Raw_controls.rpdf_document_draw_line (Internal.resource_to_rid document) ~x1:(x1) ~y1:(y1) ~x2:(x2) ~y2:(y2)

let pdf_document_add_font document data =
  Raw_controls.rpdf_document_add_font (Internal.resource_to_rid document) (data)

let pdf_document_add_font_from_file document path =
  Raw_controls.rpdf_document_add_font_from_file (Internal.resource_to_rid document) (path)

let pdf_document_set_font document font size style =
  Raw_controls.rpdf_document_set_font (Internal.resource_to_rid document) (font) (size) (Types.Pdf_text_style.to_int style)

let pdf_document_get_line_height document =
  Raw_controls.rpdf_document_get_line_height (Internal.resource_to_rid document)

let pdf_document_measure_text document text =
  Raw_controls.rpdf_document_measure_text (Internal.resource_to_rid document) (text)

let pdf_document_draw_text document ~x ~y text =
  Raw_controls.rpdf_document_draw_text (Internal.resource_to_rid document) ~x:(x) ~y:(y) (text)

let pdf_document_draw_paragraph document ~x ~y ~width text align =
  Raw_controls.rpdf_document_draw_paragraph (Internal.resource_to_rid document) ~x:(x) ~y:(y) ~width:(width) (text) (Types.Rh_align.to_int align)

let pdf_document_draw_window ~document ~window ~x ~y ~width ~height =
  Raw_controls.rpdf_document_draw_window ~document:(Internal.resource_to_rid document) ~window:(Internal.window_to_rid window) ~x:(x) ~y:(y) ~width:(width) ~height:(height)

let pdf_document_save document path =
  Raw_controls.rpdf_document_save (Internal.resource_to_rid document) (path)
