namespace Raven

open System
open System.Collections.Generic

/// A registration the binding retains for Raven: the keep-alive object roots
/// the delegate that Raven holds, and Dispose releases both exactly once.
[<Sealed>]
type Subscription private (keepAlive: obj, unbind: unit -> unit) =
    // Every live subscription is rooted here until it is disposed, so the
    // delegate handed to Raven cannot be collected behind its back.
    static let active = HashSet<Subscription>()

    // Core.shutdown drops the registrations; the native state is gone.
    static do Runtime.addCleanup (fun () -> active.Clear())

    let mutable keepAlive = keepAlive
    let mutable disposed = false

    static member Create(keepAlive: obj, unbind: unit -> unit) : Subscription =
        let subscription = new Subscription(keepAlive, unbind)
        active.Add subscription |> ignore
        subscription

    member private this.Release() =
        if not disposed then
            disposed <- true
            active.Remove this |> ignore
            try unbind () finally keepAlive <- null

    /// Releases the registration; repeatable and safe after Core.shutdown.
    member this.Dispose() = this.Release()

    interface IDisposable with
        member this.Dispose() = this.Release()
