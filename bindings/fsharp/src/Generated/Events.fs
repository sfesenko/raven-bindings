// The typed event subscriptions of the idiomatic F# API.
//
// Generated from the C headers by tools/bindgen (Raven 0.3): do not edit.

#nowarn "9"

namespace Raven

open System
open System.Collections.Generic
open System.Runtime.InteropServices
open FSharp.NativeInterop

/// The delegate currently installed for each (widget, event). A stale
/// subscription must not clear the delegate of a newer one.
module private EventTokens =
    let private tokens = Dictionary<struct (uint64 * string), obj>()
    let private subscriptions = Dictionary<struct (uint64 * string), IDisposable>()
    let private handleKeys = Dictionary<uint64, ResizeArray<string>>()
    let private gate = obj()

    let private release (subscription: IDisposable) =
        try subscription.Dispose()
        with error ->
            Console.Error.WriteLine(sprintf "raven: event subscription release: %s" error.Message)

    let private remember (packed: uint64) (event: string) =
        match handleKeys.TryGetValue packed with
        | true, keys ->
            if not (keys.Contains event) then keys.Add event
        | _ ->
            let keys = ResizeArray<string>()
            keys.Add event
            handleKeys[packed] <- keys

    let private forget (packed: uint64) (event: string) =
        match handleKeys.TryGetValue packed with
        | true, keys ->
            keys.Remove event |> ignore
            if keys.Count = 0 then handleKeys.Remove packed |> ignore
        | _ -> ()

    let isCurrent (widget: Raven.Types.Widget) (event: string) (token: obj) =
        lock gate (fun () ->
            let key = struct (widget.Packed, event)
            match tokens.TryGetValue key with
            | true, current -> obj.ReferenceEquals(current, token)
            | _ -> false)

    let rebind (widget: Raven.Types.Widget) (event: string) (token: obj) =
        let previous =
            lock gate (fun () ->
                let key = struct (widget.Packed, event)
                let previous =
                    match subscriptions.TryGetValue key with
                    | true, old ->
                        subscriptions.Remove key |> ignore
                        Some old
                    | _ -> None
                tokens[key] <- token
                remember widget.Packed event
                previous)
        match previous with
        | Some old -> release old
        | None -> ()

    let attach (widget: Raven.Types.Widget) (event: string) (token: obj) (subscription: IDisposable) =
        let stale = ResizeArray<IDisposable>()
        lock gate (fun () ->
            let key = struct (widget.Packed, event)
            match tokens.TryGetValue key with
            | true, current when obj.ReferenceEquals(current, token) ->
                match subscriptions.TryGetValue key with
                | true, old when not (obj.ReferenceEquals(box old, box subscription)) ->
                    subscriptions.Remove key |> ignore
                    stale.Add old
                | _ -> ()
                subscriptions[key] <- subscription
            | _ -> stale.Add subscription)
        for old in stale do release old

    let remove (widget: Raven.Types.Widget) (event: string) (token: obj) =
        lock gate (fun () ->
            let key = struct (widget.Packed, event)
            match tokens.TryGetValue key with
            | true, current when obj.ReferenceEquals(current, token) ->
                tokens.Remove key |> ignore
                subscriptions.Remove key |> ignore
                forget widget.Packed event
                true
            | _ -> false)

    let find (widget: Raven.Types.Widget) (event: string) : obj option =
        lock gate (fun () ->
            match tokens.TryGetValue(struct (widget.Packed, event)) with
            | true, token -> Some token
            | _ -> None)

    let prune (packed: uint64) =
        let stale = ResizeArray<IDisposable>()
        lock gate (fun () ->
            let events =
                match handleKeys.TryGetValue packed with
                | true, keys ->
                    handleKeys.Remove packed |> ignore
                    keys.ToArray()
                | _ -> [||]
            for event in events do
                let key = struct (packed, event)
                tokens.Remove key |> ignore
                match subscriptions.TryGetValue key with
                | true, subscription ->
                    subscriptions.Remove key |> ignore
                    stale.Add subscription
                | _ -> ())
        for subscription in stale do release subscription

    let count () = lock gate (fun () -> tokens.Count)

    do Raven.Runtime.addHandleDestroyListener (fun packed -> prune packed)
    do Raven.Runtime.addCleanupOnce "event-tokens" (fun () -> lock gate (fun () -> tokens.Clear(); subscriptions.Clear(); handleKeys.Clear()))

/// The delegate currently installed for each (window, event).
module private WindowEventTokens =
    let private tokens = Dictionary<struct (uint64 * string), obj>()
    let private subscriptions = Dictionary<struct (uint64 * string), IDisposable>()
    let private handleKeys = Dictionary<uint64, ResizeArray<string>>()
    let private gate = obj()

    let private release (subscription: IDisposable) =
        try subscription.Dispose()
        with error ->
            Console.Error.WriteLine(sprintf "raven: event subscription release: %s" error.Message)

    let private remember (packed: uint64) (event: string) =
        match handleKeys.TryGetValue packed with
        | true, keys ->
            if not (keys.Contains event) then keys.Add event
        | _ ->
            let keys = ResizeArray<string>()
            keys.Add event
            handleKeys[packed] <- keys

    let private forget (packed: uint64) (event: string) =
        match handleKeys.TryGetValue packed with
        | true, keys ->
            keys.Remove event |> ignore
            if keys.Count = 0 then handleKeys.Remove packed |> ignore
        | _ -> ()

    let isCurrent (window: Raven.Types.Window) (event: string) (token: obj) =
        lock gate (fun () ->
            let key = struct (window.Packed, event)
            match tokens.TryGetValue key with
            | true, current -> obj.ReferenceEquals(current, token)
            | _ -> false)

    let rebind (window: Raven.Types.Window) (event: string) (token: obj) =
        let previous =
            lock gate (fun () ->
                let key = struct (window.Packed, event)
                let previous =
                    match subscriptions.TryGetValue key with
                    | true, old ->
                        subscriptions.Remove key |> ignore
                        Some old
                    | _ -> None
                tokens[key] <- token
                remember window.Packed event
                previous)
        match previous with
        | Some old -> release old
        | None -> ()

    let attach (window: Raven.Types.Window) (event: string) (token: obj) (subscription: IDisposable) =
        let stale = ResizeArray<IDisposable>()
        lock gate (fun () ->
            let key = struct (window.Packed, event)
            match tokens.TryGetValue key with
            | true, current when obj.ReferenceEquals(current, token) ->
                match subscriptions.TryGetValue key with
                | true, old when not (obj.ReferenceEquals(box old, box subscription)) ->
                    subscriptions.Remove key |> ignore
                    stale.Add old
                | _ -> ()
                subscriptions[key] <- subscription
            | _ -> stale.Add subscription)
        for old in stale do release old

    let remove (window: Raven.Types.Window) (event: string) (token: obj) =
        lock gate (fun () ->
            let key = struct (window.Packed, event)
            match tokens.TryGetValue key with
            | true, current when obj.ReferenceEquals(current, token) ->
                tokens.Remove key |> ignore
                subscriptions.Remove key |> ignore
                forget window.Packed event
                true
            | _ -> false)

    let find (window: Raven.Types.Window) (event: string) : obj option =
        lock gate (fun () ->
            match tokens.TryGetValue(struct (window.Packed, event)) with
            | true, token -> Some token
            | _ -> None)

    let prune (packed: uint64) =
        let stale = ResizeArray<IDisposable>()
        lock gate (fun () ->
            let events =
                match handleKeys.TryGetValue packed with
                | true, keys ->
                    handleKeys.Remove packed |> ignore
                    keys.ToArray()
                | _ -> [||]
            for event in events do
                let key = struct (packed, event)
                tokens.Remove key |> ignore
                match subscriptions.TryGetValue key with
                | true, subscription ->
                    subscriptions.Remove key |> ignore
                    stale.Add subscription
                | _ -> ())
        for subscription in stale do release subscription

    let count () = lock gate (fun () -> tokens.Count)

    do Raven.Runtime.addHandleDestroyListener (fun packed -> prune packed)
    do Raven.Runtime.addCleanupOnce "window-event-tokens" (fun () -> lock gate (fun () -> tokens.Clear(); subscriptions.Clear(); handleKeys.Clear()))

/// The delegate currently installed for each global event.
module private CoreEventTokens =
    let private tokens = Dictionary<string, obj>()
    let private subscriptions = Dictionary<string, IDisposable>()
    let private gate = obj()

    let private release (subscription: IDisposable) =
        try subscription.Dispose()
        with error ->
            Console.Error.WriteLine(sprintf "raven: event subscription release: %s" error.Message)

    let isCurrent (event: string) (token: obj) =
        lock gate (fun () ->
            match tokens.TryGetValue event with
            | true, current -> obj.ReferenceEquals(current, token)
            | _ -> false)

    let rebind (event: string) (token: obj) =
        let previous =
            lock gate (fun () ->
                let previous =
                    match subscriptions.TryGetValue event with
                    | true, old ->
                        subscriptions.Remove event |> ignore
                        Some old
                    | _ -> None
                tokens[event] <- token
                previous)
        match previous with
        | Some old -> release old
        | None -> ()

    let attach (event: string) (token: obj) (subscription: IDisposable) =
        let stale = ResizeArray<IDisposable>()
        lock gate (fun () ->
            match tokens.TryGetValue event with
            | true, current when obj.ReferenceEquals(current, token) ->
                match subscriptions.TryGetValue event with
                | true, old when not (obj.ReferenceEquals(box old, box subscription)) ->
                    subscriptions.Remove event |> ignore
                    stale.Add old
                | _ -> ()
                subscriptions[event] <- subscription
            | _ -> stale.Add subscription)
        for old in stale do release old

    let remove (event: string) (token: obj) =
        lock gate (fun () ->
            match tokens.TryGetValue event with
            | true, current when obj.ReferenceEquals(current, token) ->
                tokens.Remove event |> ignore
                subscriptions.Remove event |> ignore
                true
            | _ -> false)

    let find (event: string) : obj option =
        lock gate (fun () ->
            match tokens.TryGetValue event with
            | true, token -> Some token
            | _ -> None)

    let count () = lock gate (fun () -> tokens.Count)

    do Raven.Runtime.addCleanupOnce "core-event-tokens" (fun () -> lock gate (fun () -> tokens.Clear(); subscriptions.Clear()))

/// The delegate currently installed for each (resource, event). A stale
/// subscription must not clear the delegate of a newer one.
module private ResourceEventTokens =
    let private tokens = Dictionary<struct (uint64 * string), obj>()
    let private subscriptions = Dictionary<struct (uint64 * string), IDisposable>()
    let private handleKeys = Dictionary<uint64, ResizeArray<string>>()
    let private gate = obj()

    let private release (subscription: IDisposable) =
        try subscription.Dispose()
        with error ->
            Console.Error.WriteLine(sprintf "raven: event subscription release: %s" error.Message)

    let private remember (packed: uint64) (event: string) =
        match handleKeys.TryGetValue packed with
        | true, keys ->
            if not (keys.Contains event) then keys.Add event
        | _ ->
            let keys = ResizeArray<string>()
            keys.Add event
            handleKeys[packed] <- keys

    let private forget (packed: uint64) (event: string) =
        match handleKeys.TryGetValue packed with
        | true, keys ->
            keys.Remove event |> ignore
            if keys.Count = 0 then handleKeys.Remove packed |> ignore
        | _ -> ()

    let isCurrent (resource: Raven.Types.Resource) (event: string) (token: obj) =
        lock gate (fun () ->
            let key = struct (resource.Packed, event)
            match tokens.TryGetValue key with
            | true, current -> obj.ReferenceEquals(current, token)
            | _ -> false)

    let rebind (resource: Raven.Types.Resource) (event: string) (token: obj) =
        let previous =
            lock gate (fun () ->
                let key = struct (resource.Packed, event)
                let previous =
                    match subscriptions.TryGetValue key with
                    | true, old ->
                        subscriptions.Remove key |> ignore
                        Some old
                    | _ -> None
                tokens[key] <- token
                remember resource.Packed event
                previous)
        match previous with
        | Some old -> release old
        | None -> ()

    let attach (resource: Raven.Types.Resource) (event: string) (token: obj) (subscription: IDisposable) =
        let stale = ResizeArray<IDisposable>()
        lock gate (fun () ->
            let key = struct (resource.Packed, event)
            match tokens.TryGetValue key with
            | true, current when obj.ReferenceEquals(current, token) ->
                match subscriptions.TryGetValue key with
                | true, old when not (obj.ReferenceEquals(box old, box subscription)) ->
                    subscriptions.Remove key |> ignore
                    stale.Add old
                | _ -> ()
                subscriptions[key] <- subscription
            | _ -> stale.Add subscription)
        for old in stale do release old

    let remove (resource: Raven.Types.Resource) (event: string) (token: obj) =
        lock gate (fun () ->
            let key = struct (resource.Packed, event)
            match tokens.TryGetValue key with
            | true, current when obj.ReferenceEquals(current, token) ->
                tokens.Remove key |> ignore
                subscriptions.Remove key |> ignore
                forget resource.Packed event
                true
            | _ -> false)

    let find (resource: Raven.Types.Resource) (event: string) : obj option =
        lock gate (fun () ->
            match tokens.TryGetValue(struct (resource.Packed, event)) with
            | true, token -> Some token
            | _ -> None)

    let prune (packed: uint64) =
        let stale = ResizeArray<IDisposable>()
        lock gate (fun () ->
            let events =
                match handleKeys.TryGetValue packed with
                | true, keys ->
                    handleKeys.Remove packed |> ignore
                    keys.ToArray()
                | _ -> [||]
            for event in events do
                let key = struct (packed, event)
                tokens.Remove key |> ignore
                match subscriptions.TryGetValue key with
                | true, subscription ->
                    subscriptions.Remove key |> ignore
                    stale.Add subscription
                | _ -> ())
        for subscription in stale do release subscription

    let count () = lock gate (fun () -> tokens.Count)

    do Raven.Runtime.addHandleDestroyListener (fun packed -> prune packed)
    do Raven.Runtime.addCleanupOnce "resource-event-tokens" (fun () -> lock gate (fun () -> tokens.Clear(); subscriptions.Clear(); handleKeys.Clear()))

/// Tests only: the delegate currently installed for an event, for events
/// the null backend cannot produce (device loss, a tray click, a
/// notification). Cast it to the raw delegate and invoke it.
module internal EventTestHooks =
    let core (event: string) : obj option = CoreEventTokens.find event

    let resource (resource: Raven.Types.Resource) (event: string) : obj option =
        ResourceEventTokens.find resource event

    let widget (widget: Raven.Types.Widget) (event: string) : obj option =
        EventTokens.find widget event

    let window (window: Raven.Types.Window) (event: string) : obj option =
        WindowEventTokens.find window event

    let coreCount () = CoreEventTokens.count ()
    let resourceCount () = ResourceEventTokens.count ()
    let widgetCount () = EventTokens.count ()
    let windowCount () = WindowEventTokens.count ()

/// Copies the raw event structs into the typed event records. Raven owns
/// the pointers: their strings and path arrays are copied here, during
/// the callback.
module internal EventMarshal =
    let touch (pointer: nativeint) : Raven.Types.TouchEvent =
        let raw = Marshal.PtrToStructure<Raven.Raw.TouchEvent> pointer
        { Phase = enum<Raven.Types.TouchPhase> (int raw.phase)
          Window = Raven.Types.Window.FromRaw raw.window
          Target = Raven.Types.Widget.FromRaw raw.target
          Id = raw.id
          X = raw.x
          Y = raw.y
          LocalX = raw.local_x
          LocalY = raw.local_y
          Pressure = raw.pressure
          Width = raw.width
          Height = raw.height
          Count = raw.count
          Modifiers = enum<Raven.Types.Modifier> (int raw.modifiers) }

    let pen (pointer: nativeint) : Raven.Types.PenEvent =
        let raw = Marshal.PtrToStructure<Raven.Raw.PenEvent> pointer
        { Phase = enum<Raven.Types.PenPhase> (int raw.phase)
          Window = Raven.Types.Window.FromRaw raw.window
          Target = Raven.Types.Widget.FromRaw raw.target
          X = raw.x
          Y = raw.y
          LocalX = raw.local_x
          LocalY = raw.local_y
          Pressure = raw.pressure
          RawPressure = raw.raw_pressure
          TiltX = raw.tilt_x
          TiltY = raw.tilt_y
          Rotation = raw.rotation
          Eraser = (raw.eraser <> 0)
          Buttons = enum<Raven.Types.PenButton> (int raw.buttons)
          Modifiers = enum<Raven.Types.Modifier> (int raw.modifiers) }

    let gesture (pointer: nativeint) : Raven.Types.GestureEvent =
        let raw = Marshal.PtrToStructure<Raven.Raw.GestureEvent> pointer
        { Phase = enum<Raven.Types.GesturePhase> (int raw.phase)
          Window = Raven.Types.Window.FromRaw raw.window
          Target = Raven.Types.Widget.FromRaw raw.target
          X = raw.x
          Y = raw.y
          LocalX = raw.local_x
          LocalY = raw.local_y
          Scale = raw.scale
          ScaleDelta = raw.scale_delta
          PanX = raw.pan_x
          PanY = raw.pan_y
          Rotation = raw.rotation
          Kind = enum<Raven.Types.GestureKind> (int raw.kind)
          Device = enum<Raven.Types.GestureDevice> (int raw.device)
          Fingers = raw.fingers
          TotalX = raw.total_x
          TotalY = raw.total_y
          RotationDelta = raw.rotation_delta
          Cancelled = (raw.cancelled <> 0) }

    let drop (pointer: nativeint) : Raven.Types.DropEvent =
        let raw = Marshal.PtrToStructure<Raven.Raw.DropEvent> pointer
        let paths =
            if raw.paths = 0n then []
            else
                [ for i in 0 .. raw.path_count - 1 ->
                      Runtime.text (Marshal.ReadIntPtr(raw.paths, i * IntPtr.Size)) ]
        { Phase = enum<Raven.Types.DropPhase> (int raw.phase)
          Window = Raven.Types.Window.FromRaw raw.window
          X = raw.x
          Y = raw.y
          LocalX = raw.local_x
          LocalY = raw.local_y
          Paths = paths
          Text = Runtime.textOption raw.text
          DragType = Runtime.textOption raw.drag_type
          DragSource =
            if raw.drag_source = UInt32.MaxValue then None
            else Some (Raven.Types.Widget.FromRaw raw.drag_source) }

    let input (pointer: nativeint) : Raven.Types.InputEvent =
        let raw = Marshal.PtrToStructure<Raven.Raw.Event> pointer
        { Type = enum<Raven.Types.EventType> (int raw.``type``)
          Window = Raven.Types.Window.FromRaw raw.window
          Target = Raven.Types.Widget.FromRaw raw.target
          X = raw.x
          Y = raw.y
          LocalX = raw.local_x
          LocalY = raw.local_y
          DeltaX = raw.delta_x
          DeltaY = raw.delta_y
          WheelX = raw.wheel_x
          WheelY = raw.wheel_y
          Button = enum<Raven.Types.MouseButton> (int raw.button)
          Clicks = raw.clicks
          Key = enum<Raven.Types.Key> (int raw.key)
          Modifiers = enum<Raven.Types.Modifier> (int raw.modifiers)
          Repeat = (raw.repeat <> 0)
          Codepoint = raw.codepoint
          WheelPrecise = (raw.wheel_precise <> 0) }


module Button =

    /// Called when the button is clicked.
    let onClicked (button: Raven.Types.Widget) (handler: unit -> unit) : IDisposable =
        Raven.Runtime.assertUiThread "Button.onClicked"
        if not button.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.ButtonClickedCallback(fun _button _user_data ->
                    Runtime.protect "button clicked" (fun () -> handler ()))
            let token = callback :> obj
            Raven.Raw.Rbutton_set_clicked_callback(button.Value, callback, 0n)
            EventTokens.rebind button "clicked" token
            let subscription = Subscription.CreateForHandle(button.Packed, token, fun () ->
                if EventTokens.isCurrent button "clicked" token then
                    if button.IsCurrent then
                        Raven.Raw.Rbutton_set_clicked_callback(button.Value, null, 0n)
                    EventTokens.remove button "clicked" token |> ignore)
            EventTokens.attach button "clicked" token subscription
            subscription :> IDisposable

module Checkbox =

    /// Called when the checked state changes.
    let onChanged (checkbox: Raven.Types.Widget) (handler: bool -> unit) : IDisposable =
        Raven.Runtime.assertUiThread "Checkbox.onChanged"
        if not checkbox.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.CheckboxChangedCallback(fun _checkbox ``checked`` _user_data ->
                    Runtime.protect "checkbox changed" (fun () -> handler ((``checked`` <> 0))))
            let token = callback :> obj
            Raven.Raw.Rcheckbox_set_changed_callback(checkbox.Value, callback, 0n)
            EventTokens.rebind checkbox "changed" token
            let subscription = Subscription.CreateForHandle(checkbox.Packed, token, fun () ->
                if EventTokens.isCurrent checkbox "changed" token then
                    if checkbox.IsCurrent then
                        Raven.Raw.Rcheckbox_set_changed_callback(checkbox.Value, null, 0n)
                    EventTokens.remove checkbox "changed" token |> ignore)
            EventTokens.attach checkbox "changed" token subscription
            subscription :> IDisposable

module Slider =

    /// Called when the value changes.
    let onChanged (slider: Raven.Types.Widget) (handler: float32 -> unit) : IDisposable =
        Raven.Runtime.assertUiThread "Slider.onChanged"
        if not slider.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.SliderChangedCallback(fun _slider value _user_data ->
                    Runtime.protect "slider changed" (fun () -> handler (value)))
            let token = callback :> obj
            Raven.Raw.Rslider_set_changed_callback(slider.Value, callback, 0n)
            EventTokens.rebind slider "changed" token
            let subscription = Subscription.CreateForHandle(slider.Packed, token, fun () ->
                if EventTokens.isCurrent slider "changed" token then
                    if slider.IsCurrent then
                        Raven.Raw.Rslider_set_changed_callback(slider.Value, null, 0n)
                    EventTokens.remove slider "changed" token |> ignore)
            EventTokens.attach slider "changed" token subscription
            subscription :> IDisposable

module TextInput =

    /// Called on every edit.
    let onChanged (textInput: Raven.Types.Widget) (handler: string -> unit) : IDisposable =
        Raven.Runtime.assertUiThread "TextInput.onChanged"
        if not textInput.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.TextChangedCallback(fun _text_input text _user_data ->
                    Runtime.protect "textinput changed" (fun () -> handler (Runtime.text text)))
            let token = callback :> obj
            Raven.Raw.Rtext_input_set_changed_callback(textInput.Value, callback, 0n)
            EventTokens.rebind textInput "changed" token
            let subscription = Subscription.CreateForHandle(textInput.Packed, token, fun () ->
                if EventTokens.isCurrent textInput "changed" token then
                    if textInput.IsCurrent then
                        Raven.Raw.Rtext_input_set_changed_callback(textInput.Value, null, 0n)
                    EventTokens.remove textInput "changed" token |> ignore)
            EventTokens.attach textInput "changed" token subscription
            subscription :> IDisposable

    /// Called when Enter is pressed.
    let onCommitted (textInput: Raven.Types.Widget) (handler: string -> unit) : IDisposable =
        Raven.Runtime.assertUiThread "TextInput.onCommitted"
        if not textInput.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.TextChangedCallback(fun _text_input text _user_data ->
                    Runtime.protect "textinput committed" (fun () -> handler (Runtime.text text)))
            let token = callback :> obj
            Raven.Raw.Rtext_input_set_committed_callback(textInput.Value, callback, 0n)
            EventTokens.rebind textInput "committed" token
            let subscription = Subscription.CreateForHandle(textInput.Packed, token, fun () ->
                if EventTokens.isCurrent textInput "committed" token then
                    if textInput.IsCurrent then
                        Raven.Raw.Rtext_input_set_committed_callback(textInput.Value, null, 0n)
                    EventTokens.remove textInput "committed" token |> ignore)
            EventTokens.attach textInput "committed" token subscription
            subscription :> IDisposable

module TabView =

    /// Called when the active tab changes.
    let onChanged (tabView: Raven.Types.Widget) (handler: int -> unit) : IDisposable =
        Raven.Runtime.assertUiThread "TabView.onChanged"
        if not tabView.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.TabChangedCallback(fun _tab_view index _user_data ->
                    Runtime.protect "tabview changed" (fun () -> handler (index)))
            let token = callback :> obj
            Raven.Raw.Rtab_view_set_changed_callback(tabView.Value, callback, 0n)
            EventTokens.rebind tabView "changed" token
            let subscription = Subscription.CreateForHandle(tabView.Packed, token, fun () ->
                if EventTokens.isCurrent tabView "changed" token then
                    if tabView.IsCurrent then
                        Raven.Raw.Rtab_view_set_changed_callback(tabView.Value, null, 0n)
                    EventTokens.remove tabView "changed" token |> ignore)
            EventTokens.attach tabView "changed" token subscription
            subscription :> IDisposable

    /// Called when the user closes a tab; return true to delete its page now.
    let onClose (tabView: Raven.Types.Widget) (handler: int -> Raven.Types.Widget -> bool) : IDisposable =
        Raven.Runtime.assertUiThread "TabView.onClose"
        if not tabView.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.TabCloseCallback(fun _tab_view index content _user_data ->
                    Runtime.protectRet 0 "tabview close" (fun () -> if handler (index) (Raven.Types.Widget.FromRaw content) then 1 else 0))
            let token = callback :> obj
            Raven.Raw.Rtab_view_set_close_callback(tabView.Value, callback, 0n)
            EventTokens.rebind tabView "close" token
            let subscription = Subscription.CreateForHandle(tabView.Packed, token, fun () ->
                if EventTokens.isCurrent tabView "close" token then
                    if tabView.IsCurrent then
                        Raven.Raw.Rtab_view_set_close_callback(tabView.Value, null, 0n)
                    EventTokens.remove tabView "close" token |> ignore)
            EventTokens.attach tabView "close" token subscription
            subscription :> IDisposable

module SpinBox =

    /// Called when the value changes.
    let onChanged (spinBox: Raven.Types.Widget) (handler: float -> unit) : IDisposable =
        Raven.Runtime.assertUiThread "SpinBox.onChanged"
        if not spinBox.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.SpinBoxChangedCallback(fun _spin_box value _user_data ->
                    Runtime.protect "spinbox changed" (fun () -> handler (value)))
            let token = callback :> obj
            Raven.Raw.Rspin_box_set_changed_callback(spinBox.Value, callback, 0n)
            EventTokens.rebind spinBox "changed" token
            let subscription = Subscription.CreateForHandle(spinBox.Packed, token, fun () ->
                if EventTokens.isCurrent spinBox "changed" token then
                    if spinBox.IsCurrent then
                        Raven.Raw.Rspin_box_set_changed_callback(spinBox.Value, null, 0n)
                    EventTokens.remove spinBox "changed" token |> ignore)
            EventTokens.attach spinBox "changed" token subscription
            subscription :> IDisposable

module ComboBox =

    /// Called when the selected item changes.
    let onChanged (comboBox: Raven.Types.Widget) (handler: int -> unit) : IDisposable =
        Raven.Runtime.assertUiThread "ComboBox.onChanged"
        if not comboBox.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.ComboBoxChangedCallback(fun _combo_box index _user_data ->
                    Runtime.protect "combobox changed" (fun () -> handler (index)))
            let token = callback :> obj
            Raven.Raw.Rcombo_box_set_changed_callback(comboBox.Value, callback, 0n)
            EventTokens.rebind comboBox "changed" token
            let subscription = Subscription.CreateForHandle(comboBox.Packed, token, fun () ->
                if EventTokens.isCurrent comboBox "changed" token then
                    if comboBox.IsCurrent then
                        Raven.Raw.Rcombo_box_set_changed_callback(comboBox.Value, null, 0n)
                    EventTokens.remove comboBox "changed" token |> ignore)
            EventTokens.attach comboBox "changed" token subscription
            subscription :> IDisposable

    /// Called each time the user changes the text of an editable or searchable combo box.
    let onTextChanged (comboBox: Raven.Types.Widget) (handler: string -> unit) : IDisposable =
        Raven.Runtime.assertUiThread "ComboBox.onTextChanged"
        if not comboBox.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.ComboBoxTextCallback(fun _combo_box text _user_data ->
                    Runtime.protect "combobox textChanged" (fun () -> handler (Runtime.text text)))
            let token = callback :> obj
            Raven.Raw.Rcombo_box_set_text_changed_callback(comboBox.Value, callback, 0n)
            EventTokens.rebind comboBox "textChanged" token
            let subscription = Subscription.CreateForHandle(comboBox.Packed, token, fun () ->
                if EventTokens.isCurrent comboBox "textChanged" token then
                    if comboBox.IsCurrent then
                        Raven.Raw.Rcombo_box_set_text_changed_callback(comboBox.Value, null, 0n)
                    EventTokens.remove comboBox "textChanged" token |> ignore)
            EventTokens.attach comboBox "textChanged" token subscription
            subscription :> IDisposable

module DatePicker =

    /// Called when the user chooses a date.
    let onChanged (datePicker: Raven.Types.Widget) (handler: int -> int -> int -> unit) : IDisposable =
        Raven.Runtime.assertUiThread "DatePicker.onChanged"
        if not datePicker.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.DateChangedCallback(fun _date_picker year month day _user_data ->
                    Runtime.protect "datepicker changed" (fun () -> handler (year) (month) (day)))
            let token = callback :> obj
            Raven.Raw.Rdate_picker_set_changed_callback(datePicker.Value, callback, 0n)
            EventTokens.rebind datePicker "changed" token
            let subscription = Subscription.CreateForHandle(datePicker.Packed, token, fun () ->
                if EventTokens.isCurrent datePicker "changed" token then
                    if datePicker.IsCurrent then
                        Raven.Raw.Rdate_picker_set_changed_callback(datePicker.Value, null, 0n)
                    EventTokens.remove datePicker "changed" token |> ignore)
            EventTokens.attach datePicker "changed" token subscription
            subscription :> IDisposable

module TimePicker =

    /// Called when the user changes the time.
    let onChanged (timePicker: Raven.Types.Widget) (handler: int -> int -> int -> unit) : IDisposable =
        Raven.Runtime.assertUiThread "TimePicker.onChanged"
        if not timePicker.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.TimeChangedCallback(fun _time_picker hour minute second _user_data ->
                    Runtime.protect "timepicker changed" (fun () -> handler (hour) (minute) (second)))
            let token = callback :> obj
            Raven.Raw.Rtime_picker_set_changed_callback(timePicker.Value, callback, 0n)
            EventTokens.rebind timePicker "changed" token
            let subscription = Subscription.CreateForHandle(timePicker.Packed, token, fun () ->
                if EventTokens.isCurrent timePicker "changed" token then
                    if timePicker.IsCurrent then
                        Raven.Raw.Rtime_picker_set_changed_callback(timePicker.Value, null, 0n)
                    EventTokens.remove timePicker "changed" token |> ignore)
            EventTokens.attach timePicker "changed" token subscription
            subscription :> IDisposable

module Rating =

    /// Called when the user changes the score.
    let onChanged (rating: Raven.Types.Widget) (handler: float32 -> unit) : IDisposable =
        Raven.Runtime.assertUiThread "Rating.onChanged"
        if not rating.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.RatingChangedCallback(fun _rating value _user_data ->
                    Runtime.protect "rating changed" (fun () -> handler (value)))
            let token = callback :> obj
            Raven.Raw.Rrating_set_changed_callback(rating.Value, callback, 0n)
            EventTokens.rebind rating "changed" token
            let subscription = Subscription.CreateForHandle(rating.Packed, token, fun () ->
                if EventTokens.isCurrent rating "changed" token then
                    if rating.IsCurrent then
                        Raven.Raw.Rrating_set_changed_callback(rating.Value, null, 0n)
                    EventTokens.remove rating "changed" token |> ignore)
            EventTokens.attach rating "changed" token subscription
            subscription :> IDisposable

module Pagination =

    /// Called when the user goes to another page.
    let onChanged (pagination: Raven.Types.Widget) (handler: int -> unit) : IDisposable =
        Raven.Runtime.assertUiThread "Pagination.onChanged"
        if not pagination.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.PageChangedCallback(fun _pagination page _user_data ->
                    Runtime.protect "pagination changed" (fun () -> handler (page)))
            let token = callback :> obj
            Raven.Raw.Rpagination_set_changed_callback(pagination.Value, callback, 0n)
            EventTokens.rebind pagination "changed" token
            let subscription = Subscription.CreateForHandle(pagination.Packed, token, fun () ->
                if EventTokens.isCurrent pagination "changed" token then
                    if pagination.IsCurrent then
                        Raven.Raw.Rpagination_set_changed_callback(pagination.Value, null, 0n)
                    EventTokens.remove pagination "changed" token |> ignore)
            EventTokens.attach pagination "changed" token subscription
            subscription :> IDisposable

module Breadcrumb =

    /// Called when the user clicks an item.
    let onClicked (breadcrumb: Raven.Types.Widget) (handler: int -> unit) : IDisposable =
        Raven.Runtime.assertUiThread "Breadcrumb.onClicked"
        if not breadcrumb.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.BreadcrumbCallback(fun _breadcrumb index _user_data ->
                    Runtime.protect "breadcrumb clicked" (fun () -> handler (index)))
            let token = callback :> obj
            Raven.Raw.Rbreadcrumb_set_clicked_callback(breadcrumb.Value, callback, 0n)
            EventTokens.rebind breadcrumb "clicked" token
            let subscription = Subscription.CreateForHandle(breadcrumb.Packed, token, fun () ->
                if EventTokens.isCurrent breadcrumb "clicked" token then
                    if breadcrumb.IsCurrent then
                        Raven.Raw.Rbreadcrumb_set_clicked_callback(breadcrumb.Value, null, 0n)
                    EventTokens.remove breadcrumb "clicked" token |> ignore)
            EventTokens.attach breadcrumb "clicked" token subscription
            subscription :> IDisposable

module ColorPicker =

    /// Called each time the user changes the color.
    let onChanged (colorPicker: Raven.Types.Widget) (handler: float32 -> float32 -> float32 -> float32 -> unit) : IDisposable =
        Raven.Runtime.assertUiThread "ColorPicker.onChanged"
        if not colorPicker.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.ColorChangedCallback(fun _picker r g b a _user_data ->
                    Runtime.protect "colorpicker changed" (fun () -> handler (r) (g) (b) (a)))
            let token = callback :> obj
            Raven.Raw.Rcolor_picker_set_changed_callback(colorPicker.Value, callback, 0n)
            EventTokens.rebind colorPicker "changed" token
            let subscription = Subscription.CreateForHandle(colorPicker.Packed, token, fun () ->
                if EventTokens.isCurrent colorPicker "changed" token then
                    if colorPicker.IsCurrent then
                        Raven.Raw.Rcolor_picker_set_changed_callback(colorPicker.Value, null, 0n)
                    EventTokens.remove colorPicker "changed" token |> ignore)
            EventTokens.attach colorPicker "changed" token subscription
            subscription :> IDisposable

module Label =

    /// Called when the user clicks a link of a Markdown label.
    let onLink (label: Raven.Types.Widget) (handler: string -> unit) : IDisposable =
        Raven.Runtime.assertUiThread "Label.onLink"
        if not label.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.LabelLinkCallback(fun _label url _user_data ->
                    Runtime.protect "label link" (fun () -> handler (Runtime.text url)))
            let token = callback :> obj
            Raven.Raw.Rlabel_set_link_callback(label.Value, callback, 0n)
            EventTokens.rebind label "link" token
            let subscription = Subscription.CreateForHandle(label.Packed, token, fun () ->
                if EventTokens.isCurrent label "link" token then
                    if label.IsCurrent then
                        Raven.Raw.Rlabel_set_link_callback(label.Value, null, 0n)
                    EventTokens.remove label "link" token |> ignore)
            EventTokens.attach label "link" token subscription
            subscription :> IDisposable

module Expander =

    /// Called when the expander unfolds or folds.
    let onChanged (expander: Raven.Types.Widget) (handler: bool -> unit) : IDisposable =
        Raven.Runtime.assertUiThread "Expander.onChanged"
        if not expander.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.ExpanderChangedCallback(fun _expander expanded _user_data ->
                    Runtime.protect "expander changed" (fun () -> handler ((expanded <> 0))))
            let token = callback :> obj
            Raven.Raw.Rexpander_set_changed_callback(expander.Value, callback, 0n)
            EventTokens.rebind expander "changed" token
            let subscription = Subscription.CreateForHandle(expander.Packed, token, fun () ->
                if EventTokens.isCurrent expander "changed" token then
                    if expander.IsCurrent then
                        Raven.Raw.Rexpander_set_changed_callback(expander.Value, null, 0n)
                    EventTokens.remove expander "changed" token |> ignore)
            EventTokens.attach expander "changed" token subscription
            subscription :> IDisposable

module Image =

    /// Called when the animation stops after its last play.
    let onFinished (image: Raven.Types.Widget) (handler: unit -> unit) : IDisposable =
        Raven.Runtime.assertUiThread "Image.onFinished"
        if not image.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.ImageFinishedCallback(fun _image _user_data ->
                    Runtime.protect "image finished" (fun () -> handler ()))
            let token = callback :> obj
            Raven.Raw.Rimage_set_finished_callback(image.Value, callback, 0n)
            EventTokens.rebind image "finished" token
            let subscription = Subscription.CreateForHandle(image.Packed, token, fun () ->
                if EventTokens.isCurrent image "finished" token then
                    if image.IsCurrent then
                        Raven.Raw.Rimage_set_finished_callback(image.Value, null, 0n)
                    EventTokens.remove image "finished" token |> ignore)
            EventTokens.attach image "finished" token subscription
            subscription :> IDisposable

module Toast =

    /// Called by the button of a message, which then hides.
    let onAction (toast: Raven.Types.Widget) (handler: unit -> unit) : IDisposable =
        Raven.Runtime.assertUiThread "Toast.onAction"
        if not toast.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.ToastCallback(fun _toast _user_data ->
                    Runtime.protect "toast action" (fun () -> handler ()))
            let token = callback :> obj
            Raven.Raw.Rtoast_set_action_callback(toast.Value, callback, 0n)
            EventTokens.rebind toast "action" token
            let subscription = Subscription.CreateForHandle(toast.Packed, token, fun () ->
                if EventTokens.isCurrent toast "action" token then
                    if toast.IsCurrent then
                        Raven.Raw.Rtoast_set_action_callback(toast.Value, null, 0n)
                    EventTokens.remove toast "action" token |> ignore)
            EventTokens.attach toast "action" token subscription
            subscription :> IDisposable

module ListView =

    /// Called when the selected row changes.
    let onSelectionChanged (listView: Raven.Types.Widget) (handler: int -> unit) : IDisposable =
        Raven.Runtime.assertUiThread "ListView.onSelectionChanged"
        if not listView.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.ListEventCallback(fun _list_view index _user_data ->
                    Runtime.protect "listview selectionChanged" (fun () -> handler (index)))
            let token = callback :> obj
            Raven.Raw.Rlist_view_set_selection_changed_callback(listView.Value, callback, 0n)
            EventTokens.rebind listView "selectionChanged" token
            let subscription = Subscription.CreateForHandle(listView.Packed, token, fun () ->
                if EventTokens.isCurrent listView "selectionChanged" token then
                    if listView.IsCurrent then
                        Raven.Raw.Rlist_view_set_selection_changed_callback(listView.Value, null, 0n)
                    EventTokens.remove listView "selectionChanged" token |> ignore)
            EventTokens.attach listView "selectionChanged" token subscription
            subscription :> IDisposable

    /// Called when the user activates a row.
    let onActivated (listView: Raven.Types.Widget) (handler: int -> unit) : IDisposable =
        Raven.Runtime.assertUiThread "ListView.onActivated"
        if not listView.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.ListEventCallback(fun _list_view index _user_data ->
                    Runtime.protect "listview activated" (fun () -> handler (index)))
            let token = callback :> obj
            Raven.Raw.Rlist_view_set_activated_callback(listView.Value, callback, 0n)
            EventTokens.rebind listView "activated" token
            let subscription = Subscription.CreateForHandle(listView.Packed, token, fun () ->
                if EventTokens.isCurrent listView "activated" token then
                    if listView.IsCurrent then
                        Raven.Raw.Rlist_view_set_activated_callback(listView.Value, null, 0n)
                    EventTokens.remove listView "activated" token |> ignore)
            EventTokens.attach listView "activated" token subscription
            subscription :> IDisposable

    /// Called for each row the list draws to choose the color of its text; ValueSome sets it and ValueNone keeps the theme's.
    let onItemColor (listView: Raven.Types.Widget) (handler: int -> Raven.Types.Color voption) : IDisposable =
        Raven.Runtime.assertUiThread "ListView.onItemColor"
        if not listView.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.ListItemColorCallback(fun _list_view index r g b a _user_data ->
                    Runtime.protectRet 0 "listview itemColor" (fun () ->
                        match handler (index) with
                        | ValueSome color ->
                            NativePtr.write (NativePtr.ofNativeInt<float32> r) color.R
                            NativePtr.write (NativePtr.ofNativeInt<float32> g) color.G
                            NativePtr.write (NativePtr.ofNativeInt<float32> b) color.B
                            NativePtr.write (NativePtr.ofNativeInt<float32> a) color.A
                            1
                        | ValueNone -> 0))
            let token = callback :> obj
            Raven.Raw.Rlist_view_set_item_color_callback(listView.Value, callback, 0n)
            EventTokens.rebind listView "itemColor" token
            let subscription = Subscription.CreateForHandle(listView.Packed, token, fun () ->
                if EventTokens.isCurrent listView "itemColor" token then
                    if listView.IsCurrent then
                        Raven.Raw.Rlist_view_set_item_color_callback(listView.Value, null, 0n)
                    EventTokens.remove listView "itemColor" token |> ignore)
            EventTokens.attach listView "itemColor" token subscription
            subscription :> IDisposable

module TreeView =

    /// Called when the selected item changes.
    let onSelectionChanged (treeView: Raven.Types.Widget) (handler: Raven.Types.Widget -> unit) : IDisposable =
        Raven.Runtime.assertUiThread "TreeView.onSelectionChanged"
        if not treeView.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.TreeEventCallback(fun _tree_view item _user_data ->
                    Runtime.protect "treeview selectionChanged" (fun () -> handler (Raven.Types.Widget.FromRaw item)))
            let token = callback :> obj
            Raven.Raw.Rtree_view_set_selection_changed_callback(treeView.Value, callback, 0n)
            EventTokens.rebind treeView "selectionChanged" token
            let subscription = Subscription.CreateForHandle(treeView.Packed, token, fun () ->
                if EventTokens.isCurrent treeView "selectionChanged" token then
                    if treeView.IsCurrent then
                        Raven.Raw.Rtree_view_set_selection_changed_callback(treeView.Value, null, 0n)
                    EventTokens.remove treeView "selectionChanged" token |> ignore)
            EventTokens.attach treeView "selectionChanged" token subscription
            subscription :> IDisposable

    /// Called when the user asks for the context menu of an item.
    let onContext (treeView: Raven.Types.Widget) (handler: Raven.Types.Widget -> float32 -> float32 -> unit) : IDisposable =
        Raven.Runtime.assertUiThread "TreeView.onContext"
        if not treeView.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.TreeContextCallback(fun _tree_view item x y _user_data ->
                    Runtime.protect "treeview context" (fun () -> handler (Raven.Types.Widget.FromRaw item) (x) (y)))
            let token = callback :> obj
            Raven.Raw.Rtree_view_set_context_callback(treeView.Value, callback, 0n)
            EventTokens.rebind treeView "context" token
            let subscription = Subscription.CreateForHandle(treeView.Packed, token, fun () ->
                if EventTokens.isCurrent treeView "context" token then
                    if treeView.IsCurrent then
                        Raven.Raw.Rtree_view_set_context_callback(treeView.Value, null, 0n)
                    EventTokens.remove treeView "context" token |> ignore)
            EventTokens.attach treeView "context" token subscription
            subscription :> IDisposable

    /// Called on double click or Enter; this also fires the action of the widget.
    let onActivated (treeView: Raven.Types.Widget) (handler: Raven.Types.Widget -> unit) : IDisposable =
        Raven.Runtime.assertUiThread "TreeView.onActivated"
        if not treeView.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.TreeEventCallback(fun _tree_view item _user_data ->
                    Runtime.protect "treeview activated" (fun () -> handler (Raven.Types.Widget.FromRaw item)))
            let token = callback :> obj
            Raven.Raw.Rtree_view_set_activated_callback(treeView.Value, callback, 0n)
            EventTokens.rebind treeView "activated" token
            let subscription = Subscription.CreateForHandle(treeView.Packed, token, fun () ->
                if EventTokens.isCurrent treeView "activated" token then
                    if treeView.IsCurrent then
                        Raven.Raw.Rtree_view_set_activated_callback(treeView.Value, null, 0n)
                    EventTokens.remove treeView "activated" token |> ignore)
            EventTokens.attach treeView "activated" token subscription
            subscription :> IDisposable

module Table =

    /// Called when the selected row changes.
    let onSelectionChanged (table: Raven.Types.Widget) (handler: int -> unit) : IDisposable =
        Raven.Runtime.assertUiThread "Table.onSelectionChanged"
        if not table.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.TableEventCallback(fun _table row _user_data ->
                    Runtime.protect "table selectionChanged" (fun () -> handler (row)))
            let token = callback :> obj
            Raven.Raw.Rtable_set_selection_changed_callback(table.Value, callback, 0n)
            EventTokens.rebind table "selectionChanged" token
            let subscription = Subscription.CreateForHandle(table.Packed, token, fun () ->
                if EventTokens.isCurrent table "selectionChanged" token then
                    if table.IsCurrent then
                        Raven.Raw.Rtable_set_selection_changed_callback(table.Value, null, 0n)
                    EventTokens.remove table "selectionChanged" token |> ignore)
            EventTokens.attach table "selectionChanged" token subscription
            subscription :> IDisposable

    /// Called when the user sorts a column.
    let onSort (table: Raven.Types.Widget) (handler: int -> bool -> unit) : IDisposable =
        Raven.Runtime.assertUiThread "Table.onSort"
        if not table.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.TableSortCallback(fun _table column descending _user_data ->
                    Runtime.protect "table sort" (fun () -> handler (column) ((descending <> 0))))
            let token = callback :> obj
            Raven.Raw.Rtable_set_sort_callback(table.Value, callback, 0n)
            EventTokens.rebind table "sort" token
            let subscription = Subscription.CreateForHandle(table.Packed, token, fun () ->
                if EventTokens.isCurrent table "sort" token then
                    if table.IsCurrent then
                        Raven.Raw.Rtable_set_sort_callback(table.Value, null, 0n)
                    EventTokens.remove table "sort" token |> ignore)
            EventTokens.attach table "sort" token subscription
            subscription :> IDisposable

    /// Called when an edit of a cell ends; returns whether the value is accepted.
    let onCellEdited (table: Raven.Types.Widget) (handler: int -> int -> string -> bool) : IDisposable =
        Raven.Runtime.assertUiThread "Table.onCellEdited"
        if not table.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.TableCellEditedCallback(fun _table row column text _user_data ->
                    Runtime.protectRet 0 "table cellEdited" (fun () -> if handler (row) (column) (Runtime.text text) then 1 else 0))
            let token = callback :> obj
            Raven.Raw.Rtable_set_cell_edited_callback(table.Value, callback, 0n)
            EventTokens.rebind table "cellEdited" token
            let subscription = Subscription.CreateForHandle(table.Packed, token, fun () ->
                if EventTokens.isCurrent table "cellEdited" token then
                    if table.IsCurrent then
                        Raven.Raw.Rtable_set_cell_edited_callback(table.Value, null, 0n)
                    EventTokens.remove table "cellEdited" token |> ignore)
            EventTokens.attach table "cellEdited" token subscription
            subscription :> IDisposable

    /// Called for each cell the table draws to choose the color of its text; ValueSome sets it and ValueNone keeps the theme's.
    let onCellColor (table: Raven.Types.Widget) (handler: int -> int -> Raven.Types.Color voption) : IDisposable =
        Raven.Runtime.assertUiThread "Table.onCellColor"
        if not table.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.TableCellColorCallback(fun _table row column r g b a _user_data ->
                    Runtime.protectRet 0 "table cellColor" (fun () ->
                        match handler (row) (column) with
                        | ValueSome color ->
                            NativePtr.write (NativePtr.ofNativeInt<float32> r) color.R
                            NativePtr.write (NativePtr.ofNativeInt<float32> g) color.G
                            NativePtr.write (NativePtr.ofNativeInt<float32> b) color.B
                            NativePtr.write (NativePtr.ofNativeInt<float32> a) color.A
                            1
                        | ValueNone -> 0))
            let token = callback :> obj
            Raven.Raw.Rtable_set_cell_color_callback(table.Value, callback, 0n)
            EventTokens.rebind table "cellColor" token
            let subscription = Subscription.CreateForHandle(table.Packed, token, fun () ->
                if EventTokens.isCurrent table "cellColor" token then
                    if table.IsCurrent then
                        Raven.Raw.Rtable_set_cell_color_callback(table.Value, null, 0n)
                    EventTokens.remove table "cellColor" token |> ignore)
            EventTokens.attach table "cellColor" token subscription
            subscription :> IDisposable

    /// Called on double click or Enter; this also fires the action of the widget.
    let onActivated (table: Raven.Types.Widget) (handler: int -> unit) : IDisposable =
        Raven.Runtime.assertUiThread "Table.onActivated"
        if not table.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.TableEventCallback(fun _table row _user_data ->
                    Runtime.protect "table activated" (fun () -> handler (row)))
            let token = callback :> obj
            Raven.Raw.Rtable_set_activated_callback(table.Value, callback, 0n)
            EventTokens.rebind table "activated" token
            let subscription = Subscription.CreateForHandle(table.Packed, token, fun () ->
                if EventTokens.isCurrent table "activated" token then
                    if table.IsCurrent then
                        Raven.Raw.Rtable_set_activated_callback(table.Value, null, 0n)
                    EventTokens.remove table "activated" token |> ignore)
            EventTokens.attach table "activated" token subscription
            subscription :> IDisposable

module MenuItem =

    /// Called when the item is chosen.
    let onClicked (item: Raven.Types.Widget) (handler: unit -> unit) : IDisposable =
        Raven.Runtime.assertUiThread "MenuItem.onClicked"
        if not item.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.MenuItemClickedCallback(fun _item _user_data ->
                    Runtime.protect "menuitem clicked" (fun () -> handler ()))
            let token = callback :> obj
            Raven.Raw.Rmenu_item_set_clicked_callback(item.Value, callback, 0n)
            EventTokens.rebind item "clicked" token
            let subscription = Subscription.CreateForHandle(item.Packed, token, fun () ->
                if EventTokens.isCurrent item "clicked" token then
                    if item.IsCurrent then
                        Raven.Raw.Rmenu_item_set_clicked_callback(item.Value, null, 0n)
                    EventTokens.remove item "clicked" token |> ignore)
            EventTokens.attach item "clicked" token subscription
            subscription :> IDisposable

module TileView =

    /// Called when the selected tile changes.
    let onSelectionChanged (tileView: Raven.Types.Widget) (handler: int -> unit) : IDisposable =
        Raven.Runtime.assertUiThread "TileView.onSelectionChanged"
        if not tileView.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.TileEventCallback(fun _tile_view index _user_data ->
                    Runtime.protect "tileview selectionChanged" (fun () -> handler (index)))
            let token = callback :> obj
            Raven.Raw.Rtile_view_set_selection_changed_callback(tileView.Value, callback, 0n)
            EventTokens.rebind tileView "selectionChanged" token
            let subscription = Subscription.CreateForHandle(tileView.Packed, token, fun () ->
                if EventTokens.isCurrent tileView "selectionChanged" token then
                    if tileView.IsCurrent then
                        Raven.Raw.Rtile_view_set_selection_changed_callback(tileView.Value, null, 0n)
                    EventTokens.remove tileView "selectionChanged" token |> ignore)
            EventTokens.attach tileView "selectionChanged" token subscription
            subscription :> IDisposable

    /// Called on double click or Enter; this also fires the action of the widget.
    let onActivated (tileView: Raven.Types.Widget) (handler: int -> unit) : IDisposable =
        Raven.Runtime.assertUiThread "TileView.onActivated"
        if not tileView.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.TileEventCallback(fun _tile_view index _user_data ->
                    Runtime.protect "tileview activated" (fun () -> handler (index)))
            let token = callback :> obj
            Raven.Raw.Rtile_view_set_activated_callback(tileView.Value, callback, 0n)
            EventTokens.rebind tileView "activated" token
            let subscription = Subscription.CreateForHandle(tileView.Packed, token, fun () ->
                if EventTokens.isCurrent tileView "activated" token then
                    if tileView.IsCurrent then
                        Raven.Raw.Rtile_view_set_activated_callback(tileView.Value, null, 0n)
                    EventTokens.remove tileView "activated" token |> ignore)
            EventTokens.attach tileView "activated" token subscription
            subscription :> IDisposable

    /// Called when the user asks for the context menu of a tile.
    let onContext (tileView: Raven.Types.Widget) (handler: int -> float32 -> float32 -> unit) : IDisposable =
        Raven.Runtime.assertUiThread "TileView.onContext"
        if not tileView.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.TileContextCallback(fun _tile_view index x y _user_data ->
                    Runtime.protect "tileview context" (fun () -> handler (index) (x) (y)))
            let token = callback :> obj
            Raven.Raw.Rtile_view_set_context_callback(tileView.Value, callback, 0n)
            EventTokens.rebind tileView "context" token
            let subscription = Subscription.CreateForHandle(tileView.Packed, token, fun () ->
                if EventTokens.isCurrent tileView "context" token then
                    if tileView.IsCurrent then
                        Raven.Raw.Rtile_view_set_context_callback(tileView.Value, null, 0n)
                    EventTokens.remove tileView "context" token |> ignore)
            EventTokens.attach tileView "context" token subscription
            subscription :> IDisposable

    /// Called when the user starts dragging the selected tiles out of the window.
    let onDragOut (tileView: Raven.Types.Widget) (handler: int -> unit) : IDisposable =
        Raven.Runtime.assertUiThread "TileView.onDragOut"
        if not tileView.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.TileEventCallback(fun _tile_view index _user_data ->
                    Runtime.protect "tileview dragOut" (fun () -> handler (index)))
            let token = callback :> obj
            Raven.Raw.Rtile_view_set_drag_out_callback(tileView.Value, callback, 0n)
            EventTokens.rebind tileView "dragOut" token
            let subscription = Subscription.CreateForHandle(tileView.Packed, token, fun () ->
                if EventTokens.isCurrent tileView "dragOut" token then
                    if tileView.IsCurrent then
                        Raven.Raw.Rtile_view_set_drag_out_callback(tileView.Value, null, 0n)
                    EventTokens.remove tileView "dragOut" token |> ignore)
            EventTokens.attach tileView "dragOut" token subscription
            subscription :> IDisposable

    /// Called when the user folds or unfolds a section; the index is the section.
    let onSectionToggled (tileView: Raven.Types.Widget) (handler: int -> unit) : IDisposable =
        Raven.Runtime.assertUiThread "TileView.onSectionToggled"
        if not tileView.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.TileEventCallback(fun _tile_view index _user_data ->
                    Runtime.protect "tileview sectionToggled" (fun () -> handler (index)))
            let token = callback :> obj
            Raven.Raw.Rtile_view_set_section_toggled_callback(tileView.Value, callback, 0n)
            EventTokens.rebind tileView "sectionToggled" token
            let subscription = Subscription.CreateForHandle(tileView.Packed, token, fun () ->
                if EventTokens.isCurrent tileView "sectionToggled" token then
                    if tileView.IsCurrent then
                        Raven.Raw.Rtile_view_set_section_toggled_callback(tileView.Value, null, 0n)
                    EventTokens.remove tileView "sectionToggled" token |> ignore)
            EventTokens.attach tileView "sectionToggled" token subscription
            subscription :> IDisposable

    /// Called to give the data of a drag of the selected tiles instead of their indices; the returned text is copied by Raven.
    let onDragData (tileView: Raven.Types.Widget) (handler: unit -> string option) : IDisposable =
        Raven.Runtime.assertUiThread "TileView.onDragData"
        if not tileView.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let mutable buffer = 0n
            let callback =
                Raven.Raw.TileDragDataCallback(fun _tile_view _user_data ->
                    Runtime.protectRet 0n "tileview dragData" (fun () ->
                        let previous = buffer
                        buffer <- 0n
                        try
                            match handler () with
                            | Some text ->
                                buffer <- Marshal.StringToCoTaskMemUTF8 text
                                buffer
                            | None -> 0n
                        finally
                            if previous <> 0n then
                                Marshal.FreeCoTaskMem previous))
            let token = callback :> obj
            Raven.Raw.Rtile_view_set_drag_data_callback(tileView.Value, callback, 0n)
            EventTokens.rebind tileView "dragData" token
            let subscription = Subscription.CreateForHandle(tileView.Packed, token, fun () ->
                if EventTokens.isCurrent tileView "dragData" token then
                    if tileView.IsCurrent then
                        Raven.Raw.Rtile_view_set_drag_data_callback(tileView.Value, null, 0n)
                    EventTokens.remove tileView "dragData" token |> ignore
                if buffer <> 0n then
                    Marshal.FreeCoTaskMem buffer
                    buffer <- 0n)
            EventTokens.attach tileView "dragData" token subscription
            subscription :> IDisposable

module PlotView =

    /// Called when the visible range of the plot changes.
    let onViewChanged (plotView: Raven.Types.Widget) (handler: unit -> unit) : IDisposable =
        Raven.Runtime.assertUiThread "PlotView.onViewChanged"
        if not plotView.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.PlotViewCallback(fun _plot _user_data ->
                    Runtime.protect "plotview viewChanged" (fun () -> handler ()))
            let token = callback :> obj
            Raven.Raw.Rplot_set_view_changed_callback(plotView.Value, callback, 0n)
            EventTokens.rebind plotView "viewChanged" token
            let subscription = Subscription.CreateForHandle(plotView.Packed, token, fun () ->
                if EventTokens.isCurrent plotView "viewChanged" token then
                    if plotView.IsCurrent then
                        Raven.Raw.Rplot_set_view_changed_callback(plotView.Value, null, 0n)
                    EventTokens.remove plotView "viewChanged" token |> ignore)
            EventTokens.attach plotView "viewChanged" token subscription
            subscription :> IDisposable

    /// Called when the user drags a line of the plot.
    let onDragLine (plotView: Raven.Types.Widget) (handler: int -> float -> unit) : IDisposable =
        Raven.Runtime.assertUiThread "PlotView.onDragLine"
        if not plotView.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.PlotDragLineCallback(fun _plot line value _user_data ->
                    Runtime.protect "plotview dragLine" (fun () -> handler (line) (value)))
            let token = callback :> obj
            Raven.Raw.Rplot_set_drag_line_callback(plotView.Value, callback, 0n)
            EventTokens.rebind plotView "dragLine" token
            let subscription = Subscription.CreateForHandle(plotView.Packed, token, fun () ->
                if EventTokens.isCurrent plotView "dragLine" token then
                    if plotView.IsCurrent then
                        Raven.Raw.Rplot_set_drag_line_callback(plotView.Value, null, 0n)
                    EventTokens.remove plotView "dragLine" token |> ignore)
            EventTokens.attach plotView "dragLine" token subscription
            subscription :> IDisposable

    /// Called when the user shows or hides a series in the legend.
    let onSeriesToggled (plotView: Raven.Types.Widget) (handler: int -> bool -> unit) : IDisposable =
        Raven.Runtime.assertUiThread "PlotView.onSeriesToggled"
        if not plotView.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.PlotSeriesCallback(fun _plot series visible _user_data ->
                    Runtime.protect "plotview seriesToggled" (fun () -> handler (series) ((visible <> 0))))
            let token = callback :> obj
            Raven.Raw.Rplot_set_series_toggled_callback(plotView.Value, callback, 0n)
            EventTokens.rebind plotView "seriesToggled" token
            let subscription = Subscription.CreateForHandle(plotView.Packed, token, fun () ->
                if EventTokens.isCurrent plotView "seriesToggled" token then
                    if plotView.IsCurrent then
                        Raven.Raw.Rplot_set_series_toggled_callback(plotView.Value, null, 0n)
                    EventTokens.remove plotView "seriesToggled" token |> ignore)
            EventTokens.attach plotView "seriesToggled" token subscription
            subscription :> IDisposable

module Chart =

    /// Called when the user clicks a slice.
    let onSliceClicked (chart: Raven.Types.Widget) (handler: int -> bool -> unit) : IDisposable =
        Raven.Runtime.assertUiThread "Chart.onSliceClicked"
        if not chart.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.ChartSliceCallback(fun _chart slice selected _user_data ->
                    Runtime.protect "chart sliceClicked" (fun () -> handler (slice) ((selected <> 0))))
            let token = callback :> obj
            Raven.Raw.Rchart_set_slice_clicked_callback(chart.Value, callback, 0n)
            EventTokens.rebind chart "sliceClicked" token
            let subscription = Subscription.CreateForHandle(chart.Packed, token, fun () ->
                if EventTokens.isCurrent chart "sliceClicked" token then
                    if chart.IsCurrent then
                        Raven.Raw.Rchart_set_slice_clicked_callback(chart.Value, null, 0n)
                    EventTokens.remove chart "sliceClicked" token |> ignore)
            EventTokens.attach chart "sliceClicked" token subscription
            subscription :> IDisposable

    /// Called when the user clicks a cell of a heatmap.
    let onCellClicked (chart: Raven.Types.Widget) (handler: int -> int -> float32 -> unit) : IDisposable =
        Raven.Runtime.assertUiThread "Chart.onCellClicked"
        if not chart.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.ChartCellCallback(fun _chart row column value _user_data ->
                    Runtime.protect "chart cellClicked" (fun () -> handler (row) (column) (value)))
            let token = callback :> obj
            Raven.Raw.Rchart_set_cell_clicked_callback(chart.Value, callback, 0n)
            EventTokens.rebind chart "cellClicked" token
            let subscription = Subscription.CreateForHandle(chart.Packed, token, fun () ->
                if EventTokens.isCurrent chart "cellClicked" token then
                    if chart.IsCurrent then
                        Raven.Raw.Rchart_set_cell_clicked_callback(chart.Value, null, 0n)
                    EventTokens.remove chart "cellClicked" token |> ignore)
            EventTokens.attach chart "cellClicked" token subscription
            subscription :> IDisposable

module PdfView =

    /// Called when the shown page changes.
    let onPageChanged (pdfView: Raven.Types.Widget) (handler: int -> unit) : IDisposable =
        Raven.Runtime.assertUiThread "PdfView.onPageChanged"
        if not pdfView.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.PdfPageChangedCallback(fun _view page _user_data ->
                    Runtime.protect "pdfview pageChanged" (fun () -> handler (page)))
            let token = callback :> obj
            Raven.Raw.Rpdf_view_set_page_changed_callback(pdfView.Value, callback, 0n)
            EventTokens.rebind pdfView "pageChanged" token
            let subscription = Subscription.CreateForHandle(pdfView.Packed, token, fun () ->
                if EventTokens.isCurrent pdfView "pageChanged" token then
                    if pdfView.IsCurrent then
                        Raven.Raw.Rpdf_view_set_page_changed_callback(pdfView.Value, null, 0n)
                    EventTokens.remove pdfView "pageChanged" token |> ignore)
            EventTokens.attach pdfView "pageChanged" token subscription
            subscription :> IDisposable

module Carousel =

    /// Called when the shown page changes.
    let onPageChanged (carousel: Raven.Types.Widget) (handler: int -> unit) : IDisposable =
        Raven.Runtime.assertUiThread "Carousel.onPageChanged"
        if not carousel.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.CarouselPageChangedCallback(fun _carousel page _user_data ->
                    Runtime.protect "carousel pageChanged" (fun () -> handler (page)))
            let token = callback :> obj
            Raven.Raw.Rcarousel_set_page_changed_callback(carousel.Value, callback, 0n)
            EventTokens.rebind carousel "pageChanged" token
            let subscription = Subscription.CreateForHandle(carousel.Packed, token, fun () ->
                if EventTokens.isCurrent carousel "pageChanged" token then
                    if carousel.IsCurrent then
                        Raven.Raw.Rcarousel_set_page_changed_callback(carousel.Value, null, 0n)
                    EventTokens.remove carousel "pageChanged" token |> ignore)
            EventTokens.attach carousel "pageChanged" token subscription
            subscription :> IDisposable

module MapView =

    /// Called when the user clicks a marker.
    let onMarkerClicked (mapView: Raven.Types.Widget) (handler: int -> unit) : IDisposable =
        Raven.Runtime.assertUiThread "MapView.onMarkerClicked"
        if not mapView.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.MapMarkerCallback(fun _map marker _user_data ->
                    Runtime.protect "mapview markerClicked" (fun () -> handler (marker)))
            let token = callback :> obj
            Raven.Raw.Rmap_view_set_marker_clicked_callback(mapView.Value, callback, 0n)
            EventTokens.rebind mapView "markerClicked" token
            let subscription = Subscription.CreateForHandle(mapView.Packed, token, fun () ->
                if EventTokens.isCurrent mapView "markerClicked" token then
                    if mapView.IsCurrent then
                        Raven.Raw.Rmap_view_set_marker_clicked_callback(mapView.Value, null, 0n)
                    EventTokens.remove mapView "markerClicked" token |> ignore)
            EventTokens.attach mapView "markerClicked" token subscription
            subscription :> IDisposable

    /// Called for a tile the view needs, with its zoom, x and y.
    let onTile (mapView: Raven.Types.Widget) (handler: int -> int -> int -> unit) : IDisposable =
        Raven.Runtime.assertUiThread "MapView.onTile"
        if not mapView.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.MapTileCallback(fun _map z x y _user_data ->
                    Runtime.protect "mapview tile" (fun () -> handler (z) (x) (y)))
            let token = callback :> obj
            Raven.Raw.Rmap_view_set_tile_callback(mapView.Value, callback, 0n)
            EventTokens.rebind mapView "tile" token
            let subscription = Subscription.CreateForHandle(mapView.Packed, token, fun () ->
                if EventTokens.isCurrent mapView "tile" token then
                    if mapView.IsCurrent then
                        Raven.Raw.Rmap_view_set_tile_callback(mapView.Value, null, 0n)
                    EventTokens.remove mapView "tile" token |> ignore)
            EventTokens.attach mapView "tile" token subscription
            subscription :> IDisposable

    /// Called when a tile asked for and not answered yet is no longer wanted.
    let onTileCancel (mapView: Raven.Types.Widget) (handler: int -> int -> int -> unit) : IDisposable =
        Raven.Runtime.assertUiThread "MapView.onTileCancel"
        if not mapView.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.MapTileCallback(fun _map z x y _user_data ->
                    Runtime.protect "mapview tileCancel" (fun () -> handler (z) (x) (y)))
            let token = callback :> obj
            Raven.Raw.Rmap_view_set_tile_cancel_callback(mapView.Value, callback, 0n)
            EventTokens.rebind mapView "tileCancel" token
            let subscription = Subscription.CreateForHandle(mapView.Packed, token, fun () ->
                if EventTokens.isCurrent mapView "tileCancel" token then
                    if mapView.IsCurrent then
                        Raven.Raw.Rmap_view_set_tile_cancel_callback(mapView.Value, null, 0n)
                    EventTokens.remove mapView "tileCancel" token |> ignore)
            EventTokens.attach mapView "tileCancel" token subscription
            subscription :> IDisposable

    /// Called when the user moves the map, with the latitude, longitude and zoom shown.
    let onViewChanged (mapView: Raven.Types.Widget) (handler: float -> float -> float -> unit) : IDisposable =
        Raven.Runtime.assertUiThread "MapView.onViewChanged"
        if not mapView.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.MapViewCallback(fun _map latitude longitude zoom _user_data ->
                    Runtime.protect "mapview viewChanged" (fun () -> handler (latitude) (longitude) (zoom)))
            let token = callback :> obj
            Raven.Raw.Rmap_view_set_view_changed_callback(mapView.Value, callback, 0n)
            EventTokens.rebind mapView "viewChanged" token
            let subscription = Subscription.CreateForHandle(mapView.Packed, token, fun () ->
                if EventTokens.isCurrent mapView "viewChanged" token then
                    if mapView.IsCurrent then
                        Raven.Raw.Rmap_view_set_view_changed_callback(mapView.Value, null, 0n)
                    EventTokens.remove mapView "viewChanged" token |> ignore)
            EventTokens.attach mapView "viewChanged" token subscription
            subscription :> IDisposable

module SystemWebView =

    /// Called with a message posted by the page.
    let onMessage (webView: Raven.Types.Widget) (handler: string -> unit) : IDisposable =
        Raven.Runtime.assertUiThread "SystemWebView.onMessage"
        if not webView.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.SystemWebViewMessageCallback(fun _view message _user_data ->
                    Runtime.protect "systemwebview message" (fun () -> handler (Runtime.text message)))
            let token = callback :> obj
            Raven.Raw.Rsystem_web_view_set_message_callback(webView.Value, callback, 0n)
            EventTokens.rebind webView "message" token
            let subscription = Subscription.CreateForHandle(webView.Packed, token, fun () ->
                if EventTokens.isCurrent webView "message" token then
                    if webView.IsCurrent then
                        Raven.Raw.Rsystem_web_view_set_message_callback(webView.Value, null, 0n)
                    EventTokens.remove webView "message" token |> ignore)
            EventTokens.attach webView "message" token subscription
            subscription :> IDisposable

    /// Called when the state of the page changes.
    let onEvent (webView: Raven.Types.Widget) (handler: Raven.Types.SystemWebViewEvent -> unit) : IDisposable =
        Raven.Runtime.assertUiThread "SystemWebView.onEvent"
        if not webView.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.SystemWebViewEventCallback(fun _view event _user_data ->
                    Runtime.protect "systemwebview event" (fun () -> handler (enum<Raven.Types.SystemWebViewEvent> (int event))))
            let token = callback :> obj
            Raven.Raw.Rsystem_web_view_set_event_callback(webView.Value, callback, 0n)
            EventTokens.rebind webView "event" token
            let subscription = Subscription.CreateForHandle(webView.Packed, token, fun () ->
                if EventTokens.isCurrent webView "event" token then
                    if webView.IsCurrent then
                        Raven.Raw.Rsystem_web_view_set_event_callback(webView.Value, null, 0n)
                    EventTokens.remove webView "event" token |> ignore)
            EventTokens.attach webView "event" token subscription
            subscription :> IDisposable

module Timeline =

    /// Called when the playhead moves.
    let onTime (timeline: Raven.Types.Widget) (handler: float -> unit) : IDisposable =
        Raven.Runtime.assertUiThread "Timeline.onTime"
        if not timeline.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.TimelineTimeCallback(fun _timeline seconds _user_data ->
                    Runtime.protect "timeline time" (fun () -> handler (seconds)))
            let token = callback :> obj
            Raven.Raw.Rtimeline_set_time_callback(timeline.Value, callback, 0n)
            EventTokens.rebind timeline "time" token
            let subscription = Subscription.CreateForHandle(timeline.Packed, token, fun () ->
                if EventTokens.isCurrent timeline "time" token then
                    if timeline.IsCurrent then
                        Raven.Raw.Rtimeline_set_time_callback(timeline.Value, null, 0n)
                    EventTokens.remove timeline "time" token |> ignore)
            EventTokens.attach timeline "time" token subscription
            subscription :> IDisposable

    /// Called when an item is double-clicked.
    let onActivated (timeline: Raven.Types.Widget) (handler: int -> unit) : IDisposable =
        Raven.Runtime.assertUiThread "Timeline.onActivated"
        if not timeline.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.TimelineItemCallback(fun _timeline item _user_data ->
                    Runtime.protect "timeline activated" (fun () -> handler (item)))
            let token = callback :> obj
            Raven.Raw.Rtimeline_set_activated_callback(timeline.Value, callback, 0n)
            EventTokens.rebind timeline "activated" token
            let subscription = Subscription.CreateForHandle(timeline.Packed, token, fun () ->
                if EventTokens.isCurrent timeline "activated" token then
                    if timeline.IsCurrent then
                        Raven.Raw.Rtimeline_set_activated_callback(timeline.Value, null, 0n)
                    EventTokens.remove timeline "activated" token |> ignore)
            EventTokens.attach timeline "activated" token subscription
            subscription :> IDisposable

    /// Called for each item the user moved, stretched or retimed, as it happens.
    let onChanged (timeline: Raven.Types.Widget) (handler: int -> unit) : IDisposable =
        Raven.Runtime.assertUiThread "Timeline.onChanged"
        if not timeline.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.TimelineItemCallback(fun _timeline item _user_data ->
                    Runtime.protect "timeline changed" (fun () -> handler (item)))
            let token = callback :> obj
            Raven.Raw.Rtimeline_set_changed_callback(timeline.Value, callback, 0n)
            EventTokens.rebind timeline "changed" token
            let subscription = Subscription.CreateForHandle(timeline.Packed, token, fun () ->
                if EventTokens.isCurrent timeline "changed" token then
                    if timeline.IsCurrent then
                        Raven.Raw.Rtimeline_set_changed_callback(timeline.Value, null, 0n)
                    EventTokens.remove timeline "changed" token |> ignore)
            EventTokens.attach timeline "changed" token subscription
            subscription :> IDisposable

    /// Called when the user deletes an item, before it is removed.
    let onRemoved (timeline: Raven.Types.Widget) (handler: int -> unit) : IDisposable =
        Raven.Runtime.assertUiThread "Timeline.onRemoved"
        if not timeline.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.TimelineItemCallback(fun _timeline item _user_data ->
                    Runtime.protect "timeline removed" (fun () -> handler (item)))
            let token = callback :> obj
            Raven.Raw.Rtimeline_set_removed_callback(timeline.Value, callback, 0n)
            EventTokens.rebind timeline "removed" token
            let subscription = Subscription.CreateForHandle(timeline.Packed, token, fun () ->
                if EventTokens.isCurrent timeline "removed" token then
                    if timeline.IsCurrent then
                        Raven.Raw.Rtimeline_set_removed_callback(timeline.Value, null, 0n)
                    EventTokens.remove timeline "removed" token |> ignore)
            EventTokens.attach timeline "removed" token subscription
            subscription :> IDisposable

    /// Called when the selection changed; the index is the item just clicked, or 0.
    let onSelectionChanged (timeline: Raven.Types.Widget) (handler: int -> unit) : IDisposable =
        Raven.Runtime.assertUiThread "Timeline.onSelectionChanged"
        if not timeline.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.TimelineItemCallback(fun _timeline item _user_data ->
                    Runtime.protect "timeline selectionChanged" (fun () -> handler (item)))
            let token = callback :> obj
            Raven.Raw.Rtimeline_set_selection_callback(timeline.Value, callback, 0n)
            EventTokens.rebind timeline "selectionChanged" token
            let subscription = Subscription.CreateForHandle(timeline.Packed, token, fun () ->
                if EventTokens.isCurrent timeline "selectionChanged" token then
                    if timeline.IsCurrent then
                        Raven.Raw.Rtimeline_set_selection_callback(timeline.Value, null, 0n)
                    EventTokens.remove timeline "selectionChanged" token |> ignore)
            EventTokens.attach timeline "selectionChanged" token subscription
            subscription :> IDisposable

module BlockEditor =

    /// Called when the selected block changes.
    let onChanged (blockEditor: Raven.Types.Widget) (handler: int -> unit) : IDisposable =
        Raven.Runtime.assertUiThread "BlockEditor.onChanged"
        if not blockEditor.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.BlockEditorCallback(fun _editor block _user_data ->
                    Runtime.protect "blockeditor changed" (fun () -> handler (block)))
            let token = callback :> obj
            Raven.Raw.Rblock_editor_set_changed_callback(blockEditor.Value, callback, 0n)
            EventTokens.rebind blockEditor "changed" token
            let subscription = Subscription.CreateForHandle(blockEditor.Packed, token, fun () ->
                if EventTokens.isCurrent blockEditor "changed" token then
                    if blockEditor.IsCurrent then
                        Raven.Raw.Rblock_editor_set_changed_callback(blockEditor.Value, null, 0n)
                    EventTokens.remove blockEditor "changed" token |> ignore)
            EventTokens.attach blockEditor "changed" token subscription
            subscription :> IDisposable

    /// Called when the user clicks a block.
    let onClicked (blockEditor: Raven.Types.Widget) (handler: int -> unit) : IDisposable =
        Raven.Runtime.assertUiThread "BlockEditor.onClicked"
        if not blockEditor.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.BlockEditorCallback(fun _editor block _user_data ->
                    Runtime.protect "blockeditor clicked" (fun () -> handler (block)))
            let token = callback :> obj
            Raven.Raw.Rblock_editor_set_clicked_callback(blockEditor.Value, callback, 0n)
            EventTokens.rebind blockEditor "clicked" token
            let subscription = Subscription.CreateForHandle(blockEditor.Packed, token, fun () ->
                if EventTokens.isCurrent blockEditor "clicked" token then
                    if blockEditor.IsCurrent then
                        Raven.Raw.Rblock_editor_set_clicked_callback(blockEditor.Value, null, 0n)
                    EventTokens.remove blockEditor "clicked" token |> ignore)
            EventTokens.attach blockEditor "clicked" token subscription
            subscription :> IDisposable

    /// Called when the user asks for the context menu of a block.
    let onContext (blockEditor: Raven.Types.Widget) (handler: int -> float32 -> float32 -> unit) : IDisposable =
        Raven.Runtime.assertUiThread "BlockEditor.onContext"
        if not blockEditor.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.BlockEditorContextCallback(fun _editor block x y _user_data ->
                    Runtime.protect "blockeditor context" (fun () -> handler (block) (x) (y)))
            let token = callback :> obj
            Raven.Raw.Rblock_editor_set_context_callback(blockEditor.Value, callback, 0n)
            EventTokens.rebind blockEditor "context" token
            let subscription = Subscription.CreateForHandle(blockEditor.Packed, token, fun () ->
                if EventTokens.isCurrent blockEditor "context" token then
                    if blockEditor.IsCurrent then
                        Raven.Raw.Rblock_editor_set_context_callback(blockEditor.Value, null, 0n)
                    EventTokens.remove blockEditor "context" token |> ignore)
            EventTokens.attach blockEditor "context" token subscription
            subscription :> IDisposable

module DiffView =

    /// Called when the user clicks a line.
    let onLineClicked (diffView: Raven.Types.Widget) (handler: Raven.Types.DiffSide -> int -> bool -> unit) : IDisposable =
        Raven.Runtime.assertUiThread "DiffView.onLineClicked"
        if not diffView.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.DiffViewLineCallback(fun _diff_view side line in_gutter _user_data ->
                    Runtime.protect "diffview lineClicked" (fun () -> handler (enum<Raven.Types.DiffSide> (int side)) (line) ((in_gutter <> 0))))
            let token = callback :> obj
            Raven.Raw.Rdiff_view_set_line_clicked_callback(diffView.Value, callback, 0n)
            EventTokens.rebind diffView "lineClicked" token
            let subscription = Subscription.CreateForHandle(diffView.Packed, token, fun () ->
                if EventTokens.isCurrent diffView "lineClicked" token then
                    if diffView.IsCurrent then
                        Raven.Raw.Rdiff_view_set_line_clicked_callback(diffView.Value, null, 0n)
                    EventTokens.remove diffView "lineClicked" token |> ignore)
            EventTokens.attach diffView "lineClicked" token subscription
            subscription :> IDisposable

module NodeGraph =

    /// Called when the user moves a node.
    let onMoved (nodeGraph: Raven.Types.Widget) (handler: int -> unit) : IDisposable =
        Raven.Runtime.assertUiThread "NodeGraph.onMoved"
        if not nodeGraph.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.NodeGraphItemCallback(fun _graph item _user_data ->
                    Runtime.protect "nodegraph moved" (fun () -> handler (item)))
            let token = callback :> obj
            Raven.Raw.Rnode_graph_set_moved_callback(nodeGraph.Value, callback, 0n)
            EventTokens.rebind nodeGraph "moved" token
            let subscription = Subscription.CreateForHandle(nodeGraph.Packed, token, fun () ->
                if EventTokens.isCurrent nodeGraph "moved" token then
                    if nodeGraph.IsCurrent then
                        Raven.Raw.Rnode_graph_set_moved_callback(nodeGraph.Value, null, 0n)
                    EventTokens.remove nodeGraph "moved" token |> ignore)
            EventTokens.attach nodeGraph "moved" token subscription
            subscription :> IDisposable

    /// Called when the user double-clicks a node.
    let onActivated (nodeGraph: Raven.Types.Widget) (handler: int -> unit) : IDisposable =
        Raven.Runtime.assertUiThread "NodeGraph.onActivated"
        if not nodeGraph.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.NodeGraphItemCallback(fun _graph item _user_data ->
                    Runtime.protect "nodegraph activated" (fun () -> handler (item)))
            let token = callback :> obj
            Raven.Raw.Rnode_graph_set_activated_callback(nodeGraph.Value, callback, 0n)
            EventTokens.rebind nodeGraph "activated" token
            let subscription = Subscription.CreateForHandle(nodeGraph.Packed, token, fun () ->
                if EventTokens.isCurrent nodeGraph "activated" token then
                    if nodeGraph.IsCurrent then
                        Raven.Raw.Rnode_graph_set_activated_callback(nodeGraph.Value, null, 0n)
                    EventTokens.remove nodeGraph "activated" token |> ignore)
            EventTokens.attach nodeGraph "activated" token subscription
            subscription :> IDisposable

    /// Called when the user double-clicks the empty canvas.
    let onCanvasActivated (nodeGraph: Raven.Types.Widget) (handler: int -> float32 -> float32 -> unit) : IDisposable =
        Raven.Runtime.assertUiThread "NodeGraph.onCanvasActivated"
        if not nodeGraph.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.NodeGraphPointCallback(fun _graph item x y _user_data ->
                    Runtime.protect "nodegraph canvasActivated" (fun () -> handler (item) (x) (y)))
            let token = callback :> obj
            Raven.Raw.Rnode_graph_set_canvas_activated_callback(nodeGraph.Value, callback, 0n)
            EventTokens.rebind nodeGraph "canvasActivated" token
            let subscription = Subscription.CreateForHandle(nodeGraph.Packed, token, fun () ->
                if EventTokens.isCurrent nodeGraph "canvasActivated" token then
                    if nodeGraph.IsCurrent then
                        Raven.Raw.Rnode_graph_set_canvas_activated_callback(nodeGraph.Value, null, 0n)
                    EventTokens.remove nodeGraph "canvasActivated" token |> ignore)
            EventTokens.attach nodeGraph "canvasActivated" token subscription
            subscription :> IDisposable

    /// Called before the user links an output pin to an input pin; return true to accept.
    let onConnect (nodeGraph: Raven.Types.Widget) (handler: int -> int -> bool) : IDisposable =
        Raven.Runtime.assertUiThread "NodeGraph.onConnect"
        if not nodeGraph.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.NodeGraphConnectCallback(fun _graph output_pin input_pin _user_data ->
                    Runtime.protectRet 0 "nodegraph connect" (fun () -> if handler (output_pin) (input_pin) then 1 else 0))
            let token = callback :> obj
            Raven.Raw.Rnode_graph_set_connect_callback(nodeGraph.Value, callback, 0n)
            EventTokens.rebind nodeGraph "connect" token
            let subscription = Subscription.CreateForHandle(nodeGraph.Packed, token, fun () ->
                if EventTokens.isCurrent nodeGraph "connect" token then
                    if nodeGraph.IsCurrent then
                        Raven.Raw.Rnode_graph_set_connect_callback(nodeGraph.Value, null, 0n)
                    EventTokens.remove nodeGraph "connect" token |> ignore)
            EventTokens.attach nodeGraph "connect" token subscription
            subscription :> IDisposable

    /// Called when the user asks for the context menu of a node or of the canvas.
    let onContext (nodeGraph: Raven.Types.Widget) (handler: int -> float32 -> float32 -> unit) : IDisposable =
        Raven.Runtime.assertUiThread "NodeGraph.onContext"
        if not nodeGraph.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.NodeGraphContextCallback(fun _graph node x y _user_data ->
                    Runtime.protect "nodegraph context" (fun () -> handler (node) (x) (y)))
            let token = callback :> obj
            Raven.Raw.Rnode_graph_set_context_callback(nodeGraph.Value, callback, 0n)
            EventTokens.rebind nodeGraph "context" token
            let subscription = Subscription.CreateForHandle(nodeGraph.Packed, token, fun () ->
                if EventTokens.isCurrent nodeGraph "context" token then
                    if nodeGraph.IsCurrent then
                        Raven.Raw.Rnode_graph_set_context_callback(nodeGraph.Value, null, 0n)
                    EventTokens.remove nodeGraph "context" token |> ignore)
            EventTokens.attach nodeGraph "context" token subscription
            subscription :> IDisposable

    /// Called after the user made a link.
    let onLinked (nodeGraph: Raven.Types.Widget) (handler: int -> unit) : IDisposable =
        Raven.Runtime.assertUiThread "NodeGraph.onLinked"
        if not nodeGraph.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.NodeGraphItemCallback(fun _graph item _user_data ->
                    Runtime.protect "nodegraph linked" (fun () -> handler (item)))
            let token = callback :> obj
            Raven.Raw.Rnode_graph_set_linked_callback(nodeGraph.Value, callback, 0n)
            EventTokens.rebind nodeGraph "linked" token
            let subscription = Subscription.CreateForHandle(nodeGraph.Packed, token, fun () ->
                if EventTokens.isCurrent nodeGraph "linked" token then
                    if nodeGraph.IsCurrent then
                        Raven.Raw.Rnode_graph_set_linked_callback(nodeGraph.Value, null, 0n)
                    EventTokens.remove nodeGraph "linked" token |> ignore)
            EventTokens.attach nodeGraph "linked" token subscription
            subscription :> IDisposable

    /// Called when the user clicks a pin without pulling a wire.
    let onPinClicked (nodeGraph: Raven.Types.Widget) (handler: int -> float32 -> float32 -> unit) : IDisposable =
        Raven.Runtime.assertUiThread "NodeGraph.onPinClicked"
        if not nodeGraph.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.NodeGraphPointCallback(fun _graph item x y _user_data ->
                    Runtime.protect "nodegraph pinClicked" (fun () -> handler (item) (x) (y)))
            let token = callback :> obj
            Raven.Raw.Rnode_graph_set_pin_clicked_callback(nodeGraph.Value, callback, 0n)
            EventTokens.rebind nodeGraph "pinClicked" token
            let subscription = Subscription.CreateForHandle(nodeGraph.Packed, token, fun () ->
                if EventTokens.isCurrent nodeGraph "pinClicked" token then
                    if nodeGraph.IsCurrent then
                        Raven.Raw.Rnode_graph_set_pin_clicked_callback(nodeGraph.Value, null, 0n)
                    EventTokens.remove nodeGraph "pinClicked" token |> ignore)
            EventTokens.attach nodeGraph "pinClicked" token subscription
            subscription :> IDisposable

    /// Called when the user deletes a node, before it is removed.
    let onRemoved (nodeGraph: Raven.Types.Widget) (handler: int -> unit) : IDisposable =
        Raven.Runtime.assertUiThread "NodeGraph.onRemoved"
        if not nodeGraph.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.NodeGraphItemCallback(fun _graph item _user_data ->
                    Runtime.protect "nodegraph removed" (fun () -> handler (item)))
            let token = callback :> obj
            Raven.Raw.Rnode_graph_set_removed_callback(nodeGraph.Value, callback, 0n)
            EventTokens.rebind nodeGraph "removed" token
            let subscription = Subscription.CreateForHandle(nodeGraph.Packed, token, fun () ->
                if EventTokens.isCurrent nodeGraph "removed" token then
                    if nodeGraph.IsCurrent then
                        Raven.Raw.Rnode_graph_set_removed_callback(nodeGraph.Value, null, 0n)
                    EventTokens.remove nodeGraph "removed" token |> ignore)
            EventTokens.attach nodeGraph "removed" token subscription
            subscription :> IDisposable

    /// Called when the selection changed; the item is the node just clicked, or 0.
    let onSelectionChanged (nodeGraph: Raven.Types.Widget) (handler: int -> unit) : IDisposable =
        Raven.Runtime.assertUiThread "NodeGraph.onSelectionChanged"
        if not nodeGraph.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.NodeGraphItemCallback(fun _graph item _user_data ->
                    Runtime.protect "nodegraph selectionChanged" (fun () -> handler (item)))
            let token = callback :> obj
            Raven.Raw.Rnode_graph_set_selection_callback(nodeGraph.Value, callback, 0n)
            EventTokens.rebind nodeGraph "selectionChanged" token
            let subscription = Subscription.CreateForHandle(nodeGraph.Packed, token, fun () ->
                if EventTokens.isCurrent nodeGraph "selectionChanged" token then
                    if nodeGraph.IsCurrent then
                        Raven.Raw.Rnode_graph_set_selection_callback(nodeGraph.Value, null, 0n)
                    EventTokens.remove nodeGraph "selectionChanged" token |> ignore)
            EventTokens.attach nodeGraph "selectionChanged" token subscription
            subscription :> IDisposable

    /// Called before a link the user removed goes; its pins can still be read.
    let onUnlinked (nodeGraph: Raven.Types.Widget) (handler: int -> unit) : IDisposable =
        Raven.Runtime.assertUiThread "NodeGraph.onUnlinked"
        if not nodeGraph.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.NodeGraphItemCallback(fun _graph item _user_data ->
                    Runtime.protect "nodegraph unlinked" (fun () -> handler (item)))
            let token = callback :> obj
            Raven.Raw.Rnode_graph_set_unlinked_callback(nodeGraph.Value, callback, 0n)
            EventTokens.rebind nodeGraph "unlinked" token
            let subscription = Subscription.CreateForHandle(nodeGraph.Packed, token, fun () ->
                if EventTokens.isCurrent nodeGraph "unlinked" token then
                    if nodeGraph.IsCurrent then
                        Raven.Raw.Rnode_graph_set_unlinked_callback(nodeGraph.Value, null, 0n)
                    EventTokens.remove nodeGraph "unlinked" token |> ignore)
            EventTokens.attach nodeGraph "unlinked" token subscription
            subscription :> IDisposable

    /// Called when the user lets go of a wire on nothing.
    let onWireDropped (nodeGraph: Raven.Types.Widget) (handler: int -> float32 -> float32 -> unit) : IDisposable =
        Raven.Runtime.assertUiThread "NodeGraph.onWireDropped"
        if not nodeGraph.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.NodeGraphPointCallback(fun _graph item x y _user_data ->
                    Runtime.protect "nodegraph wireDropped" (fun () -> handler (item) (x) (y)))
            let token = callback :> obj
            Raven.Raw.Rnode_graph_set_wire_dropped_callback(nodeGraph.Value, callback, 0n)
            EventTokens.rebind nodeGraph "wireDropped" token
            let subscription = Subscription.CreateForHandle(nodeGraph.Packed, token, fun () ->
                if EventTokens.isCurrent nodeGraph "wireDropped" token then
                    if nodeGraph.IsCurrent then
                        Raven.Raw.Rnode_graph_set_wire_dropped_callback(nodeGraph.Value, null, 0n)
                    EventTokens.remove nodeGraph "wireDropped" token |> ignore)
            EventTokens.attach nodeGraph "wireDropped" token subscription
            subscription :> IDisposable

module TextEditorEvents =

    /// Called after each change made by the user or by TextEditor.insertText.
    let onChanged (editor: Raven.Types.Widget) (handler: unit -> unit) : IDisposable =
        Raven.Runtime.assertUiThread "TextEditorEvents.onChanged"
        if not editor.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.TextEditorChangedCallback(fun _editor _user_data ->
                    Runtime.protect "texteditorevents changed" (fun () -> handler ()))
            let token = callback :> obj
            Raven.Raw.Rtext_editor_set_changed_callback(editor.Value, callback, 0n)
            EventTokens.rebind editor "changed" token
            let subscription = Subscription.CreateForHandle(editor.Packed, token, fun () ->
                if EventTokens.isCurrent editor "changed" token then
                    if editor.IsCurrent then
                        Raven.Raw.Rtext_editor_set_changed_callback(editor.Value, null, 0n)
                    EventTokens.remove editor "changed" token |> ignore)
            EventTokens.attach editor "changed" token subscription
            subscription :> IDisposable

    /// Called each time the editor gathers its proposals, with the start of the word being typed.
    let onCompletion (editor: Raven.Types.Widget) (handler: string -> unit) : IDisposable =
        Raven.Runtime.assertUiThread "TextEditorEvents.onCompletion"
        if not editor.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.CompletionCallback(fun _editor prefix _user_data ->
                    Runtime.protect "texteditorevents completion" (fun () -> handler (Runtime.text prefix)))
            let token = callback :> obj
            Raven.Raw.Rtext_editor_set_completion_callback(editor.Value, callback, 0n)
            EventTokens.rebind editor "completion" token
            let subscription = Subscription.CreateForHandle(editor.Packed, token, fun () ->
                if EventTokens.isCurrent editor "completion" token then
                    if editor.IsCurrent then
                        Raven.Raw.Rtext_editor_set_completion_callback(editor.Value, null, 0n)
                    EventTokens.remove editor "completion" token |> ignore)
            EventTokens.attach editor "completion" token subscription
            subscription :> IDisposable

    /// Called when the user zoomed.
    let onZoom (editor: Raven.Types.Widget) (handler: float32 -> unit) : IDisposable =
        Raven.Runtime.assertUiThread "TextEditorEvents.onZoom"
        if not editor.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.TextEditorZoomCallback(fun _editor zoom _user_data ->
                    Runtime.protect "texteditorevents zoom" (fun () -> handler (zoom)))
            let token = callback :> obj
            Raven.Raw.Rtext_editor_set_zoom_callback(editor.Value, callback, 0n)
            EventTokens.rebind editor "zoom" token
            let subscription = Subscription.CreateForHandle(editor.Packed, token, fun () ->
                if EventTokens.isCurrent editor "zoom" token then
                    if editor.IsCurrent then
                        Raven.Raw.Rtext_editor_set_zoom_callback(editor.Value, null, 0n)
                    EventTokens.remove editor "zoom" token |> ignore)
            EventTokens.attach editor "zoom" token subscription
            subscription :> IDisposable

    /// Called while the pointer moves over text without a marker; the returned text is shown as a tooltip.
    let onHover (editor: Raven.Types.Widget) (handler: int -> int -> string option) : IDisposable =
        Raven.Runtime.assertUiThread "TextEditorEvents.onHover"
        if not editor.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let mutable buffer = 0n
            let callback =
                Raven.Raw.TextEditorHoverCallback(fun _editor line column _user_data ->
                    Runtime.protectRet 0n "texteditorevents hover" (fun () ->
                        let previous = buffer
                        buffer <- 0n
                        try
                            match handler (line) (column) with
                            | Some text ->
                                buffer <- Marshal.StringToCoTaskMemUTF8 text
                                buffer
                            | None -> 0n
                        finally
                            if previous <> 0n then
                                Marshal.FreeCoTaskMem previous))
            let token = callback :> obj
            Raven.Raw.Rtext_editor_set_hover_callback(editor.Value, callback, 0n)
            EventTokens.rebind editor "hover" token
            let subscription = Subscription.CreateForHandle(editor.Packed, token, fun () ->
                if EventTokens.isCurrent editor "hover" token then
                    if editor.IsCurrent then
                        Raven.Raw.Rtext_editor_set_hover_callback(editor.Value, null, 0n)
                    EventTokens.remove editor "hover" token |> ignore
                if buffer <> 0n then
                    Marshal.FreeCoTaskMem buffer
                    buffer <- 0n)
            EventTokens.attach editor "hover" token subscription
            subscription :> IDisposable

module DockArea =

    /// Called when a panel was moved, resized, shown or hidden.
    let onChanged (dockArea: Raven.Types.Widget) (handler: unit -> unit) : IDisposable =
        Raven.Runtime.assertUiThread "DockArea.onChanged"
        if not dockArea.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.DockChangedCallback(fun _area _user_data ->
                    Runtime.protect "dockarea changed" (fun () -> handler ()))
            let token = callback :> obj
            Raven.Raw.Rdock_area_set_changed_callback(dockArea.Value, callback, 0n)
            EventTokens.rebind dockArea "changed" token
            let subscription = Subscription.CreateForHandle(dockArea.Packed, token, fun () ->
                if EventTokens.isCurrent dockArea "changed" token then
                    if dockArea.IsCurrent then
                        Raven.Raw.Rdock_area_set_changed_callback(dockArea.Value, null, 0n)
                    EventTokens.remove dockArea "changed" token |> ignore)
            EventTokens.attach dockArea "changed" token subscription
            subscription :> IDisposable

    /// Called when the user closes a panel; return true to close it.
    let onClose (dockArea: Raven.Types.Widget) (handler: Raven.Types.Widget -> bool) : IDisposable =
        Raven.Runtime.assertUiThread "DockArea.onClose"
        if not dockArea.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.DockCloseCallback(fun _area panel _user_data ->
                    Runtime.protectRet 0 "dockarea close" (fun () -> if handler (Raven.Types.Widget.FromRaw panel) then 1 else 0))
            let token = callback :> obj
            Raven.Raw.Rdock_area_set_close_callback(dockArea.Value, callback, 0n)
            EventTokens.rebind dockArea "close" token
            let subscription = Subscription.CreateForHandle(dockArea.Packed, token, fun () ->
                if EventTokens.isCurrent dockArea "close" token then
                    if dockArea.IsCurrent then
                        Raven.Raw.Rdock_area_set_close_callback(dockArea.Value, null, 0n)
                    EventTokens.remove dockArea "close" token |> ignore)
            EventTokens.attach dockArea "close" token subscription
            subscription :> IDisposable

module FileBrowser =

    /// Called with the chosen path when the user accepts.
    let onAccepted (fileBrowser: Raven.Types.Widget) (handler: string -> unit) : IDisposable =
        Raven.Runtime.assertUiThread "FileBrowser.onAccepted"
        if not fileBrowser.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.FileBrowserCallback(fun _browser path _user_data ->
                    Runtime.protect "filebrowser accepted" (fun () -> handler (Runtime.text path)))
            let token = callback :> obj
            Raven.Raw.Rfile_browser_set_accepted_callback(fileBrowser.Value, callback, 0n)
            EventTokens.rebind fileBrowser "accepted" token
            let subscription = Subscription.CreateForHandle(fileBrowser.Packed, token, fun () ->
                if EventTokens.isCurrent fileBrowser "accepted" token then
                    if fileBrowser.IsCurrent then
                        Raven.Raw.Rfile_browser_set_accepted_callback(fileBrowser.Value, null, 0n)
                    EventTokens.remove fileBrowser "accepted" token |> ignore)
            EventTokens.attach fileBrowser "accepted" token subscription
            subscription :> IDisposable

    /// Called with the current path when the user cancels.
    let onCancelled (fileBrowser: Raven.Types.Widget) (handler: string -> unit) : IDisposable =
        Raven.Runtime.assertUiThread "FileBrowser.onCancelled"
        if not fileBrowser.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.FileBrowserCallback(fun _browser path _user_data ->
                    Runtime.protect "filebrowser cancelled" (fun () -> handler (Runtime.text path)))
            let token = callback :> obj
            Raven.Raw.Rfile_browser_set_cancelled_callback(fileBrowser.Value, callback, 0n)
            EventTokens.rebind fileBrowser "cancelled" token
            let subscription = Subscription.CreateForHandle(fileBrowser.Packed, token, fun () ->
                if EventTokens.isCurrent fileBrowser "cancelled" token then
                    if fileBrowser.IsCurrent then
                        Raven.Raw.Rfile_browser_set_cancelled_callback(fileBrowser.Value, null, 0n)
                    EventTokens.remove fileBrowser "cancelled" token |> ignore)
            EventTokens.attach fileBrowser "cancelled" token subscription
            subscription :> IDisposable

    /// Called when the selection changes, with the entry under the cursor.
    let onSelectionChanged (fileBrowser: Raven.Types.Widget) (handler: string -> unit) : IDisposable =
        Raven.Runtime.assertUiThread "FileBrowser.onSelectionChanged"
        if not fileBrowser.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.FileBrowserCallback(fun _browser path _user_data ->
                    Runtime.protect "filebrowser selectionChanged" (fun () -> handler (Runtime.text path)))
            let token = callback :> obj
            Raven.Raw.Rfile_browser_set_selection_changed_callback(fileBrowser.Value, callback, 0n)
            EventTokens.rebind fileBrowser "selectionChanged" token
            let subscription = Subscription.CreateForHandle(fileBrowser.Packed, token, fun () ->
                if EventTokens.isCurrent fileBrowser "selectionChanged" token then
                    if fileBrowser.IsCurrent then
                        Raven.Raw.Rfile_browser_set_selection_changed_callback(fileBrowser.Value, null, 0n)
                    EventTokens.remove fileBrowser "selectionChanged" token |> ignore)
            EventTokens.attach fileBrowser "selectionChanged" token subscription
            subscription :> IDisposable

module Island =

    /// Called when the island is expanded or collapsed.
    let onChanged (island: Raven.Types.Widget) (handler: bool -> unit) : IDisposable =
        Raven.Runtime.assertUiThread "Island.onChanged"
        if not island.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.IslandChangedCallback(fun _island expanded _user_data ->
                    Runtime.protect "island changed" (fun () -> handler ((expanded <> 0))))
            let token = callback :> obj
            Raven.Raw.Risland_set_changed_callback(island.Value, callback, 0n)
            EventTokens.rebind island "changed" token
            let subscription = Subscription.CreateForHandle(island.Packed, token, fun () ->
                if EventTokens.isCurrent island "changed" token then
                    if island.IsCurrent then
                        Raven.Raw.Risland_set_changed_callback(island.Value, null, 0n)
                    EventTokens.remove island "changed" token |> ignore)
            EventTokens.attach island "changed" token subscription
            subscription :> IDisposable

module ViewportEvents =

    /// Called when the size of the viewport changed, in pixels.
    let onResize (viewport: Raven.Types.Widget) (handler: int -> int -> unit) : IDisposable =
        Raven.Runtime.assertUiThread "ViewportEvents.onResize"
        if not viewport.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.ViewportResizeCallback(fun _viewport width height _user_data ->
                    Runtime.protect "viewportevents resize" (fun () -> handler (width) (height)))
            let token = callback :> obj
            Raven.Raw.Rviewport_set_resize_callback(viewport.Value, callback, 0n)
            EventTokens.rebind viewport "resize" token
            let subscription = Subscription.CreateForHandle(viewport.Packed, token, fun () ->
                if EventTokens.isCurrent viewport "resize" token then
                    if viewport.IsCurrent then
                        Raven.Raw.Rviewport_set_resize_callback(viewport.Value, null, 0n)
                    EventTokens.remove viewport "resize" token |> ignore)
            EventTokens.attach viewport "resize" token subscription
            subscription :> IDisposable

module CoreEvents =

    /// Called once per frame with the seconds since the previous one.
    let onFrame (handler: float -> unit) : IDisposable =
        Raven.Runtime.assertUiThread "CoreEvents.onFrame"
        let callback =
            Raven.Raw.FrameCallback(fun delta_seconds _user_data ->
                Runtime.protect "coreevents frame" (fun () -> handler (delta_seconds)))
        let token = callback :> obj
        Raven.Raw.Rset_frame_callback(callback, 0n)
        CoreEventTokens.rebind "frame" token
        let subscription = Subscription.Create(token, fun () ->
            if CoreEventTokens.isCurrent "frame" token then
                if Raven.Runtime.isSessionActive () then
                    Raven.Raw.Rset_frame_callback(null, 0n)
                CoreEventTokens.remove "frame" token |> ignore)
        CoreEventTokens.attach "frame" token subscription
        subscription :> IDisposable

    /// Called when the system changes the state of the application.
    let onAppEvent (handler: Raven.Types.AppEvent -> unit) : IDisposable =
        Raven.Runtime.assertUiThread "CoreEvents.onAppEvent"
        let callback =
            Raven.Raw.AppEventCallback(fun event _user_data ->
                Runtime.protect "coreevents appEvent" (fun () -> handler (enum<Raven.Types.AppEvent> (int event))))
        let token = callback :> obj
        Raven.Raw.Rset_app_event_callback(callback, 0n)
        CoreEventTokens.rebind "appEvent" token
        let subscription = Subscription.Create(token, fun () ->
            if CoreEventTokens.isCurrent "appEvent" token then
                if Raven.Runtime.isSessionActive () then
                    Raven.Raw.Rset_app_event_callback(null, 0n)
                CoreEventTokens.remove "appEvent" token |> ignore)
        CoreEventTokens.attach "appEvent" token subscription
        subscription :> IDisposable

    /// Called after the GPU device was lost and Raven rebuilt its resources; recreate large pixel-backed textures here.
    let onDeviceReset (handler: unit -> unit) : IDisposable =
        Raven.Runtime.assertUiThread "CoreEvents.onDeviceReset"
        let callback =
            Raven.Raw.DeviceResetCallback(fun _user_data ->
                Runtime.protect "coreevents deviceReset" (fun () -> handler ()))
        let token = callback :> obj
        Raven.Raw.Rset_device_reset_callback(callback, 0n)
        CoreEventTokens.rebind "deviceReset" token
        let subscription = Subscription.Create(token, fun () ->
            if CoreEventTokens.isCurrent "deviceReset" token then
                if Raven.Runtime.isSessionActive () then
                    Raven.Raw.Rset_device_reset_callback(null, 0n)
                CoreEventTokens.remove "deviceReset" token |> ignore)
        CoreEventTokens.attach "deviceReset" token subscription
        subscription :> IDisposable

module LocaleEvents =

    /// Called after the language or the tables changed (the widgets are already updated).
    let onChanged (handler: string -> unit) : IDisposable =
        Raven.Runtime.assertUiThread "LocaleEvents.onChanged"
        let callback =
            Raven.Raw.LocaleChangedCallback(fun language _user_data ->
                Runtime.protect "localeevents changed" (fun () -> handler (Runtime.text language)))
        let token = callback :> obj
        Raven.Raw.Rlocale_set_changed_callback(callback, 0n)
        CoreEventTokens.rebind "changed" token
        let subscription = Subscription.Create(token, fun () ->
            if CoreEventTokens.isCurrent "changed" token then
                if Raven.Runtime.isSessionActive () then
                    Raven.Raw.Rlocale_set_changed_callback(null, 0n)
                CoreEventTokens.remove "changed" token |> ignore)
        CoreEventTokens.attach "changed" token subscription
        subscription :> IDisposable

module NotificationEvents =

    /// Called on the UI thread when the user clicks a notification or one of its buttons, or dismisses it.
    let onEvent (handler: string -> Raven.Types.NotificationEvent -> string option -> unit) : IDisposable =
        Raven.Runtime.assertUiThread "NotificationEvents.onEvent"
        let callback =
            Raven.Raw.NotificationCallback(fun tag event action _user_data ->
                Runtime.protect "notificationevents notificationEvent" (fun () -> handler (Runtime.text tag) (enum<Raven.Types.NotificationEvent> (int event)) (Runtime.textOption action)))
        let token = callback :> obj
        Raven.Raw.Rnotification_set_callback(callback, 0n)
        CoreEventTokens.rebind "notificationEvent" token
        let subscription = Subscription.Create(token, fun () ->
            if CoreEventTokens.isCurrent "notificationEvent" token then
                if Raven.Runtime.isSessionActive () then
                    Raven.Raw.Rnotification_set_callback(null, 0n)
                CoreEventTokens.remove "notificationEvent" token |> ignore)
        CoreEventTokens.attach "notificationEvent" token subscription
        subscription :> IDisposable

    /// Called when the user clicks a notification shown by Notification.show (onEvent also tells which one).
    let onClicked (handler: unit -> unit) : IDisposable =
        Raven.Runtime.assertUiThread "NotificationEvents.onClicked"
        let callback =
            Raven.Raw.NotificationClickedCallback(fun _user_data ->
                Runtime.protect "notificationevents notificationClicked" (fun () -> handler ()))
        let token = callback :> obj
        Raven.Raw.Rnotification_set_clicked_callback(callback, 0n)
        CoreEventTokens.rebind "notificationClicked" token
        let subscription = Subscription.Create(token, fun () ->
            if CoreEventTokens.isCurrent "notificationClicked" token then
                if Raven.Runtime.isSessionActive () then
                    Raven.Raw.Rnotification_set_clicked_callback(null, 0n)
                CoreEventTokens.remove "notificationClicked" token |> ignore)
        CoreEventTokens.attach "notificationClicked" token subscription
        subscription :> IDisposable

module ScriptEvents =

    /// Called with each message app.log writes, instead of the standard output.
    let onLog (handler: string -> unit) : IDisposable =
        Raven.Runtime.assertUiThread "ScriptEvents.onLog"
        let callback =
            Raven.Raw.ScriptLogCallback(fun message _user_data ->
                Runtime.protect "scriptevents log" (fun () -> handler (Runtime.text message)))
        let token = callback :> obj
        Raven.Raw.Rscript_set_log_callback(callback, 0n)
        CoreEventTokens.rebind "log" token
        let subscription = Subscription.Create(token, fun () ->
            if CoreEventTokens.isCurrent "log" token then
                if Raven.Runtime.isSessionActive () then
                    Raven.Raw.Rscript_set_log_callback(null, 0n)
                CoreEventTokens.remove "log" token |> ignore)
        CoreEventTokens.attach "log" token subscription
        subscription :> IDisposable

    /// Receives the diagnostics of the scripts instead of the error callback.
    let onDiagnostic (handler: Raven.Types.ScriptDiagnostic -> unit) : IDisposable =
        Raven.Runtime.assertUiThread "ScriptEvents.onDiagnostic"
        let callback =
            Raven.Raw.ScriptDiagnosticCallback(fun severity code file line column text _user_data ->
                Runtime.protect "scriptevents diagnostic" (fun () -> handler ({ Severity = enum<Raven.Types.Severity> (int severity); Code = Runtime.text code; File = Runtime.textOption file; Line = line; Column = column; Text = Runtime.text text })))
        let token = callback :> obj
        Raven.Raw.Rscript_set_diagnostic_callback(callback, 0n)
        CoreEventTokens.rebind "diagnostic" token
        let subscription = Subscription.Create(token, fun () ->
            if CoreEventTokens.isCurrent "diagnostic" token then
                if Raven.Runtime.isSessionActive () then
                    Raven.Raw.Rscript_set_diagnostic_callback(null, 0n)
                CoreEventTokens.remove "diagnostic" token |> ignore)
        CoreEventTokens.attach "diagnostic" token subscription
        subscription :> IDisposable

module XmlEvents =

    /// Called after Raven reloaded the interface from its file; ok is false when the file could not be used (the interface is unchanged).
    let onReload (handler: string -> bool -> unit) : IDisposable =
        Raven.Runtime.assertUiThread "XmlEvents.onReload"
        let callback =
            Raven.Raw.XmlReloadCallback(fun path ok _user_data ->
                Runtime.protect "xmlevents reload" (fun () -> handler (Runtime.text path) ((ok <> 0))))
        let token = callback :> obj
        Raven.Raw.Rxml_set_reload_callback(callback, 0n)
        CoreEventTokens.rebind "reload" token
        let subscription = Subscription.Create(token, fun () ->
            if CoreEventTokens.isCurrent "reload" token then
                if Raven.Runtime.isSessionActive () then
                    Raven.Raw.Rxml_set_reload_callback(null, 0n)
                CoreEventTokens.remove "reload" token |> ignore)
        CoreEventTokens.attach "reload" token subscription
        subscription :> IDisposable

module TrayEvents =

    /// Called when the tray icon is clicked.
    let onClicked (tray: Raven.Types.Resource) (handler: Raven.Types.MouseButton -> unit) : IDisposable =
        Raven.Runtime.assertUiThread "TrayEvents.onClicked"
        if not tray.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.TrayClickedCallback(fun _tray button _user_data ->
                    Runtime.protect "trayevents clicked" (fun () -> handler (enum<Raven.Types.MouseButton> (int button))))
            let token = callback :> obj
            Raven.Raw.Rtray_set_clicked_callback(tray.Value, callback, 0n)
            ResourceEventTokens.rebind tray "clicked" token
            let subscription = Subscription.CreateForHandle(tray.Packed, token, fun () ->
                if ResourceEventTokens.isCurrent tray "clicked" token then
                    if tray.IsCurrent then
                        Raven.Raw.Rtray_set_clicked_callback(tray.Value, null, 0n)
                    ResourceEventTokens.remove tray "clicked" token |> ignore)
            ResourceEventTokens.attach tray "clicked" token subscription
            subscription :> IDisposable

module WindowEvents =

    /// Called when the user asks to close the window; return true to let it close.
    let onClose (window: Raven.Types.Window) (handler: unit -> bool) : IDisposable =
        Raven.Runtime.assertUiThread "WindowEvents.onClose"
        if not window.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.WindowCloseCallback(fun _window _user_data ->
                    Runtime.protectRet 0 "windowevents close" (fun () ->
                        if Runtime.protectRet true "windowevents close" (fun () -> handler ()) then
                            Raven.DestroyImpl.pruneWindowTree window
                            1
                        else 0))
            let token = callback :> obj
            Raven.Raw.Rwindow_set_close_callback(window.Value, callback, 0n)
            WindowEventTokens.rebind window "close" token
            let subscription = Subscription.CreateForHandle(window.Packed, token, fun () ->
                if WindowEventTokens.isCurrent window "close" token then
                    if window.IsCurrent then
                        Raven.DestroyImpl.restoreWindowCloseCallback window
                    WindowEventTokens.remove window "close" token |> ignore)
            WindowEventTokens.attach window "close" token subscription
            subscription :> IDisposable

    /// Called after the window was resized, with its logical size.
    let onResize (window: Raven.Types.Window) (handler: int -> int -> unit) : IDisposable =
        Raven.Runtime.assertUiThread "WindowEvents.onResize"
        if not window.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.WindowResizeCallback(fun _window width height _user_data ->
                    Runtime.protect "windowevents resize" (fun () -> handler (width) (height)))
            let token = callback :> obj
            Raven.Raw.Rwindow_set_resize_callback(window.Value, callback, 0n)
            WindowEventTokens.rebind window "resize" token
            let subscription = Subscription.CreateForHandle(window.Packed, token, fun () ->
                if WindowEventTokens.isCurrent window "resize" token then
                    if window.IsCurrent then
                        Raven.Raw.Rwindow_set_resize_callback(window.Value, null, 0n)
                    WindowEventTokens.remove window "resize" token |> ignore)
            WindowEventTokens.attach window "resize" token subscription
            subscription :> IDisposable

    /// Called when the on-screen keyboard appears, changes height or goes away.
    let onKeyboard (window: Raven.Types.Window) (handler: bool -> float32 -> unit) : IDisposable =
        Raven.Runtime.assertUiThread "WindowEvents.onKeyboard"
        if not window.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.KeyboardCallback(fun _window visible height _user_data ->
                    Runtime.protect "windowevents keyboard" (fun () -> handler ((visible <> 0)) (height)))
            let token = callback :> obj
            Raven.Raw.Rwindow_set_keyboard_callback(window.Value, callback, 0n)
            WindowEventTokens.rebind window "keyboard" token
            let subscription = Subscription.CreateForHandle(window.Packed, token, fun () ->
                if WindowEventTokens.isCurrent window "keyboard" token then
                    if window.IsCurrent then
                        Raven.Raw.Rwindow_set_keyboard_callback(window.Value, null, 0n)
                    WindowEventTokens.remove window "keyboard" token |> ignore)
            WindowEventTokens.attach window "keyboard" token subscription
            subscription :> IDisposable

    /// Called for every window event before any widget; return true when the hook handled it.
    let onEventHook (window: Raven.Types.Window) (handler: Raven.Types.InputEvent -> bool) : IDisposable =
        Raven.Runtime.assertUiThread "WindowEvents.onEventHook"
        if not window.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.WindowEventHook(fun _window event _user_data ->
                    Runtime.protectRet 0 "windowevents eventHook" (fun () -> if handler (EventMarshal.input event) then 1 else 0))
            let token = callback :> obj
            Raven.Raw.Rwindow_set_event_hook(window.Value, callback, 0n)
            WindowEventTokens.rebind window "eventHook" token
            let subscription = Subscription.CreateForHandle(window.Packed, token, fun () ->
                if WindowEventTokens.isCurrent window "eventHook" token then
                    if window.IsCurrent then
                        Raven.Raw.Rwindow_set_event_hook(window.Value, null, 0n)
                    WindowEventTokens.remove window "eventHook" token |> ignore)
            WindowEventTokens.attach window "eventHook" token subscription
            subscription :> IDisposable

    /// Called when the system asks to go back; return true when the application handled it.
    let onBack (window: Raven.Types.Window) (handler: unit -> bool) : IDisposable =
        Raven.Runtime.assertUiThread "WindowEvents.onBack"
        if not window.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.BackCallback(fun _window _user_data ->
                    Runtime.protectRet 0 "windowevents back" (fun () -> if handler () then 1 else 0))
            let token = callback :> obj
            Raven.Raw.Rwindow_set_back_callback(window.Value, callback, 0n)
            WindowEventTokens.rebind window "back" token
            let subscription = Subscription.CreateForHandle(window.Packed, token, fun () ->
                if WindowEventTokens.isCurrent window "back" token then
                    if window.IsCurrent then
                        Raven.Raw.Rwindow_set_back_callback(window.Value, null, 0n)
                    WindowEventTokens.remove window "back" token |> ignore)
            WindowEventTokens.attach window "back" token subscription
            subscription :> IDisposable

    /// Called when files or text are dragged over the window; return true to accept.
    let onDrop (window: Raven.Types.Window) (handler: Raven.Types.DropEvent -> bool) : IDisposable =
        Raven.Runtime.assertUiThread "WindowEvents.onDrop"
        if not window.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.DropCallback(fun _target event _user_data ->
                    Runtime.protectRet 0 "windowevents drop" (fun () -> if handler (EventMarshal.drop event) then 1 else 0))
            let token = callback :> obj
            Raven.Raw.Rwindow_set_drop_callback(window.Value, callback, 0n)
            WindowEventTokens.rebind window "drop" token
            let subscription = Subscription.CreateForHandle(window.Packed, token, fun () ->
                if WindowEventTokens.isCurrent window "drop" token then
                    if window.IsCurrent then
                        Raven.Raw.Rwindow_set_drop_callback(window.Value, null, 0n)
                    WindowEventTokens.remove window "drop" token |> ignore)
            WindowEventTokens.attach window "drop" token subscription
            subscription :> IDisposable

module WidgetEvents =

    /// Called for each touch on the widget; return true to take the finger.
    let onTouch (widget: Raven.Types.Widget) (handler: Raven.Types.TouchEvent -> bool) : IDisposable =
        Raven.Runtime.assertUiThread "WidgetEvents.onTouch"
        if not widget.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.TouchCallback(fun _widget event _user_data ->
                    Runtime.protectRet 0 "widgetevents touch" (fun () -> if handler (EventMarshal.touch event) then 1 else 0))
            let token = callback :> obj
            Raven.Raw.Rwidget_set_touch_callback(widget.Value, callback, 0n)
            EventTokens.rebind widget "touch" token
            let subscription = Subscription.CreateForHandle(widget.Packed, token, fun () ->
                if EventTokens.isCurrent widget "touch" token then
                    if widget.IsCurrent then
                        Raven.Raw.Rwidget_set_touch_callback(widget.Value, null, 0n)
                    EventTokens.remove widget "touch" token |> ignore)
            EventTokens.attach widget "touch" token subscription
            subscription :> IDisposable

    /// Called for each pen event on the widget; return true to take the stroke.
    let onPen (widget: Raven.Types.Widget) (handler: Raven.Types.PenEvent -> bool) : IDisposable =
        Raven.Runtime.assertUiThread "WidgetEvents.onPen"
        if not widget.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.PenCallback(fun _widget event _user_data ->
                    Runtime.protectRet 0 "widgetevents pen" (fun () -> if handler (EventMarshal.pen event) then 1 else 0))
            let token = callback :> obj
            Raven.Raw.Rwidget_set_pen_callback(widget.Value, callback, 0n)
            EventTokens.rebind widget "pen" token
            let subscription = Subscription.CreateForHandle(widget.Packed, token, fun () ->
                if EventTokens.isCurrent widget "pen" token then
                    if widget.IsCurrent then
                        Raven.Raw.Rwidget_set_pen_callback(widget.Value, null, 0n)
                    EventTokens.remove widget "pen" token |> ignore)
            EventTokens.attach widget "pen" token subscription
            subscription :> IDisposable

    /// Called for each gesture on the widget; return true to take it.
    let onGesture (widget: Raven.Types.Widget) (handler: Raven.Types.GestureEvent -> bool) : IDisposable =
        Raven.Runtime.assertUiThread "WidgetEvents.onGesture"
        if not widget.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.GestureCallback(fun _widget event _user_data ->
                    Runtime.protectRet 0 "widgetevents gesture" (fun () -> if handler (EventMarshal.gesture event) then 1 else 0))
            let token = callback :> obj
            Raven.Raw.Rwidget_set_gesture_callback(widget.Value, callback, 0n)
            EventTokens.rebind widget "gesture" token
            let subscription = Subscription.CreateForHandle(widget.Packed, token, fun () ->
                if EventTokens.isCurrent widget "gesture" token then
                    if widget.IsCurrent then
                        Raven.Raw.Rwidget_set_gesture_callback(widget.Value, null, 0n)
                    EventTokens.remove widget "gesture" token |> ignore)
            EventTokens.attach widget "gesture" token subscription
            subscription :> IDisposable

    /// Called when files or text are dragged over the widget; return true to accept.
    let onDrop (widget: Raven.Types.Widget) (handler: Raven.Types.DropEvent -> bool) : IDisposable =
        Raven.Runtime.assertUiThread "WidgetEvents.onDrop"
        if not widget.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.DropCallback(fun _target event _user_data ->
                    Runtime.protectRet 0 "widgetevents drop" (fun () -> if handler (EventMarshal.drop event) then 1 else 0))
            let token = callback :> obj
            Raven.Raw.Rwidget_set_drop_callback(widget.Value, callback, 0n)
            EventTokens.rebind widget "drop" token
            let subscription = Subscription.CreateForHandle(widget.Packed, token, fun () ->
                if EventTokens.isCurrent widget "drop" token then
                    if widget.IsCurrent then
                        Raven.Raw.Rwidget_set_drop_callback(widget.Value, null, 0n)
                    EventTokens.remove widget "drop" token |> ignore)
            EventTokens.attach widget "drop" token subscription
            subscription :> IDisposable

    /// Called before the widget handles an input event; return true to consume it.
    let onEvent (widget: Raven.Types.Widget) (handler: Raven.Types.InputEvent -> bool) : IDisposable =
        Raven.Runtime.assertUiThread "WidgetEvents.onEvent"
        if not widget.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.WidgetEventCallback(fun _widget event _user_data ->
                    Runtime.protectRet 0 "widgetevents event" (fun () -> if handler (EventMarshal.input event) then 1 else 0))
            let token = callback :> obj
            Raven.Raw.Rwidget_set_event_callback(widget.Value, callback, 0n)
            EventTokens.rebind widget "event" token
            let subscription = Subscription.CreateForHandle(widget.Packed, token, fun () ->
                if EventTokens.isCurrent widget "event" token then
                    if widget.IsCurrent then
                        Raven.Raw.Rwidget_set_event_callback(widget.Value, null, 0n)
                    EventTokens.remove widget "event" token |> ignore)
            EventTokens.attach widget "event" token subscription
            subscription :> IDisposable

    /// Called when the widget is destroyed.
    let onDestroy (widget: Raven.Types.Widget) (handler: unit -> unit) : IDisposable =
        Raven.Runtime.assertUiThread "WidgetEvents.onDestroy"
        if not widget.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.WidgetDestroyCallback(fun _widget _user_data ->
                    Runtime.protect "widgetevents destroy" (fun () -> handler ()))
            let token = callback :> obj
            Raven.Raw.Rwidget_set_destroy_callback(widget.Value, callback, 0n)
            EventTokens.rebind widget "destroy" token
            let subscription = Subscription.CreateForHandle(widget.Packed, token, fun () ->
                if EventTokens.isCurrent widget "destroy" token then
                    if widget.IsCurrent then
                        Raven.Raw.Rwidget_set_destroy_callback(widget.Value, null, 0n)
                    EventTokens.remove widget "destroy" token |> ignore)
            EventTokens.attach widget "destroy" token subscription
            subscription :> IDisposable
