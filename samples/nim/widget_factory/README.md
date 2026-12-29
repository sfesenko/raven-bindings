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
scripts/samples.sh nim widget_factory              # shared app, linked against libraven.so
scripts/samples.sh nim widget_factory --run        # build and start it
scripts/samples.sh nim widget_factory --test       # build and run the headless test
scripts/samples.sh nim widget_factory --static     # static app with libraven.a
scripts/samples.sh nim widget_factory --debug      # debug build (release by default)
```

Run from the repository root. The runner uses the sibling `Raven` checkout and its `build-shared/` (shared)
or `build/` (static) folder. Override with `RAVEN_DIR` / `RAVEN_LIB_DIR`.
