namespace Raven

open System
open System.Collections.Concurrent
open System.Collections.Generic

/// Runs low-frequency cleanup work on the UI thread. Off-thread disposals
/// are posted through Raven's task queue (Rtask_post) and rooted until the
/// posted callback runs or Core.shutdown clears it.
module internal UiDispatcher =
    let private posted = ConcurrentDictionary<int64, Raven.Raw.TaskCallback>()
    let private counterLock = obj()
    let mutable private nextId = 0L

    /// Test hook: runs on the posting thread before it takes postGate.
    let mutable internal testBeforePost : unit -> unit = ignore

    /// Posts [work] to the UI thread if the session is still accepting posts
    /// and [isValid] holds under the shared session/dispatcher gate. Returns
    /// Some 0L when it ran directly (already on the UI thread), Some id when
    /// queued, and None when rejected.
    let post (isValid: unit -> bool) (work: unit -> unit) : int64 option =
        if Runtime.isUiThread() then
            if Runtime.isSessionActive() && isValid() then
                work ()
                Some 0L
            else None
        else
            testBeforePost ()
            let mutable id = 0L
            let mutable accepted = false
            Runtime.withPostGate (fun () ->
                if Runtime.postingAllowedUnsafe () && isValid() then
                    id <-
                        lock counterLock (fun () ->
                            nextId <- nextId + 1L
                            nextId)
                    let serial = Runtime.currentSessionSerialUnsafe()
                    let callback =
                        Raven.Raw.TaskCallback(fun _ ->
                            let active, _ = posted.TryRemove id
                            // A task cancelled or queued for an old session
                            // must never run against a later session.
                            if active && Runtime.currentSessionSerial () = serial
                               && Runtime.isSessionActive() then
                                Runtime.protect "posted UI work" work)
                    posted[id] <- callback
                    try
                        Raven.Raw.Rtask_post(callback, 0n)
                        // Recheck under the same gate after Rtask_post; session
                        // shutdown changes postingAllowed/serial under postGate.
                        accepted <-
                            Runtime.postingAllowedUnsafe ()
                            && Runtime.currentSessionSerialUnsafe () = serial
                    with error ->
                        Console.Error.WriteLine(
                            sprintf "raven: post to UI thread: %s" error.Message))
            if not accepted && id <> 0L then
                posted.TryRemove id |> ignore
            if accepted then Some id else None

    let cancel (id: int64) =
        if id <> 0L then
            Runtime.withPostGate (fun () -> posted.TryRemove id |> ignore)

    let clear () =
        Runtime.withPostGate (fun () -> posted.Clear())

    let count () = posted.Count

    do Runtime.addCleanupOnce "ui-dispatcher" (fun () -> clear ())

/// A registration the binding retains for Raven: the keep-alive object roots
/// the delegate that Raven holds, and Dispose releases both exactly once.
[<Sealed>]
type Subscription private (handlePacked: uint64, keepAlive: obj, unbind: unit -> unit) =
    // Every live subscription is rooted here until it is released, so the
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
    // 0 = active, 1 = release queued for the UI thread, 2 = released.
    let mutable state = 0
    let gate = obj()

    static member Create(keepAlive: obj, unbind: unit -> unit) : Subscription =
        Runtime.assertUiThread "Subscription.Create"
        let subscription = new Subscription(0UL, keepAlive, unbind)
        lock activeLock (fun () -> active.Add subscription |> ignore)
        subscription

    /// Creates a subscription retained until the handle is destroyed as well
    /// as until Dispose/Core.shutdown. Used by the typed event callbacks so a
    /// destroyed widget/window/resource does not leak its delegate or token.
    static member CreateForHandle(handlePacked: uint64, keepAlive: obj,
            unbind: unit -> unit) : Subscription =
        Runtime.assertUiThread "Subscription.Create"
        let subscription = new Subscription(handlePacked, keepAlive, unbind)
        lock activeLock (fun () -> active.Add subscription |> ignore)
        Runtime.trackHandleSubscription handlePacked subscription
        subscription

    /// Number of live subscriptions (tests only).
    static member internal ActiveCount() = lock activeLock (fun () -> active.Count)

    member private this.ReleaseNow() =
        let shouldRun =
            lock gate (fun () ->
                if state = 2 then false
                else
                    state <- 2
                    true)
        if shouldRun then
            lock activeLock (fun () -> active.Remove this |> ignore)
            if handlePacked <> 0UL then
                Runtime.untrackHandleSubscription handlePacked this
            try unbind () finally keepAlive <- null

    member private this.Release() =
        let mutable releaseNow = false
        let mutable shouldPost = false
        lock gate (fun () ->
            if state = 2 then ()
            elif Runtime.isUiThread() then
                releaseNow <- true
            elif state = 1 then
                // Already queued; if the session ended, release directly
                // (the unbind closures skip native calls when inactive).
                if not (Runtime.isSessionActive()) then
                    releaseNow <- true
            elif Runtime.isSessionActive() then
                state <- 1
                shouldPost <- true
            else
                releaseNow <- true)
        if releaseNow then
            this.ReleaseNow()
        elif shouldPost then
            match UiDispatcher.post
                      (fun () -> lock gate (fun () -> state = 1))
                      (fun () -> this.ReleaseNow()) with
            | Some 0L -> ()
            | Some id ->
                // Recheck after Rtask_post: a UI dispose may have released it
                // meanwhile, or shutdown may have ended the session.
                let stillQueued = lock gate (fun () -> state = 1)
                if not stillQueued then
                    UiDispatcher.cancel id
                elif not (Runtime.isSessionActive()) then
                    UiDispatcher.cancel id
                    this.ReleaseNow()
                // Otherwise shutdown is in progress: keep state=1 so the
                // shutdown cleanup releases it after endSession.
            | None ->
                let stillQueued = lock gate (fun () -> state = 1)
                if not stillQueued then
                    ()
                elif not (Runtime.isSessionActive()) then
                    this.ReleaseNow()
                // Otherwise shutdown is in progress: leave state=1 for cleanup.

    /// Releases the registration; repeatable, safe after Core.shutdown, and
    /// queued to the UI thread when called from a worker thread.
    member this.Dispose() = this.Release()

    interface IDisposable with
        member this.Dispose() = this.Release()
