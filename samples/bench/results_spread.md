# Run-to-run spread

CV is the population standard deviation divided by the mean, in percent.

| Variant | Metric | Min | Median | P95 | Max | CV % |
| --- | --- | ---: | ---: | ---: | ---: | ---: |
| c-direct | startup (ms) | 21.545 | 23.168 | 26.358 | 26.358 | 5.71 |
| c-direct | text set+get (ms) | 8.228 | 8.514 | 9.345 | 9.345 | 4.06 |
| c-direct | frame p95 (ms) | 0.059722 | 0.071116 | 0.133495 | 0.133495 | 29.45 |
| c-direct | label p95 (ms) | 0.061332 | 0.080247 | 0.116478 | 0.116478 | 18.79 |
| c-direct | append+frame p95 (ms) | 0.065976 | 0.074751 | 0.102240 | 0.102240 | 13.72 |
| c-direct | 50 KiB append+frame p95 (ms) | 0.797273 | 0.837500 | 1.279264 | 1.279264 | 15.80 |
| c-direct | callback action (ms) | 0.307 | 0.329 | 0.382 | 0.382 | 6.59 |
| c-direct | progress storm (ms) | 29.247 | 30.425 | 36.896 | 36.896 | 6.93 |
| nim-shared | startup (ms) | 18.000 | 22.000 | 23.000 | 23.000 | 6.63 |
| nim-shared | text set+get (ms) | 11.000 | 12.000 | 13.000 | 13.000 | 5.41 |
| nim-shared | frame p95 (ms) | 0.056066 | 0.062749 | 0.133976 | 0.133976 | 31.94 |
| nim-shared | label p95 (ms) | 0.059510 | 0.072139 | 0.090610 | 0.090610 | 15.24 |
| nim-shared | append+frame p95 (ms) | 0.072113 | 0.082020 | 0.097515 | 0.097515 | 11.79 |
| nim-shared | 50 KiB append+frame p95 (ms) | 0.706628 | 0.797238 | 1.245326 | 1.245326 | 18.69 |
| nim-shared | callback action (ms) | 0.000 | 0.000 | 0.000 | 0.000 | 0.00 |
| nim-shared | progress storm (ms) | 25.000 | 30.000 | 33.000 | 33.000 | 7.76 |
| nim-static | startup (ms) | 18.000 | 18.000 | 21.000 | 21.000 | 6.68 |
| nim-static | text set+get (ms) | 10.000 | 11.000 | 12.000 | 12.000 | 5.83 |
| nim-static | frame p95 (ms) | 0.047358 | 0.051620 | 0.091456 | 0.091456 | 23.27 |
| nim-static | label p95 (ms) | 0.047756 | 0.058852 | 0.106611 | 0.106611 | 29.05 |
| nim-static | append+frame p95 (ms) | 0.059986 | 0.078306 | 0.109426 | 0.109426 | 18.57 |
| nim-static | 50 KiB append+frame p95 (ms) | 0.627783 | 0.730383 | 0.747147 | 0.747147 | 6.45 |
| nim-static | callback action (ms) | 0.000 | 0.000 | 0.000 | 0.000 | 0.00 |
| nim-static | progress storm (ms) | 24.000 | 26.000 | 31.000 | 31.000 | 7.96 |
| luajit | startup (ms) | 18.536 | 21.605 | 31.708 | 31.708 | 22.47 |
| luajit | text set+get (ms) | 16.563 | 16.958 | 44.202 | 44.202 | 42.70 |
| luajit | frame p95 (ms) | 0.043007 | 0.051371 | 0.116428 | 0.116428 | 37.57 |
| luajit | label p95 (ms) | 0.056753 | 0.068539 | 0.127138 | 0.127138 | 27.58 |
| luajit | append+frame p95 (ms) | 0.067149 | 0.086765 | 0.107411 | 0.107411 | 15.83 |
| luajit | 50 KiB append+frame p95 (ms) | 0.665988 | 0.696770 | 1.307573 | 1.307573 | 24.64 |
| luajit | callback action (ms) | 2.777 | 2.967 | 3.539 | 3.539 | 7.30 |
| luajit | progress storm (ms) | 25.929 | 28.139 | 34.985 | 34.985 | 9.30 |
| ocaml-dynamic | startup (ms) | 25.824 | 31.659 | 40.259 | 40.259 | 19.12 |
| ocaml-dynamic | text set+get (ms) | 116.299 | 124.104 | 190.330 | 190.330 | 16.25 |
| ocaml-dynamic | frame p95 (ms) | 0.043945 | 0.052979 | 0.057129 | 0.057129 | 8.96 |
| ocaml-dynamic | label p95 (ms) | 0.051025 | 0.062988 | 0.103027 | 0.103027 | 24.20 |
| ocaml-dynamic | append+frame p95 (ms) | 0.061768 | 0.066162 | 0.104004 | 0.104004 | 20.08 |
| ocaml-dynamic | 50 KiB append+frame p95 (ms) | 0.666016 | 0.687744 | 0.982178 | 0.982178 | 13.24 |
| ocaml-dynamic | callback action (ms) | 12.102 | 12.484 | 16.971 | 16.971 | 12.05 |
| ocaml-dynamic | progress storm (ms) | 74.391 | 80.628 | 109.238 | 109.238 | 12.22 |
| ocaml-static | startup (ms) | 25.871 | 27.211 | 38.919 | 38.919 | 16.98 |
| ocaml-static | text set+get (ms) | 42.751 | 45.083 | 50.413 | 50.413 | 4.80 |
| ocaml-static | frame p95 (ms) | 0.042969 | 0.049316 | 0.068115 | 0.068115 | 14.61 |
| ocaml-static | label p95 (ms) | 0.056885 | 0.083008 | 0.112061 | 0.112061 | 21.73 |
| ocaml-static | append+frame p95 (ms) | 0.059326 | 0.063232 | 0.089844 | 0.089844 | 15.56 |
| ocaml-static | 50 KiB append+frame p95 (ms) | 0.633057 | 0.665039 | 0.836182 | 0.836182 | 9.11 |
| ocaml-static | callback action (ms) | 10.483 | 10.988 | 12.596 | 12.596 | 5.08 |
| ocaml-static | progress storm (ms) | 62.111 | 68.094 | 72.173 | 72.173 | 4.49 |
| fsharp-jit | startup (ms) | 49.922 | 53.012 | 56.551 | 56.551 | 3.98 |
| fsharp-jit | text set+get (ms) | 13.553 | 14.849 | 16.185 | 16.185 | 5.66 |
| fsharp-jit | frame p95 (ms) | 0.048909 | 0.057119 | 0.067820 | 0.067820 | 11.74 |
| fsharp-jit | label p95 (ms) | 0.053688 | 0.072737 | 0.091402 | 0.091402 | 18.41 |
| fsharp-jit | append+frame p95 (ms) | 0.060437 | 0.063471 | 0.087669 | 0.087669 | 15.78 |
| fsharp-jit | 50 KiB append+frame p95 (ms) | 0.643661 | 0.682526 | 1.395050 | 1.395050 | 29.16 |
| fsharp-jit | callback action (ms) | 1.273 | 1.428 | 2.291 | 2.291 | 19.33 |
| fsharp-jit | progress storm (ms) | 27.891 | 30.688 | 37.731 | 37.731 | 8.37 |
| fsharp-aot-shared | startup (ms) | 19.432 | 31.349 | 34.505 | 34.505 | 23.12 |
| fsharp-aot-shared | text set+get (ms) | 16.267 | 16.806 | 17.776 | 17.776 | 3.07 |
| fsharp-aot-shared | frame p95 (ms) | 0.047076 | 0.049862 | 0.079753 | 0.079753 | 18.02 |
| fsharp-aot-shared | label p95 (ms) | 0.052216 | 0.064992 | 0.086197 | 0.086197 | 15.75 |
| fsharp-aot-shared | append+frame p95 (ms) | 0.058009 | 0.063571 | 0.085009 | 0.085009 | 13.58 |
| fsharp-aot-shared | 50 KiB append+frame p95 (ms) | 0.648709 | 0.685510 | 0.740400 | 0.740400 | 4.34 |
| fsharp-aot-shared | callback action (ms) | 1.124 | 1.244 | 1.427 | 1.427 | 7.30 |
| fsharp-aot-shared | progress storm (ms) | 25.936 | 26.981 | 29.689 | 29.689 | 5.22 |
| fsharp-aot-static | startup (ms) | 19.475 | 33.435 | 35.422 | 35.422 | 18.88 |
| fsharp-aot-static | text set+get (ms) | 15.014 | 15.880 | 18.133 | 18.133 | 5.23 |
| fsharp-aot-static | frame p95 (ms) | 0.044776 | 0.051067 | 0.070648 | 0.070648 | 14.33 |
| fsharp-aot-static | label p95 (ms) | 0.050078 | 0.056508 | 0.083435 | 0.083435 | 16.47 |
| fsharp-aot-static | append+frame p95 (ms) | 0.056447 | 0.076622 | 0.107315 | 0.107315 | 20.34 |
| fsharp-aot-static | 50 KiB append+frame p95 (ms) | 0.618171 | 0.675361 | 0.802809 | 0.802809 | 9.31 |
| fsharp-aot-static | callback action (ms) | 1.188 | 1.255 | 1.340 | 1.340 | 3.52 |
| fsharp-aot-static | progress storm (ms) | 25.591 | 26.399 | 29.357 | 29.357 | 5.57 |
