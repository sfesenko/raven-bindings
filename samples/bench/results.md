# Widget-factory benchmark results

## Environment

```text
date_utc: 2026-12-01T17:47:54Z
iterations: 9
uname: Linux sub3 7.4.0-pf2 #1 SMP PREEMPT_DYNAMIC Wed, 25 Nov 2026 07:21:58 +0000 x86_64 GNU/Linux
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
libraven: /home/sfesenko/build/lua/imgui/Raven/build-shared/libraven.so
libraven_bytes: 4104192
libraven_sha256: 0721747ad181ceb891ea7a6f57413ff728204a57aaacec4cf0c63080fa2ce5ae
libraven_static: /home/sfesenko/build/lua/imgui/Raven/build/libraven.a
libraven_static_bytes: 6228208
libraven_static_sha256: 80885ef1ace188ace9e5d0fd6b0bf3e32e7d75ee71ea35d421fa76a986a1863a
```

## Summary

| Variant | Iters | Elapsed (s) | Peak RSS (MB) |
| --- | --- | --- | --- |
| c-direct | 9 | 8.050 | 21.4 |
| nim-shared | 9 | 7.690 | 21.7 |
| nim-static | 9 | 6.540 | 21.5 |
| luajit | 9 | 7.030 | 23.9 |
| ocaml-dynamic | 9 | 8.300 | 33.9 |
| ocaml-static | 9 | 7.030 | 31.5 |
| fsharp-jit | 9 | 7.080 | 64.9 |
| fsharp-aot-shared | 9 | 7.030 | 29.5 |
| fsharp-aot-static | 9 | 6.540 | 29.3 |

`c-direct` is the direct Raven C API baseline: the no-binding floor.


## Init and strings

Medians over the runs. Large text cycles 16 different 4 KiB payloads so the copy is not skipped.

| Variant | startup (ms) | xml load (ms) | text set (ms) | text get (ms) | set+get (ms) | 4 KiB set (ms) | 4 KiB get (ms) | slider set+get (ms) |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| c-direct | 23.168 | 16.851 | 7.278 | 1.273 | 8.514 | 1.975 | 0.394 | 2.532 |
| nim-shared | 22.000 | 16.000 | 9.000 | 2.000 | 12.000 | 2.000 | 1.000 | 3.000 |
| nim-static | 18.000 | 13.000 | 7.000 | 2.000 | 11.000 | 1.000 | 1.000 | 2.000 |
| luajit | 21.605 | 16.138 | 14.808 | 2.055 | 16.958 | 1.584 | 0.945 | 2.885 |
| ocaml-dynamic | 31.659 | 25.335 | 60.799 | 56.124 | 124.104 | 11.547 | 897.977 | 64.788 |
| ocaml-static | 27.211 | 21.850 | 30.732 | 13.096 | 45.083 | 4.489 | 17.721 | 25.520 |
| fsharp-jit | 53.012 | 19.200 | 11.404 | 3.657 | 14.849 | 7.046 | 9.211 | 3.700 |
| fsharp-aot-shared | 31.349 | 23.639 | 12.907 | 4.903 | 16.806 | 10.768 | 9.442 | 4.198 |
| fsharp-aot-static | 33.435 | 25.465 | 13.386 | 4.353 | 15.880 | 10.295 | 9.291 | 3.279 |

## Frame rendering

Frame timings are from the null/headless backend; render p95 is expected to be 0.

| Variant | 500 frames (ms) | p50 (ms) | p95 (ms) | p99 (ms) | max (ms) | layout p95 (ms) | paint p95 (ms) | render p95 (ms) | draw calls | widgets |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| c-direct | 27.950 | 0.053599 | 0.071116 | 0.091583 | 0.164193 | 0.001482 | 0.055437 | 0.000000 | 9 | 377 |
| nim-shared | 27.000 | 0.051268 | 0.062749 | 0.096427 | 0.127400 | 0.001244 | 0.050357 | 0.000000 | 9 | 377 |
| nim-static | 22.000 | 0.042917 | 0.051620 | 0.069129 | 0.102699 | 0.001060 | 0.039990 | 0.000000 | 9 | 377 |
| luajit | 21.688 | 0.042037 | 0.051371 | 0.078675 | 0.130454 | 0.001066 | 0.040965 | 0.000000 | 9 | 377 |
| ocaml-dynamic | 23.311 | 0.041016 | 0.052979 | 0.079834 | 0.104004 | 0.001002 | 0.042968 | 0.000000 | 9 | 377 |
| ocaml-static | 22.172 | 0.040039 | 0.049316 | 0.079102 | 0.132080 | 0.001146 | 0.042144 | 0.000000 | 9 | 377 |
| fsharp-jit | 23.002 | 0.043374 | 0.057119 | 0.082754 | 0.140923 | 0.001182 | 0.040848 | 0.000000 | 9 | 377 |
| fsharp-aot-shared | 23.259 | 0.044426 | 0.049862 | 0.080194 | 0.140083 | 0.001152 | 0.039966 | 0.000000 | 9 | 377 |
| fsharp-aot-static | 22.098 | 0.041307 | 0.051067 | 0.081676 | 0.143236 | 0.001025 | 0.039917 | 0.000000 | 9 | 377 |

## End-to-end latency

Label update and editor append each complete with Rdraw_frame; this is API-to-frame, not input-to-photon.

| Variant | label p50 (ms) | label p95 (ms) | label p99 (ms) | append 10k (ms) | append bytes | append+frame p50 (ms) | append+frame p95 (ms) | append+frame p99 (ms) | append+frame bytes | append 10k after 50 KiB (ms) | 50 KiB append bytes | 50 KiB append+frame p50 (ms) | 50 KiB append+frame p95 (ms) | 50 KiB append+frame p99 (ms) | 50 KiB append+frame bytes |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| c-direct | 0.055523 | 0.080247 | 0.121444 | 2,740.9 | 60000 | 0.058346 | 0.074751 | 0.116457 | 1200 | 5,022.9 | 111200 | 0.735432 | 0.837500 | 1.052914 | 52400 |
| nim-shared | 0.052931 | 0.072139 | 0.114007 | 2,652.0 | 60000 | 0.056374 | 0.082020 | 0.137649 | 1200 | 4,706.0 | 111200 | 0.710436 | 0.797238 | 0.933879 | 52400 |
| nim-static | 0.044786 | 0.058852 | 0.136800 | 2,201.0 | 60000 | 0.049298 | 0.078306 | 0.131677 | 1200 | 4,082.0 | 111200 | 0.620009 | 0.730383 | 0.815339 | 52400 |
| luajit | 0.043686 | 0.068539 | 0.134822 | 2,261.1 | 60000 | 0.050142 | 0.086765 | 0.133386 | 1200 | 4,259.4 | 111200 | 0.630883 | 0.696770 | 0.818132 | 52400 |
| ocaml-dynamic | 0.042969 | 0.062988 | 0.140137 | 2,307.9 | 60000 | 0.052002 | 0.066162 | 0.132080 | 1200 | 4,280.3 | 111200 | 0.632812 | 0.687744 | 0.805908 | 52400 |
| ocaml-static | 0.044922 | 0.083008 | 0.131104 | 2,223.7 | 60000 | 0.050049 | 0.063232 | 0.134033 | 1200 | 4,145.2 | 111200 | 0.622070 | 0.665039 | 0.818115 | 52400 |
| fsharp-jit | 0.044855 | 0.072737 | 0.098411 | 2,340.7 | 60000 | 0.050064 | 0.063471 | 0.140206 | 1200 | 4,350.9 | 111200 | 0.631313 | 0.682526 | 0.776505 | 52400 |
| fsharp-aot-shared | 0.044530 | 0.064992 | 0.117495 | 2,332.0 | 60000 | 0.050417 | 0.063571 | 0.132837 | 1200 | 4,267.7 | 111200 | 0.634638 | 0.685510 | 0.790586 | 52400 |
| fsharp-aot-static | 0.042584 | 0.056508 | 0.135991 | 2,115.4 | 60000 | 0.048639 | 0.076622 | 0.132492 | 1200 | 3,950.1 | 111200 | 0.620966 | 0.675361 | 0.710473 | 52400 |

## Tables, widgets, callbacks, memory

Managed/owned delta is runtime-specific and diagnostic, not a ranking metric.

| Variant | find (ms) | table read (ms) | table add row (ms) | 10k create/destroy (ms) | callback action (ms) | progress storm (ms) | native used (MB) | native peak (MB) | native allocations | runtime alloc/owned delta (MB) |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| c-direct | 3.482 | 0.164 | 0.939 | 1.434 | 0.329 | 30.425 | 7.4 | 10.0 | 367879 | 0.0 |
| nim-shared | 3.000 | 0.000 | 0.000 | 1.000 | 0.000 | 30.000 | 7.4 | 10.0 | 367920 | 0.2 |
| nim-static | 2.000 | 0.000 | 0.000 | 1.000 | 0.000 | 26.000 | 7.4 | 9.9 | 367919 | 0.2 |
| luajit | 2.815 | 0.300 | 1.366 | 1.346 | 2.967 | 28.139 | 7.6 | 10.2 | 369279 | 0.7 |
| ocaml-dynamic | 54.888 | 7.431 | 3.924 | 7.746 | 12.484 | 80.628 | 7.6 | 10.2 | 378591 | 5,332.6 |
| ocaml-static | 27.148 | 4.918 | 2.773 | 4.067 | 10.988 | 68.094 | 7.6 | 10.2 | 378590 | 154.7 |
| fsharp-jit | 7.558 | 0.701 | 1.641 | 1.752 | 1.428 | 30.688 | 7.6 | 10.2 | 370672 | 106.3 |
| fsharp-aot-shared | 6.117 | 0.657 | 0.875 | 1.483 | 1.244 | 26.981 | 7.6 | 10.2 | 368396 | 106.3 |
| fsharp-aot-static | 5.700 | 0.593 | 0.837 | 1.355 | 1.255 | 26.399 | 7.6 | 10.2 | 368444 | 106.3 |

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
