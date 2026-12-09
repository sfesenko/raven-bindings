# F# counter (Elmish)

A small MVU application built on `Raven.FSharp.Elmish`.

```sh
./run.sh                    # open the window (shared library, JIT)
./run.sh --test             # headless test
./run.sh --static           # native AOT binary with Raven linked in
./run.sh --static --test    # static headless test
```

`ui.xml` has the `count` label, the `increment` button, and the `volume`
slider. `Ui.fs` is generated from it; `run.sh` checks that the generated file
is current before building:

```sh
dotnet run --project ../../../Raven/bindings/fsharp/tools/XmlGen/XmlGen.fsproj -- \
  --input ui.xml --output Ui.fs --namespace CounterElmish --check
```

`Program.fs` defines the usual Elmish pieces:

- `Model` holds the count, the slider value, and the thread IDs used by the
  headless test;
- `update` handles `Increment`, `SetVolume`, `SliderChanged`, and the
  background `WorkerDone`;
- `view` calls `Bindings.apply` for the label, slider, and status text;
- `subscribe` receives the dispatch from `Program.Subscribe` and passes it
  explicitly to `Sub.buttonClicked`, `Sub.sliderChanged`, and the test
  `Sub.action`; there is no ambient dispatch, and the subscriptions keep no
  ambient state.

`Host.run` owns the frame loop in the real application. The headless test
drives `Host.start`/`Host.step`/`Host.stop` instead, so it can assert that
clicks update the model, a model slider write does not echo a message, a
background command is applied on the UI thread, and a text binding does not
steal focus.

The binding’s own tests are in
[`Raven/bindings/fsharp-elmish/tests`](../../../Raven/bindings/fsharp-elmish/tests):

```sh
../../../Raven/bindings/fsharp-elmish/tests/run.sh
```
