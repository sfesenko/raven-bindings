# Raven for LuaJIT

`raven.lua` is the object API (App, Window, Widgets, properties, events and
actions) built on the generated FFI in `raven.raw`. The shared library is
loaded from `RAVEN_LIBRARY` or from the system library path.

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
  widget/window `on_*` setters), `App:window`/`App:window_file` and
  `App:shutdown` validate that Raven is initialized and running on the UI
  thread. Calling them off the UI thread or on an uninitialized/closed session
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
  (`Rtask_post`, `Rtask_run_async`, `Rparallel_range`, `Rmap_view_set_tile*`,
  etc.) and touch Lua/App objects only after marshalling back to the UI thread.

## Errors and callback failures

- Programmer errors are Lua errors: script-side argument validation runs before
  wrapper/session/UI-thread checks (a blank/non-string action name, wrong
  signature type, wrong or missing handler type, wrong `on_*` handler type,
  wrong `App:window`/`window_file` argument type). Event setters validate the
  handler type before wrapper/session/UI-thread checks, so a wrong handler type
  is reported even for a stale or disposed wrapper. Those argument checks are
  local and do not call Raven. The wrapper/session/UI-thread guards run next and
  may perform read-only native queries (`Ris_initialized`, `Ris_ui_thread`,
  `Rwidget_is_valid`, `Rwindow_is_valid`), so a stale/closed wrapper reports
  that it is gone before a property setter's value is validated; these guards
  do not clear Raven's last-error slot.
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
  never unwind into C frames. All handler/reporting/error-handler work and
  `Raction_fail` calls run inside the entered-callback region with
  `leave_callback` last, so an error handler that rebinds the same action and
  calls `step` cannot free the active callback early; a failing error handler
  is reported to `stderr` and the callback depth stays balanced. Event handlers
  do not consume/refuse: an `int`-returning event callback returns `0` on
  failure and accepts/closes only on explicit `true`.
- Close policy for `window:on_close` (and other int-returning event callbacks
  with the same explicit-true protocol):

  | Handler / result | Effect |
  | --- | --- |
  | no handler installed | C default allows close (`window:close()` closes it) |
  | handler returns explicit `true` | allows close |
  | handler returns `false` | keeps the window open |
  | handler returns `nil` (or no value) | keeps the window open |
  | handler raises an error | reported once; keeps the window open (`0`) |

  Color/edited/connect events use the same explicit-true protocol (failure and
  non-`true` use the C default `0`).
- Parameterized actions: `app:on(action, signature, handler)` receives a
  context table with `sender`, `name`, `argument_count`, 1-based
  `get_number(index)` / `get_text(index)` / `get_flag(index)`,
  `return_number(value)` / `return_text(value)` / `return_flag(value)` and
  `fail(message)`. Methods may be called with `:` or `.`; using them after the
  handler returned raises locally without calling Raven. Argument index
  validation is 1-based and local; a wrong type/out-of-range index or missing
  argument is reported by Raven, sets the last-error slot, and the getters
  yield the C default `0`/`""`/`false`. A handler exception logs once, calls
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
- Backend/Vulkan queue-lock callbacks, worker job/parallel callbacks, task
  callbacks and error callbacks that may fire from render/worker threads are
  raw-only for the same reason.

## Ownership and cleanup

Wrapper objects and the App state table do not install `__gc` finalizers.
Cleanup is explicit and deterministic:

- Call `widget:destroy()` and `window:close()` / `window:destroy()`; destroyed
  callback registries and wrapper caches are pruned (including implicit content
  replacement and window close paths).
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
