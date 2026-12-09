# C widget-factory baseline

Direct Raven C API baseline for the benchmark. It uses `ui.xml`, with no
binding layer between this program and Raven.

```sh
./build.sh
./widget_factory --test
./widget_factory --bench
```

Run `--bench` from this folder so `ui.xml` and the SVG assets resolve. The
benchmark uses Raven's null/headless backend, like the other `--bench` rows.

The build uses the shared library from
`Raven/build-shared/libraven.so` by default. Override it with
`RAVEN_LIBRARY=/path/to/libraven.so ./build.sh`.

The row is the benchmark floor. It implements only the actions the scenarios
and smoke test need, not every interactive widget-factory action.
