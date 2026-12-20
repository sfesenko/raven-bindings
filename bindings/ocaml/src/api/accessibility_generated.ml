(* Generated from the C headers by tools/bindgen (Raven 0.3): do not edit. *)


let set_text_scale scale =
  Raw_accessibility.raccessibility_set_text_scale (scale)

let get_text_scale () =
  Raw_accessibility.raccessibility_get_text_scale ()

let set_high_contrast enabled =
  Raw_accessibility.raccessibility_set_high_contrast (enabled)

let get_high_contrast () =
  Raw_accessibility.raccessibility_get_high_contrast ()

let set_focus_always_visible enabled =
  Raw_accessibility.raccessibility_set_focus_always_visible (enabled)

let get_focus_always_visible () =
  Raw_accessibility.raccessibility_get_focus_always_visible ()

let set_reduce_motion enabled =
  Raw_accessibility.raccessibility_set_reduce_motion (enabled)

let get_reduce_motion () =
  Raw_accessibility.raccessibility_get_reduce_motion ()

let set_color_filter filter =
  Raw_accessibility.raccessibility_set_color_filter (Types.Color_filter.to_int filter)

let get_color_filter () =
  let raw_value = Raw_accessibility.raccessibility_get_color_filter () in
  Types.Color_filter.of_int raw_value

let follow_system () =
  Raw_accessibility.raccessibility_follow_system ()

let widget_set_accessible_name widget name =
  if not ((Internal.is_valid_widget widget)) then ()
  else
    Raw_accessibility.rwidget_set_accessible_name (Internal.widget_raw_rid widget) (name)

let widget_get_accessible_name widget =
  if not ((Internal.is_valid_widget widget)) then ""
  else
    Raw_accessibility.rwidget_get_accessible_name (Internal.widget_raw_rid widget)

let widget_set_accessible_description widget description =
  if not ((Internal.is_valid_widget widget)) then ()
  else
    Raw_accessibility.rwidget_set_accessible_description (Internal.widget_raw_rid widget) (description)

let widget_set_accessible_role widget role =
  if not ((Internal.is_valid_widget widget)) then ()
  else
    Raw_accessibility.rwidget_set_accessible_role (Internal.widget_raw_rid widget) (Types.Accessible_role.to_int role)

let widget_get_accessible_role widget =
  if not ((Internal.is_valid_widget widget)) then Types.Accessible_role.of_int 0
  else
    let raw_value = Raw_accessibility.rwidget_get_accessible_role (Internal.widget_raw_rid widget) in
    Types.Accessible_role.of_int raw_value

let widget_set_accessible_hidden widget hidden =
  if not ((Internal.is_valid_widget widget)) then ()
  else
    Raw_accessibility.rwidget_set_accessible_hidden (Internal.widget_raw_rid widget) (hidden)

let widget_set_accessible_labelled_by ~widget ~label =
  if not ((Internal.is_valid_widget widget) && (Internal.is_valid_widget label)) then ()
  else
    Raw_accessibility.rwidget_set_accessible_labelled_by ~widget:(Internal.widget_raw_rid widget) ~label:(Internal.widget_raw_rid label)

let widget_set_accessible_checked widget checked =
  if not ((Internal.is_valid_widget widget)) then ()
  else
    Raw_accessibility.rwidget_set_accessible_checked (Internal.widget_raw_rid widget) (checked)

let announce text assertive =
  Raw_accessibility.raccessibility_announce (text) (assertive)

let is_screen_reader_active () =
  Raw_accessibility.raccessibility_is_screen_reader_active ()
