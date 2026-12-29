# F# widget factory

A GTK-style widget factory written against the F# binding in
[`bindings/fsharp`](../../../bindings/fsharp).

The layout is `ui.xml`: three demo pages plus the docking page.

## Run

```sh
scripts/samples.sh fsharp widget_factory                  # open the window
scripts/samples.sh fsharp widget_factory --test           # headless test
scripts/samples.sh fsharp widget_factory --bench          # benchmark
scripts/samples.sh fsharp widget_factory --static         # native AOT binary with Raven linked in
scripts/samples.sh fsharp widget_factory --static --test  # static headless test
scripts/samples.sh fsharp widget_factory --static --bench # static benchmark
```

Run from the repository root. `scripts/samples.sh fsharp widget_factory` builds
the project, copies the shared Raven library beside the program and sets
`RAVEN_LIBRARY`. The binding resolves the library through
`NativeLibrary.SetDllImportResolver` and also searches the application
directory.

The sample uses typed handles and enums, `Result` for fallible operations, and
typed `on...` events returning `IDisposable`, with `Window.createFromXmlFile`
and the generated `Ui` record of `WidgetRef` fields. XmlGen also generates a
`UiAction` union; this sample binds action names as strings.
`WidgetRef` re-finds a widget when its cached handle goes stale.

`Ui.fs` is generated from `ui.xml`; the runner checks that it is current:

```sh
dotnet run --project bindings/fsharp/tools/XmlGen/XmlGen.fsproj -- \
  --input samples/fsharp/widget_factory/ui.xml \
  --output samples/fsharp/widget_factory/Ui.fs \
  --namespace WidgetFactory --check
```

The binding’s headless tests are in
[`bindings/fsharp/tests`](../../../bindings/fsharp/tests) and run with
`scripts/test-all.sh --suite fsharp`.

The Elmish sample is [`../counter_elmish`](../counter_elmish). See the
[F# binding README](../../../bindings/fsharp/README.md#elmish).

## Static linking

Static linking is Native AOT only; JIT cannot link `libraven.a`.
The sample runner uses `scripts/samples.sh fsharp widget_factory --static`.
It uses
[`Raven.FSharp.Static.targets`](../../../bindings/fsharp/Raven.FSharp.Static.targets),
takes the archive from `RAVEN_STATIC_LIB` or `Raven/build-static` /
`Raven/build`, and checks that no shared Raven library is present. Linux x64 is
validated; macOS and Windows need their own AOT validation. The NuGet package
ships its own static archives under `static/<rid>/`.

Both shared and static builds run the same scenarios and checksums. CI runs
the full suite with `scripts/test-all.sh --full`.
