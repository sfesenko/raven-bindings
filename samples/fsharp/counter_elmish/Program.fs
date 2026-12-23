module CounterElmish.Program

open System
open System.IO
open Elmish
open Raven
open Raven.Types
open Raven.Elmish

[<System.Diagnostics.DebuggerDisplay("{ToString()}")>]
type Model =
    { Count : int
      Volume : float32
      WorkerRanOn : int
      WorkerAppliedOn : int
      SliderMessages : int }
    override this.ToString() =
        "Model { Count = " + this.Count.ToString()
        + "; Volume = " + this.Volume.ToString()
        + "; WorkerRanOn = " + this.WorkerRanOn.ToString()
        + "; WorkerAppliedOn = " + this.WorkerAppliedOn.ToString()
        + "; SliderMessages = " + this.SliderMessages.ToString() + " }"

[<System.Diagnostics.DebuggerDisplay("{ToString()}")>]
type Msg =
    | Increment
    | SetVolume of float32
    | SliderChanged of float32
    | WorkerDone of int
    override this.ToString() =
        match this with
        | Increment -> "Increment"
        | SetVolume value -> "SetVolume(" + value.ToString() + ")"
        | SliderChanged value -> "SliderChanged(" + value.ToString() + ")"
        | WorkerDone thread -> "WorkerDone(" + thread.ToString() + ")"

let private initialModel =
    { Count = 0
      Volume = 0.5f
      WorkerRanOn = -1
      WorkerAppliedOn = -1
      SliderMessages = 0 }

let init () =
    initialModel,
    Cmd.OfAsync.perform
        (fun () -> async { return Environment.CurrentManagedThreadId })
        ()
        WorkerDone

let update (message: Msg) (model: Model) : Model * Cmd<Msg> =
    match message with
    | Increment ->
        { model with Count = model.Count + 1 }, Cmd.none
    | SetVolume value ->
        { model with Volume = value }, Cmd.none
    | SliderChanged value ->
        { model with
            Volume = value
            SliderMessages = model.SliderMessages + 1 },
        Cmd.none
    | WorkerDone thread ->
        { model with
            WorkerRanOn = thread
            WorkerAppliedOn = Environment.CurrentManagedThreadId },
        Cmd.none

let private view (mounted: Ui) : Model -> Dispatch<Msg> -> unit =
    let bindings : Binding<Model> list =
        [ Text(mounted.Count, fun value -> string value.Count)
          SliderValue(mounted.Volume, fun value -> value.Volume)
          Text(mounted.Status, fun _ -> "ready") ]

    fun model _dispatch -> Bindings.apply bindings model

let private subscribe (mounted: Ui) (dispatch: Dispatch<Msg>) (scope: SubscriptionScope) =
    scope.Add(Sub.buttonClicked dispatch mounted.Increment Increment)
    scope.Add(Sub.sliderChanged dispatch mounted.Volume SliderChanged)
    scope.Add(Sub.action dispatch "counter.setVolume" (SetVolume 0.75f))

let createProgram (mounted: Ui) : RavenProgram<Model, Msg> =
    { Init = init
      Update = update
      View = view mounted
      Subscribe = subscribe mounted }

let private runTests (mounted: Ui) =
    let failures = ref 0

    let check name condition =
        if condition then
            Console.WriteLine($"ok   {name}")
        else
            Console.Error.WriteLine($"FAIL {name}")
            failures.Value <- failures.Value + 1

    let increment = mounted.Increment.Get()
    let slider = mounted.Volume.Get()
    let uiThread = Environment.CurrentManagedThreadId
    let host = Host.start (createProgram mounted)
    let currentModel () = Host.model host

    let pumpUntil predicate =
        let deadline = DateTime.UtcNow.AddSeconds(5.0)
        while not (predicate ()) && DateTime.UtcNow < deadline do
            Host.step host
            Core.waitFrame 0.01 |> ignore
        predicate ()

    Host.step host
    Testing.testClick increment |> ignore
    Host.step host
    Testing.testClick increment |> ignore
    Host.step host
    check "two clicks count two" ((currentModel ()).Count = 2)
    check "the label shows the model" (Controls.labelGetText (mounted.Count.Get()) = "2")

    Widget.focus increment
    Bindings.apply [ Text(mounted.Status, fun _ -> "unrelated") ] (currentModel ())
    check "an unrelated text binding keeps focus" (Widget.isFocused increment)

    let messagesBefore = (currentModel ()).SliderMessages
    Action.fire "counter.setVolume"
    Host.step host
    check "a model slider value does not echo a message"
        ((currentModel ()).SliderMessages = messagesBefore)
    Testing.testDrag slider 40.0f 0.0f |> ignore
    Host.step host
    check "a user slider change delivers a message"
        ((currentModel ()).SliderMessages > messagesBefore)

    check "the background command completes"
        (pumpUntil (fun () -> (currentModel ()).WorkerRanOn >= 0))
    check "the background command ran off the UI thread"
        ((currentModel ()).WorkerRanOn <> uiThread)
    check "the background message is applied on the UI thread"
        ((currentModel ()).WorkerAppliedOn = uiThread)

    Host.stop host |> ignore
    Testing.testClick increment |> ignore
    let stoppedStepRaised =
        try
            Host.step host
            false
        with :? InvalidOperationException -> true
    check "host.step after stop raises" stoppedStepRaised
    check "a stopped host receives no button messages" ((currentModel ()).Count = 2)

    if failures.Value = 0 then 0 else 1

[<EntryPoint>]
let main argv =
    let test = argv |> Array.contains "--test"
    let desc =
        { Core.defaultInitDesc with
            Backend = if test then Backend.Null else Backend.Default
            Headless = test }
    App.run desc (fun () ->
        let path = Path.Combine(AppContext.BaseDirectory, "ui.xml")
        match Window.createFromXmlFile path with
        | Error error ->
            Console.Error.WriteLine($"counter_elmish: cannot create the window: {Error.toString error}")
            1
        | Ok window ->
            match Ui.mount window with
            | Error missing ->
                let missingText = String.concat ", " missing
                Console.Error.WriteLine($"counter_elmish: ui.xml is missing: {missingText}")
                1
            | Ok mounted ->
                if test then runTests mounted
                else Host.run (createProgram mounted))
