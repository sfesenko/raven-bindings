namespace Raven.Elmish

open System
open Raven
open Raven.Types

/// A subscription whose widget can be replaced by a live reload; the host
/// asks it to refresh before each frame.
type internal ILiveSubscription =
    abstract Refresh : unit -> unit

/// Collects the subscriptions of one [Host]. [Host.start] hands it to
/// [Program.Subscribe]; a failure while subscribing still disposes everything
/// added before it.
[<Sealed>]
type SubscriptionScope internal () =
    let items = ResizeArray<IDisposable>()
    let gate = obj()
    let mutable closed = false
    let mutable disposed = false

    /// Adds a subscription to this host's lifetime.
    member _.Add(subscription: IDisposable) : unit =
        if isNull (box subscription) then
            invalidArg "subscription" "the subscription is null"
        let accepted =
            lock gate (fun () ->
                if closed then false
                else
                    items.Add subscription
                    true)
        if not accepted then begin
            subscription.Dispose()
            raise (InvalidOperationException(
                "Raven.Elmish subscriptions can only be added during Program.Subscribe"))
        end

    member internal this.Close() =
        lock gate (fun () -> closed <- true)

    member internal this.Refresh() =
        let snapshot = lock gate (fun () -> items.ToArray())
        for subscription in snapshot do
            match subscription with
            | :? ILiveSubscription as live -> live.Refresh()
            | _ -> ()

    member internal this.DisposeAll() =
        let pending =
            lock gate (fun () ->
                if disposed then [||]
                else
                    disposed <- true
                    closed <- true
                    let current = items.ToArray()
                    items.Clear()
                    current)
        for subscription in pending do
            try subscription.Dispose()
            with error ->
                Console.Error.WriteLine($"raven: Elmish subscription: {error.Message}")

module Sub =

    /// A subscription that re-binds its widget when a live reload replaces the
    /// handle behind the WidgetRef.
    [<Sealed>]
    type private LiveSubscription(widget: WidgetRef, subscribe: Widget -> IDisposable) =
        let mutable current : Widget voption = ValueNone
        let mutable inner : IDisposable = null
        let mutable disposed = false

        let bind () =
            let target = widget.Get()
            match current with
            | ValueSome previous when previous.Value = target.Value -> ()
            | _ ->
                // Keep the old binding live until the replacement succeeded.
                let replacement = subscribe target
                let old = inner
                inner <- replacement
                current <- ValueSome target
                if not (isNull old) then old.Dispose()

        do bind ()

        interface IDisposable with
            member _.Dispose() =
                if not disposed then
                    disposed <- true
                    if not (isNull inner) then
                        inner.Dispose()
                        inner <- null

        interface ILiveSubscription with
            member _.Refresh() =
                if not disposed then
                    // Let a missing/replaced widget surface to the host step
                    // instead of printing once per frame forever; bind keeps
                    // the old subscription until the replacement succeeds.
                    bind ()

    /// Binds a Raven action to [message]. Dispose the result to unbind it.
    let action (dispatch: Dispatch<'Msg>) (name: string) (message: 'Msg) : IDisposable =
        match Raven.Action.bind name (fun _ _ -> dispatch message) with
        | Ok subscription -> subscription
        | Error error ->
            raise (InvalidOperationException(
                $"Sub.action '{name}': {Raven.Error.toString error}"))

    /// Sends [message] when the button is clicked. The subscription follows a
    /// WidgetRef across a live reload.
    let buttonClicked (dispatch: Dispatch<'Msg>) (widget: WidgetRef) (message: 'Msg)
            : IDisposable =
        (new LiveSubscription(
            widget,
            fun target -> Raven.Button.onClicked target (fun () -> dispatch message))
         :> IDisposable)

    /// Maps the value of the slider through [toMessage] on every change. The
    /// subscription follows a WidgetRef across a live reload.
    let sliderChanged (dispatch: Dispatch<'Msg>) (widget: WidgetRef)
            (toMessage: float32 -> 'Msg) : IDisposable =
        (new LiveSubscription(
            widget,
            fun target ->
                Raven.Slider.onChanged target (fun value ->
                    dispatch (toMessage value)))
         :> IDisposable)

    [<Sealed>]
    type private TimerSubscription(timer: Timer) =
        let gate = obj()
        let mutable disposed = false

        interface IDisposable with
            member _.Dispose() =
                // Stop first: an off-thread/refused timerStop raises without
                // changing disposed, so a later UI-thread retry still stops
                // the timer instead of becoming a no-op.
                lock gate (fun () ->
                    if not disposed then
                        Raven.Core.timerStop timer
                        disposed <- true)

    /// Test support: a live subscription over a caller-supplied binder.
    module internal TestHooks =
        let live (widget: WidgetRef) (subscribe: Widget -> IDisposable) : IDisposable =
            (new LiveSubscription(widget, subscribe) :> IDisposable)

    /// [tryTimer] is [timer] with every failure returned as [Error] instead of
    /// raised: a negative or NaN interval returns a local invalid-value error
    /// before the initialized/UI-thread checks, an inactive session or wrong
    /// thread returns a local not-initialized or wrong-thread error without
    /// calling Raven, and a native rejection returns Raven's error. A zero
    /// interval is valid; Raven clamps repeating timers to a small interval.
    let tryTimer (dispatch: Dispatch<'Msg>) (seconds: float) (repeating: bool)
            (message: 'Msg) : Result<IDisposable, RavenError> =
        if Double.IsNaN seconds || seconds < 0.0 then
            Result.Error (Raven.Error.invalidValue "Sub.tryTimer: invalid interval")
        elif not (Runtime.isSessionActive ()) then
            Result.Error (Raven.Error.notInitialized "Sub.tryTimer")
        elif not (Runtime.isUiThread ()) then
            Result.Error (Raven.Error.wrongThread "Sub.tryTimer")
        else
            Raven.Core.timerStart seconds repeating (fun () -> dispatch message)
            |> Result.map (fun timer -> new TimerSubscription(timer) :> IDisposable)

    /// Sends [message] after [seconds]; repeats until disposed when
    /// [repeating] is true. Raises InvalidOperationException for a negative or
    /// NaN interval, before Core.init, off the UI thread, or when Raven rejects
    /// the timer; use [tryTimer] to handle every failure as a Result.
    let timer (dispatch: Dispatch<'Msg>) (seconds: float) (repeating: bool)
            (message: 'Msg) : IDisposable =
        match tryTimer dispatch seconds repeating message with
        | Ok subscription -> subscription
        | Error error ->
            raise (InvalidOperationException(
                $"Sub.timer: {Raven.Error.toString error}"))
