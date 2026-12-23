namespace Raven

#nowarn "9"

open System
open System.Collections.Generic
open System.Runtime.InteropServices
open FSharp.NativeInterop
open Raven.Types

/// Keeps one UTF-8 copy of the text drawn by a custom painter. The cache is
/// owned by the paint subscription; its native copy is freed when the
/// subscription is disposed after the callback leaves the stack.
[<Sealed>]
type internal PaintTextCache() =
    let mutable text : string = null
    let mutable pointer : nativeint = 0n
    let mutable active = 0
    let mutable disposePending = false

    let freePointer () =
        if pointer <> 0n then
            Marshal.FreeCoTaskMem pointer
            pointer <- 0n

    member _.Enter() = active <- active + 1

    member _.Exit() =
        active <- active - 1
        if active = 0 && disposePending then
            disposePending <- false
            freePointer()

    member _.Pointer(value: string) : nativeint =
        if isNull value then 0n
        elif String.Equals(text, value, StringComparison.Ordinal) then pointer
        else
            freePointer()
            text <- value
            pointer <- Marshal.StringToCoTaskMemUTF8 value
            pointer

    member _.Retire() =
        disposePending <- true
        text <- null
        if active = 0 then
            disposePending <- false
            freePointer()

    interface IDisposable with
        member this.Dispose() = this.Retire()

module private NativeDraw =
    [<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rdraw_text", ExactSpelling = true)>]
    extern unit DrawTextUtf8(nativeint painter, uint32 font, float32 size, float32 x, float32 y, nativeint text, float32 r, float32 g, float32 b, float32 a)

/// Draws into a widget: the immediate-mode painter Raven hands to a custom
/// paint callback. A Painter is valid only while that callback runs; do not
/// store it or use it from another thread. Drawing trusts the caller's live
/// handles: checks run only in debug builds, never in release hot paths.
[<Struct>]
type Painter =
    val private pointer : nativeint
    val private textCache : PaintTextCache

    internal new(pointer: nativeint, textCache: PaintTextCache) =
        { pointer = pointer; textCache = textCache }

    /// Filled rectangle with rounded corners (radius 0 = sharp).
    member this.Rect(rect: Rect, radius: float32, color: Color) : unit =
        Raw.Rdraw_rect(
            this.pointer,
            rect.X, rect.Y, rect.Width, rect.Height, radius,
            color.R, color.G, color.B, color.A)

    /// Outline of a rounded rectangle.
    member this.RectOutline(rect: Rect, radius: float32, thickness: float32, color: Color) : unit =
        Raw.Rdraw_rect_outline(
            this.pointer,
            rect.X, rect.Y, rect.Width, rect.Height, radius, thickness,
            color.R, color.G, color.B, color.A)

    /// Filled circle around (x, y).
    member this.Circle(x: float32, y: float32, radius: float32, color: Color) : unit =
        Raw.Rdraw_circle(
            this.pointer, x, y, radius,
            color.R, color.G, color.B, color.A)

    /// Straight line from (x0, y0) to (x1, y1).
    member this.Line(x0: float32, y0: float32, x1: float32, y1: float32,
                     thickness: float32, color: Color) : unit =
        Raw.Rdraw_line(
            this.pointer, x0, y0, x1, y1, thickness,
            color.R, color.G, color.B, color.A)

    /// Cubic Bezier curve from (x0, y0) to (x1, y1) with two control points.
    member this.Curve(x0: float32, y0: float32, cx0: float32, cy0: float32,
                      cx1: float32, cy1: float32, x1: float32, y1: float32,
                      thickness: float32, color: Color) : unit =
        Raw.Rdraw_curve(
            this.pointer, x0, y0, cx0, cy0, cx1, cy1, x1, y1, thickness,
            color.R, color.G, color.B, color.A)

    /// Filled triangle.
    member this.Triangle(x0: float32, y0: float32, x1: float32, y1: float32,
                         x2: float32, y2: float32, color: Color) : unit =
        Raw.Rdraw_triangle(
            this.pointer, x0, y0, x1, y1, x2, y2,
            color.R, color.G, color.B, color.A)

    /// Texture stretched over [rect], multiplied by [tint].
    member this.Image(texture: Texture, rect: Rect, tint: Color) : unit =
#if DEBUG
        if not texture.IsCurrent then
            raise (InvalidOperationException("Painter.Image: stale texture handle"))
#endif
        Raw.Rdraw_image(
            this.pointer, texture.Value,
            rect.X, rect.Y, rect.Width, rect.Height,
            tint.R, tint.G, tint.B, tint.A)

    /// One line of text at (x, y); a missing font uses the theme font. The
    /// UTF-8 copy is cached by the paint subscription.
    member this.Text(font: Font option, size: float32, x: float32, y: float32,
                     text: string, color: Color) : unit =
#if DEBUG
        match font with
        | Some font when not font.IsCurrent ->
            raise (InvalidOperationException("Painter.Text: stale font handle"))
        | _ -> ()
#endif
        let fontId =
            match font with
            | Some font -> font.Value
            | None -> Raw.R_INVALID_ID
        let textPointer =
#if DEBUG
            if isNull this.textCache then
                raise (InvalidOperationException("Painter.Text: no paint cache"))
#endif
            this.textCache.Pointer text
        NativeDraw.DrawTextUtf8(
            this.pointer, fontId, size, x, y, textPointer,
            color.R, color.G, color.B, color.A)

    /// Restricts the following drawing to [rect] until PopClip.
    member this.PushClip(rect: Rect) : unit =
        Raw.Rdraw_push_clip_rect(this.pointer, rect.X, rect.Y, rect.Width, rect.Height)

    /// Restores the clip rectangle of the matching PushClip.
    member this.PopClip() : unit =
        Raw.Rdraw_pop_clip_rect(this.pointer)

/// The delegate currently installed for each (custom widget, callback). A
/// stale subscription must not clear the callback of a newer one.
module private CustomTokens =
    let private tokens = Dictionary<struct (uint64 * string), obj>()
    let private subscriptions = Dictionary<struct (uint64 * string), IDisposable>()
    let private handleKeys = Dictionary<uint64, ResizeArray<string>>()
    let private gate = obj()

    let private release (subscription: IDisposable) =
        try subscription.Dispose ()
        with error ->
            Console.Error.WriteLine($"raven: custom subscription release: {error.Message}")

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

    let rebind (widget: Widget) (event: string) (token: obj) =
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

    let attach (widget: Widget) (event: string) (token: obj)
            (subscription: IDisposable) =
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

    let isCurrent (widget: Widget) (event: string) (token: obj) =
        lock gate (fun () ->
            let key = struct (widget.Packed, event)
            match tokens.TryGetValue key with
            | true, current -> obj.ReferenceEquals(current, token)
            | _ -> false)

    let remove (widget: Widget) (event: string) (token: obj) =
        lock gate (fun () ->
            let key = struct (widget.Packed, event)
            match tokens.TryGetValue key with
            | true, current when obj.ReferenceEquals(current, token) ->
                tokens.Remove key |> ignore
                subscriptions.Remove key |> ignore
                forget widget.Packed event
                true
            | _ -> false)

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

    do Runtime.addHandleDestroyListener (fun packed -> prune packed)
    do Runtime.addCleanupOnce "custom-tokens" (fun () ->
        lock gate (fun () ->
            tokens.Clear()
            subscriptions.Clear()
            handleKeys.Clear()))

/// Paint and measure callbacks of a WidgetType.Custom widget.
///
/// Viewport drawing stays raw: Rviewport_set_draw_callback receives an
/// RViewportDrawInfo pointer, not a (Painter, width, height) tuple, and the
/// null backend never runs viewport draw commands.
module Custom =

    /// Called to paint the widget, with its width and height.
    let onPaint (widget: Widget) (handler: Painter -> float32 -> float32 -> unit) : IDisposable =
        Runtime.assertUiThread "Custom.onPaint"
        if not widget.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let textCache = new PaintTextCache()
            let callback =
                Raw.PaintCallback(fun _widget painter width height _user_data ->
                    Runtime.protect "custom paint" (fun () ->
                        textCache.Enter()
                        try handler (Painter(painter, textCache)) (width) (height)
                        finally textCache.Exit()))
            let token = callback :> obj
            // Keep the old subscription rooted until the native replacement
            // returns, then swap the managed token and release the old one.
            Raw.Rcustom_set_paint_callback(widget.Value, callback, 0n)
            CustomTokens.rebind widget "paint" token
            let subscription =
                Subscription.CreateForHandle(widget.Packed, token, fun () ->
                    try
                        if CustomTokens.isCurrent widget "paint" token then
                            if widget.IsCurrent then
                                Raw.Rcustom_set_paint_callback(widget.Value, null, 0n)
                            CustomTokens.remove widget "paint" token |> ignore
                    finally
                        (textCache :> IDisposable).Dispose())
            CustomTokens.attach widget "paint" token subscription
            subscription :> IDisposable

    /// Called to report the desired size of the widget. A throwing handler
    /// keeps the last size the handler reported (0 x 0 until one succeeds).
    let onMeasure (widget: Widget) (handler: unit -> float32 * float32) : IDisposable =
        Runtime.assertUiThread "Custom.onMeasure"
        if not widget.IsCurrent then
            Subscription.Create(null, fun () -> ()) :> IDisposable
        else
            let mutable lastWidth = 0.0f
            let mutable lastHeight = 0.0f
            let callback =
                Raw.MeasureCallback(fun _widget width height _user_data ->
                    let widthPointer = NativePtr.ofNativeInt<float32> width
                    let heightPointer = NativePtr.ofNativeInt<float32> height
                    NativePtr.write widthPointer lastWidth
                    NativePtr.write heightPointer lastHeight
                    Runtime.protect "custom measure" (fun () ->
                        let measuredWidth, measuredHeight = handler ()
                        lastWidth <- measuredWidth
                        lastHeight <- measuredHeight
                        NativePtr.write widthPointer measuredWidth
                        NativePtr.write heightPointer measuredHeight))
            let token = callback :> obj
            Raw.Rcustom_set_measure_callback(widget.Value, callback, 0n)
            CustomTokens.rebind widget "measure" token
            let subscription =
                Subscription.CreateForHandle(widget.Packed, token, fun () ->
                    if CustomTokens.isCurrent widget "measure" token then
                        if widget.IsCurrent then
                            Raw.Rcustom_set_measure_callback(widget.Value, null, 0n)
                        CustomTokens.remove widget "measure" token |> ignore)
            CustomTokens.attach widget "measure" token subscription
            subscription :> IDisposable

/// Tests only: the custom paint/measure token registry size.
module internal CustomTestHooks =
    let count () = CustomTokens.count ()
