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
let media_player_handle_type = 13

let is_tree_item_rid rid = handle_type_tag rid = tree_item_handle_type
let is_widget_rid rid = handle_type_tag rid = widget_handle_type
let is_window_rid rid = handle_type_tag rid = window_handle_type
let is_tray_rid rid = handle_type_tag rid = tray_handle_type
let is_pdf_document_rid rid = handle_type_tag rid = pdf_document_handle_type
let is_media_player_rid rid = handle_type_tag rid = media_player_handle_type

(* Windows observed through the typed API (created by typed constructors or
   passed to a typed window wrapper). Event-loop entry points have no window
   argument, so they snapshot open popups of these known windows before the
   native call and register closed ghost roots afterwards. Raw-only windows
   never touched by the typed API are outside this registry. *)
let known_window_mutex = Mutex.create ()

let with_known_window_lock function_ =
  Mutex.lock known_window_mutex;
  Fun.protect ~finally:(fun () -> Mutex.unlock known_window_mutex) function_

let known_windows : (int, Raven_common.Types.rid) Hashtbl.t =
  Hashtbl.create 16

let note_window_raw rid =
  if is_valid_rid rid && is_window_rid rid then begin
    let key = Unsigned.UInt32.to_int rid in
    with_known_window_lock (fun () ->
        if not (Hashtbl.mem known_windows key) then
          Hashtbl.add known_windows key rid)
  end

let track_window_rid rid =
  note_window_raw rid;
  rid

let forget_known_window_raw rid =
  if is_valid_rid rid then
    with_known_window_lock (fun () ->
        Hashtbl.remove known_windows (Unsigned.UInt32.to_int rid))

let known_window_rids () =
  with_known_window_lock (fun () ->
      Hashtbl.fold (fun _ rid acc -> rid :: acc) known_windows [])

let clear_known_windows () =
  with_known_window_lock (fun () -> Hashtbl.reset known_windows)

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
  let add_video_view_player rid =
    if Raw_widget.rwidget_get_type rid
       = Types.Widget_type.to_int Types.Widget_type.Video_view then
      let player = Raw_controls.rvideo_view_get_player rid in
      if is_valid_rid player then add player
  in
  let rec visit_widget rid =
    if is_valid_rid rid && not (excluded rid)
       && not (Hashtbl.mem seen (Unsigned.UInt32.to_int rid)) then begin
      add rid;
      add_video_view_player rid;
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

let collect_document_nodes document_raw =
  let seen = Hashtbl.create 16 in
  let acc = ref [] in
  let rec visit rid =
    if is_valid_rid rid
       && not (Hashtbl.mem seen (Unsigned.UInt32.to_int rid)) then begin
      Hashtbl.add seen (Unsigned.UInt32.to_int rid) ();
      acc := rid :: !acc;
      let count = Raw_xml.rxml_node_get_child_count rid in
      for index = 0 to count - 1 do
        visit (Raw_xml.rxml_node_get_child rid index)
      done
    end
  in
  let root = Raw_xml.rxml_document_get_root document_raw in
  if is_valid_rid root then visit root;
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

let raw_handle_native_valid rid =
  if is_media_player_rid rid then Raw_controls.rmedia_player_is_valid rid
  else raw_widget_native_valid rid

let mark_raw_handle_destroyed rid =
  if is_media_player_rid rid then
    mark_media_player_destroyed (media_player_of_rid rid)
  else
    mark_widget_raw_destroyed rid

let prune_widget_rids rids =
  List.iter mark_raw_handle_destroyed rids

let prune_destroyed_widget_rids rids =
  List.iter
    (fun rid ->
       if not (raw_handle_native_valid rid) then mark_raw_handle_destroyed rid)
    rids

let prune_destroyed_widgets = prune_destroyed_widget_rids

(* Pending lifecycle candidates. Raven destroys a window after its close
   callback returns, and removes a visible dialog ghost during a later paint.
   Handles and their callback entries are therefore only invalidated once a
   native validity check confirms the object is gone; dropping a callback
   while a native pointer may still fire would leave a use-after-free. *)
let pending_lock = Mutex.create ()

let with_pending_lock function_ =
  Mutex.lock pending_lock;
  Fun.protect ~finally:(fun () -> Mutex.unlock pending_lock) function_

let pending_close_roots :
    (Raven_common.Types.rid list * Raven_common.Types.rid list) list ref =
  ref []

let pending_ghost_widgets :
    (int, Raven_common.Types.rid * Raven_common.Types.rid) Hashtbl.t =
  Hashtbl.create 16

let root_widget_raw raw =
  let rec walk current depth =
    if depth > 65536 then current
    else
      let parent = Raw_widget.rwidget_get_parent current in
      if is_valid_rid parent then walk parent (depth + 1) else current
  in
  walk raw 0

let clear_pending_handles () =
  with_pending_lock (fun () ->
      pending_close_roots := [];
      Hashtbl.reset pending_ghost_widgets);
  clear_known_windows ()

let pending_ghost_count () =
  with_pending_lock (fun () -> Hashtbl.length pending_ghost_widgets)

let register_pending_widget_rids ~ghost_root rids =
  if is_valid_rid ghost_root then
    with_pending_lock (fun () ->
        List.iter
          (fun rid ->
             if is_valid_rid rid then
               Hashtbl.replace pending_ghost_widgets
                 (Unsigned.UInt32.to_int rid) (rid, ghost_root))
          rids)

let widget_within_raw ~root rid =
  let rec walk current depth =
    if depth > 65536 then false
    else if current = root then true
    else if not (is_valid_rid current) || not (is_widget_rid current) then
      false
    else
      let parent = Raw_widget.rwidget_get_parent current in
      if not (is_valid_rid parent) then false
      else walk parent (depth + 1)
  in
  walk rid 0

let process_pending_ghost_widgets () =
  let candidates =
    with_pending_lock (fun () ->
        Hashtbl.fold
          (fun key entry acc -> (key, entry) :: acc)
          pending_ghost_widgets [])
  in
  List.iter
    (fun (key, (rid, ghost_root)) ->
       let forget () =
         with_pending_lock (fun () ->
             match Hashtbl.find_opt pending_ghost_widgets key with
             | Some (current, _) when current = rid ->
                 Hashtbl.remove pending_ghost_widgets key
             | _ -> ())
       in
       if not (raw_widget_native_valid rid) then begin
         forget ();
         mark_widget_raw_destroyed rid
       end else if is_tree_item_rid rid then begin
         (* Tree items are handle tag 6, not widgets: never ask Raven for a
            widget parent or popup state with them. They cannot be
            reparented, so they leave the pending set once the ghost root is
            gone, open again, or detached from its window; an
            application-owned popup root stays native-valid after its ghost
            ends even though the popup has left the window. *)
         if not (raw_widget_native_valid ghost_root)
            || Raw_dialogs.rpopup_is_open ghost_root
            || not (is_valid_rid (Raw_widget.rwidget_get_window ghost_root))
         then forget ()
       end else begin
         (* A still-valid candidate is either a dialog ghost that Raven will
            destroy while it animates, or an application-owned popup that
            only stayed in the window as a ghost. Drop it when it was
            reparented outside the recorded ghost root, or when the popup is
            open again or detached from its window; a reparented live widget
            keeps its handle. *)
         let still_in_ghost =
           raw_widget_native_valid ghost_root
           && widget_within_raw ~root:ghost_root rid
         in
         if not still_in_ghost then forget ()
         else
           let root = root_widget_raw rid in
           if Raw_dialogs.rpopup_is_open root
              || not (is_valid_rid (Raw_widget.rwidget_get_window root))
           then forget ()
       end)
    candidates

(* Raven's last-error slot is process-global and destructive. Replacing a
   single child can destroy the parent or child, making Rwidget_add_child
   return R_INVALID_ID without recording an error. Discard any stale error
   before the call and read the fresh one immediately after it, before any
   pruning or validity query; if none was recorded, report an invalid
   handle instead of cross-attaching an unrelated earlier error. *)
let clear_last_error () = ignore (Raw_core.rerror_get_last ())

let add_child_result what rid =
  if is_valid_rid rid then Ok (widget_of_rid rid)
  else
    Error
      (match Error.get_last () with
       | Some error -> error
       | None -> Error.invalid_handle what)

let ui_ready () =
  Raw_core.ris_initialized () && Raw_core.ris_ui_thread ()

let popup_root_rids_of_window window_raw =
  if not (ui_ready ())
     || not (is_valid_rid window_raw)
     || not (is_window_rid window_raw)
     || not (Raw_window.rwindow_is_valid window_raw)
  then []
  else begin
    let seen = Hashtbl.create 16 in
    let acc = ref [] in
    let count = Raw_window.rwindow_get_popup_count window_raw in
    for index = 0 to count - 1 do
      let popup = Raw_window.rwindow_get_popup window_raw index in
      if is_valid_rid popup
         && not (Hashtbl.mem seen (Unsigned.UInt32.to_int popup)) then begin
        Hashtbl.add seen (Unsigned.UInt32.to_int popup) ();
        acc := popup :: !acc
      end
    done;
    List.rev !acc
  end

let collect_popup_widget_rids window_raw =
  let seen = Hashtbl.create 16 in
  let acc = ref [] in
  let add rid =
    if is_valid_rid rid
       && not (Hashtbl.mem seen (Unsigned.UInt32.to_int rid)) then begin
      Hashtbl.add seen (Unsigned.UInt32.to_int rid) ();
      acc := rid :: !acc
    end
  in
  List.iter
    (fun root -> List.iter add (collect_widget_subtree root))
    (popup_root_rids_of_window window_raw);
  List.rev !acc

(* A popup-close call can close several stacked popups (a lower dialog closes
   every popup above it), and its closed callbacks can add or remove widgets
   inside the closed subtree while C is still running. Snapshot every open
   popup root and subtree before the native call, then after it: prune what
   was destroyed, and register every still-native-valid closed root's current
   subtree as a pending ghost. A dialog ghost stays attached to its window
   until Raven destroys it during a paint; an application-owned popup keeps
   its handle and is dropped from the pending set once detached or reopened. *)
type popup_snapshot = {
  snapshot_root : Raven_common.Types.rid;
  snapshot_widgets : Raven_common.Types.rid list;
}

let snapshot_popup_roots_of_window window_raw =
  if not (ui_ready ())
     || not (is_valid_rid window_raw)
     || not (is_window_rid window_raw)
     || not (Raw_window.rwindow_is_valid window_raw)
  then []
  else begin
    note_window_raw window_raw;
    List.filter_map
      (fun root ->
         if raw_widget_native_valid root then
           Some {
             snapshot_root = root;
             snapshot_widgets = collect_widget_subtree root;
           }
         else None)
      (popup_root_rids_of_window window_raw)
  end

let snapshot_popups_of_window window =
  if is_valid_window window then
    snapshot_popup_roots_of_window (window_raw_rid window)
  else []

let snapshot_popups_of_window_opt = function
  | None -> []
  | Some window -> snapshot_popups_of_window window

let snapshot_popups_of_widget widget =
  if not (ui_ready ()) || not (is_valid_widget widget) then []
  else
    let raw = widget_raw_rid widget in
    if not (is_widget_rid raw) || not (raw_widget_native_valid raw) then []
    else
      let window_raw = Raw_widget.rwidget_get_window raw in
      snapshot_popup_roots_of_window window_raw

let snapshot_popups_of_target target =
  match target with
  | Types.Window_target window -> snapshot_popups_of_window window
  | Types.Widget_target widget -> snapshot_popups_of_widget widget

let snapshot_known_popups () =
  if not (ui_ready ()) then []
  else
    List.concat_map
      (fun window_raw ->
         if Raw_window.rwindow_is_valid window_raw then
           snapshot_popup_roots_of_window window_raw
         else begin
           forget_known_window_raw window_raw;
           []
         end)
      (known_window_rids ())

let snapshot_known_popups_with_window window =
  if not (ui_ready ()) then []
  else
    let window_raw = window_raw_rid window in
    let others =
      known_window_rids ()
      |> List.filter (fun raw -> raw <> window_raw)
      |> List.concat_map
           (fun raw ->
              if Raw_window.rwindow_is_valid raw then
                snapshot_popup_roots_of_window raw
              else begin
                forget_known_window_raw raw;
                []
              end)
    in
    others @ snapshot_popup_roots_of_window window_raw

let snapshot_known_popups_with_window_opt = function
  | None -> snapshot_known_popups ()
  | Some window -> snapshot_known_popups_with_window window

let finish_popup_snapshots snapshots =
  List.iter
    (fun snapshot ->
       let root = snapshot.snapshot_root in
       prune_destroyed_widget_rids snapshot.snapshot_widgets;
       if raw_widget_native_valid root
          && not (Raw_dialogs.rpopup_is_open root)
          && not (is_valid_rid (Raw_widget.rwidget_get_parent root))
       then begin
         let live =
           collect_widget_subtree root
           |> List.filter raw_widget_native_valid
         in
         register_pending_widget_rids ~ghost_root:root live
       end)
    snapshots

let with_popup_snapshot f =
  let snapshots = snapshot_known_popups () in
  Fun.protect ~finally:(fun () -> finish_popup_snapshots snapshots) f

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
      let popups = snapshot_popups_of_widget handle in
      Raw_widget.rwidget_destroy raw;
      if not (Raw_widget.rwidget_is_valid raw) then
        prune_widget_rids stale;
      finish_popup_snapshots popups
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
      let popups = snapshot_popups_of_widget handle in
      Raw_widget.rwidget_clear_children raw;
      prune_destroyed_widget_rids stale;
      finish_popup_snapshots popups
    end
  end

let clear_tree_view_items handle =
  if is_valid_widget handle then begin
    let raw = widget_raw_rid handle in
    if is_widget_rid raw then begin
      require_ui_thread "Controls.tree_view_clear_items";
      let stale = collect_tree_items_of_view raw in
      let popups = snapshot_popups_of_widget handle in
      Raw_controls.rtree_view_clear_items raw;
      if Raw_controls.rtree_view_get_item_count raw = 0 then
        prune_widget_rids stale;
      finish_popup_snapshots popups
    end
  end

let dialog_close widget result =
  if is_valid_widget widget then begin
    require_ui_thread "Dialogs.dialog_close";
    let raw = widget_raw_rid widget in
    let window_raw = Raw_widget.rwidget_get_window raw in
    let popups = snapshot_popup_roots_of_window window_raw in
    Raw_dialogs.rdialog_close raw result;
    finish_popup_snapshots popups
  end

let popup_close widget result =
  if is_valid_widget widget then begin
    require_ui_thread "Dialogs.popup_close";
    let raw = widget_raw_rid widget in
    let window_raw = Raw_widget.rwidget_get_window raw in
    let popups = snapshot_popup_roots_of_window window_raw in
    Raw_dialogs.rpopup_close raw result;
    finish_popup_snapshots popups
  end

let close_window_popups window =
  if is_valid_window window then begin
    require_ui_thread "Controls.window_close_popups";
    let raw = window_raw_rid window in
    let popups = snapshot_popup_roots_of_window raw in
    Raw_controls.rwindow_close_popups raw;
    finish_popup_snapshots popups
  end

let dock_area_close_panel ~area ~panel =
  if is_valid_widget area && is_valid_widget panel then begin
    require_ui_thread "Shell.dock_area_close_panel";
    let stale = collect_widget_subtree (widget_raw_rid panel) in
    let popups = snapshot_popups_of_widget panel in
    Raw_shell.rdock_area_close_panel
      ~area:(widget_raw_rid area) ~panel:(widget_raw_rid panel);
    prune_destroyed_widget_rids stale;
    finish_popup_snapshots popups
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

let destroy_media_player handle =
  if is_valid_media_player handle then begin
    require_ui_thread "Controls.media_player_destroy";
    let raw = media_player_raw_rid handle in
    Raw_controls.rmedia_player_destroy raw;
    if not (Raw_controls.rmedia_player_is_valid raw) then
      mark_media_player_destroyed handle
  end

let destroy_document handle =
  if is_valid_document handle then begin
    require_ui_thread "Xml.document_destroy";
    let raw = document_raw_rid handle in
    let nodes = collect_document_nodes raw in
    Raw_xml.rxml_document_destroy raw;
    if not (Raw_xml.rxml_document_is_valid raw) then begin
      mark_document_destroyed handle;
      List.iter (fun rid -> mark_xml_node_destroyed (xml_node_of_rid rid)) nodes
    end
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
    forget_known_window_raw raw;
    let handle = window_of_rid raw in
    after_window_destroy handle
  end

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

let register_pending_close raw_window =
  if Raw_window.rwindow_is_valid raw_window then begin
    let windows, widgets = collect_window_roots raw_window true in
    with_pending_lock (fun () ->
        pending_close_roots := (windows, widgets) :: !pending_close_roots)
  end

let process_pending_close_roots () =
  let records =
    with_pending_lock (fun () ->
        let records = !pending_close_roots in
        pending_close_roots := [];
        records)
  in
  List.iter
    (fun (windows, widgets) ->
       prune_destroyed_window_roots windows widgets)
    records

let prune_pending_handles () =
  if Raw_core.ris_initialized () && Raw_core.ris_ui_thread () then begin
    process_pending_close_roots ();
    process_pending_ghost_widgets ()
  end

let sweep_pending_after_window_change () =
  if Raw_core.ris_initialized () && Raw_core.ris_ui_thread () then begin
    process_pending_close_roots ();
    process_pending_ghost_widgets ()
  end

let destroy_window window =
  if is_valid_window window then begin
    require_ui_thread "Window.destroy";
    let raw = window_raw_rid window in
    let windows, widgets = collect_window_roots raw true in
    Raw_window.rwindow_destroy raw;
    if not (Raw_window.rwindow_is_valid raw) then
      prune_destroyed_window_roots windows widgets;
    (* A window owns its dialog ghosts: the native destroy removed them even
       if their pending close/ghost records have not reached a frame barrier. *)
    sweep_pending_after_window_change ();
    flush_window_close_hooks ()
  end

let close_window window =
  if is_valid_window window then begin
    let raw = window_raw_rid window in
    let windows, widgets = collect_window_roots raw true in
    Raw_window.rwindow_close raw;
    if not (Raw_window.rwindow_is_valid raw) then
      prune_destroyed_window_roots windows widgets;
    (* A close callback may have destroyed the window itself; its recorded
       candidates still need checking, and its dialog ghosts are gone too. *)
    sweep_pending_after_window_change ();
    flush_window_close_hooks ()
  end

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
        (* The close callback runs before Raven destroys the window: only
           snapshot its tree. Invalidation waits for native validity to
           confirm the destruction at a later lifecycle barrier. *)
        register_pending_close raw_window;
        1)

let install_window_close_hook handle =
  if is_valid_window handle then begin
    let raw = window_raw_rid handle in
    note_window_raw raw;
    flush_window_close_hooks ();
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
    let popups = snapshot_popup_roots_of_window raw_window in
    Raw_window.rwindow_set_content ~window:raw_window ~widget:raw_widget;
    if Raw_window.rwindow_get_content raw_window = raw_widget then
      prune_widget_rids stale;
    finish_popup_snapshots popups
  end

let clear_window_content window =
  if is_valid_window window then begin
    require_ui_thread "Window.clear_content";
    let raw = window_raw_rid window in
    let previous = Raw_window.rwindow_get_content raw in
    let stale =
      if is_valid_rid previous then collect_widget_subtree previous else []
    in
    let popups = snapshot_popup_roots_of_window raw in
    Raw_window.rwindow_set_content
      ~window:raw ~widget:Raven_common.Types.r_invalid_id;
    let content = Raw_window.rwindow_get_content raw in
    if Raw_window.rwindow_is_valid raw && not (is_valid_rid content) then
      prune_widget_rids stale;
    finish_popup_snapshots popups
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
    let popups = snapshot_popup_roots_of_window raw_window in
    Raw_shell.rwindow_set_island ~window:raw_window ~widget:replacement;
    if Raw_shell.rwindow_get_island raw_window = replacement then
      prune_widget_rids stale;
    finish_popup_snapshots popups
  end
