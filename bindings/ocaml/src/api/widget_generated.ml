(* Generated from the C headers by tools/bindgen (Raven 0.3): do not edit. *)


let create type_ =
  let rid = Raw_widget.rwidget_create (Types.Widget_type.to_int type_) in
  if Internal.is_valid_rid rid then
    Ok (Internal.widget_of_rid rid)
  else Error (Error.last_or "Rwidget_create")

let destroy widget =
  if not ((Internal.is_valid_widget widget)) then ()
  else
    Internal.destroy_widget widget

let is_valid widget =
  if not ((Internal.is_valid_widget widget)) then false
  else
    Raw_widget.rwidget_is_valid (Internal.widget_raw_rid widget)

let get_type widget =
  if not ((Internal.is_valid_widget widget)) then Types.Widget_type.of_int 0
  else
    let raw_value = Raw_widget.rwidget_get_type (Internal.widget_raw_rid widget) in
    Types.Widget_type.of_int raw_value

let add_child ~parent ~child =
  if not ((Internal.is_valid_widget parent) && (Internal.is_valid_widget child)) then Error (Error.invalid_handle "Rwidget_add_child")
  else
    begin
      Internal.require_ui_thread "Rwidget_add_child";
      let stale = Internal.collect_replaced_children (Internal.widget_raw_rid parent) (Internal.widget_raw_rid child) in
      let popups = Internal.snapshot_popups_of_widget parent @ Internal.snapshot_popups_of_widget child in
      Internal.clear_last_error ();
      let rid = Raw_widget.rwidget_add_child ~parent:(Internal.widget_raw_rid parent) ~child:(Internal.widget_raw_rid child) in
      let result = Internal.add_child_result "Rwidget_add_child" rid in
      Internal.prune_destroyed_widgets stale;
      Internal.finish_popup_snapshots popups;
      result
    end

let insert_child ~parent ~child index =
  if not ((Internal.is_valid_widget parent) && (Internal.is_valid_widget child)) then Error (Error.invalid_handle "Rwidget_insert_child")
  else
    begin
      Internal.require_ui_thread "Rwidget_insert_child";
      let stale = Internal.collect_replaced_children (Internal.widget_raw_rid parent) (Internal.widget_raw_rid child) in
      let popups = Internal.snapshot_popups_of_widget parent @ Internal.snapshot_popups_of_widget child in
      Internal.clear_last_error ();
      let rid = Raw_widget.rwidget_insert_child ~parent:(Internal.widget_raw_rid parent) ~child:(Internal.widget_raw_rid child) (index) in
      let result = Internal.add_child_result "Rwidget_insert_child" rid in
      Internal.prune_destroyed_widgets stale;
      Internal.finish_popup_snapshots popups;
      result
    end

let remove_child ~parent ~child =
  if not ((Internal.is_valid_widget parent) && (Internal.is_valid_widget child)) then ()
  else
    Raw_widget.rwidget_remove_child ~parent:(Internal.widget_raw_rid parent) ~child:(Internal.widget_raw_rid child)

let clear_children parent =
  if not ((Internal.is_valid_widget parent)) then ()
  else
    Internal.clear_widget_children parent

let get_parent widget =
  if not ((Internal.is_valid_widget widget)) then None
  else
    let rid = Raw_widget.rwidget_get_parent (Internal.widget_raw_rid widget) in
    if Internal.is_valid_rid rid then
      Some (Internal.widget_of_rid rid)
    else None

let get_child_count widget =
  if not ((Internal.is_valid_widget widget)) then 0
  else
    Raw_widget.rwidget_get_child_count (Internal.widget_raw_rid widget)

let get_child widget index =
  if not ((Internal.is_valid_widget widget)) then None
  else
    let rid = Raw_widget.rwidget_get_child (Internal.widget_raw_rid widget) (index) in
    if Internal.is_valid_rid rid then
      Some (Internal.widget_of_rid rid)
    else None

let get_window widget =
  if not ((Internal.is_valid_widget widget)) then None
  else
    let rid = Raw_widget.rwidget_get_window (Internal.widget_raw_rid widget) in
    if Internal.is_valid_rid rid then
      Some (Internal.window_of_rid (Internal.track_window_rid rid))
    else None

let set_name widget name =
  if not ((Internal.is_valid_widget widget)) then ()
  else
    Raw_widget.rwidget_set_name (Internal.widget_raw_rid widget) (name)

let get_name widget =
  if not ((Internal.is_valid_widget widget)) then ""
  else
    Raw_widget.rwidget_get_name (Internal.widget_raw_rid widget)

let find scope name =
  if not ((Internal.is_valid_target scope)) then None
  else
    let rid = Raw_widget.rwidget_find (Internal.target_raw_rid scope) (name) in
    if Internal.is_valid_rid rid then
      Some (Internal.widget_of_rid rid)
    else None

let slot_set_padding child ~left ~top ~right ~bottom =
  if not ((Internal.is_valid_widget child)) then ()
  else
    Raw_widget.rslot_set_padding (Internal.widget_raw_rid child) ~left:(left) ~top:(top) ~right:(right) ~bottom:(bottom)

let slot_set_halign child align =
  if not ((Internal.is_valid_widget child)) then ()
  else
    Raw_widget.rslot_set_halign (Internal.widget_raw_rid child) (Types.Rh_align.to_int align)

let slot_set_valign child align =
  if not ((Internal.is_valid_widget child)) then ()
  else
    Raw_widget.rslot_set_valign (Internal.widget_raw_rid child) (Types.Rv_align.to_int align)

let slot_set_auto child =
  if not ((Internal.is_valid_widget child)) then ()
  else
    Raw_widget.rslot_set_auto (Internal.widget_raw_rid child)

let slot_set_fill child coefficient =
  if not ((Internal.is_valid_widget child)) then ()
  else
    Raw_widget.rslot_set_fill (Internal.widget_raw_rid child) (coefficient)

let slot_set_max_size child max_size =
  if not ((Internal.is_valid_widget child)) then ()
  else
    Raw_widget.rslot_set_max_size (Internal.widget_raw_rid child) (max_size)

let slot_set_grid child ~column ~row =
  if not ((Internal.is_valid_widget child)) then ()
  else
    Raw_widget.rslot_set_grid (Internal.widget_raw_rid child) ~column:(column) ~row:(row)

let slot_set_grid_span child ~column_span ~row_span =
  if not ((Internal.is_valid_widget child)) then ()
  else
    Raw_widget.rslot_set_grid_span (Internal.widget_raw_rid child) ~column_span:(column_span) ~row_span:(row_span)

let slot_set_anchors child ~min_x ~min_y ~max_x ~max_y =
  if not ((Internal.is_valid_widget child)) then ()
  else
    Raw_widget.rslot_set_anchors (Internal.widget_raw_rid child) ~min_x:(min_x) ~min_y:(min_y) ~max_x:(max_x) ~max_y:(max_y)

let slot_set_position child ~x ~y =
  if not ((Internal.is_valid_widget child)) then ()
  else
    Raw_widget.rslot_set_position (Internal.widget_raw_rid child) ~x:(x) ~y:(y)

let slot_set_size child ~width ~height =
  if not ((Internal.is_valid_widget child)) then ()
  else
    Raw_widget.rslot_set_size (Internal.widget_raw_rid child) ~width:(width) ~height:(height)

let slot_set_alignment child ~x ~y =
  if not ((Internal.is_valid_widget child)) then ()
  else
    Raw_widget.rslot_set_alignment (Internal.widget_raw_rid child) ~x:(x) ~y:(y)

let slot_set_title child title =
  if not ((Internal.is_valid_widget child)) then ()
  else
    Raw_widget.rslot_set_title (Internal.widget_raw_rid child) (title)

let set_visibility widget visibility =
  if not ((Internal.is_valid_widget widget)) then ()
  else
    Raw_widget.rwidget_set_visibility (Internal.widget_raw_rid widget) (Types.Visibility.to_int visibility)

let get_visibility widget =
  if not ((Internal.is_valid_widget widget)) then Types.Visibility.of_int 0
  else
    let raw_value = Raw_widget.rwidget_get_visibility (Internal.widget_raw_rid widget) in
    Types.Visibility.of_int raw_value

let set_enabled widget enabled =
  if not ((Internal.is_valid_widget widget)) then ()
  else
    Raw_widget.rwidget_set_enabled (Internal.widget_raw_rid widget) (enabled)

let is_enabled widget =
  if not ((Internal.is_valid_widget widget)) then false
  else
    Raw_widget.rwidget_is_enabled (Internal.widget_raw_rid widget)

let set_hit_testable widget hit_testable =
  if not ((Internal.is_valid_widget widget)) then ()
  else
    Raw_widget.rwidget_set_hit_testable (Internal.widget_raw_rid widget) (hit_testable)

let set_opacity widget opacity =
  if not ((Internal.is_valid_widget widget)) then ()
  else
    Raw_widget.rwidget_set_opacity (Internal.widget_raw_rid widget) (opacity)

let set_transition widget transition delay_seconds =
  if not ((Internal.is_valid_widget widget)) then ()
  else
    Raw_widget.rwidget_set_transition (Internal.widget_raw_rid widget) (Types.Transition.to_int transition) (delay_seconds)

let play_transition widget transition delay_seconds =
  if not ((Internal.is_valid_widget widget)) then ()
  else
    Raw_widget.rwidget_play_transition (Internal.widget_raw_rid widget) (Types.Transition.to_int transition) (delay_seconds)

let set_clipping widget clip =
  if not ((Internal.is_valid_widget widget)) then ()
  else
    Raw_widget.rwidget_set_clipping (Internal.widget_raw_rid widget) (clip)

let set_tooltip widget text =
  if not ((Internal.is_valid_widget widget)) then ()
  else
    Raw_widget.rwidget_set_tooltip (Internal.widget_raw_rid widget) (text)

let get_tooltip widget =
  if not ((Internal.is_valid_widget widget)) then ""
  else
    Raw_widget.rwidget_get_tooltip (Internal.widget_raw_rid widget)

let set_cursor widget cursor =
  if not ((Internal.is_valid_widget widget)) then ()
  else
    Raw_widget.rwidget_set_cursor (Internal.widget_raw_rid widget) (Types.Cursor.to_int cursor)

let set_size widget ~width ~height =
  if not ((Internal.is_valid_widget widget)) then ()
  else
    Raw_widget.rwidget_set_size (Internal.widget_raw_rid widget) ~width:(width) ~height:(height)

let set_min_size widget ~width ~height =
  if not ((Internal.is_valid_widget widget)) then ()
  else
    Raw_widget.rwidget_set_min_size (Internal.widget_raw_rid widget) ~width:(width) ~height:(height)

let set_max_size widget ~width ~height =
  if not ((Internal.is_valid_widget widget)) then ()
  else
    Raw_widget.rwidget_set_max_size (Internal.widget_raw_rid widget) ~width:(width) ~height:(height)

let get_rect widget =
  if not ((Internal.is_valid_widget widget)) then (0.0, 0.0, 0.0, 0.0)
  else
    Raw_widget.rwidget_get_rect (Internal.widget_raw_rid widget)

let get_desired_size widget =
  if not ((Internal.is_valid_widget widget)) then (0.0, 0.0)
  else
    Raw_widget.rwidget_get_desired_size (Internal.widget_raw_rid widget)

let is_hovered widget =
  if not ((Internal.is_valid_widget widget)) then false
  else
    Raw_widget.rwidget_is_hovered (Internal.widget_raw_rid widget)

let set_focusable widget focusable =
  if not ((Internal.is_valid_widget widget)) then ()
  else
    Raw_widget.rwidget_set_focusable (Internal.widget_raw_rid widget) (focusable)

let focus widget =
  if not ((Internal.is_valid_widget widget)) then ()
  else
    Raw_widget.rwidget_focus (Internal.widget_raw_rid widget)

let is_focused widget =
  if not ((Internal.is_valid_widget widget)) then false
  else
    Raw_widget.rwidget_is_focused (Internal.widget_raw_rid widget)

let set_action widget action =
  if not ((Internal.is_valid_widget widget)) then ()
  else
    Raw_widget.rwidget_set_action (Internal.widget_raw_rid widget) (action)

let get_action widget =
  if not ((Internal.is_valid_widget widget)) then ""
  else
    Raw_widget.rwidget_get_action (Internal.widget_raw_rid widget)

let set_window_drag widget enabled =
  if not ((Internal.is_valid_widget widget)) then ()
  else
    Raw_widget.rwidget_set_window_drag (Internal.widget_raw_rid widget) (enabled)

let hit_test root ~x ~y =
  if not ((Internal.is_valid_widget root)) then None
  else
    let rid = Raw_widget.rwidget_hit_test (Internal.widget_raw_rid root) ~x:(x) ~y:(y) in
    if Internal.is_valid_rid rid then
      Some (Internal.widget_of_rid rid)
    else None

let pick root ~x ~y =
  if not ((Internal.is_valid_widget root)) then None
  else
    let rid = Raw_widget.rwidget_pick (Internal.widget_raw_rid root) ~x:(x) ~y:(y) in
    if Internal.is_valid_rid rid then
      Some (Internal.widget_of_rid rid)
    else None

let set_context_menu ~widget ~menu =
  if not ((Internal.is_valid_widget widget) && ((match menu with None -> true | Some value -> Internal.is_valid_widget value))) then ()
  else
    Raw_widget.rwidget_set_context_menu ~widget:(Internal.widget_raw_rid widget) ~menu:((match menu with None -> Raven_common.Types.r_invalid_id | Some value -> Internal.widget_raw_rid value))

let invalidate widget =
  if not ((Internal.is_valid_widget widget)) then ()
  else
    Raw_widget.rwidget_invalidate (Internal.widget_raw_rid widget)

let set_color widget role ~r ~g ~b ~a =
  if not ((Internal.is_valid_widget widget)) then ()
  else
    Raw_widget.rwidget_set_color (Internal.widget_raw_rid widget) (Types.Color_role.to_int role) ~r:(r) ~g:(g) ~b:(b) ~a:(a)

let clear_color widget role =
  if not ((Internal.is_valid_widget widget)) then ()
  else
    Raw_widget.rwidget_clear_color (Internal.widget_raw_rid widget) (Types.Color_role.to_int role)

let get_color widget role =
  if not ((Internal.is_valid_widget widget)) then (0.0, 0.0, 0.0, 0.0)
  else
    Raw_widget.rwidget_get_color (Internal.widget_raw_rid widget) (Types.Color_role.to_int role)

let set_material widget material =
  if not ((Internal.is_valid_widget widget)) then ()
  else
    Raw_widget.rwidget_set_material (Internal.widget_raw_rid widget) (Types.Material.to_int material)

let get_material widget =
  if not ((Internal.is_valid_widget widget)) then Types.Material.of_int 0
  else
    let raw_value = Raw_widget.rwidget_get_material (Internal.widget_raw_rid widget) in
    Types.Material.of_int raw_value

let set_metric widget metric value =
  if not ((Internal.is_valid_widget widget)) then ()
  else
    Raw_widget.rwidget_set_metric (Internal.widget_raw_rid widget) (Types.Metric.to_int metric) (value)

let clear_metric widget metric =
  if not ((Internal.is_valid_widget widget)) then ()
  else
    Raw_widget.rwidget_clear_metric (Internal.widget_raw_rid widget) (Types.Metric.to_int metric)

let get_metric widget metric =
  if not ((Internal.is_valid_widget widget)) then 0.0
  else
    Raw_widget.rwidget_get_metric (Internal.widget_raw_rid widget) (Types.Metric.to_int metric)

let set_class widget classes =
  if not ((Internal.is_valid_widget widget)) then ()
  else
    Raw_widget.rwidget_set_class (Internal.widget_raw_rid widget) (classes)

let get_class widget =
  if not ((Internal.is_valid_widget widget)) then ""
  else
    Raw_widget.rwidget_get_class (Internal.widget_raw_rid widget)

let add_class widget style_class =
  if not ((Internal.is_valid_widget widget)) then ()
  else
    Raw_widget.rwidget_add_class (Internal.widget_raw_rid widget) (style_class)

let remove_class widget style_class =
  if not ((Internal.is_valid_widget widget)) then ()
  else
    Raw_widget.rwidget_remove_class (Internal.widget_raw_rid widget) (style_class)

let has_class widget style_class =
  if not ((Internal.is_valid_widget widget)) then false
  else
    Raw_widget.rwidget_has_class (Internal.widget_raw_rid widget) (style_class)

let set_theme widget name =
  if not ((Internal.is_valid_widget widget)) then false
  else
    Raw_widget.rwidget_set_theme (Internal.widget_raw_rid widget) (name)

let get_theme widget =
  if not ((Internal.is_valid_widget widget)) then ""
  else
    Raw_widget.rwidget_get_theme (Internal.widget_raw_rid widget)

let set_font ~widget ~font =
  if not ((Internal.is_valid_widget widget) && ((match font with None -> true | Some value -> Internal.is_valid_font value))) then ()
  else
    Raw_widget.rwidget_set_font ~widget:(Internal.widget_raw_rid widget) ~font:((match font with None -> Raven_common.Types.r_invalid_id | Some value -> Internal.font_raw_rid value))

let get_font widget =
  if not ((Internal.is_valid_widget widget)) then None
  else
    let rid = Raw_widget.rwidget_get_font (Internal.widget_raw_rid widget) in
    if Internal.is_valid_rid rid then
      Some (Internal.font_of_rid rid)
    else None
