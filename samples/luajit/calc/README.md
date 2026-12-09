# Calculator (LuaJIT)

A small calculator built entirely against the LuaJIT binding: an XML layout
with a `Grid` of buttons, an `OnClicked="key"` action, and a read-only
`TextInput` for the display. The arithmetic lives in `calc.lua` and is
independent of the GUI, so `selftest.lua` runs headless.

## Run

```sh
./run.sh            # open the Lua version
./run.sh --fennel   # open the Fennel variant (calc.fnl)
./run.sh --test     # headless arithmetic checks and Fennel compile check
```

`run.sh` uses `RAVEN_DIR` (default: the sibling `Raven` submodule) and
`RAVEN_LIBRARY` (default: `Raven/build-shared/libraven.so`).

`calc.fnl` is the same calculator written in Fennel; it requires the
`fennel` executable at run time.
