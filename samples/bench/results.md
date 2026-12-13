# Widget-factory benchmark results

## Environment

```text
date_utc: 2026-12-13T15:32:14Z
iterations: 9
uname: Linux sub3 7.4.0-pf4 #1 SMP PREEMPT_DYNAMIC Tue, 08 Dec 2026 10:06:12 +0000 x86_64 GNU/Linux
cpu_model: Intel(R) Core(TM) i5-9300H CPU @ 2.40GHz
cpu_count: 8
cpu_governor: powersave
cpu_turbo: on
nim: Nim Compiler Version 2.4.2 [Linux: amd64]
luajit: LuaJIT 2.1.1795877850 -- Copyright (C) 2005-2026 Mike Pall. https://luajit.org/
ocaml: 5.4.0
dotnet: 10.0.114
python: Python 3.14.10
cc: cc (GCC) 16.2.1 20260810
libraven: /home/sfesenko/Projects/_desktop/raven/.ci/raven-shared/lib/libraven.so
libraven_bytes: 4104192
libraven_sha256: 0721747ad181ceb891ea7a6f57413ff728204a57aaacec4cf0c63080fa2ce5ae
libraven_static: /home/sfesenko/Projects/_desktop/raven/.ci/raven-static/lib/libraven.a
libraven_static_bytes: 6228208
libraven_static_sha256: 80885ef1ace188ace9e5d0fd6b0bf3e32e7d75ee71ea35d421fa76a986a1863a
```

## Summary

| Variant | Iters | Elapsed (s) | Peak RSS (MB) |
| --- | --- | --- | --- |
| c-direct | 9 | 6.640 | 22.0 |
| nim-shared | 9 | 6.370 | 22.5 |
| nim-static | 9 | 6.060 | 21.6 |
| luajit | 9 | 6.780 | 25.1 |
| ocaml-dynamic | 9 | 7.780 | 34.6 |
| ocaml-static | 9 | 6.530 | 32.6 |
| fsharp-jit | 9 | 6.830 | 64.4 |
| fsharp-aot-shared | 9 | 7.270 | 30.5 |
| fsharp-aot-static | 9 | 6.290 | 29.9 |

`c-direct` is the direct Raven C API baseline: the no-binding floor.

## Binding cost relative to C

Median runtime divided by the `c-direct` median for the same metric. 1.00x is the direct C floor; higher is binding or runtime overhead. `n/a` means the C baseline or the variant result was zero or missing.

| Variant | startup | text set+get | 4 KiB get | frame p95 | label p95 | append+frame p95 | find | callback action |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| c-direct | 1.00x | 1.00x | 1.00x | 1.00x | 1.00x | 1.00x | 1.00x | 1.00x |
| nim-shared | 1.00x | 1.49x | 4.15x | 0.98x | 0.97x | 0.98x | 0.92x | 2.68x |
| nim-static | 1.00x | 1.46x | 4.11x | 0.97x | 0.94x | 0.94x | 0.85x | 2.97x |
| luajit | 1.51x | 2.36x | 3.06x | 0.98x | 1.31x | 1.34x | 0.94x | 13.61x |
| ocaml-dynamic | 1.43x | 16.29x | 2529.29x | 0.90x | 0.88x | 1.39x | 16.83x | 42.43x |
| ocaml-static | 1.41x | 6.03x | 52.12x | 0.92x | 1.10x | 1.00x | 9.38x | 38.65x |
| fsharp-jit | 3.08x | 1.98x | 28.67x | 1.00x | 1.25x | 1.12x | 3.42x | 4.95x |
| fsharp-aot-shared | 1.13x | 2.37x | 29.66x | 1.14x | 1.42x | 1.17x | 2.37x | 4.65x |
| fsharp-aot-static | 1.07x | 2.26x | 29.72x | 1.02x | 1.00x | 1.08x | 2.22x | 4.50x |

How to read the ratios:

- Startup includes runtime and binding initialization, so managed runtimes pay their loader cost here.
- `text set+get` and `4 KiB get` isolate string marshalling; a large ratio means the binding copies the payload one or more extra times.
- Frame, label, and append+frame metrics are dominated by Raven itself, so ratios near 1.00x mean the binding adds little per-frame overhead.
- The null/headless backend is used throughout: these are API-to-frame timings, not input-to-photon or GPU timings.
- Compare variants within one run and use `results_spread.md` to judge run-to-run noise; do not compare absolute times across machines.

## Init and strings

Medians over the runs. Large text cycles 16 different 4 KiB payloads so the copy is not skipped.

| Variant | startup (ms) | xml load (ms) | text set (ms) | text get (ms) | set+get (ms) | 4 KiB set (ms) | 4 KiB get (ms) | slider set+get (ms) |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| c-direct | 18.519 | 13.468 | 5.974 | 1.062 | 7.038 | 1.721 | 0.316 | 2.083 |
| nim-shared | 18.514 | 13.507 | 7.811 | 2.061 | 10.455 | 1.664 | 1.311 | 2.947 |
| nim-static | 18.578 | 13.495 | 7.911 | 2.051 | 10.268 | 1.614 | 1.298 | 2.703 |
| luajit | 28.017 | 21.848 | 14.808 | 2.039 | 16.627 | 1.582 | 0.968 | 2.824 |
| ocaml-dynamic | 26.470 | 20.635 | 59.436 | 53.248 | 114.622 | 10.860 | 799.257 | 61.628 |
| ocaml-static | 26.152 | 20.724 | 30.025 | 12.523 | 42.455 | 4.263 | 16.469 | 24.210 |
| fsharp-jit | 57.098 | 19.701 | 10.216 | 3.436 | 13.919 | 7.021 | 9.059 | 3.616 |
| fsharp-aot-shared | 20.975 | 14.729 | 12.952 | 4.916 | 16.706 | 10.640 | 9.371 | 4.239 |
| fsharp-aot-static | 19.885 | 14.430 | 12.408 | 4.380 | 15.887 | 10.483 | 9.393 | 3.330 |

## Frame rendering

Frame timings are from the null/headless backend; render p95 is expected to be 0.

| Variant | 500 frames (ms) | p50 (ms) | p95 (ms) | p99 (ms) | max (ms) | layout p95 (ms) | paint p95 (ms) | render p95 (ms) | draw calls | widgets |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| c-direct | 22.274 | 0.042388 | 0.046880 | 0.068957 | 0.099892 | 0.001016 | 0.037892 | 0.000000 | 9 | 377 |
| nim-shared | 21.565 | 0.041405 | 0.046164 | 0.053444 | 0.099552 | 0.000976 | 0.036921 | 0.000000 | 9 | 377 |
| nim-static | 21.280 | 0.041541 | 0.045342 | 0.054492 | 0.073145 | 0.000990 | 0.037166 | 0.000000 | 9 | 377 |
| luajit | 21.531 | 0.041118 | 0.045993 | 0.074065 | 0.128137 | 0.000996 | 0.037822 | 0.000000 | 9 | 377 |
| ocaml-dynamic | 21.120 | 0.037842 | 0.041992 | 0.075928 | 0.121094 | 0.000931 | 0.037458 | 0.000000 | 9 | 377 |
| ocaml-static | 21.147 | 0.038086 | 0.043213 | 0.059814 | 0.127197 | 0.000960 | 0.037064 | 0.000000 | 9 | 377 |
| fsharp-jit | 21.884 | 0.041994 | 0.047043 | 0.058275 | 0.105424 | 0.001013 | 0.038781 | 0.000000 | 9 | 377 |
| fsharp-aot-shared | 22.359 | 0.042473 | 0.053324 | 0.082866 | 0.136790 | 0.001041 | 0.040547 | 0.000000 | 9 | 377 |
| fsharp-aot-static | 21.558 | 0.041498 | 0.047695 | 0.079394 | 0.127080 | 0.000981 | 0.039329 | 0.000000 | 9 | 377 |

## End-to-end latency

Label update and editor append each complete with Rdraw_frame; this is API-to-frame, not input-to-photon.

| Variant | label p50 (ms) | label p95 (ms) | label p99 (ms) | append 10k (ms) | append bytes | append+frame p50 (ms) | append+frame p95 (ms) | append+frame p99 (ms) | append+frame bytes | append 10k after 50 KiB (ms) | 50 KiB append bytes | 50 KiB append+frame p50 (ms) | 50 KiB append+frame p95 (ms) | 50 KiB append+frame p99 (ms) | 50 KiB append+frame bytes |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| c-direct | 0.043043 | 0.056592 | 0.133979 | 2,260.2 | 60000 | 0.048856 | 0.061012 | 0.131944 | 1200 | 4,148.2 | 111200 | 0.619291 | 0.687819 | 0.827622 | 52400 |
| nim-shared | 0.042134 | 0.055091 | 0.133532 | 2,134.0 | 60000 | 0.046245 | 0.059850 | 0.131253 | 1200 | 3,995.8 | 111200 | 0.594349 | 0.709554 | 0.833920 | 52400 |
| nim-static | 0.041809 | 0.053205 | 0.131453 | 2,045.1 | 60000 | 0.046079 | 0.057163 | 0.127285 | 1200 | 3,777.7 | 111200 | 0.587591 | 0.663409 | 0.783001 | 52400 |
| luajit | 0.042882 | 0.074287 | 0.131302 | 2,182.2 | 60000 | 0.048655 | 0.081496 | 0.128199 | 1200 | 4,058.1 | 111200 | 0.602142 | 0.687474 | 0.796796 | 52400 |
| ocaml-dynamic | 0.040039 | 0.049805 | 0.135010 | 2,147.2 | 60000 | 0.049805 | 0.084961 | 0.126953 | 1200 | 3,962.9 | 111200 | 0.593018 | 0.648926 | 0.785156 | 52400 |
| ocaml-static | 0.042969 | 0.062012 | 0.136719 | 2,065.9 | 60000 | 0.048096 | 0.061035 | 0.130859 | 1200 | 3,854.0 | 111200 | 0.589844 | 0.705811 | 0.840088 | 52400 |
| fsharp-jit | 0.042824 | 0.070725 | 0.120892 | 2,229.0 | 60000 | 0.047351 | 0.068511 | 0.131499 | 1200 | 4,135.2 | 111200 | 0.613535 | 0.730052 | 0.831574 | 52400 |
| fsharp-aot-shared | 0.042664 | 0.080349 | 0.128361 | 2,385.0 | 60000 | 0.051709 | 0.071527 | 0.133040 | 1200 | 4,365.9 | 111200 | 0.642309 | 0.709119 | 0.856068 | 52400 |
| fsharp-aot-static | 0.042199 | 0.056788 | 0.091987 | 2,084.6 | 60000 | 0.047379 | 0.065610 | 0.133274 | 1200 | 3,883.1 | 111200 | 0.604216 | 0.768482 | 0.828990 | 52400 |

## Tables, widgets, callbacks, memory

Managed/owned delta is runtime-specific and diagnostic, not a ranking metric.

| Variant | find (ms) | table read (ms) | table add row (ms) | 10k create/destroy (ms) | callback action (ms) | progress storm (ms) | native used (MB) | native peak (MB) | native allocations | runtime alloc/owned delta (MB) |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| c-direct | 2.963 | 0.134 | 0.758 | 1.188 | 0.274 | 23.169 | 7.4 | 10.0 | 367930 | 0.0 |
| nim-shared | 2.724 | 0.299 | 0.674 | 1.143 | 0.734 | 24.276 | 7.4 | 9.9 | 367987 | 0.2 |
| nim-static | 2.517 | 0.293 | 0.689 | 1.171 | 0.813 | 24.327 | 7.4 | 10.0 | 367987 | 0.2 |
| luajit | 2.794 | 0.278 | 0.850 | 6.094 | 3.729 | 26.428 | 7.6 | 10.2 | 369333 | 0.7 |
| ocaml-dynamic | 49.863 | 6.888 | 3.526 | 7.091 | 11.626 | 80.706 | 7.6 | 10.2 | 377435 | 5,334.3 |
| ocaml-static | 27.790 | 4.496 | 2.560 | 3.919 | 10.591 | 69.194 | 7.6 | 10.2 | 377435 | 156.4 |
| fsharp-jit | 10.125 | 0.675 | 1.552 | 1.681 | 1.355 | 28.612 | 7.6 | 10.2 | 370373 | 112.4 |
| fsharp-aot-shared | 7.026 | 0.657 | 0.779 | 1.489 | 1.274 | 28.975 | 7.6 | 10.2 | 368034 | 112.4 |
| fsharp-aot-static | 6.577 | 0.579 | 0.779 | 1.339 | 1.234 | 28.230 | 7.6 | 10.2 | 368030 | 112.4 |

## Checksums

Expected values are shown in the header. Every variant must match.

| Variant | text_len (2188890) | large_len (40960000) | table_len (125000) | find_ok (100000) | action_len (60000) | editor_append_len (60000) | editor_frame_len (1200) | editor_append_50k_len (111200) | editor_frame_50k_len (52400) | widget_lifecycle_count (10000) |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| c-direct | 2188890 | 40960000 | 125000 | 100000 | 60000 | 60000 | 1200 | 111200 | 52400 | 10000 |
| nim-shared | 2188890 | 40960000 | 125000 | 100000 | 60000 | 60000 | 1200 | 111200 | 52400 | 10000 |
| nim-static | 2188890 | 40960000 | 125000 | 100000 | 60000 | 60000 | 1200 | 111200 | 52400 | 10000 |
| luajit | 2188890 | 40960000 | 125000 | 100000 | 60000 | 60000 | 1200 | 111200 | 52400 | 10000 |
| ocaml-dynamic | 2188890 | 40960000 | 125000 | 100000 | 60000 | 60000 | 1200 | 111200 | 52400 | 10000 |
| ocaml-static | 2188890 | 40960000 | 125000 | 100000 | 60000 | 60000 | 1200 | 111200 | 52400 | 10000 |
| fsharp-jit | 2188890 | 40960000 | 125000 | 100000 | 60000 | 60000 | 1200 | 111200 | 52400 | 10000 |
| fsharp-aot-shared | 2188890 | 40960000 | 125000 | 100000 | 60000 | 60000 | 1200 | 111200 | 52400 | 10000 |
| fsharp-aot-static | 2188890 | 40960000 | 125000 | 100000 | 60000 | 60000 | 1200 | 111200 | 52400 | 10000 |
