# F# counter (Elmish)

A small MVU application built on `Raven.FSharp.Elmish`.

```sh
scripts/samples.sh fsharp counter_elmish                  # open the window (shared library, JIT)
scripts/samples.sh fsharp counter_elmish --test           # headless test
scripts/samples.sh fsharp counter_elmish --static         # native AOT binary with Raven linked in
scripts/samples.sh fsharp counter_elmish --static --test  # static headless test
```

Run from the repository root.

`ui.xml` has the `count` label, the `increment` button and the `volume` slider.
`Ui.fs` is generated from it; the runner checks that the generated file is
current before building:

```sh
dotnet run --project bindings/fsharp/tools/XmlGen/XmlGen.fsproj -- \
  --input samples/fsharp/counter_elmish/ui.xml \
  --output samples/fsharp/counter_elmish/Ui.fs \
  --namespace CounterElmish --check
```

`Program.fs` defines the Elmish pieces: `Model` holds the count, slider value
and test thread IDs; `update` handles clicks, slider changes and the background
`WorkerDone`; `view` calls `Bindings.apply`; `subscribe` passes the dispatch
explicitly to the `Sub` subscriptions. `createProgram` is built after
`Ui.mount` and closes over the widget refs, so the sample has no module-level
mutable state.

`Host.run` owns the frame loop. The headless test drives
`Host.start`/`Host.step`/`Host.stop`, reads the live model with `Host.model`,
and checks that clicks update the model, a model slider write does not echo a
message, a background command is applied on the UI thread, and a text binding
does not steal focus.

The binding’s own tests are in
[`bindings/fsharp-elmish/tests`](../../../bindings/fsharp-elmish/tests) and run
with `scripts/test-all.sh --suite fsharp`.
