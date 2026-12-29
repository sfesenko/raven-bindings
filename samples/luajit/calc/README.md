# Calculator (LuaJIT)

A small calculator built entirely against the LuaJIT binding: an XML layout
with a `Grid` of buttons, an `OnClicked="key"` action, and a read-only
`TextInput` for the display. The arithmetic lives in `calc.lua` and is
independent of the GUI, so `selftest.lua` runs headless.

## Run

```sh
scripts/samples.sh luajit calc            # open the Lua version
scripts/samples.sh luajit calc --fennel   # open the Fennel version (calc.fnl)
scripts/samples.sh luajit calc --test     # headless arithmetic checks and Fennel compile check
```

Run from the repository root. The runner uses `RAVEN_DIR` (default: the sibling
`Raven` submodule) and `RAVEN_LIBRARY` (default: `Raven/build-shared/libraven.so`).

`calc.fnl` is a Fennel version; it requires the `fennel` executable at run
time.
