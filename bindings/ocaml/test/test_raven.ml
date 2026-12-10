(* Regression tests of the OCaml binding. This file runs against the dynamic
   implementation (test/dune) and, copied, against the static one
   (test/static/dune).

   Dynamic: RAVEN_LIBRARY=/path/to/libraven.so dune runtest
   Static:  PKG_CONFIG_PATH=/path/to/raven-static/lib/pkgconfig \
            RAVEN_STATIC_TESTS=1 dune runtest

   Each rule is disabled when its variable is missing, so that a build tree
   without Raven still builds. *)

open Raven

let failures = ref 0

let check name condition =
  if condition then Printf.printf "ok   %s\n%!" name
  else begin
    incr failures;
    Printf.printf "FAIL %s\n%!" name
  end

(* Compile-time checks: the resource handle kinds are distinct. *)
let _font_destroy : Types.font -> unit = Resources.font_destroy
let _texture_destroy : Types.texture -> unit = Resources.texture_destroy
let _document_destroy : Types.document -> unit = Xml.document_destroy
let _font_set : widget:Types.widget -> font:Types.font option -> unit = Widget.set_font
let _theme_font : Types.font -> unit = Style.theme_set_font
let _wallpaper : unit -> Types.texture option = Style.theme_get_wallpaper

(* The generated callback type of the raw layer: a text that may be NULL
   arrives as None. *)
let _system_web_view_result : Raw.Types.r_system_web_view_result_callback =
 fun _view result error _user_data ->
  ignore (result : string option);
  ignore (error : string option)

(* Runs frames until the predicate holds: timers and posted work run in them. *)
let frames ?(limit = 500) predicate =
  let rec loop remaining =
    if predicate () then true
    else if remaining = 0 then false
    else begin
      ignore (Core.draw_frame ());
      Unix.sleepf 0.002;
      loop (remaining - 1)
    end
  in
  loop limit

let () =
  let desc = {
    Core.default_init_desc with
    Core.app_name = "Raven OCaml tests";
    backend = Types.Backend.Null;
    headless = true;
  } in
  (match Core.init ~desc () with
   | Ok () -> ()
   | Error error ->
       Printf.printf "FAIL init: %s\n%!" (Error.to_string error);
       exit 1);

  (* The state file of the test is a temporary one, not the one of the user. *)
  let state_file = Filename.temp_file "raven-ocaml-test" ".ini" in
  Window.state_set_path (Some state_file);

  (* The idiomatic API: handles, typed enums, options and results. *)
  check "get_version is a string" (String.length (Core.get_version ()) > 0);
  check "draw_frame runs" (Core.draw_frame () = true);
  check "is_running is a bool" (Core.is_running () = true);
  check "widget find of an unknown name is None"
    (match Window.create_from_xml
             "<Window Title='find' Width='120' Height='80'><Label Name='first' Text='one'/></Window>" with
     | Ok window ->
         let missing = Widget.find window "absent" = None in
         let found =
           match Widget.find window "first" with
           | Some widget -> Controls.label_get_text widget = "one"
           | None -> false
         in
         Window.destroy window;
         missing && found
     | Error _ -> false);
  check "Window.create returns a handle"
    (match Window.create "created" ~width:240 ~height:160 with
     | Ok window ->
         let size = Window.size window in
         Window.destroy window;
         size = (240, 160)
     | Error _ -> false);
  check "Window.set_owner takes a window option"
    (match Window.create "owner" ~width:100 ~height:80,
           Window.create "owned" ~width:100 ~height:80 with
     | Ok owner, Ok owned ->
         ignore (Window.set_owner ~window:owned ~owner:(Some owner));
         let got =
           match Window.get_owner owned with
           | Some got ->
               Raw.Handle.window_to_rid got = Raw.Handle.window_to_rid owner
           | None -> false
         in
         ignore (Window.set_owner ~window:owned ~owner:None);
         let detached = Window.get_owner owned = None in
         Window.destroy owned;
         Window.destroy owner;
         got && detached
     | _ -> false);
  check "Raven.Raw.Handle round-trips a window"
    (match Window.create "raw-handle" ~width:100 ~height:80 with
     | Ok window ->
         let rid = Raw.Handle.window_to_rid window in
         let same = Raw.Handle.window_to_rid (Raw.Handle.window_of_rid rid) = rid in
         Window.destroy window;
         same
     | Error _ -> false);
  check "Raven.Raw.Handle round-trips a font"
    (let font = Resources.font_get_default () in
     let rid = Raw.Handle.font_to_rid font in
     Raw.Handle.font_to_rid (Raw.Handle.font_of_rid rid) = rid);
  check "Xml.node_add_child and node_add_xml take a node"
    (match Xml.document_create "Window" with
     | Error _ -> false
     | Ok document ->
         let added =
           match Xml.document_get_root document with
           | None -> false
           | Some root ->
               (match Xml.node_add_child root "Button" (-1) with
                | Ok node -> Xml.node_get_tag node = "Button"
                | Error _ -> false)
               && (match Xml.node_add_xml root "<Label Text='x'/>" (-1) with
                   | Ok node -> Xml.node_get_tag node = "Label"
                   | Error _ -> false)
         in
         Xml.document_destroy document;
         added);
  check "tree_view_add_item accepts a top-level item"
    (match Widget.create Types.Widget_type.Tree_view with
     | Error _ -> false
     | Ok tree ->
         (match Controls.tree_view_add_item ~tree_view:tree ~parent_item:None "top" with
          | Ok item ->
              Controls.tree_view_get_item_count tree = 1
              && Controls.tree_item_get_parent item = None
          | Error _ -> false));
  check "dock_area_add_panel accepts the whole area"
    (match Shell.dock_area_create (), Widget.create Types.Widget_type.Label with
     | Ok area, Ok panel ->
         Shell.dock_area_add_panel ~area ~panel "panel"
           Types.Dock_side.Left None 0.5;
         true
     | _ -> false);
  Style.theme_set_wallpaper None;
  check "theme_get_wallpaper is an option" (Style.theme_get_wallpaper () = None);
  check "tray_create returns a result (compile-time)"
    (ignore (Shell.tray_create () : (Types.resource, Error.t) result); true);
  check "Testing.test_find accepts a window target"
    (match Window.create_from_xml
             "<Window Title='testing' Width='120' Height='80'><Label Name='x' Text='y'/></Window>" with
     | Error _ -> false
     | Ok window ->
         let found =
           match Testing.test_find (Types.Window_target window) "x" with
           | Some widget -> Controls.label_get_text widget = "y"
           | None -> false
         in
         Window.destroy window;
         found);
  check "Xml.node_get_widget returns the window target"
    (match Xml.document_create "Window" with
     | Error _ -> false
     | Ok document ->
         let found =
           match Xml.document_create_window document with
           | Error _ -> false
           | Ok window ->
               let built =
                 match Xml.document_get_root document with
                 | None -> false
                 | Some root ->
                     (match Xml.node_get_widget root with
                      | Some (Types.Window_target got) ->
                          Raw.Handle.window_to_rid got = Raw.Handle.window_to_rid window
                      | _ -> false)
               in
               Window.destroy window;
               built
         in
         Xml.document_destroy document;
         found);
  check "Window.get_content and Widget.get_parent are options"
    (match Window.create "content" ~width:100 ~height:80 with
     | Error _ -> false
     | Ok window ->
       let before = Window.get_content window = None in
       (match Widget.create Types.Widget_type.Label with
        | Error _ ->
            Window.destroy window;
            false
        | Ok label ->
            Window.set_content ~window ~widget:label;
            let content =
              match Window.get_content window with
              | Some content -> Widget.equal content label
              | None -> false
            in
            let no_parent = Widget.get_parent label = None in
            let no_child = Widget.get_child label 0 = None in
            Window.destroy window;
            before && content && no_parent && no_child));
  check "Widget_ref re-finds across a replaced widget"
    (match Window.create_from_xml
             "<Window Title='ref' Width='120' Height='80'><Label Name='target' Text='one'/></Window>" with
     | Error _ -> false
     | Ok window ->
         let reference = Widget_ref.create window "target" in
         let first =
           match Widget_ref.get reference with
           | Some widget -> Controls.label_get_text widget = "one"
           | None -> false
         in
         (match Controls.label_create "two" with
          | Error _ ->
              Window.destroy window;
              false
          | Ok replacement ->
              Widget.set_name replacement "target";
              Window.set_content ~window ~widget:replacement;
              let second =
                match Widget_ref.get reference with
                | Some widget -> Controls.label_get_text widget = "two"
                | None -> false
              in
              let missing = Widget_ref.get (Widget_ref.create window "absent") = None in
              let raises =
                try
                  ignore (Widget_ref.get_exn (Widget_ref.create window "absent"));
                  false
                with Failure _ -> true
              in
              Window.destroy window;
              first && second && missing && raises));
  check "custom measure sizes the widget"
    (match Window.create "custom" ~width:200 ~height:120,
           Widget.create Types.Widget_type.Custom with
     | Ok window, Ok widget ->
         Widget.slot_set_halign widget Types.Rh_align.Left;
         Widget.slot_set_valign widget Types.Rv_align.Top;
         Window.set_content ~window ~widget;
         let measures = ref 0 in
         let subscription =
           Custom.on_measure widget (fun () ->
               incr measures;
               40.0, 20.0)
         in
         ignore (Core.draw_frame ());
         let _, _, width, height = Widget.get_rect widget in
         Gc.full_major ();
         Gc.compact ();
         Widget.invalidate widget;
         ignore (Core.draw_frame ());
         let survived = !measures >= 2 in
         let before = !measures in
         Subscription.dispose subscription;
         Widget.invalidate widget;
         ignore (Core.draw_frame ());
         let stopped = !measures = before in
         Window.destroy window;
         Float.abs (width -. 40.0) <= 1.0
         && Float.abs (height -. 20.0) <= 1.0
         && survived
         && stopped
     | _ -> false);
  check "custom paint fires and unsubscribes"
    (match Window.create "custom-paint" ~width:200 ~height:120,
           Widget.create Types.Widget_type.Custom with
     | Ok window, Ok widget ->
         Window.set_content ~window ~widget;
         let paints = ref 0 in
         let subscription =
           Custom.on_paint widget (fun painter ~width ~height ->
               incr paints;
               Painter.rect painter
                 { Rect.x = 0.0
                 ; y = 0.0
                 ; width
                 ; height
                 }
                 ~radius:4.0
                 { Color.r = 1.0
                 ; g = 0.0
                 ; b = 0.0
                 ; a = 1.0
                 })
         in
         Widget.invalidate widget;
         ignore (Core.draw_frame ());
         let fired = !paints > 0 in
         Gc.full_major ();
         Gc.compact ();
         Widget.invalidate widget;
         ignore (Core.draw_frame ());
         let survived = !paints > 1 in
         let before = !paints in
         Subscription.dispose subscription;
         Widget.invalidate widget;
         ignore (Core.draw_frame ());
         let stopped = !paints = before in
         Window.destroy window;
         fired && survived && stopped
     | _ -> false);
  check "button event fires and unsubscribes"
    (match Window.create_from_xml
             "<Window Title='event' Width='120' Height='80'><Button Name='button' Text='go'/></Window>" with
     | Error _ -> false
     | Ok window ->
         (match Widget.find window "button" with
          | None ->
              Window.destroy window;
              false
          | Some button ->
              let clicks = ref 0 in
              let subscription =
                Events.Button.on_clicked button (fun () -> incr clicks)
              in
              ignore (Testing.test_click button);
              let fired = !clicks = 1 in
              Gc.full_major ();
              Gc.compact ();
              ignore (Testing.test_click button);
              let survived = !clicks = 2 in
              let before = !clicks in
              Subscription.dispose subscription;
              ignore (Testing.test_click button);
              let stopped = !clicks = before in
              let stale = ref 0 in
              let current = ref 0 in
              let old =
                Events.Button.on_clicked button (fun () -> incr stale)
              in
              let fresh =
                Events.Button.on_clicked button (fun () -> incr current)
              in
              Subscription.dispose old;
              ignore (Testing.test_click button);
              let rebound = !stale = 0 && !current = 1 in
              Subscription.dispose fresh;
              Window.destroy window;
              fired && survived && stopped && rebound));
  check "checkbox event receives the new state"
    (match Widget.create Types.Widget_type.Checkbox, Window.create "event-check" ~width:120 ~height:80 with
     | Ok checkbox, Ok window ->
         Window.set_content ~window ~widget:checkbox;
         let changed = ref None in
         let subscription =
           Events.Checkbox.on_changed checkbox (fun value -> changed := Some value)
         in
         ignore (Testing.test_click checkbox);
         let fired = !changed = Some true in
         Subscription.dispose subscription;
         Window.destroy window;
         fired
     | _ -> false);
  check "window close event receives and returns the decision"
    (match Window.create "event-close" ~width:120 ~height:80 with
     | Error _ -> false
     | Ok window ->
         let closed = ref false in
         let subscription =
           Events.Window.on_close window (fun () ->
               closed := true;
               false)
         in
         let callback =
           match Events.Test.window window "close" with
           | Some callback ->
               (Obj.obj callback : Raw.Types.r_window_close_callback)
           | None -> fun _ _ -> 1
         in
         let allowed = callback (Raw.Handle.window_to_rid window) Ctypes.null in
         Subscription.dispose subscription;
         Window.destroy window;
         !closed && allowed = 0);
  check "frame event fires"
    (let frames = ref 0 in
     let subscription = Events.Core.on_frame (fun _ -> incr frames) in
     ignore (Core.draw_frame ());
     let fired = !frames > 0 in
     Subscription.dispose subscription;
     fired);
  check "device reset event is installed"
    (let resets = ref 0 in
     let subscription =
       Events.Core.on_device_reset (fun () -> incr resets)
     in
     let callback =
       match Events.Test.global "device_reset" with
       | Some callback -> (Obj.obj callback : Raw.Types.r_device_reset_callback)
       | None -> fun _ -> ()
     in
     callback Ctypes.null;
     Subscription.dispose subscription;
     !resets = 1);
  check "xml reload event receives the path and result"
    (let reloads = ref [] in
     let subscription =
       Events.Xml.on_reload (fun path ok -> reloads := (path, ok) :: !reloads)
     in
     let callback =
       match Events.Test.global "reload" with
       | Some callback -> (Obj.obj callback : Raw.Types.r_xml_reload_callback)
       | None -> fun _ _ _ -> ()
     in
     callback "ui.xml" 1 Ctypes.null;
     Subscription.dispose subscription;
     !reloads = [("ui.xml", true)]);
  check "font_create reports a refused buffer"
    (match Resources.font_create "not a font" with
     | Error _ -> true
     | Ok _ -> false);
  check "font_set_variant accepts None"
    (let font = Resources.font_get_default () in
     Resources.font_set_variant font Types.Font_style.Bold None;
     true);
  check "font_measure_text accepts None"
    (let width, height = Resources.font_measure_text None 12.0 "x" in
     width >= 0.0 && height >= 0.0);
  check "a creator reports a refused handle"
    (match Widget.create (Types.Widget_type.Unknown 9999) with
     | Ok _ -> false
     | Error _ -> true);

  (* Texts that may be NULL are options in the raw layer. *)
  check "ricon_get_name out of range is None"
    (Raw.Resources.ricon_get_name (-1) = None);
  check "ricon_get_name in range is Some"
    (Raw.Resources.ricon_get_count () > 0
     && Raw.Resources.ricon_get_name 0 <> None);
  Window.state_set_string "test-key" None;
  check "rstate_get_string without a value nor a fallback is None"
    (Window.state_get_string "test-key" None = None);
  Window.state_set_string "test-key" (Some "value");
  check "rstate_get_string is Some"
    (Window.state_get_string "test-key" None = Some "value");
  check "rstate_get_string gives the fallback"
    (Window.state_get_string "test-missing-key" (Some "fallback")
     = Some "fallback");
  check "rlanguage_for_file of an unknown extension is None"
    (Text_editor.language_for_file "README.no-such-language" = None);

  (* The raw layer keeps the C shape and the Ctypes helpers. *)
  check "Raw.Helpers.text of NULL is the empty string"
    (Raw.Helpers.text (Ctypes.from_voidp Ctypes.char Ctypes.null) = "");
  check "Raw.Helpers.with_c_string"
    (Raw.Helpers.with_c_string "abc" (fun pointer -> Raw.Helpers.text pointer) = "abc");
  let function_type = Ctypes.(int @-> returning int) in
  let pointer =
    Raw.Helpers.funptr ~runtime_lock:false function_type (fun value -> value + 1)
  in
  Gc.full_major ();
  let callable =
    Ctypes.coerce (Ctypes.static_funptr function_type)
      (Foreign.funptr function_type) pointer
  in
  check "Raw.Helpers.funptr survives a major GC" (callable 41 = 42);
  check "rtimezone_get_offset takes NULL for the system zone"
    (Locale.timezone_get_offset None 0.0
     = Locale.timezone_get_offset (Some "") 0.0);
  (match Window.create "raw" ~width:320 ~height:200
           ~flags:Types.Window_flags.hidden with
   | Ok window ->
       check "get_size returns a tuple" (Window.get_size window = (320, 200));
       check "set_topmost takes a bool (compile-time)"
         (ignore (Window.set_topmost window true : bool); true);
       Window.destroy window
   | Error _ -> check "get_size returns a tuple" false);
  (* A text carries its length: the size_t is computed by the binding. The
     formatter returns the text unchanged when it is already formatted, which
     only holds when the length is the string length. *)
  (match Script.format "let x = 1;\n" None with
   | Some formatted -> check "script format computes the length" (formatted = "let x = 1;\n")
   | None -> check "script format computes the length" false);

  (* Actions: the subscription keeps the OCaml handler alive until unbind. *)
  let fired = ref 0 in
  (match Action.bind "test.action" (fun _sender _action -> incr fired) with
   | Ok subscription ->
       Action.fire "test.action" ();
       Gc.full_major ();
       Gc.compact ();
       Action.fire "test.action" ();
       Subscription.dispose subscription;
       check "Action.bind keeps the handler alive" (!fired = 2)
   | Error _ -> check "Action.bind keeps the handler alive" false);

  let rebound = ref 0 in
  (match Action.bind "test.rebind" (fun _ _ -> incr rebound) with
   | Error _ -> check "an old Action subscription keeps the new binding" false
   | Ok first ->
       (match Action.bind "test.rebind" (fun _ _ -> rebound := !rebound + 10) with
        | Error _ ->
            Subscription.dispose first;
            check "an old Action subscription keeps the new binding" false
        | Ok second ->
            Subscription.dispose first;
            Action.fire "test.rebind" ();
            check "an old Action subscription keeps the new binding" (!rebound = 10);
            Subscription.dispose second));
  let reentrant_calls = ref 0 in
  let inner = ref None in
  (match Action.bind "test.reentrant" (fun _ _ ->
       let subscription =
         match Action.bind "test.reentrant.inner" (fun _ _ -> incr reentrant_calls) with
         | Ok subscription -> subscription
         | Error _ -> failwith "Action.bind failed in a handler"
       in
       inner := Some subscription;
       Action.fire "test.reentrant.inner" ())
   with
   | Error _ -> check "an Action handler can bind another action" false
   | Ok subscription ->
       Action.fire "test.reentrant" ();
       let fired = !reentrant_calls = 1 in
       (match !inner with Some inner -> Subscription.dispose inner | None -> ());
       Subscription.dispose subscription;
       Action.fire "test.reentrant.inner" ();
       check "an Action handler can bind another action"
         (fired && !reentrant_calls = 1));
  let default_calls = ref 0 in
  let default = Action.set_default_handler (fun _sender _action -> incr default_calls) in
  Action.fire "test.default" ();
  let default_fired = !default_calls = 1 in
  Subscription.dispose default;
  Action.fire "test.default" ();
  check "default action handler is replaceable and disposable"
    (default_fired && !default_calls = 1);
  (* A default subscription from a previous session must not match the first
     handler of the next one: [Action.clear] bumps the identity. *)
  Action.clear ();
  let stale_calls = ref 0 in
  let stale = Action.set_default_handler (fun _ _ -> incr stale_calls) in
  Action.clear ();
  let fresh_calls = ref 0 in
  let fresh = Action.set_default_handler (fun _ _ -> incr fresh_calls) in
  Subscription.dispose stale;
  Action.fire "test.default.after-clear" ();
  let stale_ok = !stale_calls = 0 && !fresh_calls = 1 in
  Subscription.dispose fresh;
  check "a stale default subscription stays stale after Action.clear" stale_ok;
  let disposed = ref 0 in
  let once = Subscription.create (fun () -> incr disposed) in
  Subscription.dispose once;
  Subscription.dispose once;
  check "Subscription.dispose is idempotent" (!disposed = 1);

  (* A timer handler is retained by the binding: a full GC does not collect it. *)
  let ticks = ref 0 in
  (match Core.timer_start 0.0 ~repeating:false (fun () -> incr ticks) with
   | Ok timer ->
       Gc.full_major ();
       Gc.compact ();
       check "timer fires after a major GC" (frames (fun () -> !ticks > 0));
       Core.timer_stop timer
   | Error _ -> check "timer fires after a major GC" false);

  (* So is the error callback. *)
  let errors = ref 0 in
  Error.set_callback (Some (fun _error -> incr errors));
  Gc.full_major ();
  Gc.compact ();
  Raw.Window.rwindow_set_title Raw.Types.r_invalid_id "no such window";
  check "error callback fires after a major GC" (!errors > 0);
  Error.set_callback None;

  (* Error callbacks may run on worker threads while the handler is replaced
     or cleared: the native callback stays installed and reads the new slot. *)
  let reported = Atomic.make 0 in
  Error.set_callback (Some (fun _ -> ignore (Atomic.fetch_and_add reported 1)));
  let domains =
    List.init 8 (fun _ ->
        Domain.spawn (fun () ->
            for _ = 1 to 128 do
              Raw.Window.rwindow_set_title Raw.Types.r_invalid_id "worker error"
            done))
  in
  for _ = 1 to 128 do
    Error.set_callback None;
    Error.set_callback (Some (fun _ -> ignore (Atomic.fetch_and_add reported 1)))
  done;
  List.iter Domain.join domains;
  Gc.full_major ();
  Gc.compact ();
  check "worker errors survive callback replacement" (Atomic.get reported > 0);
  Error.set_callback None;
  Gc.full_major ();
  Gc.compact ();
  let before = Atomic.get reported in
  Raw.Window.rwindow_set_title Raw.Types.r_invalid_id "after clear";
  check "clearing the error callback stops reports" (Atomic.get reported = before);

  (* Raven calls task callbacks from worker threads: the binding takes the
     OCaml runtime lock and registers the thread. *)
  let done_ = Atomic.make false in
  let task : Raw.Types.r_task_callback option ref =
    ref (Some (fun _user_data -> Atomic.set done_ true))
  in
  Raw.Core.rtask_run_async !task Ctypes.null;
  check "worker callback runs" (frames (fun () -> Atomic.get done_));
  task := None;

  Core.shutdown ();
  if Sys.file_exists state_file then Sys.remove state_file;
  if !failures > 0 then begin
    Printf.printf "raven tests: %d failed\n%!" !failures;
    exit 1
  end;
  print_endline "raven tests: ok"
