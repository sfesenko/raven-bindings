module Raven.Elmish.Tests

open System
open System.Threading
open Raven
open Raven.Types
open Raven.Elmish

let mutable failures = 0

let check name condition =
    if condition then
        printfn "ok   %s" name
    else
        failures <- failures + 1
        eprintfn "FAIL %s" name

let runTest name (body: unit -> unit) =
    try body ()
    with error ->
        failures <- failures + 1
        eprintfn "FAIL %s: %s" name error.Message

let pump () =
    Core.drawFrame() |> ignore
    Core.waitFrame 0.0 |> ignore

let withTestWindow (body: Window -> unit) =
    match Window.create "elmish-test" 480 320 WindowFlags.Default with
    | Error error ->
        eprintfn "FAIL test window: %s" (Error.toString error)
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

type Model =
    { Count : int
      Slider : float32 }

type Msg =
    | Increment
    | SetSlider of float32
    | SliderChanged of float32
    | BackgroundDone of int

type Form =
    { Text : string
      Enabled : bool
      Visible : bool
      Checked : bool }

let initialModel = { Count = 0; Slider = 0.0f }

[<EntryPoint>]
let main _ =
    match Core.init { Core.defaultInitDesc with
                        Backend = Backend.Null
                        Headless = true
                        WorkerThreads = 0 } with
    | Error error ->
        eprintfn "cannot start Raven: %s" (Error.toString error)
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
                        let program : Raven.Elmish.Program<int, Msg> =
                            { Init = (fun () -> 0, Elmish.Cmd.none)
                              Update = (fun message count ->
                                  match message with
                                  | Increment -> count + 1, Elmish.Cmd.none
                                  | _ -> count, Elmish.Cmd.none)
                              View = (fun count _ ->
                                  lastModel <- count
                                  Bindings.apply [ Text(labelRef, string) ] count)
                              Subscribe = (fun dispatch ->
                                  [ Sub.buttonClicked dispatch buttonRef Increment ]) }
                        let host = Host.start program
                        pump ()
                        check "initial model" (lastModel = 0)
                        check "initial label" (Controls.labelGetText label = "0")
                        Testing.testClick button |> ignore
                        Host.step host |> ignore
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

            runTest "worker command" (fun () ->
                withTestWindow (fun window ->
                    let uiThread = Environment.CurrentManagedThreadId
                    let mutable lastModel = initialModel
                    let mutable updateThread = -1
                    let mutable workerThread = -1
                    let program : Raven.Elmish.Program<Model, Msg> =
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
                          Subscribe = (fun _ -> []) }
                    let mutable host = Host.start program
                    let mutable attempts = 0
                    while lastModel.Count = 0 && attempts < 1000 do
                        Thread.Sleep 2
                        host <- Host.step host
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
                        let program : Raven.Elmish.Program<Model, Msg> =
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
                              Subscribe = (fun dispatch ->
                                  [ Sub.sliderChanged dispatch sliderRef SliderChanged
                                    Sub.action dispatch "test.setSlider" (SetSlider 0.75f) ]) }
                        let host = Host.start program
                        pump ()
                        check "initial slider value applied"
                            (abs (Controls.sliderGetValue slider - 0.5f) < 0.0001f)
                        check "programmatic slider set does not notify"
                            (sliderMessages = 0)
                        Action.fire "test.setSlider"
                        Host.step host |> ignore
                        check "model value is applied to the slider"
                            (abs (Controls.sliderGetValue slider - 0.75f) < 0.0001f)
                        check "binding a new value does not notify" (sliderMessages = 0)
                        // A slider steps on the arrow keys; a wheel is not a
                        // slider input in this revision, so one Right press is
                        // the one-step user gesture.
                        let beforeStep = sliderMessages
                        Testing.testKey (WidgetTarget slider) Key.Right (enum<Modifier> 0) |> ignore
                        Host.step host |> ignore
                        check "one slider step delivers exactly one user message"
                            (beforeStep = 0 && sliderMessages = 1)
                        let afterStep = sliderMessages
                        // The view writes the new model back into the slider; a
                        // programmatic set must not echo another message.
                        Host.step host |> ignore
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
                        let program : Raven.Elmish.Program<int, Msg> =
                            { Init = (fun () -> 0, Elmish.Cmd.none)
                              Update = (fun message model ->
                                  match message with
                                  | Increment ->
                                      lastModel <- model + 1
                                      lastModel, Elmish.Cmd.none
                                  | _ -> model, Elmish.Cmd.none)
                              View = (fun _ _ -> ())
                              Subscribe = (fun dispatch ->
                                  [ Sub.buttonClicked dispatch buttonRef Increment ]) }
                        let host = Host.start program
                        Host.step host |> ignore
                        Widget.destroy first
                        let replacement = addChild root WidgetType.Button "live.button"
                        pump ()
                        // The host refreshes live subscriptions before the
                        // event is sent.
                        Host.step host |> ignore
                        Testing.testClick replacement |> ignore
                        Host.step host |> ignore
                        check "button subscription follows a live reload" (lastModel = 1))))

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
                        let program : Raven.Elmish.Program<int, Msg> =
                            { Init = (fun () -> 0, Elmish.Cmd.none)
                              Update = (fun message count ->
                                  match message with
                                  | Increment -> count + 1, Elmish.Cmd.none
                                  | _ -> count, Elmish.Cmd.none)
                              View = (fun count _ -> lastModel <- count)
                              Subscribe = (fun dispatch ->
                                  [ Sub.buttonClicked dispatch buttonRef Increment
                                    tracked ]) }
                        let host = Host.start program
                        pump ()
                        check "subscriptions are live before stop" (not disposed)
                        let first = Host.stop host
                        check "host.stop disposes subscriptions" disposed
                        check "host.stop returns the exit code"
                            (first = Core.getExitCode())
                        check "host.stop is repeatable" (Host.stop host = first)
                        Testing.testClick button |> ignore
                        Host.step host |> ignore
                        check "stopped host receives no button messages"
                            (lastModel = 0))))

            runTest "update exception releases subscriptions" (fun () ->
                withTestWindow (fun window ->
                    let mutable disposed = false
                    let tracked =
                        { new IDisposable with
                            member _.Dispose() = disposed <- true }
                    let program : Raven.Elmish.Program<int, Msg> =
                        { Init = (fun () -> 0, Elmish.Cmd.none)
                          Update = (fun _ _ -> failwith "update failure")
                          View = (fun _ _ -> ())
                          Subscribe = (fun dispatch ->
                              [ Sub.action dispatch "test.boom" Increment
                                tracked ]) }
                    let host = Host.start program
                    Action.fire "test.boom"
                    let mutable propagated = false
                    try
                        Host.step host |> ignore
                    with _ ->
                        propagated <- true
                    check "update exception propagates" propagated
                    check "update exception releases subscriptions" disposed
                    check "stopped host still returns an exit code"
                        (Host.stop host = Core.getExitCode())))
        finally
            Core.shutdown ()

        if failures = 0 then
            printfn "raven Elmish tests: all checks passed"
            0
        else
            eprintfn "raven Elmish tests: %d failure(s)" failures
            1
