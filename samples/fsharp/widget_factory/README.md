# F# widget factory

A GTK-style widget factory written against the F# binding in
[`bindings/fsharp`](../../../bindings/fsharp).

The layout is `ui.xml`: three demo pages plus the docking page.

## Run

```sh
./run.sh                    # open the window
./run.sh --test             # headless test
./run.sh --bench            # benchmark
./run.sh --static           # native AOT binary with Raven linked in
./run.sh --static --test    # static headless test
./run.sh --static --bench   # static benchmark
```

`run.sh` builds the project, copies the shared Raven library beside the program
and sets `RAVEN_LIBRARY`. The binding resolves the library through
`NativeLibrary.SetDllImportResolver` and also searches the application
directory.

The sample uses typed handles and enums, `Result` for fallible operations, and
typed `on...` events returning `IDisposable`, with `Window.createFromXmlFile`
and the generated `Ui` record of `WidgetRef` fields. XmlGen also generates a
`UiAction` union; this sample binds action names as strings.
`WidgetRef` re-finds a widget when its cached handle goes stale.

`Ui.fs` is generated from `ui.xml`; `run.sh` checks that it is current:

```sh
dotnet run --project ../../../bindings/fsharp/tools/XmlGen/XmlGen.fsproj -- \
  --input ui.xml --output Ui.fs --namespace WidgetFactory --check
```

The binding’s headless tests are in
[`bindings/fsharp/tests`](../../../bindings/fsharp/tests):

```sh
../../../bindings/fsharp/tests/run.sh
```

The Elmish sample is [`../counter_elmish`](../counter_elmish). See the
[F# binding README](../../../bindings/fsharp/README.md#elmish).

## Static linking

Static linking is Native AOT only; JIT cannot link `libraven.a`.
`run.sh --static` uses
[`Raven.FSharp.Static.targets`](../../../bindings/fsharp/Raven.FSharp.Static.targets),
takes the archive from `RAVEN_STATIC_LIB` or `Raven/build-static` /
`Raven/build`, and checks that no shared Raven library is present. Linux x64 is
validated; macOS and Windows need their own AOT validation. Static archives
are not part of the NuGet package.

Both shared and static builds run the same scenarios and checksums. CI runs
only the generator check and callback unit test; run the full suite with
`scripts/test-all.sh --full`.
