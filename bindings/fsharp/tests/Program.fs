module Raven.FSharp.Tests

open System
open System.Diagnostics
open System.IO
open System.Reflection
open System.Runtime.InteropServices
open System.Threading
open Raven
open Raven.Types

let mutable failures = 0

let check name condition =
    if condition then
        Console.WriteLine("ok   " + name)
    else
        failures <- failures + 1
        Console.Error.WriteLine("FAIL " + name)

let withTestWindow (body: Window -> unit) =
    match Window.create "event-test" 320 200 WindowFlags.Default with
    | Error error ->
        Console.Error.WriteLine("FAIL test window: " + Error.toString error)
        failures <- failures + 1
    | Ok window ->
        try
            Core.drawFrame() |> ignore
            Core.waitFrame 0.0 |> ignore
            body window
        finally
            Window.destroy window

let withMountedWidget (kind: WidgetType) (name: string) (body: Widget -> unit) =
    withTestWindow (fun window ->
        match Widget.create kind with
        | Error error ->
            Console.Error.WriteLine("FAIL test widget: " + Error.toString error)
            failures <- failures + 1
        | Ok widget ->
            Widget.setName widget name
            Window.setContent window widget
            Core.drawFrame() |> ignore
            Core.waitFrame 0.0 |> ignore
            body widget)

#if !STATIC_TEST
let fsharpFuncDef =
    typeof<Microsoft.FSharp.Core.FSharpFunc<obj, obj>>.GetGenericTypeDefinition()

let uncurryType (signature: Type) =
    let rec loop (current: Type) (arguments: Type list) =
        if current.IsGenericType
           && current.GetGenericTypeDefinition() = fsharpFuncDef then
            let generic = current.GetGenericArguments()
            loop generic.[1] (generic.[0] :: arguments)
        else
            List.rev arguments, current
    loop signature []

let moduleType (asm: Assembly) (name: string) =
    let found = asm.GetType("Raven." + name, false)
    if isNull found then failwithf "missing module Raven.%s" name
    found

let functionSignatures (asm: Assembly) (moduleName: string) (name: string) =
    let found = moduleType asm moduleName
    let flags = BindingFlags.Public ||| BindingFlags.Static
    let methods =
        found.GetMethods(flags)
        |> Array.filter (fun methodInfo -> methodInfo.Name = name)
        |> Array.map (fun methodInfo ->
            (methodInfo.GetParameters()
             |> Array.map (fun parameter -> parameter.ParameterType)
             |> Array.toList,
             methodInfo.ReturnType))
        |> Array.toList
    let properties =
        found.GetProperties(flags)
        |> Array.filter (fun propertyInfo -> propertyInfo.Name = name)
        |> Array.map (fun propertyInfo -> uncurryType propertyInfo.PropertyType)
        |> Array.toList
    if methods.IsEmpty && properties.IsEmpty then
        failwithf "missing function Raven.%s.%s" moduleName name
    methods @ properties

let requireSignature (asm: Assembly) (moduleName: string) (name: string)
        (expectedArguments: Type list) (expectedReturn: Type) =
    let signatures = functionSignatures asm moduleName name
    let returnMatches (result: Type) =
        result = expectedReturn
        || (expectedReturn = typeof<unit>
            && (result = typeof<System.Void> || result = typeof<unit>))
    let matching =
        signatures
        |> List.tryFind (fun (arguments, result) ->
            arguments = expectedArguments && returnMatches result)
    match matching with
    | Some _ -> ()
    | None ->
        let describe ((arguments: Type list), (result: Type)) =
            sprintf "(%s) -> %s"
                (String.concat ", " (arguments |> List.map (fun t -> t.FullName)))
                result.FullName
        failwithf "Raven.%s.%s: expected (%s) -> %s; candidates: %s"
            moduleName name
            (String.concat ", "
                (expectedArguments |> List.map (fun t -> t.FullName)))
            expectedReturn.FullName
            (String.concat "; " (signatures |> List.map describe))

let requireProperty (handle: Type) (name: string) (visibility: BindingFlags)
        (expected: Type) =
    let propertyInfo =
        handle.GetProperty(name, visibility ||| BindingFlags.Instance)
    if isNull propertyInfo then
        failwithf "%s missing property %s" handle.FullName name
    if propertyInfo.PropertyType <> expected then
        failwithf "%s.%s has type %s, expected %s"
            handle.FullName name propertyInfo.PropertyType.FullName expected.FullName

let runReflectionGroup name (body: unit -> unit) =
    try
        body ()
        check name true
    with error ->
        failures <- failures + 1
        eprintfn "FAIL %s: %s" name error.Message

let runReflectionChecks () =
    let asm = typeof<Window>.Assembly

    runReflectionGroup "reflection generated PublicApi modules" (fun () ->
        let expected =
            [ "Core"; "Window"; "Touch"; "Style"; "Resources"; "Widget";
              "Layout"; "Controls"; "TextEditor"; "Shell"; "Tools"; "Dialogs";
              "Device"; "Viewport"; "Shader"; "Xml"; "Script"; "Locale";
              "Accessibility"; "Host"; "Testing"; "FileDialogs"; "DeviceFiles" ]
        let publicModules =
            asm.GetTypes()
            |> Array.filter (fun t ->
                t.IsPublic && t.Namespace = "Raven"
                && t.IsAbstract && t.IsSealed)
            |> Array.map (fun t -> t.Name)
            |> Set.ofArray
        for name in expected do
            if not (publicModules.Contains name) then
                failwithf "missing generated PublicApi module Raven.%s" name)

    runReflectionGroup "reflection generated signatures" (fun () ->
        requireSignature asm "Accessibility" "getHighContrast" [] typeof<bool>
        requireSignature asm "Accessibility" "getFocusAlwaysVisible" [] typeof<bool>
        requireSignature asm "Accessibility" "getReduceMotion" [] typeof<bool>
        requireSignature asm "Accessibility" "setHighContrast" [typeof<bool>] typeof<unit>
        requireSignature asm "Accessibility" "widgetSetAccessibleName"
            [typeof<Widget>; typeof<string option>] typeof<unit>
        requireSignature asm "Window" "create"
            [typeof<string>; typeof<int>; typeof<int>; typeof<WindowFlags>]
            typeof<Result<Window, RavenError>>
        requireSignature asm "Widget" "create"
            [typeof<WidgetType>] typeof<Result<Widget, RavenError>>
        requireSignature asm "Window" "setSize"
            [typeof<Window>; typeof<int>; typeof<int>] typeof<unit>
        requireSignature asm "Window" "isValid" [typeof<Window>] typeof<bool>
        requireSignature asm "Widget" "setName"
            [typeof<Widget>; typeof<string>] typeof<unit>
        requireSignature asm "Controls" "labelGetText"
            [typeof<Widget>] typeof<string>
        requireSignature asm "Controls" "buttonSetStyle"
            [typeof<Widget>; typeof<ButtonStyle>] typeof<unit>
        requireSignature asm "Layout" "tabViewGetActive"
            [typeof<Widget>] typeof<int>
        requireSignature asm "Layout" "tabViewGetTabCount"
            [typeof<Widget>] typeof<int>
        requireSignature asm "Style" "themeGetWallpaper"
            [] typeof<Texture voption>
        requireSignature asm "Script" "format"
            [typeof<string>; typeof<string option>] typeof<string option>
        requireSignature asm "Testing" "testFind"
            [typeof<Target>; typeof<string>] typeof<Widget voption>)

    runReflectionGroup "reflection handle types" (fun () ->
        let handles =
            [ "Window"; "Widget"; "Font"; "Texture"; "Document";
              "XmlNode"; "Shader"; "Resource"; "Timer" ]
        for name in handles do
            let handle = asm.GetType("Raven.Types." + name, false)
            if isNull handle then failwithf "missing handle type Raven.Types.%s" name
            if not handle.IsValueType then
                failwithf "Raven.Types.%s is not a struct" name
            requireProperty handle "Value" BindingFlags.Public typeof<uint32>
            requireProperty handle "IsCurrent" BindingFlags.NonPublic typeof<bool>
            let valueFields =
                handle.GetFields(BindingFlags.NonPublic ||| BindingFlags.Instance)
                |> Array.filter (fun field -> field.FieldType = typeof<uint64>)
            if valueFields.Length <> 1 then
                failwithf "Raven.Types.%s must have exactly one private uint64 unboxed field, found %d"
                    name valueFields.Length
            let fromRaw =
                handle.GetMethod("FromRaw",
                    BindingFlags.Public ||| BindingFlags.Static,
                    null, [| typeof<uint32> |], null)
            if isNull fromRaw then
                failwithf "Raven.Types.%s missing static FromRaw(uint32)" name
            if fromRaw.ReturnType <> handle then
                failwithf "Raven.Types.%s.FromRaw returns %s"
                    name fromRaw.ReturnType.FullName
        for name in [ "Window"; "Widget" ] do
            let handle = asm.GetType("Raven.Types." + name, false)
            let dispose =
                handle.GetMethod("Dispose",
                    BindingFlags.Public ||| BindingFlags.Instance,
                    null, [||], null)
            if isNull dispose
               || (dispose.ReturnType <> typeof<unit>
                   && dispose.ReturnType <> typeof<System.Void>) then
                failwithf "Raven.Types.%s missing public Dispose()" name
            if not (typeof<IDisposable>.IsAssignableFrom handle) then
                failwithf "Raven.Types.%s does not implement IDisposable" name
        let target = asm.GetType("Raven.Types.Target", false)
        if isNull target then failwithf "missing Raven.Types.Target"
        let windowCase =
            target.GetMethod("NewWindowTarget",
                BindingFlags.Public ||| BindingFlags.Static,
                null, [| typeof<Window> |], null)
        let widgetCase =
            target.GetMethod("NewWidgetTarget",
                BindingFlags.Public ||| BindingFlags.Static,
                null, [| typeof<Widget> |], null)
        if isNull windowCase || windowCase.ReturnType <> target then
            failwithf "Target missing WindowTarget case"
        if isNull widgetCase || widgetCase.ReturnType <> target then
            failwithf "Target missing WidgetTarget case"
        let tags = asm.GetType("Raven.Types.Target+Tags", false)
        if isNull tags then failwithf "Target missing Tags"
        for tag in [ "WindowTarget"; "WidgetTarget" ] do
            let field =
                tags.GetField(tag, BindingFlags.Public ||| BindingFlags.Static)
            if isNull field || field.FieldType <> typeof<int> then
                failwithf "Target.Tags.%s missing or not int" tag)

    runReflectionGroup "reflection enums and value types" (fun () ->
        let checkEnum name members =
            let enumType = asm.GetType("Raven.Types." + name, false)
            if isNull enumType || not enumType.IsEnum then
                failwithf "Raven.Types.%s is not an enum" name
            let names =
                enumType.GetFields(BindingFlags.Public ||| BindingFlags.Static)
                |> Array.map (fun field -> field.Name)
                |> Set.ofArray
            for memberName in members do
                if not (names.Contains memberName) then
                    failwithf "Raven.Types.%s missing case %s" name memberName
        checkEnum "WidgetType"
            [ "Label"; "Button"; "Table"; "TextEditor"; "TileView"; "MermaidView" ]
        checkEnum "WindowFlags" [ "Default"; "NoResize"; "Borderless" ]
        checkEnum "ButtonStyle" [ "Default"; "Primary"; "Flat" ]
        checkEnum "MouseButton" [ "Left"; "Right"; "Middle" ]
        let checkRecord name isValueType (expectedProps: (string * Type) list) =
            let recordType = asm.GetType("Raven.Types." + name, false)
            if isNull recordType then
                failwithf "missing record Raven.Types.%s" name
            if recordType.IsValueType <> isValueType then
                failwithf "Raven.Types.%s IsValueType is %b, expected %b"
                    name recordType.IsValueType isValueType
            for propertyName, expectedType in expectedProps do
                requireProperty recordType propertyName BindingFlags.Public expectedType
        checkRecord "Size" true
            [ "Width", typeof<int>; "Height", typeof<int> ]
        checkRecord "Color" true
            [ "R", typeof<float32>; "G", typeof<float32>;
              "B", typeof<float32>; "A", typeof<float32> ]
        checkRecord "Insets" true
            [ "Top", typeof<float32>; "Right", typeof<float32>;
              "Bottom", typeof<float32>; "Left", typeof<float32> ]
        checkRecord "Rect" true
            [ "X", typeof<float32>; "Y", typeof<float32>;
              "Width", typeof<float32>; "Height", typeof<float32> ]
        checkRecord "Pixels" false
            [ "Data", typeof<byte[]>; "Width", typeof<int>; "Height", typeof<int> ]
        checkRecord "FileFilter" false
            [ "Name", typeof<string>; "Patterns", typeof<string> ]
        checkRecord "FileDialogDesc" false
            [ "Parent", typeof<Window option>; "Title", typeof<string option>;
              "Filters", typeof<FileFilter list>; "Flags", typeof<FileDialogFlags> ]
        checkRecord "PickedFile" false
            [ "Path", typeof<string option>; "Name", typeof<string>;
              "Size", typeof<uint64>; "Width", typeof<int> ]
        checkRecord "ScriptDiagnostic" false
            [ "Severity", typeof<Severity>; "Code", typeof<string>;
              "File", typeof<string option>; "Line", typeof<int> ])

    runReflectionGroup "reflection generated Events surface" (fun () ->
        let expected =
            [ "Button"; "Checkbox"; "Slider"; "TextInput"; "TabView";
              "SpinBox"; "ComboBox"; "DatePicker"; "TimePicker"; "Rating";
              "Pagination"; "Breadcrumb"; "ColorPicker"; "Label"; "Expander";
              "Image"; "Toast"; "ListView"; "TreeView"; "Table"; "MenuItem";
              "TileView"; "PlotView"; "Chart"; "PdfView"; "Carousel";
              "MapView"; "SystemWebView"; "Timeline"; "BlockEditor";
              "DiffView"; "NodeGraph"; "TextEditorEvents"; "DockArea";
              "FileBrowser"; "Island"; "ViewportEvents"; "CoreEvents";
              "LocaleEvents"; "NotificationEvents"; "ScriptEvents";
              "XmlEvents"; "TrayEvents"; "WindowEvents"; "WidgetEvents" ]
        for name in expected do
            let events = moduleType asm name
            let methods =
                events.GetMethods(
                    BindingFlags.Public ||| BindingFlags.Static
                    ||| BindingFlags.DeclaredOnly)
            if methods.Length = 0 then
                failwithf "event module Raven.%s has no subscriptions" name
            for methodInfo in methods do
                if not (methodInfo.Name.StartsWith "on") then
                    failwithf "Raven.%s.%s is not an on* subscription"
                        name methodInfo.Name
                if methodInfo.ReturnType <> typeof<IDisposable> then
                    failwithf "Raven.%s.%s returns %s, expected IDisposable"
                        name methodInfo.Name methodInfo.ReturnType.FullName
                let parameters = methodInfo.GetParameters()
                if parameters.Length < 1 then
                    failwithf "Raven.%s.%s has no parameters"
                        name methodInfo.Name
                let handler = parameters.[parameters.Length - 1].ParameterType
                if not (handler.IsGenericType
                        && handler.GetGenericTypeDefinition() = fsharpFuncDef) then
                    failwithf "Raven.%s.%s handler is %s, expected an F# function"
                        name methodInfo.Name handler.FullName
        requireSignature asm "Button" "onClicked"
            [typeof<Widget>; typeof<unit -> unit>] typeof<IDisposable>
        requireSignature asm "Checkbox" "onChanged"
            [typeof<Widget>; typeof<bool -> unit>] typeof<IDisposable>
        requireSignature asm "WindowEvents" "onClose"
            [typeof<Window>; typeof<unit -> bool>] typeof<IDisposable>
        requireSignature asm "TextEditorEvents" "onHover"
            [typeof<Widget>; typeof<int -> int -> string option>] typeof<IDisposable>
        requireSignature asm "TileView" "onDragData"
            [typeof<Widget>; typeof<unit -> string option>] typeof<IDisposable>)

#endif

let runCrossBindingFixtures () =
    match Widget.create WidgetType.Label with
    | Error _ -> check "cross-binding fixture stale_handles: widget setup" false
    | Ok oldWidget ->
        Widget.setName oldWidget "cross.fixture.old"
        Controls.labelSetText oldWidget "old"
        let oldRaw = oldWidget.Value
        Widget.destroy oldWidget
        match Widget.create WidgetType.Label with
        | Error _ -> check "cross-binding fixture stale_handles: fresh setup" false
        | Ok fresh ->
            Widget.setName fresh "cross.fixture.old"
            Controls.labelSetText fresh "fresh"
            check "cross-binding fixture stale_handles: widget handle"
                ((not (Widget.isValid oldWidget))
                 && Controls.labelGetText oldWidget = ""
                 && Widget.getName oldWidget = ""
                 && fresh.Value <> oldRaw
                 && Widget.isValid fresh
                 && Controls.labelGetText fresh = "fresh")
            Widget.destroy fresh

    match Window.create "cross.fixture.old" 120 80 WindowFlags.Hidden with
    | Error _ -> check "cross-binding fixture stale_handles: window setup" false
    | Ok oldWindow ->
        let oldRaw = oldWindow.Value
        Window.destroy oldWindow
        match Window.create "cross.fixture.fresh" 120 80 WindowFlags.Hidden with
        | Error _ -> check "cross-binding fixture stale_handles: fresh window setup" false
        | Ok freshWindow ->
            check "cross-binding fixture stale_handles: window handle"
                ((not (Window.isValid oldWindow))
                 && Window.getTitle oldWindow = ""
                 && freshWindow.Value <> oldRaw
                 && Window.isValid freshWindow
                 && Window.getTitle freshWindow = "cross.fixture.fresh")
            Window.destroy freshWindow

    withMountedWidget WidgetType.Button "cross.fixture.destroy_prunes_registry" (fun button ->
        let widgetTokensBefore = EventTestHooks.widgetCount ()
        let activeBefore = Subscription.ActiveCount ()
        let subscription = Button.onClicked button (fun () -> ())
        let bound =
            (EventTestHooks.widget button "clicked").IsSome
            && EventTestHooks.widgetCount () = widgetTokensBefore + 1
            && Subscription.ActiveCount () = activeBefore + 1
        Widget.destroy button
        let pruned =
            (EventTestHooks.widget button "clicked").IsNone
            && EventTestHooks.widgetCount () = widgetTokensBefore
            && Subscription.ActiveCount () = activeBefore
        subscription.Dispose()
        check "cross-binding fixture destroy_prunes_registry" (bound && pruned))

    let mutable clickOk = false
    withMountedWidget WidgetType.Button "cross.fixture.exception_fallbacks" (fun button ->
        let mutable afterThrow = 0
        let throwing = Button.onClicked button (fun () -> failwith "cross fixture boom")
        let contained =
            try
                Testing.testClick button |> ignore
                true
            with _ -> false
        throwing.Dispose()
        let current = Button.onClicked button (fun () -> afterThrow <- afterThrow + 1)
        Testing.testClick button |> ignore
        current.Dispose()
        clickOk <- contained && afterThrow = 1 && Widget.isValid button)

    let closeOk =
        match Window.create "cross.fixture.close" 120 80 WindowFlags.Hidden with
        | Error _ -> false
        | Ok window ->
            let subscription =
                WindowEvents.onClose window (fun () -> failwith "cross fixture close")
            let contained =
                try
                    Raven.Raw.Rwindow_close window.Value
                    true
                with _ -> false
            let keptOpen = contained && Window.isValid window
            subscription.Dispose()
            if Window.isValid window then Window.destroy window
            keptOpen

    check "cross-binding fixture exception_fallbacks" (clickOk && closeOk)

    withMountedWidget WidgetType.Label "cross.fixture.bool_agreement" (fun label ->
        Widget.setEnabled label false
        let disabled = not (Widget.isEnabled label)
        Widget.setEnabled label true
        let enabled = Widget.isEnabled label
        Widget.setEnabled label false
        let disabledAgain = not (Widget.isEnabled label)
        check "cross-binding fixture bool_agreement"
            (disabled && enabled && disabledAgain))

    let unknown =
        { Code = ErrorCode.Unknown 999
          Severity = ErrorSeverity.Unknown 998
          Detail = "" }
    let formatted = Error.toString unknown = "S998: E999"
    let rawErrorCode =
        Raven.Raw.Rerror_to_string(enum<Raven.Raw.Error> 999) |> Runtime.text
    let rawSeverity =
        Raven.Raw.Rseverity_to_string(enum<Raven.Raw.Severity> 998) |> Runtime.text
    check "cross-binding fixture error_conversion"
        (formatted
         && rawErrorCode = "RVN_ERROR_UNKNOWN"
         && rawSeverity = "RVN_SEVERITY_UNKNOWN")


#if !STATIC_TEST
let resolverProbePasses () =
    let processPath = Environment.ProcessPath
    if isNull processPath then false else
    let start = ProcessStartInfo()
    start.FileName <- processPath
    if String.Equals(Path.GetFileNameWithoutExtension processPath, "dotnet",
                      StringComparison.OrdinalIgnoreCase) then
        start.ArgumentList.Add(Assembly.GetExecutingAssembly().Location)
    start.ArgumentList.Add("--resolver-probe")
    start.RedirectStandardOutput <- true
    start.RedirectStandardError <- true
    start.UseShellExecute <- false
    start.Environment["RAVEN_LIBRARY"] <- "/missing/libraven.so"
    start.Environment["RAVEN_LIB_DIR"] <- "/missing/raven"
    start.Environment.Remove "LD_LIBRARY_PATH" |> ignore
    start.Environment.Remove "DYLD_LIBRARY_PATH" |> ignore
    start.Environment.Remove "DYLD_FALLBACK_LIBRARY_PATH" |> ignore
    if OperatingSystem.IsWindows() then
        start.Environment.Remove "PATH" |> ignore
    use child =
        match Process.Start start with
        | null -> failwith "could not start the resolver probe"
        | started -> started
    let output = child.StandardOutput.ReadToEnd()
    let error = child.StandardError.ReadToEnd()
    child.WaitForExit()
    child.ExitCode = 0
    && output.Contains "/missing/libraven.so"
    && output.Contains "RAVEN_LIBRARY=/missing/libraven.so"
    && output.Contains "RAVEN_LIB_DIR=/missing/raven"
    && output.Contains "libraven"
    && output.Contains "Tried:"
    && error = ""

let runResolverProbe () =
    try
        Core.getVersion() |> ignore
        Console.Error.WriteLine "resolver probe unexpectedly loaded Raven"
        2
    with :? DllNotFoundException as error ->
        let message = error.Message
        if message.Contains "/missing/libraven.so"
           && message.Contains "/missing/raven"
           && message.Contains "RAVEN_LIBRARY=/missing/libraven.so"
           && message.Contains "RAVEN_LIB_DIR=/missing/raven"
           && message.Contains "libraven"
           && message.Contains "Tried:" then
            Console.WriteLine message
            Console.Out.Flush()
            0
        else
            Console.Error.WriteLine message
            1

#endif

[<EntryPoint>]
let main args =
#if !STATIC_TEST
    if args.Length = 1 && args[0] = "--resolver-probe" then
        Environment.Exit(runResolverProbe ())
#endif
    check "version" (not (String.IsNullOrEmpty(Core.getVersion())))

#if !STATIC_TEST
    runReflectionChecks ()
#endif

    match Core.init { Core.defaultInitDesc with
                        Backend = Backend.Null
                        Headless = true
                        WorkerThreads = 0 } with
    | Error error ->
        Console.Error.WriteLine($"cannot start Raven: {Error.toString error}")
        1
    | Ok () ->
        check "initialized" (Core.isInitialized())
        check "running" (Core.isRunning())
        check "no last error" ((Error.getLast ()).IsNone)

        check "blank action is an error" ((Action.bind "" (fun _ _ -> ())).IsError)

        let mutable actions = 0
        match Action.bind "test.action" (fun _ _ -> actions <- actions + 1) with
        | Error error ->
            Console.Error.WriteLine($"FAIL Action.bind: {Error.toString error}")
            failures <- failures + 1
        | Ok subscription ->
            Action.fire "test.action"
            check "action fires" (actions = 1)
            subscription.Dispose()
            Action.fire "test.action"
            check "action unsubscribe" (actions = 1)

        let mutable rebound = 0
        match Action.bind "test.rebind" (fun _ _ -> rebound <- rebound + 1) with
        | Error error ->
            Console.Error.WriteLine($"FAIL Action.bind: {Error.toString error}")
            failures <- failures + 1
        | Ok first ->
            match Action.bind "test.rebind" (fun _ _ -> rebound <- rebound + 10) with
            | Error error ->
                Console.Error.WriteLine($"FAIL Action.bind: {Error.toString error}")
                failures <- failures + 1
            | Ok second ->
                first.Dispose()
                Action.fire "test.rebind"
                check "stale subscription keeps the new binding" (rebound = 10)
                second.Dispose()

        let mutable unboundActions = []
        let defaultAction =
            Action.setDefaultHandler (fun sender name ->
                unboundActions <- (Widget.isValid sender, name) :: unboundActions)
        GC.Collect()
        GC.WaitForPendingFinalizers()
        Action.fire "unbound.test"
        check "default action handler survives GC and receives the name"
            (unboundActions = [(false, "unbound.test")])
        defaultAction.Dispose()
        Action.fire "unbound.test"
        check "default action handler unsubscribes" (List.length unboundActions = 1)

        let mutable staleDefault = 0
        let mutable currentDefault = 0
        let staleDefaultHandler =
            Action.setDefaultHandler (fun _ _ -> staleDefault <- staleDefault + 1)
        let currentDefaultHandler =
            Action.setDefaultHandler (fun _ _ -> currentDefault <- currentDefault + 1)
        staleDefaultHandler.Dispose()
        Action.fire "unbound.stale.default"
        check "stale default handler keeps the newer one"
            (staleDefault = 0 && currentDefault = 1)
        currentDefaultHandler.Dispose()

        let throwingDefault =
            Action.setDefaultHandler (fun _ _ -> failwith "default handler failure")
        let defaultThrew =
            try
                Action.fire "unbound.throwing.default"
                false
            with _ -> true
        check "default action handler exception is contained" (not defaultThrew)
        throwingDefault.Dispose()
        let mutable afterDefaultThrow = 0
        let recoveredDefault =
            Action.setDefaultHandler (fun _ _ -> afterDefaultThrow <- afterDefaultThrow + 1)
        Action.fire "unbound.recovered.default"
        check "default action handler exception does not break later actions"
            (afterDefaultThrow = 1)
        recoveredDefault.Dispose()

        match Window.create "tests" 320 200 WindowFlags.Default with
        | Error error ->
            Console.Error.WriteLine($"FAIL Window.create: {Error.toString error}")
            failures <- failures + 1
        | Ok window ->
            check "new window has no content" ((Window.getContent window).IsNone)
            let windowSize = Window.getSize window
            check "window size" (windowSize = { Width = 320; Height = 200 })
            check "window getSize returns a typed Size"
                (windowSize.Width = 320 && windowSize.Height = 200)

            check "Window.setOwner takes a window option"
                (match Window.create "owner" 100 80 WindowFlags.Default with
                 | Error _ -> false
                 | Ok owner ->
                     ignore (Window.setOwner window (Some owner))
                     let got =
                         match Window.getOwner window with
                         | ValueSome got -> got.Value = owner.Value
                         | ValueNone -> false
                     ignore (Window.setOwner window None)
                     let detached = (Window.getOwner window).IsNone
                     Window.destroy owner
                     got && detached)
            check "Raven.Types.Window.FromRaw round-trips"
                (Window.FromRaw window.Value = window)
            check "Raven.Types.Font.FromRaw round-trips"
                ((Font.FromRaw 123u).Value = 123u)
            check "Raven.Types.Texture.FromRaw round-trips"
                ((Texture.FromRaw 124u).Value = 124u)
            check "Raven.Types.Document.FromRaw round-trips"
                ((Document.FromRaw 125u).Value = 125u)
            check "Raven.Types.XmlNode.FromRaw round-trips"
                ((XmlNode.FromRaw 126u).Value = 126u)
            check "Raven.Types.Shader.FromRaw round-trips"
                ((Shader.FromRaw 127u).Value = 127u)
            check "Raven.Types.Size keeps a width and a height"
                ((({ Width = 7; Height = 9 } : Size).Width) = 7)
            check "Raven.Types.Insets keeps the four edges"
                ((({ Top = 1.0f; Right = 2.0f; Bottom = 3.0f; Left = 4.0f } : Insets).Left) = 4.0f)
            check "Resources.fontCreate takes bytes"
                ((Resources.fontCreate (System.Text.Encoding.UTF8.GetBytes "not a font")).IsError)

            match Xml.documentCreate "Window" with
            | Error _ -> check "Xml.nodeAddChild takes a node" false
            | Ok document ->
                let added =
                    match Xml.documentGetRoot document with
                    | ValueNone -> false
                    | ValueSome root ->
                        let child =
                            match Xml.nodeAddChild root "Button" -1 with
                            | Ok node -> Xml.nodeGetTag node = "Button"
                            | Error _ -> false
                        let xml =
                            match Xml.nodeAddXml root "<Label Text='x'/>" -1 with
                            | Ok node -> Xml.nodeGetTag node = "Label"
                            | Error _ -> false
                        child && xml
                Xml.documentDestroy document
                check "Xml.nodeAddChild takes a node" added

            match Widget.create WidgetType.TreeView with
            | Error _ -> check "treeViewAddItem accepts a top-level item" false
            | Ok tree ->
                check "treeViewAddItem accepts a top-level item"
                    (match Controls.treeViewAddItem tree None "top" with
                     | Ok item ->
                         Controls.treeViewGetItemCount tree = 1
                         && (Controls.treeItemGetParent item).IsNone
                     | Error _ -> false)

            match Shell.dockAreaCreate (), Widget.create WidgetType.Label with
            | Ok area, Ok panel ->
                Shell.dockAreaAddPanel area panel "panel" DockSide.Left None 0.5f
                check "dockAreaAddPanel accepts the whole area" true
            | _ -> check "dockAreaAddPanel accepts the whole area" false

            Style.themeSetWallpaper None
            check "themeGetWallpaper is an option" ((Style.themeGetWallpaper ()).IsNone)
            check "trayCreate returns a result (compile-time)"
                (ignore (Shell.trayCreate () : Result<Resource, RavenError>); true)

            match Window.createFromXml
                      "<Window Title='testing' Width='120' Height='80'><Label Name='x' Text='y'/></Window>" with
            | Error _ -> check "Testing.testFind accepts a window target" false
            | Ok testWindow ->
                check "Testing.testFind accepts a window target"
                    (match Testing.testFind (WindowTarget testWindow) "x" with
                     | ValueSome widget -> Controls.labelGetText widget = "y"
                     | ValueNone -> false)
                Window.destroy testWindow

            match Xml.documentCreate "Window" with
            | Error _ -> check "Xml.nodeGetWidget returns the window target" false
            | Ok document ->
                let found =
                    match Xml.documentCreateWindow document with
                    | Error _ -> false
                    | Ok builtWindow ->
                        let result =
                            match Xml.documentGetRoot document with
                            | ValueNone -> false
                            | ValueSome root ->
                                (match Xml.nodeGetWidget root with
                                 | ValueSome (WindowTarget got) -> got.Value = builtWindow.Value
                                 | _ -> false)
                        Window.destroy builtWindow
                        result
                Xml.documentDestroy document
                check "Xml.nodeGetWidget returns the window target" found

            match Widget.create WidgetType.Label with
            | Error error ->
                Console.Error.WriteLine($"FAIL Widget.create: {Error.toString error}")
                failures <- failures + 1
            | Ok label ->
                Widget.setName label "counter.label"
                Window.setContent window label
                check "find label"
                    (match Widget.find (Raven.Types.WindowTarget window) "counter.label" with
                     | ValueSome found -> Widget.equal found label
                     | ValueNone -> false)
                check "find missing" ((Widget.find (Raven.Types.WindowTarget window) "counter.missing").IsNone)
                check "content is in voption"
                    (match Window.getContent window with
                     | ValueSome content -> Widget.equal content label
                     | ValueNone -> false)
                Widget.setEnabled label false
                check "disabled" (not (Widget.isEnabled label))
                Widget.setVisibility label Visibility.Hidden
                check "hidden" (Widget.getVisibility label = Visibility.Hidden)

            Window.destroy window

        check "font loader reports a missing file"
            ((Resources.fontCreateFromFile "/nonexistent/raven-font.ttf").IsError)
        check "theme font measures text"
            (let width, height = Resources.fontMeasureText None 0.0f "hello"
             width >= 0.0f && height >= 0.0f)
        check "fontMeasureText accepts a Font"
            (let width, height =
                 Resources.fontMeasureText (Some (Resources.fontGetDefault ())) 0.0f "hello"
             width >= 0.0f && height >= 0.0f)
        Resources.fontSetVariant (Resources.fontGetDefault ()) FontStyle.Bold None
        check "font variant accepts the derived default" true
        check "fontGetVariant returns a Font voption (compile-time)"
            (ignore (Resources.fontGetVariant (Resources.fontGetDefault ()) FontStyle.Bold
                     : Font voption)
             true)
        check "fontSetFallback takes a Font and an option (compile-time)"
            (ignore (Resources.fontSetFallback
                         (Resources.fontGetDefault ()) (Some (Resources.fontGetMonospace ()))
                     : unit)
             true)
        check "shaderCreate returns a Shader (compile-time)"
            (ignore (Shader.create [||] (enum<ShaderFlags> 0) : Result<Shader, RavenError>)
             true)

        match Core.timerStart 0.01 true (fun () -> ()) with
        | Ok timer ->
            Core.timerStop timer
            check "timer start and stop" true
        | Error error ->
            Console.Error.WriteLine($"FAIL timerStart: {Error.toString error}")
            failures <- failures + 1

        let mutable fired = 0
        match Core.timerStart 0.005 false (fun () -> fired <- fired + 1) with
        | Ok _ ->
            // Force a collection between start and fire: the binding must
            // keep the delegate alive (mirrors the OCaml major-GC test).
            GC.Collect()
            GC.WaitForPendingFinalizers()
            let deadline = DateTime.UtcNow.AddSeconds(1.0)
            while fired = 0 && DateTime.UtcNow < deadline do
                Core.waitFrame 0.01 |> ignore
            check "one-shot timer fires" (fired = 1)
        | Error error ->
            Console.Error.WriteLine($"FAIL one-shot timerStart: {Error.toString error}")
            failures <- failures + 1

        // The action delegate must survive a GC between bind and fire.
        let mutable gcActions = 0
        match Action.bind "test.gc" (fun _ _ -> gcActions <- gcActions + 1) with
        | Error error ->
            Console.Error.WriteLine($"FAIL Action.bind gc: {Error.toString error}")
            failures <- failures + 1
        | Ok subscription ->
            GC.Collect()
            GC.WaitForPendingFinalizers()
            Action.fire "test.gc"
            check "action survives GC" (gcActions = 1)
            subscription.Dispose()

        // So must the error callback: it stays installed across a GC and
        // fires for the invalid-handle call below.
        let mutable gcErrors = 0
        Error.setCallback (Some (fun _ -> gcErrors <- gcErrors + 1))
        GC.Collect()
        GC.WaitForPendingFinalizers()
        Raven.Raw.Rwindow_set_title(Raven.Raw.R_INVALID_ID, "no such window")
        check "error callback survives GC" (gcErrors > 0)
        Error.setCallback None

        let mutable unbinds = 0
        let subscription = Subscription.Create(obj (), fun () -> unbinds <- unbinds + 1)
        subscription.Dispose()
        subscription.Dispose()
        check "subscription unbinds once" (unbinds = 1)

        let makeHeld () =
            let keep = obj ()
            let weak = System.WeakReference(keep)
            let held = Subscription.Create(keep, fun () -> ())
            held, weak

        let held, weak = makeHeld ()
        GC.Collect()
        GC.WaitForPendingFinalizers()
        check "subscription roots its delegate" weak.IsAlive
        held.Dispose()

        let mutable frames = 0
        let frameSubscription = CoreEvents.onFrame (fun _ -> frames <- frames + 1)
        GC.Collect()
        GC.WaitForPendingFinalizers()
        Core.drawFrame() |> ignore
        check "core frame callback survives GC" (frames = 1)
        frameSubscription.Dispose()
        Core.drawFrame() |> ignore
        check "core frame callback unsubscribes" (frames = 1)

        // The null backend cannot lose the GPU device, click a tray icon or
        // deliver a notification: these tests take the delegate the wrapper
        // installed and invoke it as Raven would.
        let coreCallback (name: string) =
            match EventTestHooks.core name with
            | Some callback -> callback
            | None -> failwith ("no core callback for " + name)

        let resourceCallback (resource: Resource) (name: string) =
            match EventTestHooks.resource resource name with
            | Some callback -> callback
            | None -> failwith ("no resource callback for " + name)

        let widgetCallback (widget: Widget) (name: string) =
            match EventTestHooks.widget widget name with
            | Some callback -> callback
            | None -> failwith ("no widget callback for " + name)

        let readFloat32 (pointer: nativeint) =
            Marshal.PtrToStructure<float32> pointer

        let invokeNotification (tag: string) (event: NotificationEvent)
                (action: string option) =
            let callback =
                coreCallback "notificationEvent" :?> Raven.Raw.NotificationCallback
            Runtime.withUtf8 tag (fun tagPointer ->
                match action with
                | Some text ->
                    Runtime.withUtf8 text (fun actionPointer ->
                        callback.Invoke(
                            tagPointer,
                            enum<Raven.Raw.NotificationEvent> (int event),
                            actionPointer,
                            0n))
                | None ->
                    callback.Invoke(
                        tagPointer,
                        enum<Raven.Raw.NotificationEvent> (int event),
                        0n,
                        0n))

        let mutable languages = []
        let localeChanged =
            LocaleEvents.onChanged (fun language -> languages <- language :: languages)
        GC.Collect()
        GC.WaitForPendingFinalizers()
        Locale.setLanguage "fr" |> ignore
        check "locale changed callback survives GC and receives the language"
            (List.contains "fr" languages)
        localeChanged.Dispose()
        check "locale changed callback unsubscribes"
            ((EventTestHooks.core "changed").IsNone)
        Locale.setLanguage "en" |> ignore
        check "locale changed callback stays unbound"
            (not (List.contains "en" languages))

        let mutable staleLanguages = 0
        let mutable currentLanguages = 0
        let staleLocale =
            LocaleEvents.onChanged (fun _ -> staleLanguages <- staleLanguages + 1)
        let currentLocale =
            LocaleEvents.onChanged (fun _ -> currentLanguages <- currentLanguages + 1)
        staleLocale.Dispose()
        Locale.setLanguage "de" |> ignore
        check "stale locale subscription keeps the newer callback"
            (staleLanguages = 0 && currentLanguages = 1)
        currentLocale.Dispose()

        let throwingLocale =
            LocaleEvents.onChanged (fun _ -> failwith "locale failure")
        let localeThrew =
            try
                Locale.setLanguage "es" |> ignore
                false
            with _ -> true
        check "locale changed exception is contained" (not localeThrew)
        throwingLocale.Dispose()
        let mutable afterLocale = 0
        let recoveredLocale =
            LocaleEvents.onChanged (fun _ -> afterLocale <- afterLocale + 1)
        Locale.setLanguage "it" |> ignore
        check "locale changed exception does not break later callbacks"
            (afterLocale = 1)
        recoveredLocale.Dispose()

        let mutable notifications = []
        let notificationEvent =
            NotificationEvents.onEvent (fun tag event action ->
                notifications <- (tag, event, action) :: notifications)
        GC.Collect()
        GC.WaitForPendingFinalizers()
        invokeNotification "chat-42" NotificationEvent.Activated None
        invokeNotification "chat-42" NotificationEvent.ActionInvoked (Some "reply")
        check "notification callback survives GC and marshals its arguments"
            (notifications =
                [ ("chat-42", NotificationEvent.ActionInvoked, Some "reply")
                  ("chat-42", NotificationEvent.Activated, None) ])
        notificationEvent.Dispose()
        check "notification callback unsubscribes"
            ((EventTestHooks.core "notificationEvent").IsNone)

        let throwingNotification =
            NotificationEvents.onEvent (fun _ _ _ -> failwith "notification failure")
        let notificationThrew =
            try
                invokeNotification "chat-42" NotificationEvent.Dismissed None
                false
            with _ -> true
        check "notification callback exception is contained" (not notificationThrew)
        throwingNotification.Dispose()
        let mutable afterNotification = 0
        let recoveredNotification =
            NotificationEvents.onEvent (fun _ _ _ ->
                afterNotification <- afterNotification + 1)
        invokeNotification "chat-42" NotificationEvent.Dismissed None
        check "notification callback exception does not break later callbacks"
            (afterNotification = 1)
        recoveredNotification.Dispose()

        let mutable notificationClicks = 0
        let notificationClicked =
            NotificationEvents.onClicked (fun () ->
                notificationClicks <- notificationClicks + 1)
        GC.Collect()
        GC.WaitForPendingFinalizers()
        (coreCallback "notificationClicked"
         :?> Raven.Raw.NotificationClickedCallback).Invoke(0n)
        check "notification clicked callback survives GC" (notificationClicks = 1)
        notificationClicked.Dispose()
        check "notification clicked callback unsubscribes"
            ((EventTestHooks.core "notificationClicked").IsNone)

        let throwingClicked =
            NotificationEvents.onClicked (fun () -> failwith "clicked failure")
        let clickedThrew =
            try
                (coreCallback "notificationClicked"
                 :?> Raven.Raw.NotificationClickedCallback).Invoke(0n)
                false
            with _ -> true
        check "notification clicked exception is contained" (not clickedThrew)
        throwingClicked.Dispose()
        let mutable afterClicked = 0
        let recoveredClicked =
            NotificationEvents.onClicked (fun () -> afterClicked <- afterClicked + 1)
        (coreCallback "notificationClicked"
         :?> Raven.Raw.NotificationClickedCallback).Invoke(0n)
        check "notification clicked exception does not break later callbacks"
            (afterClicked = 1)
        recoveredClicked.Dispose()

        let mutable logs = []
        let scriptLog = ScriptEvents.onLog (fun message -> logs <- message :: logs)
        GC.Collect()
        GC.WaitForPendingFinalizers()
        let scriptLoaded =
            Script.load
                "fn test.log() { app.log(\"logged from script\"); }"
                (Some "log.rvs")
        check "script log fixture loads" scriptLoaded
        if scriptLoaded then
            Action.fire "test.log"
            check "script log callback receives app.log"
                (logs = ["logged from script"])
        scriptLog.Dispose()
        check "script log callback unsubscribes" ((EventTestHooks.core "log").IsNone)
        if scriptLoaded then
            Action.fire "test.log"
            check "script log callback stays unbound" (List.length logs = 1)

        if scriptLoaded then
            let throwingLog = ScriptEvents.onLog (fun _ -> failwith "log failure")
            let logThrew =
                try
                    Action.fire "test.log"
                    false
                with _ -> true
            check "script log exception is contained" (not logThrew)
            throwingLog.Dispose()
            let mutable recoveredLogs = 0
            let recoveredLog =
                ScriptEvents.onLog (fun _ -> recoveredLogs <- recoveredLogs + 1)
            Action.fire "test.log"
            check "script log exception does not break later callbacks"
                (recoveredLogs = 1)
            recoveredLog.Dispose()

        Script.reset ()

        let mutable diagnostics = []
        let scriptDiagnostics =
            ScriptEvents.onDiagnostic (fun diagnostic ->
                diagnostics <- diagnostic :: diagnostics)
        GC.Collect()
        GC.WaitForPendingFinalizers()
        let diagnosticErrors =
            Script.check "let broken: number = \"text\";" (Some "diagnostic.rvs")
        check "script check reports a type error" (diagnosticErrors > 0)
        check "script diagnostic callback survives GC and receives a diagnostic"
            (not diagnostics.IsEmpty)
        check "script diagnostic marshals the severity, code and text"
            (diagnostics |> List.exists (fun diagnostic ->
                diagnostic.Severity = Severity.Error
                && not (String.IsNullOrEmpty diagnostic.Code)
                && not (String.IsNullOrEmpty diagnostic.Text)))
        check "script diagnostic marshals the file"
            (diagnostics |> List.exists (fun diagnostic ->
                diagnostic.File = Some "diagnostic.rvs"))
        check "script diagnostic marshals the location"
            (diagnostics |> List.exists (fun diagnostic ->
                diagnostic.Line > 0 && diagnostic.Column > 0))
        scriptDiagnostics.Dispose()
        check "script diagnostic callback unsubscribes"
            ((EventTestHooks.core "diagnostic").IsNone)
        let beforeDiagnostics = List.length diagnostics
        Script.check "let broken: number = \"text\";" None |> ignore
        check "script diagnostic callback stays unbound"
            (List.length diagnostics = beforeDiagnostics)

        let throwingDiagnostic =
            ScriptEvents.onDiagnostic (fun _ -> failwith "diagnostic failure")
        let diagnosticThrew =
            try
                Script.check "let broken: number = \"text\";" None |> ignore
                false
            with _ -> true
        check "script diagnostic exception is contained" (not diagnosticThrew)
        throwingDiagnostic.Dispose()
        let mutable recoveredDiagnostics = 0
        let recoveredDiagnostic =
            ScriptEvents.onDiagnostic (fun _ ->
                recoveredDiagnostics <- recoveredDiagnostics + 1)
        Script.check "let broken: number = \"text\";" None |> ignore
        check "script diagnostic exception does not break later callbacks"
            (recoveredDiagnostics > 0)
        recoveredDiagnostic.Dispose()

        let mutable reloads = []
        let xmlReload =
            XmlEvents.onReload (fun path ok -> reloads <- (path, ok) :: reloads)
        GC.Collect()
        GC.WaitForPendingFinalizers()
        let invokeReload (path: string) (ok: bool) =
            let callback = coreCallback "reload" :?> Raven.Raw.XmlReloadCallback
            Runtime.withUtf8 path (fun pointer ->
                callback.Invoke(pointer, (if ok then 1 else 0), 0n))
        invokeReload "ui.xml" true
        invokeReload "ui.xml" false
        check "xml reload callback survives GC and marshals its arguments"
            (reloads = [("ui.xml", false); ("ui.xml", true)])
        xmlReload.Dispose()
        check "xml reload callback unsubscribes" ((EventTestHooks.core "reload").IsNone)

        let throwingReload =
            XmlEvents.onReload (fun _ _ -> failwith "reload failure")
        let reloadThrew =
            try
                invokeReload "ui.xml" true
                false
            with _ -> true
        check "xml reload exception is contained" (not reloadThrew)
        throwingReload.Dispose()
        let mutable afterReload = 0
        let recoveredReload =
            XmlEvents.onReload (fun _ _ -> afterReload <- afterReload + 1)
        invokeReload "ui.xml" true
        check "xml reload exception does not break later callbacks" (afterReload = 1)
        recoveredReload.Dispose()

        let mutable resets = 0
        let deviceReset = CoreEvents.onDeviceReset (fun () -> resets <- resets + 1)
        GC.Collect()
        GC.WaitForPendingFinalizers()
        (coreCallback "deviceReset" :?> Raven.Raw.DeviceResetCallback).Invoke(0n)
        check "device reset callback survives GC" (resets = 1)
        deviceReset.Dispose()
        check "device reset callback unsubscribes"
            ((EventTestHooks.core "deviceReset").IsNone)

        let mutable staleReset = 0
        let mutable currentReset = 0
        let staleDeviceReset =
            CoreEvents.onDeviceReset (fun () -> staleReset <- staleReset + 1)
        let currentDeviceReset =
            CoreEvents.onDeviceReset (fun () -> currentReset <- currentReset + 1)
        staleDeviceReset.Dispose()
        (coreCallback "deviceReset" :?> Raven.Raw.DeviceResetCallback).Invoke(0n)
        check "stale device reset subscription keeps the newer callback"
            (staleReset = 0 && currentReset = 1)
        currentDeviceReset.Dispose()

        let throwingReset =
            CoreEvents.onDeviceReset (fun () -> failwith "device reset failure")
        let resetThrew =
            try
                (coreCallback "deviceReset" :?> Raven.Raw.DeviceResetCallback).Invoke(0n)
                false
            with _ -> true
        check "device reset exception is contained" (not resetThrew)
        throwingReset.Dispose()
        let mutable afterReset = 0
        let recoveredReset =
            CoreEvents.onDeviceReset (fun () -> afterReset <- afterReset + 1)
        (coreCallback "deviceReset" :?> Raven.Raw.DeviceResetCallback).Invoke(0n)
        check "device reset exception does not break later callbacks" (afterReset = 1)
        recoveredReset.Dispose()

        match Shell.trayCreate () with
        | Error error ->
            Console.Error.WriteLine($"FAIL trayCreate: {Error.toString error}")
            failures <- failures + 1
        | Ok tray ->
            check "tray handle is valid" (Shell.trayIsValid tray)
            let mutable buttons = []
            let trayClicked =
                TrayEvents.onClicked tray (fun button -> buttons <- button :: buttons)
            GC.Collect()
            GC.WaitForPendingFinalizers()
            (resourceCallback tray "clicked"
             :?> Raven.Raw.TrayClickedCallback).Invoke(
                tray.Value,
                enum<Raven.Raw.MouseButton> (int MouseButton.Left),
                0n)
            check "tray click callback survives GC and receives the button"
                (buttons = [MouseButton.Left])
            trayClicked.Dispose()
            check "tray click callback unsubscribes"
                ((EventTestHooks.resource tray "clicked").IsNone)

            let mutable staleClicks = 0
            let mutable currentClicks = 0
            let staleTray =
                TrayEvents.onClicked tray (fun _ -> staleClicks <- staleClicks + 1)
            let currentTray =
                TrayEvents.onClicked tray (fun _ -> currentClicks <- currentClicks + 1)
            staleTray.Dispose()
            (resourceCallback tray "clicked"
             :?> Raven.Raw.TrayClickedCallback).Invoke(
                tray.Value,
                enum<Raven.Raw.MouseButton> (int MouseButton.Right),
                0n)
            check "stale tray subscription keeps the newer callback"
                (staleClicks = 0 && currentClicks = 1)
            currentTray.Dispose()

            let throwingTray =
                TrayEvents.onClicked tray (fun _ -> failwith "tray failure")
            let trayThrew =
                try
                    (resourceCallback tray "clicked"
                     :?> Raven.Raw.TrayClickedCallback).Invoke(
                        tray.Value,
                        enum<Raven.Raw.MouseButton> 0,
                        0n)
                    false
                with _ -> true
            check "tray click exception is contained" (not trayThrew)
            throwingTray.Dispose()
            let mutable afterTray = 0
            let recoveredTray =
                TrayEvents.onClicked tray (fun _ -> afterTray <- afterTray + 1)
            (resourceCallback tray "clicked"
             :?> Raven.Raw.TrayClickedCallback).Invoke(
                tray.Value,
                enum<Raven.Raw.MouseButton> 0,
                0n)
            check "tray click exception does not break later callbacks"
                (afterTray = 1)
            recoveredTray.Dispose()
            Shell.trayDestroy tray

        withTestWindow (fun window ->
            let mutable sizes = []
            let subscription =
                WindowEvents.onResize window (fun width height ->
                    sizes <- (width, height) :: sizes)
            GC.Collect()
            GC.WaitForPendingFinalizers()
            Window.setSize window 400 300
            check "window resize callback receives the logical size" (sizes = [(400, 300)])
            subscription.Dispose()
            Window.setSize window 420 320
            check "window resize callback unsubscribes" (sizes = [(400, 300)]))

        withMountedWidget WidgetType.Button "callback" (fun button ->
            let mutable clicks = 0
            let callback = Button.onClicked button (fun () -> clicks <- clicks + 1)
            GC.Collect()
            GC.WaitForPendingFinalizers()
            Testing.testClick button |> ignore
            check "button callback survives GC" (clicks = 1)
            callback.Dispose()
            Testing.testClick button |> ignore
            check "button callback unsubscribes" (clicks = 1)

            let mutable afterThrow = 0
            let throwing = Button.onClicked button (fun () -> failwith "callback failure")
            Testing.testClick button |> ignore
            throwing.Dispose()
            let okay = Button.onClicked button (fun () -> afterThrow <- afterThrow + 1)
            Testing.testClick button |> ignore
            check "callback exception does not break later events" (afterThrow = 1)
            okay.Dispose()

            let mutable staleClicks = 0
            let mutable currentClicks = 0
            let stale = Button.onClicked button (fun () -> staleClicks <- staleClicks + 1)
            let current = Button.onClicked button (fun () -> currentClicks <- currentClicks + 1)
            stale.Dispose()
            Testing.testClick button |> ignore
            check "stale subscription keeps the new callback"
                (staleClicks = 0 && currentClicks = 1)
            current.Dispose())

        withMountedWidget WidgetType.ListView "list.itemColor" (fun listView ->
            let mutable nextColor =
                ValueSome { R = 0.125f; G = 0.25f; B = 0.5f; A = 0.75f }
            let mutable indices = []
            let subscription =
                ListView.onItemColor listView (fun index ->
                    indices <- index :: indices
                    nextColor)
            GC.Collect()
            GC.WaitForPendingFinalizers()
            let callback =
                widgetCallback listView "itemColor"
                :?> Raven.Raw.ListItemColorCallback
            let r = Marshal.AllocHGlobal(sizeof<float32>)
            let g = Marshal.AllocHGlobal(sizeof<float32>)
            let b = Marshal.AllocHGlobal(sizeof<float32>)
            let a = Marshal.AllocHGlobal(sizeof<float32>)
            try
                let result =
                    callback.Invoke(listView.Value, 4, r, g, b, a, 0n)
                check "list view item color returns 1" (result = 1)
                check "list view item color receives the index" (indices = [4])
                check "list view item color writes all four components"
                    (readFloat32 r = 0.125f && readFloat32 g = 0.25f
                     && readFloat32 b = 0.5f && readFloat32 a = 0.75f)
                nextColor <- ValueNone
                check "list view item color ValueNone returns 0"
                    (callback.Invoke(listView.Value, 5, r, g, b, a, 0n) = 0)
            finally
                Marshal.FreeHGlobal r
                Marshal.FreeHGlobal g
                Marshal.FreeHGlobal b
                Marshal.FreeHGlobal a
            subscription.Dispose()
            check "list view item color unsubscribes"
                ((EventTestHooks.widget listView "itemColor").IsNone)

            let throwing =
                ListView.onItemColor listView (fun _ -> failwith "color failure")
            let throwingCallback =
                widgetCallback listView "itemColor"
                :?> Raven.Raw.ListItemColorCallback
            let r = Marshal.AllocHGlobal(sizeof<float32>)
            let g = Marshal.AllocHGlobal(sizeof<float32>)
            let b = Marshal.AllocHGlobal(sizeof<float32>)
            let a = Marshal.AllocHGlobal(sizeof<float32>)
            try
                check "list view item color exception falls back to 0"
                    (throwingCallback.Invoke(listView.Value, 6, r, g, b, a, 0n) = 0)
            finally
                Marshal.FreeHGlobal r
                Marshal.FreeHGlobal g
                Marshal.FreeHGlobal b
                Marshal.FreeHGlobal a
            throwing.Dispose())

        withMountedWidget WidgetType.Table "table.cellColor" (fun table ->
            let mutable nextColor =
                ValueSome { R = 1.0f; G = 0.5f; B = 0.25f; A = 0.125f }
            let mutable cells = []
            let subscription =
                Table.onCellColor table (fun row column ->
                    cells <- (row, column) :: cells
                    nextColor)
            GC.Collect()
            GC.WaitForPendingFinalizers()
            let callback =
                widgetCallback table "cellColor"
                :?> Raven.Raw.TableCellColorCallback
            let r = Marshal.AllocHGlobal(sizeof<float32>)
            let g = Marshal.AllocHGlobal(sizeof<float32>)
            let b = Marshal.AllocHGlobal(sizeof<float32>)
            let a = Marshal.AllocHGlobal(sizeof<float32>)
            try
                let result =
                    callback.Invoke(table.Value, 2, 3, r, g, b, a, 0n)
                check "table cell color returns 1" (result = 1)
                check "table cell color receives the row and column"
                    (cells = [(2, 3)])
                check "table cell color writes all four components"
                    (readFloat32 r = 1.0f && readFloat32 g = 0.5f
                     && readFloat32 b = 0.25f && readFloat32 a = 0.125f)
                nextColor <- ValueNone
                check "table cell color ValueNone returns 0"
                    (callback.Invoke(table.Value, 4, 5, r, g, b, a, 0n) = 0)
            finally
                Marshal.FreeHGlobal r
                Marshal.FreeHGlobal g
                Marshal.FreeHGlobal b
                Marshal.FreeHGlobal a
            subscription.Dispose()
            check "table cell color unsubscribes"
                ((EventTestHooks.widget table "cellColor").IsNone)

            let throwing =
                Table.onCellColor table (fun _ _ -> failwith "color failure")
            let throwingCallback =
                widgetCallback table "cellColor"
                :?> Raven.Raw.TableCellColorCallback
            let r = Marshal.AllocHGlobal(sizeof<float32>)
            let g = Marshal.AllocHGlobal(sizeof<float32>)
            let b = Marshal.AllocHGlobal(sizeof<float32>)
            let a = Marshal.AllocHGlobal(sizeof<float32>)
            try
                check "table cell color exception falls back to 0"
                    (throwingCallback.Invoke(table.Value, 6, 7, r, g, b, a, 0n) = 0)
            finally
                Marshal.FreeHGlobal r
                Marshal.FreeHGlobal g
                Marshal.FreeHGlobal b
                Marshal.FreeHGlobal a
            throwing.Dispose())

        withMountedWidget WidgetType.Button "touch" (fun button ->
            let mutable touches = []
            let subscription =
                WidgetEvents.onTouch button (fun event ->
                    touches <- event :: touches
                    false)
            GC.Collect()
            GC.WaitForPendingFinalizers()
            Testing.testTap button |> ignore
            let phases = touches |> List.map (fun event -> event.Phase) |> List.rev
            check "widget touch callback receives down and up"
                (phases = [ TouchPhase.Down; TouchPhase.Up ])
            check "widget touch callback marshals the target"
                (touches |> List.forall (fun event -> event.Target = button))
            subscription.Dispose()
            Testing.testTap button |> ignore
            check "widget touch callback unsubscribes" (List.length touches = 2)

            let throwing = WidgetEvents.onTouch button (fun _ -> failwith "callback failure")
            Testing.testTap button |> ignore
            throwing.Dispose()
            let mutable afterThrow = 0
            let okay =
                WidgetEvents.onTouch button (fun _ ->
                    afterThrow <- afterThrow + 1
                    false)
            Testing.testTap button |> ignore
            check "widget touch callback exception does not break later events" (afterThrow = 2)
            okay.Dispose())

        withMountedWidget WidgetType.TextInput "input.event" (fun input ->
            let mutable events = []
            let subscription =
                WidgetEvents.onEvent input (fun event ->
                    events <- event :: events
                    false)
            GC.Collect()
            GC.WaitForPendingFinalizers()
            Testing.testKey (WidgetTarget input) Key.A (enum<Modifier> 0) |> ignore
            check "widget event callback receives the key"
                (events |> List.exists (fun event ->
                    event.Type = EventType.KeyDown && event.Key = Key.A
                    && event.Target = input))
            check "widget event callback marshals the window"
                (match Widget.getWindow input with
                 | ValueSome window -> events |> List.forall (fun event -> event.Window = window)
                 | ValueNone -> false)
            subscription.Dispose()
            let before = List.length events
            Testing.testKey (WidgetTarget input) Key.B (enum<Modifier> 0) |> ignore
            check "widget event callback unsubscribes" (List.length events = before)

            let throwing = WidgetEvents.onEvent input (fun _ -> failwith "callback failure")
            Testing.testKey (WidgetTarget input) Key.C (enum<Modifier> 0) |> ignore
            throwing.Dispose()
            let mutable afterThrow = 0
            let okay =
                WidgetEvents.onEvent input (fun _ ->
                    afterThrow <- afterThrow + 1
                    false)
            Testing.testKey (WidgetTarget input) Key.D (enum<Modifier> 0) |> ignore
            check "widget event callback exception does not break later events" (afterThrow > 0)
            okay.Dispose())

        withMountedWidget WidgetType.NodeGraph "graph.connect" (fun graph ->
            let nodeA = Tools.nodeGraphAddNode graph "A" 40.0f 40.0f
            let nodeB = Tools.nodeGraphAddNode graph "B" 200.0f 40.0f
            let outPin = Tools.nodeGraphAddOutput graph nodeA "out" (Some "number")
            let inPin = Tools.nodeGraphAddInput graph nodeB "in" (Some "number")
            Core.drawFrame() |> ignore
            Core.waitFrame 0.0 |> ignore
            match Widget.getWindow graph with
            | ValueNone -> check "node graph connect callback" false
            | ValueSome window ->
                // The testing API has no drag from a point: inject the mouse
                // events a wire drag sends, from the output pin to the input.
                let windowPoint pin =
                    let canvasX, canvasY = Tools.nodeGraphGetPinPosition graph pin
                    let x, y = Tools.nodeGraphFromCanvas graph canvasX canvasY
                    let wx, wy, _, _ = Widget.getRect graph
                    wx + x, wy + y
                let dragWire () =
                    let outX, outY = windowPoint outPin
                    let inX, inY = windowPoint inPin
                    Raven.Raw.Rwindow_inject_mouse_move(window.Value, outX, outY)
                    Raven.Raw.Rwindow_inject_mouse_button(
                        window.Value, Raven.Raw.MouseButton.Left, 1)
                    for step in 1..4 do
                        let t = float32 step / 4.0f
                        Raven.Raw.Rwindow_inject_mouse_move(
                            window.Value,
                            outX + (inX - outX) * t,
                            outY + (inY - outY) * t)
                    Raven.Raw.Rwindow_inject_mouse_button(
                        window.Value, Raven.Raw.MouseButton.Left, 0)
                    Core.drawFrame() |> ignore
                let mutable calls = []
                let first =
                    NodeGraph.onConnect graph (fun output input ->
                        calls <- (output, input) :: calls
                        true)
                GC.Collect()
                GC.WaitForPendingFinalizers()
                dragWire ()
                check "node graph connect callback receives the pins"
                    (calls = [(outPin, inPin)] && Tools.nodeGraphGetLinkCount graph = 1)
                let link = Tools.nodeGraphGetLink graph 0
                Tools.nodeGraphDisconnect graph link
                check "node graph connect callback true makes the link"
                    (Tools.nodeGraphGetLinkCount graph = 0)
                first.Dispose()
                dragWire ()
                check "node graph connect callback unsubscribes"
                    (calls = [(outPin, inPin)])
                // With no callback the wire links: remove it for the next drag.
                if Tools.nodeGraphGetLinkCount graph > 0 then
                    Tools.nodeGraphDisconnect graph (Tools.nodeGraphGetLink graph 0)

                let throwing =
                    NodeGraph.onConnect graph (fun _ _ -> failwith "callback failure")
                dragWire ()
                throwing.Dispose()
                check "node graph connect exception refuses the link"
                    (Tools.nodeGraphGetLinkCount graph = 0)

                let mutable refusals = 0
                let refused =
                    NodeGraph.onConnect graph (fun _ _ ->
                        refusals <- refusals + 1
                        false)
                dragWire ()
                refused.Dispose()
                check "node graph connect false refuses the link"
                    (refusals = 1 && Tools.nodeGraphGetLinkCount graph = 0)

                let mutable accepted = 0
                let okay =
                    NodeGraph.onConnect graph (fun _ _ ->
                        accepted <- accepted + 1
                        true)
                dragWire ()
                check "node graph connect exception does not break later callbacks"
                    (accepted = 1 && Tools.nodeGraphGetLinkCount graph = 1)
                okay.Dispose())

        withMountedWidget WidgetType.MapView "map.view" (fun map ->
            let mutable views = []
            let subscription =
                MapView.onViewChanged map (fun latitude longitude zoom ->
                    views <- (latitude, longitude, zoom) :: views)
            GC.Collect()
            GC.WaitForPendingFinalizers()
            Testing.testKey (WidgetTarget map) Key.Right (enum<Modifier> 0) |> ignore
            check "map view changed callback receives the typed view"
                (match views with
                 | [(latitude, longitude, zoom)] ->
                     abs latitude < 1e-6
                     && abs (longitude - 56.25) < 0.01
                     && zoom = 1.0
                 | _ -> false)
            subscription.Dispose()
            Testing.testKey (WidgetTarget map) Key.Right (enum<Modifier> 0) |> ignore
            check "map view changed callback unsubscribes" (List.length views = 1)

            let throwing =
                MapView.onViewChanged map (fun _ _ _ -> failwith "callback failure")
            Testing.testKey (WidgetTarget map) Key.Right (enum<Modifier> 0) |> ignore
            throwing.Dispose()
            let mutable afterThrow = 0
            let okay =
                MapView.onViewChanged map (fun _ _ _ -> afterThrow <- afterThrow + 1)
            Testing.testKey (WidgetTarget map) Key.Right (enum<Modifier> 0) |> ignore
            check "map view changed exception does not break later events" (afterThrow = 1)
            okay.Dispose())

        withMountedWidget WidgetType.Label "destroy.callback" (fun label ->
            let mutable destroyed = 0
            let subscription =
                WidgetEvents.onDestroy label (fun () -> destroyed <- destroyed + 1)
            GC.Collect()
            GC.WaitForPendingFinalizers()
            Widget.destroy label
            check "widget destroy callback survives GC" (destroyed = 1)
            subscription.Dispose())

        withMountedWidget WidgetType.Label "destroy.disposed" (fun label ->
            let mutable destroyed = 0
            let subscription =
                WidgetEvents.onDestroy label (fun () -> destroyed <- destroyed + 1)
            subscription.Dispose()
            Widget.destroy label
            check "widget destroy callback unsubscribes" (destroyed = 0))

        withMountedWidget WidgetType.Vbox "destroy.exception" (fun box ->
            let mountLabel name =
                match Widget.create WidgetType.Label with
                | Error error ->
                    Console.Error.WriteLine($"FAIL test label: {Error.toString error}")
                    failures <- failures + 1
                    None
                | Ok label ->
                    Widget.setName label name
                    Widget.addChild box label |> ignore
                    Core.drawFrame() |> ignore
                    Some label
            match mountLabel "destroy.throwing" with
            | None -> ()
            | Some label ->
                let throwing =
                    WidgetEvents.onDestroy label (fun () -> failwith "callback failure")
                Widget.destroy label
                throwing.Dispose()
                match mountLabel "destroy.after" with
                | None -> ()
                | Some next ->
                    let mutable destroyed = 0
                    let subscription =
                        WidgetEvents.onDestroy next (fun () -> destroyed <- destroyed + 1)
                    Widget.destroy next
                    subscription.Dispose()
                    check "widget destroy exception does not break later callbacks"
                        (destroyed = 1))

        withTestWindow (fun window ->
            match Widget.create WidgetType.TextInput with
            | Error error ->
                Console.Error.WriteLine($"FAIL test input: {Error.toString error}")
                failures <- failures + 1
            | Ok input ->
                Window.setContent window input
                Core.drawFrame() |> ignore
                Core.waitFrame 0.0 |> ignore
                let mutable widgetKeys = 0
                let widgetSubscription =
                    WidgetEvents.onEvent input (fun event ->
                        if event.Type = EventType.KeyDown then
                            widgetKeys <- widgetKeys + 1
                        false)
                let mutable seen = []
                let hook =
                    WindowEvents.onEventHook window (fun event ->
                        seen <- event :: seen
                        true)
                GC.Collect()
                GC.WaitForPendingFinalizers()
                Testing.testKey (WidgetTarget input) Key.A (enum<Modifier> 0) |> ignore
                check "window event hook receives the typed event"
                    (seen |> List.exists (fun event ->
                        event.Type = EventType.KeyDown
                        && event.Key = Key.A
                        && event.Window = window))
                check "window event hook returning true consumes the event"
                    (widgetKeys = 0)
                hook.Dispose()
                Testing.testKey (WidgetTarget input) Key.B (enum<Modifier> 0) |> ignore
                check "window event hook unsubscribes" (widgetKeys > 0)

                let throwing =
                    WindowEvents.onEventHook window (fun _ -> failwith "callback failure")
                let before = widgetKeys
                Testing.testKey (WidgetTarget input) Key.C (enum<Modifier> 0) |> ignore
                check "window event hook exception falls back to not handled"
                    (widgetKeys > before)
                throwing.Dispose()

                let mutable later = 0
                let okay =
                    WindowEvents.onEventHook window (fun _ ->
                        later <- later + 1
                        false)
                Testing.testKey (WidgetTarget input) Key.D (enum<Modifier> 0) |> ignore
                check "window event hook exception does not break later hooks" (later > 0)
                okay.Dispose()
                widgetSubscription.Dispose())

        withMountedWidget WidgetType.Checkbox "check" (fun checkbox ->
            let mutable changed = ValueNone
            let sub = Checkbox.onChanged checkbox (fun value -> changed <- ValueSome value)
            Testing.testClick checkbox |> ignore
            check "checkbox changed callback" (changed = ValueSome true)
            sub.Dispose())

        withMountedWidget WidgetType.SpinBox "spin" (fun spinBox ->
            Controls.spinBoxSetRange spinBox 0.0 10.0
            Controls.spinBoxSetStep spinBox 1.0
            Controls.spinBoxSetValue spinBox 0.0
            Core.drawFrame() |> ignore
            let mutable values = []
            let sub = SpinBox.onChanged spinBox (fun value -> values <- value :: values)
            GC.Collect()
            GC.WaitForPendingFinalizers()
            Testing.testKey (WidgetTarget spinBox) Key.Up (enum<Modifier> 0) |> ignore
            check "spin box changed callback receives the new value" (values = [1.0])
            sub.Dispose()
            Testing.testKey (WidgetTarget spinBox) Key.Up (enum<Modifier> 0) |> ignore
            check "spin box callback unsubscribes" (values = [1.0])

            let mutable afterThrow = 0
            let throwing = SpinBox.onChanged spinBox (fun _ -> failwith "callback failure")
            Testing.testKey (WidgetTarget spinBox) Key.Up (enum<Modifier> 0) |> ignore
            throwing.Dispose()
            let okay = SpinBox.onChanged spinBox (fun _ -> afterThrow <- afterThrow + 1)
            Testing.testKey (WidgetTarget spinBox) Key.Up (enum<Modifier> 0) |> ignore
            check "spin box callback exception does not break later events" (afterThrow = 1)
            okay.Dispose())

        withMountedWidget WidgetType.ComboBox "combo" (fun comboBox ->
            Controls.comboBoxAddItem comboBox "first" |> ignore
            Controls.comboBoxAddItem comboBox "second" |> ignore
            Controls.comboBoxAddItem comboBox "third" |> ignore
            Controls.comboBoxSetSelected comboBox 0
            Core.drawFrame() |> ignore
            let mutable selected = []
            let sub = ComboBox.onChanged comboBox (fun index -> selected <- index :: selected)
            GC.Collect()
            GC.WaitForPendingFinalizers()
            Testing.testKey (WidgetTarget comboBox) Key.Down (enum<Modifier> 0) |> ignore
            check "combo box changed callback receives the new index" (selected = [1])
            sub.Dispose()
            Testing.testKey (WidgetTarget comboBox) Key.Down (enum<Modifier> 0) |> ignore
            check "combo box callback unsubscribes" (selected = [1])

            let mutable afterThrow = 0
            Controls.comboBoxSetSelected comboBox 0
            let throwing = ComboBox.onChanged comboBox (fun _ -> failwith "callback failure")
            Testing.testKey (WidgetTarget comboBox) Key.Down (enum<Modifier> 0) |> ignore
            throwing.Dispose()
            Controls.comboBoxSetSelected comboBox 0
            let okay = ComboBox.onChanged comboBox (fun _ -> afterThrow <- afterThrow + 1)
            Testing.testKey (WidgetTarget comboBox) Key.Down (enum<Modifier> 0) |> ignore
            check "combo box callback exception does not break later events" (afterThrow = 1)
            okay.Dispose())

        withMountedWidget WidgetType.MenuItem "menu.item" (fun item ->
            Controls.menuItemSetShortcut item Key.F5 (enum<Modifier> 0)
            Core.drawFrame() |> ignore
            Core.waitFrame 0.0 |> ignore
            let mutable clicks = 0
            let sub = MenuItem.onClicked item (fun () -> clicks <- clicks + 1)
            GC.Collect()
            GC.WaitForPendingFinalizers()
            Testing.testKey (WidgetTarget item) Key.F5 (enum<Modifier> 0) |> ignore
            check "menu item callback survives GC" (clicks = 1)
            sub.Dispose()
            Testing.testKey (WidgetTarget item) Key.F5 (enum<Modifier> 0) |> ignore
            check "menu item callback unsubscribes" (clicks = 1)

            let mutable afterThrow = 0
            let throwing = MenuItem.onClicked item (fun () -> failwith "callback failure")
            Testing.testKey (WidgetTarget item) Key.F5 (enum<Modifier> 0) |> ignore
            throwing.Dispose()
            let okay = MenuItem.onClicked item (fun () -> afterThrow <- afterThrow + 1)
            Testing.testKey (WidgetTarget item) Key.F5 (enum<Modifier> 0) |> ignore
            check "menu item callback exception does not break later events" (afterThrow = 1)
            okay.Dispose())

        withMountedWidget WidgetType.Table "table" (fun table ->
            Controls.tableAddColumn table "name" 120.0f |> ignore
            Controls.tableAddRow table (Some "first") |> ignore
            Controls.tableAddRow table (Some "second") |> ignore
            Core.drawFrame() |> ignore
            Core.waitFrame 0.0 |> ignore
            let mutable rows = []
            let sub = Table.onSelectionChanged table (fun row -> rows <- row :: rows)
            GC.Collect()
            GC.WaitForPendingFinalizers()
            Testing.testKey (WidgetTarget table) Key.Down (enum<Modifier> 0) |> ignore
            check "table selection callback receives the row" (rows = [0])
            sub.Dispose()
            Testing.testKey (WidgetTarget table) Key.Down (enum<Modifier> 0) |> ignore
            check "table selection callback unsubscribes" (rows = [0])

            let mutable afterThrow = 0
            let throwing = Table.onSelectionChanged table (fun _ -> failwith "callback failure")
            Testing.testKey (WidgetTarget table) Key.Up (enum<Modifier> 0) |> ignore
            throwing.Dispose()
            let okay = Table.onSelectionChanged table (fun row -> afterThrow <- afterThrow + row)
            Testing.testKey (WidgetTarget table) Key.Down (enum<Modifier> 0) |> ignore
            check "table selection callback exception does not break later events" (afterThrow = 1)
            okay.Dispose())

        withMountedWidget WidgetType.Timeline "timeline" (fun timeline ->
            let mutable times = []
            let sub = Timeline.onTime timeline (fun time -> times <- time :: times)
            GC.Collect()
            GC.WaitForPendingFinalizers()
            Testing.testKey (WidgetTarget timeline) Key.Right (enum<Modifier> 0) |> ignore
            check "timeline callback receives the time"
                (times = [Tools.timelineGetTime timeline])
            let firstTime = Tools.timelineGetTime timeline
            sub.Dispose()
            Testing.testKey (WidgetTarget timeline) Key.Right (enum<Modifier> 0) |> ignore
            check "timeline callback unsubscribes"
                (times = [firstTime])

            let mutable afterThrow = 0
            let throwing = Timeline.onTime timeline (fun _ -> failwith "callback failure")
            Testing.testKey (WidgetTarget timeline) Key.Right (enum<Modifier> 0) |> ignore
            throwing.Dispose()
            let okay = Timeline.onTime timeline (fun _ -> afterThrow <- afterThrow + 1)
            Testing.testKey (WidgetTarget timeline) Key.Right (enum<Modifier> 0) |> ignore
            check "timeline callback exception does not break later events" (afterThrow = 1)
            okay.Dispose())

        withMountedWidget WidgetType.TextEditor "editor.changed" (fun editor ->
            let mutable changes = 0
            let sub = TextEditorEvents.onChanged editor (fun () -> changes <- changes + 1)
            GC.Collect()
            GC.WaitForPendingFinalizers()
            Testing.testTypeText (WidgetTarget editor) "a" |> ignore
            check "text editor changed callback survives GC" (changes = 1)
            sub.Dispose()
            Testing.testTypeText (WidgetTarget editor) "b" |> ignore
            check "text editor changed callback unsubscribes" (changes = 1)

            let mutable afterThrow = 0
            let throwing = TextEditorEvents.onChanged editor (fun () -> failwith "callback failure")
            Testing.testTypeText (WidgetTarget editor) "c" |> ignore
            throwing.Dispose()
            let okay = TextEditorEvents.onChanged editor (fun () -> afterThrow <- afterThrow + 1)
            Testing.testTypeText (WidgetTarget editor) "d" |> ignore
            check "text editor changed callback exception does not break later events"
                (afterThrow = 1)
            okay.Dispose())

        withMountedWidget WidgetType.TextEditor "editor.hover" (fun editor ->
            let mutable hover : string option = Some "first tooltip"
            let mutable positions = []
            let subscription =
                TextEditorEvents.onHover editor (fun line column ->
                    positions <- (line, column) :: positions
                    hover)
            GC.Collect()
            GC.WaitForPendingFinalizers()
            let callback =
                widgetCallback editor "hover"
                :?> Raven.Raw.TextEditorHoverCallback
            try
                let first = callback.Invoke(editor.Value, 2, 3, 0n)
                check "hover returns a UTF-8 copy"
                    (Marshal.PtrToStringUTF8 first = "first tooltip")
                check "hover receives the line and column" (positions = [(2, 3)])
                hover <- Some "second tooltip"
                let second = callback.Invoke(editor.Value, 4, 5, 0n)
                check "hover replacement allocates a new buffer"
                    (second <> 0n && second <> first)
                check "hover copies the replacement"
                    (Marshal.PtrToStringUTF8 second = "second tooltip")
                hover <- None
                check "hover None returns null"
                    (callback.Invoke(editor.Value, 6, 7, 0n) = 0n)
            finally
                subscription.Dispose()
            check "hover unsubscribes"
                ((EventTestHooks.widget editor "hover").IsNone)

            let stale = TextEditorEvents.onHover editor (fun _ _ -> Some "stale")
            let staleCallback =
                widgetCallback editor "hover"
                :?> Raven.Raw.TextEditorHoverCallback
            let stalePointer = staleCallback.Invoke(editor.Value, 0, 0, 0n)
            check "stale hover returns a UTF-8 copy"
                (Marshal.PtrToStringUTF8 stalePointer = "stale")
            let current = TextEditorEvents.onHover editor (fun _ _ -> Some "current")
            let currentCallback =
                widgetCallback editor "hover"
                :?> Raven.Raw.TextEditorHoverCallback
            let currentPointer = currentCallback.Invoke(editor.Value, 1, 1, 0n)
            check "current hover returns a UTF-8 copy"
                (Marshal.PtrToStringUTF8 currentPointer = "current")
            stale.Dispose()
            check "stale hover dispose keeps the newer callback"
                (match EventTestHooks.widget editor "hover" with
                 | Some token -> obj.ReferenceEquals(token, currentCallback)
                 | None -> false)
            check "stale hover dispose keeps the newer buffer"
                (Marshal.PtrToStringUTF8 currentPointer = "current")
            current.Dispose()

            let throwing =
                TextEditorEvents.onHover editor (fun _ _ -> failwith "hover failure")
            let throwingCallback =
                widgetCallback editor "hover"
                :?> Raven.Raw.TextEditorHoverCallback
            check "hover exception falls back to null"
                (throwingCallback.Invoke(editor.Value, 0, 0, 0n) = 0n)
            throwing.Dispose())

        withMountedWidget WidgetType.TileView "tile.dragData" (fun tileView ->
            let mutable data : string option = Some "first payload"
            let subscription = TileView.onDragData tileView (fun () -> data)
            GC.Collect()
            GC.WaitForPendingFinalizers()
            let callback =
                widgetCallback tileView "dragData"
                :?> Raven.Raw.TileDragDataCallback
            try
                let first = callback.Invoke(tileView.Value, 0n)
                check "tile drag data returns a UTF-8 copy"
                    (Marshal.PtrToStringUTF8 first = "first payload")
                data <- Some "second payload"
                let second = callback.Invoke(tileView.Value, 0n)
                check "tile drag data replacement allocates a new buffer"
                    (second <> 0n && second <> first)
                check "tile drag data copies the replacement"
                    (Marshal.PtrToStringUTF8 second = "second payload")
                data <- None
                check "tile drag data None returns null"
                    (callback.Invoke(tileView.Value, 0n) = 0n)
            finally
                subscription.Dispose()
            check "tile drag data unsubscribes"
                ((EventTestHooks.widget tileView "dragData").IsNone)

            let throwing =
                TileView.onDragData tileView (fun () -> failwith "drag data failure")
            let throwingCallback =
                widgetCallback tileView "dragData"
                :?> Raven.Raw.TileDragDataCallback
            check "tile drag data exception falls back to null"
                (throwingCallback.Invoke(tileView.Value, 0n) = 0n)
            throwing.Dispose())

        withMountedWidget WidgetType.Table "table.activated" (fun table ->
            Controls.tableAddColumn table "name" 120.0f |> ignore
            Controls.tableAddRow table (Some "first") |> ignore
            Controls.tableAddRow table (Some "second") |> ignore
            Core.drawFrame() |> ignore
            Core.waitFrame 0.0 |> ignore
            Testing.testKey (WidgetTarget table) Key.Down (enum<Modifier> 0) |> ignore
            let mutable rows = []
            let sub = Table.onActivated table (fun row -> rows <- row :: rows)
            GC.Collect()
            GC.WaitForPendingFinalizers()
            Testing.testKey (WidgetTarget table) Key.Enter (enum<Modifier> 0) |> ignore
            check "table activated callback receives the row" (rows = [0])
            sub.Dispose()
            Testing.testKey (WidgetTarget table) Key.Enter (enum<Modifier> 0) |> ignore
            check "table activated callback unsubscribes" (rows = [0])

            let mutable afterThrow = 0
            let throwing = Table.onActivated table (fun _ -> failwith "callback failure")
            Testing.testKey (WidgetTarget table) Key.Enter (enum<Modifier> 0) |> ignore
            throwing.Dispose()
            let okay = Table.onActivated table (fun _ -> afterThrow <- afterThrow + 1)
            Testing.testKey (WidgetTarget table) Key.Enter (enum<Modifier> 0) |> ignore
            check "table activated callback exception does not break later events"
                (afterThrow = 1)
            okay.Dispose())

        withMountedWidget WidgetType.TabView "tabs.close" (fun tabs ->
            Layout.tabViewSetDocuments tabs true
            let addPage title =
                match Widget.create WidgetType.Label with
                | Error error ->
                    Console.Error.WriteLine($"FAIL test page: {Error.toString error}")
                    failures <- failures + 1
                    None
                | Ok page ->
                    Layout.tabViewAddTab tabs title page |> ignore
                    Some page
            let closeTab () =
                Testing.testClickAt (WidgetTarget tabs) 10.0f 5.0f MouseButton.Middle 1
                    (enum<Modifier> 0) |> ignore
            match addPage "one" with
            | None -> ()
            | Some page ->
                Core.drawFrame() |> ignore
                Core.waitFrame 0.0 |> ignore
                let activeBefore = Subscription.ActiveCount ()
                let mutable pageDestroyed = 0
                let pageSub =
                    WidgetEvents.onDestroy page (fun () ->
                        pageDestroyed <- pageDestroyed + 1)
                let mutable closed = []
                let sub =
                    TabView.onClose tabs (fun index content ->
                        closed <- (index, content) :: closed
                        true)
                GC.Collect()
                GC.WaitForPendingFinalizers()
                closeTab ()
                Core.drawFrame() |> ignore
                check "tab close callback receives the index and the page"
                    (closed = [(0, page)])
                check "tab close callback true deletes and prunes the page"
                    (Layout.tabViewGetTabCount tabs = 0
                     && not (Widget.isValid page)
                     && pageDestroyed = 1
                     && (EventTestHooks.widget page "destroy").IsNone)
                check "tab close releases page subscriptions"
                    (Subscription.ActiveCount () = activeBefore + 1)
                sub.Dispose()
                pageSub.Dispose()

                match addPage "two" with
                | None -> ()
                | Some _ ->
                    Core.drawFrame() |> ignore
                    Core.waitFrame 0.0 |> ignore
                    closeTab ()
                    check "tab close callback unsubscribes"
                        (closed = [(0, page)] && Layout.tabViewGetTabCount tabs = 0)

                    match addPage "three" with
                    | None -> ()
                    | Some _ ->
                        Core.drawFrame() |> ignore
                        Core.waitFrame 0.0 |> ignore
                        let throwing =
                            TabView.onClose tabs (fun _ _ -> failwith "callback failure")
                        closeTab ()
                        check "tab close callback exception keeps the page"
                            (Layout.tabViewGetTabCount tabs = 1)
                        throwing.Dispose()
                        let mutable afterThrow = 0
                        let okay =
                            TabView.onClose tabs (fun _ _ ->
                                afterThrow <- afterThrow + 1
                                true)
                        closeTab ()
                        check "tab close callback exception does not break later events"
                            (afterThrow = 1 && Layout.tabViewGetTabCount tabs = 0)
                        okay.Dispose())

        // A TabView.onClose handler that raw-destroys the page and returns
        // true, false or raises still queues the pre-handler snapshot.
        withMountedWidget WidgetType.TabView "tabs.close.raw" (fun tabs ->
            Layout.tabViewSetDocuments tabs true
            let addPage title =
                match Widget.create WidgetType.Label with
                | Error _ -> None
                | Ok page ->
                    Layout.tabViewAddTab tabs title page |> ignore
                    Some page
            let closeTab () =
                Testing.testClickAt (WidgetTarget tabs) 10.0f 5.0f MouseButton.Middle 1
                    (enum<Modifier> 0) |> ignore
            for mode in [ 1; 2; 3 ] do
                match addPage ("raw-" + string mode) with
                | None -> check ("tab raw close mode " + string mode + " setup") false
                | Some page ->
                    Core.drawFrame() |> ignore
                    Core.waitFrame 0.0 |> ignore
                    let activeBefore = Subscription.ActiveCount ()
                    let pageSub = WidgetEvents.onDestroy page (fun () -> ())
                    let closeSub =
                        TabView.onClose tabs (fun _ content ->
                            Raven.Raw.Rwidget_destroy content.Value
                            match mode with
                            | 1 -> true
                            | 2 -> false
                            | _ -> failwith "raw tab close failure")
                    closeTab ()
                    Core.pollEvents()
                    check ("TabView.onClose raw-destroy mode " + string mode + " prunes page")
                        (not (Widget.isValid page)
                         && Runtime.isHandleDestroyed page.Packed
                         && Layout.tabViewGetTabCount tabs = 0
                         && (EventTestHooks.widget page "destroy").IsNone
                         && Subscription.ActiveCount () = activeBefore + 1)
                    closeSub.Dispose()
                    pageSub.Dispose())

        withMountedWidget WidgetType.Vbox "link" (fun box ->
            match Widget.create WidgetType.Label with
            | Error error ->
                Console.Error.WriteLine($"FAIL test label: {Error.toString error}")
                failures <- failures + 1
            | Ok label ->
                Controls.labelSetText label "[task8](action:test.task8)"
                Controls.labelSetMarkdown label true
                Widget.addChild box label |> ignore
                Core.drawFrame() |> ignore
                Core.waitFrame 0.0 |> ignore
                let _, _, _, height = Widget.getRect label
                let clickLink () =
                    Testing.testClickAt (WidgetTarget label) 4.0f (height * 0.5f)
                        MouseButton.Left 1 (enum<Modifier> 0) |> ignore
                let mutable links = []
                let sub = Label.onLink label (fun url -> links <- url :: links)
                GC.Collect()
                GC.WaitForPendingFinalizers()
                clickLink ()
                check "label link callback receives the address" (links = ["action:test.task8"])
                sub.Dispose()
                clickLink ()
                check "label link callback unsubscribes" (links = ["action:test.task8"])

                let mutable afterThrow = 0
                let throwing = Label.onLink label (fun _ -> failwith "callback failure")
                clickLink ()
                throwing.Dispose()
                let okay = Label.onLink label (fun _ -> afterThrow <- afterThrow + 1)
                clickLink ()
                check "label link callback exception does not break later events" (afterThrow = 1)
                okay.Dispose())

        withMountedWidget WidgetType.Slider "payload.number" (fun slider ->
            Controls.sliderSetValue slider 0.75f
            let mutable got = ValueNone
            match Action.bindNumber "test.number" (fun value -> got <- ValueSome value) with
            | Error error ->
                Console.Error.WriteLine($"FAIL Action.bindNumber: {Error.toString error}")
                failures <- failures + 1
            | Ok subscription ->
                Action.fireFrom slider "test.number"
                check "number action receives 0.75" (got = ValueSome 0.75)
                subscription.Dispose()
                Action.fireFrom slider "test.number"
                check "number action unsubscribes" (got = ValueSome 0.75))

        withMountedWidget WidgetType.TextInput "payload.text" (fun input ->
            Controls.textInputSetText input "payload"
            let mutable got = ValueNone
            match Action.bindText "test.text" (fun value -> got <- ValueSome value) with
            | Error error ->
                Console.Error.WriteLine($"FAIL Action.bindText: {Error.toString error}")
                failures <- failures + 1
            | Ok subscription ->
                Action.fireFrom input "test.text"
                check "text action receives payload" (got = ValueSome "payload")
                subscription.Dispose()
                Action.fireFrom input "test.text"
                check "text action unsubscribes" (got = ValueSome "payload"))

        withMountedWidget WidgetType.Checkbox "payload.flag" (fun checkbox ->
            Controls.checkboxSetChecked checkbox true
            let mutable got = ValueNone
            match Action.bindFlag "test.flag" (fun value -> got <- ValueSome value) with
            | Error error ->
                Console.Error.WriteLine($"FAIL Action.bindFlag: {Error.toString error}")
                failures <- failures + 1
            | Ok subscription ->
                Action.fireFrom checkbox "test.flag"
                check "flag action receives true" (got = ValueSome true)
                subscription.Dispose()
                Action.fireFrom checkbox "test.flag"
                check "flag action unsubscribes" (got = ValueSome true))

        withMountedWidget WidgetType.Slider "payload.rebind" (fun slider ->
            let mutable plain = 0
            let mutable typed = 0
            match Action.bind "test.rebind.payload" (fun _ _ -> plain <- plain + 1) with
            | Error error ->
                Console.Error.WriteLine($"FAIL Action.bind: {Error.toString error}")
                failures <- failures + 1
            | Ok plainSubscription ->
                match Action.bindNumber "test.rebind.payload" (fun _ -> typed <- typed + 1) with
                | Error error ->
                    Console.Error.WriteLine($"FAIL Action.bindNumber: {Error.toString error}")
                    failures <- failures + 1
                | Ok numberSubscription ->
                    plainSubscription.Dispose()
                    Action.fireFrom slider "test.rebind.payload"
                    check "disposing the replaced plain binding keeps the payload binding"
                        (plain = 0 && typed = 1)
                    numberSubscription.Dispose())

        withMountedWidget WidgetType.Slider "payload.reverse" (fun slider ->
            let mutable plain = 0
            match Action.bindNumber "test.reverse" (fun _ -> ()) with
            | Error error ->
                Console.Error.WriteLine($"FAIL Action.bindNumber: {Error.toString error}")
                failures <- failures + 1
            | Ok numberSubscription ->
                match Action.bind "test.reverse" (fun _ _ -> plain <- plain + 1) with
                | Error error ->
                    Console.Error.WriteLine($"FAIL Action.bind: {Error.toString error}")
                    failures <- failures + 1
                | Ok plainSubscription ->
                    numberSubscription.Dispose()
                    Action.fireFrom slider "test.reverse"
                    check "disposing the replaced payload binding keeps the plain binding"
                        (plain = 1)
                    plainSubscription.Dispose())

        withTestWindow (fun window ->
            let makeLabel name =
                match Widget.create WidgetType.Label with
                | Ok label ->
                    Widget.setName label name
                    Window.setContent window label
                    Core.waitFrame 0.0 |> ignore
                    label
                | Error error -> failwith (Error.toString error)

            let first = makeLabel "ref.status"
            let reference = WidgetRef(window, "ref.status")
            check "WidgetRef gets the widget" (reference.Get().Value = first.Value)

            Widget.destroy first
            let second = makeLabel "ref.status"
            check "WidgetRef refreshes a stale handle" (reference.Get().Value = second.Value)
            Raven.Raw.Rwidget_destroy second.Value
            let third = makeLabel "ref.status"
            check "WidgetRef refreshes after a native destroy"
                (reference.Get().Value = third.Value)

            let missing = WidgetRef(window, "ref.missing")
            check "WidgetRef.TryGet missing" (missing.TryGet().IsNone)
            check "WidgetRef.Get missing throws"
                (try missing.Get() |> ignore; false
                 with :? InvalidOperationException -> true)

            let mutable offThreadRaised = false
            let worker = Thread(fun () ->
                try reference.Get() |> ignore
                with :? InvalidOperationException -> offThreadRaised <- true)
            worker.Start()
            worker.Join()
            check "WidgetRef.Get off the UI thread raises" offThreadRaised)

        check "number action with an empty name is an error"
            ((Action.bindNumber "" (fun _ -> ())).IsError)
        check "text action with an empty name is an error"
            ((Action.bindText "" (fun _ -> ())).IsError)
        check "flag action with an empty name is an error"
            ((Action.bindFlag "" (fun _ -> ())).IsError)

        let red : Pixels =
            { Data = [| 255uy; 0uy; 0uy; 255uy |]
              Width = 1
              Height = 1 }
        match Resources.imageEncodePng red with
        | ValueNone -> check "PNG round trip encodes" false
        | ValueSome png ->
            check "PNG round trip encodes" (png.Length > 0)
            match Resources.imageDecode png with
            | ValueNone -> check "PNG round trip decodes" false
            | ValueSome decoded ->
                check "PNG round trip keeps the size"
                    (decoded.Width = 1 && decoded.Height = 1)
                check "PNG round trip keeps the RGBA bytes" (decoded.Data = red.Data)

        let twoByTwo : Pixels =
            { Data = Array.init 16 (fun index -> byte (index * 16))
              Width = 2
              Height = 2 }
        match Resources.textureCreateFromPixels twoByTwo with
        | Error error ->
            Console.Error.WriteLine($"FAIL textureCreateFromPixels: {Error.toString error}")
            failures <- failures + 1
        | Ok texture ->
            check "textureCreateFromPixels is valid" (Resources.textureIsValid texture)
            check "textureCreateFromPixels keeps the size"
                (Resources.textureGetSize texture = (2, 2))
            check "texture handles are Texture values (compile-time)"
                (ignore (texture : Texture); true)
            withMountedWidget WidgetType.Image "texture.image" (fun image ->
                Controls.imageSetTexture image (Some texture)
                check "imageSetTexture accepts a Texture option" (Resources.textureIsValid texture))
            try
                Resources.textureUpdate texture
                    { twoByTwo with Data = Array.create 16 7uy }
                check "textureUpdate accepts new pixels"
                    (Resources.textureIsValid texture
                     && Resources.textureGetSize texture = (2, 2))
            with error ->
                Console.Error.WriteLine($"FAIL textureUpdate: {error.Message}")
                failures <- failures + 1
            Resources.textureDestroy texture

        check "fileRead of a missing file is ValueNone"
            ((Resources.fileRead "/nonexistent/raven-fsharp-task-11").IsNone)

        let emptyPath = Path.GetTempFileName()
        try
            match Resources.fileRead emptyPath with
            | ValueSome bytes ->
                check "fileRead of an empty file gives an empty array" (bytes.Length = 0)
            | ValueNone ->
                check "fileRead of an empty file gives an empty array" false
        finally
            File.Delete emptyPath

        // The event marshalling helpers are internal so the tests can call
        // them with raw structs of their own: the null backend sends no pen,
        // gesture or external drop, and Raven owns the pointers during the
        // callback only.
        let penPointer = Marshal.AllocHGlobal(sizeof<Raven.Raw.PenEvent>)
        try
            let mutable rawPen = Unchecked.defaultof<Raven.Raw.PenEvent>
            rawPen.phase <- Raven.Raw.PenPhase.Move
            rawPen.window <- 71u
            rawPen.target <- 72u
            rawPen.x <- 1.5f
            rawPen.y <- 2.5f
            rawPen.local_x <- 3.5f
            rawPen.local_y <- 4.5f
            rawPen.pressure <- 0.75f
            rawPen.raw_pressure <- 0.5f
            rawPen.tilt_x <- 10.0f
            rawPen.tilt_y <- -20.0f
            rawPen.rotation <- 45.0f
            rawPen.eraser <- 1
            rawPen.buttons <- uint32 (int Raven.Raw.PenButton.Barrel)
            rawPen.modifiers <- uint32 (int Raven.Raw.Modifier.Shift)
            Marshal.StructureToPtr<Raven.Raw.PenEvent>(rawPen, penPointer, false)
            let pen = EventMarshal.pen penPointer
            check "EventMarshal.pen converts every field"
                (pen.Phase = PenPhase.Move
                 && pen.Window = Window.FromRaw 71u
                 && pen.Target = Widget.FromRaw 72u
                 && pen.X = 1.5f
                 && pen.Y = 2.5f
                 && pen.LocalX = 3.5f
                 && pen.LocalY = 4.5f
                 && pen.Pressure = 0.75f
                 && pen.RawPressure = 0.5f
                 && pen.TiltX = 10.0f
                 && pen.TiltY = -20.0f
                 && pen.Rotation = 45.0f
                 && pen.Eraser
                 && pen.Buttons = PenButton.Barrel
                 && pen.Modifiers = Modifier.Shift)
        finally
            Marshal.FreeHGlobal penPointer

        let gesturePointer = Marshal.AllocHGlobal(sizeof<Raven.Raw.GestureEvent>)
        try
            let mutable rawGesture = Unchecked.defaultof<Raven.Raw.GestureEvent>
            rawGesture.phase <- Raven.Raw.GesturePhase.Update
            rawGesture.window <- 73u
            rawGesture.target <- 74u
            rawGesture.x <- 5.0f
            rawGesture.y <- 6.0f
            rawGesture.local_x <- 7.0f
            rawGesture.local_y <- 8.0f
            rawGesture.scale <- 1.5f
            rawGesture.scale_delta <- 1.1f
            rawGesture.pan_x <- 9.0f
            rawGesture.pan_y <- 10.0f
            rawGesture.rotation <- 30.0f
            rawGesture.kind <- Raven.Raw.GestureKind.Pinch
            rawGesture.device <- Raven.Raw.GestureDevice.Touchscreen
            rawGesture.fingers <- 2
            rawGesture.total_x <- 11.0f
            rawGesture.total_y <- 12.0f
            rawGesture.rotation_delta <- 5.0f
            rawGesture.cancelled <- 1
            Marshal.StructureToPtr<Raven.Raw.GestureEvent>(rawGesture, gesturePointer, false)
            let gesture = EventMarshal.gesture gesturePointer
            check "EventMarshal.gesture converts every field"
                (gesture.Phase = GesturePhase.Update
                 && gesture.Window = Window.FromRaw 73u
                 && gesture.Target = Widget.FromRaw 74u
                 && gesture.X = 5.0f
                 && gesture.Y = 6.0f
                 && gesture.LocalX = 7.0f
                 && gesture.LocalY = 8.0f
                 && gesture.Scale = 1.5f
                 && gesture.ScaleDelta = 1.1f
                 && gesture.PanX = 9.0f
                 && gesture.PanY = 10.0f
                 && gesture.Rotation = 30.0f
                 && gesture.Kind = GestureKind.Pinch
                 && gesture.Device = GestureDevice.Touchscreen
                 && gesture.Fingers = 2
                 && gesture.TotalX = 11.0f
                 && gesture.TotalY = 12.0f
                 && gesture.RotationDelta = 5.0f
                 && gesture.Cancelled)
        finally
            Marshal.FreeHGlobal gesturePointer

        let firstPathPointer = Marshal.StringToCoTaskMemUTF8("/tmp/raven-one")
        let secondPathPointer = Marshal.StringToCoTaskMemUTF8("/tmp/raven-two")
        let dropTextPointer = Marshal.StringToCoTaskMemUTF8("dropped text")
        let pathArray = Marshal.AllocHGlobal(2 * IntPtr.Size)
        Marshal.WriteIntPtr(pathArray, 0, firstPathPointer)
        Marshal.WriteIntPtr(pathArray, IntPtr.Size, secondPathPointer)
        let dropPointer = Marshal.AllocHGlobal(sizeof<Raven.Raw.DropEvent>)
        try
            let mutable rawDrop = Unchecked.defaultof<Raven.Raw.DropEvent>
            rawDrop.phase <- Raven.Raw.DropPhase.Dropped
            rawDrop.window <- 75u
            rawDrop.x <- 13.0f
            rawDrop.y <- 14.0f
            rawDrop.local_x <- 15.0f
            rawDrop.local_y <- 16.0f
            rawDrop.paths <- pathArray
            rawDrop.path_count <- 2
            rawDrop.text <- dropTextPointer
            rawDrop.drag_type <- 0n
            rawDrop.drag_source <- 76u
            Marshal.StructureToPtr<Raven.Raw.DropEvent>(rawDrop, dropPointer, false)
            let drop = EventMarshal.drop dropPointer
            check "EventMarshal.drop copies the paths"
                (drop.Paths = ["/tmp/raven-one"; "/tmp/raven-two"])
            check "EventMarshal.drop copies the text and the widget"
                (drop.Text = Some "dropped text"
                 && drop.DragType = None
                 && drop.DragSource = Some (Widget.FromRaw 76u))
            check "EventMarshal.drop converts every field"
                (drop.Phase = DropPhase.Dropped
                 && drop.Window = Window.FromRaw 75u
                 && drop.X = 13.0f
                 && drop.Y = 14.0f
                 && drop.LocalX = 15.0f
                 && drop.LocalY = 16.0f)
        finally
            Marshal.FreeHGlobal dropPointer
            Marshal.FreeHGlobal pathArray
            Marshal.FreeCoTaskMem firstPathPointer
            Marshal.FreeCoTaskMem secondPathPointer
            Marshal.FreeCoTaskMem dropTextPointer

        let dialogDesc : FileDialogDesc =
            { Parent = None
              Title = Some "raven file dialog"
              Directory = Some "/tmp"
              FileName = Some "raven.txt"
              Filters =
                [ { Name = "Images"; Patterns = "*.png;*.jpg" }
                  { Name = "Text"; Patterns = "*.txt" } ]
              DefaultExtension = Some "txt"
              Flags = FileDialogFlags.Multiple ||| FileDialogFlags.ShowHidden }

        // Constructing a pin registers it; Dispose removes it exactly once.
        let directPins = new DeviceFilesImpl.PinnedFileDialog(dialogDesc)
        check "pinned file dialog is active after construction"
            (DeviceFilesImpl.activeRequestCount () = 1)
        check "pinned file dialog exposes its native structure"
            (directPins.Pointer <> 0n)
        (directPins :> IDisposable).Dispose()
        check "pinned file dialog is inactive after dispose"
            (DeviceFilesImpl.activeRequestCount () = 0)
        let repeatedDisposeThrew =
            try
                (directPins :> IDisposable).Dispose()
                false
            with _ -> true
        check "pinned file dialog dispose is repeatable" (not repeatedDisposeThrew)
        check "repeated dispose leaves no active request"
            (DeviceFilesImpl.activeRequestCount () = 0)

        FileDialogDesc.withRaw dialogDesc (fun raw ->
            check "file dialog parent is R_INVALID_ID without a window"
                (raw.parent = Raven.Raw.R_INVALID_ID)
            check "file dialog pins the optional strings"
                (Marshal.PtrToStringUTF8 raw.title = "raven file dialog"
                 && Marshal.PtrToStringUTF8 raw.directory = "/tmp"
                 && Marshal.PtrToStringUTF8 raw.file_name = "raven.txt"
                 && Marshal.PtrToStringUTF8 raw.default_extension = "txt")
            check "file dialog pins every filter" (raw.filter_count = 2)
            let first =
                Marshal.PtrToStructure<Raven.Raw.FileFilter>(raw.filters)
            let second =
                Marshal.PtrToStructure<Raven.Raw.FileFilter>(
                    raw.filters + nativeint (sizeof<Raven.Raw.FileFilter>))
            check "file dialog filter names round-trip"
                (Marshal.PtrToStringUTF8 first.name = "Images"
                 && Marshal.PtrToStringUTF8 second.name = "Text")
            check "file dialog filter patterns round-trip"
                ((Marshal.PtrToStringUTF8 first.patterns = "*.png;*.jpg")
                 && (Marshal.PtrToStringUTF8 second.patterns = "*.txt"))
            check "file dialog copies the flags"
                (raw.flags = uint32 (int dialogDesc.Flags)))

        withTestWindow (fun window ->
            let parentDesc = { dialogDesc with Parent = Some window }
            FileDialogDesc.withRaw parentDesc (fun raw ->
                check "file dialog passes the parent window" (raw.parent = window.Value))

            // The null backend has no file picker: the Raven browser opens.
            // Cancel it from a timer so the request completes before the
            // timeout; no user can answer in a headless run.
            let timer =
                match Core.timerStart 0.01 true (fun () ->
                    Testing.testKey (WindowTarget window) Key.Escape
                        (enum<Modifier> 0) |> ignore) with
                | Ok value -> Some value
                | Error error ->
                    Console.Error.WriteLine($"FAIL openFileAsync timer: {Error.toString error}")
                    failures <- failures + 1
                    None
            let desc = { parentDesc with Flags = FileDialogFlags.Raven }
            let request = Async.StartImmediateAsTask(DeviceFiles.openFileAsync desc)
            let guarded =
                async {
                    let! child = Async.StartChild(Async.AwaitTask request, 5000)
                    return! child
                }
            let task = Async.StartImmediateAsTask guarded
            let deadline = DateTime.UtcNow.AddSeconds 6.0
            while not task.IsCompleted && DateTime.UtcNow < deadline do
                Core.waitFrame 0.01 |> ignore
            match timer with
            | Some value -> Core.timerStop value
            | None -> ()
            if task.IsCompletedSuccessfully then
                let files, result = task.Result
                check "openFileAsync completes with Unsupported or Cancelled"
                    ((result = DeviceResult.Unsupported || result = DeviceResult.Cancelled)
                     && files.IsEmpty)
                if result <> DeviceResult.Unsupported && result <> DeviceResult.Cancelled then
                    Console.Error.WriteLine($"openFileAsync returned {result} with {files.Length} file(s)")
            else
                if task.IsFaulted then
                    Console.Error.WriteLine($"FAIL openFileAsync: {task.Exception.Message}")
                else
                    Console.Error.WriteLine("FAIL openFileAsync: no completion before the timeout")
                check "openFileAsync completes with Unsupported or Cancelled" false

            // The callback disposed the pin; no request stays active.
            check "openFileAsync leaves no active request"
                (DeviceFilesImpl.activeRequestCount () = 0))

        withTestWindow (fun window ->
            match Window.capture window with
            | ValueSome pixels ->
                check "Window.capture has a positive size"
                    (pixels.Width > 0 && pixels.Height > 0)
            | ValueNone -> check "Window.capture has a positive size" false)

        check "Pixels.validate rejects a wrong length"
            (try
                Pixels.validate { Data = Array.zeroCreate 3; Width = 1; Height = 1 }
                false
             with :? ArgumentException -> true)

        withMountedWidget WidgetType.Custom "custom.measure" (fun widget ->
            // The content of a window fills it by default; align the custom
            // widget so its measured size is the size of its rect.
            Widget.slotSetHalign widget HAlign.Left
            Widget.slotSetValign widget VAlign.Top
            let mutable measures = 0
            let subscribe () =
                Custom.onMeasure widget (fun () ->
                    measures <- measures + 1
                    40.0f, 20.0f)
            let subscription = subscribe ()
            Core.drawFrame() |> ignore
            let _x, _y, width, height = Widget.getRect widget
            check "custom measure sizes the widget"
                (abs (width - 40.0f) <= 1.0f && abs (height - 20.0f) <= 1.0f)

            GC.Collect()
            GC.WaitForPendingFinalizers()
            GC.Collect()
            Widget.invalidate widget
            Core.drawFrame() |> ignore
            check "custom measure survives GC" (measures >= 2)

            let before = measures
            subscription.Dispose()
            Widget.invalidate widget
            Core.drawFrame() |> ignore
            check "custom measure unsubscribes" (measures = before))

        withMountedWidget WidgetType.Custom "custom.measure.rebind" (fun widget ->
            let mutable replaced = 0
            let mutable newer = 0
            let first =
                Custom.onMeasure widget (fun () ->
                    replaced <- replaced + 1
                    10.0f, 10.0f)
            let second =
                Custom.onMeasure widget (fun () ->
                    newer <- newer + 1
                    40.0f, 20.0f)
            first.Dispose()
            Widget.invalidate widget
            Core.drawFrame() |> ignore
            check "disposing a replaced measure callback keeps the newer one"
                (replaced = 0 && newer > 0)
            second.Dispose())

        withMountedWidget WidgetType.Custom "custom.measure.failure" (fun widget ->
            Widget.slotSetHalign widget HAlign.Left
            Widget.slotSetValign widget VAlign.Top
            let subscription =
                Custom.onMeasure widget (fun () -> failwith "measure failure")
            Core.drawFrame() |> ignore
            let _x, _y, width, height = Widget.getRect widget
            check "throwing measure handler leaves 0 x 0" (width = 0.0f && height = 0.0f)
            subscription.Dispose())

        withMountedWidget WidgetType.Custom "custom.paint" (fun widget ->
            let mutable paints = 0
            let textForFrame frame =
                if frame % 2 = 0 then "paint" else "paint " + frame.ToString()
            let subscribe () =
                Custom.onPaint widget (fun painter width height ->
                    // Every method must reach the raw draw functions; the
                    // geometry is not read back by the null backend.
                    let color = { R = 1.0f; G = 0.5f; B = 0.25f; A = 1.0f }
                    let rect = { X = 1.0f; Y = 2.0f; Width = width - 2.0f; Height = height - 4.0f }
                    painter.Rect(rect, 2.0f, color)
                    painter.RectOutline(rect, 2.0f, 1.0f, color)
                    painter.Circle(width / 2.0f, height / 2.0f, 3.0f, color)
                    painter.Line(0.0f, 0.0f, width, height, 1.0f, color)
                    painter.Curve(0.0f, 0.0f, 1.0f, 0.0f, 2.0f, 3.0f, 4.0f, 4.0f, 1.0f, color)
                    painter.Triangle(0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, color)
                    painter.Text(None, 12.0f, 0.0f, 12.0f, textForFrame paints, color)
                    painter.PushClip(rect)
                    painter.PopClip()
                    paints <- paints + 1)
            let subscription = subscribe ()
            Core.drawFrame() |> ignore
            check "custom paint fires once per frame" (paints = 1)

            GC.Collect()
            GC.WaitForPendingFinalizers()
            GC.Collect()
            Widget.invalidate widget
            Core.drawFrame() |> ignore
            check "custom paint survives GC" (paints = 2)

            subscription.Dispose()
            Widget.invalidate widget
            Core.drawFrame() |> ignore
            check "custom paint unsubscribes" (paints = 2))

        withMountedWidget WidgetType.Custom "custom.paint.image" (fun widget ->
            let pixels : Pixels =
                { Data = Array.create 16 255uy
                  Width = 2
                  Height = 2 }
            match Resources.textureCreateFromPixels pixels with
            | Error error ->
                Console.Error.WriteLine($"FAIL textureCreateFromPixels: {Error.toString error}")
                failures <- failures + 1
                check "custom paint draws an image" false
            | Ok texture ->
                try
                    let mutable painted = 0
                    use subscription =
                        Custom.onPaint widget (fun painter _ _ ->
                            painter.Image(
                                texture,
                                { X = 0.0f; Y = 0.0f; Width = 2.0f; Height = 2.0f },
                                { R = 1.0f; G = 1.0f; B = 1.0f; A = 1.0f })
                            painted <- painted + 1)
                    let frameThrew =
                        try
                            Core.drawFrame() |> ignore
                            false
                        with _ -> true
                    check "custom paint draws an image without throwing"
                        (not frameThrew)
                    check "custom paint image callback fires" (painted = 1)
                finally
                    Resources.textureDestroy texture)

        withMountedWidget WidgetType.Custom "custom.paint.rebind" (fun widget ->
            let mutable replaced = 0
            let mutable newer = 0
            let first = Custom.onPaint widget (fun _ _ _ -> replaced <- replaced + 1)
            let second = Custom.onPaint widget (fun _ _ _ -> newer <- newer + 1)
            first.Dispose()
            Core.drawFrame() |> ignore
            check "disposing a replaced paint callback keeps the newer one"
                (replaced = 0 && newer = 1)
            second.Dispose())

        withMountedWidget WidgetType.Custom "custom.paint.failure" (fun widget ->
            let throwing =
                Custom.onPaint widget (fun _ _ _ -> failwith "paint failure")
            Core.drawFrame() |> ignore
            let mutable painted = 0
            let next = Custom.onPaint widget (fun _ _ _ -> painted <- painted + 1)
            Core.drawFrame() |> ignore
            check "throwing paint handler keeps the next frame painting" (painted = 1)
            next.Dispose()
            throwing.Dispose())

        withMountedWidget WidgetType.Label "widget.rename" (fun label ->
            Widget.setEnabled label false
            check "Widget.setEnabled disables a label" (not (Widget.isEnabled label))
            Widget.setEnabled label true
            check "Widget.setEnabled enables a label" (Widget.isEnabled label)
            Widget.setVisibility label Visibility.Hidden
            check "Widget.setVisibility hides a label"
                (Widget.getVisibility label = Visibility.Hidden)
            Widget.setName label "widget.renamed"
            check "Widget.setName renames a label"
                (Widget.getName label = "widget.renamed"))

        let mutable scopedWindow : Window voption = ValueNone
        let scopedResult =
            App.withWindow (fun window ->
                scopedWindow <- ValueSome window
                41)
        check "App.withWindow returns the body result" (scopedResult = 41)
        check "App.withWindow destroys the window"
            (match scopedWindow with
             | ValueSome window -> not (Window.isValid window)
             | ValueNone -> false)

        let mutable throwingWindow : Window voption = ValueNone
        let windowThrew =
            try
                App.withWindow (fun window ->
                    throwingWindow <- ValueSome window
                    failwith "window scope") |> ignore
                false
            with _ -> true
        check "App.withWindow destroys the window when the body throws"
            (windowThrew
             && match throwingWindow with
                | ValueSome window -> not (Window.isValid window)
                | ValueNone -> false)

        match Window.create "destroy.recreate.old" 100 80 WindowFlags.Hidden with
        | Error error ->
            Console.Error.WriteLine($"FAIL destroy/recreate window: {Error.toString error}")
            failures <- failures + 1
        | Ok window ->
            match Widget.create WidgetType.Label with
            | Error _ -> check "destroy/recreate setup" false
            | Ok oldWidget ->
                Widget.setName oldWidget "same-name"
                Controls.labelSetText oldWidget "old"
                let oldRaw = oldWidget.Value
                Widget.destroy oldWidget
                match Widget.create WidgetType.Label with
                | Error _ -> check "destroy/recreate setup" false
                | Ok fresh ->
                    Widget.setName fresh "same-name"
                    Controls.labelSetText fresh "fresh"
                    check "recreated widget gets a different raw id"
                        (fresh.Value <> oldRaw)
                    check "destroyed handle does not alias recreated widget"
                        ((not (Widget.isValid oldWidget))
                         && Controls.labelGetText oldWidget = ""
                         && Controls.labelGetText fresh = "fresh")
                    Widget.destroy fresh
            Window.destroy window

        let mutable staleWindow : Window voption = ValueNone
        let mutable staleLabel : Widget voption = ValueNone
        let staleTitle = "stale.session"
        (match Window.create staleTitle 120 90 WindowFlags.Hidden with
         | Error _ -> check "stale session setup" false
         | Ok window ->
             staleWindow <- ValueSome window
             match Widget.create WidgetType.Label with
             | Error _ -> check "stale session setup" false
             | Ok label ->
                 Widget.setName label "stale-label"
                 Controls.labelSetText label "stale text"
                 staleLabel <- ValueSome label)

        let staleSubscription =
            match staleWindow, staleLabel with
            | ValueSome window, ValueSome label ->
                Window.setTitle window "before shutdown"
                Some (Button.onClicked label (fun () -> ()))
            | _ -> None

        // A pin with no callback must be freed by the shutdown cleanup after
        // Rshutdown, which is why Dispose touches no Raven API.
        let pendingPins = new DeviceFilesImpl.PinnedFileDialog(dialogDesc)
        check "pending file dialog is active before shutdown"
            (DeviceFilesImpl.activeRequestCount () = 1)
        // Allocate the pinned structure too, so shutdown must free it.
        check "pending file dialog exposes its native structure"
            (pendingPins.Pointer <> 0n)
        Core.shutdown()
        check "shutdown releases pending file dialog pins"
            (DeviceFilesImpl.activeRequestCount () = 0)
        check "shutdown" (not (Core.isInitialized()))

        (match Core.init { Core.defaultInitDesc with
                             Backend = Backend.Null
                             Headless = true } with
         | Error error ->
             Console.Error.WriteLine($"FAIL re-init: {Error.toString error}")
             failures <- failures + 1
         | Ok () ->
             match staleWindow, staleLabel with
             | ValueSome window, ValueSome label ->
                 check "stale handle is invalid after re-init"
                     ((not (Window.isValid window))
                      && Widget.isValid label = false)
                 check "stale reads return empty after re-init"
                     (Window.getTitle window = ""
                      && Controls.labelGetText label = ""
                      && (Window.getContent window).IsNone
                      && (match Widget.find (WindowTarget window) "stale-label" with
                          | ValueNone -> true
                          | ValueSome _ -> false))
                 Window.setTitle window "stale write"
                 Widget.setName label "stale-write"
                 Controls.labelSetText label "stale-write"
                 Widget.destroy label
                 Window.destroy window
                 let staleEvent = Button.onClicked label (fun () -> ())
                 check "stale event subscription is inert"
                     ((EventTestHooks.widget label "clicked").IsNone)
                 staleEvent.Dispose()
                 (match staleSubscription with
                  | Some subscription -> subscription.Dispose()
                  | None -> ())
                 match Window.create "fresh.session" 120 90 WindowFlags.Hidden with
                 | Error _ -> check "re-init creates a fresh window" false
                 | Ok fresh ->
                     check "stale writes do not reach the new session"
                         (Window.getTitle fresh = "fresh.session")
                     check "stale find does not alias the new session"
                         ((match Widget.find (WindowTarget window) "fresh" with
                           | ValueNone -> true
                           | ValueSome _ -> false))
                     Window.destroy fresh
             | _ -> check "stale session handles" false)
        Core.shutdown()
        check "stale session shutdown" (not (Core.isInitialized()))

        let appCode =
            App.run { Core.defaultInitDesc with Backend = Backend.Null; Headless = true } (fun () -> 7)
        check "App.run returns the body code" (appCode = 7)
        check "App.run leaves Raven shut down" (not (Core.isInitialized()))

        let appFailureCode =
            App.run { Core.defaultInitDesc with Backend = Backend.Null; Headless = true } (fun () ->
                failwith "app body")
        check "App.run converts a body exception to 1" (appFailureCode = 1)
        check "App.run leaves Raven shut down after an exception"
            (not (Core.isInitialized()))

        let appLoopCode =
            App.run { Core.defaultInitDesc with Backend = Backend.Null; Headless = true } (fun () ->
                Core.quit 9
                App.runLoop ())
        check "App.runLoop returns the exit code" (appLoopCode = 9)
        check "App.runLoop leaves Raven shut down" (not (Core.isInitialized()))

        // Phase 1: ownership/disposal, registry pruning and async lifetime.
        let initPhase1 () =
            match Core.init { Core.defaultInitDesc with
                                Backend = Backend.Null
                                Headless = true
                                WorkerThreads = 0 } with
            | Ok () -> true
            | Error error ->
                Console.Error.WriteLine($"FAIL Phase 1 init: {Error.toString error}")
                failures <- failures + 1
                false

        let waitCompleted (task: System.Threading.Tasks.Task) =
            let deadline = DateTime.UtcNow.AddSeconds 3.0
            while not task.IsCompleted && DateTime.UtcNow < deadline do
                System.Threading.Thread.Sleep 5
            task.IsCompleted

        if initPhase1 () then begin
            // Exact disposed-handle tracking: a handle destroyed after another
            // with the same low bits (across different handle types/pools)
            // must keep its stale copies inert and must not report errors.
            match Window.create "collision.window" 80 60 WindowFlags.Hidden with
            | Error error ->
                Console.Error.WriteLine($"FAIL collision setup: {Error.toString error}")
                failures <- failures + 1
            | Ok collisionWindow ->
                let windowLowBits = collisionWindow.Value &&& 0xFFFu
                let mutable collisionWidget : Widget option = None
                let mutable createdWidgets = []
                for _ in 1..16 do
                    if collisionWidget.IsNone then
                        match Widget.create WidgetType.Label with
                        | Ok candidate ->
                            createdWidgets <- candidate :: createdWidgets
                            if (candidate.Value &&& 0xFFFu) = windowLowBits then
                                collisionWidget <- Some candidate
                        | Error _ -> ()
                match collisionWidget with
                | None ->
                    check "found colliding window/widget low bits" false
                    collisionWindow.Dispose()
                    for widget in createdWidgets do widget.Dispose()
                | Some collisionWidget ->
                    let widgetLowBits = collisionWidget.Value &&& 0xFFFu
                    check "found colliding window/widget low bits"
                        (windowLowBits = widgetLowBits)
                    let mutable collisionErrors = 0
                    Error.setCallback (Some (fun _ -> collisionErrors <- collisionErrors + 1))
                    let staleWindow = collisionWindow
                    collisionWindow.Dispose()
                    collisionWidget.Dispose()
                    Window.setTitle staleWindow "stale"
                    let staleTitle = Window.getTitle staleWindow
                    staleWindow.Dispose()
                    Window.destroy staleWindow
                    Error.setCallback None
                    check "stale colliding window stays inert without error"
                        (staleTitle = "" && collisionErrors = 0
                         && not (Window.isValid staleWindow))
                    for widget in createdWidgets do
                        if not (Widget.equal widget collisionWidget) then
                            widget.Dispose()

            // Window Dispose: repeatable, prunes window tokens, disposed handle inert.
            match Window.create "dispose.window" 120 90 WindowFlags.Hidden with
            | Error error ->
                Console.Error.WriteLine($"FAIL dispose window: {Error.toString error}")
                failures <- failures + 1
            | Ok window ->
                let windowTokensBefore = EventTestHooks.windowCount ()
                let activeBefore = Subscription.ActiveCount ()
                let windowSub =
                    WindowEvents.onResize window (fun _ _ -> ())
                check "window event token is registered"
                    ((EventTestHooks.window window "resize").IsSome
                     && EventTestHooks.windowCount () = windowTokensBefore + 1)
                window.Dispose()
                check "window dispose invalidates the handle"
                    (not (Window.isValid window))
                check "window dispose prunes its event token"
                    ((EventTestHooks.window window "resize").IsNone
                     && EventTestHooks.windowCount () = windowTokensBefore)
                check "window dispose releases its subscription"
                    (Subscription.ActiveCount () = activeBefore)
                let repeatedWindowDisposeThrew =
                    try window.Dispose(); false with _ -> true
                check "window double dispose is safe"
                    (not repeatedWindowDisposeThrew)
                check "disposed window use is inert"
                    (Window.getTitle window = ""
                     && Window.getSize window = { Width = 0; Height = 0 }
                     && (Window.getContent window).IsNone)
                windowSub.Dispose()

            // Root Widget Dispose: destroys subtree, prunes tokens, repeatable.
            match Window.create "dispose.root" 120 90 WindowFlags.Hidden with
            | Error _ -> check "root widget dispose setup" false
            | Ok window ->
                match Widget.create WidgetType.Button with
                | Error _ -> check "root widget dispose setup" false
                | Ok button ->
                    Window.setContent window button
                    Core.drawFrame() |> ignore
                    let widgetTokensBefore = EventTestHooks.widgetCount ()
                    let activeBefore = Subscription.ActiveCount ()
                    let sub = Button.onClicked button (fun () -> ())
                    check "child event token is registered"
                        ((EventTestHooks.widget button "clicked").IsSome
                         && EventTestHooks.widgetCount () = widgetTokensBefore + 1)
                    Window.destroy window
                    check "window destroy prunes child widget event token"
                        ((EventTestHooks.widget button "clicked").IsNone
                         && EventTestHooks.widgetCount () = widgetTokensBefore)
                    check "window destroy releases child widget subscription"
                        (Subscription.ActiveCount () = activeBefore)
                    sub.Dispose()

            match Widget.create WidgetType.Label with
            | Error _ -> check "widget dispose setup" false
            | Ok label ->
                Widget.setName label "dispose.label"
                Controls.labelSetText label "before"
                let widgetTokensBefore = EventTestHooks.widgetCount ()
                let sub = WidgetEvents.onDestroy label (fun () -> ())
                label.Dispose()
                check "widget dispose invalidates the handle"
                    (not (Widget.isValid label))
                check "widget dispose makes reads inert"
                    (Controls.labelGetText label = "" && Widget.getName label = "")
                check "widget dispose prunes event token"
                    ((EventTestHooks.widget label "destroy").IsNone
                     && EventTestHooks.widgetCount () = widgetTokensBefore)
                let repeatedWidgetDisposeThrew =
                    try label.Dispose(); label.Dispose(); false with _ -> true
                check "widget double dispose is safe"
                    (not repeatedWidgetDisposeThrew)
                sub.Dispose()

            // Resource (tray) Dispose: repeatable, prunes resource tokens.
            match Shell.trayCreate () with
            | Error error ->
                Console.Error.WriteLine($"FAIL tray dispose: {Error.toString error}")
                failures <- failures + 1
            | Ok tray ->
                let resourceTokensBefore = EventTestHooks.resourceCount ()
                let sub = TrayEvents.onClicked tray (fun _ -> ())
                check "resource event token is registered"
                    ((EventTestHooks.resource tray "clicked").IsSome
                     && EventTestHooks.resourceCount () = resourceTokensBefore + 1)
                tray.Dispose()
                check "resource dispose invalidates the handle"
                    (not (Shell.trayIsValid tray))
                check "resource dispose prunes its event token"
                    ((EventTestHooks.resource tray "clicked").IsNone
                     && EventTestHooks.resourceCount () = resourceTokensBefore)
                let repeatedResourceDisposeThrew =
                    try tray.Dispose(); Shell.trayDestroy tray; false with _ -> true
                check "resource double dispose is safe"
                    (not repeatedResourceDisposeThrew)
                sub.Dispose()

            // Timer Dispose: repeatable and reports no invalid-id error.
            let mutable timerErrors = 0
            Error.setCallback (Some (fun _ -> timerErrors <- timerErrors + 1))
            match Core.timerStart 10.0 true (fun () -> ()) with
            | Error error ->
                Console.Error.WriteLine($"FAIL timer dispose: {Error.toString error}")
                failures <- failures + 1
            | Ok timer ->
                timer.Dispose()
                timer.Dispose()
                Core.timerStop timer
                check "timer double dispose is safe" (timerErrors = 0)
            Error.setCallback None

            // Texture Dispose: repeatable and reports no invalid-id error.
            let mutable textureErrors = 0
            Error.setCallback (Some (fun _ -> textureErrors <- textureErrors + 1))
            match Resources.textureCreateFromPixels
                      { Data = [| 1uy; 2uy; 3uy; 255uy |]; Width = 1; Height = 1 } with
            | Error error ->
                Console.Error.WriteLine($"FAIL texture dispose: {Error.toString error}")
                failures <- failures + 1
            | Ok texture ->
                texture.Dispose()
                texture.Dispose()
                Resources.textureDestroy texture
                check "texture double dispose is safe"
                    (textureErrors = 0 && not (Resources.textureIsValid texture))
            Error.setCallback None

            // Document Dispose: repeatable and later document calls are inert.
            match Xml.documentCreate "Window" with
            | Error error ->
                Console.Error.WriteLine($"FAIL document dispose: {Error.toString error}")
                failures <- failures + 1
            | Ok document ->
                document.Dispose()
                document.Dispose()
                Xml.documentDestroy document
                check "document double dispose is safe"
                    (not (Xml.documentIsValid document)
                     && (Xml.documentGetRoot document).IsNone)
                check "document dispose is inert for node creation"
                    ((Xml.documentCreateWidget document).IsError)

            // Destroy + recreate with the same name: old subscription is gone
            // and a stale Dispose does not clear the new token.
            match Widget.create WidgetType.Label with
            | Error _ -> check "destroy/recreate token setup" false
            | Ok oldWidget ->
                Widget.setName oldWidget "destroy.recreate.same"
                let oldSub = WidgetEvents.onDestroy oldWidget (fun () -> ())
                Widget.destroy oldWidget
                check "destroy prunes old widget token"
                    ((EventTestHooks.widget oldWidget "destroy").IsNone)
                match Widget.create WidgetType.Label with
                | Error _ -> check "destroy/recreate token setup" false
                | Ok fresh ->
                    Widget.setName fresh "destroy.recreate.same"
                    let freshSub = WidgetEvents.onDestroy fresh (fun () -> ())
                    oldSub.Dispose()
                    check "recreated widget token is not cleared by old dispose"
                        ((EventTestHooks.widget fresh "destroy").IsSome)
                    freshSub.Dispose()
                    fresh.Dispose()

            // Window.setContent replacing content prunes the old subtree.
            match Window.create "implicit.content" 120 90 WindowFlags.Hidden with
            | Error _ -> check "setContent replacement setup" false
            | Ok window ->
                match Widget.create WidgetType.Label, Widget.create WidgetType.Label with
                | Ok oldChild, Ok newChild ->
                    Window.setContent window oldChild
                    let activeBefore = Subscription.ActiveCount ()
                    let oldSub = WidgetEvents.onDestroy oldChild (fun () -> ())
                    Window.setContent window newChild
                    check "setContent replacement prunes old child token"
                        ((EventTestHooks.widget oldChild "destroy").IsNone
                         && not (Widget.isValid oldChild))
                    check "setContent replacement releases old child subscription"
                        (Subscription.ActiveCount () = activeBefore)
                    oldSub.Dispose()
                    let newSub = WidgetEvents.onDestroy newChild (fun () -> ())
                    check "setContent keeps the new child token"
                        ((EventTestHooks.widget newChild "destroy").IsSome)
                    Window.destroy window
                    check "window destroy after setContent prunes new child"
                        ((EventTestHooks.widget newChild "destroy").IsNone)
                    newSub.Dispose()
                | _ -> check "setContent replacement setup" false; Window.destroy window

            // A refused native setContent (replacement raw-destroyed while its
            // typed handle still looks current) keeps old content/subscriptions.
            match Window.create "implicit.content.refused" 120 90 WindowFlags.Hidden with
            | Error _ -> check "setContent refusal setup" false
            | Ok window ->
                match Widget.create WidgetType.Button, Widget.create WidgetType.Label with
                | Ok oldContent, Ok fresh ->
                    Window.setContent window oldContent
                    let activeBefore = Subscription.ActiveCount ()
                    let oldSub = WidgetEvents.onDestroy oldContent (fun () -> ())
                    let freshSub = WidgetEvents.onDestroy fresh (fun () -> ())
                    Raven.Raw.Rwidget_destroy fresh.Value
                    Window.setContent window fresh
                    let contentSame =
                        match Window.getContent window with
                        | ValueSome current -> Widget.equal current oldContent
                        | ValueNone -> false
                    check "setContent refusal keeps old content valid and subscribed"
                        (contentSame && Widget.isValid oldContent
                         && (EventTestHooks.widget oldContent "destroy").IsSome
                         && (EventTestHooks.widget fresh "destroy").IsSome
                         && Subscription.ActiveCount () = activeBefore + 2)
                    freshSub.Dispose()
                    oldSub.Dispose()
                    Window.destroy window
                    check "setContent refusal leaves no retained subscriptions"
                        (Subscription.ActiveCount () = activeBefore)
                    ignore (Error.getLast ())
                | _ -> check "setContent refusal setup" false; Window.destroy window

            // A refused native windowSetIsland keeps the old island/state intact.
            match Window.create "implicit.island.refused" 120 90 WindowFlags.Hidden with
            | Error _ -> check "setIsland refusal setup" false
            | Ok window ->
                match Shell.islandCreate (), Shell.islandCreate () with
                | Ok oldIsland, Ok fresh ->
                    Shell.windowSetIsland window (Some oldIsland)
                    let activeBefore = Subscription.ActiveCount ()
                    let oldSub = WidgetEvents.onDestroy oldIsland (fun () -> ())
                    let freshSub = WidgetEvents.onDestroy fresh (fun () -> ())
                    Raven.Raw.Rwidget_destroy fresh.Value
                    Shell.windowSetIsland window (Some fresh)
                    let islandSame =
                        match Shell.windowGetIsland window with
                        | ValueSome current -> Widget.equal current oldIsland
                        | ValueNone -> false
                    check "setIsland refusal keeps old island valid and subscribed"
                        (islandSame && Widget.isValid oldIsland
                         && (EventTestHooks.widget oldIsland "destroy").IsSome
                         && (EventTestHooks.widget fresh "destroy").IsSome
                         && Subscription.ActiveCount () = activeBefore + 2)
                    freshSub.Dispose()
                    oldSub.Dispose()
                    Window.destroy window
                    check "setIsland refusal leaves no retained subscriptions"
                        (Subscription.ActiveCount () = activeBefore)
                    ignore (Error.getLast ())
                | _ -> check "setIsland refusal setup" false; Window.destroy window

            // Window.setIsland replacement prunes the old island subtree.
            match Window.create "implicit.island" 120 90 WindowFlags.Hidden with
            | Error _ -> check "setIsland replacement setup" false
            | Ok window ->
                match Widget.create WidgetType.Label, Widget.create WidgetType.Label with
                | Ok oldIsland, Ok newIsland ->
                    Shell.windowSetIsland window (Some oldIsland)
                    let activeBefore = Subscription.ActiveCount ()
                    let oldSub = Label.onLink oldIsland (fun _ -> ())
                    Shell.windowSetIsland window (Some newIsland)
                    check "setIsland replacement prunes old island token"
                        ((EventTestHooks.widget oldIsland "link").IsNone
                         && not (Widget.isValid oldIsland))
                    check "setIsland replacement releases old island subscription"
                        (Subscription.ActiveCount () = activeBefore)
                    oldSub.Dispose()
                    Shell.windowSetIsland window (Some newIsland)
                    Window.destroy window
                | _ -> check "setIsland replacement setup" false; Window.destroy window

            // Widget.clearChildren prunes every destroyed child subtree.
            match Widget.create WidgetType.Vbox with
            | Error _ -> check "clearChildren setup" false
            | Ok box ->
                match Widget.create WidgetType.Label, Widget.create WidgetType.Label with
                | Ok firstChild, Ok secondChild ->
                    Widget.addChild box firstChild |> ignore
                    Widget.addChild box secondChild |> ignore
                    let activeBefore = Subscription.ActiveCount ()
                    let firstSub = Label.onLink firstChild (fun _ -> ())
                    let secondSub = Label.onLink secondChild (fun _ -> ())
                    Widget.clearChildren box
                    check "clearChildren prunes child tokens"
                        ((EventTestHooks.widget firstChild "link").IsNone
                         && (EventTestHooks.widget secondChild "link").IsNone)
                    check "clearChildren releases child subscriptions"
                        (Subscription.ActiveCount () = activeBefore)
                    firstSub.Dispose()
                    secondSub.Dispose()
                    box.Dispose()
                | _ -> check "clearChildren setup" false; box.Dispose()

            // Single-child replacement through addChild/insertChild prunes old child.
            match Widget.create WidgetType.Button with
            | Error _ -> check "single child replacement setup" false
            | Ok button ->
                match Widget.create WidgetType.Label, Widget.create WidgetType.Label with
                | Ok oldChild, Ok newChild ->
                    Widget.addChild button oldChild |> ignore
                    let activeBefore = Subscription.ActiveCount ()
                    let oldSub = Label.onLink oldChild (fun _ -> ())
                    Widget.insertChild button newChild 0 |> ignore
                    check "single child replacement prunes old child token"
                        ((EventTestHooks.widget oldChild "link").IsNone
                         && not (Widget.isValid oldChild))
                    check "single child replacement releases old subscription"
                        (Subscription.ActiveCount () = activeBefore)
                    oldSub.Dispose()
                    let newSub = Label.onLink newChild (fun _ -> ())
                    check "single child replacement keeps new child"
                        ((EventTestHooks.widget newChild "link").IsSome)
                    button.Dispose()
                    check "destroying single child parent prunes new child"
                        ((EventTestHooks.widget newChild "link").IsNone)
                    newSub.Dispose()
                | _ -> check "single child replacement setup" false; button.Dispose()

            // Refused addChild/insertChild (replacement raw-destroyed while its
            // typed handle still looks current) keep the old child and its state.
            let singleChildRefusals = [
                "addChild", fun parent child -> Widget.addChild parent child
                "insertChild", fun parent child -> Widget.insertChild parent child 0 ]
            for (name, add) in singleChildRefusals do
                match Widget.create WidgetType.Border,
                      Widget.create WidgetType.Button,
                      Widget.create WidgetType.Label with
                | Ok parent, Ok oldChild, Ok fresh ->
                    Widget.addChild parent oldChild |> ignore
                    let activeBefore = Subscription.ActiveCount ()
                    let oldSub = WidgetEvents.onDestroy oldChild (fun () -> ())
                    let freshSub = WidgetEvents.onDestroy fresh (fun () -> ())
                    Raven.Raw.Rwidget_destroy fresh.Value
                    let refused =
                        match add parent fresh with
                        | Error _ -> true
                        | Ok _ -> false
                    let childSame =
                        match Widget.getChild parent 0 with
                        | ValueSome child -> Widget.equal child oldChild
                        | ValueNone -> false
                    check (name + " refusal keeps old child valid and subscribed")
                        (refused && childSame && Widget.isValid oldChild
                         && (EventTestHooks.widget oldChild "destroy").IsSome
                         && (EventTestHooks.widget fresh "destroy").IsSome
                         && Subscription.ActiveCount () = activeBefore + 2)
                    freshSub.Dispose()
                    oldSub.Dispose()
                    parent.Dispose()
                    check (name + " refusal leaves no retained subscriptions")
                        (Subscription.ActiveCount () = activeBefore)
                    ignore (Error.getLast ())
                | _ -> check (name + " refusal setup") false

            // clearChildren prunes each gone handle independently: a child
            // destroy callback detaching the surviving sibling leaves it valid,
            // subscribed and usable while the destroyed trigger and its
            // descendants are pruned automatically.
            match Widget.create WidgetType.Vbox,
                  Widget.create WidgetType.Label,
                  Widget.create WidgetType.Vbox,
                  Widget.create WidgetType.Label with
            | Ok box, Ok kept, Ok trigger, Ok triggerChild ->
                Widget.addChild box kept |> ignore
                Widget.addChild box trigger |> ignore
                Widget.addChild trigger triggerChild |> ignore
                let activeBefore = Subscription.ActiveCount ()
                let keptSub = WidgetEvents.onDestroy kept (fun () -> ())
                let triggerSub = WidgetEvents.onDestroy trigger (fun () ->
                    Widget.removeChild box kept)
                let triggerChildSub =
                    WidgetEvents.onDestroy triggerChild (fun () -> ())
                Widget.clearChildren box
                check "clearChildren interrupted by detach keeps surviving child"
                    (Widget.isValid kept
                     && (EventTestHooks.widget kept "destroy").IsSome
                     && Widget.getChildCount box = 0
                     && (match Widget.getChild box 0 with
                         | ValueNone -> true
                         | ValueSome _ -> false))
                check "clearChildren interrupted prunes gone trigger and descendants"
                    (not (Widget.isValid trigger)
                     && not (Widget.isValid triggerChild)
                     && (EventTestHooks.widget trigger "destroy").IsNone
                     && (EventTestHooks.widget triggerChild "destroy").IsNone
                     && Subscription.ActiveCount () = activeBefore + 1)
                triggerSub.Dispose()
                triggerChildSub.Dispose()
                keptSub.Dispose()
                kept.Dispose()
                box.Dispose()
                check "clearChildren interrupted path leaves no subscriptions"
                    (Subscription.ActiveCount () = activeBefore)
                ignore (Error.getLast ())
            | _ -> check "clearChildren interrupted setup" false

            // A multi-child parent keeps the old child when adding another.
            match Widget.create WidgetType.Vbox with
            | Error _ -> check "multi child add setup" false
            | Ok box ->
                match Widget.create WidgetType.Label, Widget.create WidgetType.Label with
                | Ok firstChild, Ok secondChild ->
                    Widget.addChild box firstChild |> ignore
                    let firstSub = Label.onLink firstChild (fun _ -> ())
                    Widget.addChild box secondChild |> ignore
                    check "multi child add keeps old child token"
                        ((EventTestHooks.widget firstChild "link").IsSome
                         && Widget.isValid firstChild)
                    firstSub.Dispose()
                    box.Dispose()
                | _ -> check "multi child add setup" false; box.Dispose()

            // Tree items destroyed by treeViewClearItems become stale/inert.
            match Widget.create WidgetType.TreeView with
            | Error _ -> check "tree clear setup" false
            | Ok tree ->
                match Controls.treeViewAddItem tree None "top" with
                | Ok item ->
                    check "tree item exists before clear"
                        (Controls.treeItemIsValid item)
                    let mutable treeErrors = 0
                    Error.setCallback (Some (fun _ -> treeErrors <- treeErrors + 1))
                    Controls.treeViewClearItems tree
                    let textAfter = Controls.treeItemGetText item
                    let validAfter = Controls.treeItemIsValid item
                    Error.setCallback None
                    check "treeViewClearItems prunes item handle without error"
                        (not validAfter && textAfter = "" && treeErrors = 0)
                | Error _ -> check "tree clear setup" false
                tree.Dispose()

            // Window.close (default close hook) prunes window and descendants.
            match Window.create "implicit.close" 120 90 WindowFlags.Hidden with
            | Error _ -> check "window close setup" false
            | Ok window ->
                match Widget.create WidgetType.Label with
                | Ok child ->
                    Window.setContent window child
                    let activeBefore = Subscription.ActiveCount ()
                    let windowSub = WindowEvents.onResize window (fun _ _ -> ())
                    let childSub = Label.onLink child (fun _ -> ())
                    Window.close window
                    check "Window.close invalidates window and child"
                        (not (Window.isValid window) && not (Widget.isValid child))
                    check "Window.close prunes window and child tokens"
                        ((EventTestHooks.window window "resize").IsNone
                         && (EventTestHooks.widget child "link").IsNone)
                    check "Window.close releases subscriptions"
                        (Subscription.ActiveCount () = activeBefore)
                    windowSub.Dispose()
                    childSub.Dispose()
                | Error _ -> check "window close setup" false; Window.destroy window

            // Native close callback returning true prunes too; false keeps open.
            match Window.create "implicit.native.close" 120 90 WindowFlags.Hidden with
            | Error _ -> check "native close setup" false
            | Ok window ->
                match Widget.create WidgetType.Label with
                | Ok child ->
                    Window.setContent window child
                    let activeBefore = Subscription.ActiveCount ()
                    let childSub = Label.onLink child (fun _ -> ())
                    let closeSub = WindowEvents.onClose window (fun () -> true)
                    Raven.Raw.Rwindow_close window.Value
                    Core.drawFrame() |> ignore
                    check "native close callback true prunes window and child"
                        (not (Window.isValid window) && not (Widget.isValid child)
                         && (EventTestHooks.widget child "link").IsNone
                         && (EventTestHooks.window window "close").IsNone)
                    check "native close releases subscriptions"
                        (Subscription.ActiveCount () = activeBefore)
                    childSub.Dispose()
                    closeSub.Dispose()
                | Error _ -> check "native close setup" false; Window.destroy window

            match Window.create "implicit.close.refused" 120 90 WindowFlags.Hidden with
            | Error _ -> check "refused close setup" false
            | Ok window ->
                let activeBefore = Subscription.ActiveCount ()
                let closeSub = WindowEvents.onClose window (fun () -> false)
                Raven.Raw.Rwindow_close window.Value
                check "refusing close keeps window and subscription"
                    (Window.isValid window
                     && (EventTestHooks.window window "close").IsSome
                     && Subscription.ActiveCount () = activeBefore + 1)
                closeSub.Dispose()
                Raven.Raw.Rwindow_close window.Value
                Core.drawFrame() |> ignore
                check "disposing onClose restores default close pruning"
                    (not (Window.isValid window)
                     && (EventTestHooks.window window "close").IsNone)

            // A WindowEvents.onClose handler that raw-destroys the window and
            // returns true, false or raises still queues the pre-handler snapshot.
            for mode in [ 1; 2; 3 ] do
                match Window.create ("close.raw.handler." + string mode) 120 90 WindowFlags.Hidden,
                      Widget.create WidgetType.Label with
                | Ok window, Ok child ->
                    Window.setContent window child
                    let activeBefore = Subscription.ActiveCount ()
                    let windowSub = WindowEvents.onResize window (fun _ _ -> ())
                    let childSub = Label.onLink child (fun _ -> ())
                    let mutable closeCalls = 0
                    let closeSub =
                        WindowEvents.onClose window (fun () ->
                            closeCalls <- closeCalls + 1
                            Raven.Raw.Rwindow_destroy window.Value
                            match mode with
                            | 1 -> true
                            | 2 -> false
                            | _ -> failwith "raw window close failure")
                    Raven.Raw.Rwindow_close window.Value
                    Core.pollEvents()
                    check ("WindowEvents.onClose raw-destroy mode " + string mode + " prunes window")
                        (closeCalls = 1
                         && Runtime.isHandleDestroyed window.Packed
                         && Runtime.isHandleDestroyed child.Packed
                         && not (Window.isValid window)
                         && not (Widget.isValid child)
                         && (EventTestHooks.window window "resize").IsNone
                         && (EventTestHooks.widget child "link").IsNone
                         && Subscription.ActiveCount () = activeBefore)
                    closeSub.Dispose()
                    windowSub.Dispose()
                    childSub.Dispose()
                | _ ->
                    check ("WindowEvents.onClose raw-destroy mode " + string mode + " setup") false

            // Owned windows and their widgets are pruned when the owner goes.
            match Window.create "implicit.owner" 120 90 WindowFlags.Hidden,
                  Window.create "implicit.owned" 100 80 WindowFlags.Hidden with
            | Ok owner, Ok owned ->
                ignore (Window.setOwner owned (Some owner))
                let ownerGot =
                    match Window.getOwner owned with
                    | ValueSome got -> got.Value = owner.Value
                    | ValueNone -> false
                check "setOwner tracks the owned window" ownerGot
                match Widget.create WidgetType.Label with
                | Ok ownedChild ->
                    Window.setContent owned ownedChild
                    let activeBefore = Subscription.ActiveCount ()
                    let ownedSub = WindowEvents.onResize owned (fun _ _ -> ())
                    let childSub = Label.onLink ownedChild (fun _ -> ())
                    Window.destroy owner
                    check "destroying owner prunes owned window and child"
                        (not (Window.isValid owned) && not (Widget.isValid ownedChild)
                         && (EventTestHooks.window owned "resize").IsNone
                         && (EventTestHooks.widget ownedChild "link").IsNone)
                    check "destroying owner releases owned subscriptions"
                        (Subscription.ActiveCount () = activeBefore)
                    ownedSub.Dispose()
                    childSub.Dispose()
                | Error _ -> check "owned child setup" false; Window.destroy owner
            | _ -> check "owned window setup" false

            // Native close callbacks snapshot before Raven destroys the window;
            // managed callbacks stay rooted until destruction completes, and the
            // deferred prune runs after native confirmation under GC pressure.
            let gcStop = new ManualResetEventSlim(false)
            let gcThread =
                Thread(ThreadStart(fun () ->
                    while not gcStop.IsSet do
                        GC.Collect()
                        GC.WaitForPendingFinalizers()))
            gcThread.IsBackground <- true
            gcThread.Start()
            let mutable gcCloseFailures = 0
            let mutable gcDestroyed = 0
            try
                for index in 1..12 do
                    match Window.create ("gc.close." + index.ToString()) 120 90 WindowFlags.Hidden,
                          Widget.create WidgetType.Label with
                    | Ok window, Ok child ->
                        Window.setContent window child
                        let sub =
                            WidgetEvents.onDestroy child (fun () ->
                                if (EventTestHooks.widget child "destroy").IsNone then
                                    gcCloseFailures <- gcCloseFailures + 1
                                gcDestroyed <- gcDestroyed + 1)
                        Window.close window
                        if Widget.isValid child
                           || (EventTestHooks.widget child "destroy").IsSome then
                            gcCloseFailures <- gcCloseFailures + 1
                        sub.Dispose()
                    | _ -> gcCloseFailures <- gcCloseFailures + 1
            finally
                gcStop.Set()
                gcThread.Join()
            check "Window.close keeps destroy callbacks rooted and prunes under GC"
                (gcCloseFailures = 0 && gcDestroyed = 12)

            // Window.close destroys the window/content subtree but preserves an
            // application-owned popup detached by Raven, with its subscription.
            match Window.create "close.popup.valid" 240 160 WindowFlags.Hidden,
                  Widget.create WidgetType.Vbox, Widget.create WidgetType.Vbox with
            | Ok window, Ok content, Ok popup ->
                Window.setContent window content
                let noClose : Raven.Raw.DialogClosedCallback = null
                Raven.Raw.Rpopup_open(window.Value, popup.Value, 10.0f, 10.0f, noClose, 0n)
                let activeBefore = Subscription.ActiveCount ()
                let windowSub = WindowEvents.onResize window (fun _ _ -> ())
                let contentSub = WidgetEvents.onDestroy content (fun () -> ())
                let popupSub = WidgetEvents.onDestroy popup (fun () -> ())
                Window.close window
                check "Window.close prunes destroyed window and content"
                    (not (Window.isValid window) && not (Widget.isValid content)
                     && (EventTestHooks.window window "resize").IsNone
                     && (EventTestHooks.widget content "destroy").IsNone)
                check "Window.close preserves an application-owned live popup"
                    (Widget.isValid popup
                     && (EventTestHooks.widget popup "destroy").IsSome)
                check "Window.close releases destroyed subscriptions only"
                    (Subscription.ActiveCount () = activeBefore + 1)
                match Window.create "close.popup.reopen" 160 120 WindowFlags.Hidden with
                | Error _ -> check "Window.close popup reopen setup" false
                | Ok reopened ->
                    Raven.Raw.Rpopup_open(reopened.Value, popup.Value, 5.0f, 5.0f, noClose, 0n)
                    check "application popup reopens after its window closed"
                        (Dialogs.popupIsOpen popup)
                    Dialogs.popupClose popup 0
                    Window.destroy reopened
                popupSub.Dispose()
                popup.Dispose()
                check "window close popup subscriptions clean up"
                    ((EventTestHooks.widget popup "destroy").IsNone
                     && Subscription.ActiveCount () = activeBefore)
                windowSub.Dispose()
                contentSub.Dispose()
            | _ -> check "Window.close popup validity setup" false

            // Repeated rebinding must release superseded subscriptions.
            match Widget.create WidgetType.Button with
            | Error _ -> check "rebind setup" false
            | Ok button ->
                let activeBefore = Subscription.ActiveCount ()
                let trackedBefore = Runtime.trackedHandleSubscriptionCount ()
                let mutable firstSub : IDisposable = null
                let mutable lastSub : IDisposable = null
                for _ in 1..50 do
                    let sub = Button.onClicked button (fun () -> ())
                    if isNull firstSub then firstSub <- sub
                    lastSub <- sub
                check "event rebind does not grow active subscriptions"
                    (Subscription.ActiveCount () = activeBefore + 1)
                check "event rebind does not grow tracked handle subscriptions"
                    (Runtime.trackedHandleSubscriptionCount () = trackedBefore + 1)
                let latestToken = EventTestHooks.widget button "clicked"
                firstSub.Dispose()
                check "stale first subscription keeps latest token"
                    (match latestToken, EventTestHooks.widget button "clicked" with
                     | Some expected, Some current -> obj.ReferenceEquals(expected, current)
                     | _ -> false)
                lastSub.Dispose()
                check "latest subscription dispose clears token"
                    ((EventTestHooks.widget button "clicked").IsNone
                     && Subscription.ActiveCount () = activeBefore
                     && Runtime.trackedHandleSubscriptionCount () = trackedBefore)
                button.Dispose()

            // Two event modules can use the same logical event name on one
            // widget while installing different C callbacks. Both slots stay
            // registered, rooted across GC and independently disposable.
            match Widget.create WidgetType.SystemWebView with
            | Error _ -> check "system web view event setup" false
            | Ok webView ->
                let mutable widgetEvents = 0
                let mutable webEvents = 0
                let widgetSub =
                    WidgetEvents.onEvent webView (fun _ ->
                        widgetEvents <- widgetEvents + 1
                        false)
                let webSub =
                    SystemWebView.onEvent webView (fun _ ->
                        webEvents <- webEvents + 1)
                GC.Collect()
                GC.WaitForPendingFinalizers()
                GC.Collect()
                let widgetToken =
                    EventTestHooks.widgetSetter webView "Rwidget_set_event_callback"
                let webToken =
                    EventTestHooks.widgetSetter webView "Rsystem_web_view_set_event_callback"
                match widgetToken, webToken with
                | Some widgetToken, Some webToken ->
                    check "both event callback tokens remain registered after GC"
                        (not (obj.ReferenceEquals(widgetToken, webToken)))
                    let rawWidget = widgetToken :?> Raven.Raw.WidgetEventCallback
                    let rawWeb = webToken :?> Raven.Raw.SystemWebViewEventCallback
                    let eventPointer =
                        Marshal.AllocHGlobal(Marshal.SizeOf<Raven.Raw.Event>())
                    try
                        Marshal.StructureToPtr<Raven.Raw.Event>(
                            Unchecked.defaultof<Raven.Raw.Event>, eventPointer, false)
                        let widgetHandled =
                            rawWidget.Invoke(webView.Value, eventPointer, 0n)
                        rawWeb.Invoke(
                            webView.Value,
                            enum<Raven.Raw.SystemWebViewEvent> 0,
                            0n)
                        check "both native event callbacks are invoked and handled"
                            (widgetHandled = 0 && widgetEvents = 1 && webEvents = 1)
                    finally
                        Marshal.FreeHGlobal eventPointer
                | _ -> check "both event callback tokens remain registered after GC" false
                webSub.Dispose()
                GC.Collect()
                GC.WaitForPendingFinalizers()
                GC.Collect()
                check "disposing one event slot leaves the other registered"
                    ((EventTestHooks.widgetSetter webView "Rwidget_set_event_callback").IsSome
                     && (EventTestHooks.widgetSetter webView "Rsystem_web_view_set_event_callback").IsNone)
                match EventTestHooks.widgetSetter webView "Rwidget_set_event_callback" with
                | Some widgetToken ->
                    let rawWidget = widgetToken :?> Raven.Raw.WidgetEventCallback
                    let eventPointer =
                        Marshal.AllocHGlobal(Marshal.SizeOf<Raven.Raw.Event>())
                    try
                        Marshal.StructureToPtr<Raven.Raw.Event>(
                            Unchecked.defaultof<Raven.Raw.Event>, eventPointer, false)
                        rawWidget.Invoke(webView.Value, eventPointer, 0n) |> ignore
                        check "remaining event callback still handled after peer dispose"
                            (widgetEvents = 2)
                    finally
                        Marshal.FreeHGlobal eventPointer
                | None -> check "remaining event callback still handled after peer dispose" false
                widgetSub.Dispose()
                check "disposing both event slots releases both tokens"
                    ((EventTestHooks.widgetSetter webView "Rwidget_set_event_callback").IsNone
                     && (EventTestHooks.widgetSetter webView "Rsystem_web_view_set_event_callback").IsNone)
                webView.Dispose()

            withMountedWidget WidgetType.Custom "custom.rebind.loop" (fun widget ->
                let activeBefore = Subscription.ActiveCount ()
                let trackedBefore = Runtime.trackedHandleSubscriptionCount ()
                let mutable firstSub : IDisposable = null
                let mutable lastSub : IDisposable = null
                for _ in 1..50 do
                    let sub =
                        Custom.onPaint widget (fun _ _ _ -> ())
                    if isNull firstSub then firstSub <- sub
                    lastSub <- sub
                check "custom paint rebind does not grow active subscriptions"
                    (Subscription.ActiveCount () = activeBefore + 1)
                check "custom paint rebind does not grow tracked subscriptions"
                    (Runtime.trackedHandleSubscriptionCount () = trackedBefore + 1)
                firstSub.Dispose()
                check "stale custom paint dispose keeps newer subscription"
                    (Subscription.ActiveCount () = activeBefore + 1)
                lastSub.Dispose()
                check "latest custom paint dispose cleans up"
                    (Subscription.ActiveCount () = activeBefore
                     && Runtime.trackedHandleSubscriptionCount () = trackedBefore))

            let coreActiveBefore = Subscription.ActiveCount ()
            let mutable coreFirst : IDisposable = null
            let mutable coreLast : IDisposable = null
            for _ in 1..50 do
                let sub = CoreEvents.onDeviceReset (fun () -> ())
                if isNull coreFirst then coreFirst <- sub
                coreLast <- sub
            check "core event rebind does not grow active subscriptions"
                (Subscription.ActiveCount () = coreActiveBefore + 1)
            let coreLatest = EventTestHooks.core "deviceReset"
            coreFirst.Dispose()
            check "stale core subscription keeps latest token"
                (match coreLatest, EventTestHooks.core "deviceReset" with
                 | Some expected, Some current -> obj.ReferenceEquals(expected, current)
                 | _ -> false)
            coreLast.Dispose()
            check "latest core subscription dispose cleans up"
                ((EventTestHooks.core "deviceReset").IsNone
                 && Subscription.ActiveCount () = coreActiveBefore)

            // DeviceFiles: empty export path fails without leaking pins.
            let emptyExport =
                Async.StartImmediateAsTask(DeviceFiles.exportFileAsync dialogDesc "")
            check "exportFileAsync empty path completes" (waitCompleted emptyExport)
            check "exportFileAsync empty path faults" emptyExport.IsFaulted
            check "exportFileAsync empty path leaves no pins"
                (DeviceFilesImpl.activeRequestCount () = 0)

            // DeviceFiles: cancellation during native start defers until the
            // start call has returned and never disposes the pinned description.
            use raceCts = new System.Threading.CancellationTokenSource()
            use raceEntered = new System.Threading.ManualResetEventSlim(false)
            use raceRelease = new System.Threading.ManualResetEventSlim(false)
            let mutable pinsWhileStarting = -1
            let mutable pinsAfterCancelWhileStarting = -1
            let raceDesc = { dialogDesc with Flags = FileDialogFlags.Raven }
            let raceHelper =
                System.Threading.Tasks.Task.Run(fun () ->
                    if raceEntered.Wait 3000 then
                        System.Threading.Thread.Sleep 20
                        pinsWhileStarting <- DeviceFilesImpl.activeRequestCount ()
                        raceCts.Cancel()
                        System.Threading.Thread.Sleep 20
                        pinsAfterCancelWhileStarting <- DeviceFilesImpl.activeRequestCount ()
                        raceRelease.Set()
                    else
                        raceRelease.Set())
            let raceTask =
                try
                    DeviceFilesImpl.testBeforeNativeStart <- fun () ->
                        raceEntered.Set()
                        if not (raceRelease.Wait 3000) then
                            failwith "file dialog start hook timed out"
                    Async.StartImmediateAsTask(DeviceFiles.openFileAsync raceDesc, raceCts.Token)
                finally
                    DeviceFilesImpl.testBeforeNativeStart <- ignore
            raceHelper.Wait 5000 |> ignore
            check "cancellation during start keeps pins until start returns"
                (pinsWhileStarting = 1 && pinsAfterCancelWhileStarting = 1)
            check "cancellation during start completes the request"
                (waitCompleted raceTask)
            check "cancellation during start leaves no pins"
                (DeviceFilesImpl.activeRequestCount () = 0)
            check "cancellation during start is canceled or faulted"
                (raceTask.IsCanceled || raceTask.IsFaulted)

            // DeviceFiles: a token canceled before the request starts still
            // fails cleanly and allocates no live pins.
            use preCanceled = new System.Threading.CancellationTokenSource()
            preCanceled.Cancel()
            let preCanceledTask =
                Async.StartImmediateAsTask(DeviceFiles.openFileAsync raceDesc, preCanceled.Token)
            check "pre-canceled openFileAsync completes" (waitCompleted preCanceledTask)
            check "pre-canceled openFileAsync is canceled or faulted"
                (preCanceledTask.IsCanceled || preCanceledTask.IsFaulted)
            check "pre-canceled openFileAsync leaves no pins"
                (DeviceFilesImpl.activeRequestCount () = 0)

            // DeviceFiles: cancellation releases pins and completes the task.
            use cts = new System.Threading.CancellationTokenSource()
            let cancelDesc = { dialogDesc with Flags = FileDialogFlags.Raven }
            let cancelTask =
                Async.StartImmediateAsTask(DeviceFiles.openFileAsync cancelDesc, cts.Token)
            check "pending openFileAsync holds its pins"
                (DeviceFilesImpl.activeRequestCount () = 1)
            cts.Cancel()
            check "canceled openFileAsync completes" (waitCompleted cancelTask)
            check "canceled openFileAsync leaves no pins"
                (DeviceFilesImpl.activeRequestCount () = 0)
            check "canceled openFileAsync is canceled or faulted"
                (cancelTask.IsCanceled || cancelTask.IsFaulted)

            // DeviceFiles: Core.shutdown completes a pending request and frees pins.
            let pendingTask =
                Async.StartImmediateAsTask(DeviceFiles.openFileAsync cancelDesc)
            check "pending openFileAsync holds pins before shutdown"
                (DeviceFilesImpl.activeRequestCount () = 1)
            Core.shutdown ()
            check "shutdown releases pending async pins"
                (DeviceFilesImpl.activeRequestCount () = 0)
            check "shutdown completes the pending async task"
                (waitCompleted pendingTask)
            check "shutdown pending async finishes with a result or failure"
                (pendingTask.IsCompleted
                 && (pendingTask.IsFaulted || pendingTask.IsCanceled
                     || pendingTask.Status = System.Threading.Tasks.TaskStatus.RanToCompletion))

            // DeviceFiles: uninitialized request fails instead of hanging.
            let uninitializedTask =
                Async.StartImmediateAsTask(DeviceFiles.openFileAsync dialogDesc)
            check "uninitialized openFileAsync completes" (waitCompleted uninitializedTask)
            check "uninitialized openFileAsync faults" uninitializedTask.IsFaulted
            check "uninitialized openFileAsync leaves no pins"
                (DeviceFilesImpl.activeRequestCount () = 0)
        end

        // Repeated init/shutdown cycles must not grow cleanup or callback sets.
        let cleanupBaseline = Runtime.cleanupCount ()
        let subscriptionBaseline = Subscription.ActiveCount ()
        for cycle in 1..3 do
            if initPhase1 () then begin
                let widgetBaseline = EventTestHooks.widgetCount ()
                let windowBaseline = EventTestHooks.windowCount ()
                match Window.create "phase1.cycle" 80 60 WindowFlags.Hidden with
                | Error _ -> check "cycle window setup" false
                | Ok window ->
                    let windowSub = WindowEvents.onResize window (fun _ _ -> ())
                    match Widget.create WidgetType.Button with
                    | Error _ -> check "cycle widget setup" false
                    | Ok button ->
                        Widget.setName button "phase1.cycle.button"
                        Window.setContent window button
                        let buttonSub = Button.onClicked button (fun () -> ())
                        Core.drawFrame() |> ignore
                        Window.destroy window
                        check "cycle destroy prunes widget token"
                            ((EventTestHooks.widget button "clicked").IsNone
                             && EventTestHooks.widgetCount () = widgetBaseline)
                        check "cycle destroy prunes window token"
                            ((EventTestHooks.window window "resize").IsNone
                             && EventTestHooks.windowCount () = windowBaseline)
                        buttonSub.Dispose()
                        windowSub.Dispose()
                Core.shutdown ()
                check "cycle shutdown leaves no tracked handle cleanups"
                    (Runtime.trackedHandleCleanupCount () = 0)
            end
        check "cleanup registrations do not grow across init/shutdown"
            (Runtime.cleanupCount () = cleanupBaseline)
        check "subscriptions do not leak across init/shutdown"
            (Subscription.ActiveCount () = subscriptionBaseline)

        // Phase 2: UI-thread guards, queued off-thread disposal, native ordering.
        if initPhase1 () then begin
            let runWorker (work: unit -> unit) =
                let mutable caught : exn option = None
                let thread =
                    System.Threading.Thread(System.Threading.ThreadStart(fun () ->
                        try work ()
                        with error -> caught <- Some error))
                thread.Start()
                thread.Join()
                caught
            let isInvalidOperation (error: exn option) =
                match error with
                | Some (:? InvalidOperationException) -> true
                | _ -> false
            let isNoException (error: exn option) =
                match error with
                | None -> true
                | _ -> false

            // Worker Action.bind raises and leaves the existing binding intact.
            let mutable keptFires = 0
            let mutable keptSub : IDisposable = null
            match Action.bind "phase2.worker.bind" (fun _ _ -> keptFires <- keptFires + 1) with
            | Ok sub -> keptSub <- sub
            | Error _ -> ()
            check "phase2 setup action bind" (not (isNull keptSub))
            let mutable workerBindReturnedOk = false
            let workerBindError =
                runWorker (fun () ->
                    match Action.bind "phase2.worker.bind" (fun _ _ -> ()) with
                    | Ok sub ->
                        workerBindReturnedOk <- true
                        sub.Dispose()
                    | Error _ -> ())
            check "worker Action.bind raises InvalidOperationException"
                (isInvalidOperation workerBindError && not workerBindReturnedOk)
            GC.Collect()
            GC.WaitForPendingFinalizers()
            GC.Collect()
            Action.fire "phase2.worker.bind"
            check "existing action delegate survives refused worker bind"
                (keptFires = 1)

            // Worker generated event registration raises and registers nothing.
            match Widget.create WidgetType.Button with
            | Error _ -> check "phase2 event setup" false
            | Ok button ->
                let workerEventError =
                    runWorker (fun () ->
                        Button.onClicked button (fun () -> ()) |> ignore)
                check "worker event registration raises InvalidOperationException"
                    (isInvalidOperation workerEventError)
                check "refused worker event registration leaves no token"
                    ((EventTestHooks.widget button "clicked").IsNone)
                button.Dispose()

            // Worker Subscription.Create raises.
            let workerCreateError =
                runWorker (fun () ->
                    Subscription.Create(obj (), fun () -> ()) |> ignore)
            check "worker Subscription.Create raises InvalidOperationException"
                (isInvalidOperation workerCreateError)

            // Worker timerStart raises.
            let workerTimerError =
                runWorker (fun () ->
                    Core.timerStart 10.0 true (fun () -> ()) |> ignore)
            check "worker timerStart raises InvalidOperationException"
                (isInvalidOperation workerTimerError)

            // Worker Error.setCallback raises and keeps the previous callback.
            let mutable errorCallbackFired = 0
            Error.setCallback (Some (fun _ -> errorCallbackFired <- errorCallbackFired + 1))
            let workerErrorError =
                runWorker (fun () -> Error.setCallback None)
            check "worker Error.setCallback raises InvalidOperationException"
                (isInvalidOperation workerErrorError)
            Raven.Raw.Rwindow_set_title(Raven.Raw.R_INVALID_ID, "phase2 error")
            check "refused worker Error.setCallback keeps previous callback"
                (errorCallbackFired > 0)
            Error.setCallback None

            // Off-thread Subscription.Dispose is queued and runs on the next UI frame.
            let mutable releasedOnUi = 0
            let queuedSub = Subscription.Create(obj (), fun () -> releasedOnUi <- releasedOnUi + 1)
            let disposeError = runWorker (fun () -> queuedSub.Dispose())
            check "off-thread Subscription.Dispose returns cleanly"
                (isNoException disposeError)
            check "off-thread Subscription.Dispose waits for UI thread"
                (releasedOnUi = 0)
            Core.drawFrame() |> ignore
            check "queued Subscription.Dispose runs on the UI frame"
                (releasedOnUi = 1)
            queuedSub.Dispose()
            check "queued Subscription.Dispose runs once" (releasedOnUi = 1)

            // Off-thread Action.unbind is queued; the callback stays rooted
            // and firing until the UI frame runs the queued unbind.
            let mutable queuedUnbindFires = 0
            let queuedUnbindSub =
                match Action.bind "phase2.worker.unbind"
                        (fun _ _ -> queuedUnbindFires <- queuedUnbindFires + 1) with
                | Ok sub -> Some sub
                | Error _ -> None
            check "phase2 worker unbind setup" queuedUnbindSub.IsSome
            let unbindWorkerError =
                runWorker (fun () -> Action.unbind "phase2.worker.unbind")
            check "off-thread Action.unbind returns cleanly"
                (isNoException unbindWorkerError)
            GC.Collect()
            GC.WaitForPendingFinalizers()
            GC.Collect()
            Action.fire "phase2.worker.unbind"
            check "queued Action.unbind keeps delegate alive until UI frame"
                (queuedUnbindFires = 1)
            Core.drawFrame() |> ignore
            Action.fire "phase2.worker.unbind"
            check "queued Action.unbind unbinds on UI frame"
                (queuedUnbindFires = 1)
            match queuedUnbindSub with
            | Some sub -> sub.Dispose()
            | None -> ()

            // Off-thread action subscription Dispose is queued too.
            let mutable actionDisposeFires = 0
            let mutable actionDisposeSub : IDisposable = null
            match Action.bind "phase2.worker.action.dispose"
                      (fun _ _ -> actionDisposeFires <- actionDisposeFires + 1) with
            | Ok sub -> actionDisposeSub <- sub
            | Error _ -> ()
            check "phase2 action dispose setup" (not (isNull actionDisposeSub))
            let offThreadActionDispose =
                runWorker (fun () -> actionDisposeSub.Dispose())
            check "off-thread action subscription dispose returns cleanly"
                (isNoException offThreadActionDispose)
            Action.fire "phase2.worker.action.dispose"
            check "queued action dispose keeps binding until UI frame"
                (actionDisposeFires = 1)
            Core.drawFrame() |> ignore
            Action.fire "phase2.worker.action.dispose"
            check "queued action dispose unbinds on UI frame"
                (actionDisposeFires = 1)

            // Off-thread generated event subscription Dispose is queued and
            // the callback stays alive until the UI frame.
            withMountedWidget WidgetType.Button "phase2.queued.event" (fun button ->
                let mutable clicks = 0
                let buttonSub = Button.onClicked button (fun () -> clicks <- clicks + 1)
                let eventDisposeError = runWorker (fun () -> buttonSub.Dispose())
                check "off-thread event dispose returns cleanly"
                    (isNoException eventDisposeError)
                Testing.testClick button |> ignore
                check "queued event dispose keeps callback alive until UI frame"
                    (clicks = 1)
                Core.drawFrame() |> ignore
                Testing.testClick button |> ignore
                check "queued event dispose unsubscribes on UI frame"
                    (clicks = 1))

            // Worker Core.shutdown is refused before Rshutdown and leaves
            // native state, subscriptions and delegates intact.
            let activeBeforeShutdown = Subscription.ActiveCount ()
            let shutdownWorkerError = runWorker (fun () -> Core.shutdown ())
            check "worker Core.shutdown returns cleanly"
                (isNoException shutdownWorkerError)
            check "worker Core.shutdown leaves Raven initialized"
                (Core.isInitialized())
            GC.Collect()
            GC.WaitForPendingFinalizers()
            GC.Collect()
            Action.fire "phase2.worker.bind"
            check "refused worker shutdown leaves action delegate rooted"
                (keptFires = 2)
            check "refused worker shutdown leaves subscriptions intact"
                (Subscription.ActiveCount () = activeBeforeShutdown)
            keptSub.Dispose()
            let beforeDisposed = keptFires
            Action.fire "phase2.worker.bind"
            check "action subscription dispose clears binding"
                (keptFires = beforeDisposed)

            Core.shutdown ()
            check "UI shutdown still runs after refused worker shutdown"
                (not (Core.isInitialized()))

            // Uninitialized registration raises; shutdown is a guarded no-op.
            let uninitializedBindError =
                try
                    Action.bind "phase2.uninitialized" (fun _ _ -> ()) |> ignore
                    None
                with error -> Some error
            check "uninitialized Action.bind raises InvalidOperationException"
                (isInvalidOperation uninitializedBindError)
            let mutable uninitShutdownThrew = false
            try Core.shutdown ()
            with _ -> uninitShutdownThrew <- true
            check "uninitialized Core.shutdown is a safe no-op"
                (not uninitShutdownThrew && not (Core.isInitialized()))
        end

        // Phase 2 review: error callback cleanup and shutdown/post races.
        if initPhase1 () then begin
            // Subscription.Dispose racing Core.shutdown while waiting to post.
            let subBaseline = Subscription.ActiveCount ()
            use postEntered = new System.Threading.ManualResetEventSlim(false)
            use postRelease = new System.Threading.ManualResetEventSlim(false)
            let mutable raceReleaseCalls = 0
            let raceSub = Subscription.Create(obj (), fun () -> raceReleaseCalls <- raceReleaseCalls + 1)
            let mutable raceWorkerError : exn option = None
            let raceWorker =
                System.Threading.Thread(System.Threading.ThreadStart(fun () ->
                    try raceSub.Dispose()
                    with error -> raceWorkerError <- Some error))
            UiDispatcher.testBeforePost <- fun () ->
                postEntered.Set()
                postRelease.Wait 3000 |> ignore
            try
                raceWorker.Start()
                check "shutdown race worker reached the post boundary"
                    (postEntered.Wait 3000)
                Core.shutdown ()
                postRelease.Set()
                raceWorker.Join()
            finally
                UiDispatcher.testBeforePost <- ignore
                postRelease.Set()
            check "shutdown race worker dispose returned cleanly"
                (match raceWorkerError with None -> true | Some _ -> false)
            check "shutdown race released the subscription exactly once"
                (raceReleaseCalls = 1)
            check "shutdown race leaves no posted tasks"
                (UiDispatcher.count () = 0)
            check "shutdown race leaves no leaked subscriptions"
                (Subscription.ActiveCount () = subBaseline)
        end

        if initPhase1 () then begin
            // Action.unbind racing Core.shutdown while waiting to post.
            let subBaseline = Subscription.ActiveCount ()
            let mutable fired = 0
            match Action.bind "phase2.race.unbind" (fun _ _ -> fired <- fired + 1) with
            | Ok _ -> ()
            | Error _ -> check "shutdown race action bind setup" false
            use postEntered = new System.Threading.ManualResetEventSlim(false)
            use postRelease = new System.Threading.ManualResetEventSlim(false)
            let mutable raceWorkerError : exn option = None
            let raceWorker =
                System.Threading.Thread(System.Threading.ThreadStart(fun () ->
                    try Action.unbind "phase2.race.unbind"
                    with error -> raceWorkerError <- Some error))
            ignore (Error.getLast ())
            UiDispatcher.testBeforePost <- fun () ->
                postEntered.Set()
                postRelease.Wait 3000 |> ignore
            try
                raceWorker.Start()
                check "action shutdown race worker reached the post boundary"
                    (postEntered.Wait 3000)
                Core.shutdown ()
                postRelease.Set()
                raceWorker.Join()
            finally
                UiDispatcher.testBeforePost <- ignore
                postRelease.Set()
            check "action shutdown race worker unbind returned cleanly"
                (match raceWorkerError with None -> true | Some _ -> false)
            check "action shutdown race leaves no posted tasks"
                (UiDispatcher.count () = 0)
            check "action shutdown race leaves no leaked subscriptions"
                (Subscription.ActiveCount () = subBaseline)
            check "action shutdown race reports no native error after shutdown"
                ((Error.getLast ()).IsNone)
            if initPhase1 () then begin
                Action.fire "phase2.race.unbind"
                check "queued old-session unbind does not affect a new session"
                    (fired = 0)
                Core.shutdown ()
            end
        end

        if initPhase1 () then begin
            // Error callback cleanup clears native pointer before managed ref.
            let mutable oldErrorCalls = 0
            Error.setCallback (Some (fun _ -> oldErrorCalls <- oldErrorCalls + 1))
            Raven.Raw.Rwindow_set_title(Raven.Raw.R_INVALID_ID, "phase2.error.live")
            check "error callback fires while installed" (oldErrorCalls > 0)
            let callsBeforeShutdown = oldErrorCalls
            Core.shutdown ()
            GC.Collect ()
            GC.WaitForPendingFinalizers ()
            GC.Collect ()
            Raven.Raw.Rwindow_set_title(Raven.Raw.R_INVALID_ID, "phase2.error.after.shutdown")
            Raven.Raw.Rwindow_create("error.after.shutdown", 10, 10, 0u) |> ignore
            GC.Collect ()
            GC.WaitForPendingFinalizers ()
            GC.Collect ()
            check "old error callback does not fire after shutdown"
                (oldErrorCalls = callsBeforeShutdown)
            if initPhase1 () then begin
                Raven.Raw.Rwindow_set_title(Raven.Raw.R_INVALID_ID, "phase2.error.after.reinit")
                check "old error callback stays cleared after re-init"
                    (oldErrorCalls = callsBeforeShutdown)
                let mutable newErrorCalls = 0
                Error.setCallback (Some (fun _ -> newErrorCalls <- newErrorCalls + 1))
                Raven.Raw.Rwindow_set_title(Raven.Raw.R_INVALID_ID, "phase2.error.new")
                check "reinstalled error callback fires"
                    (newErrorCalls > 0 && oldErrorCalls = callsBeforeShutdown)
                Error.setCallback None
                Core.shutdown ()
            end
        end

        if initPhase1 () then begin
            // Phase 3: error policy, unknown values, window close, dialogs and
            // parameterized actions.
            ignore (Error.getLast ())
            Raven.Raw.Rwidget_set_tooltip(Raven.Raw.R_INVALID_ID, "phase3.stale")
            let blankAction = Action.bind "   " (fun _ _ -> ())
            check "blank Action.bind is local invalid value"
                (match blankAction with
                 | Error error -> error.Code = ErrorCode.Known Error.ErrorInvalidValue
                 | Ok _ -> false)
            check "blank Action.bind preserves the stale Raven error"
                (match Error.getLast () with
                 | Some stale -> stale.Code = ErrorCode.Known Error.ErrorInvalidId
                 | None -> false)
            ignore (Error.getLast ())
            Raven.Raw.Rwidget_set_tooltip(Raven.Raw.R_INVALID_ID, "phase3.stale.params")
            let blankParams = Action.bindWithParameters "" "(value: number)" (fun _ -> ())
            check "blank Action.bindWithParameters is local invalid value"
                (match blankParams with
                 | Error error -> error.Code = ErrorCode.Known Error.ErrorInvalidValue
                 | Ok _ -> false)
            check "blank Action.bindWithParameters preserves stale error"
                (match Error.getLast () with
                 | Some stale -> stale.Code = ErrorCode.Known Error.ErrorInvalidId
                 | None -> false)
            ignore (Error.getLast ())
            Raven.Raw.Rwidget_set_tooltip(Raven.Raw.R_INVALID_ID, "phase3.stale.timer")
            check "negative timer interval is local invalid value"
                (match Core.timerStart -1.0 false (fun () -> ()) with
                 | Error error -> error.Code = ErrorCode.Known Error.ErrorInvalidValue
                 | Ok timer -> Core.timerStop timer; false)
            check "NaN timer interval is local invalid value"
                (match Core.timerStart Double.NaN false (fun () -> ()) with
                 | Error error -> error.Code = ErrorCode.Known Error.ErrorInvalidValue
                 | Ok timer -> Core.timerStop timer; false)
            check "invalid timer preserves the stale Raven error"
                (match Error.getLast () with
                 | Some stale -> stale.Code = ErrorCode.Known Error.ErrorInvalidId
                 | None -> false)

            let unknown =
                { Code = ErrorCode.Unknown 999
                  Severity = ErrorSeverity.Unknown 998
                  Detail = "" }
            check "unknown error formats E%d/S%d"
                (Error.toString unknown = "S998: E999")
            check "raw unknown error strings are not NULL"
                (let code =
                    Raven.Raw.Rerror_to_string(enum<Raven.Raw.Error> 999)
                    |> Runtime.text
                 let severity =
                    Raven.Raw.Rseverity_to_string(enum<Raven.Raw.Severity> 999)
                    |> Runtime.text
                 code = "RVN_ERROR_UNKNOWN" && severity = "RVN_SEVERITY_UNKNOWN")

            let stats = Core.memoryStats ()
            let used : uint64 = stats.UsedBytes
            let peak : uint64 = stats.PeakBytes
            let reserved : uint64 = stats.ReservedBytes
            let allocations : uint64 = stats.AllocationCount
            let total : uint64 = stats.TotalAllocations
            check "MemoryStats counters are uint64"
                (used <= peak && total >= allocations && reserved >= used)

            match Window.create "phase3.close.throw" 120 80 WindowFlags.Hidden with
            | Error error ->
                Console.Error.WriteLine($"FAIL phase3 close setup: {Error.toString error}")
                failures <- failures + 1
            | Ok window ->
                let closeSub = WindowEvents.onClose window (fun () -> failwith "close failure")
                Raven.Raw.Rwindow_close window.Value
                check "window close handler exception keeps the window open"
                    (Window.isValid window)
                closeSub.Dispose()
                Window.destroy window

            withMountedWidget WidgetType.Custom "phase3.measure.keep" (fun widget ->
                Widget.slotSetHalign widget HAlign.Left
                Widget.slotSetValign widget VAlign.Top
                let mutable failing = false
                let measureSub =
                    Custom.onMeasure widget (fun () ->
                        if failing then failwith "phase3 measure failure"
                        40.0f, 20.0f)
                Core.drawFrame() |> ignore
                let _x, _y, width, height = Widget.getRect widget
                failing <- true
                Widget.invalidate widget
                Core.drawFrame() |> ignore
                let _x, _y, width2, height2 = Widget.getRect widget
                check "throwing measure handler keeps the last measured size"
                    (abs (width - 40.0f) <= 1.0f && abs (height - 20.0f) <= 1.0f
                     && abs (width2 - 40.0f) <= 1.0f && abs (height2 - 20.0f) <= 1.0f)
                measureSub.Dispose())

            let dialogDesc : FileDialogDesc =
                { Parent = None
                  Title = None
                  Directory = None
                  FileName = None
                  Filters = []
                  DefaultExtension = None
                  Flags = FileDialogFlags.Raven }
            ignore (Error.getLast ())
            Raven.Raw.Rwidget_set_tooltip(Raven.Raw.R_INVALID_ID, "phase3.stale.dialog")
            let wrongThreadTry =
                System.Threading.Tasks.Task.Run(fun () ->
                    FileDialogs.tryOpenFile dialogDesc).Result
            check "tryOpenFile from wrong thread returns ErrorWrongThread"
                (match wrongThreadTry with
                 | Error error -> error.Code = ErrorCode.Known Error.ErrorWrongThread
                 | Ok _ -> false)
            check "tryOpenFile guard preserves stale Raven error"
                (match Error.getLast () with
                 | Some stale -> stale.Code = ErrorCode.Known Error.ErrorInvalidId
                 | None -> false)
            ignore (Error.getLast ())
            Raven.Raw.Rwidget_set_tooltip(Raven.Raw.R_INVALID_ID, "phase3.stale.open")
            let wrongThreadOpen =
                System.Threading.Tasks.Task.Run(fun () ->
                    try
                        FileDialogs.openFile dialogDesc |> ignore
                        false
                    with :? InvalidOperationException -> true).Result
            check "openFile from wrong thread raises" wrongThreadOpen
            check "openFile guard preserves stale Raven error"
                (match Error.getLast () with
                 | Some stale -> stale.Code = ErrorCode.Known Error.ErrorInvalidId
                 | None -> false)

            withTestWindow (fun window ->
                let cancelDesc =
                    { dialogDesc with Parent = Some window; Flags = FileDialogFlags.Raven ||| FileDialogFlags.ShowHidden }
                let timedCancel (call: unit -> 'T) : 'T =
                    match Core.timerStart 0.01 false (fun () ->
                        Testing.testKey (WindowTarget window) Key.Escape
                            (enum<Modifier> 0) |> ignore) with
                    | Ok timer ->
                        try call ()
                        finally Core.timerStop timer
                    | Error error ->
                        failwith $"timer setup: {Error.toString error}"
                let tryResult = timedCancel (fun () -> FileDialogs.tryOpenFile cancelDesc)
                check "tryOpenFile returns Ok [] on cancellation"
                    (match tryResult with Ok [] -> true | _ -> false)
                let openResult = timedCancel (fun () -> FileDialogs.openFile cancelDesc)
                check "openFile returns [] on cancellation" (openResult.IsEmpty))

            match Window.create "phase3.tryWithWindow" 200 120 WindowFlags.Hidden with
            | Error _ -> ()
            | Ok ignoredWindow -> Window.destroy ignoredWindow
            let tryScope = App.tryWithWindow (fun _ -> 7)
            check "App.tryWithWindow returns the body value"
                (match tryScope with Ok value -> value = 7 | Error _ -> false)
            let tryScopeWrong =
                System.Threading.Tasks.Task.Run(fun () ->
                    App.tryWithWindow (fun _ -> 1)).Result
            check "App.tryWithWindow wrong thread returns ErrorWrongThread"
                (match tryScopeWrong with
                 | Error error -> error.Code = ErrorCode.Known Error.ErrorWrongThread
                 | Ok _ -> false)
            let bodyThrew =
                try
                    App.tryWithWindow (fun _ -> failwith "phase3 body") |> ignore
                    false
                with _ -> true
            check "App.tryWithWindow body exceptions propagate" bodyThrew

            // Parameterized action context: getters, returns, failure and
            // post-callback validity.
            match Window.createFromXml
                    "<Window Title='phase3.actions' Width='240' Height='120'><Label Name='out' Text='before'/></Window>" with
            | Error error ->
                Console.Error.WriteLine($"FAIL phase3 action window: {Error.toString error}")
                failures <- failures + 1
            | Ok window ->
                let label =
                    match Widget.find (WindowTarget window) "out" with
                    | ValueSome widget -> widget
                    | ValueNone -> failwith "phase3 label missing"
                let mutable captured : ActionContext option = None
                let mutable lastSender : Widget = Widget.FromRaw Raven.Raw.R_INVALID_ID
                let mutable lastCount = -1
                let mutable lastName = ""
                match Action.bindWithParameters "phase3.add" "(value: number): number" (fun context ->
                        captured <- Some context
                        lastSender <- context.Sender
                        lastCount <- context.ArgumentCount
                        lastName <- context.Name
                        context.ReturnNumber(context.GetNumber 0 + 1.0)) with
                | Error error ->
                    Console.Error.WriteLine($"FAIL phase3 bindWithParameters: {Error.toString error}")
                    failures <- failures + 1
                | Ok addSub ->
                    let scriptLoaded =
                        Script.load
                            "fn phase3.call_add() { ui.setText(\"out\", phase3.add(41).toString()); }"
                            (Some "phase3.rvs")
                    check "phase3 script with typed action loads" scriptLoaded
                    if scriptLoaded then
                        Action.fire "phase3.call_add"
                        check "parameterized action returns a value to scripts"
                            (Controls.labelGetText label = "42")
                        check "parameterized action context exposes sender/name/count"
                            (Widget.isValid lastSender = false
                             && lastCount = 1
                             && lastName = "phase3.add")
                        check "context used after callback raises InvalidOperationException"
                            (try
                                captured.Value.GetNumber 0 |> ignore
                                false
                             with :? InvalidOperationException -> true)
                    addSub.Dispose()
                    match Action.bindWithParameters "phase3.greet" "(text: string, flag: bool): string" (fun context ->
                            let text = context.GetText 0
                            let flag = context.GetFlag 1
                            context.ReturnText(text + (if flag then "!" else "."))) with
                    | Error error ->
                        Console.Error.WriteLine($"FAIL phase3 bind greet action: {Error.toString error}")
                        failures <- failures + 1
                    | Ok greetSub ->
                        let loaded =
                            Script.load
                                "fn phase3.call_greet() { ui.setText(\"out\", phase3.greet(\"Raven\", true)); }"
                                (Some "phase3_greet.rvs")
                        if loaded then
                            Action.fire "phase3.call_greet"
                            check "parameterized action reads text and flag and returns text"
                                (Controls.labelGetText label = "Raven!")
                        else
                            check "phase3 greet script loads" false
                        greetSub.Dispose()
                    match Action.bindWithParameters "phase3.flag" "(flag: bool): bool" (fun context ->
                            context.ReturnFlag(context.GetFlag 0)) with
                    | Error error ->
                        Console.Error.WriteLine($"FAIL phase3 bind flag action: {Error.toString error}")
                        failures <- failures + 1
                    | Ok flagSub ->
                        let loaded =
                            Script.load
                                "fn phase3.call_flag() { if (phase3.flag(true)) { ui.setText(\"out\", \"flag_ok\"); } else { ui.setText(\"out\", \"flag_bad\"); } }"
                                (Some "phase3_flag.rvs")
                        if loaded then
                            Action.fire "phase3.call_flag"
                            check "parameterized action returns a flag to scripts"
                                (Controls.labelGetText label = "flag_ok")
                        else
                            check "phase3 flag script loads" false
                        flagSub.Dispose()
                    match Action.bindWithParameters "phase3.explicit_fail" "()" (fun context ->
                            context.Fail "phase3 explicit fail") with
                    | Error error ->
                        Console.Error.WriteLine($"FAIL phase3 bind explicit fail action: {Error.toString error}")
                        failures <- failures + 1
                    | Ok explicitFailSub ->
                        let loaded =
                            Script.load
                                "fn phase3.call_explicit_fail() { ui.setText(\"out\", \"before_explicit_fail\"); phase3.explicit_fail(); ui.setText(\"out\", \"after_explicit_fail\"); }"
                                (Some "phase3_explicit_fail.rvs")
                        if loaded then
                            Action.fire "phase3.call_explicit_fail"
                            check "explicit ActionContext.Fail stops the script"
                                (Controls.labelGetText label = "before_explicit_fail")
                        else
                            check "phase3 explicit fail script loads" false
                        explicitFailSub.Dispose()
                    match Action.bindWithParameters "phase3.fail" "(value: number)" (fun _ ->
                            failwith "phase3 handler boom") with
                    | Error error ->
                        Console.Error.WriteLine($"FAIL phase3 bind failing action: {Error.toString error}")
                        failures <- failures + 1
                    | Ok failSub ->
                        let scriptLoaded =
                            Script.load
                                "fn phase3.call_fail() { ui.setText(\"out\", \"before_fail\"); phase3.fail(1); ui.setText(\"out\", \"after_fail\"); }"
                                (Some "phase3_fail.rvs")
                        if scriptLoaded then
                            Action.fire "phase3.call_fail"
                            check "parameterized action exception calls Raction_fail"
                                (Controls.labelGetText label = "before_fail")
                        else
                            check "phase3 failing script loads" false
                        failSub.Dispose()
                Script.reset ()
                Window.destroy window

            Core.shutdown ()
            let uninitializedDialogTry =
                FileDialogs.tryOpenFile dialogDesc
            check "tryOpenFile before init returns ErrorInvalidOperation"
                (match uninitializedDialogTry with
                 | Error error ->
                     error.Code = ErrorCode.Known Error.ErrorInvalidOperation
                 | Ok _ -> false)
            let uninitializedTryWithWindow = App.tryWithWindow (fun _ -> 1)
            check "App.tryWithWindow before init returns ErrorInvalidOperation"
                (match uninitializedTryWithWindow with
                 | Error error ->
                     error.Code = ErrorCode.Known Error.ErrorInvalidOperation
                 | Ok _ -> false)
        end

        // DeviceFiles pure validation comes before session/UI-thread guards.
        let exceptionOf (task: System.Threading.Tasks.Task) =
            if task.IsFaulted then
                let flat = task.Exception.Flatten()
                if flat.InnerExceptions.Count > 0 then Some flat.InnerExceptions[0] else None
            else None
        let emptyUninit =
            Async.StartImmediateAsTask(DeviceFiles.exportFileAsync dialogDesc "")
        check "exportFileAsync empty path before init completes" (waitCompleted emptyUninit)
        check "exportFileAsync empty path before init is ArgumentException"
            (match exceptionOf emptyUninit with
             | Some (:? ArgumentException) -> true
             | _ -> false)
        check "exportFileAsync empty path before init leaves no pins"
            (DeviceFilesImpl.activeRequestCount () = 0)

        if initPhase1 () then begin
            let runWorker (work: unit -> unit) =
                let mutable caught : exn option = None
                let thread =
                    System.Threading.Thread(System.Threading.ThreadStart(fun () ->
                        try work ()
                        with error -> caught <- Some error))
                thread.Start()
                thread.Join()
                caught
            let isInvalidOp (error: exn option) =
                match error with
                | Some (:? InvalidOperationException) -> true
                | _ -> false
            let isNoExn (error: exn option) =
                match error with
                | None -> true
                | _ -> false

            // DeviceFiles: empty path is a pure-argument error on any thread
            // and before/after init; non-empty wrong-thread requests fault with
            // InvalidOperationException.
            let emptyWrong =
                let mutable task : System.Threading.Tasks.Task = null
                let err = runWorker (fun () ->
                    task <- Async.StartImmediateAsTask(DeviceFiles.exportFileAsync dialogDesc ""))
                check "exportFileAsync wrong-thread empty path starts cleanly" (isNoExn err)
                check "exportFileAsync wrong-thread empty path faults" (waitCompleted task)
                check "exportFileAsync wrong-thread empty path is ArgumentException"
                    (match exceptionOf task with
                     | Some (:? ArgumentException) -> true
                     | _ -> false)
                check "exportFileAsync wrong-thread empty path leaves no pins"
                    (DeviceFilesImpl.activeRequestCount () = 0)
            let nonEmptyWrong =
                let mutable task : System.Threading.Tasks.Task = null
                let err = runWorker (fun () ->
                    task <- Async.StartImmediateAsTask(
                        DeviceFiles.exportFileAsync dialogDesc "/tmp/out.bin"))
                check "exportFileAsync wrong-thread non-empty starts cleanly" (isNoExn err)
                check "exportFileAsync wrong-thread non-empty faults" (waitCompleted task)
                check "exportFileAsync wrong-thread non-empty is InvalidOperationException"
                    (match exceptionOf task with
                     | Some (:? InvalidOperationException) -> true
                     | _ -> false)
                check "exportFileAsync wrong-thread non-empty leaves no pins"
                    (DeviceFilesImpl.activeRequestCount () = 0)

            // Live off-thread dispose raises before any native call and keeps
            // the handle intact; stale handles are inert off-thread.
            match Window.create "off.thread.dispose" 120 90 WindowFlags.Hidden with
            | Error _ -> check "off-thread dispose setup" false
            | Ok window ->
                let windowError = runWorker (fun () -> window.Dispose())
                check "off-thread live window dispose raises"
                    (isInvalidOp windowError)
                check "off-thread refused window dispose leaves it valid and usable"
                    (Window.isValid window
                     && Window.getTitle window = "off.thread.dispose")
                window.Dispose()
                check "UI window dispose still works after refused off-thread dispose"
                    (not (Window.isValid window))
                let staleError = runWorker (fun () ->
                    window.Dispose()
                    Window.destroy window)
                check "stale window dispose off-thread is inert"
                    (isNoExn staleError)

            match Widget.create WidgetType.Label with
            | Error _ -> check "off-thread widget dispose setup" false
            | Ok label ->
                Controls.labelSetText label "keep"
                let widgetError = runWorker (fun () -> Widget.destroy label)
                check "off-thread live widget destroy raises"
                    (isInvalidOp widgetError)
                check "off-thread refused widget destroy leaves it valid"
                    (Widget.isValid label && Controls.labelGetText label = "keep")
                label.Dispose()
                check "UI widget dispose works after refused off-thread destroy"
                    (not (Widget.isValid label))

            // A native destroy refusal leaves the handle valid.
            let mutable refusalErrors = 0
            Error.setCallback (Some (fun _ -> refusalErrors <- refusalErrors + 1))
            let defaultFont = Resources.fontGetDefault ()
            defaultFont.Dispose()
            let fontStillValid = Resources.fontIsValid defaultFont
            Error.setCallback None
            check "refused native font destroy leaves handle valid"
                (fontStillValid && refusalErrors > 0)
            // Clear the native warning slot touched by the refusal.
            Error.getLast () |> ignore

            // TimerStop off-thread raises before FFI, leaving the timer live.
            let mutable timerFired = 0
            match Core.timerStart 0.01 true (fun () -> timerFired <- timerFired + 1) with
            | Error _ -> check "timer guard setup" false
            | Ok timer ->
                let stopError = runWorker (fun () -> Core.timerStop timer)
                check "off-thread timerStop raises" (isInvalidOp stopError)
                let deadline = DateTime.UtcNow.AddSeconds(1.0)
                while timerFired = 0 && DateTime.UtcNow < deadline do
                    Core.waitFrame 0.01 |> ignore
                check "refused off-thread timerStop leaves timer running" (timerFired > 0)
                Core.timerStop timer
                check "UI timerStop works after refused off-thread stop"
                    (Runtime.isHandleDestroyed timer.Packed)

            // One-shot timers are marked destroyed before the handler runs.
            let mutable oneShot : Timer = Unchecked.defaultof<Timer>
            let mutable currentInHandler = true
            match Core.timerStart 0.005 false (fun () ->
                        currentInHandler <- oneShot.IsCurrent) with
            | Error _ -> check "one-shot timer mark setup" false
            | Ok timer ->
                oneShot <- timer
                Core.waitFrame 0.0 |> ignore
                let deadline = DateTime.UtcNow.AddSeconds(1.0)
                while oneShot.IsCurrent && DateTime.UtcNow < deadline do
                    Core.waitFrame 0.01 |> ignore
                check "one-shot timer is stale before its handler runs"
                    (not currentInHandler && not oneShot.IsCurrent)
                let stopStale = runWorker (fun () -> Core.timerStop oneShot)
                check "stale fired one-shot timer stop is inert"
                    (isNoExn stopStale)

            // Tree items share Widget but dispatch by the raw Rid type tag.
            match Widget.create WidgetType.TreeView with
            | Error _ -> check "tree item type tag setup" false
            | Ok tree ->
                match Controls.treeViewAddItem tree None "root" with
                | Error _ -> check "tree item type tag setup" false
                | Ok rootItem ->
                    check "tree item and tree view carry distinct raw tags"
                        (Runtime.isTreeItemRaw rootItem.Value
                         && not (Runtime.isTreeItemRaw tree.Value)
                         && Widget.isValid rootItem
                         && Widget.isValid tree)
                    // Calling the tree-item destroy helper on a widget is inert.
                    Controls.treeItemDestroy tree
                    check "treeItemDestroy ignores a non-tree-item Widget" (Widget.isValid tree)
                    match Controls.treeViewAddItem tree (Some rootItem) "child" with
                    | Error _ -> check "tree child setup" false
                    | Ok childItem ->
                        match Controls.treeViewAddItem tree (Some childItem) "grandchild" with
                        | Error _ -> check "tree grandchild setup" false
                        | Ok grandchild ->
                            let mutable treeErrors = 0
                            Error.setCallback (Some (fun _ -> treeErrors <- treeErrors + 1))
                            Controls.treeItemDestroy rootItem
                            Error.setCallback None
                            check "treeItemDestroy invalidates item and descendants"
                                (not (Widget.isValid rootItem)
                                 && not (Widget.isValid childItem)
                                 && not (Widget.isValid grandchild)
                                 && Controls.treeItemGetText rootItem = ""
                                 && Controls.treeViewGetItemCount tree = 0
                                 && treeErrors = 0)
                            // Stale destroy is inert and off-thread safe.
                            let staleDestroy = runWorker (fun () ->
                                Widget.destroy rootItem
                                Controls.treeItemDestroy rootItem)
                            check "stale tree item destroy is inert" (isNoExn staleDestroy)

                // treeViewClearItems snapshots top-level items and descendants.
                match Controls.treeViewAddItem tree None "top" with
                | Error _ -> check "tree clear setup" false
                | Ok topItem ->
                    match Controls.treeViewAddItem tree (Some topItem) "nested" with
                    | Error _ -> check "tree clear setup" false
                    | Ok nestedItem ->
                        Controls.treeViewClearItems tree
                        check "treeViewClearItems invalidates top and nested items"
                            (not (Widget.isValid topItem)
                             && not (Widget.isValid nestedItem)
                             && Controls.treeViewGetItemCount tree = 0
                             && Widget.isValid tree)

                // Destroying a TreeView widget prunes its tree items too.
                match Controls.treeViewAddItem tree None "under.widget" with
                | Error _ -> check "tree view destroy setup" false
                | Ok item ->
                    tree.Dispose()
                    check "tree view dispose prunes its tree items"
                        (not (Widget.isValid item))

            // clear/tree-item operations on a non-TreeView leave widgets alone.
            match Widget.create WidgetType.Label with
            | Error _ -> check "wrong tree clear setup" false
            | Ok label ->
                let mutable wrongTreeErrors = 0
                Error.setCallback (Some (fun _ -> wrongTreeErrors <- wrongTreeErrors + 1))
                Controls.treeViewClearItems label
                Error.setCallback None
                check "treeViewClearItems on a non-tree-view is inert without error"
                    (Widget.isValid label && wrongTreeErrors = 0)
                label.Dispose()

            // Tree items under a TreeView in a Window are pruned with the window.
            match Window.create "tree.window" 160 120 WindowFlags.Hidden,
                  Widget.create WidgetType.TreeView with
            | Ok window, Ok tree ->
                match Controls.treeViewAddItem tree None "window.item" with
                | Ok item ->
                    Window.setContent window tree
                    Window.destroy window
                    check "window destroy prunes tree items under its TreeView"
                        (not (Widget.isValid item) && not (Widget.isValid tree))
                | Error _ -> check "window tree item setup" false; Window.destroy window
            | _ -> check "window tree item setup" false

            // Widget.destroy works on a tree item and invalidates descendants.
            match Widget.create WidgetType.TreeView with
            | Error _ -> check "tree dispose via Widget.destroy setup" false
            | Ok tree ->
                match Controls.treeViewAddItem tree None "dispose.root" with
                | Error _ -> check "tree dispose via Widget.destroy setup" false
                | Ok root ->
                    match Controls.treeViewAddItem tree (Some root) "dispose.child" with
                    | Error _ -> ()
                    | Ok child ->
                        Widget.destroy root
                        check "Widget.destroy destroys a tree item and descendants"
                            (not (Widget.isValid root)
                             && not (Widget.isValid child)
                             && Controls.treeViewGetItemCount tree = 0)
                tree.Dispose()

            // Popup close keeps the top dialog open, preserves application-owned
            // popups (Rpopup_open keeps content alive and reopenable), and prunes
            // only native-destroyed dialog subtrees.
            match Window.create "popup.close" 240 160 WindowFlags.Hidden with
            | Error _ -> check "popup close setup" false
            | Ok window ->
                let noClose : Raven.Raw.DialogClosedCallback = null
                match Widget.create WidgetType.Vbox, Widget.create WidgetType.Vbox with
                | Ok dialogContent, Ok popupContent ->
                    let activeBefore = Subscription.ActiveCount ()
                    let dialogSub = WidgetEvents.onDestroy dialogContent (fun () -> ())
                    let popupSub = WidgetEvents.onDestroy popupContent (fun () -> ())
                    Raven.Raw.Rdialog_open(window.Value, dialogContent.Value, noClose, 0n)
                    check "dialog is a popup"
                        (Window.getPopupCount window = 1 && Widget.isValid dialogContent)
                    match Widget.create WidgetType.Vbox with
                    | Error _ -> check "popup content setup" false
                    | Ok secondPopup ->
                        let secondSub = WidgetEvents.onDestroy secondPopup (fun () -> ())
                        Raven.Raw.Rpopup_open(window.Value, popupContent.Value, 10.0f, 10.0f, noClose, 0n)
                        Raven.Raw.Rpopup_open(window.Value, secondPopup.Value, 20.0f, 20.0f, noClose, 0n)
                        check "three popups are open with the dialog at the bottom"
                            (Window.getPopupCount window = 3)
                        let mutable popupErrors = 0
                        Error.setCallback (Some (fun _ -> popupErrors <- popupErrors + 1))
                        Controls.windowClosePopups window
                        Error.setCallback None
                        check "windowClosePopups leaves the top dialog open"
                            (Window.getPopupCount window = 1
                             && Widget.isValid dialogContent)
                        check "windowClosePopups preserves application-owned popups"
                            (Widget.isValid popupContent
                             && Widget.isValid secondPopup
                             && not (Dialogs.popupIsOpen popupContent)
                             && not (Dialogs.popupIsOpen secondPopup)
                             && popupErrors = 0)
                        check "windowClosePopups keeps app popup subscriptions"
                            ((EventTestHooks.widget popupContent "destroy").IsSome
                             && (EventTestHooks.widget secondPopup "destroy").IsSome
                             && Subscription.ActiveCount () = activeBefore + 3)
                        // Reopen an app popup above the dialog, then close the
                        // dialog: its subtree is destroyed while app popups
                        // stacked above stay valid and subscribed.
                        Raven.Raw.Rpopup_open(window.Value, popupContent.Value, 10.0f, 10.0f, noClose, 0n)
                        check "application popup reopens after being closed"
                            (Window.getPopupCount window = 2
                             && Dialogs.popupIsOpen popupContent)
                        Dialogs.dialogClose dialogContent 0
                        check "dialogClose prunes the closed dialog handle"
                            (not (Widget.isValid dialogContent)
                             && (EventTestHooks.widget dialogContent "destroy").IsNone
                             && not (Dialogs.popupIsOpen popupContent)
                             && Widget.isValid popupContent
                             && Window.getPopupCount window = 0)
                        check "dialogClose keeps app popups stacked above valid"
                            ((EventTestHooks.widget popupContent "destroy").IsSome
                             && Subscription.ActiveCount () = activeBefore + 2)
                        // Popup.close keeps the application popup content alive
                        // and reopenable.
                        Raven.Raw.Rpopup_open(window.Value, popupContent.Value, 5.0f, 5.0f, noClose, 0n)
                        Dialogs.popupClose popupContent 0
                        check "popupClose preserves the application popup handle"
                            (Widget.isValid popupContent
                             && not (Dialogs.popupIsOpen popupContent)
                             && Window.getPopupCount window = 0
                             && (EventTestHooks.widget popupContent "destroy").IsSome)
                        Raven.Raw.Rpopup_open(window.Value, popupContent.Value, 5.0f, 5.0f, noClose, 0n)
                        check "application popup reopens after popupClose"
                            (Dialogs.popupIsOpen popupContent
                             && Window.getPopupCount window = 1)
                        popupContent.Dispose()
                        secondPopup.Dispose()
                        check "destroying preserved app popups prunes tokens"
                            ((EventTestHooks.widget popupContent "destroy").IsNone
                             && (EventTestHooks.widget secondPopup "destroy").IsNone
                             && Subscription.ActiveCount () = activeBefore)
                        dialogSub.Dispose()
                        popupSub.Dispose()
                        secondSub.Dispose()
                | _ -> check "popup content setup" false
                Window.destroy window

            // Animated dialog close on a shown window: the dialog becomes a
            // ghost and is destroyed by a later paint, so its subtree is
            // pruned lazily after frames rather than at close.
            match Window.create "popup.close.animated" 240 160 WindowFlags.Default with
            | Error _ -> check "animated dialog close setup" false
            | Ok window ->
                let animationsWereEnabled = Core.getAnimationsEnabled ()
                Core.setAnimationsEnabled true
                Core.setAnimationTimeStep (1.0 / 60.0)
                try
                    Window.show window
                    Core.drawFrame() |> ignore
                    match Widget.create WidgetType.Vbox, Widget.create WidgetType.Label,
                          Widget.create WidgetType.Vbox with
                    | Ok dialogContent, Ok child, Ok appPopup ->
                        Widget.addChild dialogContent child |> ignore
                        let activeBefore = Subscription.ActiveCount ()
                        let dialogSub = WidgetEvents.onDestroy dialogContent (fun () -> ())
                        let childSub = WidgetEvents.onDestroy child (fun () -> ())
                        let appSub = WidgetEvents.onDestroy appPopup (fun () -> ())
                        let noClose : Raven.Raw.DialogClosedCallback = null
                        Raven.Raw.Rdialog_open(window.Value, dialogContent.Value, noClose, 0n)
                        Raven.Raw.Rpopup_open(window.Value, appPopup.Value, 10.0f, 10.0f, noClose, 0n)
                        Core.drawFrame() |> ignore
                        check "animated dialog setup has dialog and app popup"
                            (Window.getPopupCount window = 2
                             && Widget.isValid dialogContent && Widget.isValid appPopup)
                        Dialogs.dialogClose dialogContent 0
                        check "animated dialogClose removes popup immediately but leaves ghost valid"
                            (Window.getPopupCount window = 0
                             && Widget.isValid dialogContent
                             && Widget.isValid child)
                        let mutable frames = 0
                        while (Widget.isValid dialogContent || Widget.isValid child)
                              && frames < 240 do
                            Core.drawFrame() |> ignore
                            Core.waitFrame 0.0 |> ignore
                            frames <- frames + 1
                        check "animated dialogClose ghost is pruned after frames"
                            (not (Widget.isValid dialogContent)
                             && not (Widget.isValid child)
                             && (EventTestHooks.widget dialogContent "destroy").IsNone
                             && (EventTestHooks.widget child "destroy").IsNone
                             && Subscription.ActiveCount () = activeBefore + 1)
                        check "animated dialogClose keeps app popup stacked above"
                            (Widget.isValid appPopup
                             && (EventTestHooks.widget appPopup "destroy").IsSome
                             && Window.getPopupCount window = 0)
                        for _ in 1 .. 120 do
                            Core.drawFrame() |> ignore
                            Core.waitFrame 0.0 |> ignore
                        check "animated dialogClose app popup survives ghost removal"
                            (Widget.isValid appPopup
                             && (EventTestHooks.widget appPopup "destroy").IsSome)
                        appSub.Dispose()
                        dialogSub.Dispose()
                        childSub.Dispose()
                        Window.destroy window
                        check "animated dialog close leaves no subscriptions"
                            (Subscription.ActiveCount () = activeBefore)
                    | _ -> check "animated dialog close content setup" false
                finally
                    Core.setAnimationTimeStep 0.0
                    Core.setAnimationsEnabled animationsWereEnabled
                    if Window.isValid window then Window.destroy window

            // Window.close flushes a pending animated dialog ghost snapshot
            // immediately after native window destruction.
            match Window.create "popup.close.animated.window.close" 240 160 WindowFlags.Default with
            | Error _ -> check "animated dialog window close setup" false
            | Ok window ->
                let animationsWereEnabled = Core.getAnimationsEnabled ()
                Core.setAnimationsEnabled true
                Core.setAnimationTimeStep (1.0 / 60.0)
                try
                    Window.show window
                    Core.drawFrame() |> ignore
                    match Widget.create WidgetType.Vbox, Widget.create WidgetType.Label with
                    | Ok dialogContent, Ok child ->
                        Widget.addChild dialogContent child |> ignore
                        let activeBefore = Subscription.ActiveCount ()
                        let dialogSub = WidgetEvents.onDestroy dialogContent (fun () -> ())
                        let childSub = WidgetEvents.onDestroy child (fun () -> ())
                        let noClose : Raven.Raw.DialogClosedCallback = null
                        Raven.Raw.Rdialog_open(window.Value, dialogContent.Value, noClose, 0n)
                        Core.drawFrame() |> ignore
                        Dialogs.dialogClose dialogContent 0
                        check "animated dialog ghost is pending before Window.close"
                            (Widget.isValid dialogContent && Widget.isValid child)
                        Window.close window
                        check "Window.close prunes pending animated dialog ghost immediately"
                            (not (Window.isValid window)
                             && not (Widget.isValid dialogContent)
                             && not (Widget.isValid child)
                             && (EventTestHooks.widget dialogContent "destroy").IsNone
                             && (EventTestHooks.widget child "destroy").IsNone)
                        check "Window.close animated ghost releases subscriptions"
                            (Subscription.ActiveCount () = activeBefore)
                        dialogSub.Dispose()
                        childSub.Dispose()
                    | _ -> check "animated dialog window close content setup" false
                finally
                    Core.setAnimationTimeStep 0.0
                    Core.setAnimationsEnabled animationsWereEnabled
                    if Window.isValid window then Window.destroy window

            // Re-installing the typed close hook is idempotent and preserves
            // an existing user close callback.
            match Window.create "close.hook.idempotent" 120 90 WindowFlags.Hidden with
            | Error _ -> check "close hook idempotent setup" false
            | Ok window ->
                let mutable userCloseCalls = 0
                let closeSub =
                    WindowEvents.onClose window (fun () ->
                        userCloseCalls <- userCloseCalls + 1
                        false)
                DestroyImpl.installWindowCloseHook window
                Raven.Raw.Rwindow_close window.Value
                check "installing the close hook again preserves the user callback"
                    (userCloseCalls = 1 && Window.isValid window)
                closeSub.Dispose()
                Raven.Raw.Rwindow_close window.Value
                Core.drawFrame() |> ignore
                check "restored default close hook still prunes the window"
                    (not (Window.isValid window))

            // Window.destroy closes an open dialog and prunes its dialog content.
            match Window.create "popup.window.destroy" 160 120 WindowFlags.Hidden,
                  Widget.create WidgetType.Vbox with
            | Ok window, Ok dialogContent ->
                let noClose : Raven.Raw.DialogClosedCallback = null
                Raven.Raw.Rdialog_open(window.Value, dialogContent.Value, noClose, 0n)
                Window.destroy window
                check "Window.destroy prunes an open dialog content"
                    (not (Window.isValid window) && not (Widget.isValid dialogContent))
            | _ -> check "popup window destroy setup" false

            // Xml.documentCreateWindow installs the default close hook.
            match Xml.documentCreate "Window" with
            | Error _ -> check "xml window close hook setup" false
            | Ok document ->
                match Xml.documentGetRoot document with
                | ValueSome root ->
                    Xml.nodeSetAttribute root "Title" (Some "typed.xml.window")
                    Xml.nodeSetAttribute root "Width" (Some "140")
                    Xml.nodeSetAttribute root "Height" (Some "100")
                    match Xml.nodeAddChild root "Label" -1 with
                    | Ok labelNode ->
                        Xml.nodeSetAttribute labelNode "Name" (Some "typed.xml.label")
                        Xml.nodeSetAttribute labelNode "Text" (Some "x")
                        match Xml.documentCreateWindow document with
                        | Error _ -> check "xml window close hook setup" false
                        | Ok window ->
                            let child =
                                match Widget.find (WindowTarget window) "typed.xml.label" with
                                | ValueSome widget -> Some widget
                                | ValueNone -> None
                            Raven.Raw.Rwindow_close window.Value
                            Core.drawFrame() |> ignore
                            check "native close of an Xml window prunes its subtree"
                                (not (Window.isValid window)
                                 && (match child with Some value -> not (Widget.isValid value) | None -> false))
                    | Error _ -> check "xml window close hook setup" false
                | ValueNone -> check "xml window close hook setup" false
                Xml.documentDestroy document

            // Document destroy prunes its root and descendant XmlNode handles.
            match Xml.documentCreate "Window" with
            | Error _ -> check "document node prune setup" false
            | Ok document ->
                match Xml.documentGetRoot document with
                | ValueSome root ->
                    match Xml.nodeAddChild root "Button" -1 with
                    | Ok child ->
                        match Xml.nodeAddChild child "Label" -1 with
                        | Ok grandchild ->
                            let mutable docErrors = 0
                            Error.setCallback (Some (fun _ -> docErrors <- docErrors + 1))
                            Xml.documentDestroy document
                            Error.setCallback None
                            check "document destroy invalidates document and node handles"
                                (not (Xml.documentIsValid document)
                                 && not (Xml.nodeIsValid root)
                                 && not (Xml.nodeIsValid child)
                                 && not (Xml.nodeIsValid grandchild)
                                 && Xml.nodeGetTag root = ""
                                 && Xml.nodeGetTag child = ""
                                 && docErrors = 0)
                        | Error _ -> check "document node prune setup" false
                    | Error _ -> check "document node prune setup" false
                | ValueNone -> check "document node prune setup" false

            // Dock area close panel prunes only when the native panel is gone.
            match Shell.dockAreaCreate (), Widget.create WidgetType.Label with
            | Ok area, Ok panel ->
                Shell.dockAreaAddPanel area panel "panel" DockSide.Left None 0.5f
                let other =
                    match Widget.create WidgetType.Label with
                    | Ok widget -> Some widget
                    | Error _ -> None
                Shell.dockAreaClosePanel area panel
                check "dockAreaClosePanel invalidates a closed panel"
                    (not (Widget.isValid panel) && Widget.isValid area)
                match other with
                | Some widget ->
                    Shell.dockAreaClosePanel area widget
                    check "dockAreaClosePanel leaves a panel it did not close valid"
                        (Widget.isValid widget)
                    widget.Dispose()
                | None -> ()
                area.Dispose()
            | _ -> check "dock panel close setup" false

            // DockAreaFloatPanel keeps Raven's native close callback so closing
            // the floating window returns the panel home before pruning only
            // handles whose native objects are confirmed gone.
            match Shell.dockAreaCreate (), Widget.create WidgetType.Label with
            | Ok area, Ok panel ->
                Shell.dockAreaAddPanel area panel "floating" DockSide.Left None 0.5f
                match Shell.dockAreaFloatPanel area panel 30 30 with
                | Ok floatingWindow ->
                    check "dockAreaFloatPanel returns a valid window"
                        (Window.isValid floatingWindow)
                    let panelWindow = Shell.dockAreaGetPanelWindow area panel
                    check "dockAreaFloatPanel reports the floating window"
                        (match panelWindow with
                         | ValueSome window -> window.Value = floatingWindow.Value
                         | ValueNone -> false)
                    Window.close floatingWindow
                    check "dock float window close returns panel home and prunes window"
                        (not (Window.isValid floatingWindow)
                         && Widget.isValid panel
                         && Widget.isValid area
                         && (Shell.dockAreaGetPanelWindow area panel).IsNone)
                | Error _ -> check "dockAreaFloatPanel setup" false
                if Widget.isValid area then area.Dispose()
            | _ -> check "dock float setup" false

            // Closing the last panel of a floating dock area prunes the panel,
            // the floating area and its window together.
            match Shell.dockAreaCreate (), Widget.create WidgetType.Label with
            | Ok area, Ok panel ->
                Shell.dockAreaAddPanel area panel "floating.close" DockSide.Left None 0.5f
                match Shell.dockAreaFloatPanel area panel 30 30 with
                | Ok floatingWindow ->
                    match Window.getContent floatingWindow with
                    | ValueSome floatingArea ->
                        let activeBefore = Subscription.ActiveCount ()
                        let panelSub = WidgetEvents.onDestroy panel (fun () -> ())
                        let areaSub = WidgetEvents.onDestroy floatingArea (fun () -> ())
                        let windowSub = WindowEvents.onResize floatingWindow (fun _ _ -> ())
                        Shell.dockAreaClosePanel area panel
                        check "dockAreaClosePanel prunes floating panel, area and window"
                            (not (Widget.isValid panel)
                             && not (Widget.isValid floatingArea)
                             && not (Window.isValid floatingWindow)
                             && Widget.isValid area
                             && (Shell.dockAreaGetPanelWindow area panel).IsNone)
                        check "dockAreaClosePanel releases floating subscriptions"
                            ((EventTestHooks.widget panel "destroy").IsNone
                             && (EventTestHooks.widget floatingArea "destroy").IsNone
                             && (EventTestHooks.window floatingWindow "resize").IsNone
                             && Subscription.ActiveCount () = activeBefore)
                        panelSub.Dispose()
                        areaSub.Dispose()
                        windowSub.Dispose()
                    | ValueNone -> check "dock float close panel area setup" false
                | Error _ -> check "dock float close panel setup" false
                if Widget.isValid area then area.Dispose()
            | _ -> check "dock float close panel setup" false

            // Reentrant destroy callback: closing another window and drawing
            // frames from an onDestroy handler under GC pressure must keep the
            // remaining destroy delegates rooted and prune everything.
            match Window.create "reentrant.close.outer" 160 120 WindowFlags.Hidden,
                  Window.create "reentrant.close.inner" 140 100 WindowFlags.Hidden,
                  Widget.create WidgetType.Vbox,
                  Widget.create WidgetType.Label,
                  Widget.create WidgetType.Label,
                  Widget.create WidgetType.Label with
            | Ok outer, Ok inner, Ok box, Ok childA, Ok childB, Ok innerChild ->
                Widget.addChild box childA |> ignore
                Widget.addChild box childB |> ignore
                Window.setContent outer box
                Window.setContent inner innerChild
                let activeBefore = Subscription.ActiveCount ()
                let mutable destroyedA = 0
                let mutable destroyedB = 0
                let mutable destroyedInner = 0
                let subA = WidgetEvents.onDestroy childA (fun () ->
                    destroyedA <- destroyedA + 1
                    Core.drawFrame() |> ignore
                    Window.close inner
                    GC.Collect()
                    GC.WaitForPendingFinalizers())
                let subB = WidgetEvents.onDestroy childB (fun () ->
                    destroyedB <- destroyedB + 1)
                let subInner = WidgetEvents.onDestroy innerChild (fun () ->
                    destroyedInner <- destroyedInner + 1)
                GC.Collect()
                GC.WaitForPendingFinalizers()
                Window.close outer
                check "reentrant destroy callback closes another window safely"
                    (destroyedA = 1 && destroyedB = 1 && destroyedInner = 1
                     && not (Window.isValid outer)
                     && not (Window.isValid inner)
                     && not (Widget.isValid childA)
                     && not (Widget.isValid childB)
                     && not (Widget.isValid innerChild))
                check "reentrant destroy callback releases all subscriptions"
                    ((EventTestHooks.widget childA "destroy").IsNone
                     && (EventTestHooks.widget childB "destroy").IsNone
                     && (EventTestHooks.widget innerChild "destroy").IsNone
                     && Subscription.ActiveCount () = activeBefore)
                subA.Dispose()
                subB.Dispose()
                subInner.Dispose()
            | _ -> check "reentrant destroy callback setup" false

            // DockArea.onClose dispatcher survives dispose/rebind across a
            // native floating-area copy and GC: active handler runs on the
            // float, a rebound handler replaces it, a disposed one never runs.
            match Shell.dockAreaCreate (), Widget.create WidgetType.Label with
            | Ok area, Ok panel ->
                Shell.dockAreaAddPanel area panel "dock.close.active" DockSide.Left None 0.5f
                let mutable calls = 0
                let mutable gotPanel = false
                let sub = DockArea.onClose area (fun target ->
                    calls <- calls + 1
                    gotPanel <- target.Value = panel.Value
                    true)
                GC.Collect()
                GC.WaitForPendingFinalizers()
                match Shell.dockAreaFloatPanel area panel 30 30 with
                | Ok floatingWindow ->
                    match Window.getContent floatingWindow with
                    | ValueSome floatingArea ->
                        Window.show floatingWindow
                        Core.drawFrame() |> ignore
                        GC.Collect()
                        GC.WaitForPendingFinalizers()
                        Testing.testClickAt (WidgetTarget floatingArea) 24.0f 12.0f MouseButton.Middle 1 (enum<Modifier> 0) |> ignore
                        Core.pollEvents()
                        check "DockArea.onClose active handler runs on native float"
                            (calls = 1 && gotPanel
                             && not (Widget.isValid panel)
                             && not (Widget.isValid floatingArea)
                             && not (Window.isValid floatingWindow))
                    | ValueNone -> check "DockArea.onClose active float content" false
                | Error _ -> check "DockArea.onClose active float setup" false
                sub.Dispose()
                if Widget.isValid area then area.Dispose()
            | _ -> check "DockArea.onClose active setup" false

            match Shell.dockAreaCreate (), Widget.create WidgetType.Label with
            | Ok area, Ok panel ->
                Shell.dockAreaAddPanel area panel "dock.close.dispose" DockSide.Left None 0.5f
                let mutable staleCalls = 0
                let sub = DockArea.onClose area (fun _ ->
                    staleCalls <- staleCalls + 1
                    true)
                match Shell.dockAreaFloatPanel area panel 30 30 with
                | Ok floatingWindow ->
                    match Window.getContent floatingWindow with
                    | ValueSome floatingArea ->
                        sub.Dispose()
                        GC.Collect()
                        GC.WaitForPendingFinalizers()
                        Window.show floatingWindow
                        Core.drawFrame() |> ignore
                        Testing.testClickAt (WidgetTarget floatingArea) 24.0f 12.0f MouseButton.Middle 1 (enum<Modifier> 0) |> ignore
                        Core.pollEvents()
                        check "disposed DockArea.onClose is inert on a floating copy"
                            (staleCalls = 0
                             && not (Widget.isValid panel)
                             && not (Widget.isValid floatingArea)
                             && not (Window.isValid floatingWindow))
                    | ValueNone -> check "DockArea.onClose dispose float content" false
                | Error _ -> check "DockArea.onClose dispose float setup" false
                if Widget.isValid area then area.Dispose()
            | _ -> check "DockArea.onClose dispose setup" false

            match Shell.dockAreaCreate (), Widget.create WidgetType.Label with
            | Ok area, Ok panel ->
                Shell.dockAreaAddPanel area panel "dock.close.rebind" DockSide.Left None 0.5f
                let mutable firstCalls = 0
                let mutable secondCalls = 0
                let first = DockArea.onClose area (fun _ ->
                    firstCalls <- firstCalls + 1
                    true)
                match Shell.dockAreaFloatPanel area panel 30 30 with
                | Ok floatingWindow ->
                    match Window.getContent floatingWindow with
                    | ValueSome floatingArea ->
                        let second = DockArea.onClose area (fun _ ->
                            secondCalls <- secondCalls + 1
                            true)
                        first.Dispose()
                        GC.Collect()
                        GC.WaitForPendingFinalizers()
                        Window.show floatingWindow
                        Core.drawFrame() |> ignore
                        Testing.testClickAt (WidgetTarget floatingArea) 24.0f 12.0f MouseButton.Middle 1 (enum<Modifier> 0) |> ignore
                        Core.pollEvents()
                        check "rebound DockArea.onClose replaces the floating copy handler"
                            (firstCalls = 0 && secondCalls = 1
                             && not (Widget.isValid panel)
                             && not (Widget.isValid floatingArea)
                             && not (Window.isValid floatingWindow))
                        second.Dispose()
                    | ValueNone -> check "DockArea.onClose rebind float content" false
                | Error _ -> check "DockArea.onClose rebind float setup" false
                first.Dispose()
                if Widget.isValid area then area.Dispose()
            | _ -> check "DockArea.onClose rebind setup" false

            // dockAreaClosePanel works when passed the floating area itself
            // and prunes the floating area/window destroyed with its last panel.
            match Shell.dockAreaCreate (), Widget.create WidgetType.Label with
            | Ok area, Ok panel ->
                Shell.dockAreaAddPanel area panel "dock.close.floating.arg" DockSide.Left None 0.5f
                match Shell.dockAreaFloatPanel area panel 30 30 with
                | Ok floatingWindow ->
                    match Window.getContent floatingWindow with
                    | ValueSome floatingArea ->
                        let activeBefore = Subscription.ActiveCount ()
                        let panelSub = WidgetEvents.onDestroy panel (fun () -> ())
                        let areaSub = WidgetEvents.onDestroy floatingArea (fun () -> ())
                        let windowSub = WindowEvents.onResize floatingWindow (fun _ _ -> ())
                        Shell.dockAreaClosePanel floatingArea panel
                        check "dockAreaClosePanel floating-area argument prunes float family"
                            (not (Widget.isValid panel)
                             && not (Widget.isValid floatingArea)
                             && not (Window.isValid floatingWindow)
                             && Widget.isValid area
                             && (EventTestHooks.widget panel "destroy").IsNone
                             && (EventTestHooks.widget floatingArea "destroy").IsNone
                             && (EventTestHooks.window floatingWindow "resize").IsNone
                             && Subscription.ActiveCount () = activeBefore)
                        panelSub.Dispose()
                        areaSub.Dispose()
                        windowSub.Dispose()
                    | ValueNone -> check "dock close floating arg content" false
                | Error _ -> check "dock close floating arg setup" false
                if Widget.isValid area then area.Dispose()
            | _ -> check "dock close floating arg outer setup" false

            // A DockArea.onClose handler that docks its panel home destroys
            // the now-empty floating window; the pre-handler snapshot still
            // prunes it while keeping the panel home valid.
            match Shell.dockAreaCreate (), Widget.create WidgetType.Label with
            | Ok area, Ok panel ->
                Shell.dockAreaAddPanel area panel "dock.close.mutate" DockSide.Left None 0.5f
                let mutable handlerCalls = 0
                let sub = DockArea.onClose area (fun target ->
                    handlerCalls <- handlerCalls + 1
                    Shell.dockAreaDockPanel area target
                    true)
                match Shell.dockAreaFloatPanel area panel 30 30 with
                | Ok floatingWindow ->
                    match Window.getContent floatingWindow with
                    | ValueSome floatingArea ->
                        let areaSub = WidgetEvents.onDestroy floatingArea (fun () -> ())
                        let windowSub = WindowEvents.onResize floatingWindow (fun _ _ -> ())
                        Window.show floatingWindow
                        Core.drawFrame() |> ignore
                        Testing.testClickAt (WidgetTarget floatingArea) 24.0f 12.0f MouseButton.Middle 1 (enum<Modifier> 0) |> ignore
                        Core.pollEvents()
                        check "DockArea.onClose docking home prunes emptied float"
                            (handlerCalls = 1
                             && Widget.isValid panel
                             && Widget.isValid area
                             && not (Widget.isValid floatingArea)
                             && not (Window.isValid floatingWindow)
                             && (Shell.dockAreaGetPanelWindow area panel).IsNone
                             && (EventTestHooks.widget floatingArea "destroy").IsNone
                             && (EventTestHooks.window floatingWindow "resize").IsNone)
                        areaSub.Dispose()
                        windowSub.Dispose()
                    | ValueNone -> check "dock close mutate content" false
                | Error _ -> check "dock close mutate setup" false
                sub.Dispose()
                if Widget.isValid area then area.Dispose()
            | _ -> check "dock close mutate outer setup" false

            // Handler that raw-destroys the panel before returning: the
            // snapshot queues a managed-live/native-gone handle for pruning.
            match Shell.dockAreaCreate (), Widget.create WidgetType.Label with
            | Ok area, Ok panel ->
                Shell.dockAreaAddPanel area panel "dock.close.raw" DockSide.Left None 0.5f
                let sub = DockArea.onClose area (fun target ->
                    Raven.Raw.Rwidget_destroy target.Value
                    true)
                match Shell.dockAreaFloatPanel area panel 30 30 with
                | Ok floatingWindow ->
                    match Window.getContent floatingWindow with
                    | ValueSome floatingArea ->
                        let panelSub = WidgetEvents.onDestroy panel (fun () -> ())
                        let areaSub = WidgetEvents.onDestroy floatingArea (fun () -> ())
                        let windowSub = WindowEvents.onResize floatingWindow (fun _ _ -> ())
                        Window.show floatingWindow
                        Core.drawFrame() |> ignore
                        Testing.testClickAt (WidgetTarget floatingArea) 24.0f 12.0f MouseButton.Middle 1 (enum<Modifier> 0) |> ignore
                        Core.pollEvents()
                        check "DockArea.onClose handler raw-destroying panel prunes stale handle"
                            (not (Widget.isValid panel)
                             && not (Widget.isValid floatingArea)
                             && not (Window.isValid floatingWindow)
                             && (EventTestHooks.widget panel "destroy").IsNone
                             && (EventTestHooks.widget floatingArea "destroy").IsNone
                             && (EventTestHooks.window floatingWindow "resize").IsNone)
                        panelSub.Dispose()
                        areaSub.Dispose()
                        windowSub.Dispose()
                    | ValueNone -> check "dock close raw content" false
                | Error _ -> check "dock close raw setup" false
                sub.Dispose()
                if Widget.isValid area then area.Dispose()
            | _ -> check "dock close raw outer setup" false

            // DockArea.onClose mutating the dock tree and then refusing or
            // raising still queues the merged footprint of the handler.
            for mode in [ 1; 2 ] do
                match Shell.dockAreaCreate (), Widget.create WidgetType.Label with
                | Ok area, Ok panel ->
                    Shell.dockAreaAddPanel area panel
                        ("dock.close.mutate." + string mode) DockSide.Left None 0.5f
                    let mutable handlerCalls = 0
                    let sub =
                        DockArea.onClose area (fun target ->
                            handlerCalls <- handlerCalls + 1
                            Shell.dockAreaDockPanel area target
                            if mode = 1 then false
                            else failwith "dock close mutate throw")
                    let activeBefore = Subscription.ActiveCount ()
                    match Shell.dockAreaFloatPanel area panel 30 30 with
                    | Ok floatingWindow ->
                        match Window.getContent floatingWindow with
                        | ValueSome floatingArea ->
                            let areaSub = WidgetEvents.onDestroy floatingArea (fun () -> ())
                            let windowSub = WindowEvents.onResize floatingWindow (fun _ _ -> ())
                            Window.show floatingWindow
                            Core.drawFrame() |> ignore
                            Testing.testClickAt (WidgetTarget floatingArea) 24.0f 12.0f
                                MouseButton.Middle 1 (enum<Modifier> 0) |> ignore
                            Core.pollEvents()
                            check ("DockArea.onClose mutating mode " + string mode + " prunes emptied float")
                                (handlerCalls = 1
                                 && Widget.isValid panel
                                 && Widget.isValid area
                                 && Runtime.isHandleDestroyed floatingArea.Packed
                                 && Runtime.isHandleDestroyed floatingWindow.Packed
                                 && not (Widget.isValid floatingArea)
                                 && not (Window.isValid floatingWindow)
                                 && (Shell.dockAreaGetPanelWindow area panel).IsNone
                                 && (EventTestHooks.widget floatingArea "destroy").IsNone
                                 && (EventTestHooks.window floatingWindow "resize").IsNone
                                 && Subscription.ActiveCount () = activeBefore)
                            areaSub.Dispose()
                            windowSub.Dispose()
                        | ValueNone ->
                            check ("dock close mutate mode " + string mode + " content") false
                    | Error _ ->
                        check ("dock close mutate mode " + string mode + " setup") false
                    sub.Dispose()
                    if Widget.isValid area then area.Dispose()
                | _ ->
                    check ("dock close mutate mode " + string mode + " outer setup") false

            // Direct typed dock/move operations bring a floating panel home
            // and prune an emptied floating window/area outside onClose.
            for mode in [ 1; 2 ] do
                match Shell.dockAreaCreate (), Widget.create WidgetType.Label with
                | Ok area, Ok panel ->
                    Shell.dockAreaAddPanel area panel
                        ("dock.direct." + string mode) DockSide.Left None 0.5f
                    match Shell.dockAreaFloatPanel area panel 30 30 with
                    | Ok floatingWindow ->
                        match Window.getContent floatingWindow with
                        | ValueSome floatingArea ->
                            let activeBefore = Subscription.ActiveCount ()
                            let panelSub = WidgetEvents.onDestroy panel (fun () -> ())
                            let areaSub = WidgetEvents.onDestroy floatingArea (fun () -> ())
                            let windowSub = WindowEvents.onResize floatingWindow (fun _ _ -> ())
                            if mode = 1 then
                                Shell.dockAreaDockPanel area panel
                            else
                                Shell.dockAreaMovePanel area panel DockSide.Left None 0.5f
                            Core.pollEvents()
                            check ("direct dock mode " + string mode + " prunes emptied float")
                                (Widget.isValid panel
                                 && Widget.isValid area
                                 && Runtime.isHandleDestroyed floatingArea.Packed
                                 && Runtime.isHandleDestroyed floatingWindow.Packed
                                 && not (Widget.isValid floatingArea)
                                 && not (Window.isValid floatingWindow)
                                 && (Shell.dockAreaGetPanelWindow area panel).IsNone
                                 && (EventTestHooks.widget floatingArea "destroy").IsNone
                                 && (EventTestHooks.window floatingWindow "resize").IsNone
                                 && (EventTestHooks.widget panel "destroy").IsSome
                                 && Subscription.ActiveCount () = activeBefore + 1)
                            panelSub.Dispose()
                            areaSub.Dispose()
                            windowSub.Dispose()
                        | ValueNone ->
                            check ("direct dock mode " + string mode + " content") false
                    | Error _ ->
                        check ("direct dock mode " + string mode + " setup") false
                    if Widget.isValid area then area.Dispose()
                | _ ->
                    check ("direct dock mode " + string mode + " outer setup") false

            // Closing a floating window with several panels returns all of
            // them home and prunes only the floating area/window handles.
            match Shell.dockAreaCreate (), Widget.create WidgetType.Label,
                  Widget.create WidgetType.Label with
            | Ok area, Ok panelA, Ok panelB ->
                Shell.dockAreaAddPanel area panelA "dock.multi.a" DockSide.Left None 0.5f
                match Shell.dockAreaFloatPanel area panelA 30 30 with
                | Ok floatingWindow ->
                    match Window.getContent floatingWindow with
                    | ValueSome floatingArea ->
                        Shell.dockAreaAddPanel floatingArea panelB "dock.multi.b"
                            DockSide.Tab (Some panelA) 0.0f
                        let activeBefore = Subscription.ActiveCount ()
                        let areaSub = WidgetEvents.onDestroy floatingArea (fun () -> ())
                        let windowSub = WindowEvents.onResize floatingWindow (fun _ _ -> ())
                        let panelBSub = WidgetEvents.onDestroy panelB (fun () -> ())
                        Window.close floatingWindow
                        check "multi-panel floating window close returns all panels home"
                            (Widget.isValid area
                             && Widget.isValid panelA
                             && Widget.isValid panelB
                             && Runtime.isHandleDestroyed floatingArea.Packed
                             && Runtime.isHandleDestroyed floatingWindow.Packed
                             && not (Widget.isValid floatingArea)
                             && not (Window.isValid floatingWindow)
                             && (Shell.dockAreaGetPanelWindow area panelA).IsNone
                             && (Shell.dockAreaGetPanelWindow area panelB).IsNone
                             && (EventTestHooks.widget floatingArea "destroy").IsNone
                             && (EventTestHooks.window floatingWindow "resize").IsNone
                             && (EventTestHooks.widget panelB "destroy").IsSome
                             && Subscription.ActiveCount () = activeBefore + 1)
                        areaSub.Dispose()
                        windowSub.Dispose()
                        panelBSub.Dispose()
                    | ValueNone -> check "multi-panel float content" false
                | Error _ -> check "multi-panel float setup" false
                if Widget.isValid area then area.Dispose()
            | _ -> check "multi-panel float outer setup" false

            // In-window local floats stay in the home tree and are not tracked
            // as external floats (so the home window is not over-collected).
            match Window.create "dock.local.float" 300 200 WindowFlags.Hidden,
                  Shell.dockAreaCreate (), Widget.create WidgetType.Label with
            | Ok homeWindow, Ok area, Ok panel ->
                Window.setContent homeWindow area
                Shell.dockAreaAddPanel area panel "dock.local.panel" DockSide.Left None 0.5f
                Shell.dockAreaSetFloatMode area DockFloatMode.InWindow
                let keysBefore, entriesBefore = DestroyImpl.floatingDockStateCounts ()
                match Shell.dockAreaFloatPanel area panel 30 30 with
                | Ok localWindow ->
                    let keysAfter, entriesAfter = DestroyImpl.floatingDockStateCounts ()
                    check "in-window local float stays in the home tree"
                        (localWindow.Value = homeWindow.Value
                         && keysAfter = keysBefore
                         && entriesAfter = entriesBefore)
                    let mutable homeNotifications = 0
                    Runtime.addHandleDestroyListener (fun packed ->
                        if packed = homeWindow.Packed then
                            homeNotifications <- homeNotifications + 1)
                    Window.destroy homeWindow
                    check "destroying home window prunes a local float once"
                        (not (Window.isValid homeWindow)
                         && not (Widget.isValid area)
                         && not (Widget.isValid panel)
                         && homeNotifications = 1)
                | Error _ ->
                    check "in-window local float setup" false
                    Window.destroy homeWindow
            | _ -> check "in-window local float outer setup" false

            // Calling floatPanel with the floating area reuses the home-keyed
            // family entry instead of registering a duplicate float key.
            match Shell.dockAreaCreate (), Widget.create WidgetType.Label with
            | Ok area, Ok panel ->
                Shell.dockAreaAddPanel area panel "dock.float.area.arg" DockSide.Left None 0.5f
                let keysBefore, entriesBefore = DestroyImpl.floatingDockStateCounts ()
                match Shell.dockAreaFloatPanel area panel 30 30 with
                | Ok floatingWindow ->
                    match Window.getContent floatingWindow with
                    | ValueSome floatingArea ->
                        let keysAfter, entriesAfter = DestroyImpl.floatingDockStateCounts ()
                        match Shell.dockAreaFloatPanel floatingArea panel 40 40 with
                        | Ok sameWindow ->
                            let keysAgain, entriesAgain = DestroyImpl.floatingDockStateCounts ()
                            check "floatPanel with floating area keeps one home family entry"
                                (sameWindow.Value = floatingWindow.Value
                                 && keysAfter = keysBefore + 1
                                 && entriesAfter = entriesBefore + 1
                                 && keysAgain = keysAfter
                                 && entriesAgain = entriesAfter)
                            Window.close sameWindow
                            let keysClosed, entriesClosed =
                                DestroyImpl.floatingDockStateCounts ()
                            check "floating area argument close prunes the float family"
                                (Widget.isValid panel
                                 && Widget.isValid area
                                 && not (Window.isValid sameWindow)
                                 && Runtime.isHandleDestroyed floatingArea.Packed
                                 && keysClosed = keysBefore
                                 && entriesClosed = entriesBefore)
                        | Error _ -> check "floatPanel floating area arg setup" false
                    | ValueNone -> check "floatPanel floating area arg content" false
                | Error _ -> check "floatPanel floating area arg outer setup" false
                if Widget.isValid area then area.Dispose()
            | _ -> check "floatPanel floating area arg outermost setup" false

            // Closing the home window destroys registered floating dock
            // windows/areas/panels with it and prunes their handles/tokens.
            match Window.create "dock.home.close" 300 200 WindowFlags.Hidden,
                  Shell.dockAreaCreate (), Widget.create WidgetType.Label with
            | Ok homeWindow, Ok area, Ok panel ->
                Window.setContent homeWindow area
                Shell.dockAreaAddPanel area panel "dock.home.float" DockSide.Left None 0.5f
                match Shell.dockAreaFloatPanel area panel 30 30 with
                | Ok floatingWindow ->
                    match Window.getContent floatingWindow with
                    | ValueSome floatingArea ->
                        let activeBefore = Subscription.ActiveCount ()
                        let homeSub = WidgetEvents.onDestroy area (fun () -> ())
                        let panelSub = WidgetEvents.onDestroy panel (fun () -> ())
                        let areaSub = WidgetEvents.onDestroy floatingArea (fun () -> ())
                        let windowSub = WindowEvents.onResize floatingWindow (fun _ _ -> ())
                        Window.close homeWindow
                        check "home window close prunes its floating dock family"
                            (not (Window.isValid homeWindow)
                             && not (Widget.isValid area)
                             && not (Widget.isValid panel)
                             && not (Widget.isValid floatingArea)
                             && not (Window.isValid floatingWindow)
                             && (EventTestHooks.widget area "destroy").IsNone
                             && (EventTestHooks.widget panel "destroy").IsNone
                             && (EventTestHooks.widget floatingArea "destroy").IsNone
                             && (EventTestHooks.window floatingWindow "resize").IsNone
                             && Subscription.ActiveCount () = activeBefore)
                        homeSub.Dispose()
                        panelSub.Dispose()
                        areaSub.Dispose()
                        windowSub.Dispose()
                    | ValueNone -> check "dock home close content" false
                | Error _ -> check "dock home close float setup" false
                if Widget.isValid area then area.Dispose()
            | _ -> check "dock home close setup" false

            // Raw close/destroy before the next safe point: typed close,
            // destroy, dispose and resource destroy skip dead native ids and
            // record no Raven errors.
            let mutable staleNativeErrors = 0
            Error.setCallback (Some (fun _ -> staleNativeErrors <- staleNativeErrors + 1))
            (match Window.create "raw.close.typed.close" 120 90 WindowFlags.Hidden,
                   Widget.create WidgetType.Label with
             | Ok window, Ok child ->
                 Window.setContent window child
                 let activeBefore = Subscription.ActiveCount ()
                 let windowSub = WindowEvents.onResize window (fun _ _ -> ())
                 let childSub = Label.onLink child (fun _ -> ())
                 Raven.Raw.Rwindow_close window.Value
                 Window.close window
                 Core.pollEvents()
                 check "typed Window.close after raw close skips dead native calls"
                     (staleNativeErrors = 0
                      && Runtime.isHandleDestroyed window.Packed
                      && Runtime.isHandleDestroyed child.Packed
                      && (EventTestHooks.window window "resize").IsNone
                      && (EventTestHooks.widget child "link").IsNone
                      && Subscription.ActiveCount () = activeBefore)
                 windowSub.Dispose()
                 childSub.Dispose()
             | _ -> check "typed Window.close after raw close setup" false)
            (match Window.create "raw.close.typed.destroy" 120 90 WindowFlags.Hidden,
                   Widget.create WidgetType.Label with
             | Ok window, Ok child ->
                 Window.setContent window child
                 let activeBefore = Subscription.ActiveCount ()
                 let windowSub = WindowEvents.onResize window (fun _ _ -> ())
                 let childSub = Label.onLink child (fun _ -> ())
                 Raven.Raw.Rwindow_close window.Value
                 Window.destroy window
                 Core.pollEvents()
                 check "typed Window.destroy after raw close skips dead native calls"
                     (staleNativeErrors = 0
                      && Runtime.isHandleDestroyed window.Packed
                      && Runtime.isHandleDestroyed child.Packed
                      && (EventTestHooks.window window "resize").IsNone
                      && (EventTestHooks.widget child "link").IsNone
                      && Subscription.ActiveCount () = activeBefore)
                 windowSub.Dispose()
                 childSub.Dispose()
             | _ -> check "typed Window.destroy after raw close setup" false)
            (match Window.create "raw.close.child.dispose" 120 90 WindowFlags.Hidden,
                   Widget.create WidgetType.Label with
             | Ok window, Ok child ->
                 Window.setContent window child
                 let activeBefore = Subscription.ActiveCount ()
                 let windowSub = WindowEvents.onResize window (fun _ _ -> ())
                 let childSub = Label.onLink child (fun _ -> ())
                 Raven.Raw.Rwindow_close window.Value
                 child.Dispose()
                 Core.pollEvents()
                 check "typed child Dispose after raw close skips dead native calls"
                     (staleNativeErrors = 0
                      && Runtime.isHandleDestroyed window.Packed
                      && Runtime.isHandleDestroyed child.Packed
                      && (EventTestHooks.window window "resize").IsNone
                      && (EventTestHooks.widget child "link").IsNone
                      && Subscription.ActiveCount () = activeBefore)
                 windowSub.Dispose()
                 childSub.Dispose()
             | _ -> check "typed child Dispose after raw close setup" false)
            (match Resources.textureCreateFromPixels
                       { Data = [| 1uy; 2uy; 3uy; 255uy |]; Width = 1; Height = 1 } with
             | Ok texture ->
                 Raven.Raw.Rtexture_destroy texture.Value
                 Resources.textureDestroy texture
                 check "typed resource destroy after raw destroy skips dead native calls"
                     (staleNativeErrors = 0
                      && Runtime.isHandleDestroyed texture.Packed)
             | Error _ -> check "typed resource destroy after raw destroy setup" false)
            Error.setCallback None
            if staleNativeErrors <> 0 then Error.getLast () |> ignore

            // Off-thread raw callbacks wrapped with Runtime.protect must not
            // gate UI deferred pruning or race the UI-thread dispatch depth.
            match Window.create "close.worker.protect" 120 90 WindowFlags.Hidden,
                  Widget.create WidgetType.Label with
            | Ok window, Ok child ->
                Window.setContent window child
                let activeBefore = Subscription.ActiveCount ()
                let windowSub = WindowEvents.onResize window (fun _ _ -> ())
                let childSub = Label.onLink child (fun _ -> ())
                use entered = new ManualResetEventSlim(false)
                use release = new ManualResetEventSlim(false)
                let mutable workerError : exn option = None
                let worker =
                    Thread(ThreadStart(fun () ->
                        try
                            Runtime.protect "worker.protect" (fun () ->
                                entered.Set()
                                release.Wait(3000) |> ignore)
                        with error -> workerError <- Some error))
                worker.IsBackground <- true
                worker.Start()
                let enteredOk = entered.Wait 3000
                Raven.Raw.Rwindow_close window.Value
                Core.pollEvents()
                let prunedWhileWorkerActive =
                    Runtime.isHandleDestroyed window.Packed
                    && Runtime.isHandleDestroyed child.Packed
                    && (EventTestHooks.window window "resize").IsNone
                    && (EventTestHooks.widget child "link").IsNone
                    && Subscription.ActiveCount () = activeBefore
                release.Set()
                worker.Join()
                check "off-thread protect does not gate UI close pruning"
                    (enteredOk && isNoExn workerError && prunedWhileWorkerActive)
                windowSub.Dispose()
                childSub.Dispose()
            | _ -> check "off-thread protect close setup" false

            let mutable protectRaceFailures = 0
            let mutable protectWorkerErrors = 0
            let protectWorkerGate = obj ()
            let protectStop = new ManualResetEventSlim(false)
            let protectWorkers =
                [ for _ in 1..2 ->
                    let thread =
                        Thread(ThreadStart(fun () ->
                            try
                                while not protectStop.IsSet do
                                    Runtime.protect "worker.protect.stress" (fun () ->
                                        Thread.SpinWait 50)
                            with _ ->
                                lock protectWorkerGate (fun () ->
                                    protectWorkerErrors <- protectWorkerErrors + 1)))
                    thread.IsBackground <- true
                    thread.Start()
                    thread ]
            try
                for index in 1..16 do
                    match Window.create ("close.race." + string index) 120 90 WindowFlags.Hidden,
                          Widget.create WidgetType.Label with
                    | Ok window, Ok child ->
                        Window.setContent window child
                        let windowSub = WindowEvents.onResize window (fun _ _ -> ())
                        let childSub = Label.onLink child (fun _ -> ())
                        Raven.Raw.Rwindow_close window.Value
                        Core.drawFrame() |> ignore
                        if not (Runtime.isHandleDestroyed window.Packed)
                           || not (Runtime.isHandleDestroyed child.Packed)
                           || (EventTestHooks.window window "resize").IsSome
                           || (EventTestHooks.widget child "link").IsSome then
                            protectRaceFailures <- protectRaceFailures + 1
                        windowSub.Dispose()
                        childSub.Dispose()
                    | _ -> protectRaceFailures <- protectRaceFailures + 1
            finally
                protectStop.Set()
                for worker in protectWorkers do worker.Join()
            check "concurrent off-thread protect does not lose UI pruning"
                (protectRaceFailures = 0 && protectWorkerErrors = 0)

            // pollEvents and waitEvents flush deferred close pruning even
            // after a raw Rwindow_close without a frame.
            match Window.create "close.poll" 120 90 WindowFlags.Hidden, Widget.create WidgetType.Label with
            | Ok window, Ok child ->
                Window.setContent window child
                let activeBefore = Subscription.ActiveCount ()
                let windowSub = WindowEvents.onResize window (fun _ _ -> ())
                let childSub = Label.onLink child (fun _ -> ())
                Raven.Raw.Rwindow_close window.Value
                Core.pollEvents()
                check "pollEvents flushes deferred raw-close pruning"
                    (not (Window.isValid window) && not (Widget.isValid child)
                     && (EventTestHooks.window window "resize").IsNone
                     && (EventTestHooks.widget child "link").IsNone
                     && Subscription.ActiveCount () = activeBefore)
                windowSub.Dispose()
                childSub.Dispose()
            | _ -> check "pollEvents close setup" false

            match Window.create "close.wait" 120 90 WindowFlags.Hidden, Widget.create WidgetType.Label with
            | Ok window, Ok child ->
                Window.setContent window child
                let activeBefore = Subscription.ActiveCount ()
                let windowSub = WindowEvents.onResize window (fun _ _ -> ())
                let childSub = Label.onLink child (fun _ -> ())
                Raven.Raw.Rwindow_close window.Value
                Core.waitEvents 0.0
                check "waitEvents flushes deferred raw-close pruning"
                    (not (Window.isValid window) && not (Widget.isValid child)
                     && (EventTestHooks.window window "resize").IsNone
                     && (EventTestHooks.widget child "link").IsNone
                     && Subscription.ActiveCount () = activeBefore)
                windowSub.Dispose()
                childSub.Dispose()
            | _ -> check "waitEvents close setup" false

            match Window.create "close.inject" 120 90 WindowFlags.Hidden, Widget.create WidgetType.Label with
            | Ok window, Ok child ->
                Window.setContent window child
                let activeBefore = Subscription.ActiveCount ()
                let windowSub = WindowEvents.onResize window (fun _ _ -> ())
                let childSub = Label.onLink child (fun _ -> ())
                Raven.Raw.Rwindow_close window.Value
                // The null backend has no host platform, so Rhost_inject_close
                // is refused and this only verifies the wrapper's finally flush
                // of deferred close pruning, not real injected-close delivery.
                Host.injectClose window
                Error.getLast () |> ignore
                check "Host.injectClose wrapper flushes deferred close pruning"
                    (not (Window.isValid window) && not (Widget.isValid child)
                     && (EventTestHooks.window window "resize").IsNone
                     && (EventTestHooks.widget child "link").IsNone
                     && Subscription.ActiveCount () = activeBefore)
                windowSub.Dispose()
                childSub.Dispose()
            | _ -> check "injectClose close setup" false

            // Raw close of a typed floating dock window still returns its
            // panel home and flushes managed pruning through pollEvents.
            match Shell.dockAreaCreate (), Widget.create WidgetType.Label with
            | Ok area, Ok panel ->
                Shell.dockAreaAddPanel area panel "dock.float.raw.close" DockSide.Left None 0.5f
                match Shell.dockAreaFloatPanel area panel 30 30 with
                | Ok floatingWindow ->
                    match Window.getContent floatingWindow with
                    | ValueSome floatingArea ->
                        let activeBefore = Subscription.ActiveCount ()
                        let areaSub = WidgetEvents.onDestroy floatingArea (fun () -> ())
                        let windowSub = WindowEvents.onResize floatingWindow (fun _ _ -> ())
                        let panelSub = WidgetEvents.onDestroy panel (fun () -> ())
                        Raven.Raw.Rwindow_close floatingWindow.Value
                        Core.pollEvents()
                        check "raw close of floating dock window returns panel and prunes float"
                            (not (Window.isValid floatingWindow)
                             && not (Widget.isValid floatingArea)
                             && Widget.isValid panel
                             && Widget.isValid area
                             && (Shell.dockAreaGetPanelWindow area panel).IsNone
                             && (EventTestHooks.widget floatingArea "destroy").IsNone
                             && (EventTestHooks.window floatingWindow "resize").IsNone
                             && (EventTestHooks.widget panel "destroy").IsSome
                             && Subscription.ActiveCount () = activeBefore + 1)
                        panelSub.Dispose()
                        areaSub.Dispose()
                        windowSub.Dispose()
                    | ValueNone -> check "dock raw close content" false
                | Error _ -> check "dock raw close setup" false
                if Widget.isValid area then area.Dispose()
            | _ -> check "dock raw close outer setup" false

            // DestroyImpl state is reset on init and successful shutdown.
            match Window.create "state.owner" 120 90 WindowFlags.Hidden,
                  Window.create "state.owned" 100 80 WindowFlags.Hidden with
            | Ok owner, Ok owned ->
                Window.setOwner owned (Some owner) |> ignore
                let mutable windowSub = WindowEvents.onResize owner (fun _ _ -> ())
                let ownerCount, closeCount = DestroyImpl.stateCounts ()
                check "DestroyImpl tracks owners and close hooks"
                    (ownerCount > 0 && closeCount > 0)
                windowSub.Dispose()
                Window.destroy owned
                Window.destroy owner
            | _ -> check "DestroyImpl state setup" false

            // Action guards: fire/fireFrom/setBuiltins require the UI thread;
            // stale fireFrom is inert first.
            let fireError = runWorker (fun () -> Action.fire "guard.fire")
            check "off-thread Action.fire raises InvalidOperationException"
                (isInvalidOp fireError)
            let builtinsError = runWorker (fun () -> Action.setBuiltins true)
            check "off-thread Action.setBuiltins raises InvalidOperationException"
                (isInvalidOp builtinsError)
            match Widget.create WidgetType.Label with
            | Error _ -> check "Action.fireFrom guard setup" false
            | Ok label ->
                let liveFireFromError = runWorker (fun () -> Action.fireFrom label "guard.fireFrom")
                check "off-thread Action.fireFrom live sender raises"
                    (isInvalidOp liveFireFromError)
                label.Dispose()
                let staleFireFromError = runWorker (fun () -> Action.fireFrom label "guard.fireFrom")
                check "off-thread Action.fireFrom stale sender is inert"
                    (isNoExn staleFireFromError)

            // Queued Action.unbind captured the old token and must not remove
            // a binding installed before the UI frame runs it.
            let mutable oldRaceFires = 0
            let mutable newRaceFires = 0
            let oldRaceSub =
                match Action.bind "phase.rebind.race" (fun _ _ -> oldRaceFires <- oldRaceFires + 1) with
                | Ok sub -> Some sub
                | Error _ -> check "queued unbind race setup" false; None
            use unbindEntered = new System.Threading.ManualResetEventSlim(false)
            use unbindRelease = new System.Threading.ManualResetEventSlim(false)
            let mutable unbindWorkerError : exn option = None
            let unbindWorker =
                System.Threading.Thread(System.Threading.ThreadStart(fun () ->
                    try Action.unbind "phase.rebind.race"
                    with error -> unbindWorkerError <- Some error))
            UiDispatcher.testBeforePost <- fun () ->
                unbindEntered.Set()
                unbindRelease.Wait 3000 |> ignore
            let mutable newRaceSub : IDisposable option = None
            try
                unbindWorker.Start()
                check "queued unbind race reached post boundary"
                    (unbindEntered.Wait 3000)
                match Action.bind "phase.rebind.race" (fun _ _ -> newRaceFires <- newRaceFires + 1) with
                | Ok sub -> newRaceSub <- Some sub
                | Error _ -> check "queued unbind race rebind setup" false
                unbindRelease.Set()
                unbindWorker.Join()
            finally
                UiDispatcher.testBeforePost <- ignore
                unbindRelease.Set()
            check "queued unbind race worker returned cleanly" (isNoExn unbindWorkerError)
            Core.drawFrame () |> ignore
            Action.fire "phase.rebind.race"
            check "queued old-session unbind does not remove a newer binding"
                (newRaceFires = 1 && oldRaceFires = 0)
            match newRaceSub, oldRaceSub with
            | Some current, Some old ->
                current.Dispose()
                old.Dispose()
            | _ -> ()

            // Invalid parameterized signature preserves the existing binding.
            let mutable preservedFires = 0
            match Action.bind "phase.invalid.signature" (fun _ _ -> preservedFires <- preservedFires + 1) with
            | Ok preservedSub ->
                let bad = Action.bindWithParameters "phase.invalid.signature" "(value: number" (fun _ -> ())
                check "invalid action signature returns Error"
                    (match bad with Error _ -> true | Ok _ -> false)
                Action.fire "phase.invalid.signature"
                check "invalid action signature keeps the earlier binding"
                    (preservedFires = 1)
                preservedSub.Dispose()
            | Error _ -> check "invalid action signature setup" false

            // Missing event arguments are reported by Raven's signature check
            // and do not corrupt the parameterized binding.
            withMountedWidget WidgetType.Slider "phase.missing.args.slider" (fun slider ->
                Controls.sliderSetValue slider 0.5f
                let mutable got = -1.0
                let mutable signatureErrors = []
                Error.setCallback (Some (fun error -> signatureErrors <- Error.toString error :: signatureErrors))
                match Action.bindNumber "phase.missing.args" (fun value -> got <- value) with
                | Ok sub ->
                    Action.fire "phase.missing.args"
                    check "missing action arguments do not call the handler"
                        (got = -1.0 && not signatureErrors.IsEmpty)
                    Action.fireFrom slider "phase.missing.args"
                    check "parameterized binding still works after missing args"
                        (got = 0.5)
                    sub.Dispose()
                | Error _ -> check "missing action args setup" false
                Error.setCallback None
                Error.getLast () |> ignore)

            // Cancelling a posted task after its callback already ran and
            // removed it from posted must not retain a cancelled marker.
            let mutable completedPostRan = false
            let completedId =
                let mutable id = None
                let err = runWorker (fun () ->
                    match UiDispatcher.post (fun () -> true) (fun () -> completedPostRan <- true) with
                    | Some value -> id <- Some value
                    | None -> ())
                check "cancel regression post setup" (isNoExn err && id.IsSome)
                id.Value
            check "posted task is initially queued" (UiDispatcher.count () = 1)
            Core.drawFrame () |> ignore
            check "posted task ran before stale cancel"
                (completedPostRan && UiDispatcher.count () = 0)
            UiDispatcher.cancel completedId
            check "stale cancel of completed task retains no cancelled marker"
                (UiDispatcher.cancelledCount () = 0 && UiDispatcher.count () = 0)

            // Cancelling a still-queued task keeps it rooted until its callback
            // runs, suppresses the work and clears both maps.
            let mutable cancelWorkRan = false
            let cancelledId =
                let mutable id = None
                let err = runWorker (fun () ->
                    match UiDispatcher.post (fun () -> true) (fun () -> cancelWorkRan <- true) with
                    | Some value -> id <- Some value
                    | None -> ())
                check "cancel pending post setup" (isNoExn err && id.IsSome)
                id.Value
            UiDispatcher.cancel cancelledId
            check "cancel keeps queued task rooted until callback runs"
                (UiDispatcher.count () = 1 && UiDispatcher.cancelledCount () = 1)
            Core.drawFrame () |> ignore
            check "cancelled task does not run and clears markers"
                (not cancelWorkRan
                 && UiDispatcher.count () = 0
                 && UiDispatcher.cancelledCount () = 0)

            // Manual shutdown-refusal simulation: old queued tasks stay rooted
            // and no-op, abort restores posting with a new serial, and the next
            // successful shutdown clears posted without running the old task.
            let mutable oldQueuedRan = false
            let mutable oldQueueAccepted = false
            let queueOldError = runWorker (fun () ->
                match UiDispatcher.post (fun () -> true) (fun () -> oldQueuedRan <- true) with
                | Some _ -> oldQueueAccepted <- true
                | None -> ())
            check "queued shutdown task is accepted before beginShutdown"
                (isNoExn queueOldError && oldQueueAccepted && UiDispatcher.count () = 1)
            check "beginShutdown reports a live session" (Runtime.beginShutdown ())
            check "beginShutdown blocks UI-thread posts"
                ((UiDispatcher.post (fun () -> true) (fun () -> oldQueuedRan <- true)).IsNone)
            Core.drawFrame () |> ignore
            check "old queued task is a no-op during shutdown"
                (not oldQueuedRan && UiDispatcher.count () = 1)
            Runtime.abortShutdown ()
            let mutable newQueueRan = false
            let mutable newQueueAccepted = false
            let queueNewError = runWorker (fun () ->
                match UiDispatcher.post (fun () -> true) (fun () -> newQueueRan <- true) with
                | Some _ -> newQueueAccepted <- true
                | None -> ())
            check "abortShutdown accepts new posts with the new serial"
                (isNoExn queueNewError && newQueueAccepted)
            Core.drawFrame () |> ignore
            check "new post runs after refused shutdown"
                (newQueueRan && not oldQueuedRan && UiDispatcher.count () = 1)
            check "UI-thread post is accepted after abort"
                (let ran = ref false
                 match UiDispatcher.post (fun () -> true) (fun () -> ran.Value <- true) with
                 | Some 0L -> ran.Value
                 | _ -> false)

            // The next real Rshutdown drains queued native tasks without running
            // the old-serial work, then clears posted after success.
            let mutable shutdownWorkRan = false
            let mutable shutdownQueueAccepted = false
            let shutdownQueueError = runWorker (fun () ->
                match UiDispatcher.post (fun () -> true) (fun () -> shutdownWorkRan <- true) with
                | Some _ -> shutdownQueueAccepted <- true
                | None -> ())
            check "shutdown queued task accepted"
                (isNoExn shutdownQueueError && shutdownQueueAccepted)
            Core.shutdown ()
            check "queued task does not run during real Rshutdown"
                (not shutdownWorkRan && not oldQueuedRan)
            check "posted UI tasks are cleared after successful shutdown"
                (UiDispatcher.count () = 0)
            check "DestroyImpl state is reset on shutdown"
                (DestroyImpl.stateCounts () = (0, 0))
            check "shutdown after race tests leaves Raven stopped"
                (not (Core.isInitialized()))

            // Stack-backed UTF-8/byte helpers and resolver diagnostics.
            let shortUtf8 =
                Runtime.withUtf8 "héllo" (fun pointer ->
                    pointer <> 0n && Marshal.PtrToStringUTF8 pointer = "héllo")
            check "withUtf8 short string round-trips" shortUtf8
            let longText = String.replicate 700 "é"
            let longUtf8 =
                Runtime.withUtf8 longText (fun pointer ->
                    pointer <> 0n && Marshal.PtrToStringUTF8 pointer = longText)
            check "withUtf8 long string round-trips" longUtf8
            let smallBytes = [| 1uy; 2uy; 3uy |]
            let smallPinned =
                Runtime.withPinned smallBytes (fun pointer length ->
                    pointer <> 0n && length = 3un
                    && Marshal.ReadByte(pointer, 0) = 1uy
                    && Marshal.ReadByte(pointer, 2) = 3uy)
            check "withPinned small buffer copies and reports length" smallPinned
            let spanData = [| 9uy; 8uy; 7uy; 6uy |]
            let spanSlice = ReadOnlySpan<byte>(spanData, 1, 2)
            let spanResult =
                Runtime.withReadOnlySpan spanSlice (fun pointer length ->
                    length = 2un && Marshal.ReadByte(pointer, 0) = 8uy
                    && Marshal.ReadByte(pointer, 1) = 7uy)
            check "withReadOnlySpan pins/copies a slice" spanResult
            let diagnostic =
                Runtime.resolverFailure "raven"
                    [ ("/missing/libraven.so", "DllNotFoundException: no such file") ]
            check "resolver failure names candidates and environment"
                (diagnostic.Contains "/missing/libraven.so"
                 && diagnostic.Contains "RAVEN_LIBRARY"
                 && diagnostic.Contains "RAVEN_LIB_DIR")
            let staticLinked =
                Environment.GetEnvironmentVariable "RAVEN_STATIC_TEST" = "1"
#if STATIC_TEST
            check "static-linked binary uses Raven without the dynamic resolver"
                (staticLinked && not (String.IsNullOrEmpty (Core.getVersion ())))
#else
            check "dynamic binary does not use a static test override" (not staticLinked)
            check "DllImport resolver failure names every candidate in a fresh process"
                (resolverProbePasses ())
#endif
            let error = {
                Code = ErrorCode.Known Raven.Types.Error.ErrorInvalidValue
                Severity = ErrorSeverity.Known Raven.Types.Severity.Warning
                Detail = "bad file"
            }
            let errorText = error.ToString()
            check "RavenError.ToString includes its values"
                (errorText.Contains "ErrorInvalidValue"
                 && errorText.Contains "Warning"
                 && errorText.Contains "bad file")
            let filter = { Name = "Images"; Patterns = "*.png" }
            let filterText = filter.ToString()
            check "record ToString includes its fields"
                (filterText.Contains "Images" && filterText.Contains "*.png")
            let unknownText = (ErrorCode.Unknown 999).ToString()
            check "union ToString includes its payload"
                (unknownText.Contains "Unknown" && unknownText.Contains "999")
            let colorText = { Color.R = 0.5f; G = 0.25f; B = 0.0f; A = 1.0f }.ToString()
            check "struct ToString includes its fields"
                (colorText.Contains "Color" && colorText.Contains "0.5")
            let handleWindow = Window.FromRaw 7u
            let handleWidget = Widget.FromRaw 8u
            let windowTargetText = (WindowTarget handleWindow).ToString()
            let widgetTargetText = (WidgetTarget handleWidget).ToString()
            check "nested handle ToString includes the raw id"
                (windowTargetText.Contains "Window(0x00000007)"
                 && widgetTargetText.Contains "Widget(0x00000008)")
            let dialog : FileDialogDesc =
                { Parent = Some handleWindow
                  Title = None
                  Directory = None
                  FileName = None
                  Filters = []
                  DefaultExtension = None
                  Flags = enum<FileDialogFlags> 0 }
            let dialogText = dialog.ToString()
            check "option ToString includes the nested handle"
                (dialogText.Contains "Parent = Some Window(0x00000007)"
                 && dialogText.Contains "Filters = []")

            // Phase 6 coverage: UTF-8 round-trip, ByValArray marshalling,
            // capture failure, double shutdown and dispose-after-shutdown.
            if initPhase1 () then begin
                withMountedWidget WidgetType.Label "phase6.utf8" (fun label ->
                    let samples =
                        [ "héllo"
                          "日本語"
                          "😀 naïve café"
                          String.replicate 700 "é"
                          String.replicate 600 "a"
                          "" ]
                    let mutable roundTrip = true
                    for sample in samples do
                        Controls.labelSetText label sample
                        if Controls.labelGetText label <> sample then
                            roundTrip <- false
                    check "label text round-trips UTF-8 across stack and heap buffers"
                        roundTrip)

                let lookSize = Marshal.SizeOf<Raven.Raw.ShaderLook>()
                let radiusOffset = int64 (Marshal.OffsetOf<Raven.Raw.ShaderLook>("radius"))
                check "ShaderLook ByValArray layout matches C"
                    (lookSize = 72 && radiusOffset = 48L)
                let lookPointer = Marshal.AllocHGlobal lookSize
                try
                    let mutable rawLook = Unchecked.defaultof<Raven.Raw.ShaderLook>
                    rawLook.color <- [| 0.25f; 0.5f; 0.75f; 1.0f |]
                    rawLook.color2 <- [| 1.0f; 0.5f; 0.25f; 0.125f |]
                    rawLook.``params`` <- [| 1.0f; 2.0f; 3.0f; 4.0f |]
                    rawLook.radius <- 3.0f
                    rawLook.texture <- 7u
                    rawLook.animate <- 1
                    rawLook.pointer <- 0
                    rawLook.hover <- 0.5f
                    rawLook.press <- 0.25f
                    Marshal.StructureToPtr<Raven.Raw.ShaderLook>(rawLook, lookPointer, false)
                    let copied =
                        Marshal.PtrToStructure<Raven.Raw.ShaderLook>(lookPointer)
                    check "ShaderLook ByValArray fields marshal to native memory"
                        (copied.color = rawLook.color
                         && copied.color2 = rawLook.color2
                         && copied.``params`` = rawLook.``params``
                         && copied.texture = 7u
                         && copied.radius = 3.0f
                         && copied.hover = 0.5f
                         && copied.press = 0.25f)
                    Raven.Raw.Rshader_look_init lookPointer
                    let initialized =
                        Marshal.PtrToStructure<Raven.Raw.ShaderLook>(lookPointer)
                    check "native ShaderLook initialization decodes ByValArray fields"
                        (initialized.color = [| 1.0f; 1.0f; 1.0f; 1.0f |]
                         && initialized.color2 = [| 1.0f; 1.0f; 1.0f; 1.0f |]
                         && initialized.``params`` = [| 0.0f; 0.0f; 0.0f; 0.0f |]
                         && initialized.radius = 0.0f
                         && initialized.texture = Raven.Raw.R_INVALID_ID
                         && initialized.animate = -1
                         && initialized.pointer = 1
                         && initialized.hover = -1.0f
                         && initialized.press = -1.0f)
                finally
                    Marshal.FreeHGlobal lookPointer

                let tileItemSize = Marshal.SizeOf<Raven.Raw.TileItem>()
                let tileItemPointer = Marshal.AllocHGlobal tileItemSize
                try
                    let mutable rawTile = Unchecked.defaultof<Raven.Raw.TileItem>
                    rawTile.text <- 1n
                    rawTile.detail <- 2n
                    rawTile.badge <- 3n
                    rawTile.icon <- 4u
                    rawTile.uv <- [| 0.0f; 0.0f; 1.0f; 1.0f |]
                    rawTile.tint <- [| 1.0f; 0.5f; 0.25f; 1.0f |]
                    rawTile.icon_radius <- 2.0f
                    rawTile.text_color <- [| 0.9f; 0.8f; 0.7f; 1.0f |]
                    rawTile.note <- 5n
                    rawTile.detail_color <- [| 0.6f; 0.5f; 0.4f; 1.0f |]
                    Marshal.StructureToPtr<Raven.Raw.TileItem>(
                        rawTile, tileItemPointer, false)
                    let copiedTile =
                        Marshal.PtrToStructure<Raven.Raw.TileItem>(tileItemPointer)
                    check "TileItem ByValArray fields marshal to native memory"
                        (copiedTile.text = 1n
                         && copiedTile.detail = 2n
                         && copiedTile.badge = 3n
                         && copiedTile.icon = 4u
                         && copiedTile.uv = rawTile.uv
                         && copiedTile.tint = rawTile.tint
                         && copiedTile.icon_radius = 2.0f
                         && copiedTile.text_color = rawTile.text_color
                         && copiedTile.note = 5n
                         && copiedTile.detail_color = rawTile.detail_color)
                finally
                    Marshal.FreeHGlobal tileItemPointer

                let xmlErrorSize = Marshal.SizeOf<Raven.Raw.XmlError>()
                let xmlErrorPointer = Marshal.AllocHGlobal xmlErrorSize
                try
                    for offset in 0 .. xmlErrorSize - 1 do
                        Marshal.WriteByte(xmlErrorPointer, offset, 0uy)
                    let invalidXml = "<Window><Button></Window>"
                    let invalidBytes = Text.Encoding.UTF8.GetBytes invalidXml
                    let parsed =
                        Runtime.withUtf8 invalidXml (fun xmlPointer ->
                            Raven.Raw.Rxml_document_parse(
                                xmlPointer,
                                unativeint invalidBytes.Length,
                                xmlErrorPointer))
                    let xmlError =
                        Marshal.PtrToStructure<Raven.Raw.XmlError>(xmlErrorPointer)
                    let message =
                        if isNull xmlError.message then ""
                        else
                            let mutable length = 0
                            while length < xmlError.message.Length
                                  && xmlError.message[length] <> 0uy do
                                length <- length + 1
                            Text.Encoding.UTF8.GetString(xmlError.message, 0, length)
                    check "XmlError ByValArray message decodes from native memory"
                        (parsed = Raven.Raw.R_INVALID_ID
                         && xmlError.line > 0
                         && xmlError.column > 0
                         && not (String.IsNullOrWhiteSpace message))
                finally
                    Marshal.FreeHGlobal xmlErrorPointer

                match Window.create "phase6.capture" 80 60 WindowFlags.Hidden with
                | Error _ -> check "Window.capture setup" false
                | Ok window ->
                    Window.destroy window
                    check "Window.capture of a destroyed window returns ValueNone"
                        ((Window.capture window).IsNone)
                check "Window.capture of an invalid handle returns ValueNone"
                    ((Window.capture (Window.FromRaw Raven.Raw.R_INVALID_ID)).IsNone)

                // Re-pinned Raven APIs: window list, media players and new widgets.
                let windowCountBefore = Window.getCount ()
                match Window.create "phase7.window-list" 80 60 WindowFlags.Hidden with
                | Error _ -> check "Window.getCount/getAt" false
                | Ok window ->
                    let count = Window.getCount ()
                    let found =
                        [ 0 .. count - 1 ]
                        |> List.exists (fun index ->
                            match Window.getAt index with
                            | ValueSome candidate -> candidate.Value = window.Value
                            | ValueNone -> false)
                    check "Window.getCount/getAt includes the new window"
                        (count = windowCountBefore + 1 && found
                         && (Window.getAt count).IsNone)
                    Window.destroy window
                match Controls.mediaPlayerCreate () with
                | Error _ -> check "Controls.mediaPlayerCreate" false
                | Ok player ->
                    check "media player is valid after create"
                        (Controls.mediaPlayerIsValid player)
                    Controls.mediaPlayerDestroy player
                    check "media player destroy invalidates the handle"
                        (not (Controls.mediaPlayerIsValid player))
                match Controls.soundPlay "missing-media-file.xyz" 0.5f with
                | Error _ -> check "Controls.soundPlay rejects a missing file" true
                | Ok _ -> check "Controls.soundPlay rejects a missing file" false
                match Controls.videoViewCreate () with
                | Error _ -> check "Controls.videoViewCreate" false
                | Ok view ->
                    match Controls.videoViewGetPlayer view with
                    | ValueSome player ->
                        check "video view player is valid"
                            (Controls.mediaPlayerIsValid player)
                        player.Dispose()
                        check "video view player Dispose is refused"
                            (Controls.mediaPlayerIsValid player)
                        Widget.destroy view
                        check "video view destroy invalidates its player"
                            (not player.IsCurrent)
                        ignore (Error.getLast ())
                        player.Dispose()
                        check "invalidated video view player Dispose is inert"
                            ((Error.getLast ()).IsNone)
                    | ValueNone ->
                        check "video view exposes its player" false
                        Widget.destroy view
                match Window.create "video-window" 120 80 WindowFlags.Hidden,
                      Controls.videoViewCreate () with
                | Ok window, Ok view ->
                    Window.setContent window view
                    match Controls.videoViewGetPlayer view with
                    | ValueSome player ->
                        Window.destroy window
                        check "window destroy invalidates its VideoView player"
                            (not player.IsCurrent)
                    | ValueNone ->
                        check "window VideoView exposes its player" false
                        Window.destroy window
                | _ -> check "window VideoView player setup" false
                match Window.create "video-replace" 120 80 WindowFlags.Hidden with
                | Error _ -> check "window VideoView replacement setup" false
                | Ok window ->
                    match Controls.videoViewCreate () with
                    | Error _ ->
                        Window.destroy window
                        check "window VideoView replacement setup" false
                    | Ok view ->
                        Window.setContent window view
                        let replacement = Widget.create WidgetType.Label
                        match Controls.videoViewGetPlayer view, replacement with
                        | ValueSome player, Ok replacementWidget ->
                            Window.setContent window replacementWidget
                            check "content replacement invalidates VideoView player"
                                (not player.IsCurrent)
                        | _ -> check "window VideoView replacement setup" false
                        Window.destroy window
                match Controls.lottieViewCreate () with
                | Error _ -> check "Controls.lottieViewCreate" false
                | Ok view ->
                    check "LottieView starts unloaded"
                        (not (Controls.lottieViewIsLoaded view))
                    Widget.destroy view
                match TextEditor.richTextEditorCreate () with
                | Error _ -> check "TextEditor.richTextEditorCreate" false
                | Ok editor ->
                    TextEditor.richTextEditorSetText editor "hello"
                    check "rich text round-trips text"
                        (TextEditor.richTextEditorGetText editor = "hello")
                    check "rich text link is absent"
                        ((TextEditor.richTextEditorGetLink editor).IsNone)
                    TextEditor.richTextEditorSetFont editor None 12.0f
                    Widget.destroy editor
                match Widget.create WidgetType.TreeTable with
                | Error _ -> check "TreeTable create" false
                | Ok table ->
                    check "TreeTable starts empty and unruled"
                        (Controls.treeTableGetNodeCount table = 0
                         && not (Controls.treeTableGetGuideLines table))
                    Controls.treeTableSetGuideLines table true
                    check "TreeTable guide lines toggle"
                        (Controls.treeTableGetGuideLines table)
                    Widget.destroy table
                match Tools.nodeGraphCreate () with
                | Error _ -> check "Tools.nodeGraphCreate" false
                | Ok graph ->
                    let group =
                        Tools.nodeGraphAddGroup graph "group" 0.0f 0.0f 100.0f 100.0f
                    Tools.nodeGraphSetMinimap graph true
                    check "NodeGraph group and minimap APIs"
                        (group > 0
                         && Tools.nodeGraphGetGroupCount graph = 1
                         && Tools.nodeGraphGetMinimap graph)
                    Tools.nodeGraphRemoveGroup graph group
                    Widget.destroy graph

                let mutable liveWindow : Window option = None
                let mutable liveWidget : Widget option = None
                let mutable liveSubscription : IDisposable = null
                match Window.create "phase6.dispose" 80 60 WindowFlags.Hidden with
                | Error _ -> check "dispose-after-shutdown setup" false
                | Ok window ->
                    liveWindow <- Some window
                    liveSubscription <- WindowEvents.onResize window (fun _ _ -> ())
                    match Widget.create WidgetType.Label with
                    | Error _ -> check "dispose-after-shutdown widget setup" false
                    | Ok widget -> liveWidget <- Some widget

                Core.shutdown ()
                let mutable doubleShutdownThrew = false
                try Core.shutdown ()
                with _ -> doubleShutdownThrew <- true
                check "double shutdown after a live session is a no-op"
                    (not doubleShutdownThrew && not (Core.isInitialized()))
                let mutable disposeThrew = false
                try
                    match liveWidget with Some widget -> widget.Dispose() | None -> ()
                    match liveWindow with Some window -> window.Dispose() | None -> ()
                    if not (isNull liveSubscription) then liveSubscription.Dispose()
                with _ -> disposeThrew <- true
                check "disposing handles and subscriptions after shutdown is inert"
                    (not disposeThrew && Subscription.ActiveCount () = 0)
            end

            if initPhase1 () then begin
                check "DestroyImpl state stays cleared after re-init"
                    (DestroyImpl.stateCounts () = (0, 0))
                runCrossBindingFixtures ()
                Core.shutdown ()
            end
        end

        if failures = 0 then
            Console.WriteLine("raven F# tests: ok")
            0
        else
            Console.Error.WriteLine($"raven F# tests: {failures} failure(s)")
            1
