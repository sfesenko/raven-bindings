# Run-to-run spread

CV is the population standard deviation divided by the mean, in percent.

| Variant | Metric | Min | Median | P95 | Max | CV % |
| --- | --- | ---: | ---: | ---: | ---: | ---: |
| c-direct | startup (ms) | 18.337 | 18.519 | 44.662 | 44.662 | 38.45 |
| c-direct | text set+get (ms) | 6.583 | 7.038 | 16.209 | 16.209 | 37.14 |
| c-direct | frame p95 (ms) | 0.044481 | 0.046880 | 0.096567 | 0.096567 | 31.37 |
| c-direct | label p95 (ms) | 0.047433 | 0.056592 | 0.113676 | 0.113676 | 34.27 |
| c-direct | append+frame p95 (ms) | 0.054920 | 0.061012 | 0.085683 | 0.085683 | 14.77 |
| c-direct | 50 KiB append+frame p95 (ms) | 0.662709 | 0.687819 | 1.466145 | 1.466145 | 30.46 |
| c-direct | callback action (ms) | 0.254 | 0.274 | 0.486 | 0.486 | 23.70 |
| c-direct | progress storm (ms) | 22.848 | 23.169 | 33.865 | 33.865 | 13.53 |
| nim-shared | startup (ms) | 18.267 | 18.514 | 18.780 | 18.780 | 0.74 |
| nim-shared | text set+get (ms) | 10.303 | 10.455 | 10.740 | 10.740 | 1.11 |
| nim-shared | frame p95 (ms) | 0.044318 | 0.046164 | 0.048029 | 0.048029 | 2.96 |
| nim-shared | label p95 (ms) | 0.051233 | 0.055091 | 0.087102 | 0.087102 | 20.20 |
| nim-shared | append+frame p95 (ms) | 0.055998 | 0.059850 | 0.084141 | 0.084141 | 16.08 |
| nim-shared | 50 KiB append+frame p95 (ms) | 0.612617 | 0.709554 | 0.762475 | 0.762475 | 7.17 |
| nim-shared | callback action (ms) | 0.703 | 0.734 | 0.782 | 0.782 | 3.36 |
| nim-shared | progress storm (ms) | 24.098 | 24.276 | 27.047 | 27.047 | 5.13 |
| nim-static | startup (ms) | 18.515 | 18.578 | 19.003 | 19.003 | 0.86 |
| nim-static | text set+get (ms) | 10.110 | 10.268 | 10.627 | 10.627 | 1.79 |
| nim-static | frame p95 (ms) | 0.043427 | 0.045342 | 0.048357 | 0.048357 | 3.48 |
| nim-static | label p95 (ms) | 0.048132 | 0.053205 | 0.082133 | 0.082133 | 24.13 |
| nim-static | append+frame p95 (ms) | 0.053293 | 0.057163 | 0.085176 | 0.085176 | 18.41 |
| nim-static | 50 KiB append+frame p95 (ms) | 0.592179 | 0.663409 | 0.782434 | 0.782434 | 9.93 |
| nim-static | callback action (ms) | 0.790 | 0.813 | 0.832 | 0.832 | 1.51 |
| nim-static | progress storm (ms) | 23.707 | 24.327 | 26.598 | 26.598 | 4.95 |
| luajit | startup (ms) | 18.565 | 28.017 | 30.845 | 30.845 | 20.21 |
| luajit | text set+get (ms) | 16.305 | 16.627 | 16.891 | 16.891 | 1.01 |
| luajit | frame p95 (ms) | 0.042147 | 0.045993 | 0.048910 | 0.048910 | 4.61 |
| luajit | label p95 (ms) | 0.051932 | 0.074287 | 0.087585 | 0.087585 | 15.87 |
| luajit | append+frame p95 (ms) | 0.060580 | 0.081496 | 0.090596 | 0.090596 | 15.66 |
| luajit | 50 KiB append+frame p95 (ms) | 0.624025 | 0.687474 | 0.751416 | 0.751416 | 6.61 |
| luajit | callback action (ms) | 3.551 | 3.729 | 3.887 | 3.887 | 2.79 |
| luajit | progress storm (ms) | 26.141 | 26.428 | 29.113 | 29.113 | 4.69 |
| ocaml-dynamic | startup (ms) | 25.266 | 26.470 | 39.216 | 39.216 | 20.38 |
| ocaml-dynamic | text set+get (ms) | 111.238 | 114.622 | 124.078 | 124.078 | 3.00 |
| ocaml-dynamic | frame p95 (ms) | 0.040283 | 0.041992 | 0.046875 | 0.046875 | 4.65 |
| ocaml-dynamic | label p95 (ms) | 0.044189 | 0.049805 | 0.074219 | 0.074219 | 21.15 |
| ocaml-dynamic | append+frame p95 (ms) | 0.057373 | 0.084961 | 0.133789 | 0.133789 | 29.36 |
| ocaml-dynamic | 50 KiB append+frame p95 (ms) | 0.601074 | 0.648926 | 1.102783 | 1.102783 | 21.25 |
| ocaml-dynamic | callback action (ms) | 11.287 | 11.626 | 12.580 | 12.580 | 3.21 |
| ocaml-dynamic | progress storm (ms) | 74.971 | 80.706 | 107.923 | 107.923 | 11.40 |
| ocaml-static | startup (ms) | 24.669 | 26.152 | 39.489 | 39.489 | 19.74 |
| ocaml-static | text set+get (ms) | 41.725 | 42.455 | 48.452 | 48.452 | 4.86 |
| ocaml-static | frame p95 (ms) | 0.039062 | 0.043213 | 0.071045 | 0.071045 | 23.94 |
| ocaml-static | label p95 (ms) | 0.046875 | 0.062012 | 0.079834 | 0.079834 | 18.12 |
| ocaml-static | append+frame p95 (ms) | 0.056885 | 0.061035 | 0.083740 | 0.083740 | 12.90 |
| ocaml-static | 50 KiB append+frame p95 (ms) | 0.598145 | 0.705811 | 1.093994 | 1.093994 | 18.84 |
| ocaml-static | callback action (ms) | 10.340 | 10.591 | 11.499 | 11.499 | 2.89 |
| ocaml-static | progress storm (ms) | 63.377 | 69.194 | 71.083 | 71.083 | 3.12 |
| fsharp-jit | startup (ms) | 51.426 | 57.098 | 180.935 | 180.935 | 56.36 |
| fsharp-jit | text set+get (ms) | 13.085 | 13.919 | 52.656 | 52.656 | 67.59 |
| fsharp-jit | frame p95 (ms) | 0.042638 | 0.047043 | 0.101033 | 0.101033 | 31.93 |
| fsharp-jit | label p95 (ms) | 0.047669 | 0.070725 | 0.109531 | 0.109531 | 25.32 |
| fsharp-jit | append+frame p95 (ms) | 0.055971 | 0.068511 | 0.139570 | 0.139570 | 33.53 |
| fsharp-jit | 50 KiB append+frame p95 (ms) | 0.672176 | 0.730052 | 4.302908 | 4.302908 | 95.19 |
| fsharp-jit | callback action (ms) | 1.320 | 1.355 | 9.274 | 9.274 | 110.18 |
| fsharp-jit | progress storm (ms) | 26.900 | 28.612 | 53.604 | 53.604 | 25.45 |
| fsharp-aot-shared | startup (ms) | 19.082 | 20.975 | 37.268 | 37.268 | 27.26 |
| fsharp-aot-shared | text set+get (ms) | 15.969 | 16.706 | 42.475 | 42.475 | 41.46 |
| fsharp-aot-shared | frame p95 (ms) | 0.044328 | 0.053324 | 0.121148 | 0.121148 | 38.04 |
| fsharp-aot-shared | label p95 (ms) | 0.047721 | 0.080349 | 0.160351 | 0.160351 | 42.38 |
| fsharp-aot-shared | append+frame p95 (ms) | 0.055456 | 0.071527 | 1.226026 | 1.226026 | 181.81 |
| fsharp-aot-shared | 50 KiB append+frame p95 (ms) | 0.668424 | 0.709119 | 1.359966 | 1.359966 | 27.23 |
| fsharp-aot-shared | callback action (ms) | 1.154 | 1.274 | 2.337 | 2.337 | 25.50 |
| fsharp-aot-shared | progress storm (ms) | 25.821 | 28.975 | 31.924 | 31.924 | 6.21 |
| fsharp-aot-static | startup (ms) | 18.526 | 19.885 | 33.071 | 33.071 | 26.44 |
| fsharp-aot-static | text set+get (ms) | 14.988 | 15.887 | 20.916 | 20.916 | 10.55 |
| fsharp-aot-static | frame p95 (ms) | 0.043831 | 0.047695 | 0.052912 | 0.052912 | 6.98 |
| fsharp-aot-static | label p95 (ms) | 0.047443 | 0.056788 | 0.068477 | 0.068477 | 12.97 |
| fsharp-aot-static | append+frame p95 (ms) | 0.056413 | 0.065610 | 0.089352 | 0.089352 | 15.86 |
| fsharp-aot-static | 50 KiB append+frame p95 (ms) | 0.642669 | 0.768482 | 1.077112 | 1.077112 | 14.66 |
| fsharp-aot-static | callback action (ms) | 1.194 | 1.234 | 1.301 | 1.301 | 3.00 |
| fsharp-aot-static | progress storm (ms) | 25.881 | 28.230 | 28.721 | 28.721 | 3.46 |
