# Run-to-run spread

CV is the population standard deviation divided by the mean, in percent.

| Variant | Metric | Min | Median | P95 | Max | CV % |
| --- | --- | ---: | ---: | ---: | ---: | ---: |
| c-direct | startup (ms) | 18.386 | 18.454 | 19.292 | 19.292 | 1.49 |
| c-direct | text set+get (ms) | 6.571 | 6.748 | 7.494 | 7.494 | 4.46 |
| c-direct | frame p95 (ms) | 0.044593 | 0.050373 | 0.061289 | 0.061289 | 9.59 |
| c-direct | label p95 (ms) | 0.046978 | 0.057579 | 0.131341 | 0.131341 | 36.88 |
| c-direct | append+frame p95 (ms) | 0.053526 | 0.060926 | 0.084001 | 0.084001 | 15.60 |
| c-direct | 50 KiB append+frame p95 (ms) | 0.596849 | 0.656442 | 0.742873 | 0.742873 | 7.27 |
| c-direct | callback action (ms) | 0.254 | 0.266 | 0.276 | 0.276 | 3.06 |
| c-direct | progress storm (ms) | 22.654 | 23.076 | 25.777 | 25.777 | 5.34 |
| nim-shared | startup (ms) | 18.293 | 18.511 | 18.776 | 18.776 | 0.86 |
| nim-shared | text set+get (ms) | 10.322 | 10.665 | 11.396 | 11.396 | 2.94 |
| nim-shared | frame p95 (ms) | 0.043946 | 0.047170 | 0.067624 | 0.067624 | 14.20 |
| nim-shared | label p95 (ms) | 0.047322 | 0.058722 | 0.078361 | 0.078361 | 19.96 |
| nim-shared | append+frame p95 (ms) | 0.053676 | 0.057303 | 0.085253 | 0.085253 | 15.35 |
| nim-shared | 50 KiB append+frame p95 (ms) | 0.595463 | 0.685587 | 0.812346 | 0.812346 | 9.64 |
| nim-shared | callback action (ms) | 0.707 | 0.758 | 0.823 | 0.823 | 4.73 |
| nim-shared | progress storm (ms) | 23.914 | 24.094 | 26.844 | 26.844 | 3.93 |
| nim-static | startup (ms) | 18.425 | 18.633 | 19.132 | 19.132 | 1.28 |
| nim-static | text set+get (ms) | 10.135 | 10.310 | 10.546 | 10.546 | 1.31 |
| nim-static | frame p95 (ms) | 0.043421 | 0.044848 | 0.075398 | 0.075398 | 20.11 |
| nim-static | label p95 (ms) | 0.045409 | 0.053518 | 0.082875 | 0.082875 | 24.14 |
| nim-static | append+frame p95 (ms) | 0.053215 | 0.057068 | 0.084449 | 0.084449 | 16.88 |
| nim-static | 50 KiB append+frame p95 (ms) | 0.587591 | 0.611750 | 0.739155 | 0.739155 | 9.10 |
| nim-static | callback action (ms) | 0.796 | 0.811 | 1.188 | 1.188 | 13.84 |
| nim-static | progress storm (ms) | 23.313 | 24.142 | 26.232 | 26.232 | 4.63 |
| luajit | startup (ms) | 18.499 | 23.892 | 30.471 | 30.471 | 21.39 |
| luajit | text set+get (ms) | 16.306 | 16.531 | 17.026 | 17.026 | 1.29 |
| luajit | frame p95 (ms) | 0.041565 | 0.044074 | 0.061007 | 0.061007 | 14.86 |
| luajit | label p95 (ms) | 0.056179 | 0.057527 | 0.077611 | 0.077611 | 11.34 |
| luajit | append+frame p95 (ms) | 0.055650 | 0.078500 | 0.095330 | 0.095330 | 16.48 |
| luajit | 50 KiB append+frame p95 (ms) | 0.602415 | 0.624572 | 0.686992 | 0.686992 | 3.94 |
| luajit | callback action (ms) | 3.549 | 3.686 | 4.045 | 4.045 | 4.30 |
| luajit | progress storm (ms) | 25.610 | 26.251 | 29.541 | 29.541 | 5.67 |
| ocaml-dynamic | startup (ms) | 25.444 | 25.711 | 37.150 | 37.150 | 16.41 |
| ocaml-dynamic | text set+get (ms) | 87.287 | 89.738 | 92.857 | 92.857 | 1.72 |
| ocaml-dynamic | frame p95 (ms) | 0.039062 | 0.040039 | 0.042969 | 0.042969 | 3.07 |
| ocaml-dynamic | label p95 (ms) | 0.045166 | 0.053223 | 0.085938 | 0.085938 | 24.83 |
| ocaml-dynamic | append+frame p95 (ms) | 0.056152 | 0.058105 | 0.078125 | 0.078125 | 10.88 |
| ocaml-dynamic | 50 KiB append+frame p95 (ms) | 0.603760 | 0.631836 | 0.735107 | 0.735107 | 7.08 |
| ocaml-dynamic | callback action (ms) | 11.403 | 11.522 | 11.720 | 11.720 | 0.93 |
| ocaml-dynamic | progress storm (ms) | 73.484 | 75.105 | 79.119 | 79.119 | 2.23 |
| ocaml-static | startup (ms) | 24.986 | 26.049 | 39.755 | 39.755 | 18.94 |
| ocaml-static | text set+get (ms) | 41.320 | 41.969 | 43.039 | 43.039 | 1.51 |
| ocaml-static | frame p95 (ms) | 0.041016 | 0.042969 | 0.054932 | 0.054932 | 10.88 |
| ocaml-static | label p95 (ms) | 0.045898 | 0.059814 | 0.086182 | 0.086182 | 23.25 |
| ocaml-static | append+frame p95 (ms) | 0.054199 | 0.058105 | 0.077148 | 0.077148 | 15.42 |
| ocaml-static | 50 KiB append+frame p95 (ms) | 0.600830 | 0.666992 | 0.729980 | 0.729980 | 6.84 |
| ocaml-static | callback action (ms) | 10.470 | 10.674 | 11.763 | 11.763 | 3.48 |
| ocaml-static | progress storm (ms) | 60.942 | 62.886 | 72.633 | 72.633 | 5.58 |
| fsharp-jit | startup (ms) | 50.839 | 51.944 | 60.438 | 60.438 | 6.25 |
| fsharp-jit | text set+get (ms) | 13.142 | 13.746 | 13.864 | 13.864 | 1.56 |
| fsharp-jit | frame p95 (ms) | 0.044491 | 0.056891 | 0.074203 | 0.074203 | 19.36 |
| fsharp-jit | label p95 (ms) | 0.048170 | 0.067490 | 0.086014 | 0.086014 | 20.56 |
| fsharp-jit | append+frame p95 (ms) | 0.054006 | 0.058263 | 0.078796 | 0.078796 | 15.95 |
| fsharp-jit | 50 KiB append+frame p95 (ms) | 0.607081 | 0.640680 | 0.768110 | 0.768110 | 7.19 |
| fsharp-jit | callback action (ms) | 1.346 | 1.391 | 1.446 | 1.446 | 2.29 |
| fsharp-jit | progress storm (ms) | 26.868 | 30.451 | 30.885 | 30.885 | 5.15 |
| fsharp-aot-shared | startup (ms) | 19.797 | 33.294 | 33.791 | 33.791 | 21.34 |
| fsharp-aot-shared | text set+get (ms) | 15.478 | 15.722 | 17.181 | 17.181 | 3.07 |
| fsharp-aot-shared | frame p95 (ms) | 0.043240 | 0.044383 | 0.044586 | 0.044586 | 1.00 |
| fsharp-aot-shared | label p95 (ms) | 0.046562 | 0.048107 | 0.087738 | 0.087738 | 27.81 |
| fsharp-aot-shared | append+frame p95 (ms) | 0.053687 | 0.058403 | 0.085093 | 0.085093 | 18.93 |
| fsharp-aot-shared | 50 KiB append+frame p95 (ms) | 0.609167 | 0.638410 | 0.744226 | 0.744226 | 6.60 |
| fsharp-aot-shared | callback action (ms) | 1.087 | 1.106 | 1.149 | 1.149 | 1.73 |
| fsharp-aot-shared | progress storm (ms) | 25.492 | 25.899 | 28.974 | 28.974 | 4.92 |
| fsharp-aot-static | startup (ms) | 18.500 | 19.675 | 36.270 | 36.270 | 29.07 |
| fsharp-aot-static | text set+get (ms) | 14.812 | 15.344 | 18.149 | 18.149 | 5.99 |
| fsharp-aot-static | frame p95 (ms) | 0.043017 | 0.044138 | 0.052699 | 0.052699 | 6.17 |
| fsharp-aot-static | label p95 (ms) | 0.046126 | 0.047662 | 0.074930 | 0.074930 | 19.42 |
| fsharp-aot-static | append+frame p95 (ms) | 0.053171 | 0.073644 | 0.085088 | 0.085088 | 17.74 |
| fsharp-aot-static | 50 KiB append+frame p95 (ms) | 0.589914 | 0.617019 | 1.187511 | 1.187511 | 26.15 |
| fsharp-aot-static | callback action (ms) | 1.156 | 1.174 | 1.240 | 1.240 | 2.16 |
| fsharp-aot-static | progress storm (ms) | 24.879 | 26.043 | 28.695 | 28.695 | 5.26 |
