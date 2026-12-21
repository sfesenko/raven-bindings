include Widget_generated

let equal = Types.equal_widget
let hash = Types.hash_widget

(* Tree items share the widget handle type; [is_valid] dispatches by the
   native type tag, like [destroy]/[dispose] in Internal. *)
let is_valid widget =
  if not (Internal.is_valid_widget widget) then false
  else Internal.widget_native_is_valid widget

(** Alias of [destroy], returning [unit]; safe to call more than once. *)
let dispose widget = destroy widget
