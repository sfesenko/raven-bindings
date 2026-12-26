namespace Raven.Types

#nowarn "9" "51" "760"

open System
open System.Runtime.InteropServices
module R = Raven.Raw

[<CompilationRepresentation(CompilationRepresentationFlags.ModuleSuffix)>]
module FileDialogDesc =
    /// Fill one native description from [desc]. [withText] and [withFilters]
    /// scope each text and the filter array while [body] uses them: the sync
    /// path uses stack-backed UTF-8 and pins only the array, while the async
    /// path allocates copies that outlive this call and are freed by its
    /// request object. Both paths write the same fields in the same order.
    let internal buildRaw
            (desc: FileDialogDesc)
            (withText: string option -> (nativeint -> 'a) -> 'a)
            (withFilters: R.FileFilter[] -> (nativeint -> 'a) -> 'a)
            (body: R.FileDialogDesc -> 'a) : 'a =
        let filters = desc.Filters
        let filterCount = List.length filters
        let array =
            if filterCount = 0 then [||]
            else Array.zeroCreate<R.FileFilter> filterCount
        let rec pinFilters (remaining: FileFilter list) index next =
            match remaining with
            | [] -> next ()
            | filter :: rest ->
                withText (Some filter.Name) (fun name ->
                    withText (Some filter.Patterns) (fun patterns ->
                        array[index].name <- name
                        array[index].patterns <- patterns
                        pinFilters rest (index + 1) next))
        let finish title directory fileName defaultExtension filtersPointer =
            let mutable raw = R.FileDialogDesc()
            raw.parent <-
                (match desc.Parent with
                 | Some window when window.IsCurrent -> window.Value
                 | Some _ | None -> R.R_INVALID_ID)
            raw.title <- title
            raw.directory <- directory
            raw.file_name <- fileName
            raw.default_extension <- defaultExtension
            raw.filters <- filtersPointer
            raw.filter_count <- filterCount
            raw.flags <- uint32 (int desc.Flags)
            body raw
        withText desc.Title (fun title ->
            withText desc.Directory (fun directory ->
                withText desc.FileName (fun fileName ->
                    withText desc.DefaultExtension (fun defaultExtension ->
                        if filterCount = 0 then
                            finish title directory fileName defaultExtension 0n
                        else
                            pinFilters filters 0 (fun () ->
                                withFilters array (fun filterPointer ->
                                    finish title directory fileName defaultExtension
                                        filterPointer))))))

    /// Gives [body] the native structure of [desc] while the UTF-8 copies and
    /// the filter array it points at are pinned. Tests inspect the fields.
    let internal withRaw (desc: FileDialogDesc) (body: R.FileDialogDesc -> 'a) : 'a =
        let withText option next =
            match option with
            | None -> next 0n
            | Some text when isNull text -> next 0n
            | Some text -> Raven.Runtime.withUtf8 text next
        let withFilters (filters: R.FileFilter[]) next =
            let handle = GCHandle.Alloc(filters, GCHandleType.Pinned)
            try next (handle.AddrOfPinnedObject())
            finally handle.Free()
        buildRaw desc withText withFilters body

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
[<System.Diagnostics.DebuggerDisplay("{ToString()}")>]
type RavenError =
    { Code : Raven.Types.ErrorCode
      Severity : Raven.Types.ErrorSeverity
      Detail : string }
    override this.ToString() =
        Raven.Runtime.formatRecord "RavenError"
            [ "Code", this.Code.ToString();
              "Severity", this.Severity.ToString();
              "Detail", Raven.Runtime.formatText this.Detail ]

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

    /// The last error Raven recorded, or None. Reading it clears Raven's
    /// process-global error slot; read it immediately after a failed call.
    let getLast () : RavenError option =
        let mutable detail = 0n
        let mutable severity = 0
        let code =
            R.Rerror_get_last(
                NativePtr.toNativeInt &&detail,
                NativePtr.toNativeInt &&severity)
        if int code = int R.Error.NoError then
            None
        else
            Some {
                Code = Raven.Types.ErrorCode.ofInt (int code)
                Severity = Raven.Types.ErrorSeverity.ofInt severity
                Detail = Runtime.text detail
            }

    /// A local error for an operation Raven is not in a state for. Never
    /// calls Raven and never touches Raven's last-error slot.
    let invalidOperation (detail: string) : RavenError =
        { Code = Raven.Types.ErrorCode.Known Raven.Types.Error.ErrorInvalidOperation
          Severity = Raven.Types.ErrorSeverity.Known Raven.Types.Severity.Error
          Detail = detail }

    /// getLast, or a synthetic error saying that [what] failed. Call it
    /// immediately after the failed native call: Raven has one destructive
    /// process-global error slot, not a per-thread or per-call snapshot.
    let lastOr (what: string) : RavenError =
        match getLast () with
        | Some error -> error
        | None -> invalidOperation (what + " failed")

    /// A local error for an invalid argument. Never calls Raven and never
    /// touches Raven's last-error slot.
    let invalidValue (detail: string) : RavenError =
        { Code = Raven.Types.ErrorCode.Known Raven.Types.Error.ErrorInvalidValue
          Severity = Raven.Types.ErrorSeverity.Known Raven.Types.Severity.Error
          Detail = detail }

    /// A local error for a call from a thread other than the UI thread. Never
    /// calls Raven and never touches Raven's last-error slot.
    let wrongThread (detail: string) : RavenError =
        { Code = Raven.Types.ErrorCode.Known Raven.Types.Error.ErrorWrongThread
          Severity = Raven.Types.ErrorSeverity.Known Raven.Types.Severity.Error
          Detail = detail }

    /// A local error for a call before Core.init or after Core.shutdown.
    let notInitialized (detail: string) : RavenError =
        { Code = Raven.Types.ErrorCode.Known Raven.Types.Error.ErrorInvalidOperation
          Severity = Raven.Types.ErrorSeverity.Known Raven.Types.Severity.Error
          Detail = detail }

    /// A stale or invalid typed handle; produced locally without asking Raven
    /// and without touching Raven's last error.
    let invalidHandle (what: string) : RavenError =
        { Code = Raven.Types.ErrorCode.Known Raven.Types.Error.ErrorInvalidId
          Severity = Raven.Types.ErrorSeverity.Known Raven.Types.Severity.Error
          Detail = what + ": stale or invalid handle" }

    let toString (error: RavenError) =
        let severity =
            match error.Severity with
            | Raven.Types.ErrorSeverity.Unknown value -> $"S{value}"
            | Raven.Types.ErrorSeverity.Known value ->
                let text =
                    R.Rseverity_to_string(enum<R.Severity> (int value))
                    |> Runtime.text
                if text = "" || text = "RVN_SEVERITY_UNKNOWN" then
                    $"S{int value}"
                else text
        let code =
            match error.Code with
            | Raven.Types.ErrorCode.Unknown value -> $"E{value}"
            | Raven.Types.ErrorCode.Known value ->
                let text =
                    R.Rerror_to_string(enum<R.Error> (int value))
                    |> Runtime.text
                if text = "" || text = "RVN_ERROR_UNKNOWN" then
                    $"E{int value}"
                else text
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
                            Code = Raven.Types.ErrorCode.ofInt (int code)
                            Severity = Raven.Types.ErrorSeverity.ofInt (int severity)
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
    [<Sealed>]
    type private FloatingDock(areaPacked: uint64, areaRaw: uint32,
            windowPacked: uint64, windowRaw: uint32) =
        member _.AreaPacked = areaPacked
        member _.AreaRaw = areaRaw
        member _.WindowPacked = windowPacked
        member _.WindowRaw = windowRaw
        override _.ToString() = "FloatingDock"
    let private floatingDocks = Dictionary<uint64, ResizeArray<FloatingDock>>()
    let private closeGate = obj()
    let private defaultCloseCallbacks = Dictionary<uint64, R.WindowCloseCallback>()
    let private pendingGate = obj()
    let private pendingPrunes = ResizeArray<uint64[]>()
    // One-shot snapshots taken by native close callbacks before Raven
    // destroys the object. They contain handles that may still be live
    // (application-owned popups): once flushed after native destruction,
    // gone handles are pruned and live ones are simply dropped.
    let private pendingClosePrunes = ResizeArray<uint64[]>()

    let private packCurrent (raw: uint32) : uint64 =
        let epoch = uint64 (Runtime.currentSessionEpoch())
        (epoch <<< 32) ||| uint64 raw

    /// True when the native object behind a packed handle is gone. Destroy
    /// paths are low-frequency, so they read native validity back after the
    /// destroy call before invalidating managed handles.
    let internal nativeHandleGone (packed: uint64) : bool =
        let raw = uint32 packed
        match raw >>> 28 with
        | 1u -> R.Rwindow_is_valid raw = 0
        | 2u -> R.Rwidget_is_valid raw = 0
        | 3u -> R.Rfont_is_valid raw = 0
        | 4u -> R.Rtexture_is_valid raw = 0
        | 5u -> R.Rtimer_is_valid raw = 0
        | 6u -> R.Rtree_item_is_valid raw = 0
        | 7u -> R.Rxml_document_is_valid raw = 0
        | 8u -> R.Rxml_node_is_valid raw = 0
        | 10u -> R.Rshader_is_valid raw = 0
        | 11u -> R.Rtray_is_valid raw = 0
        | 13u -> R.Rmedia_player_is_valid raw = 0
        | _ -> true

    let rec private collectTreeItemInto (set: HashSet<uint64>) (raw: uint32) =
        if raw <> R.R_INVALID_ID
           && R.Rtree_item_is_valid raw <> 0 then
            let packed = packCurrent raw
            if set.Add packed then
                let count = R.Rtree_item_get_child_count raw
                let mutable index = 0
                while index < count do
                    let child = R.Rtree_item_get_child(raw, index)
                    if child <> R.R_INVALID_ID then
                        collectTreeItemInto set child
                    index <- index + 1

    let private collectTreeViewItemsInto (set: HashSet<uint64>) (rawTreeView: uint32) =
        if rawTreeView <> R.R_INVALID_ID
           && R.Rwidget_is_valid rawTreeView <> 0
           && R.Rwidget_get_type rawTreeView = R.WidgetType.TreeView then
            let topCount = R.Rtree_view_get_item_count rawTreeView
            let mutable index = 0
            while index < topCount do
                let item = R.Rtree_view_get_item(rawTreeView, index)
                if item <> R.R_INVALID_ID then
                    collectTreeItemInto set item
                index <- index + 1

    let private collectVideoViewPlayerInto (set: HashSet<uint64>) (raw: uint32) =
        if raw <> R.R_INVALID_ID && R.Rwidget_is_valid raw <> 0
           && R.Rwidget_get_type raw = R.WidgetType.VideoView then
            let player = R.Rvideo_view_get_player raw
            if player <> R.R_INVALID_ID then
                set.Add(packCurrent player) |> ignore

    let rec private collectWidgetTreeInto (set: HashSet<uint64>) (excludeRaw: uint32)
            (raw: uint32) =
        if raw <> R.R_INVALID_ID && raw <> excludeRaw
           && R.Rwidget_is_valid raw <> 0 then
            let packed = packCurrent raw
            if set.Add packed then
                collectTreeViewItemsInto set raw
                collectVideoViewPlayerInto set raw
                let count = R.Rwidget_get_child_count raw
                let mutable index = 0
                while index < count do
                    let child = R.Rwidget_get_child(raw, index)
                    if child <> R.R_INVALID_ID then
                        collectWidgetTreeInto set excludeRaw child
                    index <- index + 1

    let rec private collectWindowTreeInto (set: HashSet<uint64>)
            (visited: HashSet<uint32>) (includeSelf: bool) (rawWindow: uint32) =
        if rawWindow <> R.R_INVALID_ID
           && R.Rwindow_is_valid rawWindow <> 0
           && visited.Add rawWindow then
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
            | _ -> ()
            // Drop the destroyed handle from dock-float families (as home,
            // floating area or floating window).
            floatingDocks.Remove packed |> ignore
            for KeyValue(home, entries) in Seq.toArray floatingDocks do
                let remaining =
                    entries |> Seq.filter (fun entry ->
                        entry.AreaPacked <> packed && entry.WindowPacked <> packed)
                    |> Seq.toArray
                if remaining.Length = 0 then
                    floatingDocks.Remove home |> ignore
                elif remaining.Length <> entries.Count then
                    entries.Clear()
                    entries.AddRange remaining)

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

    let internal reset () =
        lock ownerGate (fun () ->
            windowOwners.Clear()
            ownedWindows.Clear()
            floatingDocks.Clear())
        lock closeGate (fun () -> defaultCloseCallbacks.Clear())
        lock pendingGate (fun () ->
            pendingPrunes.Clear()
            pendingClosePrunes.Clear())

    /// Test hook: (owner/owned window entries, default close hooks).
    let internal stateCounts () =
        let owners =
            lock ownerGate (fun () ->
                windowOwners.Count + ownedWindows.Count)
        let closeHooks =
            lock closeGate (fun () -> defaultCloseCallbacks.Count)
        owners, closeHooks

    /// Expands a collected handle set with the floating dock areas/windows
    /// registered under any home DockArea in it. Destroying a home area (or
    /// its window) destroys its floating family natively, so their handles
    /// and subscriptions must be snapshotted with the home tree.
    let internal floatingDockStateCounts () : int * int =
        lock ownerGate (fun () ->
            floatingDocks.Count,
            (floatingDocks.Values |> Seq.sumBy (fun entries -> entries.Count)))

    let private expandFloatingDocks (set: HashSet<uint64>) =
        let expanded = HashSet<uint64>()
        let mutable progress = true
        while progress do
            progress <- false
            let snapshot = set |> Seq.toArray
            for packed in snapshot do
                if expanded.Add packed then
                    let entries =
                        lock ownerGate (fun () ->
                            match floatingDocks.TryGetValue packed with
                            | true, list -> list.ToArray()
                            | _ -> [||])
                    for entry in entries do
                        if entry.AreaRaw <> R.R_INVALID_ID
                           && R.Rwidget_is_valid entry.AreaRaw <> 0 then
                            let before = set.Count
                            collectWidgetTreeInto set R.R_INVALID_ID entry.AreaRaw
                            if set.Count <> before then progress <- true
                        if entry.WindowRaw <> R.R_INVALID_ID
                           && R.Rwindow_is_valid entry.WindowRaw <> 0 then
                            let before = set.Count
                            collectWindowTreeInto set (HashSet<uint32>()) true entry.WindowRaw
                            if set.Count <> before then progress <- true

    let private collectTreeItemDescendants (raw: uint32) : uint64[] =
        let set = HashSet<uint64>()
        let count = R.Rtree_item_get_child_count raw
        let mutable index = 0
        while index < count do
            let child = R.Rtree_item_get_child(raw, index)
            if child <> R.R_INVALID_ID then
                collectTreeItemInto set child
            index <- index + 1
        Seq.toArray set

    let private widgetDescendants (raw: uint32) : uint64[] =
        let set = HashSet<uint64>()
        if raw <> R.R_INVALID_ID && R.Rwidget_is_valid raw <> 0 then
            collectTreeViewItemsInto set raw
            collectVideoViewPlayerInto set raw
            let count = R.Rwidget_get_child_count raw
            let mutable index = 0
            while index < count do
                let child = R.Rwidget_get_child(raw, index)
                if child <> R.R_INVALID_ID then
                    collectWidgetTreeInto set R.R_INVALID_ID child
                index <- index + 1
            let rootPacked =
                if R.Rwidget_get_type raw = R.WidgetType.DockArea then
                    let packed = packCurrent raw
                    set.Add packed |> ignore
                    Some packed
                else None
            expandFloatingDocks set
            match rootPacked with
            | Some packed -> set.Remove packed |> ignore
            | None -> ()
        Seq.toArray set

    let private collectWindowTree (includeSelf: bool) (rawWindow: uint32) : uint64[] =
        let set = HashSet<uint64>()
        if rawWindow <> R.R_INVALID_ID && R.Rwindow_is_valid rawWindow <> 0 then
            let visited = HashSet<uint32>()
            collectWindowTreeInto set visited includeSelf rawWindow
            expandFloatingDocks set
        Seq.toArray set

    let private windowDescendants (raw: uint32) : uint64[] =
        collectWindowTree false raw

    /// Registers a floating dock area/window created for [homeArea]. Typed
    /// Shell.dockAreaFloatPanel calls this so closing/destroying the home
    /// window later prunes the whole floating family. Floats made by native
    /// tearing without the typed API are not discovered here.
    let internal registerDockFloat (homeArea: Raven.Types.Widget)
            (floatingAreaRaw: uint32) (floatingWindowRaw: uint32) =
        if homeArea.IsCurrent
           && floatingAreaRaw <> R.R_INVALID_ID
           && floatingWindowRaw <> R.R_INVALID_ID then
            let entry =
                FloatingDock(packCurrent floatingAreaRaw, floatingAreaRaw,
                    packCurrent floatingWindowRaw, floatingWindowRaw)
            lock ownerGate (fun () ->
                match floatingDocks.TryGetValue homeArea.Packed with
                | true, entries ->
                    if not (entries.Exists(fun current ->
                                current.AreaPacked = entry.AreaPacked
                                && current.WindowPacked = entry.WindowPacked)) then
                        entries.Add entry
                | _ ->
                    let entries = ResizeArray<FloatingDock>()
                    entries.Add entry
                    floatingDocks[homeArea.Packed] <- entries)

    /// Finds the registered home area of a floating area/window. Used when
    /// Shell.dockAreaFloatPanel is called with the floating area itself, so
    /// the family stays keyed by its real home area.
    let internal findDockFloatHome (floatingArea: Raven.Types.Widget)
            (floatingWindowRaw: uint32) : Raven.Types.Widget voption =
        lock ownerGate (fun () ->
            let matches (entry: FloatingDock) =
                (floatingArea.IsCurrent
                 && entry.AreaPacked = floatingArea.Packed)
                || (floatingWindowRaw <> R.R_INVALID_ID
                    && entry.WindowRaw = floatingWindowRaw)
            let mutable homePacked = None
            for KeyValue(home, entries) in floatingDocks do
                if homePacked.IsNone && entries |> Seq.exists matches then
                    homePacked <- Some home
            match homePacked with
            | Some home -> ValueSome (Raven.Types.Widget.FromRaw (uint32 home))
            | None -> ValueNone)

    let internal collectWidgetSubtree (excludeRaw: uint32) (raw: uint32) : uint64[] =
        let set = HashSet<uint64>()
        collectWidgetTreeInto set excludeRaw raw
        expandFloatingDocks set
        Seq.toArray set

    let internal collectChildrenSubtrees (parentRaw: uint32) : uint64[] =
        let set = HashSet<uint64>()
        if parentRaw <> R.R_INVALID_ID && R.Rwidget_is_valid parentRaw <> 0 then
            let count = R.Rwidget_get_child_count parentRaw
            let mutable index = 0
            while index < count do
                let child = R.Rwidget_get_child(parentRaw, index)
                if child <> R.R_INVALID_ID then
                    collectWidgetTreeInto set R.R_INVALID_ID child
                index <- index + 1
            expandFloatingDocks set
        Seq.toArray set

    let internal collectReplacedChildren (parentRaw: uint32)
            (replacementRaw: uint32) : uint64[] =
        let set = HashSet<uint64>()
        if parentRaw <> R.R_INVALID_ID && R.Rwidget_is_valid parentRaw <> 0 then
            let count = R.Rwidget_get_child_count parentRaw
            let mutable index = 0
            while index < count do
                let child = R.Rwidget_get_child(parentRaw, index)
                if child <> R.R_INVALID_ID && child <> replacementRaw then
                    collectWidgetTreeInto set replacementRaw child
                index <- index + 1
            expandFloatingDocks set
        Seq.toArray set

    let internal collectTreeItems (treeViewRaw: uint32) : uint64[] =
        let set = HashSet<uint64>()
        collectTreeViewItemsInto set treeViewRaw
        Seq.toArray set

    /// The document plus its root/descendant nodes reachable through the C
    /// API. Prolog comments (comments before the root) have no public
    /// traversal API, so their handles cannot be snapshotted and are documented
    /// as a limitation.
    let internal collectDocumentNodes (documentRaw: uint32) : uint64[] =
        let set = HashSet<uint64>()
        if documentRaw <> R.R_INVALID_ID
           && R.Rxml_document_is_valid documentRaw <> 0 then
            let root = R.Rxml_document_get_root documentRaw
            let rec visit (raw: uint32) =
                if raw <> R.R_INVALID_ID
                   && R.Rxml_node_is_valid raw <> 0 then
                    let packed = packCurrent raw
                    if set.Add packed then
                        let count = R.Rxml_node_get_child_count raw
                        let mutable index = 0
                        while index < count do
                            visit (R.Rxml_node_get_child(raw, index))
                            index <- index + 1
            if root <> R.R_INVALID_ID then visit root
        Seq.toArray set

    let internal pruneCollected (handles: seq<uint64>) =
        for handle in handles do
            Runtime.notifyHandleDestroyed handle

    let private handleGoneOrDestroyed (packed: uint64) : bool =
        Runtime.isHandleDestroyed packed || nativeHandleGone packed

    /// Prunes only the collected handles whose native objects are confirmed
    /// gone. Used after operations that can destroy a mixture (for example a
    /// window close that leaves an application-owned popup alive).
    let internal pruneGoneCollected (handles: seq<uint64>) =
        for handle in handles do
            if not (Runtime.isHandleDestroyed handle) && nativeHandleGone handle then
                Runtime.notifyHandleDestroyed handle

    /// Retains handles whose native objects are still valid after a close that
    /// can leave an animated ghost behind; a later frame flushes them once
    /// the native object is destroyed.
    let internal deferPendingPrune (handles: uint64[]) =
        let remaining =
            handles |> Array.filter (fun handle -> not (handleGoneOrDestroyed handle))
        if remaining.Length > 0 then
            lock pendingGate (fun () -> pendingPrunes.Add remaining)

    /// Defers a one-shot snapshot taken by a close callback before Raven
    /// destroys the native object. The callback's return value lets native
    /// destruction proceed synchronously; the next safe-point flush prunes
    /// only confirmed-gone handles and drops still-live ones (for example
    /// application-owned popups detached by a window close) instead of
    /// retaining them forever.
    let private deferClosePrune (handles: uint64[]) =
        // Queue handles whose managed state is still live even if their
        // native object is already gone (for example a close handler that
        // destroyed the page/window before the callback returned): the flush
        // prunes only what native confirms gone, so nothing stale is lost.
        let live =
            handles |> Array.filter (fun handle ->
                not (Runtime.isHandleDestroyed handle))
        if live.Length > 0 then
            lock pendingGate (fun () -> pendingClosePrunes.Add live)

    /// Merges snapshots taken before and after a user close handler so
    /// children/objects destroyed or added by the handler are not missed.
    let internal mergeCloseSnapshots (snapshots: uint64[] seq) : uint64[] =
        let set = HashSet<uint64>()
        for snapshot in snapshots do
            for handle in snapshot do
                set.Add handle |> ignore
        Seq.toArray set

    let internal deferCloseSnapshot (handles: uint64[]) =
        deferClosePrune handles

    /// Prunes deferred snapshots whose native objects have since gone. The
    /// pending list is swapped out under the lock so listener callbacks can
    /// safely re-enter or destroy handles; still-live handles stay queued.
    /// One-shot close snapshots are pruned once and never retained. While a
    /// native dispatch/destruction is active nothing is finalized: snapshots
    /// and deferred handle notifications stay queued for the next safe point.
    let internal flushPendingPrunes () =
        if not (Runtime.isUiThread()) then ()
        elif Runtime.isNativeDispatchActive() then ()
        else
            Runtime.drainDeferredHandleDestroyed()
            if Runtime.isNativeDispatchActive() then () else
            let batch, closeBatch =
                lock pendingGate (fun () ->
                    let current =
                        if pendingPrunes.Count = 0 then [||]
                        else
                            let value = pendingPrunes.ToArray()
                            pendingPrunes.Clear()
                            value
                    let close =
                        if pendingClosePrunes.Count = 0 then [||]
                        else
                            let value = pendingClosePrunes.ToArray()
                            pendingClosePrunes.Clear()
                            value
                    current, close)
            if batch.Length > 0 then
                let stillPending = ResizeArray<uint64[]>()
                for handles in batch do
                    pruneGoneCollected handles
                    let remaining =
                        handles |> Array.filter (fun handle -> not (handleGoneOrDestroyed handle))
                    if remaining.Length > 0 then stillPending.Add remaining
                if stillPending.Count > 0 then
                    lock pendingGate (fun () -> pendingPrunes.AddRange stillPending)
            for handles in closeBatch do
                pruneGoneCollected handles
            Runtime.drainDeferredHandleDestroyed()

    let internal snapshotPopups (windowRaw: uint32) : (uint32 * uint64[])[] =
        let result = ResizeArray<uint32 * uint64[]>()
        if windowRaw <> R.R_INVALID_ID && R.Rwindow_is_valid windowRaw <> 0 then
            let count = R.Rwindow_get_popup_count windowRaw
            let mutable index = 0
            while index < count do
                let popup = R.Rwindow_get_popup(windowRaw, index)
                if popup <> R.R_INVALID_ID then
                    result.Add(popup, collectWidgetSubtree R.R_INVALID_ID popup)
                index <- index + 1
        result.ToArray()

    /// Prunes only the snapshotted popup handles whose native objects are
    /// confirmed gone. C destroys dialog popups on close but keeps
    /// application-owned popups (Rpopup_open) alive and reopenable, and a
    /// dialog close also detaches (without destroying) app popups stacked
    /// above it, so absence from the popup list is not a destroy signal.
    let internal pruneGonePopups (snapshot: (uint32 * uint64[])[]) =
        for (_root, handles) in snapshot do
            pruneGoneCollected handles

    /// Snapshots the managed tree of a window while it is still native-valid.
    /// Returns empty if the window was already destroyed by a handler.
    let internal collectWindowCloseSnapshot (windowRaw: uint32) : uint64[] =
        if windowRaw <> R.R_INVALID_ID && R.Rwindow_is_valid windowRaw <> 0 then
            collectWindowTree true windowRaw
        else [||]

    /// Snapshots a widget subtree while it is still native-valid.
    let internal collectWidgetCloseSnapshot (widgetRaw: uint32) : uint64[] =
        if widgetRaw <> R.R_INVALID_ID && R.Rwidget_is_valid widgetRaw <> 0 then
            collectWidgetSubtree R.R_INVALID_ID widgetRaw
        else [||]

    /// Queues close snapshots regardless of whether the handler allowed,
    /// refused or raised; the flush prunes only handles confirmed gone.
    let internal deferCloseSnapshots (snapshots: uint64[] seq) =
        deferClosePrune (mergeCloseSnapshots snapshots)

    /// Snapshots the managed tree of a window that a native close callback
    /// is about to let Raven destroy. Raven invokes the close callback before
    /// destroying the window, so pruning must wait for a safe point after the
    /// native destruction; the snapshot is discarded from the one-shot queue
    /// once pruned. Application-owned popups that stay valid are left intact.
    let internal deferWindowClosePrune (windowRaw: uint32) =
        deferClosePrune (collectWindowCloseSnapshot windowRaw)

    /// Snapshots a widget subtree that a native close callback is about to
    /// let Raven destroy (for example a TabView page). Pruned at the next
    /// safe point only for handles confirmed gone.
    let internal deferWidgetClosePrune (widgetRaw: uint32) =
        deferClosePrune (collectWidgetCloseSnapshot widgetRaw)

    /// Handles that closing [panelRaw] in [areaRaw] can destroy: the panel
    /// subtree, plus its floating area/window when the panel is the last one
    /// in a floating area (real or in-window). The containing area is derived
    /// from the panel's parent (not by comparing it with [areaRaw]), because
    /// callers may pass the floating area itself and native close always acts
    /// on the panel's actual containing area. Returning to the home area is
    /// not a destroy.
    let internal collectDockPanelCloseHandles (_areaRaw: uint32) (panelRaw: uint32) : uint64[] =
        let set = HashSet<uint64>()
        if panelRaw <> R.R_INVALID_ID && R.Rwidget_is_valid panelRaw <> 0 then
            for handle in collectWidgetSubtree R.R_INVALID_ID panelRaw do
                set.Add handle |> ignore
            let panelParent = R.Rwidget_get_parent panelRaw
            if panelParent <> R.R_INVALID_ID && R.Rwidget_is_valid panelParent <> 0
               && R.Rwidget_get_type panelParent = R.WidgetType.DockArea
               && R.Rwidget_get_child_count panelParent = 1 then
                // Ask native whether the parent area is a floating area (it
                // has a home and answers with its floating window).
                let floatingWindow =
                    R.Rdock_area_get_panel_window(panelParent, panelRaw)
                let parentIsFloating = floatingWindow <> R.R_INVALID_ID
                if parentIsFloating then
                    for handle in collectWidgetSubtree R.R_INVALID_ID panelParent do
                        set.Add handle |> ignore
                    // An in-window floating area is a child of its home area
                    // in the same window; a native float has its own window.
                    let parentParent = R.Rwidget_get_parent panelParent
                    let parentIsLocal =
                        parentParent <> R.R_INVALID_ID
                        && R.Rwidget_is_valid parentParent <> 0
                        && R.Rwidget_get_type parentParent = R.WidgetType.DockArea
                    if not parentIsLocal
                       && R.Rwindow_is_valid floatingWindow <> 0 then
                        for handle in collectWindowTree true floatingWindow do
                            set.Add handle |> ignore
        Seq.toArray set

    let internal deferDockPanelClosePrune (areaRaw: uint32) (panelRaw: uint32) =
        deferClosePrune (collectDockPanelCloseHandles areaRaw panelRaw)

    let internal deferDockPanelCloseSnapshots (snapshots: uint64[] seq) =
        deferClosePrune (mergeCloseSnapshots snapshots)

    let internal collectWindowSubtreeForClose (window: Raven.Types.Window) : uint64[] =
        collectWindowTree true window.Value

    /// Installs the default close hook of [window] (pruning the managed
    /// subtree when Raven closes it). Idempotent: an already installed hook is
    /// left untouched, so a user close callback already in place is preserved.
    let internal installWindowCloseHook (window: Raven.Types.Window) =
        if window.IsCurrent then
            let callback =
                lock closeGate (fun () ->
                    if defaultCloseCallbacks.ContainsKey window.Packed then None
                    else
                        let value =
                            R.WindowCloseCallback(fun rawWindow _user ->
                                deferWindowClosePrune rawWindow
                                1)
                        defaultCloseCallbacks[window.Packed] <- value
                        Some value)
            match callback with
            | Some value -> R.Rwindow_set_close_callback(window.Value, value, 0n)
            | None -> ()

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

    /// Installs the managed close hook of a typed dock floating window. It
    /// snapshots the window tree, returns its panels home like Raven's native
    /// rvn_dock_float_closing callback, and lets native destruction proceed.
    /// Replacing the native callback with this rooted delegate means raw
    /// Rwindow_close, host close events and OS closes queue managed pruning.
    let internal installDockFloatCloseHook (homeArea: Raven.Types.Widget)
            (window: Raven.Types.Window) (floatingAreaRaw: uint32) =
        if window.IsCurrent && homeArea.IsCurrent
           && floatingAreaRaw <> R.R_INVALID_ID then
            let callback =
                lock closeGate (fun () ->
                    if defaultCloseCallbacks.ContainsKey window.Packed then None
                    else
                        let value =
                            R.WindowCloseCallback(fun rawWindow _user ->
                                Runtime.protectRet 1 "dock float close" (fun () ->
                                    deferWindowClosePrune rawWindow
                                    let homeRaw = homeArea.Value
                                    let areaId = floatingAreaRaw
                                    let mutable guard = 0
                                    while guard < 65536
                                          && R.Rwidget_is_valid areaId <> 0
                                          && R.Rwindow_is_valid rawWindow <> 0
                                          && R.Rwidget_is_valid homeRaw <> 0
                                          && R.Rwidget_get_child_count areaId > 0 do
                                        let panelRaw = R.Rwidget_get_child(areaId, 0)
                                        if panelRaw = R.R_INVALID_ID then
                                            guard <- 65536
                                        else
                                            R.Rdock_area_dock_panel(homeRaw, panelRaw)
                                            guard <- guard + 1
                                    1))
                        defaultCloseCallbacks[window.Packed] <- value
                        Some value)
            match callback with
            | Some value -> R.Rwindow_set_close_callback(window.Value, value, 0n)
            | None -> ()

    let private destroyTreeItemNow (raw: uint32) : bool =
        if raw = R.R_INVALID_ID || R.Rtree_item_is_valid raw = 0 then
            true
        else
            let descendants = collectTreeItemDescendants raw
            R.Rtree_item_destroy raw
            if R.Rtree_item_is_valid raw = 0 then
                pruneGoneCollected descendants
                true
            else false

    let private destroyWidgetNow (raw: uint32) : bool =
        if raw = R.R_INVALID_ID || R.Rwidget_is_valid raw = 0 then
            true
        else
            let descendants = widgetDescendants raw
            R.Rwidget_destroy raw
            if R.Rwidget_is_valid raw = 0 then
                pruneGoneCollected descendants
                true
            else false

    let private destroyWindowNow (raw: uint32) : bool =
        if raw = R.R_INVALID_ID || R.Rwindow_is_valid raw = 0 then
            true
        else
            let descendants = windowDescendants raw
            R.Rwindow_destroy raw
            if R.Rwindow_is_valid raw = 0 then
                pruneGoneCollected descendants
                true
            else false

    let register () =
        if not registered.Value then
            registered.Value <- true
            Runtime.setWindowDestroyFlush flushPendingPrunes
            Runtime.addHandleDestroyListener (fun packed ->
                forgetWindowOwnership packed
                lock closeGate (fun () ->
                    defaultCloseCallbacks.Remove packed |> ignore))
            Runtime.registerDestroy Runtime.HandleKind.Window (fun _ packedRaw ->
                destroyWindowNow (uint32 packedRaw))
            Runtime.registerDestroy Runtime.HandleKind.Widget (fun _ packedRaw ->
                let raw = uint32 packedRaw
                if Runtime.isTreeItemRaw raw then destroyTreeItemNow raw
                else destroyWidgetNow raw)
            Runtime.registerDestroy Runtime.HandleKind.Font (fun _ raw ->
                if R.Rfont_is_valid raw = 0 then true
                else
                    R.Rfont_destroy raw
                    R.Rfont_is_valid raw = 0)
            Runtime.registerDestroy Runtime.HandleKind.Texture (fun _ raw ->
                if R.Rtexture_is_valid raw = 0 then true
                else
                    R.Rtexture_destroy raw
                    R.Rtexture_is_valid raw = 0)
            Runtime.registerDestroy Runtime.HandleKind.Document (fun _ raw ->
                if R.Rxml_document_is_valid raw = 0 then true
                else
                    let nodes = collectDocumentNodes raw
                    R.Rxml_document_destroy raw
                    if R.Rxml_document_is_valid raw = 0 then
                        pruneGoneCollected nodes
                        true
                    else false)
            Runtime.registerDestroy Runtime.HandleKind.Shader (fun _ raw ->
                if R.Rshader_is_valid raw = 0 then true
                else
                    R.Rshader_destroy raw
                    R.Rshader_is_valid raw = 0)
            Runtime.registerDestroy Runtime.HandleKind.MediaPlayer (fun _ raw ->
                if R.Rmedia_player_is_valid raw = 0 then true
                else
                    R.Rmedia_player_destroy raw
                    R.Rmedia_player_is_valid raw = 0)

/// Stable dispatcher for DockArea.onClose. Raven copies an area's close
/// callback and user_data to every floating/local area of its family; those
/// native copies outlive a managed subscription. A single module-level
/// rooted delegate plus a per-home-area key keeps all copies safe: they call
/// the dispatcher, which looks up the current handler for that area (so a
/// rebound handler works on existing floats, and a disposed one allows the
/// close without touching a freed delegate).
module internal DockCloseImpl =
    open System.Collections.Generic

    let private gate = obj()
    let mutable private nextId = 0L
    let private areaIds = Dictionary<uint64, nativeint>()
    let private handlers = Dictionary<nativeint, Raven.Types.Widget -> bool>()
    let private registrations = Dictionary<nativeint, obj>()

    let private dispatcher =
        R.DockCloseCallback(fun area panel userData ->
            let handler =
                lock gate (fun () ->
                    match handlers.TryGetValue userData with
                    | true, value -> Some value
                    | _ -> None)
            match handler with
            | None ->
                let before = DestroyImpl.collectDockPanelCloseHandles area panel
                DestroyImpl.deferDockPanelCloseSnapshots [ before ]
                1
            | Some handler ->
                let before = DestroyImpl.collectDockPanelCloseHandles area panel
                let allowed =
                    Runtime.protectRet false "dockarea close" (fun () ->
                        handler (Raven.Types.Widget.FromRaw panel))
                let after = DestroyImpl.collectDockPanelCloseHandles area panel
                // Queue merged before/after snapshots even when the handler
                // refuses or raises after mutating (for example docking the
                // panel home, which already destroyed an emptied float).
                DestroyImpl.deferDockPanelCloseSnapshots [ before; after ]
                if allowed then 1 else 0)

    let reset () =
        lock gate (fun () ->
            nextId <- 0L
            areaIds.Clear()
            handlers.Clear()
            registrations.Clear())

    do Runtime.addHandleDestroyListener (fun packed ->
        lock gate (fun () ->
            match areaIds.TryGetValue packed with
            | true, id ->
                areaIds.Remove packed |> ignore
                handlers.Remove id |> ignore
                registrations.Remove id |> ignore
            | _ -> ()))

    /// Installs [handler] on [area]'s stable close callback slot and returns
    /// the registration token. Replacing the handler reuses the same key so
    /// native floating copies pick up the new handler.
    let register (area: Raven.Types.Widget) (handler: Raven.Types.Widget -> bool) : obj =
        let token = obj ()
        let id =
            lock gate (fun () ->
                let id =
                    match areaIds.TryGetValue area.Packed with
                    | true, existing -> existing
                    | _ ->
                        nextId <- nextId + 1L
                        let value = nativeint nextId
                        areaIds[area.Packed] <- value
                        value
                handlers[id] <- handler
                registrations[id] <- token
                id)
        R.Rdock_area_set_close_callback(area.Value, dispatcher, id)
        token

    /// Stops invoking the handler for [area] if [token] is still its current
    /// registration. The native callback stays in place (with the rooted
    /// dispatcher) so native floating copies safely default to allowing the
    /// close and pruning their destroyed handles.
    let uninstall (area: Raven.Types.Widget) (token: obj) =
        lock gate (fun () ->
            match areaIds.TryGetValue area.Packed with
            | true, id ->
                match registrations.TryGetValue id with
                | true, current when obj.ReferenceEquals(current, token) ->
                    registrations.Remove id |> ignore
                    handlers.Remove id |> ignore
                | _ -> ()
            | _ -> ())

module internal CoreImpl =
    let defaultInitDesc : Raven.Types.InitDesc = {
        AppName = "Raven application"
        Backend = Raven.Types.Backend.Default
        WorkerThreads = 0
        DisableRenderThread = false
        DisableVsync = false
        EnableValidation = false
        Headless = false
        UiScale = 1.0f
    }

    let private timers = Dictionary<uint32, R.TimerCallback>()

    /// Starts Raven. The calling thread becomes the UI thread.
    let init (desc: Raven.Types.InitDesc) : Result<unit, RavenError> =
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
            DestroyImpl.reset ()
            DockCloseImpl.reset ()
            timers.Clear()
            Ok ()
        end else Error (Error.lastOr "Core.init")

    let isInitialized () = R.Ris_initialized() <> 0
    let isRunning () = R.Ris_running() <> 0
    let drawFrame () =
        try Runtime.withNativeDispatch (fun () -> R.Rdraw_frame() <> 0)
        finally DestroyImpl.flushPendingPrunes()
    let waitFrame (seconds: float) =
        try Runtime.withNativeDispatch (fun () -> R.Rwait_frame seconds <> 0)
        finally DestroyImpl.flushPendingPrunes()
    let quit (code: int) = R.Rquit code
    let getVersion () = Runtime.text (R.Rget_version())
    let getDeltaTime () = R.Rget_delta_time()
    let getTime () = R.Rget_time()

    let memoryStats () : Raven.Types.MemoryStats =
        let mutable stats = R.MemoryStats()
        R.Rmemory_get_stats(NativePtr.toNativeInt &&stats)
        { UsedBytes = uint64 stats.used_bytes
          PeakBytes = uint64 stats.peak_bytes
          ReservedBytes = uint64 stats.reserved_bytes
          AllocationCount = uint64 stats.allocation_count
          TotalAllocations = uint64 stats.total_allocations }

    do
        Runtime.registerDestroy Runtime.HandleKind.Timer (fun _ raw ->
            if R.Rtimer_is_valid raw <> 0 then R.Rtimer_destroy raw
            if R.Rtimer_is_valid raw = 0 then
                timers.Remove raw |> ignore
                true
            else false)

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
                DestroyImpl.reset ()
                DockCloseImpl.reset ()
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
        if Double.IsNaN seconds || seconds < 0.0 then
            Error (Error.invalidValue "Core.timerStart: invalid interval")
        else begin
            Runtime.assertUiThread "Core.timerStart"
            let epoch = Runtime.currentSessionEpoch ()
            let callback = R.TimerCallback(fun timer _ ->
                if not repeating then
                    timers.Remove timer |> ignore
                    // C has already removed the one-shot timer from its pool
                    // before invoking this callback: invalidate its handle
                    // before user code can observe it.
                    let packed = (uint64 epoch <<< 32) ||| uint64 timer
                    Runtime.markHandleDestroyed packed
                Runtime.protect "timer" handler)
            let created =
                R.Rtimer_create(seconds, (if repeating then 1 else 0), callback, 0n)
            if created = R.R_INVALID_ID then
                Error (Error.lastOr "Core.timerStart")
            else begin
                timers[created] <- callback
                Ok (Raven.Types.Timer.FromRaw created)
            end
        end

    let timerStop (timer: Raven.Types.Timer) =
        if timer.IsCurrent then
            Runtime.assertUiThread "Core.timerStop"
            Runtime.destroyHandle Runtime.HandleKind.Timer timer.Packed timer.Value |> ignore

module internal WindowImpl =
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
            Runtime.destroyHandle Runtime.HandleKind.Window window.Packed window.Value |> ignore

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
            Runtime.assertUiThread "Window.setContent"
            let oldRoot = R.Rwindow_get_content window.Value
            if oldRoot <> content.Value then
                let stale =
                    if oldRoot = R.R_INVALID_ID then [||]
                    else DestroyImpl.collectWidgetSubtree content.Value oldRoot
                R.Rwindow_set_content(window.Value, content.Value)
                // Prune handles of the old content that are confirmed gone.
                if R.Rwindow_get_content window.Value = content.Value then
                    DestroyImpl.pruneGoneCollected stale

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
            Runtime.assertUiThread "Window.close"
            let nativeValid = R.Rwindow_is_valid window.Value <> 0
            let collected =
                if nativeValid then DestroyImpl.collectWindowSubtreeForClose window
                else [||]
            if nativeValid then
                Runtime.withNativeDispatch (fun () -> R.Rwindow_close window.Value)
            if Runtime.isHandleDestroyed window.Packed
               || not nativeValid
               || R.Rwindow_is_valid window.Value = 0 then
                DestroyImpl.pruneGoneCollected collected
                if not (Runtime.isHandleDestroyed window.Packed) then
                    Runtime.notifyHandleDestroyed window.Packed
            DestroyImpl.flushPendingPrunes()

    let frameStats (window: Raven.Types.Window) : Raven.Types.FrameStats =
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

module internal WidgetImpl =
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
        if not widget.IsCurrent then false
        elif Runtime.isTreeItemRaw widget.Value then
            R.Rtree_item_is_valid widget.Value <> 0
        else
            R.Rwidget_is_valid widget.Value <> 0

    let create (kind: Raven.Types.WidgetType) : Result<Raven.Types.Widget, RavenError> =
        let id = R.Rwidget_create(enum<R.WidgetType> (int kind))
        if id = R.R_INVALID_ID then Error (Error.lastOr "Widget.create")
        else Ok (Raven.Types.Widget.FromRaw id)

    let destroy (widget: Raven.Types.Widget) =
        if widget.IsCurrent then
            Runtime.destroyHandle Runtime.HandleKind.Widget widget.Packed widget.Value |> ignore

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
            Runtime.assertUiThread "Widget.addChild"
            let stale =
                if isSingleChildParent parent.Value then
                    DestroyImpl.collectReplacedChildren parent.Value child.Value
                else [||]
            let raw_value = R.Rwidget_add_child(parent.Value, child.Value)
            if raw_value = R.R_INVALID_ID then
                Error (Error.lastOr "Rwidget_add_child")
            else begin
                if stale.Length > 0 then DestroyImpl.pruneGoneCollected stale
                Ok (Raven.Types.Widget.FromRaw raw_value)
            end

    let insertChild (parent: Raven.Types.Widget) (child: Raven.Types.Widget)
            (index: int) : Result<Raven.Types.Widget, RavenError> =
        if not (parent.IsCurrent && child.IsCurrent) then
            Error (Error.invalidHandle "Rwidget_insert_child")
        else
            Runtime.assertUiThread "Widget.insertChild"
            let stale =
                if isSingleChildParent parent.Value then
                    DestroyImpl.collectReplacedChildren parent.Value child.Value
                else [||]
            let raw_value = R.Rwidget_insert_child(parent.Value, child.Value, index)
            if raw_value = R.R_INVALID_ID then
                Error (Error.lastOr "Rwidget_insert_child")
            else begin
                if stale.Length > 0 then DestroyImpl.pruneGoneCollected stale
                Ok (Raven.Types.Widget.FromRaw raw_value)
            end

    let clearChildren (parent: Raven.Types.Widget) =
        if parent.IsCurrent then
            Runtime.assertUiThread "Widget.clearChildren"
            let stale = DestroyImpl.collectChildrenSubtrees parent.Value
            R.Rwidget_clear_children(parent.Value)
            if stale.Length > 0 then DestroyImpl.pruneGoneCollected stale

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

module internal LayoutImpl =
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

module internal ControlsImpl =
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
        if item.IsCurrent && Runtime.isTreeItemRaw item.Value then
            Runtime.text (R.Rtree_item_get_text item.Value)
        else ""

    let treeItemDestroy (item: Raven.Types.Widget) =
        if item.IsCurrent && Runtime.isTreeItemRaw item.Value then
            Runtime.destroyHandle Runtime.HandleKind.Widget item.Packed item.Value |> ignore

    let treeViewClearItems (treeView: Raven.Types.Widget) =
        if treeView.IsCurrent && not (Runtime.isTreeItemRaw treeView.Value) then
            Runtime.assertUiThread "Controls.treeViewClearItems"
            if R.Rwidget_get_type treeView.Value = R.WidgetType.TreeView then
                let stale = DestroyImpl.collectTreeItems treeView.Value
                R.Rtree_view_clear_items treeView.Value
                // Only prune when the tree really has no items left.
                if R.Rtree_view_get_item_count treeView.Value = 0 then
                    DestroyImpl.pruneGoneCollected stale

    let windowClosePopups (window: Raven.Types.Window) =
        if window.IsCurrent then
            Runtime.assertUiThread "Controls.windowClosePopups"
            let snapshot = DestroyImpl.snapshotPopups window.Value
            R.Rwindow_close_popups window.Value
            DestroyImpl.pruneGonePopups snapshot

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

module internal TextEditorImpl =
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

module internal StyleImpl =
    let setDark (dark: bool) =
        R.Rtheme_set_dark(if dark then 1 else 0)

    let setMetric (metric: Raven.Types.Metric) (value: float32) =
        R.Rtheme_set_metric(enum<R.Metric> (int metric), value)

module internal ResourcesImpl =
    /// Loads a font file. Releases the font with fontDestroy.
    let fontCreateFromFile (path: string) : Result<Raven.Types.Font, RavenError> =
        let id = R.Rfont_create_from_file path
        if id = R.R_INVALID_ID then Error (Error.lastOr "Resources.fontCreateFromFile")
        else Ok (Raven.Types.Font.FromRaw id)

    let fontDestroy (font: Raven.Types.Font) =
        if font.IsCurrent then
            Runtime.destroyHandle Runtime.HandleKind.Font font.Packed font.Value |> ignore

    let textureDestroy (texture: Raven.Types.Texture) =
        if texture.IsCurrent then
            Runtime.destroyHandle Runtime.HandleKind.Texture texture.Packed texture.Value |> ignore

    /// The name of the icon at [index], or None.
    let iconGetName (index: int) : string option =
        R.Ricon_get_name index |> Runtime.textOption

module internal DialogsImpl =
    let private closeWithPopups (what: string) (widget: Raven.Types.Widget)
            (close: unit -> unit) =
        if widget.IsCurrent then
            Runtime.assertUiThread what
            let windowRaw = R.Rwidget_get_window widget.Value
            let snapshot = DestroyImpl.snapshotPopups windowRaw
            close ()
            DestroyImpl.pruneGonePopups snapshot

    let private rootWidgetRaw (raw: uint32) : uint32 =
        let mutable current = raw
        let mutable parent = R.Rwidget_get_parent current
        let mutable depth = 0
        while parent <> R.R_INVALID_ID && depth < 65536 do
            current <- parent
            parent <- R.Rwidget_get_parent current
            depth <- depth + 1
        current

    let dialogClose (widget: Raven.Types.Widget) (result: int) =
        if widget.IsCurrent then
            Runtime.assertUiThread "Dialogs.dialogClose"
            let windowRaw = R.Rwidget_get_window widget.Value
            let snapshot = DestroyImpl.snapshotPopups windowRaw
            let dialogRoot = rootWidgetRaw widget.Value
            let dialogHandles =
                DestroyImpl.collectWidgetSubtree R.R_INVALID_ID dialogRoot
            R.Rdialog_close(widget.Value, result)
            // Closed synchronously (hidden windows or animations disabled):
            // prune now. With animations on a shown window the dialog root
            // becomes a ghost and is destroyed on a later paint, so keep the
            // handles pending until a frame confirms the native objects gone.
            DestroyImpl.pruneGonePopups snapshot
            DestroyImpl.pruneGoneCollected dialogHandles
            DestroyImpl.deferPendingPrune dialogHandles

    let popupClose (widget: Raven.Types.Widget) (result: int) =
        closeWithPopups "Dialogs.popupClose" widget (fun () ->
            R.Rpopup_close(widget.Value, result))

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

module internal FileDialogsImpl =
    let private assertDialogGuard (what: string) =
        if not (Runtime.isSessionActive ()) then
            raise (InvalidOperationException(
                $"Raven.{what} requires an initialized Raven session"))
        elif not (Runtime.isUiThread ()) then
            raise (InvalidOperationException(
                $"Raven.{what} must be called from the UI thread"))

    let private call (what: string) (dialog: nativeint -> nativeint)
            (desc: Raven.Types.FileDialogDesc) : string option =
        assertDialogGuard what
        Raven.Types.FileDialogDesc.withRaw desc (fun raw ->
            let mutable raw = raw
            dialog (NativePtr.toNativeInt &&raw) |> Runtime.textOption)

    let private readOpen (desc: Raven.Types.FileDialogDesc) : string list =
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

    /// Asks for files to open. Several paths are returned when the dialog
    /// allows them; an empty list means the user cancelled. The strings are
    /// copied before the next dialog. Raises InvalidOperationException off
    /// the UI thread or before Core.init.
    let openFile (desc: Raven.Types.FileDialogDesc) : string list =
        assertDialogGuard "FileDialogs.openFile"
        readOpen desc

    /// [openFile] with guard failures returned as [Error] (uninitialized or
    /// wrong thread) instead of raised. A cancelled dialog is [Ok []]; it
    /// does not read or clear Raven's last-error slot.
    let tryOpenFile (desc: Raven.Types.FileDialogDesc)
            : Result<string list, RavenError> =
        if not (Runtime.isSessionActive ()) then
            Error (Error.notInitialized "FileDialogs.tryOpenFile")
        elif not (Runtime.isUiThread ()) then
            Error (Error.wrongThread "FileDialogs.tryOpenFile")
        else
            Ok (readOpen desc)

    /// Asks where to save a file; None when the user cancelled.
    let saveFile (desc: Raven.Types.FileDialogDesc) : string option =
        call "FileDialogs.saveFile" R.Rfile_dialog_save desc

    /// Asks for a folder; None when the user cancelled.
    let selectFolder (desc: Raven.Types.FileDialogDesc) : string option =
        call "FileDialogs.selectFolder" R.Rfile_dialog_select_folder desc

module internal DeviceFilesImpl =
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

        let withText option next =
            next
                (match option with
                 | None -> 0n
                 | Some text -> pin text)
        let withFilters (array: R.FileFilter[]) next =
            let handle = GCHandle.Alloc(array, GCHandleType.Pinned)
            filters <- Some handle
            next (handle.AddrOfPinnedObject())

        do
            // Filled once here, then copied to unmanaged memory and never
            // mutated again: the pointer handed to Raven stays stable.
            try
                let raw =
                    Raven.Types.FileDialogDesc.buildRaw desc withText withFilters id
                let size = Marshal.SizeOf<R.FileDialogDesc>()
                let pointer = Marshal.AllocHGlobal size
                try
                    Marshal.StructureToPtr<R.FileDialogDesc>(raw, pointer, false)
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
                        $"raven: file dialog shutdown: {error.Message}")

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
                        $"raven: device file shutdown: {error.Message}")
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
            // Pure argument validation comes first: an empty export path is
            // an ArgumentException even before Core.init or off the UI thread
            // and never reaches Raven or pins anything.
            validate ()
            if not (CoreImpl.isInitialized ()) then
                return raise (InvalidOperationException("Raven is not initialized"))
            elif not (Runtime.isUiThread ()) then
                return raise (InvalidOperationException(
                    "DeviceFiles requests must start on the UI thread"))
            else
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

/// The arguments and return value of an action bound with
/// [Action.bindWithParameters]. A context is valid only while its handler
/// runs; calling a member later raises InvalidOperationException locally,
/// without touching Raven.
[<Sealed>]
type ActionContext internal (context: nativeint) =
    let mutable active = true
    let check (what: string) =
        if not active then
            raise (InvalidOperationException(
                $"ActionContext.{what} can only be called while the action handler runs"))
    member internal _.Deactivate() = active <- false

    /// The widget whose event fired the action, or an invalid handle when a
    /// script fired it.
    member _.Sender : Raven.Types.Widget =
        check "Sender"
        Raven.Types.Widget.FromRaw(R.Raction_get_sender context)

    /// The action name.
    member _.Name : string =
        check "Name"
        Runtime.text (R.Raction_get_name context)

    /// How many arguments the caller supplied.
    member _.ArgumentCount : int =
        check "ArgumentCount"
        R.Raction_get_argument_count context

    /// Argument [index] (0-based) as a number. A wrong index or type is
    /// reported by Raven and yields the C default 0.
    member _.GetNumber(index: int) : float =
        check "GetNumber"
        R.Raction_get_number(context, index)

    /// Argument [index] (0-based) as text. A wrong index or type is reported
    /// by Raven and yields the C default "".
    member _.GetText(index: int) : string =
        check "GetText"
        Runtime.text (R.Raction_get_string(context, index))

    /// Argument [index] (0-based) as a flag. A wrong index or type is
    /// reported by Raven and yields the C default false.
    member _.GetFlag(index: int) : bool =
        check "GetFlag"
        R.Raction_get_bool(context, index) <> 0

    member _.ReturnNumber(value: float) : unit =
        check "ReturnNumber"
        R.Raction_return_number(context, value)

    member _.ReturnText(value: string) : unit =
        check "ReturnText"
        R.Raction_return_string(context, value)

    member _.ReturnFlag(value: bool) : unit =
        check "ReturnFlag"
        R.Raction_return_bool(context, if value then 1 else 0)

    /// Reports that the handler failed with [message].
    member _.Fail(message: string) : unit =
        check "Fail"
        R.Raction_fail(context, message)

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
                Console.Error.WriteLine($"raven: action subscription release: {error.Message}")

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
        if String.IsNullOrWhiteSpace name then
            Error (Error.invalidValue "Action.bind: empty action name")
        else begin
            Runtime.assertUiThread "Action.bind"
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
            (handler: ActionContext -> unit) : Result<IDisposable, RavenError> =
        if String.IsNullOrWhiteSpace name then
            Error (Error.invalidValue (what + ": empty action name"))
        else begin
            Runtime.assertUiThread what
            let callback =
                R.ActionParametersCallback(fun context _ ->
                    let actionContext = ActionContext(context)
                    try
                        try handler actionContext
                        with error ->
                            try Runtime.report (what + " " + name) error with _ -> ()
                            let message =
                                try
                                    if String.IsNullOrEmpty error.Message then
                                        error.GetType().Name
                                    else error.Message
                                with _ -> "action handler failed"
                            try R.Raction_fail(context, message) with _ -> ()
                    finally
                        actionContext.Deactivate())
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

    /// Binds [name] to a handler with a parameter [signature], for actions
    /// called by Raven Script or fired by widgets with typed arguments. The
    /// handler receives a context valid only during the call. A handler
    /// exception is logged once and reported to Raven with [ActionContext.Fail];
    /// a blank name returns a local [Error_invalid_value] without touching
    /// Raven's last error. Raises InvalidOperationException off the UI thread
    /// or before Core.init.
    let bindWithParameters (name: string) (signature: string)
            (handler: ActionContext -> unit) : Result<IDisposable, RavenError> =
        bindParameters "Action.bindWithParameters" name signature handler

    /// Binds [name] to [handler], which receives the first argument of the
    /// action as a number. Missing or mistyped arguments are reported by
    /// Raven and leave the handler's value at the C default (0). Dispose the
    /// result to unbind it.
    let bindNumber (name: string) (handler: float -> unit)
            : Result<IDisposable, RavenError> =
        bindParameters "Action.bindNumber" name "(value: number)" (fun context ->
            handler (context.GetNumber 0))

    /// Binds [name] to [handler], which receives the first argument of the
    /// action as text. Missing or mistyped arguments are reported by Raven
    /// and leave the handler's value at the C default (""). Dispose the
    /// result to unbind it.
    let bindText (name: string) (handler: string -> unit)
            : Result<IDisposable, RavenError> =
        bindParameters "Action.bindText" name "(value: string)" (fun context ->
            handler (context.GetText 0))

    /// Binds [name] to [handler], which receives the first argument of the
    /// action as a boolean. Missing or mistyped arguments are reported by
    /// Raven and leave the handler's value at the C default (false). Dispose
    /// the result to unbind it.
    let bindFlag (name: string) (handler: bool -> unit)
            : Result<IDisposable, RavenError> =
        bindParameters "Action.bindFlag" name "(value: bool)" (fun context ->
            handler (context.GetFlag 0))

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
        Runtime.assertUiThread "Action.fire"
        R.Raction_fire(name, R.R_INVALID_ID)

    let private bindingTokens (name: string) =
        lock mapsLock (fun () ->
            let simple =
                match bindings.TryGetValue name with
                | true, (_, token, _) -> Some token
                | _ -> None
            let parameter =
                match parameterBindings.TryGetValue name with
                | true, (_, token, _) -> Some token
                | _ -> None
            simple, parameter)

    let private unbindNow (name: string) (simpleToken: obj option)
            (parameterToken: obj option) =
        let simple =
            lock mapsLock (fun () ->
                match simpleToken with
                | Some token ->
                    match bindings.TryGetValue name with
                    | true, (callback, current, subscription)
                        when obj.ReferenceEquals(current, token) ->
                        Some (callback, subscription)
                    | _ -> None
                | None -> None)
        let parameter =
            lock mapsLock (fun () ->
                match parameterToken with
                | Some token ->
                    match parameterBindings.TryGetValue name with
                    | true, (callback, current, subscription)
                        when obj.ReferenceEquals(current, token) ->
                        Some (callback, subscription)
                    | _ -> None
                | None -> None)
        // A queued unbind compares the tokens captured when it was requested:
        // if the name was rebound meanwhile, leave the newer binding alone.
        if simple.IsSome || parameter.IsSome then begin
            if Runtime.isSessionActive() then R.Raction_unbind name
            lock mapsLock (fun () ->
                match simple, simpleToken with
                | Some _, Some token ->
                    match bindings.TryGetValue name with
                    | true, (_, current, _) when obj.ReferenceEquals(current, token) ->
                        bindings.Remove name |> ignore
                    | _ -> ()
                | _ -> ()
                match parameter, parameterToken with
                | Some _, Some token ->
                    match parameterBindings.TryGetValue name with
                    | true, (_, current, _) when obj.ReferenceEquals(current, token) ->
                        parameterBindings.Remove name |> ignore
                    | _ -> ()
                | _ -> ())
        end
        match simple with
        | Some (callback, _) -> GC.KeepAlive callback
        | None -> ()
        match parameter with
        | Some (callback, _) -> GC.KeepAlive callback
        | None -> ()
        disposeReleased ([ match simple with Some (_, value) -> value | None -> ()
                           match parameter with Some (_, value) -> value | None -> () ])

    /// Removes the binding of [name], if any. On a worker thread the unbind
    /// is queued to the UI thread while Raven is initialized; the binding
    /// tokens are captured at call time so a queued unbind never removes a
    /// newer binding made before the UI frame runs.
    let unbind (name: string) =
        let simpleToken, parameterToken = bindingTokens name
        if Runtime.isUiThread() then
            unbindNow name simpleToken parameterToken
        elif Runtime.isSessionActive() then
            match UiDispatcher.post
                      (fun () -> Runtime.isSessionActive())
                      (fun () -> unbindNow name simpleToken parameterToken) with
            | Some _ -> ()
            | None ->
                if not (Runtime.isSessionActive()) then
                    unbindNow name simpleToken parameterToken
                // Otherwise shutdown is in progress: Action cleanup clears
                // the maps; do not touch native state from a worker thread.
        else
            unbindNow name simpleToken parameterToken

    let fireFrom (sender: Raven.Types.Widget) (name: string) =
        if sender.IsCurrent then
            Runtime.assertUiThread "Action.fireFrom"
            R.Raction_fire(name, sender.Value)

    let isBuiltin (name: string) =
        R.Raction_is_builtin name <> 0

    let setBuiltins (enabled: bool) =
        Runtime.assertUiThread "Action.setBuiltins"
        R.Raction_set_builtins(if enabled then 1 else 0)

module internal ShellImpl =
    let windowSetIsland (window: Raven.Types.Window) (widget: Raven.Types.Widget option) =
        if window.IsCurrent
           && (match widget with None -> true | Some value -> value.IsCurrent) then
            Runtime.assertUiThread "Shell.windowSetIsland"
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
                if R.Rwindow_get_island window.Value = replacementRaw then
                    DestroyImpl.pruneGoneCollected stale

    let dockAreaClosePanel (area: Raven.Types.Widget) (panel: Raven.Types.Widget) =
        if area.IsCurrent && panel.IsCurrent then
            Runtime.assertUiThread "Shell.dockAreaClosePanel"
            let before = DestroyImpl.collectDockPanelCloseHandles area.Value panel.Value
            Runtime.withNativeDispatch (fun () ->
                R.Rdock_area_close_panel(area.Value, panel.Value))
            let after = DestroyImpl.collectDockPanelCloseHandles area.Value panel.Value
            let stale = DestroyImpl.mergeCloseSnapshots [ before; after ]
            // Rdock_area_close_panel is synchronous and can refuse (wrong
            // panel/area): invalidate only handles whose native objects are
            // confirmed gone, including a floating window/area emptied by the
            // last panel's close.
            DestroyImpl.pruneGoneCollected stale
            DestroyImpl.flushPendingPrunes()

    let private withDockPanelMutation (what: string)
            (area: Raven.Types.Widget) (panel: Raven.Types.Widget)
            (mutate: unit -> unit) =
        Runtime.assertUiThread what
        let before = DestroyImpl.collectDockPanelCloseHandles area.Value panel.Value
        Runtime.withNativeDispatch mutate
        let after = DestroyImpl.collectDockPanelCloseHandles area.Value panel.Value
        let stale = DestroyImpl.mergeCloseSnapshots [ before; after ]
        // A dock/move can return a floating panel home and destroy an emptied
        // floating area/window synchronously. Prune only confirmed-gone handles.
        DestroyImpl.pruneGoneCollected stale
        DestroyImpl.flushPendingPrunes()

    let dockAreaDockPanel (area: Raven.Types.Widget) (panel: Raven.Types.Widget) =
        if area.IsCurrent && panel.IsCurrent then
            withDockPanelMutation "Shell.dockAreaDockPanel" area panel (fun () ->
                R.Rdock_area_dock_panel(area.Value, panel.Value))

    let dockAreaMovePanel (area: Raven.Types.Widget) (panel: Raven.Types.Widget)
            (side: Raven.Types.DockSide)
            (relative: Raven.Types.Widget option) (size: float32) =
        if area.IsCurrent && panel.IsCurrent
           && (match relative with None -> true | Some value -> value.IsCurrent) then
            let relativeRaw =
                match relative with
                | Some value -> value.Value
                | None -> R.R_INVALID_ID
            withDockPanelMutation "Shell.dockAreaMovePanel" area panel (fun () ->
                R.Rdock_area_move_panel(
                    area.Value, panel.Value,
                    enum<R.DockSide> (int side), relativeRaw, size))

    let dockAreaFloatPanel (area: Raven.Types.Widget) (panel: Raven.Types.Widget)
            (x: int) (y: int) : Result<Raven.Types.Window, RavenError> =
        if not (area.IsCurrent && panel.IsCurrent) then
            Error (Error.invalidHandle "Rdock_area_float_panel")
        else begin
            Runtime.assertUiThread "Shell.dockAreaFloatPanel"
            let raw_value =
                Runtime.withNativeDispatch (fun () ->
                    R.Rdock_area_float_panel(area.Value, panel.Value, x, y))
            if raw_value = R.R_INVALID_ID then
                Error (Error.lastOr "Rdock_area_float_panel")
            else
                let window = Raven.Types.Window.FromRaw raw_value
                let floatingAreaRaw =
                    if R.Rwidget_is_valid panel.Value <> 0 then
                        R.Rwidget_get_parent panel.Value
                    else R.R_INVALID_ID
                let floatingAreaIsDock =
                    floatingAreaRaw <> R.R_INVALID_ID
                    && R.Rwidget_is_valid floatingAreaRaw <> 0
                    && R.Rwidget_get_type floatingAreaRaw = R.WidgetType.DockArea
                // An in-window/local float is an area child of the home area
                // in the same window. The home tree already covers it, and
                // registering it would walk the home window as a float.
                let isLocal =
                    floatingAreaIsDock && (
                        let parentParent = R.Rwidget_get_parent floatingAreaRaw
                        parentParent <> R.R_INVALID_ID
                        && R.Rwidget_is_valid parentParent <> 0
                        && R.Rwidget_get_type parentParent = R.WidgetType.DockArea
                        && area.IsCurrent
                        && R.Rwidget_is_valid area.Value <> 0
                        && R.Rwidget_get_window area.Value = window.Value)
                if floatingAreaIsDock && not isLocal then
                    let areaIsFloating =
                        area.IsCurrent
                        && R.Rwidget_is_valid area.Value <> 0
                        && (let count = R.Rwidget_get_child_count area.Value
                            count > 0
                            && (let child = R.Rwidget_get_child(area.Value, 0)
                                child <> R.R_INVALID_ID
                                && R.Rwidget_get_parent child = area.Value
                                && R.Rdock_area_get_panel_window(area.Value, child) <> R.R_INVALID_ID))
                    let homeArea =
                        if areaIsFloating then
                            match DestroyImpl.findDockFloatHome area window.Value with
                            | ValueSome home -> Some home
                            | ValueNone -> None
                        else Some area
                    match homeArea with
                    | Some home when home.IsCurrent
                                    && R.Rwidget_is_valid home.Value <> 0 ->
                        DestroyImpl.registerDockFloat home floatingAreaRaw window.Value
                        DestroyImpl.installDockFloatCloseHook home window floatingAreaRaw
                    | _ -> ()
                DestroyImpl.flushPendingPrunes()
                Ok window
        end

module internal XmlImpl =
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

    let documentCreateWindow (document: Raven.Types.Document)
            : Result<Raven.Types.Window, RavenError> =
        if not document.IsCurrent then
            Error (Error.invalidHandle "Rxml_document_create_window")
        else begin
            Runtime.assertUiThread "Xml.documentCreateWindow"
            let id = R.Rxml_document_create_window document.Value
            if id = R.R_INVALID_ID then
                Error (Error.lastOr "Rxml_document_create_window")
            else
                let window = Raven.Types.Window.FromRaw id
                DestroyImpl.installWindowCloseHook window
                Ok window
        end

    let documentDestroy (document: Raven.Types.Document) =
        if document.IsCurrent then
            Runtime.destroyHandle Runtime.HandleKind.Document
                document.Packed document.Value |> ignore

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
