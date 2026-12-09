namespace Raven.Elmish

open System
open Raven
open Raven.Types

/// A subscription whose widget can be replaced by a live reload; the host
/// asks it to refresh before each frame.
type internal ILiveSubscription =
    abstract Refresh : unit -> unit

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
                if not (isNull inner) then inner.Dispose()
                inner <- subscribe target
                current <- ValueSome target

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
                    try bind ()
                    with error ->
                        eprintfn "raven: Elmish subscription refresh: %s" error.Message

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
        let mutable disposed = false

        interface IDisposable with
            member _.Dispose() =
                if not disposed then
                    disposed <- true
                    Raven.Core.timerStop timer

    /// Sends [message] after [seconds]; repeats until disposed when
    /// [repeating] is true. A timer that Raven rejects is an [Error]: callers
    /// omit it instead of failing subscription setup.
    let timer (dispatch: Dispatch<'Msg>) (seconds: float) (repeating: bool)
            (message: 'Msg) : Result<IDisposable, RavenError> =
        Raven.Core.timerStart seconds repeating (fun () -> dispatch message)
        |> Result.map (fun timer -> new TimerSubscription(timer) :> IDisposable)
