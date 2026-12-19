# Widget-factory benchmark results

## Environment

```text
date_utc: 2026-12-19T15:48:40Z
iterations: 9
uname: Linux sub3 7.4.0-pf4 #1 SMP PREEMPT_DYNAMIC Tue, 08 Dec 2026 10:06:12 +0000 x86_64 GNU/Linux
cpu_model: Intel(R) Core(TM) i5-9300H CPU @ 2.40GHz
cpu_count: 8
cpu_governor: powersave
cpu_turbo: on
nim: Nim Compiler Version 2.4.4 [Linux: amd64]
luajit: LuaJIT 2.1.1795877850 -- Copyright (C) 2005-2026 Mike Pall. https://luajit.org/
ocaml: 5.4.0
dotnet: 11.0.101
dotnet_runtime: 11.0.1
fsharp_tfm: net11.0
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

| Variant | Iters | Elapsed (s) | Peak RSS (MB) | Binary (MB) | Binary stripped (MB) |
| --- | --- | --- | --- | --- | --- |
| c-direct | 9 | 6.490 | 21.4 | 0.03 | 0.03 |
| nim-shared | 9 | 6.400 | 21.8 | 0.22 | 0.18 |
| nim-static | 9 | 5.900 | 21.6 | 3.76 | 3.45 |
| luajit | 9 | 6.530 | 24.4 | 0.33 | 0.33 |
| ocaml-dynamic | 9 | 6.780 | 35.7 | 7.69 | 4.52 |
| ocaml-static | 9 | 6.280 | 32.1 | 14.21 | 9.21 |
| fsharp-jit | 9 | 6.310 | 62.9 | 94.86 | 94.86 |
| fsharp-aot-shared | 9 | 6.530 | 30.0 | 3.87 | 3.87 |
| fsharp-aot-static | 9 | 6.020 | 29.7 | 7.11 | 7.11 |

`c-direct` is the direct Raven C API baseline: the no-binding floor.

`Binary (MB)` is the size of the artifact the benchmark runs: the executable for native rows, the sample plus binding Lua sources for LuaJIT (not the interpreter), and the self-contained output directory for F# JIT (excluding PDB/XML files and `libraven.so`). Shared variants exclude the shared `libraven` library; the static F# binary includes it. `Binary stripped (MB)` measures native executables after `strip --strip-all` on a temporary copy; rows without a native executable (LuaJIT) or already stripped (F# AOT/JIT) match `Binary (MB)`.

## Binding cost relative to C

Median runtime divided by the `c-direct` median for the same metric. 1.00x is the direct C floor; higher is binding or runtime overhead. `n/a` means the C baseline or the variant result was zero or missing.

| Variant | startup | text set+get | 4 KiB get | frame p95 | label p95 | append+frame p95 | find | callback action |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| c-direct | 1.00x | 1.00x | 1.00x | 1.00x | 1.00x | 1.00x | 1.00x | 1.00x |
| nim-shared | 1.00x | 1.58x | 4.04x | 0.94x | 1.02x | 0.94x | 0.94x | 2.85x |
| nim-static | 1.01x | 1.53x | 4.05x | 0.89x | 0.93x | 0.94x | 0.86x | 3.05x |
| luajit | 1.29x | 2.45x | 2.94x | 0.87x | 1.00x | 1.29x | 0.94x | 13.86x |
| ocaml-dynamic | 1.39x | 13.30x | 59.77x | 0.79x | 0.92x | 0.95x | 16.62x | 43.32x |
| ocaml-static | 1.41x | 6.22x | 51.12x | 0.85x | 1.04x | 0.95x | 7.13x | 40.13x |
| fsharp-jit | 2.81x | 2.04x | 20.25x | 1.13x | 1.17x | 0.96x | 3.31x | 5.23x |
| fsharp-aot-shared | 1.80x | 2.33x | 25.69x | 0.88x | 0.84x | 0.96x | 2.19x | 4.16x |
| fsharp-aot-static | 1.07x | 2.27x | 25.26x | 0.88x | 0.83x | 1.21x | 2.18x | 4.41x |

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
| c-direct | 18.454 | 13.506 | 5.890 | 1.045 | 6.748 | 1.672 | 0.322 | 2.043 |
| nim-shared | 18.511 | 13.567 | 7.898 | 2.091 | 10.665 | 1.688 | 1.300 | 2.954 |
| nim-static | 18.633 | 13.611 | 7.893 | 1.998 | 10.310 | 1.606 | 1.305 | 2.640 |
| luajit | 23.892 | 17.591 | 14.674 | 2.006 | 16.531 | 1.598 | 0.948 | 2.827 |
| ocaml-dynamic | 25.711 | 19.975 | 58.241 | 28.596 | 89.738 | 10.529 | 19.247 | 60.986 |
| ocaml-static | 26.049 | 20.526 | 30.038 | 12.433 | 41.969 | 4.268 | 16.461 | 23.682 |
| fsharp-jit | 51.944 | 19.063 | 10.104 | 3.283 | 13.746 | 6.447 | 6.520 | 3.476 |
| fsharp-aot-shared | 33.294 | 24.927 | 13.674 | 4.681 | 15.722 | 6.513 | 8.271 | 3.881 |
| fsharp-aot-static | 19.675 | 14.297 | 11.957 | 4.164 | 15.344 | 6.554 | 8.133 | 3.082 |

## Frame rendering

Frame timings are from the null/headless backend; render p95 is expected to be 0.

| Variant | 500 frames (ms) | p50 (ms) | p95 (ms) | p99 (ms) | max (ms) | layout p95 (ms) | paint p95 (ms) | render p95 (ms) | draw calls | widgets |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| c-direct | 21.975 | 0.042031 | 0.050373 | 0.071798 | 0.099006 | 0.001005 | 0.040481 | 0.000000 | 9 | 377 |
| nim-shared | 21.812 | 0.041379 | 0.047170 | 0.056279 | 0.080848 | 0.000990 | 0.037408 | 0.000000 | 9 | 377 |
| nim-static | 21.204 | 0.040840 | 0.044848 | 0.074261 | 0.082782 | 0.000944 | 0.036731 | 0.000000 | 9 | 377 |
| luajit | 21.218 | 0.040180 | 0.044074 | 0.076351 | 0.128470 | 0.000952 | 0.036190 | 0.000000 | 9 | 377 |
| ocaml-dynamic | 19.966 | 0.037842 | 0.040039 | 0.062744 | 0.159912 | 0.000939 | 0.036659 | 0.000000 | 9 | 377 |
| ocaml-static | 19.892 | 0.037109 | 0.042969 | 0.071045 | 0.080811 | 0.001002 | 0.037479 | 0.000000 | 9 | 377 |
| fsharp-jit | 21.588 | 0.040660 | 0.056891 | 0.077650 | 0.114037 | 0.000980 | 0.040070 | 0.000000 | 9 | 377 |
| fsharp-aot-shared | 20.671 | 0.040289 | 0.044383 | 0.045053 | 0.052760 | 0.000956 | 0.035454 | 0.000000 | 9 | 377 |
| fsharp-aot-static | 21.012 | 0.040844 | 0.044138 | 0.048481 | 0.069754 | 0.000994 | 0.035526 | 0.000000 | 9 | 377 |

## End-to-end latency

Label update and editor append each complete with Rdraw_frame; this is API-to-frame, not input-to-photon.

| Variant | label p50 (ms) | label p95 (ms) | label p99 (ms) | append 10k (ms) | append bytes | append+frame p50 (ms) | append+frame p95 (ms) | append+frame p99 (ms) | append+frame bytes | append 10k after 50 KiB (ms) | 50 KiB append bytes | 50 KiB append+frame p50 (ms) | 50 KiB append+frame p95 (ms) | 50 KiB append+frame p99 (ms) | 50 KiB append+frame bytes |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| c-direct | 0.042504 | 0.057579 | 0.134933 | 2,208.3 | 60000 | 0.047551 | 0.060926 | 0.132088 | 1200 | 4,050.9 | 111200 | 0.593965 | 0.656442 | 0.814874 | 52400 |
| nim-shared | 0.041991 | 0.058722 | 0.119015 | 2,160.7 | 60000 | 0.046053 | 0.057303 | 0.128377 | 1200 | 4,003.6 | 111200 | 0.595305 | 0.685587 | 0.812966 | 52400 |
| nim-static | 0.041637 | 0.053518 | 0.134876 | 2,008.7 | 60000 | 0.046313 | 0.057068 | 0.128525 | 1200 | 3,687.6 | 111200 | 0.570618 | 0.611750 | 0.685525 | 52400 |
| luajit | 0.042011 | 0.057527 | 0.086095 | 2,112.4 | 60000 | 0.046228 | 0.078500 | 0.127507 | 1200 | 3,916.1 | 111200 | 0.584783 | 0.624572 | 0.680568 | 52400 |
| ocaml-dynamic | 0.040039 | 0.053223 | 0.135010 | 2,124.3 | 60000 | 0.048340 | 0.058105 | 0.127930 | 1200 | 3,940.7 | 111200 | 0.592041 | 0.631836 | 0.786133 | 52400 |
| ocaml-static | 0.039062 | 0.059814 | 0.134033 | 2,004.4 | 60000 | 0.046143 | 0.058105 | 0.129395 | 1200 | 3,733.3 | 111200 | 0.578857 | 0.666992 | 0.770996 | 52400 |
| fsharp-jit | 0.041890 | 0.067490 | 0.096413 | 2,112.8 | 60000 | 0.045706 | 0.058263 | 0.090593 | 1200 | 3,829.0 | 111200 | 0.575252 | 0.640680 | 0.753559 | 52400 |
| fsharp-aot-shared | 0.041766 | 0.048107 | 0.133744 | 2,115.4 | 60000 | 0.046201 | 0.058403 | 0.127390 | 1200 | 3,931.3 | 111200 | 0.587384 | 0.638410 | 0.786210 | 52400 |
| fsharp-aot-static | 0.041787 | 0.047662 | 0.113097 | 1,983.2 | 60000 | 0.045519 | 0.073644 | 0.128039 | 1200 | 3,659.9 | 111200 | 0.578810 | 0.617019 | 0.761479 | 52400 |

## Tables, widgets, callbacks, memory

Managed/owned delta is runtime-specific and diagnostic, not a ranking metric.

| Variant | find (ms) | table read (ms) | table add row (ms) | 10k create/destroy (ms) | callback action (ms) | progress storm (ms) | native used (MB) | native peak (MB) | native allocations | runtime alloc/owned delta (MB) |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| c-direct | 2.931 | 0.134 | 0.755 | 1.159 | 0.266 | 23.076 | 7.4 | 10.0 | 367922 | 0.0 |
| nim-shared | 2.746 | 0.297 | 0.679 | 1.126 | 0.758 | 24.094 | 7.4 | 9.9 | 367977 | 0.2 |
| nim-static | 2.522 | 0.285 | 0.682 | 1.155 | 0.811 | 24.142 | 7.4 | 10.0 | 367977 | 0.2 |
| luajit | 2.745 | 0.273 | 0.861 | 6.045 | 3.686 | 26.251 | 7.6 | 10.2 | 369324 | 0.7 |
| ocaml-dynamic | 48.699 | 4.275 | 3.517 | 7.133 | 11.522 | 75.105 | 7.6 | 10.2 | 377457 | 686.1 |
| ocaml-static | 20.896 | 1.654 | 2.477 | 4.039 | 10.674 | 62.886 | 7.6 | 10.2 | 377457 | 141.3 |
| fsharp-jit | 9.694 | 0.660 | 1.448 | 1.630 | 1.391 | 30.451 | 7.6 | 10.2 | 370399 | 112.4 |
| fsharp-aot-shared | 6.431 | 0.586 | 0.750 | 1.369 | 1.106 | 25.899 | 7.6 | 10.2 | 368042 | 112.4 |
| fsharp-aot-static | 6.378 | 0.564 | 0.750 | 1.274 | 1.174 | 26.043 | 7.6 | 10.2 | 368018 | 112.4 |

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
