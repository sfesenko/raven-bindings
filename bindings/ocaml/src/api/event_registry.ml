type handler = ..

type callback = ..

(* Boxes for the built-in event shapes. Unpacking checks the constructor, so a
   handler or callback of another shape (or a private extension) yields None. *)
type handler +=
  | Unit_handler of (unit -> unit)
  | Bool_handler of (bool -> unit)
  | Float_handler of (float -> unit)
  | String_handler of (string -> unit)
  | Int_handler of (int -> unit)
  | Close_handler of (unit -> bool)
  | Resize_handler of (int -> int -> unit)
  | Reload_handler of (string -> bool -> unit)

type callback +=
  | Button_clicked_callback of Raven_common.Types.r_button_clicked_callback
  | Checkbox_changed_callback of Raven_common.Types.r_checkbox_changed_callback
  | Slider_changed_callback of Raven_common.Types.r_slider_changed_callback
  | Text_changed_callback of Raven_common.Types.r_text_changed_callback
  | Tab_changed_callback of Raven_common.Types.r_tab_changed_callback
  | List_event_callback of Raven_common.Types.r_list_event_callback
  | Window_close_callback of Raven_common.Types.r_window_close_callback
  | Window_resize_callback of Raven_common.Types.r_window_resize_callback
  | Xml_reload_callback of Raven_common.Types.r_xml_reload_callback
  | Frame_callback of Raven_common.Types.r_frame_callback
  | Device_reset_callback of Raven_common.Types.r_device_reset_callback

type ('h, 'c) event = {
  id : int;
  name : string;
  pack_handler : 'h -> handler;
  unpack_handler : handler -> 'h option;
  pack_callback : 'c -> callback;
  unpack_callback : callback -> 'c option;
}

let next_event_id = Atomic.make 0

let event ~name ~pack_handler ~unpack_handler ~pack_callback ~unpack_callback =
  let id = Atomic.fetch_and_add next_event_id 1 in
  { id; name; pack_handler; unpack_handler; pack_callback; unpack_callback }

let button_clicked_event =
  event ~name:"button.clicked"
    ~pack_handler:(fun handler -> Unit_handler handler)
    ~unpack_handler:(function Unit_handler handler -> Some handler | _ -> None)
    ~pack_callback:(fun callback -> Button_clicked_callback callback)
    ~unpack_callback:(function
      | Button_clicked_callback callback -> Some callback
      | _ -> None)

let checkbox_changed_event =
  event ~name:"checkbox.changed"
    ~pack_handler:(fun handler -> Bool_handler handler)
    ~unpack_handler:(function Bool_handler handler -> Some handler | _ -> None)
    ~pack_callback:(fun callback -> Checkbox_changed_callback callback)
    ~unpack_callback:(function
      | Checkbox_changed_callback callback -> Some callback
      | _ -> None)

let slider_changed_event =
  event ~name:"slider.changed"
    ~pack_handler:(fun handler -> Float_handler handler)
    ~unpack_handler:(function Float_handler handler -> Some handler | _ -> None)
    ~pack_callback:(fun callback -> Slider_changed_callback callback)
    ~unpack_callback:(function
      | Slider_changed_callback callback -> Some callback
      | _ -> None)

let text_input_changed_event =
  event ~name:"text_input.changed"
    ~pack_handler:(fun handler -> String_handler handler)
    ~unpack_handler:(function String_handler handler -> Some handler | _ -> None)
    ~pack_callback:(fun callback -> Text_changed_callback callback)
    ~unpack_callback:(function
      | Text_changed_callback callback -> Some callback
      | _ -> None)

let text_input_committed_event =
  event ~name:"text_input.committed"
    ~pack_handler:(fun handler -> String_handler handler)
    ~unpack_handler:(function String_handler handler -> Some handler | _ -> None)
    ~pack_callback:(fun callback -> Text_changed_callback callback)
    ~unpack_callback:(function
      | Text_changed_callback callback -> Some callback
      | _ -> None)

let tab_view_changed_event =
  event ~name:"tab_view.changed"
    ~pack_handler:(fun handler -> Int_handler handler)
    ~unpack_handler:(function Int_handler handler -> Some handler | _ -> None)
    ~pack_callback:(fun callback -> Tab_changed_callback callback)
    ~unpack_callback:(function
      | Tab_changed_callback callback -> Some callback
      | _ -> None)

let list_view_selection_changed_event =
  event ~name:"list_view.selection_changed"
    ~pack_handler:(fun handler -> Int_handler handler)
    ~unpack_handler:(function Int_handler handler -> Some handler | _ -> None)
    ~pack_callback:(fun callback -> List_event_callback callback)
    ~unpack_callback:(function
      | List_event_callback callback -> Some callback
      | _ -> None)

let window_close_event =
  event ~name:"window.close"
    ~pack_handler:(fun handler -> Close_handler handler)
    ~unpack_handler:(function Close_handler handler -> Some handler | _ -> None)
    ~pack_callback:(fun callback -> Window_close_callback callback)
    ~unpack_callback:(function
      | Window_close_callback callback -> Some callback
      | _ -> None)

let window_resize_event =
  event ~name:"window.resize"
    ~pack_handler:(fun handler -> Resize_handler handler)
    ~unpack_handler:(function Resize_handler handler -> Some handler | _ -> None)
    ~pack_callback:(fun callback -> Window_resize_callback callback)
    ~unpack_callback:(function
      | Window_resize_callback callback -> Some callback
      | _ -> None)

let xml_reload_event =
  event ~name:"xml.reload"
    ~pack_handler:(fun handler -> Reload_handler handler)
    ~unpack_handler:(function Reload_handler handler -> Some handler | _ -> None)
    ~pack_callback:(fun callback -> Xml_reload_callback callback)
    ~unpack_callback:(function
      | Xml_reload_callback callback -> Some callback
      | _ -> None)

let core_frame_event =
  event ~name:"core.frame"
    ~pack_handler:(fun handler -> Float_handler handler)
    ~unpack_handler:(function Float_handler handler -> Some handler | _ -> None)
    ~pack_callback:(fun callback -> Frame_callback callback)
    ~unpack_callback:(function
      | Frame_callback callback -> Some callback
      | _ -> None)

let core_device_reset_event =
  event ~name:"core.device_reset"
    ~pack_handler:(fun handler -> Unit_handler handler)
    ~unpack_handler:(function Unit_handler handler -> Some handler | _ -> None)
    ~pack_callback:(fun callback -> Device_reset_callback callback)
    ~unpack_callback:(function
      | Device_reset_callback callback -> Some callback
      | _ -> None)

type raw_key =
  | Widget of Raven_common.Types.rid * string
  | Window of Raven_common.Types.rid * string
  | Global of string

type ('h, 'c) key =
  | Widget_key : Raven_common.Types.rid * ('h, 'c) event -> ('h, 'c) key
  | Window_key : Raven_common.Types.rid * ('h, 'c) event -> ('h, 'c) key
  | Global_key : ('h, 'c) event -> ('h, 'c) key

let widget_key rid event = Widget_key (rid, event)
let window_key rid event = Window_key (rid, event)
let global_key event = Global_key event

let raw_key_of_key : type h c. (h, c) key -> raw_key * (h, c) event =
  function
  | Widget_key (rid, event) -> Widget (rid, event.name), event
  | Window_key (rid, event) -> Window (rid, event.name), event
  | Global_key event -> Global event.name, event

type raw_slot = {
  handler : handler option Atomic.t;
  active : int Atomic.t;
  (* Set under the registry mutex before an entry is removed. The removal
     order is: clear [handler], set [closed], then read [active]. *)
  closed : bool Atomic.t;
}

type 'h slot = {
  raw : raw_slot;
  unpack : handler -> 'h option;
}

let get slot =
  match Atomic.get slot.raw.handler with
  | None -> None
  | Some handler -> slot.unpack handler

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
  let raw = slot.raw in
  ignore (Atomic.fetch_and_add raw.active 1);
  if Atomic.get raw.closed then begin
    ignore (Atomic.fetch_and_add raw.active (-1));
    function_ ()
  end else
    Fun.protect
      ~finally:(fun () -> ignore (Atomic.fetch_and_add raw.active (-1)))
      function_

type entry = {
  id : int;
  mutable token : int;
  mutable installed : bool;
  event_id : int;
  raw_slot : raw_slot;
  callback : callback;
  install : callback -> unit;
}

let table : (raw_key, entry) Hashtbl.t = Hashtbl.create 64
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

let by_object : (object_key, raw_key list) Hashtbl.t = Hashtbl.create 16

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
      Atomic.set entry.raw_slot.handler None;
      Atomic.set entry.raw_slot.closed true;
      Hashtbl.remove table key;
      index_remove_locked key;
      if Atomic.get entry.raw_slot.active > 0 then
        Hashtbl.replace retired entry.id entry

let next_token = ref 0
let next_entry_id = ref 0

let sweep_retired_locked () =
  Hashtbl.filter_map_inplace
    (fun _id entry ->
       if Atomic.get entry.raw_slot.active > 0 then Some entry else None)
    retired

let valid_key = function
  | Widget (rid, _) -> Raw_widget.rwidget_is_valid rid
  | Window (rid, _) -> Raw_window.rwindow_is_valid rid
  | Global _ -> true

let descriptor_mismatch () =
  invalid_arg "Events: event descriptor does not match this key"

let rebind :
    type h c.
    ?widget_type:Types.Widget_type.t ->
    (h, c) key ->
    make_callback:(h slot -> c) ->
    install:(c -> unit) ->
    h ->
    Subscription.t =
 fun ?widget_type key ~make_callback ~install handler ->
  let key, event = raw_key_of_key key in
  if not (Raw_core.ris_ui_thread ()) then
    invalid_arg "Events: subscribe on the UI thread after Core.init";
  if not (valid_key key) then begin
    (* The object is gone: installing would be refused, and adding the
       entry would keep a later rebind from installing. Still validate the
       descriptor if an entry for this raw key is retained, so reusing a key
       with a different descriptor raises even after destruction. *)
    with_lock (fun () ->
        match Hashtbl.find_opt table key with
        | Some entry when entry.event_id <> event.id -> descriptor_mismatch ()
        | _ -> ());
    Subscription.create (fun () -> ())
  end else begin
    (match widget_type, key with
     | Some expected, Widget (rid, _) ->
         let actual =
           Types.Widget_type.of_int (Raw_widget.rwidget_get_type rid)
         in
         if actual <> expected then
           invalid_arg
             "Events: the widget type does not match this subscription"
     | _ -> ());
    let entry, token =
      with_lock (fun () ->
          sweep_retired_locked ();
          let entry =
            match Hashtbl.find_opt table key with
            | Some entry ->
                if entry.event_id <> event.id then descriptor_mismatch ();
                entry
            | None ->
                let raw_slot =
                  { handler = Atomic.make None; active = Atomic.make 0;
                    closed = Atomic.make false }
                in
                let slot = { raw = raw_slot; unpack = event.unpack_handler } in
                let typed_callback = make_callback slot in
                let packed_callback = event.pack_callback typed_callback in
                incr next_entry_id;
                let entry = {
                  id = !next_entry_id;
                  token = 0;
                  installed = false;
                  event_id = event.id;
                  raw_slot;
                  callback = packed_callback;
                  install =
                    (fun packed_callback ->
                       match event.unpack_callback packed_callback with
                       | Some callback -> install callback
                       | None -> descriptor_mismatch ());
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
          Atomic.set entry.raw_slot.handler (Some (event.pack_handler handler));
          (entry, token))
    in
    (* Install outside the lock: a refused handle reports through the error
       callback, which may call back into this module. The entry (and so the
       callback Raven is about to store) stays reachable here and in the table.
       The callback value is stable, and a raw setter allocates a fresh Ctypes
       trampoline on every call, so install it once per entry: later rebinds
       reuse the already-installed callback and only replace the handler slot.
       A raising install leaves [installed] false so a later rebind retries. *)
    if not entry.installed then begin
      entry.install entry.callback;
      entry.installed <- true
    end;
    Subscription.create (fun () ->
        with_lock (fun () ->
            if entry.token = token then
              Atomic.set entry.raw_slot.handler None))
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
           Atomic.set entry.raw_slot.handler None;
           Atomic.set entry.raw_slot.closed true)
        retired;
      Hashtbl.iter (fun _ entry ->
          Atomic.set entry.raw_slot.handler None;
          Atomic.set entry.raw_slot.closed true;
          if Atomic.get entry.raw_slot.active > 0 then
            Hashtbl.replace retired entry.id entry) table;
      Hashtbl.reset table;
      Hashtbl.reset by_object)

let count () = with_lock (fun () -> Hashtbl.length table)

let callback : type h c. (h, c) key -> c option =
 fun key ->
  let raw_key, event = raw_key_of_key key in
  with_lock (fun () ->
      match Hashtbl.find_opt table raw_key with
      | None -> None
      | Some entry ->
          if entry.event_id <> event.id then descriptor_mismatch ();
          event.unpack_callback entry.callback)
