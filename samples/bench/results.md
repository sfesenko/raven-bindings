# Widget-factory benchmark results

## Environment

```text
date_utc: 2026-12-14T12:49:24Z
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
| c-direct | 9 | 6.440 | 22.0 |
| nim-shared | 9 | 6.650 | 22.2 |
| nim-static | 9 | 6.480 | 21.5 |
| luajit | 9 | 6.790 | 24.9 |
| ocaml-dynamic | 9 | 7.050 | 34.8 |
| ocaml-static | 9 | 6.280 | 33.1 |
| fsharp-jit | 9 | 6.810 | 65.1 |
| fsharp-aot-shared | 9 | 6.540 | 30.2 |
| fsharp-aot-static | 9 | 6.030 | 29.9 |

`c-direct` is the direct Raven C API baseline: the no-binding floor.

## Binding cost relative to C

Median runtime divided by the `c-direct` median for the same metric. 1.00x is the direct C floor; higher is binding or runtime overhead. `n/a` means the C baseline or the variant result was zero or missing.

| Variant | startup | text set+get | 4 KiB get | frame p95 | label p95 | append+frame p95 | find | callback action |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| c-direct | 1.00x | 1.00x | 1.00x | 1.00x | 1.00x | 1.00x | 1.00x | 1.00x |
| nim-shared | 1.01x | 1.60x | 4.24x | 1.11x | 0.86x | 0.93x | 0.97x | 2.82x |
| nim-static | 1.06x | 1.66x | 4.43x | 1.47x | 1.42x | 1.34x | 0.95x | 3.37x |
| luajit | 1.56x | 2.54x | 3.08x | 1.04x | 1.22x | 1.48x | 1.02x | 14.14x |
| ocaml-dynamic | 2.06x | 13.72x | 64.63x | 0.88x | 1.18x | 1.28x | 17.88x | 42.91x |
| ocaml-static | 1.40x | 6.21x | 54.09x | 0.90x | 0.91x | 0.92x | 9.71x | 40.00x |
| fsharp-jit | 3.08x | 2.02x | 28.64x | 0.93x | 0.88x | 0.99x | 3.44x | 5.15x |
| fsharp-aot-shared | 1.45x | 2.44x | 30.46x | 0.96x | 1.35x | 0.93x | 2.34x | 4.41x |
| fsharp-aot-static | 1.77x | 2.27x | 29.33x | 0.90x | 0.85x | 0.94x | 2.27x | 4.50x |

How to read the ratios:

- Startup includes runtime and binding initialization, so managed runtimes pay their loader cost here.
- `text set+get` and `4 KiB get` isolate string marshalling; a large ratio means the binding copies the payload one or more extra times.
- Frame, label, and append+frame metrics are dominated by Raven itself, so ratios near 1.00x mean the binding adds little per-frame overhead.
- The null/headless backend is used throughout: these are API-to-frame timings, not input-to-photon or GPU timings.
- Compare variants within one run and use `results_spread.md` to judge run-to-run noise; do not compare absolute times across machines.
- Absolute timings, especially startup and p95, also drift between runs on the same machine; compare consecutive reports only when the `c-direct` control row is stable.

## Init and strings

Medians over the runs. Large text cycles 16 different 4 KiB payloads so the copy is not skipped.

| Variant | startup (ms) | xml load (ms) | text set (ms) | text get (ms) | set+get (ms) | 4 KiB set (ms) | 4 KiB get (ms) | slider set+get (ms) |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| c-direct | 18.583 | 13.516 | 5.839 | 1.051 | 6.702 | 1.635 | 0.308 | 2.020 |
| nim-shared | 18.681 | 13.652 | 7.827 | 2.109 | 10.718 | 1.700 | 1.305 | 2.969 |
| nim-static | 19.697 | 14.281 | 8.375 | 2.178 | 11.129 | 1.846 | 1.363 | 2.874 |
| luajit | 29.037 | 22.517 | 15.622 | 2.050 | 16.994 | 1.576 | 0.950 | 2.856 |
| ocaml-dynamic | 38.194 | 31.092 | 58.531 | 29.346 | 91.940 | 11.059 | 19.906 | 62.750 |
| ocaml-static | 25.950 | 20.528 | 29.821 | 12.491 | 41.607 | 4.201 | 16.661 | 23.740 |
| fsharp-jit | 57.168 | 19.481 | 10.203 | 3.337 | 13.539 | 6.753 | 8.820 | 3.482 |
| fsharp-aot-shared | 26.860 | 19.264 | 13.040 | 4.921 | 16.320 | 10.379 | 9.382 | 4.085 |
| fsharp-aot-static | 32.868 | 25.003 | 13.573 | 4.413 | 15.234 | 10.206 | 9.035 | 3.179 |

## Frame rendering

Frame timings are from the null/headless backend; render p95 is expected to be 0.

| Variant | 500 frames (ms) | p50 (ms) | p95 (ms) | p99 (ms) | max (ms) | layout p95 (ms) | paint p95 (ms) | render p95 (ms) | draw calls | widgets |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| c-direct | 21.712 | 0.041051 | 0.050146 | 0.068672 | 0.118377 | 0.000998 | 0.038856 | 0.000000 | 9 | 377 |
| nim-shared | 22.606 | 0.042465 | 0.055492 | 0.080887 | 0.123042 | 0.000994 | 0.041802 | 0.000000 | 9 | 377 |
| nim-static | 23.999 | 0.044631 | 0.073794 | 0.101362 | 0.150729 | 0.001071 | 0.054984 | 0.000000 | 9 | 377 |
| luajit | 21.962 | 0.041488 | 0.051945 | 0.077339 | 0.121336 | 0.001010 | 0.040532 | 0.000000 | 9 | 377 |
| ocaml-dynamic | 20.599 | 0.038818 | 0.044189 | 0.073242 | 0.095703 | 0.000926 | 0.038757 | 0.000000 | 9 | 377 |
| ocaml-static | 21.187 | 0.041016 | 0.045166 | 0.078125 | 0.129883 | 0.001018 | 0.036633 | 0.000000 | 9 | 377 |
| fsharp-jit | 21.644 | 0.041324 | 0.046686 | 0.073391 | 0.117673 | 0.001055 | 0.037728 | 0.000000 | 9 | 377 |
| fsharp-aot-shared | 21.233 | 0.040974 | 0.048267 | 0.064046 | 0.091381 | 0.000970 | 0.040050 | 0.000000 | 9 | 377 |
| fsharp-aot-static | 21.284 | 0.041180 | 0.044956 | 0.072437 | 0.110587 | 0.000958 | 0.037320 | 0.000000 | 9 | 377 |

## End-to-end latency

Label update and editor append each complete with Rdraw_frame; this is API-to-frame, not input-to-photon.

| Variant | label p50 (ms) | label p95 (ms) | label p99 (ms) | append 10k (ms) | append bytes | append+frame p50 (ms) | append+frame p95 (ms) | append+frame p99 (ms) | append+frame bytes | append 10k after 50 KiB (ms) | 50 KiB append bytes | 50 KiB append+frame p50 (ms) | 50 KiB append+frame p95 (ms) | 50 KiB append+frame p99 (ms) | 50 KiB append+frame bytes |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| c-direct | 0.042540 | 0.059791 | 0.132100 | 2,145.8 | 60000 | 0.046856 | 0.061983 | 0.132345 | 1200 | 4,008.4 | 111200 | 0.595136 | 0.620934 | 0.762330 | 52400 |
| nim-shared | 0.043238 | 0.051479 | 0.124815 | 2,226.7 | 60000 | 0.047599 | 0.057350 | 0.127680 | 1200 | 4,242.3 | 111200 | 0.622242 | 0.667948 | 0.798832 | 52400 |
| nim-static | 0.045255 | 0.085082 | 0.135200 | 2,173.8 | 60000 | 0.048180 | 0.083238 | 0.134658 | 1200 | 4,032.8 | 111200 | 0.627235 | 0.734692 | 0.942227 | 52400 |
| luajit | 0.043256 | 0.072886 | 0.102157 | 2,266.1 | 60000 | 0.050148 | 0.091476 | 0.138357 | 1200 | 4,164.5 | 111200 | 0.614729 | 0.687291 | 0.760848 | 52400 |
| ocaml-dynamic | 0.040039 | 0.070801 | 0.137939 | 2,182.3 | 60000 | 0.049072 | 0.079102 | 0.137207 | 1200 | 4,061.9 | 111200 | 0.608887 | 0.737793 | 0.983887 | 52400 |
| ocaml-static | 0.042969 | 0.054199 | 0.135986 | 1,994.8 | 60000 | 0.046143 | 0.057129 | 0.127686 | 1200 | 3,758.8 | 111200 | 0.575928 | 0.594727 | 0.628906 | 52400 |
| fsharp-jit | 0.042567 | 0.052397 | 0.087462 | 2,136.3 | 60000 | 0.047146 | 0.061507 | 0.129308 | 1200 | 4,056.0 | 111200 | 0.599663 | 0.651302 | 0.802226 | 52400 |
| fsharp-aot-shared | 0.042033 | 0.080952 | 0.131290 | 2,166.8 | 60000 | 0.046077 | 0.057771 | 0.129252 | 1200 | 4,030.8 | 111200 | 0.598228 | 0.683396 | 0.801295 | 52400 |
| fsharp-aot-static | 0.041735 | 0.050864 | 0.132602 | 2,034.5 | 60000 | 0.045841 | 0.058371 | 0.129509 | 1200 | 3,679.5 | 111200 | 0.576943 | 0.600022 | 0.800277 | 52400 |

## Tables, widgets, callbacks, memory

Managed/owned delta is runtime-specific and diagnostic, not a ranking metric.

| Variant | find (ms) | table read (ms) | table add row (ms) | 10k create/destroy (ms) | callback action (ms) | progress storm (ms) | native used (MB) | native peak (MB) | native allocations | runtime alloc/owned delta (MB) |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| c-direct | 2.834 | 0.131 | 0.738 | 1.139 | 0.262 | 25.191 | 7.4 | 9.9 | 367913 | 0.0 |
| nim-shared | 2.744 | 0.295 | 0.680 | 1.161 | 0.738 | 26.746 | 7.4 | 9.9 | 367969 | 0.2 |
| nim-static | 2.681 | 0.319 | 0.725 | 1.243 | 0.883 | 25.718 | 7.4 | 10.0 | 367969 | 0.2 |
| luajit | 2.898 | 0.299 | 1.111 | 6.118 | 3.704 | 29.399 | 7.6 | 10.2 | 369326 | 0.7 |
| ocaml-dynamic | 50.676 | 4.391 | 3.625 | 7.592 | 11.243 | 77.983 | 7.6 | 10.2 | 377442 | 682.0 |
| ocaml-static | 27.513 | 1.796 | 2.518 | 3.842 | 10.479 | 68.436 | 7.6 | 10.2 | 377441 | 138.5 |
| fsharp-jit | 9.761 | 0.678 | 1.515 | 1.683 | 1.348 | 29.642 | 7.6 | 10.2 | 370357 | 112.4 |
| fsharp-aot-shared | 6.637 | 0.614 | 0.761 | 1.380 | 1.155 | 26.328 | 7.6 | 10.2 | 368017 | 112.4 |
| fsharp-aot-static | 6.442 | 0.564 | 0.758 | 1.280 | 1.180 | 25.703 | 7.6 | 10.2 | 368012 | 112.4 |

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
