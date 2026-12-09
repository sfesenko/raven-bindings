# Raven widget factory (LuaJIT)

The Nim widget-factory sample ported to LuaJIT. Same `ui.xml`, same layout and
wiring: pages 1–3 plus the docking page.

## Run

```sh
cd /home/sfesenko/build/lua/imgui/RavenSamples/luajit/widget_factory
./run.sh --test     # headless test
./run.sh            # open the window
```

`run.sh` uses `RAVEN_DIR` (default: the sibling `Raven` checkout) and
`RAVEN_LIBRARY` (default: `Raven/build-shared/libraven.so`). LuaJIT’s FFI loads
the shared library; there is no static mode.

## What it does

- Page 1: tree view, palette, record/lock, form, table, color preview.
- Page 2: zoom, language tree, row widgets, Markdown editor with preview,
  calendar, icon grid, split panes.
- Page 3: entries, combos, toggles, checks/radios/switches, progress, sliders,
  text styles, avatar and table.
- Docking: `DockArea` with draggable panels.

All interactions update the status line and raise a toast, as in the Nim
version.
