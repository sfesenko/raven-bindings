# Raven widget-factory benchmark

Reproducible comparison of the five `widget_factory` implementations and a
direct C API baseline (`samples/c/widget_factory`). The C row is the control:
extra time in a language row is binding/runtime cost plus that sample's own
code.

## Run

Local run with the current Raven checkout:

```sh
scripts/samples.sh bench report --build-raven --iterations 9
```

That builds Raven into `.ci`, rebuilds the samples, validates every variant and
checksum, and regenerates `results.md` and `results_spread.md`. To use existing
builds instead, omit `--build-raven`; to only collect data, run:

```sh
scripts/samples.sh bench run --build --iterations 9
python3 samples/bench/aggregate.py
```

`scripts/samples.sh bench run` records `results.csv` and `environment.txt`; each `results.csv`
row includes `binary_bytes` and `binary_stripped_bytes`, the raw and stripped
sizes of the artifact being run. `aggregate.py` writes `results.md` (medians,
including `Binary (MB)`, `Binary stripped (MB)` and the C-baseline comparison)
and `results_spread.md` (min/median/P95/max/CV). All runs are recorded; no
iteration is discarded. Absolute timings, especially startup and p95, drift between runs
even on the same machine: compare consecutive reports only when the `c-direct`
control row is stable, and compare variants within a single run otherwise.

## Automation

`.github/workflows/bench.yml` runs the same report command on `workflow_dispatch`
and monthly on `ubuntu-24.04`. It uploads `results.csv`, `results.md`,
`results_spread.md`, and `environment.txt` as artifacts and writes the report to
the Actions job summary. It does not commit results, run on pull requests, or
gate merges: absolute timings on GitHub-hosted runners are too noisy for trend
tracking. The checked-in report is the stable-machine run; the workflow shows the
same-run C-baseline ratios and catches benchmark breakage.

Each implementation has a `--bench` mode that runs the same fixed sequence and
prints one JSON line (`bench: {...}`). `scripts/samples.sh bench run` invokes it under
`/usr/bin/time` and records elapsed time, peak RSS and the JSON. Every benchmark
runs on Raven's null/headless backend, so the numbers are API-to-frame
measurements, not GPU or input-to-photon measurements.

## Scenarios

Init and strings:

- `startup_ms`: main entry to ready (init + load + bind + one frame).
- `xml_load_ms`: `Rinit` to window created from `ui.xml`.
- `text_set_ms`: 100000 `Rlabel_set_text` (string input / UTF-8 marshalling).
- `text_get_ms`: 100000 `Rlabel_get_text`; the returned text is converted to the
  language's native string and its length consumed (`text_len`).
- `text_roundtrip_ms`: 100000 `Rlabel_set_text` + `Rlabel_get_text`, consumed.
- `text_large_set_ms`: 10000 sets of 4 KiB strings, cycling 16 different
  payloads so Raven cannot skip the copy after the first one.
- `text_large_get_ms`: 10000 gets of the 4 KiB text; the result is converted and
  consumed (`large_len`).
- `slider_roundtrip_ms`: 100000 `Rslider_set_value` + `Rslider_get_value`.

Frame rendering:

- `frame_render_ms`: 500 `Rdraw_frame` calls.
- `frame_p50_ms`, `frame_p95_ms`, `frame_p99_ms`, `frame_max_ms`: nearest-rank
  wall-time distribution over those frames.
- `frame_layout_p95_ms`, `frame_paint_p95_ms`, `frame_render_p95_ms`: Raven
  `RFrameStats` p95 over the same frames. The null backend reports
  `render_ms = 0`.
- `frame_draw_calls`, `frame_widgets`: last frame's draw-call and widget counts.
- Each frame is painted because the benchmark enables
  `Rwindow_set_continuous_redraw`; without that, unchanged frames are skipped
  and `RFrameStats` keeps stale numbers.

End-to-end latency:

- `label_frame_p50_ms`, `label_frame_p95_ms`, `label_frame_p99_ms`: 200
  iterations of `Rlabel_set_text` followed by `Rdraw_frame`.
- `editor_append_ms`, `editor_append_len`: 10000 `Rtext_editor_insert_text`
  calls with no frame, starting from an empty editor.
- `editor_frame_*`: 200 iterations of one append followed by `Rdraw_frame`,
  starting from empty.
- `editor_append_50k_*`: the same 10000 appends after a 50 KiB preload.
- `editor_frame_50k_*`: the same append+frame loop after a 50 KiB preload.
- The editor scenario uses `page2.text`, unbinds its `page2.text` action, and
  activates the tab that contains it so the editor is actually painted.

Tables, widgets, callbacks and memory:

- `widget_find_ms`: 100000 `Rwidget_find(window, "page1.status")` (string input,
  handle output; `find_ok` counts non-invalid results).
- `table_read_ms`: 10000 `Rtable_get_cell`; the returned text is converted and
  consumed (`table_len`).
- `table_populate_ms`: 5000 `Rtable_add_row`.
- `widget_lifecycle_ms`: 10000 `Rwidget_create(R_WIDGET_LABEL)` +
  `Rwidget_destroy`; `widget_lifecycle_count` checks that all were created.
- `callback_action_ms`: 5000 `Raction_fire("bench.action")`; the handler consumes
  the action string and `action_len` checks the result.
- `callback_storm_ms`: 5000 `Raction_fire("progress.advance")` with the real
  progress handler (progress bar, label, toast), routed on the action name.
- `native_used_bytes`, `native_peak_bytes`, `native_total_allocations`: Raven's
  `RMemoryStats` after the run.
- `gc_alloc_bytes`: runtime-specific managed allocation/usage delta. Nim reports
  occupied-heap delta, .NET reports cumulative thread allocation, Lua reports
  heap usage, and OCaml reports allocated bytes. It is diagnostic (Ctypes, .NET
  and Lua allocate very differently), not a ranking metric.

## Notes

- Memory and binary sizes are reported in MB (MiB). Peak RSS, Raven’s native
  allocator counters and runtime allocation deltas measure different things and
  are not directly comparable.
- `binary_bytes` counts the executable for native rows; the sample and binding
  Lua sources for LuaJIT (not the interpreter); and the self-contained output
  directory for F# JIT, excluding PDB/XML files and `libraven.so`. Shared
  variants exclude the shared `libraven` library; the static F# executable
  includes it.
- `binary_stripped_bytes` runs `strip --strip-all` on a temporary copy of each
  native executable. F# AOT/JIT artifacts are already stripped (and F# JIT has
  no single native executable) and LuaJIT has no binary, so those rows equal
  `binary_bytes`.
- JIT rows run an unmeasured warmup before the scenarios; native and AOT rows
  do not.
- Shared variants need `libraven.so` plus system libraries.
- `environment.txt` records the machine and `libraven.so` hash; cross-machine
  numbers are not comparable without it.

## Raw versus typed

The language rows use the typed API. To see what that layer costs, the
OCaml sample has a micro-benchmark that runs the same `label set + get` loop
through `Raven.Controls` and through `Raven.Raw.Controls`:

```sh
cd samples/ocaml/widget_factory
RAVEN_LIBRARY=/path/to/libraven.so \
  dune exec --root . ./compare.exe
# compare: {"impl":"ocaml","operation":"label set+get","iterations":100000,
#           "idiomatic_ms":..., "raw_ms":..., "ratio":...}
```

On the benchmark machine the ratio is about 1.0: a handle is the same word as
the raw `rid`, the enum conversions are integer conversions, and the wrappers
are tail calls. The remaining difference is noise.
