# Raven F# API Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Turn `Raven.FSharp` into a complete, typed, F#-idiomatic API for application code, with XML-defined layout and an optional Elmish package, without changing `Raven.Raw`.

**Architecture:** Two runtime layers stay: `Raven.Raw` is the complete generated C surface; `Raven` is the typed F# API. XML remains the source of the widget tree; generated F# accessors map XML names to typed `WidgetRef` values. An optional `Raven.FSharp.Elmish` package adds an MVU host, typed subscriptions, and a binding/diff renderer. No full F# widget DSL and no type provider in this plan.

**Tech Stack:** F# / .NET 10, P/Invoke, the existing console test runner, Python bindgen, `System.Xml.Linq` for XML generation, Elmish `Cmd` for the optional Elmish package, Native AOT.

**Spec:** This document. The agreed design decisions are in “Design Decisions” and “Current State”; there is no separate spec file.

## Global Constraints

- Target framework is `net10.0`; `TreatWarningsAsErrors` is on for every project added.
- `Raven.Raw` declarations stay generated and unchanged except by `tools/bindgen/bindgen.py`.
- The typed `Raven` API may break; `Raven.Raw` may not.
- XML owns structure, layout, static defaults, and action names. F# owns state, events, and dynamic structure.
- Elmish is a separate optional package; the core `Raven.FSharp` has no Elmish dependency.
- “Finished” means app-facing coverage, not all 1,646 C functions. Low-level drawing/backend/platform functions may stay raw with typed escape hatches.
- Generated files are checked in. `python3 Raven/tools/bindgen/bindgen.py --check fsharp` must pass after every generation change.
- All callbacks exposed by the typed API are protected: an exception must never unwind through Raven’s C frames.
- All delegates handed to Raven stay reachable until unbound or until `Core.shutdown`.
- Input texts are UTF-8; returned texts are copied; native buffers are pinned while Raven uses them and freed by the binding after copying.
- The headless test runner is `Raven/bindings/fsharp/tests/run.sh`; it must pass after every task.
- AOT must keep working: `RavenSamples/fsharp/widget_factory/run.sh --static --test` must pass at the end of Milestone 1 and Milestone 4.
- Every widget-event test uses the shared mounted-window fixture in “Test Fixtures”. A standalone widget is not a valid event target.
- Buffer helpers live in `src/Buffers.fs`, which compiles after `Generated/Raw.fs`. Do not put them in `Runtime.fs`, which compiles before the generated types and raw bindings.
- Each task ends with a commit. Sample commits land in the workspace-root repository, which owns `RavenSamples`; `Raven` is its own repository.

## Review Focus

These are the failure modes most likely to bite a user of this binding. Each one has a test in the task that owns the code.

1. **Delegate collected while Raven still holds the function pointer.** A handler must survive `GC.Collect()` between registration and the native event. Test in Task 2 and every generated-callback task.
2. **Exception in a callback unwinds through C.** A throwing handler must be reported and the application must continue. Test in Task 2.
3. **Stale widget handle after live reload or subtree rebuild.** A `WidgetRef` must re-find the widget by name when the old handle is invalid. Test in Task 4.
4. **Binding apply produces a duplicate message.** Raven's programmatic setters do not notify (`Rslider_set_value`, `Rcheckbox_set_checked`, and the other setters pass `R_FALSE` to the notifying path), so the binding layer must still prove that applying a model value enqueues no message and that a real user change enqueues exactly one. Test in Task 18 and Task 19.
5. **Callback or command dispatch from a non-UI thread.** Messages must be queued and applied on the Raven UI thread. Test in Task 18.
6. **Widget event test uses an unmounted or zero-sized widget.** `Testing.testClick` rejects a widget with no window or no layout. Test fixture in Task 2 and every event task.

## Current State (commit `23b4c28c`)

- `bindings/fsharp` is a committed F# project, version `0.3.1`, target `net10.0`.
- `bindgen --check fsharp` passes: 1,646 raw functions, 102 enums, 35 structures, 105 callback types.
- The typed layer has 1,410 module-level `let`s; 82 are `*Impl` forwarders, so 1,328 are direct wrappers.
- The typed layer references about 1,406 raw functions. About 240 raw functions are not referenced: 106 callback setters and 134 others. (The plan's method is “count `R.<name>` references in `Generated/PublicApi.fs` and `src/Api.fs`”; a bare-name scan gives a different number and is not the count used here.)
- Already done:
  - `byte[]` and `string` size-pair generation with `Runtime.withPinned`;
  - `Runtime.protectRet` for value-returning raw callbacks;
  - cleanup of retained delegates on `Core.shutdown`;
  - `Window`/`Widget`/`Resource`/`Timer.FromRaw`;
  - `Target` DU (`WindowTarget` / `WidgetTarget`);
  - expanded headless tests (GC survival, XML nodes, tree items, dock areas).
- Still missing:
  - all typed per-widget callbacks;
  - typed action payloads (`Raction_bind_with_parameters` is raw-only by design today);
  - `WidgetRef`;
  - XML-to-F# generation;
  - Elmish;
  - pointer-returning APIs (`imageDecode`, `imageEncodePng`, `fileRead`, `windowCapture`);
  - `textureCreateFromPixels`, `textureUpdate`;
  - file dialogs and async device file APIs;
  - custom drawing/painter;
  - split handles and value types;
  - subject-last/fluent API, `use` scopes, `Async`/`Task`, `App.run`/`Core.run`.
- The widget-factory sample still uses `Dictionary<string, Widget>` and `Widget.find`.
- The binding README says the parameter action API stays raw-only; Task 3 reverses that decision and updates the README.

## Design Decisions

- **XML-first.** Do not build a code-first widget tree or virtual DOM as the primary view.
- **Generated accessors, not a type provider.** A standalone F# console tool emits `Ui.fs` from literal XML. A type provider is a later optional experiment.
- **Typed events are first-class.** Each widget gets a top-level module with `on<Event>` functions returning `IDisposable` (`Button.onClicked`, `Checkbox.onChanged`). This is a deliberate style break from the domain-grouped `Controls.*` constructors; keep it consistent across Tasks 2/8–10. Action payloads are also wrapped for XML-defined events.
- **Subscriptions are rooted.** A global registry keeps delegates alive until disposed or shutdown; disposing is idempotent.
- **Event wrappers are keyed.** Generated `on<Event>` wrappers keep a per-`(widget, event)` token so disposing an older subscription cannot clear a newer binding.
- **`WidgetRef` is the bridge.** It holds a window and a name, caches the handle, re-finds it when `Widget.isValid` is false, and is used by generated code and Elmish bindings.
- **Elmish package uses Elmish `Cmd`.** The host loop, dispatch queue, subscriptions, and binding diff are ours; `Cmd<'Msg>` comes from the Elmish package so commands behave as users expect.
- **No full DSL/reconciler.** Dynamic structure is built with typed widget operations, not a virtual tree.
- **No global dispatch suppression.** The binding layer caches the last value per `(WidgetRef, property)` and writes only on change. It does not drop every message while applying a view; a worker message must never be lost.

## Repository Layout

- `Raven/` is its own git repository at `23b4c28c`, with `origin` = `https://github.com/oscar-soirey/Raven.git`.
- The workspace root is a second git repository at `fd03bcf`; it tracks `RavenSamples/` (317 files) and has no remote yet.
- `RavenSamples/` has no `.git` of its own, so `git add`/`git commit` from inside it writes to the workspace-root repository. That is the intended ownership for this plan.
- Before Task 6, confirm with `git -C RavenSamples rev-parse --show-toplevel`; it must print the workspace root.
- CI can clone `RavenSamples` only after the workspace-root repository gets a remote. Until then, run the sample jobs locally and keep the sample CI job disabled.

## Test Fixtures

Add these helpers near the top of `Raven/bindings/fsharp/tests/Program.fs`, before `main`:

```fsharp
let withTestWindow (body: Window -> unit) =
    match Window.create "event-test" 320 200 WindowFlags.Default with
    | Error error ->
        eprintfn "FAIL test window: %s" (Error.toString error)
        failures <- failures + 1
    | Ok window ->
        try
            Core.drawFrame() |> ignore
            Core.waitFrame 0.0 |> ignore
            body window
        finally
            Window.destroy window

let withMountedWidget (kind: WidgetType) (name: string) (body: Widget -> unit) =
    withTestWindow (fun window ->
        match Widget.create kind with
        | Error error ->
            eprintfn "FAIL test widget: %s" (Error.toString error)
            failures <- failures + 1
        | Ok widget ->
            Widget.setName widget name
            Window.setContent window widget
            Core.drawFrame() |> ignore
            Core.waitFrame 0.0 |> ignore
            body widget)
```

`withTestWindow` is for window-level callbacks; `withMountedWidget` is for widget-level callbacks. Both leave the window visible and laid out long enough for `Testing.testClick`, `testTap`, `testDrag`, and `Widget.getRect`.

## File Map

Core:

- `Raven/bindings/fsharp/Raven.FSharp.fsproj` — compile order and package metadata.
- `Raven/bindings/fsharp/src/AssemblyInfo.fs` — explicit test-assembly internals visibility, created in Task 12.
- `Raven/bindings/fsharp/src/Runtime.fs` — resolver, UTF-8/pinned helpers, cleanup, `protect`/`protectRet`.
- `Raven/bindings/fsharp/src/Generated/Api.fs` — generated typed handles/enums.
- `Raven/bindings/fsharp/src/ValueTypes.fs` — `Pixels` in Task 11; `Color`/`Rect` in Task 13; `Size`/`Insets` in Task 14.
- `Raven/bindings/fsharp/src/Subscription.fs` — created in Task 1.
- `Raven/bindings/fsharp/src/Buffers.fs` — native buffer copying/freeing, created in Task 11.
- `Raven/bindings/fsharp/src/Generated/Raw.fs` — generated C declarations.
- `Raven/bindings/fsharp/src/Api.fs` — hand-written typed core, `Action`, `Error`, `WindowImpl`, `WidgetImpl`, `XmlImpl`.
- `Raven/bindings/fsharp/src/Generated/PublicApi.fs` — generated typed wrappers.
- `Raven/bindings/fsharp/src/Generated/Events.fs` — generated typed event wrappers, created in Task 2.
- `Raven/bindings/fsharp/src/Ui.fs` — `WidgetRef` and small UI helpers, created in Task 4.
- `Raven/bindings/fsharp/src/Painter.fs` — typed painter and custom-draw callbacks, created in Task 13.
- `Raven/bindings/fsharp/src/App.fs` — `App.run`/`App.withWindow` and pipeline helpers, created in Task 15.
- `Raven/bindings/fsharp/tests/Program.fs` — headless tests.

Tooling:

- `Raven/tools/bindgen/gen_fsharp.py` — F# generator.
- `Raven/bindings/fsharp/tools/XmlGen/XmlGen.fsproj` — XML-to-F# generator, created in Task 5.
- `Raven/bindings/fsharp/tools/XmlGen/Program.fs`.
- `Raven/bindings/fsharp/tools/XmlGen/fixtures/` — fixture XML and expected output.
- `Raven/bindings/fsharp/tools/XmlGen/check.sh` — golden check.

Samples:

- `RavenSamples/fsharp/widget_factory/Ui.fs` — generated from `ui.xml`, created in Task 6.
- `RavenSamples/fsharp/widget_factory/WidgetFactory.fsproj`.
- `RavenSamples/fsharp/widget_factory/Program.fs`.
- `RavenSamples/fsharp/counter_elmish/` — new Elmish sample, created in Task 19.

Elmish:

- `Raven/bindings/fsharp-elmish/Raven.FSharp.Elmish.fsproj`.
- `Raven/bindings/fsharp-elmish/src/Host.fs`.
- `Raven/bindings/fsharp-elmish/src/Bindings.fs`.
- `Raven/bindings/fsharp-elmish/src/Sub.fs`.
- `Raven/bindings/fsharp-elmish/src/Cmd.fs` (helpers over Elmish `Cmd`).
- `Raven/bindings/fsharp-elmish/tests/Elmish.Tests.fsproj`.
- `Raven/bindings/fsharp-elmish/tests/Program.fs`.
- `Raven/bindings/fsharp-elmish/tests/run.sh`.

Compile order in `Raven.FSharp.fsproj` after Task 15:

```xml
<Compile Include="src/AssemblyInfo.fs" />
<Compile Include="src/Runtime.fs" />
<Compile Include="src/Generated/Api.fs" />
<Compile Include="src/ValueTypes.fs" />
<Compile Include="src/Subscription.fs" />
<Compile Include="src/Generated/Raw.fs" />
<Compile Include="src/Buffers.fs" />
<Compile Include="src/Api.fs" />
<Compile Include="src/Generated/PublicApi.fs" />
<Compile Include="src/Generated/Events.fs" />
<Compile Include="src/Ui.fs" />
<Compile Include="src/Painter.fs" />
<Compile Include="src/App.fs" />
```

---

## Milestone 1 — Event Foundation

### Task 1: Subscription primitive

**Files:**
- Create: `Raven/bindings/fsharp/src/Subscription.fs`
- Modify: `Raven/bindings/fsharp/Raven.FSharp.fsproj`
- Test: `Raven/bindings/fsharp/tests/Program.fs`

**Interfaces:**
- Consumes: `Raven.Runtime.addCleanup`.
- Produces:

```fsharp
namespace Raven

type Subscription =
    static member Create : keepAlive: obj * unbind: (unit -> unit) -> Subscription
    interface System.IDisposable
```

- [ ] **Step 1: Write the failing test**

Add to `tests/Program.fs`, before `Core.shutdown()`:

```fsharp
let mutable unbinds = 0
let subscription = Subscription.Create(obj (), fun () -> unbinds <- unbinds + 1)
subscription.Dispose()
subscription.Dispose()
check "subscription unbinds once" (unbinds = 1)

let makeHeld () =
    let keep = obj ()
    let weak = System.WeakReference(keep)
    let held = Subscription.Create(keep, fun () -> ())
    held, weak

let held, weak = makeHeld ()
GC.Collect()
GC.WaitForPendingFinalizers()
check "subscription roots its delegate" weak.IsAlive
held.Dispose()
```

- [ ] **Step 2: Run the test and verify it fails**

Run: `Raven/bindings/fsharp/tests/run.sh`
Expected: build error, `Subscription` is not defined.

- [ ] **Step 3: Implement `Subscription`**

Create `src/Subscription.fs`:

- `Subscription` holds `keepAlive: obj`, `unbind: unit -> unit`, and a `disposed: bool`.
- `Create` adds the subscription to a module-level `HashSet<Subscription>`.
- `Dispose` is idempotent: remove from the set, call `unbind` once, then clear `keepAlive`.
- Register `Runtime.addCleanup(fun () -> active.Clear())`.
- Add the file to `Raven.FSharp.fsproj` after `src/ValueTypes.fs` and before `src/Generated/Raw.fs` (Task 1 can put it after `Generated/Api.fs`; Task 11 inserts `ValueTypes.fs` before it).

- [ ] **Step 4: Run the test and verify it passes**

Run: `Raven/bindings/fsharp/tests/run.sh`
Expected: `ok subscription unbinds once`, `ok subscription roots its delegate`, then all existing tests pass.

- [ ] **Step 5: Commit**

```bash
cd Raven
git add bindings/fsharp/src/Subscription.fs bindings/fsharp/Raven.FSharp.fsproj bindings/fsharp/tests/Program.fs
git commit -m "feat(fsharp): add rooted subscription primitive"
```

### Task 2: Generated typed events for five controls

**Files:**
- Modify: `Raven/tools/bindgen/gen_fsharp.py`
- Create (generated): `Raven/bindings/fsharp/src/Generated/Events.fs`
- Modify: `Raven/bindings/fsharp/Raven.FSharp.fsproj`
- Test: `Raven/bindings/fsharp/tests/Program.fs`

**Interfaces:**
- Consumes: `Subscription.Create`, `Runtime.protect`, raw delegates.
- Produces:

```fsharp
module Button =
    val onClicked : button: Widget -> handler: (unit -> unit) -> System.IDisposable

module Checkbox =
    val onChanged : checkbox: Widget -> handler: (bool -> unit) -> System.IDisposable

module Slider =
    val onChanged : slider: Widget -> handler: (float32 -> unit) -> System.IDisposable

module TextInput =
    val onChanged : textInput: Widget -> handler: (string -> unit) -> System.IDisposable

module TabView =
    val onChanged : tabView: Widget -> handler: (int -> unit) -> System.IDisposable
```

- [ ] **Step 1: Write the failing tests**

Use the shared fixture from “Test Fixtures”:

```fsharp
withMountedWidget WidgetType.Button "callback" (fun button ->
    let mutable clicks = 0
    let callback = Button.onClicked button (fun () -> clicks <- clicks + 1)
    GC.Collect()
    GC.WaitForPendingFinalizers()
    Testing.testClick button |> ignore
    check "button callback survives GC" (clicks = 1)
    callback.Dispose()
    Testing.testClick button |> ignore
    check "button callback unsubscribes" (clicks = 1)

    let mutable afterThrow = 0
    let throwing = Button.onClicked button (fun () -> failwith "callback failure")
    Testing.testClick button |> ignore
    throwing.Dispose()
    let okay = Button.onClicked button (fun () -> afterThrow <- afterThrow + 1)
    Testing.testClick button |> ignore
    check "callback exception does not break later events" (afterThrow = 1)
    okay.Dispose())

withMountedWidget WidgetType.Checkbox "check" (fun checkbox ->
    let mutable changed = ValueNone
    let sub = Checkbox.onChanged checkbox (fun value -> changed <- ValueSome value)
    Testing.testClick checkbox |> ignore
    check "checkbox changed callback" (changed = ValueSome true)
    sub.Dispose())
```

- [ ] **Step 2: Run the tests and verify they fail**

Run: `Raven/bindings/fsharp/tests/run.sh`
Expected: build error, modules `Button` and `Checkbox` do not exist.

- [ ] **Step 3: Implement the generator table and `Events.fs`**

In `gen_fsharp.py`, add a table-driven `FS_EVENTS` entry for each setter. Each entry must pin all of this:

```text
RawSetter        exact Raw.fs extern name
Module           F# module name
Name             F# function name
Delegate         raw delegate type
Handler          exact F# handler type, including returns
Sender           omitted from the handler
ArgConversions   per argument: int->bool (<> 0), nativeint->string
                 (Runtime.text), uint32->Widget, enum casts, struct copies
Return           Void -> protect; Int -> protectRet with a pinned fallback
Key              (widget id, event name) used by the rebind token
```

The first five entries:

| Raw setter | Module | Function | Handler | Conversion |
|---|---|---|---|---|
| `Rbutton_set_clicked_callback` | `Button` | `onClicked` | `unit -> unit` | drop sender/user_data |
| `Rcheckbox_set_changed_callback` | `Checkbox` | `onChanged` | `bool -> unit` | `checked <> 0` |
| `Rslider_set_changed_callback` | `Slider` | `onChanged` | `float32 -> unit` | value is `float32` |
| `Rtext_input_set_changed_callback` | `TextInput` | `onChanged` | `string -> unit` | `Runtime.text` |
| `Rtab_view_set_changed_callback` | `TabView` | `onChanged` | `int -> unit` | index is `int` |

Emit `src/Generated/Events.fs` with one wrapper per entry. Every wrapper:

- builds the raw delegate, converting raw values to F# values;
- wraps the handler body in `Runtime.protect` (or `protectRet` for callbacks returning `int`);
- stores the raw delegate in a module-level `Dictionary<struct (uint32 * string), obj>` keyed by `(widget.Value, eventName)`; the unbind action only clears the raw setter if its token is still current;
- calls the raw setter;
- returns `Subscription.Create(callback, unbind) :> IDisposable`.

Calling the raw setter with `null` on a destroyed widget may report an error; that is harmless and must not be “fixed” by skipping the unbind. The subscription still removes its dictionary entry and releases the delegate.

Add `src/Generated/Events.fs` to the project after `src/Generated/PublicApi.fs`. Do not hand-edit generated output.

- [ ] **Step 4: Run the tests and verify they pass**

Run: `Raven/bindings/fsharp/tests/run.sh`
Expected: button and checkbox callback tests pass, including GC, disposal, and exception tests.

- [ ] **Step 5: Commit**

```bash
cd Raven
git add tools/bindgen/gen_fsharp.py bindings/fsharp/src/Generated/Events.fs bindings/fsharp/Raven.FSharp.fsproj bindings/fsharp/tests/Program.fs
git commit -m "feat(fsharp): generate typed events for core controls"
```

### Task 3: Typed action payloads

**Files:**
- Modify: `Raven/bindings/fsharp/src/Api.fs`
- Modify: `Raven/bindings/fsharp/README.md`
- Test: `Raven/bindings/fsharp/tests/Program.fs`

**Interfaces:**
- Consumes: `Raven.Raw.Raction_bind_with_parameters`, `Raction_get_number`, `Raction_get_string`, `Raction_get_bool`, `Subscription`.
- Produces, in `module Action`:

```fsharp
val bindNumber : name: string -> handler: (float -> unit) -> Result<IDisposable, RavenError>
val bindText   : name: string -> handler: (string -> unit) -> Result<IDisposable, RavenError>
val bindFlag   : name: string -> handler: (bool -> unit) -> Result<IDisposable, RavenError>
```

- [ ] **Step 1: Write the failing tests**

Mount a slider, a text input, and a checkbox with `withMountedWidget`, then:

- bind a number action, fire it with the slider as sender, assert the handler received `0.75`;
- bind a text action, fire it with the text input as sender, assert `"payload"`;
- bind a bool action, fire it with the checkbox as sender, assert `true`;
- dispose each subscription and assert a second fire does not call the handler;
- bind a plain `Action.bind` and then a parameter binding on the same name; dispose the plain subscription; assert the parameter binding still fires;
- bind an empty name and assert `Error`.

Use `Action.fireFrom` with the mounted widget as sender.

- [ ] **Step 2: Run the tests and verify they fail**

Run: `Raven/bindings/fsharp/tests/run.sh`
Expected: build error, `Action.bindNumber` is not defined.

- [ ] **Step 3: Implement the three helpers**

In `Api.fs`, inside `module Action`:

- Add a private `parameterBindings : Dictionary<string, R.ActionParametersCallback * obj>`.
- Update the existing `Action.bind` to remove any `parameterBindings[name]` entry before installing its own token.
- `bindNumber` uses signature `"(value: number)"` and `Raction_get_number` (F# `float` is `double`).
- `bindText` uses `"(value: string)"`, calls `Runtime.text`, and copies before returning.
- `bindFlag` uses `"(value: bool)"` and converts with `<> 0`.
- Each callback checks `Raction_get_argument_count context > 0`, reads argument 0, and calls the handler inside `Runtime.protect`.
- If `Raction_bind_with_parameters` returns 0, return `Error(Error.lastOr "Action.bindNumber")`.
- Reuse the existing rebinding-token rule: disposing an older subscription must not remove a newer binding.
- `Raction_bind_with_parameters` and `Raction_bind` share one registry. When a parameter binding replaces a plain `Action.bind`, remove the plain binding's dictionary entry; when `Action.bind` replaces a parameter binding, remove the parameter entry. Dispose only when the token is still the current entry. Add a test that binds plain → parameter → disposes the plain subscription and asserts the parameter binding still fires.
- Update the README paragraph that says the parameter/return/fail/context API stays raw-only; document the three helpers instead.

- [ ] **Step 4: Run the tests and verify they pass**

Run: `Raven/bindings/fsharp/tests/run.sh`
Expected: all three payload tests and the empty-name error test pass.

- [ ] **Step 5: Commit**

```bash
cd Raven
git add bindings/fsharp/src/Api.fs bindings/fsharp/README.md bindings/fsharp/tests/Program.fs
git commit -m "feat(fsharp): add typed action payload bindings"
```

### Task 4: `WidgetRef` with live-reload refresh

**Files:**
- Create: `Raven/bindings/fsharp/src/Ui.fs`
- Modify: `Raven/bindings/fsharp/Raven.FSharp.fsproj`
- Test: `Raven/bindings/fsharp/tests/Program.fs`

**Interfaces:**
- Consumes: `Widget.find`, `Widget.isValid`, `Window`, `Widget`.
- Produces:

```fsharp
namespace Raven
open Raven.Types

type WidgetRef =
    new : window: Window * name: string -> WidgetRef
    member Window : Window
    member Name : string
    member TryGet : unit -> Widget voption
    member Get : unit -> Widget
```

- [ ] **Step 1: Write the failing tests**

Use `withTestWindow`; the test window must be the exact helper from `tests/Program.fs` or `App.withWindow`:

```fsharp
withTestWindow (fun window ->
    let makeLabel name =
        match Widget.create WidgetType.Label with
        | Ok label ->
            Widget.setName label name
            Window.setContent window label
            Core.waitFrame 0.0 |> ignore
            label
        | Error error -> failwith (Error.toString error)

    let first = makeLabel "ref.status"
    let reference = WidgetRef(window, "ref.status")
    check "WidgetRef gets the widget" (reference.Get().Value = first.Value)

    Widget.destroy first
    let second = makeLabel "ref.status"
    check "WidgetRef refreshes a stale handle" (reference.Get().Value = second.Value)

    let missing = WidgetRef(window, "ref.missing")
    check "WidgetRef.TryGet missing" (missing.TryGet().IsNone)
    check "WidgetRef.Get missing throws"
        (try missing.Get() |> ignore; false
         with :? InvalidOperationException -> true))
```

- [ ] **Step 2: Run the tests and verify they fail**

Run: `Raven/bindings/fsharp/tests/run.sh`
Expected: build error, `WidgetRef` is not defined.

- [ ] **Step 3: Implement `WidgetRef`**

- Store `window`, `name`, and `mutable cached : Widget voption`.
- `TryGet`:
  - if `cached` is `ValueSome widget` and `Widget.isValid widget`, return it;
  - otherwise call `Widget.find window name`, cache and return the result.
- `Get` calls `TryGet`; on `ValueNone`, raise `InvalidOperationException($"Raven widget '{name}' was not found")`.
- Add `src/Ui.fs` after `src/Generated/Events.fs`.

- [ ] **Step 4: Run the tests and verify they pass**

Run: `Raven/bindings/fsharp/tests/run.sh`
Expected: all `WidgetRef` tests pass.

- [ ] **Step 5: Commit**

```bash
cd Raven
git add bindings/fsharp/src/Ui.fs bindings/fsharp/Raven.FSharp.fsproj bindings/fsharp/tests/Program.fs
git commit -m "feat(fsharp): add live-reload-safe WidgetRef"
```

### Task 5: XML-to-F# generator spike

**Files:**
- Create: `Raven/bindings/fsharp/tools/XmlGen/XmlGen.fsproj`
- Create: `Raven/bindings/fsharp/tools/XmlGen/Program.fs`
- Create: `Raven/bindings/fsharp/tools/XmlGen/fixtures/ui.xml`
- Create: `Raven/bindings/fsharp/tools/XmlGen/fixtures/Ui.expected.fs`
- Create: `Raven/bindings/fsharp/tools/XmlGen/check.sh`
- Modify: `Raven/bindings/fsharp/tools/XmlGen/Program.fs` only for generation logic.

**Interfaces:**
- Consumes: `System.Xml.Linq`, `WidgetRef`, `Widget.find`.
- Produces a CLI:

```text
dotnet run --project Raven/bindings/fsharp/tools/XmlGen/XmlGen.fsproj -- \
  --input <ui.xml> --output <Ui.fs> --namespace <Namespace> [--check]
```

- Generated file shape:

```fsharp
// <auto-generated/>
namespace <Namespace>

open Raven
open Raven.Types

type Ui =
    { Count: WidgetRef
      Increment: WidgetRef }

module Ui =
    let mount (window: Window) : Result<Ui, string list> = ...

module Actions =
    [<Literal>]
    let CounterIncrement = "counter.increment"
```

`module Actions` is an intentional temporary artifact: Task 16 replaces it with `UiAction`, and Tasks 16–17 ship together. Do not treat the Task 5 `Actions` format as stable.

- [ ] **Step 1: Write the failing fixture and check script**

Fixture `fixtures/ui.xml`:

```xml
<Window Title="Fixture" Width="320" Height="200">
    <VBox>
        <Label Name="count" Text="0"/>
        <Button Name="increment" Text="+1" OnClicked="counter.increment"/>
    </VBox>
</Window>
```

The `Name="increment"` attribute is required: the stated rule is “one `WidgetRef` field per element with a `Name`”, so without it the expected `Increment` field has no source.

`check.sh` runs the generator with `--check` and exits non-zero when the output differs.

- [ ] **Step 2: Run the check and verify it fails**

Run: `Raven/bindings/fsharp/tools/XmlGen/check.sh`
Expected: failure, project or generator output missing.

- [ ] **Step 3: Implement the generator**

- Parse with `XDocument`.
- Walk elements; for each element with a `Name` attribute, emit a `WidgetRef` field.
- Sanitize field names:
  - split on non-letter/digit characters;
  - PascalCase each part;
  - prefix `N` when the result starts with a digit;
  - fail with a clear error on duplicate sanitized names.
- Collect action names from `OnClicked`, `OnChanged`, `OnCommitted`, `OnActivated`, and `Action`.
- Sanitize action constants the same way; fail on collisions.
- Emit `Ui.mount`:
  - call `Widget.find window name` for each field;
  - collect missing names;
  - return `Ok ui` or `Error missing`.
- `--check` compares the generated text with the `--output` file, exits non-zero when they differ, and prints the path to the diff file. Do not also write the generated text to stdout.
- Reject `<Include>`, `<Widget>` templates, `<If>`, `<Repeat>`, and `<ForEach>` with a clear “unsupported XML construct” error in this first version.

- [ ] **Step 4: Run the check and verify it passes**

Run: `Raven/bindings/fsharp/tools/XmlGen/check.sh`
Expected: exit 0, generated file matches `Ui.expected.fs`.

- [ ] **Step 5: Commit**

```bash
cd Raven
git add bindings/fsharp/tools/XmlGen
git commit -m "feat(fsharp): add XML-to-Ui generator spike"
```

### Task 6: Use generated refs in the widget factory

**Files:**
- Create (generated): `RavenSamples/fsharp/widget_factory/Ui.fs`
- Modify: `RavenSamples/fsharp/widget_factory/WidgetFactory.fsproj`
- Modify: `RavenSamples/fsharp/widget_factory/Program.fs`
- Modify: `RavenSamples/fsharp/widget_factory/run.sh`
- Test: `RavenSamples/fsharp/widget_factory/run.sh --test`

**Interfaces:**
- Consumes: `Ui.mount`, `WidgetRef.Get`.
- Produces: sample code using generated refs for at least three widgets.

- [ ] **Step 1: Generate `Ui.fs` for the existing `ui.xml`**

Run the generator with the sample namespace:

```bash
dotnet run --project Raven/bindings/fsharp/tools/XmlGen/XmlGen.fsproj -- \
  --input RavenSamples/fsharp/widget_factory/ui.xml \
  --output RavenSamples/fsharp/widget_factory/Ui.fs \
  --namespace WidgetFactory
```

Add `Ui.fs` to the sample project before `Program.fs`.

- [ ] **Step 2: Write the failing sample check**

In `Program.fs`, add a field for the generated `Ui` and use it for `page1.status`, `page1.record`, and `page1.lock`. Run:

```bash
RavenSamples/fsharp/widget_factory/run.sh --test
```

Expected: compile failure until `Ui.mount` is wired correctly.

- [ ] **Step 3: Wire `Ui.mount`**

- After `Window.createFromXmlFile`, call `Ui.mount window`.
- Store the resulting `Ui` in the sample state.
- Replace the three selected `widget "..."` lookups with `ui.Page1Status.Get()` etc.
- Keep the existing dictionary for the remaining widgets; Milestone 4 removes it.
- Add the generator `--check` invocation to `run.sh` before `dotnet run`.

- [ ] **Step 4: Run the sample test and verify it passes**

Run: `RavenSamples/fsharp/widget_factory/run.sh --test`
Expected: existing checksum tests pass with the generated refs.

- [ ] **Step 5: Commit**

Sample files are tracked by the workspace-root repository:

```bash
cd RavenSamples
git add fsharp/widget_factory/Ui.fs fsharp/widget_factory/WidgetFactory.fsproj fsharp/widget_factory/Program.fs fsharp/widget_factory/run.sh
git commit -m "sample(fsharp): use generated UI refs in widget factory"
```

### Task 7: Milestone 1 verification and docs

**Files:**
- Modify: `Raven/bindings/fsharp/README.md`
- Modify: `RavenSamples/fsharp/widget_factory/README.md`
- Test: all commands below.

**Interfaces:**
- None; this task verifies existing interfaces.

- [ ] **Step 1: Update the README**

Add a “Typed events” section with the five `on...` examples and the three `Action.bind...` helpers. Replace the stale wrapper-count sentence with the then-current measured facts (historical counts; the completed branch is summarized under “Final implementation counts”): “1,410 public `let`s; 82 are `*Impl` forwarders, so 1,328 direct wrappers; about 1,406 raw functions referenced.” The README currently says “about 1,400 public functions”, not “1,390”; do not reintroduce the old number.

- [ ] **Step 2: Run the full verification**

```bash
python3 Raven/tools/bindgen/bindgen.py --check fsharp
Raven/bindings/fsharp/tests/run.sh
RavenSamples/fsharp/widget_factory/run.sh --test
RavenSamples/fsharp/widget_factory/run.sh --static --test
```

Expected: all pass.

- [ ] **Step 3: Commit**

```bash
cd Raven
git add bindings/fsharp/README.md
git commit -m "docs(fsharp): document typed events and generated refs"
```

---

## Milestone 2 — Complete the Typed Core

### Task 8: Generate callbacks for simple value controls

**Files:**
- Modify: `Raven/tools/bindgen/gen_fsharp.py`
- Modify (generated): `Raven/bindings/fsharp/src/Generated/Events.fs`
- Test: `Raven/bindings/fsharp/tests/Program.fs`

**Interfaces:**
- Adds one module per widget and one `on<Event>` function per callback setter. Use the Task 2 `FS_EVENTS` schema; every entry must pin raw setter, module, function, delegate, handler, conversions, return/fallback, and rebind key.
- **Final coverage:** this task and Tasks 9–10 type every application-facing callback setter. The final table has 104 entries in 45 modules; the only raw-only setter is `Rviewport_set_draw_callback` (`RViewportDrawInfo*`; Task 5).
- Required examples:

```fsharp
SpinBox.onChanged    : Widget -> (float -> unit) -> IDisposable
ComboBox.onChanged   : Widget -> (int -> unit) -> IDisposable
ComboBox.onTextChanged : Widget -> (string -> unit) -> IDisposable
DatePicker.onChanged : Widget -> (int -> int -> int -> unit) -> IDisposable
TimePicker.onChanged : Widget -> (int -> int -> int -> unit) -> IDisposable
Rating.onChanged     : Widget -> (float32 -> unit) -> IDisposable
Pagination.onChanged : Widget -> (int -> unit) -> IDisposable
Breadcrumb.onClicked : Widget -> (int -> unit) -> IDisposable
ColorPicker.onChanged: Widget -> (float32 -> float32 -> float32 -> float32 -> unit) -> IDisposable
Label.onLink         : Widget -> (string -> unit) -> IDisposable
Expander.onChanged   : Widget -> (bool -> unit) -> IDisposable
```

Corrections from the raw delegates:

- `ComboBox.onChanged` is index-only (`ComboBoxChangedCallback`); the string variant is the separate `Rcombo_box_set_text_changed_callback` / `ComboBoxTextCallback`, exposed as `onTextChanged`.
- `ColorPicker.onChanged` receives four `float32` channels (`r`, `g`, `b`, `a`), not a hex string. The hex string comes from `Rcolor_picker_get_hex`, not the callback.
- `SpinBox` and `Timeline` values are C `double`/F# `float`; `Rating` is `float32`. Pin the width per delegate.
- `int` fields documented as booleans become `bool` with `<> 0`; `const char*` becomes `string` via `Runtime.text`; `Rid` becomes `Widget`.

- [ ] **Step 1: Write the failing tests**

Test at least `SpinBox.onChanged`, `ComboBox.onChanged`, and `Label.onLink` with `withMountedWidget`. Each test must assert:
- the handler receives the converted value;
- `GC.Collect()` before the event does not break it;
- `Dispose()` unbinds;
- a throwing handler does not break the next event.

- [ ] **Step 2: Run the tests and verify they fail**

Run: `Raven/bindings/fsharp/tests/run.sh`
Expected: build errors for the new modules.

- [ ] **Step 3: Extend `FS_EVENTS`**

Add every simple-control setter to the table, then regenerate `Events.fs` and commit it. Add explicit per-callback overrides for boolean `int`s, strings, and enum arguments. Do not hand-edit generated output.

- [ ] **Step 4: Run the tests and verify they pass**

Run: `Raven/bindings/fsharp/tests/run.sh`
Expected: all new callback tests pass.

- [ ] **Step 5: Commit**

```bash
cd Raven
git add tools/bindgen/gen_fsharp.py bindings/fsharp/src/Generated/Events.fs bindings/fsharp/tests/Program.fs
git commit -m "feat(fsharp): generate callbacks for simple controls"
```

### Task 9: Generate callbacks for collections and tools

**Files:**
- Modify: `Raven/tools/bindgen/gen_fsharp.py`
- Modify (generated): `Raven/bindings/fsharp/src/Generated/Events.fs`
- Test: `Raven/bindings/fsharp/tests/Program.fs`

**Interfaces:**
- Same naming and conversion rule as Task 8.
- **Final coverage:** this task contributes to the final 104-entry, 45-module table; every application-facing callback setter is typed except `Rviewport_set_draw_callback`, which is listed in `FS_RAW_ONLY`.
- Required examples:

```fsharp
ListView.onSelectionChanged : Widget -> (int -> unit) -> IDisposable
ListView.onActivated        : Widget -> (int -> unit) -> IDisposable
TreeView.onSelectionChanged : Widget -> (Widget -> unit) -> IDisposable
TreeView.onContext          : Widget -> (Widget -> float32 -> float32 -> unit) -> IDisposable
Table.onSelectionChanged    : Widget -> (int -> unit) -> IDisposable
Table.onSort                : Widget -> (int -> bool -> unit) -> IDisposable
Table.onCellEdited          : Widget -> (int -> int -> string -> bool) -> IDisposable
MenuItem.onClicked          : Widget -> (unit -> unit) -> IDisposable
TileView.onSelectionChanged : Widget -> (int -> unit) -> IDisposable
PlotView.onViewChanged      : Widget -> (unit -> unit) -> IDisposable
Chart.onSliceClicked        : Widget -> (int -> bool -> unit) -> IDisposable
PdfView.onPageChanged       : Widget -> (int -> unit) -> IDisposable
Carousel.onPageChanged      : Widget -> (int -> unit) -> IDisposable
MapView.onMarkerClicked     : Widget -> (int -> unit) -> IDisposable
SystemWebView.onMessage     : Widget -> (string -> unit) -> IDisposable
SystemWebView.onEvent       : Widget -> (SystemWebViewEvent -> unit) -> IDisposable
Timeline.onTime             : Widget -> (float -> unit) -> IDisposable
BlockEditor.onChanged       : Widget -> (int -> unit) -> IDisposable
DiffView.onLineClicked      : Widget -> (DiffSide -> int -> bool -> unit) -> IDisposable
NodeGraph.onMoved           : Widget -> (int -> unit) -> IDisposable
```

Corrections from the raw delegates:

- `Table.onCellEdited` is a curried handler returning `bool`; the raw delegate returns `int`, so use `protectRet false` and convert with `<> 0`.
- `SystemWebView.onMessage` uses the separate `Rsystem_web_view_set_message_callback` / `SystemWebViewMessageCallback` (string); `onEvent` uses `SystemWebViewEventCallback` and receives the `SystemWebViewEvent` value.
- `TreeView.onSelectionChanged` and `onContext` receive item handles (`uint32`) and must wrap them as `Widget`.
- `DiffView.onLineClicked` maps `DiffSide`, `int`, and `in_gutter <> 0`.

- [ ] **Step 1: Write failing tests for three representative callbacks**

Use `MenuItem.onClicked`, `Table.onSelectionChanged`, and `Timeline.onTime` with `withMountedWidget`. Every test covers lifetime, disposal, exception isolation, and value conversion.

- [ ] **Step 2: Run the tests and verify they fail**

Run: `Raven/bindings/fsharp/tests/run.sh`
Expected: build errors for the new modules.

- [ ] **Step 3: Extend `FS_EVENTS`**

Add the collection/tool callback setters. For callbacks with out parameters or struct pointers, add a typed `Raven.Types` record mirroring the C struct and copy the fields in the wrapper before returning. Regenerate `Events.fs`. Add `protectRet` for `Table.onCellEdited` here, not only in Task 10.

- [ ] **Step 4: Run the tests and verify they pass**

Run: `Raven/bindings/fsharp/tests/run.sh`
Expected: all representative callback tests pass.

- [ ] **Step 5: Commit**

```bash
cd Raven
git add tools/bindgen/gen_fsharp.py bindings/fsharp/src/Generated/Events.fs bindings/fsharp/src/Generated/Api.fs bindings/fsharp/tests/Program.fs
git commit -m "feat(fsharp): generate callbacks for collections and tools"
```

### Task 10: Generate core, window, widget, and touch callbacks

**Files:**
- Modify: `Raven/tools/bindgen/gen_fsharp.py`
- Modify (generated): `Raven/bindings/fsharp/src/Generated/Events.fs`
- Modify (generated): `Raven/bindings/fsharp/src/Generated/Api.fs`
- Test: `Raven/bindings/fsharp/tests/Program.fs`

**Interfaces:**
- **Final coverage:** this task completes the final table of 104 callbacks in 45 modules. Every application-facing callback setter is typed except `Rviewport_set_draw_callback`, which stays raw-only by design; the generator guard fails on any setter that is in neither `FS_EVENTS`, `FS_TYPED_ELSEWHERE` nor `FS_RAW_ONLY`.
- Required examples:

```fsharp
CoreEvents.onFrame     : (float -> unit) -> IDisposable
CoreEvents.onAppEvent  : (AppEvent -> unit) -> IDisposable
WindowEvents.onClose   : Window -> (unit -> bool) -> IDisposable
WindowEvents.onResize  : Window -> (int -> int -> unit) -> IDisposable
WindowEvents.onBack    : Window -> (unit -> bool) -> IDisposable
WindowEvents.onDrop    : Window -> (DropEvent -> bool) -> IDisposable
WidgetEvents.onTouch   : Widget -> (TouchEvent -> bool) -> IDisposable
WidgetEvents.onPen     : Widget -> (PenEvent -> bool) -> IDisposable
WidgetEvents.onGesture : Widget -> (GestureEvent -> bool) -> IDisposable
WidgetEvents.onDrop    : Widget -> (DropEvent -> bool) -> IDisposable
WidgetEvents.onEvent   : Widget -> (InputEvent -> bool) -> IDisposable
```

- `CoreEvents`, `WindowEvents`, and `WidgetEvents` are new modules in `Generated/Events.fs`; they do not reopen the existing `Core`, `Window`, or `Widget` modules.
- Define `TouchEvent`, `PenEvent`, `GestureEvent`, `DropEvent`, and `InputEvent` records/DUs in `Raven.Types`, mirroring the C structs and enums. `InputEvent` mirrors the flat `REvent` struct; it is not a union. Omit pointer-only fields from the typed records and document that raw pointers stay available through `Raven.Raw`.
- For `DropEvent`, copy `paths`, `text`, and `drag_type` inside the callback; the raw pointers are valid only during the callback.
- Callbacks returning `int` use `Runtime.protectRet` with these exact fallbacks:
  - `WindowEvents.onClose`: `1` (allow close; a throwing handler must not make the window unclosable);
  - `WindowEvents.onBack`: `0` (the application did not go back; the system may use its default);
  - `WindowEvents.onDrop`: `0` (do not accept);
  - `WidgetEvents.onTouch`/`onPen`/`onGesture`/`onEvent`/`onDrop`: `0` (do not consume/accept);
  - `Table.onCellEdited`: `0` (reject the edit).

- [ ] **Step 1: Write failing tests**

- `CoreEvents.onFrame` fires on `Core.drawFrame`, survives GC, and unsubscribes.
- `WindowEvents.onResize` fires when `Window.setSize` changes the size. If the null backend does not dispatch resize, add a `Testing` injection helper in this task rather than dropping the test.
- `WidgetEvents.onTouch` fires from `Testing.testTap`, and a throwing handler does not break the next tap.
- `WidgetEvents.onEvent` receives a key event from `Testing.testKey` targeted at the widget.

- [ ] **Step 2: Run the tests and verify they fail**

Run: `Raven/bindings/fsharp/tests/run.sh`
Expected: build errors for the new types and modules.

- [ ] **Step 3: Implement the records and wrappers**

- Add records/DUs mirroring `RTouchEvent`, `RPenEvent`, `RGestureEvent`, `RDropEvent`, and the flat `REvent`.
- Add the setters to `FS_EVENTS`; generate wrappers with `protectRet` where needed.
- Regenerate `Events.fs` and `Api.fs`.

- [ ] **Step 4: Run the tests and verify they pass**

Run: `Raven/bindings/fsharp/tests/run.sh`
Expected: all core/window/widget/touch tests pass.

- [ ] **Step 5: Commit**

```bash
cd Raven
git add tools/bindgen/gen_fsharp.py bindings/fsharp/src/Generated/Events.fs bindings/fsharp/src/Generated/Api.fs bindings/fsharp/tests/Program.fs
git commit -m "feat(fsharp): generate core, window, widget and touch callbacks"
```

### Task 11: Pointer-returning and pixel APIs

**Files:**
- Create: `Raven/bindings/fsharp/src/ValueTypes.fs`
- Create: `Raven/bindings/fsharp/src/Buffers.fs`
- Modify: `Raven/bindings/fsharp/Raven.FSharp.fsproj`
- Modify: `Raven/tools/bindgen/gen_fsharp.py`
- Modify (generated): `Raven/bindings/fsharp/src/Generated/PublicApi.fs`
- Modify (generated): `Raven/bindings/fsharp/src/Generated/Api.fs`
- Test: `Raven/bindings/fsharp/tests/Program.fs`

**Interfaces:**
- Add to `Raven.Types` in `src/ValueTypes.fs`:

```fsharp
type Pixels =
    { Data: byte[]
      Width: int
      Height: int }
```

A reference record is intentional: a struct containing `byte[]` copies the array reference and makes caching/equality semantics surprising. Add `Pixels.validate : Pixels -> unit`, raising `ArgumentException` when `Width <= 0`, `Height <= 0`, or `Data.Length <> Width * Height * 4`.

- Add `src/Buffers.fs`, compiled after `Generated/Raw.fs`:

```fsharp
module Raven.Buffers

val pixels : pointer: nativeint -> width: int -> height: int -> Pixels voption
val pngBytes : pointer: nativeint -> size: unativeint -> byte[] voption
val fileBytes : pointer: nativeint -> size: unativeint -> byte[] voption
```

`pixels` frees with `R.Rpixels_free`; `pngBytes` frees with `R.Rpixels_free`; `fileBytes` frees with `R.Rmemory_free`. Do not route `imageEncodePng` through `fileBytes`.

- Required wrappers:

```fsharp
Resources.imageDecode       : data: byte[] -> Pixels voption
Resources.imageDecodeFrame  : data: byte[] -> frame: int -> (Pixels * float) voption
Resources.imageEncodePng    : pixels: Pixels -> byte[] voption
Resources.imageSavePng      : path: string -> pixels: Pixels -> bool
Resources.textureCreateFromPixels : pixels: Pixels -> Result<Resource, RavenError>
Resources.textureUpdate     : texture: Resource -> pixels: Pixels -> unit
Resources.fileRead          : path: string -> byte[] voption
Window.capture              : window: Window -> Pixels voption
```

- [ ] **Step 1: Write failing tests**

- Encode a 1×1 RGBA pixel with `Resources.imageEncodePng`; decode it with `Resources.imageDecode`; assert `1×1` and the RGBA bytes.
- Create a texture from a 2×2 pixel array; assert `Resources.textureIsValid` and the size.
- Update the texture with different pixels; assert no error.
- Call `Resources.fileRead` on a missing path; assert `ValueNone`.
- Call `Window.capture` on a null-backed window; assert a positive size (the null backend supports capture).
- Assert `Pixels.validate` raises `ArgumentException` for `Data.Length <> Width * Height * 4`.

- [ ] **Step 2: Run the tests and verify they fail**

Run: `Raven/bindings/fsharp/tests/run.sh`
Expected: build errors for `Pixels` and the new functions.

- [ ] **Step 3: Implement native buffer handling and generator cases**

In `src/Buffers.fs`:

- `pixels` copies `width * height * 4` bytes and calls `R.Rpixels_free pointer` in `finally`.
- `pngBytes` copies `size` bytes and calls `R.Rpixels_free pointer` in `finally`.
- `fileBytes` copies `size` bytes and calls `R.Rmemory_free pointer` in `finally`.
- Reuse `withPinned` for input arrays.

In `gen_fsharp.py`:

- Add special cases for pointer-returning functions:
  - `Rimage_decode`, `Rimage_decode_frame`, `Rwindow_capture` → `Buffers.pixels`;
  - `Rimage_encode_png` → `Buffers.pngBytes`;
  - `Rfile_read` → `Buffers.fileBytes`;
  - `Rtexture_create_from_pixels`, `Rtexture_update`, `Rimage_save_png` → `Pixels` input.
- Validate `Data.Length = Width * Height * 4`; raise `ArgumentException` before calling native code.

- [ ] **Step 4: Run the tests and verify they pass**

Run: `Raven/bindings/fsharp/tests/run.sh`
Expected: all pixel and file tests pass; no native leak (call `GC.Collect` between loops).

- [ ] **Step 5: Commit**

```bash
cd Raven
git add bindings/fsharp/src/ValueTypes.fs bindings/fsharp/src/Buffers.fs bindings/fsharp/Raven.FSharp.fsproj tools/bindgen/gen_fsharp.py bindings/fsharp/src/Generated/PublicApi.fs bindings/fsharp/src/Generated/Api.fs bindings/fsharp/tests/Program.fs
git commit -m "feat(fsharp): add pixel and file buffer APIs"
```

### Task 12: File dialogs and async device file APIs

**Files:**
- Modify: `Raven/bindings/fsharp/src/Api.fs`
- Create: `Raven/bindings/fsharp/src/AssemblyInfo.fs`
- Modify: `Raven/bindings/fsharp/Raven.FSharp.fsproj`
- Modify: `Raven/bindings/fsharp/tests/Raven.FSharp.Tests.fsproj`
- Modify: `Raven/tools/bindgen/gen_fsharp.py`
- Modify (generated): `Raven/bindings/fsharp/src/Generated/Api.fs`
- Modify (generated): `Raven/bindings/fsharp/src/Generated/PublicApi.fs`
- Test: `Raven/bindings/fsharp/tests/Program.fs`

**Interfaces:**
- Add to `Raven.Types`:

```fsharp
type FileFilter =
    { Name: string
      Patterns: string }

type FileDialogDesc =
    { Parent: Window option
      Title: string option
      Directory: string option
      FileName: string option
      Filters: FileFilter list
      DefaultExtension: string option
      Flags: FileDialogFlags }

type PickedFile =
    { Path: string option
      Name: string
      MimeType: string option
      Size: uint64
      Width: int
      Height: int }
```

- `DeviceResult` already exists in `Raven.Types` as the generated enum; reuse it, do not declare a DU.
- The raw structs are `Raven.Raw.FileDialogDesc`, `Raven.Raw.PickedFile`, and `Raven.Raw.FileFilter` — no `R` prefix. Name them correctly in code and comments.
- Required wrappers:

```fsharp
FileDialogs.openFile      : FileDialogDesc -> string list
FileDialogs.saveFile      : FileDialogDesc -> string option
FileDialogs.selectFolder  : FileDialogDesc -> string option

DeviceFiles.openFileAsync  : FileDialogDesc -> Async<PickedFile list * DeviceResult>
DeviceFiles.saveFileAsync  : FileDialogDesc -> data: byte[] -> Async<PickedFile list * DeviceResult>
DeviceFiles.exportFileAsync: FileDialogDesc -> path: string -> Async<PickedFile list * DeviceResult>
DeviceFiles.selectFolderAsync : FileDialogDesc -> Async<PickedFile list * DeviceResult>
```

- [ ] **Step 1: Write failing tests**

- Build a `FileDialogDesc` with two filters and all optional strings; inspect the raw fields through an internal `FileDialogDesc.withRaw` test hook while the UTF-8 pins are alive.
- Run `DeviceFiles.openFileAsync` with a `Backend.Null` headless instance and assert it completes with `Unsupported` or `Cancelled` within a 5-second timeout.
- Assert a filter with `Patterns = "*.png;*.jpg"` survives the round trip.

- [ ] **Step 2: Run the tests and verify they fail**

Run: `Raven/bindings/fsharp/tests/run.sh`
Expected: build errors for the new types and functions.

- [ ] **Step 3: Implement the struct marshalling and async wrappers**

- Add `src/AssemblyInfo.fs` with `[<assembly: InternalsVisibleTo("Raven.FSharp.Tests")>]` and compile it before `Runtime.fs`.
- Add `<AssemblyName>Raven.FSharp.Tests</AssemblyName>` to the test project so the internals name cannot drift.
- Hand-write `Raven.Raw.FileDialogDesc` construction in `Api.fs`:
  - pin all UTF-8 strings with `Runtime.withUtf8`;
  - pin the `Raven.Raw.FileFilter[]` array;
  - set `parent` to `R_INVALID_ID` when `Parent = None`.
- Blocking dialogs use `Rfile_dialog_open`/`save`/`select_folder`; copy the returned strings immediately. For multiple open results, use `Rfile_dialog_get_result_count` and `Rfile_dialog_get_result`.
- Async wrappers use `TaskCompletionSource` with `RunContinuationsAsynchronously` + `Async.AwaitTask`; name the raw functions `Rfile_open_async`, `Rfile_save_async`, `Rfile_export_async`, and `Rfile_select_folder_async`.
- Keep the `DeviceCallback` delegate in a `Subscription` until the callback fires, then dispose that subscription in a `finally`; copy `RPickedFile` strings before the callback returns.
- Add a timeout to every null-backend async test (`Task.WaitAsync` or `Async.StartChild` + timeout); a broken backend must not hang CI.

- [ ] **Step 4: Run the tests and verify they pass**

Run: `Raven/bindings/fsharp/tests/run.sh`
Expected: marshalling and async tests pass; no hang.

- [ ] **Step 5: Commit**

```bash
cd Raven
git add bindings/fsharp/src/Api.fs bindings/fsharp/src/AssemblyInfo.fs bindings/fsharp/Raven.FSharp.fsproj bindings/fsharp/tests/Raven.FSharp.Tests.fsproj tools/bindgen/gen_fsharp.py bindings/fsharp/src/Generated/Api.fs bindings/fsharp/src/Generated/PublicApi.fs bindings/fsharp/tests/Program.fs
git commit -m "feat(fsharp): add file dialogs and async device file APIs"
```

### Task 13: Custom drawing and painter

**Files:**
- Create: `Raven/bindings/fsharp/src/Painter.fs`
- Modify: `Raven/bindings/fsharp/src/ValueTypes.fs`
- Modify: `Raven/bindings/fsharp/Raven.FSharp.fsproj`
- Modify: `Raven/tools/bindgen/gen_fsharp.py`
- Modify (generated): `Raven/bindings/fsharp/src/Generated/Events.fs`
- Test: `Raven/bindings/fsharp/tests/Program.fs`

**Interfaces:**
- Add to `Raven.Types` in `src/ValueTypes.fs`:

```fsharp
[<Struct>]
type Color =
    { R: float32
      G: float32
      B: float32
      A: float32 }

[<Struct>]
type Rect =
    { X: float32
      Y: float32
      Width: float32
      Height: float32 }
```

- In namespace `Raven`, add:

```fsharp
[<Struct>]
type Painter =
    val private pointer : nativeint
    internal new(pointer: nativeint)
    member Rect         : rect: Rect -> radius: float32 -> color: Color -> unit
    member RectOutline  : rect: Rect -> radius: float32 -> thickness: float32 -> color: Color -> unit
    member Circle       : x: float32 -> y: float32 -> radius: float32 -> color: Color -> unit
    member Line         : x0: float32 -> y0: float32 -> x1: float32 -> y1: float32 -> thickness: float32 -> color: Color -> unit
    member Curve        : x0: float32 -> y0: float32 -> cx0: float32 -> cy0: float32 -> cx1: float32 -> cy1: float32 -> x1: float32 -> y1: float32 -> thickness: float32 -> color: Color -> unit
    member Triangle     : x0: float32 -> y0: float32 -> x1: float32 -> y1: float32 -> x2: float32 -> y2: float32 -> color: Color -> unit
    member Image        : texture: Resource -> rect: Rect -> tint: Color -> unit
    member Text         : font: Resource option -> size: float32 -> x: float32 -> y: float32 -> text: string -> color: Color -> unit
    member PushClip     : rect: Rect -> unit
    member PopClip      : unit -> unit

module Custom =
    val onPaint   : widget: Widget -> handler: (Painter -> float32 -> float32 -> unit) -> IDisposable
    val onMeasure : widget: Widget -> handler: (unit -> float32 * float32) -> IDisposable
```

Task 14 replaces `Resource` with `Texture` and `Font` in these signatures. `Custom.onViewportDraw` is intentionally absent from v1: `ViewportDrawCallback` receives a raw `RViewportDrawInfo*`, not a `(Painter, width, height)` tuple, and the null backend never executes viewport draw commands. Keep that API raw through `Rviewport_set_draw_callback` and document the escape hatch.

- [ ] **Step 1: Write failing tests**

- Mount a `WidgetType.Custom` with `withMountedWidget`; set `Custom.onMeasure` to return `(40.0f, 20.0f)`; pump a frame; assert `Widget.getRect` reports `40×20` with positive width/height.
- Set `Custom.onPaint`; draw a frame; assert the callback fired exactly once per frame.
- Set a throwing paint handler; draw a frame; assert the app continues and the next handler still runs.
- Add GC-survival and unsubscribe tests for `Custom.onPaint` and `Custom.onMeasure`.

- [ ] **Step 2: Run the tests and verify they fail**

Run: `Raven/bindings/fsharp/tests/run.sh`
Expected: build errors for `Painter` and `Custom`.

- [ ] **Step 3: Implement `Painter` and callbacks**

- `Painter` holds the raw painter pointer as `nativeint`; it is valid only during the callback and must not be stored.
- Each method calls the matching `Rdraw_*` raw function with converted values.
- `Custom.onPaint` uses the `PaintCallback` delegate (`Raven.Raw.PaintCallback`, not `RPaintCallback`) with setter `Rcustom_set_paint_callback`; wrap the handler in `Runtime.protect`; return a `Subscription` that clears the callback with `null`.
- `Custom.onMeasure` uses `MeasureCallback` and `Rcustom_set_measure_callback`; write `0.0f, 0.0f` to the out pointers before invoking the handler, then wrap in `Runtime.protect`. A throwing handler leaves `0,0`.
- Add `src/Painter.fs` after `src/Ui.fs`.

- [ ] **Step 4: Run the tests and verify they pass**

Run: `Raven/bindings/fsharp/tests/run.sh`
Expected: paint/measure tests pass.

- [ ] **Step 5: Commit**

```bash
cd Raven
git add bindings/fsharp/src/Painter.fs bindings/fsharp/src/ValueTypes.fs bindings/fsharp/Raven.FSharp.fsproj tools/bindgen/gen_fsharp.py bindings/fsharp/src/Generated/Events.fs bindings/fsharp/tests/Program.fs
git commit -m "feat(fsharp): add typed painter and custom draw callbacks"
```

### Task 14: Split handles and add value types

**Files:**
- Modify: `Raven/tools/bindgen/gen_fsharp.py`
- Modify (generated): `Raven/bindings/fsharp/src/Generated/Api.fs`
- Modify (generated): `Raven/bindings/fsharp/src/Generated/PublicApi.fs`
- Modify: `Raven/bindings/fsharp/src/Api.fs`
- Modify: `Raven/bindings/fsharp/src/ValueTypes.fs`
- Modify: `Raven/bindings/fsharp/src/Painter.fs`
- Modify: all sample call sites that pass `Resource` for fonts/textures/documents/nodes.
- Test: `Raven/bindings/fsharp/tests/Program.fs`

**Interfaces:**
- Replace the single `Resource` handle with distinct struct handles:

```fsharp
[<Struct>]
type Font =
    val private value : uint32
    internal new(value: uint32)
    member Value : uint32
    static member FromRaw : value: uint32 -> Font

// Texture, Document, XmlNode, and Shader have the same shape.
```

- Keep `Resource` only for APIs that have no more specific handle yet (PDF documents, effects, borders); do not use it for fonts, textures, XML documents, or XML nodes.
- Add `FromRaw` for every new handle, using the same representation as `Window`/`Widget`/`Resource`.
- Add `Size` and `Insets` in `Raven.Types`; `Color` and `Rect` were added in Task 13:

```fsharp
[<Struct>]
type Size = { Width: int; Height: int }

[<Struct>]
type Insets =
    { Top: float32
      Right: float32
      Bottom: float32
      Left: float32 }
```
- Change `Widget.setColor` to accept `Color`; add a distinct `setColorFloats` name for old code. F# module functions cannot be overloaded.
- Change `Window.getSize` to return `Size`; provide `getSizeTuple` as a deprecated alias for one release. Update the existing assertion at `tests/Program.fs:68` to use `getSizeTuple`.
- Add `src/Painter.fs` to this task's file list: Task 13's `Painter.Image: Resource` and `Text: Resource option` must migrate to `Texture` and `Font`, or Task 14 breaks its own signatures.

Handle mapping is per **return** and per **parameter**, not per function-name prefix. Start with these known mixed cases and fill the table from the generated `Raw.fs` before changing signatures:

| Raw declaration | Handle |
|---|---|
| `Rxml_document_get_root` | returns `XmlNode` |
| `Rxml_document_create_widget` | returns `Widget` |
| `Rtheme_get_font` | returns `Font` |
| `Rlabel_set_font` | parameter is `Font` |
| `Rimage_set_texture` | parameter is `Texture` |

For `Rfont_*`, `Rtexture_*`/`Ricon_*`, `Rxml_document_*`, `Rxml_node_*`, and `Rshader_*`, enumerate every return and parameter. Do not assume a prefix table is sufficient.

- [ ] **Step 1: Write failing compile tests**

Add tests that use each new handle type and value type. Add runtime round-trip tests for `FromRaw` for every new handle. Compile-time misuse is enforced by the distinct types; no negative compile test is required.

- [ ] **Step 2: Run the tests and verify they fail**

Run: `Raven/bindings/fsharp/tests/run.sh`
Expected: build errors for the new handle types.

- [ ] **Step 3: Add handles and `FromRaw`**

- Add the struct handle types and `FromRaw`.
- Emit the per-return/per-parameter mapping in `gen_fsharp.py`; include the mixed-case table.
- Add `Size`/`Insets` to `src/ValueTypes.fs`.
- Build the project. Do not migrate signatures yet.

- [ ] **Step 4: Migrate generated and handwritten signatures**

- Update `PARAM`/`RESULT` handle conversion to emit the new types.
- Update `Api.fs`, `src/ValueTypes.fs`, and `src/Painter.fs`.
- Build the project and fix call sites; keep `Resource` aliases where a compile gate needs them.

- [ ] **Step 5: Narrow `Resource` and run the tests**

- Remove `Resource` from font/texture/document/node APIs.
- Update `tests/Program.fs:68` to `Window.getSizeTuple` or `Size`.
- Run the tests and verify they pass.

- [ ] **Step 6: Commit**

```bash
cd Raven
git add tools/bindgen/gen_fsharp.py bindings/fsharp/src/Generated/Api.fs bindings/fsharp/src/Generated/PublicApi.fs bindings/fsharp/src/Api.fs bindings/fsharp/src/ValueTypes.fs bindings/fsharp/src/Painter.fs bindings/fsharp/tests/Program.fs
git commit -m "feat(fsharp): split resource handles and add value types"
```

### Task 15: App run helper, pipeline, and scopes

**Files:**
- Create: `Raven/bindings/fsharp/src/App.fs`
- Modify: `Raven/bindings/fsharp/Raven.FSharp.fsproj`
- Modify: `Raven/bindings/fsharp/src/Generated/PublicApi.fs` via generator forwarders if needed.
- Test: `Raven/bindings/fsharp/tests/Program.fs`

**Interfaces:**
- Add:

```fsharp
module App =
    val run : Core.InitDesc -> body: (unit -> int) -> int
    val runLoop : unit -> int
    val withWindow : body: (Window -> 'T) -> 'T

module Pipeline =
    module Widget =
        val setEnabled : enabled: bool -> widget: Widget -> unit
        val setVisible : visibility: Visibility -> widget: Widget -> unit
        val setName : name: string -> widget: Widget -> unit
```

- `App.run` initializes with the given descriptor, runs `body`, always calls `Core.shutdown`, and returns the body’s exit code or `1` when initialization fails.
- `App.runLoop` calls `Core.waitFrame -1.0` until it returns false, then returns `Core.getExitCode()`. It is the non-Elmish loop; `Host.run` owns the Elmish loop.
- `Pipeline.Widget` functions are subject-last wrappers over the existing typed functions, so `widget |> Pipeline.Widget.setEnabled false` works.
- `App.withWindow` creates a null-backed hidden window for tests, runs the body, destroys it, and returns the result. The body result type is generic.

- [ ] **Step 1: Write failing tests**

- Add `App.withWindow (fun window -> ...)` before the existing `Core.shutdown()`; assert the body result is returned and the window is destroyed even when the body throws.
- Add the `App.run` test **after** the existing `Core.shutdown()` check, so the test process is not double-initialized. Do not call `Core.shutdown()` a second time before it:

```fsharp
let appCode =
    App.run { Core.defaultInitDesc with Backend = Backend.Null; Headless = true } (fun () -> 7)
check "App.run returns the body code" (appCode = 7)
check "App.run leaves Raven shut down" (not (Core.isInitialized()))
```

- `Pipeline.Widget.setEnabled false` disables a label.

- [ ] **Step 2: Run the tests and verify they fail**

Run: `Raven/bindings/fsharp/tests/run.sh`
Expected: build errors for the new functions.

- [ ] **Step 3: Implement the helpers**

Add `src/App.fs` after `Painter.fs`. Keep `App.run` exception-safe with `try/finally`. Use `Core.InitDesc`, not an unqualified `InitDesc`.

- [ ] **Step 4: Run the tests and verify they pass**

Run: `Raven/bindings/fsharp/tests/run.sh`
Expected: all helper tests pass.

- [ ] **Step 5: Commit**

```bash
cd Raven
git add bindings/fsharp/src/App.fs bindings/fsharp/Raven.FSharp.fsproj bindings/fsharp/tests/Program.fs
git commit -m "feat(fsharp): add run helpers and pipeline wrappers"
```

---

## Milestone 3 — Production XML Codegen

### Task 16: Generate action DU and validate XML drift

**Files:**
- Modify: `Raven/bindings/fsharp/tools/XmlGen/Program.fs`
- Modify: `Raven/bindings/fsharp/tools/XmlGen/fixtures/Ui.expected.fs`
- Modify: `Raven/bindings/fsharp/tools/XmlGen/check.sh`
- Modify: `RavenSamples/fsharp/widget_factory/run.sh`

**Interfaces:**
- Generated action type:

```fsharp
type UiAction =
    | CounterIncrement
    | Page1Record

module UiAction =
    val name : UiAction -> string
    val tryParse : string -> UiAction option
```

- `Ui.mount` keeps returning `Result<Ui, string list>`.
- The generator supports only literal XML; `<Include>`, templates, `<If>`, `<Repeat>`, and `<ForEach>` still fail with “unsupported XML construct”.
- `CounterIncrement` comes from the Task 5 fixture; `Page1Record` comes from the real `ui.xml` (`page1.record`). The examples are deliberately from both sources; use the real names in the sample.

Tasks 16 and 17 are one review gate. Task 16 replaces Task 5's `Actions` module with `UiAction`; Task 17 migrates the sample in the same gate.

- [ ] **Step 1: Write failing tests**

- Add a duplicate action name to a fixture; assert generation fails with a clear error.
- Add a duplicate `Name` that sanitizes to the same field; assert generation fails.
- Assert every action in `ui.xml` has a `UiAction` case and `tryParse (name action) = Some action`.
- Assert a renamed XML `Name` causes `check.sh` to fail.

- [ ] **Step 2: Run the check and verify it fails**

Run: `Raven/bindings/fsharp/tools/XmlGen/check.sh`
Expected: failure for the new cases.

- [ ] **Step 3: Implement the action DU and validation**

- Collect action names into a sorted set.
- Emit `UiAction`, `name`, and `tryParse`, replacing the `Actions` constants module from Task 5.
- Reject duplicate sanitized fields/actions.
- Add `--check` to the widget factory `run.sh` before building.

- [ ] **Step 4: Run the check and verify it passes**

Run: `Raven/bindings/fsharp/tools/XmlGen/check.sh`
Expected: exit 0.

- [ ] **Step 5: Commit**

```bash
cd Raven
git add bindings/fsharp/tools/XmlGen
git commit -m "feat(fsharp): generate action DU and validate XML drift"
```

### Task 17: Migrate the widget factory to generated UI

**Files:**
- Modify: `RavenSamples/fsharp/widget_factory/Ui.fs` (regenerate)
- Modify: `RavenSamples/fsharp/widget_factory/Program.fs`
- Modify: `RavenSamples/fsharp/widget_factory/WidgetFactory.fsproj`
- Test: `RavenSamples/fsharp/widget_factory/run.sh --test`
- Test: `RavenSamples/fsharp/widget_factory/run.sh --bench`

**Interfaces:**
- Consumes: `WidgetFactory.Ui.mount`, `WidgetRef.Get`.
- Produces: sample with no `Dictionary<string, Widget>` and no `Widget.find` in `Program.fs`.

- [ ] **Step 1: Write the failing sample test**

Add a test that asserts the sample no longer contains a name-to-widget dictionary or name lookups:

```bash
! grep -q 'Dictionary<string, Widget>' RavenSamples/fsharp/widget_factory/Program.fs
! grep -q 'Widget.find' RavenSamples/fsharp/widget_factory/Program.fs
! grep -q 'widget "' RavenSamples/fsharp/widget_factory/Program.fs
```

Run `run.sh --test`; it should fail while the dictionary remains.

- [ ] **Step 2: Replace the dictionary with the generated record**

- Add `mutable Ui : WidgetFactory.Ui voption` to the sample state.
- After `Ui.mount`, store the record.
- Replace every `widget "name"` call with the matching `ui.<Field>.Get()`.
- Replace `requiredWidgets` with the missing list returned by `Ui.mount`.
- Update `run.sh --test` to verify `Ui.fs` is current via the generator `--check`.

- [ ] **Step 3: Run the sample tests and benchmark**

```bash
RavenSamples/fsharp/widget_factory/run.sh --test
RavenSamples/fsharp/widget_factory/run.sh --bench
```

Expected: all test checksums pass; benchmark metrics stay within the existing spread (no order-of-magnitude regression).

- [ ] **Step 4: Commit**

```bash
cd RavenSamples
git add fsharp/widget_factory/Ui.fs fsharp/widget_factory/Program.fs fsharp/widget_factory/WidgetFactory.fsproj fsharp/widget_factory/run.sh
git commit -m "sample(fsharp): drive widget factory from generated UI refs"
```

---

## Milestone 4 — Elmish Package

### Preflight: pin Elmish and prove Native AOT

Before Task 18, add `Elmish` `5.0.2` to the new Elmish project and run:

```bash
dotnet restore Raven/bindings/fsharp-elmish/Raven.FSharp.Elmish.fsproj
dotnet build Raven/bindings/fsharp-elmish/Raven.FSharp.Elmish.fsproj -c Release
```

Also compile a `Cmd<'Msg>` value and publish a trivial console app with `--static`. If `5.0.2` does not restore or publish, pin another 5.x version and record it in the project file. Do not start Task 18 until restore and AOT both pass.

### Task 18: Elmish host loop and bindings

**Files:**
- Create: `Raven/bindings/fsharp-elmish/Raven.FSharp.Elmish.fsproj`
- Create: `Raven/bindings/fsharp-elmish/src/Bindings.fs`
- Create: `Raven/bindings/fsharp-elmish/src/Host.fs`
- Create: `Raven/bindings/fsharp-elmish/src/Sub.fs`
- Create: `Raven/bindings/fsharp-elmish/src/Cmd.fs`
- Create: `Raven/bindings/fsharp-elmish/tests/Elmish.Tests.fsproj`
- Create: `Raven/bindings/fsharp-elmish/tests/Program.fs`
- Create: `Raven/bindings/fsharp-elmish/tests/run.sh`
- Test: `Raven/bindings/fsharp-elmish/tests/run.sh`

**Interfaces:**
- Reference `Raven.FSharp` and `Elmish` `5.0.2` (or the version pinned in the preflight).
- Add:

```fsharp
namespace Raven.Elmish

type Dispatch<'Msg> = 'Msg -> unit

type Program<'Model, 'Msg> =
    { Init : unit -> 'Model * Cmd<'Msg>
      Update : 'Msg -> 'Model -> 'Model * Cmd<'Msg>
      View : 'Model -> Dispatch<'Msg> -> unit
      Subscribe : Dispatch<'Msg> -> System.IDisposable list }

/// Opaque; no public members.
type HostState<'Model, 'Msg>

module Host =
    val start : program: Program<'Model, 'Msg> -> HostState<'Model, 'Msg>
    val step  : host: HostState<'Model, 'Msg> -> HostState<'Model, 'Msg>
    val stop  : host: HostState<'Model, 'Msg> -> int
    val run   : program: Program<'Model, 'Msg> -> int
```

- `Cmd<'Msg>` is `Elmish.Cmd<'Msg>`.
- `Dispatch` enqueues the message and calls `Core.wakeUp()`; it is safe from any thread.
- `Host.start` assumes Raven is already initialized and a window exists; it applies the initial view, subscriptions, and initial commands.
- `Host.step` drains the queue on the UI thread, calls `Update` and `View`, runs returned commands, and pumps one frame. It never blocks.
- `Host.stop` disposes subscriptions in `finally` and returns `Core.getExitCode()`.
- `Host.run` is `start`; loop `step` until `Core.waitFrame -1.0` returns false; `stop`.
- `Update`/`View` exceptions propagate out of `Host.step`/`Host.run` after `Host.stop` disposes subscriptions; `App.run` converts that to exit code `1`. Do not silently continue.
- `Bindings`:

```fsharp
type Binding<'Model> =
    | Text of WidgetRef * ('Model -> string)
    | Enabled of WidgetRef * ('Model -> bool)
    | Visible of WidgetRef * ('Model -> bool)
    | Checked of WidgetRef * ('Model -> bool)
    | SliderValue of WidgetRef * ('Model -> float32)

module Bindings =
    val apply : bindings: Binding<'Model> list -> model: 'Model -> unit
```

- `Bindings.apply` caches the last value per `(WidgetRef, property)` (reference identity) and calls the setter only when the value changes. It does **not** set a global drop flag: Raven's programmatic setters do not notify. If a future setter is proven to notify, add a narrow per-setter guard, not a queue-wide drop. The bindings use `Controls.labelSetText` (`Text`), `Widget.setEnabled` (`Enabled`), `Widget.setVisibility` (`Visible`), `Controls.checkboxSetChecked` (`Checked`), and `Controls.sliderSetValue` (`SliderValue`).
- `Sub`:

```fsharp
module Sub =
    val action : name: string -> 'Msg -> System.IDisposable
    val buttonClicked : WidgetRef -> 'Msg -> System.IDisposable
    val sliderChanged : WidgetRef -> (float32 -> 'Msg) -> System.IDisposable
    val timer : seconds: float -> repeating: bool -> 'Msg -> Result<System.IDisposable, RavenError>
```

- [ ] **Step 1: Write failing host and binding tests**

Use a headless Raven window and a counter model:

- `Init` returns `0, Cmd.none`.
- `Update` increments on `Increment`.
- `View` applies `Text` to a label.
- `Subscribe` binds `Button.onClicked` to `Increment`.
- `Host.start`, click the button with `Testing.testClick`, `Host.step`, assert the label text and model.
- Add an Elmish `Cmd` that dispatches `Increment` from a worker thread (use the Elmish 5 `Cmd.OfAsync` helper); assert it is applied on the UI thread (record `Environment.CurrentManagedThreadId`).
- Bind a slider with `SliderValue`; apply a model value; assert no extra `Slider.onChanged` message is enqueued. Then use `Testing.testDrag` to produce a real change; assert exactly one message is delivered.
- Assert `Host.stop` disposes subscriptions.

- [ ] **Step 2: Run the tests and verify they fail**

Run: `Raven/bindings/fsharp-elmish/tests/run.sh`
Expected: build error, `Raven.Elmish` is not defined.

- [ ] **Step 3: Implement the host, dispatch queue, bindings, and subscriptions**

- Use `ConcurrentQueue<'Msg>` for dispatch.
- `Host.step` reads `Core.waitFrame`/`Core.drawFrame` and drains the queue on the UI thread.
- `Bindings.apply` compares via `Unchecked.equals`; key by `(WidgetRef, property)`.
- `Sub` wraps typed events and `Action.bind`; every subscription is disposed when the host stops.
- `Subscribe` implementations pattern-match `Sub.timer`: on `Error`, report it and omit the timer; do not throw from subscription setup.
- Add `Cmd` helper wrappers only where Elmish does not already marshal to the UI thread.
- Add `tests/run.sh` with the same `--test`/`--static --test` shape as the other runners.

- [ ] **Step 4: Run the tests and verify they pass**

Run: `Raven/bindings/fsharp-elmish/tests/run.sh`
Expected: all host and binding tests pass.

- [ ] **Step 5: Commit**

```bash
cd Raven
git add bindings/fsharp-elmish
git commit -m "feat(elmish): add MVU host, bindings and subscriptions"
```

### Task 19: Elmish counter sample and final verification

**Files:**
- Create: `RavenSamples/fsharp/counter_elmish/CounterElmish.fsproj`
- Create: `RavenSamples/fsharp/counter_elmish/Program.fs`
- Create: `RavenSamples/fsharp/counter_elmish/ui.xml`
- Create (generated): `RavenSamples/fsharp/counter_elmish/Ui.fs`
- Create: `RavenSamples/fsharp/counter_elmish/run.sh`
- Create: `RavenSamples/fsharp/counter_elmish/README.md`

**Interfaces:**
- Uses `Raven.Elmish.Host.run`, `Bindings.apply`, and `Sub`.
- XML has `count` label, `increment` button, `volume` slider.
- `run.sh --test` runs headless; `run.sh --static --test` publishes AOT.

- [ ] **Step 1: Write the sample and failing test**

The headless test:
- clicks `increment` twice; asserts `count = 2`;
- changes the slider model; asserts no feedback loop;
- dispatches a background command; asserts it is applied on the UI thread;
- focuses the increment button, applies an unrelated `Text` binding, and asserts `Widget.isFocused button` is still true (a binding that rewrites text can legitimately move focus; use an unrelated binding).

- [ ] **Step 2: Run the test and verify it fails**

Run: `RavenSamples/fsharp/counter_elmish/run.sh --test`
Expected: failure until the sample is wired.

- [ ] **Step 3: Implement the sample and docs**

- Generate `Ui.fs` with the XML generator.
- Define `Model`, `Msg`, `init`, `update`, `view`, `subscribe`.
- Initialize Raven and create the window inside `App.run`; call `Host.run program` from its body so `Host.run` can assume an initialized Raven and a window.
- Add `run.sh` with `--test` and `--static --test`.
- Document the architecture in `README.md`.

- [ ] **Step 4: Run final verification**

```bash
python3 Raven/tools/bindgen/bindgen.py --check fsharp
Raven/bindings/fsharp/tests/run.sh
Raven/bindings/fsharp-elmish/tests/run.sh
RavenSamples/fsharp/widget_factory/run.sh --test
RavenSamples/fsharp/widget_factory/run.sh --static --test
RavenSamples/fsharp/counter_elmish/run.sh --test
RavenSamples/fsharp/counter_elmish/run.sh --static --test
Raven/bindings/fsharp/tools/XmlGen/check.sh
```

Expected: all pass.

- [ ] **Step 5: Commit**

```bash
cd RavenSamples
git add fsharp/counter_elmish
git commit -m "sample(fsharp): add Elmish counter sample"
```

### Task 20: CI and final documentation

**Files:**
- Modify: `Raven/.github/workflows/build.yml`
- Modify: `Raven/bindings/fsharp/README.md`
- Modify: `Raven/bindings/README.md`
- Modify: `RavenSamples/fsharp/widget_factory/README.md`

**Interfaces:**
- None; this task verifies and documents existing interfaces.

- [ ] **Step 1: Add an F# CI job**

On `ubuntu-latest`:
- install .NET 10;
- configure **and build** shared Raven:

```bash
cmake -S . -B build-shared -DRAVEN_BUILD_SHARED=ON
cmake --build build-shared
```

- export `RAVEN_LIBRARY="$PWD/build-shared/libraven.so"` (or the macOS/Windows equivalent);
- run `Raven/bindings/fsharp/tests/run.sh`;
- run `Raven/bindings/fsharp-elmish/tests/run.sh`;
- run `python3 tools/bindgen/bindgen.py --check fsharp`;
- run `Raven/bindings/fsharp/tools/XmlGen/check.sh`;
- run the widget factory `--test`;
- run the Elmish sample `--test`.
- Do not add the static AOT job to CI until it is stable on the runner; run both AOT samples once per milestone locally.
- The sample jobs need a checkout of the workspace-root repository at a sibling path. Add that checkout and set `RAVEN_SAMPLES_ROOT`; if the root repository has no remote yet, keep the sample jobs disabled and run them locally.

- [ ] **Step 2: Update docs**

- Document typed events, action payloads, `WidgetRef`, generator usage, Elmish package, and AOT.
- Update wrapper counts and the sample counts.
- Add the generator command to both sample READMEs.

- [ ] **Step 3: Run the full verification once more**

```bash
python3 Raven/tools/bindgen/bindgen.py --check fsharp
Raven/bindings/fsharp/tests/run.sh
RavenSamples/fsharp/widget_factory/run.sh --test
RavenSamples/fsharp/counter_elmish/run.sh --test
```

- [ ] **Step 4: Commit**

Raven files:

```bash
cd Raven
git add .github/workflows/build.yml bindings/fsharp/README.md bindings/README.md
git commit -m "ci(fsharp): test binding, generator and Elmish sample"
```

Sample README is tracked by the workspace-root repository; commit it separately:

```bash
cd RavenSamples
git add fsharp/widget_factory/README.md
git commit -m "docs(samples): document generated UI workflow"
```

---

## Out of Scope

- A full F# widget DSL or virtual-tree reconciler.
- An F# type provider over XML (optional after this plan).
- A typed `Custom.onViewportDraw` wrapper in v1; use `Rviewport_set_draw_callback` raw.
- Backend, Vulkan, and Emscripten bindings (`raven_backend.h`, `raven_vulkan.h`, `raven_emscripten.h`).
- Wrapping every internal/allocator/memory/debug function.
- C# consumption of the F# API.
- Changing `Raven.Raw` names or signatures.

## Execution Notes

- Execute Milestones 1–2 first, then stop and review. They change the public event/`WidgetRef` APIs; Milestone 3 should be re-checked against the merged result before starting.
- Milestones 1–2 are sequential and should be reviewed task by task; later tasks depend on the exact interfaces above.
- Milestone 2 callback generation is table-driven: add entries to `FS_EVENTS`, regenerate, and test representative callbacks. Do not hand-edit `Generated/Events.fs`.
- Tasks 16 and 17 are one review gate; do not ship Task 16 without Task 17.
- Milestone 3 is intentionally mechanical; use the generator and the sample as the compiler.
- Milestone 4 depends on the generated `Ui` record and `WidgetRef` being stable.
- If a task’s test cannot trigger a native callback with the current headless testing API, add a `Testing` injection helper in that task rather than weakening the contract.
- Sample commits go to the workspace-root repository; do not add a second `RavenSamples` repository. The root repo needs a remote before CI can clone samples.

## Review Reconciliation

This revision applies the verified findings from the six independent reviews and their consolidations. The important resolutions:

**Final implementation counts.** The completed branch has 1,427 module-level `let`s in `Generated/PublicApi.fs`: 1,336 direct wrappers and 91 `*Impl` forwarders. It reaches 1,545 of the 1,646 raw functions; 101 stay raw-only (the `Rviewport_set_draw_callback` setter plus 100 other functions). `FS_EVENTS` has 104 entries in 45 modules, and `Generated/Events.fs` has 104 typed `on...` callbacks in the same 45 modules. `FS_RAW_ONLY` has exactly one entry and `FS_TYPED_ELSEWHERE` exactly four. `Raven.Raw` and `Runtime.fs` are unchanged from `a2c8bfb0`.

- **Pre-implementation counts were exact for `23b4c28c`.** 1,410 module-level `let`s, 82 `*Impl` forwarders (1,328 direct wrappers), 240 unreferenced raw functions (106 callback setters + 134 others), 1,406 referenced. The completed branch counts are the “Final implementation counts” above. The 212 figure comes from a different bare-name scan and is not the typed-layer count.
- **Compile order is fixed.** `ValueTypes.fs` and `Buffers.fs` are new; buffer helpers no longer live in `Runtime.fs`, which cannot see `Raven.Types.Pixels` or `R.*`.
- **Event tests are mounted.** All widget-event tests use `withMountedWidget`; a standalone widget is rejected by `rvn_test_target` (“is in no window” / “is not shown”).
- **`App.run` is tested after shutdown.** The existing suite initializes Raven once; the `App.run` test runs after the existing `Core.shutdown()` so it is not a double init.
- **`Host` has a step seam.** `Host.start`/`step`/`stop` are testable; `Host.run` is the blocking loop over them.
- **Callback signatures are corrected.** `ComboBox.onChanged` is index-only; `onTextChanged` is separate; `ColorPicker.onChanged` takes four floats; `SystemWebView.onMessage` uses the message callback and `onEvent` uses the event callback; `Timeline`/`SpinBox` use F# `float`; `Table.onCellEdited` returns `bool` and needs `protectRet false`.
- **Fallbacks are pinned.** `WindowEvents.onClose = 1` (allow close); `onBack`/`onDrop`/touch/pen/gesture/event and `Table.onCellEdited = 0` (do not consume/accept/reject).
- **Viewport drawing stays raw.** `Custom.onViewportDraw` is removed from v1; the raw info struct has no painter and no width/height pair, and the null backend never executes viewport draw commands.
- **PNG/file buffers are separate.** `imageEncodePng` uses `Buffers.pngBytes` with `Rpixels_free`; `fileRead` uses `Buffers.fileBytes` with `Rmemory_free`; `imageDecode`/`windowCapture` use `Buffers.pixels` with `Rpixels_free`.
- **Task 14 maps handles per return/parameter.** Prefix tables misclassify `Rxml_document_get_root`, `Rxml_document_create_widget`, `Rtheme_get_font`, `Rlabel_set_font`, and `Rimage_set_texture`; the task now stages handles → signature migration → `Resource` narrowing with compile gates.
- **Task 15 signatures are pinned.** `App.run` takes `Core.InitDesc`; `App.withWindow` is generic; `Pipeline.Widget` is subject-last.
- **Elmish is preflighted.** `Elmish 5.0.2` is pinned, restore and Native AOT are proven before Task 18; `Sub.timer` returns `Result`; bindings key by `(WidgetRef, property)` and do not drop the whole dispatch queue during apply.
- **CI builds what it tests.** `cmake --build` is present; `RAVEN_LIBRARY` is exported; `bindgen --check` and `XmlGen/check.sh` are in the job; sample checkout and the sample README commit are explicit.

Rejected as incorrect or already accounted for:

- “`float` is wrong for `Raction_get_number`” — F# `float` is `double`.
- “`Table.onCellEdited` omits the return” — `(int -> int -> string -> bool)` has a curried `bool` return; the missing piece was `protectRet`, now added.
- “`Timeline.onTime` uses `float32`” — the plan and delegate use F# `float` (double).
- “Task 16's `Page1Record` does not match `ui.xml`” — `page1.record` sanitizes to `Page1Record`; `CounterIncrement` comes from the Task 5 fixture.
- “`RPaintCallback`/`Rwidget_set_*`” — the generated delegate is `PaintCallback`; the plan uses `Rcustom_set_paint_callback`, not `Rwidget_set_*`.
- “`Runtime.pixels` cannot find `Rpixels_free`/`Rmemory_free`” — both symbols exist; the real issue was compile order, fixed by `Buffers.fs`.
- “There is no git repository” — `Raven/` is a repo with `origin`; the workspace root tracks `RavenSamples` but has no remote yet.
- “`Pixels` must be a reference record” — we chose a reference record for clarity, but the original struct was legal; this was a preference, not a blocker.
