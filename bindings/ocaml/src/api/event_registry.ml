type key =
  | Widget of Raven_common.Types.rid * string
  | Window of Raven_common.Types.rid * string
  | Global of string

type slot = {
  handler : Obj.t option Atomic.t;
  active : int Atomic.t;
  (* Set under the registry mutex before an entry is removed. The removal
     order is: clear [handler], set [closed], then read [active]. *)
  closed : bool Atomic.t;
}

let get slot = Atomic.get slot.handler

let mutex = Mutex.create ()

let with_lock function_ =
  Mutex.lock mutex;
  Fun.protect ~finally:(fun () -> Mutex.unlock mutex) function_

(* Lock-free active pin. The callback increments [active], then checks
   [closed]. Removal clears [handler], sets [closed], then reads [active]
   (under [mutex], which only serializes removals). With sequentially
   consistent atomics:
   - if the callback sees [closed = false], it pinned before removal
     published [closed], so the removal sees [active > 0] and retires the
     entry for the callback's duration;
   - if it sees [closed = true], [handler] was already cleared, so the
     callback body observes [None] and does not touch the user handler.
   The mutex is therefore never taken on the event dispatch path, including
   [Events.Core.on_frame]. *)
let with_active slot function_ =
  ignore (Atomic.fetch_and_add slot.active 1);
  if Atomic.get slot.closed then begin
    ignore (Atomic.fetch_and_add slot.active (-1));
    function_ ()
  end else
    Fun.protect
      ~finally:(fun () -> ignore (Atomic.fetch_and_add slot.active (-1)))
      function_

type entry = {
  id : int;
  mutable token : int;
  installed : bool Atomic.t;
  slot : slot;
  callback : Obj.t;
  install : Obj.t -> unit;
}

let table : (key, entry) Hashtbl.t = Hashtbl.create 64
let retired : (int, entry) Hashtbl.t = Hashtbl.create 16

(* Secondary index from a widget/window rid to its keys, so forgetting one
   destroyed object does not scan (or natively validate) the whole table. *)
type object_key =
  | Object_widget of Raven_common.Types.rid
  | Object_window of Raven_common.Types.rid

let object_of_key = function
  | Widget (rid, _) -> Some (Object_widget rid)
  | Window (rid, _) -> Some (Object_window rid)
  | Global _ -> None

let by_object : (object_key, key list) Hashtbl.t = Hashtbl.create 16

let index_add_locked key =
  match object_of_key key with
  | None -> ()
  | Some object_key ->
      let keys = Option.value ~default:[] (Hashtbl.find_opt by_object object_key) in
      if not (List.mem key keys) then
        Hashtbl.replace by_object object_key (key :: keys)

let index_remove_locked key =
  match object_of_key key with
  | None -> ()
  | Some object_key ->
      (match Hashtbl.find_opt by_object object_key with
       | None -> ()
       | Some keys ->
           let remaining = List.filter (fun existing -> existing <> key) keys in
           if remaining = [] then Hashtbl.remove by_object object_key
           else Hashtbl.replace by_object object_key remaining)

let remove_entry_locked key =
  match Hashtbl.find_opt table key with
  | None -> ()
  | Some entry ->
      (* The object is gone: release the handler slot so a subscription that
         still holds the entry does not keep the handler closure alive. The
         order (handler, then closed, then active) is what makes the
         lock-free pin in [with_active] safe. *)
      Atomic.set entry.slot.handler None;
      Atomic.set entry.slot.closed true;
      Hashtbl.remove table key;
      index_remove_locked key;
      if Atomic.get entry.slot.active > 0 then
        Hashtbl.replace retired entry.id entry

let next_token = ref 0
let next_entry_id = ref 0

let sweep_retired_locked () =
  Hashtbl.filter_map_inplace
    (fun _id entry ->
       if Atomic.get entry.slot.active > 0 then Some entry else None)
    retired

let valid_key = function
  | Widget (rid, _) -> Raw_widget.rwidget_is_valid rid
  | Window (rid, _) -> Raw_window.rwindow_is_valid rid
  | Global _ -> true

let rebind ?widget_type key ~make_callback ~install handler =
  if not (Raw_core.ris_ui_thread ()) then
    invalid_arg "Events: subscribe on the UI thread after Core.init";
  if not (valid_key key) then
    (* The object is gone: installing would be refused, and adding the
       entry would keep a later rebind from installing. *)
    Subscription.create (fun () -> ())
  else begin
    (match widget_type, key with
     | Some expected, Widget (rid, _) ->
         let actual =
           Types.Widget_type.of_int (Raw_widget.rwidget_get_type rid)
         in
         if actual <> expected then
           invalid_arg
             "Events: the widget type does not match this subscription"
     | _ -> ());
    let entry, token, needs_install =
      with_lock (fun () ->
          sweep_retired_locked ();
          let entry =
            match Hashtbl.find_opt table key with
            | Some entry -> entry
            | None ->
                let slot =
                  { handler = Atomic.make None; active = Atomic.make 0;
                    closed = Atomic.make false }
                in
                incr next_entry_id;
                let entry = {
                  id = !next_entry_id;
                  token = 0;
                  installed = Atomic.make false;
                  slot;
                  callback = make_callback slot;
                  install;
                } in
                Hashtbl.replace table key entry;
                index_add_locked key;
                entry
          in
          incr next_token;
          let token = !next_token in
          entry.token <- token;
          (* The slot is set before the native pointer: a callback that fires
             immediately already sees the handler. *)
          Atomic.set entry.slot.handler (Some handler);
          let needs_install = not (Atomic.get entry.installed) in
          (entry, token, needs_install))
    in
    (* Install outside the lock: a refused handle reports through the error
       callback, which may call back into this module. The entry (and so the
       callback Raven is about to store) stays reachable here and in the table.
       The stable callback is installed once per entry: a rebind only swaps the
       slot, instead of allocating a new Ctypes trampoline each time. *)
    if needs_install then begin
      entry.install entry.callback;
      (* [install] is a foreign call: it can be refused (unknown handle)
         without raising. Mark installed only when the call ran on the UI
         thread; the entry guard above already ensures that on this path. *)
      if Raw_core.ris_ui_thread () then Atomic.set entry.installed true
    end;
    Subscription.create (fun () ->
        with_lock (fun () ->
            if entry.token = token then
              Atomic.set entry.slot.handler None))
  end

let prune () =
  (* Raven's validity lookups are pure today, but they are still foreign
     calls: keep them out of the lock so a future error report cannot call
     back into this module while it is held. Snapshot the entry id too so a
     replacement installed while the checks run is not removed as stale. *)
  let entries =
    with_lock (fun () ->
        sweep_retired_locked ();
        Hashtbl.fold
          (fun key entry entries -> (key, entry.id) :: entries)
          table [])
  in
  let stale =
    List.filter (fun (key, _id) -> not (valid_key key)) entries
  in
  if stale <> [] then
    with_lock (fun () ->
        sweep_retired_locked ();
        List.iter
          (fun (key, id) ->
             match Hashtbl.find_opt table key with
             | Some entry when entry.id = id -> remove_entry_locked key
             | _ -> ())
          stale)

(* Forgets the entries of one explicitly destroyed object without scanning
   unrelated keys or calling Raven's validity checks. The caller marks the
   handle destroyed first; a callback already in flight stays reachable. *)
let forget_object object_key =
  with_lock (fun () ->
      sweep_retired_locked ();
      match Hashtbl.find_opt by_object object_key with
      | None -> ()
      | Some keys ->
          Hashtbl.remove by_object object_key;
          List.iter remove_entry_locked keys)

let forget_widget rid = forget_object (Object_widget rid)
let forget_window rid = forget_object (Object_window rid)

let clear () =
  with_lock (fun () ->
      sweep_retired_locked ();
      Hashtbl.iter
        (fun _ entry ->
           Atomic.set entry.slot.handler None;
           Atomic.set entry.slot.closed true)
        retired;
      Hashtbl.iter (fun _ entry ->
          Atomic.set entry.slot.handler None;
          Atomic.set entry.slot.closed true;
          if Atomic.get entry.slot.active > 0 then
            Hashtbl.replace retired entry.id entry) table;
      Hashtbl.reset table;
      Hashtbl.reset by_object)

let count () = with_lock (fun () -> Hashtbl.length table)

let callback key =
  with_lock (fun () ->
      match Hashtbl.find_opt table key with
      | Some entry -> Some entry.callback
      | None -> None)
