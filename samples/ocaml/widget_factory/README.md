# Raven widget factory (OCaml)

The LuaJIT/Nim widget-factory sample ported to OCaml. It uses the same
`ui.xml`, `avatar.svg`, and `sunset.svg`, and covers the three demo pages plus
the docking panel.

The sample uses the idiomatic `Raven` API: typed handles, `Widget.find`
returning `widget option`, enum variants, `result` for window creation and
`Action` subscriptions. The raw `Raven.Raw` layer is used only by
`direct_pilot_test`, which checks the static direct stubs.

The `Factory` library is compiled once against the virtual `raven-gui` API.
The two executables add either the default dynamic implementation or
`raven-gui-static`; the OCaml source is identical.

## Run

```sh
cd RavenSamples/ocaml/widget_factory
./build.sh --test     # the binding's regression tests, then dynamic headless test
./build.sh            # dynamic, open the window
./build.sh --static --test
```

With `--test`, the dynamic build runs the regression tests of the binding
(`bindings/ocaml/test`: texts that may be NULL, typed enums, `Widget.find`,
`Action` subscriptions across a GC, timer and error-callback lifetime, a
callback from a worker thread) before the sample. The static test runs the same
tests against `raven-gui-static`
(`PKG_CONFIG_PATH=<prefix>/lib/pkgconfig RAVEN_STATIC_TESTS=1 dune runtest`)
and then `direct_pilot_test`, which exercises the static-only direct string
stubs through `Raven.Raw`, including an invalid handle that makes Raven report
an error through the error callback while a direct stub is in its blocking
section.

`compare.ml` is a micro-benchmark of the two layers:

```sh
RAVEN_LIBRARY=/path/to/libraven.so dune exec --root . ./compare.exe
```

`build.sh` builds the OCaml binding in the sibling `Raven` checkout, installs it
into a sample-local Dune prefix, then builds this demo. Set `RAVEN_DIR` to use a
different Raven checkout. The static build installs the current Raven build into
its prefix and cleans the binding first, because Dune caches the flags it got
from `pkg-config` and does not track `PKG_CONFIG_PATH`. Build details are in
[`../raven-ocaml.md`](../raven-ocaml.md).
