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
let _pdf_document : unit -> (Types.resource, Error.t) result =
  Controls.pdf_document_create
let _effect_shader : Types.Effect.t -> Types.shader option = Shader.effect_get
let _effect_by_name : string -> Types.shader option = Shader.effect_find
let _border_effect : Types.widget -> Types.shader option =
  Shader.border_get_effect
let _find : Types.target -> string -> Types.widget option = Widget.find
let _drag_type : Types.widget -> string option -> unit =
  Controls.tree_view_set_drag_type
let _node_output :
    Types.widget -> int -> string -> string option -> int =
  Tools.node_graph_add_output
let _float_panel :
    area:Types.widget -> panel:Types.widget -> x:int -> y:int ->
    (Types.window, Error.t) result =
  Shell.dock_area_float_panel
let _context_menu : widget:Types.widget -> menu:Types.widget option -> unit =
  Widget.set_context_menu
let _font_fallback : font:Types.font -> fallback:Types.font option -> unit =
  Resources.font_set_fallback
let _map_view_set_cache_size : Types.widget -> int -> unit =
  Controls.map_view_set_cache_size
let _map_view_get_cache_usage : Types.widget -> int =
  Controls.map_view_get_cache_usage
let _script_set_limits :
    max_instructions:int -> max_depth:int -> max_memory:int -> unit =
  Script.set_limits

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

let with_animations run =
  let previous_animations = Core.get_animations_enabled () in
  let previous_step = Core.get_animation_time_step () in
  Core.set_animations_enabled true;
  Core.set_animation_time_step (1.0 /. 60.0);
  Fun.protect
    ~finally:(fun () ->
      Core.set_animation_time_step previous_step;
      Core.set_animations_enabled previous_animations)
    run

let contains_substring text needle =
  let length = String.length text and needle_length = String.length needle in
  let rec loop index =
    if index + needle_length > length then false
    else if String.sub text index needle_length = needle then true
    else loop (index + 1)
  in
  needle_length = 0 || loop 0

let weak_values_distinct left right =
  match left, right with
  | Some left, Some right ->
      (match Weak.get left 0, Weak.get right 0 with
       | Some a, Some b -> not (a == b)
       | _ -> false)
  | _ -> false

let weak_cleared = function
  | Some weak -> not (Weak.check weak 0)
  | None -> false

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
  let expected_version =
    Printf.sprintf "%d.%d.%d"
      Raven_common.Types.raven_version_major
      Raven_common.Types.raven_version_minor
      Raven_common.Types.raven_version_patch
  in
  let api_version = Raven_common.Types.raven_api_version in
  check "library version matches the headers"
    (try
       Raven_common.Helpers.validate_version
         ~expected:expected_version ~api:api_version (Core.get_version ());
       true
     with Failure _ -> false);
  check "version mismatch reports ABI guidance"
    (try
       Raven_common.Helpers.validate_version
         ~expected:expected_version ~api:api_version "9.9.9";
       false
     with Failure message ->
       contains_substring message "ABI mismatch"
       && contains_substring message expected_version
       && contains_substring message "RAVEN_LIBRARY");
  check "with_c_string keeps its copy across a compaction"
    (Raven_common.Helpers.with_c_string "hello" (fun pointer ->
         Gc.full_major ();
         Gc.compact ();
         Ctypes.string_from_ptr pointer ~length:5 = "hello"));
  check "with_floats keeps its copy across a compaction"
    (Raven_common.Helpers.with_floats [| 1.5; 2.5 |] (fun pointer ->
         Gc.full_major ();
         Gc.compact ();
         let open Ctypes in
         !@ pointer = 1.5 && !@ (pointer +@ 1) = 2.5));
  check "draw_frame runs" (Core.draw_frame () = true);
  check "is_running is a bool" (Core.is_running () = true);
  check "widget find of an unknown name is None"
    (match Window.create_from_xml
             "<Window Title='find' Width='120' Height='80'><Label Name='first' Text='one'/></Window>" with
     | Ok window ->
         let missing = Widget.find (Types.Window_target window) "absent" = None in
         let found =
           match Widget.find (Types.Window_target window) "first" with
           | Some widget -> Controls.label_get_text widget = "one"
           | None -> false
         in
         Window.destroy window;
         missing && found
     | Error _ -> false);
  check "Widget.find searches a widget subtree"
    (match Window.create_from_xml
             "<Window Title='find-widget' Width='120' Height='80'><VBox Name='box'><Button Name='button' Text='go'/></VBox></Window>" with
     | Error _ -> false
     | Ok window ->
         let found =
           match Widget.find (Types.Window_target window) "box" with
           | None -> false
           | Some box -> (
               match Widget.find (Types.Widget_target box) "button" with
               | Some button -> Widget.is_valid button
               | None -> false)
         in
         Window.destroy window;
         found);
  check "direct widget_create and widget_find preserve handles"
    (match Window.create "direct-widget" ~width:160 ~height:100 with
     | Error _ -> false
     | Ok window ->
         (match Widget.create Types.Widget_type.Label with
          | Error _ ->
              Window.destroy window;
              false
          | Ok label ->
              Widget.set_name label "direct-label";
              Window.set_content ~window ~widget:label;
              let name = "direct" ^ "-label" in
              let found =
                match Widget.find (Types.Window_target window) name with
                | Some widget -> Widget.equal widget label
                | None -> false
              in
              let valid = Widget.is_valid label in
              Window.destroy window;
              found && valid));
  check "direct slider stubs and widget_destroy preserve values"
    (match Widget.create Types.Widget_type.Slider with
     | Error _ -> false
     | Ok slider ->
         Controls.slider_set_range slider ~minimum:0.0 ~maximum:1.0;
         Controls.slider_set_value slider 0.25;
         let value = Controls.slider_get_value slider in
         let valid = Widget.is_valid slider in
         Widget.destroy slider;
         valid && not (Widget.is_valid slider)
         && Float.abs (value -. 0.25) <= 0.001);
  check "direct action_fire copies the name across a GC"
    (let fired = ref 0 in
     match
       Action.bind "ocaml.direct.action" (fun _ name ->
           Gc.full_major ();
           if name = "ocaml.direct.action" then incr fired)
     with
     | Error _ -> false
     | Ok subscription ->
         Action.fire ("ocaml." ^ "direct.action") ();
         let once = !fired = 1 in
         Subscription.dispose subscription;
         Action.fire "ocaml.direct.action" ();
         once && !fired = 1);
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
  check "Raven.Raw.Handle round-trips every typed handle"
    (let rid = Raw.Types.r_invalid_id in
     Raw.Handle.font_to_rid (Raw.Handle.font_of_rid rid) = rid
     && Raw.Handle.texture_to_rid (Raw.Handle.texture_of_rid rid) = rid
     && Raw.Handle.document_to_rid (Raw.Handle.document_of_rid rid) = rid
     && Raw.Handle.xml_node_to_rid (Raw.Handle.xml_node_of_rid rid) = rid
     && Raw.Handle.shader_to_rid (Raw.Handle.shader_of_rid rid) = rid
     && Raw.Handle.resource_to_rid (Raw.Handle.resource_of_rid rid) = rid
     && Raw.Handle.timer_to_rid (Raw.Handle.timer_of_rid rid) = rid);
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
  check "document destroy prunes root and descendant node handles"
    (match Xml.document_create "Window" with
     | Error _ -> false
     | Ok document ->
         (match Xml.document_get_root document with
          | None -> false
          | Some root ->
              (match Xml.node_add_child root "Button" (-1) with
               | Error _ -> false
               | Ok child ->
                   (match Xml.node_add_child child "Label" (-1) with
                    | Error _ -> false
                    | Ok grandchild ->
                        let errors = ref 0 in
                        Error.set_callback (Some (fun _ -> incr errors));
                        Xml.document_destroy document;
                        Error.set_callback None;
                        not (Xml.document_is_valid document)
                        && not (Xml.node_is_valid root)
                        && not (Xml.node_is_valid child)
                        && not (Xml.node_is_valid grandchild)
                        && Xml.node_get_tag root = ""
                        && Xml.node_get_tag child = ""
                        && !errors = 0))));
  check "dialog close prunes its destroyed content subtree"
    (match Window.create "dialog-parent" ~width:160 ~height:120
             ~flags:Types.Window_flags.hidden,
           Widget.create Types.Widget_type.Vbox,
           Widget.create Types.Widget_type.Label with
     | Ok window, Ok content, Ok child ->
         (match Widget.add_child ~parent:content ~child with
          | Error _ -> Window.destroy window; false
          | Ok _ ->
              Raw.Dialogs.rdialog_open
                ~window:(Raw.Handle.window_to_rid window)
                ~content:(Raw.Handle.widget_to_rid content)
                None Ctypes.null;
              let errors = ref 0 in
              Error.set_callback (Some (fun _ -> incr errors));
              Dialogs.dialog_close content 0;
              let ok =
                not (Widget.is_valid content)
                && not (Widget.is_valid child)
                && Controls.label_get_text child = ""
                && not (Dialogs.window_has_dialog window)
                && !errors = 0
              in
              Error.set_callback None;
              Window.destroy window;
              ok)
     | _ -> false);
  check "visible dialog close prunes ghost handles once the ghost is gone"
    (match Window.create "dialog-ghost" ~width:160 ~height:120,
           Widget.create Types.Widget_type.Vbox,
           Controls.button_create "ghost-button" with
     | Ok window, Ok content, Ok child ->
         with_animations (fun () ->
           match Widget.add_child ~parent:content ~child with
           | Error _ ->
               Window.destroy window;
               false
           | Ok _ ->
               Raw.Dialogs.rdialog_open
                 ~window:(Raw.Handle.window_to_rid window)
                 ~content:(Raw.Handle.widget_to_rid content)
                 None Ctypes.null;
               let opened = Dialogs.window_has_dialog window in
               let base = Testing.test_event_count () in
               let subscription, handler_weak =
                 let handler = fun () -> () in
                 let weak = Weak.create 1 in
                 Weak.set weak 0 (Some (Obj.repr handler));
                 (Events.Button.on_clicked child handler, weak)
               in
               let content_raw = Raw.Handle.widget_to_rid content in
               let errors = ref 0 in
               Error.set_callback (Some (fun _ -> incr errors));
               Dialogs.dialog_close content 0;
               Gc.full_major ();
               let during_ghost =
                 not (Dialogs.window_has_dialog window)
                 && Raw.Widget.rwidget_is_valid content_raw
                 && Widget.is_valid content
                 && Widget.is_valid child
                 && Weak.check handler_weak 0
                 && Testing.test_event_count () = base + 1
               in
               let gone =
                 frames ~limit:240 (fun () ->
                     not (Raw.Widget.rwidget_is_valid content_raw))
               in
               let pruned =
                 not (Widget.is_valid content)
                 && not (Widget.is_valid child)
                 && Raw.Handle.widget_to_rid content
                    = Raw.Types.r_invalid_id
                 && Raw.Handle.widget_to_rid child
                    = Raw.Types.r_invalid_id
                 && Testing.test_event_count () = base
                 && not (Dialogs.window_has_dialog window)
               in
               Error.set_callback None;
               Subscription.dispose subscription;
               Window.destroy window;
               opened && during_ghost && gone && pruned && !errors = 0)
     | _ -> false);
  check "dialog ghost tracks tree items without error callbacks"
    (match Window.create "dialog-tree-ghost" ~width:160 ~height:120,
           Widget.create Types.Widget_type.Vbox,
           Widget.create Types.Widget_type.Tree_view,
           Controls.button_create "tree-ghost-button" with
     | Ok window, Ok content, Ok tree, Ok child ->
         with_animations (fun () ->
           match Widget.add_child ~parent:content ~child:tree with
           | Error _ ->
               Window.destroy window;
               false
           | Ok _ ->
               (match Widget.add_child ~parent:content ~child with
                | Error _ ->
                    Window.destroy window;
                    false
                | Ok _ ->
                    (match Controls.tree_view_add_item ~tree_view:tree
                             ~parent_item:None "top" with
                     | Error _ ->
                         Window.destroy window;
                         false
                     | Ok item ->
                         let item_raw = Raw.Handle.widget_to_rid item in
                         let content_raw = Raw.Handle.widget_to_rid content in
                         Raw.Dialogs.rdialog_open
                           ~window:(Raw.Handle.window_to_rid window)
                           ~content:content_raw None Ctypes.null;
                         let opened = Dialogs.window_has_dialog window in
                         let base = Testing.test_event_count () in
                         let subscription, handler_weak =
                           let handler = fun () -> () in
                           let weak = Weak.create 1 in
                           Weak.set weak 0 (Some (Obj.repr handler));
                           (Events.Button.on_clicked child handler, weak)
                         in
                         let errors = ref 0 in
                         Error.set_callback (Some (fun _ -> incr errors));
                         Dialogs.dialog_close content 0;
                         Gc.full_major ();
                         let during_ghost =
                           not (Dialogs.window_has_dialog window)
                           && Raw.Widget.rwidget_is_valid content_raw
                           && Widget.is_valid content
                           && Widget.is_valid tree
                           && Widget.is_valid item
                           && Raw.Controls.rtree_item_is_valid item_raw
                           && Widget.is_valid child
                           && Weak.check handler_weak 0
                           && Testing.test_event_count () = base + 1
                         in
                         let gone =
                           frames ~limit:240 (fun () ->
                               not (Raw.Widget.rwidget_is_valid content_raw))
                         in
                         let pruned =
                           not (Widget.is_valid content)
                           && not (Widget.is_valid tree)
                           && not (Widget.is_valid item)
                           && not (Raw.Controls.rtree_item_is_valid item_raw)
                           && Raw.Handle.widget_to_rid item
                              = Raw.Types.r_invalid_id
                           && not (Widget.is_valid child)
                           && Raw.Handle.widget_to_rid child
                              = Raw.Types.r_invalid_id
                           && Testing.test_event_count () = base
                           && Testing.test_pending_ghost_count () = 0
                         in
                         Error.set_callback None;
                         Subscription.dispose subscription;
                         Window.destroy window;
                         opened && during_ghost && gone && pruned
                         && !errors = 0)))
     | _ -> false);
  check "stacked dialog close tracks ghosts of every closed root"
    (match Window.create "dialog-stack" ~width:160 ~height:120,
           Widget.create Types.Widget_type.Vbox,
           Widget.create Types.Widget_type.Vbox,
           Controls.button_create "lower-button",
           Controls.button_create "upper-button" with
     | Ok window, Ok lower, Ok upper, Ok lower_child, Ok upper_child ->
         with_animations (fun () ->
           match Widget.add_child ~parent:lower ~child:lower_child,
                 Widget.add_child ~parent:upper ~child:upper_child with
           | Ok _, Ok _ ->
               Raw.Dialogs.rdialog_open
                 ~window:(Raw.Handle.window_to_rid window)
                 ~content:(Raw.Handle.widget_to_rid lower)
                 None Ctypes.null;
               Raw.Dialogs.rdialog_open
                 ~window:(Raw.Handle.window_to_rid window)
                 ~content:(Raw.Handle.widget_to_rid upper)
                 None Ctypes.null;
               let opened = Dialogs.window_has_dialog window in
               let base = Testing.test_event_count () in
               let lower_sub =
                 Events.Button.on_clicked lower_child (fun () -> ())
               in
               let upper_sub =
                 Events.Button.on_clicked upper_child (fun () -> ())
               in
               let lower_raw = Raw.Handle.widget_to_rid lower in
               let upper_raw = Raw.Handle.widget_to_rid upper in
               Dialogs.dialog_close lower 0;
               let both_ghost =
                 not (Dialogs.window_has_dialog window)
                 && Raw.Widget.rwidget_is_valid lower_raw
                 && Raw.Widget.rwidget_is_valid upper_raw
                 && Widget.is_valid lower
                 && Widget.is_valid upper
                 && Widget.is_valid lower_child
                 && Widget.is_valid upper_child
                 && Testing.test_event_count () = base + 2
               in
               let gone =
                 frames ~limit:300 (fun () ->
                     not (Raw.Widget.rwidget_is_valid lower_raw)
                     && not (Raw.Widget.rwidget_is_valid upper_raw))
               in
               let pruned =
                 not (Widget.is_valid lower)
                 && not (Widget.is_valid upper)
                 && not (Widget.is_valid lower_child)
                 && not (Widget.is_valid upper_child)
                 && Raw.Handle.widget_to_rid lower = Raw.Types.r_invalid_id
                 && Raw.Handle.widget_to_rid upper = Raw.Types.r_invalid_id
                 && Raw.Handle.widget_to_rid lower_child
                    = Raw.Types.r_invalid_id
                 && Raw.Handle.widget_to_rid upper_child
                    = Raw.Types.r_invalid_id
                 && Testing.test_event_count () = base
               in
               Subscription.dispose lower_sub;
               Subscription.dispose upper_sub;
               Window.destroy window;
               opened && both_ghost && gone && pruned
           | _ ->
               Window.destroy window;
               false)
     | _ -> false);
  check "dialog closed callback child joins the tracked ghost subtree"
    (match Window.create "dialog-callback-child" ~width:160 ~height:120,
           Widget.create Types.Widget_type.Vbox,
           Controls.button_create "added-in-callback" with
     | Ok window, Ok content, Ok added ->
         with_animations (fun () ->
           let added_raw = Raw.Handle.widget_to_rid added in
           let content_raw = Raw.Handle.widget_to_rid content in
           let callback_ran = ref false in
           let closed_callback _id _result _user =
             callback_ran := true;
             Raw.Widget.rwidget_add_child
               ~parent:content_raw ~child:added_raw |> ignore
           in
           Raw.Dialogs.rdialog_open
             ~window:(Raw.Handle.window_to_rid window)
             ~content:content_raw
             (Some closed_callback) Ctypes.null;
           let opened = Dialogs.window_has_dialog window in
           let base = Testing.test_event_count () in
           let subscription =
             Events.Button.on_clicked added (fun () -> ())
           in
           Dialogs.dialog_close content 0;
           let during_ghost =
             !callback_ran
             && Widget.is_valid content
             && Widget.is_valid added
             && Testing.test_event_count () = base + 1
           in
           let gone =
             frames ~limit:240 (fun () ->
                 not (Raw.Widget.rwidget_is_valid content_raw))
           in
           let pruned =
             not (Widget.is_valid content)
             && not (Widget.is_valid added)
             && Raw.Handle.widget_to_rid added = Raw.Types.r_invalid_id
             && Testing.test_event_count () = base
           in
           Subscription.dispose subscription;
           Window.destroy window;
           opened && during_ghost && gone && pruned)
     | _ -> false);
  check "Escape and Back close tracked dialog ghosts through typed injection"
    (let run inject =
       match Window.create "dialog-input-ghost" ~width:160 ~height:120,
             Widget.create Types.Widget_type.Vbox,
             Controls.button_create "input-ghost-button" with
       | Ok window, Ok content, Ok child ->
           with_animations (fun () ->
             match Widget.add_child ~parent:content ~child with
             | Error _ ->
                 Window.destroy window;
                 false
             | Ok _ ->
                 Raw.Dialogs.rdialog_open
                   ~window:(Raw.Handle.window_to_rid window)
                   ~content:(Raw.Handle.widget_to_rid content)
                   None Ctypes.null;
                 let opened = Dialogs.window_has_dialog window in
                 let base = Testing.test_event_count () in
                 let subscription =
                   Events.Button.on_clicked child (fun () -> ())
                 in
                 let content_raw = Raw.Handle.widget_to_rid content in
                 let took = inject window in
                 let during_ghost =
                   took
                   && not (Dialogs.window_has_dialog window)
                   && Raw.Widget.rwidget_is_valid content_raw
                   && Widget.is_valid content
                   && Widget.is_valid child
                   && Testing.test_event_count () = base + 1
                 in
                 let gone =
                   frames ~limit:240 (fun () ->
                       not (Raw.Widget.rwidget_is_valid content_raw))
                 in
                 let pruned =
                   not (Widget.is_valid content)
                   && not (Widget.is_valid child)
                   && Testing.test_event_count () = base
                 in
                 Subscription.dispose subscription;
                 Window.destroy window;
                 opened && during_ghost && gone && pruned)
       | _ -> false
     in
     let escape window =
       Testing.test_key (Types.Window_target window)
         ~key:Types.Key.Escape ~modifiers:(Types.Modifier.of_int 0) <> 0
     in
     let back window = Window.inject_back window in
     run escape && run back);
  check "Window.create is known to the typed event-loop snapshot"
    (match Window.create "known-window-escape" ~width:160 ~height:120,
           Widget.create Types.Widget_type.Vbox,
           Controls.button_create "known-window-button" with
     | Ok window, Ok content, Ok child ->
         with_animations (fun () ->
           match Widget.add_child ~parent:content ~child with
           | Error _ ->
               Window.destroy window;
               false
           | Ok _ ->
               let window_raw = Raw.Handle.window_to_rid window in
               let content_raw = Raw.Handle.widget_to_rid content in
               Raw.Dialogs.rdialog_open ~window:window_raw
                 ~content:content_raw None Ctypes.null;
               let opened = Dialogs.window_has_dialog window in
               let closed = ref false in
               let subscription =
                 Events.Core.on_frame (fun _ ->
                     if not !closed then begin
                       closed := true;
                       Raw.Window.rwindow_inject_key window_raw
                         (Types.Key.to_int Types.Key.Escape) true 0;
                       if Raw.Window.rwindow_is_valid window_raw then
                         Raw.Window.rwindow_inject_key window_raw
                           (Types.Key.to_int Types.Key.Escape) false 0
                     end)
               in
               let errors = ref 0 in
               Error.set_callback (Some (fun _ -> incr errors));
               ignore (Core.draw_frame ());
               let closed_in_frame =
                 !closed && not (Dialogs.window_has_dialog window)
               in
               let gone =
                 frames ~limit:240 (fun () ->
                     not (Raw.Widget.rwidget_is_valid content_raw))
               in
               let pruned =
                 not (Widget.is_valid content)
                 && not (Widget.is_valid child)
                 && Raw.Handle.widget_to_rid content
                    = Raw.Types.r_invalid_id
                 && Raw.Handle.widget_to_rid child
                    = Raw.Types.r_invalid_id
                 && Testing.test_pending_ghost_count () = 0
               in
               Error.set_callback None;
               Subscription.dispose subscription;
               Window.destroy window;
               opened && closed_in_frame && gone && pruned && !errors = 0)
     | _ -> false);
  check "window_close_popups handles a visible popup above a dialog ghost"
    (match Window.create "close-popups-ghost" ~width:160 ~height:120,
           Widget.create Types.Widget_type.Vbox,
           Widget.create Types.Widget_type.Vbox,
           Controls.button_create "close-popups-button" with
     | Ok window, Ok dialog, Ok popup, Ok child ->
         with_animations (fun () ->
           match Widget.add_child ~parent:dialog ~child with
           | Error _ ->
               Window.destroy window;
               false
           | Ok _ ->
               Raw.Dialogs.rdialog_open
                 ~window:(Raw.Handle.window_to_rid window)
                 ~content:(Raw.Handle.widget_to_rid dialog)
                 None Ctypes.null;
               Raw.Dialogs.rpopup_open
                 ~window:(Raw.Handle.window_to_rid window)
                 ~content:(Raw.Handle.widget_to_rid popup)
                 ~x:10.0 ~y:10.0 None Ctypes.null;
               let opened = Dialogs.window_has_dialog window in
               let base = Testing.test_event_count () in
               let subscription =
                 Events.Button.on_clicked child (fun () -> ())
               in
               let dialog_raw = Raw.Handle.widget_to_rid dialog in
               let popup_raw = Raw.Handle.widget_to_rid popup in
               Controls.window_close_popups window;
               let closed_popup_ghost =
                 opened
                 && Dialogs.window_has_dialog window
                 && Widget.is_valid dialog
                 && Raw.Widget.rwidget_is_valid dialog_raw
                 && Widget.is_valid popup
                 && Raw.Widget.rwidget_is_valid popup_raw
                 && Testing.test_event_count () = base + 1
               in
               let settled =
                 frames ~limit:240 (fun () ->
                     not (Raw.Dialogs.rpopup_is_open popup_raw))
                 && Widget.is_valid popup
               in
               let dialog_open = Dialogs.window_has_dialog window in
               Dialogs.dialog_close dialog 0;
               let gone =
                 frames ~limit:240 (fun () ->
                     not (Raw.Widget.rwidget_is_valid dialog_raw))
               in
               let pruned =
                 not (Widget.is_valid dialog)
                 && not (Widget.is_valid child)
                 && Widget.is_valid popup
                 && Testing.test_event_count () = base
               in
               Subscription.dispose subscription;
               Window.destroy window;
               Widget.destroy popup;
               closed_popup_ghost && settled && dialog_open && gone && pruned)
     | _ -> false);
  check "text editor setters track closed completion popup ghosts"
    (let run close =
       match Window.create "completion-ghost" ~width:200 ~height:160,
             Widget.create Types.Widget_type.Vbox,
             Text_editor.create (Some "al") with
       | Ok window, Ok content, Ok editor ->
           with_animations (fun () ->
             match Widget.add_child ~parent:content ~child:editor with
             | Error _ ->
                 Window.destroy window;
                 false
             | Ok _ ->
                 Window.set_content ~window ~widget:content;
                 let editor_raw = Raw.Handle.widget_to_rid editor in
                 let window_raw = Raw.Handle.window_to_rid window in
                 let callback_box = ref None in
                 let callback rid prefix _user =
                   Raw.Text_editor.rtext_editor_add_completion rid
                     (prefix ^ "pha") (Some "detail")
                 in
                 callback_box := Some callback;
                 Raw.Text_editor.rtext_editor_set_completion_callback
                   editor_raw (Some callback) Ctypes.null;
                 Text_editor.set_cursor editor ~line:0 ~column:2;
                 ignore (Core.draw_frame ());
                 let errors = ref 0 in
                 Error.set_callback (Some (fun _ -> incr errors));
                 Text_editor.show_completions editor;
                 let popup_count =
                   Raw.Window.rwindow_get_popup_count window_raw
                 in
                 let popup_raw =
                   if popup_count <> 1 then Raw.Types.r_invalid_id
                   else Raw.Window.rwindow_get_popup window_raw 0
                 in
                 let open_ok =
                   popup_count = 1
                   && Raw.Widget.rwidget_is_valid popup_raw
                   && Raw.Dialogs.rpopup_is_open popup_raw
                 in
                 close editor;
                 let closed =
                   Raw.Window.rwindow_get_popup_count window_raw = 0
                   && not (Raw.Dialogs.rpopup_is_open popup_raw)
                 in
                 let tracked_ghost =
                   Testing.test_pending_ghost_count () > 0
                 in
                 let cleaned =
                   frames ~limit:240 (fun () ->
                       Testing.test_pending_ghost_count () = 0)
                   && Raw.Widget.rwidget_is_valid popup_raw
                 in
                 Raw.Text_editor.rtext_editor_set_completion_callback
                   editor_raw None Ctypes.null;
                 Error.set_callback None;
                 Window.destroy window;
                 let destroyed =
                   not (Raw.Widget.rwidget_is_valid popup_raw)
                   && Testing.test_pending_ghost_count () = 0
                 in
                 ignore (Option.is_some !callback_box);
                 open_ok && closed && tracked_ghost && cleaned
                 && destroyed && !errors = 0)
       | _ -> false
     in
     run (fun editor -> Text_editor.set_zoom editor 1.25)
     && run (fun editor -> Text_editor.set_syntax editor Types.Syntax.C));
  check "Window.destroy and Window.close prune tracked dialog ghosts immediately"
    (let run close =
       match Window.create "dialog-window-ghost" ~width:160 ~height:120,
             Widget.create Types.Widget_type.Vbox,
             Controls.button_create "window-ghost-button" with
       | Ok window, Ok content, Ok child ->
           with_animations (fun () ->
             match Widget.add_child ~parent:content ~child with
             | Error _ ->
                 Window.destroy window;
                 false
             | Ok _ ->
                 Raw.Dialogs.rdialog_open
                   ~window:(Raw.Handle.window_to_rid window)
                   ~content:(Raw.Handle.widget_to_rid content)
                   None Ctypes.null;
                 let opened = Dialogs.window_has_dialog window in
                 let base = Testing.test_event_count () in
                 let subscription =
                   Events.Button.on_clicked child (fun () -> ())
                 in
                 let content_raw = Raw.Handle.widget_to_rid content in
                 Dialogs.dialog_close content 0;
                 let tracked_ghost =
                   not (Dialogs.window_has_dialog window)
                   && Raw.Widget.rwidget_is_valid content_raw
                   && Widget.is_valid content
                   && Testing.test_event_count () = base + 1
                 in
                 close window;
                 let pruned_immediately =
                   not (Window.is_valid window)
                   && not (Widget.is_valid content)
                   && not (Widget.is_valid child)
                   && Raw.Handle.widget_to_rid content
                      = Raw.Types.r_invalid_id
                   && Raw.Handle.widget_to_rid child
                      = Raw.Types.r_invalid_id
                   && Testing.test_event_count () = base
                 in
                 Subscription.dispose subscription;
                 opened && tracked_ghost && pruned_immediately)
       | _ -> false
     in
     run Window.destroy && run Window.close);
  check "reparented widget leaves a popup ghost's pending set"
    (match Window.create "popup-ghost-reparent" ~width:160 ~height:120,
           Widget.create Types.Widget_type.Vbox,
           Widget.create Types.Widget_type.Vbox,
           Controls.button_create "reparented" with
     | Ok window, Ok content, Ok popup, Ok child ->
         with_animations (fun () ->
           match Widget.add_child ~parent:popup ~child with
           | Error _ ->
               Window.destroy window;
               Widget.destroy popup;
               false
           | Ok _ ->
               Window.set_content ~window ~widget:content;
               Raw.Dialogs.rpopup_open
                 ~window:(Raw.Handle.window_to_rid window)
                 ~content:(Raw.Handle.widget_to_rid popup)
                 ~x:10.0 ~y:10.0 None Ctypes.null;
               let opened = Window.get_popup_count window = 1 in
               Dialogs.popup_close popup 0;
               let pending = Testing.test_pending_ghost_count () >= 2 in
               (match Widget.add_child ~parent:content ~child with
                | Error _ ->
                    Window.destroy window;
                    Widget.destroy popup;
                    false
                | Ok _ ->
                    let settled =
                      frames ~limit:240 (fun () ->
                          Testing.test_pending_ghost_count () = 0)
                    in
                    let kept =
                      settled && Widget.is_valid child
                      && Widget.is_valid content
                      && Raw.Widget.rwidget_is_valid
                           (Raw.Handle.widget_to_rid popup)
                      && Window.get_popup_count window = 0
                    in
                    Window.destroy window;
                    Widget.destroy popup;
                    opened && pending && kept
                    && not (Widget.is_valid child)
                    && not (Widget.is_valid popup)))
     | _ -> false);
  check "popup snapshot of a native-dead widget adds no extra error"
    (match Widget.create Types.Widget_type.Combo_box with
     | Error _ -> false
     | Ok combo ->
         let raw = Raw.Handle.widget_to_rid combo in
         Raw.Widget.rwidget_destroy raw;
         let errors = ref 0 in
         Error.set_callback (Some (fun _ -> incr errors));
         Controls.combo_box_set_open combo true;
         Error.set_callback None;
         (* Only the native call reports its invalid handle: the popup
            snapshot must return [] before querying the dead widget window. *)
         !errors = 1 && not (Raw.Widget.rwidget_is_valid raw));
  check "detached application popup tree ghost leaves pending items"
    (match Window.create "app-popup-tree-ghost" ~width:160 ~height:120,
           Widget.create Types.Widget_type.Vbox,
           Widget.create Types.Widget_type.Tree_view with
     | Ok window, Ok popup, Ok tree ->
         with_animations (fun () ->
           match Widget.add_child ~parent:popup ~child:tree with
           | Error _ ->
               Window.destroy window;
               false
           | Ok _ ->
               (match Controls.tree_view_add_item ~tree_view:tree
                        ~parent_item:None "top" with
                | Error _ ->
                    Window.destroy window;
                    false
                | Ok item ->
                    let window_raw = Raw.Handle.window_to_rid window in
                    let popup_raw = Raw.Handle.widget_to_rid popup in
                    let tree_raw = Raw.Handle.widget_to_rid tree in
                    let item_raw = Raw.Handle.widget_to_rid item in
                    Raw.Dialogs.rpopup_open
                      ~window:window_raw ~content:popup_raw
                      ~x:10.0 ~y:10.0 None Ctypes.null;
                    let opened =
                      Raw.Window.rwindow_get_popup_count window_raw = 1
                      && Raw.Dialogs.rpopup_is_open popup_raw
                      && Widget.is_valid popup
                      && Widget.is_valid tree
                      && Widget.is_valid item
                    in
                    let errors = ref 0 in
                    Error.set_callback (Some (fun _ -> incr errors));
                    Dialogs.popup_close popup 0;
                    let during_ghost =
                      not (Raw.Dialogs.rpopup_is_open popup_raw)
                      && Raw.Widget.rwidget_is_valid popup_raw
                      && Testing.test_pending_ghost_count () > 0
                    in
                    let settled =
                      frames ~limit:240 (fun () ->
                          Testing.test_pending_ghost_count () = 0)
                    in
                    let kept =
                      settled
                      && Raw.Widget.rwidget_is_valid popup_raw
                      && Raw.Widget.rwidget_is_valid tree_raw
                      && Raw.Controls.rtree_item_is_valid item_raw
                      && Widget.is_valid popup
                      && Widget.is_valid tree
                      && Widget.is_valid item
                      && not (Raw.Dialogs.rpopup_is_open popup_raw)
                      && Raw.Window.rwindow_get_popup_count window_raw = 0
                      && Testing.test_pending_ghost_count () = 0
                    in
                    Error.set_callback None;
                    Window.destroy window;
                    let kept_after_destroy = Widget.is_valid popup in
                    Widget.destroy popup;
                    opened && during_ghost && kept && kept_after_destroy
                    && not (Widget.is_valid popup)
                    && not (Widget.is_valid tree)
                    && not (Widget.is_valid item)
                    && !errors = 0))
     | _ -> false);
  check "dock area close panel prunes its closed subtree"
    (match Shell.dock_area_create (),
           Widget.create Types.Widget_type.Vbox,
           Widget.create Types.Widget_type.Label with
     | Ok area, Ok panel, Ok child ->
         (match Widget.add_child ~parent:panel ~child with
          | Error _ -> false
          | Ok _ ->
              Shell.dock_area_add_panel ~area ~panel "panel"
                Types.Dock_side.Left None 0.5;
              let errors = ref 0 in
              Error.set_callback (Some (fun _ -> incr errors));
              Shell.dock_area_close_panel ~area ~panel;
              let ok =
                Widget.is_valid area
                && not (Widget.is_valid panel)
                && not (Widget.is_valid child)
                && !errors = 0
              in
              Error.set_callback None;
              ok)
     | _ -> false);
  check "popup close paths keep application-owned popup handles valid"
    (match Window.create "popup-parent" ~width:160 ~height:120
             ~flags:Types.Window_flags.hidden,
           Widget.create Types.Widget_type.Vbox with
     | Ok window, Ok popup ->
         let open_popup () =
           Raw.Dialogs.rpopup_open
             ~window:(Raw.Handle.window_to_rid window)
             ~content:(Raw.Handle.widget_to_rid popup)
             ~x:10.0 ~y:10.0 None Ctypes.null
         in
         let errors = ref 0 in
         Error.set_callback (Some (fun _ -> incr errors));
         open_popup ();
         Dialogs.popup_close popup 0;
         let popup_close_ok = Widget.is_valid popup in
         open_popup ();
         Controls.window_close_popups window;
         let ok =
           popup_close_ok
           && Widget.is_valid popup
           && !errors = 0
         in
         Error.set_callback None;
         Window.destroy window;
         let kept_after_destroy = Widget.is_valid popup in
         Widget.destroy popup;
         ok && kept_after_destroy && not (Widget.is_valid popup)
     | _ -> false);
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
  check "double dispose is safe and dispose-then-use is inert"
    (match Window.create "dispose" ~width:120 ~height:80 with
     | Error _ -> false
     | Ok window ->
         (match Widget.create Types.Widget_type.Label with
          | Error _ -> false
          | Ok label ->
              Widget.dispose label;
              Widget.destroy label;
              Widget.set_name label "after";
              let widget_inert =
                Widget.get_name label = "" && not (Widget.is_valid label)
              in
              let sub = Events.Window.on_resize window (fun _ _ -> ()) in
              Subscription.dispose sub;
              Window.dispose window;
              Window.destroy window;
              Window.set_title window "after";
              let window_inert =
                Window.get_title window = "" && not (Window.is_valid window)
              in
              let texture_ok =
                match
                  Resources.texture_create_from_svg
                    "<svg xmlns='http://www.w3.org/2000/svg' width='2' height='2'><rect width='2' height='2' fill='red'/></svg>"
                    2.0
                with
                | Ok texture ->
                    Resources.texture_dispose texture;
                    Resources.texture_destroy texture;
                    not (Resources.texture_is_valid texture)
                | Error _ -> false
              in
              let timer_ok =
                match
                  Core.timer_start 10.0 ~repeating:false (fun () -> ())
                with
                | Ok timer ->
                    Core.dispose_timer timer;
                    Core.timer_stop timer;
                    true
                | Error _ -> false
              in
              widget_inert && window_inert && texture_ok && timer_ok));
  check "destroyed handles are inert without native errors"
    (let errors = ref 0 in
     Error.set_callback (Some (fun _ -> incr errors));
     ignore (Error.get_last ());
     let widget_ok =
       match Widget.create Types.Widget_type.Label with
       | Error _ -> false
       | Ok label ->
           let copy = label in
           Widget.destroy label;
           Widget.destroy copy;
           Widget.set_name copy "after";
           Controls.label_set_text copy "after";
           let ok =
             Widget.get_name copy = ""
             && Controls.label_get_text copy = ""
             && not (Widget.is_valid copy)
             && Raw.Handle.widget_to_rid copy = Raw.Types.r_invalid_id
           in
           ok
     in
     let window_ok =
       match Window.create "destroyed-inert" ~width:120 ~height:80 with
       | Error _ -> false
       | Ok window ->
           let copy = window in
           Window.dispose window;
           Window.destroy copy;
           Window.set_title copy "after";
           let ok =
             Window.get_title copy = ""
             && Window.get_size copy = (0, 0)
             && not (Window.is_valid copy)
             && Raw.Handle.window_to_rid copy = Raw.Types.r_invalid_id
           in
           ok
     in
     let texture_ok =
       match
         Resources.texture_create_from_svg
           "<svg xmlns='http://www.w3.org/2000/svg' width='2' height='2'><rect width='2' height='2' fill='red'/></svg>"
           2.0
       with
       | Error _ -> false
       | Ok texture ->
           Resources.texture_destroy texture;
           Resources.texture_dispose texture;
           not (Resources.texture_is_valid texture)
           && Raw.Handle.texture_to_rid texture = Raw.Types.r_invalid_id
     in
     let document_ok =
       match Xml.document_create "Window" with
       | Error _ -> false
       | Ok document ->
           Xml.document_destroy document;
           Xml.document_destroy document;
           let ok =
             Xml.document_get_root document = None
             && not (Xml.document_is_valid document)
             && Raw.Handle.document_to_rid document = Raw.Types.r_invalid_id
           in
           ok
     in
     let pdf_ok =
       match Controls.pdf_document_create () with
       | Error _ -> false
       | Ok document ->
           Controls.pdf_document_delete document;
           Controls.pdf_document_dispose document;
           Controls.pdf_document_set_title document "after";
           let ok =
             Controls.pdf_document_get_page_count document = 0
             && Raw.Handle.resource_to_rid document = Raw.Types.r_invalid_id
           in
           ok
     in
     let tray_ok =
       match Shell.tray_create () with
       | Error _ -> true
       | Ok tray ->
           Shell.tray_destroy tray;
           Shell.tray_dispose tray;
           not (Shell.tray_is_valid tray)
           && Raw.Handle.resource_to_rid tray = Raw.Types.r_invalid_id
     in
     let timer_ok =
       match Core.timer_start 10.0 ~repeating:false (fun () -> ()) with
       | Error _ -> false
       | Ok timer ->
           Core.dispose_timer timer;
           Core.timer_stop timer;
           Raw.Handle.timer_to_rid timer = Raw.Types.r_invalid_id
     in
     let content_ok =
       match Window.create "destroyed-content" ~width:120 ~height:80 with
       | Error _ -> false
       | Ok window ->
           (match Widget.create Types.Widget_type.Label,
                  Widget.create Types.Widget_type.Label with
            | Ok old_content, Ok fresh_content ->
                Window.set_content ~window ~widget:old_content;
                Window.set_content ~window ~widget:fresh_content;
                Widget.set_name old_content "after";
                let replaced_ok =
                  Widget.get_name old_content = ""
                  && not (Widget.is_valid old_content)
                in
                let children_ok =
                  match Widget.create Types.Widget_type.Vbox,
                        Widget.create Types.Widget_type.Label with
                  | Ok parent, Ok child ->
                      let added =
                        match Widget.add_child ~parent ~child with
                        | Ok _ -> true
                        | Error _ -> false
                      in
                      Widget.clear_children parent;
                      Widget.set_name child "after";
                      let ok =
                        added
                        && Widget.get_name child = ""
                        && not (Widget.is_valid child)
                        && Widget.get_child_count parent = 0
                      in
                      Widget.destroy parent;
                      ok
                  | _ -> false
                in
                Widget.destroy fresh_content;
                Window.destroy window;
                replaced_ok && children_ok
            | _ -> false)
     in
     let reported_errors = !errors in
     let last_error = Error.get_last () in
     Error.set_callback None;
     widget_ok && window_ok && texture_ok && document_ok && pdf_ok
     && tray_ok && timer_ok && content_ok
     && reported_errors = 0 && last_error = None);
  check "Window.clear_content destroys the content"
    (match Window.create "clear-content" ~width:120 ~height:80 with
     | Error _ -> false
     | Ok window ->
         (match Controls.label_create "content" with
          | Error _ ->
              Window.destroy window;
              false
          | Ok label ->
              Window.set_content ~window ~widget:label;
              let before =
                match Window.get_content window with
                | Some content -> Widget.equal content label
                | None -> false
              in
              Window.clear_content window;
              let cleared = Window.get_content window = None in
              let destroyed = not (Widget.is_valid label) in
              Window.destroy window;
              before && cleared && destroyed));
  check "Widget_ref re-finds across a replaced widget"
    (match Window.create_from_xml
             "<Window Title='ref' Width='120' Height='80'><Label Name='target' Text='one'/></Window>" with
     | Error _ -> false
     | Ok window ->
         let reference = Widget_ref.create window "target" in
         let identity =
           Raw.Handle.window_to_rid (Widget_ref.window reference)
           = Raw.Handle.window_to_rid window
           && Widget_ref.name reference = "target"
         in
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
              Widget_ref.invalidate reference;
              let third =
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
              identity && first && second && third && missing && raises));
  check "Widget_ref.get on a destroyed window is None without an error"
    (match Window.create_from_xml
             "<Window Title='ref-gone' Width='120' Height='80'><Label Name='target' Text='one'/></Window>" with
     | Error _ -> false
     | Ok window ->
         (match Widget.find (Types.Window_target window) "target" with
          | None ->
              Window.destroy window;
              false
          | Some _ ->
              let reference = Widget_ref.create window "target" in
              ignore (Widget_ref.get reference);
              Window.destroy window;
              ignore (Error.get_last ());
              let result = Widget_ref.get reference in
              let no_error = Error.get_last () = None in
              result = None && no_error));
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
  check "a throwing custom measure keeps the last size"
    (match Window.create "custom-error" ~width:200 ~height:120,
           Widget.create Types.Widget_type.Custom with
     | Ok window, Ok widget ->
         Widget.slot_set_halign widget Types.Rh_align.Left;
         Widget.slot_set_valign widget Types.Rv_align.Top;
         Window.set_content ~window ~widget;
         let first = Custom.on_measure widget (fun () -> 40.0, 20.0) in
         ignore (Core.draw_frame ());
         let _, _, before_width, before_height = Widget.get_rect widget in
         Subscription.dispose first;
         let attempts = ref 0 in
         let throwing =
           Custom.on_measure widget (fun () ->
               incr attempts;
               failwith "measure failed")
         in
         Widget.invalidate widget;
         ignore (Core.draw_frame ());
         let _, _, width, height = Widget.get_rect widget in
         Subscription.dispose throwing;
         Window.destroy window;
         !attempts > 0
         && Float.abs (width -. before_width) <= 1.0
         && Float.abs (height -. before_height) <= 1.0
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
  check "custom paint runs every painter primitive"
    (match Window.create "custom-painters" ~width:200 ~height:120,
           Widget.create Types.Widget_type.Custom with
     | Ok window, Ok widget ->
         Window.set_content ~window ~widget;
         let texture =
           match
             Resources.texture_create_from_svg
               "<svg xmlns='http://www.w3.org/2000/svg' width='2' height='2'><rect width='2' height='2' fill='red'/></svg>"
               2.0
           with
           | Ok texture -> Some texture
           | Error _ -> None
         in
         let painted = ref false in
         let subscription =
           Custom.on_paint widget (fun painter ~width ~height ->
               let color = Color.rgba 0.5 0.5 0.5 1.0 in
               let rectangle = { Rect.x = 0.0; y = 0.0; width; height } in
               Painter.rect painter rectangle ~radius:2.0 color;
               Painter.rect_outline painter rectangle ~radius:2.0
                 ~thickness:1.0 color;
               Painter.shadow painter rectangle ~radius:2.0 ~blur:4.0 color;
               Painter.glass painter rectangle ~radius:2.0 color;
               Painter.circle painter ~x:10.0 ~y:10.0 ~radius:4.0 color;
               Painter.line painter ~x0:0.0 ~y0:0.0 ~x1:10.0 ~y1:10.0
                 ~thickness:1.0 color;
               Painter.curve painter ~x0:0.0 ~y0:0.0 ~cx0:1.0 ~cy0:1.0
                 ~cx1:2.0 ~cy1:2.0 ~x1:3.0 ~y1:3.0 ~thickness:1.0 color;
               Painter.triangle painter ~x0:0.0 ~y0:0.0 ~x1:10.0 ~y1:0.0
                 ~x2:0.0 ~y2:10.0 color;
               Painter.text painter None ~size:12.0 ~x:2.0 ~y:2.0 "x" color;
               (match texture with
                | Some texture ->
                    Painter.image painter texture rectangle ~tint:color
                | None -> ());
               Painter.push_clip painter rectangle;
               Painter.pop_clip painter;
               painted := true)
         in
         Widget.invalidate widget;
         ignore (Core.draw_frame ());
         Subscription.dispose subscription;
         (match texture with
          | Some texture -> Resources.texture_destroy texture
          | None -> ());
         Window.destroy window;
         !painted
     | _ -> false);
  check "painter use after the paint callback is rejected"
    (match Window.create "custom-paint-escape" ~width:200 ~height:120,
           Widget.create Types.Widget_type.Custom with
     | Ok window, Ok widget ->
         Window.set_content ~window ~widget;
         let escaped = ref None in
         let subscription =
           Custom.on_paint widget (fun painter ~width:_ ~height:_ ->
               if !escaped = None then escaped := Some painter)
         in
         Widget.invalidate widget;
         ignore (Core.draw_frame ());
         Subscription.dispose subscription;
         let rejected =
           match !escaped with
           | None -> false
           | Some painter ->
               (try
                  Painter.rect painter
                    { Rect.x = 0.0; y = 0.0; width = 1.0; height = 1.0 }
                    ~radius:0.0 (Color.rgba 0.0 0.0 0.0 1.0);
                  false
                with Assert_failure _ -> true)
         in
         Window.destroy window;
         rejected
     | _ -> false);
  check "custom paint disposal from another domain stops callbacks"
    (match Window.create "custom-paint-domain" ~width:200 ~height:120,
           Widget.create Types.Widget_type.Custom with
     | Ok window, Ok widget ->
         Window.set_content ~window ~widget;
         let paints = ref 0 in
         let subscription =
           Custom.on_paint widget (fun _painter ~width:_ ~height:_ ->
               incr paints)
         in
         Widget.invalidate widget;
         ignore (Core.draw_frame ());
         let fired = !paints > 0 in
         let before = !paints in
         let worker =
           Domain.spawn (fun () -> Subscription.dispose subscription)
         in
         Domain.join worker;
         Widget.invalidate widget;
         ignore (Core.draw_frame ());
         let stopped = !paints = before in
         Window.destroy window;
         fired && stopped
     | _ -> false);
  check "button event fires and unsubscribes"
    (match Window.create_from_xml
             "<Window Title='event' Width='120' Height='80'><Button Name='button' Text='go'/></Window>" with
     | Error _ -> false
     | Ok window ->
         (match Widget.find (Types.Window_target window) "button" with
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
  check "event subscriptions reject the wrong widget type"
    (match Window.create_from_xml
             "<Window Title='event-type' Width='120' Height='80'><Label Name='label' Text='x'/></Window>" with
     | Error _ -> false
     | Ok window ->
         (match Widget.find (Types.Window_target window) "label" with
          | None ->
              Window.destroy window;
              false
          | Some label ->
              let before = Testing.test_event_count () in
              let raised subscribe =
                try
                  ignore (subscribe ());
                  false
                with Invalid_argument _ -> true
              in
              let button =
                raised (fun () ->
                    Events.Button.on_clicked label (fun () -> ()))
              in
              let custom =
                raised (fun () ->
                    Custom.on_paint label
                      (fun _ ~width:_ ~height:_ -> ()))
              in
              let clean = Testing.test_event_count () = before in
              Window.destroy window;
              button && custom && clean));
  check "a button handler can dispose and subscribe again"
    (match Window.create_from_xml
             "<Window Title='event-reentrant' Width='120' Height='80'><Button Name='button' Text='go'/></Window>" with
     | Error _ -> false
     | Ok window ->
         (match Widget.find (Types.Window_target window) "button" with
          | None ->
              Window.destroy window;
              false
          | Some button ->
              let clicks = ref 0 in
              let current = ref None in
              let rec handler () =
                incr clicks;
                (match !current with
                 | Some subscription -> Subscription.dispose subscription
                 | None -> ());
                current := Some (Events.Button.on_clicked button handler)
              in
              current := Some (Events.Button.on_clicked button handler);
              ignore (Testing.test_click button);
              let reentered = !clicks = 1 in
              (match !current with
               | Some subscription -> Subscription.dispose subscription
               | None -> ());
              ignore (Testing.test_click button);
              let stopped = !clicks = 1 in
              Window.destroy window;
              reentered && stopped));
  check "event disposal from another domain stops callbacks"
    (match Window.create_from_xml
             "<Window Title='event-domain' Width='120' Height='80'><Button Name='button' Text='go'/></Window>" with
     | Error _ -> false
     | Ok window ->
         (match Widget.find (Types.Window_target window) "button" with
          | None ->
              Window.destroy window;
              false
          | Some button ->
              let clicks = Atomic.make 0 in
              let subscription =
                Events.Button.on_clicked button (fun () -> Atomic.incr clicks)
              in
              let domains =
                List.init 4 (fun _ ->
                    Domain.spawn (fun () ->
                        for _ = 1 to 64 do
                          Subscription.dispose subscription
                        done))
              in
              for _ = 1 to 64 do
                ignore (Testing.test_click button)
              done;
              List.iter Domain.join domains;
              let after = Atomic.get clicks in
              for _ = 1 to 8 do
                ignore (Testing.test_click button)
              done;
              let stopped = Atomic.get clicks = after in
              Window.destroy window;
              stopped));
  check "event subscription from another domain raises"
    (match Window.create_from_xml
             "<Window Title='event-thread-guard' Width='120' Height='80'><Button Name='button' Text='go'/></Window>" with
     | Error _ -> false
     | Ok window ->
         (match Widget.find (Types.Window_target window) "button" with
          | None ->
              Window.destroy window;
              false
          | Some button ->
              let rejected =
                try
                  let subscription =
                    Domain.spawn (fun () ->
                        Events.Button.on_clicked button (fun () -> ()))
                    |> Domain.join
                  in
                  Subscription.dispose subscription;
                  false
                with Invalid_argument _ -> true
              in
              Window.destroy window;
              rejected));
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
         let subscription =
           Events.Window.on_close window (fun () -> false)
         in
         let allowed = Testing.test_event_close window in
         Subscription.dispose subscription;
         Window.destroy window;
         not allowed);
  check "a throwing window close handler keeps the window open"
    (match Window.create "event-close-error" ~width:120 ~height:80 with
     | Error _ -> false
     | Ok window ->
         let subscription =
           Events.Window.on_close window (fun () -> failwith "save failed")
         in
         let allowed = Testing.test_event_close window in
         Subscription.dispose subscription;
         Window.destroy window;
         not allowed);
  check "a disposed close handler allows the window to close"
    (match Window.create "event-close-disposed" ~width:120 ~height:80 with
     | Error _ -> false
     | Ok window ->
         let subscription =
           Events.Window.on_close window (fun () -> false)
         in
         Subscription.dispose subscription;
         let allowed = Testing.test_event_close window in
         Window.destroy window;
         allowed);
  check "frame event fires and stops"
    (let frames = ref 0 in
     let subscription = Events.Core.on_frame (fun _ -> incr frames) in
     ignore (Core.draw_frame ());
     let fired = !frames > 0 in
     let before = !frames in
     Subscription.dispose subscription;
     ignore (Core.draw_frame ());
     fired && !frames = before);
  check "device reset event fires and stops"
    (let resets = ref 0 in
     let subscription =
       Events.Core.on_device_reset (fun () -> incr resets)
     in
     Testing.test_event_device_reset ();
     let fired = !resets = 1 in
     Subscription.dispose subscription;
     Testing.test_event_device_reset ();
     fired && !resets = 1);
  check "xml reload event fires and stops"
    (let reloads = ref [] in
     let subscription =
       Events.Xml.on_reload (fun path ok -> reloads := (path, ok) :: !reloads)
     in
     Testing.test_event_reload "ui.xml" true;
     let fired = !reloads = [("ui.xml", true)] in
     Subscription.dispose subscription;
     Testing.test_event_reload "ui.xml" false;
     fired && !reloads = [("ui.xml", true)]);
  check "slider event fires, rebinds and stops"
    (match Window.create "event-slider" ~width:240 ~height:120,
           Widget.create Types.Widget_type.Slider with
     | Ok window, Ok slider ->
         Window.set_content ~window ~widget:slider;
         Controls.slider_set_range slider ~minimum:0.0 ~maximum:100.0;
         Controls.slider_set_value slider 0.0;
         ignore (Core.draw_frame ());
         let stale = ref 0 in
         let current = ref 0.0 in
         let old = Events.Slider.on_changed slider (fun _ -> incr stale) in
         let fresh =
           Events.Slider.on_changed slider (fun value -> current := value)
         in
         ignore (Testing.test_drag slider ~dx:40.0 ~dy:0.0);
         let rebound = !stale = 0 && !current > 0.0 in
         let before = !current in
         Subscription.dispose fresh;
         Controls.slider_set_value slider 0.0;
         ignore (Testing.test_drag slider ~dx:40.0 ~dy:0.0);
         let stopped = !current = before in
         Subscription.dispose old;
         Window.destroy window;
         rebound && stopped
     | _ -> false);
  check "text input events fire and stop"
    (match Window.create "event-text" ~width:240 ~height:80,
           Widget.create Types.Widget_type.Text_input with
     | Ok window, Ok input ->
         Window.set_content ~window ~widget:input;
         ignore (Core.draw_frame ());
         let changed = ref [] in
         let committed = ref [] in
         let changed_subscription =
           Events.Text_input.on_changed input (fun text ->
               changed := text :: !changed)
         in
         let committed_subscription =
           Events.Text_input.on_committed input (fun text ->
               committed := text :: !committed)
         in
         ignore (Testing.test_type_text (Types.Widget_target input) "hi");
         ignore
           (Testing.test_key (Types.Widget_target input)
              ~key:Types.Key.Enter ~modifiers:(Types.Modifier.of_int 0));
         let fired = !changed <> [] && !committed <> [] in
         let changed_count = List.length !changed in
         let committed_count = List.length !committed in
         Subscription.dispose changed_subscription;
         Subscription.dispose committed_subscription;
         Controls.text_input_set_text input "";
         ignore (Testing.test_type_text (Types.Widget_target input) "x");
         ignore
           (Testing.test_key (Types.Widget_target input)
              ~key:Types.Key.Enter ~modifiers:(Types.Modifier.of_int 0));
         let stopped =
           List.length !changed = changed_count
           && List.length !committed = committed_count
         in
         Window.destroy window;
         fired && stopped
     | _ -> false);
  check "tab view event fires and stops"
    (match Window.create "event-tabs" ~width:320 ~height:200,
           Widget.create Types.Widget_type.Tab_view,
           Widget.create Types.Widget_type.Border,
           Widget.create Types.Widget_type.Border with
     | Ok window, Ok tabs, Ok first_page, Ok second_page ->
         Window.set_content ~window ~widget:tabs;
         ignore (Layout.tab_view_add_tab tabs "first tab" first_page);
         ignore (Layout.tab_view_add_tab tabs "second tab" second_page);
         Layout.tab_view_set_active tabs 1;
         ignore (Core.draw_frame ());
         let changes = ref [] in
         let subscription =
           Events.Tab_view.on_changed tabs (fun index ->
               changes := index :: !changes)
         in
         ignore
           (Testing.test_click_at (Types.Widget_target tabs)
              ~x:10.0 ~y:10.0 ~button:Types.Mouse_button.Left ~clicks:1
              ~modifiers:(Types.Modifier.of_int 0));
         let fired = !changes = [ 0 ] in
         let before = List.length !changes in
         Layout.tab_view_set_active tabs 1;
         Subscription.dispose subscription;
         ignore
           (Testing.test_click_at (Types.Widget_target tabs)
              ~x:10.0 ~y:10.0 ~button:Types.Mouse_button.Left ~clicks:1
              ~modifiers:(Types.Modifier.of_int 0));
         let stopped = List.length !changes = before in
         Window.destroy window;
         fired && stopped
     | _ -> false);
  check "list view event fires and stops"
    (match Window.create "event-list" ~width:240 ~height:160,
           Widget.create Types.Widget_type.List_view with
     | Ok window, Ok list_view ->
         Window.set_content ~window ~widget:list_view;
         ignore (Controls.list_view_add_item list_view "one");
         ignore (Controls.list_view_add_item list_view "two");
         Controls.list_view_set_selected list_view (-1);
         ignore (Core.draw_frame ());
         let changes = ref [] in
         let subscription =
           Events.List_view.on_selection_changed list_view
             (fun index -> changes := index :: !changes)
         in
         ignore
           (Testing.test_click_at (Types.Widget_target list_view)
              ~x:10.0 ~y:10.0 ~button:Types.Mouse_button.Left ~clicks:1
              ~modifiers:(Types.Modifier.of_int 0));
         let fired = !changes = [ 0 ] in
         let before = List.length !changes in
         Controls.list_view_set_selected list_view (-1);
         Subscription.dispose subscription;
         ignore
           (Testing.test_click_at (Types.Widget_target list_view)
              ~x:10.0 ~y:10.0 ~button:Types.Mouse_button.Left ~clicks:1
              ~modifiers:(Types.Modifier.of_int 0));
         let stopped = List.length !changes = before in
         Window.destroy window;
         fired && stopped
     | _ -> false);
  check "window resize event fires and stops"
    (match Window.create "event-resize" ~width:120 ~height:80 with
     | Error _ -> false
     | Ok window ->
         let sizes = ref [] in
         let subscription =
           Events.Window.on_resize window (fun width height ->
               sizes := (width, height) :: !sizes)
         in
         Window.set_size window ~width:200 ~height:100;
         let fired = List.mem (200, 100) !sizes in
         let before = List.length !sizes in
         Subscription.dispose subscription;
         Window.set_size window ~width:240 ~height:120;
         let stopped = List.length !sizes = before in
         Window.destroy window;
         fired && stopped);
  check "destroyed widget callbacks are pruned"
    (let before = Testing.test_event_count () in
     match Window.create_from_xml
             "<Window Title='event-prune' Width='120' Height='80'><Button Name='button' Text='go'/></Window>" with
     | Error _ -> false
     | Ok window ->
         (match Widget.find (Types.Window_target window) "button" with
          | None ->
              Window.destroy window;
              false
          | Some button ->
              let subscription =
                Events.Button.on_clicked button (fun () -> ())
              in
              let bound = Testing.test_event_count () = before + 1 in
              Window.destroy window;
              for _ = 1 to 60 do
                ignore (Core.draw_frame ())
              done;
              let pruned = Testing.test_event_count () <= before in
              Subscription.dispose subscription;
              bound && pruned));
  check "destroy prunes the event registry without a frame"
    (let before = Testing.test_event_count () in
     match Window.create_from_xml
             "<Window Title='event-destroy-hook' Width='120' Height='80'><Button Name='button' Text='go'/></Window>" with
     | Error _ -> false
     | Ok window ->
         (match Widget.find (Types.Window_target window) "button" with
          | None ->
              Window.destroy window;
              false
          | Some button ->
              let button_subscription =
                Events.Button.on_clicked button (fun () -> ())
              in
              let window_subscription =
                Events.Window.on_resize window (fun _ _ -> ())
              in
              let bound = Testing.test_event_count () = before + 2 in
              Widget.destroy button;
              let after_widget = Testing.test_event_count () = before + 1 in
              Window.destroy window;
              let after_window = Testing.test_event_count () = before in
              Subscription.dispose button_subscription;
              Subscription.dispose window_subscription;
              bound && after_widget && after_window));
  check "destroy+recreate does not inherit an old event handler"
    (let before = Testing.test_event_count () in
     match Window.create "event-recreate" ~width:120 ~height:80 with
     | Error _ -> false
     | Ok window ->
         let old_fired = ref 0 in
         let new_fired = ref 0 in
         let result =
           match Controls.button_create "same" with
           | Error _ -> false
           | Ok old_button ->
               Window.set_content ~window ~widget:old_button;
               let old_subscription =
                 Events.Button.on_clicked old_button
                   (fun () -> incr old_fired)
               in
               Widget.destroy old_button;
               let pruned_after_destroy =
                 Testing.test_event_count () = before
               in
               (match Controls.button_create "same" with
                | Error _ -> false
                | Ok fresh_button ->
                    Window.set_content ~window ~widget:fresh_button;
                    let fresh_subscription =
                      Events.Button.on_clicked fresh_button
                        (fun () -> incr new_fired)
                    in
                    (* Disposing the old subscription must not disturb the
                       fresh entry for a reused raw id. *)
                    Subscription.dispose old_subscription;
                    let registered =
                      Testing.test_event_count () = before + 1
                    in
                    ignore (Testing.test_click fresh_button);
                    let isolated =
                      !new_fired = 1 && !old_fired = 0
                    in
                    Subscription.dispose fresh_subscription;
                    pruned_after_destroy && registered && isolated)
         in
         Window.destroy window;
         result && Testing.test_event_count () = before);
  check "poll_events also prunes destroyed callbacks"
    (let before = Testing.test_event_count () in
     match Window.create_from_xml
             "<Window Title='event-poll' Width='120' Height='80'><Button Name='button' Text='go'/></Window>" with
     | Error _ -> false
     | Ok window ->
         (match Widget.find (Types.Window_target window) "button" with
          | None ->
              Window.destroy window;
              false
          | Some button ->
              let subscription =
                Events.Button.on_clicked button (fun () -> ())
              in
              Window.destroy window;
              for _ = 1 to 60 do
                Core.poll_events ()
              done;
              let pruned = Testing.test_event_count () <= before in
              Subscription.dispose subscription;
              pruned));
  check "prune releases the handler of a destroyed widget"
    (let before = Testing.test_event_count () in
     match Window.create_from_xml
             "<Window Title='event-prune-handler' Width='120' Height='80'><Button Name='button' Text='go'/></Window>" with
     | Error _ -> false
     | Ok window ->
         (match Widget.find (Types.Window_target window) "button" with
          | None ->
              Window.destroy window;
              false
          | Some button ->
              let weak =
                let marker = ref () in
                let weak = Weak.create 1 in
                Weak.set weak 0 (Some marker);
                let _subscription =
                  Events.Button.on_clicked button (fun () ->
                      ignore (Sys.opaque_identity marker))
                in
                weak
              in
              let bound = Testing.test_event_count () = before + 1 in
              Window.destroy window;
              for _ = 1 to 60 do
                ignore (Core.draw_frame ())
              done;
              Gc.full_major ();
              Gc.compact ();
              bound && not (Weak.check weak 0)));
  check "prune keeps an active event callback alive across a GC"
    (let before = Testing.test_event_count () in
     match Window.create_from_xml
             "<Window Title='event-active-prune' Width='120' Height='80'><Button Name='button' Text='go'/></Window>" with
     | Error _ -> false
     | Ok window ->
         (match Widget.find (Types.Window_target window) "button" with
          | None ->
              Window.destroy window;
              false
          | Some button ->
              let ran = ref false in
              (* The subscription is not kept: the event table is the only
                 owner of the C callback wrapper. The click goes through the C
                 dispatch and the Ctypes trampoline, which drops the table entry
                 into retired while the wrapper is still executing. *)
              ignore
                (Events.Button.on_clicked button (fun () ->
                     ran := true;
                     Window.destroy window;
                     Testing.test_event_prune ();
                     Gc.full_major ();
                     Gc.compact ()));
              ignore (Testing.test_click button);
              Gc.full_major ();
              Gc.compact ();
              !ran && Testing.test_event_count () <= before));
  check "active event callback survives concurrent destroy and dispose"
    (let stress_ok = ref true in
     for _ = 1 to 16 do
       match Window.create "event-race" ~width:120 ~height:80 with
       | Error _ -> stress_ok := false
       | Ok window ->
           let entered = Atomic.make false in
           let release = Atomic.make false in
           let finished = Atomic.make false in
           let handler, weak =
             let marker = ref () in
             let weak = Weak.create 1 in
             Weak.set weak 0 (Some marker);
             ((fun () ->
                  ignore (Sys.opaque_identity marker);
                  Atomic.set entered true;
                  while not (Atomic.get release) do
                    Domain.cpu_relax ()
                  done;
                  Gc.full_major ();
                  Gc.compact ();
                  Atomic.set finished true;
                  true),
              weak)
           in
           let subscription = Events.Window.on_close window handler in
           let worker =
             Domain.spawn (fun () -> Testing.test_event_close window)
           in
           while not (Atomic.get entered) do
             Domain.cpu_relax ()
           done;
           Window.destroy window;
           Subscription.dispose subscription;
           (* The entry is retired, not freed, while the callback is active. *)
           Gc.full_major ();
           Gc.compact ();
           let alive_while_active = Weak.check weak 0 in
           Atomic.set release true;
           let decision = Domain.join worker in
           Testing.test_event_prune ();
           Gc.full_major ();
           Gc.compact ();
           let released = not (Weak.check weak 0) in
           if not (decision && Atomic.get finished && alive_while_active
                   && released) then
             stress_ok := false
     done;
     !stress_ok);
  check "active event callback survives concurrent dispose"
    (let stress_ok = ref true in
     for _ = 1 to 8 do
       match Window.create "event-dispose-race" ~width:120 ~height:80 with
       | Error _ -> stress_ok := false
       | Ok window ->
           let entered = Atomic.make false in
           let release = Atomic.make false in
           let finished = Atomic.make false in
           let handler, weak =
             let marker = ref () in
             let weak = Weak.create 1 in
             Weak.set weak 0 (Some marker);
             ((fun () ->
                  ignore (Sys.opaque_identity marker);
                  Atomic.set entered true;
                  while not (Atomic.get release) do
                    Domain.cpu_relax ()
                  done;
                  Gc.full_major ();
                  Gc.compact ();
                  Atomic.set finished true;
                  true),
              weak)
           in
           let subscription = Events.Window.on_close window handler in
           let worker = Domain.spawn (fun () -> Testing.test_event_close window) in
           while not (Atomic.get entered) do
             Domain.cpu_relax ()
           done;
           Window.dispose window;
           Subscription.dispose subscription;
           Gc.full_major ();
           Gc.compact ();
           let alive_while_active = Weak.check weak 0 in
           Atomic.set release true;
           let decision = Domain.join worker in
           Testing.test_event_prune ();
           Gc.full_major ();
           Gc.compact ();
           let released = not (Weak.check weak 0) in
           if not (decision && Atomic.get finished && alive_while_active
                   && released) then
             stress_ok := false
     done;
     !stress_ok);
  check "off-thread draw_frame does not prune callbacks"
    (let before = Testing.test_event_count () in
     match Window.create_from_xml
             "<Window Title='event-prune-off-ui' Width='120' Height='80'><Button Name='button' Text='go'/></Window>" with
     | Error _ -> false
     | Ok window ->
         (match Widget.find (Types.Window_target window) "button" with
          | None ->
              Window.destroy window;
              false
          | Some button ->
              let subscription =
                Events.Button.on_clicked button (fun () -> ())
              in
              let bound = Testing.test_event_count () = before + 1 in
              (* Raw destroy bypasses the typed hook; the 60-frame sweep is
                 the backstop and must stay on the UI thread. *)
              Raw.Window.rwindow_destroy (Raw.Handle.window_to_rid window);
              let worker =
                Domain.spawn (fun () ->
                    for _ = 1 to 60 do
                      ignore (Core.draw_frame ())
                    done)
              in
              Domain.join worker;
              let retained = Testing.test_event_count () = before + 1 in
              ignore (Error.get_last ());
              Testing.test_event_prune ();
              let pruned = Testing.test_event_count () <= before in
              Subscription.dispose subscription;
              bound && retained && pruned));
  check "off-thread draw_frame guards popup snapshots before native queries"
    (match Window.create "off-thread-snapshot" ~width:120 ~height:80,
           Widget.create Types.Widget_type.Vbox with
     | Ok window, Ok popup ->
         Raw.Dialogs.rpopup_open
           ~window:(Raw.Handle.window_to_rid window)
           ~content:(Raw.Handle.widget_to_rid popup)
           ~x:10.0 ~y:10.0 None Ctypes.null;
         let errors = ref [] in
         Error.set_callback
           (Some (fun (error : Error.t) -> errors := error :: !errors));
         ignore (Error.get_last ());
         let worker =
           Domain.spawn (fun () -> ignore (Core.draw_frame ()))
         in
         Domain.join worker;
         Error.set_callback None;
         let snapshot_error =
           List.exists
             (fun (error : Error.t) ->
                contains_substring error.detail "Rwindow_get_popup_count"
                || contains_substring error.detail "Rwindow_get_popup")
             !errors
         in
         let raw_only = List.length !errors <= 1 in
         Dialogs.popup_close popup 0;
         Window.destroy window;
         Widget.destroy popup;
         raw_only && not snapshot_error
     | _ -> false);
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
  check "font_set_fallback accepts None"
    (let font = Resources.font_get_default () in
     ignore (Error.get_last ());
     Resources.font_set_fallback ~font ~fallback:None;
     Error.get_last () = None);
  check "set_context_menu accepts None"
    (match Widget.create Types.Widget_type.Label with
     | Error _ -> false
     | Ok widget ->
         ignore (Error.get_last ());
         Widget.set_context_menu ~widget ~menu:None;
         let no_error = Error.get_last () = None in
         Widget.destroy widget;
         no_error);
  check "tree_view_set_drag_type accepts None"
    (match Widget.create Types.Widget_type.Tree_view with
     | Error _ -> false
     | Ok tree ->
         ignore (Error.get_last ());
         Controls.tree_view_set_drag_type tree None;
         let no_error = Error.get_last () = None in
         Widget.destroy tree;
         no_error);
  check "node_graph_add_output accepts a pin type None"
    (match Tools.node_graph_create () with
     | Error _ -> false
     | Ok graph ->
         let node = Tools.node_graph_add_node graph "n" ~x:0.0 ~y:0.0 in
         let pin = Tools.node_graph_add_output graph node "out" None in
         Widget.destroy graph;
         node > 0 && pin > 0);
  check "dock_area_float_panel rejects an invalid panel"
    (match Shell.dock_area_create () with
     | Error _ -> false
     | Ok area ->
         let panel = Raw.Handle.widget_of_rid Raw.Types.r_invalid_id in
         let result =
           Shell.dock_area_float_panel ~area ~panel ~x:0 ~y:0
         in
         Widget.destroy area;
         (match result with
          | Error error -> error.code = Types.Error.Error_invalid_id
          | Ok _ -> false));
  check "a PDF document is one resource handle"
    (match Controls.pdf_document_create () with
     | Error _ -> false
     | Ok document ->
         ignore
           (Controls.pdf_document_add_page document ~width:200.0 ~height:100.0);
         let pages = Controls.pdf_document_get_page_count document in
         Controls.pdf_document_delete document;
         pages = 1);
  check "cross-kind tray_destroy leaves a live PDF resource untouched"
    (match Controls.pdf_document_create () with
     | Error _ -> false
     | Ok document ->
         ignore
           (Controls.pdf_document_add_page document ~width:200.0 ~height:100.0);
         Shell.tray_destroy document;
         let live_ok =
           Raw.Handle.resource_to_rid document <> Raw.Types.r_invalid_id
           && Controls.pdf_document_get_page_count document = 1
         in
         Controls.pdf_document_delete document;
         live_ok
         && Raw.Handle.resource_to_rid document = Raw.Types.r_invalid_id
         && Controls.pdf_document_get_page_count document = 0);
  check "cross-kind pdf_document_delete leaves a live tray resource untouched"
    (match Shell.tray_create () with
     | Error _ -> true
     | Ok tray ->
         Controls.pdf_document_delete tray;
         let live_ok =
           Raw.Handle.resource_to_rid tray <> Raw.Types.r_invalid_id
           && Shell.tray_is_valid tray
         in
         Shell.tray_destroy tray;
         live_ok
         && not (Shell.tray_is_valid tray)
         && Raw.Handle.resource_to_rid tray = Raw.Types.r_invalid_id);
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
  check "Raw.Helpers.text_of_opt maps None to empty"
    (Raw.Helpers.text_of_opt None = "");
  check "Raw.Helpers.text_of_opt keeps Some"
    (Raw.Helpers.text_of_opt (Some "x") = "x");
  check "Raw.Helpers.with_c_string"
    (Raw.Helpers.with_c_string "abc" (fun pointer -> Raw.Helpers.text pointer) = "abc");
  (* Text returns must copy once, not once per byte. Before the fast path a
     4 KiB get allocated ~463 KB; after it, ~5 KB. The threshold is far above
     the expected one copy yet far below the old per-byte allocation. *)
  (match Window.create_from_xml
           "<Window Title='text-alloc' Width='120' Height='80'><Label Name='large' Text='x'/></Window>" with
   | Error _ ->
       check "label_get_text of 4 KiB allocates one copy" false
   | Ok window ->
       (match Widget.find (Types.Window_target window) "large" with
        | None ->
            Window.destroy window;
            check "label_get_text of 4 KiB allocates one copy" false;
            check "Widget.get_name of 4 KiB allocates one copy" false
        | Some label ->
            let text = String.make 4096 'a' in
            Controls.label_set_text label text;
            Gc.full_major ();
            Gc.compact ();
            let before = Gc.allocated_bytes () in
            let total = ref 0 in
            for _ = 1 to 1000 do
              total := !total + String.length (Controls.label_get_text label)
            done;
            let allocated = Gc.allocated_bytes () -. before in
            check "label_get_text of 4 KiB allocates one copy"
              (!total = 4_096_000 && allocated < 20_000_000.0);
            (* Widget.get_name is not a direct static stub: it exercises the
               static Cstubs string_opt path as well as the dynamic one. *)
            let name = String.make 4096 'b' in
            Widget.set_name label name;
            Gc.full_major ();
            Gc.compact ();
            let before_name = Gc.allocated_bytes () in
            let name_total = ref 0 in
            for _ = 1 to 1000 do
              name_total := !name_total + String.length (Widget.get_name label)
            done;
            let name_allocated = Gc.allocated_bytes () -. before_name in
            check "Widget.get_name of 4 KiB allocates one copy"
              (!name_total = 4_096_000 && name_allocated < 20_000_000.0);
            Window.destroy window));
  (* A caller never reads the garbage Ctypes.make leaves behind. Zeroing used
     to write one byte per iteration; the C stub writes the same memory at
     once. 1000 structures of 96 bytes must not allocate like 96 000 writes
     (about 11.9 MB there, about 192 KB with the stub). *)
  let zeroed = Raw.Helpers.make_zeroed Raw.Types.r_host_platform_desc in
  check "make_zeroed zeroes a structure"
    (Ctypes.getf zeroed Raw.Types.r_host_platform_desc_has_camera = 0
     && Ctypes.is_null
          (Ctypes.getf zeroed Raw.Types.r_host_platform_desc_user_data));
  let before_zero = Gc.allocated_bytes () in
  for _ = 1 to 1000 do
    ignore (Raw.Helpers.make_zeroed Raw.Types.r_host_platform_desc)
  done;
  let zero_allocated = Gc.allocated_bytes () -. before_zero in
  check "make_zeroed allocates once per structure"
    (zero_allocated < 1_000_000.0);
  let function_type = Ctypes.(int @-> returning int) in
  let offset = ref 1 in
  let pointer =
    Raw.Helpers.funptr ~runtime_lock:false function_type
      (fun value -> value + !offset)
  in
  Gc.full_major ();
  let callable =
    Ctypes.coerce (Ctypes.static_funptr function_type)
      (Foreign.funptr function_type) pointer
  in
  check "Raw.Helpers.funptr survives a major GC" (callable 41 = 42);
  let concurrent =
    Array.init 4 (fun domain ->
        Domain.spawn (fun () ->
            Array.init 128 (fun index ->
                let delta = (domain * 1000) + index in
                let pointer =
                  Raw.Helpers.funptr ~runtime_lock:false function_type
                    (fun value -> value + delta)
                in
                (pointer, delta))))
    |> Array.map Domain.join
  in
  Gc.full_major ();
  Gc.compact ();
  let concurrent_ok =
    Array.for_all
      (fun entries ->
        Array.for_all
          (fun (pointer, delta) ->
            let callable =
              Ctypes.coerce (Ctypes.static_funptr function_type)
                (Foreign.funptr function_type) pointer
            in
            callable 0 = delta)
          entries)
      concurrent
  in
  check "Raw.Helpers.funptr retains closures created from several domains"
    concurrent_ok;
  let retained_before = Raw.Helpers.Callback.retained_count () in
  let token = Raw.Helpers.Callback.retain (ref ()) in
  let retained_one =
    Raw.Helpers.Callback.retained_count () = retained_before + 1
  in
  Raw.Helpers.Callback.release token;
  Raw.Helpers.Callback.release token;
  let released = Raw.Helpers.Callback.retained_count () = retained_before in
  let scoped_released =
    (try
       Raw.Helpers.Callback.with_retained (ref ()) (fun _ ->
           failwith "scoped retention")
     with Failure _ -> ());
    Raw.Helpers.Callback.retained_count () = retained_before
  in
  check "Callback retention is scoped and releasable"
    (retained_one && released && scoped_released);
  let scoped_result, scoped_weak =
    let marker = ref () in
    let weak = Weak.create 1 in
    Weak.set weak 0 (Some marker);
    let result =
      Raw.Helpers.Callback.with_funptr ~runtime_lock:false function_type
        (fun value ->
           ignore (Sys.opaque_identity marker);
           value + 1)
        (fun pointer ->
           let callable =
             Ctypes.coerce (Ctypes.static_funptr function_type)
               (Foreign.funptr function_type) pointer
           in
           callable 41)
    in
    (result, weak)
  in
  for _ = 1 to 3 do
    Gc.full_major ();
    Gc.compact ()
  done;
  check "Callback.with_funptr runs and frees its closure"
    (scoped_result = 42 && not (Weak.check scoped_weak 0));
  let dropped_weak =
    let marker = ref () in
    let weak = Weak.create 1 in
    Weak.set weak 0 (Some marker);
    let pointer =
      Raw.Helpers.funptr ~runtime_lock:false function_type
        (fun value ->
           ignore (Sys.opaque_identity marker);
           value + 1)
    in
    ignore (Sys.opaque_identity pointer);
    weak
  in
  for _ = 1 to 3 do
    Gc.full_major ();
    Gc.compact ()
  done;
  check "Helpers.funptr frees its closure when the pointer is dropped"
    (not (Weak.check dropped_weak 0));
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
  (* size_t/uint64 wrappers take range-checked OCaml ints. *)
  (match Controls.map_view_create () with
   | Error _ -> check "map view cache size wrapper works" false
   | Ok map ->
       Controls.map_view_set_cache_size map (1024 * 1024);
       check "map view cache usage is a non-negative int"
         (Controls.map_view_get_cache_usage map >= 0);
       ignore (Error.get_last ());
       Raw.Window.rwindow_set_title Raw.Types.r_invalid_id
         "stale cache size error";
       let rejected =
         try
           Controls.map_view_set_cache_size map (-1);
           false
         with Invalid_argument _ -> true
       in
       let preserved =
         match Error.get_last () with
         | Some error -> error.code = Types.Error.Error_invalid_id
         | None -> false
       in
       check "negative cache size raises before the native call"
         (rejected && preserved);
       Widget.destroy map);
  (ignore (Error.get_last ());
   Raw.Window.rwindow_set_title Raw.Types.r_invalid_id
     "stale script limits error";
   let rejected =
     try
       Script.set_limits ~max_instructions:0 ~max_depth:0 ~max_memory:(-1);
       false
     with Invalid_argument _ -> true
   in
   let preserved =
     match Error.get_last () with
     | Some error -> error.code = Types.Error.Error_invalid_id
     | None -> false
   in
   Script.set_limits ~max_instructions:0 ~max_depth:0 ~max_memory:0;
   check "script limits reject negative memory before the native call"
     (rejected && preserved));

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

  check "raw action_bind rejects a whitespace-only name"
    (try
       Raw.Core.action_bind "   " (fun _ _ -> ());
       Raw.Core.raction_unbind "   ";
       false
     with Invalid_argument _ -> true);

  check "Action.bind rejects blank names locally without consuming a stale error"
    (ignore (Error.get_last ());
     Raw.Window.rwindow_set_title Raw.Types.r_invalid_id "stale action error";
     match Action.bind "   " (fun _ _ -> ()) with
     | Error error ->
         let local = error.code = Types.Error.Error_invalid_value in
         let preserved =
           match Error.get_last () with
           | Some stale -> stale.code = Types.Error.Error_invalid_id
           | None -> false
         in
         local && preserved
     | Ok _ ->
         ignore (Error.get_last ());
         false);

  check "Error.last_or fallback is not R_NO_ERROR"
    (ignore (Error.get_last ());
     let error = Error.last_or "synthetic test" in
     error.code = Types.Error.Error_invalid_operation
     && error.code <> Types.Error.Unknown 0
     && not (contains_substring (Error.to_string error) "R_NO_ERROR"));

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
  let self_calls = ref 0 in
  let self_current = ref None in
  let rec self_handler _sender _action =
    incr self_calls;
    (match !self_current with
     | Some subscription -> Subscription.dispose subscription
     | None -> ());
    Gc.full_major ();
    Gc.compact ();
    self_current :=
      Some
        (match Action.bind "test.self-rebind" self_handler with
         | Ok subscription -> subscription
         | Error _ -> failwith "Action.bind failed while rebinding itself")
  in
  check "an Action handler can dispose and rebind itself across a major GC"
    (match Action.bind "test.self-rebind" self_handler with
     | Error _ -> false
     | Ok first ->
         self_current := Some first;
         Action.fire "test.self-rebind" ();
         let rebound = !self_calls = 1 in
         Action.fire "test.self-rebind" ();
         let rebound_again = !self_calls = 2 in
         (match !self_current with
          | Some subscription -> Subscription.dispose subscription
          | None -> ());
         Action.fire "test.self-rebind" ();
         let stopped = !self_calls = 2 in
         rebound && rebound_again && stopped);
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
  let live_before = not (Subscription.is_disposed once) in
  Subscription.dispose once;
  Subscription.dispose once;
  check "Subscription.dispose is idempotent"
    (!disposed = 1 && live_before && Subscription.is_disposed once);
  check "Action.bind from another domain raises Invalid_argument"
    (try
       Domain.spawn (fun () ->
           ignore (Action.bind "test.wrong-thread" (fun _ _ -> ())))
       |> Domain.join;
       false
     with Invalid_argument _ -> true);
  check "Action.set_default_handler from another domain raises Invalid_argument"
    (try
       Domain.spawn (fun () ->
           ignore (Action.set_default_handler (fun _ _ -> ())))
       |> Domain.join;
       false
     with Invalid_argument _ -> true);
  check "an action can be bound from the error callback"
    (let errors = ref 0 in
     let inner_fired = ref 0 in
     let inner = ref None in
     Error.set_callback (Some (fun _ ->
         incr errors;
         match Action.bind "test.error.inner" (fun _ _ -> incr inner_fired) with
         | Ok subscription -> inner := Some subscription
         | Error _ -> inner := None));
     ignore (Error.get_last ());
     let outer_ok =
       match Action.bind "\000x" (fun _ _ -> ()) with
       | Ok subscription ->
           Subscription.dispose subscription;
           true
       | Error _ -> false
     in
     Error.set_callback None;
     let inner_ok =
       match !inner with
       | None -> false
       | Some subscription ->
           Action.fire "test.error.inner" ();
           let fired = !inner_fired = 1 in
           Subscription.dispose subscription;
           fired
     in
     ignore (Error.get_last ());
     outer_ok && inner_ok && !errors > 0);
  check "disposing an action subscription from another domain unbinds"
    (let calls = ref 0 in
     match Action.bind "test.domain.dispose" (fun _ _ -> incr calls) with
     | Error _ -> false
     | Ok subscription ->
         let worker =
           Domain.spawn (fun () -> Subscription.dispose subscription)
         in
         Domain.join worker;
         (* The unbind is posted to the UI thread: run the queued tasks. *)
         ignore (Core.draw_frame ());
         Action.fire "test.domain.dispose" ();
         !calls = 0);
  check "disposing a default action subscription from another domain unbinds"
    (let calls = ref 0 in
     let subscription =
       Action.set_default_handler (fun _ _ -> incr calls)
     in
     Action.fire "test.domain.default.before" ();
     let before = !calls in
     let worker =
       Domain.spawn (fun () -> Subscription.dispose subscription)
     in
     Domain.join worker;
     ignore (Core.draw_frame ());
     Action.fire "test.domain.default.after" ();
     !calls = before);
  check "a later off-thread disposal keeps earlier unbinds working"
    (let first_calls = ref 0 in
     let second_calls = ref 0 in
     let dispose_from_domain subscription =
       Domain.spawn (fun () -> Subscription.dispose subscription)
       |> Domain.join
     in
     match
       Action.bind "test.domain.sweep.one" (fun _ _ -> incr first_calls),
       Action.bind "test.domain.sweep.two" (fun _ _ -> incr second_calls)
     with
     | Ok first, Ok second ->
         dispose_from_domain first;
         ignore (Core.draw_frame ());
         dispose_from_domain second;
         ignore (Core.draw_frame ());
         Action.fire "test.domain.sweep.one" ();
         Action.fire "test.domain.sweep.two" ();
         !first_calls = 0 && !second_calls = 0
     | _ -> false);
  let pending_posted = ref 0 in
  let post_pending_disposal () =
    incr pending_posted;
    let name = Printf.sprintf "test.pending.%d" !pending_posted in
    let weak = Weak.create 1 in
    Weak.set weak 0 (Some name);
    (match Action.bind name (fun _ _ -> ()) with
     | Error _ -> ()
     | Ok subscription ->
         Domain.spawn (fun () -> Subscription.dispose subscription)
         |> Domain.join);
    weak
  in
  check "posted action tasks retain earlier names until a later task starts"
    (let weak1 = post_pending_disposal () in
     ignore (Core.draw_frame ());
     Gc.full_major ();
     Gc.compact ();
     let alive1 = Weak.check weak1 0 in
     let weak2 = post_pending_disposal () in
     Gc.full_major ();
     Gc.compact ();
     let alive1_after_post = Weak.check weak1 0 in
     ignore (Core.draw_frame ());
     Gc.full_major ();
     Gc.compact ();
     let gone1 = not (Weak.check weak1 0) in
     let alive2 = Weak.check weak2 0 in
     let _weak3 = post_pending_disposal () in
     ignore (Core.draw_frame ());
     Gc.full_major ();
     Gc.compact ();
     let gone2 = not (Weak.check weak2 0) in
     alive1 && alive1_after_post && gone1 && alive2 && gone2);

  (* A timer handler is retained by the binding: a full GC does not collect it. *)
  let ticks = ref 0 in
  (match Core.timer_start 0.0 ~repeating:false (fun () -> incr ticks) with
   | Ok timer ->
       Gc.full_major ();
       Gc.compact ();
       check "timer fires after a major GC" (frames (fun () -> !ticks > 0));
       Core.timer_stop timer
   | Error _ -> check "timer fires after a major GC" false);

  check "Core.timer_start from another domain raises while initialized"
    (try
       Domain.spawn (fun () ->
           ignore (Core.timer_start 10.0 ~repeating:false (fun () -> ())))
       |> Domain.join;
       false
     with Invalid_argument _ -> true);

  check "timer_start rejects invalid intervals with local errors"
    (ignore (Error.get_last ());
     Raw.Window.rwindow_set_title Raw.Types.r_invalid_id "stale timer error";
     let check_invalid seconds =
       match Core.timer_start seconds ~repeating:false (fun () -> ()) with
       | Ok timer ->
           Core.timer_stop timer;
           false
       | Error error ->
           error.code = Types.Error.Error_invalid_value
           && (match Error.get_last () with
               | Some stale -> stale.code = Types.Error.Error_invalid_id
               | None -> false)
     in
     let nan_ok = check_invalid Float.nan in
     Raw.Window.rwindow_set_title Raw.Types.r_invalid_id "stale timer error";
     let negative_ok = check_invalid (-1.0) in
     ignore (Error.get_last ());
     nan_ok && negative_ok);

  check "repeating timer keeps firing until stopped"
    (let repeat_ticks = ref 0 in
     match
       Core.timer_start 0.0 ~repeating:true (fun () -> incr repeat_ticks)
     with
     | Error _ -> false
     | Ok timer ->
         let fired = frames ~limit:500 (fun () -> !repeat_ticks >= 2) in
         Core.timer_stop timer;
         let stopped_at = !repeat_ticks in
         (* Frames keep running the UI loop: a repeat that survived the stop
            would bump the count again. *)
         ignore (frames ~limit:20 (fun () -> false));
         fired && !repeat_ticks = stopped_at);

  check "a timer callback can stop itself across a major GC"
    (let ticks = ref 0 in
     let self_timer = ref None in
     match
       Core.timer_start 0.0 ~repeating:true (fun () ->
           incr ticks;
           (match !self_timer with
            | Some timer -> Core.timer_stop timer
            | None -> ());
           Gc.full_major ();
           Gc.compact ())
     with
     | Error _ -> false
     | Ok timer ->
         self_timer := Some timer;
         ignore (frames ~limit:500 (fun () -> !ticks > 0));
         Gc.full_major ();
         Gc.compact ();
         ignore (frames ~limit:20 (fun () -> false));
         !ticks = 1);

  check "a timer callback can reschedule another timer across a major GC"
    (let restarted = ref 0 in
     let finished = ref false in
     match
       Core.timer_start 0.0 ~repeating:false (fun () ->
           incr restarted;
           (match Core.timer_start 0.0 ~repeating:false (fun () ->
                incr restarted;
                finished := true;
                Gc.full_major ();
                Gc.compact ())
            with
            | Error _ -> ()
            | Ok _timer -> ());
           Gc.full_major ();
           Gc.compact ())
     with
     | Error _ -> false
     | Ok timer ->
         let fired = frames ~limit:500 (fun () -> !finished) in
         Core.timer_stop timer;
         fired && !restarted = 2);

  (* Raven destroys a one-shot timer before its handler runs. The fired entry
     must be pruned, or the binding retains the handler closure (and everything
     it captures) for the life of the process. The handler is created in a
     helper so no strong reference to its token survives in this frame; a weak
     pointer observes collection without depending on finaliser timing. *)
  let start_weak_timer () =
    let token = ref 0 in
    let weak = Weak.create 1 in
    Weak.set weak 0 (Some token);
    match Core.timer_start 0.0 ~repeating:false (fun () -> incr token) with
    | Error _ -> None
    | Ok _timer -> Some weak
  in
  check "a fired one-shot timer is pruned"
    (match start_weak_timer () with
     | None -> false
     | Some weak ->
         let fired =
           frames ~limit:500 (fun () ->
               match Weak.get weak 0 with
               | Some token -> !token > 0
               | None -> false)
         in
         Gc.full_major ();
         Gc.compact ();
         let retained =
           match Weak.get weak 0 with Some _ -> true | None -> false
         in
         (* Starting any timer runs [prune_timers], which drops the fired
            one-shot entry. *)
         (match Core.timer_start 0.0 ~repeating:false (fun () -> ()) with
          | Error _ -> ()
          | Ok timer -> Core.timer_stop timer);
         Gc.full_major ();
         Gc.compact ();
         fired && retained && Weak.get weak 0 = None);

  (* So is the error callback. *)
  let errors = ref 0 in
  Error.set_callback (Some (fun _error -> incr errors));
  Gc.full_major ();
  Gc.compact ();
  Raw.Window.rwindow_set_title Raw.Types.r_invalid_id "no such window";
  check "error callback fires after a major GC" (!errors > 0);
  Error.set_callback None;
  (* A text-returning call can report an error through the callback before
     returning: its C call must release the runtime lock, or the callback
     cannot re-enter OCaml. *)
  let reentered = ref 0 in
  Error.set_callback (Some (fun _error -> incr reentered));
  let missing_text = Raw.Controls.rlabel_get_text Raw.Types.r_invalid_id in
  check "borrowed-text call re-enters the error callback"
    (!reentered > 0 && missing_text = "");
  Error.set_callback (Some (fun _error -> incr reentered));
  let before = !reentered in
  let missing_plain = Raw.Controls.rlabel_get_plain_text Raw.Types.r_invalid_id in
  check "stub borrowed-text call re-enters the error callback"
    (!reentered > before && missing_plain = "");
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

  let held_event_subscription, held_event_weak =
    let marker = ref () in
    let weak = Weak.create 1 in
    Weak.set weak 0 (Some marker);
    let subscription =
      Events.Core.on_frame (fun _ -> ignore (Sys.opaque_identity marker))
    in
    (subscription, weak)
  in
  check "Core.shutdown from another domain raises"
    (try
       Domain.spawn (fun () -> Core.shutdown ()) |> Domain.join;
       false
     with Invalid_argument _ -> true);

  check "destroy+recreate does not alias an old widget handle"
    (match Window.create "destroy-recreate" ~width:120 ~height:80 with
     | Error _ -> false
     | Ok window ->
         let result =
           match Widget.create Types.Widget_type.Label with
           | Error _ -> false
           | Ok old_widget ->
               Widget.set_name old_widget "same";
               let old_raw = Raw.Handle.widget_to_rid old_widget in
               Widget.destroy old_widget;
               (match Widget.create Types.Widget_type.Label with
                | Error _ -> false
                | Ok fresh ->
                    Widget.set_name fresh "same";
                    let fresh_raw = Raw.Handle.widget_to_rid fresh in
                    let old_text = Controls.label_get_text old_widget in
                    Controls.label_set_text fresh "fresh";
                    let fresh_text = Controls.label_get_text fresh in
                    let no_alias =
                      old_raw <> fresh_raw
                      && (not (Widget.is_valid old_widget))
                      && old_text = ""
                      && fresh_text = "fresh"
                    in
                    Widget.destroy fresh;
                    no_alias)
         in
         Window.destroy window;
         result);
  let stale_ref =
    match Window.create_from_xml
            "<Window Title='stale-ref' Width='120' Height='80'><Label Name='target' Text='one'/></Window>" with
    | Error _ -> None
    | Ok window ->
        let reference = Widget_ref.create window "target" in
        ignore (Widget_ref.get reference);
        Some reference
  in
  let stale_window =
    match Window.create "stale-session" ~width:120 ~height:80 with
    | Ok window -> Some window
    | Error _ -> None
  in
  let stale_button =
    match Controls.button_create "stale" with
    | Ok button ->
        Widget.set_name button "stale-button";
        Some button
    | Error _ -> None
  in
  let stale_subscription =
    match stale_button with
    | Some button -> Some (Events.Button.on_clicked button (fun () -> ()))
    | None -> None
  in

  (* Error formatting, local stale-error preservation, wrong-thread
     boundaries and parameterized action contexts. *)
  check "Error.to_string formats unknown code and severity"
    (let unknown =
       { Error.code = Types.Error.Unknown 999;
         severity = Types.Severity.Unknown 998;
         detail = "" }
     in
     Error.to_string unknown = "S998: E999");
  check "raw unknown error strings are RVN_*_UNKNOWN"
    (Raw.Core.rerror_to_string 999 = "RVN_ERROR_UNKNOWN"
     && Raw.Core.rseverity_to_string 999 = "RVN_SEVERITY_UNKNOWN");
  check "pdf print flags keep NO_DIALOG and combine/roundtrip"
    (Types.Pdf_print_flags.to_int Types.Pdf_print_flags.pdf_print_no_dialog = 1
     && Types.Pdf_print_flags.to_int (Types.Pdf_print_flags.of_int 5) = 5
     && Types.Pdf_print_flags.to_int
          Types.Pdf_print_flags.(pdf_print_no_dialog + of_int 4) = 5);
  check "drag operations roundtrip and keep unknown values"
    (Types.Drag_operation.of_int 0 = Types.Drag_operation.None
     && Types.Drag_operation.to_int Types.Drag_operation.None = 0
     && Types.Drag_operation.of_int 1 = Types.Drag_operation.Copy
     && Types.Drag_operation.to_int Types.Drag_operation.Copy = 1
     && Types.Drag_operation.of_int 2 = Types.Drag_operation.Move
     && Types.Drag_operation.to_int Types.Drag_operation.Move = 2
     && Types.Drag_operation.of_int 4 = Types.Drag_operation.Link
     && Types.Drag_operation.to_int Types.Drag_operation.Link = 4
     && Types.Drag_operation.of_int 3 = Types.Drag_operation.Unknown 3
     && Types.Drag_operation.to_int (Types.Drag_operation.Unknown 3) = 3
     && Types.Drag_operation.to_int (Types.Drag_operation.of_int 99) = 99
     && Types.Drag_operation.of_int (-1) = Types.Drag_operation.Unknown (-1)
     && Types.Drag_operation.to_int (Types.Drag_operation.Unknown (-1)) = -1);
  check "window flags roundtrip all values and combine"
    (let module W = Types.Window_flags in
     List.for_all
       (fun (value, variant) ->
          W.of_int value = variant && W.to_int variant = value)
       [ (0, W.default); (1, W.no_resize); (2, W.hidden);
         (4, W.borderless); (8, W.maximized); (16, W.custom_header);
         (32, W.transparent); (64, W.splash_screen) ]
     && W.to_int (W.(+) W.default W.hidden) = 2
     && W.to_int (W.of_int 96) = 96);
  check "modifier flags roundtrip all values and combine"
    (let module M = Types.Modifier in
     List.for_all
       (fun (value, variant) ->
          M.of_int value = variant && M.to_int variant = value)
       [ (1, M.shift); (2, M.ctrl); (4, M.alt); (8, M.super) ]
     && M.to_int (M.(+) M.shift M.ctrl) = 3
     && M.to_int (M.of_int 15) = 15);
  check "widget types roundtrip and keep unknown values"
    (let module W = Types.Widget_type in
     W.of_int 512 = W.Vbox
     && W.to_int W.Vbox = 512
     && W.of_int 527 = W.Label
     && W.to_int W.Label = 527
     && W.of_int 543 = W.Custom
     && W.to_int W.Custom = 543
     && W.of_int 7 = W.Unknown 7
     && W.to_int (W.Unknown 7) = 7
     && W.to_int (W.of_int 9999) = 9999);
  check "key enum roundtrips and keeps unknown values"
    (let module K = Types.Key in
     K.of_int 0 = K.Unknown_
     && K.to_int K.Unknown_ = 0
     && K.of_int 32 = K.Space
     && K.to_int K.Space = 32
     && K.of_int 99999 = K.Unknown 99999
     && K.to_int (K.Unknown 99999) = 99999);
  check "backend enum roundtrips and keeps unknown values"
    (let module B = Types.Backend in
     B.of_int 0 = B.Default
     && B.to_int B.Default = 0
     && B.of_int 2 = B.Null
     && B.to_int B.Null = 2
     && B.of_int 5 = B.Metal
     && B.to_int B.Metal = 5
     && B.to_int (B.of_int 42) = 42);
  check "raw color and metric counts match the C headers"
    (Raw.Types.r_color_count = 43 && Raw.Types.r_metric_count = 20);

  check "Action.bind_with_parameters rejects blank names locally"
    (ignore (Error.get_last ());
     Raw.Window.rwindow_set_title Raw.Types.r_invalid_id "stale params error";
     match Action.bind_with_parameters "   " ~signature:"(value: number)"
             (fun _ -> ()) with
     | Error error ->
         error.code = Types.Error.Error_invalid_value
         && (match Error.get_last () with
             | Some stale -> stale.code = Types.Error.Error_invalid_id
             | None -> false)
     | Ok _ ->
         ignore (Error.get_last ());
         false);
  check "Action.bind_with_parameters reports an invalid signature"
    (match Action.bind_with_parameters "test.action.bad_sig"
             ~signature:"(bad"
             (fun _ -> ()) with
     | Error error -> error.code = Types.Error.Error_invalid_value
     | Ok subscription ->
         Subscription.dispose subscription;
         false);

  check "Action.fire from another domain raises Invalid_argument"
    (try
       Domain.spawn (fun () -> Action.fire "test.action" ()) |> Domain.join;
       false
     with Invalid_argument _ -> true);
  check "Action.set_builtins from another domain raises Invalid_argument"
    (try
       Domain.spawn (fun () -> Action.set_builtins false) |> Domain.join;
       false
     with Invalid_argument _ -> true);
  check "Core.timer_stop from another domain raises Invalid_argument"
    (match Core.timer_start 10.0 ~repeating:false (fun () -> ()) with
     | Error _ -> false
     | Ok timer ->
         let raised =
           try
             Domain.spawn (fun () -> Core.timer_stop timer) |> Domain.join;
             false
           with Invalid_argument _ -> true
         in
         Core.timer_stop timer;
         raised);

  check "window close handler exception keeps the window open"
    (match Window.create "phase3-close" ~width:120 ~height:80 with
     | Error _ -> false
     | Ok window ->
         let subscription =
           Events.Window.on_close window (fun () -> failwith "close failure")
         in
         let kept_open = not (Testing.test_event_close window) in
         let alive = Window.is_valid window in
         Subscription.dispose subscription;
         let absent_allows = Testing.test_event_close window in
         Window.destroy window;
         kept_open && alive && absent_allows);

  (* Shared cross-binding fixtures; scenario ids are listed in
     tests/cross_binding/scenarios.tsv. *)
  check "cross-binding fixture stale_handles: widget handle"
    (match Widget.create Types.Widget_type.Label with
     | Error _ -> false
     | Ok old_widget ->
         Widget.set_name old_widget "cross.fixture.old";
         Controls.label_set_text old_widget "old";
         let old_raw = Raw.Handle.widget_to_rid old_widget in
         Widget.destroy old_widget;
         let stale_inert =
           (not (Widget.is_valid old_widget))
           && Controls.label_get_text old_widget = ""
           && Widget.get_name old_widget = ""
         in
         (match Widget.create Types.Widget_type.Label with
          | Error _ -> false
          | Ok fresh ->
              Widget.set_name fresh "cross.fixture.old";
              Controls.label_set_text fresh "fresh";
              let fresh_ok =
                Raw.Handle.widget_to_rid fresh <> old_raw
                && Widget.is_valid fresh
                && Controls.label_get_text fresh = "fresh"
              in
              Widget.destroy fresh;
              stale_inert && fresh_ok));
  check "cross-binding fixture stale_handles: window handle"
    (match Window.create "cross.fixture.window" ~width:120 ~height:80 with
     | Error _ -> false
     | Ok old_window ->
         let old_raw = Raw.Handle.window_to_rid old_window in
         Window.destroy old_window;
         let stale_inert =
           (not (Window.is_valid old_window))
           && Window.get_title old_window = ""
           && Window.get_size old_window = (0, 0)
         in
         (match Window.create "cross.fixture.fresh" ~width:120 ~height:80 with
          | Error _ -> false
          | Ok fresh ->
              let fresh_raw = Raw.Handle.window_to_rid fresh in
              Window.set_title fresh "fresh";
              let fresh_ok =
                fresh_raw <> old_raw
                && Window.is_valid fresh
                && Window.get_title fresh = "fresh"
              in
              Window.destroy fresh;
              stale_inert && fresh_ok));
  check "cross-binding fixture destroy_prunes_registry"
    (let before = Testing.test_event_count () in
     match Window.create_from_xml
             "<Window Title='cross.fixture.prune' Width='120' Height='80'><Button Name='button' Text='go'/></Window>" with
     | Error _ -> false
     | Ok window ->
         (match Widget.find (Types.Window_target window) "button" with
          | None ->
              Window.destroy window;
              false
          | Some button ->
              let subscription =
                Events.Button.on_clicked button (fun () -> ())
              in
              let bound = Testing.test_event_count () = before + 1 in
              Widget.destroy button;
              let pruned = Testing.test_event_count () = before in
              Subscription.dispose subscription;
              Window.destroy window;
              bound && pruned));
  check "cross-binding fixture exception_fallbacks"
    (let click_ok =
       match Window.create_from_xml
               "<Window Title='cross.fixture.click' Width='120' Height='80'><Button Name='button' Text='go'/></Window>" with
       | Error _ -> false
       | Ok window ->
           (match Widget.find (Types.Window_target window) "button" with
            | None ->
                Window.destroy window;
                false
            | Some button ->
                let throwing =
                  Events.Button.on_clicked button (fun () -> failwith "cross fixture boom")
                in
                ignore (Testing.test_click button);
                Subscription.dispose throwing;
                let clicks = ref 0 in
                let current =
                  Events.Button.on_clicked button (fun () -> incr clicks)
                in
                ignore (Testing.test_click button);
                Subscription.dispose current;
                let ok = !clicks = 1 && Widget.is_valid button in
                Window.destroy window;
                ok)
     in
     let close_ok =
       match Window.create "cross.fixture.close" ~width:120 ~height:80 with
       | Error _ -> false
       | Ok window ->
           let subscription =
             Events.Window.on_close window (fun () -> failwith "cross fixture close")
           in
           let kept_open =
             not (Testing.test_event_close window) && Window.is_valid window
           in
           Subscription.dispose subscription;
           let absent_allows = Testing.test_event_close window in
           Window.destroy window;
           kept_open && absent_allows
     in
     click_ok && close_ok);
  check "cross-binding fixture bool_agreement"
    (let contrast_before = Accessibility.get_high_contrast () in
     Accessibility.set_high_contrast true;
     let contrast_true = Accessibility.get_high_contrast () in
     Accessibility.set_high_contrast false;
     let contrast_false = not (Accessibility.get_high_contrast ()) in
     Accessibility.set_high_contrast contrast_before;
     let contrast_ok = contrast_true && contrast_false in
     match Controls.button_create "cross.fixture.bool" with
     | Error _ -> false
     | Ok widget ->
         Widget.set_enabled widget false;
         let disabled = not (Widget.is_enabled widget) in
         Widget.set_enabled widget true;
         let enabled = Widget.is_enabled widget in
         Widget.set_enabled widget false;
         let disabled_again = not (Widget.is_enabled widget) in
         Widget.destroy widget;
         contrast_ok && disabled && enabled && disabled_again);
  check "cross-binding fixture error_conversion"
    (let unknown =
       { Error.code = Types.Error.Unknown 999;
         severity = Types.Severity.Unknown 998;
         detail = "" }
     in
     Error.to_string unknown = "S998: E999"
     && Raw.Core.rerror_to_string 999 = "RVN_ERROR_UNKNOWN"
     && Raw.Core.rseverity_to_string 998 = "RVN_SEVERITY_UNKNOWN");

  (match Window.create_from_xml
           "<Window Title='phase3-actions' Width='240' Height='120'><Label Name='out' Text='before'/></Window>" with
   | Error _ -> check "phase3 parameterized action window" false
   | Ok window ->
       (match Widget.find (Types.Window_target window) "out" with
        | None ->
            Window.destroy window;
            check "phase3 parameterized action label" false
        | Some label ->
            let captured = ref None in
            let last_sender = ref None in
            let last_name = ref "" in
            let last_count = ref (-1) in
            let ok =
              match
                Action.bind_with_parameters "phase3.add"
                  ~signature:"(value: number): number"
                  (fun context ->
                     captured := Some context;
                     last_sender := Some (Action.Context.sender context);
                     last_name := Action.Context.name context;
                     last_count := Action.Context.argument_count context;
                     Action.Context.return_number context
                       (Action.Context.get_number context 0 +. 1.0))
              with
              | Error _ ->
                  check "phase3 bind_with_parameters" false;
                  false
              | Ok add_subscription ->
                  let loaded =
                    Script.load
                      "fn phase3.call_add() { ui.setText(\"out\", phase3.add(41).toString()); }"
                      (Some "phase3.rvs")
                  in
                  check "phase3 script with typed action loads" loaded;
                  if loaded then begin
                    Action.fire "phase3.call_add" ();
                    check "parameterized action returns a value to scripts"
                      (Controls.label_get_text label = "42");
                    check "context exposes sender/name/count"
                      (!last_count = 1
                       && !last_name = "phase3.add"
                       && (match !last_sender with
                           | Some sender -> not (Widget.is_valid sender)
                           | None -> false));
                    check "context used after callback raises Invalid_argument"
                      (match !captured with
                       | Some context ->
                           (try
                              ignore (Action.Context.get_number context 0);
                              false
                            with Invalid_argument _ -> true)
                       | None -> false);
                    check "context used from another domain raises Invalid_argument"
                      (match !captured with
                       | Some context ->
                           (try
                              Domain.spawn (fun () ->
                                  ignore (Action.Context.name context))
                              |> Domain.join;
                              false
                            with Invalid_argument _ -> true)
                       | None -> false)
                  end;
                  Subscription.dispose add_subscription;
                  loaded
            in
            if ok then begin
              (match
                 Action.bind_with_parameters "phase3.greet"
                   ~signature:"(text: string, flag: bool): string"
                   (fun context ->
                      let text = Action.Context.get_text context 0 in
                      let flag = Action.Context.get_flag context 1 in
                      Action.Context.return_text context
                        (text ^ (if flag then "!" else ".")))
               with
               | Error _ -> check "phase3 bind greet action" false
               | Ok greet_subscription ->
                   let loaded =
                     Script.load
                       "fn phase3.call_greet() { ui.setText(\"out\", phase3.greet(\"Raven\", true)); }"
                       (Some "phase3_greet.rvs")
                   in
                   if loaded then begin
                     Action.fire "phase3.call_greet" ();
                     check "parameterized action reads text and flag and returns text"
                       (Controls.label_get_text label = "Raven!")
                   end else
                     check "phase3 greet script loads" false;
                   Subscription.dispose greet_subscription);
              (match
                 Action.bind_with_parameters "phase3.flag"
                   ~signature:"(flag: bool): bool"
                   (fun context ->
                      Action.Context.return_flag context
                        (Action.Context.get_flag context 0))
               with
               | Error _ -> check "phase3 bind flag action" false
               | Ok flag_subscription ->
                   let loaded =
                     Script.load
                       "fn phase3.call_flag() { if (phase3.flag(true)) { ui.setText(\"out\", \"flag_ok\"); } else { ui.setText(\"out\", \"flag_bad\"); } }"
                       (Some "phase3_flag.rvs")
                   in
                   if loaded then begin
                     Action.fire "phase3.call_flag" ();
                     check "parameterized action returns a flag to scripts"
                       (Controls.label_get_text label = "flag_ok")
                   end else
                     check "phase3 flag script loads" false;
                   Subscription.dispose flag_subscription);
              (match
                 Action.bind_with_parameters "phase3.explicit_fail" ~signature:"()"
                   (fun context ->
                      Action.Context.fail context "phase3 explicit fail")
               with
               | Error _ -> check "phase3 bind explicit fail action" false
               | Ok explicit_fail_subscription ->
                   let loaded =
                     Script.load
                       "fn phase3.call_explicit_fail() { ui.setText(\"out\", \"before_explicit_fail\"); phase3.explicit_fail(); ui.setText(\"out\", \"after_explicit_fail\"); }"
                       (Some "phase3_explicit_fail.rvs")
                   in
                   if loaded then begin
                     Action.fire "phase3.call_explicit_fail" ();
                     check "explicit Action.Context.fail stops the script"
                       (Controls.label_get_text label = "before_explicit_fail")
                   end else
                     check "phase3 explicit fail script loads" false;
                   Subscription.dispose explicit_fail_subscription);
              let bind_fail =
                Action.bind_with_parameters "phase3.fail"
                  ~signature:"(value: number)"
                  (fun _ -> failwith "phase3 handler boom")
              in
              (match bind_fail with
               | Error _ -> check "phase3 bind failing action" false
               | Ok fail_subscription ->
                   let loaded =
                     Script.load
                       "fn phase3.call_fail() { ui.setText(\"out\", \"before_fail\"); phase3.fail(1); ui.setText(\"out\", \"after_fail\"); }"
                       (Some "phase3_fail.rvs")
                   in
                   if loaded then begin
                     Action.fire "phase3.call_fail" ();
                     check "parameterized action exception calls Raction_fail"
                       (Controls.label_get_text label = "before_fail")
                   end else
                     check "phase3 failing script loads" false;
                   Subscription.dispose fail_subscription)
            end;
            Script.reset ();
            Window.destroy window));

  (* Accepted OCaml hardening: transactional window content, tree-item
     ownership, single-child replacement, destroy refusals and guards,
     window close/ownership pruning, raw callback protection and timers. *)
  check "Window.set_content keeps a descendant that becomes the content"
    (match Window.create "set-content-descendant" ~width:120 ~height:80 with
     | Error _ -> false
     | Ok window ->
         let ok =
           match Widget.create Types.Widget_type.Vbox with
           | Error _ -> false
           | Ok box ->
               (match Controls.button_create "go" with
                | Error _ -> Widget.destroy box; false
                | Ok button ->
                    let added =
                      match Widget.add_child ~parent:box ~child:button with
                      | Ok _ -> true
                      | Error _ -> false
                    in
                    Window.set_content ~window ~widget:box;
                    let clicks = ref 0 in
                    let subscription =
                      Events.Button.on_clicked button (fun () -> incr clicks)
                    in
                    let before = Testing.test_event_count () in
                    Window.set_content ~window ~widget:button;
                    let content_ok =
                      match Window.get_content window with
                      | Some content -> Widget.equal content button
                      | None -> false
                    in
                    let button_valid = Widget.is_valid button in
                    let box_gone = not (Widget.is_valid box) in
                    ignore (Testing.test_click button);
                    let event_kept =
                      Testing.test_event_count () = before && !clicks = 1
                    in
                    Subscription.dispose subscription;
                    Window.destroy window;
                    added && content_ok && button_valid && box_gone && event_kept)
         in
         ok);
  check "Window.set_content refuses an invalid replacement without pruning"
    (match Window.create "set-content-refused" ~width:120 ~height:80 with
     | Error _ -> false
     | Ok window ->
         (match Controls.button_create "old", Controls.label_create "fresh" with
          | Ok old_content, Ok fresh ->
              Window.set_content ~window ~widget:old_content;
              let clicks = ref 0 in
              let subscription =
                Events.Button.on_clicked old_content (fun () -> incr clicks)
              in
              let before = Testing.test_event_count () in
              let fresh_raw = Raw.Handle.widget_to_rid fresh in
              Raw.Widget.rwidget_destroy fresh_raw;
              let fresh_current =
                Raw.Handle.widget_to_rid fresh <> Raw.Types.r_invalid_id
              in
              Window.set_content ~window ~widget:fresh;
              let content_same =
                match Window.get_content window with
                | Some content -> Widget.equal content old_content
                | None -> false
              in
              let old_valid = Widget.is_valid old_content in
              let events_kept = Testing.test_event_count () = before in
              ignore (Testing.test_click old_content);
              let old_fired = !clicks = 1 in
              let fresh_not_marked =
                Raw.Handle.widget_to_rid fresh <> Raw.Types.r_invalid_id
              in
              Subscription.dispose subscription;
              Window.destroy window;
              ignore (Error.get_last ());
              fresh_current && content_same && old_valid && events_kept
              && old_fired && fresh_not_marked
          | _ -> Window.destroy window; false));
  check "window content mutation and destroy reject a wrong thread"
    (match Window.create "wrong-thread-content" ~width:120 ~height:80 with
     | Error _ -> false
     | Ok window ->
         (match Controls.label_create "content" with
          | Error _ -> Window.destroy window; false
          | Ok label ->
              Window.set_content ~window ~widget:label;
              let off_thread function_ =
                try
                  Domain.spawn function_ |> Domain.join;
                  false
                with Invalid_argument _ -> true
              in
              let set_raised =
                off_thread (fun () ->
                    Window.set_content ~window ~widget:label)
              in
              let clear_raised =
                off_thread (fun () -> Window.clear_content window)
              in
              let destroy_raised =
                off_thread (fun () -> Window.destroy window)
              in
              let widget_destroy_raised =
                off_thread (fun () -> Widget.destroy label)
              in
              let intact =
                Window.is_valid window && Widget.is_valid label
                && (match Window.get_content window with
                    | Some content -> Widget.equal content label
                    | None -> false)
              in
              Window.destroy window;
              let stale_inert =
                try
                  Domain.spawn (fun () -> Widget.destroy label) |> Domain.join;
                  true
                with Invalid_argument _ -> false
              in
              set_raised && clear_raised && destroy_raised
              && widget_destroy_raised && intact && stale_inert));
  check "single-child replacement prunes only the replaced child"
    (let containers = [
       Types.Widget_type.Border; Types.Widget_type.Size_box;
       Types.Widget_type.Expander; Types.Widget_type.Button;
       Types.Widget_type.Background_blur;
     ] in
     let modes = [
       (fun ~parent ~child -> Widget.add_child ~parent ~child);
       (fun ~parent ~child -> Widget.insert_child ~parent ~child 0);
     ] in
     List.for_all
       (fun type_ ->
          List.for_all
            (fun replace ->
               match Widget.create type_, Controls.button_create "old",
                     Controls.button_create "fresh" with
               | Ok parent, Ok old_child, Ok fresh ->
                   let added =
                     match Widget.add_child ~parent ~child:old_child with
                     | Ok _ -> true
                     | Error _ -> false
                   in
                   let base = Testing.test_event_count () in
                   let old_subscription =
                     Events.Button.on_clicked old_child (fun () -> ())
                   in
                   let replaced =
                     match replace ~parent ~child:fresh with
                     | Ok _ -> true
                     | Error _ -> false
                   in
                   let child_is_new =
                     match Widget.get_child parent 0 with
                     | Some child -> Widget.equal child fresh
                     | None -> false
                   in
                   let old_gone =
                     not (Widget.is_valid old_child)
                     && Raw.Handle.widget_to_rid old_child
                        = Raw.Types.r_invalid_id
                   in
                   let event_pruned =
                     Testing.test_event_count () = base
                   in
                   let fresh_valid = Widget.is_valid fresh in
                   Subscription.dispose old_subscription;
                   Widget.destroy parent;
                   let fresh_gone = not (Widget.is_valid fresh) in
                   added && replaced && child_is_new && old_gone
                   && event_pruned && fresh_valid && fresh_gone
               | _ -> false)
            modes)
       containers);
  check "single-child replacement refusal keeps the old child"
    (match Widget.create Types.Widget_type.Border,
           Controls.button_create "old", Controls.label_create "fresh" with
     | Ok parent, Ok old_child, Ok fresh ->
         let added =
           match Widget.add_child ~parent ~child:old_child with
           | Ok _ -> true
           | Error _ -> false
         in
         let old_subscription =
           Events.Button.on_clicked old_child (fun () -> ())
         in
         let base = Testing.test_event_count () in
         let fresh_raw = Raw.Handle.widget_to_rid fresh in
         Raw.Widget.rwidget_destroy fresh_raw;
         let refused =
           match Widget.add_child ~parent ~child:fresh with
           | Error _ -> true
           | Ok _ -> false
         in
         let old_intact =
           Widget.is_valid old_child
           && (match Widget.get_child parent 0 with
               | Some child -> Widget.equal child old_child
               | None -> false)
         in
         let events_kept = Testing.test_event_count () = base in
         let fresh_not_marked =
           Raw.Handle.widget_to_rid fresh <> Raw.Types.r_invalid_id
         in
         Subscription.dispose old_subscription;
         Widget.destroy parent;
         ignore (Error.get_last ());
         added && refused && old_intact && events_kept && fresh_not_marked
     | _ -> false);
  check "add_child failures report a fresh error instead of a stale one"
    (let modes = [
       ("Rwidget_add_child",
        fun ~parent ~child -> Widget.add_child ~parent ~child);
       ("Rwidget_insert_child",
        fun ~parent ~child -> Widget.insert_child ~parent ~child 0);
     ] in
     List.for_all
       (fun (what, replace) ->
          match Widget.create Types.Widget_type.Border,
                Controls.button_create "old",
                Controls.button_create "fresh" with
          | Ok parent, Ok old_child, Ok fresh ->
              (match Widget.add_child ~parent ~child:old_child with
               | Error _ ->
                   Widget.destroy parent;
                   Widget.destroy fresh;
                   false
               | Ok _ ->
                   let destroyed_parent = ref false in
                   let callback =
                     Some (fun _widget _user ->
                         destroyed_parent := true;
                         Widget.destroy parent)
                   in
                   Raw.Widget.rwidget_set_destroy_callback
                     (Raw.Handle.widget_to_rid old_child)
                     callback Ctypes.null;
                   ignore (Error.get_last ());
                   let seen_errors = ref [] in
                   let record_stale (error : Error.t) =
                     seen_errors := error.detail :: !seen_errors
                   in
                   Error.set_callback (Some record_stale);
                   Raw.Window.rwindow_set_title Raw.Types.r_invalid_id
                     "stale add_child error";
                   let stale_recorded =
                     List.exists
                       (fun detail ->
                          contains_substring detail "Rwindow_set_title"
                          && contains_substring detail "invalid window handle")
                       !seen_errors
                   in
                   Error.set_callback None;
                   let result = replace ~parent ~child:fresh in
                   let cleared = Error.get_last () = None in
                   let ok =
                     !destroyed_parent
                     && stale_recorded
                     && (match result with
                         | Error (error : Error.t) ->
                             error.code = Types.Error.Error_invalid_id
                             && error.detail = what
                             && not (contains_substring error.detail "stale")
                         | Ok _ -> false)
                     && cleared
                   in
                   Widget.destroy fresh;
                   ok)
          | _ -> false)
       modes);
  check "tree item destroy and Widget.destroy dispatch by handle tag"
    (match Widget.create Types.Widget_type.Tree_view with
     | Error _ -> false
     | Ok tree ->
         let add parent text =
           match Controls.tree_view_add_item ~tree_view:tree
                   ~parent_item:parent text with
           | Ok item -> Some item
           | Error _ -> None
         in
         let result =
           match add None "top", add None "dispose" with
           | Some top, Some disposable ->
               (match add (Some top) "child" with
                | None -> false
                | Some child ->
                    (match add (Some child) "grand" with
                     | None -> false
                     | Some grand ->
                         let before =
                           Widget.is_valid top && Widget.is_valid child
                           && Widget.is_valid grand
                           && Controls.tree_item_is_valid child
                         in
                         Controls.tree_item_destroy child;
                         let after_child =
                           not (Controls.tree_item_is_valid child)
                           && not (Controls.tree_item_is_valid grand)
                           && not (Widget.is_valid child)
                           && not (Widget.is_valid grand)
                           && Raw.Handle.widget_to_rid child
                              = Raw.Types.r_invalid_id
                           && Widget.is_valid top
                         in
                         Widget.destroy top;
                         let after_top =
                           not (Widget.is_valid top)
                           && not (Controls.tree_item_is_valid top)
                           && Widget.is_valid tree
                         in
                         let was_valid = Widget.is_valid disposable in
                         Widget.dispose disposable;
                         let disposed =
                           was_valid && not (Widget.is_valid disposable)
                           && Raw.Handle.widget_to_rid disposable
                              = Raw.Types.r_invalid_id
                         in
                         before && after_child && after_top && disposed))
           | _ -> false
         in
         Widget.destroy tree;
         result);
  check "tree_view_clear_items prunes nested items and tree destroy prunes items"
    (match Widget.create Types.Widget_type.Tree_view,
           Widget.create Types.Widget_type.Tree_view with
     | Ok tree1, Ok tree2 ->
         let add tree parent text =
           match Controls.tree_view_add_item ~tree_view:tree
                   ~parent_item:parent text with
           | Ok item -> Some item
           | Error _ -> None
         in
         let result =
           match add tree1 None "top" with
           | None -> false
           | Some top ->
               (match add tree1 (Some top) "child", add tree1 None "second" with
                | Some child, Some second ->
                    let before =
                      Widget.is_valid top && Widget.is_valid child
                      && Widget.is_valid second
                    in
                    Controls.tree_view_clear_items tree1;
                    let cleared =
                      not (Widget.is_valid top)
                      && not (Widget.is_valid child)
                      && not (Widget.is_valid second)
                      && Raw.Handle.widget_to_rid top
                         = Raw.Types.r_invalid_id
                      && Raw.Handle.widget_to_rid child
                         = Raw.Types.r_invalid_id
                      && Widget.is_valid tree1
                    in
                    let tree2_ok =
                      match add tree2 None "item" with
                      | None -> false
                      | Some item ->
                          (match add tree2 (Some item) "nested" with
                           | None -> false
                           | Some nested ->
                               Widget.destroy tree2;
                               not (Widget.is_valid item)
                               && not (Widget.is_valid nested)
                               && Raw.Handle.widget_to_rid item
                                  = Raw.Types.r_invalid_id)
                    in
                    before && cleared && tree2_ok
                | _ -> false)
         in
         Widget.destroy tree1;
         Widget.destroy tree2;
         result
     | _ -> false);
  check "Window.destroy prunes island widgets and keeps application-owned popups"
    (let island_ok =
       match Window.create "destroy-island" ~width:120 ~height:80,
             Shell.island_create () with
       | Ok window, Ok island ->
           (match Controls.button_create "island-child" with
            | Error _ -> Window.destroy window; false
            | Ok child ->
                let added =
                  match Widget.add_child ~parent:island ~child with
                  | Ok _ -> true
                  | Error _ -> false
                in
                let base = Testing.test_event_count () in
                let subscription =
                  Events.Button.on_clicked child (fun () -> ())
                in
                Shell.window_set_island ~window ~widget:(Some island);
                let got =
                  match Shell.window_get_island window with
                  | Some got -> Widget.equal got island
                  | None -> false
                in
                Window.destroy window;
                let pruned =
                  not (Window.is_valid window)
                  && not (Widget.is_valid island)
                  && not (Widget.is_valid child)
                  && Testing.test_event_count () = base
                  && Shell.window_get_island window = None
                in
                Subscription.dispose subscription;
                added && got && pruned)
       | _ -> false
     in
     let popup_ok =
       match Window.create "destroy-popup" ~width:120 ~height:80,
             Widget.create Types.Widget_type.Menu with
       | Ok window, Ok menu ->
           let added =
             match Controls.menu_add_item menu "item" with
             | Ok item ->
                 let menu_open =
                   Controls.menu_open ~menu ~window ~x:10.0 ~y:10.0
                 in
                 let count = Window.get_popup_count window in
                 let got =
                   match Window.get_popup window 0 with
                   | Some popup -> Widget.equal popup menu
                   | None -> false
                 in
                 let kept_after_destroy =
                   count = 1 && got
                   && Widget.is_valid menu
                   && Widget.is_valid item
                   && Raw.Handle.widget_to_rid menu
                      <> Raw.Types.r_invalid_id
                 in
                 let reopen_ok =
                   match Window.create "destroy-popup-reopen"
                           ~width:120 ~height:80 with
                   | Error _ -> false
                   | Ok next ->
                       Controls.menu_open ~menu ~window:next
                         ~x:10.0 ~y:10.0;
                       let reopened = Window.get_popup_count next = 1 in
                       Window.destroy next;
                       reopened && Widget.is_valid menu
                 in
                 Widget.destroy menu;
                 let pruned =
                   not (Widget.is_valid menu)
                   && not (Widget.is_valid item)
                 in
                 ignore menu_open;
                 kept_after_destroy && reopen_ok && pruned
             | Error _ -> Window.destroy window; false
           in
           added
       | _ -> false
     in
     island_ok && popup_ok);
  check "Window.destroy prunes recursively owned windows and their content"
    (match Window.create "owner-root" ~width:120 ~height:80,
           Window.create "owner-child" ~width:120 ~height:80,
           Window.create "owner-grandchild" ~width:120 ~height:80 with
     | Ok owner, Ok owned, Ok grandchild ->
         let owner_set =
           ignore (Window.set_owner ~window:owned ~owner:(Some owner));
           ignore (Window.set_owner ~window:grandchild ~owner:(Some owned));
           true
         in
         let tracking_ok =
           match Window.get_owner owned, Window.get_owner grandchild with
           | Some got_owner, Some got_owner2 ->
               Raw.Handle.window_to_rid got_owner = Raw.Handle.window_to_rid owner
               && Raw.Handle.window_to_rid got_owner2
                  = Raw.Handle.window_to_rid owned
           | _ -> false
         in
         let content_ok =
           match Controls.button_create "owned-content" with
           | Error _ -> false
           | Ok child ->
               Window.set_content ~window:owned ~widget:child;
               let base = Testing.test_event_count () in
               let owned_sub =
                 Events.Window.on_resize owned (fun _ _ -> ())
               in
               let child_sub =
                 Events.Button.on_clicked child (fun () -> ())
               in
               let before_destroy = Testing.test_event_count () in
               Window.destroy owner;
               let pruned =
                 not (Window.is_valid owner)
                 && not (Window.is_valid owned)
                 && not (Window.is_valid grandchild)
                 && not (Widget.is_valid child)
                 && Raw.Handle.window_to_rid owned
                    = Raw.Types.r_invalid_id
                 && Raw.Handle.window_to_rid grandchild
                    = Raw.Types.r_invalid_id
                 && Raw.Handle.widget_to_rid child
                    = Raw.Types.r_invalid_id
                 && Testing.test_event_count () = base
                 && before_destroy = base + 2
               in
               Subscription.dispose owned_sub;
               Subscription.dispose child_sub;
               pruned
         in
         owner_set && tracking_ok && content_ok
     | _ -> false);
  check "detaching a window keeps its owned children and destroy prunes them"
    (match Window.create "detach-root" ~width:120 ~height:80,
           Window.create "detach-parent" ~width:120 ~height:80,
           Window.create "detach-child" ~width:120 ~height:80 with
     | Ok root, Ok parent, Ok child ->
         ignore (Window.set_owner ~window:parent ~owner:(Some root));
         ignore (Window.set_owner ~window:child ~owner:(Some parent));
         ignore (Window.set_owner ~window:parent ~owner:None);
         (match Controls.button_create "detach-child-content" with
          | Error _ ->
              Window.destroy root;
              Window.destroy parent;
              false
          | Ok content ->
              Window.set_content ~window:child ~widget:content;
              let tracking_ok =
                Window.get_owner parent = None
                && (match Window.get_owner child with
                    | Some owner -> Types.equal_window owner parent
                    | None -> false)
              in
              let base = Testing.test_event_count () in
              let child_sub =
                Events.Window.on_resize child (fun _ _ -> ())
              in
              let content_sub =
                Events.Button.on_clicked content (fun () -> ())
              in
              let before_destroy = Testing.test_event_count () in
              Window.destroy parent;
              let pruned =
                Window.is_valid root
                && not (Window.is_valid parent)
                && not (Window.is_valid child)
                && not (Widget.is_valid content)
                && Raw.Handle.window_to_rid child = Raw.Types.r_invalid_id
                && Raw.Handle.widget_to_rid content = Raw.Types.r_invalid_id
                && Testing.test_event_count () = base
                && before_destroy = base + 2
              in
              Subscription.dispose child_sub;
              Subscription.dispose content_sub;
              Window.destroy root;
              tracking_ok && pruned)
     | _ -> false);
  check "reparenting a window keeps its owned children and new owner prunes them"
    (match Window.create "reparent-root" ~width:120 ~height:80,
           Window.create "reparent-parent" ~width:120 ~height:80,
           Window.create "reparent-child" ~width:120 ~height:80,
           Window.create "reparent-new-owner" ~width:120 ~height:80 with
     | Ok root, Ok parent, Ok child, Ok new_owner ->
         ignore (Window.set_owner ~window:parent ~owner:(Some root));
         ignore (Window.set_owner ~window:child ~owner:(Some parent));
         ignore
           (Window.set_owner ~window:parent ~owner:(Some new_owner));
         (match Controls.button_create "reparent-child-content" with
          | Error _ ->
              Window.destroy new_owner;
              Window.destroy root;
              false
          | Ok content ->
              Window.set_content ~window:child ~widget:content;
              let tracking_ok =
                (match Window.get_owner parent with
                    | Some owner -> Types.equal_window owner new_owner
                    | None -> false)
                && (match Window.get_owner child with
                    | Some owner -> Types.equal_window owner parent
                    | None -> false)
              in
              let base = Testing.test_event_count () in
              let child_sub =
                Events.Window.on_resize child (fun _ _ -> ())
              in
              let content_sub =
                Events.Button.on_clicked content (fun () -> ())
              in
              let before_destroy = Testing.test_event_count () in
              Window.destroy new_owner;
              let pruned =
                not (Window.is_valid new_owner)
                && not (Window.is_valid parent)
                && not (Window.is_valid child)
                && not (Widget.is_valid content)
                && Window.is_valid root
                && Raw.Handle.window_to_rid child = Raw.Types.r_invalid_id
                && Raw.Handle.widget_to_rid content = Raw.Types.r_invalid_id
                && Testing.test_event_count () = base
                && before_destroy = base + 2
              in
              Subscription.dispose child_sub;
              Subscription.dispose content_sub;
              Window.destroy root;
              tracking_ok && pruned)
     | _ -> false);
  check "window close default, true and false paths prune correctly"
    (let default_ok =
       match Window.create "close-default" ~width:120 ~height:80 with
       | Error _ -> false
       | Ok window ->
           (match Controls.button_create "go" with
            | Error _ -> Window.destroy window; false
            | Ok child ->
                Window.set_content ~window ~widget:child;
                let base = Testing.test_event_count () in
                let subscription =
                  Events.Button.on_clicked child (fun () -> ())
                in
                Window.close window;
                let pruned =
                  not (Window.is_valid window)
                  && not (Widget.is_valid child)
                  && Raw.Handle.window_to_rid window
                     = Raw.Types.r_invalid_id
                  && Raw.Handle.widget_to_rid child
                     = Raw.Types.r_invalid_id
                  && Testing.test_event_count () = base
                in
                Subscription.dispose subscription;
                pruned)
     in
     let true_ok =
       match Window.create "close-true" ~width:120 ~height:80 with
       | Error _ -> false
       | Ok window ->
           (match Controls.button_create "go" with
            | Error _ -> Window.destroy window; false
            | Ok child ->
                Window.set_content ~window ~widget:child;
                let base = Testing.test_event_count () in
                let raw = Raw.Handle.window_to_rid window in
                let child_sub =
                  Events.Button.on_clicked child (fun () -> ())
                in
                let close_sub =
                  Events.Window.on_close window (fun () -> true)
                in
                Window.close window;
                let pruned =
                  not (Window.is_valid window)
                  && not (Widget.is_valid child)
                  && not (Raw.Window.rwindow_is_valid raw)
                  && Testing.test_event_count () = base
                in
                Subscription.dispose child_sub;
                Subscription.dispose close_sub;
                pruned)
     in
     let false_ok =
       match Window.create "close-false" ~width:120 ~height:80 with
       | Error _ -> false
       | Ok window ->
           (match Controls.button_create "go" with
            | Error _ -> Window.destroy window; false
            | Ok child ->
                Window.set_content ~window ~widget:child;
                let base = Testing.test_event_count () in
                let child_sub =
                  Events.Button.on_clicked child (fun () -> ())
                in
                let close_sub =
                  Events.Window.on_close window (fun () -> false)
                in
                let raw = Raw.Handle.window_to_rid window in
                let before_close = Testing.test_event_count () in
                Window.close window;
                let kept =
                  Window.is_valid window && Widget.is_valid child
                  && Raw.Window.rwindow_is_valid raw
                  && Testing.test_event_count () = before_close
                  && before_close = base + 2
                in
                Subscription.dispose close_sub;
                Window.close window;
                let pruned =
                  kept && not (Window.is_valid window)
                  && not (Widget.is_valid child)
                  && not (Raw.Window.rwindow_is_valid raw)
                  && Testing.test_event_count () = base
                in
                Subscription.dispose child_sub;
                pruned)
     in
     default_ok && true_ok && false_ok);
  check "event descriptor mismatch raises for a destroyed key before prune"
    (let before = Testing.test_event_count () in
     match Window.create "event-descriptor-stale" ~width:120 ~height:80 with
     | Error _ -> false
     | Ok window ->
         let raw = Raw.Handle.window_to_rid window in
         let subscription =
           Events.Window.on_close window (fun () -> true)
         in
         let bound = Testing.test_event_count () = before + 1 in
         Raw.Window.rwindow_destroy raw;
         let stale = not (Window.is_valid window) in
         let mismatch =
           try
             let extra = Testing.test_event_rebind_descriptor_alias window in
             Subscription.dispose extra;
             false
           with Invalid_argument _ -> true
         in
         Testing.test_event_prune ();
         let pruned = Testing.test_event_count () = before in
         let inert =
           try
             let extra = Testing.test_event_rebind_descriptor_alias window in
             Subscription.dispose extra;
             Testing.test_event_count () = before
           with Invalid_argument _ -> false
         in
         Subscription.dispose subscription;
         bound && stale && mismatch && pruned && inert);
  check "Testing.test_event_close is side-effect free"
    (match Window.create "close-dry-run" ~width:120 ~height:80 with
     | Error _ -> false
     | Ok window ->
         (match Controls.button_create "go" with
          | Error _ -> Window.destroy window; false
          | Ok child ->
              Window.set_content ~window ~widget:child;
              let raw = Raw.Handle.window_to_rid window in
              let base = Testing.test_event_count () in
              let subscription =
                Events.Window.on_close window (fun () -> true)
              in
              let allowed = Testing.test_event_close window in
              let unchanged =
                allowed && Window.is_valid window && Widget.is_valid child
                && Raw.Window.rwindow_is_valid raw
                && Testing.test_event_count () = base + 1
              in
              Subscription.dispose subscription;
              Window.destroy window;
              unchanged
              && not (Window.is_valid window)
              && not (Widget.is_valid child)
              && not (Raw.Window.rwindow_is_valid raw)
              && Testing.test_event_count () = base));
  check "window create/destroy cycles release default close hooks"
    (let before = Testing.test_window_close_hook_count () in
     let rec cycles remaining =
       if remaining = 0 then true
       else
         match Window.create "close-hook-cycle" ~width:120 ~height:80 with
         | Error _ -> false
         | Ok window ->
             let created_ok =
               Window.is_valid window
               && Testing.test_window_close_hook_count () = before + 1
             in
             Window.destroy window;
             created_ok
             && not (Window.is_valid window)
             && Testing.test_window_close_hook_count () = before
             && cycles (remaining - 1)
     in
     cycles 25);
  check "default close hook is released after Window.close"
    (let before = Testing.test_window_close_hook_count () in
     match Window.create "close-hook-release" ~width:120 ~height:80 with
     | Error _ -> false
     | Ok window ->
         let tracked =
           Window.is_valid window
           && Testing.test_window_close_hook_count () = before + 1
         in
         Window.close window;
         tracked
         && not (Window.is_valid window)
         && Testing.test_window_close_hook_count () = before);
  check "default close hooks are distinct collectable per-window closures"
    (let before = Testing.test_window_close_hook_count () in
     match Window.create "close-hook-weak-a" ~width:120 ~height:80,
           Window.create "close-hook-weak-b" ~width:120 ~height:80 with
     | Ok first, Ok second ->
         let installed =
           Window.is_valid first && Window.is_valid second
           && Testing.test_window_close_hook_count () = before + 2
         in
         let weak_first = Testing.test_window_close_hook_weak first in
         let weak_second = Testing.test_window_close_hook_weak second in
         let distinct = weak_values_distinct weak_first weak_second in
         Window.destroy first;
         Window.destroy second;
         Core.poll_events ();
         Gc.full_major ();
         Gc.compact ();
         installed && distinct
         && weak_cleared weak_first
         && weak_cleared weak_second
         && Testing.test_window_close_hook_count () = before
     | Ok first, Error _ -> Window.destroy first; false
     | Error _, Ok second -> Window.destroy second; false
     | Error _, Error _ -> false);
  check "Events.Window.on_close detaches default close hook bookkeeping"
    (let before = Testing.test_window_close_hook_count () in
     match Window.create "close-hook-override" ~width:120 ~height:80 with
     | Error _ -> false
     | Ok window ->
         let raw = Raw.Handle.window_to_rid window in
         let installed = Testing.test_window_close_hook_count () = before + 1 in
         let default_weak = Testing.test_window_close_hook_weak window in
         let decision = ref true in
         let subscription =
           Events.Window.on_close window (fun () -> !decision)
         in
         let detached = Testing.test_window_close_hook_count () = before in
         Gc.full_major ();
         Gc.compact ();
         let default_released = weak_cleared default_weak in
         decision := false;
         let false_decision = Testing.test_event_close window = false in
         decision := true;
         let true_decision = Testing.test_event_close window = true in
         decision := false;
         Window.close window;
         let kept =
           Window.is_valid window
           && Raw.Window.rwindow_is_valid raw
           && Testing.test_window_close_hook_count () = before
         in
         decision := true;
         Window.close window;
         let closed =
           not (Window.is_valid window)
           && not (Raw.Window.rwindow_is_valid raw)
         in
         Subscription.dispose subscription;
         installed && detached && default_released && false_decision
         && true_decision && kept && closed
         && Testing.test_window_close_hook_count () = before);
  check "Window.on_close rebinding keeps one wrapper and no extra hooks"
    (let before = Testing.test_window_close_hook_count () in
     match Window.create "close-hook-rebind" ~width:120 ~height:80 with
     | Error _ -> false
     | Ok window ->
         let base_events = Testing.test_event_count () in
         let decision = ref false in
         let first = Events.Window.on_close window (fun () -> !decision) in
         let detached = Testing.test_window_close_hook_count () = before in
         let second =
           Events.Window.on_close window (fun () -> not !decision)
         in
         let one_entry = Testing.test_event_count () = base_events + 1 in
         let rebound = Testing.test_event_close window = true in
         Subscription.dispose first;
         let still_bound = Testing.test_event_close window = true in
         Subscription.dispose second;
         let disposed_allows = Testing.test_event_close window = true in
         Window.destroy window;
         detached && one_entry && rebound && still_bound && disposed_allows
         && Testing.test_window_close_hook_count () = before
         && Testing.test_event_count () = base_events);
  check "throwing close handler keeps the native window open"
    (match Window.create "close-throw-native" ~width:120 ~height:80 with
     | Error _ -> false
     | Ok window ->
         (match Controls.button_create "go" with
          | Error _ -> Window.destroy window; false
          | Ok child ->
              Window.set_content ~window ~widget:child;
              let raw = Raw.Handle.window_to_rid window in
              let base = Testing.test_event_count () in
              let child_sub =
                Events.Button.on_clicked child (fun () -> ())
              in
              let close_sub =
                Events.Window.on_close window
                  (fun () -> failwith "save failed")
              in
              Window.close window;
              let kept =
                Window.is_valid window && Widget.is_valid child
                && Raw.Window.rwindow_is_valid raw
                && Testing.test_event_count () = base + 2
              in
              Subscription.dispose close_sub;
              Subscription.dispose child_sub;
              Window.destroy window;
              kept
              && not (Window.is_valid window)
              && not (Widget.is_valid child)
              && not (Raw.Window.rwindow_is_valid raw)
              && Testing.test_event_count () = base));
  check "window close keeps widget event handlers until native destroy completes"
    (match Window.create "close-lifetime" ~width:120 ~height:80,
           Controls.button_create "go" with
     | Ok window, Ok button ->
         Window.set_content ~window ~widget:button;
         let base = Testing.test_event_count () in
         let weak =
           let marker = ref () in
           let weak = Weak.create 1 in
           Weak.set weak 0 (Some marker);
           ignore
             (Events.Button.on_clicked button (fun () ->
                  ignore (Sys.opaque_identity marker)));
           weak
         in
         let alive_during_destroy = ref false in
         let destroy_callback =
           Some (fun _widget _user ->
               Gc.full_major ();
               Gc.compact ();
               alive_during_destroy := Weak.check weak 0)
         in
         Raw.Widget.rwidget_set_destroy_callback
           (Raw.Handle.widget_to_rid button)
           destroy_callback Ctypes.null;
         let close_sub =
           Events.Window.on_close window (fun () -> true)
         in
         Window.close window;
         let alive = !alive_during_destroy in
         Gc.full_major ();
         Gc.compact ();
         let released = not (Weak.check weak 0) in
         ignore (Sys.opaque_identity destroy_callback);
         Subscription.dispose close_sub;
         alive && released
         && not (Window.is_valid window)
         && not (Widget.is_valid button)
         && Testing.test_event_count () = base
     | _ -> false);
  check "window close handler can destroy the window during the callback"
    (match Window.create "close-reentrant" ~width:120 ~height:80,
           Controls.button_create "go" with
     | Ok window, Ok button ->
         Window.set_content ~window ~widget:button;
         let raw = Raw.Handle.window_to_rid window in
         let base = Testing.test_event_count () in
         let sub = Events.Button.on_clicked button (fun () -> ()) in
         let handler_ran = ref false in
         let close_sub =
           Events.Window.on_close window (fun () ->
               handler_ran := true;
               Window.destroy window;
               Gc.full_major ();
               Gc.compact ();
               true)
         in
         Window.close window;
         let ok =
           !handler_ran
           && not (Window.is_valid window)
           && not (Widget.is_valid button)
           && not (Raw.Window.rwindow_is_valid raw)
           && Raw.Handle.window_to_rid window = Raw.Types.r_invalid_id
           && Raw.Handle.widget_to_rid button = Raw.Types.r_invalid_id
           && Testing.test_event_count () = base
         in
         Subscription.dispose sub;
         Subscription.dispose close_sub;
         ok
     | _ -> false);
  check "native window close sweeps destroyed handles after confirmation"
    (match Window.create "native-close-sweep" ~width:120 ~height:80,
           Controls.button_create "go" with
     | Ok window, Ok button ->
         Window.set_content ~window ~widget:button;
         let raw = Raw.Handle.window_to_rid window in
         let base = Testing.test_event_count () in
         let sub = Events.Button.on_clicked button (fun () -> ()) in
         Raw.Window.rwindow_close raw;
         let destroyed_natively = not (Raw.Window.rwindow_is_valid raw) in
         let still_pending =
           Raw.Handle.window_to_rid window <> Raw.Types.r_invalid_id
           && Raw.Handle.widget_to_rid button <> Raw.Types.r_invalid_id
         in
         Core.poll_events ();
         let swept =
           not (Window.is_valid window)
           && not (Widget.is_valid button)
           && Raw.Handle.window_to_rid window = Raw.Types.r_invalid_id
           && Raw.Handle.widget_to_rid button = Raw.Types.r_invalid_id
           && Testing.test_event_count () = base
         in
         Subscription.dispose sub;
         destroyed_natively && still_pending && swept
     | _ -> false);
  check "Window.close prunes an inspector destroyed by its native callback"
    (match Window.create "inspector-parent" ~width:120 ~height:80 with
     | Error _ -> false
     | Ok target ->
         Window.set_inspector target true;
         (match Window.get_inspector target with
          | None -> Window.destroy target; false
          | Some inspector ->
              let raw = Raw.Handle.window_to_rid inspector in
              let content = Window.get_content inspector in
              let pick =
                Widget.find (Types.Window_target inspector) "pick"
              in
              (match pick with
               | None -> Window.destroy target; false
               | Some pick ->
                   let base = Testing.test_event_count () in
                   let pick_sub =
                     Events.Checkbox.on_changed pick (fun _ -> ())
                   in
                   let shown = Window.is_inspector_shown target in
                   let before_close = Testing.test_event_count () in
                   Window.close inspector;
                   let pruned =
                     shown
                     && before_close = base + 1
                     && not (Window.is_inspector_shown target)
                     && not (Window.is_valid inspector)
                     && not (Raw.Window.rwindow_is_valid raw)
                     && not (Widget.is_valid pick)
                     && (match content with
                         | Some root -> not (Widget.is_valid root)
                         | None -> false)
                     && Window.is_valid target
                     && Testing.test_event_count () = base
                   in
                   Subscription.dispose pick_sub;
                   Window.destroy target;
                   pruned
                   && not (Window.is_valid target)
                   && Testing.test_event_count () = base)));
  check "Window.close floats a dock panel home without pruning it"
    (match Window.create "dock-float-parent" ~width:300 ~height:200,
           Shell.dock_area_create (),
           Controls.button_create "panel" with
     | Ok window, Ok area, Ok panel ->
         Window.set_content ~window ~widget:area;
         Shell.dock_area_add_panel ~area ~panel "panel"
           Types.Dock_side.Left None 0.5;
         (match Shell.dock_area_float_panel ~area ~panel ~x:0 ~y:0 with
          | Error _ -> Window.destroy window; false
          | Ok floating ->
              let raw = Raw.Handle.window_to_rid floating in
              let base = Testing.test_event_count () in
              let panel_sub =
                Events.Button.on_clicked panel (fun () -> ())
              in
              let before_close = Testing.test_event_count () in
              Window.close floating;
              let closed =
                before_close = base + 1
                && not (Window.is_valid floating)
                && not (Raw.Window.rwindow_is_valid raw)
                && Window.is_valid window
                && Widget.is_valid panel
                && Shell.dock_area_get_panel_window ~area ~panel = None
                && Testing.test_event_count () = before_close
              in
              Subscription.dispose panel_sub;
              Window.destroy window;
              closed
              && not (Widget.is_valid panel)
              && Testing.test_event_count () = base)
     | _ -> false);
  check "font destroy refuses built-in and derived fonts and keeps handles"
    (let default_font = Resources.font_get_default () in
     Resources.font_destroy default_font;
     Resources.font_dispose default_font;
     let default_kept =
       Resources.font_is_valid default_font
       && Raw.Handle.font_to_rid default_font <> Raw.Types.r_invalid_id
     in
     let width, height = Resources.font_measure_text (Some default_font) 12.0 "x" in
     let derived_ok =
       match Resources.font_get_variant default_font Types.Font_style.Bold with
       | None -> false
       | Some derived ->
           Resources.font_destroy derived;
           Resources.font_dispose derived;
           Resources.font_is_valid derived
           && Raw.Handle.font_to_rid derived <> Raw.Types.r_invalid_id
     in
     ignore (width, height);
     default_kept && derived_ok);
  check "destroy wrappers reject live handles from a wrong thread"
    (let off_thread function_ =
       try
         Domain.spawn function_ |> Domain.join;
         false
       with Invalid_argument _ -> true
     in
     let widget_ok =
       match Controls.label_create "live-widget" with
       | Error _ -> false
       | Ok widget ->
           let raised = off_thread (fun () -> Widget.destroy widget) in
           let valid = Widget.is_valid widget in
           Widget.destroy widget;
           raised && valid
     in
     let window_ok =
       match Window.create "live-window" ~width:120 ~height:80 with
       | Error _ -> false
       | Ok window ->
           let raised = off_thread (fun () -> Window.destroy window) in
           let valid = Window.is_valid window in
           Window.destroy window;
           raised && valid
     in
     let texture_ok =
       match Resources.texture_create_from_svg
               "<svg xmlns='http://www.w3.org/2000/svg' width='2' height='2'><rect width='2' height='2' fill='red'/></svg>"
               2.0 with
       | Error _ -> false
       | Ok texture ->
           let raised =
             off_thread (fun () -> Resources.texture_destroy texture)
           in
           let valid = Resources.texture_is_valid texture in
           Resources.texture_destroy texture;
           raised && valid
     in
     let document_ok =
       match Xml.document_create "Window" with
       | Error _ -> false
       | Ok document ->
           let raised =
             off_thread (fun () -> Xml.document_destroy document)
           in
           let valid = Xml.document_is_valid document in
           Xml.document_destroy document;
           raised && valid
     in
     let pdf_ok =
       match Controls.pdf_document_create () with
       | Error _ -> false
       | Ok document ->
           let raised =
             off_thread (fun () -> Controls.pdf_document_delete document)
           in
           let valid =
             Raw.Handle.resource_to_rid document <> Raw.Types.r_invalid_id
           in
           Controls.pdf_document_delete document;
           raised && valid
     in
     let shader_ok =
       match Shader.effect_get Types.Effect.Aurora with
       | None -> true
       | Some shader ->
           let raised = off_thread (fun () -> Shader.destroy shader) in
           let valid = Shader.is_valid shader in
           Shader.destroy shader;
           raised && valid
     in
     let stale_ok =
       match Controls.label_create "stale-widget", Window.create "stale-window" ~width:80 ~height:60 with
       | Ok widget, Ok window ->
           Widget.destroy widget;
           Window.destroy window;
           (try
              Domain.spawn (fun () ->
                  Widget.destroy widget;
                  Window.destroy window)
              |> Domain.join;
              true
            with Invalid_argument _ -> false)
       | _ -> false
     in
     widget_ok && window_ok && texture_ok && document_ok && pdf_ok
     && shader_ok && stale_ok);
  check "raw parameterized action exception is logged and fails the action"
    (let handler_calls = ref 0 in
     let bound =
       try
         Raw.Core.action_bind_with_parameters "rawparam.fail" "(value: number)"
           (fun _context ->
              incr handler_calls;
              failwith "raw parameter handler boom");
         true
       with Invalid_argument _ -> false
     in
     let result =
       if not bound then false
       else
         match Window.create_from_xml
                 "<Window Title='raw-param' Width='200' Height='80'><Label Name='out' Text='before'/></Window>" with
         | Error _ -> false
         | Ok window ->
             (match Widget.find (Types.Window_target window) "out" with
              | None -> Window.destroy window; false
              | Some label ->
                  let loaded =
                    Script.load
                      "fn rawparam.call() { ui.setText(\"out\", \"before_raw_fail\"); rawparam.fail(1); ui.setText(\"out\", \"after_raw_fail\"); }"
                      (Some "raw_param_test.rvs")
                  in
                  let ok =
                    if not loaded then false
                    else
                      try
                        Action.fire "rawparam.call" ();
                        Controls.label_get_text label = "before_raw_fail"
                        && !handler_calls = 1
                      with _ -> false
                  in
                  Script.reset ();
                  Raw.Core.action_unbind "rawparam.fail";
                  Window.destroy window;
                  ok)
     in
     result);
  check "one-shot timer stop is inert off-thread before the handler runs"
    (let fired = ref false in
     let timer_ref = ref None in
     let during = ref true in
     let handler () =
       fired := true;
       (match !timer_ref with
        | Some timer ->
            (try
               Domain.spawn (fun () -> Core.timer_stop timer) |> Domain.join
             with Invalid_argument _ -> during := false)
        | None -> during := false)
     in
     (match Core.timer_start 0.0 ~repeating:false handler with
      | Error _ -> false
      | Ok timer ->
          timer_ref := Some timer;
          let did_fire =
            frames ~limit:500 (fun () -> !fired)
          in
          let after_ok =
            try
              Domain.spawn (fun () -> Core.timer_stop timer) |> Domain.join;
              true
            with Invalid_argument _ -> false
          in
          did_fire && !during && after_ok));
  check "a live repeating timer stop still rejects a wrong thread"
    (match Core.timer_start 10.0 ~repeating:true (fun () -> ()) with
     | Error _ -> false
     | Ok timer ->
         let raised =
           try
             Domain.spawn (fun () -> Core.timer_stop timer) |> Domain.join;
             false
           with Invalid_argument _ -> true
         in
         Core.timer_stop timer;
         raised);
  (* Re-pinned Raven APIs: window list, media players and new widgets. *)
  (match Controls.media_player_create () with
   | Ok player ->
       check "media player create/is_valid" (Controls.media_player_is_valid player);
       Controls.media_player_destroy player;
       check "media player destroy invalidates handle"
         (not (Controls.media_player_is_valid player))
   | Error _ -> check "media player create" false);
  (match Controls.sound_play "missing-media-file.xyz" 0.5 with
   | Error _ -> check "sound_play rejects missing file" true
   | Ok _ -> check "sound_play rejects missing file" false);
  (match Controls.video_view_create () with
   | Ok view ->
       let player = Controls.video_view_get_player view in
       (match player with
        | Some player ->
            check "video view player is valid"
              (Controls.media_player_is_valid player);
            Controls.media_player_destroy player;
            check "video view player destroy is refused"
              (Controls.media_player_is_valid player)
        | None -> check "video view exposes player" false);
       Widget.destroy view;
       (match player with
        | Some player ->
            ignore (Error.get_last ());
            Controls.media_player_destroy player;
            check "video view destroy invalidates player without native error"
              (not (Controls.media_player_is_valid player)
               && Error.get_last () = None)
        | None -> ())
   | Error _ -> check "video view create" false);
  (match Window.create "video-window" ~width:120 ~height:80,
         Controls.video_view_create () with
   | Ok window, Ok view ->
       Window.set_content ~window ~widget:view;
       (match Controls.video_view_get_player view with
        | Some player ->
            Window.destroy window;
            check "window destroy invalidates VideoView player"
              (not (Controls.media_player_is_valid player))
        | None ->
            check "window VideoView exposes player" false;
            Window.destroy window)
   | _ -> check "window VideoView player setup" false);
  (match Window.create "video-clear" ~width:120 ~height:80 with
   | Error _ -> check "window VideoView clear setup" false
   | Ok window ->
       (match Controls.video_view_create () with
        | Error _ ->
            Window.destroy window;
            check "window VideoView clear setup" false
        | Ok view ->
            Window.set_content ~window ~widget:view;
            (match Controls.video_view_get_player view with
             | Some player ->
                 Window.clear_content window;
                 check "window content clear invalidates VideoView player"
                   (not (Controls.media_player_is_valid player))
             | None -> check "window VideoView clear exposes player" false);
            Window.destroy window));
  (match Controls.lottie_view_create () with
   | Ok view ->
       check "lottie view starts unloaded"
         (not (Controls.lottie_view_is_loaded view));
       Widget.destroy view
   | Error _ -> check "lottie view create" false);
  (match Text_editor.rich_text_editor_create () with
   | Ok editor ->
       Text_editor.rich_text_editor_set_text editor "hello";
       check "rich text round-trips text"
         (Text_editor.rich_text_editor_get_text editor = "hello");
       check "rich text link is absent"
         (Text_editor.rich_text_editor_get_link editor = None);
       Text_editor.rich_text_editor_set_font ~editor ~font:None 12.0;
       Widget.destroy editor
   | Error _ -> check "rich text editor create" false);
  (match Widget.create Types.Widget_type.Tree_table with
   | Ok table ->
       check "tree table starts empty"
         (Controls.tree_table_get_node_count table = 0);
       Controls.tree_table_set_guide_lines table true;
       check "tree table guide lines toggle"
         (Controls.tree_table_get_guide_lines table);
       Widget.destroy table
   | Error _ -> check "tree table create" false);
  (match Tools.node_graph_create () with
   | Ok graph ->
       let group =
         Tools.node_graph_add_group graph "group"
           ~x:0.0 ~y:0.0 ~width:100.0 ~height:100.0
       in
       Tools.node_graph_set_minimap graph true;
       check "node graph group and minimap APIs"
         (group > 0
          && Tools.node_graph_get_group_count graph = 1
          && Tools.node_graph_get_minimap graph);
       Tools.node_graph_remove_group graph group;
       Widget.destroy graph
   | Error _ -> check "node graph create" false);
  (let before = Window.get_count () in
   match Window.create "window-list" ~width:80 ~height:60
           ~flags:Types.Window_flags.hidden with
   | Ok window ->
       let count = Window.get_count () in
       let found = ref false in
       for index = 0 to count - 1 do
         match Window.get_at index with
         | Some candidate when candidate = window -> found := true
         | _ -> ()
       done;
       check "Window.get_count/get_at includes the new window"
         (count = before + 1 && !found && Window.get_at count = None);
       Window.destroy window
   | Error _ -> check "Window.get_count/get_at" false);
  Core.shutdown ();
  Gc.full_major ();
  Gc.compact ();
  let held_event_released = not (Weak.check held_event_weak 0) in
  ignore (Sys.opaque_identity held_event_subscription);
  check "shutdown releases handlers held by subscriptions" held_event_released;
  check "Core.init starts a fresh session after shutdown"
    (match Core.init ~desc () with
     | Error _ -> false
     | Ok () ->
         Window.state_set_path (Some state_file);
         let stale_ok =
           match stale_window, stale_button with
           | Some window, Some button ->
               let reads_gone =
                 Window.get_title window = ""
                 && Widget.get_name button = ""
                 && Window.get_content window = None
                 && Widget.find (Types.Window_target window) "stale" = None
                 && not (Widget.is_valid button)
               in
               Window.set_title window "stale-write";
               Widget.destroy button;
               Window.destroy window;
               let event_count = Testing.test_event_count () in
               let stale_event =
                 Events.Button.on_clicked button (fun () -> ())
               in
               let event_inert = Testing.test_event_count () = event_count in
               Subscription.dispose stale_event;
               (match stale_subscription with
                | Some subscription -> Subscription.dispose subscription
                | None -> ());
               reads_gone && event_inert
           | _ -> false
         in
         let fresh_ok =
           match Window.create "after-reinit" ~width:80 ~height:60 with
           | Error _ -> false
           | Ok window ->
               let size = Window.size window in
               let title_ok = Window.get_title window = "after-reinit" in
               Window.destroy window;
               size = (80, 60) && title_ok
         in
         let ref_gone =
           match stale_ref with
           | None -> false
           | Some reference ->
               ignore (Error.get_last ());
               let result = Widget_ref.get reference in
               result = None && Error.get_last () = None
         in
         Core.shutdown ();
         stale_ok && fresh_ok && ref_gone);
  let cycles_ok = ref true in
  for _ = 1 to 5 do
    match Core.init ~desc () with
    | Error _ -> cycles_ok := false
    | Ok () ->
        Window.state_set_path (Some state_file);
        (match Window.create_from_xml
                 "<Window Title='cycle' Width='120' Height='80'><Button Name='button' Text='go'/></Window>" with
         | Error _ -> cycles_ok := false
         | Ok window ->
             (match Widget.find (Types.Window_target window) "button" with
              | None -> cycles_ok := false
              | Some button ->
                  let subscription =
                    Events.Button.on_clicked button (fun () -> ())
                  in
                  let action = Action.bind "cycle.action" (fun _ _ -> ()) in
                  let timer =
                    Core.timer_start 100.0 ~repeating:false (fun () -> ())
                  in
                  Error.set_callback (Some (fun _ -> ()));
                  if Testing.test_event_count () <> 1 then cycles_ok := false;
                  Core.shutdown ();
                  Subscription.dispose subscription;
                  (match action with
                   | Ok action -> Subscription.dispose action
                   | Error _ -> ());
                  (match timer with
                   | Ok timer -> Core.dispose_timer timer
                   | Error _ -> ());
                  Error.set_callback None;
                  if Testing.test_event_count () <> 0 then cycles_ok := false)
         )
  done;
  check "repeated init/shutdown does not grow event registry entries"
    !cycles_ok;
  let shutdown_race_ok = ref true in
  for _ = 1 to 8 do
    match Core.init ~desc () with
    | Error _ -> shutdown_race_ok := false
    | Ok () ->
        Window.state_set_path (Some state_file);
        let entered = Atomic.make false in
        let release = Atomic.make false in
        let finished = Atomic.make false in
        let handler, weak =
          let marker = ref () in
          let weak = Weak.create 1 in
          Weak.set weak 0 (Some marker);
          ((fun () ->
               ignore (Sys.opaque_identity marker);
               Atomic.set entered true;
               while not (Atomic.get release) do
                 Domain.cpu_relax ()
               done;
               Gc.full_major ();
               Gc.compact ();
               Atomic.set finished true),
           weak)
        in
        let subscription = Events.Core.on_device_reset handler in
        let worker =
          Domain.spawn (fun () -> Testing.test_event_device_reset ())
        in
        while not (Atomic.get entered) do
          Domain.cpu_relax ()
        done;
        Core.shutdown ();
        Gc.full_major ();
        Gc.compact ();
        let alive_while_active = Weak.check weak 0 in
        Atomic.set release true;
        Domain.join worker;
        Subscription.dispose subscription;
        Gc.full_major ();
        Gc.compact ();
        let released = not (Weak.check weak 0) in
        if not (Atomic.get finished && alive_while_active && released) then
          shutdown_race_ok := false
  done;
  check "active event callback survives concurrent shutdown/clear"
    !shutdown_race_ok;
  check "Core.timer_start while uninitialized raises Invalid_argument"
    (try
       Domain.spawn (fun () ->
           ignore (Core.timer_start 0.0 ~repeating:false (fun () -> ())))
       |> Domain.join;
       false
     with Invalid_argument _ -> true);
  check "uninitialized Action.bind/timer_start raise Invalid_argument"
    ((try
        ignore (Action.bind "test.uninitialized" (fun _ _ -> ()));
        false
      with Invalid_argument _ -> true)
     && (try
           ignore (Action.set_default_handler (fun _ _ -> ()));
           false
         with Invalid_argument _ -> true)
     && (try
           ignore (Core.timer_start 0.0 ~repeating:false (fun () -> ()));
           false
         with Invalid_argument _ -> true));
  if Sys.file_exists state_file then Sys.remove state_file;
  if !failures > 0 then begin
    Printf.printf "raven tests: %d failed\n%!" !failures;
    exit 1
  end;
  print_endline "raven tests: ok"
