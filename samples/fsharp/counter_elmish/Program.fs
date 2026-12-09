module CounterElmish.Program

open System
open System.IO
open System.Threading
open Elmish
open Raven
open Raven.Types
open Raven.Elmish

type Model =
    { Count : int
      Volume : float32
      WorkerRanOn : int
      WorkerAppliedOn : int
      SliderMessages : int }

type Msg =
    | Increment
    | SetVolume of float32
    | SliderChanged of float32
    | WorkerDone of int

let mutable private mountedUi : Ui voption = ValueNone

let private ui () =
    match mountedUi with
    | ValueSome value -> value
    | ValueNone -> failwith "the counter UI is not mounted"

let private initialModel =
    { Count = 0
      Volume = 0.5f
      WorkerRanOn = -1
      WorkerAppliedOn = -1
      SliderMessages = 0 }

let mutable private lastModel = initialModel

let init () =
    lastModel <- initialModel
    initialModel,
    Cmd.OfAsync.perform
        (fun () -> async { return Environment.CurrentManagedThreadId })
        ()
        WorkerDone

let update (message: Msg) (model: Model) : Model * Cmd<Msg> =
    match message with
    | Increment ->
        let next = { model with Count = model.Count + 1 }
        lastModel <- next
        next, Cmd.none
    | SetVolume value ->
        let next = { model with Volume = value }
        lastModel <- next
        next, Cmd.none
    | SliderChanged value ->
        let next =
            { model with
                Volume = value
                SliderMessages = model.SliderMessages + 1 }
        lastModel <- next
        next, Cmd.none
    | WorkerDone thread ->
        let next =
            { model with
                WorkerRanOn = thread
                WorkerAppliedOn = Environment.CurrentManagedThreadId }
        lastModel <- next
        next, Cmd.none

let view model _dispatch =
    let mounted = ui ()
    Bindings.apply
        [ Text(mounted.Count, fun value -> string value.Count)
          SliderValue(mounted.Volume, fun value -> value.Volume)
          Text(mounted.Status, fun _ -> "ready") ]
        model

let subscribe dispatch =
    let mounted = ui ()
    [ Sub.buttonClicked dispatch mounted.Increment Increment
      Sub.sliderChanged dispatch mounted.Volume SliderChanged
      Sub.action dispatch "counter.setVolume" (SetVolume 0.75f) ]

let program : Program<Model, Msg> =
    { Init = init
      Update = update
      View = view
      Subscribe = subscribe }

let private failures = ref 0

let private check name condition =
    if condition then
        printfn "ok   %s" name
    else
        eprintfn "FAIL %s" name
        failures.Value <- failures.Value + 1

let private runTests (_window : Window) (mounted : Ui) =
    let increment = mounted.Increment.Get()
    let slider = mounted.Volume.Get()
    let uiThread = Environment.CurrentManagedThreadId
    let host = Host.start program
    let pumpUntil predicate =
        let deadline = DateTime.UtcNow.AddSeconds(5.0)
        while not (predicate ()) && DateTime.UtcNow < deadline do
            Host.step host |> ignore
            Core.waitFrame 0.01 |> ignore
        predicate ()

    Host.step host |> ignore
    Testing.testClick increment |> ignore
    Host.step host |> ignore
    Testing.testClick increment |> ignore
    Host.step host |> ignore
    check "two clicks count two" (lastModel.Count = 2)
    check "the label shows the model" (Controls.labelGetText (mounted.Count.Get()) = "2")

    Widget.focus increment
    Bindings.apply [ Text(mounted.Status, fun _ -> "unrelated") ] lastModel
    check "an unrelated text binding keeps focus" (Widget.isFocused increment)

    let messagesBefore = lastModel.SliderMessages
    Action.fire "counter.setVolume"
    Host.step host |> ignore
    check "a model slider value does not echo a message"
        (lastModel.SliderMessages = messagesBefore)
    Testing.testDrag slider 40.0f 0.0f |> ignore
    Host.step host |> ignore
    check "a user slider change delivers a message"
        (lastModel.SliderMessages > messagesBefore)

    check "the background command completes"
        (pumpUntil (fun () -> lastModel.WorkerRanOn >= 0))
    check "the background command ran off the UI thread"
        (lastModel.WorkerRanOn <> uiThread)
    check "the background message is applied on the UI thread"
        (lastModel.WorkerAppliedOn = uiThread)

    Host.stop host |> ignore
    Testing.testClick increment |> ignore
    Host.step host |> ignore
    check "a stopped host receives no button messages" (lastModel.Count = 2)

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
            eprintfn "counter_elmish: cannot create the window: %s" (Error.toString error)
            1
        | Ok window ->
            match Ui.mount window with
            | Error missing ->
                eprintfn "counter_elmish: ui.xml is missing: %s" (String.concat ", " missing)
                1
            | Ok mounted ->
                mountedUi <- ValueSome mounted
                if test then runTests window mounted
                else Host.run program)
