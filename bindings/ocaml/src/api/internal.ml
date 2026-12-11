(* Conversions between the raw handles and the abstract handles of the
   idiomatic API. The two representations are the same word: %identity
   keeps the conversion free, and the .mli of Types hides it from users. *)

external window_of_rid : Raven_common.Types.rid -> Types.window = "%identity"
external window_to_rid : Types.window -> Raven_common.Types.rid = "%identity"
external widget_of_rid : Raven_common.Types.rid -> Types.widget = "%identity"
external widget_to_rid : Types.widget -> Raven_common.Types.rid = "%identity"
external font_of_rid : Raven_common.Types.rid -> Types.font = "%identity"
external font_to_rid : Types.font -> Raven_common.Types.rid = "%identity"
external texture_of_rid : Raven_common.Types.rid -> Types.texture = "%identity"
external texture_to_rid : Types.texture -> Raven_common.Types.rid = "%identity"
external document_of_rid : Raven_common.Types.rid -> Types.document = "%identity"
external document_to_rid : Types.document -> Raven_common.Types.rid = "%identity"
external xml_node_of_rid : Raven_common.Types.rid -> Types.xml_node = "%identity"
external xml_node_to_rid : Types.xml_node -> Raven_common.Types.rid = "%identity"
external shader_of_rid : Raven_common.Types.rid -> Types.shader = "%identity"
external shader_to_rid : Types.shader -> Raven_common.Types.rid = "%identity"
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

(* Registry keys shared with [Testing]: the test helpers must name the same
   event as the typed subscription, or they silently find no callback. *)
let event_window_close = "window.close"
let event_core_device_reset = "core.device_reset"
let event_xml_reload = "xml.reload"
