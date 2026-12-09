# Raven F# Review Fix Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use GitHub task-list checkboxes (`- [x]` when done) for tracking.

**Goal:** Close the remaining findings from the independent review of the F# binding: complete the callback coverage, make Elmish dispatch explicit, close the async-pin leak, and remove the small API/test/doc gaps.

**Architecture:** Extend the existing `FS_EVENTS` table-driven generator so every raw callback setter is either typed or explicitly listed as raw-only with a reason. Add the missing widget/window/global wrappers, special handling for out-parameters and pointer-returning callbacks, and representative runtime tests. Keep `Raven.Raw` unchanged.

**Tech Stack:** F# / .NET 10, P/Invoke, Python bindgen, Elmish 5.0.2, Native AOT, the console test runners.

**Spec:** `raven-plan.md` plus the review findings summarized below. The source review is `/tmp/opencode/sdd-raven/final-review-report.md` (not versioned).

## Current Review Findings

The implementation is `PASS_WITH_ISSUES`. Already fixed on the branch:

- Elmish subscriptions re-bind after a live-reload widget replacement (`8c43c80d`).
- Empty files are `ValueSome [||]`, not `ValueNone` (`7a317926`).
- Widget-factory `run.sh` enforces the generated-UI grep gate (`a08fac3`).
- Buffer ownership docs are correct (`a2c8bfb0`).

Remaining:

- **Major:** 50 typed callbacks exist, but 54 raw callback setters remain. The plan's Task 8/9/10 wording says every simple-control/collection/tool callback setter. This plan closes 53 of them and records the one deliberate exception (`Rviewport_set_draw_callback`, whose `RViewportDrawInfo*` is raw-only by design).
- **Minor:** deprecated aliases have no `[<Obsolete>]`; `Painter.Image` has no runtime test; Task 12 pending async requests leak their unmanaged pins at shutdown; drop/pen/gesture marshalling is compile-only; the slider test asserts `>0` instead of exactly one; `Sub` uses scoped ambient dispatch; the binding value cache is process-global.
- **Documentation:** the sample README must not claim `UiAction` is consumed by the widget factory; the plan must state the viewport-draw exception.

## Global Constraints

- Branch `feature/fsharp-typed-api` in both repos. Start from Raven `a2c8bfb0` and workspace root `a08fac3`.
- Target `net10.0`; `TreatWarningsAsErrors` stays on.
- `Raven.Raw` and `Runtime.fs` stay unchanged. Raw declarations change only through `tools/bindgen/bindgen.py`.
- Generated files are checked in. `python3 tools/bindgen/bindgen.py --check fsharp` must pass after every generation change.
- Every callback runs through `Runtime.protect`/`protectRet`; every delegate stays reachable until disposed or `Core.shutdown`.
- Every widget/window/global subscription is keyed so a stale dispose cannot clear a newer callback.
- Every new callback test uses `withMountedWidget`/`withTestWindow`; a standalone widget is not a valid event target.
- The headless test runners are `Raven/bindings/fsharp/tests/run.sh`, `Raven/bindings/fsharp-elmish/tests/run.sh`, and `Raven/bindings/fsharp/tools/XmlGen/check.sh`.
- AOT must keep working for the Elmish tests and both samples.
- Each task ends with a commit. Raven commits in `Raven/`; sample commits in the workspace-root repo.
- No files under the user's home directory are read or edited.

## Review Focus

1. **Coverage is enforced, not remembered.** A generator assertion must fail if a raw callback setter is neither in `FS_EVENTS` nor in an explicit `FS_RAW_ONLY` set.
2. **Callback lifetime and rebinding.** Every added wrapper must survive GC, dispose idempotently, keep the newest binding, and survive an exception.
3. **Global/window scope.** `Locale`, `Notification`, `Script`, `Tray`, and `Xml` callbacks have no widget; `WindowEvents.onKeyboard` has a window; `WidgetEvents.onDestroy` has a widget. The generator must not assume widget scope.
4. **Out-parameter and pointer-return ownership.** Color callbacks write four floats; hover/drag-data callbacks return a native string pointer. Copy/allocate/free exactly once, and keep the pointer valid while Raven uses it.
5. **Elmish dispatch is explicit.** Remove the ambient `Sub.currentDispatch`; pass the dispatch to every `Sub` constructor.
6. **Async dialog cleanup.** Pending requests must free their UTF-8 copies and pinned structs on shutdown.

---

## Task 1: Generator coverage inventory and guard

**Files:**
- Modify: `Raven/tools/bindgen/gen_fsharp.py`
- Test: `Raven/tools/bindgen/bindgen.py --check fsharp`

**Interfaces:**
- Add `FS_RAW_ONLY : dict[str, str]` with exactly one entry:
  `"Rviewport_set_draw_callback": "raw RViewportDrawInfo*; typed viewport drawing is out of scope"`.
- Add `FS_TYPED_ELSEWHERE : dict[str, str]` with exactly these entries:
  - `"Raction_set_default_handler": "Action.setDefaultHandler in src/Api.fs"`
  - `"Rerror_set_callback": "Error.setCallback in src/Api.fs"`
  - `"Rcustom_set_paint_callback": "Custom.onPaint in src/Painter.fs"`
  - `"Rcustom_set_measure_callback": "Custom.onMeasure in src/Painter.fs"`
- Add `def event_setters(api)` / validation inside `emit_events`:
  - collect every `api.functions` name matching `R*_set_*_callback` or `Raction_set_default_handler`;
  - every one must be in `FS_EVENTS` setter set, `FS_TYPED_ELSEWHERE`, or `FS_RAW_ONLY`;
  - every `FS_EVENTS` setter must exist in the API and have the named delegate;
  - every module/function pair must be unique;
  - raise `ValueError` with the missing/duplicate names.
- Add a `--check`-time test: a small `tools/bindgen/test_fsharp_events.py` with `unittest` that imports `gen_fsharp`, parses the API, and asserts:
  - no unaccounted setter;
  - no duplicate module/function;
  - `FS_RAW_ONLY` contains only `Rviewport_set_draw_callback`;
  - `FS_TYPED_ELSEWHERE` contains exactly the four entries above.

- [x] **Step 1: Write the failing generator test**

Create `tools/bindgen/test_fsharp_events.py` with assertions that the current table covers every setter. Run `python3 -m unittest tools/bindgen/test_fsharp_events.py`; expect failure listing the 54 missing setters.

- [x] **Step 2: Implement the inventory and guard**

Add the validation and `FS_RAW_ONLY`; rerun the test; expect it to fail with only the known 54 missing setters (then proceed to Tasks 2–5 to add them).

- [x] **Step 3: Commit**

```bash
cd Raven
git add tools/bindgen/gen_fsharp.py tools/bindgen/test_fsharp_events.py
git commit -m "test(fsharp): guard typed callback coverage"
```

---

## Task 2: Remaining widget callbacks — text, table, tabs, tree, timeline, tiles

**Files:**
- Modify: `Raven/tools/bindgen/gen_fsharp.py` (`FS_EVENTS`)
- Modify (generated): `Raven/bindings/fsharp/src/Generated/Events.fs`
- Test: `Raven/bindings/fsharp/tests/Program.fs`

**Interfaces:** add these entries using the existing `FS_EVENTS` schema (`scope` defaults to `"widget"`; `sender` is the raw delegate's first parameter):

| Raw setter | Module.function | Handler | Raw args |
|---|---|---|---|
| `Rtext_editor_set_changed_callback` | `TextEditorEvents.onChanged` | `unit -> unit` | none |
| `Rtext_editor_set_completion_callback` | `TextEditorEvents.onCompletion` | `string -> unit` | `(1, nativeint->string)` |
| `Rtext_editor_set_zoom_callback` | `TextEditorEvents.onZoom` | `float32 -> unit` | `(1, float32)` |
| `Rtable_set_activated_callback` | `Table.onActivated` | `int -> unit` | `(1, int)` |
| `Rtab_view_set_close_callback` | `TabView.onClose` | `int -> Widget -> bool` | `(1,int),(2,uint32->Widget)`; `return: int`, `boolReturn: True`, `fallback: "0"` |
| `Rtree_view_set_activated_callback` | `TreeView.onActivated` | `Widget -> unit` | `(1, uint32->Widget)` |
| `Rtimeline_set_activated_callback` | `Timeline.onActivated` | `int -> unit` | `(1, int)` |
| `Rtimeline_set_changed_callback` | `Timeline.onChanged` | `int -> unit` | `(1, int)` |
| `Rtimeline_set_removed_callback` | `Timeline.onRemoved` | `int -> unit` | `(1, int)` |
| `Rtimeline_set_selection_callback` | `Timeline.onSelectionChanged` | `int -> unit` | `(1, int)` |
| `Rtile_view_set_activated_callback` | `TileView.onActivated` | `int -> unit` | `(1, int)` |
| `Rtile_view_set_context_callback` | `TileView.onContext` | `int -> float32 -> float32 -> unit` | `(1,int),(2,float32),(3,float32)` |
| `Rtile_view_set_drag_out_callback` | `TileView.onDragOut` | `int -> unit` | `(1, int)` |
| `Rtile_view_set_section_toggled_callback` | `TileView.onSectionToggled` | `int -> unit` | `(1, int)` |

- [x] **Step 1: Write failing lifecycle tests**

For `TextEditorEvents.onChanged`, `Table.onActivated`, and `TabView.onClose`, add `withMountedWidget` tests that assert the converted value, GC survival, Dispose unbind, and exception isolation. For `TabView.onClose`, assert the handler's `true` becomes raw `1` and a throwing handler falls back to `0` (do not close).
Run `bindings/fsharp/tests/run.sh`; expect build errors for the new modules.

- [x] **Step 2: Add the table entries and regenerate**

Add the rows above, run:
```bash
python3 tools/bindgen/bindgen.py fsharp
python3 tools/bindgen/bindgen.py --check fsharp
```
No duplicate module blocks; the generator groups by module.

- [x] **Step 3: Run the tests**

Run: `bindings/fsharp/tests/run.sh`
Expected: all new lifecycle tests pass; all prior tests pass.

- [x] **Step 4: Commit**

```bash
cd Raven
git add tools/bindgen/gen_fsharp.py bindings/fsharp/src/Generated/Events.fs bindings/fsharp/tests/Program.fs
git commit -m "feat(fsharp): complete text, table, tab, tree, timeline and tile callbacks"
```

---

## Task 3: Remaining widget callbacks — graph, map, plot, chart, dock, browser, island, window, widget

**Files:**
- Modify: `Raven/tools/bindgen/gen_fsharp.py`
- Modify (generated): `Raven/bindings/fsharp/src/Generated/Events.fs`
- Test: `Raven/bindings/fsharp/tests/Program.fs`

**Interfaces:** add:

| Raw setter | Module.function | Handler | Raw args |
|---|---|---|---|
| `Rblock_editor_set_clicked_callback` | `BlockEditor.onClicked` | `int -> unit` | `(1,int)` |
| `Rblock_editor_set_context_callback` | `BlockEditor.onContext` | `int -> float32 -> float32 -> unit` | `(1,int),(2,float32),(3,float32)` |
| `Rchart_set_cell_clicked_callback` | `Chart.onCellClicked` | `int -> int -> float32 -> unit` | `(1,int),(2,int),(3,float32)` |
| `Rdock_area_set_changed_callback` | `DockArea.onChanged` | `unit -> unit` | none |
| `Rdock_area_set_close_callback` | `DockArea.onClose` | `Widget -> bool` | `(1,uint32->Widget)`; `return:int`, `boolReturn:True`, `fallback:"0"` |
| `Rfile_browser_set_accepted_callback` | `FileBrowser.onAccepted` | `string -> unit` | `(1,nativeint->string)` |
| `Rfile_browser_set_cancelled_callback` | `FileBrowser.onCancelled` | `string -> unit` | `(1,nativeint->string)` |
| `Rfile_browser_set_selection_changed_callback` | `FileBrowser.onSelectionChanged` | `string -> unit` | `(1,nativeint->string)` |
| `Risland_set_changed_callback` | `Island.onChanged` | `bool -> unit` | `(1,int->bool)` |
| `Rmap_view_set_tile_callback` | `MapView.onTile` | `int -> int -> int -> unit` | `(1,int),(2,int),(3,int)` |
| `Rmap_view_set_tile_cancel_callback` | `MapView.onTileCancel` | `int -> int -> int -> unit` | `(1,int),(2,int),(3,int)` |
| `Rmap_view_set_view_changed_callback` | `MapView.onViewChanged` | `float -> float -> float -> unit` | `(1,float),(2,float),(3,float)` |
| `Rnode_graph_set_activated_callback` | `NodeGraph.onActivated` | `int -> unit` | `(1,int)` |
| `Rnode_graph_set_canvas_activated_callback` | `NodeGraph.onCanvasActivated` | `int -> float32 -> float32 -> unit` | `(1,int),(2,float32),(3,float32)` |
| `Rnode_graph_set_connect_callback` | `NodeGraph.onConnect` | `int -> int -> bool` | `(1,int),(2,int)`; `return:int`, `boolReturn:True`, `fallback:"0"` |
| `Rnode_graph_set_context_callback` | `NodeGraph.onContext` | `int -> float32 -> float32 -> unit` | `(1,int),(2,float32),(3,float32)` |
| `Rnode_graph_set_linked_callback` | `NodeGraph.onLinked` | `int -> unit` | `(1,int)` |
| `Rnode_graph_set_pin_clicked_callback` | `NodeGraph.onPinClicked` | `int -> float32 -> float32 -> unit` | `(1,int),(2,float32),(3,float32)` |
| `Rnode_graph_set_removed_callback` | `NodeGraph.onRemoved` | `int -> unit` | `(1,int)` |
| `Rnode_graph_set_selection_callback` | `NodeGraph.onSelectionChanged` | `int -> unit` | `(1,int)` |
| `Rnode_graph_set_unlinked_callback` | `NodeGraph.onUnlinked` | `int -> unit` | `(1,int)` |
| `Rnode_graph_set_wire_dropped_callback` | `NodeGraph.onWireDropped` | `int -> float32 -> float32 -> unit` | `(1,int),(2,float32),(3,float32)` |
| `Rplot_set_drag_line_callback` | `PlotView.onDragLine` | `int -> float -> unit` | `(1,int),(2,float)` |
| `Rplot_set_series_toggled_callback` | `PlotView.onSeriesToggled` | `int -> bool -> unit` | `(1,int),(2,int->bool)` |
| `Rviewport_set_resize_callback` | `ViewportEvents.onResize` | `int -> int -> unit` | `(1,int),(2,int)` |
| `Rwindow_set_keyboard_callback` | `WindowEvents.onKeyboard` | `bool -> float32 -> unit` | scope `"window"`, `(1,int->bool),(2,float32)` |
| `Rwidget_set_destroy_callback` | `WidgetEvents.onDestroy` | `unit -> unit` | scope `"widget"`, none |

- [x] **Step 1: Write failing tests**

Test `NodeGraph.onConnect` (bool return), `MapView.onViewChanged` (double args), and `WidgetEvents.onDestroy` with mounted widgets/windows. Cover conversion, GC, Dispose, and exception fallback.
Also exercise the existing raw event marshalling helpers with constructed raw structs: call `EventMarshal.pen`, `.gesture`, and `.drop` through an internal test hook (make `EventMarshal` `internal` or add `WidgetEvents` test-only helpers) and assert the typed fields, copied strings, and path list. This closes the compile-only gap for pen/gesture/drop without a new C injection API.
Run `bindings/fsharp/tests/run.sh`; expect build errors.

- [x] **Step 2: Add entries, regenerate, run tests**

Add the rows, regenerate, run:
```bash
python3 tools/bindgen/bindgen.py fsharp
python3 tools/bindgen/bindgen.py --check fsharp
bindings/fsharp/tests/run.sh
```
Expected: all pass.

- [x] **Step 3: Commit**

```bash
cd Raven
git add tools/bindgen/gen_fsharp.py bindings/fsharp/src/Generated/Events.fs bindings/fsharp/tests/Program.fs
git commit -m "feat(fsharp): complete graph, map, plot, dock, browser, window and widget callbacks"
```

---

## Task 4: Global and resource callbacks; Action default handler

**Files:**
- Modify: `Raven/tools/bindgen/gen_fsharp.py`
- Modify (generated): `Raven/bindings/fsharp/src/Generated/Api.fs`
- Modify (generated): `Raven/bindings/fsharp/src/Generated/Events.fs`
- Modify: `Raven/bindings/fsharp/src/Api.fs`
- Test: `Raven/bindings/fsharp/tests/Program.fs`

**Interfaces:**
- Add `ScriptDiagnostic` to `Raven.Types` through `emit_types` in `gen_fsharp.py` (generated `Api.fs`, not hand-edited):
  `{ Severity: Severity; Code: string; File: string option; Line: int; Column: int; Text: string }`.
- Add `scope: "core"` entries:
  - `Rlocale_set_changed_callback` -> `LocaleEvents.onChanged : (string -> unit) -> IDisposable`, args `(0,nativeint->string)`.
  - `Rnotification_set_callback` -> `NotificationEvents.onEvent : (string -> NotificationEvent -> string option -> unit) -> IDisposable`, args `(0,nativeint->string),(1,enum:NotificationEvent),(2,nativeint->string option)`.
  - `Rnotification_set_clicked_callback` -> `NotificationEvents.onClicked : (unit -> unit) -> IDisposable`.
  - `Rscript_set_log_callback` -> `ScriptEvents.onLog : (string -> unit) -> IDisposable`, args `(0,nativeint->string)`.
  - `Rscript_set_diagnostic_callback` -> `ScriptEvents.onDiagnostic : (ScriptDiagnostic -> unit) -> IDisposable`, special marshalling.
  - `Rxml_set_reload_callback` -> `XmlEvents.onReload : (string -> bool -> unit) -> IDisposable`, args `(0,nativeint->string),(1,int->bool)`.
- Add a `scope: "resource"` entry for `Rtray_set_clicked_callback` -> `TrayEvents.onClicked : Resource -> (MouseButton -> unit) -> IDisposable`. Add a `ResourceEventTokens` dictionary keyed by `(resource.Value, event)`; a stale subscription must not clear a newer tray callback.
- Add `Action.setDefaultHandler : (Widget -> string -> unit) -> IDisposable` in `Api.fs` using `Raction_set_default_handler`; Dispose clears with `null`; test an unbound action reaches it.
- Extend `fs_event_argument` with `nativeint->string option` and `enum:...` handling where needed.

- [x] **Step 1: Write failing tests**

Test `ScriptEvents.onLog`/`onDiagnostic` via direct callback invocation or a `Script.run` fixture; `LocaleEvents.onChanged`; `Action.setDefaultHandler` by firing an unbound action; `TrayEvents.onClicked` with a tray handle if the null backend allows. Cover GC/dispose/exception.

- [x] **Step 2: Implement and regenerate**

Add entries and `ScriptDiagnostic`; regenerate; run `bindgen --check fsharp`; run `tests/run.sh`; expect pass.

- [x] **Step 3: Commit**

```bash
cd Raven
git add tools/bindgen/gen_fsharp.py bindings/fsharp/src/Api.fs bindings/fsharp/src/Generated/Api.fs bindings/fsharp/src/Generated/Events.fs bindings/fsharp/tests/Program.fs
git commit -m "feat(fsharp): complete global, resource and default-action callbacks"
```

---

## Task 5: Out-parameter and pointer-returning callbacks; viewport exception

**Files:**
- Modify: `Raven/tools/bindgen/gen_fsharp.py`
- Modify (generated): `Raven/bindings/fsharp/src/Generated/Events.fs`
- Modify: `Raven/bindings/fsharp/src/Api.fs` (pointer lifetime helper if needed)
- Test: `Raven/bindings/fsharp/tests/Program.fs`

**Interfaces:**
- `ListView.onItemColor : Widget -> (int -> Color voption) -> IDisposable`.
  Raw delegate returns `int`; the wrapper calls the handler, writes `r/g/b/a` floats to the four out pointers when `ValueSome`, returns `1`; `ValueNone` returns `0`; exceptions return `0`.
- `Table.onCellColor : Widget -> (int -> int -> Color voption) -> IDisposable`.
  Same pattern with `(row, column)`.
- `TextEditorEvents.onHover : Widget -> (int -> int -> string option) -> IDisposable`.
  Raw returns `nativeint`; copy/allocate a UTF-8 string for `Some`, return the pointer, free the previous string on the next call and on Dispose; `None`/exception returns `0n`.
- `TileView.onDragData : Widget -> (unit -> string option) -> IDisposable`.
  Same pointer allocation/free rule.
- `Rviewport_set_draw_callback` goes in `FS_RAW_ONLY` with the documented reason. Do not add a typed wrapper.
- Update `Raven/bindings/fsharp/README.md` with the viewport exception.

- [x] **Step 1: Write failing tests**

For color callbacks, invoke the typed wrapper against a mounted `ListView`/`Table` if the headless API can trigger them; otherwise add an internal `EventMarshal`/`callback` test hook in `Events.fs` (internal, visible to the test assembly) that calls the raw delegate body with controlled out pointers. Assert `ValueSome` writes all four floats and returns `1`, `ValueNone` returns `0`, and a throwing handler returns `0`.
For hover/drag-data, assert a `Some` string is copied and `None` returns `0n`; assert the previous pointer is freed on replacement.

- [x] **Step 2: Implement, regenerate, test**

```bash
python3 tools/bindgen/bindgen.py fsharp
python3 tools/bindgen/bindgen.py --check fsharp
bindings/fsharp/tests/run.sh
```

- [x] **Step 3: Commit**

```bash
cd Raven
git add tools/bindgen/gen_fsharp.py bindings/fsharp/src/Generated/Events.fs bindings/fsharp/tests/Program.fs bindings/fsharp/README.md
git commit -m "feat(fsharp): complete color and pointer-returning callbacks"
```

---

## Task 6: Explicit Elmish dispatch

**Files:**
- Modify: `Raven/bindings/fsharp-elmish/src/Sub.fs`
- Modify: `Raven/bindings/fsharp-elmish/src/Host.fs`
- Modify: `Raven/bindings/fsharp-elmish/tests/Program.fs`
- Modify: `RavenSamples/fsharp/counter_elmish/Program.fs`
- Modify: `Raven/bindings/fsharp/README.md`

**Interfaces:** change `Sub` to take dispatch explicitly:

```fsharp
val action : dispatch: Dispatch<'Msg> -> name: string -> message: 'Msg -> IDisposable
val buttonClicked : dispatch: Dispatch<'Msg> -> widget: WidgetRef -> message: 'Msg -> IDisposable
val sliderChanged : dispatch: Dispatch<'Msg> -> widget: WidgetRef -> toMessage: (float32 -> 'Msg) -> IDisposable
val timer : dispatch: Dispatch<'Msg> -> seconds: float -> repeating: bool -> message: 'Msg -> Result<IDisposable, RavenError>
```

- Remove `currentDispatch`, `withDispatch`, and `capture`.
- `Host.start` calls `program.Subscribe dispatch` directly.
- Update the counter sample and README snippets.
- Add a test that `Sub.buttonClicked dispatch ref msg` works outside `Program.Subscribe` (with an explicit dispatch) and does not touch ambient state.

- [x] **Step 1: Write failing tests / update compile sites**

Update the Elmish tests to call `Sub.buttonClicked dispatch ...`; add the outside-Subscribe test. Run `run.sh`; expect compile errors before the change.

- [x] **Step 2: Implement and run**

Remove ambient dispatch; update `Host`, sample, docs. Run:
```bash
Raven/bindings/fsharp-elmish/tests/run.sh
Raven/bindings/fsharp-elmish/tests/run.sh --static --test
RavenSamples/fsharp/counter_elmish/run.sh --test
```

- [x] **Step 3: Commit**

```bash
cd Raven
git add bindings/fsharp-elmish/src/Sub.fs bindings/fsharp-elmish/src/Host.fs bindings/fsharp-elmish/tests/Program.fs bindings/fsharp/README.md
git commit -m "refactor(elmish): pass dispatch explicitly to subscriptions"
```

Sample `Program.fs` commit in the workspace root.

---

## Task 7: Free pending async dialog pins on shutdown

**Files:**
- Modify: `Raven/bindings/fsharp/src/Api.fs`
- Test: `Raven/bindings/fsharp/tests/Program.fs`

**Interfaces:**
- In `DeviceFilesImpl`, add a process-level `HashSet<PinnedFileDialog>` of active requests.
- `request` adds the pins after construction; the callback removes and disposes; a `start` exception removes and disposes.
- Register `Runtime.addCleanup (fun () -> for pins in active do pins.Dispose(); active.Clear())`.
- The cleanup runs after `Rshutdown` in `Core.shutdown`, so it only frees managed/unmanaged pins, never calls Raven APIs.
- Add an internal `DeviceFilesImpl.activeRequestCount` test hook.

- [x] **Step 1: Write a failing test**

Complete an async null-backend request and assert `activeRequestCount = 0`; add a test that constructs a `PinnedFileDialog` directly (internal) and asserts Dispose frees the strings/GCHandles (no direct memory assertion; assert no exception and `activeRequestCount` changes).

- [x] **Step 2: Implement and run**

Run `bindings/fsharp/tests/run.sh`; expect all pass.

- [x] **Step 3: Commit**

```bash
cd Raven
git add bindings/fsharp/src/Api.fs bindings/fsharp/tests/Program.fs
git commit -m "fix(fsharp): release pending async dialog pins on shutdown"
```

---

## Task 8: Painter.Image runtime test and obsolete aliases

**Files:**
- Modify: `Raven/bindings/fsharp/src/Api.fs` (`getSizeTuple`, `setColorFloats`)
- Modify: `Raven/tools/bindgen/gen_fsharp.py` / generated `PublicApi.fs` if needed for warning suppression
- Test: `Raven/bindings/fsharp/tests/Program.fs`

**Interfaces:**
- Add `[<Obsolete("Use Window.getSize, which returns Size.")>]` to `WindowImpl.getSizeTuple`.
- Add `[<Obsolete("Use Widget.setColor, which takes a Color.")>]` to `WidgetImpl.setColorFloats`.
- Avoid obsolete-call warnings in `getSize`/generated forwarders by implementing raw size directly in `getSize` and using `#nowarn "44"` only around the generated alias lines, or suppress the specific warning locally.
- Add a `Painter.Image` test: create a 2×2 `Texture` from `Pixels`, mount a custom widget, paint an `Image` with a tint, assert the paint callback fires and no exception crosses the frame.

- [x] **Step 1: Write the Painter.Image test**

Use `Resources.textureCreateFromPixels { Data=...; Width=2; Height=2 }`, `Custom.onPaint` drawing `painter.Image(texture, {X=0;Y=0;Width=2;Height=2}, {R=1;G=1;B=1;A=1})`; draw a frame; assert callback count.

- [x] **Step 2: Add attributes, test, build**

Run `bindings/fsharp/tests/run.sh`; expect no warnings-as-errors and all tests pass.

- [x] **Step 3: Commit**

```bash
cd Raven
git add bindings/fsharp/src/Api.fs bindings/fsharp/src/Generated/PublicApi.fs tools/bindgen/gen_fsharp.py bindings/fsharp/tests/Program.fs
git commit -m "test(fsharp): cover Painter.Image and mark deprecated aliases"
```

---

## Task 9: Slider test asserts exactly one user message

**Files:**
- Test: `Raven/bindings/fsharp-elmish/tests/Program.fs`
- Maybe modify: `Raven/bindings/fsharp/src/Generated/PublicApi.fs` only if a Testing helper is added

**Interfaces:**
- Replace the `Testing.testDrag` “more than zero” assertion with a single-step input:
  `Testing.testScroll slider 0.0f 1.0f` (one wheel event, one slider step).
- Assert the message count increases by exactly one.
- If the headless slider still emits more than one callback for that single scroll event, add a test-only helper in the F# binding that invokes the registered slider callback once; do not weaken the assertion to `> 0`.

- [x] **Step 1: Write the failing exactly-one test**

Change the slider test to record the count, call `Testing.testScroll slider 0.0f 1.0f`, step the host once, and assert `sliderMessages = before + 1`. Run `bindings/fsharp-elmish/tests/run.sh`; expect failure with the old drag-based input, then confirm the one-scroll input passes.

- [x] **Step 2: Commit**

```bash
cd Raven
git add bindings/fsharp-elmish/tests/Program.fs
git commit -m "test(elmish): assert one slider message per user step"
```

---

## Task 10: Make the binding cache weak/collectable

**Files:**
- Modify: `Raven/bindings/fsharp-elmish/src/Bindings.fs`
- Modify: `Raven/bindings/fsharp-elmish/tests/Program.fs`

**Interfaces:**
- Replace the strong `Dictionary<WidgetRef * string, uint32 * obj>` with
  `ConditionalWeakTable<WidgetRef, Dictionary<string, uint32 * obj>>`
  (`open System.Runtime.CompilerServices`).
- `applyValue` gets/creates the per-ref dictionary; key by property only.
- `clear` clears the table on `Host.stop`.
- Add an internal `Bindings.cacheCount()` for tests.
- Test: apply a binding for a `WidgetRef` created in a function, drop the ref, `GC.Collect`, assert `cacheCount` falls to zero or that a new ref is independent. If collection is nondeterministic, assert two refs to the same widget name do not share cache entries.

- [x] **Step 1: Write the test**

Assert two distinct `WidgetRef` instances for the same name/property each call the setter once.

- [x] **Step 2: Implement and run**

Run `bindings/fsharp-elmish/tests/run.sh`; expect pass.

- [x] **Step 3: Commit**

```bash
cd Raven
git add bindings/fsharp-elmish/src/Bindings.fs bindings/fsharp-elmish/tests/Program.fs
git commit -m "fix(elmish): scope binding cache to weak WidgetRef keys"
```

---

## Task 11: Documentation, plan reconciliation, final verification

**Files:**
- Modify: `Raven/bindings/fsharp/README.md`
- Modify: `Raven/bindings/README.md`
- Modify: `RavenSamples/fsharp/widget_factory/README.md`
- Modify: `RavenSamples/fsharp/counter_elmish/README.md`
- Modify: `raven-plan.md` (Task 8/9/10 wording; viewport exception)
- Modify: `progress.md`

**Interfaces:** none.

- [x] **Step 1: Update the docs and plan**

State:
- all app-facing callback setters are typed; `Rviewport_set_draw_callback` stays raw-only by design;
- `Sub` takes an explicit dispatch;
- `Bindings` cache is weak and scoped per `WidgetRef`;
- updated callback counts and wrapper counts;
- the sample binds action names as strings (no `UiAction` claim).

- [x] **Step 2: Run the full verification**

```bash
python3 tools/bindgen/bindgen.py --check fsharp
Raven/bindings/fsharp/tests/run.sh
Raven/bindings/fsharp-elmish/tests/run.sh
Raven/bindings/fsharp-elmish/tests/run.sh --static --test
Raven/bindings/fsharp/tools/XmlGen/check.sh
RavenSamples/fsharp/widget_factory/run.sh --test
RavenSamples/fsharp/widget_factory/run.sh --static --test
RavenSamples/fsharp/widget_factory/run.sh --bench
RavenSamples/fsharp/counter_elmish/run.sh --test
RavenSamples/fsharp/counter_elmish/run.sh --static --test
git diff --check
```

- [x] **Step 3: Commit**

```bash
cd Raven
git add bindings/fsharp/README.md bindings/README.md tools/bindgen/gen_fsharp.py ...
git commit -m "docs(fsharp): reconcile callback coverage and Elmish dispatch"
```

Sample READMEs commit separately in the workspace root.

---

## Acceptance Criteria

- The generator guard fails if any raw callback setter is neither typed nor in `FS_RAW_ONLY`; only `Rviewport_set_draw_callback` is raw-only.
- Every new wrapper has a lifecycle test (GC, Dispose, exception, rebind where applicable).
- `Sub` has no ambient mutable dispatch; all call sites pass dispatch explicitly.
- Pending async dialogs free their pins on `Core.shutdown`.
- `Painter.Image` has a runtime test; deprecated aliases warn.
- The slider test asserts one message per user step.
- The binding cache is weak or explicitly scoped; no unbounded process-lifetime strong references.
- All suites, AOT tests, benchmarks, `bindgen --check`, and `XmlGen/check.sh` pass; `Raven.Raw` and `Runtime.fs` are unchanged.

## Completion

All 11 tasks and 34 steps are done on `feature/fsharp-typed-api`. Raven:
`a2c8bfb0..2b6ed0d6`; workspace root: `a08fac3..HEAD` (sample READMEs at
`f4dcff9`, final docs and the `Raven` gitlink in this commit).

Final counts: `FS_EVENTS` has 104 entries in 45 modules; `Generated/Events.fs`
has 104 typed `on...` callbacks in 45 modules; the raw API has 1,646 functions
and 105 callback types; the typed layer reaches 1,545 raw functions, leaving
101 raw-only (the `Rviewport_set_draw_callback` setter plus 100 other
functions); `Generated/PublicApi.fs` has 1,427 module-level `let`s (1,336
direct wrappers and 91 `*Impl` forwarders); `FS_RAW_ONLY` has exactly one
entry and `FS_TYPED_ELSEWHERE` exactly four. `Raven.Raw` and `Runtime.fs` are
unchanged from `a2c8bfb0`. Every app-facing callback setter is typed except
`Rviewport_set_draw_callback`; `Sub` takes an explicit dispatch and the Elmish
binding cache is weak and scoped per `WidgetRef`.
