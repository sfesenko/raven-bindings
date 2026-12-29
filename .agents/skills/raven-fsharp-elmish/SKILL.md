---
name: raven-fsharp-elmish
description: Use when building an F# Elmish/MVU GUI on Raven with the optional Raven.FSharp.Elmish package (RavenProgram, Host.start/step/run/stop, Bindings.apply, Sub, Dispatch, SubscriptionScope, counter_elmish-style apps). Not for plain F# Raven apps without Elmish (use raven-fsharp).
---

# Raven.FSharp.Elmish — MVU GUI usage

`Raven.FSharp.Elmish` is an optional package layered on `Raven.FSharp`: an MVU (Elmish) loop
over Raven's frame pump. `Raven.FSharp` does not depend on it. Use this skill when the project
references `Raven.FSharp.Elmish`; for plain `Raven.FSharp` without Elmish use `raven-fsharp`.

The package provides `Raven.Elmish`:

- `RavenProgram<'Model, 'Msg>` (alias `Program`) with fields `Init`, `Update`, `View`, `Subscribe`
- `Host.start`, `Host.step`, `Host.run`, `Host.stop`, `Host.model`
- `Bindings.apply` and `Binding<'Model>`
- `Sub` helpers and `SubscriptionScope`
- `Dispatch<'Msg>` (alias of `Elmish.Dispatch<'Msg>`)
- `Command.ofAsync`

`Cmd<'Msg>` and `Cmd.none` / `Cmd.OfAsync.*` come from the `Elmish` package, which
`Raven.FSharp.Elmish` references.

## Project setup

- Target `net11.0`; reference both `Raven.FSharp` and `Raven.FSharp.Elmish` at matching
  versions. Outside this repo use the NuGet packages
  (`<PackageReference Include="Raven.FSharp" Version="<matching libraven version>" />` and
  `<PackageReference Include="Raven.FSharp.Elmish" Version="<same version>" />`, unless central
  package management supplies versions); in a checkout use `ProjectReference` as below.
- Add `Elmish` via the package's dependency (`Elmish` 5.x); `open Elmish` for `Cmd`.
- UI references: generate `Ui.fs` from the XML layout with the F# XmlGen tool (when the
  raven-bindings checkout/tool is available):

```sh
dotnet run --project bindings/fsharp/tools/XmlGen/XmlGen.fsproj -- \
  --input ui.xml --output Ui.fs --namespace CounterUi
```

  `Ui.fs` contains a record of `WidgetRef` fields (one per `Name="..."` in the XML) and
  `Ui.mount : Window -> Result<Ui, string list>`. The generated namespace must differ from the
  program module name (here `CounterUi` vs `module CounterElmish`; otherwise FS0247). Without
  the tool, create `WidgetRef(window, "name")` values manually.
- Minimal project file (compiles `Ui.fs` before `Program.fs`, copies `ui.xml` to output):

```xml
<Project Sdk="Microsoft.NET.Sdk">
  <PropertyGroup>
    <OutputType>Exe</OutputType>
    <TargetFramework>net11.0</TargetFramework>
  </PropertyGroup>
  <ItemGroup>
    <Compile Include="Ui.fs" />
    <Compile Include="Program.fs" />
    <None Include="ui.xml" CopyToOutputDirectory="PreserveNewest" />
  </ItemGroup>
  <ItemGroup>
    <ProjectReference Include="../bindings/fsharp/Raven.FSharp.fsproj" />
    <ProjectReference Include="../bindings/fsharp-elmish/Raven.FSharp.Elmish.fsproj" />
  </ItemGroup>
</Project>
```

Example `ui.xml` matching the `WidgetRef` names used below:

```xml
<Window Title="Counter" Width="420" Height="240">
  <VBox>
    <Label Name="count" Text="0" TextSize="28"/>
    <Button Name="increment" Text="+1"/>
    <Slider Name="volume" Min="0" Max="1" Value="0.5" Width="240"/>
  </VBox>
</Window>
```

## Program skeleton

```fsharp
module CounterElmish

open Elmish
open Raven
open Raven.Types
open Raven.Elmish
open CounterUi

type Model = { Count : int; Volume : float32 }

type Msg =
    | Increment
    | VolumeChanged of float32
    | Save
    | Tick

let init () : Model * Cmd<Msg> =
    { Count = 0; Volume = 0.5f }, Cmd.none

let update (msg: Msg) (model: Model) : Model * Cmd<Msg> =
    match msg with
    | Increment -> { model with Count = model.Count + 1 }, Cmd.none
    | VolumeChanged value -> { model with Volume = value }, Cmd.none
    | Save -> model, Cmd.none
    | Tick -> model, Cmd.none

let view (mounted: Ui) : Model -> Dispatch<Msg> -> unit =
    let bindings : Binding<Model> list =
        [ Text(mounted.Count, fun m -> string m.Count)
          SliderValue(mounted.Volume, fun m -> m.Volume) ]
    fun model _dispatch -> Bindings.apply bindings model

let subscribe (mounted: Ui) (dispatch: Dispatch<Msg>) (scope: SubscriptionScope) =
    scope.Add(Sub.buttonClicked dispatch mounted.Increment Increment)
    scope.Add(Sub.sliderChanged dispatch mounted.Volume VolumeChanged)

let createProgram (mounted: Ui) : RavenProgram<Model, Msg> =
    { Init = init
      Update = update
      View = view mounted
      Subscribe = subscribe mounted }
```

`Bindings.apply` is the only way `View` writes to widgets: it maps model values through the
binding list and skips values that did not change since the last apply, so programmatic writes
do not echo back as user events. Available bindings: `Text(WidgetRef, model -> string)`,
`Enabled(WidgetRef, model -> bool)`, `Visible(WidgetRef, model -> bool)`,
`Checked(WidgetRef, model -> bool)`, `SliderValue(WidgetRef, model -> float32)`.
Each host has its own weakly keyed binding cache; call `Bindings.apply` on the UI thread.

## Running and stepping

```fsharp
[<EntryPoint>]
let main argv =
    let test = argv |> Array.contains "--test"
    let desc =
        { Core.defaultInitDesc with
            Backend = if test then Backend.Null else Backend.Default
            Headless = test }
    App.run desc (fun () ->
        match Window.createFromXmlFile "ui.xml" with
        | Error error ->
            eprintfn "window: %s" (Error.toString error)
            1
        | Ok window ->
            match Ui.mount window with
            | Error missing ->
                eprintfn "ui.xml missing: %s" (String.concat ", " missing)
                1
            | Ok mounted ->
                let program = createProgram mounted
                if test then
                    let host = Host.start program
                    // Drive frames and inject input without a run loop:
                    Testing.testClick (mounted.Increment.Get()) |> ignore
                    Host.step host
                    let current = Host.model host
                    let shown = Controls.labelGetText (mounted.Count.Get ())
                    Host.stop host |> ignore
                    if current.Count = 1 && shown = "1" then 0 else 1
                else
                    Host.run program)
```

- `Host.start program` initializes the loop: calls `Init`, applies the initial `View`, runs the
  initial `Cmd` effects, calls `Subscribe`, then closes the subscription scope. Call it on the
  UI thread after `Core.init` and after a window exists (`Host.start` is called by `Host.run`
  too). If `Init`, `View`, `Subscribe` or command setup throws, added subscriptions are
  disposed, the host binding cache is cleared and the exception propagates.
- `Host.step host` never blocks. It refreshes live subscriptions, drains queued messages
  (running `Update`/`View` and returned commands), then calls `Core.drawFrame ()`. Calling
  `Host.step` after `Host.stop` raises `InvalidOperationException`. If `Update`, `View` or a
  live-subscription refresh throws, the host stops (disposing subscriptions, clearing cache) and
  the exception propagates; later steps raise `InvalidOperationException`.
- `Host.run program` starts the host, loops `while Core.waitFrame -1.0 do Host.step host`, then
  stops the host and returns the exit code. `Host.stop host` disposes subscriptions, clears the
  binding cache and returns `Core.getExitCode ()`; it is repeatable. Stopping does not cancel
  running commands; late dispatches are queued but never processed.
- `Host.model host` reads the current model; read it on the UI thread after `start`/`step`, and
  do not mutate the returned record.
- `Host.start`/`Host.run` use a per-host binding cache. A host can be started after
  `Core.init` with a live window; stopping clears only its own cache.

## Subscriptions and dispatch

`Subscribe` receives `(dispatch: Dispatch<Msg>) (scope: SubscriptionScope)`. It runs once at
start; there is no subscription diffing and no `Sub.map`/`Program.map`. Add every subscription
inside `Subscribe`:

```fsharp
let subscribe (mounted: Ui) (dispatch: Dispatch<Msg>) (scope: SubscriptionScope) =
    scope.Add(Sub.buttonClicked dispatch mounted.Increment Increment)
    scope.Add(Sub.sliderChanged dispatch mounted.Volume VolumeChanged)
    scope.Add(Sub.action dispatch "app.save" Save)
    match Sub.tryTimer dispatch 1.0 true Tick with
    | Ok timer -> scope.Add timer
    | Error error -> eprintfn "timer: %s" (Error.toString error)
```

- `Sub.action dispatch name message` binds a named action; `Sub.buttonClicked dispatch widgetRef
  message` sends on button clicks; `Sub.sliderChanged dispatch widgetRef (value -> msg)` maps
  slider changes; `Sub.timer dispatch seconds repeating message` raises on invalid intervals;
  `Sub.tryTimer dispatch seconds repeating message` returns `Result<IDisposable, RavenError>`.
- Widget-based subscriptions follow their `WidgetRef` across a live reload.
- `SubscriptionScope.Add` is valid only during `Subscribe`: adding after the scope closes raises
  `InvalidOperationException` and disposes the subscription. `Host.stop` (or a start failure)
  disposes every subscription added.
- `Dispatch<Msg>` is thread-safe: it enqueues the message and wakes the frame loop
  (`Core.wakeUp ()`); the next `Host.step` applies it on the UI thread. Dispatching
  synchronously from `View` raises `InvalidOperationException`; use a `Cmd` or dispatch from a
  command/callback instead.
- Commands: use `Elmish.Cmd` or `Command.ofAsync work arg onSuccess onError` (wraps an async
  effect so exceptions become messages instead of escaping). Command effect exceptions are
  caught, logged and isolated; they do not fail the host.
- Timers are fixed at start; `Subscribe` runs once. To change subscriptions, design state that
  starts them once or stop/start the host.

## Failure and lifecycle summary

- Failures in `Init`, `View`, `Update` or `Subscribe` either propagate from `Host.start` /
  `Host.run` / `Host.step` (and stop the host) as described above; `Host.stop` disposes
  subscriptions and clears the host cache.
- `Host.model` is a snapshot; don't keep handles or model references across shutdown.
- Raven itself still needs its normal lifecycle: `App.run desc body` or `Core.init`/`Core.shutdown`,
  a live `Window`, and the UI-thread rules from `raven-fsharp`. Headless tests use
  `Backend.Null` + `Headless = true`, `Host.start`/`Host.step`/`Host.stop`, `Testing.testClick`,
  and `Core.drawFrame`/`Core.waitFrame 0.0`.
- `Raven.FSharp` handles, widgets, disposal and error conventions are unchanged; see the
  `raven-fsharp` skill for the underlying API.
