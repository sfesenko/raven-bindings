namespace Raven

open System
open Raven.Types

/// A widget lookup by name that survives live reload: the cached handle is
/// re-resolved from the window whenever it goes stale.
type WidgetRef(window: Window, name: string) =
    let mutable cached : Widget voption = ValueNone

    member _.Window = window

    member _.Name = name

    member _.TryGet() : Widget voption =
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
