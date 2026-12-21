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
  forget_window_ownership (window_to_packed handle);
  release_window_close_hook (window_raw_rid handle);
  if Raw_core.ris_initialized () && Raw_core.ris_ui_thread () then
    Event_registry.forget_window (window_raw_rid handle)

(* ---------------------------------------------------------------------------
   Typed lifecycle helpers shared by generated wrappers and hand wrappers.
   Destroy/clear calls are low-frequency: they are allowed one post-call
   native validity/read-back check to confirm Raven actually performed the
   operation before invalidating client handles and pruning event entries.
   All other typed wrappers stay client-side checks only.
   ------------------------------------------------------------------------- *)

let require_ui_thread what =
  if not (Raw_core.ris_ui_thread ()) then
    invalid_arg
      (what ^ ": must be called on the UI thread after Core.init")

(* A Rid packs its handle kind in the top four bits of the low 32 bits:
   windows 1, widgets 2, tree items 6 (see Raven's core/handle.h). *)
let handle_type_tag rid =
  (Unsigned.UInt32.to_int rid lsr 28) land 0xf

let tree_item_handle_type = 6
let widget_handle_type = 2
let window_handle_type = 1
let tray_handle_type = 11
let pdf_document_handle_type = 12

let is_tree_item_rid rid = handle_type_tag rid = tree_item_handle_type
let is_widget_rid rid = handle_type_tag rid = widget_handle_type
let is_window_rid rid = handle_type_tag rid = window_handle_type
let is_tray_rid rid = handle_type_tag rid = tray_handle_type
let is_pdf_document_rid rid = handle_type_tag rid = pdf_document_handle_type

let raw_widget_native_valid rid =
  if is_tree_item_rid rid then Raw_controls.rtree_item_is_valid rid
  else if is_widget_rid rid then Raw_widget.rwidget_is_valid rid
  else false

let widget_native_is_valid handle =
  raw_widget_native_valid (widget_raw_rid handle)

let raw_widget_children rid =
  let count = Raw_widget.rwidget_get_child_count rid in
  let rec loop index acc =
    if index >= count then List.rev acc
    else
      let child = Raw_widget.rwidget_get_child rid index in
      let acc = if is_valid_rid child then child :: acc else acc in
      loop (index + 1) acc
  in
  loop 0 []

let collect_widget_subtrees ?exclude roots =
  let seen = Hashtbl.create 16 in
  let acc = ref [] in
  let excluded rid =
    match exclude with
    | Some excluded -> rid = excluded
    | None -> false
  in
  let add rid =
    if is_valid_rid rid && not (excluded rid) then begin
      let key = Unsigned.UInt32.to_int rid in
      if not (Hashtbl.mem seen key) then begin
        Hashtbl.add seen key ();
        acc := rid :: !acc
      end
    end
  in
  let rec visit_widget rid =
    if is_valid_rid rid && not (excluded rid)
       && not (Hashtbl.mem seen (Unsigned.UInt32.to_int rid)) then begin
      add rid;
      if Raw_widget.rwidget_get_type rid
         = Types.Widget_type.to_int Types.Widget_type.Tree_view then
        visit_tree_view rid;
      List.iter visit_widget (raw_widget_children rid)
    end
  and visit_tree_view rid =
    let count = Raw_controls.rtree_view_get_item_count rid in
    for index = 0 to count - 1 do
      visit_tree_item (Raw_controls.rtree_view_get_item rid index)
    done
  and visit_tree_item rid =
    if is_valid_rid rid && not (excluded rid)
       && not (Hashtbl.mem seen (Unsigned.UInt32.to_int rid)) then begin
      add rid;
      let count = Raw_controls.rtree_item_get_child_count rid in
      for index = 0 to count - 1 do
        visit_tree_item (Raw_controls.rtree_item_get_child rid index)
      done
    end
  in
  List.iter visit_widget roots;
  List.rev !acc

let collect_widget_subtree ?exclude root =
  collect_widget_subtrees ?exclude [root]

let collect_widget_children_subtrees parent =
  collect_widget_subtrees (raw_widget_children parent)

let collect_tree_item_subtree root =
  let seen = Hashtbl.create 16 in
  let acc = ref [] in
  let rec visit rid =
    if is_valid_rid rid
       && not (Hashtbl.mem seen (Unsigned.UInt32.to_int rid)) then begin
      Hashtbl.add seen (Unsigned.UInt32.to_int rid) ();
      acc := rid :: !acc;
      let count = Raw_controls.rtree_item_get_child_count rid in
      for index = 0 to count - 1 do
        visit (Raw_controls.rtree_item_get_child rid index)
      done
    end
  in
  visit root;
  List.rev !acc

let collect_tree_items_of_view tree_view =
  let seen = Hashtbl.create 16 in
  let acc = ref [] in
  let rec visit rid =
    if is_valid_rid rid
       && not (Hashtbl.mem seen (Unsigned.UInt32.to_int rid)) then begin
      Hashtbl.add seen (Unsigned.UInt32.to_int rid) ();
      acc := rid :: !acc;
      let count = Raw_controls.rtree_item_get_child_count rid in
      for index = 0 to count - 1 do
        visit (Raw_controls.rtree_item_get_child rid index)
      done
    end
  in
  let count = Raw_controls.rtree_view_get_item_count tree_view in
  for index = 0 to count - 1 do
    visit (Raw_controls.rtree_view_get_item tree_view index)
  done;
  List.rev !acc

let is_single_child_widget_type rid =
  let kind = Raw_widget.rwidget_get_type rid in
  List.exists
    (fun type_ -> Types.Widget_type.to_int type_ = kind)
    [ Types.Widget_type.Border; Types.Widget_type.Size_box;
      Types.Widget_type.Expander; Types.Widget_type.Button;
      Types.Widget_type.Background_blur ]

let collect_replaced_children parent replacement =
  if is_widget_rid parent && is_single_child_widget_type parent then
    collect_widget_subtrees ~exclude:replacement
      (List.filter (fun child -> child <> replacement)
         (raw_widget_children parent))
  else []

let mark_widget_raw_destroyed rid =
  if is_valid_rid rid then begin
    let handle = widget_of_rid rid in
    mark_widget_destroyed handle;
    if Raw_core.ris_initialized () && Raw_core.ris_ui_thread () then
      Event_registry.forget_widget rid
  end

let prune_widget_rids rids =
  List.iter mark_widget_raw_destroyed rids

let prune_destroyed_widget_rids rids =
  List.iter
    (fun rid ->
       if not (raw_widget_native_valid rid) then mark_widget_raw_destroyed rid)
    rids

let prune_destroyed_widgets = prune_destroyed_widget_rids

let destroy_widget handle =
  if is_valid_widget handle then begin
    let raw = widget_raw_rid handle in
    if is_tree_item_rid raw then begin
      require_ui_thread "Widget.destroy";
      let stale = collect_tree_item_subtree raw in
      Raw_controls.rtree_item_destroy raw;
      if not (Raw_controls.rtree_item_is_valid raw) then
        prune_widget_rids stale
    end else if is_widget_rid raw then begin
      require_ui_thread "Widget.destroy";
      let stale = collect_widget_subtree raw in
      Raw_widget.rwidget_destroy raw;
      if not (Raw_widget.rwidget_is_valid raw) then
        prune_widget_rids stale
    end
  end

let destroy_tree_item handle =
  if is_valid_widget handle then begin
    let raw = widget_raw_rid handle in
    if is_tree_item_rid raw then begin
      require_ui_thread "Controls.tree_item_destroy";
      let stale = collect_tree_item_subtree raw in
      Raw_controls.rtree_item_destroy raw;
      if not (Raw_controls.rtree_item_is_valid raw) then
        prune_widget_rids stale
    end
  end

let clear_widget_children handle =
  if is_valid_widget handle then begin
    let raw = widget_raw_rid handle in
    if is_widget_rid raw then begin
      require_ui_thread "Widget.clear_children";
      let stale = collect_widget_children_subtrees raw in
      Raw_widget.rwidget_clear_children raw;
      prune_destroyed_widget_rids stale
    end
  end

let clear_tree_view_items handle =
  if is_valid_widget handle then begin
    let raw = widget_raw_rid handle in
    if is_widget_rid raw then begin
      require_ui_thread "Controls.tree_view_clear_items";
      let stale = collect_tree_items_of_view raw in
      Raw_controls.rtree_view_clear_items raw;
      if Raw_controls.rtree_view_get_item_count raw = 0 then
        prune_widget_rids stale
    end
  end

let destroy_font handle =
  if is_valid_font handle then begin
    require_ui_thread "Resources.font_destroy";
    let raw = font_raw_rid handle in
    Raw_resources.rfont_destroy raw;
    if not (Raw_resources.rfont_is_valid raw) then
      mark_font_destroyed handle
  end

let destroy_texture handle =
  if is_valid_texture handle then begin
    require_ui_thread "Resources.texture_destroy";
    let raw = texture_raw_rid handle in
    Raw_resources.rtexture_destroy raw;
    if not (Raw_resources.rtexture_is_valid raw) then
      mark_texture_destroyed handle
  end

let destroy_shader handle =
  if is_valid_shader handle then begin
    require_ui_thread "Shader.destroy";
    let raw = shader_raw_rid handle in
    Raw_shader.rshader_destroy raw;
    if not (Raw_shader.rshader_is_valid raw) then
      mark_shader_destroyed handle
  end

let destroy_tray handle =
  if is_valid_resource handle then begin
    require_ui_thread "Shell.tray_destroy";
    let raw = resource_raw_rid handle in
    if is_tray_rid raw then begin
      Raw_shell.rtray_destroy raw;
      if not (Raw_shell.rtray_is_valid raw) then
        mark_resource_destroyed handle
    end
  end

(* PDF documents expose no validity query: deleting a live handle always
   removes it, so this path marks after the guarded native call. A non-PDF
   resource is refused by the type check before the call, so a tray handle
   is left untouched. *)
let destroy_pdf_document handle =
  if is_valid_resource handle then begin
    require_ui_thread "Controls.pdf_document_delete";
    let raw = resource_raw_rid handle in
    if is_pdf_document_rid raw then begin
      Raw_controls.rpdf_document_delete raw;
      mark_resource_destroyed handle
    end
  end

let destroy_document handle =
  if is_valid_document handle then begin
    require_ui_thread "Xml.document_destroy";
    let raw = document_raw_rid handle in
    Raw_xml.rxml_document_destroy raw;
    if not (Raw_xml.rxml_document_is_valid raw) then
      mark_document_destroyed handle
  end

(* Window ownership: the native call stores the relation before asking the
   platform; some backends return false for an unsupported platform hook but
   still keep the owner. Track what [Rwindow_get_owner] reports. *)
let set_window_owner ~window ~owner =
  let raw_window = window_raw_rid window in
  let expected =
    match owner with
    | None -> Raven_common.Types.r_invalid_id
    | Some owner -> window_raw_rid owner
  in
  require_ui_thread "Window.set_owner";
  let result = Raw_window.rwindow_set_owner ~window:raw_window ~owner:expected in
  if Raw_window.rwindow_get_owner raw_window = expected then begin
    let child = window_to_packed window in
    let owner_packed =
      match owner with
      | Some owner when is_valid_window owner -> Some (window_to_packed owner)
      | _ -> None
    in
    with_ownership_lock (fun () ->
        detach_window_from_owner_locked child;
        match owner_packed with
        | Some owner ->
            Hashtbl.replace window_owners child owner;
            let children =
              Option.value ~default:[] (Hashtbl.find_opt owned_windows owner)
            in
            if not (List.mem child children) then
              Hashtbl.replace owned_windows owner (child :: children)
        | None -> ())
  end;
  result

let mark_window_raw_destroyed raw =
  if is_valid_rid raw then begin
    let handle = window_of_rid raw in
    after_window_destroy handle
  end

let prune_window_roots windows widgets =
  List.iter mark_window_raw_destroyed windows;
  prune_widget_rids widgets

let collect_window_roots raw root_is_valid =
  let visited = Hashtbl.create 8 in
  let windows = ref [] in
  let widgets = ref [] in
  let widget_seen = Hashtbl.create 32 in
  let add_widget_tree root =
    List.iter
      (fun rid ->
         let key = Unsigned.UInt32.to_int rid in
         if not (Hashtbl.mem widget_seen key) then begin
           Hashtbl.add widget_seen key ();
           widgets := rid :: !widgets
         end)
      (collect_widget_subtree root)
  in
  let rec visit root rid =
    if is_valid_rid rid
       && not (Hashtbl.mem visited (Unsigned.UInt32.to_int rid)) then begin
      let valid = Raw_window.rwindow_is_valid rid in
      if valid || root then begin
        Hashtbl.add visited (Unsigned.UInt32.to_int rid) ();
        windows := rid :: !windows;
        if valid then begin
          let content = Raw_window.rwindow_get_content rid in
          if is_valid_rid content then add_widget_tree content;
          let island = Raw_shell.rwindow_get_island rid in
          if is_valid_rid island then add_widget_tree island;
          let popup_count = Raw_window.rwindow_get_popup_count rid in
          for index = 0 to popup_count - 1 do
            let popup = Raw_window.rwindow_get_popup rid index in
            if is_valid_rid popup then add_widget_tree popup
          done;
          let packed = window_to_packed (window_of_rid rid) in
          List.iter
            (fun child_packed ->
               let child_raw = raw_rid_of_packed child_packed in
               if is_valid_rid child_raw then visit false child_raw)
            (owned_windows_of packed)
        end
      end
    end
  in
  if is_valid_rid raw then visit root_is_valid raw;
  (List.rev !windows, List.rev !widgets)

let destroy_window window =
  if is_valid_window window then begin
    require_ui_thread "Window.destroy";
    let raw = window_raw_rid window in
    let windows, widgets = collect_window_roots raw true in
    Raw_window.rwindow_destroy raw;
    if not (Raw_window.rwindow_is_valid raw) then
      prune_window_roots windows widgets;
    flush_window_close_hooks ()
  end

(* A native-owned window (inspector, floating dock panel) keeps Raven's own
   close callback, which may move widgets elsewhere before destroying the
   window. Check native validity again so live reparented widgets are not
   marked destroyed. *)
let prune_destroyed_window_roots windows widgets =
  List.iter
    (fun rid ->
       if not (Raw_window.rwindow_is_valid rid) then
         mark_window_raw_destroyed rid)
    windows;
  prune_destroyed_widget_rids widgets

let close_window window =
  if is_valid_window window then begin
    let raw = window_raw_rid window in
    let windows, widgets = collect_window_roots raw true in
    Raw_window.rwindow_close raw;
    if not (Raw_window.rwindow_is_valid raw) && is_valid_window window then
      prune_destroyed_window_roots windows widgets;
    flush_window_close_hooks ()
  end

let prune_window_tree_raw raw =
  let windows, widgets = collect_window_roots raw true in
  prune_window_roots windows widgets

let make_window_close_callback raw_window =
  (* Capture a fresh heap token so ocamlopt cannot share or hoist this
     callback into a static closure. Ctypes ties the native trampoline's
     finalizer to the callback closure, so a static callback would leak one
     native closure per window. *)
  let heap_token = Sys.opaque_identity (ref raw_window) in
  fun raw_window _user ->
    ignore (Sys.opaque_identity heap_token);
    with_window_close_lock (fun () -> incr window_close_depth);
    Fun.protect
      ~finally:(fun () ->
        with_window_close_lock (fun () -> decr window_close_depth))
      (fun () ->
        prune_window_tree_raw raw_window;
        1)

let install_window_close_hook handle =
  if is_valid_window handle then begin
    flush_window_close_hooks ();
    let raw = window_raw_rid handle in
    let key = Unsigned.UInt32.to_int raw in
    let installed =
      with_window_close_lock (fun () ->
          match Hashtbl.find_opt window_close_callbacks key with
          | Some _ -> true
          | None -> false)
    in
    if not installed then begin
      let callback = make_window_close_callback raw in
      with_window_close_lock (fun () ->
          Hashtbl.replace window_close_callbacks key callback);
      try
        Raw_window.rwindow_set_close_callback raw (Some callback) Ctypes.null
      with exn ->
        with_window_close_lock (fun () ->
            match Hashtbl.find_opt window_close_callbacks key with
            | Some current when current == callback ->
                Hashtbl.remove window_close_callbacks key
            | _ -> ());
        raise exn
    end
  end

let set_window_content ~window ~widget =
  if is_valid_window window && is_valid_widget widget then begin
    require_ui_thread "Window.set_content";
    let raw_window = window_raw_rid window in
    let raw_widget = widget_raw_rid widget in
    let previous = Raw_window.rwindow_get_content raw_window in
    let stale =
      if previous = raw_widget || not (is_valid_rid previous) then []
      else collect_widget_subtree ~exclude:raw_widget previous
    in
    Raw_window.rwindow_set_content ~window:raw_window ~widget:raw_widget;
    if Raw_window.rwindow_get_content raw_window = raw_widget then
      prune_widget_rids stale
  end

let clear_window_content window =
  if is_valid_window window then begin
    require_ui_thread "Window.clear_content";
    let raw = window_raw_rid window in
    let previous = Raw_window.rwindow_get_content raw in
    let stale =
      if is_valid_rid previous then collect_widget_subtree previous else []
    in
    Raw_window.rwindow_set_content
      ~window:raw ~widget:Raven_common.Types.r_invalid_id;
    let content = Raw_window.rwindow_get_content raw in
    if Raw_window.rwindow_is_valid raw && not (is_valid_rid content) then
      prune_widget_rids stale
  end

let set_window_island ~window ~widget =
  if is_valid_window window
     && (match widget with None -> true | Some widget -> is_valid_widget widget)
  then begin
    require_ui_thread "Shell.window_set_island";
    let raw_window = window_raw_rid window in
    let replacement =
      match widget with
      | None -> Raven_common.Types.r_invalid_id
      | Some widget -> widget_raw_rid widget
    in
    let previous = Raw_shell.rwindow_get_island raw_window in
    let stale =
      if previous = replacement || not (is_valid_rid previous) then []
      else collect_widget_subtree ~exclude:replacement previous
    in
    Raw_shell.rwindow_set_island ~window:raw_window ~widget:replacement;
    if Raw_shell.rwindow_get_island raw_window = replacement then
      prune_widget_rids stale
  end
