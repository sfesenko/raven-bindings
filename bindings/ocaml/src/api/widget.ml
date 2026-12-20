include Widget_generated

let equal = Types.equal_widget
let hash = Types.hash_widget

(* The native destroy also deletes descendants. Collect them first so their
   handles become inert client-side too and their event entries are forgotten
   by key, without a table-wide validity sweep. *)
let rec collect_subtree widget =
  let count = get_child_count widget in
  let rec children index acc =
    if index >= count then acc
    else
      match get_child widget index with
      | None -> children (index + 1) acc
      | Some child -> children (index + 1) (collect_subtree child @ acc)
  in
  widget :: children 0 []

let destroy widget =
  if not (Internal.is_valid_widget widget) then ()
  else begin
    let widgets = collect_subtree widget in
    Raw_widget.rwidget_destroy (Internal.widget_raw_rid widget);
    List.iter Internal.after_widget_destroy widgets
  end

let clear_children parent =
  if not (Internal.is_valid_widget parent) then ()
  else begin
    let children = List.tl (collect_subtree parent) in
    Raw_widget.rwidget_clear_children (Internal.widget_raw_rid parent);
    List.iter Internal.after_widget_destroy children
  end

(** Alias of [destroy], returning [unit]; safe to call more than once. *)
let dispose widget = destroy widget
