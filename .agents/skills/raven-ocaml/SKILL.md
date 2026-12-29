---
name: raven-ocaml
description: Use when building or modifying a Raven GUI in OCaml with the raven-gui bindings (Raven / Raven.Raw modules, dune libraries raven-gui and raven-gui-static, XML layouts, typed handles, events, actions, custom widgets, Ctypes raw API).
---

# Raven for OCaml — GUI usage

Raven is a C GUI library; `raven-gui` provides a typed OCaml API (`Raven`, module
namespace `Raven`) and `Raven.Raw` for the complete C API. Default to the typed API:
abstract handles, `option` for absence, `result` for Raven/environment failures, and no
Ctypes values in public signatures. Use `Raven.Raw` only for what the typed API does not cover.

## Project setup

- Requirements: OCaml 5.1+, Dune 3.20+, `ctypes`, `ctypes-foreign` (and `integers` only for raw).
- Libraries: public `raven-gui` (virtual library, dynamic implementation by default) and
  `raven-gui-static` (static implementation linking `libraven.a`; needs `pkg-config` and
  installed `raven.pc`).

```dune
; dune-project
(lang dune 3.20)
```

```dune
(executable
 (name main)
 (modules main)
 (libraries raven-gui))
```

For static linking add `raven-gui-static` alongside `raven-gui` in the same executable's
`(libraries ...)` list: `(libraries raven-gui raven-gui-static)`. The OCaml source is identical.

- Dynamic loading: the `raven-gui` implementation opens the shared library when its modules
  initialize, using `RAVEN_LIBRARY` or the normal platform library path. It checks
  `Rget_version()` against the generated header version at load time and rejects a mismatch.
- Static loading: set `PKG_CONFIG_PATH=<install-prefix>/lib/pkgconfig` (the directory containing `raven.pc`).

## Minimal application

```ocaml
open Raven

let () =
  let desc =
    { Core.default_init_desc with
      Core.app_name = "demo";
      backend = Types.Backend.Default }
  in
  match Core.init ~desc () with
  | Error error ->
      prerr_endline (Error.to_string error);
      exit 1
  | Ok () ->
      let exit_code =
        match Window.create_from_xml_file "ui.xml" with
        | Error error ->
            prerr_endline (Error.to_string error);
            1
        | Ok window ->
            let countLabel = Widget_ref.get_exn (Widget_ref.create window "count") in
            let count = ref 0 in
            (match
               Action.bind "increment" (fun _ _ ->
                   incr count;
                   Controls.label_set_text countLabel (string_of_int !count))
             with
             | Error error ->
                 prerr_endline (Error.to_string error);
                 1
             | Ok increment ->
                 while Core.wait_frame (-1.0) do () done;
                 Subscription.dispose increment;
                 Window.destroy window;
                 Core.get_exit_code ())
      in
      Core.shutdown ();
      exit exit_code
```

- `Core.default_init_desc` is a record of type `Core.init_desc` with fields `app_name`, `backend`,
  `worker_threads`, `disable_render_thread`, `disable_vsync`, `enable_validation`, `headless`,
  `ui_scale`. `Core.init ?desc ()` returns `(unit, Error.t) result`.
- `Window.create_from_xml : string -> (Types.window, Error.t) result` builds from XML text;
  `Window.create_from_xml_file path` reads a file. `Xml.window_from_xml` / `window_from_xml_file`
  are equivalent helpers.
- Frame loop: `while Core.wait_frame (-1.0) do () done` until the last window closes or
  `Core.quit code` runs. `Core.draw_frame () : bool` draws one frame; `Core.poll_events ()` and
  `Core.wait_events seconds` process events without drawing.
- `Core.shutdown ()` must run on the UI thread while initialized; handles from that session are
  invalid afterwards.
- Headless tests: init with `backend = Types.Backend.Null` and `headless = true`, then drive
  widgets with `Testing.test_click widget` / `Testing.test_drag widget ~dx ~dy` (both return
  `int`; use `ignore (...)`) and `Core.draw_frame ()`; `Testing.test_pump n` pumps frames.

## Widgets, properties, layouts

```xml
<Window Title="Counter" Width="420" Height="240">
  <VBox Spacing="8" Slot.Padding="12">
    <Label Name="count" Text="0" TextSize="28"/>
    <Button Name="increment" Text="+1" OnClicked="increment" Style="Primary"/>
    <Slider Name="volume" Min="0" Max="1" Value="0.5"/>
  </VBox>
</Window>
```

- `Widget.find (Types.Window_target window) "name"` or
  `Widget.find (Types.Widget_target widget) "name"` returns `Types.widget option`.
- Use `Slot.*` XML attributes for layout: `Slot.Row`, `Slot.Column`, `Slot.RowSpan`,
  `Slot.ColumnSpan`, `Slot.Fill`, `Slot.HAlign`, `Slot.VAlign`, `Slot.Padding`.
- Common typed setters/getters live in modules (`Controls`, `Widget`, `Layout`, `Window`, ...):
  `Controls.label_set_text`, `Controls.label_set_text_size`, `Controls.label_get_text`,
  `Controls.button_set_text`, `Controls.checkbox_set_checked`, `Controls.slider_set_value`,
  `Widget.set_enabled`, `Widget.set_visibility`, `Widget.set_tooltip`, `Window.set_title`.
  `Widget_type.Custom` is a widget whose look you draw yourself.
- C enums are OCaml variants in modules such as `Types.Backend`, `Types.Visibility`,
  `Types.Widget_type`, each with `Unknown of int` for forward compatibility. Bitmasks are typed
  flags (`Types.Window_flags.(hidden + no_resize)`).

### Widget references (live reload safe)

```ocaml
let status = Widget_ref.create window "status" in
match Widget_ref.get status with
| Some widget -> Controls.label_set_text widget "ready"
| None -> prerr_endline "ui.xml has no 'status' widget"
```

- `Widget_ref.create window name`; `Widget_ref.get ref` returns `Types.widget option` (cached
  while valid, otherwise re-found by name); `Widget_ref.get_exn` raises `Failure` with the name;
  `Widget_ref.invalidate ref` drops the cached handle; `get` runs on the UI thread.

## Events and actions

```ocaml
let () =
  let clicks = Events.Button.on_clicked button (fun () -> incr count) in
  let sliderSub = Events.Slider.on_changed slider (fun value -> set_volume value) in
  let closed = Events.Window.on_close window (fun () -> save (); true) in
  (* ... *)
  Subscription.dispose clicks;
  Subscription.dispose sliderSub;
  Subscription.dispose closed
```

- Every subscription is a `Subscription.t`; `Subscription.dispose` releases it and is safe from
  any thread. A callback in flight when disposed may still run once.
- Modules: `Events.Button.on_clicked`, `Events.Checkbox.on_changed`, `Events.Slider.on_changed`,
  `Events.Text_input.on_changed` / `on_committed`, `Events.Tab_view.on_changed`,
  `Events.List_view.on_selection_changed`, `Events.Window.on_close` / `on_resize`,
  `Events.Xml.on_reload`, `Events.Core.on_frame` / `on_device_reset`.
- Register events and custom callbacks on the UI thread after `Core.init` with a live widget of
  the matching kind; otherwise the call raises `Invalid_argument`. Registering on an
  already-destroyed widget returns an inert subscription.
- Actions: `Action.bind name (fun sender name -> ...)` returns `(Subscription.t, Error.t) result`
  and must run on the UI thread after init. `Action.bind_with_parameters name ~signature handler`
  takes a signature such as `"(value: number): number"` and passes an `Action.Context.t` valid
  only during the callback: `Context.sender`, `name`, `argument_count`, `get_number` / `get_text`
  / `get_flag`, `return_number` / `return_text` / `return_flag`, `fail`. `Action.fire name ()`
  triggers an action directly.

### Custom widgets

```ocaml
let measure = Custom.on_measure widget (fun () -> 160.0, 80.0) in
let paint =
  Custom.on_paint widget (fun painter ~width ~height ->
      Painter.rect painter { Rect.x = 0.0; y = 0.0; width; height }
        ~radius:8.0 (Color.rgba 0.2 0.5 0.9 1.0);
      Painter.text painter None ~size:14.0 ~x:8.0 ~y:8.0 "custom"
        (Color.rgba 1.0 1.0 1.0 1.0))
in
(* dispose both subscriptions when done *)
```

Both callbacks require a `Types.Widget_type.Custom` widget; `Painter` is valid only during the
paint callback and also has `circle`, `rect_outline`, `line`, `curve`, `triangle`, `image`,
`push_clip`, `pop_clip`.

## Ownership and lifecycle

- Owned handles: `Types.window`, `Types.widget` (tree items also use `Types.widget`),
  `Types.font`, `Types.texture`, `Types.document`, `Types.shader`, `Types.resource`,
  `Types.timer`, `Types.media_player`. Release with the matching `destroy`/`dispose`
  (`Window.destroy`, `Widget.destroy`/`Widget.dispose`, `Resources.font_destroy`/`font_dispose`),
  or `Subscription.dispose`.
- Borrowed handles must not be destroyed: `Widget.find` results, `Widget_ref.get` results,
  `Widget.get_child`, `Window.get_content`, `XmlNode`, default fonts, and
  `Controls.video_view_get_player` (the `VideoView` owns its `MediaPlayer`; destroying the player
  is refused and destroying the view invalidates it).
- Destroying a parent window/widget destroys its children and prunes tracked handles and event
  entries after Raven confirms destruction. Destroy/dispose wrappers are idempotent on destroyed
  handles.
- `Widget.is_valid`, `Window.is_valid`, `Resources.font_is_valid` query native validity; do not
  carry handles across `Core.shutdown`/`Core.init` sessions (Raven restarts its id pools).

## Failure surface and threading

- Absence returns `option` (`Widget.find`, `Widget.get_parent`, `Widget.get_child`,
  `Window.get_content`, ...). Environment/Raven failures return `('T, Error.t) result`
  (`Core.init`, window/widget creators, loaders, `Action.bind*`, timers).
- Format errors with `Error.to_string`. Raven's last-error slot is one destructive process-global
  value: `Error.get_last ()` reads and clears it; read it immediately after a failed native call.
- Programmer misuse raises `Invalid_argument` locally or from the typed guard: wrong thread,
  uninitialized registration/mutation, expired `Action.Context`, wrong-kind custom/event target.
- Typed callbacks are protected: an exception is reported on stderr instead of unwinding through
  C. `Events.Window.on_close` handler exceptions keep the window open (`false`).
- Most typed tree mutations, event/custom registration, action binding and `Core.shutdown` must
  run on the UI thread after `Core.init`; `Subscription.dispose` may run from any thread. Raw
  calls and generated setters have weaker guards, so follow the UI-thread rule for all access.

## Raw fallback

`Raven.Raw` is the complete C API.

```ocaml
open Raven.Raw

let () =
  if not (Core.rinit Types.r_backend_null) then exit 1;
  let window = Window.rwindow_create "raw" ~width:320 ~height:200 ~flags:0 in
  Window.rwindow_set_title window "Raw";
  Window.rwindow_destroy window;
  Core.rshutdown ()
```

- Raw modules mirror C headers; function names are the C names in snake_case with the `R`
  prefix lowered into the module (`Core.rinit`, `Window.rwindow_create`,
  `Widget.rwidget_destroy`, ...). `Raven.Raw.Types` holds Ctypes types, constants and struct
  descriptions; raw handles are `rid`, texts may be `string option`.
- Callbacks are not protected or retained for you: use `Raven.Raw.Helpers.protect` in callback
  bodies and `Raven.Raw.Helpers.Callback.with_retained` / `retain` for closures Raven keeps.
- `Raven.Raw.Handle` converts between typed handles and raw `rid`s
  (`Handle.window_to_rid`, `Handle.window_of_rid`, ...).
- Headers `raven_vulkan.h`, `raven_backend.h` and `raven_emscripten.h` are C-only and not bound.

## Looking up the exact API without scanning source

- Typed modules group by C header area: `Core`, `Window`, `Widget`, `Layout`, `Controls`,
  `Action`, `Events`, `Resources`, `Dialogs`, `Device`, `Painter`, `Color`, `Xml`, `Testing`,
  `Types`, `Error`, `Subscription`.
- C names map predictably: `Rlabel_set_text` → `Controls.label_set_text`,
  `Rwidget_find` → `Widget.find`, `Rwindow_create_from_xml_file` →
  `Window.create_from_xml_file`. Open the module's `.mli` (in a checkout,
  `bindings/ocaml/src/api/*.mli`) or its odoc page for exact signatures and argument labels.
- Generated modules (`Core_generated`, `Controls_generated`, etc.) are the machine-generated
  wrappers; handwritten behavior lives in the corresponding module `.mli`.
