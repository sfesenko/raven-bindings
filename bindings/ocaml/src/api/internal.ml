(* Conversions between the raw handles and the abstract handles of the
   idiomatic API. The two representations are the same word: %identity
   keeps the conversion free, and the .mli of Types hides it from users. *)

external window_of_rid : Raven_common.Types.rid -> Types.window = "%identity"
external window_to_rid : Types.window -> Raven_common.Types.rid = "%identity"
external widget_of_rid : Raven_common.Types.rid -> Types.widget = "%identity"
external widget_to_rid : Types.widget -> Raven_common.Types.rid = "%identity"
external resource_of_rid : Raven_common.Types.rid -> Types.resource = "%identity"
external resource_to_rid : Types.resource -> Raven_common.Types.rid = "%identity"
external timer_of_rid : Raven_common.Types.rid -> Types.timer = "%identity"
external timer_to_rid : Types.timer -> Raven_common.Types.rid = "%identity"

let target_to_rid = function
  | Types.Window_target window -> window_to_rid window
  | Types.Widget_target widget -> widget_to_rid widget

let invalid_widget = widget_of_rid Raven_common.Types.r_invalid_id

let is_valid_rid rid =
  rid <> Raven_common.Types.r_invalid_id && rid <> Unsigned.UInt32.zero
