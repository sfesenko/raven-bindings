(* Conversions between raw handles and the session-tagged handles of the
   idiomatic API. [Internal_handles] is generated from the shared handle table:
   it defines the typed handle conversions, session epoch, destroyed sets and
   validity helpers. A typed handle is one unboxed int:
     (session_epoch << 32) | rid
   The handlers below keep the rest of the lifecycle and event machinery. *)
include Internal_handles

(* Range-checked conversions between OCaml ints and the C unsigned types of
   generated wrappers. Arguments are checked before the native call and
   results before they reach OCaml; out-of-range values are programmer errors
   and raise Invalid_argument without touching Raven's last error. *)
(* [size_t_of_int] and [uint64_of_int] take an OCaml [int], so values above
   [max_int] cannot occur; only negative values need a range check. The
   reverse conversions compare against [max_int] before narrowing. *)
let size_t_of_int ?what value =
  let what = Option.value ~default:"size_t" what in
  if value < 0 then
    invalid_arg (what ^ ": size_t value is out of OCaml int range");
  Unsigned.Size_t.of_int value

let int_of_size_t ?what value =
  let what = Option.value ~default:"size_t" what in
  if Unsigned.Size_t.compare value (Unsigned.Size_t.of_int max_int) > 0 then
    invalid_arg (what ^ ": size_t result exceeds OCaml int range");
  Unsigned.Size_t.to_int value

let uint64_of_int ?what value =
  let what = Option.value ~default:"uint64" what in
  if value < 0 then
    invalid_arg (what ^ ": uint64 value is out of OCaml int range");
  Unsigned.UInt64.of_int value

let int_of_uint64 ?what value =
  let what = Option.value ~default:"uint64" what in
  if Unsigned.UInt64.compare value (Unsigned.UInt64.of_int max_int) > 0 then
    invalid_arg (what ^ ": uint64 result exceeds OCaml int range");
  Unsigned.UInt64.to_int value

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
