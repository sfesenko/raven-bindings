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
  widget/window `on_*` setters) and `App:shutdown` validate that Raven is
  initialized and running on the UI thread. Calling them off the UI thread or
  on an uninitialized/closed session raises a Lua error; a refused shutdown
  leaves the native state and managed registries intact.
- Cross-thread work must go through Raven's raw thread-safe entry points
  (`Rtask_post`, `Rtask_run_async`, `Rparallel_range`, `Rmap_view_set_tile*`,
  etc.) and touch Lua/App objects only after marshalling back to the UI thread.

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
- `app._to_free` callbacks are drained at safe points (`App:step` /
  `App:shutdown`) once no callback is active; see `tests/lifecycle_test.lua` and
  `tests/phase2_test.lua`.

## Tests

```sh
cd bindings/luajit
RAVEN_LIBRARY=/path/to/libraven.so luajit tests/run.lua
RAVEN_LIBRARY=/path/to/libraven.so luajit example.lua --test
```
