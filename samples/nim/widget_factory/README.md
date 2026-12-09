# Raven widget factory (Nim)

A GTK-style widget factory built in Nim on Raven, with three demo pages and a
docking page:

- **Page 1** — tree view, palette, toolbar, form, tabs, table, SVG picture and
  a color picker.
- **Page 2** — zoom, row widgets, menu, toolbar, Markdown editor with preview,
  calendar, icon grid and split panes.
- **Page 3** — entries, combos, checks, radios, switches, progress, sliders,
  text styles, avatar and table.
- **Docking** — a `DockArea` with draggable panels.

Every page uses splitters; controls update the status line and raise a toast.

## Build and run

```sh
cd samples/nim/widget_factory
./build.sh              # shared app, linked against libraven.so
./build.sh --run        # build and start it
./build.sh --test       # build and run the headless test
./build.sh --static     # static app with libraven.a
./build.sh --debug      # debug build (release by default)
```

`build.sh` uses the sibling `Raven` checkout and its `build-shared/` (shared)
or `build/` (static) folder. Override with `RAVEN_DIR` / `RAVEN_LIB_DIR`.
