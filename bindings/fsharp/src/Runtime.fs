namespace Raven

#nowarn "9" "51" "760"

/// Loading the shared library, reading the texts of Raven and keeping the
/// callbacks alive. Internal: the public API is Raven.*.
module internal Runtime =
    open System
    open System.Collections.Concurrent
    open System.Collections.Generic
    open System.IO
    open System.Reflection
    open System.Runtime.InteropServices
    open System.Threading

    /// Reports a callback exception once, with its full managed stack.
    let report (what: string) (error: exn) =
        Console.Error.WriteLine(sprintf "raven: %s: %s" what (error.ToString()))

    /// Runs a callback body; an exception is reported instead of unwinding
    /// into Raven's C frames.
    let protect (what: string) (body: unit -> unit) =
        try body ()
        with error -> report what error

    /// Runs a value-returning callback body; on exception reports it and
    /// returns [fallback] instead of unwinding into Raven's C frames. Use
    /// this for raw delegates that return int/nativeint (close, keyboard,
    /// drop, widget-event...); [protect] only fits unit-returning ones.
    let protectRet (fallback: 'T) (what: string) (body: unit -> 'T) : 'T =
        try body ()
        with error ->
            report what error
            fallback

    /// The text at an address of Raven; "" for a null address.
    let text (pointer: nativeint) : string =
        if pointer = 0n then "" else Marshal.PtrToStringUTF8 pointer

    /// The text at an address of Raven, or None for a null address.
    let textOption (pointer: nativeint) : string option =
        if pointer = 0n then None else Some (Marshal.PtrToStringUTF8 pointer)

    /// [withUtf8 text body] gives [body] a UTF-8 copy of [text] that lives
    /// while [body] runs.
    let withUtf8 (text: string) (body: nativeint -> 'a) : 'a =
        if isNull text then body 0n
        else
            let pointer = Marshal.StringToCoTaskMemUTF8 text
            try body pointer finally Marshal.FreeCoTaskMem pointer

    /// [withPinned bytes body] pins [bytes] and gives [body] its address and
    /// length while it runs. An empty array is a null pointer and a zero length.
    let withPinned (bytes: byte[]) (body: nativeint -> unativeint -> 'a) : 'a =
        if isNull bytes || bytes.Length = 0 then body 0n 0un
        else
            let handle = GCHandle.Alloc(bytes, GCHandleType.Pinned)
            try body (handle.AddrOfPinnedObject()) (unativeint bytes.Length)
            finally handle.Free ()

    type HandleKind =
        | Window = 0
        | Widget = 1
        | Font = 2
        | Texture = 3
        | Document = 4
        | Shader = 5
        | Resource = 6
        | Timer = 7

    let mutable private sessionEpoch = 0u
    let mutable private uiThreadId = -1

    /// Registration/mutation boundary check. Wrong-thread or uninitialized
    /// calls are programmer errors and raise before any native call is made.
    let assertUiThread (what: string) =
        if sessionEpoch = 0u || uiThreadId < 0 then
            raise (InvalidOperationException(
                sprintf "Raven.%s requires an initialized Raven session" what))
        elif uiThreadId <> Thread.CurrentThread.ManagedThreadId then
            raise (InvalidOperationException(
                sprintf "Raven.%s must be called from the UI thread" what))

    let private destroyActions : (uint64 -> uint32 -> bool) option[] =
        Array.create 16 None
    let mutable private windowDestroyFlush : unit -> unit = ignore

    /// Installs the typed layer's deferred-prune hook, run after a window is
    /// destroyed so ghosts destroyed with it are pruned before observation.
    let setWindowDestroyFlush (flush: unit -> unit) =
        windowDestroyFlush <- flush
    let private resourceDestroyers = Dictionary<uint64, unit -> bool>()
    let private resourceLock = obj()
    let private handleCleanups = Dictionary<uint64, ResizeArray<IDisposable>>()
    let private handleLock = obj()
    let private handleDestroyListeners = ResizeArray<uint64 -> unit>()

    // Exact set of handles disposed/destroyed in this session. Handles carry
    // the generation of the native pool slot, so a retired handle is never
    // issued again; tracking the packed handle lets every stale struct copy
    // fail IsCurrent without a native validity call or hash collisions. The
    // set is cleared at shutdown/session change, so it stays bounded by the
    // handles destroyed in the current session.
    let private disposedHandles = ConcurrentDictionary<uint64, byte>()

    let isHandleDestroyed (packed: uint64) =
        packed <> 0UL && disposedHandles.ContainsKey packed

    let markHandleDestroyed (packed: uint64) =
        if packed <> 0UL then
            disposedHandles.TryAdd(packed, 0uy) |> ignore

    let private clearDisposedHandles () = disposedHandles.Clear()

    let registerDestroy (kind: HandleKind) (action: uint64 -> uint32 -> bool) =
        destroyActions[int kind] <- Some action

    /// Registers the native destroy action of a Resource. Resource handles
    /// cover more than one native type (tray, PDF document), so the creator
    /// supplies the matching destroy function for its handle.
    let registerResourceDestroy (packed: uint64) (destroy: unit -> bool) =
        lock resourceLock (fun () -> resourceDestroyers[packed] <- destroy)

    /// A callback pruner for a destroyed handle. Listeners are registered
    /// once by the token modules and run before the tracked subscriptions.
    let addHandleDestroyListener (listener: uint64 -> unit) =
        handleDestroyListeners.Add listener

    let trackHandleSubscription (packed: uint64) (subscription: IDisposable) =
        if packed <> 0UL then
            lock handleLock (fun () ->
                match handleCleanups.TryGetValue packed with
                | true, list -> list.Add subscription
                | _ ->
                    let list = ResizeArray<IDisposable>()
                    list.Add subscription
                    handleCleanups[packed] <- list)

    let untrackHandleSubscription (packed: uint64) (subscription: IDisposable) =
        if packed <> 0UL then
            lock handleLock (fun () ->
                match handleCleanups.TryGetValue packed with
                | true, list ->
                    list.Remove subscription |> ignore
                    if list.Count = 0 then handleCleanups.Remove packed |> ignore
                | _ -> ())

    /// Invalidates the managed registrations of a destroyed handle. The token
    /// pruners run first so disposing their subscriptions does not call into
    /// Raven for a handle that is already gone.
    let notifyHandleDestroyed (packed: uint64) =
        if packed <> 0UL then
            markHandleDestroyed packed
            for listener in handleDestroyListeners.ToArray() do
                try listener packed
                with error ->
                    Console.Error.WriteLine(
                        sprintf "raven: handle destroy pruner: %s" error.Message)
            let subscriptions =
                lock handleLock (fun () ->
                    match handleCleanups.TryGetValue packed with
                    | true, list ->
                        handleCleanups.Remove packed |> ignore
                        list.ToArray()
                    | _ -> [||])
            for subscription in subscriptions do
                try subscription.Dispose()
                with error ->
                    Console.Error.WriteLine(
                        sprintf "raven: handle subscription cleanup: %s" error.Message)

    /// True when a raw Rid is a TreeView item handle (type tag 6), which
    /// shares the public Widget struct with widgets (type tag 2). Dispatch on
    /// the raw tag rather than introducing a separate public handle type.
    let isTreeItemRaw (raw: uint32) = (raw >>> 28) = 6u

    /// Destroys one live typed handle through its native destroy action and
    /// prunes every managed callback/subscription retained for it only when
    /// the native object is confirmed gone. Returns true when the handle was
    /// destroyed and invalidated. Wrong-thread/uninitialized calls raise
    /// before any native call and leave the handle intact. The post-destroy
    /// validity read-back is a deliberate low-frequency exception to the
    /// no-per-call-FFI-validation rule: it keeps a refused native destroy from
    /// invalidating a still-live handle.
    let destroyHandle (kind: HandleKind) (packed: uint64) (raw: uint32) : bool =
        assertUiThread (sprintf "%s.destroy" (kind.ToString()))
        let destroyed =
            if kind = HandleKind.Resource then
                let action =
                    lock resourceLock (fun () ->
                        match resourceDestroyers.TryGetValue packed with
                        | true, action ->
                            resourceDestroyers.Remove packed |> ignore
                            Some action
                        | _ -> None)
                match action with
                | Some action -> action ()
                | None -> false
            else
                match destroyActions[int kind] with
                | Some action -> action packed raw
                | None -> false
        if kind = HandleKind.Window then
            try windowDestroyFlush ()
            with error -> Console.Error.WriteLine(
                sprintf "raven: window destroy flush: %s" error.Message)
        if destroyed then notifyHandleDestroyed packed
        destroyed

    let private cleanupKeys = HashSet<string>()
    let private cleanups = ResizeArray<string * (unit -> unit)>()
    let mutable private anonymousCleanup = 0

    /// Registers one cleanup under [key]. Repeating the registration is a
    /// no-op, so module initialization and init/shutdown cycles cannot grow
    /// the cleanup set or register a callback twice.
    let addCleanupOnce (key: string) (cleanup: unit -> unit) =
        if cleanupKeys.Add key then cleanups.Add(key, cleanup)

    /// Compatibility registration for one-off cleanups: the same delegate
    /// object is not added twice. Callers in the binding use addCleanupOnce.
    let addCleanup (cleanup: unit -> unit) =
        let exists =
            cleanups |> Seq.exists (fun (_, current) -> obj.ReferenceEquals(current, cleanup))
        if not exists then
            anonymousCleanup <- anonymousCleanup + 1
            cleanups.Add(sprintf "anonymous-%d" anonymousCleanup, cleanup)

    /// Number of registered cleanups (tests only).
    let cleanupCount () = cleanups.Count

    /// Number of handles with tracked subscriptions (tests only).
    let trackedHandleCleanupCount () = lock handleLock (fun () -> handleCleanups.Count)

    /// Number of subscriptions tracked for live handles (tests only).
    let trackedHandleSubscriptionCount () =
        lock handleLock (fun () ->
            let mutable count = 0
            for list in handleCleanups.Values do
                count <- count + list.Count
            count)

    let mutable private nextSessionEpoch = 0u
    // Shared with UiDispatcher/Core.shutdown so an off-thread post cannot
    // race past shutdown into Rtask_post after the session is gone.
    let private postGate = obj()
    let mutable private sessionSerial = 0L
    let mutable private acceptingPosts = false

    let withPostGate (body: unit -> 'a) : 'a = lock postGate body

    /// Caller holds postGate.
    let postingAllowedUnsafe () = acceptingPosts && sessionEpoch <> 0u

    /// Caller holds postGate.
    let currentSessionSerialUnsafe () = sessionSerial

    let currentSessionSerial () = lock postGate (fun () -> sessionSerial)

    /// Stops accepting new cross-thread posts before Rshutdown starts and
    /// advances the session serial so tasks already queued for the old serial
    /// cannot run during Rshutdown's native task drain (which happens after
    /// windows have been destroyed). Returns true when a live session was
    /// being shut down.
    let beginShutdown () =
        lock postGate (fun () ->
            let live = acceptingPosts && sessionEpoch <> 0u
            acceptingPosts <- false
            if live then sessionSerial <- sessionSerial + 1L
            live)

    /// Restores post acceptance if Rshutdown unexpectedly refused to stop.
    /// The serial is not restored: already-queued callbacks stay rooted and
    /// no-op until after Rshutdown; only new posts use the new serial.
    let abortShutdown () =
        lock postGate (fun () ->
            if sessionEpoch <> 0u then acceptingPosts <- true)

    /// Remembers the thread that called Core.init as the UI thread.
    let bindUiThread () = uiThreadId <- Thread.CurrentThread.ManagedThreadId

    let isUiThread () =
        sessionEpoch <> 0u && uiThreadId = Thread.CurrentThread.ManagedThreadId

    /// Starts a new session and returns the epoch stamped into every typed
    /// handle created from now on. Epoch 0 means "not in a session".
    let beginSession () =
        if nextSessionEpoch = UInt32.MaxValue then nextSessionEpoch <- 1u
        else nextSessionEpoch <- nextSessionEpoch + 1u
        clearDisposedHandles ()
        lock postGate (fun () ->
            sessionEpoch <- nextSessionEpoch
            acceptingPosts <- true
            sessionSerial <- sessionSerial + 1L)

    /// Ends the current session: every handle stamped with its epoch becomes
    /// invalid immediately, before the next init starts another epoch.
    let endSession () =
        lock postGate (fun () ->
            acceptingPosts <- false
            sessionEpoch <- 0u
            sessionSerial <- sessionSerial + 1L)
        uiThreadId <- -1
        clearDisposedHandles ()
        lock handleLock (fun () -> handleCleanups.Clear())
        lock resourceLock (fun () -> resourceDestroyers.Clear())

    let currentSessionEpoch () = sessionEpoch

    let isSessionActive () = sessionEpoch <> 0u

    let isSessionEpoch (epoch: uint32) =
        epoch <> 0u && epoch = sessionEpoch

    let private libraryNames () =
        if OperatingSystem.IsWindows() then [ "raven.dll" ]
        elif OperatingSystem.IsMacOS() then [ "libraven.dylib" ]
        else [ "libraven.so"; "libraven.so.0" ]

    let private candidates () =
        let explicit =
            [ match Environment.GetEnvironmentVariable "RAVEN_LIBRARY" with
              | null | "" -> ()
              | path -> yield path ]
        let directory =
            match Environment.GetEnvironmentVariable "RAVEN_LIB_DIR" with
            | null | "" -> []
            | path -> [ path ]
        let beside =
            libraryNames ()
            |> List.collect (fun name ->
                [ Path.Combine(AppContext.BaseDirectory, name); name ])
        explicit
        @ (directory |> List.collect (fun path -> libraryNames () |> List.map (fun name -> Path.Combine(path, name))))
        @ beside

    let private resolve (libraryName: string) (_assembly: Assembly)
            (_searchPath: Nullable<DllImportSearchPath>) : nativeint =
        if libraryName = "raven" then
            let rec first = function
                | [] -> 0n
                | path :: rest ->
                    try NativeLibrary.Load path
                    with _ -> first rest
            first (candidates ())
        else
            0n

    /// Runs every cleanup registered with addCleanup/addCleanupOnce. The
    /// list is kept and run on every Core.shutdown; a failing cleanup is
    /// reported and never prevents the others from running.
    let runCleanups () =
        for _key, cleanup in cleanups.ToArray() do
            protect "cleanup" cleanup

    let mutable private installed = false

    /// Installs the DllImport resolver of this assembly, once.
    let installResolver () =
        if not installed then
            try
                NativeLibrary.SetDllImportResolver(
                    Assembly.GetExecutingAssembly(),
                    DllImportResolver(resolve))
                installed <- true
            with :? InvalidOperationException ->
                // Another resolver was installed first; the default probing
                // still finds the library beside the program.
                // Mark installed so we do not retry on every call.
                installed <- true
