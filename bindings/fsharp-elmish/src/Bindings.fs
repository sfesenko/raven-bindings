namespace Raven.Elmish

open System
open System.Collections.Generic
open System.Runtime.CompilerServices
open Raven
open Raven.Types

/// A model value written into a widget at every view. The cached value of a
/// property is the last one [Bindings.apply] wrote, so an unchanged model does
/// not call the setter again.
[<System.Diagnostics.DebuggerDisplay("{ToString()}")>]
type Binding<'Model> =
    | Text of WidgetRef * ('Model -> string)
    | Enabled of WidgetRef * ('Model -> bool)
    | Visible of WidgetRef * ('Model -> bool)
    | Checked of WidgetRef * ('Model -> bool)
    | SliderValue of WidgetRef * ('Model -> float32)
    override this.ToString() =
        match this with
        | Text (widget, _) -> "Text(" + widget.Name + ", <function>)"
        | Enabled (widget, _) -> "Enabled(" + widget.Name + ", <function>)"
        | Visible (widget, _) -> "Visible(" + widget.Name + ", <function>)"
        | Checked (widget, _) -> "Checked(" + widget.Name + ", <function>)"
        | SliderValue (widget, _) -> "SliderValue(" + widget.Name + ", <function>)"

[<Sealed>]
type private CachedSlot() =
    member val HasValue = false with get, set
    member val Handle = 0u with get, set
    member val Text : string = null with get, set
    member val Flag = false with get, set
    member val Number = 0.0f with get, set

[<Sealed>]
type private RefCache() =
    let text = CachedSlot()
    let enabled = CachedSlot()
    let visible = CachedSlot()
    let isChecked = CachedSlot()
    let slider = CachedSlot()
    member _.Text = text
    member _.Enabled = enabled
    member _.Visible = visible
    member _.Checked = isChecked
    member _.Slider = slider
    member _.Count =
        let mutable total = 0
        if text.HasValue then total <- total + 1
        if enabled.HasValue then total <- total + 1
        if visible.HasValue then total <- total + 1
        if isChecked.HasValue then total <- total + 1
        if slider.HasValue then total <- total + 1
        total

/// One host's binding cache. Weak keys keep a WidgetRef collectable when the
/// application drops it; the cache belongs to the host, so two hosts do not
/// skip each other's writes or clear each other's state.
[<Sealed>]
type internal BindingsCache() =
    let values = ConditionalWeakTable<WidgetRef, RefCache>()

    member _.Count =
        let mutable total = 0
        for entry in values do
            total <- total + entry.Value.Count
        total

    member _.Clear() = values.Clear()

    member _.WriteText(widget: WidgetRef, value: string) =
        let target = widget.Get()
        let entry = values.GetOrCreateValue widget
        let slot = entry.Text
        if slot.HasValue && slot.Handle = target.Value && slot.Text = value then ()
        else
            Controls.labelSetText target value
            slot.HasValue <- true
            slot.Handle <- target.Value
            slot.Text <- value

    member _.WriteEnabled(widget: WidgetRef, value: bool) =
        let target = widget.Get()
        let entry = values.GetOrCreateValue widget
        let slot = entry.Enabled
        if slot.HasValue && slot.Handle = target.Value && slot.Flag = value then ()
        else
            Widget.setEnabled target value
            slot.HasValue <- true
            slot.Handle <- target.Value
            slot.Flag <- value

    member _.WriteVisible(widget: WidgetRef, value: bool) =
        let target = widget.Get()
        let entry = values.GetOrCreateValue widget
        let slot = entry.Visible
        if slot.HasValue && slot.Handle = target.Value && slot.Flag = value then ()
        else
            Widget.setVisibility target
                (if value then Visibility.Visible else Visibility.Collapsed)
            slot.HasValue <- true
            slot.Handle <- target.Value
            slot.Flag <- value

    member _.WriteChecked(widget: WidgetRef, value: bool) =
        let target = widget.Get()
        let entry = values.GetOrCreateValue widget
        let slot = entry.Checked
        if slot.HasValue && slot.Handle = target.Value && slot.Flag = value then ()
        else
            Controls.checkboxSetChecked target value
            slot.HasValue <- true
            slot.Handle <- target.Value
            slot.Flag <- value

    member _.WriteSlider(widget: WidgetRef, value: float32) =
        let target = widget.Get()
        let entry = values.GetOrCreateValue widget
        let slot = entry.Slider
        if slot.HasValue && slot.Handle = target.Value && slot.Number = value then ()
        else
            Controls.sliderSetValue target value
            slot.HasValue <- true
            slot.Handle <- target.Value
            slot.Number <- value

[<AbstractClass; Sealed>]
type private BindingScope() =
    [<ThreadStatic; DefaultValue>]
    static val mutable private current : BindingsCache option

    static member Current
        with get () = BindingScope.current
        and set (value) = BindingScope.current <- value

module Bindings =
    let private fallback = BindingsCache()

    let internal enterScope (cache: BindingsCache) : BindingsCache option =
        let previous = BindingScope.Current
        BindingScope.Current <- Some cache
        previous

    let internal leaveScope (previous: BindingsCache option) =
        BindingScope.Current <- previous

    let private active () =
        match BindingScope.Current with
        | Some cache -> cache
        | None -> fallback

    /// Drops the cached values of the active host (during View) or of the
    /// standalone fallback cache outside a host. Host stop/start clears its
    /// own cache explicitly and never touches the standalone fallback.
    let internal clear () = active().Clear()

    /// The number of cached property values in the active host cache (or the
    /// standalone fallback outside a host). Used by tests.
    let internal cacheCount () = (active()).Count

    /// Writes every binding whose model value changed since the last call, or
    /// whose widget handle was replaced by a live reload. Raven's programmatic
    /// setters do not notify, so no dispatch guard is needed. Call on the UI
    /// thread; uses this host's cache with no dictionary or boxing allocation
    /// on an unchanged value.
    let apply (bindings: Binding<'Model> list) (model: 'Model) : unit =
        let cache = active()
        for binding in bindings do
            match binding with
            | Text (widget, value) ->
                cache.WriteText(widget, value model)
            | Enabled (widget, value) ->
                cache.WriteEnabled(widget, value model)
            | Visible (widget, value) ->
                cache.WriteVisible(widget, value model)
            | Checked (widget, value) ->
                cache.WriteChecked(widget, value model)
            | SliderValue (widget, value) ->
                cache.WriteSlider(widget, value model)
