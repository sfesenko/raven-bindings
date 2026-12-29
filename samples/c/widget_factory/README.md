# C widget-factory baseline

Direct Raven C API baseline for the benchmark. It uses `ui.xml`, with no
binding layer between this program and Raven.

Run from the repository root:

```sh
scripts/samples.sh c widget_factory
cd samples/c/widget_factory
./widget_factory --test
./widget_factory --bench
```

The benchmark uses Raven's null/headless backend, like the other `--bench` rows.

The build uses the shared library from
`Raven/build-shared/libraven.so` by default. Override it with
`RAVEN_LIBRARY=/path/to/libraven.so scripts/samples.sh c widget_factory`.

The row is the benchmark floor. It implements only the actions the scenarios
and smoke test need, not every interactive widget-factory action.
