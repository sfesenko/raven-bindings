(* Generated from the C headers by tools/bindgen (Raven 0.3): do not edit. *)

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
external media_player_to_packed : Types.media_player -> int = "%identity"
external media_player_of_packed : int -> Types.media_player = "%identity"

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
let destroyed_media_players = Atomic.make Packed_set.empty

let destroyed_sets = [
  destroyed_windows; destroyed_widgets; destroyed_fonts;
  destroyed_textures; destroyed_documents; destroyed_xml_nodes;
  destroyed_shaders; destroyed_resources; destroyed_timers;
  destroyed_media_players;
]

(* Window ownership tracked from typed [Window.set_owner] calls: only after
   the native read-back confirms what Raven actually stores. Guarded by a
   mutex because set_owner and destroy are typed UI-thread entry points but
   session clearing can run from shutdown. *)
let ownership_mutex = Mutex.create ()

let with_ownership_lock function_ =
  Mutex.lock ownership_mutex;
  Fun.protect ~finally:(fun () -> Mutex.unlock ownership_mutex) function_

let window_owners : (int, int) Hashtbl.t = Hashtbl.create 16
let owned_windows : (int, int list) Hashtbl.t = Hashtbl.create 16

let clear_window_ownership () =
  with_ownership_lock (fun () ->
      Hashtbl.reset window_owners;
      Hashtbl.reset owned_windows)

(* Per-window default close hooks. Each native install converts an OCaml
   function to a fresh Ctypes trampoline, so one callback value is created and
   installed once per window. When the window is known destroyed the entry is
   moved to a pending list instead of being dropped immediately: a close
   callback may still be running, or may itself have triggered the prune. The
   pending callbacks are released at the next safe lifecycle barrier, outside
   any close callback. *)
let window_close_mutex = Mutex.create ()

let with_window_close_lock function_ =
  Mutex.lock window_close_mutex;
  Fun.protect
    ~finally:(fun () -> Mutex.unlock window_close_mutex)
    function_

let window_close_callbacks :
    (int, Raven_common.Types.r_window_close_callback) Hashtbl.t =
  Hashtbl.create 16

let pending_window_close_releases :
    (int * Raven_common.Types.r_window_close_callback) list ref = ref []

let window_close_depth = ref 0

let flush_window_close_hooks () =
  with_window_close_lock (fun () ->
      if !window_close_depth = 0 then
        pending_window_close_releases := [])

let release_window_close_hook raw =
  let key = Unsigned.UInt32.to_int raw in
  with_window_close_lock (fun () ->
      match Hashtbl.find_opt window_close_callbacks key with
      | None -> ()
      | Some callback ->
          Hashtbl.remove window_close_callbacks key;
          pending_window_close_releases :=
            (key, callback) :: !pending_window_close_releases)

(* Called when another callback replaces the default close hook. Outside a
   close callback the default hook is no longer referenced and can be dropped
   immediately; inside one it is still executing, so defer its release to the
   next safe barrier. *)
let detach_default_window_close_hook raw =
  let key = Unsigned.UInt32.to_int raw in
  with_window_close_lock (fun () ->
      match Hashtbl.find_opt window_close_callbacks key with
      | None -> ()
      | Some callback ->
          Hashtbl.remove window_close_callbacks key;
          if !window_close_depth > 0 then
            pending_window_close_releases :=
              (key, callback) :: !pending_window_close_releases)

let window_close_hook_callback_raw raw =
  let key = Unsigned.UInt32.to_int raw in
  with_window_close_lock (fun () ->
      Hashtbl.find_opt window_close_callbacks key)

let window_close_hook_count () =
  with_window_close_lock (fun () ->
      Hashtbl.length window_close_callbacks
      + List.length !pending_window_close_releases)

let detach_window_from_owner_locked packed =
  match Hashtbl.find_opt window_owners packed with
  | Some owner ->
      Hashtbl.remove window_owners packed;
      (match Hashtbl.find_opt owned_windows owner with
       | Some children ->
           let remaining = List.filter (fun child -> child <> packed) children in
           if remaining = [] then Hashtbl.remove owned_windows owner
           else Hashtbl.replace owned_windows owner remaining
       | None -> ())
  | None -> ()

(* Forget a window that has actually been destroyed: detach it from its
   current owner, then recursively drop its own owned children (which the
   native destroy also removes). Reparenting/detaching uses only
   [detach_window_from_owner_locked] so a window keeps its own children. *)
let rec forget_window_ownership_locked packed =
  detach_window_from_owner_locked packed;
  match Hashtbl.find_opt owned_windows packed with
  | Some children ->
      Hashtbl.remove owned_windows packed;
      List.iter
        (fun child ->
           if Hashtbl.find_opt window_owners child = Some packed then
             Hashtbl.remove window_owners child;
           forget_window_ownership_locked child)
        children
  | None -> ()

let forget_window_ownership packed =
  with_ownership_lock (fun () -> forget_window_ownership_locked packed)

let owned_windows_of packed =
  with_ownership_lock (fun () ->
      Option.value ~default:[] (Hashtbl.find_opt owned_windows packed))

let clear_destroyed () =
  List.iter (fun cell -> Atomic.set cell Packed_set.empty) destroyed_sets;
  with_window_close_lock (fun () ->
      Hashtbl.reset window_close_callbacks;
      pending_window_close_releases := [])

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
  clear_destroyed ();
  clear_window_ownership ()

let end_session () =
  current_epoch := 0;
  clear_destroyed ();
  clear_window_ownership ()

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
let media_player_of_rid rid = media_player_of_packed (handle_of_rid rid)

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
let media_player_to_rid handle =
  rid_of_packed_with destroyed_media_players (media_player_to_packed handle)

let window_raw_rid handle = raw_rid_of_packed (window_to_packed handle)
let widget_raw_rid handle = raw_rid_of_packed (widget_to_packed handle)
let font_raw_rid handle = raw_rid_of_packed (font_to_packed handle)
let texture_raw_rid handle = raw_rid_of_packed (texture_to_packed handle)
let document_raw_rid handle = raw_rid_of_packed (document_to_packed handle)
let xml_node_raw_rid handle = raw_rid_of_packed (xml_node_to_packed handle)
let shader_raw_rid handle = raw_rid_of_packed (shader_to_packed handle)
let resource_raw_rid handle = raw_rid_of_packed (resource_to_packed handle)
let timer_raw_rid handle = raw_rid_of_packed (timer_to_packed handle)
let media_player_raw_rid handle = raw_rid_of_packed (media_player_to_packed handle)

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
let is_valid_media_player handle =
  is_valid_with destroyed_media_players (media_player_to_packed handle)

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
let mark_media_player_destroyed handle =
  mark_destroyed destroyed_media_players (media_player_to_packed handle)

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
