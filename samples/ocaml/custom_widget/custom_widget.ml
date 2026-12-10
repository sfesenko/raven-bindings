open Raven

let ui = {|
<Window Title="Raven custom widget" Width="360" Height="240">
  <VBox Spacing="8" Padding="8">
    <Button Name="toggle" Text="Change color"/>
    <Custom Name="canvas" Slot.HAlign="Left" Slot.VAlign="Top"/>
  </VBox>
</Window>
|}

let color = ref (Color.rgba 0.2 0.5 0.9 1.0)

let find reference =
  match Widget_ref.get reference with
  | Some widget -> widget
  | None -> failwith ("missing widget: " ^ Widget_ref.name reference)

let run ~test =
  match
    Core.init
      ~desc:{ Core.default_init_desc with
              Core.app_name = "Raven custom widget";
              backend = Types.Backend.Null;
              headless = true }
      ()
  with
  | Error error ->
      prerr_endline (Error.to_string error);
      1
  | Ok () ->
      let exit_code =
        match Window.create_from_xml ui with
        | Error error ->
            prerr_endline (Error.to_string error);
            1
        | Ok window ->
            let canvas = Widget_ref.create window "canvas" in
            let button = Widget_ref.create window "toggle" in
            let paints = ref 0 in
            let measure =
              Custom.on_measure (find canvas) (fun () -> 160.0, 80.0)
            in
            let paint =
              Custom.on_paint (find canvas) (fun painter ~width ~height ->
                  incr paints;
                  let tint = !color in
                  Painter.rect painter
                    { Rect.x = 0.0; y = 0.0; width; height }
                    ~radius:8.0 tint;
                  Painter.circle painter
                    ~x:(width /. 2.0) ~y:(height /. 2.0) ~radius:18.0
                    (Color.rgba tint.Color.r tint.g tint.b 0.6);
                  Painter.text painter None ~size:14.0 ~x:8.0 ~y:8.0
                    "custom widget" (Color.rgba 1.0 1.0 1.0 1.0))
            in
            let toggle =
              Events.Button.on_clicked (find button) (fun () ->
                  color :=
                    if !color.Color.r > 0.5 then Color.rgba 0.2 0.5 0.9 1.0
                    else Color.rgba 0.9 0.4 0.2 1.0)
            in
            ignore (Core.draw_frame ());
            if test then begin
              let _, _, width, height = Widget.get_rect (find canvas) in
              ignore (Testing.test_click (find button));
              let before = !paints in
              Widget.invalidate (find canvas);
              ignore (Core.draw_frame ());
              let ok =
                Float.abs (width -. 160.0) <= 1.0
                && Float.abs (height -. 80.0) <= 1.0
                && before > 0
                && !color.Color.r > 0.8
              in
              if not ok then prerr_endline "custom widget: check failed";
              print_endline (if ok then "custom widget: ok" else "custom widget: failed");
              if ok then 0 else 1
            end else begin
              while Core.wait_frame 0.016 do () done;
              Core.get_exit_code ()
            end
            |> fun code ->
            Subscription.dispose measure;
            Subscription.dispose paint;
            Subscription.dispose toggle;
            Window.destroy window;
            code
      in
      Core.shutdown ();
      exit_code

let () =
  let test = Array.exists (( = ) "--test") Sys.argv in
  exit (run ~test)
