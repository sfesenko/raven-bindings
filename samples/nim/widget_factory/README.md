# Raven widget factory (Nim)

A GTK-style widget factory built in Nim on Raven. It mirrors the three-page
feel of GTK's demo and wires the controls to real state:

- **Page 1** — tree view, palette swatches, toolbar, identity form, tab view,
  a table of people, an SVG picture and a color picker that repaints a preview.
  Record/Lock toggle, the form updates live, tree/table selection reports the
  selected row, tabs report the active page.
- **Page 2** — zoom controls, language tree, row widgets (switch, slider, spin,
  color, checkbox), menu bar, toolbar, a live **Markdown-aware TextEditor**
  with a **Preview** toggle, calendar, icon grid and split panes. A horizontal
  splitter resizes the Markdown area against the panes below. Every change
  updates the status line and raises a toast.
- **Page 3** — entries, combos, checkboxes/radios/switches, progress bars,
  sliders, text styles, an avatar picture and a table. Entries, combos,
  choices, sliders, spins, color and tabs all report their value.
- **Docking** — a `DockArea` with draggable panels (a Raven feature GTK's
  widget factory does not have).

Every page is a horizontal `Splitter`: drag the vertical handles between the
columns to resize the panes. The inner vertical splits (Page 2) are splitters
too.

## Build and run

The easy way — shared build by default:

```sh
cd /home/sfesenko/build/lua/imgui/RavenSamples/nim/widget_factory
./build.sh              # shared app, linked against libraven.so
./build.sh --run        # build and start it
./build.sh --test       # build and run the headless test
./build.sh --static     # static app with libraven.a
./build.sh --debug      # debug build (release by default)
```

`build.sh` uses the sibling `Raven` checkout and its `build-shared/` (shared)
or `build/` (static) folder. Override with `RAVEN_DIR` / `RAVEN_LIB_DIR`.

Manual static build:

```sh
cd /home/sfesenko/build/lua/imgui/RavenSamples/nim/widget_factory
RAVEN_LIB_DIR=/home/sfesenko/build/lua/imgui/Raven/build \
  nim c --passL:-lX11 -r widget_factory.nim
```

`config.nims` finds Raven in the sibling `Raven` checkout by default; set
`RAVEN_DIR` to another checkout if needed.

Headless test (no window, no GPU):

```sh
RAVEN_LIB_DIR=/path/to/Raven/build \
  nim c --passL:-lX11 -r widget_factory.nim --test
```

`--passL:-lX11` must come before `widget_factory.nim`.
