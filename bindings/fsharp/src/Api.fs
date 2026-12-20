namespace Raven.Types

#nowarn "9" "51" "760"

open System
open System.Runtime.InteropServices
module R = Raven.Raw

[<CompilationRepresentation(CompilationRepresentationFlags.ModuleSuffix)>]
module FileDialogDesc =
    let rec private withFilters (filters: FileFilter list)
            (body: R.FileFilter[] -> int -> 'a) : 'a =
        match filters with
        | [] -> body [||] 0
        | filter :: rest ->
            Raven.Runtime.withUtf8 filter.Name (fun name ->
                Raven.Runtime.withUtf8 filter.Patterns (fun patterns ->
                    withFilters rest (fun tail count ->
                        let all = Array.zeroCreate<R.FileFilter> (count + 1)
                        all[0].name <- name
                        all[0].patterns <- patterns
                        Array.blit tail 0 all 1 count
                        body all (count + 1))))

    /// Gives [body] the native structure of [desc] while the UTF-8 copies and
    /// the filter array it points at are pinned. Tests inspect the fields.
    let internal withRaw (desc: FileDialogDesc) (body: R.FileDialogDesc -> 'a) : 'a =
        let withText (value: string option) (next: nativeint -> 'a) : 'a =
            match value with
            | None -> next 0n
            | Some text -> Raven.Runtime.withUtf8 text next
        withText desc.Title (fun title ->
            withText desc.Directory (fun directory ->
                withText desc.FileName (fun fileName ->
                    withText desc.DefaultExtension (fun defaultExtension ->
                        withFilters desc.Filters (fun filters filterCount ->
                            let handle =
                                if filterCount = 0 then None
                                else Some (GCHandle.Alloc(filters, GCHandleType.Pinned))
                            try
                                let mutable raw = R.FileDialogDesc()
                                raw.parent <-
                                    (match desc.Parent with
                                     | Some window when window.IsCurrent -> window.Value
                                     | Some _ | None -> R.R_INVALID_ID)
                                raw.title <- title
                                raw.directory <- directory
                                raw.file_name <- fileName
                                raw.filters <-
                                    (match handle with
                                     | Some value -> value.AddrOfPinnedObject()
                                     | None -> 0n)
                                raw.filter_count <- filterCount
                                raw.default_extension <- defaultExtension
                                raw.flags <- uint32 (int desc.Flags)
                                body raw
                            finally
                                match handle with
                                | Some value -> value.Free()
                                | None -> ())))))

namespace Raven

#nowarn "9" "51" "760"

open System
open System.Collections.Generic
open System.Runtime.InteropServices
open System.Text
open FSharp.NativeInterop
module R = Raven.Raw

/// Everything that can fail in the idiomatic API returns
/// Result<'T, RavenError>; invalid handles and misuse raise.
type RavenError = {
    Code : Raven.Types.Error
    Severity : Raven.Types.Severity
    Detail : string
}

module Error =
    let private callback : R.ErrorCallback ref = ref null

    // Release the rooted delegate on Core.shutdown: clear Raven's native
    // pointer first while the old delegate is still rooted, then drop the
    // managed reference and keep the delegate alive through the call.
    do Runtime.addCleanupOnce "error-callback" (fun () ->
        let old = callback.Value
        R.Rerror_set_callback null
        callback.Value <- null
        GC.KeepAlive old)

    /// The last error Raven recorded, or None. Reading it clears it.
    let getLast () : RavenError option =
        let mutable detail = 0n
        let mutable severity = 0
        let code =
            R.Rerror_get_last(
                NativePtr.toNativeInt &&detail,
                NativePtr.toNativeInt &&severity)
        if int code = int Raven.Types.Error.NoError then
            None
        else
            Some {
                Code = enum<Raven.Types.Error> (int code)
                Severity = enum<Raven.Types.Severity> severity
                Detail = Runtime.text detail
            }

    /// getLast, or a synthetic error saying that [what] failed.
    let lastOr (what: string) : RavenError =
        match getLast () with
        | Some error -> error
        | None ->
            { Code = enum<Raven.Types.Error> (-1)
              Severity = Raven.Types.Severity.Error
              Detail = what + " failed" }

    /// A stale or invalid typed handle; produced locally without asking Raven
    /// and without touching Raven's last error.
    let invalidHandle (what: string) : RavenError =
        { Code = Raven.Types.Error.ErrorInvalidId
          Severity = Raven.Types.Severity.Error
          Detail = what + ": stale or invalid handle" }

    let toString (error: RavenError) =
        let severityText =
            R.Rseverity_to_string(enum<R.Severity> (int error.Severity))
            |> Runtime.text
        let severity =
            if severityText = "" then sprintf "S%d" (int error.Severity)
            else severityText
        // CLI enums can hold values the headers never named (forward
        // compatibility, and the synthetic -1 of lastOr): Rerror_to_string
        // then returns NULL, so fall back to a numeric code instead of an
        // empty string. Match on these enums with a wildcard fallback.
        let codeText =
            R.Rerror_to_string(enum<R.Error> (int error.Code))
            |> Runtime.text
        let code =
            if codeText = "" then sprintf "E%d" (int error.Code)
            else codeText
        if error.Detail = "" then severity + ": " + code
        else severity + ": " + code + " (" + error.Detail + ")"

    /// Installs a handler for every error Raven reports, or clears it with
    /// None. The binding keeps the delegate alive. Must be called on the UI
    /// thread while Raven is initialized.
    let setCallback (handler: (RavenError -> unit) option) =
        Runtime.assertUiThread "Error.setCallback"
        let old = callback.Value
        match handler with
        | None ->
            // Clear the native pointer first while the old delegate is still
            // rooted, then drop the managed reference.
            R.Rerror_set_callback null
            callback.Value <- null
            GC.KeepAlive old
        | Some handler ->
            let value =
                R.ErrorCallback(fun code severity detail ->
                    Runtime.protect "error callback" (fun () ->
                        handler {
                            Code = enum<Raven.Types.Error> (int code)
                            Severity = enum<Raven.Types.Severity> (int severity)
                            Detail = Runtime.text detail
                        }))
            // Both delegates stay rooted across the native replacement; the
            // managed slot changes only after the native call returns.
            R.Rerror_set_callback value
            callback.Value <- value
            GC.KeepAlive old
            GC.KeepAlive value

/// Native destroy actions and subtree pruning for the owning typed handles.
/// Runtime.destroyHandle dispatches here; CoreImpl.init installs the table
/// once before any session handle can become current.
module internal DestroyImpl =
    open System.Collections.Generic

    let private registered = ref false
    let private ownerGate = obj()
    let private windowOwners = Dictionary<uint64, uint64>()
    let private ownedWindows = Dictionary<uint64, ResizeArray<uint64>>()
    let private closeGate = obj()
    let private defaultCloseCallbacks = Dictionary<uint64, R.WindowCloseCallback>()

    let private packCurrent (raw: uint32) : uint64 =
        let epoch = uint64 (Runtime.currentSessionEpoch())
        (epoch <<< 32) ||| uint64 raw

    let rec private collectWidgetTreeInto (set: HashSet<uint64>) (excludeRaw: uint32)
            (raw: uint32) =
        if raw <> R.R_INVALID_ID && raw <> excludeRaw then
            let packed = packCurrent raw
            if set.Add packed then
                let count = R.Rwidget_get_child_count raw
                let mutable index = 0
                while index < count do
                    let child = R.Rwidget_get_child(raw, index)
                    if child <> R.R_INVALID_ID then
                        collectWidgetTreeInto set excludeRaw child
                    index <- index + 1

    let rec private collectWindowTreeInto (set: HashSet<uint64>)
            (visited: HashSet<uint32>) (includeSelf: bool) (rawWindow: uint32) =
        if rawWindow <> R.R_INVALID_ID && visited.Add rawWindow then
            if includeSelf then
                set.Add(packCurrent rawWindow) |> ignore
            let content = R.Rwindow_get_content rawWindow
            if content <> R.R_INVALID_ID then
                collectWidgetTreeInto set R.R_INVALID_ID content
            let island = R.Rwindow_get_island rawWindow
            if island <> R.R_INVALID_ID then
                collectWidgetTreeInto set R.R_INVALID_ID island
            let popupCount = R.Rwindow_get_popup_count rawWindow
            let mutable index = 0
            while index < popupCount do
                let popup = R.Rwindow_get_popup(rawWindow, index)
                if popup <> R.R_INVALID_ID then
                    collectWidgetTreeInto set R.R_INVALID_ID popup
                index <- index + 1
            for owned in ownedWindowsOf (packCurrent rawWindow) do
                collectWindowTreeInto set visited true (uint32 owned)

    and private ownedWindowsOf (ownerPacked: uint64) : uint64[] =
        lock ownerGate (fun () ->
            match ownedWindows.TryGetValue ownerPacked with
            | true, list -> list.ToArray()
            | _ -> [||])

    let private forgetWindowOwnership (packed: uint64) =
        lock ownerGate (fun () ->
            match windowOwners.TryGetValue packed with
            | true, owner ->
                windowOwners.Remove packed |> ignore
                match ownedWindows.TryGetValue owner with
                | true, list ->
                    list.Remove packed |> ignore
                    if list.Count = 0 then ownedWindows.Remove owner |> ignore
                | _ -> ()
            | _ -> ()
            match ownedWindows.TryGetValue packed with
            | true, children ->
                ownedWindows.Remove packed |> ignore
                for child in children do
                    match windowOwners.TryGetValue child with
                    | true, owner when owner = packed ->
                        windowOwners.Remove child |> ignore
                    | _ -> ()
            | _ -> ())

    let internal setWindowOwner (child: Raven.Types.Window)
            (owner: Raven.Types.Window option) =
        lock ownerGate (fun () ->
            match windowOwners.TryGetValue child.Packed with
            | true, oldOwner ->
                windowOwners.Remove child.Packed |> ignore
                match ownedWindows.TryGetValue oldOwner with
                | true, list ->
                    list.Remove child.Packed |> ignore
                    if list.Count = 0 then ownedWindows.Remove oldOwner |> ignore
                | _ -> ()
            | _ -> ()
            match owner with
            | Some value when value.IsCurrent ->
                windowOwners[child.Packed] <- value.Packed
                match ownedWindows.TryGetValue value.Packed with
                | true, list ->
                    if not (list.Contains child.Packed) then list.Add child.Packed
                | _ ->
                    let list = ResizeArray<uint64>()
                    list.Add child.Packed
                    ownedWindows[value.Packed] <- list
            | _ -> ())

    let private widgetDescendants (raw: uint32) : uint64[] =
        let set = HashSet<uint64>()
        let count = R.Rwidget_get_child_count raw
        let mutable index = 0
        while index < count do
            let child = R.Rwidget_get_child(raw, index)
            if child <> R.R_INVALID_ID then
                collectWidgetTreeInto set R.R_INVALID_ID child
            index <- index + 1
        Seq.toArray set

    let private collectWindowTree (includeSelf: bool) (rawWindow: uint32) : uint64[] =
        let set = HashSet<uint64>()
        let visited = HashSet<uint32>()
        collectWindowTreeInto set visited includeSelf rawWindow
        Seq.toArray set

    let private windowDescendants (raw: uint32) : uint64[] =
        collectWindowTree false raw

    let internal collectWidgetSubtree (excludeRaw: uint32) (raw: uint32) : uint64[] =
        let set = HashSet<uint64>()
        collectWidgetTreeInto set excludeRaw raw
        Seq.toArray set

    let internal collectChildrenSubtrees (parentRaw: uint32) : uint64[] =
        let set = HashSet<uint64>()
        let count = R.Rwidget_get_child_count parentRaw
        let mutable index = 0
        while index < count do
            let child = R.Rwidget_get_child(parentRaw, index)
            if child <> R.R_INVALID_ID then
                collectWidgetTreeInto set R.R_INVALID_ID child
            index <- index + 1
        Seq.toArray set

    let internal collectReplacedChildren (parentRaw: uint32)
            (replacementRaw: uint32) : uint64[] =
        let set = HashSet<uint64>()
        let count = R.Rwidget_get_child_count parentRaw
        let mutable index = 0
        while index < count do
            let child = R.Rwidget_get_child(parentRaw, index)
            if child <> R.R_INVALID_ID && child <> replacementRaw then
                collectWidgetTreeInto set replacementRaw child
            index <- index + 1
        Seq.toArray set

    let internal collectPopupSubtrees (windowRaw: uint32) : uint64[] =
        let set = HashSet<uint64>()
        let count = R.Rwindow_get_popup_count windowRaw
        let mutable index = 0
        while index < count do
            let popup = R.Rwindow_get_popup(windowRaw, index)
            if popup <> R.R_INVALID_ID then
                collectWidgetTreeInto set R.R_INVALID_ID popup
            index <- index + 1
        Seq.toArray set

    let internal collectTreeItems (treeView: Raven.Types.Widget) : uint64[] =
        let set = HashSet<uint64>()
        let rec visit (raw: uint32) =
            if raw <> R.R_INVALID_ID then
                let packed = packCurrent raw
                if set.Add packed then
                    let count = R.Rtree_item_get_child_count raw
                    let mutable index = 0
                    while index < count do
                        let child = R.Rtree_item_get_child(raw, index)
                        visit child
                        index <- index + 1
        let topCount = R.Rtree_view_get_item_count treeView.Value
        let mutable index = 0
        while index < topCount do
            visit (R.Rtree_view_get_item(treeView.Value, index))
            index <- index + 1
        Seq.toArray set

    let internal pruneCollected (handles: seq<uint64>) =
        for handle in handles do
            Runtime.notifyHandleDestroyed handle

    let private pruneWindowSubtreeNow (windowRaw: uint32) =
        let handles = collectWindowTree true windowRaw
        for handle in handles do Runtime.notifyHandleDestroyed handle

    let internal pruneWindowTree (window: Raven.Types.Window) =
        if window.IsCurrent then
            pruneWindowSubtreeNow window.Value

    let internal collectWindowSubtreeForClose (window: Raven.Types.Window) : uint64[] =
        collectWindowTree true window.Value

    let internal installWindowCloseHook (window: Raven.Types.Window) =
        if window.IsCurrent then
            let callback =
                R.WindowCloseCallback(fun rawWindow _user ->
                    pruneWindowSubtreeNow rawWindow
                    1)
            lock closeGate (fun () -> defaultCloseCallbacks[window.Packed] <- callback)
            R.Rwindow_set_close_callback(window.Value, callback, 0n)

    let internal restoreWindowCloseCallback (window: Raven.Types.Window) =
        if window.IsCurrent then
            let callback =
                lock closeGate (fun () ->
                    match defaultCloseCallbacks.TryGetValue window.Packed with
                    | true, callback -> callback
                    | _ -> null)
            if isNull callback then
                R.Rwindow_set_close_callback(window.Value, null, 0n)
            else
                R.Rwindow_set_close_callback(window.Value, callback, 0n)

    let register () =
        if not registered.Value then
            registered.Value <- true
            Runtime.addHandleDestroyListener (fun packed ->
                forgetWindowOwnership packed
                lock closeGate (fun () ->
                    defaultCloseCallbacks.Remove packed |> ignore))
            Runtime.registerDestroy Runtime.HandleKind.Window (fun _ packedRaw ->
                let raw = uint32 packedRaw
                let descendants = windowDescendants raw
                R.Rwindow_destroy raw
                for handle in descendants do Runtime.notifyHandleDestroyed handle)
            Runtime.registerDestroy Runtime.HandleKind.Widget (fun _ packedRaw ->
                let raw = uint32 packedRaw
                let descendants = widgetDescendants raw
                R.Rwidget_destroy raw
                for handle in descendants do Runtime.notifyHandleDestroyed handle)
            Runtime.registerDestroy Runtime.HandleKind.Font (fun _ raw ->
                R.Rfont_destroy raw)
            Runtime.registerDestroy Runtime.HandleKind.Texture (fun _ raw ->
                R.Rtexture_destroy raw)
            Runtime.registerDestroy Runtime.HandleKind.Document (fun _ raw ->
                R.Rxml_document_destroy raw)
            Runtime.registerDestroy Runtime.HandleKind.Shader (fun _ raw ->
                R.Rshader_destroy raw)

module CoreImpl =
    type InitDesc = {
        AppName : string
        Backend : Raven.Types.Backend
        WorkerThreads : int
        DisableRenderThread : bool
        DisableVsync : bool
        EnableValidation : bool
        Headless : bool
        UiScale : float32
    }

    let defaultInitDesc = {
        AppName = "Raven application"
        Backend = Raven.Types.Backend.Default
        WorkerThreads = 0
        DisableRenderThread = false
        DisableVsync = false
        EnableValidation = false
        Headless = false
        UiScale = 1.0f
    }

    /// Starts Raven. The calling thread becomes the UI thread.
    let init (desc: InitDesc) : Result<unit, RavenError> =
        let mutable raw = R.InitDesc()
        raw.backend <- enum<R.Backend> (int desc.Backend)
        raw.worker_threads <- desc.WorkerThreads
        raw.disable_render_thread <- if desc.DisableRenderThread then 1 else 0
        raw.disable_vsync <- if desc.DisableVsync then 1 else 0
        raw.enable_validation <- if desc.EnableValidation then 1 else 0
        raw.headless <- if desc.Headless then 1 else 0
        raw.ui_scale <- desc.UiScale
        let started =
            Runtime.withUtf8 desc.AppName (fun appName ->
                raw.app_name <- appName
                R.Rinit_ex(NativePtr.toNativeInt &&raw) <> 0)
        if started then begin
            DestroyImpl.register ()
            Runtime.bindUiThread ()
            Runtime.beginSession ()
            Ok ()
        end else Error (Error.lastOr "Core.init")

    let isInitialized () = R.Ris_initialized() <> 0
    let isRunning () = R.Ris_running() <> 0
    let drawFrame () = R.Rdraw_frame() <> 0
    let waitFrame (seconds: float) = R.Rwait_frame seconds <> 0
    let quit (code: int) = R.Rquit code
    let getVersion () = Runtime.text (R.Rget_version())
    let getDeltaTime () = R.Rget_delta_time()
    let getTime () = R.Rget_time()

    type MemoryStats = {
        UsedBytes : int
        PeakBytes : int
        ReservedBytes : int
        AllocationCount : int
        TotalAllocations : int64
    }

    let memoryStats () : MemoryStats =
        let mutable stats = R.MemoryStats()
        R.Rmemory_get_stats(NativePtr.toNativeInt &&stats)
        { UsedBytes = int (uint64 stats.used_bytes)
          PeakBytes = int (uint64 stats.peak_bytes)
          ReservedBytes = int (uint64 stats.reserved_bytes)
          AllocationCount = int (uint64 stats.allocation_count)
          TotalAllocations = int64 stats.total_allocations }

    let private timers = Dictionary<uint32, R.TimerCallback>()

    do
        Runtime.registerDestroy Runtime.HandleKind.Timer (fun _ raw ->
            timers.Remove raw |> ignore
            if R.Rtimer_is_valid raw <> 0 then R.Rtimer_destroy raw)

    /// Stops Raven and releases the delegates and subscriptions the binding
    /// retains for it, so a later init starts clean. Off-thread or
    /// uninitialized calls are refused before Rshutdown and leave the native
    /// session and managed registrations intact.
    let shutdown () =
        if Runtime.isSessionActive() && Runtime.isUiThread()
           && R.Ris_initialized() <> 0 then begin
            Runtime.beginShutdown () |> ignore
            R.Rshutdown()
            // Only invalidate the typed session (and run cleanups) when
            // Raven really stopped; otherwise restore posting and leave the
            // native/managed state intact.
            if R.Ris_initialized() = 0 then begin
                Runtime.endSession ()
                timers.Clear()
                Runtime.runCleanups ()
            end else
                Runtime.abortShutdown ()
        end

    /// Starts a timer whose handler the binding keeps alive until
    /// timerStop, or until a one-shot timer fires. Eager removal of a
    /// one-shot entry inside its own callback is safe here: the delegate
    /// stays alive for the duration of the invocation (it is rooted by the
    /// call stack), and Raven only fires timers on frames, so the entry is
    /// always inserted before the first fire. OCaml prunes lazily instead;
    /// both keep the closure alive until Raven is done with it.
    let timerStart (seconds: float) (repeating: bool)
            (handler: unit -> unit) : Result<Raven.Types.Timer, RavenError> =
        Runtime.assertUiThread "Core.timerStart"
        let callback = R.TimerCallback(fun timer _ ->
            if not repeating then timers.Remove timer |> ignore
            Runtime.protect "timer" handler)
        let created =
            R.Rtimer_create(seconds, (if repeating then 1 else 0), callback, 0n)
        if created = R.R_INVALID_ID then
            Error (Error.lastOr "Core.timerStart")
        else begin
            timers[created] <- callback
            Ok (Raven.Types.Timer.FromRaw created)
        end

    let timerStop (timer: Raven.Types.Timer) =
        if timer.IsCurrent then
            Runtime.destroyHandle Runtime.HandleKind.Timer timer.Packed timer.Value

module WindowImpl =
    type FrameStats = {
        LayoutMs : float
        PaintMs : float
        RenderMs : float
        WidgetCount : int
        InstanceCount : int
        DrawCallCount : int
        BackdropCount : int
        PaintJobCount : int
        FrameIndex : int64
    }

    /// Opens a window. Pass WindowFlags.Default for no flags.
    let create (title: string) (width: int) (height: int)
            (flags: Raven.Types.WindowFlags) : Result<Raven.Types.Window, RavenError> =
        let id = R.Rwindow_create(title, width, height, uint32 flags)
        if id = R.R_INVALID_ID then Error (Error.lastOr "Window.create")
        else
            let window = Raven.Types.Window.FromRaw id
            DestroyImpl.installWindowCloseHook window
            Ok window

    let createFromXml (xml: string) : Result<Raven.Types.Window, RavenError> =
        let size = unativeint (Text.Encoding.UTF8.GetByteCount xml)
        let id =
            Runtime.withUtf8 xml (fun pointer ->
                R.Rwindow_create_from_xml(pointer, size))
        if id = R.R_INVALID_ID then Error (Error.lastOr "WindowImpl.createFromXml")
        else
            let window = Raven.Types.Window.FromRaw id
            DestroyImpl.installWindowCloseHook window
            Ok window

    let createFromXmlFile (path: string) : Result<Raven.Types.Window, RavenError> =
        let id = R.Rwindow_create_from_xml_file path
        if id = R.R_INVALID_ID then Error (Error.lastOr "WindowImpl.createFromXmlFile")
        else
            let window = Raven.Types.Window.FromRaw id
            DestroyImpl.installWindowCloseHook window
            Ok window

    let destroy (window: Raven.Types.Window) =
        if window.IsCurrent then
            Runtime.destroyHandle Runtime.HandleKind.Window window.Packed window.Value

    /// The size of the client area of the window, as a pair. Deprecated:
    /// use getSize, which returns a Size.
    [<Obsolete("Use Window.getSize, which returns Size.")>]
    let getSizeTuple (window: Raven.Types.Window) : int * int =
        if window.IsCurrent then
            let mutable width = 0
            let mutable height = 0
            R.Rwindow_get_size(
                window.Value,
                NativePtr.toNativeInt &&width,
                NativePtr.toNativeInt &&height)
            width, height
        else 0, 0

    /// The size of the client area of the window.
    let getSize (window: Raven.Types.Window) : Raven.Types.Size =
        if window.IsCurrent then
            let mutable width = 0
            let mutable height = 0
            R.Rwindow_get_size(
                window.Value,
                NativePtr.toNativeInt &&width,
                NativePtr.toNativeInt &&height)
            { Width = width; Height = height }
        else { Width = 0; Height = 0 }

    let size = getSize

    let setTitle (window: Raven.Types.Window) (title: string) =
        if window.IsCurrent then R.Rwindow_set_title(window.Value, title)

    let getTitle (window: Raven.Types.Window) =
        if window.IsCurrent then
            Runtime.text (R.Rwindow_get_title window.Value)
        else ""

    let setContent (window: Raven.Types.Window) (content: Raven.Types.Widget) =
        if window.IsCurrent && content.IsCurrent then
            let oldRoot = R.Rwindow_get_content window.Value
            if oldRoot <> content.Value then
                let stale =
                    if oldRoot = R.R_INVALID_ID then [||]
                    else DestroyImpl.collectWidgetSubtree content.Value oldRoot
                R.Rwindow_set_content(window.Value, content.Value)
                DestroyImpl.pruneCollected stale

    let setOwner (window: Raven.Types.Window) (owner: Raven.Types.Window option) : bool =
        if window.IsCurrent
           && (match owner with None -> true | Some value -> value.IsCurrent) then
            let expected =
                match owner with Some value -> value.Value | None -> R.R_INVALID_ID
            let rawValue = R.Rwindow_set_owner(window.Value, expected)
            // The native call stores the relation before asking the platform;
            // some backends return false for an unsupported platform hook but
            // still keep the owner relation, so track what Raven actually has.
            if R.Rwindow_get_owner window.Value = expected then
                DestroyImpl.setWindowOwner window owner
            rawValue <> 0
        else false

    let setContinuousRedraw (window: Raven.Types.Window) (enabled: bool) =
        if window.IsCurrent then
            R.Rwindow_set_continuous_redraw(window.Value, if enabled then 1 else 0)

    let show (window: Raven.Types.Window) =
        if window.IsCurrent then R.Rwindow_show window.Value
    let hide (window: Raven.Types.Window) =
        if window.IsCurrent then R.Rwindow_hide window.Value
    let focus (window: Raven.Types.Window) =
        if window.IsCurrent then R.Rwindow_focus window.Value
    let close (window: Raven.Types.Window) =
        if window.IsCurrent then
            let collected = DestroyImpl.collectWindowSubtreeForClose window
            R.Rwindow_close window.Value
            if Runtime.isHandleDestroyed window.Packed
               || R.Rwindow_is_valid window.Value = 0 then
                DestroyImpl.pruneCollected collected

    let frameStats (window: Raven.Types.Window) : FrameStats =
        if window.IsCurrent then
            let mutable stats = R.FrameStats()
            R.Rwindow_get_frame_stats(window.Value, NativePtr.toNativeInt &&stats)
            { LayoutMs = stats.layout_ms
              PaintMs = stats.paint_ms
              RenderMs = stats.render_ms
              WidgetCount = int stats.widget_count
              InstanceCount = int stats.instance_count
              DrawCallCount = int stats.draw_call_count
              BackdropCount = int stats.backdrop_count
              PaintJobCount = int stats.paint_job_count
              FrameIndex = int64 stats.frame_index }
        else
            { LayoutMs = 0.0; PaintMs = 0.0; RenderMs = 0.0
              WidgetCount = 0; InstanceCount = 0; DrawCallCount = 0
              BackdropCount = 0; PaintJobCount = 0; FrameIndex = 0L }

    let stateSetPath (path: string option) =
        R.Rstate_set_path(Option.toObj path)

    let stateSetString (key: string) (value: string option) =
        R.Rstate_set_string(key, Option.toObj value)

    let stateGetString (key: string) (fallback: string option) =
        R.Rstate_get_string(key, Option.toObj fallback) |> Runtime.textOption

module WidgetImpl =
    /// Finds a widget by name. scope is a window or a widget; the search
    /// covers the whole subtree of the scope.
    let find (scope: Raven.Types.Target) (name: string) : Raven.Types.Widget voption =
        let id =
            match scope with
            | Raven.Types.WindowTarget window ->
                if window.IsCurrent then R.Rwidget_find(window.Value, name) else R.R_INVALID_ID
            | Raven.Types.WidgetTarget widget ->
                if widget.IsCurrent then R.Rwidget_find(widget.Value, name) else R.R_INVALID_ID
        if id = R.R_INVALID_ID then ValueNone else ValueSome (Raven.Types.Widget.FromRaw id)

    let exists (scope: Raven.Types.Target) (name: string) =
        (find scope name).IsSome

    let equal (left: Raven.Types.Widget) (right: Raven.Types.Widget) =
        left.Packed = right.Packed

    let isValid (widget: Raven.Types.Widget) =
        widget.IsCurrent && R.Rwidget_is_valid widget.Value <> 0

    let create (kind: Raven.Types.WidgetType) : Result<Raven.Types.Widget, RavenError> =
        let id = R.Rwidget_create(enum<R.WidgetType> (int kind))
        if id = R.R_INVALID_ID then Error (Error.lastOr "Widget.create")
        else Ok (Raven.Types.Widget.FromRaw id)

    let destroy (widget: Raven.Types.Widget) =
        if widget.IsCurrent then
            Runtime.destroyHandle Runtime.HandleKind.Widget widget.Packed widget.Value

    let private isSingleChildParent (raw: uint32) =
        match R.Rwidget_get_type raw with
        | R.WidgetType.Border
        | R.WidgetType.SizeBox
        | R.WidgetType.Expander
        | R.WidgetType.Button
        | R.WidgetType.BackgroundBlur -> true
        | _ -> false

    let addChild (parent: Raven.Types.Widget) (child: Raven.Types.Widget)
            : Result<Raven.Types.Widget, RavenError> =
        if not (parent.IsCurrent && child.IsCurrent) then
            Error (Error.invalidHandle "Rwidget_add_child")
        else
            let stale =
                if isSingleChildParent parent.Value then
                    DestroyImpl.collectReplacedChildren parent.Value child.Value
                else [||]
            let raw_value = R.Rwidget_add_child(parent.Value, child.Value)
            if raw_value = R.R_INVALID_ID then
                Error (Error.lastOr "Rwidget_add_child")
            else
                DestroyImpl.pruneCollected stale
                Ok (Raven.Types.Widget.FromRaw raw_value)

    let insertChild (parent: Raven.Types.Widget) (child: Raven.Types.Widget)
            (index: int) : Result<Raven.Types.Widget, RavenError> =
        if not (parent.IsCurrent && child.IsCurrent) then
            Error (Error.invalidHandle "Rwidget_insert_child")
        else
            let stale =
                if isSingleChildParent parent.Value then
                    DestroyImpl.collectReplacedChildren parent.Value child.Value
                else [||]
            let raw_value = R.Rwidget_insert_child(parent.Value, child.Value, index)
            if raw_value = R.R_INVALID_ID then
                Error (Error.lastOr "Rwidget_insert_child")
            else
                DestroyImpl.pruneCollected stale
                Ok (Raven.Types.Widget.FromRaw raw_value)

    let clearChildren (parent: Raven.Types.Widget) =
        if parent.IsCurrent then
            let stale = DestroyImpl.collectChildrenSubtrees parent.Value
            R.Rwidget_clear_children(parent.Value)
            DestroyImpl.pruneCollected stale

    let getType (widget: Raven.Types.Widget) : Raven.Types.WidgetType =
        if widget.IsCurrent then
            enum<Raven.Types.WidgetType> (int (R.Rwidget_get_type widget.Value))
        else Raven.Types.WidgetType.Vbox

    let parent (widget: Raven.Types.Widget) : Raven.Types.Widget voption =
        if widget.IsCurrent then
            let id = R.Rwidget_get_parent widget.Value
            if id = R.R_INVALID_ID then ValueNone
            else ValueSome (Raven.Types.Widget.FromRaw id)
        else ValueNone

    let setEnabled (widget: Raven.Types.Widget) (enabled: bool) =
        if widget.IsCurrent then
            R.Rwidget_set_enabled(widget.Value, if enabled then 1 else 0)

    let isEnabled (widget: Raven.Types.Widget) =
        widget.IsCurrent && R.Rwidget_is_enabled widget.Value <> 0

    let setVisibility (widget: Raven.Types.Widget) (visibility: Raven.Types.Visibility) =
        if widget.IsCurrent then
            R.Rwidget_set_visibility(widget.Value, enum<R.Visibility> (int visibility))

    let setColor (widget: Raven.Types.Widget) (role: Raven.Types.ColorRole)
            (color: Raven.Types.Color) =
        if widget.IsCurrent then
            R.Rwidget_set_color(
                widget.Value,
                enum<R.ColorRole> (int role),
                color.R, color.G, color.B, color.A)

    /// The former setColor: the four components separately. Deprecated:
    /// use setColor, which takes a Color.
    [<Obsolete("Use Widget.setColor, which takes a Color.")>]
    let setColorFloats (widget: Raven.Types.Widget) (role: Raven.Types.ColorRole)
            (r: float32) (g: float32) (b: float32) (a: float32) =
        if widget.IsCurrent then
            R.Rwidget_set_color(
                widget.Value,
                enum<R.ColorRole> (int role),
                r, g, b, a)

    let setTooltip (widget: Raven.Types.Widget) (text: string option) =
        if widget.IsCurrent then
            R.Rwidget_set_tooltip(widget.Value, Option.toObj text)

module LayoutImpl =
    let tabViewGetActive (tabView: Raven.Types.Widget) =
        if tabView.IsCurrent then R.Rtab_view_get_active tabView.Value else 0

    let tabViewSetActive (tabView: Raven.Types.Widget) (index: int) =
        if tabView.IsCurrent then R.Rtab_view_set_active(tabView.Value, index)

    let tabViewGetTab (tabView: Raven.Types.Widget) (index: int) : Raven.Types.Widget voption =
        if tabView.IsCurrent then
            let id = R.Rtab_view_get_tab(tabView.Value, index)
            if id = R.R_INVALID_ID then ValueNone
            else ValueSome (Raven.Types.Widget.FromRaw id)
        else ValueNone

    let tabViewGetTabCount (tabView: Raven.Types.Widget) =
        if tabView.IsCurrent then R.Rtab_view_get_tab_count tabView.Value else 0

module ControlsImpl =
    let labelCreate (text: string) : Result<Raven.Types.Widget, RavenError> =
        let id = R.Rlabel_create text
        if id = R.R_INVALID_ID then Error (Error.lastOr "Controls.labelCreate")
        else Ok (Raven.Types.Widget.FromRaw id)

    let labelGetText (label: Raven.Types.Widget) =
        if label.IsCurrent then Runtime.text (R.Rlabel_get_text label.Value) else ""

    let labelSetText (label: Raven.Types.Widget) (text: string) =
        if label.IsCurrent then R.Rlabel_set_text(label.Value, text)

    let buttonSetText (button: Raven.Types.Widget) (text: string) =
        if button.IsCurrent then R.Rbutton_set_text(button.Value, text)

    let buttonSetStyle (button: Raven.Types.Widget) (style: Raven.Types.ButtonStyle) =
        if button.IsCurrent then
            R.Rbutton_set_style(button.Value, enum<R.ButtonStyle> (int style))

    let checkboxGetText (checkbox: Raven.Types.Widget) =
        if checkbox.IsCurrent then Runtime.text (R.Rcheckbox_get_text checkbox.Value) else ""

    let checkboxIsChecked (checkbox: Raven.Types.Widget) =
        checkbox.IsCurrent && R.Rcheckbox_is_checked checkbox.Value <> 0

    let sliderGetValue (slider: Raven.Types.Widget) =
        if slider.IsCurrent then R.Rslider_get_value slider.Value else 0.0f

    let sliderSetValue (slider: Raven.Types.Widget) (value: float32) =
        if slider.IsCurrent then R.Rslider_set_value(slider.Value, value)

    let spinBoxGetValue (spinBox: Raven.Types.Widget) =
        if spinBox.IsCurrent then R.Rspin_box_get_value spinBox.Value else 0.0

    let comboBoxGetText (comboBox: Raven.Types.Widget) =
        if comboBox.IsCurrent then Runtime.text (R.Rcombo_box_get_text comboBox.Value) else ""

    let comboBoxGetSelected (comboBox: Raven.Types.Widget) =
        if comboBox.IsCurrent then R.Rcombo_box_get_selected comboBox.Value else -1

    let textInputGetText (textInput: Raven.Types.Widget) =
        if textInput.IsCurrent then Runtime.text (R.Rtext_input_get_text textInput.Value) else ""

    let progressBarSetValue (progressBar: Raven.Types.Widget) (value: float32) =
        if progressBar.IsCurrent then R.Rprogress_bar_set_value(progressBar.Value, value)

    let tableGetCell (table: Raven.Types.Widget) (row: int) (column: int) =
        if table.IsCurrent then
            Runtime.text (R.Rtable_get_cell(table.Value, row, column))
        else ""

    let tableGetRowCount (table: Raven.Types.Widget) =
        if table.IsCurrent then R.Rtable_get_row_count table.Value else 0

    let tableGetSelected (table: Raven.Types.Widget) =
        if table.IsCurrent then R.Rtable_get_selected table.Value else -1

    let tableAddRow (table: Raven.Types.Widget) (cells: string option) =
        if table.IsCurrent then R.Rtable_add_row(table.Value, Option.toObj cells) else 0

    let treeViewGetSelectedItem (treeView: Raven.Types.Widget) : Raven.Types.Widget voption =
        if treeView.IsCurrent then
            let id = R.Rtree_view_get_selected_item treeView.Value
            if id = R.R_INVALID_ID then ValueNone
            else ValueSome (Raven.Types.Widget.FromRaw id)
        else ValueNone

    let treeItemGetText (item: Raven.Types.Widget) =
        if item.IsCurrent then Runtime.text (R.Rtree_item_get_text item.Value) else ""

    let treeViewClearItems (treeView: Raven.Types.Widget) =
        if treeView.IsCurrent then
            let stale = DestroyImpl.collectTreeItems treeView
            R.Rtree_view_clear_items treeView.Value
            DestroyImpl.pruneCollected stale

    let datePickerGetText (datePicker: Raven.Types.Widget) =
        if datePicker.IsCurrent then Runtime.text (R.Rdate_picker_get_text datePicker.Value) else ""

    let colorPickerGetHex (picker: Raven.Types.Widget) =
        if picker.IsCurrent then Runtime.text (R.Rcolor_picker_get_hex picker.Value) else ""

    let colorPickerGetColor (picker: Raven.Types.Widget) : float32 * float32 * float32 * float32 =
        if picker.IsCurrent then
            let mutable r = 0.0f
            let mutable g = 0.0f
            let mutable b = 0.0f
            let mutable a = 0.0f
            R.Rcolor_picker_get_color(
                picker.Value,
                NativePtr.toNativeInt &&r,
                NativePtr.toNativeInt &&g,
                NativePtr.toNativeInt &&b,
                NativePtr.toNativeInt &&a)
            r, g, b, a
        else 0.0f, 0.0f, 0.0f, 0.0f

    let toastShow (toast: Raven.Types.Widget) (text: string) (seconds: float) =
        if toast.IsCurrent then R.Rtoast_show(toast.Value, text, seconds)

    let toastClear (toast: Raven.Types.Widget) =
        if toast.IsCurrent then R.Rtoast_clear toast.Value

module TextEditorImpl =
    let getText (editor: Raven.Types.Widget) =
        if editor.IsCurrent then Runtime.text (R.Rtext_editor_get_text editor.Value) else ""

    let setText (editor: Raven.Types.Widget) (text: string) =
        if editor.IsCurrent then R.Rtext_editor_set_text(editor.Value, text)

    let insertText (editor: Raven.Types.Widget) (text: string) =
        if editor.IsCurrent then R.Rtext_editor_insert_text(editor.Value, text)

    let getLength (editor: Raven.Types.Widget) =
        if editor.IsCurrent then R.Rtext_editor_get_length editor.Value else 0

    let getLineCount (editor: Raven.Types.Widget) =
        if editor.IsCurrent then R.Rtext_editor_get_line_count editor.Value else 0

module StyleImpl =
    let setDark (dark: bool) =
        R.Rtheme_set_dark(if dark then 1 else 0)

    let setMetric (metric: Raven.Types.Metric) (value: float32) =
        R.Rtheme_set_metric(enum<R.Metric> (int metric), value)

module ResourcesImpl =
    /// Loads a font file. Releases the font with fontDestroy.
    let fontCreateFromFile (path: string) : Result<Raven.Types.Font, RavenError> =
        let id = R.Rfont_create_from_file path
        if id = R.R_INVALID_ID then Error (Error.lastOr "Resources.fontCreateFromFile")
        else Ok (Raven.Types.Font.FromRaw id)

    let fontDestroy (font: Raven.Types.Font) =
        if font.IsCurrent then
            Runtime.destroyHandle Runtime.HandleKind.Font font.Packed font.Value

    let textureDestroy (texture: Raven.Types.Texture) =
        if texture.IsCurrent then
            Runtime.destroyHandle Runtime.HandleKind.Texture texture.Packed texture.Value

    /// The name of the icon at [index], or None.
    let iconGetName (index: int) : string option =
        R.Ricon_get_name index |> Runtime.textOption

module DialogsImpl =
    /// A message box. Raven shows it and returns the button the user chose.
    /// `window` is None to use the first window of the application; `title`
    /// is None for the default title.
    let messageBox (window: Raven.Types.Window option) (title: string option)
            (text: string) (buttons: Raven.Types.MessageButtons) : Raven.Types.MessageResult =
        if (match window with Some value -> value.IsCurrent | None -> true) then
            R.Rmessage_box(
                (match window with Some value -> value.Value | None -> R.R_INVALID_ID),
                Option.toObj title,
                text,
                enum<R.MessageButtons> (int buttons))
            |> int
            |> enum<Raven.Types.MessageResult>
        else Unchecked.defaultof<Raven.Types.MessageResult>

module FileDialogsImpl =
    let private call (dialog: nativeint -> nativeint)
            (desc: Raven.Types.FileDialogDesc) : string option =
        Raven.Types.FileDialogDesc.withRaw desc (fun raw ->
            let mutable raw = raw
            dialog (NativePtr.toNativeInt &&raw) |> Runtime.textOption)

    /// Asks for files to open. Several paths are returned when the dialog
    /// allows them; the strings are copied before the next dialog.
    let openFile (desc: Raven.Types.FileDialogDesc) : string list =
        Raven.Types.FileDialogDesc.withRaw desc (fun raw ->
            let mutable raw = raw
            let first = R.Rfile_dialog_open(NativePtr.toNativeInt &&raw)
            if first = 0n then []
            else
                let count = R.Rfile_dialog_get_result_count()
                if count <= 0 then [Runtime.text first]
                else
                    [ for index in 0 .. count - 1 ->
                        R.Rfile_dialog_get_result index |> Runtime.text ])

    /// Asks where to save a file; None when the user cancelled.
    let saveFile (desc: Raven.Types.FileDialogDesc) : string option =
        call R.Rfile_dialog_save desc

    /// Asks for a folder; None when the user cancelled.
    let selectFolder (desc: Raven.Types.FileDialogDesc) : string option =
        call R.Rfile_dialog_select_folder desc

module DeviceFilesImpl =
    open System.Threading.Tasks

    /// The native structure and the UTF-8 copies its fields point at. The
    /// async requests keep it alive until their callback fires or
    /// Core.shutdown disposes the active set; Dispose frees everything.
    [<Sealed>]
    type internal PinnedFileDialog(desc: Raven.Types.FileDialogDesc) as this =
        // Every pin not disposed yet is rooted here so shutdown can free the
        // requests whose callback never fires. The lock is shared with the
        // callbacks and shutdown, which may run on different threads.
        static let active = HashSet<PinnedFileDialog>()
        static let activeLock = obj()

        let strings = ResizeArray<nativeint>()
        let mutable filters : GCHandle option = None
        // The native structure lives in unmanaged memory, so Pointer never
        // hands out the address of a boxed copy. `raw` is filled once in the
        // constructor and never mutated after it is copied here.
        let mutable structure : nativeint = 0n
        let mutable disposed = false

        // Runtime.withUtf8 frees its copy when the call returns. These copies
        // must live until the callback, so they are allocated explicitly and
        // freed by Dispose.
        let pin (text: string) =
            if isNull text then 0n
            else
                let pointer = Marshal.StringToCoTaskMemUTF8 text
                strings.Add pointer
                pointer

        let pinOption (text: string option) =
            match text with
            | Some text -> pin text
            | None -> 0n

        do
            // Filled once here, then copied to unmanaged memory and never
            // mutated again: the pointer handed to Raven stays stable.
            let mutable raw = R.FileDialogDesc()
            try
                raw.parent <-
                    (match desc.Parent with
                     | Some window when window.IsCurrent -> window.Value
                     | Some _ | None -> R.R_INVALID_ID)
                raw.title <- pinOption desc.Title
                raw.directory <- pinOption desc.Directory
                raw.file_name <- pinOption desc.FileName
                raw.default_extension <- pinOption desc.DefaultExtension
                raw.flags <- uint32 (int desc.Flags)
                match desc.Filters with
                | [] -> raw.filters <- 0n
                | list ->
                    let array = Array.zeroCreate<R.FileFilter> list.Length
                    list |> List.iteri (fun index filter ->
                        array[index].name <- pin filter.Name
                        array[index].patterns <- pin filter.Patterns)
                    let handle = GCHandle.Alloc(array, GCHandleType.Pinned)
                    filters <- Some handle
                    raw.filters <- handle.AddrOfPinnedObject()
                    raw.filter_count <- array.Length
                let size = Marshal.SizeOf<R.FileDialogDesc>()
                let pointer = Marshal.AllocHGlobal size
                try
                    Marshal.StructureToPtr(raw, pointer, false)
                    structure <- pointer
                with error ->
                    Marshal.FreeHGlobal pointer
                    raise error
                lock activeLock (fun () -> active.Add this |> ignore)
            with error ->
                match filters with
                | Some handle ->
                    filters <- None
                    handle.Free()
                | None -> ()
                for pointer in strings do Marshal.FreeCoTaskMem pointer
                strings.Clear()
                if structure <> 0n then
                    Marshal.FreeHGlobal structure
                    structure <- 0n
                reraise ()

        /// Test hook: the pins that have not been disposed yet.
        static member internal ActiveCount() =
            lock activeLock (fun () -> active.Count)

        /// Frees every pin still active. Runs after Rshutdown, so it must not
        /// call Raven APIs; only managed memory and task allocator pointers.
        static member internal DisposeAll() =
            let pending =
                lock activeLock (fun () ->
                    let pins = Seq.toArray active
                    active.Clear()
                    pins)
            for pin in pending do
                try (pin :> IDisposable).Dispose()
                with error ->
                    // One bad pin must not keep the others alive.
                    Console.Error.WriteLine(
                        sprintf "raven: file dialog shutdown: %s" error.Message)

        member _.Pointer =
            lock activeLock (fun () -> structure)

        interface IDisposable with
            member _.Dispose() =
                // The lock makes repeated disposal safe across the callback
                // and shutdown cleanup threads: the second call sees the
                // handles freed and an empty string list.
                lock activeLock (fun () ->
                    if not disposed then
                        disposed <- true
                        active.Remove this |> ignore
                        if structure <> 0n then
                            Marshal.FreeHGlobal structure
                            structure <- 0n
                        match filters with
                        | Some handle ->
                            filters <- None
                            handle.Free()
                        | None -> ()
                        for pointer in strings do Marshal.FreeCoTaskMem pointer
                        strings.Clear())

    [<Sealed>]
    type private PendingRequest(desc: Raven.Types.FileDialogDesc) as this =
        static let active = HashSet<PendingRequest>()
        static let activeLock = obj()
        static let rootedCallbacks = HashSet<obj>()
        static let rootedLock = obj()

        static do
            Runtime.addCleanupOnce "device-file-requests"
                (fun () -> PendingRequest.ShutdownAll())

        let completion =
            TaskCompletionSource<Raven.Types.PickedFile list * Raven.Types.DeviceResult>(
                TaskCreationOptions.RunContinuationsAsynchronously)
        let pins = PinnedFileDialog desc
        let gate = obj()
        let mutable released = false
        let mutable starting = false
        let mutable stopAction : (unit -> unit) option = None
        let mutable subscription : Subscription option = None

        do
            lock activeLock (fun () -> active.Add this |> ignore)

        let releaseResources () =
            match subscription with
            | Some value ->
                subscription <- None
                value.Dispose()
            | None -> ()
            (pins :> IDisposable).Dispose()

        let finishLocked (complete: unit -> unit) =
            if not released then
                released <- true
                lock activeLock (fun () -> active.Remove this |> ignore)
                try releaseResources ()
                finally complete ()

        // A cancellation/shutdown/callback answer that arrives while the
        // native start call is still running is deferred until EndStart, so
        // PinnedFileDialog is never freed while Raven reads the description.
        let requestFinish (complete: unit -> unit) =
            lock gate (fun () ->
                if not released && stopAction.IsNone then
                    if starting then stopAction <- Some complete
                    else finishLocked complete)

        member _.Task = completion.Task

        member _.Pointer = pins.Pointer

        member _.BeginStart() =
            lock gate (fun () ->
                if released || stopAction.IsSome then false
                else
                    starting <- true
                    true)

        member _.TryBeginNativeStart() =
            lock gate (fun () -> not released && stopAction.IsNone)

        member _.EndStart(error: exn option) =
            lock gate (fun () ->
                starting <- false
                if not released then
                    match stopAction with
                    | Some complete ->
                        stopAction <- None
                        finishLocked complete
                    | None ->
                        match error with
                        | Some error ->
                            finishLocked (fun () ->
                                completion.TrySetException error |> ignore)
                        | None -> ())

        member _.SetSubscription(value: Subscription) =
            lock gate (fun () ->
                if released then value.Dispose()
                else subscription <- Some value)

        member _.Complete(files, outcome) =
            requestFinish (fun () -> completion.TrySetResult(files, outcome) |> ignore)

        member _.Fail(error: exn) =
            requestFinish (fun () -> completion.TrySetException error |> ignore)

        member _.Cancel() =
            requestFinish (fun () -> completion.TrySetCanceled() |> ignore)

        member private _.Shutdown() =
            requestFinish (fun () ->
                completion.TrySetResult([], Raven.Types.DeviceResult.Cancelled) |> ignore)

        static member Root(callback: obj) =
            lock rootedLock (fun () -> rootedCallbacks.Add callback |> ignore)

        static member Unroot(callback: obj) =
            lock rootedLock (fun () -> rootedCallbacks.Remove callback |> ignore)

        static member ShutdownAll() =
            let pending =
                lock activeLock (fun () ->
                    let requests = Seq.toArray active
                    active.Clear()
                    requests)
            for request in pending do
                try request.Shutdown()
                with error ->
                    Console.Error.WriteLine(
                        sprintf "raven: device file shutdown: %s" error.Message)
            lock rootedLock (fun () -> rootedCallbacks.Clear())

    // Shutdown runs this after Rshutdown; freeing the pins never calls Raven.
    do
        Runtime.addCleanupOnce "file-dialog-pins"
            (fun () -> PinnedFileDialog.DisposeAll())

    /// Test hook: the pins retained for requests Raven has not answered yet.
    let internal activeRequestCount () = PinnedFileDialog.ActiveCount()

    /// Test hook: runs after BeginStart and before the native start call.
    let mutable internal testBeforeNativeStart : unit -> unit = ignore

    let private copyPicked (files: nativeint) (count: int) : Raven.Types.PickedFile list =
        if files = 0n || count <= 0 then []
        else
            [ for index in 0 .. count - 1 ->
                let raw =
                    Marshal.PtrToStructure<R.PickedFile>(
                        files + nativeint (index * sizeof<R.PickedFile>))
                { Path = Runtime.textOption raw.path
                  Name = Runtime.text raw.name
                  MimeType = Runtime.textOption raw.mime_type
                  Size = raw.size
                  Width = raw.width
                  Height = raw.height } ]

    let private request (desc: Raven.Types.FileDialogDesc)
            (validate: unit -> unit)
            (start: nativeint -> R.DeviceCallback -> unit)
            : Async<Raven.Types.PickedFile list * Raven.Types.DeviceResult> =
        async {
            if not (CoreImpl.isInitialized ()) then
                return raise (InvalidOperationException("Raven is not initialized"))
            elif not (Runtime.isUiThread ()) then
                return raise (InvalidOperationException(
                    "DeviceFiles requests must start on the UI thread"))
            else
                validate ()
                let pending = PendingRequest desc
                let mutable callback : R.DeviceCallback = null
                callback <-
                    R.DeviceCallback(fun result files count _ ->
                        try
                            Runtime.protect "device file request" (fun () ->
                                try
                                    let picked = copyPicked files count
                                    let outcome =
                                        enum<Raven.Types.DeviceResult> (int result)
                                    pending.Complete(picked, outcome)
                                with error ->
                                    pending.Fail error)
                        finally
                            PendingRequest.Unroot (box callback))
                PendingRequest.Root (box callback)
                let subscription =
                    Subscription.Create(
                        box (callback, pending),
                        fun () -> ())
                pending.SetSubscription subscription
                // Keep hook -> Pointer -> native start -> EndStart in one
                // synchronous function: async cancellation cannot abort
                // between BeginStart and EndStart, so the pins stay alive
                // until the native start call has returned.
                let runStart () =
                    if pending.BeginStart() then
                        try
                            testBeforeNativeStart ()
                            if pending.TryBeginNativeStart() then
                                let pointer = pending.Pointer
                                if pointer = 0n then
                                    raise (InvalidOperationException(
                                        "the file dialog description is not pinned"))
                                start pointer callback
                            else
                                PendingRequest.Unroot (box callback)
                            pending.EndStart None
                        with error ->
                            PendingRequest.Unroot (box callback)
                            pending.EndStart (Some error)
                    else
                        PendingRequest.Unroot (box callback)
                try
                    let! cancellation = Async.OnCancel(fun () -> pending.Cancel())
                    try
                        runStart ()
                        let! result = Async.AwaitTask pending.Task
                        return result
                    finally
                        cancellation.Dispose()
                finally
                    // Covers cancellation before BeginStart or at an await
                    // boundary; while starting it defers until EndStart.
                    pending.Cancel()
        }

    let openFileAsync (desc: Raven.Types.FileDialogDesc)
            : Async<Raven.Types.PickedFile list * Raven.Types.DeviceResult> =
        request desc (fun () -> ()) (fun raw callback ->
            R.Rfile_open_async(raw, callback, 0n))

    let saveFileAsync (desc: Raven.Types.FileDialogDesc) (data: byte[])
            : Async<Raven.Types.PickedFile list * Raven.Types.DeviceResult> =
        request desc (fun () -> ()) (fun raw callback ->
            Runtime.withPinned data (fun pointer size ->
                R.Rfile_save_async(raw, pointer, size, callback, 0n)))

    let exportFileAsync (desc: Raven.Types.FileDialogDesc) (path: string)
            : Async<Raven.Types.PickedFile list * Raven.Types.DeviceResult> =
        request desc
            (fun () ->
                if String.IsNullOrEmpty path then
                    invalidArg "path" "the file path is empty")
            (fun raw callback -> R.Rfile_export_async(raw, path, callback, 0n))

    let selectFolderAsync (desc: Raven.Types.FileDialogDesc)
            : Async<Raven.Types.PickedFile list * Raven.Types.DeviceResult> =
        request desc (fun () -> ()) (fun raw callback ->
            R.Rfile_select_folder_async(raw, callback, 0n))

module Action =
    type private SimpleBinding = R.ActionCallback * obj * Subscription
    type private ParameterBinding = R.ActionParametersCallback * obj * Subscription

    let private bindings = Dictionary<string, SimpleBinding>()
    let private parameterBindings = Dictionary<string, ParameterBinding>()
    let private defaultHandler : (R.ActionCallback * obj * Subscription) option ref = ref None
    let private mapsLock = obj()

    do
        Runtime.addCleanupOnce "actions" (fun () ->
            lock mapsLock (fun () ->
                bindings.Clear()
                parameterBindings.Clear()
                defaultHandler.Value <- None))

    let private disposeReleased (subscriptions: Subscription list) =
        for subscription in subscriptions do
            try subscription.Dispose()
            with error ->
                Console.Error.WriteLine(sprintf "raven: action subscription release: %s" error.Message)

    let private currentSimpleSubscription (name: string) =
        lock mapsLock (fun () ->
            match bindings.TryGetValue name with
            | true, (_, _, subscription) -> Some subscription
            | _ -> None)

    let private currentParameterSubscription (name: string) =
        lock mapsLock (fun () ->
            match parameterBindings.TryGetValue name with
            | true, (_, _, subscription) -> Some subscription
            | _ -> None)

    let private releaseSimple (name: string) (token: obj) =
        let callback =
            lock mapsLock (fun () ->
                match bindings.TryGetValue name with
                | true, (callback, current, _) when obj.ReferenceEquals(current, token) ->
                    Some callback
                | _ -> None)
        match callback with
        | None -> ()
        | Some callback ->
            // Native unbind happens before the managed map changes; the
            // callback stays rooted by the map and Subscription until then.
            if Runtime.isSessionActive() then R.Raction_unbind name
            lock mapsLock (fun () ->
                match bindings.TryGetValue name with
                | true, (_, current, _) when obj.ReferenceEquals(current, token) ->
                    bindings.Remove name |> ignore
                | _ -> ())
            GC.KeepAlive callback

    let private releaseParameter (name: string) (token: obj) =
        let callback =
            lock mapsLock (fun () ->
                match parameterBindings.TryGetValue name with
                | true, (callback, current, _) when obj.ReferenceEquals(current, token) ->
                    Some callback
                | _ -> None)
        match callback with
        | None -> ()
        | Some callback ->
            if Runtime.isSessionActive() then R.Raction_unbind name
            lock mapsLock (fun () ->
                match parameterBindings.TryGetValue name with
                | true, (_, current, _) when obj.ReferenceEquals(current, token) ->
                    parameterBindings.Remove name |> ignore
                | _ -> ())
            GC.KeepAlive callback

    /// Binds [name] to [handler], which receives the widget that fired the
    /// action and the action name. The sender has an invalid handle
    /// (Widget.isValid is false) when a script fires the action. Dispose the
    /// result to unbind it. Raises InvalidOperationException off the UI thread
    /// or before Core.init.
    let bind (name: string) (handler: Raven.Types.Widget -> string -> unit)
            : Result<IDisposable, RavenError> =
        Runtime.assertUiThread "Action.bind"
        if String.IsNullOrWhiteSpace name then
            Error (Error.lastOr "Action.bind")
        else begin
            let callback =
                R.ActionCallback(fun sender action _ ->
                    Runtime.protect ("action " + name) (fun () ->
                        handler (Raven.Types.Widget.FromRaw sender) (Runtime.text action)))
            let token = obj ()
            let oldSimple = currentSimpleSubscription name
            let oldParameter = currentParameterSubscription name
            // Raction_bind replaces the native callback; old subscriptions
            // stay rooted until this call returns.
            R.Raction_bind(name, callback, 0n)
            let subscription =
                Subscription.Create(box (callback, token), fun () ->
                    releaseSimple name token)
            // Managed maps change only after the native bind succeeded.
            lock mapsLock (fun () ->
                parameterBindings.Remove name |> ignore
                bindings[name] <- (callback, token, subscription))
            disposeReleased ([ match oldSimple with Some value -> value | None -> ()
                               match oldParameter with Some value -> value | None -> () ])
            Ok (subscription :> IDisposable)
        end

    let private bindParameters (what: string) (name: string) (signature: string)
            (handler: nativeint -> unit) : Result<IDisposable, RavenError> =
        Runtime.assertUiThread what
        if String.IsNullOrWhiteSpace name then
            Error (Error.lastOr what)
        else begin
            let callback =
                R.ActionParametersCallback(fun context _ ->
                    Runtime.protect (what + " " + name) (fun () ->
                        if R.Raction_get_argument_count context > 0 then
                            handler context))
            let token = obj ()
            let oldSimple = currentSimpleSubscription name
            let oldParameter = currentParameterSubscription name
            match R.Raction_bind_with_parameters(name, signature, callback, 0n) with
            | 0 -> Error (Error.lastOr what)
            | _ ->
                let subscription =
                    Subscription.Create(box (callback, token), fun () ->
                        releaseParameter name token)
                lock mapsLock (fun () ->
                    bindings.Remove name |> ignore
                    parameterBindings[name] <- (callback, token, subscription))
                disposeReleased ([ match oldSimple with Some value -> value | None -> ()
                                   match oldParameter with Some value -> value | None -> () ])
                Ok (subscription :> IDisposable)
        end

    /// Binds [name] to [handler], which receives the first argument of the
    /// action as a number. Dispose the result to unbind it.
    let bindNumber (name: string) (handler: float -> unit)
            : Result<IDisposable, RavenError> =
        bindParameters "Action.bindNumber" name "(value: number)" (fun context ->
            handler (R.Raction_get_number(context, 0)))

    /// Binds [name] to [handler], which receives the first argument of the
    /// action as text. Dispose the result to unbind it.
    let bindText (name: string) (handler: string -> unit)
            : Result<IDisposable, RavenError> =
        bindParameters "Action.bindText" name "(value: string)" (fun context ->
            handler (Runtime.text (R.Raction_get_string(context, 0))))

    /// Binds [name] to [handler], which receives the first argument of the
    /// action as a boolean. Dispose the result to unbind it.
    let bindFlag (name: string) (handler: bool -> unit)
            : Result<IDisposable, RavenError> =
        bindParameters "Action.bindFlag" name "(value: bool)" (fun context ->
            handler (R.Raction_get_bool(context, 0) <> 0))

    /// Installs the handler of the actions no binding takes: it receives the
    /// widget that fired the action (an invalid handle when a script did) and
    /// the name. Raven does not call it for its built-in actions (app.quit,
    /// window.close, theme.*, ...). Dispose the result to clear it; a stale
    /// subscription leaves a newer handler installed. Raises
    /// InvalidOperationException off the UI thread or before Core.init.
    let setDefaultHandler (handler: Raven.Types.Widget -> string -> unit)
            : IDisposable =
        Runtime.assertUiThread "Action.setDefaultHandler"
        let callback =
            R.ActionCallback(fun sender action _ ->
                Runtime.protect "action default handler" (fun () ->
                    handler (Raven.Types.Widget.FromRaw sender) (Runtime.text action)))
        let token = obj ()
        let previous = lock mapsLock (fun () -> defaultHandler.Value)
        // Keep the previous callback rooted across the native replacement.
        R.Raction_set_default_handler(callback, 0n)
        let subscription =
            Subscription.Create(box (callback, token), fun () ->
                let current =
                    lock mapsLock (fun () ->
                        match defaultHandler.Value with
                        | Some (callback, current, _) when obj.ReferenceEquals(current, token) ->
                            Some callback
                        | _ -> None)
                match current with
                | Some callback ->
                    if Runtime.isSessionActive() then
                        R.Raction_set_default_handler(null, 0n)
                    lock mapsLock (fun () ->
                        match defaultHandler.Value with
                        | Some (_, current, _) when obj.ReferenceEquals(current, token) ->
                            defaultHandler.Value <- None
                        | _ -> ())
                    GC.KeepAlive callback
                | None -> ())
        lock mapsLock (fun () ->
            defaultHandler.Value <- Some (callback, token, subscription))
        match previous with
        | Some (_, _, previousSubscription) -> disposeReleased [previousSubscription]
        | None -> ()
        subscription :> IDisposable

    let fire (name: string) =
        R.Raction_fire(name, R.R_INVALID_ID)

    let private unbindNow (name: string) =
        let simpleCallback, simpleSubscription, parameterCallback, parameterSubscription =
            lock mapsLock (fun () ->
                let simpleCallback, simpleSubscription =
                    match bindings.TryGetValue name with
                    | true, (callback, _, subscription) ->
                        Some callback, Some subscription
                    | _ -> None, None
                let parameterCallback, parameterSubscription =
                    match parameterBindings.TryGetValue name with
                    | true, (callback, _, subscription) ->
                        Some callback, Some subscription
                    | _ -> None, None
                simpleCallback, simpleSubscription, parameterCallback, parameterSubscription)
        // Native unbind first, while both old callbacks remain rooted by the
        // maps and subscriptions; then mutate the maps and release.
        if Runtime.isSessionActive() then R.Raction_unbind name
        lock mapsLock (fun () ->
            bindings.Remove name |> ignore
            parameterBindings.Remove name |> ignore)
        match simpleCallback with Some callback -> GC.KeepAlive callback | None -> ()
        match parameterCallback with Some callback -> GC.KeepAlive callback | None -> ()
        disposeReleased ([ match simpleSubscription with Some value -> value | None -> ()
                           match parameterSubscription with Some value -> value | None -> () ])

    /// Removes the binding of [name], if any. On a worker thread the unbind
    /// is queued to the UI thread while Raven is initialized.
    let unbind (name: string) =
        if Runtime.isUiThread() then
            unbindNow name
        elif Runtime.isSessionActive() then
            match UiDispatcher.post
                      (fun () -> Runtime.isSessionActive())
                      (fun () -> unbindNow name) with
            | Some _ -> ()
            | None ->
                if not (Runtime.isSessionActive()) then
                    unbindNow name
                // Otherwise shutdown is in progress: Action cleanup clears
                // the maps; do not touch native state from a worker thread.
        else
            unbindNow name

    let fireFrom (sender: Raven.Types.Widget) (name: string) =
        if sender.IsCurrent then R.Raction_fire(name, sender.Value)

    let isBuiltin (name: string) =
        R.Raction_is_builtin name <> 0

    let setBuiltins (enabled: bool) =
        R.Raction_set_builtins(if enabled then 1 else 0)

module ShellImpl =
    let windowSetIsland (window: Raven.Types.Window) (widget: Raven.Types.Widget option) =
        if window.IsCurrent
           && (match widget with None -> true | Some value -> value.IsCurrent) then
            let replacementRaw =
                match widget with
                | Some value -> value.Value
                | None -> R.R_INVALID_ID
            let oldIsland = R.Rwindow_get_island window.Value
            if oldIsland <> replacementRaw then
                let stale =
                    if oldIsland = R.R_INVALID_ID then [||]
                    else DestroyImpl.collectWidgetSubtree replacementRaw oldIsland
                R.Rwindow_set_island(window.Value, replacementRaw)
                DestroyImpl.pruneCollected stale

    let windowClosePopups (window: Raven.Types.Window) =
        if window.IsCurrent then
            let stale = DestroyImpl.collectPopupSubtrees window.Value
            R.Rwindow_close_popups window.Value
            DestroyImpl.pruneCollected stale

module XmlImpl =
    let windowFromXml (xml: string) : Result<Raven.Types.Window, RavenError> =
        WindowImpl.createFromXml xml

    let windowFromXmlFile (path: string) : Result<Raven.Types.Window, RavenError> =
        WindowImpl.createFromXmlFile path

    let widgetFromXml (xml: string) : Result<Raven.Types.Widget, RavenError> =
        let size = unativeint (Text.Encoding.UTF8.GetByteCount xml)
        let id =
            Runtime.withUtf8 xml (fun pointer ->
                R.Rwidget_create_from_xml(pointer, size))
        if id = R.R_INVALID_ID then Error (Error.lastOr "Xml.widgetFromXml")
        else Ok (Raven.Types.Widget.FromRaw id)

    /// The window or widget a node became the last time the document was
    /// built, or ValueNone.
    let nodeGetWidget (node: Raven.Types.XmlNode) : Raven.Types.Target voption =
        if not node.IsCurrent then ValueNone
        else
            let id = R.Rxml_node_get_widget(node.Value)
            if id = R.R_INVALID_ID then ValueNone
            elif R.Rwindow_is_valid id <> 0 then
                ValueSome (Raven.Types.WindowTarget (Raven.Types.Window.FromRaw id))
            else
                ValueSome (Raven.Types.WidgetTarget (Raven.Types.Widget.FromRaw id))
