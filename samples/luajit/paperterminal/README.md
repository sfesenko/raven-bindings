# Paperterminal

A DreamCoder-style "paper terminal" desktop in Raven and LuaJIT — an interface
mockup, not an agent. It follows the look of [`_ui-toolkit`](../../../_ui-toolkit):
a dusk desktop with a moon, three cream paper windows with colored titlebars,
and a bottom taskbar.

![desktop](docs/desktop.svg)

## Run

```bash
cd RavenSamples/luajit/paperterminal
./run.sh           # open the window
./run.sh --test    # headless checks
```

`run.sh` uses `../../../Raven/build-shared/libraven.so`; set `RAVEN_DIR` or
`RAVEN_LIBRARY` to override. The window opens at 1440×810 (minimum 1100×640).

## What's in it

- **Dusk desktop**: a vertical gradient, deterministic stars, a warm moon glow
  and a horizon line, painted in Lua by a `Custom` widget.
- **Three framed windows**: Chat (sunset titlebar), Review (gold) and Terminal
  (slate). Each titlebar is painted with a gradient, stipple, `{name} / {doc}`
  title and the Tk version's two square buttons: `×` closes/hides the window,
  `□` fills the desktop above the taskbar and hides the other two frames, so
  the maximized pane is genuinely on top; clicking `□` again restores all of
  them. Drag a titlebar to move its window (a maximized window stays put);
  Escape hides the last active window, and the matching taskbar chip brings it
  back. There is no separate minimize button — hiding and taskbar restore are
  the Tk behavior.
- **Six panes** in those three windows: `CHAT / GOALS / STUDIO` are tabs in the
  chat window, `Files (2) / Review` in the review window, and `TERM / GRAPH` in
  the terminal window. The GRAPH pane is a real `NodeGraph` showing
  Prompt → Agent → `./bake.sh` → Result.
- **Chat**: a Markdown transcript with the ridge table, a lavender completion
  choice box, `SEND` with rotating scripted replies, a thinking state and a
  token counter.
- **Review**: a real `DiffView` of the `terrain.py` octaves 4 → 3 hunk,
  `ALT+P`/`ALT+N` hunk buttons, a commit button that writes a green line to
  the terminal.
- **Terminal**: scripted `help`, `ls`, `cat terrain.py`, `bake`, `./bake.sh`,
  `clear`; progress rows, a badge and a summary line.
- **Objectives / studio**: checkboxes with a live progress bar, plus a model
  combo, temperature slider, switches and a color picker that changes the
  accent.
- **Taskbar**: mode chips, a painted moon and progress segments, an `E` key
  chip and a live clock.
- **Keys like the Tk version**: press `Return` in the chat or terminal input to
  send the line (the transcript auto-scrolls), `Ctrl+Return` commits the review,
  `Alt+1` continues, `Alt+R` opens the diff, `Alt+P`/`Alt+N` scroll hunks, and
  `Alt+E` focuses the terminal prompt.
- **Palette**: cream paper, ink type, purple borders, gold/sunset/slate
  titlebars, lavender selections and dark status strips. Tab, inline-code and
  pressed-button colors are themed explicitly, so no default near-black boxes
  leak through.

## Files

```
ui.xml            desktop Canvas, three frames, taskbar, static content
paperterminal.lua palette, desktop/titlebar/taskbar paint, scripted behavior
selftest.lua      headless checks
run.sh            runner
docs/superpowers/specs/2026-12-02-paperterminal-design.md
docs/desktop.svg  layout sketch
```

## Notes

- The terminal is simulated; there is no shell, PTY, AI backend or network.
- Desktop art is procedural — no site images are used.
- `dreamdeck/` remains the docking-workstation sample; this sample keeps the
  same widget behaviors but arranges them as floating paper windows.
