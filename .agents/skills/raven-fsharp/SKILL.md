---
name: raven-fsharp
description: Use when building or modifying a Raven GUI in F#/.NET with the Raven.FSharp bindings (Raven, Raven.Raw, Raven.Types, .fsproj, XML ui.xml layouts, widgets, events, actions, Native AOT). Do not use for the optional Elmish package; use raven-fsharp-elmish instead.
---

# Raven for F# — GUI usage

Raven is a C GUI library; this binding exposes it as typed F# modules plus a raw P/Invoke layer.
Target the **typed API** (`Raven`) for normal application code. It gives handles with
stale checks, `Result`/`voption`, UI-thread guards, and `IDisposable` events. Use `Raven.Raw`
only for APIs the typed layer does not wrap.

## Project setup

- .NET 11 SDK; target `net11.0`. Reference `Raven.FSharp`: outside this repo use the matching
  NuGet package (`<PackageReference Include="Raven.FSharp" Version="<matching libraven version>" />`
  unless central package management supplies the version); in a bindings checkout use a
  `ProjectReference`. Minimal project file:

```xml
<Project Sdk="Microsoft.NET.Sdk">
  <PropertyGroup>
    <OutputType>Exe</OutputType>
    <TargetFramework>net11.0</TargetFramework>
  </PropertyGroup>
  <ItemGroup>
    <Compile Include="Program.fs" />
    <None Include="ui.xml" CopyToOutputDirectory="PreserveNewest" />
  </ItemGroup>
  <ItemGroup>
    <ProjectReference Include="../bindings/fsharp/Raven.FSharp.fsproj" />
  </ItemGroup>
</Project>
```

  Copy `ui.xml` to the output directory (as above) when calling `createFromXmlFile "ui.xml"`,
  because the program's working directory is the output directory.
- The native `libraven` must match the binding version. Resolution order:
  1. `RAVEN_LIBRARY` environment variable (path to the shared library)
  2. `RAVEN_LIB_DIR`
  3. application directory
  4. normal OS loader path.
- `Core.getVersion ()` returns the loaded native library version.

Native AOT / static linking needs `PublishAot=true`, a `RuntimeIdentifier`
(`linux-x64`, `osx-arm64`, `win-x64`), and `RavenStatic=true`. The NuGet package supplies
static libraries and auto-imports `buildTransitive/Raven.FSharp.targets`, which selects the
matching archive. From a source checkout, explicitly
`<Import Project=".../bindings/fsharp/Raven.FSharp.Static.targets" />` with `RavenStatic=true`
and set `RavenStaticLibrary` to the static archive (the targets set the platform link args).
JIT builds cannot link the static library.

## Minimal application

```fsharp
open Raven
open Raven.Types

[<EntryPoint>]
let main _ =
    let desc =
        { Core.defaultInitDesc with
            AppName = "demo"
            Backend = Backend.Default }
    App.run desc (fun () ->
        match Window.createFromXmlFile "ui.xml" with
        | Error error ->
            eprintfn "window: %s" (Error.toString error)
            1
        | Ok window ->
            match Widget.find (WindowTarget window) "count" with
            | ValueNone ->
                eprintfn "ui.xml has no 'count' widget"
                1
            | ValueSome countLabel ->
                let mutable count = 0
                match
                    Action.bind "increment" (fun _ _ ->
                        count <- count + 1
                        Controls.labelSetText countLabel (string count))
                with
                | Error error ->
                    eprintfn "increment action: %s" (Error.toString error)
                    1
                | Ok incrementSub ->
                    match Action.bind "quit" (fun _ _ -> Core.quit 0) with
                    | Error error ->
                        eprintfn "quit action: %s" (Error.toString error)
                        1
                    | Ok quitSub ->
                        while Core.waitFrame -1.0 do ()
                        quitSub.Dispose()
                        incrementSub.Dispose()
                        Window.destroy window
                        Core.getExitCode ())
```

- `App.run desc body` initializes Raven and runs `body`; after init succeeds it shuts Raven down
  when `body` returns or raises. It returns `body`'s exit code (or `1` if `Core.init` fails or
  `body` raises). Without `App.run`, call `Core.init desc`, then `Core.shutdown ()` yourself.
- `Window.createFromXml : string -> Result<Window, RavenError>` builds a window from an XML string;
  `Window.createFromXmlFile path` reads a file. Show it automatically (or call `Window.show`).
- Frame loop: `while Core.waitFrame -1.0 do ()` pumps until all windows close or `Core.quit` runs.
  `Core.drawFrame ()` draws one frame and is useful for headless tests.
- Headless tests: initialize with `Backend = Backend.Null; Headless = true`, then drive widgets
  with `Testing.testClick widget`, `Testing.testDrag widget dx dy`, `Core.drawFrame ()`, without
  a run loop. `Testing.testClick`/`testDrag` return `int` and `Core.drawFrame` returns `bool`;
  ignore the results with `|> ignore`.

## Widgets, properties, layouts

`Widget.find (WindowTarget window) "name"` (or `WidgetTarget widget`) returns `Widget voption`.
Names come from `Name="..."` in the layout XML.

```xml
<Window Title="Counter" Width="420" Height="240">
  <VBox Spacing="8" Slot.Padding="12">
    <Label Name="count" Text="0" TextSize="28"/>
    <Button Name="increment" Text="+1" OnClicked="increment" Style="Primary"/>
    <Button Name="quit" Text="Quit" OnClicked="quit"/>
    <Slider Name="volume" Min="0" Max="1" Value="0.5"/>
  </VBox>
</Window>
```

- Use `Slot.*` attributes for layout placement: `Slot.Row`, `Slot.Column`, `Slot.RowSpan`,
  `Slot.ColumnSpan`, `Slot.Fill`, `Slot.HAlign`, `Slot.VAlign`, `Slot.Padding`.
- For a widget lookup that survives live reload, use `WidgetRef(window, "name")` and call
  `.Get ()` / `.TryGet ()` on the UI thread.
- Generating typed references from XML (when the bindings checkout/tool is available):

```sh
dotnet run --project bindings/fsharp/tools/XmlGen/XmlGen.fsproj -- \
  --input ui.xml --output Ui.fs --namespace MyApp
```

  `Ui.mount window` returns `Result<Ui, string list>`; fields are `WidgetRef` values. The
  generated namespace must differ from the program module name (e.g. `--namespace CounterUi`
  with `module CounterElmish`; otherwise F# complains with FS0247).
- Common typed setters and getters: `Controls.labelSetText` / `labelGetText`,
  `Controls.labelSetTextSize`, `Controls.buttonSetText`, `Controls.buttonSetStyle`,
  `Controls.checkboxSetChecked` / `checkboxIsChecked`, `Controls.sliderSetValue` /
  `sliderGetValue`, `Controls.textInputSetText` / `textInputGetText`, `Widget.setEnabled`,
  `Widget.setVisibility` (`Visibility.Visible` / `Hidden` / `Collapsed`), `Widget.setTooltip`.
  Most widgets share one `Widget` handle type; pass a `Widget` to the right module function.
  Getters and setters live in `Controls`, `TextEditor`, `Layout`, `Widget`, `Window`, etc.

## Events and actions

Typed events register widget callbacks and return `IDisposable`; dispose to unregister.
Handlers run on the UI thread and exceptions are logged, not unwound through C.

```fsharp
let clickSub = Button.onClicked button (fun () -> save ())
let sliderSub = Slider.onChanged slider (fun value -> setVolume value)
let checkSub = Checkbox.onChanged check (fun checked' -> setEnabled checked')
let windowSub = WindowEvents.onClose window (fun () -> true) // false keeps it open
clickSub.Dispose(); sliderSub.Dispose(); checkSub.Dispose(); windowSub.Dispose()
```

Other modules: `Button`, `Checkbox`, `Slider`, `TextInput`, `TabView`, `SpinBox`, `ComboBox`,
`DatePicker`, `TimePicker`, `Rating`, `Pagination`, `Breadcrumb`, `ColorPicker`, `Label`,
`Expander`, `Image`, `Toast`, `ListView`, `TreeView`, `Table`, `MenuItem`, `TileView`,
`PlotView`, `Chart`, `PdfView`, `Carousel`, `MapView`, `Timeline`, `BlockEditor`, `DiffView`,
`NodeGraph`, `DockArea`, `FileBrowser`, `Island`, `CoreEvents`, `LocaleEvents`,
`NotificationEvents`, `ScriptEvents`, `XmlEvents`, `TrayEvents`, `WindowEvents`, `WidgetEvents`.

Actions are named commands triggered by widgets (`OnClicked="increment"` in XML) or scripts:

```fsharp
let bind name handler =
    match Action.bind name handler with
    | Ok sub -> sub
    | Error error -> failwithf "%s: %s" name (Error.toString error)

let saveSub = bind "save" (fun sender name -> saveDocument ())
let volumeSub = Action.bindNumber "volume" (fun value -> setVolume value)
let customSub =
    Action.bindWithParameters "app.save" "(path: string): bool" (fun context ->
        let path = context.GetText 0
        context.ReturnFlag (saveTo path))
```

`Action.bind*` returns `Result<IDisposable, RavenError>` and must be called on the UI thread
after `Core.init`. An `ActionContext` is valid only during its callback; a handler exception is
logged once and reported to Raven.

## Ownership and lifecycle

- Owned handles must be disposed or destroyed: `Window`, `Widget`, `Font`, `Texture`, `Document`,
  `Shader`, `Resource`, `Timer`, `MediaPlayer`. Destroying a parent window/widget destroys its
  children and removes widget subscriptions.
- Borrowed handles must not be destroyed: `Widget.find` results, `Window.getContent`,
  `Widget.getChild`, `XmlNode`, default fonts, and other lookup returns. They become invalid
  when their owner is destroyed.
- Handles are structs with no finalizers. `Window.destroy window`, `Widget.destroy widget`
  (or `IDisposable.Dispose` where provided) release native resources deterministically.
- Dispose `IDisposable` event/action subscriptions when done; disposing unregisters the callback.
- Attach widgets/subscriptions and mutate the tree on the UI thread after `Core.init`.

## Failure surface

- Environment or Raven-state failures return `Result<'T, RavenError>` (`Core.init`,
  `Window.create*`, `Action.bind*`, loaders, timer start). Format with `Error.toString`.
- Absence (`Widget.find`, `Window.getContent`, optional parameters) returns `voption` / `option`.
- Programmer misuse (wrong thread, action bind before init, live destroy/dispose misuse,
  expired `ActionContext`) raises `InvalidOperationException` or `ArgumentException`.
- Callback exceptions are logged and contained; they do not cross C frames.
- Errors are process-global and destructive to read: `Error.getLast ()` reads and clears the last
  native error; read immediately after a failed call before any other native call.

## Raw fallback

Use `open Raven.Raw` only for APIs the typed layer does not wrap (drawing, shaders, PDF, maps,
charts, node graphs, host/device internals). Raw names are the C names (`Rinit`, `Rwindow_create`,
`Rwidget_destroy`, ...) and use raw handles/pointers. Raw callbacks are not retained or protected:
keep delegates alive while Raven may call them and wrap bodies with `Raven.Raw.protect` /
`Raven.Raw.protectRet`. Raw structures and signatures are ABI-coupled to the matching `libraven`.

## Looking up the exact API without scanning source

- Typed modules follow the C header areas: `Core`, `Window`, `Widget`, `Layout`, `Controls`,
  `Action`, `Resources`, `Dialogs`, `Testing`, `Types`, `Error`. Event modules are named by
  widget (`Button`, `Slider`, `Checkbox`, `WindowEvents`, ...); colors/painting are
  `Types.Color`, `Types.Painter`, and `Custom.onPaint`/`Custom.onMeasure`.
  C names convert to camelCase: `Rlabel_set_text` → `Controls.labelSetText`,
  `Rwidget_find` → `Widget.find`, `Rwindow_set_title` → `Window.setTitle`.
- XML docs for every generated member ship in `Raven.FSharp.xml` next to the assembly.
- In a repo checkout, the generated signatures are in `bindings/fsharp/src/Generated/PublicApi.fs`
  and `Events.fs`; raw C names are in `Raw.fs`.
