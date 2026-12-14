(* Generated from the C headers by tools/bindgen (Raven 0.3): do not edit. *)


let create type_ =
  let rid = Raw_widget.rwidget_create (Types.Widget_type.to_int type_) in
  if Internal.is_valid_rid rid then
    Ok (Internal.widget_of_rid rid)
  else Error (Error.last_or "Rwidget_create")

let destroy widget =
  Raw_widget.rwidget_destroy (Internal.widget_to_rid widget)

let is_valid widget =
  Raw_widget.rwidget_is_valid (Internal.widget_to_rid widget)

let get_type widget =
  let raw_value = Raw_widget.rwidget_get_type (Internal.widget_to_rid widget) in
  Types.Widget_type.of_int raw_value

let add_child ~parent ~child =
  let rid = Raw_widget.rwidget_add_child ~parent:(Internal.widget_to_rid parent) ~child:(Internal.widget_to_rid child) in
  if Internal.is_valid_rid rid then
    Ok (Internal.widget_of_rid rid)
  else Error (Error.last_or "Rwidget_add_child")

let insert_child ~parent ~child index =
  let rid = Raw_widget.rwidget_insert_child ~parent:(Internal.widget_to_rid parent) ~child:(Internal.widget_to_rid child) (index) in
  if Internal.is_valid_rid rid then
    Ok (Internal.widget_of_rid rid)
  else Error (Error.last_or "Rwidget_insert_child")

let remove_child ~parent ~child =
  Raw_widget.rwidget_remove_child ~parent:(Internal.widget_to_rid parent) ~child:(Internal.widget_to_rid child)

let clear_children parent =
  Raw_widget.rwidget_clear_children (Internal.widget_to_rid parent)

let get_parent widget =
  let rid = Raw_widget.rwidget_get_parent (Internal.widget_to_rid widget) in
  if Internal.is_valid_rid rid then
    Some (Internal.widget_of_rid rid)
  else None

let get_child_count widget =
  Raw_widget.rwidget_get_child_count (Internal.widget_to_rid widget)

let get_child widget index =
  let rid = Raw_widget.rwidget_get_child (Internal.widget_to_rid widget) (index) in
  if Internal.is_valid_rid rid then
    Some (Internal.widget_of_rid rid)
  else None

let get_window widget =
  let rid = Raw_widget.rwidget_get_window (Internal.widget_to_rid widget) in
  if Internal.is_valid_rid rid then
    Some (Internal.window_of_rid rid)
  else None

let set_name widget name =
  Raw_widget.rwidget_set_name (Internal.widget_to_rid widget) (name)

let get_name widget =
  Raw_widget.rwidget_get_name (Internal.widget_to_rid widget)

let find scope name =
  let rid = Raw_widget.rwidget_find (Internal.target_to_rid scope) (name) in
  if Internal.is_valid_rid rid then
    Some (Internal.widget_of_rid rid)
  else None

let slot_set_padding child ~left ~top ~right ~bottom =
  Raw_widget.rslot_set_padding (Internal.widget_to_rid child) ~left:(left) ~top:(top) ~right:(right) ~bottom:(bottom)

let slot_set_halign child align =
  Raw_widget.rslot_set_halign (Internal.widget_to_rid child) (Types.Rh_align.to_int align)

let slot_set_valign child align =
  Raw_widget.rslot_set_valign (Internal.widget_to_rid child) (Types.Rv_align.to_int align)

let slot_set_auto child =
  Raw_widget.rslot_set_auto (Internal.widget_to_rid child)

let slot_set_fill child coefficient =
  Raw_widget.rslot_set_fill (Internal.widget_to_rid child) (coefficient)

let slot_set_max_size child max_size =
  Raw_widget.rslot_set_max_size (Internal.widget_to_rid child) (max_size)

let slot_set_grid child ~column ~row =
  Raw_widget.rslot_set_grid (Internal.widget_to_rid child) ~column:(column) ~row:(row)

let slot_set_grid_span child ~column_span ~row_span =
  Raw_widget.rslot_set_grid_span (Internal.widget_to_rid child) ~column_span:(column_span) ~row_span:(row_span)

let slot_set_anchors child ~min_x ~min_y ~max_x ~max_y =
  Raw_widget.rslot_set_anchors (Internal.widget_to_rid child) ~min_x:(min_x) ~min_y:(min_y) ~max_x:(max_x) ~max_y:(max_y)

let slot_set_position child ~x ~y =
  Raw_widget.rslot_set_position (Internal.widget_to_rid child) ~x:(x) ~y:(y)

let slot_set_size child ~width ~height =
  Raw_widget.rslot_set_size (Internal.widget_to_rid child) ~width:(width) ~height:(height)

let slot_set_alignment child ~x ~y =
  Raw_widget.rslot_set_alignment (Internal.widget_to_rid child) ~x:(x) ~y:(y)

let slot_set_title child title =
  Raw_widget.rslot_set_title (Internal.widget_to_rid child) (title)

let set_visibility widget visibility =
  Raw_widget.rwidget_set_visibility (Internal.widget_to_rid widget) (Types.Visibility.to_int visibility)

let get_visibility widget =
  let raw_value = Raw_widget.rwidget_get_visibility (Internal.widget_to_rid widget) in
  Types.Visibility.of_int raw_value

let set_enabled widget enabled =
  Raw_widget.rwidget_set_enabled (Internal.widget_to_rid widget) (enabled)

let is_enabled widget =
  Raw_widget.rwidget_is_enabled (Internal.widget_to_rid widget)

let set_hit_testable widget hit_testable =
  Raw_widget.rwidget_set_hit_testable (Internal.widget_to_rid widget) (hit_testable)

let set_opacity widget opacity =
  Raw_widget.rwidget_set_opacity (Internal.widget_to_rid widget) (opacity)

let set_transition widget transition delay_seconds =
  Raw_widget.rwidget_set_transition (Internal.widget_to_rid widget) (Types.Transition.to_int transition) (delay_seconds)

let play_transition widget transition delay_seconds =
  Raw_widget.rwidget_play_transition (Internal.widget_to_rid widget) (Types.Transition.to_int transition) (delay_seconds)

let set_clipping widget clip =
  Raw_widget.rwidget_set_clipping (Internal.widget_to_rid widget) (clip)

let set_tooltip widget text =
  Raw_widget.rwidget_set_tooltip (Internal.widget_to_rid widget) (text)

let get_tooltip widget =
  Raw_widget.rwidget_get_tooltip (Internal.widget_to_rid widget)

let set_cursor widget cursor =
  Raw_widget.rwidget_set_cursor (Internal.widget_to_rid widget) (Types.Cursor.to_int cursor)

let set_size widget ~width ~height =
  Raw_widget.rwidget_set_size (Internal.widget_to_rid widget) ~width:(width) ~height:(height)

let set_min_size widget ~width ~height =
  Raw_widget.rwidget_set_min_size (Internal.widget_to_rid widget) ~width:(width) ~height:(height)

let set_max_size widget ~width ~height =
  Raw_widget.rwidget_set_max_size (Internal.widget_to_rid widget) ~width:(width) ~height:(height)

let get_rect widget =
  Raw_widget.rwidget_get_rect (Internal.widget_to_rid widget)

let get_desired_size widget =
  Raw_widget.rwidget_get_desired_size (Internal.widget_to_rid widget)

let is_hovered widget =
  Raw_widget.rwidget_is_hovered (Internal.widget_to_rid widget)

let set_focusable widget focusable =
  Raw_widget.rwidget_set_focusable (Internal.widget_to_rid widget) (focusable)

let focus widget =
  Raw_widget.rwidget_focus (Internal.widget_to_rid widget)

let is_focused widget =
  Raw_widget.rwidget_is_focused (Internal.widget_to_rid widget)

let set_action widget action =
  Raw_widget.rwidget_set_action (Internal.widget_to_rid widget) (action)

let get_action widget =
  Raw_widget.rwidget_get_action (Internal.widget_to_rid widget)

let set_window_drag widget enabled =
  Raw_widget.rwidget_set_window_drag (Internal.widget_to_rid widget) (enabled)

let hit_test root ~x ~y =
  let rid = Raw_widget.rwidget_hit_test (Internal.widget_to_rid root) ~x:(x) ~y:(y) in
  if Internal.is_valid_rid rid then
    Some (Internal.widget_of_rid rid)
  else None

let pick root ~x ~y =
  let rid = Raw_widget.rwidget_pick (Internal.widget_to_rid root) ~x:(x) ~y:(y) in
  if Internal.is_valid_rid rid then
    Some (Internal.widget_of_rid rid)
  else None

let set_context_menu ~widget ~menu =
  Raw_widget.rwidget_set_context_menu ~widget:(Internal.widget_to_rid widget) ~menu:((match menu with None -> Raven_common.Types.r_invalid_id | Some value -> Internal.widget_to_rid value))

let invalidate widget =
  Raw_widget.rwidget_invalidate (Internal.widget_to_rid widget)

let set_color widget role ~r ~g ~b ~a =
  Raw_widget.rwidget_set_color (Internal.widget_to_rid widget) (Types.Color_role.to_int role) ~r:(r) ~g:(g) ~b:(b) ~a:(a)

let clear_color widget role =
  Raw_widget.rwidget_clear_color (Internal.widget_to_rid widget) (Types.Color_role.to_int role)

let get_color widget role =
  Raw_widget.rwidget_get_color (Internal.widget_to_rid widget) (Types.Color_role.to_int role)

let set_material widget material =
  Raw_widget.rwidget_set_material (Internal.widget_to_rid widget) (Types.Material.to_int material)

let get_material widget =
  let raw_value = Raw_widget.rwidget_get_material (Internal.widget_to_rid widget) in
  Types.Material.of_int raw_value

let set_metric widget metric value =
  Raw_widget.rwidget_set_metric (Internal.widget_to_rid widget) (Types.Metric.to_int metric) (value)

let clear_metric widget metric =
  Raw_widget.rwidget_clear_metric (Internal.widget_to_rid widget) (Types.Metric.to_int metric)

let get_metric widget metric =
  Raw_widget.rwidget_get_metric (Internal.widget_to_rid widget) (Types.Metric.to_int metric)

let set_class widget classes =
  Raw_widget.rwidget_set_class (Internal.widget_to_rid widget) (classes)

let get_class widget =
  Raw_widget.rwidget_get_class (Internal.widget_to_rid widget)

let add_class widget style_class =
  Raw_widget.rwidget_add_class (Internal.widget_to_rid widget) (style_class)

let remove_class widget style_class =
  Raw_widget.rwidget_remove_class (Internal.widget_to_rid widget) (style_class)

let has_class widget style_class =
  Raw_widget.rwidget_has_class (Internal.widget_to_rid widget) (style_class)

let set_theme widget name =
  Raw_widget.rwidget_set_theme (Internal.widget_to_rid widget) (name)

let get_theme widget =
  Raw_widget.rwidget_get_theme (Internal.widget_to_rid widget)

let set_font ~widget ~font =
  Raw_widget.rwidget_set_font ~widget:(Internal.widget_to_rid widget) ~font:((match font with None -> Raven_common.Types.r_invalid_id | Some value -> Internal.font_to_rid value))

let get_font widget =
  let rid = Raw_widget.rwidget_get_font (Internal.widget_to_rid widget) in
  if Internal.is_valid_rid rid then
    Some (Internal.font_of_rid rid)
  else None
