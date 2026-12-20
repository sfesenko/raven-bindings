(* Conversions between raw handles and the session-tagged handles of the
   idiomatic API. A typed handle is one unboxed int:
     (session_epoch << 32) | rid
   The %identity conversions below keep typed <-> packed free. Crossing to C
   still decodes the low Rid and therefore creates the Ctypes value at the
   call boundary; every generated wrapper checks the epoch first. *)

external window_to_packed : Types.window -> int = "%identity"
external window_of_packed : int -> Types.window = "%identity"
external widget_to_packed : Types.widget -> int = "%identity"
external widget_of_packed : int -> Types.widget = "%identity"
external font_to_packed : Types.font -> int = "%identity"
external font_of_packed : int -> Types.font = "%identity"
external texture_to_packed : Types.texture -> int = "%identity"
external texture_of_packed : int -> Types.texture = "%identity"
external document_to_packed : Types.document -> int = "%identity"
external document_of_packed : int -> Types.document = "%identity"
external xml_node_to_packed : Types.xml_node -> int = "%identity"
external xml_node_of_packed : int -> Types.xml_node = "%identity"
external shader_to_packed : Types.shader -> int = "%identity"
external shader_of_packed : int -> Types.shader = "%identity"
external resource_to_packed : Types.resource -> int = "%identity"
external resource_of_packed : int -> Types.resource = "%identity"
external timer_to_packed : Types.timer -> int = "%identity"
external timer_of_packed : int -> Types.timer = "%identity"

let epoch_shift = 32
let rid_mask = 0xffffffff
let epoch_mask = 0x3fffffff

let next_epoch = ref 0
let current_epoch = ref 0

let begin_session () =
  if !next_epoch = epoch_mask then next_epoch := 1
  else incr next_epoch;
  current_epoch := !next_epoch

let end_session () = current_epoch := 0

let current_session_epoch () = !current_epoch

let handle_of_rid rid =
  let raw = Unsigned.UInt32.to_int rid in
  if raw = 0 || raw = rid_mask then 0
  else (!current_epoch lsl epoch_shift) lor raw

let is_valid_handle packed =
  let epoch = !current_epoch in
  packed <> 0
  && epoch <> 0
  && ((packed lsr epoch_shift) land epoch_mask) = epoch
  && (let raw = packed land rid_mask in raw <> 0 && raw <> rid_mask)

let window_of_rid rid = window_of_packed (handle_of_rid rid)
let widget_of_rid rid = widget_of_packed (handle_of_rid rid)
let font_of_rid rid = font_of_packed (handle_of_rid rid)
let texture_of_rid rid = texture_of_packed (handle_of_rid rid)
let document_of_rid rid = document_of_packed (handle_of_rid rid)
let xml_node_of_rid rid = xml_node_of_packed (handle_of_rid rid)
let shader_of_rid rid = shader_of_packed (handle_of_rid rid)
let resource_of_rid rid = resource_of_packed (handle_of_rid rid)
let timer_of_rid rid = timer_of_packed (handle_of_rid rid)

let raw_rid_of_packed packed =
  Unsigned.UInt32.of_int (packed land rid_mask)

let rid_of_packed packed =
  if is_valid_handle packed then raw_rid_of_packed packed
  else Raven_common.Types.r_invalid_id

let window_to_rid handle = rid_of_packed (window_to_packed handle)
let widget_to_rid handle = rid_of_packed (widget_to_packed handle)
let font_to_rid handle = rid_of_packed (font_to_packed handle)
let texture_to_rid handle = rid_of_packed (texture_to_packed handle)
let document_to_rid handle = rid_of_packed (document_to_packed handle)
let xml_node_to_rid handle = rid_of_packed (xml_node_to_packed handle)
let shader_to_rid handle = rid_of_packed (shader_to_packed handle)
let resource_to_rid handle = rid_of_packed (resource_to_packed handle)
let timer_to_rid handle = rid_of_packed (timer_to_packed handle)

(* Callers that already checked [is_valid_<kind>] use these to avoid a second
   mask+epoch check. *)
let window_raw_rid handle = raw_rid_of_packed (window_to_packed handle)
let widget_raw_rid handle = raw_rid_of_packed (widget_to_packed handle)
let font_raw_rid handle = raw_rid_of_packed (font_to_packed handle)
let texture_raw_rid handle = raw_rid_of_packed (texture_to_packed handle)
let document_raw_rid handle = raw_rid_of_packed (document_to_packed handle)
let xml_node_raw_rid handle = raw_rid_of_packed (xml_node_to_packed handle)
let shader_raw_rid handle = raw_rid_of_packed (shader_to_packed handle)
let resource_raw_rid handle = raw_rid_of_packed (resource_to_packed handle)
let timer_raw_rid handle = raw_rid_of_packed (timer_to_packed handle)

let is_valid_window handle = is_valid_handle (window_to_packed handle)
let is_valid_widget handle = is_valid_handle (widget_to_packed handle)
let is_valid_font handle = is_valid_handle (font_to_packed handle)
let is_valid_texture handle = is_valid_handle (texture_to_packed handle)
let is_valid_document handle = is_valid_handle (document_to_packed handle)
let is_valid_xml_node handle = is_valid_handle (xml_node_to_packed handle)
let is_valid_shader handle = is_valid_handle (shader_to_packed handle)
let is_valid_resource handle = is_valid_handle (resource_to_packed handle)
let is_valid_timer handle = is_valid_handle (timer_to_packed handle)

let is_valid_target = function
  | Types.Window_target window -> is_valid_window window
  | Types.Widget_target widget -> is_valid_widget widget

let target_to_rid = function
  | Types.Window_target window -> window_to_rid window
  | Types.Widget_target widget -> widget_to_rid widget

let target_raw_rid = function
  | Types.Window_target window -> window_raw_rid window
  | Types.Widget_target widget -> widget_raw_rid widget

let invalid_widget = widget_of_packed 0

let is_valid_rid rid =
  rid <> Raven_common.Types.r_invalid_id && rid <> Unsigned.UInt32.zero

(* Registry keys shared with [Testing]: the test helpers must name the same
   event as the typed subscription, or they silently find no callback. *)
let event_window_close = "window.close"
let event_core_device_reset = "core.device_reset"
let event_xml_reload = "xml.reload"
