# Paperterminal — DreamCoder "paper terminal" in Raven/LuaJIT

Date: 2026-12-02
Status: draft for approval

## Intent

Add a second LuaJIT sample beside `dreamdeck/`. Where `dreamdeck` is a docking
workstation, this one reproduces the look of `_ui-toolkit/`: a dusk desktop with
a moon, a bottom taskbar, and three cream "paper" windows with colored titlebars
— Chat, Review and Terminal. It is an interface mockup: no agent, no backend, no
real shell.

## Goals

- At 1440x810 the window reads like the DreamCoder screenshots at a glance:
  dusk gradient, moon/glow, taskbar, cream panels, colored titlebars, monospace
  labels, dark status strips, lavender completion choices.
- The look lives in reusable pieces: theme colors in Lua, the static tree in XML,
  desktop/titlebar painting in Lua callbacks.
- The interactions are scripted demos with the same shape as `_ui-toolkit`:
  chat send/reply, review tabs/commit, terminal commands, taskbar chips, clock.
- Headless checks cover layout, actions and palette; no GPU needed.

## Non-goals

- A real AI backend, diff engine, terminal emulator, or build.
- Pixel-perfect copying of site assets. Desktop art is procedural.
- Window-manager-level drag/resize of real top-level windows.

## Approaches considered

1. **Three real top-level windows.** Rejected: each needs its own OS chrome,
   none can share one dusk desktop behind them, and headless tests cannot see
   their geometry as one tree.
2. **Framed windows inside one Raven window (chosen).** One 1440x810 window is
   the desktop. A `Canvas` places three `Border` frames and a taskbar strip at
   fixed anchors; a background `Custom` paints the gradient/moon/stars; each
   frame has a `Custom` titlebar painted in Lua. Real Raven widgets fill the
   frames, so the panes are interactive and testable.
3. **One giant `Custom` widget painting everything.** Rejected: nothing would
   be selectable, and it would duplicate Raven's widgets.

## What gets built

```
RavenSamples/luajit/paperterminal/
  ui.xml          desktop Canvas, three frames, taskbar, static content
  paperterminal.lua  palette, desktop/titlebar paint, scripted behavior, clock
  selftest.lua    headless checks
  run.sh          RAVEN_DIR / RAVEN_LIBRARY / LUA_PATH setup
  README.md
  docs/superpowers/specs/2026-12-02-paperterminal-design.md
```

Run: `cd RavenSamples/luajit/paperterminal && ./run.sh`
Test: `./run.sh --test`

### Palette (from `_ui-toolkit`'s spec)

Desktop `#16102e` -> `#3a1546` -> `#6a2a4a`; moon `#f5d76e` with `#c6a143`
glow; paper `#f2eedf`, bright `#f7f3e6`, dim `#e7e0cd`; ink `#2b2822`, dim
`#7a7466`; rule `#c9c1ac`; purple border `#3b2a63`; titlebar gradients sunset
`#e8925a` -> `#d4707e` -> `#8f6fae`, gold `#d8b24e` -> `#a87f2c`, slate
`#4a5560` -> `#2f3338`; terminal `#1e1e1e`; green `#7ec96f`, red `#e06c75`,
cyan `#56b6c2`, gold text `#e5c07b`; lavender `#d9d0f5`, lavender ink
`#2a2140`; diff added `#dcead8`, removed `#f3d9d9`; status strip `#3a3f4a`.

### Layout at 1440x810 (desktop 1440x776, taskbar 34 high)

- Chat frame: x 8, y 8, w 580, h 760; sunset titlebar.
- Review frame: x 596, y 8, w 836, h 462; gold titlebar.
- Terminal frame: x 596, y 478, w 836, h 290; slate titlebar.
- Taskbar: y 776, h 34: `MODES` + CHAT/REVIEW/TERM chips, centered moon,
  right-side key chip, six progress segments, clock.

### Frame structure

Each frame is a `Border` with a 2 px purple outline, 1 px dark inner line and
no rounded corners. Its first child is a `Custom` titlebar (22 px) painted with
a horizontal gradient, a 1 px stipple of dots, a serif-style title and three
square traffic buttons. Below it sits a header strip (paper-dim or lavender)
with uppercase title and dim meta text, then the content widgets, then a dark
status strip where applicable.

### Content

- **Chat frame**: a `CHAT / GOALS / STUDIO` tab strip. The Chat page holds the
  assistant prose and ridge table as a Label, a lavender `COMPLETION CHOICE`
  box with two buttons, a dark status strip with idle dot, token counter and
  `t/s`, and an input row with SEND. GOALS holds the three checkboxes, a
  progress bar and a runtime-added objective. STUDIO holds the model combo,
  temperature slider, switches and a color picker that changes the accent.
- **Review frame**: `Files` / `Review` tabs; revision meta and key-hint chips;
  a `DiffView` with the `terrain.py` octaves 4 -> 3 hunk; commit button.
- **Terminal frame**: a `TERM / GRAPH` tab strip. TERM holds scripted bake
  output, three progress rows with orange bars, a summary line and a prompt
  input; `help`, `ls`, `cat terrain.py`, `./bake.sh`, `clear`. GRAPH holds a
  `NodeGraph` of Prompt -> Agent -> ./bake.sh -> Result and a status label.
- **Taskbar**: chips hide/show the three frames and switch to the extra panes;
  moon and progress segments are painted; clock ticks every second.

### Behavior calls (my choices)

- Clicking a traffic button hides its frame; the matching taskbar chip restores
  it, mirroring `dreamdeck`'s panel chips.
- Chat and terminal scripts rotate through a few replies; no network or state
  file.
- Titlebars are painted and draggable: dragging moves the frame's Canvas slot
  on every mouse move (including moves that stay over the titlebar), a zoomed
  frame cannot be dragged, and Escape hides the last active frame. As in Tk,
  there are exactly two titlebar buttons: `×` hides the frame, `□` fills the
  desktop above the taskbar and hides the other two frames (Raven has no
  z-order API), then restores them on a second click. The window stays
  1440x810; frames can be moved and content scrolls rather than clips.
- `Return` in the chat or terminal input sends the line (Ctrl+Return commits
  the review). The Tk shortcuts work through the desktop's key callback:
  Alt+1 continues, Alt+R opens the diff, Alt+P/Alt+N scroll hunks, Alt+E focuses
  the terminal prompt.
- The download/open-image controls from `dreamdeck` are not carried over.

## Verification

- `./run.sh --test`: headless checks frame geometry, widget presence, tab
  switching, chat/terminal actions, taskbar visibility and palette roles.
- `ctest --test-dir Raven/build-shared --output-on-failure -j4`: no regressions.
- Visual check is best-effort; this environment has no Vulkan presentation.
