type key =
  | Widget of Raven_common.Types.rid * string
  | Window of Raven_common.Types.rid * string
  | Global of string

type entry = {
  mutable token : int;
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

let rebind key ~make_callback ~install handler =
  let entry, token =
    with_lock (fun () ->
        let entry =
          match Hashtbl.find_opt table key with
          | Some entry -> entry
          | None ->
              let slot = Atomic.make None in
              let entry = {
                token = 0;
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
        (entry, token))
  in
  (* Install outside the lock: a refused handle reports through the error
     callback, which may call back into this module. The entry (and so the
     callback Raven is about to store) stays reachable here and in the table,
     and two rebinds of one key install the same callback. *)
  entry.install entry.callback;
  Subscription.create (fun () ->
      with_lock (fun () ->
          if entry.token = token then Atomic.set entry.slot None))

let valid_key = function
  | Widget (rid, _) -> Raw_widget.rwidget_is_valid rid
  | Window (rid, _) -> Raw_window.rwindow_is_valid rid
  | Global _ -> true

let prune () =
  with_lock (fun () ->
      Hashtbl.filter_map_inplace
        (fun key entry -> if valid_key key then Some entry else None)
        table)

let clear () =
  with_lock (fun () -> Hashtbl.reset table)

let count () = with_lock (fun () -> Hashtbl.length table)

let callback key =
  with_lock (fun () ->
      match Hashtbl.find_opt table key with
      | Some entry -> Some entry.callback
      | None -> None)
