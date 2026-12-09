# Raven widget-factory benchmark

Reproducible comparison of the five `widget_factory` implementations, including
a direct C API baseline (`RavenSamples/c/widget_factory`) with no binding
layer. The C row is the control: extra time in a language row is binding/runtime
cost plus that sample's own application code.

## Run

```sh
cd RavenSamples/bench
./run_all.sh --build --iterations 9
python3 aggregate.py
```

`run_all.sh` records `results.csv` and `environment.txt`; `aggregate.py` writes
`results.md` (medians, grouped by question) and `results_spread.md` (run-to-run
min/median/P95/max/CV). All runs are recorded; no iteration is discarded.

Outputs: `results.csv`, `results.md`, `results_spread.md`, `environment.txt`.

Each implementation has a `--bench` mode that runs the same fixed sequence and
prints one JSON line (`bench: {...}`). `run_all.sh` invokes it under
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

## API quality

The numbers here measure runtime and binding overhead, not API quality. For a
qualitative comparison of the Nim, LuaJIT, OCaml and F# surfaces, see
[`../BINDING_API_QUALITY.md`](../BINDING_API_QUALITY.md).

## Notes

- Memory is reported in MB. “Peak RSS” is the process resident set from
  `/usr/bin/time`; “native used/peak” is Raven’s own allocator counter; and
  “runtime alloc/owned delta” is a runtime-specific diagnostic (cumulative
  allocation in .NET/OCaml, or occupied/heap growth in Nim/Lua). They are
  different measurements and are not directly comparable.
- Shared variants also need `libraven.so` plus system libs.
- The `c-direct` row is the direct C API baseline; it has no managed-runtime
  memory and reports `gc_alloc_bytes=0`. See
  [`../c/widget_factory/README.md`](../c/widget_factory/README.md).
- F# JIT uses the .NET runtime; F# AOT has separate shared and static rows.
- JIT implementations (LuaJIT, .NET JIT) run an unmeasured warmup before the
  scenarios. Native and AOT rows do not. The F# sample runs its warmup only when
  `BENCH_VARIANT=jit`.
- Each implementation runs from its sample folder so relative assets resolve.
- Peak RSS and times are medians over N iterations; `results_spread.md` reports
  the run-to-run spread.
- The OCaml binding keeps Ctypes callback closures alive until unbind; without
  that, long callback storms hit `CallToExpiredClosure`.
- `environment.txt` records the date, kernel, CPU, governor/turbo state,
  compiler/runtime versions and the `libraven.so` hash. Cross-machine numbers
  are not comparable without it.

## Raw versus idiomatic

The language rows use the idiomatic API. To see what that layer costs, the
OCaml sample has a micro-benchmark that runs the same `label set + get` loop
through `Raven.Controls` and through `Raven.Raw.Controls`:

```sh
cd RavenSamples/ocaml/widget_factory
RAVEN_LIBRARY=/path/to/libraven.so \
  dune exec --root . ./compare.exe
# compare: {"impl":"ocaml","operation":"label set+get","iterations":100000,
#           "idiomatic_ms":..., "raw_ms":..., "ratio":...}
```

On the benchmark machine the ratio is about 1.0: a handle is the same word as
the raw `rid`, the enum conversions are integer conversions, and the wrappers
are tail calls. The remaining difference is noise.

## F# notes

- The sample references the F# binding project directly; there is no C# project
  reference and no vendored `Raven.cs`.
- The raw layer is generated P/Invoke over the same C headers as the other
  bindings. Input texts use `[<MarshalAs(UnmanagedType.LPUTF8Str)>]`; returned
  texts stay `nativeint` and are read with `Marshal.PtrToStringUTF8`, because
  Raven owns the pointer.
- The idiomatic layer wraps handles in `[<Struct>]` types, uses typed enums and
  returns `Result<'T, RavenError>` for environment failures. Callback delegates
  are kept alive by the binding until the subscription is disposed.
- The F# rows are `fsharp-jit` (JIT + shared Raven), `fsharp-aot-shared`
  (Native AOT + shared Raven) and `fsharp-aot-static` (Native AOT + static
  Raven). JIT cannot use the static archive.
- F# AOT can use either the shared library or a static archive. `Raven.FSharp.Static.targets`
  links `libraven.a` for Native AOT; the sample's `./run.sh --static --bench`
  publishes and runs that variant. JIT still uses the shared library.
- Widget handles are looked up once outside the tight benchmark loops, and
  hot-loop strings use concatenation rather than F# interpolation (`$"..."` goes
  through FSharp.Core's printf machinery and is much slower in AOT).
