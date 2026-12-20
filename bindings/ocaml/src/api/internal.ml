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

(* Destroyed handles are remembered per handle kind as immutable sets in
   atomic cells: writes are rare (destroy is low frequency), reads are
   lock-free persistent-set lookups, and shutdown/init clears all sets so
   they never grow across sessions. *)
module Packed_set = Set.Make (struct
  type t = int
  let compare = compare
end)

let destroyed_windows = Atomic.make Packed_set.empty
let destroyed_widgets = Atomic.make Packed_set.empty
let destroyed_fonts = Atomic.make Packed_set.empty
let destroyed_textures = Atomic.make Packed_set.empty
let destroyed_documents = Atomic.make Packed_set.empty
let destroyed_xml_nodes = Atomic.make Packed_set.empty
let destroyed_shaders = Atomic.make Packed_set.empty
let destroyed_resources = Atomic.make Packed_set.empty
let destroyed_timers = Atomic.make Packed_set.empty

let destroyed_sets = [
  destroyed_windows; destroyed_widgets; destroyed_fonts;
  destroyed_textures; destroyed_documents; destroyed_xml_nodes;
  destroyed_shaders; destroyed_resources; destroyed_timers;
]

let clear_destroyed () =
  List.iter (fun cell -> Atomic.set cell Packed_set.empty) destroyed_sets

let mark_destroyed set packed =
  if packed <> 0 then
    let rec add () =
      let current = Atomic.get set in
      if Packed_set.mem packed current then ()
      else if not (Atomic.compare_and_set set current
                    (Packed_set.add packed current)) then add ()
    in
    add ()

let was_destroyed set packed = Packed_set.mem packed (Atomic.get set)

let begin_session () =
  if !next_epoch = epoch_mask then next_epoch := 1
  else incr next_epoch;
  current_epoch := !next_epoch;
  clear_destroyed ()

let end_session () =
  current_epoch := 0;
  clear_destroyed ()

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

let rid_of_packed_with destroyed packed =
  if is_valid_handle packed && not (was_destroyed destroyed packed) then
    raw_rid_of_packed packed
  else Raven_common.Types.r_invalid_id

let window_to_rid handle =
  rid_of_packed_with destroyed_windows (window_to_packed handle)
let widget_to_rid handle =
  rid_of_packed_with destroyed_widgets (widget_to_packed handle)
let font_to_rid handle =
  rid_of_packed_with destroyed_fonts (font_to_packed handle)
let texture_to_rid handle =
  rid_of_packed_with destroyed_textures (texture_to_packed handle)
let document_to_rid handle =
  rid_of_packed_with destroyed_documents (document_to_packed handle)
let xml_node_to_rid handle =
  rid_of_packed_with destroyed_xml_nodes (xml_node_to_packed handle)
let shader_to_rid handle =
  rid_of_packed_with destroyed_shaders (shader_to_packed handle)
let resource_to_rid handle =
  rid_of_packed_with destroyed_resources (resource_to_packed handle)
let timer_to_rid handle =
  rid_of_packed_with destroyed_timers (timer_to_packed handle)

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

let is_valid_with destroyed packed =
  is_valid_handle packed && not (was_destroyed destroyed packed)

let is_valid_window handle =
  is_valid_with destroyed_windows (window_to_packed handle)
let is_valid_widget handle =
  is_valid_with destroyed_widgets (widget_to_packed handle)
let is_valid_font handle =
  is_valid_with destroyed_fonts (font_to_packed handle)
let is_valid_texture handle =
  is_valid_with destroyed_textures (texture_to_packed handle)
let is_valid_document handle =
  is_valid_with destroyed_documents (document_to_packed handle)
let is_valid_xml_node handle =
  is_valid_with destroyed_xml_nodes (xml_node_to_packed handle)
let is_valid_shader handle =
  is_valid_with destroyed_shaders (shader_to_packed handle)
let is_valid_resource handle =
  is_valid_with destroyed_resources (resource_to_packed handle)
let is_valid_timer handle =
  is_valid_with destroyed_timers (timer_to_packed handle)

let mark_window_destroyed handle =
  mark_destroyed destroyed_windows (window_to_packed handle)
let mark_widget_destroyed handle =
  mark_destroyed destroyed_widgets (widget_to_packed handle)
let mark_font_destroyed handle =
  mark_destroyed destroyed_fonts (font_to_packed handle)
let mark_texture_destroyed handle =
  mark_destroyed destroyed_textures (texture_to_packed handle)
let mark_document_destroyed handle =
  mark_destroyed destroyed_documents (document_to_packed handle)
let mark_xml_node_destroyed handle =
  mark_destroyed destroyed_xml_nodes (xml_node_to_packed handle)
let mark_shader_destroyed handle =
  mark_destroyed destroyed_shaders (shader_to_packed handle)
let mark_resource_destroyed handle =
  mark_destroyed destroyed_resources (resource_to_packed handle)
let mark_timer_destroyed handle =
  mark_destroyed destroyed_timers (timer_to_packed handle)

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

(* Called by the generated destroy/clear wrappers after the native call, and
   by handwritten wrappers that destroy content. Widget destroy forgets only
   that widget's keys; window/container clears use the full validity sweep.
   The 60-frame sweep remains a backstop for objects destroyed through raw
   calls. *)
let prune_events () =
  if Raw_core.ris_initialized () && Raw_core.ris_ui_thread () then
    Event_registry.prune ()

let after_destroy () = prune_events ()

let after_widget_destroy handle =
  mark_widget_destroyed handle;
  if Raw_core.ris_initialized () && Raw_core.ris_ui_thread () then
    Event_registry.forget_widget (widget_raw_rid handle)

let after_window_destroy handle =
  mark_window_destroyed handle;
  if Raw_core.ris_initialized () && Raw_core.ris_ui_thread () then
    Event_registry.forget_window (window_raw_rid handle)
