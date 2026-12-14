# Run-to-run spread

CV is the population standard deviation divided by the mean, in percent.

| Variant | Metric | Min | Median | P95 | Max | CV % |
| --- | --- | ---: | ---: | ---: | ---: | ---: |
| c-direct | startup (ms) | 18.443 | 18.583 | 19.332 | 19.332 | 1.34 |
| c-direct | text set+get (ms) | 6.591 | 6.702 | 7.035 | 7.035 | 2.13 |
| c-direct | frame p95 (ms) | 0.043915 | 0.050146 | 0.065874 | 0.065874 | 12.56 |
| c-direct | label p95 (ms) | 0.047453 | 0.059791 | 0.078997 | 0.078997 | 15.79 |
| c-direct | append+frame p95 (ms) | 0.056950 | 0.061983 | 0.084894 | 0.084894 | 15.71 |
| c-direct | 50 KiB append+frame p95 (ms) | 0.606660 | 0.620934 | 0.740849 | 0.740849 | 6.36 |
| c-direct | callback action (ms) | 0.252 | 0.262 | 0.284 | 0.284 | 3.28 |
| c-direct | progress storm (ms) | 22.931 | 25.191 | 26.157 | 26.157 | 5.51 |
| nim-shared | startup (ms) | 18.387 | 18.681 | 22.223 | 22.223 | 5.95 |
| nim-shared | text set+get (ms) | 10.435 | 10.718 | 11.377 | 11.377 | 2.36 |
| nim-shared | frame p95 (ms) | 0.044499 | 0.055492 | 0.073547 | 0.073547 | 14.58 |
| nim-shared | label p95 (ms) | 0.046556 | 0.051479 | 0.102057 | 0.102057 | 31.83 |
| nim-shared | append+frame p95 (ms) | 0.053441 | 0.057350 | 0.098467 | 0.098467 | 24.83 |
| nim-shared | 50 KiB append+frame p95 (ms) | 0.612432 | 0.667948 | 1.074507 | 1.074507 | 18.55 |
| nim-shared | callback action (ms) | 0.699 | 0.738 | 1.282 | 1.282 | 21.10 |
| nim-shared | progress storm (ms) | 24.151 | 26.746 | 31.660 | 31.660 | 10.18 |
| nim-static | startup (ms) | 19.221 | 19.697 | 21.475 | 21.475 | 3.06 |
| nim-static | text set+get (ms) | 10.721 | 11.129 | 13.194 | 13.194 | 6.12 |
| nim-static | frame p95 (ms) | 0.053584 | 0.073794 | 0.082127 | 0.082127 | 13.54 |
| nim-static | label p95 (ms) | 0.069373 | 0.085082 | 0.100307 | 0.100307 | 11.83 |
| nim-static | append+frame p95 (ms) | 0.056871 | 0.083238 | 0.094345 | 0.094345 | 14.27 |
| nim-static | 50 KiB append+frame p95 (ms) | 0.669975 | 0.734692 | 1.399060 | 1.399060 | 28.29 |
| nim-static | callback action (ms) | 0.844 | 0.883 | 0.958 | 0.958 | 3.59 |
| nim-static | progress storm (ms) | 24.662 | 25.718 | 28.032 | 28.032 | 4.54 |
| luajit | startup (ms) | 19.720 | 29.037 | 37.868 | 37.868 | 18.31 |
| luajit | text set+get (ms) | 16.588 | 16.994 | 18.478 | 18.478 | 4.10 |
| luajit | frame p95 (ms) | 0.043744 | 0.051945 | 0.077704 | 0.077704 | 20.32 |
| luajit | label p95 (ms) | 0.049009 | 0.072886 | 0.084924 | 0.084924 | 16.76 |
| luajit | append+frame p95 (ms) | 0.058487 | 0.091476 | 0.106617 | 0.106617 | 19.28 |
| luajit | 50 KiB append+frame p95 (ms) | 0.632080 | 0.687291 | 0.727601 | 0.727601 | 4.46 |
| luajit | callback action (ms) | 3.548 | 3.704 | 4.083 | 4.083 | 5.02 |
| luajit | progress storm (ms) | 26.521 | 29.399 | 29.865 | 29.865 | 4.90 |
| ocaml-dynamic | startup (ms) | 26.593 | 38.194 | 40.106 | 40.106 | 13.34 |
| ocaml-dynamic | text set+get (ms) | 90.159 | 91.940 | 95.003 | 95.003 | 1.99 |
| ocaml-dynamic | frame p95 (ms) | 0.041016 | 0.044189 | 0.046143 | 0.046143 | 3.50 |
| ocaml-dynamic | label p95 (ms) | 0.044922 | 0.070801 | 0.083008 | 0.083008 | 19.40 |
| ocaml-dynamic | append+frame p95 (ms) | 0.058350 | 0.079102 | 0.086182 | 0.086182 | 14.09 |
| ocaml-dynamic | 50 KiB append+frame p95 (ms) | 0.614014 | 0.737793 | 0.852051 | 0.852051 | 10.71 |
| ocaml-dynamic | callback action (ms) | 10.925 | 11.243 | 13.638 | 13.638 | 7.42 |
| ocaml-dynamic | progress storm (ms) | 74.061 | 77.983 | 80.930 | 80.930 | 2.87 |
| ocaml-static | startup (ms) | 25.055 | 25.950 | 89.966 | 89.966 | 55.98 |
| ocaml-static | text set+get (ms) | 41.125 | 41.607 | 43.772 | 43.772 | 2.02 |
| ocaml-static | frame p95 (ms) | 0.042969 | 0.045166 | 0.052002 | 0.052002 | 6.61 |
| ocaml-static | label p95 (ms) | 0.049805 | 0.054199 | 0.083740 | 0.083740 | 21.12 |
| ocaml-static | append+frame p95 (ms) | 0.054688 | 0.057129 | 0.085693 | 0.085693 | 18.91 |
| ocaml-static | 50 KiB append+frame p95 (ms) | 0.589111 | 0.594727 | 0.688965 | 0.688965 | 4.99 |
| ocaml-static | callback action (ms) | 10.279 | 10.479 | 10.687 | 10.687 | 1.22 |
| ocaml-static | progress storm (ms) | 63.806 | 68.436 | 69.456 | 69.456 | 3.02 |
| fsharp-jit | startup (ms) | 51.628 | 57.168 | 60.861 | 60.861 | 4.90 |
| fsharp-jit | text set+get (ms) | 13.067 | 13.539 | 14.284 | 14.284 | 2.53 |
| fsharp-jit | frame p95 (ms) | 0.043954 | 0.046686 | 0.068239 | 0.068239 | 14.59 |
| fsharp-jit | label p95 (ms) | 0.047678 | 0.052397 | 0.079257 | 0.079257 | 17.22 |
| fsharp-jit | append+frame p95 (ms) | 0.053762 | 0.061507 | 0.094410 | 0.094410 | 20.04 |
| fsharp-jit | 50 KiB append+frame p95 (ms) | 0.616058 | 0.651302 | 0.750064 | 0.750064 | 5.69 |
| fsharp-jit | callback action (ms) | 1.286 | 1.348 | 1.375 | 1.375 | 2.32 |
| fsharp-jit | progress storm (ms) | 26.977 | 29.642 | 30.893 | 30.893 | 5.23 |
| fsharp-aot-shared | startup (ms) | 19.311 | 26.860 | 33.770 | 33.770 | 23.01 |
| fsharp-aot-shared | text set+get (ms) | 15.878 | 16.320 | 17.227 | 17.227 | 2.43 |
| fsharp-aot-shared | frame p95 (ms) | 0.044392 | 0.048267 | 0.059959 | 0.059959 | 8.97 |
| fsharp-aot-shared | label p95 (ms) | 0.048922 | 0.080952 | 0.083844 | 0.083844 | 15.01 |
| fsharp-aot-shared | append+frame p95 (ms) | 0.053770 | 0.057771 | 0.085411 | 0.085411 | 17.70 |
| fsharp-aot-shared | 50 KiB append+frame p95 (ms) | 0.595211 | 0.683396 | 0.773980 | 0.773980 | 8.55 |
| fsharp-aot-shared | callback action (ms) | 1.137 | 1.155 | 1.351 | 1.351 | 5.58 |
| fsharp-aot-shared | progress storm (ms) | 25.740 | 26.328 | 29.031 | 29.031 | 4.81 |
| fsharp-aot-static | startup (ms) | 18.785 | 32.868 | 33.814 | 33.814 | 24.77 |
| fsharp-aot-static | text set+get (ms) | 14.780 | 15.234 | 15.849 | 15.849 | 1.88 |
| fsharp-aot-static | frame p95 (ms) | 0.044329 | 0.044956 | 0.064645 | 0.064645 | 14.67 |
| fsharp-aot-static | label p95 (ms) | 0.046464 | 0.050864 | 0.084442 | 0.084442 | 26.33 |
| fsharp-aot-static | append+frame p95 (ms) | 0.053369 | 0.058371 | 0.085484 | 0.085484 | 17.08 |
| fsharp-aot-static | 50 KiB append+frame p95 (ms) | 0.590003 | 0.600022 | 0.740752 | 0.740752 | 7.63 |
| fsharp-aot-static | callback action (ms) | 1.149 | 1.180 | 1.958 | 1.958 | 19.54 |
| fsharp-aot-static | progress storm (ms) | 25.258 | 25.703 | 29.650 | 29.650 | 5.39 |
