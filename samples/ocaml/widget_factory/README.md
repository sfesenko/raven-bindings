# Raven widget factory (OCaml)

A widget factory using `ui.xml`, `avatar.svg` and `sunset.svg`, covering three
demo pages plus the docking panel.

The sample uses `Raven`: typed handles, `Widget.find` returning `widget option`,
enum variants, `result` and `Action` subscriptions. `Raven.Raw` is used only by
`direct_pilot_test`, which checks the static direct stubs.

The `Factory` library is compiled once against the virtual `raven-gui` API.
The two executables add either the dynamic implementation or
`raven-gui-static`; the OCaml source is identical.

## Run

```sh
scripts/samples.sh ocaml widget_factory --test     # binding regression tests, then dynamic headless test
scripts/samples.sh ocaml widget_factory            # dynamic, open the window
scripts/samples.sh ocaml widget_factory --static --test
```

Run from the repository root.

`--test` runs the binding’s regression tests (nullable texts, enums,
`Widget.find`, action subscriptions across a GC, timer and error-callback
lifetime, a worker-thread callback) before the sample. The static test runs
them against `raven-gui-static`, then runs `direct_pilot_test` against the
static-only direct string stubs through `Raven.Raw`.

`compare.ml` is a micro-benchmark of the typed and raw layers:

```sh
cd samples/ocaml/widget_factory
RAVEN_LIBRARY=/path/to/libraven.so dune exec --root . ./compare.exe
```
