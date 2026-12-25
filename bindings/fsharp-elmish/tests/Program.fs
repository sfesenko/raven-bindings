module Raven.Elmish.Tests

open System
open System.Threading
open Raven
open Raven.Types
open Raven.Elmish

let mutable failures = 0

let check name condition =
    if condition then
        Console.WriteLine($"ok   {name}")
    else
        failures <- failures + 1
        Console.Error.WriteLine($"FAIL {name}")

let runTest name (body: unit -> unit) =
    try body ()
    with error ->
        failures <- failures + 1
        Console.Error.WriteLine($"FAIL {name}: {error.Message}")

let captureStderr (body: unit -> unit) : string =
    let original = Console.Error
    use writer = new System.IO.StringWriter()
    Console.SetError writer
    try body ()
    finally Console.SetError original
    writer.ToString()

let pump () =
    Core.drawFrame() |> ignore
    Core.waitFrame 0.0 |> ignore

let withTestWindow (body: Window -> unit) =
    match Window.create "elmish-test" 480 320 WindowFlags.Default with
    | Error error ->
        Console.Error.WriteLine($"FAIL test window: {Error.toString error}")
        failures <- failures + 1
    | Ok window ->
        try
            pump ()
            body window
        finally
            Window.destroy window

let withRoot (window: Window) (body: Widget -> unit) =
    match Widget.create WidgetType.Vbox with
    | Error error -> failwith $"root widget: {Error.toString error}"
    | Ok root ->
        Window.setContent window root
        body root

let addChild (parent: Widget) (kind: WidgetType) (name: string) : Widget =
    match Widget.create kind with
    | Error error -> failwith $"{name}: {Error.toString error}"
    | Ok widget ->
        Widget.setName widget name
        match Widget.addChild parent widget with
        | Error error -> failwith $"{name}: {Error.toString error}"
        | Ok _ -> widget

[<System.Diagnostics.DebuggerDisplay("{ToString()}")>]
type Model =
    { Count : int
      Slider : float32 }
    override this.ToString() =
        "Model { Count = " + this.Count.ToString()
        + "; Slider = " + this.Slider.ToString() + " }"

[<System.Diagnostics.DebuggerDisplay("{ToString()}")>]
type Msg =
    | Increment
    | SetSlider of float32
    | SliderChanged of float32
    | BackgroundDone of int
    | Faulted of string
    override this.ToString() =
        match this with
        | Increment -> "Increment"
        | SetSlider value -> "SetSlider(" + value.ToString() + ")"
        | SliderChanged value -> "SliderChanged(" + value.ToString() + ")"
        | BackgroundDone value -> "BackgroundDone(" + value.ToString() + ")"
        | Faulted text -> "Faulted(" + text + ")"

[<System.Diagnostics.DebuggerDisplay("{ToString()}")>]
type Form =
    { Text : string
      Enabled : bool
      Visible : bool
      Checked : bool }
    override this.ToString() =
        let flag value = if value then "true" else "false"
        "Form { Text = " + this.Text
        + "; Enabled = " + flag this.Enabled
        + "; Visible = " + flag this.Visible
        + "; Checked = " + flag this.Checked + " }"

let initialModel = { Count = 0; Slider = 0.0f }

[<System.Runtime.CompilerServices.MethodImpl(System.Runtime.CompilerServices.MethodImplOptions.NoInlining)>]
let private primeWeakReference (window: Window) : WeakReference<WidgetRef> =
    let reference = WidgetRef(window, "weak.label")
    Bindings.apply [ Text(reference, fun () -> "prime") ] ()
    WeakReference<WidgetRef>(reference)

[<EntryPoint>]
let main _ =
    match Core.init { Core.defaultInitDesc with
                        Backend = Backend.Null
                        Headless = true
                        WorkerThreads = 0 } with
    | Error error ->
        Console.Error.WriteLine($"cannot start Raven: {Error.toString error}")
        1
    | Ok () ->
        try
            runTest "host counter" (fun () ->
                withTestWindow (fun window ->
                    withRoot window (fun root ->
                        let label = addChild root WidgetType.Label "count.label"
                        let button = addChild root WidgetType.Button "increment.button"
                        pump ()
                        let labelRef = WidgetRef(window, "count.label")
                        let buttonRef = WidgetRef(window, "increment.button")
                        let mutable lastModel = -1
                        let program : Raven.Elmish.RavenProgram<int, Msg> =
                            { Init = (fun () -> 0, Elmish.Cmd.none)
                              Update = (fun message count ->
                                  match message with
                                  | Increment -> count + 1, Elmish.Cmd.none
                                  | _ -> count, Elmish.Cmd.none)
                              View = (fun count _ ->
                                  lastModel <- count
                                  Bindings.apply [ Text(labelRef, string) ] count)
                              Subscribe = (fun dispatch scope ->
                                  scope.Add(Sub.buttonClicked dispatch buttonRef Increment)) }
                        let host = Host.start program
                        pump ()
                        check "initial model" (lastModel = 0)
                        check "initial label" (Controls.labelGetText label = "0")
                        Testing.testClick button |> ignore
                        Host.step host
                        check "button click updates model" (lastModel = 1)
                        check "host.model exposes the current model" (Host.model host = 1)
                        check "button click updates label" (Controls.labelGetText label = "1")
                        Host.stop host |> ignore)))

            runTest "subscription outside Program.Subscribe" (fun () ->
                withTestWindow (fun window ->
                    withRoot window (fun root ->
                        let button = addChild root WidgetType.Button "outside.button"
                        pump ()
                        let buttonRef = WidgetRef(window, "outside.button")
                        let received = ResizeArray<Msg>()
                        let dispatch (message: Msg) = received.Add message
                        // No host and no Program.Subscribe: the explicit
                        // dispatch is the only source of the callback.
                        let subscription = Sub.buttonClicked dispatch buttonRef Increment
                        Testing.testClick button |> ignore
                        check "an explicit dispatch receives the click"
                            (received.Count = 1 && received[0] = Increment)
                        subscription.Dispose()
                        Testing.testClick button |> ignore
                        check "disposing the outside subscription stops messages"
                            (received.Count = 1))))

            runTest "SubscriptionScope rejects adds after close and disposal" (fun () ->
                let scope = SubscriptionScope()
                let mutable firstDisposed = 0
                let first =
                    { new IDisposable with
                        member _.Dispose() = firstDisposed <- firstDisposed + 1 }
                scope.Add first
                scope.Close()
                let mutable afterCloseDisposed = 0
                let afterClose =
                    { new IDisposable with
                        member _.Dispose() = afterCloseDisposed <- afterCloseDisposed + 1 }
                let afterCloseRaised =
                    try
                        scope.Add afterClose
                        false
                    with :? InvalidOperationException -> true
                check "scope.Add after Close raises" afterCloseRaised
                check "scope.Add after Close disposes the supplied subscription"
                    (afterCloseDisposed = 1)
                check "scope.Close alone does not dispose existing subscriptions"
                    (firstDisposed = 0)
                scope.DisposeAll()
                check "scope.DisposeAll disposes existing subscriptions"
                    (firstDisposed = 1)
                scope.DisposeAll()
                check "scope.DisposeAll is idempotent" (firstDisposed = 1)
                let mutable afterDisposeDisposed = 0
                let afterDispose =
                    { new IDisposable with
                        member _.Dispose() = afterDisposeDisposed <- afterDisposeDisposed + 1 }
                let afterDisposeRaised =
                    try
                        scope.Add afterDispose
                        false
                    with :? InvalidOperationException -> true
                check "scope.Add after DisposeAll raises" afterDisposeRaised
                check "scope.Add after DisposeAll disposes the supplied subscription"
                    (afterDisposeDisposed = 1))

            runTest "worker command" (fun () ->
                withTestWindow (fun window ->
                    let uiThread = Environment.CurrentManagedThreadId
                    let mutable lastModel = initialModel
                    let mutable updateThread = -1
                    let mutable workerThread = -1
                    let program : Raven.Elmish.RavenProgram<Model, Msg> =
                        { Init = (fun () ->
                              initialModel,
                              Elmish.Cmd.OfAsync.perform
                                  (fun () -> async {
                                      do! Async.Sleep 20
                                      return Environment.CurrentManagedThreadId })
                                  ()
                                  (fun worker -> BackgroundDone worker))
                          Update = (fun message model ->
                              updateThread <- Environment.CurrentManagedThreadId
                              match message with
                              | BackgroundDone worker ->
                                  workerThread <- worker
                                  { model with Count = model.Count + 1 }, Elmish.Cmd.none
                              | _ -> model, Elmish.Cmd.none)
                          View = (fun model _ -> lastModel <- model)
                          Subscribe = (fun _ _ -> ()) }
                    let host = Host.start program
                    let mutable attempts = 0
                    while lastModel.Count = 0 && attempts < 1000 do
                        Thread.Sleep 2
                        Host.step host
                        attempts <- attempts + 1
                    check "background command is applied" (lastModel.Count = 1)
                    check "background command starts on a worker thread"
                        (workerThread > 0 && workerThread <> uiThread)
                    check "background message is applied on the UI thread"
                        (updateThread = uiThread)
                    Host.stop host |> ignore))

            runTest "slider binding" (fun () ->
                withTestWindow (fun window ->
                    withRoot window (fun root ->
                        let slider = addChild root WidgetType.Slider "volume.slider"
                        pump ()
                        let sliderRef = WidgetRef(window, "volume.slider")
                        let mutable lastModel = initialModel
                        let mutable sliderMessages = 0
                        let program : Raven.Elmish.RavenProgram<Model, Msg> =
                            { Init = (fun () ->
                                  { initialModel with Slider = 0.5f }, Elmish.Cmd.none)
                              Update = (fun message model ->
                                  match message with
                                  | SetSlider value ->
                                      { model with Slider = value }, Elmish.Cmd.none
                                  | SliderChanged value ->
                                      sliderMessages <- sliderMessages + 1
                                      { model with Slider = value }, Elmish.Cmd.none
                                  | _ -> model, Elmish.Cmd.none)
                              View = (fun model _ ->
                                  lastModel <- model
                                  Bindings.apply
                                      [ SliderValue(sliderRef, fun model -> model.Slider) ]
                                      model)
                              Subscribe = (fun dispatch scope ->
                                  scope.Add(Sub.sliderChanged dispatch sliderRef SliderChanged)
                                  scope.Add(Sub.action dispatch "test.setSlider" (SetSlider 0.75f))) }
                        let host = Host.start program
                        pump ()
                        check "initial slider value applied"
                            (abs (Controls.sliderGetValue slider - 0.5f) < 0.0001f)
                        check "programmatic slider set does not notify"
                            (sliderMessages = 0)
                        Action.fire "test.setSlider"
                        Host.step host
                        check "model value is applied to the slider"
                            (abs (Controls.sliderGetValue slider - 0.75f) < 0.0001f)
                        check "binding a new value does not notify" (sliderMessages = 0)
                        // A slider steps on the arrow keys; a wheel is not a
                        // slider input in this revision, so one Right press is
                        // the one-step user gesture.
                        let beforeStep = sliderMessages
                        Testing.testKey (WidgetTarget slider) Key.Right (enum<Modifier> 0) |> ignore
                        Host.step host
                        check "one slider step delivers exactly one user message"
                            (beforeStep = 0 && sliderMessages = 1)
                        let afterStep = sliderMessages
                        // The view writes the new model back into the slider; a
                        // programmatic set must not echo another message.
                        Host.step host
                        check "slider binding does not echo a message"
                            (sliderMessages = afterStep)
                        check "slider step updates the model"
                            (abs (lastModel.Slider - Controls.sliderGetValue slider) < 0.0001f)
                        Host.stop host |> ignore)))

            runTest "button subscription survives live reload" (fun () ->
                withTestWindow (fun window ->
                    withRoot window (fun root ->
                        let first = addChild root WidgetType.Button "live.button"
                        pump ()
                        let buttonRef = WidgetRef(window, "live.button")
                        let mutable lastModel = 0
                        let program : Raven.Elmish.RavenProgram<int, Msg> =
                            { Init = (fun () -> 0, Elmish.Cmd.none)
                              Update = (fun message model ->
                                  match message with
                                  | Increment ->
                                      lastModel <- model + 1
                                      lastModel, Elmish.Cmd.none
                                  | _ -> model, Elmish.Cmd.none)
                              View = (fun _ _ -> ())
                              Subscribe = (fun dispatch scope ->
                                  scope.Add(Sub.buttonClicked dispatch buttonRef Increment)) }
                        let host = Host.start program
                        Host.step host
                        Widget.destroy first
                        let replacement = addChild root WidgetType.Button "live.button"
                        pump ()
                        // The host refreshes live subscriptions before the
                        // event is sent.
                        Host.step host
                        Testing.testClick replacement |> ignore
                        Host.step host
                        check "button subscription follows a live reload" (lastModel = 1)
                        Host.stop host |> ignore)))

            runTest "bindings setters and cache" (fun () ->
                withTestWindow (fun window ->
                    withRoot window (fun root ->
                        let label = addChild root WidgetType.Label "form.label"
                        let checkbox = addChild root WidgetType.Checkbox "form.check"
                        let labelRef = WidgetRef(window, "form.label")
                        let checkboxRef = WidgetRef(window, "form.check")
                        let bindings (model: Form) =
                            [ Text(labelRef, fun model -> model.Text)
                              Enabled(labelRef, fun model -> model.Enabled)
                              Visible(labelRef, fun model -> model.Visible)
                              Checked(checkboxRef, fun model -> model.Checked) ]
                        let model =
                            { Text = "hello"
                              Enabled = true
                              Visible = true
                              Checked = true }
                        Bindings.apply (bindings model) model
                        check "Text binding" (Controls.labelGetText label = "hello")
                        check "Enabled binding" (Widget.isEnabled label)
                        check "Visible binding" (Widget.getVisibility label = Visibility.Visible)
                        check "Checked binding" (Controls.checkboxIsChecked checkbox)
                        Controls.labelSetText label "manual"
                        Bindings.apply
                            [ Text(labelRef, fun model -> model.Text) ]
                            model
                        check "unchanged binding does not call the setter"
                            (Controls.labelGetText label = "manual")
                        let changed =
                            { model with
                                Text = "bye"
                                Enabled = false
                                Visible = false
                                Checked = false }
                        Bindings.apply (bindings changed) changed
                        check "Text binding changes" (Controls.labelGetText label = "bye")
                        check "Enabled binding changes" (not (Widget.isEnabled label))
                        check "Visible false collapses"
                            (Widget.getVisibility label = Visibility.Collapsed)
                        check "Checked binding changes"
                            (not (Controls.checkboxIsChecked checkbox))

                        // A live reload replaces the widget behind the same
                        // WidgetRef: the cached value must not skip the write.
                        Widget.destroy label
                        let replacement = addChild root WidgetType.Label "form.label"
                        pump ()
                        Bindings.apply
                            [ Text(labelRef, fun model -> model.Text) ]
                            model
                        check "live-reload replacement re-applies an unchanged binding"
                            (Controls.labelGetText replacement = "hello"))))

            runTest "binding cache is per WidgetRef" (fun () ->
                withTestWindow (fun window ->
                    withRoot window (fun root ->
                        let label = addChild root WidgetType.Label "cache.label"
                        pump ()
                        // Tests share the process; start from a known cache.
                        Bindings.clear ()
                        check "cache starts empty" (Bindings.cacheCount () = 0)
                        let firstRef = WidgetRef(window, "cache.label")
                        let secondRef = WidgetRef(window, "cache.label")
                        let same = "same"
                        Bindings.apply [ Text(firstRef, fun () -> same) ] ()
                        check "the first ref caches its property"
                            (Bindings.cacheCount () = 1)
                        // If both refs shared a cache row, the second write
                        // below would skip the setter because the handle and
                        // value already match, leaving "manual" in the label.
                        Controls.labelSetText label "manual"
                        Bindings.apply [ Text(secondRef, fun () -> same) ] ()
                        check "the second ref calls the setter independently"
                            (Controls.labelGetText label = same)
                        check "both refs keep separate cache rows"
                            (Bindings.cacheCount () = 2)
                        Bindings.clear ()
                        check "clear drops every cached row"
                            (Bindings.cacheCount () = 0)
                        Bindings.apply [ Text(secondRef, fun () -> "after-clear") ] ()
                        check "a cleared ref writes its value again"
                            (Controls.labelGetText label = "after-clear")
                        check "a cleared ref caches its property again"
                            (Bindings.cacheCount () = 1)
                        Bindings.clear ())))

            runTest "stop disposes subscriptions" (fun () ->
                withTestWindow (fun window ->
                    withRoot window (fun root ->
                        let button = addChild root WidgetType.Button "stop.button"
                        pump ()
                        let buttonRef = WidgetRef(window, "stop.button")
                        let mutable lastModel = -1
                        let mutable disposed = false
                        let tracked =
                            { new IDisposable with
                                member _.Dispose() = disposed <- true }
                        let program : Raven.Elmish.RavenProgram<int, Msg> =
                            { Init = (fun () -> 0, Elmish.Cmd.none)
                              Update = (fun message count ->
                                  match message with
                                  | Increment -> count + 1, Elmish.Cmd.none
                                  | _ -> count, Elmish.Cmd.none)
                              View = (fun count _ -> lastModel <- count)
                              Subscribe = (fun dispatch scope ->
                                  scope.Add(Sub.buttonClicked dispatch buttonRef Increment)
                                  scope.Add tracked) }
                        let host = Host.start program
                        pump ()
                        check "subscriptions are live before stop" (not disposed)
                        let first = Host.stop host
                        check "host.stop disposes subscriptions" disposed
                        check "host.stop returns the exit code"
                            (first = Core.getExitCode())
                        check "host.stop is repeatable" (Host.stop host = first)
                        Testing.testClick button |> ignore
                        let stoppedStepRaised =
                            try
                                Host.step host
                                false
                            with :? InvalidOperationException -> true
                        check "host.step after stop raises" stoppedStepRaised
                        check "stopped host receives no button messages"
                            (lastModel = 0))))

            runTest "update exception releases subscriptions and stops the host" (fun () ->
                withTestWindow (fun window ->
                    withRoot window (fun root ->
                        let _label = addChild root WidgetType.Label "update-fail.label"
                        pump ()
                        let labelRef = WidgetRef(window, "update-fail.label")
                        let mutable disposeCount = 0
                        let tracked =
                            { new IDisposable with
                                member _.Dispose() = disposeCount <- disposeCount + 1 }
                        let program : Raven.Elmish.RavenProgram<int, Msg> =
                            { Init = (fun () -> 0, Elmish.Cmd.none)
                              Update = (fun _ _ -> failwith "update failure")
                              View = (fun count _ ->
                                  Bindings.apply
                                      [ Text(labelRef, string) ] count)
                              Subscribe = (fun dispatch scope ->
                                  scope.Add(Sub.action dispatch "test.boom" Increment)
                                  scope.Add tracked) }
                        let host = Host.start program
                        check "update failure setup primes the binding cache"
                            (Host.bindingsCount host > 0)
                        Action.fire "test.boom"
                        let mutable propagated = false
                        try
                            Host.step host
                        with _ ->
                            propagated <- true
                        check "update exception propagates" propagated
                        check "update exception releases subscriptions"
                            (disposeCount = 1)
                        check "update exception clears the host binding cache"
                            (Host.bindingsCount host = 0)
                        let stoppedStepRaised =
                            try
                                Host.step host
                                false
                            with :? InvalidOperationException -> true
                        check "host is stopped after an update exception" stoppedStepRaised
                        check "stopped host still returns an exit code"
                            (Host.stop host = Core.getExitCode())
                        check "stop after a failed step does not dispose again"
                            (disposeCount = 1))))
            runTest "Host.start failure cleans host subscriptions and cache" (fun () ->
                withTestWindow (fun window ->
                    withRoot window (fun root ->
                        let _ = addChild root WidgetType.Label "fail.label"
                        pump ()
                        let labelRef = WidgetRef(window, "fail.label")
                        Bindings.apply [ Text(labelRef, fun () -> "cached") ] ()
                        check "fallback cache primed before start failure"
                            (Bindings.cacheCount () = 1)
                        let mutable disposed = false
                        let tracked =
                            { new IDisposable with
                                member _.Dispose() = disposed <- true }
                        let subscribeFail : Raven.Elmish.RavenProgram<int, Msg> =
                            { Init = (fun () -> 0, Elmish.Cmd.none)
                              Update = (fun _ count -> count, Elmish.Cmd.none)
                              View = (fun _ _ ->
                                  Bindings.apply [ Text(labelRef, fun () -> "host") ] ())
                              Subscribe = (fun _ scope ->
                                  scope.Add tracked
                                  failwith "subscribe failure") }
                        let subscribeThrew =
                            try
                                Host.start subscribeFail |> ignore
                                false
                            with _ -> true
                        check "Subscribe failure propagates" subscribeThrew
                        check "Subscribe failure disposes partial subscriptions" disposed
                        check "Subscribe failure keeps the standalone fallback cache"
                            (Bindings.cacheCount () = 1)

                        let initFail : Raven.Elmish.RavenProgram<int, Msg> =
                            { Init = (fun () -> failwith "init failure")
                              Update = (fun _ count -> count, Elmish.Cmd.none)
                              View = (fun _ _ -> ())
                              Subscribe = (fun _ _ -> ()) }
                        let initThrew =
                            try
                                Host.start initFail |> ignore
                                false
                            with _ -> true
                        check "Init failure propagates" initThrew
                        check "Init failure keeps the standalone fallback cache"
                            (Bindings.cacheCount () = 1)

                        let viewFail : Raven.Elmish.RavenProgram<int, Msg> =
                            { Init = (fun () -> 0, Elmish.Cmd.none)
                              Update = (fun _ count -> count, Elmish.Cmd.none)
                              View = (fun _ _ -> failwith "view failure")
                              Subscribe = (fun _ _ -> ()) }
                        let viewThrew =
                            try
                                Host.start viewFail |> ignore
                                false
                            with _ -> true
                        check "View failure propagates" viewThrew
                        check "View failure keeps the standalone fallback cache"
                            (Bindings.cacheCount () = 1)
                        Bindings.clear ())))

            runTest "Host.start isolates a failing command effect" (fun () ->
                withTestWindow (fun window ->
                    withRoot window (fun root ->
                        let button = addChild root WidgetType.Button "command-fail.button"
                        pump ()
                        let buttonRef = WidgetRef(window, "command-fail.button")
                        let mutable model = 0
                        let mutable backgroundDone = 0
                        let mutable disposed = false
                        let tracked =
                            { new IDisposable with
                                member _.Dispose() = disposed <- true }
                        let program : Raven.Elmish.RavenProgram<int, Msg> =
                            { Init = (fun () ->
                                  0,
                                  Elmish.Cmd.batch
                                      [ Elmish.Cmd.ofEffect (fun (_: Dispatch<Msg>) ->
                                            failwith "command effect failure")
                                        Elmish.Cmd.ofMsg Increment ])
                              Update = (fun message count ->
                                  match message with
                                  | Increment ->
                                      count + 1, Elmish.Cmd.ofMsg (BackgroundDone (count + 1))
                                  | BackgroundDone value ->
                                      backgroundDone <- backgroundDone + 1
                                      value, Elmish.Cmd.none
                                  | _ -> count, Elmish.Cmd.none)
                              View = (fun count _ -> model <- count)
                              Subscribe = (fun dispatch scope ->
                                  scope.Add(Sub.buttonClicked dispatch buttonRef Increment)
                                  scope.Add tracked) }
                        let mutable hostOpt = None
                        let stderr =
                            captureStderr (fun () ->
                                hostOpt <- Some (Host.start program))
                        let host = hostOpt.Value
                        check "command effect failure is logged"
                            (stderr.Contains
                                "raven: Elmish command: command effect failure")
                        check "command effect failure does not fail Host.start"
                            (model = 0)
                        check "subscriptions survive a failing initial command"
                            (not disposed)
                        Host.step host
                        check "commands after a failing effect still dispatch"
                            (model = 1 && backgroundDone = 1)
                        Testing.testClick button |> ignore
                        Host.step host
                        check "subscriptions remain usable after a failing command"
                            (model = 2 && backgroundDone = 2)
                        Host.stop host |> ignore)))

            runTest "dispatch from View raises and stops the host" (fun () ->
                withTestWindow (fun window ->
                    withRoot window (fun root ->
                        let _label = addChild root WidgetType.Label "view-fail.label"
                        pump ()
                        let labelRef = WidgetRef(window, "view-fail.label")
                        let mutable subscribeCalled = false
                        let mutable views = 0
                        let startProgram : Raven.Elmish.RavenProgram<int, Msg> =
                            { Init = (fun () -> 0, Elmish.Cmd.none)
                              Update = (fun _ count -> count + 1, Elmish.Cmd.none)
                              View = (fun count dispatch ->
                                  views <- views + 1
                                  Bindings.apply
                                      [ Text(labelRef, string) ] count
                                  dispatch Increment)
                              Subscribe = (fun _ _ -> subscribeCalled <- true) }
                        let startThrew =
                            try
                                Host.start startProgram |> ignore
                                false
                            with :? InvalidOperationException -> true
                        check "dispatch in initial View raises InvalidOperationException"
                            startThrew
                        check "failed View start does not reach Subscribe"
                            (not subscribeCalled)
                        check "failed View start leaves the standalone cache alone"
                            (Bindings.cacheCount () = 0)

                        let mutable disposeCount = 0
                        let trackedStep =
                            { new IDisposable with
                                member _.Dispose() = disposeCount <- disposeCount + 1 }
                        let mutable stepViews = 0
                        let stepProgram : Raven.Elmish.RavenProgram<int, Msg> =
                            { Init = (fun () -> 0, Elmish.Cmd.none)
                              Update = (fun _ count -> count + 1, Elmish.Cmd.none)
                              View = (fun count dispatch ->
                                  stepViews <- stepViews + 1
                                  Bindings.apply
                                      [ Text(labelRef, string) ] count
                                  if stepViews = 2 then dispatch Increment)
                              Subscribe = (fun dispatch scope ->
                                  scope.Add trackedStep
                                  scope.Add(Sub.action dispatch "test.view.step" Increment)) }
                        let host = Host.start stepProgram
                        check "view failure setup primes the binding cache"
                            (Host.bindingsCount host > 0)
                        Action.fire "test.view.step"
                        let stepThrew =
                            try
                                Host.step host
                                false
                            with :? InvalidOperationException -> true
                        check "dispatch in stepped View raises InvalidOperationException"
                            stepThrew
                        check "stepped View failure releases subscriptions"
                            (disposeCount = 1)
                        check "stepped View failure clears the host binding cache"
                            (Host.bindingsCount host = 0)
                        let stoppedStepRaised =
                            try
                                Host.step host
                                false
                            with :? InvalidOperationException -> true
                        check "host is stopped after a view failure" stoppedStepRaised
                        check "stopped host still returns an exit code"
                            (Host.stop host = Core.getExitCode())
                        check "stop after a failed view step does not dispose again"
                            (disposeCount = 1))))

            runTest "Command.ofAsync maps results and faults" (fun () ->
                withTestWindow (fun window ->
                    withRoot window (fun root ->
                        let mutable gotValue = -1
                        let mutable faultText = ""
                        let program : Raven.Elmish.RavenProgram<int, Msg> =
                            { Init = (fun () ->
                                  0,
                                  Elmish.Cmd.batch
                                      [ Raven.Elmish.Command.ofAsync
                                            (fun () -> async { return 7 })
                                            ()
                                            BackgroundDone
                                            (fun error -> Faulted error.Message)
                                        Raven.Elmish.Command.ofAsync
                                            (fun () -> async { return failwith "async boom" })
                                            ()
                                            BackgroundDone
                                            (fun error -> Faulted error.Message) ])
                              Update = (fun message count ->
                                  match message with
                                  | BackgroundDone value ->
                                      gotValue <- value
                                      count + 1, Elmish.Cmd.none
                                  | Faulted text ->
                                      faultText <- text
                                      count + 1, Elmish.Cmd.none
                                  | _ -> count, Elmish.Cmd.none)
                              View = (fun _ _ -> ())
                              Subscribe = (fun _ _ -> ()) }
                        let host = Host.start program
                        let deadline = DateTime.UtcNow.AddSeconds 5.0
                        while (gotValue < 0 || faultText = "") && DateTime.UtcNow < deadline do
                            Thread.Sleep 2
                            Host.step host
                        check "Command.ofAsync delivers its result" (gotValue = 7)
                        check "Command.ofAsync maps a fault to onError"
                            (faultText.Contains "async boom")
                        Host.stop host |> ignore)))

            runTest "background dispatch during View is allowed" (fun () ->
                withTestWindow (fun window ->
                    withRoot window (fun root ->
                        let mutable received = 0
                        let mutable started = false
                        let mutable workerError : exn option = None
                        let program : Raven.Elmish.RavenProgram<int, Msg> =
                            { Init = (fun () -> 0, Elmish.Cmd.none)
                              Update = (fun message count ->
                                  match message with
                                  | Increment ->
                                      received <- received + 1
                                      count + 1, Elmish.Cmd.none
                                  | _ -> count, Elmish.Cmd.none)
                              View = (fun _ dispatch ->
                                  if not started then begin
                                      started <- true
                                      let worker =
                                          Thread(ThreadStart(fun () ->
                                              try dispatch Increment
                                              with error -> workerError <- Some error))
                                      worker.Start()
                                      worker.Join()
                                  end)
                              Subscribe = (fun _ _ -> ()) }
                        let host = Host.start program
                        Host.step host
                        check "background dispatch from View does not raise"
                            (match workerError with None -> true | Some _ -> false)
                        check "background dispatch from View applies on the next step"
                            (received = 1)
                        Host.stop host |> ignore)))

            runTest "Sub.timer validation and tryTimer errors" (fun () ->
                withTestWindow (fun window ->
                    withRoot window (fun root ->
                        let dispatch : Dispatch<Msg> = fun _ -> ()
                        let invalidIs (code: Raven.Types.Error)
                                (result: Result<IDisposable, RavenError>) =
                            match result with
                            | Error error -> error.Code = ErrorCode.Known code
                            | Ok subscription ->
                                subscription.Dispose()
                                false
                        let raised (body: unit -> unit) =
                            try
                                body ()
                                false
                            with :? InvalidOperationException -> true
                        check "Sub.timer throws on a negative interval"
                            (raised (fun () ->
                                Sub.timer dispatch -1.0 false Increment |> ignore))
                        check "Sub.timer throws on a NaN interval"
                            (raised (fun () ->
                                Sub.timer dispatch Double.NaN false Increment |> ignore))
                        check "Sub.tryTimer returns the local invalid-value error"
                            (invalidIs Error.ErrorInvalidValue
                                (Sub.tryTimer dispatch -1.0 false Increment))
                        check "Sub.tryTimer returns invalid-value for NaN"
                            (invalidIs Error.ErrorInvalidValue
                                (Sub.tryTimer dispatch Double.NaN false Increment))
                        check "Sub.tryTimer preserves a stale Raven error"
                            (ignore (Error.getLast ())
                             Raven.Raw.Rwidget_set_tooltip(
                                 Raven.Raw.R_INVALID_ID, "elmish.stale.timer")
                             let result = Sub.tryTimer dispatch Double.NaN false Increment
                             let stalePreserved =
                                 match Error.getLast () with
                                 | Some error ->
                                     error.Code = ErrorCode.Known Error.ErrorInvalidId
                                 | None -> false
                             invalidIs Error.ErrorInvalidValue result && stalePreserved)
                        check "Sub.tryTimer accepts a zero interval"
                            (match Sub.tryTimer dispatch 0.0 false Increment with
                             | Ok subscription ->
                                 subscription.Dispose()
                                 true
                             | Error _ -> false)
                        check "Sub.tryTimer returns a subscription on success"
                            (match Sub.tryTimer dispatch 10.0 false Increment with
                             | Ok subscription ->
                                 subscription.Dispose()
                                 true
                             | Error _ -> false)
                        check "Sub.tryTimer negative interval off the UI thread returns ErrorInvalidValue"
                            (let result =
                                System.Threading.Tasks.Task.Run(fun () ->
                                    Sub.tryTimer dispatch -1.0 false Increment).Result
                             invalidIs Error.ErrorInvalidValue result)
                        check "Sub.tryTimer NaN interval off the UI thread returns ErrorInvalidValue"
                            (let result =
                                System.Threading.Tasks.Task.Run(fun () ->
                                    Sub.tryTimer dispatch Double.NaN false Increment).Result
                             invalidIs Error.ErrorInvalidValue result)
                        check "Sub.tryTimer zero interval off the UI thread returns ErrorWrongThread"
                            (let result =
                                System.Threading.Tasks.Task.Run(fun () ->
                                    Sub.tryTimer dispatch 0.0 false Increment).Result
                             invalidIs Error.ErrorWrongThread result)
                        check "Sub.tryTimer from another thread returns ErrorWrongThread"
                            (let result =
                                System.Threading.Tasks.Task.Run(fun () ->
                                    Sub.tryTimer dispatch 10.0 false Increment).Result
                             invalidIs Error.ErrorWrongThread result)
                        check "Sub.tryTimer guard preserves a stale Raven error"
                            (ignore (Error.getLast ())
                             Raven.Raw.Rwidget_set_tooltip(
                                 Raven.Raw.R_INVALID_ID, "elmish.stale.thread")
                             let result =
                                 System.Threading.Tasks.Task.Run(fun () ->
                                     Sub.tryTimer dispatch 10.0 false Increment).Result
                             let stalePreserved =
                                 match Error.getLast () with
                                 | Some error ->
                                     error.Code = ErrorCode.Known Error.ErrorInvalidId
                                 | None -> false
                             invalidIs Error.ErrorWrongThread result && stalePreserved)
                        check "Sub.timer from another thread raises"
                            (System.Threading.Tasks.Task.Run(fun () ->
                                try
                                    Sub.timer dispatch 10.0 false Increment |> ignore
                                    false
                                with :? InvalidOperationException -> true).Result))))

            runTest "Sub.tryTimer fires and disposal stops it" (fun () ->
                withTestWindow (fun window ->
                    withRoot window (fun root ->
                        let received = ResizeArray<Msg>()
                        let dispatch : Dispatch<Msg> = fun message -> received.Add message
                        let oneShot =
                            match Sub.tryTimer dispatch 0.005 false (Faulted "once") with
                            | Ok subscription -> subscription
                            | Error error -> failwith (Error.toString error)
                        let deadline = DateTime.UtcNow.AddSeconds 2.0
                        while received.Count = 0 && DateTime.UtcNow < deadline do
                            Core.waitFrame 0.01 |> ignore
                        Core.waitFrame 0.01 |> ignore
                        check "one-shot timer fires once with its message"
                            (received.Count = 1 && received[0] = Faulted "once")
                        oneShot.Dispose()
                        oneShot.Dispose()
                        let afterOneShot = received.Count
                        let pauseUntil = DateTime.UtcNow.AddMilliseconds 50.0
                        while DateTime.UtcNow < pauseUntil do
                            Thread.Sleep 2
                            Core.waitFrame 0.005 |> ignore
                        check "disposing a one-shot timer is idempotent and inert"
                            (received.Count = afterOneShot)

                        let repeatingMessages = ResizeArray<Msg>()
                        let repeatingDispatch : Dispatch<Msg> =
                            fun message -> repeatingMessages.Add message
                        let repeating =
                            match Sub.tryTimer repeatingDispatch 0.005 true Increment with
                            | Ok subscription -> subscription
                            | Error error -> failwith (Error.toString error)
                        let repeatDeadline = DateTime.UtcNow.AddSeconds 2.0
                        while repeatingMessages.Count < 2
                              && DateTime.UtcNow < repeatDeadline do
                            Core.waitFrame 0.01 |> ignore
                        check "repeating timer fires repeatedly"
                            (repeatingMessages.Count >= 2
                             && repeatingMessages |> Seq.forall ((=) Increment))
                        repeating.Dispose()
                        repeating.Dispose()
                        let afterRepeating = repeatingMessages.Count
                        let stopUntil = DateTime.UtcNow.AddMilliseconds 50.0
                        while DateTime.UtcNow < stopUntil do
                            Thread.Sleep 2
                            Core.waitFrame 0.005 |> ignore
                        check "disposing a repeating timer stops further fires"
                            (repeatingMessages.Count = afterRepeating))))

            runTest "Sub.timer off-thread dispose fails without poisoning retry" (fun () ->
                withTestWindow (fun window ->
                    withRoot window (fun root ->
                        let messages = ResizeArray<Msg>()
                        let dispatch : Dispatch<Msg> = fun message -> messages.Add message
                        let timer =
                            match Sub.tryTimer dispatch 0.005 true Increment with
                            | Ok subscription -> subscription
                            | Error error -> failwith (Error.toString error)
                        let deadline = DateTime.UtcNow.AddSeconds 2.0
                        while messages.Count < 2 && DateTime.UtcNow < deadline do
                            Core.waitFrame 0.01 |> ignore
                        check "repeating timer fires before failed dispose"
                            (messages.Count >= 2)
                        let mutable offThreadError : exn = null
                        let worker =
                            Thread(ThreadStart(fun () ->
                                try timer.Dispose()
                                with error -> offThreadError <- error))
                        worker.Start()
                        worker.Join()
                        check "off-thread timer dispose fails on the UI-thread guard"
                            (match offThreadError with
                             | :? InvalidOperationException -> true
                             | _ -> false)
                        let afterFail = messages.Count
                        let resumeDeadline = DateTime.UtcNow.AddSeconds 2.0
                        while messages.Count = afterFail
                              && DateTime.UtcNow < resumeDeadline do
                            Core.waitFrame 0.01 |> ignore
                        check "failed off-thread dispose leaves the timer running"
                            (messages.Count > afterFail)
                        timer.Dispose()
                        timer.Dispose()
                        let stoppedAt = messages.Count
                        let stopUntil = DateTime.UtcNow.AddMilliseconds 60.0
                        while DateTime.UtcNow < stopUntil do
                            Thread.Sleep 2
                            Core.waitFrame 0.005 |> ignore
                        check "UI-thread retry stops timer after failed off-thread dispose"
                            (messages.Count = stoppedAt))))

            runTest "live subscription keeps the old binding until resubscribe succeeds" (fun () ->
                withTestWindow (fun window ->
                    withRoot window (fun root ->
                        let first = addChild root WidgetType.Button "refresh.button"
                        pump ()
                        let reference = WidgetRef(window, "refresh.button")
                        let mutable failNext = false
                        let mutable disposedCount = 0
                        let live =
                            Sub.TestHooks.live reference (fun _ ->
                                if failNext then failwith "resubscribe failed"
                                { new IDisposable with
                                    member _.Dispose() = disposedCount <- disposedCount + 1 })
                        let liveInterface = live :?> ILiveSubscription
                        Widget.destroy first
                        let _second = addChild root WidgetType.Button "refresh.button"
                        pump ()
                        failNext <- true
                        let refreshRaised =
                            try
                                liveInterface.Refresh()
                                false
                            with _ -> true
                        check "failed resubscribe surfaces to the host/caller"
                            refreshRaised
                        check "failed resubscribe keeps the old binding"
                            (disposedCount = 0)
                        failNext <- false
                        liveInterface.Refresh()
                        check "successful resubscribe replaces and disposes the old binding"
                            (disposedCount = 1)
                        live.Dispose()
                        check "disposing the live subscription releases the new binding"
                            (disposedCount = 2))))

            runTest "reentrant dispatch from Update and commands stays queued in order" (fun () ->
                withTestWindow (fun window ->
                    withRoot window (fun root ->
                        let _label = addChild root WidgetType.Label "order.label"
                        pump ()
                        let order = ResizeArray<int>()
                        let mutable dispatch : Dispatch<Msg> = Unchecked.defaultof<_>
                        let program : Raven.Elmish.RavenProgram<int, Msg> =
                            { Init = (fun () -> 0, Elmish.Cmd.none)
                              Update = (fun message count ->
                                  match message with
                                  | BackgroundDone value ->
                                      order.Add value
                                      if value = 0 then
                                          // Synchronous dispatch inside Update is
                                          // queued, as is the command effect run
                                          // after View.
                                          dispatch (BackgroundDone 1)
                                          count + 1,
                                          Elmish.Cmd.ofEffect (fun dispatch ->
                                              dispatch (BackgroundDone 2))
                                      elif value = 1 then
                                          dispatch (BackgroundDone 3)
                                          count + 1, Elmish.Cmd.none
                                      else count + 1, Elmish.Cmd.none
                                  | _ -> count, Elmish.Cmd.none)
                              View = (fun _ dispatchFromView -> dispatch <- dispatchFromView)
                              Subscribe = (fun dispatch scope ->
                                  scope.Add(Sub.action dispatch "test.order" (BackgroundDone 0))) }
                        let host = Host.start program
                        Action.fire "test.order"
                        Host.step host
                        check "reentrant dispatch from Update and command keeps FIFO order"
                            (List.ofSeq order = [ 0; 1; 2; 3 ])
                        check "queued messages updated the model"
                            (Host.model host = 4)
                        Host.stop host |> ignore)))

            runTest "multiple hosts keep separate binding caches" (fun () ->
                withTestWindow (fun window ->
                    withRoot window (fun root ->
                        let first = addChild root WidgetType.Label "host1.label"
                        let second = addChild root WidgetType.Label "host2.label"
                        pump ()
                        let firstRef = WidgetRef(window, "host1.label")
                        let secondRef = WidgetRef(window, "host2.label")
                        let fallbackRef = WidgetRef(window, "host2.label")
                        Bindings.clear ()
                        Bindings.apply [ Text(fallbackRef, fun () -> "fallback") ] ()
                        check "standalone fallback cache primed"
                            (Bindings.cacheCount () = 1)
                        let makeProgram (reference: WidgetRef) (text: string) =
                            { Init = (fun () -> 0, Elmish.Cmd.none)
                              Update = (fun _ count -> count, Elmish.Cmd.none)
                              View = (fun count _ ->
                                  Bindings.apply [ Text(reference, fun _ -> text + string count) ] count)
                              Subscribe = (fun _ _ -> ()) } : Raven.Elmish.RavenProgram<int, Msg>
                        let host1 = Host.start (makeProgram firstRef "one")
                        let host2 = Host.start (makeProgram secondRef "two")
                        check "both hosts prime their own caches"
                            (Host.bindingsCount host1 > 0 && Host.bindingsCount host2 > 0)
                        Host.stop host1 |> ignore
                        check "stopping one host clears only its cache"
                            (Host.bindingsCount host1 = 0
                             && Host.bindingsCount host2 > 0
                             && Bindings.cacheCount () = 1)
                        Controls.labelSetText second "manual"
                        Bindings.apply [ Text(fallbackRef, fun () -> "fallback") ] ()
                        check "stopping a host leaves the standalone fallback cache intact"
                            (Bindings.cacheCount () = 1
                             && Controls.labelGetText second = "manual")
                        Host.step host2
                        check "the other host's cache still skips unchanged writes"
                            (Controls.labelGetText second = "manual")
                        Host.stop host2 |> ignore
                        check "stopping the second host clears its cache"
                            (Host.bindingsCount host2 = 0
                             && Bindings.cacheCount () = 1)
                        Bindings.clear ()
                        check "standalone fallback cleared explicitly"
                            (Bindings.cacheCount () = 0)
                        check "both labels were written independently"
                            (Controls.labelGetText first = "one0"
                             && Controls.labelGetText second = "manual"))))

            runTest "dropped WidgetRefs leave the fallback cache" (fun () ->
                withTestWindow (fun window ->
                    withRoot window (fun root ->
                        let label = addChild root WidgetType.Label "weak.label"
                        pump ()
                        let weak = primeWeakReference window
                        check "fallback cache primed" (Bindings.cacheCount () = 1)
                        GC.Collect()
                        GC.WaitForPendingFinalizers()
                        GC.Collect()
                        let mutable found = Unchecked.defaultof<WidgetRef>
                        let alive = weak.TryGetTarget(&found)
                        check "dropped WidgetRef is not retained by the cache" (not alive)
                        Bindings.apply [ Text(WidgetRef(window, "weak.label"), fun () -> "next") ] ()
                        check "a fresh ref writes after collection"
                            (Controls.labelGetText label = "next")
                        Bindings.clear ())))

            runTest "concurrent worker dispatch updates the host on the UI thread" (fun () ->
                withTestWindow (fun window ->
                    withRoot window (fun root ->
                        let _label = addChild root WidgetType.Label "threads.label"
                        pump ()
                        let uiThread = Environment.CurrentManagedThreadId
                        let mutable updates = 0
                        let mutable offThreadUpdates = 0
                        let mutable dispatch : Dispatch<Msg> = Unchecked.defaultof<_>
                        let program : Raven.Elmish.RavenProgram<int, Msg> =
                            { Init = (fun () -> 0, Elmish.Cmd.none)
                              Update = (fun message count ->
                                  match message with
                                  | Increment ->
                                      updates <- updates + 1
                                      if Environment.CurrentManagedThreadId <> uiThread then
                                          offThreadUpdates <- offThreadUpdates + 1
                                      count + 1, Elmish.Cmd.none
                                  | _ -> count, Elmish.Cmd.none)
                              View = (fun _ _ -> ())
                              Subscribe = (fun d _ -> dispatch <- d) }
                        let host = Host.start program
                        use start = new ManualResetEventSlim(false)
                        let mutable workerErrors = 0
                        let workers =
                            [ for _ in 1 .. 4 ->
                                Thread(ThreadStart(fun () ->
                                    try
                                        start.Wait()
                                        for _ in 1 .. 25 do
                                            dispatch Increment
                                    with _ ->
                                        Interlocked.Increment(&workerErrors) |> ignore)) ]
                        for worker in workers do worker.Start()
                        start.Set()
                        let deadline = DateTime.UtcNow.AddSeconds 5.0
                        while updates < 100 && DateTime.UtcNow < deadline do
                            Host.step host
                            if updates < 100 then Thread.Sleep 1
                        for worker in workers do worker.Join()
                        while updates < 100 && DateTime.UtcNow < deadline do
                            Host.step host
                            if updates < 100 then Thread.Sleep 1
                        check "worker dispatch delivers every message"
                            (updates = 100 && workerErrors = 0)
                        check "worker dispatch applies updates on the UI thread"
                            (offThreadUpdates = 0)
                        check "worker dispatch leaves the model consistent"
                            (Host.model host = 100)
                        Host.stop host |> ignore)))

            runTest "live subscription refresh failure surfaces from Host.step" (fun () ->
                withTestWindow (fun window ->
                    withRoot window (fun root ->
                        let button = addChild root WidgetType.Button "gone.button"
                        pump ()
                        let reference = WidgetRef(window, "gone.button")
                        let program : Raven.Elmish.RavenProgram<int, Msg> =
                            { Init = (fun () -> 0, Elmish.Cmd.none)
                              Update = (fun _ count -> count, Elmish.Cmd.none)
                              View = (fun _ _ -> ())
                              Subscribe = (fun dispatch scope ->
                                  scope.Add(Sub.buttonClicked dispatch reference Increment)) }
                        let host = Host.start program
                        Widget.destroy button
                        let failed =
                            try
                                Host.step host
                                false
                            with _ -> true
                        check "missing live widget surfaces from Host.step" failed
                        let stopped =
                            try
                                Host.step host
                                false
                            with :? InvalidOperationException -> true
                        check "failed refresh stops the host" stopped)))
        finally
            Core.shutdown ()

        runTest "Sub.tryTimer before init returns ErrorInvalidOperation" (fun () ->
            let dispatch : Dispatch<Msg> = fun _ -> ()
            let invalidIs (code: Raven.Types.Error)
                (result: Result<IDisposable, RavenError>) =
                match result with
                | Error error -> error.Code = ErrorCode.Known code
                | Ok subscription ->
                    subscription.Dispose()
                    false
            check "Sub.tryTimer negative interval before init returns ErrorInvalidValue"
                (invalidIs Error.ErrorInvalidValue
                    (Sub.tryTimer dispatch -1.0 false Increment))
            check "Sub.tryTimer NaN interval before init returns ErrorInvalidValue"
                (invalidIs Error.ErrorInvalidValue
                    (Sub.tryTimer dispatch Double.NaN false Increment))
            check "Sub.tryTimer zero interval before init returns ErrorInvalidOperation"
                (invalidIs Error.ErrorInvalidOperation
                    (Sub.tryTimer dispatch 0.0 false Increment))
            check "Sub.tryTimer before init returns ErrorInvalidOperation"
                (invalidIs Error.ErrorInvalidOperation
                    (Sub.tryTimer dispatch 10.0 false Increment))
            let timerRaised =
                try
                    Sub.timer dispatch 10.0 false Increment |> ignore
                    false
                with :? InvalidOperationException -> true
            check "Sub.timer before init raises InvalidOperationException" timerRaised)

        if failures = 0 then
            Console.WriteLine("raven Elmish tests: all checks passed")
            0
        else
            Console.Error.WriteLine($"raven Elmish tests: {failures} failure(s)")
            1
