---
name: raven-luajit
description: Use when building or modifying a Raven GUI in LuaJIT (Lua) with the raven / raven.raw bindings (require("raven"), App, Window, widgets, properties, events, actions, XML layouts, LuaJIT FFI). Requires LuaJIT; PUC Lua cannot load the FFI layer.
---

# Raven for LuaJIT — GUI usage

Raven is a C GUI library. This binding has two layers:

- `require("raven")` — object API: `App`, `Window`, widget classes, properties, methods,
  events and actions. Use this by default. It validates arguments, converts values, protects
  callbacks and tracks handles per app session/epoch.
- `require("raven.raw")` — generated FFI over the C API exactly (raw `Rid`s, C structs, 0-based
  indices). Use it only for APIs the object layer does not expose.

LuaJIT (>= 2.1) is required; PUC Lua has no FFI and cannot load `raven.raw`.

## Setup and library loading

- Install the rock `raven-gui` (modules `raven`, `raven.raw`, `raven.app`, ...), or make the
  binding checkout available on `LUA_PATH`:
  `LUA_PATH="/path/to/raven-bindings/bindings/luajit/?.lua;;"`.
- Native library resolution: a non-empty `RAVEN_LIBRARY` path, else the first found among
  `raven`, `libraven.so`, `libraven.so.0`, `libraven.dylib`, `raven.dll`, `libraven.dll`.
  A load failure lists every candidate tried and the underlying error.
- At load time `Rget_version()` is compared with the version the binding was generated for;
  a mismatch raises an ABI error with `RAVEN_LIBRARY` guidance before any wrapper exists.
  Always load a `libraven` built for the matching headers.
- Quick sanity check: `luajit -e 'local r = require("raven"); print(r.version)'`.

## Minimal application

```lua
local raven = require("raven")

local XML = [[
<Window Title="Counter" Width="360" Height="200">
  <VBox Spacing="8" Slot.Padding="16">
    <Label Name="count" Text="0" TextSize="24"/>
    <Button Name="increment" Text="+1" OnClicked="increment" Style="Primary"/>
    <Button Text="Quit" OnClicked="quit"/>
  </VBox>
</Window>]]

local app = raven.init({ app_name = "counter", backend = "default" })
local window = app:window(XML)
local countLabel = assert(window:find("count"))
local count = 0

app:on("increment", function(sender)
  count = count + 1
  countLabel.text = tostring(count)
end)
app:on("quit", function() app:quit(0) end)

window:show()
os.exit(app:run())
```

- `raven.init(options)` starts Raven and returns an `App`. Options: `app_name` (or `name`),
  `backend` (`"default"`, `"vulkan"`, `"null"`, `"custom"`, `"webgl"`, `"metal"`, or numeric
  `R_BACKEND_*`), `worker_threads`, `render_thread = false`, `vsync = false`,
  `validation = true`, `headless = true`, `ui_scale`. Unknown backend names raise an error.
- `app:window(xml)` builds a window from XML text; `app:window_file(path)` from a file.
  `window:show()` shows it; `window:close()` / `window:destroy()` close/destroy it.
- `app:run()` pumps frames until quit/last window closed, shuts down, and returns the exit code.
  For a custom loop use `while app:step(-1) do end`, then `app:shutdown()`.
  `app:step(timeout)` pumps one frame (timeout `0` = non-blocking; `-1` = wait).
- `app:quit(code)` stops the loop with an exit code.
- Headless tests: `raven.init({ backend = "null", headless = true })`, drive frames with
  `app:step(0)`, and simulate input with raw test helpers (`raven.raw.Rtest_click(widget.id)`,
  `raven.raw.Rtest_pump(n)`, `raven.raw.Rwindow_inject_mouse_move/button`, ...). Call
  `app:shutdown()` (or `app:run()`) to reclaim resources.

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

- `window:find("name")` returns the widget wrapper (matching `Name="..."` in XML) or `nil`.
  `widget:find("name")` searches a subtree; `widget:children()` returns an iterator
  (`for child in widget:children() do ... end`).
- `window:find` returns the most specific class (`Label`, `Button`, `Slider`, `TextInput`,
  `Checkbox`, `ComboBox`, `ListView`, `Table`, `TreeView`, `DockArea`, ...), falling back to
  `Widget`. Widget classes share base `Widget` properties: `name`, `enabled`, `visibility`
  (`"visible"`, `"hidden"`, `"collapsed"`), `tooltip`, `action`, `rect`, `desired_size`,
  `parent`, `window`, `focus()`, `destroy()`, `is_valid()`.
- Properties are fields: read/write directly (`countLabel.text = "ready"`, `slider.value = 0.5`,
  `checkbox.checked = true`, `widget.enabled = false`, `widget.visibility = "collapsed"`).
  Writing a nullable text property accepts `nil` to clear it (`label.tooltip = nil`).
- Enums accept their name/alias string (case and `-`/`_` normalized) or an integer value; getters
  and event args return the canonical short string name.
- Booleans accept `true`/`false` (and C-style `1`/`0`/`nil`) and return real Lua booleans.
  Numbers must be finite; integer kinds require integral values.
- Unknown property/method names raise an error instead of returning `nil`; assigning any
  `_`-prefixed key on a wrapper (`_id`, `_app`, ...) raises an error.
- Use `Slot.*` XML attributes for layout: `Slot.Row`, `Slot.Column`, `Slot.RowSpan`,
  `Slot.ColumnSpan`, `Slot.Fill`, `Slot.HAlign`, `Slot.VAlign`, `Slot.Padding`.
- Indexing differs by layer: object API indices are **1-based**; `raven.raw` is **0-based**
  (`table:get_cell(1, 2)` ↔ `raw.Rtable_get_cell(id, 0, 1)`; `-1` results become `nil`).
  Opaque IDs (Timeline, NodeGraph, TreeTable, BlockEditor, MapView) are positive 1-based ids.

## Events and actions

XML attributes such as `OnClicked="increment"` name an action; bind actions with `app:on`:

```lua
app:on("increment", function(sender) -- sender is the widget wrapper
  clicked = clicked + 1
end)
app:on("quit", function() app:quit(0) end)

-- parameterized action: signature text is validated by Raven
app:on("setVolume", "(value: number)", function(ctx)
  local value = ctx:get_number(1) -- indices are 1-based
  ctx:return_flag(true)
end)

app:on("increment") -- unbind (same as app:on("increment", nil)); app:off("increment") also works
```

The parameterized context has `sender`, `name`, `argument_count`, `get_number(i)`,
`get_text(i)`, `get_flag(i)`, `return_number(v)`, `return_text(v)`, `return_flag(v)`,
`fail(msg)`, and is valid only during the handler. Handler exceptions are caught, reported
through `app:on_error` (or stderr) with traceback, and never unwind into C. A failed
parameterized handler reports failure via `Raction_fail`.

Direct widget events are methods returning the widget (pass the handler, `nil` to unbind):

```lua
local button = assert(window:find("increment"))
button:on_click(function(sender) -- handler receives the sender first
  ...
end)
local winClose = window:on_close(function(sender) return true end) -- false/nil keeps open
window:on_resize(function(sender, width, height) ... end)
slider:on_change(function(sender, value) ... end)
textInput:on_change(function(sender, text) ... end)
-- other events: Checkbox/Slider/TextInput/ComboBox/ListView use on_change;
-- TextInput also has on_submit; ListView has on_activate; generated widgets
-- expose on_changed/on_clicked/on_selection_changed/... (check the class entry).
```

- Event handlers run on the UI thread. `Window:on_close` / `DockArea:on_close` / `TabView:on_close`
  allow close only when the handler returns explicit `true`; `nil`/`false`/error keeps it open.
- Raw-only callbacks that run on render/worker threads (e.g. viewport draw callback, custom
  widget paint/measure, media-event callback, timers, task/parallel callbacks) must use
  `raven.raw`, not the object model. The object model rejects those events with a clear error.

## Ownership, lifecycle, threading

- No wrapper and no `App` has a `__gc` finalizer. Cleanup is explicit and deterministic:
  `widget:destroy()`, `window:close()` or `window:destroy()`, `app:shutdown()` (or `app:run()`,
  which shuts down before returning).
- A `VideoView`'s player is owned by the view: `player:destroy()` is refused and destroying the
  view/window invalidates it. Standalone `app:media_player()` objects are destroyed explicitly.
- Wrappers are cached per App session/epoch. Invalid, destroyed, or stale handles wrap to `nil`
  (and methods returning a handle return `nil`); calling a method on an already disposed/stale
  wrapper fails. `widget:is_valid()` performs a read-only native validity check and retires a
  stale wrapper; `App:step` also reconciles stale wrappers every 60 steps.
- The binding is **single-state and UI-thread only**: create and use the App, windows, widgets
  and wrappers on the thread that called `raven.init`. All object-model callbacks (actions,
  frame, widget/window events, error handler) run on the UI thread. Cross-thread work must use
  raw thread-safe entry points (`Rtask_post`, `Rtask_run_async`, `Rparallel_for`, ...) and touch
  Lua/App objects only after marshalling back to the UI thread.
- Registration/unbinding (`app:on`, `app:off`, `app:on_frame`, widget/window `on_*`), `destroy`,
  `app:window`/`window_file` and `app:shutdown` validate session + UI thread; calling them off
  the UI thread or on a closed/uninitialized session raises a Lua error. `app:shutdown()` inside
  a callback is deferred until the callback unwinds; calling it again on a closed App is safe.

## Errors

- Programmer errors are Lua errors: wrong argument types/counts, unknown properties, wrong
  handler types, invalid signatures, stale/foreign handles, wrong-thread calls.
- `app:last_error()` reads and clears Raven's single process-global error slot; call it
  immediately after a failed native call before any other native call. It returns
  `{ code = ..., severity = ..., detail = ... }` or `nil`.
- `app:on_error(fn)` installs an error reporter called with an info table
  (`code`, `severity`, `detail`); `app:on_error(nil)` restores printing to stderr.
- Callback exceptions are caught with `xpcall`, reported once through `app:on_error` (or
  stderr) with a traceback, and return the callback's failure value (for close/accept, refusal).

## Raw fallback

```lua
local raw = require("raven.raw") -- the generated FFI layer; also re-exported as raven.raw
raw.Rdraw_frame()
local ok = raw.Rwindow_is_valid(window.id)
```

- Raw names are the C names (`Rinit`, `Rwindow_create`, `Rwidget_find`, ...); handles are raw
  `Rid` values and indices are 0-based. Raw structs and signatures match the matching
  `libraven` build.
- Prefer object wrappers even when calling a raw-only API: `app:wrap(raw_id)` converts a handle
  to its class object, and wrapper `.id` gives back the numeric handle.
- `raven.raw` is also reachable as fields on `require("raven")` (`raven.Rdraw_frame`, ...),
  and `raven.version` holds the loaded `libraven` version (`Rget_version()`), which must match
  the binding's generated version.

## Looking up the exact API without scanning source

- Object classes map C names to `Class.method` / properties: `Rlabel_set_text` → `label.text`,
  `Rbutton_set_text` → `button.text`, `Rwidget_set_enabled` → `widget.enabled`,
  `Rtable_get_cell` → `table:get_cell(row, col)` (1-based). Raw C names stay in `raven.raw`.
- Widget classes are declared in `raven/classes.lua` and `raven/generated_classes.lua` inside the
  installed module directory (in a checkout: `bindings/luajit/raven/`). Each entry lists
  properties, methods, argument kinds and event methods — read the class entry instead of
  guessing, or use the C header doc comment for the raw function.
- `examples` from the checkout (`bindings/luajit/example.lua`, `samples/luajit/calc`) show the
  minimal `raven.init` → `app:window` → `app:on` → `app:run` pattern.
