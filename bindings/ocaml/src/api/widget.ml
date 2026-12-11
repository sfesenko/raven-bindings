include Widget_generated

let equal left right =
  Internal.widget_to_rid left = Internal.widget_to_rid right
