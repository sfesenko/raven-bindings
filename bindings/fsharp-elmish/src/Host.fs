namespace Raven.Elmish

open System
open System.Collections.Concurrent
open Raven

/// An Elmish programme driven by [Host]. [View] writes the model into the
/// widgets, usually with [Bindings.apply]; [Subscribe] adds subscriptions to
/// the host-owned [SubscriptionScope] and the host disposes them when it stops
/// or when starting fails.
type Program<'Model, 'Msg> =
    { Init : unit -> 'Model * Elmish.Cmd<'Msg>
      Update : 'Msg -> 'Model -> 'Model * Elmish.Cmd<'Msg>
      View : 'Model -> Dispatch<'Msg> -> unit
      Subscribe : Dispatch<'Msg> -> SubscriptionScope -> unit }

/// Opaque to applications: start it with [Host.start] or [Host.run], drive it
/// with [Host.step], read its model with [Host.model], and release its
/// subscriptions with [Host.stop].
[<Sealed>]
type HostState<'Model, 'Msg> internal
        (program: Program<'Model, 'Msg>,
         initialModel: 'Model) =
    let queue = ConcurrentQueue<'Msg>()
    let mutable model = initialModel
    let mutable subscriptions = SubscriptionScope()
    let mutable stopped = false
    let mutable viewDepth = 0
    let mutable viewThreadId = -1

    member internal _.Program = program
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

    member internal this.Send (message: 'Msg) =
        if viewDepth > 0 && viewThreadId = System.Environment.CurrentManagedThreadId then
            raise (InvalidOperationException(
                "Raven.Elmish: Dispatch cannot be called synchronously from View; return a Cmd or dispatch from a command or callback instead"))
        queue.Enqueue message
        Core.wakeUp ()

    member internal _.EnterView() =
        viewThreadId <- System.Environment.CurrentManagedThreadId
        viewDepth <- viewDepth + 1

    member internal _.LeaveView() = viewDepth <- viewDepth - 1

/// The MVU loop over Raven's frame pump. Raven must be initialized and a
/// window must exist before [start] or [run] is called.
module Host =

    let private runView (host: HostState<'Model, 'Msg>) (model: 'Model)
            (dispatch: Dispatch<'Msg>) =
        host.EnterView()
        try host.Program.View model dispatch
        finally host.LeaveView()

    /// Applies the initial view and subscriptions and starts the initial
    /// commands. Call on the UI thread. If an exception escapes [Init], [View],
    /// [Subscribe] or command setup, every subscription already added is
    /// disposed, the binding cache is cleared and the exception propagates.
    /// Command effects are run through CommandRunner.run, which catches and
    /// logs each effect exception, so a command effect fault is isolated and
    /// does not fail start.
    let start (program: Program<'Model, 'Msg>) : HostState<'Model, 'Msg> =
        let scope = SubscriptionScope()
        try
            let initialModel, initialCommands = program.Init()
            let host = HostState(program, initialModel)
            host.Subscriptions <- scope
            let dispatch : Dispatch<'Msg> = fun message -> host.Send message
            runView host initialModel dispatch
            CommandRunner.run dispatch initialCommands
            program.Subscribe dispatch scope
            scope.Close()
            host
        with _ ->
            scope.DisposeAll()
            Bindings.clear()
            reraise ()

    /// Returns the model the host currently holds. The host owns the value:
    /// read it on the UI thread after [start] or [step], and do not mutate it.
    let model (host: HostState<'Model, 'Msg>) : 'Model = host.Model

    let private release (host: HostState<'Model, 'Msg>) =
        if not host.Stopped then
            host.Stopped <- true
            let current = host.Subscriptions
            host.Subscriptions <- SubscriptionScope()
            current.DisposeAll()
            Bindings.clear ()

    /// Drains the dispatch queue on the UI thread, runs [Update] and [View]
    /// for every message, runs the returned commands, then pumps one frame.
    /// Never blocks. Calling [step] after [stop] raises
    /// InvalidOperationException. An [Update] or [View] exception (or any other
    /// exception during the step) stops the host: it disposes the subscriptions,
    /// clears the binding cache and propagates, so later [step] calls raise
    /// InvalidOperationException. Command effect exceptions are caught, logged
    /// and isolated by CommandRunner.run and do not fail the step.
    let step (host: HostState<'Model, 'Msg>) : HostState<'Model, 'Msg> =
        if host.Stopped then
            raise (InvalidOperationException("Raven.Elmish: the host has been stopped"))
        try
            host.Subscriptions.Refresh()
            let dispatch : Dispatch<'Msg> = fun message -> host.Send message
            let mutable message = Unchecked.defaultof<'Msg>
            while host.Queue.TryDequeue(&message) do
                let model, commands = host.Program.Update message host.Model
                host.Model <- model
                runView host model dispatch
                CommandRunner.run dispatch commands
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
