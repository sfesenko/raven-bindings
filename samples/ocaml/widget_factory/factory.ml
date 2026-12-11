(* A GTK-style widget factory for Raven, in OCaml.

   The layout is ui.xml next to this folder. Run from that folder:
     ./widget_factory --test
     ./widget_factory
*)

open Raven

type state = {
  mutable window : Types.window option;
  mutable progress_value : float;
  mutable zoom_value : int;
  mutable recording : bool;
  mutable locked : bool;
  mutable previewing : bool;
  mutable toggle_a : bool;
  mutable toggle_b : bool;
}

let state = {
  window = None;
  progress_value = 0.25;
  zoom_value = 50;
  recording = false;
  locked = false;
  previewing = false;
  toggle_a = false;
  toggle_b = false;
}

let window () =
  match state.window with
  | Some window -> window
  | None -> failwith "the window is not created yet"

let find name =
  match state.window with
  | Some window -> Widget.find (Types.Window_target window) name
  | None -> None

let get name =
  match find name with
  | Some widget -> widget
  | None -> failwith ("ui.xml has no widget named " ^ name)

let valid widget = Widget.is_valid widget

let now_ms () = Unix.gettimeofday () *. 1000.0

let percentile values p =
  match values with
  | [] -> 0.0
  | _ ->
    let sorted = List.sort compare values in
    let n = List.length sorted in
    let index = int_of_float (Float.ceil (p /. 100.0 *. float_of_int n)) - 1 in
    let index = max 0 (min (n - 1) index) in
    List.nth sorted index

let max_value values = List.fold_left max 0.0 values

let activate_containing_tab widget =
  let rec walk child =
    match Widget.get_parent child with
    | None -> ()
    | Some parent ->
      if Widget.get_type parent = Types.Widget_type.Tab_view then begin
        let count = Layout.tab_view_get_tab_count parent in
        let rec find_tab index =
          if index < count then begin
            match Layout.tab_view_get_tab parent index with
            | Some tab when Widget.equal tab child ->
              Layout.tab_view_set_active parent index;
              true
            | _ -> find_tab (index + 1)
          end else
            false
        in
        if not (find_tab 0) then walk parent
      end else
        walk parent
  in
  walk widget

let set_named name value =
  match find name with
  | Some widget -> Controls.label_set_text widget value
  | None -> ()

let toast = ref None

let notify message =
  match !toast with
  | Some widget -> Controls.toast_show widget message 2.0
  | None -> ()

let say name message =
  set_named name message;
  notify message

let text_input name =
  match find name with Some widget -> Controls.text_input_get_text widget | None -> ""
let combo_text name =
  match find name with Some widget -> Controls.combo_box_get_text widget | None -> ""
let combo_selected name =
  match find name with Some widget -> Controls.combo_box_get_selected widget | None -> -1
let color_hex name =
  match find name with Some widget -> Tools.color_picker_get_hex widget | None -> ""
let slider name =
  match find name with Some widget -> Controls.slider_get_value widget | None -> 0.0
let spin name =
  match find name with Some widget -> Controls.spin_box_get_value widget | None -> 0.0
let checked name =
  match find name with Some widget -> Controls.checkbox_is_checked widget | None -> false
let on_off value = if value then "on" else "off"

let sync_preview () =
  match find "page2.preview", find "page2.text" with
  | Some preview, Some editor ->
      Controls.label_set_text preview (Text_editor.get_text editor)
  | _ -> ()

let page1_record _sender _action =
  state.recording <- not state.recording;
  Controls.button_set_text (get "page1.record")
    (if state.recording then "Stop" else "Record");
  say "page1.status"
    (if state.recording then "Recording..." else "Recording stopped.")

let page1_lock _sender _action =
  state.locked <- not state.locked;
  Controls.button_set_text (get "page1.lock")
    (if state.locked then "Unlock" else "Lock");
  List.iter
    (fun name ->
       match find name with
       | Some widget -> Widget.set_enabled widget (not state.locked)
       | None -> ())
    ["page1.first"; "page1.last"; "page1.address"];
  say "page1.status"
    (if state.locked then "Identity form locked." else "Identity form unlocked.")

let page1_open _sender _action =
  say "page1.status"
    (Printf.sprintf "Open menu: %s (%d)" (combo_text "page1.open")
       (combo_selected "page1.open"))

let page1_form _sender _action =
  let first = text_input "page1.first"
  and last = text_input "page1.last"
  and address = text_input "page1.address" in
  set_named "page1.form.status"
    (Printf.sprintf "First: %s  Last: %s  Address: %s" first last address);
  if String.length first > 0 || String.length last > 0 || String.length address > 0 then
    notify (Printf.sprintf "Form changed: %s %s" first last)

let page1_tree _sender _action =
  match Controls.tree_view_get_selected_item (get "page1.tree") with
  | Some item -> say "page1.status" ("Selected: " ^ Controls.tree_item_get_text item)
  | None -> ()

let page1_people _sender _action =
  let table = get "page1.people" in
  let row = Controls.table_get_selected table in
  if row >= 0 then
    say "page1.status"
      (Printf.sprintf "Person: %s, age %s"
         (Controls.table_get_cell table ~row ~column:0)
         (Controls.table_get_cell table ~row ~column:1))
  else
    say "page1.status" "No person selected."

let color_components name =
  Tools.color_picker_get_color (get name)

let page1_color _sender _action =
  let picker = get "page1.color" in
  let r, g, b, a = color_components "page1.color" in
  (match find "page1.preview" with
   | Some preview ->
       Widget.set_color preview Types.Color_role.Panel ~r ~g ~b ~a
   | None -> ());
  say "page1.status" ("Color: " ^ Tools.color_picker_get_hex picker)

let page1_tabs sender _action =
  say "page1.status"
    (Printf.sprintf "Tab %d of the left strip." (Layout.tab_view_get_active sender + 1))

let page2_zoom_in _sender _action =
  state.zoom_value <- min 200 (state.zoom_value + 10);
  set_named "page2.zoom" (string_of_int state.zoom_value);
  say "page2.status" (Printf.sprintf "Zoom: %d%%" state.zoom_value)

let page2_zoom_out _sender _action =
  state.zoom_value <- max 10 (state.zoom_value - 10);
  set_named "page2.zoom" (string_of_int state.zoom_value);
  say "page2.status" (Printf.sprintf "Zoom: %d%%" state.zoom_value)

let page2_tree _sender _action =
  match Controls.tree_view_get_selected_item (get "page2.languages") with
  | Some item -> say "page2.status" ("Language: " ^ Controls.tree_item_get_text item)
  | None -> ()

let page2_date _sender _action =
  say "page2.status" ("Date: " ^ Controls.date_picker_get_text (get "page2.date"))

let page2_text sender _action =
  sync_preview ();
  say "page2.status"
    (Printf.sprintf "Markdown: %d bytes, %d lines"
       (Text_editor.get_length sender) (Text_editor.get_line_count sender))

let page2_preview _sender _action =
  state.previewing <- not state.previewing;
  (match find "page2.text" with
   | Some editor ->
       Widget.set_visibility editor
         (if state.previewing then Types.Visibility.Collapsed else Types.Visibility.Visible)
   | None -> ());
  (match find "page2.preview.scroll" with
   | Some scroll ->
       Widget.set_visibility scroll
         (if state.previewing then Types.Visibility.Visible else Types.Visibility.Collapsed)
   | None -> ());
  (match find "page2.preview.button" with
   | Some button ->
       Controls.button_set_text button (if state.previewing then "Edit" else "Preview")
   | None -> ());
  if state.previewing then begin
    sync_preview ();
    set_named "page2.status" "Markdown preview"
  end else
    set_named "page2.status" "Markdown editor"

let page2_row sender _action =
  let message =
    if Some sender = find "page2.row.switch" then
      "Row 1 switch: " ^ on_off (checked "page2.row.switch")
    else if Some sender = find "page2.row.slider" then
      Printf.sprintf "Row 2 slider: %.1f" (slider "page2.row.slider")
    else if Some sender = find "page2.row.spin" then
      Printf.sprintf "Row 4 spin: %.1f" (spin "page2.row.spin")
    else if Some sender = find "page2.row.color" then
      "Row 5 color: " ^ color_hex "page2.row.color"
    else if Some sender = find "page2.row.check" then
      "Row 6 checkbox: " ^ on_off (checked "page2.row.check")
    else
      "Row changed."
  in
  say "page2.status" message

let page2_menu _sender action = say "page2.status" ("Menu action: " ^ action)
let page2_button _sender action = say "page2.status" ("Button action: " ^ action)

let page2_tabs sender _action =
  say "page2.status"
    (Printf.sprintf "Tab %d selected." (Layout.tab_view_get_active sender + 1))

let page3_text sender _action =
  say "input.status" ("Entry: " ^ Controls.text_input_get_text sender)
let page3_combo sender _action =
  say "input.status"
    (Printf.sprintf "Combo: %s (%d)" (Controls.combo_box_get_text sender)
       (Controls.combo_box_get_selected sender))

let page3_toggle sender _action =
  let state, widget =
    if Some sender = find "page3.toggle.a" then
      (state.toggle_a <- not state.toggle_a; (state.toggle_a, sender))
    else if Some sender = find "page3.toggle.b" then
      (state.toggle_b <- not state.toggle_b; (state.toggle_b, sender))
    else raise Exit
  in
  Controls.button_set_style widget
    (if state then Types.Button_style.Primary else Types.Button_style.Flat);
  say "input.status" ("Toggle button: " ^ on_off state)

let page3_check sender _action =
  say "input.status"
    (Printf.sprintf "Choice \"%s\": %s" (Controls.checkbox_get_text sender)
       (on_off (Controls.checkbox_is_checked sender)))

let page3_slider sender _action =
  say "input.status" (Printf.sprintf "Slider: %.1f" (Controls.slider_get_value sender))

let page3_spin sender _action =
  say "input.status" (Printf.sprintf "Spin: %.1f" (Controls.spin_box_get_value sender))

let page3_color sender _action =
  say "input.status" ("Color: " ^ Tools.color_picker_get_hex sender)

let page3_people _sender _action =
  let table = get "page3.people" in
  let row = Controls.table_get_selected table in
  if row >= 0 then
    say "input.status" ("Row: " ^ Controls.table_get_cell table ~row ~column:2)
  else say "input.status" "No table row selected."

let page3_tabs sender _action =
  say "input.status"
    (Printf.sprintf "Bottom tab %d selected." (Layout.tab_view_get_active sender + 1))

let page3_button _sender action = say "input.status" ("Button action: " ^ action)

let bench_action_len = ref 0

let bench_action _sender action =
  bench_action_len := !bench_action_len + String.length action

let progress_advance _sender action =
  if action = "progress.advance" then begin
    state.progress_value <- state.progress_value +. 0.1;
    if state.progress_value > 1.0 then state.progress_value <- 0.0;
    (match find "progress" with
     | Some progress -> Controls.progress_bar_set_value progress state.progress_value
     | None -> ());
    let percent = Printf.sprintf "%.0f%%" (state.progress_value *. 100.0) in
    set_named "progress.status" percent;
    notify ("Progress: " ^ percent)
  end

let dock_action _sender action =
  set_named "dock.status" ("Dock action fired at " ^ action);
  notify "Dock action fired"

let quit _sender _action = Core.quit 0

let subscriptions : (string, Subscription.t) Hashtbl.t = Hashtbl.create 32

let bind name handler =
  match Action.bind name handler with
  | Ok subscription ->
      Hashtbl.replace subscriptions name subscription
  | Error error ->
      Printf.eprintf "cannot bind %s: %s\n%!" name (Error.to_string error);
      exit 1

let unbind name =
  match Hashtbl.find_opt subscriptions name with
  | Some subscription ->
      Subscription.dispose subscription;
      Hashtbl.remove subscriptions name
  | None -> ()

let run test bench =
  let t0 = now_ms () in
  let headless = test || bench in
  let desc = {
    Core.app_name = "Widget factory";
    Core.backend = (if headless then Types.Backend.Null else Types.Backend.Default);
    Core.headless = headless;
    Core.worker_threads = 0;
    Core.disable_render_thread = false;
    Core.disable_vsync = false;
    Core.enable_validation = false;
    Core.ui_scale = 0.0;
  } in
  (match Core.init ~desc () with
   | Ok () -> ()
   | Error error ->
       Printf.eprintf "cannot start Raven: %s\n%!" (Error.to_string error);
       exit 1);

  let tInit = now_ms () in

  Style.theme_set_dark true;
  Style.theme_set_metric Types.Metric.Font_size 18.0;
  Style.theme_set_metric Types.Metric.Row_height 30.0;
  Style.theme_set_metric Types.Metric.Control_height 34.0;
  Style.theme_set_metric Types.Metric.Check_size 18.0;
  Style.theme_set_metric Types.Metric.Padding_x 12.0;
  Style.theme_set_metric Types.Metric.Padding_y 8.0;

  Error.set_callback (Some (fun error ->
    Printf.eprintf "raven: %s\n%!" error.Error.detail));

  let path = Filename.concat (Sys.getcwd ()) "ui.xml" in
  (match Window.create_from_xml_file path with
   | Ok window -> state.window <- Some window
   | Error error ->
       Core.shutdown ();
       Printf.eprintf "cannot create window from %s: %s\n%!" path
         (Error.to_string error);
       exit 1);

  let tWindow = now_ms () in

  toast := find "toast";
  let required = [
    "page1.status"; "page1.form.status"; "page1.tree"; "page1.people";
    "page1.preview"; "page1.color"; "page1.open"; "page1.first";
    "page1.last"; "page1.address"; "page1.record"; "page1.lock";
    "page2.status"; "page2.zoom"; "page2.languages"; "page2.date";
    "page2.text"; "page2.preview"; "page2.preview.scroll";
    "page2.preview.button"; "page2.row.switch"; "page2.row.slider";
    "page2.row.spin"; "page2.row.color"; "page2.row.check";
    "input.status"; "page3.spin.a"; "page3.spin.b"; "page3.slider.a";
    "page3.slider.b"; "page3.toggle.a"; "page3.toggle.b"; "page3.people";
    "progress"; "progress.status"; "dock.status"
  ] in
  List.iter
    (fun name ->
       if find name = None then begin
         Core.shutdown ();
         Printf.eprintf "ui.xml has no widget named %s\n%!" name;
         exit 1
       end)
    required;

  (match find "progress" with
   | Some progress -> Controls.progress_bar_set_value progress state.progress_value
   | None -> ());
  sync_preview ();

  bind "page1.record" page1_record;
  bind "page1.lock" page1_lock;
  bind "page1.open" page1_open;
  bind "page1.form" page1_form;
  bind "page1.tree" page1_tree;
  bind "page1.people" page1_people;
  bind "page1.color" page1_color;
  bind "page1.tabs" page1_tabs;

  bind "page2.zoom.in" page2_zoom_in;
  bind "page2.zoom.out" page2_zoom_out;
  bind "page2.tree" page2_tree;
  bind "page2.date" page2_date;
  bind "page2.text" page2_text;
  bind "page2.preview" page2_preview;
  bind "page2.row" page2_row;
  bind "page2.menu" page2_menu;
  bind "page2.button" page2_button;
  bind "page2.tabs" page2_tabs;

  bind "page3.text" page3_text;
  bind "page3.combo" page3_combo;
  bind "page3.toggle" page3_toggle;
  bind "page3.check" page3_check;
  bind "page3.slider" page3_slider;
  bind "page3.spin" page3_spin;
  bind "page3.color" page3_color;
  bind "page3.people" page3_people;
  bind "page3.tabs" page3_tabs;
  bind "page3.button" page3_button;

  bind "bench.action" bench_action;
  bind "progress.advance" progress_advance;
  bind "dock.action" dock_action;
  bind "quit" quit;

  if bench then begin
    ignore (Core.draw_frame ());
    let variant = (try Sys.getenv "BENCH_VARIANT" with Not_found -> "shared") in
    let ready_ms = now_ms () -. t0 in
    let xml_load_ms = tWindow -. tInit in
    Window.set_continuous_redraw (window ()) true;

    let status = get "page1.status" in
    let slider_widget = get "page3.slider.a" in
    let people = get "page1.people" in

    ignore (Core.memory_stats ());
    let gc_start = Gc.allocated_bytes () in

    let t = now_ms () in
    for i = 0 to 99999 do
      Controls.label_set_text status ("bench " ^ string_of_int i)
    done;
    let text_set_ms = now_ms () -. t in

    let t_get = now_ms () in
    let text_len = ref 0 in
    for _ = 0 to 99999 do
      let value = Controls.label_get_text status in
      text_len := !text_len + String.length value
    done;
    let text_get_ms = now_ms () -. t_get in

    let t_round = now_ms () in
    for i = 0 to 99999 do
      Controls.label_set_text status ("bench " ^ string_of_int i);
      let value = Controls.label_get_text status in
      text_len := !text_len + String.length value
    done;
    let text_ms = now_ms () -. t_round in

    let large_texts = Array.init 16 (fun i -> String.make 4096 (Char.chr (Char.code 'a' + i))) in
    let t_large_set = now_ms () in
    for i = 0 to 9999 do
      Controls.label_set_text status large_texts.(i mod 16)
    done;
    let text_large_set_ms = now_ms () -. t_large_set in

    let t_large_get = now_ms () in
    let large_len = ref 0 in
    for _ = 0 to 9999 do
      large_len := !large_len + String.length (Controls.label_get_text status)
    done;
    let text_large_get_ms = now_ms () -. t_large_get in

    let t2 = now_ms () in
    for i = 0 to 99999 do
      Controls.slider_set_value slider_widget (float_of_int (i mod 100) /. 100.0);
      ignore (Controls.slider_get_value slider_widget)
    done;
    let slider_ms = now_ms () -. t2 in

    let t_find = now_ms () in
    let find_ok = ref 0 in
    for _ = 0 to 99999 do
      if Widget.find (Types.Window_target (window ())) "page1.status" <> None then incr find_ok
    done;
    let widget_find_ms = now_ms () -. t_find in

    let rows = Controls.table_get_row_count people in
    let t3 = now_ms () in
    let table_len = ref 0 in
    for i = 0 to 9999 do
      if rows > 0 then
        table_len := !table_len
                      + String.length (Controls.table_get_cell people ~row:(i mod rows) ~column:0)
    done;
    let table_read_ms = now_ms () -. t3 in

    let t4 = now_ms () in
    for i = 0 to 4999 do
      ignore (Controls.table_add_row people (Some (string_of_int i ^ "|bench|row|" ^ string_of_int i)))
    done;
    let table_pop_ms = now_ms () -. t4 in

    let label_frame_times = ref [] in
    for i = 0 to 199 do
      let t = now_ms () in
      Controls.label_set_text status ("frame " ^ string_of_int i);
      ignore (Core.draw_frame ());
      label_frame_times := (now_ms () -. t) :: !label_frame_times
    done;

    let frame_times = ref [] in
    let layout_times = ref [] in
    let paint_times = ref [] in
    let render_times = ref [] in
    let t5 = now_ms () in
    let stats = ref (Window.frame_stats (window ())) in
    for _ = 0 to 499 do
      let t = now_ms () in
      ignore (Core.draw_frame ());
      frame_times := (now_ms () -. t) :: !frame_times;
      stats := Window.frame_stats (window ());
      let frame = !stats in
      layout_times := frame.Window.layout_ms :: !layout_times;
      paint_times := frame.Window.paint_ms :: !paint_times;
      render_times := frame.Window.render_ms :: !render_times
    done;
    let frame_ms = now_ms () -. t5 in
    let frame = !stats in
    let frame_draw_calls = frame.Window.draw_call_count in
    let frame_widgets = frame.Window.widget_count in

    let t_lifecycle = now_ms () in
    let widget_lifecycle_count = ref 0 in
    for _ = 0 to 9999 do
      match Widget.create Types.Widget_type.Label with
      | Ok widget ->
          Widget.destroy widget;
          incr widget_lifecycle_count
      | Error _ -> ()
    done;
    let widget_lifecycle_ms = now_ms () -. t_lifecycle in

    let editor = get "page2.text" in
    let editor_append_ms = ref 0.0 in
    let editor_append_len = ref 0 in
    let editor_frame_times = ref [] in
    let editor_frame_len = ref 0 in
    let editor_append_50k_ms = ref 0.0 in
    let editor_append_50k_len = ref 0 in
    let editor_frame_50k_times = ref [] in
    let editor_frame_50k_len = ref 0 in
    if valid editor then begin
      unbind "page2.text";
      activate_containing_tab editor;
      ignore (Core.draw_frame ());

      Text_editor.set_text editor "";
      ignore (Core.draw_frame ());
      let t = now_ms () in
      for _ = 0 to 9999 do
        Text_editor.insert_text editor "token "
      done;
      editor_append_ms := now_ms () -. t;
      editor_append_len := Text_editor.get_length editor;

      Text_editor.set_text editor "";
      ignore (Core.draw_frame ());
      for _ = 0 to 199 do
        let t = now_ms () in
        Text_editor.insert_text editor "token ";
        ignore (Core.draw_frame ());
        editor_frame_times := (now_ms () -. t) :: !editor_frame_times
      done;
      editor_frame_len := Text_editor.get_length editor;

      let preload = String.make 51200 'y' in
      Text_editor.set_text editor preload;
      ignore (Core.draw_frame ());
      let t = now_ms () in
      for _ = 0 to 9999 do
        Text_editor.insert_text editor "token "
      done;
      editor_append_50k_ms := now_ms () -. t;
      editor_append_50k_len := Text_editor.get_length editor;

      Text_editor.set_text editor preload;
      ignore (Core.draw_frame ());
      for _ = 0 to 199 do
        let t = now_ms () in
        Text_editor.insert_text editor "token ";
        ignore (Core.draw_frame ());
        editor_frame_50k_times := (now_ms () -. t) :: !editor_frame_50k_times
      done;
      editor_frame_50k_len := Text_editor.get_length editor
    end;

    bench_action_len := 0;
    let t6 = now_ms () in
    for _ = 0 to 4999 do
      Action.fire "bench.action" ()
    done;
    let cb_action_ms = now_ms () -. t6 in

    let t7 = now_ms () in
    for _ = 0 to 4999 do
      Action.fire "progress.advance" ()
    done;
    let cb_ms = now_ms () -. t7 in

    let mem_end = Core.memory_stats () in
    let gc_alloc_bytes = int_of_float (Gc.allocated_bytes () -. gc_start) in

    Printf.printf "bench: {\"impl\":\"ocaml\",\"variant\":\"%s\",\"startup_ms\":%.3f,\"xml_load_ms\":%.3f,\"text_len\":%d,\"text_set_ms\":%.3f,\"text_get_ms\":%.3f,\"text_roundtrip_ms\":%.3f,\"large_len\":%d,\"text_large_set_ms\":%.3f,\"text_large_get_ms\":%.3f,\"slider_roundtrip_ms\":%.3f,\"find_ok\":%d,\"widget_find_ms\":%.3f,\"table_len\":%d,\"table_read_ms\":%.3f,\"table_populate_ms\":%.3f,\"frame_render_ms\":%.3f,\"frame_p50_ms\":%.6f,\"frame_p95_ms\":%.6f,\"frame_p99_ms\":%.6f,\"frame_max_ms\":%.6f,\"frame_layout_p95_ms\":%.6f,\"frame_paint_p95_ms\":%.6f,\"frame_render_p95_ms\":%.6f,\"frame_draw_calls\":%d,\"frame_widgets\":%d,\"label_frame_p50_ms\":%.6f,\"label_frame_p95_ms\":%.6f,\"label_frame_p99_ms\":%.6f,\"editor_append_ms\":%.3f,\"editor_append_len\":%d,\"editor_frame_p50_ms\":%.6f,\"editor_frame_p95_ms\":%.6f,\"editor_frame_p99_ms\":%.6f,\"editor_frame_len\":%d,\"editor_append_50k_ms\":%.3f,\"editor_append_50k_len\":%d,\"editor_frame_50k_p50_ms\":%.6f,\"editor_frame_50k_p95_ms\":%.6f,\"editor_frame_50k_p99_ms\":%.6f,\"editor_frame_50k_len\":%d,\"widget_lifecycle_ms\":%.3f,\"widget_lifecycle_count\":%d,\"callback_action_ms\":%.3f,\"action_len\":%d,\"callback_storm_ms\":%.3f,\"native_used_bytes\":%Ld,\"native_peak_bytes\":%Ld,\"native_total_allocations\":%Ld,\"gc_alloc_bytes\":%d}\n%!"
      variant ready_ms xml_load_ms !text_len text_set_ms text_get_ms text_ms !large_len text_large_set_ms text_large_get_ms slider_ms !find_ok widget_find_ms !table_len table_read_ms table_pop_ms frame_ms
      (percentile !frame_times 50.0) (percentile !frame_times 95.0) (percentile !frame_times 99.0) (max_value !frame_times)
      (percentile !layout_times 95.0) (percentile !paint_times 95.0) (percentile !render_times 95.0) frame_draw_calls frame_widgets
      (percentile !label_frame_times 50.0) (percentile !label_frame_times 95.0) (percentile !label_frame_times 99.0)
      !editor_append_ms !editor_append_len (percentile !editor_frame_times 50.0) (percentile !editor_frame_times 95.0) (percentile !editor_frame_times 99.0) !editor_frame_len
      !editor_append_50k_ms !editor_append_50k_len (percentile !editor_frame_50k_times 50.0) (percentile !editor_frame_50k_times 95.0) (percentile !editor_frame_50k_times 99.0) !editor_frame_50k_len
      widget_lifecycle_ms !widget_lifecycle_count cb_action_ms !bench_action_len cb_ms
      mem_end.Core.used_bytes mem_end.Core.peak_bytes mem_end.Core.total_allocations
      gc_alloc_bytes;
    Core.shutdown ()
  end else if test then begin
    ignore (Core.draw_frame ());
    Action.fire "page1.record" ();
    let status = Controls.label_get_text (get "page1.status") in
    if status <> "Recording..." then begin
      Core.shutdown ();
      Printf.eprintf "widget factory: action did not run (status: %s)\n%!" status;
      exit 1
    end;
    print_endline "widget factory: ok";
    Core.shutdown ()
  end else begin
    while Core.wait_frame (-1.0) do () done;
    Core.shutdown ()
  end
