# Raven for LuaJIT

`raven.lua` is the object API (App, Window, Widgets, properties, events and
actions) built on the generated FFI in `raven.raw`. The shared library is loaded from a
non-empty `RAVEN_LIBRARY`, then from `raven`, `libraven.so`, `libraven.so.0`,
`libraven.dylib`, `raven.dll` and `libraven.dll`. A load failure lists every
candidate tried and the underlying error. At load time `Rget_version()` is
checked against the generated header version; a mismatch fails with an ABI
message and `RAVEN_LIBRARY` guidance before any wrapper is exposed.

The rockspec depends on LuaJIT (`luajit >= 2.1`) because `raven.raw` uses its
FFI; PUC Lua cannot load it. Linux x64 is validated; Windows and macOS shared
library tests run in CI, while full platform parity is pending (see the
top-level README). `raven.raw` is the raw C ABI (raw `Rid` values, C types and
0-based indices) and is layout-coupled to the matching `libraven` build; the
object layer provides validation, session/epoch checks, ownership cleanup and
callback protection.

```sh
cd bindings/luajit
RAVEN_LIBRARY=/path/to/libraven.so luajit tests/run.lua
RAVEN_LIBRARY=/path/to/libraven.so luajit example.lua --test
```

From the repository root, `scripts/test-all.sh --suite luajit` builds the
shared library if needed and runs the same tests plus the Lua samples.

## Layers

- `require("raven.raw")` is the generated FFI layer: it is the C API itself.
  It uses C integers as-is: offsets, rows, columns, slices, series, tabs, and
  selections are **0-based**, and `Rid` values are raw handles.
- `require("raven")` is the object API. Values are converted and validated at
  the boundary; see [Values and validation](#values-and-validation),
  [Indexing convention](#indexing-convention), and
  [Errors and callback failures](#errors-and-callback-failures). Raw names are
  also re-exported from `raven` (`raven.Rdraw_frame`, `raven.Rwindow_*`, ...).

`raven.init` accepts the backend names `default`, `vulkan`, `null`, `custom`,
`webgl` and `metal` (or a numeric `R_BACKEND_*` value); unknown backend names
are errors. `default` selects Raven's default backend; the other names select
the named backend constant.

## Handles and class tables

`App:wrap(id)` wraps a raw handle as its class object; `app:window(xml)` and
`app:window_file(path)` create and wrap windows, and `app:media_player()`
creates and wraps a standalone `MediaPlayer`. Widget handles wrap as their
`RWidgetType` class (with `Widget` as the fallback), window handles as
`Window`, tree-item handles as `TreeItem`, and media-player handles as
`MediaPlayer`. Classification checks widgets, windows and tree items
before media players because C's `Rmedia_player_is_valid` also accepts a
`VideoView` widget handle; `VideoView.player` wraps that widget's internal
`MediaPlayer`. Wrapping is cached per App
epoch; invalid, destroyed, or stale handles return `nil` (and methods that
return a `Rid` handle return `nil` for an invalid result). Object arguments
accept either a wrapper table or a raw numeric handle id: wrapper arguments are
checked locally for a live, non-disposed object from the same App session and
epoch, and are additionally classified by handle kind before any native call
(normal widget arguments reject `Window`, `TreeItem` and `MediaPlayer`; audited
`tree_item`/`window`/`media_player` parameters accept those kinds). Wrapper validity checks (`M.check`) are local session/epoch/disposed checks;
explicit `:is_valid()` still performs a read-only native query and retires the
wrapper when it notices native destruction. Native-only destruction is
reconciled by typed subtree pruning hooks or by the periodic `App:step`
fallback sweep (every 60 steps, not on every frame), not by a blanket per-call
native sweep. Compiled class getter/setter/method
closures are indexed at build time, so normal property/method access does not
normalise keys with `gsub` on every lookup. `TreeItem` objects expose `id`, `text`, `is_valid()` and
`destroy()`. `MediaPlayer` objects expose `id`, `source`, `state`, `position`,
`duration`, `video_size`, `has_audio`, `error`, `volume`, `muted`, `loop`,
`rate`, `frame_count`, transport methods (`play`, `pause`, `stop`, `seek`,
`close`, `load_file`, `load_url`), `is_valid()` and `destroy()`. A `VideoView`'s
internal player is owned by the view: its `destroy()` is refused and the view
destruction (or a window/content destroy that removes the view) immediately
invalidates and prunes the player wrapper. The media-event callback
(`Rmedia_player_set_event_callback`) remains raw-only with the other
render/worker callbacks; `Rsound_play` also stays in `raven.raw`. `Label` exposes
`code_copy` for the Markdown fenced-code copy button.

A few new C entry points intentionally remain raw-only in `raven.raw`:
`Rwindow_get_count`/`Rwindow_get_at` (the global 0-based window list; `App`
owns wrappers rather than a numeric window table), `Rnode_graph_get_group_rect`
(`float*` out parameters), and `Rtree_table_get_node_icon` (returns a texture
`Rid`; LuaJIT has no texture wrapper). `tests/new_api_test.lua` exercises these
raw calls; object-model equivalents can be added if applications need them.

The hand-written class specs are in `raven/classes.lua`; the generator emits
`raven/generated_classes.lua` for the remaining widgets that have a C API.
`raven.app` merges the two tables when an App starts and rejects a class name
defined in both (the generated class names are checked against the
`HANDWRITTEN` set in `tools/bindgen/gen_luajit_classes.py`). The cached
hand-written specs table is never mutated; the merged table is built once and
shared by Apps. Generated classes are built lazily on first use and inherit
from `Widget`; unknown widget types still fall back to `Widget`. `MediaPlayer`
is a standalone hand-written class (no `Widget` base), created by
`App:media_player()` or obtained from `VideoView.player`; the media-event
callback (`Rmedia_player_set_event_callback`) and `Rsound_play` stay in
`raven.raw`.

## Values and validation

The object layer validates generated methods, properties and events before
calling Raven:

- **Strings** require a Lua string. Property setters accept an explicit `nil`
  to clear a nullable text property (`label.tooltip = nil`, label text, ...);
  method arguments do not accept `nil`. The runtime never converts arbitrary
  values with `tostring`.
- **Numbers** require a finite numeric value: a Lua number, or a numeric
  cdata returned by FFI (for example 64-bit/`size_t` results such as
  `MapView.cache_usage`), converted with `tonumber`. Strings, tables, booleans,
  non-numeric cdata/pointers, NaN and infinity are rejected. Integer-only kinds
  (`int`, indices, ids) also require an integral value. Native results and event
  arguments are validated the same way: non-finite numbers, fractional
  integers and invalid conversions raise clear errors (inside callbacks they
  are caught and reported through `app:on_error`).
- **Booleans** accept `true`/`false` and the C-style `1`/`0`/`nil`; the value
  is converted with `(value == true or value == 1) -> 1`, everything else
  accepted (`false`, `nil`, `0`) -> `0`. Strings, tables and other numbers are
  rejected. Boolean getters and event arguments return real Lua booleans
  (`true`/`false`, never `0`/`1`); audited callback boolean parameters are
  listed in `CALLBACK_BOOL_PARAMS` in
  `tools/bindgen/gen_luajit_classes.py`. Setter and getter agree for every
  generated boolean property (`Carousel.loop`, `Table.column_sortable`,
  `Plot.axis_auto_fit`, `TileView.set_section_folded`/`is_section_folded`,
  etc.).
- **Enums** accept an enum name/alias string (case and `-`/`_` normalized) or
  a finite integer numeric value; cdata values and other types are rejected by
  setters/methods. Getters and event arguments return the canonical short
  string name from native integer enum values. Unknown names list the accepted
  aliases; non-finite/fractional numbers and out-of-range native enum values
  are rejected.
- **Indices** require a positive integer (`>= 1`, finite, integral); see
  [Indexing convention](#indexing-convention). **Ids** are positive integer
  identifiers (Timeline, NodeGraph nodes/links/pins/groups, TreeTable nodes,
  BlockEditor and MapView) passed through unchanged.
- **Widget handles** require a live wrapper table from the same App session and
  epoch or a raw numeric handle id; other tables/primitives are rejected.
  Normal `widget` arguments reject `Window` and `TreeItem` wrappers, audited
  `tree_item` arguments accept `TreeItem` wrappers (TreeView item operations),
  and the audited `window` argument (`Menu.open`) accepts `Window` wrappers.
  `window.content` accepts `nil` or a live widget wrapper of the same App
  session/epoch and rejects `Window` and `TreeItem` objects with a clear error
  before any native call.

Generated **methods** validate the exact argument count (`select("#", ...)`)
and all argument types before the wrapper/session/UI-thread check and before
any native call. Missing, extra, or wrong-typed arguments raise an error naming
the class, method, expected count/type and actual value, instead of passing
`nil`/wrong values to FFI. Generated **property setters** likewise require
exactly one argument and validate/convert it before `M.check`; getters
(including special getters such as `Combo.items`, `List.selected`,
`Window.content` and `Widget.id`) reject unexpected arguments and reject
unknown/missing property kinds at build time.
The few hand-written specials (`window.content`, size/position/padding/range,
Combo/List helpers) keep their own explicit validation and error messages
instead of passing through `convert_to`; the window content setter validates
the receiver/session first, then accepts `nil` or a live widget of the same App
session that is not a `Window` or `TreeItem`.

Generated property/method/event specs never contain `"any"` kinds. Build-time
validation rejects unknown kinds, invalid event return descriptors (legacy
`allow_close` is rejected; only `nil`, `close`, `accept`, `color`, `string`
and `widget` are accepted), malformed/duplicate `color_outputs` names and
`color_outputs` on non-color events, and a property with a generic
getter/setter must declare a valid kind. Out-parameter property getters declare
explicit `out_kinds` (finite integer/`index`/number conversions per field);
TextEditor `cursor` and `selection` fields and RichTextEditor paragraph/offset
selection fields are converted to 1-based values, and `selection.selected`
(TextEditor and DatePicker `selection`/`selection_instants`) reflects the C
`R_FALSE`/absence result instead of indistinguishable zeros.

## Indexing convention

The object API uses **1-based** indices for dense user-facing lists (rows,
columns, items, tracks, slices, series, lines, pages, tabs, selections,
segments, cells, markers, frames, matches, cursors) while `raven.raw` remains
**0-based**:

| Object call | Raw C equivalent |
| --- | --- |
| `table:get_cell(1, 2)` | `raw.Rtable_get_cell(id, 0, 1)` |
| `tree:get_item(1)` | `raw.Rtree_view_get_item(id, 0)` |
| `chart:set_slice_value(2, 5)` | `raw.Rchart_set_slice_value(id, 1, 5)` |
| `plot:set_series_color(1, ...)` | `raw.Rplot_set_series_color(id, 0, ...)` |
| `editor:set_cursor(2, 2)` | `raw.Rtext_editor_set_cursor(id, 1, 1)` |
| `rich:get_paragraph_text(1)` | `raw.Rrich_text_editor_get_paragraph_text(id, 0)` |
| `rich:set_selection(1, 1, 2, 2)` | `raw.Rrich_text_editor_set_selection(id, 0, 0, 1, 1)` |
| `tile:set_selected(1, true)` | `raw.Rtile_view_set_selected(id, 0, 1)` |
| `table:on_cell_edited(...)` receives row `1` | C callback receives `0` |

Index arguments are validated as positive integers before subtracting 1.
Index results add 1; a C result of `-1` (or any negative sentinel, such as
"none"/"no change"/invalid) becomes `nil`, and a valid raw `0` becomes `1`.
This applies to the audited metadata tables `INDEX_PARAMS`, `INDEX_RETURNS`,
`ID_PARAMS`, `ID_RETURNS`, `EVENT_INDEX_ARGS`, `EVENT_ID_ARGS`,
`OUT_INDEX_FIELDS`, `INDEX_EMPTY_COUNTS`, `TREE_ITEM_PARAMS` and
`WINDOW_PARAMS` in `tools/bindgen/gen_luajit_classes.py` (Table, TreeView,
Chart, Plot, TextEditor including `cursor`/`selection` out fields,
RichTextEditor paragraph arguments and selection paragraph/offset fields,
TileView, Timeline dense lookups, Carousel, Pagination, PdfView, TabView,
Switcher, Image frame, DiffView rows/changes, Breadcrumb, Grid, FileBrowser,
BlockEditor mouth/slot/kind indices, and the corresponding events). Index
getters for empty widgets return `nil` instead of wrapping C's default 0:
`Image.frame`, `TabView.active` and `PdfView.page` check their audited count
function first.

Timeline, NodeGraph, TreeTable, BlockEditor and MapView use opaque integer
object IDs in C (they start at `1`; `0` means none and MapView returns `-1` on
error). Generated specs still use the `"index"` kind; explicit `id_args`,
`id_return` and property `id` markers tell the runtime that these
arguments/returns are opaque 1-based IDs rather than 0-based dense offsets:
positive IDs pass through unchanged, non-positive returns become `nil`, and
`nil` is returned for `0` event arguments. Timeline track/item IDs are never
reused by C, so use the returned ID rather than assuming dense ordering;
`get_track(1)`, `get_item(1)` and `get_selected(1)` are dense 1-based lookups
that return IDs. NodeGraph group IDs come from `add_group`/`get_group_at` and
are passed unchanged to group methods and `on_group_changed`/`on_group_removed`;
`get_group(index)` is a dense 1-based lookup that returns a group ID.
TreeTable node IDs come from `add_node`/`insert_node`/`get_child`/`get_parent`
and are passed unchanged to node methods and `on_expanded`; `get_row_node(row)`
takes a dense 1-based visible row and returns a node ID, `get_node_row(node)`
returns a 1-based visible row (or `nil` when hidden/missing), and
`selected_node` returns a node ID. `get_child(node, index)` and the node-cell
column arguments are dense 1-based indices. TreeTable node arguments that C
documents with the root sentinel `0` (`add_node(0, ...)`, `insert_node(0, ...)`,
`move_node(..., 0, ...)`, `get_parent`, `get_child_count`, `get_child`,
`get_depth`, `is_node_valid`, `is_expanded`, `expand_all`, `collapse_all`,
`select_node(0)`, `refresh(0)`) remain plain `int` arguments so `0` is accepted;
concrete node operations (`remove_node`, `move_node` node, `get_node_row`,
`get_node_cell`, `set_node_cell`, `set_node_icon`, `set_node_has_children`,
`set_expanded`, `reveal_node`) require positive node IDs.

Two audited exceptions:

- DiffView line numbers (including `on_line_clicked`'s `line` and
  `add_annotation`'s line) are already documented by C as counted from 1, so
  they are left unchanged; DiffView rows and change indices are converted.
- Some C functions accept a `-1`/non-positive sentinel to mean "none" or
  "whole row" on input (for example `Rtable_sort` column `-1`,
  `Rtile_view_set_drop_highlight` `-1`, `Rtable_set_cell_text_color` column
  `-1`, `Rtext_editor_add_marker` `to_column` `-1`, `Rtimeline_set_item` track
  `0`, `Rtree_table_insert_node`/`move_node` `index` `-1` to append). The
  object API requires a positive index for these parameters; use
  `raven.raw` directly for sentinel input operations. The one documented tree
  handle exception is `TreeView:set_drop_highlight(0, ...)`: that parameter
  accepts `0` as well as `TreeItem`/raw ids because C documents `R_INVALID_ID,
  0` as removing the highlight; `TreeView.selected_item = 0` and
  `TreeView:scroll_to_item(0)` still reject `0` locally.

Combo/List handwritten specials are already 1-based (`items`, `selected`,
`item`, `remove_item`, `scroll_to_item`, `add_item`) and are not converted a
second time. Their `on_change`/`on_activate`/`on_item_color` events use the
`"index"` kind and convert C 0-based indices to 1-based.

## Object internals and unknown fields

Wrapper internals (`_id`, `_app`, `_class`, `_epoch`, `_disposed`) are stored
outside the wrapper table and are readable on a wrapper (`item._id`,
`widget._class`), but assigning any `_`-prefixed key (`_id`, `_app`, `_class`,
`_epoch`, `_disposed`, `_foo`, ...) raises an error and leaves the internals
unchanged. Internal runtime code updates state through its private state
table; ordinary public operations keep working. App internals such as
`app._callbacks` are ordinary App fields used by the lifecycle and tests.

Unknown lookups are explicit errors, not silent `nil`:

- Reading `widget.missing` raises `"<Class> has no property or method 'missing'"`.
- Writing `widget.missing = value` raises `"<Class> has no property 'missing'"`.
- Hyphenated keys are normalized to underscores for property/method lookup
  (`widget["read-only"]`), as are enum names and option tables.

## Threading contract

The LuaJIT binding is **single-state and UI-thread only**:

- Create and use the `App`, its windows, widgets and wrappers on the UI thread
  (the thread that called `raven.init`). Lua tables, FFI callbacks and the App
  registries (`_callbacks`, `_actions`, `_wrappers`, `_to_free`) are not
  thread-safe.
- All object-model callbacks (actions, frame, window/widget events, error
  handler) run on the UI thread. Callbacks are released through a queue and are
  never freed while a callback in the current coroutine is still on the C
  stack, including when a handler rebinds its own event and calls `step`/`run`
  or `shutdown`.
- Registration/unbinding boundaries (`App:on`, `App:off`, `App:on_frame`,
  widget/window `on_*` setters), live widget/window/tree-item `destroy`,
  `App:window`/`App:window_file` and `App:shutdown` validate that Raven is
  initialized and running on the UI thread. Calling them off the UI thread or on an uninitialized/closed session
  raises a Lua error; a refused shutdown leaves the native state and managed
  registries intact. One exception is `App:on_frame(nil)` on a closed App
  that is not pending shutdown, which clears and releases the frame binding and
  returns the App without a session/UI-thread check. `App:shutdown()` on an
  already-closed App is also an idempotent safe boundary rather than a
  closed-session error: it returns the App without validation, finishing a
  pending shutdown if called outside a callback (which may still complete or
  refuse with `App:shutdown: Raven refused to shut down`) and otherwise
  draining queued callbacks.
- `App:shutdown` called inside a callback enters a pending state: `_closed` and
  `_pending_shutdown` are true, but native shutdown is deferred until the
  callback unwinds and a safe boundary (`App:step`, `App:run`, or an
  outside-callback `App:shutdown`) calls `Rshutdown()`. While pending, native
  state, registries, wrappers, frame/action bindings and callbacks are retained
  and no callback is freed; native-held callbacks that fire in that window are
  early no-ops (default/refusal result). A pending nested `step`/`shutdown`
  inside a callback does nothing. After `Rshutdown()` succeeds, registries are
  cleared and queued callbacks are freed; if Raven refuses (`Ris_initialized()`
  is still non-zero), the App returns to the open state with all bindings and
  wrappers intact and raises `App:shutdown: Raven refused to shut down`.
- Cross-thread work must go through Raven's raw thread-safe entry points
  (`Rtask_post`, `Rtask_run_async`, `Rparallel_for`, `Rmap_view_set_tile*`,
  etc.) and touch Lua/App objects only after marshalling back to the UI thread.

## Errors and callback failures

- Programmer errors are Lua errors: script-side argument validation runs before
  wrapper/session/UI-thread checks (a blank/non-string action name, wrong
  signature type, wrong or missing handler type, wrong `on_*` handler type,
  wrong `App:window`/`window_file` argument type, and generated method argument
  counts/types and property setter values). Event setters validate the handler
  type before wrapper/session/UI-thread checks, so a wrong handler type is
  reported even for a stale or disposed wrapper. Generated methods and generic
  property setters validate argument count and converted types first too, so a
  stale wrapper with a wrong value reports the type/arity error; specials such
  as `window.content` keep their documented receiver-first validation. Those
  argument checks are local and do not call Raven. The wrapper/session/UI-thread
  guards run next and may perform read-only native queries (`Ris_initialized`,
  `Ris_ui_thread`, `Rwidget_is_valid`, `Rwindow_is_valid`); these guards do not
  clear Raven's last-error slot.
  `App:on("x", signature, handler)` does not validate the signature syntax
  locally: after the session/UI-thread check,
  `Raction_bind_with_parameters` validates it, and on refusal the wrapper
  reads and consumes the native error to raise the Lua error (leaving the
  previous binding intact).
- `App:on(action)` / `App:on(action, nil)` unbind an action. Passing a
  signature with a nil or non-function handler (`App:on(action, signature,
  nil)`) is an error, not an unbind; `App:on(action, handler)` is the
  convenience binder, and `App:on(action, signature, handler)` shares the same
  registry so either form replaces/removes the other.
- `App:window(xml)` and `App:window_file(path)` validate their string argument
  first, then assert UI-thread/initialized state before native creation.
- `window.content = value` first checks the receiver window wrapper and session
  (including a read-only native validity query), then accepts `nil` (clear) or a
  widget wrapper from the current App session/epoch that is neither disposed nor
  a `Window`. Primitives, foreign/stale/destroyed wrappers and non-widget
  classes are rejected before native content mutation (same-session widget
  candidates also get a read-only `Rwidget_is_valid` check) and preserve the
  last-error slot.
  The old subtree is pruned only after `Rwindow_set_content` and a read-back
  shows the requested widget is now the content; a refused or no-op native
  replacement leaves the old tree, its wrappers/callbacks and the error slot
  untouched.
- `App:last_error()` reads and clears Raven's single destructive
  process-global error slot. Call it immediately after a failed native call,
  before any other native call; it is not per-thread and not a stack. Unknown
  values returned by C are `RVN_ERROR_UNKNOWN` / `RVN_SEVERITY_UNKNOWN`, and
  the raw bindings `Rerror_to_string` / `Rseverity_to_string` return those
  strings for values newer than the headers.
- Callback exceptions are caught with `xpcall(..., debug.traceback)`, reported
  once through `app:on_error` (or standard error) with the full traceback, and
  never unwind into C frames. All argument conversion, `app:wrap`, handler
  invocation, return marshalling/output writing, buffer management and error
  reporting run inside the protected callback region with `leave_callback`
  last, so an error handler that rebinds the same event and calls `step` cannot
  free the active callback early; a failing error handler is reported to
  `stderr` and the callback depth stays balanced.
- Event return values use explicit per-callback descriptors (there is no
  blanket rule for int-returning callbacks):
  - **`close`** (`Window.on_close`, `TabView.on_close`, `DockArea.on_close`) and
    **`accept`** (`NodeGraph.on_connect`, `Table.on_cell_edited`): only an
    explicit `true` returns `1` (allow close / accept); `false`, `nil`, other
    values and handler failure return `0` and report failures once.
  - **`color`** (`Table.on_cell_color`, `ListView.on_item_color`): the handler
    receives the non-output arguments (plus the sender widget) and returns a
    color table `{ r = ..., g = ..., b = ..., a = ... }` or positional
    `{ r, g, b, a }` in 0..1. The runtime writes the `float*` output pointers
    and returns `1`; `nil`, `false` or no value writes nothing and returns `0`.
    An invalid color table or handler failure reports the error, writes
    nothing and returns `0`. Event specs never expose `"any"` output args.
  - **`string`** (`TextEditor.on_hover`, `TileView.on_drag_data`): the handler
    returns a Lua string or `nil`. A NUL-terminated UTF-8 C buffer is kept per
    binding, valid until the next callback call and released on replacement,
    unbind, dispose or shutdown. `nil` returns `NULL`.
- Event arguments are converted like properties: enums become their string
  alias (`values.enum_name`), child `Rid` arguments become wrapped widgets
  (invalid ids become `nil`), index arguments become 1-based (`-1` becomes
  `nil`), opaque ID arguments are 1-based IDs (`0` becomes `nil`), booleans
  become real Lua booleans, numbers must be finite and integer kinds integral,
  and the sender widget is the first handler argument. Generated methods
  returning raw `Rid` handles wrap them through `App:wrap` too (tree items wrap
  as `TreeItem`; invalid ids become `nil`). Conversion failures in the
  trampoline are caught by the callback `xpcall`, reported through
  `app:on_error` (or stderr), return the descriptor fallback (including `0` for
  color/close/accept), and never unwind into C.
- Close policy for `window:on_close` (and the other `close`/`accept`
  descriptors):

  | Handler / result | Effect |
  | --- | --- |
  | no handler installed | C default allows close (`window:close()` closes it) |
  | handler returns explicit `true` | allows close / accepts |
  | handler returns `false` | keeps open / refuses |
  | handler returns `nil` (or no value) | keeps open / refuses |
  | handler raises an error | reported once; keeps open / refuses (`0`) |

  Color events return `0` (unset) on nil/false/invalid/failure as described
  above.
- Parameterized actions: `app:on(action, signature, handler)` receives a
  context table with `sender`, `name`, `argument_count`, 1-based
  `get_number(index)` / `get_text(index)` / `get_flag(index)`,
  `return_number(value)` / `return_text(value)` / `return_flag(value)` and
  `fail(message)`. Methods may be called with `:` or `.`; using them after the
  handler returned raises locally without calling Raven. Argument index
  validation is 1-based and local: a wrong type, non-integer or non-positive
  index, or missing getter argument raises locally before any Raven call. A
  well-formed index beyond `argument_count` is passed to Raven, which reports
  it in the last-error slot and the getters yield the C default
  `0`/`""`/`false`. A handler exception logs once, calls
  `Raction_fail` with the message, and stops the script with failure; a
  failed error handler still leaves callback depth balanced and still calls
  `Raction_fail`. `app:on(action, signature, handler)` rejects an invalid
  signature with an error and leaves the previous binding intact; the raw
  layer (`raven.raw`) keeps the C 0-based indices.
- The convenience `app:on(action, handler)` binder keeps the C default
  argument behaviour and shares the action registry with the parameterized one.

## Raw-only callbacks

Callbacks that run on the render thread or a worker thread must not enter the
Lua/App object model. In particular:

- `Rviewport_set_draw_callback` runs on the render thread. The object layer
  rejects `viewport:on_draw(...)`; use `raven.raw.Rviewport_set_draw_callback`
  with a raw FFI callback that touches no Lua tables or App objects, or
  marshal work to the UI thread with `Rtask_post`.
  (`Rviewport_set_resize_callback` / `viewport:on_resize` runs on the UI thread
  and is available in the object model.)
- `Rcustom_set_paint_callback` (receives an `RPainter*`) and
  `Rcustom_set_measure_callback` (writes `float*` outputs) are raw-only:
  `custom:on_paint(...)` and `custom:on_measure(...)` raise a clear raw-only
  error; use `raven.raw` for those callbacks.
- Raw pointer/output callback arguments are never exposed as `"any"` event
  arguments. Generated specs omit properties/methods whose types cannot be
  marshalled (for example opaque pointer getters). `Chart` uses
  `hovered_index`/`fill_area` to avoid colliding with `Widget.hovered`/`fill`.
- The complete raw-only callback inventory is audited in
  `tools/bindgen/gen_luajit_classes.py`: `LUA_RAW_ONLY` (with a rationale per
  function), `LUA_HANDWRITTEN_EVENTS` and `LUA_CALLBACK_FIELDS`, and
  `callback_inventory.py` fails generation for any callback-taking API not
  explicitly typed or listed. It covers:
  - render-thread / raw-pointer callbacks: `Rviewport_set_draw_callback`,
    `Rcustom_set_paint_callback`, `Rcustom_set_measure_callback`;
  - global action/lifecycle/error callbacks: `Raction_bind`,
    `Raction_bind_with_parameters`, `Raction_set_default_handler`,
    `Rerror_set_callback`, `Rset_app_event_callback`,
    `Rset_device_reset_callback`, `Rset_frame_callback`,
    `Rnotification_set_callback`, `Rnotification_set_clicked_callback`,
    `Rnotification_set_fallback`, `Rlocale_set_changed_callback`,
    `Rscript_set_diagnostic_callback`, `Rscript_set_log_callback`,
    `Rdevice_set_restored_callback`, `Rmedia_player_set_event_callback`;
  - worker/task/timer/parallel callbacks: `Rtask_post`, `Rtask_run_async`,
    `Rparallel_for`, `Rtimer_create`;
  - virtual-data callbacks: `Rlist_view_set_virtual_items`,
    `Rtable_set_virtual_rows`, `Rtile_view_set_items`,
    `Rtile_view_set_sections`, `Rtree_table_set_icon_callback`,
    `Rtree_table_set_virtual`;
  - async device/dialog callbacks: `Rcamera_take_photo`,
    `Rpermission_request`, `Rphoto_pick`, `Rshare_show`,
    `Rfile_open_async`, `Rfile_save_async`, `Rfile_export_async`,
    `Rfile_select_folder_async`, `Rdialog_open`, `Rpopup_open`,
    `Rfile_dialog_*` modal helpers, `Rmessage_box`,
    `Rdrag_begin_external`, `Rdock_area_set_float_window`,
    `Rsystem_web_view_run_javascript`;
  - widget/window/tray/XML/accessibility callbacks not in the generated or
    handwritten class events: `Rcombo_box_set_text_changed_callback`,
    `Rlabel_set_link_callback`, `Rtray_set_clicked_callback`,
    `Rwidget_set_accessible_action`, `Rwidget_set_destroy_callback`,
    `Rwidget_set_drop_callback`, `Rwidget_set_event_callback`,
    `Rwidget_set_gesture_callback`, `Rwidget_set_pen_callback`,
    `Rwidget_set_touch_callback`, `Rwindow_set_back_callback`,
    `Rwindow_set_drop_callback`, `Rwindow_set_event_hook`,
    `Rwindow_set_keyboard_callback`, `Rxml_register_tag`,
    `Rxml_set_reload_callback`.
  - Raw structure function-pointer fields (`RAllocator`, callback fields of
    `RHostPlatformDesc`) are raw-only; see `LUA_CALLBACK_FIELDS`.

## PUMPS manifest

LuaJIT cannot safely run a Lua callback from a C function that compiled code
called ("PANIC: bad callback"). `tools/bindgen/luajit_pumps.py` is the checked-in
manifest of the public C entry points known to invoke a Lua callback, with a
rationale per symbol. `CALLBACK_PUMPS` covers every callback-taking C function
(validated for exact equality against
`callback_inventory.callback_taking_functions`, currently 148 functions);
`INDIRECT_PUMPS` is the checked-in audited list of non-callback entry points
that synchronously dispatch or destroy their way into callbacks (frame/event
loops, `Rwait_events`, `Rinject_app_event`, all `Rhost_inject_*` host input and
`Rhost_window_set_size`, window/widget content replacement/destruction,
`Rwidget_add_child`/`Rwidget_insert_child`/`Rwidget_clear_children`,
XML/document parse/build/reload including `Rxml_set_live_reload`, locale
mutators invoking `rvn_locale_refresh`, notification show/fallback paths,
fallback-toast show/hide/clear reporting, drag begin/cancel drop callbacks,
`Rdock_area_close_panel`/move/hide/open/dock/float/load-layout,
`Rnode_graph_set_node_content`/remove/clear, `Rtab_view_show_tab`,
`Rtext_editor_insert_text`/replace/replace_all/undo/redo,
`Rfile_browser_set_directory`/select, `Rmap_view_animate_to`,
`Rtable_end_edit`/edit_cell, script/test helpers, modal dialogs, task/timer
helpers, state restore/save, popup/expander/island closing, tree/table
selection/sort, text-editor completion close, platform window state/focus and
notch dispatch, and transitive source-audit candidates, etc.); `PUMPS` is their
union. `gen_luajit.validate_pumps` fails generation if a manifest symbol is
missing from the parsed headers, has no rationale, if `CALLBACK_PUMPS` differs
from the callback inventory (missing or extra non-callback entries), if
`CALLBACK_PUMPS` and `INDIRECT_PUMPS` overlap, or if `PUMPS` omits/duplicates an
entry from either manifest. `tools/bindgen/test_luajit.py` additionally audits
Raven's C sources transitively (function call graph to direct callback-field
invocations, widget class hooks, platform event dispatch and explicit modal/
layout/paint triggers) and requires every derived public entry point to be in
`PUMPS`; the process-global raw-only `RerrorCallback` is the one documented
audit exclusion. The static audit strips comments, strings and full
preprocessor directive continuations, requires every public API function to
have a parsed body, and follows callback/event/handler field invocations
(including `selection_changed`, `accepted`, `cancelled`, `finished` and
`event_hook`). It is deliberately conservative: it ignores guards such as
`notify` and literal arguments such as `R_FALSE`, so it over-approximates.
Public functions that the audit flags only through such a guarded/internal
path are listed with a source rationale in
`test_luajit.py::SOURCE_AUDIT_FALSE_POSITIVES` and are not put in `PUMPS`
(notably hot raw setters that pass `R_FALSE` to a notify-gated helper). The
test also walks a guard-aware popup-close call graph and rejects any false
positive that reaches a popup-close sink or a pumped popup-closing entry point
without crossing a documented callback/subtree guard (regression cases:
`Rtext_editor_set_zoom` and `Rfile_browser_set_filters` are pumped instead).
Most manifest rationales describe callbacks that can actually be reached; a
few entries are kept conservatively where the static audit flags a
platform/internal path even though the current C implementation has no Lua
callback there (`Rhost_set_system_dark`, `Rwindow_set_inspector`), and their
rationales say so. The static audit still cannot prove arbitrary indirect
calls through arbitrary callbacks; new public callback-invoking paths must
still be added with a rationale. (`Rerror_set_callback` is itself
callback-taking; any API that reports an error may invoke an installed error
callback.) In `raven/raw.lua` each manifest symbol is wrapped in a `jit.off`
Lua pump, and
load time verifies that the loaded library exports every pumped symbol before
returning the module; a missing or older `libraven` fails with a message naming
the symbol and suggesting a matching build / `RAVEN_LIBRARY`.

## Ownership and cleanup

Wrapper objects and the App state table do not install `__gc` finalizers.
Cleanup is explicit and deterministic:

- Call `widget:destroy()` and `window:close()` / `window:destroy()`; destroyed
  callback registries and wrapper caches are pruned (including implicit content
  replacement and window close paths). Object-model methods, property setters
  and special methods that synchronously close popups snapshot the affected
  window popup subtrees first: `Menu:open`, `DatePicker.open`/`ComboBox.open`,
  `Widget.visibility`/`rect`, `Expander.expanded`, `Island.expanded`/`expand_for`,
  `TabView.active`/`add_tab`/`show_tab`, `Switcher.index`,
  `Carousel:set_page/next/prev`, `DockArea` panel/state methods,
  `Window:show/hide/focus/maximize/minimize/restore`/`size`, text-editor,
  table, dock, node-graph, file-browser and other popup-closing entry points.
  In `test_luajit.py`, the checked-in `POPUP_SNAPSHOT_FUNCTIONS` table in
  `runtime.lua` is audited against Raven's C call graph: reachable object-model
  closers must be covered, specials using raw calls must use the shared
  snapshot path, and table entries must have a live object-API hook (dead
  entries fail the audit). Internal popup widgets that are not widget children
  (date calendar, combo list, color panel, completion list) are remembered
  when observed as window popups (or wrapped) so destroying their owner also
  prunes closed internal popup wrappers; remembered ids are pruned when stale
  and cleared on window destroy and app shutdown. Popup snapshots prune only
  handles confirmed invalid afterwards, so live app-owned popups keep their
  wrappers and callbacks.
- Raw-only popup closers not exposed through a typed hook (for example
  `Rdialog_close`, `Rpopup_close`, `Rwidget_remove_child`, `Rwidget_add_child`,
  `Rwindow_set_island`, `Rwindow_set_picture_in_picture`,
  `Rwindow_clear_focus`, `Rset_ui_scale`) have no typed cleanup hook; their
  stale wrappers are reconciled by the periodic `App:step` fallback sweep
  (every 60 steps). This list is illustrative, not exhaustive.
- Owned-window pruning follows cached window wrappers: `Rwindow_set_owner` is
  raw-only, so an owned window whose wrapper was never created or was garbage
  collected is not discovered by the owner's typed subtree prune. Its stale
  wrappers/callbacks are reconciled by the periodic `App:step` fallback sweep
  (every 60 steps), not immediately.
- Call `app:shutdown()`, or `app:run()` (which shuts down before returning).
  `app:run()` returns the exit code captured before native `Rshutdown()`, so a
  deferred shutdown inside a frame/action/event callback still reports the
  quit code correctly.
- `app._to_free` callbacks are drained at safe points (`App:step` /
  `App:shutdown`) once no callback is active and no shutdown is pending; see
  `tests/lifecycle_test.lua`, `tests/phase2_test.lua` and
  `tests/phase3_test.lua`.

## Tests

```sh
cd bindings/luajit
RAVEN_LIBRARY=/path/to/libraven.so luajit tests/run.lua
RAVEN_LIBRARY=/path/to/libraven.so luajit example.lua --test
```

`tests/generated_classes_test.lua` plus `tools/bindgen/test_*.py` are smoke
coverage for generated classes, event registration/cleanup and the generator;
`example.lua --test` is also run by `scripts/test-all.sh --suite luajit`.
`tests/phase4_runtime_test.lua` covers runtime method/property/special-getter
validation, strict native value/event conversion, boolean agreement and
callback boolean metadata, handle kind validation (widget/TreeItem/Window),
1-based index/ID conversions and audited out fields (`TextEditor.cursor`/
`selection`) across generated classes and events (plus raw 0-based checks),
empty-widget index guards, event descriptor build validation, event conversion
failures inside callback handling, and protected internals/unknown lookups.
`tests/phase4_test.lua` covers return descriptors, color validation, event
marshalling, string-buffer lifetime/destroy/shutdown and class-merge behavior.
`tests/generated_classes_test.lua` covers every generated/handwritten class,
widget-type uniqueness and event registration. `tools/bindgen/test_*.py` cover
generator metadata, inventory, full PUMPS manifest callbacks/indirect invokers
and raw library loading.
