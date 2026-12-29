# Raven for F#

F# bindings for Raven:

- `Raven` — typed handles, `Result<'T, RavenError>`, `voption`/`option`, `IDisposable` events.
- `Raven.Raw` — generated raw P/Invoke over the C API.

## Requirements

- .NET 11 SDK.
- NuGet package (`Raven.FSharp`) or a matching native Raven library built with CMake.
- Native AOT publishing needs a `RuntimeIdentifier`.

The binding is generated from Raven's headers and shares their ABI version.
`Core.getVersion()` returns the loaded native version. Unlike the OCaml and
LuaJIT loaders, the F# binding does not negotiate `Rget_version()` at load
time; match the native library to the package version.

## Loading

`Raven.Raw` resolves `libraven` in order:

1. `RAVEN_LIBRARY`
2. `RAVEN_LIB_DIR`
3. application directory
4. normal loader path

## Quick start

```fsharp
open Raven
open Raven.Types

match Core.init { Core.defaultInitDesc with Backend = Backend.Null; Headless = true } with
| Error error -> eprintfn "%s" (Error.toString error)
| Ok () ->
    match Window.createFromXmlFile "ui.xml" with
    | Ok window ->
        match Action.bind "quit" (fun _ _ -> Core.quit 0) with
        | Ok sub ->
            while Core.waitFrame -1.0 do ()
            sub.Dispose()
        | Error error -> eprintfn "%s" (Error.toString error)
        Window.destroy window
    | Error error -> eprintfn "%s" (Error.toString error)
    Core.shutdown ()
```

## Ownership

- Dispose owned handles: `Window`, `Widget`, `Font`, `Texture`, `Document`, `Shader`, `Resource`, `Timer`, `MediaPlayer`.
- Borrowed handles (`Widget.find`, `Window.getContent`, `Widget.getChild`, `XmlNode`, `Resources.fontGetDefault`, ...) are not disposed.
- Destroying a parent destroys its children; `Window.destroy` removes its widget subscriptions.
- Handles are structs without finalizers: call `Dispose()` or the matching destroy function.

## Events and actions

Typed events return `IDisposable` and keep the delegate alive:

```fsharp
let sub = Button.onClicked button (fun () -> save ())
sub.Dispose()
```

Available event modules include `Button`, `Checkbox`, `Slider`, `TextInput`, `TabView` and others. Events are keyed by target and native callback slot.

Actions:

```fsharp
Action.bind "save" (fun sender action -> save ())
Action.bindNumber "volume" (fun value -> setVolume value)
Action.bindWithParameters "app.save" "(path: string): bool"
    (fun context -> context.ReturnFlag(save (context.GetText 0)))
```

`Action.bind*` returns `Result<IDisposable, RavenError>`. `ActionContext` is valid only during its callback.

## XML layouts

Generate typed widget references from XML:

```sh
dotnet run --project bindings/fsharp/tools/XmlGen/XmlGen.fsproj -- \
  --input ui.xml --output Ui.fs --namespace MyApp
```

Check drift:

```sh
dotnet run --project bindings/fsharp/tools/XmlGen/XmlGen.fsproj -- \
  --input ui.xml --output Ui.fs --namespace MyApp --check
```

## Static linking (Native AOT)

Static linking is Native AOT only; JIT cannot link `libraven.a`.

With the NuGet package, set:

```xml
<PublishAot>true</PublishAot>
<RuntimeIdentifier>linux-x64</RuntimeIdentifier>
<RavenStatic>true</RavenStatic>
```

The package contains shared and static libraries for the platforms it was packed with (`linux-x64`, `osx-arm64`, `win-x64`; static `raven.lib` is MSVC); `buildTransitive/Raven.FSharp.targets` selects the matching static archive. Override with `RavenStaticLibrary` when needed.

Source checkout:

```xml
<PropertyGroup>
  <PublishAot>true</PublishAot>
  <RuntimeIdentifier>linux-x64</RuntimeIdentifier>
  <RavenStatic>true</RavenStatic>
  <RavenDir>/path/to/Raven</RavenDir>
  <BindingsDir>/path/to/raven-bindings</BindingsDir>
  <RavenStaticLibrary>$(RavenDir)/build-static/libraven.a</RavenStaticLibrary>
</PropertyGroup>
<Import Project="$(BindingsDir)/bindings/fsharp/Raven.FSharp.Static.targets" />
```

```sh
cmake -S Raven -B Raven/build-static -DCMAKE_BUILD_TYPE=Release -DRAVEN_BUILD_SHARED=OFF
cmake --build Raven/build-static --target raven --config Release --parallel
dotnet publish -c Release -r linux-x64 --self-contained -p:RavenStatic=true
```

## Elmish

`bindings/fsharp-elmish` is the optional `Raven.FSharp.Elmish` package: an MVU
loop over Raven's frame pump; `Raven.FSharp` does not depend on it.

- `Host.start` applies the initial view, starts commands and runs `Subscribe`;
  `Host.step` drains dispatches, runs `Update`/`View`/commands and pumps one
  frame; `Host.run` loops until `Host.stop`. Stopping disposes subscriptions
  and returns the exit code; later steps raise `InvalidOperationException`.
- Failures in `Init`, `View`, `Update` or `Subscribe` dispose added
  subscriptions, clear the binding cache and propagate; `Update`/`View`
  failures stop the host. Command effect failures are logged and isolated.
- `Dispatch` is thread-safe: it enqueues the message and wakes the frame loop,
  and the next step applies it on the UI thread. Dispatch from `View` raises
  `InvalidOperationException`.
- `Subscribe` receives `Dispatch` and a `SubscriptionScope`; `scope.Add` after
  it closes raises `InvalidOperationException` and disposes the subscription.
  `Sub.action`, `Sub.buttonClicked`, `Sub.sliderChanged` and `Sub.timer` take
  the dispatch explicitly. `Sub.timer` validates interval and state;
  `Sub.tryTimer` returns `Result`.
- `Bindings.apply` writes changed values through a per-host, weakly keyed
  cache. Hosts are isolated, `Host.stop` clears only its host's cache, and
  `Bindings.clear` clears the standalone cache used outside hosts. A refresh
  failure propagates from `Host.step` and keeps the previous binding.
- `Raven.Elmish.Command.ofAsync` passes async exceptions to `onError`; use
  Elmish's `Cmd`.

Limitations: `Subscribe` runs once at start without the model, subscription
diffing or `Sub.map`/`Program.map`; timers are fixed at start; `Host.stop`
does not cancel running commands, and late dispatches are queued but never
processed. `samples/fsharp/counter_elmish` is the complete sample.

## Errors

- Environment/state failures return `Result<'T, RavenError>`.
- Absent lookups return `voption` or `option`.
- Programmer misuse (wrong thread, uninitialized registration, live destroy/dispose, expired `ActionContext`) raises `InvalidOperationException`.
- `ErrorCode` and `ErrorSeverity` support `Known` and `Unknown of int`.
- Callback exceptions are logged and contained.

## Package

```sh
scripts/pack-fsharp.sh --prefixes <dir> --output bindings/fsharp/bin/Release
```

CI assembles `Raven.FSharp.nupkg` with native libraries and attaches it as the `raven-fsharp-nupkg` artifact. Push/PR runs pack `linux-x64`; run the CI workflow manually with the `windows`/`macos` inputs checked to include those platforms.

`Raven.FSharp.Elmish` is built separately from `bindings/fsharp-elmish`.

## Tests

```sh
bindings/fsharp/tests/run.sh
bindings/fsharp/tests/run.sh --static --test
bindings/fsharp-elmish/tests/run.sh
bindings/fsharp/tools/XmlGen/check.sh
scripts/test-all.sh --full --suite fsharp
```

## Raw API

`Raven.Raw` is the C API itself: raw `Rid` handles, C pointers and structures,
callbacks and 0-based indices where C uses them. It performs no session,
handle, ownership, UI-thread or callback-exception checks; callers must keep
handles and callbacks alive, follow C's ownership rules and call from a valid
Raven session. Raw structs and callback signatures are layout- and ABI-coupled
to the matching Raven headers.

```fsharp
open Raven.Raw

Rinit(Backend.Null) |> ignore
let window = Rwindow_create("raw", 320, 200, 0u)
Rwindow_destroy window
Rshutdown()
```

Raw callbacks are not retained or protected; wrap them with `protect`/`protectRet`.
