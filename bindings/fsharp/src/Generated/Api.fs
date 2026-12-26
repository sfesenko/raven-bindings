// The typed types of the idiomatic F# API.
//
// Generated from the C headers by tools/bindgen (Raven 0.3): do not edit.

namespace Raven.Types

open System

/// An owned window. Window.create* returns an owned window; call Dispose (or Window.destroy) once. Handles returned by Window.getOwner are borrowed.
[<System.Diagnostics.DebuggerDisplay("{ToString()}")>]
[<Struct>]
type Window =
    val mutable private value : uint64
    internal new(value: uint64) = { value = value }
    member this.Value = uint32 this.value
    member internal this.Packed = this.value
    member internal this.IsCurrent =
        let epoch = uint32 (this.value >>> 32)
        let rid = uint32 this.value
        epoch <> 0u
        && epoch = Raven.Runtime.currentSessionEpoch()
        && rid <> 0u && rid <> 0xFFFFFFFFu
        && not (Raven.Runtime.isHandleDestroyed this.value)
    /// The typed handle for a raw id returned by Raven.Raw. The
    /// handle belongs to the current session; an uninitialized
    /// session or an invalid id gives an invalid handle.
    static member FromRaw(value: uint32) =
        let epoch = uint64 (Raven.Runtime.currentSessionEpoch())
        new Window ((epoch <<< 32) ||| uint64 value)
    /// Destroys the owned native object once and invalidates this
    /// handle locally after Raven confirms it is gone; repeated
    /// disposal is safe and makes later calls on this handle inert.
    member this.Dispose() =
        let packed = this.value
        if packed <> 0UL then
            let current = this.IsCurrent
            if current && Raven.Runtime.destroyHandle Raven.Runtime.HandleKind.Window packed (uint32 packed) then
                this.value <- 0UL
    interface IDisposable with
        member this.Dispose() = this.Dispose()
    override this.ToString() =
        "Window(0x" + this.Value.ToString("X8") + ")"

/// A widget or TreeView item handle. Dispose destroys the widget/item and its descendants; use it only for a root widget returned by a creator, not for a borrowed child.
[<System.Diagnostics.DebuggerDisplay("{ToString()}")>]
[<Struct>]
type Widget =
    val mutable private value : uint64
    internal new(value: uint64) = { value = value }
    member this.Value = uint32 this.value
    member internal this.Packed = this.value
    member internal this.IsCurrent =
        let epoch = uint32 (this.value >>> 32)
        let rid = uint32 this.value
        epoch <> 0u
        && epoch = Raven.Runtime.currentSessionEpoch()
        && rid <> 0u && rid <> 0xFFFFFFFFu
        && not (Raven.Runtime.isHandleDestroyed this.value)
    /// The typed handle for a raw id returned by Raven.Raw. The
    /// handle belongs to the current session; an uninitialized
    /// session or an invalid id gives an invalid handle.
    static member FromRaw(value: uint32) =
        let epoch = uint64 (Raven.Runtime.currentSessionEpoch())
        new Widget ((epoch <<< 32) ||| uint64 value)
    /// Destroys the owned native object once and invalidates this
    /// handle locally after Raven confirms it is gone; repeated
    /// disposal is safe and makes later calls on this handle inert.
    member this.Dispose() =
        let packed = this.value
        if packed <> 0UL then
            let current = this.IsCurrent
            if current && Raven.Runtime.destroyHandle Raven.Runtime.HandleKind.Widget packed (uint32 packed) then
                this.value <- 0UL
    interface IDisposable with
        member this.Dispose() = this.Dispose()
    override this.ToString() =
        "Widget(0x" + this.Value.ToString("X8") + ")"

/// A font resource. Dispose destroys a font created by Resources.fontCreate*; the default and borrowed fonts must not be disposed.
[<System.Diagnostics.DebuggerDisplay("{ToString()}")>]
[<Struct>]
type Font =
    val mutable private value : uint64
    internal new(value: uint64) = { value = value }
    member this.Value = uint32 this.value
    member internal this.Packed = this.value
    member internal this.IsCurrent =
        let epoch = uint32 (this.value >>> 32)
        let rid = uint32 this.value
        epoch <> 0u
        && epoch = Raven.Runtime.currentSessionEpoch()
        && rid <> 0u && rid <> 0xFFFFFFFFu
        && not (Raven.Runtime.isHandleDestroyed this.value)
    /// The typed handle for a raw id returned by Raven.Raw. The
    /// handle belongs to the current session; an uninitialized
    /// session or an invalid id gives an invalid handle.
    static member FromRaw(value: uint32) =
        let epoch = uint64 (Raven.Runtime.currentSessionEpoch())
        new Font ((epoch <<< 32) ||| uint64 value)
    /// Destroys the owned native object once and invalidates this
    /// handle locally after Raven confirms it is gone; repeated
    /// disposal is safe and makes later calls on this handle inert.
    member this.Dispose() =
        let packed = this.value
        if packed <> 0UL then
            let current = this.IsCurrent
            if current && Raven.Runtime.destroyHandle Raven.Runtime.HandleKind.Font packed (uint32 packed) then
                this.value <- 0UL
    interface IDisposable with
        member this.Dispose() = this.Dispose()
    override this.ToString() =
        "Font(0x" + this.Value.ToString("X8") + ")"

/// A texture resource. Dispose destroys a texture created by Resources.textureCreate*; borrowed textures must not be disposed.
[<System.Diagnostics.DebuggerDisplay("{ToString()}")>]
[<Struct>]
type Texture =
    val mutable private value : uint64
    internal new(value: uint64) = { value = value }
    member this.Value = uint32 this.value
    member internal this.Packed = this.value
    member internal this.IsCurrent =
        let epoch = uint32 (this.value >>> 32)
        let rid = uint32 this.value
        epoch <> 0u
        && epoch = Raven.Runtime.currentSessionEpoch()
        && rid <> 0u && rid <> 0xFFFFFFFFu
        && not (Raven.Runtime.isHandleDestroyed this.value)
    /// The typed handle for a raw id returned by Raven.Raw. The
    /// handle belongs to the current session; an uninitialized
    /// session or an invalid id gives an invalid handle.
    static member FromRaw(value: uint32) =
        let epoch = uint64 (Raven.Runtime.currentSessionEpoch())
        new Texture ((epoch <<< 32) ||| uint64 value)
    /// Destroys the owned native object once and invalidates this
    /// handle locally after Raven confirms it is gone; repeated
    /// disposal is safe and makes later calls on this handle inert.
    member this.Dispose() =
        let packed = this.value
        if packed <> 0UL then
            let current = this.IsCurrent
            if current && Raven.Runtime.destroyHandle Raven.Runtime.HandleKind.Texture packed (uint32 packed) then
                this.value <- 0UL
    interface IDisposable with
        member this.Dispose() = this.Dispose()
    override this.ToString() =
        "Texture(0x" + this.Value.ToString("X8") + ")"

/// An XML document. Dispose destroys a document returned by Xml.documentCreate; nodes and widgets obtained from it are borrowed.
[<System.Diagnostics.DebuggerDisplay("{ToString()}")>]
[<Struct>]
type Document =
    val mutable private value : uint64
    internal new(value: uint64) = { value = value }
    member this.Value = uint32 this.value
    member internal this.Packed = this.value
    member internal this.IsCurrent =
        let epoch = uint32 (this.value >>> 32)
        let rid = uint32 this.value
        epoch <> 0u
        && epoch = Raven.Runtime.currentSessionEpoch()
        && rid <> 0u && rid <> 0xFFFFFFFFu
        && not (Raven.Runtime.isHandleDestroyed this.value)
    /// The typed handle for a raw id returned by Raven.Raw. The
    /// handle belongs to the current session; an uninitialized
    /// session or an invalid id gives an invalid handle.
    static member FromRaw(value: uint32) =
        let epoch = uint64 (Raven.Runtime.currentSessionEpoch())
        new Document ((epoch <<< 32) ||| uint64 value)
    /// Destroys the owned native object once and invalidates this
    /// handle locally after Raven confirms it is gone; repeated
    /// disposal is safe and makes later calls on this handle inert.
    member this.Dispose() =
        let packed = this.value
        if packed <> 0UL then
            let current = this.IsCurrent
            if current && Raven.Runtime.destroyHandle Raven.Runtime.HandleKind.Document packed (uint32 packed) then
                this.value <- 0UL
    interface IDisposable with
        member this.Dispose() = this.Dispose()
    override this.ToString() =
        "Document(0x" + this.Value.ToString("X8") + ")"

/// A borrowed XML node owned by its document; it is not disposed directly.
[<System.Diagnostics.DebuggerDisplay("{ToString()}")>]
[<Struct>]
type XmlNode =
    val private value : uint64
    internal new(value: uint64) = { value = value }
    member this.Value = uint32 this.value
    member internal this.Packed = this.value
    member internal this.IsCurrent =
        let epoch = uint32 (this.value >>> 32)
        let rid = uint32 this.value
        epoch <> 0u
        && epoch = Raven.Runtime.currentSessionEpoch()
        && rid <> 0u && rid <> 0xFFFFFFFFu
        && not (Raven.Runtime.isHandleDestroyed this.value)
    /// The typed handle for a raw id returned by Raven.Raw. The
    /// handle belongs to the current session; an uninitialized
    /// session or an invalid id gives an invalid handle.
    static member FromRaw(value: uint32) =
        let epoch = uint64 (Raven.Runtime.currentSessionEpoch())
        new XmlNode ((epoch <<< 32) ||| uint64 value)
    override this.ToString() =
        "XmlNode(0x" + this.Value.ToString("X8") + ")"

/// A shader resource. Dispose destroys a shader created by Shader.create*.
[<System.Diagnostics.DebuggerDisplay("{ToString()}")>]
[<Struct>]
type Shader =
    val mutable private value : uint64
    internal new(value: uint64) = { value = value }
    member this.Value = uint32 this.value
    member internal this.Packed = this.value
    member internal this.IsCurrent =
        let epoch = uint32 (this.value >>> 32)
        let rid = uint32 this.value
        epoch <> 0u
        && epoch = Raven.Runtime.currentSessionEpoch()
        && rid <> 0u && rid <> 0xFFFFFFFFu
        && not (Raven.Runtime.isHandleDestroyed this.value)
    /// The typed handle for a raw id returned by Raven.Raw. The
    /// handle belongs to the current session; an uninitialized
    /// session or an invalid id gives an invalid handle.
    static member FromRaw(value: uint32) =
        let epoch = uint64 (Raven.Runtime.currentSessionEpoch())
        new Shader ((epoch <<< 32) ||| uint64 value)
    /// Destroys the owned native object once and invalidates this
    /// handle locally after Raven confirms it is gone; repeated
    /// disposal is safe and makes later calls on this handle inert.
    member this.Dispose() =
        let packed = this.value
        if packed <> 0UL then
            let current = this.IsCurrent
            if current && Raven.Runtime.destroyHandle Raven.Runtime.HandleKind.Shader packed (uint32 packed) then
                this.value <- 0UL
    interface IDisposable with
        member this.Dispose() = this.Dispose()
    override this.ToString() =
        "Shader(0x" + this.Value.ToString("X8") + ")"

/// An opaque resource handle (tray or PDF document). Dispose destroys resources created by Shell.trayCreate and Pdf.pdfDocumentCreate; handles from elsewhere are borrowed.
[<System.Diagnostics.DebuggerDisplay("{ToString()}")>]
[<Struct>]
type Resource =
    val mutable private value : uint64
    internal new(value: uint64) = { value = value }
    member this.Value = uint32 this.value
    member internal this.Packed = this.value
    member internal this.IsCurrent =
        let epoch = uint32 (this.value >>> 32)
        let rid = uint32 this.value
        epoch <> 0u
        && epoch = Raven.Runtime.currentSessionEpoch()
        && rid <> 0u && rid <> 0xFFFFFFFFu
        && not (Raven.Runtime.isHandleDestroyed this.value)
    /// The typed handle for a raw id returned by Raven.Raw. The
    /// handle belongs to the current session; an uninitialized
    /// session or an invalid id gives an invalid handle.
    static member FromRaw(value: uint32) =
        let epoch = uint64 (Raven.Runtime.currentSessionEpoch())
        new Resource ((epoch <<< 32) ||| uint64 value)
    /// Destroys the owned native object once and invalidates this
    /// handle locally after Raven confirms it is gone; repeated
    /// disposal is safe and makes later calls on this handle inert.
    member this.Dispose() =
        let packed = this.value
        if packed <> 0UL then
            let current = this.IsCurrent
            if current && Raven.Runtime.destroyHandle Raven.Runtime.HandleKind.Resource packed (uint32 packed) then
                this.value <- 0UL
    interface IDisposable with
        member this.Dispose() = this.Dispose()
    override this.ToString() =
        "Resource(0x" + this.Value.ToString("X8") + ")"

/// An owned timer. Dispose stops and destroys it, like Core.timerStop.
[<System.Diagnostics.DebuggerDisplay("{ToString()}")>]
[<Struct>]
type Timer =
    val mutable private value : uint64
    internal new(value: uint64) = { value = value }
    member this.Value = uint32 this.value
    member internal this.Packed = this.value
    member internal this.IsCurrent =
        let epoch = uint32 (this.value >>> 32)
        let rid = uint32 this.value
        epoch <> 0u
        && epoch = Raven.Runtime.currentSessionEpoch()
        && rid <> 0u && rid <> 0xFFFFFFFFu
        && not (Raven.Runtime.isHandleDestroyed this.value)
    /// The typed handle for a raw id returned by Raven.Raw. The
    /// handle belongs to the current session; an uninitialized
    /// session or an invalid id gives an invalid handle.
    static member FromRaw(value: uint32) =
        let epoch = uint64 (Raven.Runtime.currentSessionEpoch())
        new Timer ((epoch <<< 32) ||| uint64 value)
    /// Destroys the owned native object once and invalidates this
    /// handle locally after Raven confirms it is gone; repeated
    /// disposal is safe and makes later calls on this handle inert.
    member this.Dispose() =
        let packed = this.value
        if packed <> 0UL then
            let current = this.IsCurrent
            if current && Raven.Runtime.destroyHandle Raven.Runtime.HandleKind.Timer packed (uint32 packed) then
                this.value <- 0UL
    interface IDisposable with
        member this.Dispose() = this.Dispose()
    override this.ToString() =
        "Timer(0x" + this.Value.ToString("X8") + ")"

/// A media player handle (Controls.mediaPlayerCreate or soundPlay). Dispose destroys players not owned by a VideoView.
[<System.Diagnostics.DebuggerDisplay("{ToString()}")>]
[<Struct>]
type MediaPlayer =
    val mutable private value : uint64
    internal new(value: uint64) = { value = value }
    member this.Value = uint32 this.value
    member internal this.Packed = this.value
    member internal this.IsCurrent =
        let epoch = uint32 (this.value >>> 32)
        let rid = uint32 this.value
        epoch <> 0u
        && epoch = Raven.Runtime.currentSessionEpoch()
        && rid <> 0u && rid <> 0xFFFFFFFFu
        && not (Raven.Runtime.isHandleDestroyed this.value)
    /// The typed handle for a raw id returned by Raven.Raw. The
    /// handle belongs to the current session; an uninitialized
    /// session or an invalid id gives an invalid handle.
    static member FromRaw(value: uint32) =
        let epoch = uint64 (Raven.Runtime.currentSessionEpoch())
        new MediaPlayer ((epoch <<< 32) ||| uint64 value)
    /// Destroys the owned native object once and invalidates this
    /// handle locally after Raven confirms it is gone; repeated
    /// disposal is safe and makes later calls on this handle inert.
    member this.Dispose() =
        let packed = this.value
        if packed <> 0UL then
            let current = this.IsCurrent
            if current && Raven.Runtime.destroyHandle Raven.Runtime.HandleKind.MediaPlayer packed (uint32 packed) then
                this.value <- 0UL
    interface IDisposable with
        member this.Dispose() = this.Dispose()
    override this.ToString() =
        "MediaPlayer(0x" + this.Value.ToString("X8") + ")"

/// A window or a widget, for the APIs that accept either.
[<System.Diagnostics.DebuggerDisplay("{ToString()}")>]
type Target =
    | WindowTarget of Window
    | WidgetTarget of Widget
    override this.ToString() =
        match this with
        | WindowTarget window -> "WindowTarget(" + window.ToString() + ")"
        | WidgetTarget widget -> "WidgetTarget(" + widget.ToString() + ")"

type Backend =
    /// The renderer of the platform: WebGL in browser builds, Metal on macOS and iOS when it is compiled, Vulkan otherwise.
    | Default = 0
    /// Built-in Vulkan renderer.
    | Vulkan = 1
    /// Renders nothing. Used for headless runs and unit tests.
    | Null = 2
    /// Backend supplied with Rbackend_register (see raven_backend.h).
    | Custom = 3
    /// Browser renderer (Emscripten, WebGL 2).
    | Webgl = 4
    /// Built-in Metal renderer (macOS, iOS).
    | Metal = 5

type Error =
    | NoError = 112
    | ErrorInvalidId = 113
    | ErrorInvalidEnum = 114
    | ErrorInvalidValue = 115
    | ErrorInvalidOperation = 116
    | ErrorBackend = 117
    | ErrorPlatform = 118
    | ErrorOutOfMemory = 119
    | ErrorInvalidFileFormat = 120
    | ErrorFileNotFound = 121
    | ErrorXml = 122
    | ErrorWrongThread = 123
    /// A diagnostic of Raven Script (raven_script.h): the text is the whole message, "error[RS102]: ...".
    | ErrorScript = 124

type Severity =
    | WeakWarning = 128
    | Warning = 129
    | Error = 130
    | Fatal = 131

/// What the system does with the application, on iOS and Android (desktop
/// systems send none of these). A pause is not always followed by
/// R_APP_DID_PAUSE: pulling down the notifications (iOS) or a dialog of the
/// system in front (Android) gives R_APP_WILL_PAUSE, then R_APP_DID_RESUME.
/// At the start, R_APP_WILL_RESUME and R_APP_DID_RESUME may come too.
///
///   leaving the front   R_APP_WILL_PAUSE    still seen: save what must not be lost
///   in the background   R_APP_DID_PAUSE     not seen, no GPU work: Raven stops drawing
///   coming back         R_APP_WILL_RESUME   Raven draws again
///   in front again      R_APP_DID_RESUME    takes input again
type AppEvent =
    /// The application is about to leave the front (home, app switcher, a call). Save the state now.
    | WillPause = 2944
    /// The application is in the background: Raven has stopped drawing, and waited until the GPU was idle.
    | DidPause = 2945
    /// The application is coming back to the front: Raven draws again.
    | WillResume = 2946
    /// The application is in front and takes input again.
    | DidResume = 2947
    /// The system is low on memory: free what can be made again. Raven then drops its own caches and trims its heap.
    | LowMemory = 2948
    /// The application is about to end (Android: the activity is finishing; its window is closed right after).
    | WillTerminate = 2949

[<Flags>]
type WindowFlags =
    | Default = 0
    | NoResize = 1
    | Hidden = 2
    | Borderless = 4
    | Maximized = 8
    /// No title bar from the OS: the content covers the whole window and
    /// draws its own header, with a R_WIDGET_HEADER_BAR (raven_shell.h) or
    /// with any widget given to Rwidget_set_window_drag. The window is still
    /// moved, resized, snapped and maximized by the OS, as it does for its own
    /// title bars.
    | CustomHeader = 16
    /// The window can be seen through: where the application draws nothing
    /// opaque, what is behind the window on the screen shows (the desktop,
    /// the other applications), not a color of the application. Glass then
    /// looks at the screen itself. What the OS does to what shows through is
    /// chosen with Rwindow_set_backdrop. See RBackdrop for what each window
    /// system can do.
    | Transparent = 32
    /// A splash screen: shown while the application starts. No frame (it
    /// implies R_WINDOW_BORDERLESS and R_WINDOW_NO_RESIZE, and cancels
    /// R_WINDOW_MAXIMIZED and R_WINDOW_CUSTOM_HEADER), centered on the screen
    /// before it is first shown and again when its size changes, above the
    /// other windows, out of the taskbar and of Alt+Tab (Windows), of the
    /// Window menu and of Cmd+` (macOS), typed _NET_WM_WINDOW_TYPE_SPLASH on
    /// X11. Wayland gives it no place of its own: it is a window without frame
    /// there. The application destroys it once its main window is ready
    /// (creating the main window first keeps Ris_running true).
    | SplashScreen = 64

/// Where a window in picture in picture goes (Rwindow_set_picture_in_picture_layout).
type PictureInPictureCorner =
    | BottomRight = 1920
    | BottomLeft = 1921
    | TopRight = 1922
    | TopLeft = 1923

/// What is seen behind a window created with R_WINDOW_TRANSPARENT.
///
///   Windows 11          every value
///   Windows 10          TRANSPARENT, BLUR, ACRYLIC (MICA gives ACRYLIC)
///   macOS               TRANSPARENT; other backdrops fall back to transparency
///   X11                 TRANSPARENT with any compositing manager; BLUR where
///                       the compositor blurs on request (KWin; picom and
///                       others with their own settings); ACRYLIC and MICA
///                       give BLUR
///   no compositor       nothing: the window stays opaque
type Backdrop =
    /// Opaque: the window color, or the wallpaper of the theme.
    | None = 1024
    /// The screen behind the window, as it is.
    | Transparent = 1025
    /// The screen behind the window, blurred by the OS.
    | Blur = 1026
    /// Blurred, tinted and grained by the OS (the acrylic of Windows).
    | Acrylic = 1027
    /// A soft tint taken from the wallpaper of the desktop (the mica of Windows 11).
    | Mica = 1028

type WindowSystem =
    | None = 144
    | Win32 = 145
    | X11 = 146
    | Wayland = 147
    | Cocoa = 148
    | Emscripten = 149
    | Android = 150
    | Uikit = 151

/// Whether the state of a widget is remembered with the window it is in
/// (Rwidget_set_remember, Remember="..." in XML). See Rwindow_set_remember.
type Remember =
    /// Named Splitters, TabViews, Switchers, Tables, TreeViews, Expanders and DockAreas are remembered; ScrollBoxes are not.
    | Default = 3344
    /// Remembered when it has a name, a ScrollBox (its scroll offset) too.
    | Always = 3345
    /// Neither the widget nor what it contains is remembered.
    | Never = 3346

/// What a text input holds: on mobile it picks the on-screen keyboard (letters, @, digits...).
type TextInputType =
    | Text = 2912
    | Email = 2913
    | Number = 2914
    /// Digits and a decimal separator.
    | Decimal = 2915
    | Phone = 2916
    | Url = 2917
    | Search = 2918

/// The label and meaning of the return key of the on-screen keyboard. Enter does the same on every key.
type ReturnKey =
    | Default = 2928
    | Done = 2929
    | Go = 2930
    | Next = 2931
    | Search = 2932
    | Send = 2933

/// Edges and corners of a window, for Rwindow_begin_resize.
type WindowEdge =
    | Left = 208
    | Right = 209
    | Top = 210
    | Bottom = 211
    | TopLeft = 212
    | TopRight = 213
    | BottomLeft = 214
    | BottomRight = 215

type MouseButton =
    | Left = 0
    | Right = 1
    | Middle = 2
    | X1 = 3
    | X2 = 4

[<Flags>]
type Modifier =
    | Shift = 1
    | Ctrl = 2
    | Alt = 4
    | Super = 8

type Cursor =
    | Arrow = 176
    | Ibeam = 177
    | Hand = 178
    | Crosshair = 179
    | ResizeH = 180
    | ResizeV = 181
    | ResizeNwse = 182
    | ResizeNesw = 183
    | Move = 184
    | NotAllowed = 185
    /// No pointer at all (a game that hides it). Windows; elsewhere the arrow.
    | None = 186

/// Keyboard keys. Printable keys use their upper-case ASCII code.
type Key =
    | Unknown = 0
    | Space = 32
    | Apostrophe = 39
    | Comma = 44
    | Minus = 45
    | Period = 46
    | Slash = 47
    | Value0 = 48
    | Value1 = 49
    | Value2 = 50
    | Value3 = 51
    | Value4 = 52
    | Value5 = 53
    | Value6 = 54
    | Value7 = 55
    | Value8 = 56
    | Value9 = 57
    | Semicolon = 59
    | Equal = 61
    | A = 65
    | B = 66
    | C = 67
    | D = 68
    | E = 69
    | F = 70
    | G = 71
    | H = 72
    | I = 73
    | J = 74
    | K = 75
    | L = 76
    | M = 77
    | N = 78
    | O = 79
    | P = 80
    | Q = 81
    | R = 82
    | S = 83
    | T = 84
    | U = 85
    | V = 86
    | W = 87
    | X = 88
    | Y = 89
    | Z = 90
    | LeftBracket = 91
    | Backslash = 92
    | RightBracket = 93
    | Grave = 96
    | Escape = 256
    | Enter = 257
    | Tab = 258
    | Backspace = 259
    | Insert = 260
    | Delete = 261
    | Right = 262
    | Left = 263
    | Down = 264
    | Up = 265
    | PageUp = 266
    | PageDown = 267
    | Home = 268
    | End = 269
    | CapsLock = 270
    | PrintScreen = 271
    | Pause = 272
    | F1 = 273
    | F2 = 274
    | F3 = 275
    | F4 = 276
    | F5 = 277
    | F6 = 278
    | F7 = 279
    | F8 = 280
    | F9 = 281
    | F10 = 282
    | F11 = 283
    | F12 = 284
    | Kp0 = 285
    | Kp1 = 286
    | Kp2 = 287
    | Kp3 = 288
    | Kp4 = 289
    | Kp5 = 290
    | Kp6 = 291
    | Kp7 = 292
    | Kp8 = 293
    | Kp9 = 294
    | KpDecimal = 295
    | KpDivide = 296
    | KpMultiply = 297
    | KpSubtract = 298
    | KpAdd = 299
    | KpEnter = 300
    | LeftShift = 301
    | LeftCtrl = 302
    | LeftAlt = 303
    | LeftSuper = 304
    | RightShift = 305
    | RightCtrl = 306
    | RightAlt = 307
    | RightSuper = 308
    | Menu = 309
    | Count = 310

type EventType =
    | None = 192
    | MouseMove = 193
    | MouseDown = 194
    | MouseUp = 195
    | MouseWheel = 196
    | MouseEnter = 197
    | MouseLeave = 198
    | KeyDown = 199
    | KeyUp = 200
    /// A character was typed. `codepoint` holds the Unicode scalar value.
    | Text = 201
    | FocusGained = 202
    | FocusLost = 203

/// Moments of a drag coming from another application (files from the file manager, text...).
type DropPhase =
    /// The pointer came over the target.
    | Enter = 224
    /// It moves over the target.
    | Move = 225
    /// It left the target without dropping.
    | Leave = 226
    /// The user dropped: `paths` and `text` hold what was dropped.
    | Dropped = 227

/// What the application that takes a drag does with it (Rdrag_begin_external): a bitmask of what is allowed, or the one done.
type DragOperation =
    /// Nothing was taken: dropped where nothing accepted it, or cancelled.
    | None = 0
    /// The target made a copy: the source keeps its data.
    | Copy = 1
    /// The target took the data: the source removes it (a file the file manager moved...).
    | Move = 2
    /// The target made a link, an alias or a shortcut to it.
    | Link = 4

/// What a finger does on a widget (Rwidget_set_touch_mode).
type TouchMode =
    /// The finger scrolls what scrolls under it, and is a mouse elsewhere (default).
    | Auto = 1152
    /// A finger moving on the widget always scrolls what contains it, even over a control that drags.
    | Scroll = 1153
    /// The finger is a mouse on the widget: pressing presses at once, moving drags, nothing scrolls.
    | Mouse = 1154
    /// Fingers are ignored on the widget (only its touch callback sees them): a surface for the pen.
    | None = 1155

type TouchPhase =
    /// A finger came down.
    | Down = 1168
    | Move = 1169
    /// The finger was lifted.
    | Up = 1170
    /// The system took the finger away (a gesture of its own, the window lost it): nothing must happen as for a lift.
    | Cancel = 1171

type PenPhase =
    /// The tip touched the screen.
    | Down = 1184
    /// The pen moves while touching.
    | Move = 1185
    /// The tip left the screen.
    | Up = 1186
    /// The pen moves near the screen without touching it.
    | Hover = 1187
    /// The pen went out of reach.
    | Leave = 1188

/// Buttons on the side of a pen (RPenEvent::buttons).
[<Flags>]
type PenButton =
    | Barrel = 1
    | Barrel2 = 2

type GesturePhase =
    /// A second finger came down (a touch screen), or the system recognized a gesture (a trackpad).
    | Begin = 1200
    | Update = 1201
    /// Fewer than two fingers remain, or the fingers left the trackpad (RGestureEvent::cancelled: the system took the gesture back).
    | End = 1202

/// What the fingers of a gesture do (RGestureEvent::kind).
type GestureKind =
    /// Two fingers that pinch, turn and move together: scale, rotation and pan.
    | Pinch = 1216
    /// Three or more fingers that move together on a trackpad: only the pan
    /// (scale stays 1). By default, a swipe across goes back or forward.
    | Swipe = 1217

/// Where the fingers of a gesture are (RGestureEvent::device).
type GestureDevice =
    /// On the screen: the library recognized the gesture.
    | Touchscreen = 1232
    /// On a trackpad: the system recognized the gesture; the fingers are not on the window (x, y is the pointer).
    | Trackpad = 1233

/// The looks. Each one comes dark and light.
///
/// Raven's looks are the default; the ones of the platforms imitate them
/// closely (their shapes, colors, sizes, states and motion), without using
/// their widgets. The looks of the platforms are opaque, except macOS Glass
/// (macOS 26), whose bars, menus and floating surfaces are glass as on the
/// system; the glass materials themselves (Rtheme_set_material) belong to
/// the glass looks of Raven.
type Look =
    /// Raven, flat and dense, for tools. The look at start.
    | RavenDark = 224
    | RavenLight = 225
    /// Raven in glass: controls are capsules of translucent glass that refract
    /// and blur what is behind them, catch the light on their rim and react
    /// to the pointer with short animations. Windows get a soft colored
    /// background unless they have their own (Rwindow_set_background,
    /// Rwindow_set_clear_color).
    | RavenGlassDark = 226
    | RavenGlassLight = 227
    /// High contrast, for low vision: pure black and white, yellow (or blue)
    /// focus and selection, thick borders, larger text (raven_accessibility.h,
    /// Raccessibility_set_high_contrast).
    | RavenHighContrastDark = 228
    | RavenHighContrastLight = 229
    /// Windows 11 (Fluent): its controls, its colors, the accent color the
    /// user chose (on Windows), the Segoe UI font when the system has it, and
    /// motion without bounce.
    | WindowsDark = 230
    | WindowsLight = 231
    /// macOS (Sequoia, Aqua): its controls, its colors, the accent color the
    /// user chose (on macOS), the San Francisco font when the system has it,
    /// no change under the pointer, and selections in the accent color.
    | MacosDark = 232
    | MacosLight = 233
    /// GNOME (libadwaita), the desktop of most Linux distributions: flat
    /// rounded controls, the accent and the font of the desktop (on Linux).
    | GnomeDark = 234
    | GnomeLight = 235
    /// The look of the platform the application runs on: Windows on Windows,
    /// macOS on macOS (macOS Glass from macOS 26 on), GNOME on Linux and the
    /// other systems.
    | NativeDark = 236
    | NativeLight = 237
    /// macOS 26 (Tahoe, Liquid Glass): the controls of macOS, larger and
    /// rounder, and glass where the system puts it, on what floats above the
    /// content: header bars and their buttons, menus, drop-down lists,
    /// tooltips, sheets; the knobs of sliders and switches turn into a lens
    /// of clear glass while they are held. The content itself (fields, lists,
    /// text) stays opaque. The accent color and the font of the system, on
    /// macOS.
    | MacosGlassDark = 238
    | MacosGlassLight = 239

/// @deprecated The built-in themes of Raven 0.2, now looks: R_THEME_DARK is
/// R_LOOK_RAVEN_DARK and so on, and Rtheme_apply is Rlook_set.
type Theme =
    /// Flat, dense themes for tools.
    | Dark = 224
    | Light = 225
    /// Glass themes: controls are capsules of translucent glass that refract
    /// and blur what is behind them, catch the light on their rim and react
    /// to the pointer with short animations. Windows get a soft colored
    /// background unless they have their own (Rwindow_set_background,
    /// Rwindow_set_clear_color).
    | GlassDark = 226
    | GlassLight = 227
    /// High contrast, for low vision: pure black and white, yellow (or blue)
    /// focus and selection, thick borders, larger text (raven_accessibility.h,
    /// Raccessibility_set_high_contrast).
    | HighContrastDark = 228
    | HighContrastLight = 229

/// What surfaces are made of, from the clearest to the most opaque. A theme
/// has one material for everything (Rtheme_set_material); any widget can be
/// given its own (Rwidget_set_material, Material="..." in XML).
///
/// The three glasses share the same anatomy (a tint over what is behind, a
/// rim that bends it and catches the light, a shadow) and differ by how much
/// they let through. Within one material, surfaces are also told apart by
/// their height above the window: bars lie flat, panels float a little,
/// controls a little more, menus and dialogs highest; each level has a
/// brighter rim and a deeper shadow than the one below.
type Material =
    /// Opaque: filled with the colors of the theme. The material of R_THEME_DARK and R_THEME_LIGHT.
    | Solid = 736
    /// Clear glass: what is behind stays sharp enough to be recognized, strongly bent at the rim.
    | Glass = 737
    /// Frosted glass: what is behind is blurred into soft colors. The material of the glass themes.
    | FrostedGlass = 738
    /// Frosted glass colored by the accent color of the theme (or of the widget): for what must stand out.
    | TintedGlass = 739
    /// Not a material: "the one of the theme". Removes the material given to a widget.
    | Default = 740

/// Color roles. The comment lists the widgets reading each role.
type ColorRole =
    /// Window clear color.
    | Window = 256
    /// Border background.
    | Panel = 257
    /// Border outline, list and input outlines.
    | Border = 258
    /// Text. Inherited by the children of the widget it is set on.
    | Text = 259
    | TextDisabled = 260
    | TextPlaceholder = 261
    /// Primary buttons, checked boxes, slider fill, progress fill.
    | Accent = 262
    | AccentHovered = 263
    | AccentPressed = 264
    /// Text and marks drawn on top of the accent color.
    | AccentText = 265
    /// Button, combo box, check box background.
    | Control = 266
    | ControlHovered = 267
    | ControlPressed = 268
    | ControlBorder = 269
    /// Text input, spin box, list and tree background.
    | Input = 270
    /// Keyboard focus outline.
    | Focus = 271
    /// Selected rows and selected text.
    | Selection = 272
    | RowHovered = 273
    /// Slider track, progress background, scrollbar track.
    | Track = 274
    /// Scrollbar thumb, slider handle.
    | Handle = 275
    | HandleHovered = 276
    | Separator = 277
    /// Menu bar, tab bar, expander header.
    | Header = 278
    | HeaderHovered = 279
    /// Active tab.
    | TabActive = 280
    /// Menus, combo box lists.
    | Popup = 281
    | PopupBorder = 282
    | Shadow = 283
    | Tooltip = 284
    | TooltipText = 285
    /// Track of a switch that is on.
    | Switch = 286
    /// What went well, what needs attention, what is wrong or destroys something (markers, badges, classes).
    | Success = 287
    | Warning = 288
    | Danger = 289
    /// Links of formatted text.
    | Link = 290
    /// Background of code in formatted text.
    | Code = 291
    /// The matches of a search in a text editor (usually see-through).
    | SearchMatch = 292
    /// The selected match of a search in a text editor.
    | SearchCurrent = 293
    /// Wavy underline of the misspelled words of a TextInput or a TextEditor (spell checking).
    | Spelling = 294
    /// Diff view: the background of an added line and of a removed line (see-through: the background shows).
    | DiffAdded = 295
    | DiffRemoved = 296
    /// Diff view: the words that changed inside an added line and inside a removed line, over the color of the line.
    | DiffAddedWord = 297
    | DiffRemovedWord = 298

/// Sizes, in logical units.
type Metric =
    | FontSize = 320
    | CornerRadius = 321
    | BorderWidth = 322
    /// Height of buttons, inputs, combo boxes, tabs, menu bars.
    | ControlHeight = 323
    /// Horizontal / vertical padding inside controls.
    | PaddingX = 324
    | PaddingY = 325
    /// Gap between an icon or a check mark and its text.
    | Spacing = 326
    | ScrollbarSize = 327
    /// Height of list, tree and menu rows.
    | RowHeight = 328
    /// Indentation per tree level.
    | Indent = 329
    | SplitterSize = 330
    | CheckSize = 331
    | SliderHandleSize = 332
    /// Corner radius of menus, drop-down lists and tooltips.
    | PopupRadius = 333
    /// The glass of the theme: each one multiplies what the material gives,
    /// 1 = unchanged. Frost (how much is blurred), refraction (how far the rim
    /// bends what is behind), saturation (of what is seen through), rim (the
    /// light it catches) and shadow (the one it drops).
    | GlassFrost = 334
    | GlassRefraction = 335
    | GlassSaturation = 336
    | GlassRim = 337
    | GlassShadow = 338
    /// Radius of the blur of a BackgroundBlur that was not given one.
    | BlurRadius = 339

/// The styles of a font (Rfont_get_variant).
type FontStyle =
    | Regular = 1056
    | Bold = 1057
    | Italic = 1058
    | BoldItalic = 1059

type FilterType =
    | Linear = 704
    /// No smoothing: keeps pixel art sharp.
    | Nearest = 705
    /// Smooth, with mipmaps: an image shown much smaller than its size stays
    /// clean instead of shimmering, for a third more GPU memory. The default
    /// of the textures made from image files (Rtexture_create...). Backends
    /// without mipmaps treat it as R_FILTER_LINEAR.
    | Mipmap = 706

type WidgetType =
    /// Stacks children top to bottom. Slate: SVerticalBox.
    | Vbox = 512
    /// Stacks children left to right. Slate: SHorizontalBox.
    | Hbox = 513
    /// Rows and columns with spans and fill coefficients. Slate: SGridPanel.
    | Grid = 514
    /// Grid whose cells all have the same size. Slate: SUniformGridPanel.
    | UniformGrid = 515
    /// Draws children on top of each other. Slate: SOverlay.
    | Overlay = 516
    /// One child with a background, an outline and inner padding. Slate: SBorder.
    | Border = 517
    /// One child with size constraints or a fixed aspect ratio. Slate: SBox.
    | SizeBox = 518
    /// Empty space. Slate: SSpacer.
    | Spacer = 519
    /// Scrollable stack of children. Slate: SScrollBox.
    | ScrollBox = 520
    /// Children separated by draggable handles. Slate: SSplitter.
    | Splitter = 521
    /// Flows children and wraps to the next line. Slate: SWrapBox.
    | WrapBox = 522
    /// Children placed with anchors and offsets. Slate: SConstraintCanvas.
    | Canvas = 523
    /// Shows one child at a time. Slate: SWidgetSwitcher.
    | Switcher = 524
    /// Tab bar + one page per child.
    | TabView = 525
    /// Collapsible header + one child. Slate: SExpandableArea.
    | Expander = 526
    | Label = 527
    | Button = 528
    | Checkbox = 529
    | Slider = 530
    | Progressbar = 531
    | Image = 532
    | TextInput = 533
    | SpinBox = 534
    | ComboBox = 535
    | Separator = 536
    | ListView = 537
    | TreeView = 538
    | MenuBar = 539
    | Menu = 540
    | MenuItem = 541
    /// Area showing content rendered by the application.
    | Viewport = 542
    /// Widget painted and measured by application callbacks.
    | Custom = 543
    /// Multi-line text editor.
    | TextEditor = 544
    /// Title bar of a window with a custom header, holding any widget.
    | HeaderBar = 545
    /// Panels docked side by side or behind tabs, that the user rearranges.
    | DockArea = 546
    /// A capsule that unfolds into a panel, at the top of a window.
    | Island = 547
    /// Explorer of the files of the computer.
    | FileBrowser = 548
    /// One child over a blurred view of what is behind it.
    | BackgroundBlur = 549
    /// Chooses a color: hue, saturation, value, opacity, by hand or by numbers.
    | ColorPicker = 550
    /// Tracks of clips and keys along a time ruler.
    | Timeline = 551
    /// Nodes linked by wires, on a canvas that pans and zooms.
    | NodeGraph = 552
    /// Grid of tiles (an icon over a name), virtualized. Slate: STileView.
    | TileView = 553
    /// Blocks that snap into each other, in the style of Scratch.
    | BlockEditor = 554
    /// Rows of cells under columns that can be resized and sorted, virtualized.
    | Table = 555
    /// A date, chosen in a calendar that drops down.
    | DatePicker = 556
    /// A time of the day: hours, minutes, optionally seconds.
    | TimePicker = 557
    /// A short message that rises for a few seconds, with an optional action ("Undo").
    | Toast = 558
    /// The path to the current place: links separated by chevrons.
    | Breadcrumb = 559
    /// A score shown and chosen with stars.
    | Rating = 560
    /// Page numbers with previous and next.
    | Pagination = 561
    /// Curves of X / Y data: legend, line styles, markers, log axes, a second X and Y axis, pan and zoom.
    | Plot = 562
    /// The pages of a PDF document, scrolled and zoomed (drawn by PDFium, loaded at run time).
    | PdfView = 563
    /// The charts of dashboards: pie, donut, gauge, heatmap, sparkline (RChartKind).
    | Chart = 564
    /// A map of slippy-map tiles given by the application (or read from files): panned, zoomed, with markers.
    | MapView = 565
    /// Pages shown one at a time and swiped (a page view), with dots and arrows.
    | Carousel = 566
    /// A web page shown by the engine of the system (WKWebView, WebView2) in a view kept over the widget.
    | SystemWebView = 567
    /// The differences between two texts or a patch: unified or side by side, folded, virtualized (raven_tools.h).
    | DiffView = 568
    /// A diagram written in Mermaid: flowchart, sequence, state, pie (raven_tools.h).
    | MermaidView = 569
    /// A Table whose rows nest (files and folders): a hierarchy with columns, stored or virtual (raven_controls.h).
    | TreeTable = 570
    /// Styled text edited: paragraphs, titles, lists, quotes, code; bold, italic, links; Markdown and HTML (raven_text_editor.h).
    | RichTextEditor = 571
    /// The picture of a media player, with controls (raven_controls.h, VIDEO AND SOUND).
    | VideoView = 572
    /// A Lottie animation (Bodymovin JSON from After Effects or LottieFiles), played (raven_controls.h).
    | LottieView = 573

type HAlign =
    | Fill = 576
    | Left = 577
    | Center = 578
    | Right = 579

type VAlign =
    | Fill = 592
    | Top = 593
    | Center = 594
    | Bottom = 595

type Visibility =
    /// Drawn and laid out.
    | Visible = 608
    /// Not drawn, but still takes its space in the layout.
    | Hidden = 609
    /// Not drawn and takes no space.
    | Collapsed = 610

/// How a widget arrives. A transition animates what the widget and its
/// children draw; the layout is not affected, the widget is in place from the
/// first frame for its neighbours and for the mouse.
type Transition =
    | None = 768
    /// Becomes opaque.
    | Fade = 769
    /// Grows from a smaller size and bounces a little past its own.
    | Pop = 770
    /// Shrinks from a larger size.
    | Zoom = 771
    /// Flies in from below / above / the right / the left, and settles with a bounce.
    | FlyUp = 772
    | FlyDown = 773
    | FlyLeft = 774
    | FlyRight = 775
    /// Falls from above, squashes on landing and wobbles.
    | Drop = 776
    /// Short slide from the right / from the left, without bounce: pages that replace one another.
    | SlideLeft = 777
    | SlideRight = 778

type Orientation =
    | Horizontal = 624
    | Vertical = 625

/// The looks of a R_WIDGET_BACKGROUND_BLUR. The first three are drawn by
/// Raven from what the window shows behind the widget; the last one is the
/// blur of the OS, which sees what is behind the window itself.
type BlurStyle =
    /// What is behind, out of focus, and nothing else (a Gaussian blur).
    | Plain = 1088
    /// Frosted: blurred, its colors a little stronger, under a veil of the
    /// panel color of the theme, a fine grain and a hairline. The default.
    | Frosted = 1089
    /// Glass: a slab that bends what is behind at its rim and catches the
    /// light, as the glass materials do (RMaterial); the radius says how
    /// frosted it is.
    | Glass = 1090
    /// Native: the widget opens the window there, and what shows is what the
    /// OS puts behind the window (Rwindow_set_backdrop: the blurred desktop,
    /// acrylic, mica), under a light veil. It needs a window created with
    /// R_WINDOW_TRANSPARENT that the OS could make see-through; anywhere
    /// else it is drawn as R_BLUR_FROSTED. The radius is the one of the OS.
    | Native = 1091

type Direction =
    /// A widget: the direction of its parent (the default).
    | Inherit = 0
    | Ltr = 1824
    | Rtl = 1825
    /// The windows: the direction of the language.
    | Auto = 1826

type TextAlign =
    | Left = 640
    | Center = 641
    | Right = 642

type ToastKind =
    /// A neutral message (the accent of the theme).
    | Info = 1248
    | Success = 1249
    | Warning = 1250
    | Error = 1251

/// What a Toast does with a message that comes while another one is shown.
type ToastQueue =
    /// The new message takes the place of the one shown (the default).
    | Replace = 1280
    /// The messages are shown one after the other, each for its own time.
    | Sequence = 1281
    /// Up to Rtoast_set_max_visible messages are shown at once, one above the other; the others wait.
    | Stack = 1282

type ButtonStyle =
    /// Filled with R_COLOR_CONTROL.
    | Default = 656
    /// Filled with R_COLOR_ACCENT.
    | Primary = 657
    /// No background until hovered (toolbars).
    | Flat = 658

type CheckboxStyle =
    | Check = 672
    /// Round mark. Checking one unchecks the other radio boxes of the same parent.
    | Radio = 673
    /// On / off switch.
    | Switch = 674

type Stretch =
    /// Stretches the image to the widget, ignoring its aspect ratio.
    | Fill = 688
    /// Largest size that fits entirely, keeping the aspect ratio.
    | Fit = 689
    /// Smallest size that covers the widget, keeping the aspect ratio (cropped).
    | Cover = 690
    /// Original size, centered.
    | None = 691

/// The axes of a Plot.
type PlotAxis =
    /// The horizontal axis under the data.
    | X = 1312
    /// The vertical axis on the left.
    | Y = 1313
    /// A second horizontal axis, over the data: shown when a series or a drag line uses it.
    | X2 = 1314
    /// A second vertical axis, on the right: shown when a series or a drag line uses it.
    | Y2 = 1315

/// How a PdfView sizes its pages.
type PdfFit =
    /// The widest page fills the width of the view (default).
    | Width = 1472
    /// The largest page fits whole in the view.
    | Page = 1473
    /// The zoom of Rpdf_view_set_zoom; zooming with the wheel or the keys switches to it.
    | None = 1474

/// What a PdfView holds.
type PdfStatus =
    /// No document.
    | Empty = 1488
    /// A document is shown.
    | Loaded = 1489
    /// The document needs a password, or the one given is wrong: load it again with one.
    | NeedsPassword = 1490
    /// The file could not be read, or is not a PDF document.
    | Error = 1491
    /// The PDFium library was not found (see Rpdf_is_available).
    | Unavailable = 1492

/// The fonts of a PDF document (Rpdf_document_set_font): those of Raven, then the ones added (2, 3...).
type PdfFont =
    /// Roboto, the font of the interface of Raven.
    | Sans = 0
    /// Roboto Mono.
    | Mono = 1

/// How a shape of a PDF document is painted: a bitmask.
[<Flags>]
type PdfPaint =
    /// Filled with the fill color.
    | Fill = 1
    /// Outlined with the stroke color and the line width.
    | Stroke = 2

/// A bitmask of styles of the text of a PDF document.
[<Flags>]
type PdfTextStyle =
    | Bold = 1
    | Italic = 2
    | Underline = 4

[<Flags>]
type PdfPrintFlags =
    /// No dialog: printed at once on the printer named, else the default one.
    | Dialog = 1

/// Where a tile of a MapView stands (Rmap_view_get_tile_state).
type MapTileState =
    /// Not in the view's cache: never asked for, no longer wanted, or evicted.
    | None = 1536
    /// Asked for (the tile callback was called, or the file is being read): waiting for its pixels.
    | Pending = 1537
    /// Its pixels are in the cache.
    | Loaded = 1538
    /// The application said it has none (Rmap_view_set_tile_failed), or its file could not be read.
    | Failed = 1539

/// How an axis of a Plot spreads its values.
type PlotScale =
    | Linear = 1328
    /// Powers of ten at even distances; only values above zero are shown.
    | Log = 1329
    /// Symmetric logarithm: linear between -t and t (Rplot_set_axis_linear_threshold,
    /// 1 by default), logarithmic beyond on both sides: shows zero and the
    /// negative values a logarithm cannot.
    | Symlog = 1330

/// How the line of a series of a Plot is drawn.
type PlotLine =
    | Solid = 1344
    | Dashed = 1345
    | Dotted = 1346
    | DashDot = 1347
    /// No line: only the markers (a scatter plot).
    | None = 1348

/// The mark drawn on each point of a series of a Plot.
type PlotMarker =
    | None = 1360
    | Circle = 1361
    | Square = 1362
    | Diamond = 1363
    | TriangleUp = 1364
    | TriangleDown = 1365
    | Cross = 1366
    | Plus = 1367
    | Asterisk = 1368

/// Where the legend of a Plot is.
type PlotLegend =
    | Hidden = 1376
    | TopLeft = 1377
    | Top = 1378
    | TopRight = 1379
    | Right = 1380
    | BottomRight = 1381
    | Bottom = 1382
    | BottomLeft = 1383
    | Left = 1384
    /// To the right of the data, outside it.
    | Outside = 1385

/// What a Chart draws.
type ChartKind =
    /// Slices of a whole, as parts of a disc (the default).
    | Pie = 1424
    /// Slices of a whole, as parts of a ring; its middle shows the total, or the slice under the pointer.
    | Donut = 1425
    /// One value within a range, on an arc; bands color parts of the range.
    | Gauge = 1426
    /// A grid of values, each cell colored from the low color to the high one.
    | Heatmap = 1427
    /// A small line of values without axes, to sit in a tile or a cell of a table.
    | Sparkline = 1428

/// What happens in a SystemWebView (Rsystem_web_view_set_event_callback).
type SystemWebViewEvent =
    /// The view shows another address (Rsystem_web_view_get_url).
    | Navigated = 2960
    /// The title of the page changed (Rsystem_web_view_get_title).
    | Title = 2961
    /// A page starts loading.
    | Loading = 2962
    /// The page and what it refers to are loaded.
    | Loaded = 2963
    /// The page could not be loaded, or the engine showing it stopped (Rsystem_web_view_get_error).
    | Failed = 2964

/// Where a media player is (Rmedia_player_get_state).
type MediaState =
    /// Nothing is loaded.
    | Empty = 3280
    /// A file or an address is being opened: its duration and its size are not known yet.
    | Loading = 3281
    /// Loaded and still: paused, stopped, or loaded without being played.
    | Paused = 3282
    | Playing = 3283
    /// It played to its end (without Loop); Rmedia_player_play starts it again.
    | Ended = 3284
    /// It cannot be played (Rmedia_player_get_error).
    | Error = 3285

/// What a media player tells (Rmedia_player_set_event_callback).
type MediaEvent =
    /// The state changed (Rmedia_player_get_state).
    | State = 3288
    /// It is opened: its duration, the size of its picture and its tracks are known.
    | Loaded = 3289
    /// The position moved: about four times a second while it plays, and after a seek.
    | Time = 3290
    /// It played to its end. With Loop it starts again instead, and this is not sent.
    | Ended = 3291
    /// It cannot be played: a missing file, a format the system does not read... (Rmedia_player_get_error).
    | Error = 3292

/// What happened to the playback of a LottieView (RLottieCallback).
type LottieEvent =
    /// It played to the end of its segment (to its start, played backwards) and stopped there.
    | Complete = 3712
    /// It reached the end of its segment and starts it again (Loop).
    | Loop = 3713

/// How the rows of a Table are selected (Rtable_set_selection_mode).
type TableSelectionMode =
    /// One row at a time (the default).
    | Single = 3008
    /// Any number of rows: Ctrl/Cmd+click, Shift+click, Shift+arrows, Space, Ctrl/Cmd+A.
    | Multiple = 3009
    /// The user selects nothing (the rows are only shown; cells may still be edited and checked).
    | None = 3010

/// What the cells of a column show (Rtable_set_column_kind).
type TableColumnKind =
    /// Their text (the default).
    | Text = 3024
    /// A check box, checked when the text is "1", "true" or "yes". The user
    /// toggles it with a click or Space unless the column is made not
    /// editable; the cell edited callback is then called with "1" or "0".
    | Check = 3025
    /// A progress bar, from a number 0..1 or a percentage ("45%"); an empty cell shows nothing.
    | Progress = 3026

/// What a DatePicker chooses (SelectionMode="Single|Range" in XML).
type DateSelectionMode =
    /// One date (the default): Rdate_picker_get_date.
    | Single = 3328
    /// A first and a last day: Rdate_picker_get_selection.
    | Range = 3329

/// Shorthands of Rtext_editor_set_language for two languages.
type Syntax =
    | None = 832
    | Xml = 833
    | C = 834

[<Flags>]
type LanguageFlags =
    /// Tags and attributes instead of code: XML, HTML. The words and the comments of the description are not used.
    | Markup = 1
    /// Selectors, properties and values: CSS.
    | StyleSheet = 2
    /// A block comment may hold another one (Rust).
    | NestedComments = 4
    /// Between single quotes there is one character; any other single quote is not a text (C, Java, Rust).
    | CharLiterals = 8
    /// A line that ends with ':' indents the next one (Python).
    | IndentOnColon = 16
    /// The words of the language are recognized whatever their case.
    | IgnoreCase = 32
    /// Markup that holds JavaScript in script elements and CSS in style elements (HTML).
    | Embeds = 64
    /// Formatted text written in Markdown: titles, strong and emphasized
    /// text, code, links, lists. The editor shows the text as it is written,
    /// marks included, with strong text in bold, emphasized text in italic
    /// and titles in bold: what will be formatted is seen while typing.
    | FormattedText = 128

/// What a part of the text is, for the language of the editor (Rtext_editor_get_token).
type Token =
    | Text = 928
    | Comment = 929
    | String = 930
    | Number = 931
    | Keyword = 932
    /// A type, or a name that is always there.
    | Type = 933
    /// A name followed by an opening parenthesis.
    | Function = 934
    /// The name of an element, in markup and in the selectors of a style sheet.
    | Tag = 935
    /// The name of an attribute (markup), of a class or of a property (style sheets), of a key (JSON).
    | Attribute = 936
    | Punctuation = 937
    /// A line for the preprocessor, an annotation, a declaration of a document.
    | Directive = 938
    /// Formatted text (the Markdown language): a title, strong text, emphasized text, a link.
    | Heading = 939
    | Strong = 940
    | Emphasis = 941
    | Link = 942

/// Options of a search (Rtext_editor_set_search), a bitmask.
[<Flags>]
type SearchFlags =
    /// Upper and lower case differ. Without it the case is ignored, for the
    /// letters of ASCII, Latin-1, the Latin letters of Unicode, Greek,
    /// Cyrillic and Armenian.
    | MatchCase = 1
    /// A match is a whole word: "for" does not find the start of "format".
    | WholeWord = 2
    /// The query is a regular expression: . [a-z] [^a-z] \d \w \s \b ^ $
    /// (...) (?:...) a|b * + ? {n,m}, and lazy with a ? after. No back
    /// reference inside the expression and no look-around: in exchange, the
    /// time of a search only grows with the text, whatever the expression.
    /// A match is never empty. In the replacement, $1 to $9 are the groups,
    /// $0 the whole match, $$ a dollar, \n a line break, \t a tab.
    | Regex = 4

/// What a marker says about the text it underlines.
type MarkerKind =
    | Error = 848
    | Warning = 849
    | Info = 850

/// Looks of text: a bitmask.
[<Flags>]
type RichTextStyle =
    | Bold = 1
    | Italic = 2
    | Underline = 4
    | Strikethrough = 8
    /// Inline code: a monospace font on a tile.
    | Code = 16
    /// Only in what Rrich_text_editor_get_style returns: the text is a link (Rrich_text_editor_set_link sets it).
    | Link = 32

/// Kinds of paragraphs.
type RichTextBlock =
    | Paragraph = 3264
    | Heading1 = 3265
    | Heading2 = 3266
    | Heading3 = 3267
    /// An item of a bulleted list.
    | BulletList = 3268
    /// An item of a numbered list: numbered 1, 2, 3... in its list and its level.
    | NumberedList = 3269
    | Quote = 3270
    /// A line of a block of code: monospace, kept as typed, no looks.
    | CodeBlock = 3271

/// Buttons of a header bar.
[<Flags>]
type HeaderButtons =
    | NoButtons = 0
    | Close = 1
    | Minimize = 2
    | Maximize = 4
    | AllButtons = 7

/// A progress bar on the icon of the application (Rwindow_set_taskbar_progress).
type TaskbarProgress =
    | None = 1952
    | Normal = 1953
    /// Shown as paused (yellow on Windows).
    | Paused = 1954
    /// Shown as failed (red on Windows).
    | Error = 1955
    /// Something goes on, without knowing how far it is.
    | Indeterminate = 1956

/// Where a panel goes in a dock area, relative to another panel or to the whole area.
type DockSide =
    | Left = 864
    | Right = 865
    | Top = 866
    | Bottom = 867
    /// Behind the same tabs as the other panel.
    | Tab = 868

type DockFloatMode =
    | Window = 0
    | InWindow = 1

type VisualPreset =
    /// The look of the theme of the window: its platform, dark or light.
    | Auto = 1296
    /// Cards with soft shadows, few lines (follows dark or light).
    | Modern = 1297
    /// Headers in gradients, a grid of lines, thick links that glow; pins of the type "exec" are arrows.
    | Blueprint = 1298
    /// Compact nodes, flat headers in muted colors, thin links.
    | Blender = 1299
    /// Almost black, outlines and links of light.
    | Neon = 1300

/// What an item of a timeline is.
type TimelineItem =
    | None = 1120
    | Clip = 1121
    | Key = 1122
    | Marker = 1123

type BlockShape =
    /// A step: snaps under another one, others snap under it.
    | Statement = 1792
    /// Starts a script ("when the game starts"): nothing goes above it.
    | Hat = 1793
    /// Ends a script ("stop"): nothing goes under it.
    | Cap = 1794
    /// Wraps stacks in its mouths ("repeat", "if ... else").
    | C = 1795
    /// A rounded value that goes into a slot.
    | Reporter = 1796
    /// A hexagonal condition that goes into a %b slot (or a %r one).
    | Boolean = 1797

type BlockPlace =
    | Next = 1808
    | Body = 1809
    | Input = 1810

type DiffViewMode =
    /// One column: the removed lines, then the added lines, between the lines kept.
    | Unified = 3152
    /// Two columns: the left text and the right text side by side, aligned.
    | Split = 3153

type DiffSide =
    /// The text before (the old one, "a/", the lines removed).
    | Left = 3156
    /// The text after (the new one, "b/", the lines added).
    | Right = 3157

type DiffRowKind =
    /// A line that is on both sides.
    | Same = 3160
    /// A line of the left text only.
    | Removed = 3161
    /// A line of the right text only.
    | Added = 3162
    /// Split mode: a removed line facing the added line that replaces it.
    | Changed = 3163
    /// Unchanged lines folded away ("12 unchanged lines"); Rdiff_view_expand shows them.
    | Fold = 3164
    /// A patch: the header of a hunk ("@@ -12,7 +12,8 @@ main").
    | Hunk = 3165
    /// A patch: the names of a file.
    | File = 3166
    /// A note attached to the line above it (Rdiff_view_add_annotation).
    | Note = 3167

/// How lines are compared (Rdiff_view_set_flags, Rdiff_unified).
[<Flags>]
type DiffFlags =
    /// Spaces and tabs at the end of a line (and a carriage return) do not count.
    | TrailingSpace = 1
    /// No space or tab counts, wherever it is.
    | Space = 2
    /// Upper and lower case letters are the same (A to Z).
    | Case = 4

type MermaidKind =
    /// No diagram: the text is empty, or could not be read (Rmermaid_view_get_error).
    | None = 3312
    | Flowchart = 3313
    | Sequence = 3314
    | State = 3315
    | Pie = 3316

type MermaidFit =
    /// Scaled down to the width of the widget, never up (the default).
    | Width = 3320
    /// Its own size (times the zoom); put it in a ScrollBox to scroll.
    | None = 3321
    /// Scaled up or down to fill the widget, its proportions kept.
    | Contain = 3322

/// How much a notification of the system asks for attention (Rnotification_show).
type NotificationUrgency =
    /// No sound; may only go to the list of notifications.
    | Low = 1264
    | Normal = 1265
    /// Stays until the user dismisses it, where the system allows it.
    | Critical = 1266

/// What happened to a notification (Rnotification_set_callback).
type NotificationEvent =
    /// The user clicked the notification itself (not one of its buttons).
    | Activated = 3104
    /// The user clicked one of its buttons: `action` is the id of that button.
    | ActionInvoked = 3105
    /// It went away without being clicked: closed by the user, or its time ran out (where the system tells).
    | Dismissed = 3106

/// What the notifications of the system can do here (Rnotification_supports).
[<Flags>]
type NotificationFeature =
    /// Buttons (RNotificationDesc::actions).
    | Actions = 1
    /// A notification shown again with the same tag replaces the first one.
    | Replace = 2
    /// Rnotification_close takes a notification away.
    | Close = 4
    /// An image beside the text (RNotificationDesc::icon).
    | Icon = 8
    /// A click on the notification is reported (R_NOTIFICATION_ACTIVATED).
    | Activated = 16
    /// Its dismissal is reported (R_NOTIFICATION_DISMISSED).
    | Dismissed = 32

[<Flags>]
type FileDialogFlags =
    /// Several files can be chosen (Rfile_dialog_open): see Rfile_dialog_get_result.
    | Multiple = 1
    /// Never the dialog of the OS: the file browser of Raven, in a dialog of the parent window.
    | Raven = 2
    | ShowHidden = 4

type FileBrowserMode =
    /// Choose an existing file.
    | Open = 896
    /// Choose where to save: a name is typed; an existing file must be confirmed.
    | Save = 897
    /// Choose a folder.
    | Folder = 898

type MessageButtons =
    | Ok = 912
    | OkCancel = 913
    | YesNo = 914
    | YesNoCancel = 915

type MessageResult =
    /// Dismissed (Escape), or the Cancel button.
    | Cancel = 0
    | Ok = 1
    | Yes = 2
    | No = 3

/// What the application may be allowed to use (Rpermission_request).
type Permission =
    | Camera = 3072
    /// Notifications of the system (Rnotification_show).
    | Notifications = 3073
    /// Reading the whole photo library. Rphoto_pick needs none: the system's picker gives only what the user chose.
    | Photos = 3074
    | Microphone = 3075
    /// The location of the device while the application is in use.
    | Location = 3076

/// What the user answered, or would be asked (Rpermission_get_status).
type PermissionStatus =
    /// There is nothing to ask for here: the platform has no such permission,
    /// or Raven cannot ask for it on this platform. Whether the service itself
    /// exists is told by its own function (Rcamera_is_available,
    /// Rnotification_is_supported).
    | Unsupported = 3088
    /// Not asked yet: Rpermission_request shows the question of the system.
    | NotAsked = 3089
    /// Allowed (also where the system asks nothing: notifications on Windows and Linux).
    | Granted = 3090
    /// Allowed in part: some photos only (iOS, Android 14), quiet notifications (iOS provisional), the approximate location only.
    | Limited = 3091
    /// Refused, and the system may ask again (Android, after a first refusal).
    | Denied = 3092
    /// Refused for good, or not the user's to give (parental controls, a
    /// profile of the company): the system shows no question any more, only
    /// its Settings can change it (Rpermission_open_settings).
    | Blocked = 3093

/// How a request of a picker, the camera or a share sheet ended.
type DeviceResult =
    /// Done: the files were chosen, the photo taken, the file saved, the sheet shown.
    | Done = 3104
    /// The user closed the screen of the system without choosing.
    | Cancelled = 3105
    /// A permission it needs was refused (Rcamera_take_photo: the camera).
    | Denied = 3106
    /// The platform does not have this service.
    | Unsupported = 3107
    /// Another screen of the system is still open: one at a time.
    | Busy = 3108
    /// The system reported an error (also reported as an R_ERROR_PLATFORM warning).
    | Failed = 3109

/// A short vibration that answers a touch (Rhaptic_play).
type Haptic =
    /// Impacts: something touched, snapped, landed.
    | Light = 3120
    | Medium = 3121
    | Heavy = 3122
    /// The selection moved (a picker wheel, a switch, a segmented control).
    | Selection = 3123
    /// The outcome of an action.
    | Success = 3124
    | Warning = 3125
    | Error = 3126

/// Which request an answer given after a restart was for (Rdevice_set_restored_callback).
type DeviceRequest =
    /// Rfile_open_async.
    | OpenFiles = 3152
    /// Rfile_save_async, Rfile_export_async.
    | SaveFile = 3153
    /// Rfile_select_folder_async.
    | SelectFolder = 3154
    /// Rcamera_take_photo.
    | TakePhoto = 3155
    /// Rphoto_pick.
    | PickPhotos = 3156

/// How a spring moves. Animations in Raven are springs, as on iOS: a value is
/// pulled toward its target and may run past it before settling, which is what
/// makes a control feel alive rather than mechanical.
type Motion =
    /// Fast, no bounce: hover, highlights.
    | Snappy = 800
    /// Slower, no bounce: scrolling, fades, sizes.
    | Smooth = 801
    /// Runs a little past the target and comes back: switches, popups, pressed buttons.
    | Bouncy = 802
    /// Swings several times around the target: things that fly in or get dropped.
    | Wobbly = 803

/// The effects that come with Raven (Reffect_get).
type Effect =
    /// Soft lights that drift slowly: color, color2; params: speed, scale, intensity, -. Animated.
    | Aurora = 2880
    /// A band of light that sweeps across (loading placeholders): color = base, color2 = light; params: speed, width, angle, -. Animated.
    | Shimmer = 2881
    /// A glowing edge whose colors run around the shape: color, color2; params: speed, width, glow, -. Animated.
    | Neon = 2882
    /// Rings that ripple what is behind, like water (reads the backdrop): color = tint; params: speed, strength, density, center x (0..1). Animated.
    | Ripple = 2883
    /// Bands of color that flow into each other: color, color2; params: speed, scale, contrast, -. Animated.
    | Plasma = 2884
    /// A gradient with the fine grain of film: color (top left) to color2 (bottom right); params: grain, angle, -, -. Animated grain.
    | Grain = 2885
    /// A soft light that follows a point: color = light, color2 = background; params: x, y (0..1), radius (0..1), -.
    | Spotlight = 2886
    /// Four colors blended across the surface, slowly moving: color, color2 and their mix; params: speed, -, -, -. Animated.
    | Mesh = 2887

/// Flags of Rshader_create.
[<Flags>]
type ShaderFlags =
    /// The effect reads what is drawn behind it (raven_backdrop, raven_backdrop_blur).
    | Backdrop = 1
    /// The effect changes with time: the window keeps drawing frames while it is shown.
    | Animated = 2

/// The kind of value an attribute takes.
type XmlValueType =
    | Text = 960
    /// "true" or "false".
    | Bool = 961
    | Number = 962
    /// One of the words of `choices`.
    | Choice = 963
    /// "#RGB", "#RRGGBB", "#RRGGBBAA", or a name: white, black, red, transparent...
    | Color = 964
    /// The name of an action (Raction_bind).
    | Action = 965
    /// The path of a file.
    | File = 966
    /// Several numbers separated by commas: "8,4", "0,0,1,1".
    | Numbers = 967
    /// Texts separated by '|': "One|Two|Three".
    | List = 968

/// How the hours of a time are shown.
type Clock =
    /// As the locale does (Rlocale_uses_12_hour_clock).
    | Auto = 3120
    /// 1 to 12, with AM and PM.
    | Value12Hour = 3121
    /// 0 to 23.
    | Value24Hour = 3122

type ColorFilter =
    | None = 1856
    /// Corrections: the colors that cannot be told apart are moved to colors that can.
    | Protanopia = 1857
    | Deuteranopia = 1858
    | Tritanopia = 1859
    | Grayscale = 1860
    | Invert = 1861
    /// Simulations, to see an interface as the color blind see it.
    | SimulateProtanopia = 1862
    | SimulateDeuteranopia = 1863
    | SimulateTritanopia = 1864
    | SimulateAchromatopsia = 1865

type AccessibleRole =
    /// The role of the type of the widget (the default).
    | Auto = 0
    /// Not exposed: its children are seen as the children of its parent.
    | None = 1888
    | Window = 1889
    | Group = 1890
    | Text = 1891
    | Heading = 1892
    | Link = 1893
    | Button = 1894
    | ToggleButton = 1895
    | Checkbox = 1896
    | RadioButton = 1897
    | Slider = 1898
    | ProgressBar = 1899
    | SpinButton = 1900
    | TextField = 1901
    | Document = 1902
    | ComboBox = 1903
    | List = 1904
    | ListItem = 1905
    | Tree = 1906
    | TreeItem = 1907
    | Table = 1908
    | MenuBar = 1909
    | Menu = 1910
    | MenuItem = 1911
    | TabList = 1912
    | Tab = 1913
    | TabPanel = 1914
    | Toolbar = 1915
    | StatusBar = 1916
    | Dialog = 1917
    | Alert = 1918
    | Image = 1919
    | Canvas = 1920
    | Separator = 1921
    | ScrollBar = 1922
    | Pane = 1923

/// What a request of a service of the device asks the application for (RHostServiceRequest).
type HostService =
    /// Files to read (Rfile_open_async): `filters`, `flags` (R_FILE_DIALOG_MULTIPLE).
    | OpenFiles = 3136
    /// Save `data` / `size`, or the file `path` when data is NULL, as `file_name` (Rfile_save_async, Rfile_export_async).
    | SaveFile = 3137
    /// A folder (Rfile_select_folder_async).
    | SelectFolder = 3138
    /// A photo from the camera (Rcamera_take_photo); camera permission already asked.
    | TakePhoto = 3139
    /// Up to `max_count` photos (0: no limit) from the library (Rphoto_pick).
    | PickPhotos = 3140
    /// The share sheet: `text` and / or the file `path` (`mime_type`), pointing at `anchor_*` (Rshare_show).
    | Share = 3141

type GoldenStatus =
    /// The capture matches the golden.
    | Match = 2976
    /// RAVEN_UPDATE_GOLDENS=1: the capture was written as the golden.
    | Updated = 2977
    /// Too many pixels differ: NAME.actual.png and NAME.diff.png were written.
    | Mismatch = 2978
    /// The capture and the golden do not have the same size: NAME.actual.png was written.
    | SizeMismatch = 2979
    /// There is no golden yet: NAME.actual.png was written (run with RAVEN_UPDATE_GOLDENS=1 to keep it).
    | Missing = 2980
    /// The window could not be captured, or a file could not be read or written.
    | Failed = 2981

/// ErrorCode, including values newer headers may add.
[<System.Diagnostics.DebuggerDisplay("{ToString()}")>]
type ErrorCode =
    | Known of Error
    | Unknown of int
    override this.ToString() =
        match this with
        | Known value -> "Known(" + value.ToString() + ")"
        | Unknown value -> "Unknown(" + value.ToString() + ")"

[<CompilationRepresentation(CompilationRepresentationFlags.ModuleSuffix)>]
module ErrorCode =
    let ofInt (value: int) : ErrorCode =
        match value with
        | 112 -> Known Error.NoError
        | 113 -> Known Error.ErrorInvalidId
        | 114 -> Known Error.ErrorInvalidEnum
        | 115 -> Known Error.ErrorInvalidValue
        | 116 -> Known Error.ErrorInvalidOperation
        | 117 -> Known Error.ErrorBackend
        | 118 -> Known Error.ErrorPlatform
        | 119 -> Known Error.ErrorOutOfMemory
        | 120 -> Known Error.ErrorInvalidFileFormat
        | 121 -> Known Error.ErrorFileNotFound
        | 122 -> Known Error.ErrorXml
        | 123 -> Known Error.ErrorWrongThread
        | 124 -> Known Error.ErrorScript
        | value -> Unknown value

    let toInt (value: ErrorCode) : int =
        match value with
        | Known known -> int known
        | Unknown value -> value

/// ErrorSeverity, including values newer headers may add.
[<System.Diagnostics.DebuggerDisplay("{ToString()}")>]
type ErrorSeverity =
    | Known of Severity
    | Unknown of int
    override this.ToString() =
        match this with
        | Known value -> "Known(" + value.ToString() + ")"
        | Unknown value -> "Unknown(" + value.ToString() + ")"

[<CompilationRepresentation(CompilationRepresentationFlags.ModuleSuffix)>]
module ErrorSeverity =
    let ofInt (value: int) : ErrorSeverity =
        match value with
        | 128 -> Known Severity.WeakWarning
        | 129 -> Known Severity.Warning
        | 130 -> Known Severity.Error
        | 131 -> Known Severity.Fatal
        | value -> Unknown value

    let toInt (value: ErrorSeverity) : int =
        match value with
        | Known known -> int known
        | Unknown value -> value

/// A kind of file in a file dialog (Raven.Raw.FileFilter keeps the
/// native structure).
[<System.Diagnostics.DebuggerDisplay("{ToString()}")>]
type FileFilter =
    { Name: string
      Patterns: string }
    override this.ToString() =
        Raven.Runtime.formatRecord "FileFilter"
            [ "Name", Raven.Runtime.formatText this.Name;
              "Patterns", Raven.Runtime.formatText this.Patterns ]

/// What a file dialog asks for. Every option left to None keeps the
/// default of Raven (Raven.Raw.FileDialogDesc keeps the native structure).
[<System.Diagnostics.DebuggerDisplay("{ToString()}")>]
type FileDialogDesc =
    { Parent: Window option
      Title: string option
      Directory: string option
      FileName: string option
      Filters: FileFilter list
      DefaultExtension: string option
      Flags: FileDialogFlags }
    override this.ToString() =
        Raven.Runtime.formatRecord "FileDialogDesc"
            [ "Parent", Raven.Runtime.formatOption (fun value -> value.ToString()) this.Parent;
              "Title", Raven.Runtime.formatOption Raven.Runtime.formatText this.Title;
              "Directory", Raven.Runtime.formatOption Raven.Runtime.formatText this.Directory;
              "FileName", Raven.Runtime.formatOption Raven.Runtime.formatText this.FileName;
              "Filters", Raven.Runtime.formatList (fun value -> value.ToString()) this.Filters;
              "DefaultExtension", Raven.Runtime.formatOption Raven.Runtime.formatText this.DefaultExtension;
              "Flags", this.Flags.ToString() ]

/// A file a service of the device returned (Raven.Raw.PickedFile keeps
/// the native structure). Path is None when the platform did not give
/// one (Rfile_save_async on iOS and Android).
[<System.Diagnostics.DebuggerDisplay("{ToString()}")>]
type PickedFile =
    { Path: string option
      Name: string
      MimeType: string option
      Size: uint64
      Width: int
      Height: int }
    override this.ToString() =
        Raven.Runtime.formatRecord "PickedFile"
            [ "Path", Raven.Runtime.formatOption Raven.Runtime.formatText this.Path;
              "Name", Raven.Runtime.formatText this.Name;
              "MimeType", Raven.Runtime.formatOption Raven.Runtime.formatText this.MimeType;
              "Size", this.Size.ToString();
              "Width", this.Width.ToString();
              "Height", this.Height.ToString() ]

/// A diagnostic of Raven Script (Rscript_set_diagnostic_callback).
/// File is None when the diagnostic has no place; Line and Column start
/// at 1 and are 0 without a place.
[<System.Diagnostics.DebuggerDisplay("{ToString()}")>]
type ScriptDiagnostic =
    { Severity: Severity
      Code: string
      File: string option
      Line: int
      Column: int
      Text: string }
    override this.ToString() =
        Raven.Runtime.formatRecord "ScriptDiagnostic"
            [ "Severity", this.Severity.ToString();
              "Code", Raven.Runtime.formatText this.Code;
              "File", Raven.Runtime.formatOption Raven.Runtime.formatText this.File;
              "Line", this.Line.ToString();
              "Column", this.Column.ToString();
              "Text", Raven.Runtime.formatText this.Text ]

/// A touch on a widget (RTouchEvent). Raven.Raw.TouchEvent keeps the
/// raw struct for code that needs the native pointer.
[<System.Diagnostics.DebuggerDisplay("{ToString()}")>]
type TouchEvent =
    { Phase: TouchPhase
      Window: Window
      Target: Widget
      Id: int
      X: float32
      Y: float32
      LocalX: float32
      LocalY: float32
      Pressure: float32
      Width: float32
      Height: float32
      Count: int
      Modifiers: Modifier }
    override this.ToString() =
        Raven.Runtime.formatRecord "TouchEvent"
            [ "Phase", this.Phase.ToString();
              "Window", this.Window.ToString();
              "Target", this.Target.ToString();
              "Id", this.Id.ToString();
              "X", this.X.ToString();
              "Y", this.Y.ToString();
              "LocalX", this.LocalX.ToString();
              "LocalY", this.LocalY.ToString();
              "Pressure", this.Pressure.ToString();
              "Width", this.Width.ToString();
              "Height", this.Height.ToString();
              "Count", this.Count.ToString();
              "Modifiers", this.Modifiers.ToString() ]

/// A pen on a widget (RPenEvent). Raven.Raw.PenEvent keeps the raw struct.
[<System.Diagnostics.DebuggerDisplay("{ToString()}")>]
type PenEvent =
    { Phase: PenPhase
      Window: Window
      Target: Widget
      X: float32
      Y: float32
      LocalX: float32
      LocalY: float32
      Pressure: float32
      RawPressure: float32
      TiltX: float32
      TiltY: float32
      Rotation: float32
      Eraser: bool
      Buttons: PenButton
      Modifiers: Modifier }
    override this.ToString() =
        Raven.Runtime.formatRecord "PenEvent"
            [ "Phase", this.Phase.ToString();
              "Window", this.Window.ToString();
              "Target", this.Target.ToString();
              "X", this.X.ToString();
              "Y", this.Y.ToString();
              "LocalX", this.LocalX.ToString();
              "LocalY", this.LocalY.ToString();
              "Pressure", this.Pressure.ToString();
              "RawPressure", this.RawPressure.ToString();
              "TiltX", this.TiltX.ToString();
              "TiltY", this.TiltY.ToString();
              "Rotation", this.Rotation.ToString();
              "Eraser", Raven.Runtime.formatBool this.Eraser;
              "Buttons", this.Buttons.ToString();
              "Modifiers", this.Modifiers.ToString() ]

/// A pinch, a turn or a swipe (RGestureEvent). Raven.Raw.GestureEvent
/// keeps the raw struct.
[<System.Diagnostics.DebuggerDisplay("{ToString()}")>]
type GestureEvent =
    { Phase: GesturePhase
      Window: Window
      Target: Widget
      X: float32
      Y: float32
      LocalX: float32
      LocalY: float32
      Scale: float32
      ScaleDelta: float32
      PanX: float32
      PanY: float32
      Rotation: float32
      Kind: GestureKind
      Device: GestureDevice
      Fingers: int
      TotalX: float32
      TotalY: float32
      RotationDelta: float32
      Cancelled: bool }
    override this.ToString() =
        Raven.Runtime.formatRecord "GestureEvent"
            [ "Phase", this.Phase.ToString();
              "Window", this.Window.ToString();
              "Target", this.Target.ToString();
              "X", this.X.ToString();
              "Y", this.Y.ToString();
              "LocalX", this.LocalX.ToString();
              "LocalY", this.LocalY.ToString();
              "Scale", this.Scale.ToString();
              "ScaleDelta", this.ScaleDelta.ToString();
              "PanX", this.PanX.ToString();
              "PanY", this.PanY.ToString();
              "Rotation", this.Rotation.ToString();
              "Kind", this.Kind.ToString();
              "Device", this.Device.ToString();
              "Fingers", this.Fingers.ToString();
              "TotalX", this.TotalX.ToString();
              "TotalY", this.TotalY.ToString();
              "RotationDelta", this.RotationDelta.ToString();
              "Cancelled", Raven.Runtime.formatBool this.Cancelled ]

/// A drag over a target (RDropEvent). The paths, text and drag type are
/// copied during the callback: the raw pointers are valid only then.
[<System.Diagnostics.DebuggerDisplay("{ToString()}")>]
type DropEvent =
    { Phase: DropPhase
      Window: Window
      X: float32
      Y: float32
      LocalX: float32
      LocalY: float32
      Paths: string list
      Text: string option
      DragType: string option
      DragSource: Widget option }
    override this.ToString() =
        Raven.Runtime.formatRecord "DropEvent"
            [ "Phase", this.Phase.ToString();
              "Window", this.Window.ToString();
              "X", this.X.ToString();
              "Y", this.Y.ToString();
              "LocalX", this.LocalX.ToString();
              "LocalY", this.LocalY.ToString();
              "Paths", Raven.Runtime.formatList Raven.Runtime.formatText this.Paths;
              "Text", Raven.Runtime.formatOption Raven.Runtime.formatText this.Text;
              "DragType", Raven.Runtime.formatOption Raven.Runtime.formatText this.DragType;
              "DragSource", Raven.Runtime.formatOption (fun value -> value.ToString()) this.DragSource ]

/// An input event as a widget receives it (the flat REvent), not a
/// union. Raven.Raw.Event keeps the raw struct.
[<System.Diagnostics.DebuggerDisplay("{ToString()}")>]
type InputEvent =
    { Type: EventType
      Window: Window
      Target: Widget
      X: float32
      Y: float32
      LocalX: float32
      LocalY: float32
      DeltaX: float32
      DeltaY: float32
      WheelX: float32
      WheelY: float32
      Button: MouseButton
      Clicks: int
      Key: Key
      Modifiers: Modifier
      Repeat: bool
      Codepoint: uint32
      WheelPrecise: bool }
    override this.ToString() =
        Raven.Runtime.formatRecord "InputEvent"
            [ "Type", this.Type.ToString();
              "Window", this.Window.ToString();
              "Target", this.Target.ToString();
              "X", this.X.ToString();
              "Y", this.Y.ToString();
              "LocalX", this.LocalX.ToString();
              "LocalY", this.LocalY.ToString();
              "DeltaX", this.DeltaX.ToString();
              "DeltaY", this.DeltaY.ToString();
              "WheelX", this.WheelX.ToString();
              "WheelY", this.WheelY.ToString();
              "Button", this.Button.ToString();
              "Clicks", this.Clicks.ToString();
              "Key", this.Key.ToString();
              "Modifiers", this.Modifiers.ToString();
              "Repeat", Raven.Runtime.formatBool this.Repeat;
              "Codepoint", this.Codepoint.ToString();
              "WheelPrecise", Raven.Runtime.formatBool this.WheelPrecise ]
