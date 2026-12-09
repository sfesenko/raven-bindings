include Widget_generated

let find window name =
  let rid = Raw_widget.rwidget_find (Internal.window_to_rid window) name in
  if Internal.is_valid_rid rid then Some (Internal.widget_of_rid rid) else None

let equal left right =
  Internal.widget_to_rid left = Internal.widget_to_rid right
