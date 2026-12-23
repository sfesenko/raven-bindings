namespace Raven.Elmish

open System
open System.Collections.Concurrent
open Raven

/// An Elmish programme driven by [Host]. [View] writes the model into the
/// widgets, usually with [Bindings.apply]; [Subscribe] adds subscriptions to
/// the host-owned [SubscriptionScope] and the host disposes them when it stops
/// or when starting fails.
[<System.Diagnostics.DebuggerDisplay("{ToString()}")>]
type RavenProgram<'Model, 'Msg> =
    { Init : unit -> 'Model * Elmish.Cmd<'Msg>
      Update : 'Msg -> 'Model -> 'Model * Elmish.Cmd<'Msg>
      View : 'Model -> Dispatch<'Msg> -> unit
      Subscribe : Dispatch<'Msg> -> SubscriptionScope -> unit }
    override _.ToString() =
        "RavenProgram { Init = <function>; Update = <function>; View = <function>; Subscribe = <function> }"

/// Compatibility alias for [RavenProgram].
type Program<'Model, 'Msg> = RavenProgram<'Model, 'Msg>

/// Opaque to applications: start it with [Host.start] or [Host.run], drive it
/// with [Host.step], read its model with [Host.model], and release its
/// subscriptions with [Host.stop].
[<Sealed>]
type HostState<'Model, 'Msg> internal
        (program: RavenProgram<'Model, 'Msg>,
         initialModel: 'Model) =
    let queue = ConcurrentQueue<'Msg>()
    let mutable model = initialModel
    let mutable subscriptions = SubscriptionScope()
    let mutable stopped = false
    let mutable viewDepth = 0
    let mutable viewThreadId = -1
    let bindings = BindingsCache()

    member internal _.Program = program
    member internal _.Queue = queue
    member internal _.Bindings = bindings

    member internal _.GetModel() = model
    member internal _.SetModel(value: 'Model) = model <- value

    member internal _.GetSubscriptions() = subscriptions
    member internal _.SetSubscriptions(value: SubscriptionScope) = subscriptions <- value

    member internal _.IsStopped = stopped
    member internal _.MarkStopped() = stopped <- true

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
        let previous = Bindings.enterScope host.Bindings
        try host.Program.View model dispatch
        finally
            Bindings.leaveScope previous
            host.LeaveView()

    /// Applies the initial view and subscriptions and starts the initial
    /// commands. Call on the UI thread. If an exception escapes [Init], [View],
    /// [Subscribe] or command setup, every subscription already added is
    /// disposed, the host's binding cache is cleared and the exception
    /// propagates. Command effects are run through ElmishCommandRunner.run,
    /// which catches and logs each effect exception, so a command effect fault
    /// is isolated and does not fail start.
    let start (program: RavenProgram<'Model, 'Msg>) : HostState<'Model, 'Msg> =
        let scope = SubscriptionScope()
        let mutable host : HostState<'Model, 'Msg> option = None
        try
            let initialModel, initialCommands = program.Init()
            let created = HostState(program, initialModel)
            host <- Some created
            created.SetSubscriptions scope
            let dispatch : Dispatch<'Msg> = fun message -> created.Send message
            runView created initialModel dispatch
            ElmishCommandRunner.run dispatch initialCommands
            program.Subscribe dispatch scope
            scope.Close()
            created
        with _ ->
            match host with
            | Some created -> created.Bindings.Clear()
            | None -> ()
            scope.DisposeAll()
            reraise ()

    /// Returns the model the host currently holds. The host owns the value:
    /// read it on the UI thread after [start] or [step], and do not mutate it.
    let model (host: HostState<'Model, 'Msg>) : 'Model = host.GetModel()

    let internal bindingsCount (host: HostState<'Model, 'Msg>) : int =
        host.Bindings.Count

    let private release (host: HostState<'Model, 'Msg>) =
        if not host.IsStopped then
            host.MarkStopped()
            let current = host.GetSubscriptions()
            host.SetSubscriptions(SubscriptionScope())
            current.DisposeAll()
            host.Bindings.Clear()

    /// Drains the dispatch queue on the UI thread, runs [Update] and [View]
    /// for every message, runs the returned commands, then pumps one frame.
    /// Never blocks. Calling [step] after [stop] raises
    /// InvalidOperationException. An [Update], [View] or live-subscription
    /// refresh exception (or any other exception during the step) stops the
    /// host: it disposes the subscriptions, clears the binding cache and
    /// propagates, so later [step] calls raise InvalidOperationException.
    /// Command effect exceptions are caught, logged and isolated by
    /// ElmishCommandRunner.run and do not fail the step.
    let step (host: HostState<'Model, 'Msg>) : unit =
        if host.IsStopped then
            raise (InvalidOperationException("Raven.Elmish: the host has been stopped"))
        try
            host.GetSubscriptions().Refresh()
            let dispatch : Dispatch<'Msg> = fun message -> host.Send message
            let mutable message = Unchecked.defaultof<'Msg>
            while host.Queue.TryDequeue(&message) do
                let model, commands =
                    host.Program.Update message (host.GetModel())
                host.SetModel model
                runView host model dispatch
                ElmishCommandRunner.run dispatch commands
            Core.drawFrame () |> ignore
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
    let run (program: RavenProgram<'Model, 'Msg>) : int =
        let host = start program
        try
            while Core.waitFrame -1.0 do
                step host
            stop host
        with _ ->
            stop host |> ignore
            reraise ()
