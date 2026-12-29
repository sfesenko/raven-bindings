# Raven widget factory (LuaJIT)

A widget factory using `ui.xml`, with pages 1–3 plus the docking page.

## Run

```sh
scripts/samples.sh luajit widget_factory --test     # headless test
scripts/samples.sh luajit widget_factory            # open the window
```

Run from the repository root. The runner uses `RAVEN_DIR` (default: the sibling
`Raven` checkout) and `RAVEN_LIBRARY` (default: `Raven/build-shared/libraven.so`).
LuaJIT’s FFI loads the shared library; there is no static mode.

## What it does

- Page 1: tree view, palette, record/lock, form, table, color preview.
- Page 2: zoom, language tree, row widgets, Markdown editor with preview,
  calendar, icon grid, split panes.
- Page 3: entries, combos, toggles, checks/radios/switches, progress, sliders,
  text styles, avatar and table.
- Docking: `DockArea` with draggable panels.

All interactions update the status line and raise a toast.
