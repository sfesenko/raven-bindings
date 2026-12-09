# C widget-factory baseline

Direct Raven C API baseline for the benchmark. It uses the same `ui.xml` and the
same scenario sequence as the language samples, but there is no binding layer
between this program and Raven.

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

This row is the floor for the benchmark: any extra time in a language row is
binding/runtime cost plus its own application code. It intentionally does not
reimplement every interactive widget-factory action; it binds the benchmark,
progress, and quit actions needed by the scenarios and the smoke test.
