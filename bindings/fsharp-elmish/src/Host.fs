namespace Raven.Elmish

open System
open System.Collections.Concurrent
open Raven

/// An Elmish programme driven by [Host]. [View] writes the model into the
/// widgets, usually with [Bindings.apply]; [Subscribe] creates subscriptions
/// with [Sub] and keeps them until the host stops.
type Program<'Model, 'Msg> =
    { Init : unit -> 'Model * Elmish.Cmd<'Msg>
      Update : 'Msg -> 'Model -> 'Model * Elmish.Cmd<'Msg>
      View : 'Model -> Dispatch<'Msg> -> unit
      Subscribe : Dispatch<'Msg> -> IDisposable list }

/// Opaque to applications: start it with [Host.start] or [Host.run], drive it
/// with [Host.step], read its model with [Host.model], and release its
/// subscriptions with [Host.stop].
[<Sealed>]
type HostState<'Model, 'Msg> internal
        (program: Program<'Model, 'Msg>,
         dispatch: Dispatch<'Msg>,
         queue: ConcurrentQueue<'Msg>,
         initialModel: 'Model) =
    let mutable model = initialModel
    let mutable subscriptions : IDisposable list = []
    let mutable stopped = false

    member internal _.Program = program
    member internal _.Dispatch = dispatch
    member internal _.Queue = queue

    member internal _.Model
        with get () = model
        and set value = model <- value

    member internal _.Subscriptions
        with get () = subscriptions
        and set value = subscriptions <- value

    member internal _.Stopped
        with get () = stopped
        and set value = stopped <- value

/// The MVU loop over Raven's frame pump. Raven must be initialized and a
/// window must exist before [start] or [run] is called.
module Host =

    /// Applies the initial view and subscriptions and starts the initial
    /// commands. Call on the UI thread.
    let start (program: Program<'Model, 'Msg>) : HostState<'Model, 'Msg> =
        let queue = ConcurrentQueue<'Msg>()
        let dispatch message =
            queue.Enqueue message
            Core.wakeUp ()
        let initialModel, initialCommands = program.Init()
        let host = HostState(program, dispatch, queue, initialModel)
        program.View initialModel dispatch
        Cmd.run dispatch initialCommands
        host.Subscriptions <- program.Subscribe dispatch
        host

    /// Returns the model the host currently holds. The host owns the value:
    /// read it on the UI thread after [start] or [step], and do not mutate it.
    let model (host: HostState<'Model, 'Msg>) : 'Model = host.Model

    let private release (host: HostState<'Model, 'Msg>) =
        if not host.Stopped then
            host.Stopped <- true
            let current = host.Subscriptions
            host.Subscriptions <- []
            for subscription in current do
                try
                    subscription.Dispose()
                with error ->
                    eprintfn "raven: Elmish subscription: %s" error.Message
            Bindings.clear ()

    let private refreshSubscriptions (host: HostState<'Model, 'Msg>) =
        for subscription in host.Subscriptions do
            match subscription with
            | :? ILiveSubscription as live ->
                live.Refresh()
            | _ -> ()

    /// Drains the dispatch queue on the UI thread, runs [Update] and [View]
    /// for every message, runs the returned commands, then pumps one frame.
    /// Never blocks. An [Update] or [View] exception releases the
    /// subscriptions and propagates.
    let step (host: HostState<'Model, 'Msg>) : HostState<'Model, 'Msg> =
        try
            refreshSubscriptions host
            let mutable message = Unchecked.defaultof<'Msg>
            while host.Queue.TryDequeue(&message) do
                let model, commands = host.Program.Update message host.Model
                host.Model <- model
                host.Program.View model host.Dispatch
                Cmd.run host.Dispatch commands
            Core.drawFrame () |> ignore
            host
        with _ ->
            release host
            reraise ()

    /// Disposes the subscriptions, then returns [Core.getExitCode]. Repeatable.
    let stop (host: HostState<'Model, 'Msg>) : int =
        release host
        Core.getExitCode ()

    /// Runs [start], steps until [Core.waitFrame -1.0] returns false, then
    /// stops. Returns the exit code. An exception from the programme stops the
    /// host and propagates, so [App.run] turns it into exit code 1.
    let run (program: Program<'Model, 'Msg>) : int =
        let host = start program
        try
            while Core.waitFrame -1.0 do
                step host |> ignore
            stop host
        with _ ->
            stop host |> ignore
            reraise ()
