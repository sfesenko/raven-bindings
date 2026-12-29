# Paperterminal

A DreamCoder-style "paper terminal" desktop in Raven and LuaJIT: a dusk desktop
with a moon, three cream paper windows with colored titlebars, and a bottom
taskbar. It is an interface mockup, not an agent.

![desktop](docs/desktop.svg)

## Run

```bash
scripts/samples.sh luajit paperterminal           # open the window
scripts/samples.sh luajit paperterminal --test    # headless checks
```

Run from the repository root. The runner uses
`Raven/build-shared/libraven.so`; set `RAVEN_DIR` or `RAVEN_LIBRARY` to
override. The window opens at 1440×810 (minimum 1100×640).

## What's in it

- A dusk desktop painted in Lua: gradient, stars, moon glow and horizon.
- Three draggable paper windows (Chat, Review, Terminal) with painted titlebars
  and taskbar chips; `×` hides a window and `□` maximizes it.
- Six panes: chat, goals, studio, files/review, terminal and a `NodeGraph`.
- Scripted chat, a real `DiffView`, and a terminal with `help`, `ls`,
  `cat terrain.py`, `bake`, `./bake.sh` and `clear`.
- Live objectives, studio controls, an accent color picker and a taskbar clock.
- Keyboard shortcuts for sending, committing, switching panes and moving
  through diff hunks.

## Files

```
ui.xml            desktop Canvas, three frames, taskbar, static content
paperterminal.lua palette, desktop/titlebar/taskbar paint, scripted behavior
selftest.lua      headless checks
docs/desktop.svg  layout sketch
```

## Notes

- The terminal is simulated; there is no shell, PTY, AI backend or network.
- Desktop art is procedural.
