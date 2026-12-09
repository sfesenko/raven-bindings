# Dreamdeck (LuaJIT)

A mock multi-agent workspace in the spirit of [dreamcoder.ai](https://www.dreamcoder.ai/),
built as a Raven sample. It is **only an interface mockup**: no AI backend, no
real shell, no MCP. Everything on screen is drawn by Raven; the actions are
scripted in Lua so the sample is fun to poke at.

## Run

```sh
cd /home/sfesenko/build/lua/imgui/RavenSamples/luajit/dreamdeck
./run.sh            # open the window
./run.sh --test     # headless checks
```

`run.sh` uses `RAVEN_DIR` (default: the sibling `Raven` checkout) and
`RAVEN_LIBRARY` (default: `Raven/build-shared/libraven.so`). LuaJIT loads the
shared library through its FFI; there is no static mode.

## What to try

- **Drag the panel tabs** in the `DockArea`: panes can be moved, docked
  against another pane, stacked as tabs, floated and closed. The header chips
  (`CHAT`, `REVIEW`, `TERM`, `GRAPH`, `GOALS`, `STUDIO`) restore a hidden panel.
- **Chat**: pick a thread, type a message and press `SEND` (or `Enter`). The
  transcript grows, the token counter moves, and a scripted answer arrives a
  moment later. The two buttons under it choose "continue" or open the review.
- **Review**: the `Files` and `Diff` tabs show a real `DiffView` loaded from a
  unified patch. `ALT+P`/`ALT+N` style buttons walk the hunk; `COMMIT REVIEW`
  writes a line into the terminal.
- **Terminal**: `help`, `ls`, `cat terrain.py`, `bake`, `clear`. `bake` fills
  the progress bar and changes the `Running` badge to `done`.
- **Event graph**: a `NodeGraph` with typed pins and flowing links; clicking
  it updates the inspector line below it.
- **Objectives**: tick a box to recompute the progress; type a new objective
  and press `ADD` — the checkbox is created from Lua and added to the XML tree.
- **Agent studio**: model combo, temperature slider, switches, and a color
  picker that changes the theme accent.
- **Images**: an SVG render in its own pane, with actions that open it beside
  the review or pretend to download it.
- **Minimap**: a custom-painted widget with the running / needs-you / blocked
  traffic lights.
- **PAPER / DUSK**: flips the theme between a cream paper palette and the dusk
  desktop palette. Add `Remember="dreamdeck"` to `<Window>` in `ui.xml` if you
  also want Raven to save and restore the dock arrangement between runs.
- **Keyboard**: `Ctrl+1` … `Ctrl+6` jump to a panel, `Ctrl+T` flips the theme,
  `Ctrl+Q` quits. The shortcuts live in the menu bar, so they work whatever
  has the focus.

## Layout vs code

The two halves are interchangeable, but they are not the same layer:

- `ui.xml` builds the widget tree, sets properties and names the actions. It
  is the natural place for static layout and static text.
- `dreamdeck.lua` finds widgets by name, binds actions, creates a checkbox at
  runtime, sets a paint callback, installs timers and changes theme colors.
  It is the natural place for behaviour and for anything XML cannot express.

Raven only requires that both halves use the same public API: a widget made in
XML can be changed from code, and a widget made in code can be added to a tree
that came from XML. Save the XML while the sample runs and Raven reloads it.
