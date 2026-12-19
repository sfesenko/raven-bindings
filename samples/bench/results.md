# Widget-factory benchmark results

## Environment

```text
date_utc: 2026-12-19T13:12:54Z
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
| c-direct | 9 | 6.190 | 22.0 |
| nim-shared | 9 | 6.230 | 22.3 |
| nim-static | 9 | 5.800 | 21.6 |
| luajit | 9 | 6.290 | 25.0 |
| ocaml-dynamic | 9 | 6.550 | 36.2 |
| ocaml-static | 9 | 6.530 | 32.0 |
| fsharp-jit | 9 | 6.560 | 65.3 |
| fsharp-aot-shared | 9 | 6.790 | 30.3 |
| fsharp-aot-static | 9 | 6.030 | 29.8 |

`c-direct` is the direct Raven C API baseline: the no-binding floor.

## Binding cost relative to C

Median runtime divided by the `c-direct` median for the same metric. 1.00x is the direct C floor; higher is binding or runtime overhead. `n/a` means the C baseline or the variant result was zero or missing.

| Variant | startup | text set+get | 4 KiB get | frame p95 | label p95 | append+frame p95 | find | callback action |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| c-direct | 1.00x | 1.00x | 1.00x | 1.00x | 1.00x | 1.00x | 1.00x | 1.00x |
| nim-shared | 1.01x | 1.56x | 4.14x | 1.01x | 1.44x | 0.82x | 0.99x | 2.88x |
| nim-static | 1.03x | 1.55x | 4.11x | 1.02x | 1.06x | 0.98x | 0.91x | 3.24x |
| luajit | 1.05x | 2.51x | 2.95x | 0.96x | 1.29x | 1.20x | 1.00x | 14.39x |
| ocaml-dynamic | 1.69x | 13.59x | 61.67x | 0.93x | 1.31x | 1.01x | 17.69x | 44.70x |
| ocaml-static | 1.48x | 6.47x | 54.10x | 1.09x | 1.18x | 0.88x | 7.64x | 43.25x |
| fsharp-jit | 3.00x | 2.09x | 27.44x | 1.09x | 1.49x | 0.90x | 3.49x | 5.14x |
| fsharp-aot-shared | 1.81x | 2.48x | 29.28x | 1.03x | 1.08x | 0.96x | 2.47x | 4.51x |
| fsharp-aot-static | 1.10x | 2.32x | 28.41x | 1.01x | 1.33x | 1.00x | 2.28x | 4.57x |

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
| c-direct | 18.428 | 13.493 | 5.832 | 1.040 | 6.616 | 1.646 | 0.314 | 2.017 |
| nim-shared | 18.618 | 13.628 | 7.801 | 2.095 | 10.327 | 1.727 | 1.301 | 2.921 |
| nim-static | 18.978 | 13.764 | 7.962 | 2.004 | 10.224 | 1.632 | 1.291 | 2.606 |
| luajit | 19.311 | 14.109 | 14.670 | 1.987 | 16.625 | 1.573 | 0.925 | 2.770 |
| ocaml-dynamic | 31.213 | 25.305 | 58.531 | 28.764 | 89.895 | 10.545 | 19.364 | 60.777 |
| ocaml-static | 27.216 | 21.671 | 30.416 | 12.507 | 42.810 | 4.400 | 16.988 | 23.670 |
| fsharp-jit | 55.283 | 19.203 | 10.607 | 3.178 | 13.814 | 6.705 | 8.617 | 3.407 |
| fsharp-aot-shared | 33.378 | 25.095 | 13.615 | 4.744 | 16.414 | 10.505 | 9.195 | 4.021 |
| fsharp-aot-static | 20.225 | 14.586 | 12.125 | 4.246 | 15.326 | 10.079 | 8.921 | 3.189 |

## Frame rendering

Frame timings are from the null/headless backend; render p95 is expected to be 0.

| Variant | 500 frames (ms) | p50 (ms) | p95 (ms) | p99 (ms) | max (ms) | layout p95 (ms) | paint p95 (ms) | render p95 (ms) | draw calls | widgets |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| c-direct | 20.813 | 0.040841 | 0.044097 | 0.077315 | 0.082935 | 0.000988 | 0.035496 | 0.000000 | 9 | 377 |
| nim-shared | 21.186 | 0.041106 | 0.044434 | 0.061494 | 0.080646 | 0.000962 | 0.036538 | 0.000000 | 9 | 377 |
| nim-static | 21.328 | 0.040630 | 0.045000 | 0.076359 | 0.079858 | 0.000939 | 0.036071 | 0.000000 | 9 | 377 |
| luajit | 20.702 | 0.040669 | 0.042339 | 0.047193 | 0.067018 | 0.000983 | 0.035305 | 0.000000 | 9 | 377 |
| ocaml-dynamic | 19.852 | 0.037109 | 0.041016 | 0.073730 | 0.170166 | 0.000911 | 0.036963 | 0.000000 | 9 | 377 |
| ocaml-static | 21.256 | 0.040039 | 0.048096 | 0.077148 | 0.132080 | 0.001006 | 0.038696 | 0.000000 | 9 | 377 |
| fsharp-jit | 21.164 | 0.040365 | 0.048212 | 0.075662 | 0.088305 | 0.000960 | 0.038015 | 0.000000 | 9 | 377 |
| fsharp-aot-shared | 21.325 | 0.041208 | 0.045440 | 0.077131 | 0.114541 | 0.000974 | 0.037561 | 0.000000 | 9 | 377 |
| fsharp-aot-static | 21.018 | 0.040776 | 0.044391 | 0.052936 | 0.083213 | 0.001031 | 0.036035 | 0.000000 | 9 | 377 |

## End-to-end latency

Label update and editor append each complete with Rdraw_frame; this is API-to-frame, not input-to-photon.

| Variant | label p50 (ms) | label p95 (ms) | label p99 (ms) | append 10k (ms) | append bytes | append+frame p50 (ms) | append+frame p95 (ms) | append+frame p99 (ms) | append+frame bytes | append 10k after 50 KiB (ms) | 50 KiB append bytes | 50 KiB append+frame p50 (ms) | 50 KiB append+frame p95 (ms) | 50 KiB append+frame p99 (ms) | 50 KiB append+frame bytes |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| c-direct | 0.042269 | 0.047497 | 0.132888 | 2,088.8 | 60000 | 0.045034 | 0.067017 | 0.128516 | 1200 | 3,865.4 | 111200 | 0.582985 | 0.669118 | 0.801328 | 52400 |
| nim-shared | 0.041949 | 0.068382 | 0.134070 | 2,101.2 | 60000 | 0.045531 | 0.054897 | 0.127380 | 1200 | 3,899.0 | 111200 | 0.583457 | 0.625251 | 0.790036 | 52400 |
| nim-static | 0.041346 | 0.050210 | 0.131830 | 1,945.5 | 60000 | 0.044838 | 0.065726 | 0.127326 | 1200 | 3,620.2 | 111200 | 0.565049 | 0.617527 | 0.771495 | 52400 |
| luajit | 0.042478 | 0.061276 | 0.089307 | 2,068.3 | 60000 | 0.046546 | 0.080624 | 0.127315 | 1200 | 3,862.3 | 111200 | 0.584367 | 0.648190 | 0.822735 | 52400 |
| ocaml-dynamic | 0.039062 | 0.062012 | 0.114014 | 2,058.8 | 60000 | 0.047852 | 0.067871 | 0.128174 | 1200 | 3,846.9 | 111200 | 0.583008 | 0.612061 | 0.688965 | 52400 |
| ocaml-static | 0.041992 | 0.055908 | 0.136963 | 2,106.2 | 60000 | 0.049072 | 0.059082 | 0.130127 | 1200 | 3,903.5 | 111200 | 0.601074 | 0.748291 | 0.829834 | 52400 |
| fsharp-jit | 0.041550 | 0.070908 | 0.099545 | 2,119.4 | 60000 | 0.045479 | 0.060325 | 0.128584 | 1200 | 3,913.6 | 111200 | 0.586178 | 0.732102 | 0.853745 | 52400 |
| fsharp-aot-shared | 0.042169 | 0.051266 | 0.135761 | 2,215.4 | 60000 | 0.049541 | 0.064148 | 0.128451 | 1200 | 4,106.4 | 111200 | 0.598093 | 0.705556 | 0.847934 | 52400 |
| fsharp-aot-static | 0.041338 | 0.063166 | 0.097052 | 1,949.7 | 60000 | 0.047083 | 0.066782 | 0.125787 | 1200 | 3,638.8 | 111200 | 0.576225 | 0.624245 | 0.768882 | 52400 |

## Tables, widgets, callbacks, memory

Managed/owned delta is runtime-specific and diagnostic, not a ranking metric.

| Variant | find (ms) | table read (ms) | table add row (ms) | 10k create/destroy (ms) | callback action (ms) | progress storm (ms) | native used (MB) | native peak (MB) | native allocations | runtime alloc/owned delta (MB) |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| c-direct | 2.760 | 0.131 | 0.730 | 1.129 | 0.256 | 25.153 | 7.4 | 9.9 | 367911 | 0.0 |
| nim-shared | 2.738 | 0.292 | 0.676 | 1.134 | 0.738 | 26.031 | 7.4 | 9.9 | 367984 | 0.2 |
| nim-static | 2.522 | 0.296 | 0.680 | 1.150 | 0.828 | 25.996 | 7.4 | 9.9 | 367969 | 0.2 |
| luajit | 2.749 | 0.269 | 0.830 | 5.929 | 3.685 | 26.721 | 7.6 | 10.2 | 369314 | 0.7 |
| ocaml-dynamic | 48.832 | 4.184 | 3.496 | 7.033 | 11.443 | 80.093 | 7.6 | 10.2 | 377449 | 686.1 |
| ocaml-static | 21.094 | 1.624 | 2.552 | 4.151 | 11.072 | 67.938 | 7.6 | 10.2 | 377450 | 141.3 |
| fsharp-jit | 9.620 | 0.680 | 1.475 | 1.591 | 1.316 | 29.581 | 7.6 | 10.2 | 370358 | 112.4 |
| fsharp-aot-shared | 6.819 | 0.619 | 0.767 | 1.386 | 1.154 | 28.379 | 7.6 | 10.2 | 368016 | 112.4 |
| fsharp-aot-static | 6.299 | 0.558 | 0.747 | 1.290 | 1.169 | 28.039 | 7.6 | 10.2 | 368012 | 112.4 |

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
