namespace Raven.Elmish

open System.Collections.Generic
open System.Runtime.CompilerServices
open Raven
open Raven.Types

/// A model value written into a widget at every view. The cached value of a
/// property is the last one [Bindings.apply] wrote, so an unchanged model does
/// not call the setter again.
type Binding<'Model> =
    | Text of WidgetRef * ('Model -> string)
    | Enabled of WidgetRef * ('Model -> bool)
    | Visible of WidgetRef * ('Model -> bool)
    | Checked of WidgetRef * ('Model -> bool)
    | SliderValue of WidgetRef * ('Model -> float32)

module Bindings =
    // Keyed weakly by WidgetRef reference identity, then by property name. A
    // ref that the application drops no longer keeps itself or its cached
    // values alive. The cache is touched on the UI thread only, from apply.
    // The per-widget handle makes a live-reload replacement re-apply the
    // value even when the model value itself did not change.
    let private lastValues =
        ConditionalWeakTable<WidgetRef, Dictionary<string, uint32 * obj>>()

    /// Drops the cached values; called when a host stops so a later host does
    /// not skip a write because of a previous run.
    let internal clear () = lastValues.Clear()

    /// The number of cached property values across every live WidgetRef. Used
    /// by tests; an entry disappears when its ref is collected.
    let internal cacheCount () =
        lastValues |> Seq.sumBy (fun entry -> entry.Value.Count)

    let private applyValue (widget: WidgetRef) (property: string) (value: 'T)
            (setter: Widget -> 'T -> unit) =
        let target = widget.Get()
        let properties = lastValues.GetOrCreateValue widget
        match properties.TryGetValue property with
        | true, (handle, current) when handle = target.Value && Unchecked.equals current (box value) -> ()
        | _ ->
            // Cache only what the setter really wrote: a throwing setter must
            // not leave a value that was never applied.
            setter target value
            properties[property] <- (target.Value, box value)

    /// Writes every binding whose model value changed since the last call, or
    /// whose widget handle was replaced by a live reload. Raven's programmatic
    /// setters do not notify, so no dispatch guard is needed. Call on the UI
    /// thread.
    let apply (bindings: Binding<'Model> list) (model: 'Model) : unit =
        for binding in bindings do
            match binding with
            | Text (widget, value) ->
                applyValue widget "text" (value model)
                    (fun target text -> Controls.labelSetText target text)
            | Enabled (widget, value) ->
                applyValue widget "enabled" (value model)
                    (fun target enabled -> Widget.setEnabled target enabled)
            | Visible (widget, value) ->
                applyValue widget "visible" (value model)
                    (fun target visible ->
                        Widget.setVisibility target
                            (if visible then Visibility.Visible else Visibility.Collapsed))
            | Checked (widget, value) ->
                applyValue widget "checked" (value model)
                    (fun target isChecked -> Controls.checkboxSetChecked target isChecked)
            | SliderValue (widget, value) ->
                applyValue widget "slider" (value model)
                    (fun target sliderValue -> Controls.sliderSetValue target sliderValue)
