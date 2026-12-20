namespace Raven

open System
open System.Collections.Generic

/// A registration the binding retains for Raven: the keep-alive object roots
/// the delegate that Raven holds, and Dispose releases both exactly once.
[<Sealed>]
type Subscription private (handlePacked: uint64, keepAlive: obj, unbind: unit -> unit) =
    // Every live subscription is rooted here until it is disposed, so the
    // delegate handed to Raven cannot be collected behind its back.
    static let active = HashSet<Subscription>()
    static let activeLock = obj()

    // Core.shutdown drops the registrations; the native state is gone. Run
    // each release so pinned buffers and async requests are freed too.
    static do
        Runtime.addCleanupOnce "subscriptions" (fun () ->
            let pending = lock activeLock (fun () -> Seq.toArray active)
            for subscription in pending do
                try subscription.Dispose()
                with error ->
                    Console.Error.WriteLine(
                        sprintf "raven: subscription cleanup: %s" error.Message))

    let mutable keepAlive = keepAlive
    let mutable disposed = false
    let gate = obj()

    static member Create(keepAlive: obj, unbind: unit -> unit) : Subscription =
        let subscription = new Subscription(0UL, keepAlive, unbind)
        lock activeLock (fun () -> active.Add subscription |> ignore)
        subscription

    /// Creates a subscription retained until the handle is destroyed as well
    /// as until Dispose/Core.shutdown. Used by the typed event callbacks so a
    /// destroyed widget/window/resource does not leak its delegate or token.
    static member CreateForHandle(handlePacked: uint64, keepAlive: obj,
            unbind: unit -> unit) : Subscription =
        let subscription = new Subscription(handlePacked, keepAlive, unbind)
        lock activeLock (fun () -> active.Add subscription |> ignore)
        Runtime.trackHandleSubscription handlePacked subscription
        subscription

    /// Number of live subscriptions (tests only).
    static member internal ActiveCount() = lock activeLock (fun () -> active.Count)

    member private this.Release() =
        let shouldRun =
            lock gate (fun () ->
                if disposed then false
                else
                    disposed <- true
                    true)
        if shouldRun then
            lock activeLock (fun () -> active.Remove this |> ignore)
            if handlePacked <> 0UL then
                Runtime.untrackHandleSubscription handlePacked this
            try unbind () finally keepAlive <- null

    /// Releases the registration; repeatable and safe after Core.shutdown.
    member this.Dispose() = this.Release()

    interface IDisposable with
        member this.Dispose() = this.Release()
