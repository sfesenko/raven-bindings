(* Generated from the C headers by tools/bindgen (Raven 0.3): do not edit. *)


let panel_set_spacing panel spacing =
  Raw_layout.rpanel_set_spacing (Internal.widget_to_rid panel) (spacing)

let panel_get_spacing panel =
  Raw_layout.rpanel_get_spacing (Internal.widget_to_rid panel)

let grid_set_column_fill grid column coefficient =
  Raw_layout.rgrid_set_column_fill (Internal.widget_to_rid grid) (column) (coefficient)

let grid_set_row_fill grid row coefficient =
  Raw_layout.rgrid_set_row_fill (Internal.widget_to_rid grid) (row) (coefficient)

let uniform_grid_set_columns grid columns =
  Raw_layout.runiform_grid_set_columns (Internal.widget_to_rid grid) (columns)

let uniform_grid_set_min_cell_size grid ~width ~height =
  Raw_layout.runiform_grid_set_min_cell_size (Internal.widget_to_rid grid) ~width:(width) ~height:(height)

let border_set_padding border ~left ~top ~right ~bottom =
  Raw_layout.rborder_set_padding (Internal.widget_to_rid border) ~left:(left) ~top:(top) ~right:(right) ~bottom:(bottom)

let border_set_background border ~r ~g ~b ~a =
  Raw_layout.rborder_set_background (Internal.widget_to_rid border) ~r:(r) ~g:(g) ~b:(b) ~a:(a)

let border_set_outline border ~width ~r ~g ~b ~a =
  Raw_layout.rborder_set_outline (Internal.widget_to_rid border) ~width:(width) ~r:(r) ~g:(g) ~b:(b) ~a:(a)

let border_set_corner_radius border ~top_left ~top_right ~bottom_right ~bottom_left =
  Raw_layout.rborder_set_corner_radius (Internal.widget_to_rid border) ~top_left:(top_left) ~top_right:(top_right) ~bottom_right:(bottom_right) ~bottom_left:(bottom_left)

let border_set_shadow border ~blur ~offset_x ~offset_y =
  Raw_layout.rborder_set_shadow (Internal.widget_to_rid border) ~blur:(blur) ~offset_x:(offset_x) ~offset_y:(offset_y)

let border_set_material border material =
  Raw_layout.rborder_set_material (Internal.widget_to_rid border) (Types.Material.to_int material)

let size_box_set_aspect_ratio size_box ratio =
  Raw_layout.rsize_box_set_aspect_ratio (Internal.widget_to_rid size_box) (ratio)

let spacer_set_size spacer ~width ~height =
  Raw_layout.rspacer_set_size (Internal.widget_to_rid spacer) ~width:(width) ~height:(height)

let scroll_box_set_orientation scroll_box orientation =
  Raw_layout.rscroll_box_set_orientation (Internal.widget_to_rid scroll_box) (Types.Orientation.to_int orientation)

let scroll_box_set_scroll_both scroll_box enabled =
  Raw_layout.rscroll_box_set_scroll_both (Internal.widget_to_rid scroll_box) (enabled)

let scroll_box_set_offset scroll_box ~x ~y =
  Raw_layout.rscroll_box_set_offset (Internal.widget_to_rid scroll_box) ~x:(x) ~y:(y)

let scroll_box_get_offset scroll_box =
  Raw_layout.rscroll_box_get_offset (Internal.widget_to_rid scroll_box)

let scroll_box_scroll_to_end scroll_box =
  Raw_layout.rscroll_box_scroll_to_end (Internal.widget_to_rid scroll_box)

let widget_scroll_into_view widget =
  Raw_layout.rwidget_scroll_into_view (Internal.widget_to_rid widget)

let splitter_set_orientation splitter orientation =
  Raw_layout.rsplitter_set_orientation (Internal.widget_to_rid splitter) (Types.Orientation.to_int orientation)

let splitter_set_min_pane_size splitter size =
  Raw_layout.rsplitter_set_min_pane_size (Internal.widget_to_rid splitter) (size)

let background_blur_create () =
  let rid = Raw_layout.rbackground_blur_create () in
  if Internal.is_valid_rid rid then
    Ok (Internal.widget_of_rid rid)
  else Error (Error.last_or "Rbackground_blur_create")

let background_blur_set_style blur style =
  Raw_layout.rbackground_blur_set_style (Internal.widget_to_rid blur) (Types.Blur_style.to_int style)

let background_blur_get_style blur =
  let raw_value = Raw_layout.rbackground_blur_get_style (Internal.widget_to_rid blur) in
  Types.Blur_style.of_int raw_value

let background_blur_set_radius blur radius =
  Raw_layout.rbackground_blur_set_radius (Internal.widget_to_rid blur) (radius)

let background_blur_get_radius blur =
  Raw_layout.rbackground_blur_get_radius (Internal.widget_to_rid blur)

let background_blur_set_tint blur ~r ~g ~b ~a =
  Raw_layout.rbackground_blur_set_tint (Internal.widget_to_rid blur) ~r:(r) ~g:(g) ~b:(b) ~a:(a)

let background_blur_clear_tint blur =
  Raw_layout.rbackground_blur_clear_tint (Internal.widget_to_rid blur)

let background_blur_set_saturation blur saturation =
  Raw_layout.rbackground_blur_set_saturation (Internal.widget_to_rid blur) (saturation)

let background_blur_set_grain blur grain =
  Raw_layout.rbackground_blur_set_grain (Internal.widget_to_rid blur) (grain)

let background_blur_set_corner_radius blur ~top_left ~top_right ~bottom_right ~bottom_left =
  Raw_layout.rbackground_blur_set_corner_radius (Internal.widget_to_rid blur) ~top_left:(top_left) ~top_right:(top_right) ~bottom_right:(bottom_right) ~bottom_left:(bottom_left)

let background_blur_set_padding blur ~left ~top ~right ~bottom =
  Raw_layout.rbackground_blur_set_padding (Internal.widget_to_rid blur) ~left:(left) ~top:(top) ~right:(right) ~bottom:(bottom)

let background_blur_set_shadow blur shadow_blur =
  Raw_layout.rbackground_blur_set_shadow (Internal.widget_to_rid blur) (shadow_blur)

let switcher_set_index switcher index =
  Raw_layout.rswitcher_set_index (Internal.widget_to_rid switcher) (index)

let switcher_get_index switcher =
  Raw_layout.rswitcher_get_index (Internal.widget_to_rid switcher)

let tab_view_add_tab tab_view title content =
  Raw_layout.rtab_view_add_tab (Internal.widget_to_rid tab_view) (title) (Internal.widget_to_rid content)

let tab_view_set_active tab_view index =
  Raw_layout.rtab_view_set_active (Internal.widget_to_rid tab_view) (index)

let tab_view_get_active tab_view =
  Raw_layout.rtab_view_get_active (Internal.widget_to_rid tab_view)

let tab_view_set_documents tab_view documents =
  Raw_layout.rtab_view_set_documents (Internal.widget_to_rid tab_view) (documents)

let tab_view_get_tab_count tab_view =
  Raw_layout.rtab_view_get_tab_count (Internal.widget_to_rid tab_view)

let tab_view_get_tab tab_view index =
  let rid = Raw_layout.rtab_view_get_tab (Internal.widget_to_rid tab_view) (index) in
  if Internal.is_valid_rid rid then
    Some (Internal.widget_of_rid rid)
  else None

let tab_view_find_tab ~tab_view ~content =
  Raw_layout.rtab_view_find_tab ~tab_view:(Internal.widget_to_rid tab_view) ~content:(Internal.widget_to_rid content)

let tab_view_set_tab_title ~tab_view ~content title =
  Raw_layout.rtab_view_set_tab_title ~tab_view:(Internal.widget_to_rid tab_view) ~content:(Internal.widget_to_rid content) (title)

let tab_view_set_tab_icon ~tab_view ~content ~texture ~u0 ~v0 ~u1 ~v1 tint =
  Raw_layout.rtab_view_set_tab_icon ~tab_view:(Internal.widget_to_rid tab_view) ~content:(Internal.widget_to_rid content) ~texture:((match texture with None -> Raven_common.Types.r_invalid_id | Some value -> Internal.resource_to_rid value)) ~u0:(u0) ~v0:(v0) ~u1:(u1) ~v1:(v1) (tint)

let tab_view_set_tab_closable ~tab_view ~content closable =
  Raw_layout.rtab_view_set_tab_closable ~tab_view:(Internal.widget_to_rid tab_view) ~content:(Internal.widget_to_rid content) (closable)

let tab_view_show_tab ~tab_view ~content =
  Raw_layout.rtab_view_show_tab ~tab_view:(Internal.widget_to_rid tab_view) ~content:(Internal.widget_to_rid content)

let expander_set_title expander title =
  Raw_layout.rexpander_set_title (Internal.widget_to_rid expander) (title)

let expander_get_title expander =
  Raw_layout.rexpander_get_title (Internal.widget_to_rid expander)

let expander_set_expanded expander expanded =
  Raw_layout.rexpander_set_expanded (Internal.widget_to_rid expander) (expanded)

let expander_is_expanded expander =
  Raw_layout.rexpander_is_expanded (Internal.widget_to_rid expander)

let set_layout_direction direction =
  Raw_layout.rset_layout_direction (Types.Direction.to_int direction)

let get_layout_direction () =
  let raw_value = Raw_layout.rget_layout_direction () in
  Types.Direction.of_int raw_value

let widget_set_direction widget direction =
  Raw_layout.rwidget_set_direction (Internal.widget_to_rid widget) (Types.Direction.to_int direction)

let widget_get_direction widget =
  let raw_value = Raw_layout.rwidget_get_direction (Internal.widget_to_rid widget) in
  Types.Direction.of_int raw_value
