# Run-to-run spread

CV is the population standard deviation divided by the mean, in percent.

| Variant | Metric | Min | Median | P95 | Max | CV % |
| --- | --- | ---: | ---: | ---: | ---: | ---: |
| c-direct | startup (ms) | 18.289 | 18.428 | 18.919 | 18.919 | 1.03 |
| c-direct | text set+get (ms) | 6.570 | 6.616 | 6.863 | 6.863 | 1.58 |
| c-direct | frame p95 (ms) | 0.043533 | 0.044097 | 0.071959 | 0.071959 | 19.89 |
| c-direct | label p95 (ms) | 0.046494 | 0.047497 | 0.078988 | 0.078988 | 20.99 |
| c-direct | append+frame p95 (ms) | 0.053703 | 0.067017 | 0.082822 | 0.082822 | 15.79 |
| c-direct | 50 KiB append+frame p95 (ms) | 0.608742 | 0.669118 | 0.701736 | 0.701736 | 5.47 |
| c-direct | callback action (ms) | 0.248 | 0.256 | 0.266 | 0.266 | 2.38 |
| c-direct | progress storm (ms) | 22.864 | 25.153 | 25.712 | 25.712 | 5.05 |
| nim-shared | startup (ms) | 18.385 | 18.618 | 19.335 | 19.335 | 1.52 |
| nim-shared | text set+get (ms) | 10.235 | 10.327 | 10.546 | 10.546 | 0.89 |
| nim-shared | frame p95 (ms) | 0.042983 | 0.044434 | 0.063704 | 0.063704 | 12.86 |
| nim-shared | label p95 (ms) | 0.046688 | 0.068382 | 0.092471 | 0.092471 | 25.41 |
| nim-shared | append+frame p95 (ms) | 0.053298 | 0.054897 | 0.084732 | 0.084732 | 19.67 |
| nim-shared | 50 KiB append+frame p95 (ms) | 0.602914 | 0.625251 | 0.762851 | 0.762851 | 7.15 |
| nim-shared | callback action (ms) | 0.713 | 0.738 | 0.834 | 0.834 | 5.03 |
| nim-shared | progress storm (ms) | 23.463 | 26.031 | 26.805 | 26.805 | 5.19 |
| nim-static | startup (ms) | 18.442 | 18.978 | 28.210 | 28.210 | 14.74 |
| nim-static | text set+get (ms) | 10.017 | 10.224 | 11.390 | 11.390 | 3.86 |
| nim-static | frame p95 (ms) | 0.042791 | 0.045000 | 0.061084 | 0.061084 | 13.08 |
| nim-static | label p95 (ms) | 0.045959 | 0.050210 | 0.079838 | 0.079838 | 21.59 |
| nim-static | append+frame p95 (ms) | 0.052194 | 0.065726 | 0.088741 | 0.088741 | 16.92 |
| nim-static | 50 KiB append+frame p95 (ms) | 0.578335 | 0.617527 | 0.770307 | 0.770307 | 9.36 |
| nim-static | callback action (ms) | 0.776 | 0.828 | 0.890 | 0.890 | 4.30 |
| nim-static | progress storm (ms) | 23.128 | 25.996 | 26.600 | 26.600 | 5.35 |
| luajit | startup (ms) | 18.874 | 19.311 | 30.263 | 30.263 | 20.57 |
| luajit | text set+get (ms) | 16.052 | 16.625 | 18.093 | 18.093 | 3.23 |
| luajit | frame p95 (ms) | 0.041912 | 0.042339 | 0.053348 | 0.053348 | 7.87 |
| luajit | label p95 (ms) | 0.047295 | 0.061276 | 0.083206 | 0.083206 | 18.95 |
| luajit | append+frame p95 (ms) | 0.054543 | 0.080624 | 0.091774 | 0.091774 | 16.00 |
| luajit | 50 KiB append+frame p95 (ms) | 0.613222 | 0.648190 | 0.747879 | 0.747879 | 6.78 |
| luajit | callback action (ms) | 3.407 | 3.685 | 3.879 | 3.879 | 3.70 |
| luajit | progress storm (ms) | 25.748 | 26.721 | 29.185 | 29.185 | 4.98 |
| ocaml-dynamic | startup (ms) | 25.536 | 31.213 | 41.930 | 41.930 | 20.07 |
| ocaml-dynamic | text set+get (ms) | 87.804 | 89.895 | 91.948 | 91.948 | 1.21 |
| ocaml-dynamic | frame p95 (ms) | 0.038818 | 0.041016 | 0.074951 | 0.074951 | 23.27 |
| ocaml-dynamic | label p95 (ms) | 0.044189 | 0.062012 | 0.093994 | 0.093994 | 25.62 |
| ocaml-dynamic | append+frame p95 (ms) | 0.055176 | 0.067871 | 0.097900 | 0.097900 | 19.07 |
| ocaml-dynamic | 50 KiB append+frame p95 (ms) | 0.597168 | 0.612061 | 0.706055 | 0.706055 | 6.38 |
| ocaml-dynamic | callback action (ms) | 11.110 | 11.443 | 11.513 | 11.513 | 1.19 |
| ocaml-dynamic | progress storm (ms) | 74.532 | 80.093 | 86.669 | 86.669 | 4.31 |
| ocaml-static | startup (ms) | 25.264 | 27.216 | 106.428 | 106.428 | 65.41 |
| ocaml-static | text set+get (ms) | 40.600 | 42.810 | 106.549 | 106.549 | 45.54 |
| ocaml-static | frame p95 (ms) | 0.040283 | 0.048096 | 0.153076 | 0.153076 | 51.94 |
| ocaml-static | label p95 (ms) | 0.045898 | 0.055908 | 0.120117 | 0.120117 | 39.09 |
| ocaml-static | append+frame p95 (ms) | 0.053955 | 0.059082 | 0.145020 | 0.145020 | 37.55 |
| ocaml-static | 50 KiB append+frame p95 (ms) | 0.626953 | 0.748291 | 4.376709 | 4.376709 | 98.30 |
| ocaml-static | callback action (ms) | 10.578 | 11.072 | 55.022 | 55.022 | 86.94 |
| ocaml-static | progress storm (ms) | 61.968 | 67.938 | 269.498 | 269.498 | 68.41 |
| fsharp-jit | startup (ms) | 50.610 | 55.283 | 107.300 | 107.300 | 27.76 |
| fsharp-jit | text set+get (ms) | 13.175 | 13.814 | 13.925 | 13.925 | 1.91 |
| fsharp-jit | frame p95 (ms) | 0.043731 | 0.048212 | 0.071641 | 0.071641 | 17.84 |
| fsharp-jit | label p95 (ms) | 0.047938 | 0.070908 | 0.084848 | 0.084848 | 22.63 |
| fsharp-jit | append+frame p95 (ms) | 0.053287 | 0.060325 | 0.081723 | 0.081723 | 15.68 |
| fsharp-jit | 50 KiB append+frame p95 (ms) | 0.613221 | 0.732102 | 4.331341 | 4.331341 | 100.49 |
| fsharp-jit | callback action (ms) | 1.266 | 1.316 | 4.072 | 4.072 | 52.15 |
| fsharp-jit | progress storm (ms) | 27.112 | 29.581 | 56.931 | 56.931 | 28.17 |
| fsharp-aot-shared | startup (ms) | 20.349 | 33.378 | 72.748 | 72.748 | 48.30 |
| fsharp-aot-shared | text set+get (ms) | 15.616 | 16.414 | 60.224 | 60.224 | 62.23 |
| fsharp-aot-shared | frame p95 (ms) | 0.044442 | 0.045440 | 0.099588 | 0.099588 | 35.88 |
| fsharp-aot-shared | label p95 (ms) | 0.046480 | 0.051266 | 0.116124 | 0.116124 | 39.96 |
| fsharp-aot-shared | append+frame p95 (ms) | 0.056958 | 0.064148 | 0.143000 | 0.143000 | 34.81 |
| fsharp-aot-shared | 50 KiB append+frame p95 (ms) | 0.600379 | 0.705556 | 4.292759 | 4.292759 | 104.92 |
| fsharp-aot-shared | callback action (ms) | 1.115 | 1.154 | 5.823 | 5.823 | 87.99 |
| fsharp-aot-shared | progress storm (ms) | 25.574 | 28.379 | 105.640 | 105.640 | 68.09 |
| fsharp-aot-static | startup (ms) | 19.895 | 20.225 | 66.001 | 66.001 | 51.37 |
| fsharp-aot-static | text set+get (ms) | 14.856 | 15.326 | 17.192 | 17.192 | 4.33 |
| fsharp-aot-static | frame p95 (ms) | 0.042565 | 0.044391 | 0.056969 | 0.056969 | 8.96 |
| fsharp-aot-static | label p95 (ms) | 0.046132 | 0.063166 | 0.086301 | 0.086301 | 23.12 |
| fsharp-aot-static | append+frame p95 (ms) | 0.055114 | 0.066782 | 0.105313 | 0.105313 | 22.34 |
| fsharp-aot-static | 50 KiB append+frame p95 (ms) | 0.589155 | 0.624245 | 0.685050 | 0.685050 | 5.25 |
| fsharp-aot-static | callback action (ms) | 1.155 | 1.169 | 1.215 | 1.215 | 1.85 |
| fsharp-aot-static | progress storm (ms) | 25.628 | 28.039 | 29.026 | 29.026 | 3.92 |
