(* Raw versus idiomatic calls, on the same operation and the same machine.
   This is a micro-benchmark of the binding layers, not of the widget factory:
   it exists so that the cost of the idiomatic wrappers (handle conversion,
   enum conversion, result construction) can be compared with the raw calls.

   Run from this folder:
     RAVEN_LIBRARY=/path/to/libraven.so dune exec ./compare.exe
*)

open Raven

let now_ms () = Unix.gettimeofday () *. 1000.0

let time n f =
  let start = now_ms () in
  for _ = 1 to n do f () done;
  now_ms () -. start

let () =
  (match Core.init ~desc:{ Core.default_init_desc with
                           Core.backend = Types.Backend.Null;
                           Core.headless = true;
                           Core.app_name = "raven-compare" } () with
   | Ok () -> ()
   | Error error ->
       Printf.eprintf "compare: cannot start Raven: %s\n%!" (Error.to_string error);
       exit 1);

  let xml = "<Window Title='compare' Width='320' Height='200'><Label Name='x' Text='a'/></Window>" in
  let idiomatic_window =
    match Window.create_from_xml xml with
    | Ok window -> window
    | Error error ->
        Printf.eprintf "compare: %s\n%!" (Error.to_string error);
        exit 1
  in
  let raw_window =
    match Raw.Xml.rwindow_create_from_xml xml with
    | rid when rid = Raw.Types.r_invalid_id ->
        Printf.eprintf "compare: raw window refused\n%!";
        exit 1
    | rid -> rid
  in
  let idiomatic_widget =
    match Widget.find (Types.Window_target idiomatic_window) "x" with
    | Some widget -> widget
    | None -> failwith "compare: no widget"
  in
  let raw_widget = Raw.Widget.rwidget_find raw_window "x" in
  let n = 100_000 in
  let idiomatic_ms =
    time n (fun () ->
        Controls.label_set_text idiomatic_widget "bench";
        ignore (Controls.label_get_text idiomatic_widget))
  in
  let raw_ms =
    time n (fun () ->
        Raw.Controls.rlabel_set_text raw_widget "bench";
        ignore (Raw.Controls.rlabel_get_text raw_widget))
  in
  Printf.printf
    "compare: {\"impl\":\"ocaml\",\"operation\":\"label set+get\",\"iterations\":%d,\"idiomatic_ms\":%.3f,\"raw_ms\":%.3f,\"ratio\":%.3f}\n%!"
    n idiomatic_ms raw_ms (if raw_ms = 0.0 then 0.0 else idiomatic_ms /. raw_ms);
  Window.destroy idiomatic_window;
  Raw.Window.rwindow_destroy raw_window;
  Core.shutdown ()
