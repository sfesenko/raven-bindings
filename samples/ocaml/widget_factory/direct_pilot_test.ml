(* The direct static stubs: functions the static implementation calls through a
   hand-written C stub instead of Cstubs. They run Raven with the OCaml runtime
   lock released, so that an error callback can take it. *)

open Raven.Raw

let check name condition =
  if not condition then failwith ("direct pilot: " ^ name)

let () =
  if not (Core.rinit Types.r_backend_null) then failwith "direct pilot: rinit";

  (* The state file of the test is a temporary one, not the one of the user. *)
  let state_file = Filename.temp_file "raven-direct-pilot" ".ini" in
  Window.rstate_set_path (Some state_file);

  (* Texts that may be NULL: the static implementation reads and writes them
     through Cstubs with a string_opt view. *)
  check "Ricon_get_name out of range" (Resources.ricon_get_name (-1) = None);
  check "Ricon_get_name in range"
    (Resources.ricon_get_count () > 0 && Resources.ricon_get_name 0 <> None);
  Window.rstate_set_string "direct-pilot" None;
  check "Rstate_get_string without a value nor a fallback"
    (Window.rstate_get_string "direct-pilot" None = None);
  Window.rstate_set_string "direct-pilot" (Some "value");
  check "Rstate_get_string" (Window.rstate_get_string "direct-pilot" None = Some "value");

  check "Rget_version" (String.length (Core.rget_version ()) > 0);

  let label = Controls.rlabel_create "hello" in
  check "Rlabel_create" (label <> Types.r_invalid_id);
  check "Rlabel_get_text" (Controls.rlabel_get_text label = "hello");
  Controls.rlabel_set_text label "world";
  check "Rlabel_set_text" (Controls.rlabel_get_text label = "world");

  let window =
    Window.rwindow_create "Before" ~width:320 ~height:200 ~flags:0
  in
  check "Rwindow_create" (window <> Types.r_invalid_id);
  check "Rwindow_get_title" (Window.rwindow_get_title window = "Before");
  Window.rwindow_set_title window "After";
  let width, height = Window.rwindow_get_size window in
  check "Rwindow_get_size" (width = 320 && height = 200);
  check "Rwindow_set_title" (Window.rwindow_get_title window = "After");

  (* An invalid handle makes Raven report an error while the direct stub is in
     its blocking section: the error callback runs, and the process does not
     deadlock on the runtime lock. *)
  let errors = ref 0 in
  Core.error_set_callback (Some (fun _code _severity _detail -> incr errors));
  Gc.full_major ();
  Controls.rlabel_set_text Types.r_invalid_id "no such label";
  check "Rlabel_set_text error callback" (!errors > 0);
  Window.rwindow_set_title Types.r_invalid_id "no such window";
  check "Rwindow_set_title error callback" (!errors > 1);
  ignore (Controls.rlabel_get_text Types.r_invalid_id);
  check "Rlabel_get_text error callback" (!errors > 2);
  ignore (Window.rwindow_get_title Types.r_invalid_id);
  check "Rwindow_get_title error callback" (!errors > 3);
  Core.error_set_callback None;

  Core.action_unbind "not-bound";
  Window.rwindow_destroy window;
  Core.rshutdown ();
  if Sys.file_exists state_file then Sys.remove state_file;
  print_endline "direct pilot: ok"
