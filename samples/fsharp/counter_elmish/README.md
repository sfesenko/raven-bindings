# F# counter (Elmish)

A small MVU application built on `Raven.FSharp.Elmish`.

```sh
./run.sh                    # open the window (shared library, JIT)
./run.sh --test             # headless test
./run.sh --static           # native AOT binary with Raven linked in
./run.sh --static --test    # static headless test
```

`ui.xml` has the `count` label, the `increment` button and the `volume` slider.
`Ui.fs` is generated from it; `run.sh` checks that the generated file is
current before building:

```sh
dotnet run --project ../../../bindings/fsharp/tools/XmlGen/XmlGen.fsproj -- \
  --input ui.xml --output Ui.fs --namespace CounterElmish --check
```

`Program.fs` defines the Elmish pieces: `Model` holds the count, slider value
and test thread IDs; `update` handles clicks, slider changes and the background
`WorkerDone`; `view` calls `Bindings.apply`; `subscribe` passes the dispatch
explicitly to the `Sub` subscriptions.

`Host.run` owns the frame loop. The headless test drives
`Host.start`/`Host.step`/`Host.stop` and checks that clicks update the model, a
model slider write does not echo a message, a background command is applied on
the UI thread, and a text binding does not steal focus.

The binding’s own tests are in
[`bindings/fsharp-elmish/tests`](../../../bindings/fsharp-elmish/tests):

```sh
../../../bindings/fsharp-elmish/tests/run.sh
```
