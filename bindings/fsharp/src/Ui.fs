namespace Raven

open System
open Raven.Types

/// A widget lookup by name that survives live reload: the cached handle is
/// re-resolved from the window whenever it goes stale. [TryGet] and [Get] are
/// UI-thread-only (after [Core.init]); calling them off the UI thread raises
/// InvalidOperationException.
type WidgetRef private (window: Window, name: string, initial: Widget voption) =
    let mutable cached : Widget voption = initial

    /// A lookup that resolves the widget on first use.
    new(window: Window, name: string) = WidgetRef(window, name, ValueNone)

    /// A lookup already resolved at mount (used by generated Ui.mount).
    new(window: Window, name: string, initial: Widget) =
        WidgetRef(window, name, ValueSome initial)

    member _.Window = window

    member _.Name = name

    member _.TryGet() : Widget voption =
        Runtime.assertUiThread "WidgetRef.TryGet"
        match cached with
        | ValueSome widget when Widget.isValid widget -> ValueSome widget
        | _ ->
            let found = Widget.find (Raven.Types.WindowTarget window) name
            cached <- found
            found

    member this.Get() : Widget =
        match this.TryGet() with
        | ValueSome widget -> widget
        | ValueNone ->
            raise (InvalidOperationException($"Raven widget '{name}' was not found"))
