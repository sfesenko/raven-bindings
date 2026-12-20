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

    let rebind (widget: Raven.Types.Widget) (event: string) (token: obj) =
        let key = struct (widget.Packed, event)
        let previous =
            match subscriptions.TryGetValue key with
            | true, old ->
                subscriptions.Remove key |> ignore
                Some old
            | _ -> None
        tokens[key] <- token
        remember widget.Packed event
        match previous with
        | Some old -> release old
        | None -> ()

    let attach (widget: Raven.Types.Widget) (event: string) (token: obj) (subscription: IDisposable) =
        let key = struct (widget.Packed, event)
        match tokens.TryGetValue key with
        | true, current when obj.ReferenceEquals(current, token) ->
            match subscriptions.TryGetValue key with
            | true, old when not (obj.ReferenceEquals(box old, box subscription)) ->
                subscriptions.Remove key |> ignore
                release old
            | _ -> ()
            subscriptions[key] <- subscription
        | _ -> release subscription

    let unbind (widget: Raven.Types.Widget) (event: string) (token: obj) =
        let key = struct (widget.Packed, event)
        match tokens.TryGetValue key with
        | true, current when obj.ReferenceEquals(current, token) ->
            tokens.Remove key |> ignore
            subscriptions.Remove key |> ignore
            forget widget.Packed event
            true
        | _ -> false

    let find (widget: Raven.Types.Widget) (event: string) : obj option =
        match tokens.TryGetValue(struct (widget.Packed, event)) with
        | true, token -> Some token
        | _ -> None

    let prune (packed: uint64) =
        let events =
            match handleKeys.TryGetValue packed with
            | true, keys ->
                handleKeys.Remove packed |> ignore
                keys.ToArray()
            | _ -> [||]
        let stale = ResizeArray<IDisposable>()
        for event in events do
            let key = struct (packed, event)
            tokens.Remove key |> ignore
            match subscriptions.TryGetValue key with
            | true, subscription ->
                subscriptions.Remove key |> ignore
                stale.Add subscription
            | _ -> ()
        for subscription in stale do release subscription

    let count () = tokens.Count

    do Raven.Runtime.addHandleDestroyListener (fun packed -> prune packed)
    do Raven.Runtime.addCleanupOnce "event-tokens" (fun () -> tokens.Clear(); subscriptions.Clear(); handleKeys.Clear())

/// The delegate currently installed for each (window, event).
module private WindowEventTokens =
    let private tokens = Dictionary<struct (uint64 * string), obj>()
    let private subscriptions = Dictionary<struct (uint64 * string), IDisposable>()
    let private handleKeys = Dictionary<uint64, ResizeArray<string>>()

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

    let rebind (window: Raven.Types.Window) (event: string) (token: obj) =
        let key = struct (window.Packed, event)
        let previous =
            match subscriptions.TryGetValue key with
            | true, old ->
                subscriptions.Remove key |> ignore
                Some old
            | _ -> None
        tokens[key] <- token
        remember window.Packed event
        match previous with
        | Some old -> release old
        | None -> ()

    let attach (window: Raven.Types.Window) (event: string) (token: obj) (subscription: IDisposable) =
        let key = struct (window.Packed, event)
        match tokens.TryGetValue key with
        | true, current when obj.ReferenceEquals(current, token) ->
            match subscriptions.TryGetValue key with
            | true, old when not (obj.ReferenceEquals(box old, box subscription)) ->
                subscriptions.Remove key |> ignore
                release old
            | _ -> ()
            subscriptions[key] <- subscription
        | _ -> release subscription

    let unbind (window: Raven.Types.Window) (event: string) (token: obj) =
        let key = struct (window.Packed, event)
        match tokens.TryGetValue key with
        | true, current when obj.ReferenceEquals(current, token) ->
            tokens.Remove key |> ignore
            subscriptions.Remove key |> ignore
            forget window.Packed event
            true
        | _ -> false

    let find (window: Raven.Types.Window) (event: string) : obj option =
        match tokens.TryGetValue(struct (window.Packed, event)) with
        | true, token -> Some token
        | _ -> None

    let prune (packed: uint64) =
        let events =
            match handleKeys.TryGetValue packed with
            | true, keys ->
                handleKeys.Remove packed |> ignore
                keys.ToArray()
            | _ -> [||]
        let stale = ResizeArray<IDisposable>()
        for event in events do
            let key = struct (packed, event)
            tokens.Remove key |> ignore
            match subscriptions.TryGetValue key with
            | true, subscription ->
                subscriptions.Remove key |> ignore
                stale.Add subscription
            | _ -> ()
        for subscription in stale do release subscription

    let count () = tokens.Count

    do Raven.Runtime.addHandleDestroyListener (fun packed -> prune packed)
    do Raven.Runtime.addCleanupOnce "window-event-tokens" (fun () -> tokens.Clear(); subscriptions.Clear(); handleKeys.Clear())

/// The delegate currently installed for each global event.
module private CoreEventTokens =
    let private tokens = Dictionary<string, obj>()
    let private subscriptions = Dictionary<string, IDisposable>()

    let private release (subscription: IDisposable) =
        try subscription.Dispose()
        with error ->
            Console.Error.WriteLine(sprintf "raven: event subscription release: %s" error.Message)

    let rebind (event: string) (token: obj) =
        let previous =
            match subscriptions.TryGetValue event with
            | true, old ->
                subscriptions.Remove event |> ignore
                Some old
            | _ -> None
        tokens[event] <- token
        match previous with
        | Some old -> release old
        | None -> ()

    let attach (event: string) (token: obj) (subscription: IDisposable) =
        match tokens.TryGetValue event with
        | true, current when obj.ReferenceEquals(current, token) ->
            match subscriptions.TryGetValue event with
            | true, old when not (obj.ReferenceEquals(box old, box subscription)) ->
                subscriptions.Remove event |> ignore
                release old
            | _ -> ()
            subscriptions[event] <- subscription
        | _ -> release subscription

    let unbind (event: string) (token: obj) =
        match tokens.TryGetValue event with
        | true, current when obj.ReferenceEquals(current, token) ->
            tokens.Remove event |> ignore
            subscriptions.Remove event |> ignore
            true
        | _ -> false

    let find (event: string) : obj option =
        match tokens.TryGetValue event with
        | true, token -> Some token
        | _ -> None

    let count () = tokens.Count

    do Raven.Runtime.addCleanupOnce "core-event-tokens" (fun () -> tokens.Clear(); subscriptions.Clear())

/// The delegate currently installed for each (resource, event). A stale
/// subscription must not clear the delegate of a newer one.
module private ResourceEventTokens =
    let private tokens = Dictionary<struct (uint64 * string), obj>()
    let private subscriptions = Dictionary<struct (uint64 * string), IDisposable>()
    let private handleKeys = Dictionary<uint64, ResizeArray<string>>()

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

    let rebind (resource: Raven.Types.Resource) (event: string) (token: obj) =
        let key = struct (resource.Packed, event)
        let previous =
            match subscriptions.TryGetValue key with
            | true, old ->
                subscriptions.Remove key |> ignore
                Some old
            | _ -> None
        tokens[key] <- token
        remember resource.Packed event
        match previous with
        | Some old -> release old
        | None -> ()

    let attach (resource: Raven.Types.Resource) (event: string) (token: obj) (subscription: IDisposable) =
        let key = struct (resource.Packed, event)
        match tokens.TryGetValue key with
        | true, current when obj.ReferenceEquals(current, token) ->
            match subscriptions.TryGetValue key with
            | true, old when not (obj.ReferenceEquals(box old, box subscription)) ->
                subscriptions.Remove key |> ignore
                release old
            | _ -> ()
            subscriptions[key] <- subscription
        | _ -> release subscription

    let unbind (resource: Raven.Types.Resource) (event: string) (token: obj) =
        let key = struct (resource.Packed, event)
        match tokens.TryGetValue key with
        | true, current when obj.ReferenceEquals(current, token) ->
            tokens.Remove key |> ignore
            subscriptions.Remove key |> ignore
            forget resource.Packed event
            true
        | _ -> false

    let find (resource: Raven.Types.Resource) (event: string) : obj option =
        match tokens.TryGetValue(struct (resource.Packed, event)) with
        | true, token -> Some token
        | _ -> None

    let prune (packed: uint64) =
        let events =
            match handleKeys.TryGetValue packed with
            | true, keys ->
                handleKeys.Remove packed |> ignore
                keys.ToArray()
            | _ -> [||]
        let stale = ResizeArray<IDisposable>()
        for event in events do
            let key = struct (packed, event)
            tokens.Remove key |> ignore
            match subscriptions.TryGetValue key with
            | true, subscription ->
                subscriptions.Remove key |> ignore
                stale.Add subscription
            | _ -> ()
        for subscription in stale do release subscription

    let count () = tokens.Count

    do Raven.Runtime.addHandleDestroyListener (fun packed -> prune packed)
    do Raven.Runtime.addCleanupOnce "resource-event-tokens" (fun () -> tokens.Clear(); subscriptions.Clear(); handleKeys.Clear())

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
        if not button.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.ButtonClickedCallback(fun _button _user_data ->
                    Runtime.protect "button clicked" (fun () -> handler ()))
            let token = callback :> obj
            EventTokens.rebind button "clicked" token
            Raven.Raw.Rbutton_set_clicked_callback(button.Value, callback, 0n)
            let subscription = Subscription.CreateForHandle(button.Packed, token, fun () ->
                if EventTokens.unbind button "clicked" token then
                    if button.IsCurrent then
                        Raven.Raw.Rbutton_set_clicked_callback(button.Value, null, 0n))
            EventTokens.attach button "clicked" token subscription
            subscription :> IDisposable

module Checkbox =

    /// Called when the checked state changes.
    let onChanged (checkbox: Raven.Types.Widget) (handler: bool -> unit) : IDisposable =
        if not checkbox.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.CheckboxChangedCallback(fun _checkbox ``checked`` _user_data ->
                    Runtime.protect "checkbox changed" (fun () -> handler ((``checked`` <> 0))))
            let token = callback :> obj
            EventTokens.rebind checkbox "changed" token
            Raven.Raw.Rcheckbox_set_changed_callback(checkbox.Value, callback, 0n)
            let subscription = Subscription.CreateForHandle(checkbox.Packed, token, fun () ->
                if EventTokens.unbind checkbox "changed" token then
                    if checkbox.IsCurrent then
                        Raven.Raw.Rcheckbox_set_changed_callback(checkbox.Value, null, 0n))
            EventTokens.attach checkbox "changed" token subscription
            subscription :> IDisposable

module Slider =

    /// Called when the value changes.
    let onChanged (slider: Raven.Types.Widget) (handler: float32 -> unit) : IDisposable =
        if not slider.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.SliderChangedCallback(fun _slider value _user_data ->
                    Runtime.protect "slider changed" (fun () -> handler (value)))
            let token = callback :> obj
            EventTokens.rebind slider "changed" token
            Raven.Raw.Rslider_set_changed_callback(slider.Value, callback, 0n)
            let subscription = Subscription.CreateForHandle(slider.Packed, token, fun () ->
                if EventTokens.unbind slider "changed" token then
                    if slider.IsCurrent then
                        Raven.Raw.Rslider_set_changed_callback(slider.Value, null, 0n))
            EventTokens.attach slider "changed" token subscription
            subscription :> IDisposable

module TextInput =

    /// Called on every edit.
    let onChanged (textInput: Raven.Types.Widget) (handler: string -> unit) : IDisposable =
        if not textInput.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.TextChangedCallback(fun _text_input text _user_data ->
                    Runtime.protect "textinput changed" (fun () -> handler (Runtime.text text)))
            let token = callback :> obj
            EventTokens.rebind textInput "changed" token
            Raven.Raw.Rtext_input_set_changed_callback(textInput.Value, callback, 0n)
            let subscription = Subscription.CreateForHandle(textInput.Packed, token, fun () ->
                if EventTokens.unbind textInput "changed" token then
                    if textInput.IsCurrent then
                        Raven.Raw.Rtext_input_set_changed_callback(textInput.Value, null, 0n))
            EventTokens.attach textInput "changed" token subscription
            subscription :> IDisposable

    /// Called when Enter is pressed.
    let onCommitted (textInput: Raven.Types.Widget) (handler: string -> unit) : IDisposable =
        if not textInput.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.TextChangedCallback(fun _text_input text _user_data ->
                    Runtime.protect "textinput committed" (fun () -> handler (Runtime.text text)))
            let token = callback :> obj
            EventTokens.rebind textInput "committed" token
            Raven.Raw.Rtext_input_set_committed_callback(textInput.Value, callback, 0n)
            let subscription = Subscription.CreateForHandle(textInput.Packed, token, fun () ->
                if EventTokens.unbind textInput "committed" token then
                    if textInput.IsCurrent then
                        Raven.Raw.Rtext_input_set_committed_callback(textInput.Value, null, 0n))
            EventTokens.attach textInput "committed" token subscription
            subscription :> IDisposable

module TabView =

    /// Called when the active tab changes.
    let onChanged (tabView: Raven.Types.Widget) (handler: int -> unit) : IDisposable =
        if not tabView.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.TabChangedCallback(fun _tab_view index _user_data ->
                    Runtime.protect "tabview changed" (fun () -> handler (index)))
            let token = callback :> obj
            EventTokens.rebind tabView "changed" token
            Raven.Raw.Rtab_view_set_changed_callback(tabView.Value, callback, 0n)
            let subscription = Subscription.CreateForHandle(tabView.Packed, token, fun () ->
                if EventTokens.unbind tabView "changed" token then
                    if tabView.IsCurrent then
                        Raven.Raw.Rtab_view_set_changed_callback(tabView.Value, null, 0n))
            EventTokens.attach tabView "changed" token subscription
            subscription :> IDisposable

    /// Called when the user closes a tab; return true to delete its page now.
    let onClose (tabView: Raven.Types.Widget) (handler: int -> Raven.Types.Widget -> bool) : IDisposable =
        if not tabView.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.TabCloseCallback(fun _tab_view index content _user_data ->
                    Runtime.protectRet 0 "tabview close" (fun () -> if handler (index) (Raven.Types.Widget.FromRaw content) then 1 else 0))
            let token = callback :> obj
            EventTokens.rebind tabView "close" token
            Raven.Raw.Rtab_view_set_close_callback(tabView.Value, callback, 0n)
            let subscription = Subscription.CreateForHandle(tabView.Packed, token, fun () ->
                if EventTokens.unbind tabView "close" token then
                    if tabView.IsCurrent then
                        Raven.Raw.Rtab_view_set_close_callback(tabView.Value, null, 0n))
            EventTokens.attach tabView "close" token subscription
            subscription :> IDisposable

module SpinBox =

    /// Called when the value changes.
    let onChanged (spinBox: Raven.Types.Widget) (handler: float -> unit) : IDisposable =
        if not spinBox.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.SpinBoxChangedCallback(fun _spin_box value _user_data ->
                    Runtime.protect "spinbox changed" (fun () -> handler (value)))
            let token = callback :> obj
            EventTokens.rebind spinBox "changed" token
            Raven.Raw.Rspin_box_set_changed_callback(spinBox.Value, callback, 0n)
            let subscription = Subscription.CreateForHandle(spinBox.Packed, token, fun () ->
                if EventTokens.unbind spinBox "changed" token then
                    if spinBox.IsCurrent then
                        Raven.Raw.Rspin_box_set_changed_callback(spinBox.Value, null, 0n))
            EventTokens.attach spinBox "changed" token subscription
            subscription :> IDisposable

module ComboBox =

    /// Called when the selected item changes.
    let onChanged (comboBox: Raven.Types.Widget) (handler: int -> unit) : IDisposable =
        if not comboBox.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.ComboBoxChangedCallback(fun _combo_box index _user_data ->
                    Runtime.protect "combobox changed" (fun () -> handler (index)))
            let token = callback :> obj
            EventTokens.rebind comboBox "changed" token
            Raven.Raw.Rcombo_box_set_changed_callback(comboBox.Value, callback, 0n)
            let subscription = Subscription.CreateForHandle(comboBox.Packed, token, fun () ->
                if EventTokens.unbind comboBox "changed" token then
                    if comboBox.IsCurrent then
                        Raven.Raw.Rcombo_box_set_changed_callback(comboBox.Value, null, 0n))
            EventTokens.attach comboBox "changed" token subscription
            subscription :> IDisposable

    /// Called each time the user changes the text of an editable or searchable combo box.
    let onTextChanged (comboBox: Raven.Types.Widget) (handler: string -> unit) : IDisposable =
        if not comboBox.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.ComboBoxTextCallback(fun _combo_box text _user_data ->
                    Runtime.protect "combobox textChanged" (fun () -> handler (Runtime.text text)))
            let token = callback :> obj
            EventTokens.rebind comboBox "textChanged" token
            Raven.Raw.Rcombo_box_set_text_changed_callback(comboBox.Value, callback, 0n)
            let subscription = Subscription.CreateForHandle(comboBox.Packed, token, fun () ->
                if EventTokens.unbind comboBox "textChanged" token then
                    if comboBox.IsCurrent then
                        Raven.Raw.Rcombo_box_set_text_changed_callback(comboBox.Value, null, 0n))
            EventTokens.attach comboBox "textChanged" token subscription
            subscription :> IDisposable

module DatePicker =

    /// Called when the user chooses a date.
    let onChanged (datePicker: Raven.Types.Widget) (handler: int -> int -> int -> unit) : IDisposable =
        if not datePicker.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.DateChangedCallback(fun _date_picker year month day _user_data ->
                    Runtime.protect "datepicker changed" (fun () -> handler (year) (month) (day)))
            let token = callback :> obj
            EventTokens.rebind datePicker "changed" token
            Raven.Raw.Rdate_picker_set_changed_callback(datePicker.Value, callback, 0n)
            let subscription = Subscription.CreateForHandle(datePicker.Packed, token, fun () ->
                if EventTokens.unbind datePicker "changed" token then
                    if datePicker.IsCurrent then
                        Raven.Raw.Rdate_picker_set_changed_callback(datePicker.Value, null, 0n))
            EventTokens.attach datePicker "changed" token subscription
            subscription :> IDisposable

module TimePicker =

    /// Called when the user changes the time.
    let onChanged (timePicker: Raven.Types.Widget) (handler: int -> int -> int -> unit) : IDisposable =
        if not timePicker.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.TimeChangedCallback(fun _time_picker hour minute second _user_data ->
                    Runtime.protect "timepicker changed" (fun () -> handler (hour) (minute) (second)))
            let token = callback :> obj
            EventTokens.rebind timePicker "changed" token
            Raven.Raw.Rtime_picker_set_changed_callback(timePicker.Value, callback, 0n)
            let subscription = Subscription.CreateForHandle(timePicker.Packed, token, fun () ->
                if EventTokens.unbind timePicker "changed" token then
                    if timePicker.IsCurrent then
                        Raven.Raw.Rtime_picker_set_changed_callback(timePicker.Value, null, 0n))
            EventTokens.attach timePicker "changed" token subscription
            subscription :> IDisposable

module Rating =

    /// Called when the user changes the score.
    let onChanged (rating: Raven.Types.Widget) (handler: float32 -> unit) : IDisposable =
        if not rating.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.RatingChangedCallback(fun _rating value _user_data ->
                    Runtime.protect "rating changed" (fun () -> handler (value)))
            let token = callback :> obj
            EventTokens.rebind rating "changed" token
            Raven.Raw.Rrating_set_changed_callback(rating.Value, callback, 0n)
            let subscription = Subscription.CreateForHandle(rating.Packed, token, fun () ->
                if EventTokens.unbind rating "changed" token then
                    if rating.IsCurrent then
                        Raven.Raw.Rrating_set_changed_callback(rating.Value, null, 0n))
            EventTokens.attach rating "changed" token subscription
            subscription :> IDisposable

module Pagination =

    /// Called when the user goes to another page.
    let onChanged (pagination: Raven.Types.Widget) (handler: int -> unit) : IDisposable =
        if not pagination.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.PageChangedCallback(fun _pagination page _user_data ->
                    Runtime.protect "pagination changed" (fun () -> handler (page)))
            let token = callback :> obj
            EventTokens.rebind pagination "changed" token
            Raven.Raw.Rpagination_set_changed_callback(pagination.Value, callback, 0n)
            let subscription = Subscription.CreateForHandle(pagination.Packed, token, fun () ->
                if EventTokens.unbind pagination "changed" token then
                    if pagination.IsCurrent then
                        Raven.Raw.Rpagination_set_changed_callback(pagination.Value, null, 0n))
            EventTokens.attach pagination "changed" token subscription
            subscription :> IDisposable

module Breadcrumb =

    /// Called when the user clicks an item.
    let onClicked (breadcrumb: Raven.Types.Widget) (handler: int -> unit) : IDisposable =
        if not breadcrumb.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.BreadcrumbCallback(fun _breadcrumb index _user_data ->
                    Runtime.protect "breadcrumb clicked" (fun () -> handler (index)))
            let token = callback :> obj
            EventTokens.rebind breadcrumb "clicked" token
            Raven.Raw.Rbreadcrumb_set_clicked_callback(breadcrumb.Value, callback, 0n)
            let subscription = Subscription.CreateForHandle(breadcrumb.Packed, token, fun () ->
                if EventTokens.unbind breadcrumb "clicked" token then
                    if breadcrumb.IsCurrent then
                        Raven.Raw.Rbreadcrumb_set_clicked_callback(breadcrumb.Value, null, 0n))
            EventTokens.attach breadcrumb "clicked" token subscription
            subscription :> IDisposable

module ColorPicker =

    /// Called each time the user changes the color.
    let onChanged (colorPicker: Raven.Types.Widget) (handler: float32 -> float32 -> float32 -> float32 -> unit) : IDisposable =
        if not colorPicker.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.ColorChangedCallback(fun _picker r g b a _user_data ->
                    Runtime.protect "colorpicker changed" (fun () -> handler (r) (g) (b) (a)))
            let token = callback :> obj
            EventTokens.rebind colorPicker "changed" token
            Raven.Raw.Rcolor_picker_set_changed_callback(colorPicker.Value, callback, 0n)
            let subscription = Subscription.CreateForHandle(colorPicker.Packed, token, fun () ->
                if EventTokens.unbind colorPicker "changed" token then
                    if colorPicker.IsCurrent then
                        Raven.Raw.Rcolor_picker_set_changed_callback(colorPicker.Value, null, 0n))
            EventTokens.attach colorPicker "changed" token subscription
            subscription :> IDisposable

module Label =

    /// Called when the user clicks a link of a Markdown label.
    let onLink (label: Raven.Types.Widget) (handler: string -> unit) : IDisposable =
        if not label.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.LabelLinkCallback(fun _label url _user_data ->
                    Runtime.protect "label link" (fun () -> handler (Runtime.text url)))
            let token = callback :> obj
            EventTokens.rebind label "link" token
            Raven.Raw.Rlabel_set_link_callback(label.Value, callback, 0n)
            let subscription = Subscription.CreateForHandle(label.Packed, token, fun () ->
                if EventTokens.unbind label "link" token then
                    if label.IsCurrent then
                        Raven.Raw.Rlabel_set_link_callback(label.Value, null, 0n))
            EventTokens.attach label "link" token subscription
            subscription :> IDisposable

module Expander =

    /// Called when the expander unfolds or folds.
    let onChanged (expander: Raven.Types.Widget) (handler: bool -> unit) : IDisposable =
        if not expander.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.ExpanderChangedCallback(fun _expander expanded _user_data ->
                    Runtime.protect "expander changed" (fun () -> handler ((expanded <> 0))))
            let token = callback :> obj
            EventTokens.rebind expander "changed" token
            Raven.Raw.Rexpander_set_changed_callback(expander.Value, callback, 0n)
            let subscription = Subscription.CreateForHandle(expander.Packed, token, fun () ->
                if EventTokens.unbind expander "changed" token then
                    if expander.IsCurrent then
                        Raven.Raw.Rexpander_set_changed_callback(expander.Value, null, 0n))
            EventTokens.attach expander "changed" token subscription
            subscription :> IDisposable

module Image =

    /// Called when the animation stops after its last play.
    let onFinished (image: Raven.Types.Widget) (handler: unit -> unit) : IDisposable =
        if not image.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.ImageFinishedCallback(fun _image _user_data ->
                    Runtime.protect "image finished" (fun () -> handler ()))
            let token = callback :> obj
            EventTokens.rebind image "finished" token
            Raven.Raw.Rimage_set_finished_callback(image.Value, callback, 0n)
            let subscription = Subscription.CreateForHandle(image.Packed, token, fun () ->
                if EventTokens.unbind image "finished" token then
                    if image.IsCurrent then
                        Raven.Raw.Rimage_set_finished_callback(image.Value, null, 0n))
            EventTokens.attach image "finished" token subscription
            subscription :> IDisposable

module Toast =

    /// Called by the button of a message, which then hides.
    let onAction (toast: Raven.Types.Widget) (handler: unit -> unit) : IDisposable =
        if not toast.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.ToastCallback(fun _toast _user_data ->
                    Runtime.protect "toast action" (fun () -> handler ()))
            let token = callback :> obj
            EventTokens.rebind toast "action" token
            Raven.Raw.Rtoast_set_action_callback(toast.Value, callback, 0n)
            let subscription = Subscription.CreateForHandle(toast.Packed, token, fun () ->
                if EventTokens.unbind toast "action" token then
                    if toast.IsCurrent then
                        Raven.Raw.Rtoast_set_action_callback(toast.Value, null, 0n))
            EventTokens.attach toast "action" token subscription
            subscription :> IDisposable

module ListView =

    /// Called when the selected row changes.
    let onSelectionChanged (listView: Raven.Types.Widget) (handler: int -> unit) : IDisposable =
        if not listView.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.ListEventCallback(fun _list_view index _user_data ->
                    Runtime.protect "listview selectionChanged" (fun () -> handler (index)))
            let token = callback :> obj
            EventTokens.rebind listView "selectionChanged" token
            Raven.Raw.Rlist_view_set_selection_changed_callback(listView.Value, callback, 0n)
            let subscription = Subscription.CreateForHandle(listView.Packed, token, fun () ->
                if EventTokens.unbind listView "selectionChanged" token then
                    if listView.IsCurrent then
                        Raven.Raw.Rlist_view_set_selection_changed_callback(listView.Value, null, 0n))
            EventTokens.attach listView "selectionChanged" token subscription
            subscription :> IDisposable

    /// Called when the user activates a row.
    let onActivated (listView: Raven.Types.Widget) (handler: int -> unit) : IDisposable =
        if not listView.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.ListEventCallback(fun _list_view index _user_data ->
                    Runtime.protect "listview activated" (fun () -> handler (index)))
            let token = callback :> obj
            EventTokens.rebind listView "activated" token
            Raven.Raw.Rlist_view_set_activated_callback(listView.Value, callback, 0n)
            let subscription = Subscription.CreateForHandle(listView.Packed, token, fun () ->
                if EventTokens.unbind listView "activated" token then
                    if listView.IsCurrent then
                        Raven.Raw.Rlist_view_set_activated_callback(listView.Value, null, 0n))
            EventTokens.attach listView "activated" token subscription
            subscription :> IDisposable

    /// Called for each row the list draws to choose the color of its text; ValueSome sets it and ValueNone keeps the theme's.
    let onItemColor (listView: Raven.Types.Widget) (handler: int -> Raven.Types.Color voption) : IDisposable =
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
            EventTokens.rebind listView "itemColor" token
            Raven.Raw.Rlist_view_set_item_color_callback(listView.Value, callback, 0n)
            let subscription = Subscription.CreateForHandle(listView.Packed, token, fun () ->
                if EventTokens.unbind listView "itemColor" token then
                    if listView.IsCurrent then
                        Raven.Raw.Rlist_view_set_item_color_callback(listView.Value, null, 0n))
            EventTokens.attach listView "itemColor" token subscription
            subscription :> IDisposable

module TreeView =

    /// Called when the selected item changes.
    let onSelectionChanged (treeView: Raven.Types.Widget) (handler: Raven.Types.Widget -> unit) : IDisposable =
        if not treeView.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.TreeEventCallback(fun _tree_view item _user_data ->
                    Runtime.protect "treeview selectionChanged" (fun () -> handler (Raven.Types.Widget.FromRaw item)))
            let token = callback :> obj
            EventTokens.rebind treeView "selectionChanged" token
            Raven.Raw.Rtree_view_set_selection_changed_callback(treeView.Value, callback, 0n)
            let subscription = Subscription.CreateForHandle(treeView.Packed, token, fun () ->
                if EventTokens.unbind treeView "selectionChanged" token then
                    if treeView.IsCurrent then
                        Raven.Raw.Rtree_view_set_selection_changed_callback(treeView.Value, null, 0n))
            EventTokens.attach treeView "selectionChanged" token subscription
            subscription :> IDisposable

    /// Called when the user asks for the context menu of an item.
    let onContext (treeView: Raven.Types.Widget) (handler: Raven.Types.Widget -> float32 -> float32 -> unit) : IDisposable =
        if not treeView.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.TreeContextCallback(fun _tree_view item x y _user_data ->
                    Runtime.protect "treeview context" (fun () -> handler (Raven.Types.Widget.FromRaw item) (x) (y)))
            let token = callback :> obj
            EventTokens.rebind treeView "context" token
            Raven.Raw.Rtree_view_set_context_callback(treeView.Value, callback, 0n)
            let subscription = Subscription.CreateForHandle(treeView.Packed, token, fun () ->
                if EventTokens.unbind treeView "context" token then
                    if treeView.IsCurrent then
                        Raven.Raw.Rtree_view_set_context_callback(treeView.Value, null, 0n))
            EventTokens.attach treeView "context" token subscription
            subscription :> IDisposable

    /// Called on double click or Enter; this also fires the action of the widget.
    let onActivated (treeView: Raven.Types.Widget) (handler: Raven.Types.Widget -> unit) : IDisposable =
        if not treeView.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.TreeEventCallback(fun _tree_view item _user_data ->
                    Runtime.protect "treeview activated" (fun () -> handler (Raven.Types.Widget.FromRaw item)))
            let token = callback :> obj
            EventTokens.rebind treeView "activated" token
            Raven.Raw.Rtree_view_set_activated_callback(treeView.Value, callback, 0n)
            let subscription = Subscription.CreateForHandle(treeView.Packed, token, fun () ->
                if EventTokens.unbind treeView "activated" token then
                    if treeView.IsCurrent then
                        Raven.Raw.Rtree_view_set_activated_callback(treeView.Value, null, 0n))
            EventTokens.attach treeView "activated" token subscription
            subscription :> IDisposable

module Table =

    /// Called when the selected row changes.
    let onSelectionChanged (table: Raven.Types.Widget) (handler: int -> unit) : IDisposable =
        if not table.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.TableEventCallback(fun _table row _user_data ->
                    Runtime.protect "table selectionChanged" (fun () -> handler (row)))
            let token = callback :> obj
            EventTokens.rebind table "selectionChanged" token
            Raven.Raw.Rtable_set_selection_changed_callback(table.Value, callback, 0n)
            let subscription = Subscription.CreateForHandle(table.Packed, token, fun () ->
                if EventTokens.unbind table "selectionChanged" token then
                    if table.IsCurrent then
                        Raven.Raw.Rtable_set_selection_changed_callback(table.Value, null, 0n))
            EventTokens.attach table "selectionChanged" token subscription
            subscription :> IDisposable

    /// Called when the user sorts a column.
    let onSort (table: Raven.Types.Widget) (handler: int -> bool -> unit) : IDisposable =
        if not table.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.TableSortCallback(fun _table column descending _user_data ->
                    Runtime.protect "table sort" (fun () -> handler (column) ((descending <> 0))))
            let token = callback :> obj
            EventTokens.rebind table "sort" token
            Raven.Raw.Rtable_set_sort_callback(table.Value, callback, 0n)
            let subscription = Subscription.CreateForHandle(table.Packed, token, fun () ->
                if EventTokens.unbind table "sort" token then
                    if table.IsCurrent then
                        Raven.Raw.Rtable_set_sort_callback(table.Value, null, 0n))
            EventTokens.attach table "sort" token subscription
            subscription :> IDisposable

    /// Called when an edit of a cell ends; returns whether the value is accepted.
    let onCellEdited (table: Raven.Types.Widget) (handler: int -> int -> string -> bool) : IDisposable =
        if not table.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.TableCellEditedCallback(fun _table row column text _user_data ->
                    Runtime.protectRet 0 "table cellEdited" (fun () -> if handler (row) (column) (Runtime.text text) then 1 else 0))
            let token = callback :> obj
            EventTokens.rebind table "cellEdited" token
            Raven.Raw.Rtable_set_cell_edited_callback(table.Value, callback, 0n)
            let subscription = Subscription.CreateForHandle(table.Packed, token, fun () ->
                if EventTokens.unbind table "cellEdited" token then
                    if table.IsCurrent then
                        Raven.Raw.Rtable_set_cell_edited_callback(table.Value, null, 0n))
            EventTokens.attach table "cellEdited" token subscription
            subscription :> IDisposable

    /// Called for each cell the table draws to choose the color of its text; ValueSome sets it and ValueNone keeps the theme's.
    let onCellColor (table: Raven.Types.Widget) (handler: int -> int -> Raven.Types.Color voption) : IDisposable =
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
            EventTokens.rebind table "cellColor" token
            Raven.Raw.Rtable_set_cell_color_callback(table.Value, callback, 0n)
            let subscription = Subscription.CreateForHandle(table.Packed, token, fun () ->
                if EventTokens.unbind table "cellColor" token then
                    if table.IsCurrent then
                        Raven.Raw.Rtable_set_cell_color_callback(table.Value, null, 0n))
            EventTokens.attach table "cellColor" token subscription
            subscription :> IDisposable

    /// Called on double click or Enter; this also fires the action of the widget.
    let onActivated (table: Raven.Types.Widget) (handler: int -> unit) : IDisposable =
        if not table.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.TableEventCallback(fun _table row _user_data ->
                    Runtime.protect "table activated" (fun () -> handler (row)))
            let token = callback :> obj
            EventTokens.rebind table "activated" token
            Raven.Raw.Rtable_set_activated_callback(table.Value, callback, 0n)
            let subscription = Subscription.CreateForHandle(table.Packed, token, fun () ->
                if EventTokens.unbind table "activated" token then
                    if table.IsCurrent then
                        Raven.Raw.Rtable_set_activated_callback(table.Value, null, 0n))
            EventTokens.attach table "activated" token subscription
            subscription :> IDisposable

module MenuItem =

    /// Called when the item is chosen.
    let onClicked (item: Raven.Types.Widget) (handler: unit -> unit) : IDisposable =
        if not item.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.MenuItemClickedCallback(fun _item _user_data ->
                    Runtime.protect "menuitem clicked" (fun () -> handler ()))
            let token = callback :> obj
            EventTokens.rebind item "clicked" token
            Raven.Raw.Rmenu_item_set_clicked_callback(item.Value, callback, 0n)
            let subscription = Subscription.CreateForHandle(item.Packed, token, fun () ->
                if EventTokens.unbind item "clicked" token then
                    if item.IsCurrent then
                        Raven.Raw.Rmenu_item_set_clicked_callback(item.Value, null, 0n))
            EventTokens.attach item "clicked" token subscription
            subscription :> IDisposable

module TileView =

    /// Called when the selected tile changes.
    let onSelectionChanged (tileView: Raven.Types.Widget) (handler: int -> unit) : IDisposable =
        if not tileView.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.TileEventCallback(fun _tile_view index _user_data ->
                    Runtime.protect "tileview selectionChanged" (fun () -> handler (index)))
            let token = callback :> obj
            EventTokens.rebind tileView "selectionChanged" token
            Raven.Raw.Rtile_view_set_selection_changed_callback(tileView.Value, callback, 0n)
            let subscription = Subscription.CreateForHandle(tileView.Packed, token, fun () ->
                if EventTokens.unbind tileView "selectionChanged" token then
                    if tileView.IsCurrent then
                        Raven.Raw.Rtile_view_set_selection_changed_callback(tileView.Value, null, 0n))
            EventTokens.attach tileView "selectionChanged" token subscription
            subscription :> IDisposable

    /// Called on double click or Enter; this also fires the action of the widget.
    let onActivated (tileView: Raven.Types.Widget) (handler: int -> unit) : IDisposable =
        if not tileView.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.TileEventCallback(fun _tile_view index _user_data ->
                    Runtime.protect "tileview activated" (fun () -> handler (index)))
            let token = callback :> obj
            EventTokens.rebind tileView "activated" token
            Raven.Raw.Rtile_view_set_activated_callback(tileView.Value, callback, 0n)
            let subscription = Subscription.CreateForHandle(tileView.Packed, token, fun () ->
                if EventTokens.unbind tileView "activated" token then
                    if tileView.IsCurrent then
                        Raven.Raw.Rtile_view_set_activated_callback(tileView.Value, null, 0n))
            EventTokens.attach tileView "activated" token subscription
            subscription :> IDisposable

    /// Called when the user asks for the context menu of a tile.
    let onContext (tileView: Raven.Types.Widget) (handler: int -> float32 -> float32 -> unit) : IDisposable =
        if not tileView.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.TileContextCallback(fun _tile_view index x y _user_data ->
                    Runtime.protect "tileview context" (fun () -> handler (index) (x) (y)))
            let token = callback :> obj
            EventTokens.rebind tileView "context" token
            Raven.Raw.Rtile_view_set_context_callback(tileView.Value, callback, 0n)
            let subscription = Subscription.CreateForHandle(tileView.Packed, token, fun () ->
                if EventTokens.unbind tileView "context" token then
                    if tileView.IsCurrent then
                        Raven.Raw.Rtile_view_set_context_callback(tileView.Value, null, 0n))
            EventTokens.attach tileView "context" token subscription
            subscription :> IDisposable

    /// Called when the user starts dragging the selected tiles out of the window.
    let onDragOut (tileView: Raven.Types.Widget) (handler: int -> unit) : IDisposable =
        if not tileView.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.TileEventCallback(fun _tile_view index _user_data ->
                    Runtime.protect "tileview dragOut" (fun () -> handler (index)))
            let token = callback :> obj
            EventTokens.rebind tileView "dragOut" token
            Raven.Raw.Rtile_view_set_drag_out_callback(tileView.Value, callback, 0n)
            let subscription = Subscription.CreateForHandle(tileView.Packed, token, fun () ->
                if EventTokens.unbind tileView "dragOut" token then
                    if tileView.IsCurrent then
                        Raven.Raw.Rtile_view_set_drag_out_callback(tileView.Value, null, 0n))
            EventTokens.attach tileView "dragOut" token subscription
            subscription :> IDisposable

    /// Called when the user folds or unfolds a section; the index is the section.
    let onSectionToggled (tileView: Raven.Types.Widget) (handler: int -> unit) : IDisposable =
        if not tileView.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.TileEventCallback(fun _tile_view index _user_data ->
                    Runtime.protect "tileview sectionToggled" (fun () -> handler (index)))
            let token = callback :> obj
            EventTokens.rebind tileView "sectionToggled" token
            Raven.Raw.Rtile_view_set_section_toggled_callback(tileView.Value, callback, 0n)
            let subscription = Subscription.CreateForHandle(tileView.Packed, token, fun () ->
                if EventTokens.unbind tileView "sectionToggled" token then
                    if tileView.IsCurrent then
                        Raven.Raw.Rtile_view_set_section_toggled_callback(tileView.Value, null, 0n))
            EventTokens.attach tileView "sectionToggled" token subscription
            subscription :> IDisposable

    /// Called to give the data of a drag of the selected tiles instead of their indices; the returned text is copied by Raven.
    let onDragData (tileView: Raven.Types.Widget) (handler: unit -> string option) : IDisposable =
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
            EventTokens.rebind tileView "dragData" token
            Raven.Raw.Rtile_view_set_drag_data_callback(tileView.Value, callback, 0n)
            let subscription = Subscription.CreateForHandle(tileView.Packed, token, fun () ->
                if EventTokens.unbind tileView "dragData" token then
                    if tileView.IsCurrent then
                        Raven.Raw.Rtile_view_set_drag_data_callback(tileView.Value, null, 0n)
                if buffer <> 0n then
                    Marshal.FreeCoTaskMem buffer
                    buffer <- 0n)
            EventTokens.attach tileView "dragData" token subscription
            subscription :> IDisposable

module PlotView =

    /// Called when the visible range of the plot changes.
    let onViewChanged (plotView: Raven.Types.Widget) (handler: unit -> unit) : IDisposable =
        if not plotView.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.PlotViewCallback(fun _plot _user_data ->
                    Runtime.protect "plotview viewChanged" (fun () -> handler ()))
            let token = callback :> obj
            EventTokens.rebind plotView "viewChanged" token
            Raven.Raw.Rplot_set_view_changed_callback(plotView.Value, callback, 0n)
            let subscription = Subscription.CreateForHandle(plotView.Packed, token, fun () ->
                if EventTokens.unbind plotView "viewChanged" token then
                    if plotView.IsCurrent then
                        Raven.Raw.Rplot_set_view_changed_callback(plotView.Value, null, 0n))
            EventTokens.attach plotView "viewChanged" token subscription
            subscription :> IDisposable

    /// Called when the user drags a line of the plot.
    let onDragLine (plotView: Raven.Types.Widget) (handler: int -> float -> unit) : IDisposable =
        if not plotView.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.PlotDragLineCallback(fun _plot line value _user_data ->
                    Runtime.protect "plotview dragLine" (fun () -> handler (line) (value)))
            let token = callback :> obj
            EventTokens.rebind plotView "dragLine" token
            Raven.Raw.Rplot_set_drag_line_callback(plotView.Value, callback, 0n)
            let subscription = Subscription.CreateForHandle(plotView.Packed, token, fun () ->
                if EventTokens.unbind plotView "dragLine" token then
                    if plotView.IsCurrent then
                        Raven.Raw.Rplot_set_drag_line_callback(plotView.Value, null, 0n))
            EventTokens.attach plotView "dragLine" token subscription
            subscription :> IDisposable

    /// Called when the user shows or hides a series in the legend.
    let onSeriesToggled (plotView: Raven.Types.Widget) (handler: int -> bool -> unit) : IDisposable =
        if not plotView.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.PlotSeriesCallback(fun _plot series visible _user_data ->
                    Runtime.protect "plotview seriesToggled" (fun () -> handler (series) ((visible <> 0))))
            let token = callback :> obj
            EventTokens.rebind plotView "seriesToggled" token
            Raven.Raw.Rplot_set_series_toggled_callback(plotView.Value, callback, 0n)
            let subscription = Subscription.CreateForHandle(plotView.Packed, token, fun () ->
                if EventTokens.unbind plotView "seriesToggled" token then
                    if plotView.IsCurrent then
                        Raven.Raw.Rplot_set_series_toggled_callback(plotView.Value, null, 0n))
            EventTokens.attach plotView "seriesToggled" token subscription
            subscription :> IDisposable

module Chart =

    /// Called when the user clicks a slice.
    let onSliceClicked (chart: Raven.Types.Widget) (handler: int -> bool -> unit) : IDisposable =
        if not chart.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.ChartSliceCallback(fun _chart slice selected _user_data ->
                    Runtime.protect "chart sliceClicked" (fun () -> handler (slice) ((selected <> 0))))
            let token = callback :> obj
            EventTokens.rebind chart "sliceClicked" token
            Raven.Raw.Rchart_set_slice_clicked_callback(chart.Value, callback, 0n)
            let subscription = Subscription.CreateForHandle(chart.Packed, token, fun () ->
                if EventTokens.unbind chart "sliceClicked" token then
                    if chart.IsCurrent then
                        Raven.Raw.Rchart_set_slice_clicked_callback(chart.Value, null, 0n))
            EventTokens.attach chart "sliceClicked" token subscription
            subscription :> IDisposable

    /// Called when the user clicks a cell of a heatmap.
    let onCellClicked (chart: Raven.Types.Widget) (handler: int -> int -> float32 -> unit) : IDisposable =
        if not chart.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.ChartCellCallback(fun _chart row column value _user_data ->
                    Runtime.protect "chart cellClicked" (fun () -> handler (row) (column) (value)))
            let token = callback :> obj
            EventTokens.rebind chart "cellClicked" token
            Raven.Raw.Rchart_set_cell_clicked_callback(chart.Value, callback, 0n)
            let subscription = Subscription.CreateForHandle(chart.Packed, token, fun () ->
                if EventTokens.unbind chart "cellClicked" token then
                    if chart.IsCurrent then
                        Raven.Raw.Rchart_set_cell_clicked_callback(chart.Value, null, 0n))
            EventTokens.attach chart "cellClicked" token subscription
            subscription :> IDisposable

module PdfView =

    /// Called when the shown page changes.
    let onPageChanged (pdfView: Raven.Types.Widget) (handler: int -> unit) : IDisposable =
        if not pdfView.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.PdfPageChangedCallback(fun _view page _user_data ->
                    Runtime.protect "pdfview pageChanged" (fun () -> handler (page)))
            let token = callback :> obj
            EventTokens.rebind pdfView "pageChanged" token
            Raven.Raw.Rpdf_view_set_page_changed_callback(pdfView.Value, callback, 0n)
            let subscription = Subscription.CreateForHandle(pdfView.Packed, token, fun () ->
                if EventTokens.unbind pdfView "pageChanged" token then
                    if pdfView.IsCurrent then
                        Raven.Raw.Rpdf_view_set_page_changed_callback(pdfView.Value, null, 0n))
            EventTokens.attach pdfView "pageChanged" token subscription
            subscription :> IDisposable

module Carousel =

    /// Called when the shown page changes.
    let onPageChanged (carousel: Raven.Types.Widget) (handler: int -> unit) : IDisposable =
        if not carousel.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.CarouselPageChangedCallback(fun _carousel page _user_data ->
                    Runtime.protect "carousel pageChanged" (fun () -> handler (page)))
            let token = callback :> obj
            EventTokens.rebind carousel "pageChanged" token
            Raven.Raw.Rcarousel_set_page_changed_callback(carousel.Value, callback, 0n)
            let subscription = Subscription.CreateForHandle(carousel.Packed, token, fun () ->
                if EventTokens.unbind carousel "pageChanged" token then
                    if carousel.IsCurrent then
                        Raven.Raw.Rcarousel_set_page_changed_callback(carousel.Value, null, 0n))
            EventTokens.attach carousel "pageChanged" token subscription
            subscription :> IDisposable

module MapView =

    /// Called when the user clicks a marker.
    let onMarkerClicked (mapView: Raven.Types.Widget) (handler: int -> unit) : IDisposable =
        if not mapView.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.MapMarkerCallback(fun _map marker _user_data ->
                    Runtime.protect "mapview markerClicked" (fun () -> handler (marker)))
            let token = callback :> obj
            EventTokens.rebind mapView "markerClicked" token
            Raven.Raw.Rmap_view_set_marker_clicked_callback(mapView.Value, callback, 0n)
            let subscription = Subscription.CreateForHandle(mapView.Packed, token, fun () ->
                if EventTokens.unbind mapView "markerClicked" token then
                    if mapView.IsCurrent then
                        Raven.Raw.Rmap_view_set_marker_clicked_callback(mapView.Value, null, 0n))
            EventTokens.attach mapView "markerClicked" token subscription
            subscription :> IDisposable

    /// Called for a tile the view needs, with its zoom, x and y.
    let onTile (mapView: Raven.Types.Widget) (handler: int -> int -> int -> unit) : IDisposable =
        if not mapView.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.MapTileCallback(fun _map z x y _user_data ->
                    Runtime.protect "mapview tile" (fun () -> handler (z) (x) (y)))
            let token = callback :> obj
            EventTokens.rebind mapView "tile" token
            Raven.Raw.Rmap_view_set_tile_callback(mapView.Value, callback, 0n)
            let subscription = Subscription.CreateForHandle(mapView.Packed, token, fun () ->
                if EventTokens.unbind mapView "tile" token then
                    if mapView.IsCurrent then
                        Raven.Raw.Rmap_view_set_tile_callback(mapView.Value, null, 0n))
            EventTokens.attach mapView "tile" token subscription
            subscription :> IDisposable

    /// Called when a tile asked for and not answered yet is no longer wanted.
    let onTileCancel (mapView: Raven.Types.Widget) (handler: int -> int -> int -> unit) : IDisposable =
        if not mapView.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.MapTileCallback(fun _map z x y _user_data ->
                    Runtime.protect "mapview tileCancel" (fun () -> handler (z) (x) (y)))
            let token = callback :> obj
            EventTokens.rebind mapView "tileCancel" token
            Raven.Raw.Rmap_view_set_tile_cancel_callback(mapView.Value, callback, 0n)
            let subscription = Subscription.CreateForHandle(mapView.Packed, token, fun () ->
                if EventTokens.unbind mapView "tileCancel" token then
                    if mapView.IsCurrent then
                        Raven.Raw.Rmap_view_set_tile_cancel_callback(mapView.Value, null, 0n))
            EventTokens.attach mapView "tileCancel" token subscription
            subscription :> IDisposable

    /// Called when the user moves the map, with the latitude, longitude and zoom shown.
    let onViewChanged (mapView: Raven.Types.Widget) (handler: float -> float -> float -> unit) : IDisposable =
        if not mapView.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.MapViewCallback(fun _map latitude longitude zoom _user_data ->
                    Runtime.protect "mapview viewChanged" (fun () -> handler (latitude) (longitude) (zoom)))
            let token = callback :> obj
            EventTokens.rebind mapView "viewChanged" token
            Raven.Raw.Rmap_view_set_view_changed_callback(mapView.Value, callback, 0n)
            let subscription = Subscription.CreateForHandle(mapView.Packed, token, fun () ->
                if EventTokens.unbind mapView "viewChanged" token then
                    if mapView.IsCurrent then
                        Raven.Raw.Rmap_view_set_view_changed_callback(mapView.Value, null, 0n))
            EventTokens.attach mapView "viewChanged" token subscription
            subscription :> IDisposable

module SystemWebView =

    /// Called with a message posted by the page.
    let onMessage (webView: Raven.Types.Widget) (handler: string -> unit) : IDisposable =
        if not webView.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.SystemWebViewMessageCallback(fun _view message _user_data ->
                    Runtime.protect "systemwebview message" (fun () -> handler (Runtime.text message)))
            let token = callback :> obj
            EventTokens.rebind webView "message" token
            Raven.Raw.Rsystem_web_view_set_message_callback(webView.Value, callback, 0n)
            let subscription = Subscription.CreateForHandle(webView.Packed, token, fun () ->
                if EventTokens.unbind webView "message" token then
                    if webView.IsCurrent then
                        Raven.Raw.Rsystem_web_view_set_message_callback(webView.Value, null, 0n))
            EventTokens.attach webView "message" token subscription
            subscription :> IDisposable

    /// Called when the state of the page changes.
    let onEvent (webView: Raven.Types.Widget) (handler: Raven.Types.SystemWebViewEvent -> unit) : IDisposable =
        if not webView.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.SystemWebViewEventCallback(fun _view event _user_data ->
                    Runtime.protect "systemwebview event" (fun () -> handler (enum<Raven.Types.SystemWebViewEvent> (int event))))
            let token = callback :> obj
            EventTokens.rebind webView "event" token
            Raven.Raw.Rsystem_web_view_set_event_callback(webView.Value, callback, 0n)
            let subscription = Subscription.CreateForHandle(webView.Packed, token, fun () ->
                if EventTokens.unbind webView "event" token then
                    if webView.IsCurrent then
                        Raven.Raw.Rsystem_web_view_set_event_callback(webView.Value, null, 0n))
            EventTokens.attach webView "event" token subscription
            subscription :> IDisposable

module Timeline =

    /// Called when the playhead moves.
    let onTime (timeline: Raven.Types.Widget) (handler: float -> unit) : IDisposable =
        if not timeline.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.TimelineTimeCallback(fun _timeline seconds _user_data ->
                    Runtime.protect "timeline time" (fun () -> handler (seconds)))
            let token = callback :> obj
            EventTokens.rebind timeline "time" token
            Raven.Raw.Rtimeline_set_time_callback(timeline.Value, callback, 0n)
            let subscription = Subscription.CreateForHandle(timeline.Packed, token, fun () ->
                if EventTokens.unbind timeline "time" token then
                    if timeline.IsCurrent then
                        Raven.Raw.Rtimeline_set_time_callback(timeline.Value, null, 0n))
            EventTokens.attach timeline "time" token subscription
            subscription :> IDisposable

    /// Called when an item is double-clicked.
    let onActivated (timeline: Raven.Types.Widget) (handler: int -> unit) : IDisposable =
        if not timeline.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.TimelineItemCallback(fun _timeline item _user_data ->
                    Runtime.protect "timeline activated" (fun () -> handler (item)))
            let token = callback :> obj
            EventTokens.rebind timeline "activated" token
            Raven.Raw.Rtimeline_set_activated_callback(timeline.Value, callback, 0n)
            let subscription = Subscription.CreateForHandle(timeline.Packed, token, fun () ->
                if EventTokens.unbind timeline "activated" token then
                    if timeline.IsCurrent then
                        Raven.Raw.Rtimeline_set_activated_callback(timeline.Value, null, 0n))
            EventTokens.attach timeline "activated" token subscription
            subscription :> IDisposable

    /// Called for each item the user moved, stretched or retimed, as it happens.
    let onChanged (timeline: Raven.Types.Widget) (handler: int -> unit) : IDisposable =
        if not timeline.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.TimelineItemCallback(fun _timeline item _user_data ->
                    Runtime.protect "timeline changed" (fun () -> handler (item)))
            let token = callback :> obj
            EventTokens.rebind timeline "changed" token
            Raven.Raw.Rtimeline_set_changed_callback(timeline.Value, callback, 0n)
            let subscription = Subscription.CreateForHandle(timeline.Packed, token, fun () ->
                if EventTokens.unbind timeline "changed" token then
                    if timeline.IsCurrent then
                        Raven.Raw.Rtimeline_set_changed_callback(timeline.Value, null, 0n))
            EventTokens.attach timeline "changed" token subscription
            subscription :> IDisposable

    /// Called when the user deletes an item, before it is removed.
    let onRemoved (timeline: Raven.Types.Widget) (handler: int -> unit) : IDisposable =
        if not timeline.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.TimelineItemCallback(fun _timeline item _user_data ->
                    Runtime.protect "timeline removed" (fun () -> handler (item)))
            let token = callback :> obj
            EventTokens.rebind timeline "removed" token
            Raven.Raw.Rtimeline_set_removed_callback(timeline.Value, callback, 0n)
            let subscription = Subscription.CreateForHandle(timeline.Packed, token, fun () ->
                if EventTokens.unbind timeline "removed" token then
                    if timeline.IsCurrent then
                        Raven.Raw.Rtimeline_set_removed_callback(timeline.Value, null, 0n))
            EventTokens.attach timeline "removed" token subscription
            subscription :> IDisposable

    /// Called when the selection changed; the index is the item just clicked, or 0.
    let onSelectionChanged (timeline: Raven.Types.Widget) (handler: int -> unit) : IDisposable =
        if not timeline.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.TimelineItemCallback(fun _timeline item _user_data ->
                    Runtime.protect "timeline selectionChanged" (fun () -> handler (item)))
            let token = callback :> obj
            EventTokens.rebind timeline "selectionChanged" token
            Raven.Raw.Rtimeline_set_selection_callback(timeline.Value, callback, 0n)
            let subscription = Subscription.CreateForHandle(timeline.Packed, token, fun () ->
                if EventTokens.unbind timeline "selectionChanged" token then
                    if timeline.IsCurrent then
                        Raven.Raw.Rtimeline_set_selection_callback(timeline.Value, null, 0n))
            EventTokens.attach timeline "selectionChanged" token subscription
            subscription :> IDisposable

module BlockEditor =

    /// Called when the selected block changes.
    let onChanged (blockEditor: Raven.Types.Widget) (handler: int -> unit) : IDisposable =
        if not blockEditor.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.BlockEditorCallback(fun _editor block _user_data ->
                    Runtime.protect "blockeditor changed" (fun () -> handler (block)))
            let token = callback :> obj
            EventTokens.rebind blockEditor "changed" token
            Raven.Raw.Rblock_editor_set_changed_callback(blockEditor.Value, callback, 0n)
            let subscription = Subscription.CreateForHandle(blockEditor.Packed, token, fun () ->
                if EventTokens.unbind blockEditor "changed" token then
                    if blockEditor.IsCurrent then
                        Raven.Raw.Rblock_editor_set_changed_callback(blockEditor.Value, null, 0n))
            EventTokens.attach blockEditor "changed" token subscription
            subscription :> IDisposable

    /// Called when the user clicks a block.
    let onClicked (blockEditor: Raven.Types.Widget) (handler: int -> unit) : IDisposable =
        if not blockEditor.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.BlockEditorCallback(fun _editor block _user_data ->
                    Runtime.protect "blockeditor clicked" (fun () -> handler (block)))
            let token = callback :> obj
            EventTokens.rebind blockEditor "clicked" token
            Raven.Raw.Rblock_editor_set_clicked_callback(blockEditor.Value, callback, 0n)
            let subscription = Subscription.CreateForHandle(blockEditor.Packed, token, fun () ->
                if EventTokens.unbind blockEditor "clicked" token then
                    if blockEditor.IsCurrent then
                        Raven.Raw.Rblock_editor_set_clicked_callback(blockEditor.Value, null, 0n))
            EventTokens.attach blockEditor "clicked" token subscription
            subscription :> IDisposable

    /// Called when the user asks for the context menu of a block.
    let onContext (blockEditor: Raven.Types.Widget) (handler: int -> float32 -> float32 -> unit) : IDisposable =
        if not blockEditor.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.BlockEditorContextCallback(fun _editor block x y _user_data ->
                    Runtime.protect "blockeditor context" (fun () -> handler (block) (x) (y)))
            let token = callback :> obj
            EventTokens.rebind blockEditor "context" token
            Raven.Raw.Rblock_editor_set_context_callback(blockEditor.Value, callback, 0n)
            let subscription = Subscription.CreateForHandle(blockEditor.Packed, token, fun () ->
                if EventTokens.unbind blockEditor "context" token then
                    if blockEditor.IsCurrent then
                        Raven.Raw.Rblock_editor_set_context_callback(blockEditor.Value, null, 0n))
            EventTokens.attach blockEditor "context" token subscription
            subscription :> IDisposable

module DiffView =

    /// Called when the user clicks a line.
    let onLineClicked (diffView: Raven.Types.Widget) (handler: Raven.Types.DiffSide -> int -> bool -> unit) : IDisposable =
        if not diffView.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.DiffViewLineCallback(fun _diff_view side line in_gutter _user_data ->
                    Runtime.protect "diffview lineClicked" (fun () -> handler (enum<Raven.Types.DiffSide> (int side)) (line) ((in_gutter <> 0))))
            let token = callback :> obj
            EventTokens.rebind diffView "lineClicked" token
            Raven.Raw.Rdiff_view_set_line_clicked_callback(diffView.Value, callback, 0n)
            let subscription = Subscription.CreateForHandle(diffView.Packed, token, fun () ->
                if EventTokens.unbind diffView "lineClicked" token then
                    if diffView.IsCurrent then
                        Raven.Raw.Rdiff_view_set_line_clicked_callback(diffView.Value, null, 0n))
            EventTokens.attach diffView "lineClicked" token subscription
            subscription :> IDisposable

module NodeGraph =

    /// Called when the user moves a node.
    let onMoved (nodeGraph: Raven.Types.Widget) (handler: int -> unit) : IDisposable =
        if not nodeGraph.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.NodeGraphItemCallback(fun _graph item _user_data ->
                    Runtime.protect "nodegraph moved" (fun () -> handler (item)))
            let token = callback :> obj
            EventTokens.rebind nodeGraph "moved" token
            Raven.Raw.Rnode_graph_set_moved_callback(nodeGraph.Value, callback, 0n)
            let subscription = Subscription.CreateForHandle(nodeGraph.Packed, token, fun () ->
                if EventTokens.unbind nodeGraph "moved" token then
                    if nodeGraph.IsCurrent then
                        Raven.Raw.Rnode_graph_set_moved_callback(nodeGraph.Value, null, 0n))
            EventTokens.attach nodeGraph "moved" token subscription
            subscription :> IDisposable

    /// Called when the user double-clicks a node.
    let onActivated (nodeGraph: Raven.Types.Widget) (handler: int -> unit) : IDisposable =
        if not nodeGraph.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.NodeGraphItemCallback(fun _graph item _user_data ->
                    Runtime.protect "nodegraph activated" (fun () -> handler (item)))
            let token = callback :> obj
            EventTokens.rebind nodeGraph "activated" token
            Raven.Raw.Rnode_graph_set_activated_callback(nodeGraph.Value, callback, 0n)
            let subscription = Subscription.CreateForHandle(nodeGraph.Packed, token, fun () ->
                if EventTokens.unbind nodeGraph "activated" token then
                    if nodeGraph.IsCurrent then
                        Raven.Raw.Rnode_graph_set_activated_callback(nodeGraph.Value, null, 0n))
            EventTokens.attach nodeGraph "activated" token subscription
            subscription :> IDisposable

    /// Called when the user double-clicks the empty canvas.
    let onCanvasActivated (nodeGraph: Raven.Types.Widget) (handler: int -> float32 -> float32 -> unit) : IDisposable =
        if not nodeGraph.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.NodeGraphPointCallback(fun _graph item x y _user_data ->
                    Runtime.protect "nodegraph canvasActivated" (fun () -> handler (item) (x) (y)))
            let token = callback :> obj
            EventTokens.rebind nodeGraph "canvasActivated" token
            Raven.Raw.Rnode_graph_set_canvas_activated_callback(nodeGraph.Value, callback, 0n)
            let subscription = Subscription.CreateForHandle(nodeGraph.Packed, token, fun () ->
                if EventTokens.unbind nodeGraph "canvasActivated" token then
                    if nodeGraph.IsCurrent then
                        Raven.Raw.Rnode_graph_set_canvas_activated_callback(nodeGraph.Value, null, 0n))
            EventTokens.attach nodeGraph "canvasActivated" token subscription
            subscription :> IDisposable

    /// Called before the user links an output pin to an input pin; return true to accept.
    let onConnect (nodeGraph: Raven.Types.Widget) (handler: int -> int -> bool) : IDisposable =
        if not nodeGraph.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.NodeGraphConnectCallback(fun _graph output_pin input_pin _user_data ->
                    Runtime.protectRet 0 "nodegraph connect" (fun () -> if handler (output_pin) (input_pin) then 1 else 0))
            let token = callback :> obj
            EventTokens.rebind nodeGraph "connect" token
            Raven.Raw.Rnode_graph_set_connect_callback(nodeGraph.Value, callback, 0n)
            let subscription = Subscription.CreateForHandle(nodeGraph.Packed, token, fun () ->
                if EventTokens.unbind nodeGraph "connect" token then
                    if nodeGraph.IsCurrent then
                        Raven.Raw.Rnode_graph_set_connect_callback(nodeGraph.Value, null, 0n))
            EventTokens.attach nodeGraph "connect" token subscription
            subscription :> IDisposable

    /// Called when the user asks for the context menu of a node or of the canvas.
    let onContext (nodeGraph: Raven.Types.Widget) (handler: int -> float32 -> float32 -> unit) : IDisposable =
        if not nodeGraph.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.NodeGraphContextCallback(fun _graph node x y _user_data ->
                    Runtime.protect "nodegraph context" (fun () -> handler (node) (x) (y)))
            let token = callback :> obj
            EventTokens.rebind nodeGraph "context" token
            Raven.Raw.Rnode_graph_set_context_callback(nodeGraph.Value, callback, 0n)
            let subscription = Subscription.CreateForHandle(nodeGraph.Packed, token, fun () ->
                if EventTokens.unbind nodeGraph "context" token then
                    if nodeGraph.IsCurrent then
                        Raven.Raw.Rnode_graph_set_context_callback(nodeGraph.Value, null, 0n))
            EventTokens.attach nodeGraph "context" token subscription
            subscription :> IDisposable

    /// Called after the user made a link.
    let onLinked (nodeGraph: Raven.Types.Widget) (handler: int -> unit) : IDisposable =
        if not nodeGraph.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.NodeGraphItemCallback(fun _graph item _user_data ->
                    Runtime.protect "nodegraph linked" (fun () -> handler (item)))
            let token = callback :> obj
            EventTokens.rebind nodeGraph "linked" token
            Raven.Raw.Rnode_graph_set_linked_callback(nodeGraph.Value, callback, 0n)
            let subscription = Subscription.CreateForHandle(nodeGraph.Packed, token, fun () ->
                if EventTokens.unbind nodeGraph "linked" token then
                    if nodeGraph.IsCurrent then
                        Raven.Raw.Rnode_graph_set_linked_callback(nodeGraph.Value, null, 0n))
            EventTokens.attach nodeGraph "linked" token subscription
            subscription :> IDisposable

    /// Called when the user clicks a pin without pulling a wire.
    let onPinClicked (nodeGraph: Raven.Types.Widget) (handler: int -> float32 -> float32 -> unit) : IDisposable =
        if not nodeGraph.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.NodeGraphPointCallback(fun _graph item x y _user_data ->
                    Runtime.protect "nodegraph pinClicked" (fun () -> handler (item) (x) (y)))
            let token = callback :> obj
            EventTokens.rebind nodeGraph "pinClicked" token
            Raven.Raw.Rnode_graph_set_pin_clicked_callback(nodeGraph.Value, callback, 0n)
            let subscription = Subscription.CreateForHandle(nodeGraph.Packed, token, fun () ->
                if EventTokens.unbind nodeGraph "pinClicked" token then
                    if nodeGraph.IsCurrent then
                        Raven.Raw.Rnode_graph_set_pin_clicked_callback(nodeGraph.Value, null, 0n))
            EventTokens.attach nodeGraph "pinClicked" token subscription
            subscription :> IDisposable

    /// Called when the user deletes a node, before it is removed.
    let onRemoved (nodeGraph: Raven.Types.Widget) (handler: int -> unit) : IDisposable =
        if not nodeGraph.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.NodeGraphItemCallback(fun _graph item _user_data ->
                    Runtime.protect "nodegraph removed" (fun () -> handler (item)))
            let token = callback :> obj
            EventTokens.rebind nodeGraph "removed" token
            Raven.Raw.Rnode_graph_set_removed_callback(nodeGraph.Value, callback, 0n)
            let subscription = Subscription.CreateForHandle(nodeGraph.Packed, token, fun () ->
                if EventTokens.unbind nodeGraph "removed" token then
                    if nodeGraph.IsCurrent then
                        Raven.Raw.Rnode_graph_set_removed_callback(nodeGraph.Value, null, 0n))
            EventTokens.attach nodeGraph "removed" token subscription
            subscription :> IDisposable

    /// Called when the selection changed; the item is the node just clicked, or 0.
    let onSelectionChanged (nodeGraph: Raven.Types.Widget) (handler: int -> unit) : IDisposable =
        if not nodeGraph.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.NodeGraphItemCallback(fun _graph item _user_data ->
                    Runtime.protect "nodegraph selectionChanged" (fun () -> handler (item)))
            let token = callback :> obj
            EventTokens.rebind nodeGraph "selectionChanged" token
            Raven.Raw.Rnode_graph_set_selection_callback(nodeGraph.Value, callback, 0n)
            let subscription = Subscription.CreateForHandle(nodeGraph.Packed, token, fun () ->
                if EventTokens.unbind nodeGraph "selectionChanged" token then
                    if nodeGraph.IsCurrent then
                        Raven.Raw.Rnode_graph_set_selection_callback(nodeGraph.Value, null, 0n))
            EventTokens.attach nodeGraph "selectionChanged" token subscription
            subscription :> IDisposable

    /// Called before a link the user removed goes; its pins can still be read.
    let onUnlinked (nodeGraph: Raven.Types.Widget) (handler: int -> unit) : IDisposable =
        if not nodeGraph.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.NodeGraphItemCallback(fun _graph item _user_data ->
                    Runtime.protect "nodegraph unlinked" (fun () -> handler (item)))
            let token = callback :> obj
            EventTokens.rebind nodeGraph "unlinked" token
            Raven.Raw.Rnode_graph_set_unlinked_callback(nodeGraph.Value, callback, 0n)
            let subscription = Subscription.CreateForHandle(nodeGraph.Packed, token, fun () ->
                if EventTokens.unbind nodeGraph "unlinked" token then
                    if nodeGraph.IsCurrent then
                        Raven.Raw.Rnode_graph_set_unlinked_callback(nodeGraph.Value, null, 0n))
            EventTokens.attach nodeGraph "unlinked" token subscription
            subscription :> IDisposable

    /// Called when the user lets go of a wire on nothing.
    let onWireDropped (nodeGraph: Raven.Types.Widget) (handler: int -> float32 -> float32 -> unit) : IDisposable =
        if not nodeGraph.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.NodeGraphPointCallback(fun _graph item x y _user_data ->
                    Runtime.protect "nodegraph wireDropped" (fun () -> handler (item) (x) (y)))
            let token = callback :> obj
            EventTokens.rebind nodeGraph "wireDropped" token
            Raven.Raw.Rnode_graph_set_wire_dropped_callback(nodeGraph.Value, callback, 0n)
            let subscription = Subscription.CreateForHandle(nodeGraph.Packed, token, fun () ->
                if EventTokens.unbind nodeGraph "wireDropped" token then
                    if nodeGraph.IsCurrent then
                        Raven.Raw.Rnode_graph_set_wire_dropped_callback(nodeGraph.Value, null, 0n))
            EventTokens.attach nodeGraph "wireDropped" token subscription
            subscription :> IDisposable

module TextEditorEvents =

    /// Called after each change made by the user or by TextEditor.insertText.
    let onChanged (editor: Raven.Types.Widget) (handler: unit -> unit) : IDisposable =
        if not editor.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.TextEditorChangedCallback(fun _editor _user_data ->
                    Runtime.protect "texteditorevents changed" (fun () -> handler ()))
            let token = callback :> obj
            EventTokens.rebind editor "changed" token
            Raven.Raw.Rtext_editor_set_changed_callback(editor.Value, callback, 0n)
            let subscription = Subscription.CreateForHandle(editor.Packed, token, fun () ->
                if EventTokens.unbind editor "changed" token then
                    if editor.IsCurrent then
                        Raven.Raw.Rtext_editor_set_changed_callback(editor.Value, null, 0n))
            EventTokens.attach editor "changed" token subscription
            subscription :> IDisposable

    /// Called each time the editor gathers its proposals, with the start of the word being typed.
    let onCompletion (editor: Raven.Types.Widget) (handler: string -> unit) : IDisposable =
        if not editor.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.CompletionCallback(fun _editor prefix _user_data ->
                    Runtime.protect "texteditorevents completion" (fun () -> handler (Runtime.text prefix)))
            let token = callback :> obj
            EventTokens.rebind editor "completion" token
            Raven.Raw.Rtext_editor_set_completion_callback(editor.Value, callback, 0n)
            let subscription = Subscription.CreateForHandle(editor.Packed, token, fun () ->
                if EventTokens.unbind editor "completion" token then
                    if editor.IsCurrent then
                        Raven.Raw.Rtext_editor_set_completion_callback(editor.Value, null, 0n))
            EventTokens.attach editor "completion" token subscription
            subscription :> IDisposable

    /// Called when the user zoomed.
    let onZoom (editor: Raven.Types.Widget) (handler: float32 -> unit) : IDisposable =
        if not editor.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.TextEditorZoomCallback(fun _editor zoom _user_data ->
                    Runtime.protect "texteditorevents zoom" (fun () -> handler (zoom)))
            let token = callback :> obj
            EventTokens.rebind editor "zoom" token
            Raven.Raw.Rtext_editor_set_zoom_callback(editor.Value, callback, 0n)
            let subscription = Subscription.CreateForHandle(editor.Packed, token, fun () ->
                if EventTokens.unbind editor "zoom" token then
                    if editor.IsCurrent then
                        Raven.Raw.Rtext_editor_set_zoom_callback(editor.Value, null, 0n))
            EventTokens.attach editor "zoom" token subscription
            subscription :> IDisposable

    /// Called while the pointer moves over text without a marker; the returned text is shown as a tooltip.
    let onHover (editor: Raven.Types.Widget) (handler: int -> int -> string option) : IDisposable =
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
            EventTokens.rebind editor "hover" token
            Raven.Raw.Rtext_editor_set_hover_callback(editor.Value, callback, 0n)
            let subscription = Subscription.CreateForHandle(editor.Packed, token, fun () ->
                if EventTokens.unbind editor "hover" token then
                    if editor.IsCurrent then
                        Raven.Raw.Rtext_editor_set_hover_callback(editor.Value, null, 0n)
                if buffer <> 0n then
                    Marshal.FreeCoTaskMem buffer
                    buffer <- 0n)
            EventTokens.attach editor "hover" token subscription
            subscription :> IDisposable

module DockArea =

    /// Called when a panel was moved, resized, shown or hidden.
    let onChanged (dockArea: Raven.Types.Widget) (handler: unit -> unit) : IDisposable =
        if not dockArea.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.DockChangedCallback(fun _area _user_data ->
                    Runtime.protect "dockarea changed" (fun () -> handler ()))
            let token = callback :> obj
            EventTokens.rebind dockArea "changed" token
            Raven.Raw.Rdock_area_set_changed_callback(dockArea.Value, callback, 0n)
            let subscription = Subscription.CreateForHandle(dockArea.Packed, token, fun () ->
                if EventTokens.unbind dockArea "changed" token then
                    if dockArea.IsCurrent then
                        Raven.Raw.Rdock_area_set_changed_callback(dockArea.Value, null, 0n))
            EventTokens.attach dockArea "changed" token subscription
            subscription :> IDisposable

    /// Called when the user closes a panel; return true to close it.
    let onClose (dockArea: Raven.Types.Widget) (handler: Raven.Types.Widget -> bool) : IDisposable =
        if not dockArea.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.DockCloseCallback(fun _area panel _user_data ->
                    Runtime.protectRet 0 "dockarea close" (fun () -> if handler (Raven.Types.Widget.FromRaw panel) then 1 else 0))
            let token = callback :> obj
            EventTokens.rebind dockArea "close" token
            Raven.Raw.Rdock_area_set_close_callback(dockArea.Value, callback, 0n)
            let subscription = Subscription.CreateForHandle(dockArea.Packed, token, fun () ->
                if EventTokens.unbind dockArea "close" token then
                    if dockArea.IsCurrent then
                        Raven.Raw.Rdock_area_set_close_callback(dockArea.Value, null, 0n))
            EventTokens.attach dockArea "close" token subscription
            subscription :> IDisposable

module FileBrowser =

    /// Called with the chosen path when the user accepts.
    let onAccepted (fileBrowser: Raven.Types.Widget) (handler: string -> unit) : IDisposable =
        if not fileBrowser.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.FileBrowserCallback(fun _browser path _user_data ->
                    Runtime.protect "filebrowser accepted" (fun () -> handler (Runtime.text path)))
            let token = callback :> obj
            EventTokens.rebind fileBrowser "accepted" token
            Raven.Raw.Rfile_browser_set_accepted_callback(fileBrowser.Value, callback, 0n)
            let subscription = Subscription.CreateForHandle(fileBrowser.Packed, token, fun () ->
                if EventTokens.unbind fileBrowser "accepted" token then
                    if fileBrowser.IsCurrent then
                        Raven.Raw.Rfile_browser_set_accepted_callback(fileBrowser.Value, null, 0n))
            EventTokens.attach fileBrowser "accepted" token subscription
            subscription :> IDisposable

    /// Called with the current path when the user cancels.
    let onCancelled (fileBrowser: Raven.Types.Widget) (handler: string -> unit) : IDisposable =
        if not fileBrowser.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.FileBrowserCallback(fun _browser path _user_data ->
                    Runtime.protect "filebrowser cancelled" (fun () -> handler (Runtime.text path)))
            let token = callback :> obj
            EventTokens.rebind fileBrowser "cancelled" token
            Raven.Raw.Rfile_browser_set_cancelled_callback(fileBrowser.Value, callback, 0n)
            let subscription = Subscription.CreateForHandle(fileBrowser.Packed, token, fun () ->
                if EventTokens.unbind fileBrowser "cancelled" token then
                    if fileBrowser.IsCurrent then
                        Raven.Raw.Rfile_browser_set_cancelled_callback(fileBrowser.Value, null, 0n))
            EventTokens.attach fileBrowser "cancelled" token subscription
            subscription :> IDisposable

    /// Called when the selection changes, with the entry under the cursor.
    let onSelectionChanged (fileBrowser: Raven.Types.Widget) (handler: string -> unit) : IDisposable =
        if not fileBrowser.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.FileBrowserCallback(fun _browser path _user_data ->
                    Runtime.protect "filebrowser selectionChanged" (fun () -> handler (Runtime.text path)))
            let token = callback :> obj
            EventTokens.rebind fileBrowser "selectionChanged" token
            Raven.Raw.Rfile_browser_set_selection_changed_callback(fileBrowser.Value, callback, 0n)
            let subscription = Subscription.CreateForHandle(fileBrowser.Packed, token, fun () ->
                if EventTokens.unbind fileBrowser "selectionChanged" token then
                    if fileBrowser.IsCurrent then
                        Raven.Raw.Rfile_browser_set_selection_changed_callback(fileBrowser.Value, null, 0n))
            EventTokens.attach fileBrowser "selectionChanged" token subscription
            subscription :> IDisposable

module Island =

    /// Called when the island is expanded or collapsed.
    let onChanged (island: Raven.Types.Widget) (handler: bool -> unit) : IDisposable =
        if not island.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.IslandChangedCallback(fun _island expanded _user_data ->
                    Runtime.protect "island changed" (fun () -> handler ((expanded <> 0))))
            let token = callback :> obj
            EventTokens.rebind island "changed" token
            Raven.Raw.Risland_set_changed_callback(island.Value, callback, 0n)
            let subscription = Subscription.CreateForHandle(island.Packed, token, fun () ->
                if EventTokens.unbind island "changed" token then
                    if island.IsCurrent then
                        Raven.Raw.Risland_set_changed_callback(island.Value, null, 0n))
            EventTokens.attach island "changed" token subscription
            subscription :> IDisposable

module ViewportEvents =

    /// Called when the size of the viewport changed, in pixels.
    let onResize (viewport: Raven.Types.Widget) (handler: int -> int -> unit) : IDisposable =
        if not viewport.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.ViewportResizeCallback(fun _viewport width height _user_data ->
                    Runtime.protect "viewportevents resize" (fun () -> handler (width) (height)))
            let token = callback :> obj
            EventTokens.rebind viewport "resize" token
            Raven.Raw.Rviewport_set_resize_callback(viewport.Value, callback, 0n)
            let subscription = Subscription.CreateForHandle(viewport.Packed, token, fun () ->
                if EventTokens.unbind viewport "resize" token then
                    if viewport.IsCurrent then
                        Raven.Raw.Rviewport_set_resize_callback(viewport.Value, null, 0n))
            EventTokens.attach viewport "resize" token subscription
            subscription :> IDisposable

module CoreEvents =

    /// Called once per frame with the seconds since the previous one.
    let onFrame (handler: float -> unit) : IDisposable =
        let callback =
            Raven.Raw.FrameCallback(fun delta_seconds _user_data ->
                Runtime.protect "coreevents frame" (fun () -> handler (delta_seconds)))
        let token = callback :> obj
        CoreEventTokens.rebind "frame" token
        Raven.Raw.Rset_frame_callback(callback, 0n)
        let subscription = Subscription.Create(token, fun () ->
            if CoreEventTokens.unbind "frame" token then
                if Raven.Runtime.isSessionActive () then
                    Raven.Raw.Rset_frame_callback(null, 0n))
        CoreEventTokens.attach "frame" token subscription
        subscription :> IDisposable

    /// Called when the system changes the state of the application.
    let onAppEvent (handler: Raven.Types.AppEvent -> unit) : IDisposable =
        let callback =
            Raven.Raw.AppEventCallback(fun event _user_data ->
                Runtime.protect "coreevents appEvent" (fun () -> handler (enum<Raven.Types.AppEvent> (int event))))
        let token = callback :> obj
        CoreEventTokens.rebind "appEvent" token
        Raven.Raw.Rset_app_event_callback(callback, 0n)
        let subscription = Subscription.Create(token, fun () ->
            if CoreEventTokens.unbind "appEvent" token then
                if Raven.Runtime.isSessionActive () then
                    Raven.Raw.Rset_app_event_callback(null, 0n))
        CoreEventTokens.attach "appEvent" token subscription
        subscription :> IDisposable

    /// Called after the GPU device was lost and Raven rebuilt its resources; recreate large pixel-backed textures here.
    let onDeviceReset (handler: unit -> unit) : IDisposable =
        let callback =
            Raven.Raw.DeviceResetCallback(fun _user_data ->
                Runtime.protect "coreevents deviceReset" (fun () -> handler ()))
        let token = callback :> obj
        CoreEventTokens.rebind "deviceReset" token
        Raven.Raw.Rset_device_reset_callback(callback, 0n)
        let subscription = Subscription.Create(token, fun () ->
            if CoreEventTokens.unbind "deviceReset" token then
                if Raven.Runtime.isSessionActive () then
                    Raven.Raw.Rset_device_reset_callback(null, 0n))
        CoreEventTokens.attach "deviceReset" token subscription
        subscription :> IDisposable

module LocaleEvents =

    /// Called after the language or the tables changed (the widgets are already updated).
    let onChanged (handler: string -> unit) : IDisposable =
        let callback =
            Raven.Raw.LocaleChangedCallback(fun language _user_data ->
                Runtime.protect "localeevents changed" (fun () -> handler (Runtime.text language)))
        let token = callback :> obj
        CoreEventTokens.rebind "changed" token
        Raven.Raw.Rlocale_set_changed_callback(callback, 0n)
        let subscription = Subscription.Create(token, fun () ->
            if CoreEventTokens.unbind "changed" token then
                if Raven.Runtime.isSessionActive () then
                    Raven.Raw.Rlocale_set_changed_callback(null, 0n))
        CoreEventTokens.attach "changed" token subscription
        subscription :> IDisposable

module NotificationEvents =

    /// Called on the UI thread when the user clicks a notification or one of its buttons, or dismisses it.
    let onEvent (handler: string -> Raven.Types.NotificationEvent -> string option -> unit) : IDisposable =
        let callback =
            Raven.Raw.NotificationCallback(fun tag event action _user_data ->
                Runtime.protect "notificationevents notificationEvent" (fun () -> handler (Runtime.text tag) (enum<Raven.Types.NotificationEvent> (int event)) (Runtime.textOption action)))
        let token = callback :> obj
        CoreEventTokens.rebind "notificationEvent" token
        Raven.Raw.Rnotification_set_callback(callback, 0n)
        let subscription = Subscription.Create(token, fun () ->
            if CoreEventTokens.unbind "notificationEvent" token then
                if Raven.Runtime.isSessionActive () then
                    Raven.Raw.Rnotification_set_callback(null, 0n))
        CoreEventTokens.attach "notificationEvent" token subscription
        subscription :> IDisposable

    /// Called when the user clicks a notification shown by Notification.show (onEvent also tells which one).
    let onClicked (handler: unit -> unit) : IDisposable =
        let callback =
            Raven.Raw.NotificationClickedCallback(fun _user_data ->
                Runtime.protect "notificationevents notificationClicked" (fun () -> handler ()))
        let token = callback :> obj
        CoreEventTokens.rebind "notificationClicked" token
        Raven.Raw.Rnotification_set_clicked_callback(callback, 0n)
        let subscription = Subscription.Create(token, fun () ->
            if CoreEventTokens.unbind "notificationClicked" token then
                if Raven.Runtime.isSessionActive () then
                    Raven.Raw.Rnotification_set_clicked_callback(null, 0n))
        CoreEventTokens.attach "notificationClicked" token subscription
        subscription :> IDisposable

module ScriptEvents =

    /// Called with each message app.log writes, instead of the standard output.
    let onLog (handler: string -> unit) : IDisposable =
        let callback =
            Raven.Raw.ScriptLogCallback(fun message _user_data ->
                Runtime.protect "scriptevents log" (fun () -> handler (Runtime.text message)))
        let token = callback :> obj
        CoreEventTokens.rebind "log" token
        Raven.Raw.Rscript_set_log_callback(callback, 0n)
        let subscription = Subscription.Create(token, fun () ->
            if CoreEventTokens.unbind "log" token then
                if Raven.Runtime.isSessionActive () then
                    Raven.Raw.Rscript_set_log_callback(null, 0n))
        CoreEventTokens.attach "log" token subscription
        subscription :> IDisposable

    /// Receives the diagnostics of the scripts instead of the error callback.
    let onDiagnostic (handler: Raven.Types.ScriptDiagnostic -> unit) : IDisposable =
        let callback =
            Raven.Raw.ScriptDiagnosticCallback(fun severity code file line column text _user_data ->
                Runtime.protect "scriptevents diagnostic" (fun () -> handler ({ Severity = enum<Raven.Types.Severity> (int severity); Code = Runtime.text code; File = Runtime.textOption file; Line = line; Column = column; Text = Runtime.text text })))
        let token = callback :> obj
        CoreEventTokens.rebind "diagnostic" token
        Raven.Raw.Rscript_set_diagnostic_callback(callback, 0n)
        let subscription = Subscription.Create(token, fun () ->
            if CoreEventTokens.unbind "diagnostic" token then
                if Raven.Runtime.isSessionActive () then
                    Raven.Raw.Rscript_set_diagnostic_callback(null, 0n))
        CoreEventTokens.attach "diagnostic" token subscription
        subscription :> IDisposable

module XmlEvents =

    /// Called after Raven reloaded the interface from its file; ok is false when the file could not be used (the interface is unchanged).
    let onReload (handler: string -> bool -> unit) : IDisposable =
        let callback =
            Raven.Raw.XmlReloadCallback(fun path ok _user_data ->
                Runtime.protect "xmlevents reload" (fun () -> handler (Runtime.text path) ((ok <> 0))))
        let token = callback :> obj
        CoreEventTokens.rebind "reload" token
        Raven.Raw.Rxml_set_reload_callback(callback, 0n)
        let subscription = Subscription.Create(token, fun () ->
            if CoreEventTokens.unbind "reload" token then
                if Raven.Runtime.isSessionActive () then
                    Raven.Raw.Rxml_set_reload_callback(null, 0n))
        CoreEventTokens.attach "reload" token subscription
        subscription :> IDisposable

module TrayEvents =

    /// Called when the tray icon is clicked.
    let onClicked (tray: Raven.Types.Resource) (handler: Raven.Types.MouseButton -> unit) : IDisposable =
        if not tray.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.TrayClickedCallback(fun _tray button _user_data ->
                    Runtime.protect "trayevents clicked" (fun () -> handler (enum<Raven.Types.MouseButton> (int button))))
            let token = callback :> obj
            ResourceEventTokens.rebind tray "clicked" token
            Raven.Raw.Rtray_set_clicked_callback(tray.Value, callback, 0n)
            let subscription = Subscription.CreateForHandle(tray.Packed, token, fun () ->
                if ResourceEventTokens.unbind tray "clicked" token then
                    if tray.IsCurrent then
                        Raven.Raw.Rtray_set_clicked_callback(tray.Value, null, 0n))
            ResourceEventTokens.attach tray "clicked" token subscription
            subscription :> IDisposable

module WindowEvents =

    /// Called when the user asks to close the window; return true to let it close.
    let onClose (window: Raven.Types.Window) (handler: unit -> bool) : IDisposable =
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
            WindowEventTokens.rebind window "close" token
            Raven.Raw.Rwindow_set_close_callback(window.Value, callback, 0n)
            let subscription = Subscription.CreateForHandle(window.Packed, token, fun () ->
                if WindowEventTokens.unbind window "close" token then
                    if window.IsCurrent then
                        Raven.DestroyImpl.restoreWindowCloseCallback window)
            WindowEventTokens.attach window "close" token subscription
            subscription :> IDisposable

    /// Called after the window was resized, with its logical size.
    let onResize (window: Raven.Types.Window) (handler: int -> int -> unit) : IDisposable =
        if not window.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.WindowResizeCallback(fun _window width height _user_data ->
                    Runtime.protect "windowevents resize" (fun () -> handler (width) (height)))
            let token = callback :> obj
            WindowEventTokens.rebind window "resize" token
            Raven.Raw.Rwindow_set_resize_callback(window.Value, callback, 0n)
            let subscription = Subscription.CreateForHandle(window.Packed, token, fun () ->
                if WindowEventTokens.unbind window "resize" token then
                    if window.IsCurrent then
                        Raven.Raw.Rwindow_set_resize_callback(window.Value, null, 0n))
            WindowEventTokens.attach window "resize" token subscription
            subscription :> IDisposable

    /// Called when the on-screen keyboard appears, changes height or goes away.
    let onKeyboard (window: Raven.Types.Window) (handler: bool -> float32 -> unit) : IDisposable =
        if not window.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.KeyboardCallback(fun _window visible height _user_data ->
                    Runtime.protect "windowevents keyboard" (fun () -> handler ((visible <> 0)) (height)))
            let token = callback :> obj
            WindowEventTokens.rebind window "keyboard" token
            Raven.Raw.Rwindow_set_keyboard_callback(window.Value, callback, 0n)
            let subscription = Subscription.CreateForHandle(window.Packed, token, fun () ->
                if WindowEventTokens.unbind window "keyboard" token then
                    if window.IsCurrent then
                        Raven.Raw.Rwindow_set_keyboard_callback(window.Value, null, 0n))
            WindowEventTokens.attach window "keyboard" token subscription
            subscription :> IDisposable

    /// Called for every window event before any widget; return true when the hook handled it.
    let onEventHook (window: Raven.Types.Window) (handler: Raven.Types.InputEvent -> bool) : IDisposable =
        if not window.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.WindowEventHook(fun _window event _user_data ->
                    Runtime.protectRet 0 "windowevents eventHook" (fun () -> if handler (EventMarshal.input event) then 1 else 0))
            let token = callback :> obj
            WindowEventTokens.rebind window "eventHook" token
            Raven.Raw.Rwindow_set_event_hook(window.Value, callback, 0n)
            let subscription = Subscription.CreateForHandle(window.Packed, token, fun () ->
                if WindowEventTokens.unbind window "eventHook" token then
                    if window.IsCurrent then
                        Raven.Raw.Rwindow_set_event_hook(window.Value, null, 0n))
            WindowEventTokens.attach window "eventHook" token subscription
            subscription :> IDisposable

    /// Called when the system asks to go back; return true when the application handled it.
    let onBack (window: Raven.Types.Window) (handler: unit -> bool) : IDisposable =
        if not window.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.BackCallback(fun _window _user_data ->
                    Runtime.protectRet 0 "windowevents back" (fun () -> if handler () then 1 else 0))
            let token = callback :> obj
            WindowEventTokens.rebind window "back" token
            Raven.Raw.Rwindow_set_back_callback(window.Value, callback, 0n)
            let subscription = Subscription.CreateForHandle(window.Packed, token, fun () ->
                if WindowEventTokens.unbind window "back" token then
                    if window.IsCurrent then
                        Raven.Raw.Rwindow_set_back_callback(window.Value, null, 0n))
            WindowEventTokens.attach window "back" token subscription
            subscription :> IDisposable

    /// Called when files or text are dragged over the window; return true to accept.
    let onDrop (window: Raven.Types.Window) (handler: Raven.Types.DropEvent -> bool) : IDisposable =
        if not window.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.DropCallback(fun _target event _user_data ->
                    Runtime.protectRet 0 "windowevents drop" (fun () -> if handler (EventMarshal.drop event) then 1 else 0))
            let token = callback :> obj
            WindowEventTokens.rebind window "drop" token
            Raven.Raw.Rwindow_set_drop_callback(window.Value, callback, 0n)
            let subscription = Subscription.CreateForHandle(window.Packed, token, fun () ->
                if WindowEventTokens.unbind window "drop" token then
                    if window.IsCurrent then
                        Raven.Raw.Rwindow_set_drop_callback(window.Value, null, 0n))
            WindowEventTokens.attach window "drop" token subscription
            subscription :> IDisposable

module WidgetEvents =

    /// Called for each touch on the widget; return true to take the finger.
    let onTouch (widget: Raven.Types.Widget) (handler: Raven.Types.TouchEvent -> bool) : IDisposable =
        if not widget.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.TouchCallback(fun _widget event _user_data ->
                    Runtime.protectRet 0 "widgetevents touch" (fun () -> if handler (EventMarshal.touch event) then 1 else 0))
            let token = callback :> obj
            EventTokens.rebind widget "touch" token
            Raven.Raw.Rwidget_set_touch_callback(widget.Value, callback, 0n)
            let subscription = Subscription.CreateForHandle(widget.Packed, token, fun () ->
                if EventTokens.unbind widget "touch" token then
                    if widget.IsCurrent then
                        Raven.Raw.Rwidget_set_touch_callback(widget.Value, null, 0n))
            EventTokens.attach widget "touch" token subscription
            subscription :> IDisposable

    /// Called for each pen event on the widget; return true to take the stroke.
    let onPen (widget: Raven.Types.Widget) (handler: Raven.Types.PenEvent -> bool) : IDisposable =
        if not widget.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.PenCallback(fun _widget event _user_data ->
                    Runtime.protectRet 0 "widgetevents pen" (fun () -> if handler (EventMarshal.pen event) then 1 else 0))
            let token = callback :> obj
            EventTokens.rebind widget "pen" token
            Raven.Raw.Rwidget_set_pen_callback(widget.Value, callback, 0n)
            let subscription = Subscription.CreateForHandle(widget.Packed, token, fun () ->
                if EventTokens.unbind widget "pen" token then
                    if widget.IsCurrent then
                        Raven.Raw.Rwidget_set_pen_callback(widget.Value, null, 0n))
            EventTokens.attach widget "pen" token subscription
            subscription :> IDisposable

    /// Called for each gesture on the widget; return true to take it.
    let onGesture (widget: Raven.Types.Widget) (handler: Raven.Types.GestureEvent -> bool) : IDisposable =
        if not widget.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.GestureCallback(fun _widget event _user_data ->
                    Runtime.protectRet 0 "widgetevents gesture" (fun () -> if handler (EventMarshal.gesture event) then 1 else 0))
            let token = callback :> obj
            EventTokens.rebind widget "gesture" token
            Raven.Raw.Rwidget_set_gesture_callback(widget.Value, callback, 0n)
            let subscription = Subscription.CreateForHandle(widget.Packed, token, fun () ->
                if EventTokens.unbind widget "gesture" token then
                    if widget.IsCurrent then
                        Raven.Raw.Rwidget_set_gesture_callback(widget.Value, null, 0n))
            EventTokens.attach widget "gesture" token subscription
            subscription :> IDisposable

    /// Called when files or text are dragged over the widget; return true to accept.
    let onDrop (widget: Raven.Types.Widget) (handler: Raven.Types.DropEvent -> bool) : IDisposable =
        if not widget.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.DropCallback(fun _target event _user_data ->
                    Runtime.protectRet 0 "widgetevents drop" (fun () -> if handler (EventMarshal.drop event) then 1 else 0))
            let token = callback :> obj
            EventTokens.rebind widget "drop" token
            Raven.Raw.Rwidget_set_drop_callback(widget.Value, callback, 0n)
            let subscription = Subscription.CreateForHandle(widget.Packed, token, fun () ->
                if EventTokens.unbind widget "drop" token then
                    if widget.IsCurrent then
                        Raven.Raw.Rwidget_set_drop_callback(widget.Value, null, 0n))
            EventTokens.attach widget "drop" token subscription
            subscription :> IDisposable

    /// Called before the widget handles an input event; return true to consume it.
    let onEvent (widget: Raven.Types.Widget) (handler: Raven.Types.InputEvent -> bool) : IDisposable =
        if not widget.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.WidgetEventCallback(fun _widget event _user_data ->
                    Runtime.protectRet 0 "widgetevents event" (fun () -> if handler (EventMarshal.input event) then 1 else 0))
            let token = callback :> obj
            EventTokens.rebind widget "event" token
            Raven.Raw.Rwidget_set_event_callback(widget.Value, callback, 0n)
            let subscription = Subscription.CreateForHandle(widget.Packed, token, fun () ->
                if EventTokens.unbind widget "event" token then
                    if widget.IsCurrent then
                        Raven.Raw.Rwidget_set_event_callback(widget.Value, null, 0n))
            EventTokens.attach widget "event" token subscription
            subscription :> IDisposable

    /// Called when the widget is destroyed.
    let onDestroy (widget: Raven.Types.Widget) (handler: unit -> unit) : IDisposable =
        if not widget.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let callback =
                Raven.Raw.WidgetDestroyCallback(fun _widget _user_data ->
                    Runtime.protect "widgetevents destroy" (fun () -> handler ()))
            let token = callback :> obj
            EventTokens.rebind widget "destroy" token
            Raven.Raw.Rwidget_set_destroy_callback(widget.Value, callback, 0n)
            let subscription = Subscription.CreateForHandle(widget.Packed, token, fun () ->
                if EventTokens.unbind widget "destroy" token then
                    if widget.IsCurrent then
                        Raven.Raw.Rwidget_set_destroy_callback(widget.Value, null, 0n))
            EventTokens.attach widget "destroy" token subscription
            subscription :> IDisposable
