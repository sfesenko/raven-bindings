type key =
  | Widget of Raven_common.Types.rid * string
  | Window of Raven_common.Types.rid * string
  | Global of string

type entry = {
  mutable token : int;
  installed : bool Atomic.t;
  slot : Obj.t option Atomic.t;
  callback : Obj.t;
  install : Obj.t -> unit;
}

let mutex = Mutex.create ()

let table : (key, entry) Hashtbl.t = Hashtbl.create 64

let next_token = ref 0

let with_lock function_ =
  Mutex.lock mutex;
  Fun.protect ~finally:(fun () -> Mutex.unlock mutex) function_

let valid_key = function
  | Widget (rid, _) -> Raw_widget.rwidget_is_valid rid
  | Window (rid, _) -> Raw_window.rwindow_is_valid rid
  | Global _ -> true

let rebind key ~make_callback ~install handler =
  if not (Raw_core.ris_ui_thread ()) then
    invalid_arg "Events: subscribe on the UI thread after Core.init";
  if not (valid_key key) then
    (* The object is gone: installing would be refused, and adding the
       entry would keep a later rebind from installing. *)
    Subscription.create (fun () -> ())
  else begin
    let entry, token, needs_install =
      with_lock (fun () ->
          let entry =
            match Hashtbl.find_opt table key with
            | Some entry -> entry
            | None ->
                let slot = Atomic.make None in
                let entry = {
                  token = 0;
                  installed = Atomic.make false;
                  slot;
                  callback = make_callback slot;
                  install;
                } in
                Hashtbl.replace table key entry;
                entry
          in
          incr next_token;
          let token = !next_token in
          entry.token <- token;
          (* The slot is set before the native pointer: a callback that fires
             immediately already sees the handler. *)
          Atomic.set entry.slot (Some handler);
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
            if entry.token = token then Atomic.set entry.slot None))
  end

let prune () =
  (* Raven's validity lookups are pure today, but they are still foreign
     calls: keep them out of the lock so a future error report cannot call
     back into this module while it is held. *)
  let keys =
    with_lock (fun () ->
        Hashtbl.fold (fun key _ keys -> key :: keys) table [])
  in
  let stale = List.filter (fun key -> not (valid_key key)) keys in
  if stale <> [] then
    with_lock (fun () ->
        List.iter (fun key ->
            match Hashtbl.find_opt table key with
            | Some entry ->
                (* The object is gone: release the handler slot so a
                   subscription that still holds the entry does not keep
                   the handler closure alive. *)
                Atomic.set entry.slot None;
                Hashtbl.remove table key
            | None -> ()) stale)

let clear () =
  with_lock (fun () -> Hashtbl.reset table)

let count () = with_lock (fun () -> Hashtbl.length table)

let callback key =
  with_lock (fun () ->
      match Hashtbl.find_opt table key with
      | Some entry -> Some entry.callback
      | None -> None)
