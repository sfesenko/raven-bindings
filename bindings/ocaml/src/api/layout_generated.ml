(* Generated from the C headers by tools/bindgen (Raven 0.3): do not edit. *)


let panel_set_spacing panel spacing =
  if not ((Internal.is_valid_widget panel)) then ()
  else
    Raw_layout.rpanel_set_spacing (Internal.widget_raw_rid panel) (spacing)

let panel_get_spacing panel =
  if not ((Internal.is_valid_widget panel)) then 0.0
  else
    Raw_layout.rpanel_get_spacing (Internal.widget_raw_rid panel)

let grid_set_column_fill grid column coefficient =
  if not ((Internal.is_valid_widget grid)) then ()
  else
    Raw_layout.rgrid_set_column_fill (Internal.widget_raw_rid grid) (column) (coefficient)

let grid_set_row_fill grid row coefficient =
  if not ((Internal.is_valid_widget grid)) then ()
  else
    Raw_layout.rgrid_set_row_fill (Internal.widget_raw_rid grid) (row) (coefficient)

let uniform_grid_set_columns grid columns =
  if not ((Internal.is_valid_widget grid)) then ()
  else
    Raw_layout.runiform_grid_set_columns (Internal.widget_raw_rid grid) (columns)

let uniform_grid_set_min_cell_size grid ~width ~height =
  if not ((Internal.is_valid_widget grid)) then ()
  else
    Raw_layout.runiform_grid_set_min_cell_size (Internal.widget_raw_rid grid) ~width:(width) ~height:(height)

let border_set_padding border ~left ~top ~right ~bottom =
  if not ((Internal.is_valid_widget border)) then ()
  else
    Raw_layout.rborder_set_padding (Internal.widget_raw_rid border) ~left:(left) ~top:(top) ~right:(right) ~bottom:(bottom)

let border_set_background border ~r ~g ~b ~a =
  if not ((Internal.is_valid_widget border)) then ()
  else
    Raw_layout.rborder_set_background (Internal.widget_raw_rid border) ~r:(r) ~g:(g) ~b:(b) ~a:(a)

let border_set_outline border ~width ~r ~g ~b ~a =
  if not ((Internal.is_valid_widget border)) then ()
  else
    Raw_layout.rborder_set_outline (Internal.widget_raw_rid border) ~width:(width) ~r:(r) ~g:(g) ~b:(b) ~a:(a)

let border_set_corner_radius border ~top_left ~top_right ~bottom_right ~bottom_left =
  if not ((Internal.is_valid_widget border)) then ()
  else
    Raw_layout.rborder_set_corner_radius (Internal.widget_raw_rid border) ~top_left:(top_left) ~top_right:(top_right) ~bottom_right:(bottom_right) ~bottom_left:(bottom_left)

let border_set_shadow border ~blur ~offset_x ~offset_y =
  if not ((Internal.is_valid_widget border)) then ()
  else
    Raw_layout.rborder_set_shadow (Internal.widget_raw_rid border) ~blur:(blur) ~offset_x:(offset_x) ~offset_y:(offset_y)

let border_set_material border material =
  if not ((Internal.is_valid_widget border)) then ()
  else
    Raw_layout.rborder_set_material (Internal.widget_raw_rid border) (Types.Material.to_int material)

let size_box_set_aspect_ratio size_box ratio =
  if not ((Internal.is_valid_widget size_box)) then ()
  else
    Raw_layout.rsize_box_set_aspect_ratio (Internal.widget_raw_rid size_box) (ratio)

let spacer_set_size spacer ~width ~height =
  if not ((Internal.is_valid_widget spacer)) then ()
  else
    Raw_layout.rspacer_set_size (Internal.widget_raw_rid spacer) ~width:(width) ~height:(height)

let scroll_box_set_orientation scroll_box orientation =
  if not ((Internal.is_valid_widget scroll_box)) then ()
  else
    Raw_layout.rscroll_box_set_orientation (Internal.widget_raw_rid scroll_box) (Types.Orientation.to_int orientation)

let scroll_box_set_scroll_both scroll_box enabled =
  if not ((Internal.is_valid_widget scroll_box)) then ()
  else
    Raw_layout.rscroll_box_set_scroll_both (Internal.widget_raw_rid scroll_box) (enabled)

let scroll_box_set_offset scroll_box ~x ~y =
  if not ((Internal.is_valid_widget scroll_box)) then ()
  else
    Raw_layout.rscroll_box_set_offset (Internal.widget_raw_rid scroll_box) ~x:(x) ~y:(y)

let scroll_box_get_offset scroll_box =
  if not ((Internal.is_valid_widget scroll_box)) then (0.0, 0.0)
  else
    Raw_layout.rscroll_box_get_offset (Internal.widget_raw_rid scroll_box)

let scroll_box_scroll_to_end scroll_box =
  if not ((Internal.is_valid_widget scroll_box)) then ()
  else
    Raw_layout.rscroll_box_scroll_to_end (Internal.widget_raw_rid scroll_box)

let widget_scroll_into_view widget =
  if not ((Internal.is_valid_widget widget)) then ()
  else
    Raw_layout.rwidget_scroll_into_view (Internal.widget_raw_rid widget)

let splitter_set_orientation splitter orientation =
  if not ((Internal.is_valid_widget splitter)) then ()
  else
    Raw_layout.rsplitter_set_orientation (Internal.widget_raw_rid splitter) (Types.Orientation.to_int orientation)

let splitter_set_min_pane_size splitter size =
  if not ((Internal.is_valid_widget splitter)) then ()
  else
    Raw_layout.rsplitter_set_min_pane_size (Internal.widget_raw_rid splitter) (size)

let background_blur_create () =
  let rid = Raw_layout.rbackground_blur_create () in
  if Internal.is_valid_rid rid then
    Ok (Internal.widget_of_rid rid)
  else Error (Error.last_or "Rbackground_blur_create")

let background_blur_set_style blur style =
  if not ((Internal.is_valid_widget blur)) then ()
  else
    Raw_layout.rbackground_blur_set_style (Internal.widget_raw_rid blur) (Types.Blur_style.to_int style)

let background_blur_get_style blur =
  if not ((Internal.is_valid_widget blur)) then Types.Blur_style.of_int 0
  else
    let raw_value = Raw_layout.rbackground_blur_get_style (Internal.widget_raw_rid blur) in
    Types.Blur_style.of_int raw_value

let background_blur_set_radius blur radius =
  if not ((Internal.is_valid_widget blur)) then ()
  else
    Raw_layout.rbackground_blur_set_radius (Internal.widget_raw_rid blur) (radius)

let background_blur_get_radius blur =
  if not ((Internal.is_valid_widget blur)) then 0.0
  else
    Raw_layout.rbackground_blur_get_radius (Internal.widget_raw_rid blur)

let background_blur_set_tint blur ~r ~g ~b ~a =
  if not ((Internal.is_valid_widget blur)) then ()
  else
    Raw_layout.rbackground_blur_set_tint (Internal.widget_raw_rid blur) ~r:(r) ~g:(g) ~b:(b) ~a:(a)

let background_blur_clear_tint blur =
  if not ((Internal.is_valid_widget blur)) then ()
  else
    Raw_layout.rbackground_blur_clear_tint (Internal.widget_raw_rid blur)

let background_blur_set_saturation blur saturation =
  if not ((Internal.is_valid_widget blur)) then ()
  else
    Raw_layout.rbackground_blur_set_saturation (Internal.widget_raw_rid blur) (saturation)

let background_blur_set_grain blur grain =
  if not ((Internal.is_valid_widget blur)) then ()
  else
    Raw_layout.rbackground_blur_set_grain (Internal.widget_raw_rid blur) (grain)

let background_blur_set_corner_radius blur ~top_left ~top_right ~bottom_right ~bottom_left =
  if not ((Internal.is_valid_widget blur)) then ()
  else
    Raw_layout.rbackground_blur_set_corner_radius (Internal.widget_raw_rid blur) ~top_left:(top_left) ~top_right:(top_right) ~bottom_right:(bottom_right) ~bottom_left:(bottom_left)

let background_blur_set_padding blur ~left ~top ~right ~bottom =
  if not ((Internal.is_valid_widget blur)) then ()
  else
    Raw_layout.rbackground_blur_set_padding (Internal.widget_raw_rid blur) ~left:(left) ~top:(top) ~right:(right) ~bottom:(bottom)

let background_blur_set_shadow blur shadow_blur =
  if not ((Internal.is_valid_widget blur)) then ()
  else
    Raw_layout.rbackground_blur_set_shadow (Internal.widget_raw_rid blur) (shadow_blur)

let switcher_set_index switcher index =
  if not ((Internal.is_valid_widget switcher)) then ()
  else
    Raw_layout.rswitcher_set_index (Internal.widget_raw_rid switcher) (index)

let switcher_get_index switcher =
  if not ((Internal.is_valid_widget switcher)) then 0
  else
    Raw_layout.rswitcher_get_index (Internal.widget_raw_rid switcher)

let tab_view_add_tab tab_view title content =
  if not ((Internal.is_valid_widget tab_view) && (Internal.is_valid_widget content)) then 0
  else
    Raw_layout.rtab_view_add_tab (Internal.widget_raw_rid tab_view) (title) (Internal.widget_raw_rid content)

let tab_view_set_active tab_view index =
  if not ((Internal.is_valid_widget tab_view)) then ()
  else
    Raw_layout.rtab_view_set_active (Internal.widget_raw_rid tab_view) (index)

let tab_view_get_active tab_view =
  if not ((Internal.is_valid_widget tab_view)) then 0
  else
    Raw_layout.rtab_view_get_active (Internal.widget_raw_rid tab_view)

let tab_view_set_documents tab_view documents =
  if not ((Internal.is_valid_widget tab_view)) then ()
  else
    Raw_layout.rtab_view_set_documents (Internal.widget_raw_rid tab_view) (documents)

let tab_view_get_tab_count tab_view =
  if not ((Internal.is_valid_widget tab_view)) then 0
  else
    Raw_layout.rtab_view_get_tab_count (Internal.widget_raw_rid tab_view)

let tab_view_get_tab tab_view index =
  if not ((Internal.is_valid_widget tab_view)) then None
  else
    let rid = Raw_layout.rtab_view_get_tab (Internal.widget_raw_rid tab_view) (index) in
    if Internal.is_valid_rid rid then
      Some (Internal.widget_of_rid rid)
    else None

let tab_view_find_tab ~tab_view ~content =
  if not ((Internal.is_valid_widget tab_view) && (Internal.is_valid_widget content)) then 0
  else
    Raw_layout.rtab_view_find_tab ~tab_view:(Internal.widget_raw_rid tab_view) ~content:(Internal.widget_raw_rid content)

let tab_view_set_tab_title ~tab_view ~content title =
  if not ((Internal.is_valid_widget tab_view) && (Internal.is_valid_widget content)) then ()
  else
    Raw_layout.rtab_view_set_tab_title ~tab_view:(Internal.widget_raw_rid tab_view) ~content:(Internal.widget_raw_rid content) (title)

let tab_view_set_tab_icon ~tab_view ~content ~texture ~u0 ~v0 ~u1 ~v1 tint =
  if not ((Internal.is_valid_widget tab_view) && (Internal.is_valid_widget content) && ((match texture with None -> true | Some value -> Internal.is_valid_texture value))) then ()
  else
    Raw_layout.rtab_view_set_tab_icon ~tab_view:(Internal.widget_raw_rid tab_view) ~content:(Internal.widget_raw_rid content) ~texture:((match texture with None -> Raven_common.Types.r_invalid_id | Some value -> Internal.texture_raw_rid value)) ~u0:(u0) ~v0:(v0) ~u1:(u1) ~v1:(v1) (tint)

let tab_view_set_tab_closable ~tab_view ~content closable =
  if not ((Internal.is_valid_widget tab_view) && (Internal.is_valid_widget content)) then ()
  else
    Raw_layout.rtab_view_set_tab_closable ~tab_view:(Internal.widget_raw_rid tab_view) ~content:(Internal.widget_raw_rid content) (closable)

let tab_view_show_tab ~tab_view ~content =
  if not ((Internal.is_valid_widget tab_view) && (Internal.is_valid_widget content)) then ()
  else
    Raw_layout.rtab_view_show_tab ~tab_view:(Internal.widget_raw_rid tab_view) ~content:(Internal.widget_raw_rid content)

let expander_set_title expander title =
  if not ((Internal.is_valid_widget expander)) then ()
  else
    Raw_layout.rexpander_set_title (Internal.widget_raw_rid expander) (title)

let expander_get_title expander =
  if not ((Internal.is_valid_widget expander)) then ""
  else
    Raw_layout.rexpander_get_title (Internal.widget_raw_rid expander)

let expander_set_expanded expander expanded =
  if not ((Internal.is_valid_widget expander)) then ()
  else
    Raw_layout.rexpander_set_expanded (Internal.widget_raw_rid expander) (expanded)

let expander_is_expanded expander =
  if not ((Internal.is_valid_widget expander)) then false
  else
    Raw_layout.rexpander_is_expanded (Internal.widget_raw_rid expander)

let set_layout_direction direction =
  Raw_layout.rset_layout_direction (Types.Direction.to_int direction)

let get_layout_direction () =
  let raw_value = Raw_layout.rget_layout_direction () in
  Types.Direction.of_int raw_value

let widget_set_direction widget direction =
  if not ((Internal.is_valid_widget widget)) then ()
  else
    Raw_layout.rwidget_set_direction (Internal.widget_raw_rid widget) (Types.Direction.to_int direction)

let widget_get_direction widget =
  if not ((Internal.is_valid_widget widget)) then Types.Direction.of_int 0
  else
    let raw_value = Raw_layout.rwidget_get_direction (Internal.widget_raw_rid widget) in
    Types.Direction.of_int raw_value
