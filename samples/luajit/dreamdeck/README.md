# Dreamdeck (LuaJIT)

A mock multi-agent workspace. It is only an interface mockup: no AI backend, no
real shell, no MCP.
Everything on screen is drawn by Raven and the actions are scripted in Lua.

## Run

```sh
scripts/samples.sh luajit dreamdeck            # open the window
scripts/samples.sh luajit dreamdeck --test     # headless checks
```

Run from the repository root. The runner uses `RAVEN_DIR` (default: the sibling
`Raven` checkout) and `RAVEN_LIBRARY` (default: `Raven/build-shared/libraven.so`).
LuaJIT loads the shared library through its FFI; there is no static mode.

## What to try

- **Dock panes**: drag tabs in the `DockArea` to move, stack, float or close
  them. The header chips restore hidden panels.
- **Chat and review**: send a message, walk a real `DiffView` hunk, or commit
  the review into the terminal.
- **Terminal**: `help`, `ls`, `cat terrain.py`, `bake`, `clear`; `bake` fills
  the progress bar and changes the `Running` badge.
- **Graph, objectives and studio**: inspect the `NodeGraph`, add an objective,
  or change the model, temperature and theme accent.
- **Theme and keys**: `PAPER` / `DUSK` switches the palette; `Ctrl+1`…`Ctrl+6`
  jump to panels, `Ctrl+T` flips the theme and `Ctrl+Q` quits.

## Layout vs code

`ui.xml` holds static layout, properties and action names. `dreamdeck.lua`
finds widgets by name, binds actions, creates widgets at runtime, sets paint
callbacks and changes theme colors. A widget made in either layer can be
changed by the other, and Raven reloads the XML when it changes on disk.
