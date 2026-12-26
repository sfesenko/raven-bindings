// The raw C API of Raven, in F#.
//
// Generated from the C headers by tools/bindgen (Raven 0.3): do not edit.
//
// This is the C shape: handles are uint32, buffers and pointers are
// nativeint, and null-terminated texts are string. Structures are the
// generated structures. The idiomatic API (Raven.Types, Raven.Window,
// Raven.Widget...) is the default one.
//
// Callbacks are delegates passed to Raven, which does not retain them.
// Keep each delegate reachable while Raven may call it, and wrap its
// body in Raven.Raw.protect so an exception does not unwind through C.

module Raven.Raw

open System
open System.Runtime.InteropServices

module internal Library =
    let mutable private installed = false

    let install () =
        if not installed then begin
            installed <- true
            Runtime.installResolver ()
        end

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

/// Optional settings for Rinit_ex. A zero-initialized structure selects the
/// default for every field, so new fields can be added without breaking code.
[<Struct; StructLayout(LayoutKind.Sequential)>]
type InitDesc =
    /// Rendering backend. R_BACKEND_DEFAULT (0) selects WebGL in browser builds, Metal on macOS and iOS when it is compiled, Vulkan otherwise.
    val mutable backend : Backend
    /// Application name reported to the graphics driver. May be NULL.
    val mutable app_name : nativeint
    /// Worker threads of the job system. 0 = one per spare CPU core, negative = none.
    val mutable worker_threads : int
    /// R_TRUE renders on the UI thread instead of a dedicated render thread.
    val mutable disable_render_thread : int
    /// R_TRUE presents without waiting for the vertical blank.
    val mutable disable_vsync : int
    /// R_TRUE enables the backend debug layer (Vulkan validation) when installed.
    val mutable enable_validation : int
    /// R_TRUE opens no OS window (null platform). Combine with R_BACKEND_NULL for tests.
    val mutable headless : int
    /// Global UI scale multiplier applied on top of the monitor scale. 0 = 1.0.
    val mutable ui_scale : float32

/// Memory functions of the application, to replace the allocator of Raven. See Rset_allocator.
[<Struct; StructLayout(LayoutKind.Sequential)>]
type Allocator =
    val mutable alloc : nativeint
    val mutable realloc : nativeint
    val mutable free : nativeint
    val mutable user_data : nativeint

/// What the library holds. See Rmemory_get_stats.
[<Struct; StructLayout(LayoutKind.Sequential)>]
type MemoryStats =
    /// Bytes in the blocks currently allocated. 0 with the allocator of the application.
    val mutable used_bytes : unativeint
    /// Highest value of used_bytes since the start.
    val mutable peak_bytes : unativeint
    /// Bytes taken from the OS: used_bytes, plus what is free in the heap.
    val mutable reserved_bytes : unativeint
    /// Blocks currently allocated. 0 after Rshutdown: anything else is a leak of the library.
    val mutable allocation_count : unativeint
    /// Allocations made since the start.
    val mutable total_allocations : uint64

/// Timings and counters of the last frame produced for a window.
[<Struct; StructLayout(LayoutKind.Sequential)>]
type FrameStats =
    val mutable layout_ms : float
    val mutable paint_ms : float
    val mutable render_ms : float
    val mutable widget_count : uint32
    val mutable instance_count : uint32
    val mutable draw_call_count : uint32
    /// Glass: times the frame was copied and blurred to be seen through (0 without glass).
    val mutable backdrop_count : uint32
    val mutable paint_job_count : uint32
    val mutable frame_index : uint64

/// One format of something given to the other applications: put on
/// the clipboard (Rclipboard_set_data) or dragged out of a window
/// (Rdrag_begin_external). The program that receives it takes the format
/// it prefers.
///
/// `mime` names the format. Raven gives these their native names on each
/// system (and converts them), so that every program understands them:
///
///   text/plain      UTF-8 text
///   text/html       HTML (UTF-8)
///   image/png       a PNG file (Rimage_encode_png); on Windows it is also
///                   given as a bitmap (CF_DIBV5), on macOS also as TIFF
///   text/uri-list   files, as file:// URLs, one per line: the file
///                   manager copies or moves them, the other programs
///                   open them
///   text/rtf, image/jpeg, image/tiff, image/gif, application/pdf,
///   application/json, text/csv, image/svg+xml
///
/// Any other name is a format of the application ("application/x-myapp-node"):
/// passed as it is, and read back by the programs that know it (other
/// instances of the application).
[<Struct; StructLayout(LayoutKind.Sequential)>]
type DataItem =
    /// The format: a MIME type.
    val mutable mime : nativeint
    /// The bytes (copied by the function they are given to). Text is not followed by a '\0'.
    val mutable data : nativeint
    val mutable size : unativeint

/// Distances from the edges of a window, in logical units.
[<Struct; StructLayout(LayoutKind.Sequential)>]
type Insets =
    val mutable top : float32
    val mutable right : float32
    val mutable bottom : float32
    val mutable left : float32

/// What the platform needs to know of the focused text input to set up the on-screen keyboard.
[<Struct; StructLayout(LayoutKind.Sequential)>]
type TextInputInfo =
    val mutable ``type`` : TextInputType
    val mutable return_key : ReturnKey
    /// R_TRUE: the text is hidden (no suggestions, no autocorrection, no learning).
    val mutable password : int
    val mutable read_only : int
    /// Most characters accepted; 0 for no limit.
    val mutable max_length : int

/// Native handles of a window or of a native viewport.
///   Win32 : display = HINSTANCE, window = HWND
///   X11   : display = Display*,  window = Window (XID), visual = VisualID
///   Wayland: display = wl_display*, window = wl_surface* (Linux and BSD choose
///           Wayland or X11 when Rinit runs: check `system`)
///   Cocoa : display = NSWindow*, window = CAMetalLayer* for Vulkan presentation
///   Emscripten: window = opaque browser surface token (no OS window handle)
///   Android: window = ANativeWindow*
///   UIKit : display = UIWindow*, window = CAMetalLayer* for Vulkan presentation (iOS, iPadOS)
[<Struct; StructLayout(LayoutKind.Sequential)>]
type NativeWindow =
    val mutable system : WindowSystem
    val mutable display : nativeint
    val mutable window : unativeint
    val mutable visual : unativeint
    /// R_TRUE when the window was created with R_WINDOW_TRANSPARENT and the
    /// window system gave it an alpha channel: what is presented in it must
    /// carry alpha (premultiplied), which a rendering backend asks for when
    /// it creates its surface.
    val mutable transparent : int

/// Input event delivered to a widget. Mouse and key events bubble from the
/// target widget to its parents until one of them handles the event.
[<Struct; StructLayout(LayoutKind.Sequential)>]
type Event =
    val mutable ``type`` : EventType
    val mutable window : uint32
    /// Widget the event was first sent to.
    val mutable target : uint32
    /// Cursor position in the window, in logical units.
    val mutable x : float32
    /// Cursor position in the window, in logical units.
    val mutable y : float32
    /// Cursor position relative to the widget receiving the event.
    val mutable local_x : float32
    /// Cursor position relative to the widget receiving the event.
    val mutable local_y : float32
    /// Mouse movement since the previous event (R_EVENT_MOUSE_MOVE).
    val mutable delta_x : float32
    /// Mouse movement since the previous event (R_EVENT_MOUSE_MOVE).
    val mutable delta_y : float32
    /// Scroll amount in lines, positive = up / left (R_EVENT_MOUSE_WHEEL).
    val mutable wheel_x : float32
    /// Scroll amount in lines, positive = up / left (R_EVENT_MOUSE_WHEEL).
    val mutable wheel_y : float32
    val mutable button : MouseButton
    /// 1 = single click, 2 = double click, ... (R_EVENT_MOUSE_DOWN).
    val mutable clicks : int
    val mutable key : Key
    /// Bitmask of RModifier.
    val mutable modifiers : uint32
    /// R_TRUE when the key event comes from auto-repeat.
    val mutable repeat : int
    val mutable codepoint : uint32
    /// R_EVENT_MOUSE_WHEEL: R_TRUE when the wheel comes from a trackpad (or a
    /// mouse that scrolls smoothly). wheel_x, wheel_y are then small fractions of
    /// a line, a line being 48 logical units the fingers moved: what follows the
    /// fingers moves 48 units per line, and a canvas pans rather than zooms.
    val mutable wheel_precise : int

/// What a drop target receives. The files and the text are only known when
/// the drop happens (R_DROP_DROPPED), and are valid during the callback.
[<Struct; StructLayout(LayoutKind.Sequential)>]
type DropEvent =
    val mutable phase : DropPhase
    val mutable window : uint32
    /// Pointer position in the window, and relative to the target widget.
    val mutable x : float32
    /// Pointer position in the window, and relative to the target widget.
    val mutable y : float32
    val mutable local_x : float32
    val mutable local_y : float32
    /// Dropped files and folders, as UTF-8 paths.
    val mutable paths : nativeint
    val mutable path_count : int
    /// Dropped text when it is not files, or NULL. For a drag inside the application: its data.
    val mutable text : nativeint
    /// Drag inside the application (Rdrag_begin): its type, else NULL. Set in every phase.
    val mutable drag_type : nativeint
    /// Widget the drag started from, or R_INVALID_ID.
    val mutable drag_source : uint32

/// How the library treats fingers and pens (Rtouch_set_settings, Rwindow_set_touch_settings).
[<Struct; StructLayout(LayoutKind.Sequential)>]
type TouchSettings =
    /// R_TRUE (default): one finger drives the widgets as the mouse does: a tap clicks, a drag drags.
    val mutable mouse_emulation : int
    /// How far a finger moves (logical units) before a press becomes a drag or a scroll. Default 8.
    val mutable slop : float32
    /// Seconds a finger rests before the press is a right click (the context menu); 0 turns it off. Default 0.5.
    val mutable long_press : float32
    /// R_TRUE (default): flicked content keeps going and slows down.
    val mutable inertia : int
    /// How fast it slows down, in logical units per second per second. Default 2400.
    val mutable deceleration : float32
    /// R_TRUE (default): two fingers pinch to zoom and pan.
    val mutable gestures : int
    /// R_TRUE (default): the pen drives the widgets as the mouse does (its barrel button: the right button).
    val mutable pen_mouse_emulation : int
    /// The pressure given to the application is the one of the pen to this power: 1 (default) as it is, below 1 softer, above 1 harder.
    val mutable pressure_curve : float32
    /// Pressure (0..1, after the curve) the tip needs before it presses. Default 0.
    val mutable pressure_threshold : float32
    /// R_TRUE (default): fingers are ignored while a pen is near the screen, and half a second after (the palm resting on it).
    val mutable palm_rejection : int
    /// R_TRUE (default): the pinch and the rotation of a trackpad zoom what zooms, as two fingers on the screen do.
    val mutable trackpad_gestures : int
    /// R_TRUE (default): three or more fingers swiped across a trackpad go back or forward (the side buttons of a mouse).
    val mutable swipe_navigation : int
    /// How far (logical units) the fingers of a swipe go across before it navigates. Default 120.
    val mutable swipe_distance : float32
    /// Smallest height (logical units) of what a finger presses: buttons,
    /// fields, combo boxes, tabs and bars are at least this high, rows of
    /// lists, trees, tables and menus too, and so are check boxes, switches
    /// and sliders, whose box and handle grow to half of it. Whatever the
    /// theme or a widget asks for, 0 leaves the sizes as they are.
    /// Default 44 on iOS (Apple: 44 points), 48 on Android (Material: 48 dp),
    /// 0 elsewhere.
    val mutable min_touch_size : float32

[<Struct; StructLayout(LayoutKind.Sequential)>]
type TouchEvent =
    val mutable phase : TouchPhase
    val mutable window : uint32
    /// Widget the finger came down on.
    val mutable target : uint32
    /// Number of the finger, the same from its down to its up.
    val mutable id : int
    /// Position in the window, and relative to the widget receiving the event.
    val mutable x : float32
    /// Position in the window, and relative to the widget receiving the event.
    val mutable y : float32
    val mutable local_x : float32
    val mutable local_y : float32
    /// 0..1; 1 when the screen does not tell.
    val mutable pressure : float32
    /// Size of the contact, 0 when the screen does not tell.
    val mutable width : float32
    /// Size of the contact, 0 when the screen does not tell.
    val mutable height : float32
    /// Fingers on the window, this one included (0 after the last up).
    val mutable count : int
    /// Bitmask of RModifier.
    val mutable modifiers : uint32

[<Struct; StructLayout(LayoutKind.Sequential)>]
type PenEvent =
    val mutable phase : PenPhase
    val mutable window : uint32
    /// Widget under the pen; during a stroke, the one it started on.
    val mutable target : uint32
    val mutable x : float32
    val mutable y : float32
    val mutable local_x : float32
    val mutable local_y : float32
    /// 0..1, after the pressure curve; 0 while hovering.
    val mutable pressure : float32
    /// As the pen gives it, 0..1.
    val mutable raw_pressure : float32
    /// Tilt of the pen in degrees, -90..90, toward the right and toward the user; 0 when upright or unknown.
    val mutable tilt_x : float32
    /// Tilt of the pen in degrees, -90..90, toward the right and toward the user; 0 when upright or unknown.
    val mutable tilt_y : float32
    /// Rotation around its axis in degrees, 0..360 (when the pen tells).
    val mutable rotation : float32
    /// R_TRUE when the eraser end touches (or the eraser button is held).
    val mutable eraser : int
    /// Bitmask of RPenButton.
    val mutable buttons : uint32
    val mutable modifiers : uint32

[<Struct; StructLayout(LayoutKind.Sequential)>]
type GestureEvent =
    val mutable phase : GesturePhase
    val mutable window : uint32
    /// Widget under the center of the fingers when the gesture began.
    val mutable target : uint32
    /// Center of the fingers, in the window and relative to the widget receiving the event.
    val mutable x : float32
    /// Center of the fingers, in the window and relative to the widget receiving the event.
    val mutable y : float32
    val mutable local_x : float32
    val mutable local_y : float32
    /// Distance between the fingers relative to when the gesture began (2 = twice as far apart).
    val mutable scale : float32
    /// The same since the previous event: what a zoom multiplies by.
    val mutable scale_delta : float32
    /// Movement of the center since the previous event.
    val mutable pan_x : float32
    /// Movement of the center since the previous event.
    val mutable pan_y : float32
    /// Turn of the fingers since the gesture began, in degrees, clockwise.
    val mutable rotation : float32
    /// R_GESTURE_PINCH or R_GESTURE_SWIPE.
    val mutable kind : GestureKind
    /// R_GESTURE_DEVICE_TOUCHSCREEN or R_GESTURE_DEVICE_TRACKPAD.
    val mutable device : GestureDevice
    /// Fingers of the gesture (2 for a pinch, 3 or more for a swipe; 0 when the system does not tell).
    val mutable fingers : int
    /// Movement of the center since the gesture began.
    val mutable total_x : float32
    /// Movement of the center since the gesture began.
    val mutable total_y : float32
    /// The same turn as `rotation`, since the previous event.
    val mutable rotation_delta : float32
    /// R_GESTURE_END: R_TRUE when the system took the gesture back (nothing must happen as for an end).
    val mutable cancelled : int

/// How a PDF document is printed. Every field may be left to zero.
[<Struct; StructLayout(LayoutKind.Sequential)>]
type PdfPrintDesc =
    /// Window the print dialog belongs to (0 or R_INVALID_ID: none).
    val mutable window : uint32
    /// Name of the print job, shown in the queue of the printer. NULL: the title of the document or the name of the file.
    val mutable title : nativeint
    /// Name of the printer, as the system knows it. NULL: the one chosen in the dialog, else the default printer.
    val mutable printer : nativeint
    /// Copies to print (0: one); the dialog may change it.
    val mutable copies : int
    /// Bitmask of RPdfPrintFlags.
    val mutable flags : uint32
    /// Path of a file the job is written to instead of a printer. macOS: a
    /// PDF made by the print system; Windows: what the driver of the printer
    /// makes; elsewhere: the document itself.
    val mutable output : nativeint
    /// Password of a document protected by one.
    val mutable password : nativeint

/// What a tile shows, filled by the application when the tile is drawn.
[<Struct; StructLayout(LayoutKind.Sequential)>]
type TileItem =
    /// Name under the icon (valid until the callback returns).
    val mutable text : nativeint
    /// Second line, dimmer, or NULL.
    val mutable detail : nativeint
    /// Small text at the top right of the tile, or NULL.
    val mutable badge : nativeint
    /// Icon texture (R_INVALID_ID: none), the region of it and its tint (white by default; an SVG in currentColor is also tinted with the color of the name).
    val mutable icon : uint32
    [<MarshalAs(UnmanagedType.ByValArray, SizeConst = 4)>]
    val mutable uv : float32[]
    [<MarshalAs(UnmanagedType.ByValArray, SizeConst = 4)>]
    val mutable tint : float32[]
    val mutable icon_radius : float32
    /// Color of the name; alpha 0 = the theme.
    [<MarshalAs(UnmanagedType.ByValArray, SizeConst = 4)>]
    val mutable text_color : float32[]
    /// Layout="Rows": a third line under the detail, dimmer, or NULL.
    val mutable note : nativeint
    /// Color of the detail line; alpha 0 = the theme (dimmer than the name).
    [<MarshalAs(UnmanagedType.ByValArray, SizeConst = 4)>]
    val mutable detail_color : float32[]

/// A section of a tile view: its first tile, and what its header shows.
[<Struct; StructLayout(LayoutKind.Sequential)>]
type TileSection =
    /// Index of the first tile of the section (read when the sections are given).
    val mutable first : int
    /// Title of the header (valid until the callback returns).
    val mutable text : nativeint
    /// Dimmer text after the title (a count...), or NULL.
    val mutable detail : nativeint

/// What the editor knows of a language. Every field but the name may be NULL.
/// Lists of words are separated by spaces.
[<Struct; StructLayout(LayoutKind.Sequential)>]
type LanguageDesc =
    /// "Rust". Compared without case.
    val mutable name : nativeint
    /// Extensions of its files, separated by ';': "rs".
    val mutable extensions : nativeint
    /// Words of the language itself: if, while, return...
    val mutable keywords : nativeint
    /// Names of types and of what is always there: int, String, print...
    val mutable types : nativeint
    /// Values with a name: true, false, null...
    val mutable constants : nativeint
    /// What starts a comment that ends with its line: two slashes, a hash.
    val mutable line_comment : nativeint
    /// What opens and closes a comment that may span lines.
    val mutable block_comment_start : nativeint
    val mutable block_comment_end : nativeint
    /// Characters that open and close a text on one line: a double quote, a single quote.
    val mutable string_quotes : nativeint
    /// Marks of the texts that span lines, separated by spaces: three double
    /// quotes, a backquote. When what closes such a text is not what opens it,
    /// write both around three dots: R"(...)" . Nothing is escaped in those.
    val mutable multiline_strings : nativeint
    /// What starts a line for the preprocessor: "#".
    val mutable directive : nativeint
    /// What starts an annotation: "@" (@Override), or "#[" up to its closing bracket.
    val mutable annotation : nativeint
    /// Bitmask of RLanguageFlags.
    val mutable flags : uint32
    /// Markup with R_LANGUAGE_EMBEDS: the language of what is between
    /// &lt;script&gt; and &lt;/script&gt; (the name of a language: "C", "Rust"...).
    /// NULL: JavaScript, as in HTML.
    val mutable script_language : nativeint

/// A task of the jump list of Windows (Rtaskbar_set_jump_list).
[<Struct; StructLayout(LayoutKind.Sequential)>]
type JumpTask =
    /// What the list shows.
    val mutable title : nativeint
    /// The command line given to the application when it is chosen: it is started again with these arguments.
    val mutable arguments : nativeint
    /// The tooltip; NULL: none.
    val mutable description : nativeint

/// A button of a notification.
[<Struct; StructLayout(LayoutKind.Sequential)>]
type NotificationAction =
    /// Given back to the callback ("reply", "snooze"); not empty, and not "default".
    val mutable id : nativeint
    /// Shown to the user ("Reply").
    val mutable label : nativeint

/// A notification for Rnotification_show_desc. `size` must be
/// sizeof(RNotificationDesc): the fields that later versions of Raven add
/// come after the others, and a smaller size tells Raven they were not
/// given. The other fields may be left to zero.
[<Struct; StructLayout(LayoutKind.Sequential)>]
type NotificationDesc =
    /// sizeof(RNotificationDesc).
    val mutable size : uint32
    /// Names the notification: shown again with the same tag, it replaces the
    /// one still shown instead of adding another; Rnotification_close takes it
    /// away; the callback is given it. NULL or "": a tag of its own
    /// ("raven.1", "raven.2"...).
    val mutable tag : nativeint
    val mutable title : nativeint
    val mutable body : nativeint
    /// 0: R_NOTIFICATION_NORMAL.
    val mutable urgency : NotificationUrgency
    /// An image file shown beside the text (PNG, JPEG, SVG...: what Raven reads), or NULL.
    val mutable icon : nativeint
    /// Up to 3 buttons, or NULL.
    val mutable actions : nativeint
    val mutable action_count : int
    /// The window brought back when the notification is clicked. R_INVALID_ID: the main window (the first one opened).
    val mutable window : uint32

/// A kind of file in a file dialog.
[<Struct; StructLayout(LayoutKind.Sequential)>]
type FileFilter =
    /// Shown to the user: "Images".
    val mutable name : nativeint
    /// Patterns separated by ';': "*.png;*.jpg". "*" matches everything.
    val mutable patterns : nativeint

/// Every field may be left to zero.
[<Struct; StructLayout(LayoutKind.Sequential)>]
type FileDialogDesc =
    /// Window the dialog belongs to. R_INVALID_ID: none (a window is opened when Raven needs one).
    val mutable parent : uint32
    /// NULL: "Open", "Save as"...
    val mutable title : nativeint
    /// Folder shown first. NULL: the one of the previous dialog, else the home of the user.
    val mutable directory : nativeint
    /// Name proposed to the user (save dialogs).
    val mutable file_name : nativeint
    val mutable filters : nativeint
    val mutable filter_count : int
    /// Save dialogs: added to a name typed without extension ("xml").
    val mutable default_extension : nativeint
    /// Bitmask of RFileDialogFlags.
    val mutable flags : uint32

/// A file given by a service of the device. Valid during the callback only: copy what you keep.
[<Struct; StructLayout(LayoutKind.Sequential)>]
type PickedFile =
    /// A path Raven and the C library can read (Rfile_read, textures, fonts,
    /// fopen). On iOS and Android a copy in the cache of the application.
    /// NULL for Rfile_save_async on iOS and Android: the file went where the
    /// user chose, which the application cannot write to again.
    val mutable path : nativeint
    /// The name the user saw ("IMG_0042.JPG"), to show.
    val mutable name : nativeint
    /// The MIME type when the system tells ("image/jpeg"), or NULL.
    val mutable mime_type : nativeint
    /// Bytes.
    val mutable size : uint64
    /// Pixels of a photo (Rcamera_take_photo, Rphoto_pick) when known, else 0.
    val mutable width : int
    /// Pixels of a photo (Rcamera_take_photo, Rphoto_pick) when known, else 0.
    val mutable height : int

/// What a share sheet offers to the other applications (Rshare_show). Every field may be left to zero, but not all of them.
[<Struct; StructLayout(LayoutKind.Sequential)>]
type ShareDesc =
    /// Text, or a link ("https://..."). May be NULL.
    val mutable text : nativeint
    /// A file to send (a path Raven can read), or NULL.
    val mutable path : nativeint
    /// Its MIME type ("image/png"); NULL: guessed from its extension.
    val mutable mime_type : nativeint
    /// The title of the sheet, where the system shows one (Android's chooser). May be NULL.
    val mutable title : nativeint
    /// The widget the sheet points at on a tablet (the button that shares). 0 or R_INVALID_ID: the middle of the window.
    val mutable anchor : uint32

/// Passed to the draw callback of a viewport. Sizes are in pixels.
[<Struct; StructLayout(LayoutKind.Sequential)>]
type ViewportDrawInfo =
    val mutable backend : Backend
    val mutable viewport : uint32
    val mutable window : uint32
    /// Area of the viewport in the window framebuffer.
    val mutable x : int
    /// Area of the viewport in the window framebuffer.
    val mutable y : int
    /// Area of the viewport in the window framebuffer.
    val mutable width : int
    /// Area of the viewport in the window framebuffer.
    val mutable height : int
    /// Visible part of that area. Already set as the scissor rectangle.
    val mutable clip_x : int
    /// Visible part of that area. Already set as the scissor rectangle.
    val mutable clip_y : int
    /// Visible part of that area. Already set as the scissor rectangle.
    val mutable clip_width : int
    /// Visible part of that area. Already set as the scissor rectangle.
    val mutable clip_height : int
    val mutable framebuffer_width : int
    val mutable framebuffer_height : int
    val mutable frame_index : uint64
    /// Vulkan: VkCommandBuffer being recorded, inside the render pass.
    val mutable command_buffer : nativeint
    /// Vulkan: VkRenderPass in use (one color attachment, no depth).
    val mutable render_pass : nativeint
    /// Vulkan: VkFormat of the color attachment; Metal: MTLPixelFormat.
    val mutable color_format : uint32
    /// Metal: id&lt;MTLRenderCommandEncoder&gt; of the frame, inside its render pass (do not end it).
    val mutable metal_encoder : nativeint
    /// Metal: id&lt;MTLCommandBuffer&gt; the encoder belongs to.
    val mutable metal_command_buffer : nativeint
    /// Metal: id&lt;MTLDevice&gt; of the backend, to make pipeline states that match color_format.
    val mutable metal_device : nativeint

/// State of one animated value. Zero-initialize it and keep it with the widget.
[<Struct; StructLayout(LayoutKind.Sequential)>]
type Spring =
    val mutable value : float32
    val mutable velocity : float32
    val mutable started : int

/// How an effect is drawn. Start from Rshader_look_init.
[<Struct; StructLayout(LayoutKind.Sequential)>]
type ShaderLook =
    /// First and second color, 0..1, straight alpha.
    [<MarshalAs(UnmanagedType.ByValArray, SizeConst = 4)>]
    val mutable color : float32[]
    [<MarshalAs(UnmanagedType.ByValArray, SizeConst = 4)>]
    val mutable color2 : float32[]
    /// Four numbers the effect reads as fx.params (their meaning is the effect's).
    [<MarshalAs(UnmanagedType.ByValArray, SizeConst = 4)>]
    val mutable ``params`` : float32[]
    /// Radius of the corners, in logical units.
    val mutable radius : float32
    /// Texture the effect reads with raven_texture(), or R_INVALID_ID.
    val mutable texture : uint32
    /// -1: animated when the shader is (R_SHADER_ANIMATED); R_TRUE / R_FALSE forces it.
    val mutable animate : int
    /// R_TRUE (the default): the effect knows where the pointer is (fx.pointer, fx.hover, fx.press).
    val mutable pointer : int
    /// How much the pointer is over it and how much it is pressed, 0..1, as
    /// the effect reads them (fx.hover, fx.press). -1 (the default): 1 while
    /// the pointer is in the rectangle, and while the left button is down
    /// there; a Border eases them itself. The rectangle is clipped to the
    /// visible painting area; overlaid siblings do not interrupt its hover.
    val mutable hover : float32
    val mutable press : float32

/// Where and why a text could not be read (Rxml_document_parse).
[<Struct; StructLayout(LayoutKind.Sequential)>]
type XmlError =
    /// Both start at 1.
    val mutable line : int
    val mutable column : int
    [<MarshalAs(UnmanagedType.ByValArray, SizeConst = 160)>]
    val mutable message : byte[]

/// One attribute of a tag (Rxml_get_attribute_info). The strings belong to the library.
[<Struct; StructLayout(LayoutKind.Sequential)>]
type XmlAttributeInfo =
    val mutable name : nativeint
    val mutable ``type`` : XmlValueType
    /// R_XML_CHOICE: the words, separated by '|'. NULL otherwise.
    val mutable choices : nativeint
    /// What it belongs to: the tag itself ("Button"), "Widget" for what every widget has, "Slot" for the place in the parent.
    val mutable group : nativeint
    /// One line saying what it does.
    val mutable description : nativeint

/// What the system asks for.
[<Struct; StructLayout(LayoutKind.Sequential)>]
type AccessibilitySettings =
    /// Size of the texts asked by the user (1 = normal).
    val mutable text_scale : float32
    val mutable high_contrast : int
    val mutable reduce_motion : int
    /// R_TRUE when a screen reader is running.
    val mutable screen_reader : int

/// A request of a service of the device, valid during the call only. Fields that do not concern the service are zero.
[<Struct; StructLayout(LayoutKind.Sequential)>]
type HostServiceRequest =
    /// Given back to Rhost_service_complete.
    val mutable id : uint32
    val mutable service : HostService
    /// The window it is for (R_INVALID_ID: none).
    val mutable window : uint32
    /// What it points at (a share sheet on a tablet), in pixels of the window; width 0: the middle of the window.
    val mutable anchor_x : float32
    /// What it points at (a share sheet on a tablet), in pixels of the window; width 0: the middle of the window.
    val mutable anchor_y : float32
    /// What it points at (a share sheet on a tablet), in pixels of the window; width 0: the middle of the window.
    val mutable anchor_width : float32
    /// What it points at (a share sheet on a tablet), in pixels of the window; width 0: the middle of the window.
    val mutable anchor_height : float32
    val mutable title : nativeint
    val mutable filters : nativeint
    val mutable filter_count : int
    /// Bitmask of RFileDialogFlags.
    val mutable flags : uint32
    val mutable file_name : nativeint
    val mutable default_extension : nativeint
    val mutable data : nativeint
    val mutable size : unativeint
    val mutable path : nativeint
    val mutable max_count : int
    val mutable text : nativeint
    val mutable mime_type : nativeint
    val mutable share_title : nativeint

[<Struct; StructLayout(LayoutKind.Sequential)>]
type HostPlatformDesc =
    /// The pointer over `window` should look like `cursor`. May be NULL.
    val mutable set_cursor : nativeint
    /// Copies UTF-8 text to the clipboard of the application. NULL: the clipboard stays in the process.
    val mutable clipboard_set : nativeint
    /// The clipboard text, valid until the next call, or NULL. NULL: the clipboard stays in the process.
    val mutable clipboard_get : nativeint
    /// Raven has work to do (a timer, a posted task, a redraw): produce a frame soon. Thread-safe. May be NULL.
    val mutable wake : nativeint
    val mutable user_data : nativeint
    /// An RPermissionStatus, without asking. NULL: as on desktops (notifications granted, the rest unsupported).
    val mutable permission_status : nativeint
    /// Ask the user (the status is not asked or denied); answer with Rhost_permission_answer.
    val mutable permission_request : nativeint
    /// A picker, the camera, a save or a share sheet; answer with Rhost_service_complete. NULL: the file dialogs of Raven, nothing else.
    val mutable service_request : nativeint
    /// R_TRUE: there is a camera (Rcamera_is_available) for R_HOST_SERVICE_TAKE_PHOTO.
    val mutable has_camera : int
    /// Ropen_url. Returns R_FALSE when it could not. NULL: as on desktops (`open`, `xdg-open`...).
    val mutable open_url : nativeint
    /// Rhaptic_play: an RHaptic. Returns R_TRUE when played.
    val mutable haptic : nativeint
    /// Downloads an http(s) URL (images from a URL): returns its content in a
    /// buffer from Rmemory_alloc and its size, or NULL. Called on worker
    /// threads, several at a time, and may block. NULL: as on desktops.
    val mutable download : nativeint

/// How Rtest_expect_golden compares. NULL options: a tolerance of 2 per channel and no different pixel.
[<Struct; StructLayout(LayoutKind.Sequential)>]
type GoldenOptions =
    /// Largest difference on one channel (0..255) for which two pixels are still the same.
    val mutable channel_tolerance : int
    /// Share of the pixels (0..1) that may differ while the images still match.
    val mutable max_diff_ratio : float32
    /// R_TRUE: the golden of this OS and backend, "button.png" read as "button.macos-metal.png" (Rtest_get_platform_tag).
    val mutable per_platform : int
    /// Folder of the .actual.png and .diff.png written on a mismatch. NULL: beside the golden.
    val mutable output_directory : nativeint

/// What Rtest_expect_golden found.
[<Struct; StructLayout(LayoutKind.Sequential)>]
type GoldenResult =
    val mutable status : GoldenStatus
    /// Size of the capture, in pixels.
    val mutable width : int
    /// Size of the capture, in pixels.
    val mutable height : int
    /// Pixels farther from the golden than the tolerance.
    val mutable differing_pixels : int
    /// Largest difference found on one channel (0..255).
    val mutable max_channel_difference : int
    /// The golden that was read or written (with the platform tag). Valid until the next call.
    val mutable golden_path : nativeint
    /// One line that says what happened, for the log of the test. Valid until the next call.
    val mutable message : nativeint

/// Registers a function called once per frame, before the layout.
/// The body of your loop does the same job; the callback is also called
/// while the OS keeps the thread in a loop of its own (on Windows, while
/// the user moves or resizes a window), when your loop is not running.
[<UnmanagedFunctionPointer(CallingConvention.Cdecl)>]
type FrameCallback = delegate of delta_seconds: float * user_data: nativeint -> unit

/// Registers a function called when the application changes state
/// (RAppEvent), on the UI thread, while the system waits for it: keep it
/// short. Between R_APP_DID_PAUSE and R_APP_WILL_RESUME Raven lays out but
/// draws nothing, animations stand still and Rwait_frame sleeps until an
/// event, a posted task or a timer: the timers of the application keep
/// running, so stop those that only drive drawing. Set it after Rinit;
/// NULL removes it.
[<UnmanagedFunctionPointer(CallingConvention.Cdecl)>]
type AppEventCallback = delegate of event: AppEvent * user_data: nativeint -> unit

[<UnmanagedFunctionPointer(CallingConvention.Cdecl)>]
type TaskCallback = delegate of user_data: nativeint -> unit

[<UnmanagedFunctionPointer(CallingConvention.Cdecl)>]
type ParallelRangeCallback = delegate of ``begin``: uint32 * ``end``: uint32 * user_data: nativeint -> unit

[<UnmanagedFunctionPointer(CallingConvention.Cdecl)>]
type TimerCallback = delegate of timer: uint32 * user_data: nativeint -> unit

/// Actions connect widgets to application code by name. A widget carries an
/// action name (set from XML with OnClicked="file.save", or from C with
/// Rwidget_set_action); when its main event fires, the function bound to that
/// name is called. Names are resolved when the event fires, so actions can be
/// bound before or after the widgets are created.
[<UnmanagedFunctionPointer(CallingConvention.Cdecl)>]
type ActionCallback = delegate of sender: uint32 * action: nativeint * user_data: nativeint -> unit

[<UnmanagedFunctionPointer(CallingConvention.Cdecl)>]
type ActionParametersCallback = delegate of context: nativeint * user_data: nativeint -> unit

/// Registers a function called whenever an error is raised.
/// The function may be registered before Rinit. It is called on the
/// thread that raised the error: errors of the renderer (and the messages
/// of the Vulkan validation layers) come from the render thread.
[<UnmanagedFunctionPointer(CallingConvention.Cdecl)>]
type ErrorCallback = delegate of code: Error * severity: Severity * detail: nativeint -> unit

/// Registers a function called after Raven recovered from the loss
/// of the GPU device (a driver reset or update, a GPU removed, a long sleep).
///
/// Raven then starts the backend again and remakes what it can by itself:
/// the surfaces of the windows, the fonts, the shaders, the textures made
/// from image files and the small textures (up to 256 x 256). The pixels of
/// the larger textures made from pixels are lost: the textures keep their
/// handle and size but are transparent until Rtexture_update fills them
/// again, which is what this function is for. Textures that wrap objects of
/// the backend (raven_vulkan.h) must be made again, and the Vulkan handles
/// returned by Rvulkan_get_device... have changed.
///
/// Called on the UI thread, during Rdraw_frame / Rwait_frame. Set it after
/// Rinit; NULL removes it.
[<UnmanagedFunctionPointer(CallingConvention.Cdecl)>]
type DeviceResetCallback = delegate of user_data: nativeint -> unit

/// The on-screen keyboard appeared, changed height or went away: `height` in logical units, 0 when hidden.
[<UnmanagedFunctionPointer(CallingConvention.Cdecl)>]
type KeyboardCallback = delegate of window: uint32 * visible: int * height: float32 * user_data: nativeint -> unit

/// Called for a drop target (a widget, or a window: `target` is its
/// handle). Return R_TRUE to accept: while the pointer is over the target this
/// shows the "can drop here" cursor and highlights the target; for
/// R_DROP_DROPPED it tells the source that the data was taken.
[<UnmanagedFunctionPointer(CallingConvention.Cdecl)>]
type DropCallback = delegate of target: uint32 * event: nativeint * user_data: nativeint -> int

/// The end of a drag out of the window (Rdrag_begin_external):
/// `operation` is what the target did, R_DRAG_OPERATION_NONE when nothing
/// took it. Called once per drag, whatever ended it.
[<UnmanagedFunctionPointer(CallingConvention.Cdecl)>]
type DragFinishedCallback = delegate of source: uint32 * operation: DragOperation * user_data: nativeint -> unit

/// Called on Back when no popup or dialog of Raven is open. Return
/// R_TRUE when the application went back, R_FALSE when it had nowhere to
/// go (the system then does its default). NULL removes it.
[<UnmanagedFunctionPointer(CallingConvention.Cdecl)>]
type BackCallback = delegate of window: uint32 * user_data: nativeint -> int

/// Called when the user asks to close the window.
/// Return R_TRUE to let the window close, R_FALSE to keep it open.
[<UnmanagedFunctionPointer(CallingConvention.Cdecl)>]
type WindowCloseCallback = delegate of window: uint32 * user_data: nativeint -> int

/// Called after the window was resized. Sizes are in logical units.
[<UnmanagedFunctionPointer(CallingConvention.Cdecl)>]
type WindowResizeCallback = delegate of window: uint32 * width: int * height: int * user_data: nativeint -> unit

/// Sees every input event of the window (mouse, wheel, keys, text)
/// before any widget, with `target` set to the widget under the pointer.
/// Returning R_TRUE consumes the event: the widgets do not get it. The
/// state read by Rwindow_is_key_down is updated either way.
[<UnmanagedFunctionPointer(CallingConvention.Cdecl)>]
type WindowEventHook = delegate of window: uint32 * event: nativeint * user_data: nativeint -> int

/// Return R_TRUE to take the finger: the library then neither clicks nor scrolls with it.
[<UnmanagedFunctionPointer(CallingConvention.Cdecl)>]
type TouchCallback = delegate of widget: uint32 * event: nativeint * user_data: nativeint -> int

/// Return R_TRUE (on R_PEN_DOWN) to take the stroke: the pen does not act as a mouse until it is lifted.
[<UnmanagedFunctionPointer(CallingConvention.Cdecl)>]
type PenCallback = delegate of widget: uint32 * event: nativeint * user_data: nativeint -> int

/// Return R_TRUE (on R_GESTURE_BEGIN) to take the gesture: nothing zooms, pans or navigates by itself.
[<UnmanagedFunctionPointer(CallingConvention.Cdecl)>]
type GestureCallback = delegate of widget: uint32 * event: nativeint * user_data: nativeint -> int

/// Called once when the widget is gone: deleted by the application,
/// with its parent or its window, or by Rshutdown. The place to release
/// what belonged to it (a texture, a connection). The handle it receives
/// names nothing any more: it is only there to tell widgets apart.
/// Called on the UI thread, shortly after the deletion.
[<UnmanagedFunctionPointer(CallingConvention.Cdecl)>]
type WidgetDestroyCallback = delegate of widget: uint32 * user_data: nativeint -> unit

/// Receives the input events of a widget before the widget itself.
/// Return R_TRUE to consume the event (the widget and its parents will
/// not see it), R_FALSE to let it continue.
[<UnmanagedFunctionPointer(CallingConvention.Cdecl)>]
type WidgetEventCallback = delegate of widget: uint32 * event: nativeint * user_data: nativeint -> int

[<UnmanagedFunctionPointer(CallingConvention.Cdecl)>]
type TabChangedCallback = delegate of tab_view: uint32 * index: int * user_data: nativeint -> unit

/// The user closes a tab (its button, a middle click). Return R_TRUE
/// to delete its page now, R_FALSE to keep it (the application may ask to
/// save, then delete the page itself with Rwidget_destroy).
[<UnmanagedFunctionPointer(CallingConvention.Cdecl)>]
type TabCloseCallback = delegate of tab_view: uint32 * index: int * content: uint32 * user_data: nativeint -> int

[<UnmanagedFunctionPointer(CallingConvention.Cdecl)>]
type ExpanderChangedCallback = delegate of expander: uint32 * expanded: int * user_data: nativeint -> unit

/// Called when the user clicks a link of a Markdown label.
///
/// Without a callback, a link written [Save](action:file.save) fires the
/// action "file.save" (Raction_bind), and http, https and mailto links
/// open in the browser or the mail program of the user (Ropen_url).
[<UnmanagedFunctionPointer(CallingConvention.Cdecl)>]
type LabelLinkCallback = delegate of label: uint32 * url: nativeint * user_data: nativeint -> unit

[<UnmanagedFunctionPointer(CallingConvention.Cdecl)>]
type ButtonClickedCallback = delegate of button: uint32 * user_data: nativeint -> unit

[<UnmanagedFunctionPointer(CallingConvention.Cdecl)>]
type CheckboxChangedCallback = delegate of checkbox: uint32 * ``checked``: int * user_data: nativeint -> unit

[<UnmanagedFunctionPointer(CallingConvention.Cdecl)>]
type SliderChangedCallback = delegate of slider: uint32 * value: float32 * user_data: nativeint -> unit

/// Called when the animation stops after its last play (at the next frame), before the action of the image.
[<UnmanagedFunctionPointer(CallingConvention.Cdecl)>]
type ImageFinishedCallback = delegate of image: uint32 * user_data: nativeint -> unit

/// Called at the next frame when the animation completes (then the
/// action of the view is fired) and each time it loops.
[<UnmanagedFunctionPointer(CallingConvention.Cdecl)>]
type LottieCallback = delegate of view: uint32 * event: LottieEvent * user_data: nativeint -> unit

[<UnmanagedFunctionPointer(CallingConvention.Cdecl)>]
type TextChangedCallback = delegate of text_input: uint32 * text: nativeint * user_data: nativeint -> unit

[<UnmanagedFunctionPointer(CallingConvention.Cdecl)>]
type SpinBoxChangedCallback = delegate of spin_box: uint32 * value: float * user_data: nativeint -> unit

[<UnmanagedFunctionPointer(CallingConvention.Cdecl)>]
type ComboBoxChangedCallback = delegate of combo_box: uint32 * index: int * user_data: nativeint -> unit

/// Called each time the user changes the text of an editable or searchable combo box.
[<UnmanagedFunctionPointer(CallingConvention.Cdecl)>]
type ComboBoxTextCallback = delegate of combo_box: uint32 * text: nativeint * user_data: nativeint -> unit

/// Virtual mode, for large or computed data: the list stores nothing and
/// asks for the text of the rows it draws. The returned string must stay
/// valid until the next call.
[<UnmanagedFunctionPointer(CallingConvention.Cdecl)>]
type ListItemTextCallback = delegate of list_view: uint32 * index: int * user_data: nativeint -> nativeint

/// Colors the text of rows (a level, a verdict): the list asks for the color
/// of each row it draws, stored or virtual. Set r, g, b, a (0..1) and return
/// R_TRUE; R_FALSE (or alpha 0) keeps the color of the theme. The color is
/// kept on a selected or hovered row. NULL removes the callback.
[<UnmanagedFunctionPointer(CallingConvention.Cdecl)>]
type ListItemColorCallback = delegate of list_view: uint32 * index: int * r: nativeint * g: nativeint * b: nativeint * a: nativeint * user_data: nativeint -> int

[<UnmanagedFunctionPointer(CallingConvention.Cdecl)>]
type ListEventCallback = delegate of list_view: uint32 * index: int * user_data: nativeint -> unit

[<UnmanagedFunctionPointer(CallingConvention.Cdecl)>]
type TreeEventCallback = delegate of tree_view: uint32 * item: uint32 * user_data: nativeint -> unit

/// Right click: `item` is the item under the pointer (selected
/// first), or R_INVALID_ID in the empty space; x, y in the window, for Rmenu_open.
[<UnmanagedFunctionPointer(CallingConvention.Cdecl)>]
type TreeContextCallback = delegate of tree_view: uint32 * item: uint32 * x: float32 * y: float32 * user_data: nativeint -> unit

[<UnmanagedFunctionPointer(CallingConvention.Cdecl)>]
type MenuItemClickedCallback = delegate of item: uint32 * user_data: nativeint -> unit

/// Describes section `section`: when the sections are given (Rtile_view_set_sections,
/// `first` is read) and when its header is drawn (`text`, `detail`). UI thread.
[<UnmanagedFunctionPointer(CallingConvention.Cdecl)>]
type TileSectionCallback = delegate of tile_view: uint32 * section: int * out: nativeint * user_data: nativeint -> unit

/// Fills `item` for tile `index`. Called on the UI thread, only for the tiles in view.
[<UnmanagedFunctionPointer(CallingConvention.Cdecl)>]
type TileItemCallback = delegate of tile_view: uint32 * index: int * item: nativeint * user_data: nativeint -> unit

/// Selection change (`index`: the current tile, or -1) and activation (double click, Enter).
[<UnmanagedFunctionPointer(CallingConvention.Cdecl)>]
type TileEventCallback = delegate of tile_view: uint32 * index: int * user_data: nativeint -> unit

/// Right click: the tile under the pointer (selected first), or -1 in the empty space; x, y in the window.
[<UnmanagedFunctionPointer(CallingConvention.Cdecl)>]
type TileContextCallback = delegate of tile_view: uint32 * index: int * x: float32 * y: float32 * user_data: nativeint -> unit

/// The data of a drag, given by the application (paths of files...)
/// instead of the indices: the dragged tiles are the selected ones
/// (Rtile_view_get_selection). The text returned is copied; NULL keeps
/// the indices.
[<UnmanagedFunctionPointer(CallingConvention.Cdecl)>]
type TileDragDataCallback = delegate of tile_view: uint32 * user_data: nativeint -> nativeint

/// Virtual mode, for large or computed data: the table stores nothing and
/// asks for the texts of the cells it draws. The returned string must stay
/// valid until the next call.
[<UnmanagedFunctionPointer(CallingConvention.Cdecl)>]
type TableCellTextCallback = delegate of table: uint32 * row: int * column: int * user_data: nativeint -> nativeint

/// Colors the text of cells (a verdict, a state): the table asks for the
/// color of each cell it draws, stored or virtual (`row` is the index of the
/// order shown). Set r, g, b, a (0..1) and return R_TRUE; R_FALSE (or alpha 0)
/// keeps the color set with Rtable_set_cell_text_color, else the theme's.
/// The color is kept on a selected or hovered row. NULL removes the callback.
[<UnmanagedFunctionPointer(CallingConvention.Cdecl)>]
type TableCellColorCallback = delegate of table: uint32 * row: int * column: int * r: nativeint * g: nativeint * b: nativeint * a: nativeint * user_data: nativeint -> int

[<UnmanagedFunctionPointer(CallingConvention.Cdecl)>]
type TableEventCallback = delegate of table: uint32 * row: int * user_data: nativeint -> unit

/// Called when the user clicks a header; `column` -1: not sorted.
[<UnmanagedFunctionPointer(CallingConvention.Cdecl)>]
type TableSortCallback = delegate of table: uint32 * column: int * descending: int * user_data: nativeint -> unit

/// Called when the user keeps the text typed in a cell (Enter, Tab,
/// a click elsewhere). Return R_TRUE to accept it: a stored table then
/// keeps the text in the cell, unless the callback set the cell itself
/// (Rtable_set_cell, to keep "12.50" for "12.5"). A virtual table stores
/// nothing: the application keeps the text in its data. Return R_FALSE to
/// refuse it: after Enter or Tab the field stays open on the text, so the
/// user can correct it; after a click elsewhere the edit is dropped.
/// Without a callback, a stored table keeps every text.
[<UnmanagedFunctionPointer(CallingConvention.Cdecl)>]
type TableCellEditedCallback = delegate of table: uint32 * row: int * column: int * text: nativeint * user_data: nativeint -> int

/// Called when a node opens (before its children are asked: they can be added or loaded then) or closes.
[<UnmanagedFunctionPointer(CallingConvention.Cdecl)>]
type TreeTableExpandCallback = delegate of tree_table: uint32 * node: int * expanded: int * user_data: nativeint -> unit

/// Virtual tree: how many children `node` has (0: the top-level nodes).
[<UnmanagedFunctionPointer(CallingConvention.Cdecl)>]
type TreeTableChildCountCallback = delegate of tree_table: uint32 * node: int * user_data: nativeint -> int

/// Virtual tree: the child of `parent` at `index` (0 .. count - 1), a positive number naming it.
[<UnmanagedFunctionPointer(CallingConvention.Cdecl)>]
type TreeTableChildCallback = delegate of tree_table: uint32 * parent: int * index: int * user_data: nativeint -> int

/// Virtual tree: whether `node` has children (or may have: a folder not read yet), to draw its chevron.
[<UnmanagedFunctionPointer(CallingConvention.Cdecl)>]
type TreeTableHasChildrenCallback = delegate of tree_table: uint32 * node: int * user_data: nativeint -> int

/// Virtual tree: the text of a cell of `node`. NULL is "".
[<UnmanagedFunctionPointer(CallingConvention.Cdecl)>]
type TreeTableNodeTextCallback = delegate of tree_table: uint32 * node: int * column: int * user_data: nativeint -> nativeint

/// Virtual tree: the icon of `node` (a texture, Ricon_get("folder")), or R_INVALID_ID.
[<UnmanagedFunctionPointer(CallingConvention.Cdecl)>]
type TreeTableNodeIconCallback = delegate of tree_table: uint32 * node: int * user_data: nativeint -> uint32

/// Called when the user chooses a date. This also fires the action of the widget.
[<UnmanagedFunctionPointer(CallingConvention.Cdecl)>]
type DateChangedCallback = delegate of date_picker: uint32 * year: int * month: int * day: int * user_data: nativeint -> unit

/// Called once per range the user chooses (in the calendar or with a
/// preset), not on the first click. The changed callback is called then too,
/// with the first day, and the action of the widget is fired.
[<UnmanagedFunctionPointer(CallingConvention.Cdecl)>]
type DateSelectionCallback = delegate of date_picker: uint32 * start_year: int * start_month: int * start_day: int * end_year: int * end_month: int * end_day: int * user_data: nativeint -> unit

/// Called when the user changes the time. This also fires the action of the widget.
[<UnmanagedFunctionPointer(CallingConvention.Cdecl)>]
type TimeChangedCallback = delegate of time_picker: uint32 * hour: int * minute: int * second: int * user_data: nativeint -> unit

/// Called by the button of a message, which then hides. This also fires the action of the widget.
[<UnmanagedFunctionPointer(CallingConvention.Cdecl)>]
type ToastCallback = delegate of toast: uint32 * user_data: nativeint -> unit

/// Called when the user clicks an item. This also fires the action of the widget.
[<UnmanagedFunctionPointer(CallingConvention.Cdecl)>]
type BreadcrumbCallback = delegate of breadcrumb: uint32 * index: int * user_data: nativeint -> unit

/// Called when the user changes the score. This also fires the action of the widget.
[<UnmanagedFunctionPointer(CallingConvention.Cdecl)>]
type RatingChangedCallback = delegate of rating: uint32 * value: float32 * user_data: nativeint -> unit

/// Called when the user goes to another page. This also fires the action of the widget.
[<UnmanagedFunctionPointer(CallingConvention.Cdecl)>]
type PageChangedCallback = delegate of pagination: uint32 * page: int * user_data: nativeint -> unit

/// Called when the user moves, zooms or fits the view (Rplot_get_axis_range tells where it is).
[<UnmanagedFunctionPointer(CallingConvention.Cdecl)>]
type PlotViewCallback = delegate of plot: uint32 * user_data: nativeint -> unit

/// Called while the user drags a drag line. This also fires the action of the widget.
[<UnmanagedFunctionPointer(CallingConvention.Cdecl)>]
type PlotDragLineCallback = delegate of plot: uint32 * line: int * value: float * user_data: nativeint -> unit

/// Called when the user hides or shows a series from the legend.
[<UnmanagedFunctionPointer(CallingConvention.Cdecl)>]
type PlotSeriesCallback = delegate of plot: uint32 * series: int * visible: int * user_data: nativeint -> unit

/// Called when the user clicks a slice; `selected` tells whether it is now the selected one.
[<UnmanagedFunctionPointer(CallingConvention.Cdecl)>]
type ChartSliceCallback = delegate of chart: uint32 * slice: int * selected: int * user_data: nativeint -> unit

/// Called when the user clicks a cell of a heatmap.
[<UnmanagedFunctionPointer(CallingConvention.Cdecl)>]
type ChartCellCallback = delegate of chart: uint32 * row: int * column: int * value: float32 * user_data: nativeint -> unit

/// Called when the current page changes as the user scrolls. This also fires the action of the widget.
[<UnmanagedFunctionPointer(CallingConvention.Cdecl)>]
type PdfPageChangedCallback = delegate of view: uint32 * page: int * user_data: nativeint -> unit

/// Called when the user goes to another page (a swipe, the keys, a
/// dot, an arrow) and when the autoplay does. This also fires the action
/// of the widget.
[<UnmanagedFunctionPointer(CallingConvention.Cdecl)>]
type CarouselPageChangedCallback = delegate of carousel: uint32 * page: int * user_data: nativeint -> unit

/// Asks the application for a tile (z, x, y), or tells it that a tile asked for is no longer wanted.
[<UnmanagedFunctionPointer(CallingConvention.Cdecl)>]
type MapTileCallback = delegate of map: uint32 * z: int * x: int * y: int * user_data: nativeint -> unit

/// Called when the user clicks a marker.
[<UnmanagedFunctionPointer(CallingConvention.Cdecl)>]
type MapMarkerCallback = delegate of map: uint32 * marker: int * user_data: nativeint -> unit

/// Called when the user moves or zooms the map (during a drag, at the
/// end of an animated zoom), with its new center and zoom. This also fires
/// the action of the widget.
[<UnmanagedFunctionPointer(CallingConvention.Cdecl)>]
type MapViewCallback = delegate of map: uint32 * latitude: float * longitude: float * zoom: float * user_data: nativeint -> unit

/// Receives the result of a script: `result` is its value written
/// as JSON ("42", "\"text\"", "{\"a\":1}", "null"), or NULL when the
/// script failed, `error` then telling why.
[<UnmanagedFunctionPointer(CallingConvention.Cdecl)>]
type SystemWebViewResultCallback = delegate of view: uint32 * result: nativeint * error: nativeint * user_data: nativeint -> unit

/// Receives what the page sends with `window.raven.postMessage(value)`.
[<UnmanagedFunctionPointer(CallingConvention.Cdecl)>]
type SystemWebViewMessageCallback = delegate of view: uint32 * message: nativeint * user_data: nativeint -> unit

[<UnmanagedFunctionPointer(CallingConvention.Cdecl)>]
type SystemWebViewEventCallback = delegate of view: uint32 * event: SystemWebViewEvent * user_data: nativeint -> unit

[<UnmanagedFunctionPointer(CallingConvention.Cdecl)>]
type MediaEventCallback = delegate of player: uint32 * event: MediaEvent * user_data: nativeint -> unit

[<UnmanagedFunctionPointer(CallingConvention.Cdecl)>]
type VideoViewFullscreenCallback = delegate of view: uint32 * fullscreen: int * user_data: nativeint -> unit

/// Called when the user zoomed (to zoom other editors the same, or to keep it for the next time).
[<UnmanagedFunctionPointer(CallingConvention.Cdecl)>]
type TextEditorZoomCallback = delegate of editor: uint32 * zoom: float32 * user_data: nativeint -> unit

/// Called each time the editor gathers its proposals, with the
/// start of the word being typed: add your own with
/// Rtext_editor_add_completion (the fields of a structure, the answers of
/// a language server...). They are listed before the others.
[<UnmanagedFunctionPointer(CallingConvention.Cdecl)>]
type CompletionCallback = delegate of editor: uint32 * prefix: nativeint * user_data: nativeint -> unit

/// Called while the pointer moves over the text where no marker
/// is, with the position under it: the text returned (NULL or "" for
/// none) is shown as the tooltip, as a marker's message is (what a name
/// stands for, the value of a variable). The text must stay valid until
/// the next call.
[<UnmanagedFunctionPointer(CallingConvention.Cdecl)>]
type TextEditorHoverCallback = delegate of editor: uint32 * line: int * column: int * user_data: nativeint -> nativeint

/// Called after each change made by the user (typing, pasting,
/// undoing...) or by Rtext_editor_insert_text. The action of the widget
/// (OnChanged in XML) fires at the same time.
[<UnmanagedFunctionPointer(CallingConvention.Cdecl)>]
type TextEditorChangedCallback = delegate of editor: uint32 * user_data: nativeint -> unit

/// Called after each change of the document (typing, pasting, undoing, formatting, the set functions). The action of the widget (OnChanged) fires too.
[<UnmanagedFunctionPointer(CallingConvention.Cdecl)>]
type RichTextChangedCallback = delegate of editor: uint32 * user_data: nativeint -> unit

/// Called when a link is followed: Ctrl+click (Cmd+click), or a
/// click when the editor is read-only. Without a callback, a link
/// written action:name fires the action "name" and http, https and mailto
/// links open in the browser (Ropen_url).
[<UnmanagedFunctionPointer(CallingConvention.Cdecl)>]
type RichTextLinkCallback = delegate of editor: uint32 * url: nativeint * user_data: nativeint -> unit

/// Called when the tray icon is clicked (Rtray_set_clicked_callback).
[<UnmanagedFunctionPointer(CallingConvention.Cdecl)>]
type TrayClickedCallback = delegate of tray: uint32 * button: MouseButton * user_data: nativeint -> unit

/// Called when the user closes a panel, before it is deleted.
/// Return R_FALSE to keep the panel.
[<UnmanagedFunctionPointer(CallingConvention.Cdecl)>]
type DockCloseCallback = delegate of area: uint32 * panel: uint32 * user_data: nativeint -> int

/// Called when a panel leaves for a window of its own, once the
/// window and its floating area are made, before the panel goes there and
/// before anything is drawn.
/// area          The area the panel belongs to (its home).
/// panel         The panel that leaves.
/// window        The new window.
/// floating_area The dock area of the new window.
/// Returns: The content of the window: a widget that holds floating_area
/// (a VBox with a header bar above it, for a window made with
/// R_WINDOW_CUSTOM_HEADER), or R_INVALID_ID for floating_area itself.
[<UnmanagedFunctionPointer(CallingConvention.Cdecl)>]
type DockFloatWindowCallback = delegate of area: uint32 * panel: uint32 * window: uint32 * floating_area: uint32 * user_data: nativeint -> uint32

/// Called after the user moved, resized, showed or closed a panel.
[<UnmanagedFunctionPointer(CallingConvention.Cdecl)>]
type DockChangedCallback = delegate of area: uint32 * user_data: nativeint -> unit

/// Called when the user unfolds or folds the island. The action of the widget (OnChanged) fires too.
[<UnmanagedFunctionPointer(CallingConvention.Cdecl)>]
type IslandChangedCallback = delegate of island: uint32 * expanded: int * user_data: nativeint -> unit

/// Called each time the user changes the color: while dragging,
/// and when a code or a number is entered. The action of the widget
/// (OnChanged in XML) fires too.
[<UnmanagedFunctionPointer(CallingConvention.Cdecl)>]
type ColorChangedCallback = delegate of picker: uint32 * r: float32 * g: float32 * b: float32 * a: float32 * user_data: nativeint -> unit

/// The playhead moved: scrubbed by the user, or running by itself.
[<UnmanagedFunctionPointer(CallingConvention.Cdecl)>]
type TimelineTimeCallback = delegate of timeline: uint32 * seconds: float * user_data: nativeint -> unit

/// Something happened to an item; which thing depends on the function the callback was given to.
[<UnmanagedFunctionPointer(CallingConvention.Cdecl)>]
type TimelineItemCallback = delegate of timeline: uint32 * item: int * user_data: nativeint -> unit

/// Asked when the user is about to link two pins that may be
/// linked: return R_FALSE to refuse (a loop, a rule of the application).
[<UnmanagedFunctionPointer(CallingConvention.Cdecl)>]
type NodeGraphConnectCallback = delegate of graph: uint32 * output_pin: int * input_pin: int * user_data: nativeint -> int

/// Something happened to a link or to a node; which thing depends on the function the callback was given to.
[<UnmanagedFunctionPointer(CallingConvention.Cdecl)>]
type NodeGraphItemCallback = delegate of graph: uint32 * item: int * user_data: nativeint -> unit

/// Right click: `node` is the node under the pointer (selected first),
/// or 0 on the empty canvas; x, y are in the widget (Rnode_graph_to_canvas).
/// Without this callback the right button does nothing.
[<UnmanagedFunctionPointer(CallingConvention.Cdecl)>]
type NodeGraphContextCallback = delegate of graph: uint32 * node: int * x: float32 * y: float32 * user_data: nativeint -> unit

/// Something happened at a point of the canvas: `item` depends on the
/// function the callback was given to; x, y are in canvas units (as node positions).
[<UnmanagedFunctionPointer(CallingConvention.Cdecl)>]
type NodeGraphPointCallback = delegate of graph: uint32 * item: int * x: float32 * y: float32 * user_data: nativeint -> unit

/// A block changed (0: several, or one was deleted), or a script was clicked (its top block).
[<UnmanagedFunctionPointer(CallingConvention.Cdecl)>]
type BlockEditorCallback = delegate of editor: uint32 * block: int * user_data: nativeint -> unit

/// Right click: on a block (0 on the canvas), at x, y in the widget.
[<UnmanagedFunctionPointer(CallingConvention.Cdecl)>]
type BlockEditorContextCallback = delegate of editor: uint32 * block: int * x: float32 * y: float32 * user_data: nativeint -> unit

/// A line, or its number in the gutter, was clicked. `side` is the side
/// of the line clicked (in unified mode: the left side for a removed line
/// and for the left column of numbers, else the right side), `line` its
/// number on that side, from 1.
[<UnmanagedFunctionPointer(CallingConvention.Cdecl)>]
type DiffViewLineCallback = delegate of diff_view: uint32 * side: DiffSide * line: int * in_gutter: int * user_data: nativeint -> unit

/// Called when a dialog closes. `result` is the value given to Rdialog_close, 0 when dismissed.
[<UnmanagedFunctionPointer(CallingConvention.Cdecl)>]
type DialogClosedCallback = delegate of content: uint32 * result: int * user_data: nativeint -> unit

/// Called when the user chooses: a double click or Enter on a file,
/// the Open / Save button. `path` is the first chosen path; with several
/// files, read them with Rfile_browser_get_selection. The action of the
/// widget (OnActivated in XML) fires at the same time.
[<UnmanagedFunctionPointer(CallingConvention.Cdecl)>]
type FileBrowserCallback = delegate of browser: uint32 * path: nativeint * user_data: nativeint -> unit

[<UnmanagedFunctionPointer(CallingConvention.Cdecl)>]
type NotificationFallback = delegate of title: nativeint * body: nativeint * urgency: NotificationUrgency * user_data: nativeint -> unit

[<UnmanagedFunctionPointer(CallingConvention.Cdecl)>]
type NotificationClickedCallback = delegate of user_data: nativeint -> unit

/// Called on the UI thread when the user clicks a notification or
/// one of its buttons, or dismisses it. `tag` names the notification,
/// `action` is the id of the button for R_NOTIFICATION_ACTION_INVOKED, else NULL.
/// NULL: none.
[<UnmanagedFunctionPointer(CallingConvention.Cdecl)>]
type NotificationCallback = delegate of tag: nativeint * event: NotificationEvent * action: nativeint * user_data: nativeint -> unit

/// The answer to Rpermission_request.
[<UnmanagedFunctionPointer(CallingConvention.Cdecl)>]
type PermissionCallback = delegate of permission: Permission * status: PermissionStatus * user_data: nativeint -> unit

/// The end of a request of a picker, the camera, a save or a share
/// sheet. `files` (count of them) are what it gave: none unless `result` is
/// R_DEVICE_DONE. Called on the UI thread, once.
[<UnmanagedFunctionPointer(CallingConvention.Cdecl)>]
type DeviceCallback = delegate of result: DeviceResult * files: nativeint * count: int * user_data: nativeint -> unit

/// The answer to a request made before the application was started
/// again (Rdevice_set_restored_callback): `request` tells which kind it was,
/// the rest is what its RDeviceCallback would have been given.
[<UnmanagedFunctionPointer(CallingConvention.Cdecl)>]
type DeviceRestoredCallback = delegate of request: DeviceRequest * result: DeviceResult * files: nativeint * count: int * user_data: nativeint -> unit

/// Called on the render thread each time the window is rendered.
/// State you bind (pipeline, descriptor sets, viewport, scissor) does not
/// need to be restored. NULL removes the callback.
[<UnmanagedFunctionPointer(CallingConvention.Cdecl)>]
type ViewportDrawCallback = delegate of info: nativeint * user_data: nativeint -> unit

/// Called on the UI thread when the pixel size changes: resize your render target here.
[<UnmanagedFunctionPointer(CallingConvention.Cdecl)>]
type ViewportResizeCallback = delegate of viewport: uint32 * width: int * height: int * user_data: nativeint -> unit

[<UnmanagedFunctionPointer(CallingConvention.Cdecl)>]
type PaintCallback = delegate of widget: uint32 * painter: nativeint * width: float32 * height: float32 * user_data: nativeint -> unit

[<UnmanagedFunctionPointer(CallingConvention.Cdecl)>]
type MeasureCallback = delegate of widget: uint32 * width: nativeint * height: nativeint * user_data: nativeint -> unit

/// Called each time a file was loaded again.
/// path The file given when the interface was created.
/// ok   R_FALSE when the file could not be used (the interface is unchanged).
///
/// Widgets that had to be built again have new handles: this is the
/// place to look them up again (Rwidget_find).
[<UnmanagedFunctionPointer(CallingConvention.Cdecl)>]
type XmlReloadCallback = delegate of path: nativeint * ok: int * user_data: nativeint -> unit

/// Tags made by code. A library or an application that builds a widget of
/// its own (a R_WIDGET_CUSTOM with its callbacks, or an assembly of
/// widgets) can give it a tag: documents then write &lt;MyWidget .../&gt; as
/// they write &lt;Button/&gt;.
///
/// `create` makes the widget and returns it. `set_attribute` (may be
/// NULL) receives the attributes of the element before Raven looks at
/// them: it returns R_TRUE for those it understands, R_FALSE to leave
/// them to the widget (Name, Width, Slot..., and what its type knows).
/// Rwidget_set_attribute goes through it too.
[<UnmanagedFunctionPointer(CallingConvention.Cdecl)>]
type XmlTagCreateCallback = delegate of tag: nativeint * user_data: nativeint -> uint32

[<UnmanagedFunctionPointer(CallingConvention.Cdecl)>]
type XmlTagAttributeCallback = delegate of widget: uint32 * name: nativeint * value: nativeint * user_data: nativeint -> int

/// Where app.log writes: the standard output when NULL.
[<UnmanagedFunctionPointer(CallingConvention.Cdecl)>]
type ScriptLogCallback = delegate of message: nativeint * user_data: nativeint -> unit

/// Receives the diagnostics of the scripts instead of the error
/// callback. `text` is the whole message, as the command line shows it;
/// `code` is its code ("RS102"); `line` and `column` start at 1 (0 when
/// the diagnostic has no place). NULL gives them back to the error callback.
[<UnmanagedFunctionPointer(CallingConvention.Cdecl)>]
type ScriptDiagnosticCallback = delegate of severity: Severity * code: nativeint * file: nativeint * line: int * column: int * text: nativeint * user_data: nativeint -> unit

[<UnmanagedFunctionPointer(CallingConvention.Cdecl)>]
type LocaleChangedCallback = delegate of language: nativeint * user_data: nativeint -> unit

[<UnmanagedFunctionPointer(CallingConvention.Cdecl)>]
type AccessiblePressCallback = delegate of widget: uint32 * user_data: nativeint -> unit

[<Literal>]
let RAVEN_VERSION_MAJOR = 0
[<Literal>]
let RAVEN_VERSION_MINOR = 3
[<Literal>]
let RAVEN_VERSION_PATCH = 1
[<Literal>]
let RAVEN_API_VERSION = "0.3"
[<Literal>]
let R_FALSE = 0
[<Literal>]
let R_TRUE = 1
[<Literal>]
let R_INVALID_ID = 0xFFFFFFFFu
[<Literal>]
let R_COLOR_COUNT = 43
[<Literal>]
let R_METRIC_COUNT = 20

/// Starts the library with default settings on the given backend.
/// The calling thread becomes the UI thread.
/// Returns: R_TRUE on success. On failure, see Rerror_get_last.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rinit", ExactSpelling = true)>]
extern int Rinit(Backend backend)

/// Starts the library with explicit settings.
/// desc Settings, or NULL for the defaults.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rinit_ex", ExactSpelling = true)>]
extern int Rinit_ex(nativeint desc)

/// Destroys every window, widget and resource, stops the worker and
/// render threads and releases the backend.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rshutdown", ExactSpelling = true)>]
extern unit Rshutdown()

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Ris_initialized", ExactSpelling = true)>]
extern int Ris_initialized()

/// Returns: The library version, e.g. "0.1.0".
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rget_version", ExactSpelling = true)>]
extern nativeint Rget_version()

/// Replaces the allocator of Raven with the functions of the
/// application (an engine allocator, a tracker...). NULL selects the
/// allocator of Raven again. Must be called before Rinit, and before any
/// other function that allocates. The functions are called from several
/// threads; alloc must return memory aligned for any type (16 bytes).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rset_allocator", ExactSpelling = true)>]
extern unit Rset_allocator(nativeint allocator)

/// Returns: An allocator that forwards to malloc, realloc and free of the C
/// runtime: Rset_allocator(Rallocator_get_system()) is how memory tools
/// that follow malloc (Valgrind, heap profilers) see the blocks of Raven.
/// The environment variable RAVEN_ALLOCATOR=system does the same without
/// recompiling, and it is the default in a build with AddressSanitizer.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rallocator_get_system", ExactSpelling = true)>]
extern nativeint Rallocator_get_system()

/// Memory from the allocator of Raven (or from the one given to
/// Rset_allocator), for the application: custom widgets, pixel buffers.
/// Aligned on 16 bytes. Never returns NULL: running out of memory is a
/// fatal error. Thread-safe.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rmemory_alloc", ExactSpelling = true)>]
extern nativeint Rmemory_alloc(unativeint size)

/// Resizes a block, keeping its content. A NULL block is allocated. Thread-safe.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rmemory_realloc", ExactSpelling = true)>]
extern nativeint Rmemory_realloc(nativeint ptr, unativeint size)

/// Frees a block. NULL is ignored. Thread-safe.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rmemory_free", ExactSpelling = true)>]
extern unit Rmemory_free(nativeint ptr)

/// What the library holds right now. Thread-safe.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rmemory_get_stats", ExactSpelling = true)>]
extern unit Rmemory_get_stats(nativeint stats)

/// Walks the whole heap of Raven and verifies its structure.
/// Returns: R_FALSE when it is corrupted (a buffer overrun wrote over a block
/// header). Slow: for tests and for hunting a bug. Thread-safe.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rmemory_check", ExactSpelling = true)>]
extern int Rmemory_check()

/// Returns to the OS the regions of the heap that hold nothing. Thread-safe.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rmemory_trim", ExactSpelling = true)>]
extern unit Rmemory_trim()

/// Produces one frame: processes the pending OS events without
/// waiting, runs the posted tasks and the timers, then lays out, paints and
/// submits every window that changed. A window in which nothing changed is
/// not drawn again, so the call is cheap when the UI is idle.
/// Returns: R_FALSE once Rquit was called or the last window is closed.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rdraw_frame", ExactSpelling = true)>]
extern int Rdraw_frame()

/// Same as Rdraw_frame, but first sleeps until there is something to
/// do: an OS event, a posted task, a timer, an animation, a pending redraw.
/// timeout_seconds Longest sleep. Negative sleeps without limit, 0
/// does not sleep.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwait_frame", ExactSpelling = true)>]
extern int Rwait_frame(float timeout_seconds)

/// Makes Rdraw_frame and Rwait_frame return R_FALSE. Thread-safe.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rquit", ExactSpelling = true)>]
extern unit Rquit(int exit_code)

/// Returns: The code given to Rquit, 0 when the last window was closed.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rget_exit_code", ExactSpelling = true)>]
extern int Rget_exit_code()

/// Returns: R_FALSE once Rquit was called or every window is closed.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Ris_running", ExactSpelling = true)>]
extern int Ris_running()

/// Processes the pending OS events without producing a frame.
/// Rdraw_frame does it already: only useful to keep the windows responsive
/// during a long operation.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rpoll_events", ExactSpelling = true)>]
extern unit Rpoll_events()

/// Sleeps until an OS event, a posted task, a timer or a pending
/// redraw, and processes the OS events. Rwait_frame does it already.
/// timeout_seconds Maximum wait. Negative waits without limit.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwait_events", ExactSpelling = true)>]
extern unit Rwait_events(float timeout_seconds)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rset_frame_callback", ExactSpelling = true)>]
extern unit Rset_frame_callback(FrameCallback callback, nativeint user_data)

/// Returns: Seconds between the last two frames.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rget_delta_time", ExactSpelling = true)>]
extern float Rget_delta_time()

/// Returns: Seconds elapsed since Rinit, from a monotonic clock. Thread-safe.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rget_time", ExactSpelling = true)>]
extern float Rget_time()

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rset_app_event_callback", ExactSpelling = true)>]
extern unit Rset_app_event_callback(AppEventCallback callback, nativeint user_data)

/// Returns: R_TRUE between R_APP_DID_PAUSE and R_APP_WILL_RESUME: the application is in the background.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Ris_app_paused", ExactSpelling = true)>]
extern int Ris_app_paused()

/// Handles an RAppEvent as if the system had sent it: for tests,
/// and for a host application (raven_host.h) that knows the lifecycle.
/// UI thread.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rinject_app_event", ExactSpelling = true)>]
extern unit Rinject_app_event(AppEvent event)

/// Scale of the whole interface, on top of the one of the monitor
/// (RInitDesc.ui_scale at start): every window is laid out again. 0.25 .. 4.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rset_ui_scale", ExactSpelling = true)>]
extern unit Rset_ui_scale(float32 scale)

/// R_TRUE: every frame waits for the vertical synchronization of the
/// screen (no tearing, no wasted frames); R_FALSE: as fast as possible
/// (RInitDesc.disable_vsync at start). Takes effect at the next frame.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rset_vsync", ExactSpelling = true)>]
extern unit Rset_vsync(int enabled)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rget_vsync", ExactSpelling = true)>]
extern int Rget_vsync()

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rget_ui_scale", ExactSpelling = true)>]
extern float32 Rget_ui_scale()

/// R_FALSE makes every change immediate: for users who ask for
/// reduced motion (Raccessibility_set_reduce_motion), and for tests that
/// read the state right after an input.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rset_animations_enabled", ExactSpelling = true)>]
extern unit Rset_animations_enabled(int enabled)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rget_animations_enabled", ExactSpelling = true)>]
extern int Rget_animations_enabled()

/// Multiplies the speed of every animation. 1 is the default, 0.25 a slow motion.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rset_animation_speed", ExactSpelling = true)>]
extern unit Rset_animation_speed(float32 speed)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rget_animation_speed", ExactSpelling = true)>]
extern float32 Rget_animation_speed()

/// When positive, each frame advances the animations by exactly this
/// many seconds instead of the time really elapsed: frames rendered one by
/// one for a video or a screenshot, deterministic tests. 0 follows the clock.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rset_animation_time_step", ExactSpelling = true)>]
extern unit Rset_animation_time_step(float seconds)

/// Queues a function to run on the UI thread during the next frame
/// and wakes Rwait_frame. Thread-safe: this is how worker threads touch the UI.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtask_post", ExactSpelling = true)>]
extern unit Rtask_post(TaskCallback task, nativeint user_data)

/// Runs a function on a worker thread of the job system. Thread-safe.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtask_run_async", ExactSpelling = true)>]
extern unit Rtask_run_async(TaskCallback task, nativeint user_data)

/// Splits [0, count) into ranges of at most `grain` items and runs them
/// on the worker threads and the calling thread. Returns when all are done.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rparallel_for", ExactSpelling = true)>]
extern unit Rparallel_for(uint32 count, uint32 grain, ParallelRangeCallback ``function``, nativeint user_data)

/// Wakes Rwait_frame and Rwait_events from any thread.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwake_up", ExactSpelling = true)>]
extern unit Rwake_up()

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rget_worker_thread_count", ExactSpelling = true)>]
extern int Rget_worker_thread_count()

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Ris_ui_thread", ExactSpelling = true)>]
extern int Ris_ui_thread()

/// Calls a function on the UI thread after `interval_seconds`.
/// repeat R_TRUE to fire repeatedly, R_FALSE to fire once and delete itself.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtimer_create", ExactSpelling = true)>]
extern uint32 Rtimer_create(float interval_seconds, int repeat, TimerCallback callback, nativeint user_data)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtimer_destroy", ExactSpelling = true)>]
extern unit Rtimer_destroy(uint32 timer)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtimer_is_valid", ExactSpelling = true)>]
extern int Rtimer_is_valid(uint32 timer)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Raction_bind", ExactSpelling = true)>]
extern unit Raction_bind([<MarshalAs(UnmanagedType.LPUTF8Str)>] string name, ActionCallback callback, nativeint user_data)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Raction_unbind", ExactSpelling = true)>]
extern unit Raction_unbind([<MarshalAs(UnmanagedType.LPUTF8Str)>] string name)

/// Fires an action as a widget would: the function bound to the
/// name is called, or the default handler. What a tool bar button, a
/// script or a test uses to do what a menu item does.
/// sender Passed to the function; R_INVALID_ID when there is none.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Raction_fire", ExactSpelling = true)>]
extern unit Raction_fire([<MarshalAs(UnmanagedType.LPUTF8Str)>] string name, uint32 sender)

/// Receives every action that has no bound function and is not one of the built-in actions (e.g. a script bridge).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Raction_set_default_handler", ExactSpelling = true)>]
extern unit Raction_set_default_handler(ActionCallback callback, nativeint user_data)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Raction_bind_with_parameters", ExactSpelling = true)>]
extern int Raction_bind_with_parameters([<MarshalAs(UnmanagedType.LPUTF8Str)>] string name, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string signature, ActionParametersCallback callback, nativeint user_data)

/// Returns: The widget whose event fired the action, R_INVALID_ID when a script calls it.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Raction_get_sender", ExactSpelling = true)>]
extern uint32 Raction_get_sender(nativeint context)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Raction_get_name", ExactSpelling = true)>]
extern nativeint Raction_get_name(nativeint context)

/// Returns: The number of arguments given: the parameters of the signature, fewer when an event gives fewer... never more.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Raction_get_argument_count", ExactSpelling = true)>]
extern int Raction_get_argument_count(nativeint context)

/// The arguments, by position from 0. A wrong index or type reports an error and gives 0, "" or R_FALSE.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Raction_get_number", ExactSpelling = true)>]
extern float Raction_get_number(nativeint context, int index)

/// Returns: Valid until the function returns.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Raction_get_string", ExactSpelling = true)>]
extern nativeint Raction_get_string(nativeint context, int index)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Raction_get_bool", ExactSpelling = true)>]
extern int Raction_get_bool(nativeint context, int index)

/// The value returned to the script; of the type of the signature (what is set last counts).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Raction_return_number", ExactSpelling = true)>]
extern unit Raction_return_number(nativeint context, float value)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Raction_return_string", ExactSpelling = true)>]
extern unit Raction_return_string(nativeint context, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string value)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Raction_return_bool", ExactSpelling = true)>]
extern unit Raction_return_bool(nativeint context, int value)

/// The function failed: the script that called it stops with error
/// RS205 and this message (the application goes on; so does the next event).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Raction_fail", ExactSpelling = true)>]
extern unit Raction_fail(nativeint context, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string message)

/// The actions Raven knows by itself: an interface written in XML
/// uses them with no C at all (OnClicked="app.quit").
///
///   app.quit                          quits (Rquit(0))
///   window.close, window.minimize,    the window of the widget
///   window.maximize, window.restore   (maximize goes back when it already is)
///   window.picture_in_picture         in and out of picture in picture
///   island.expand, island.fold,       the island of that window
///   island.toggle
///   theme.dark, theme.light,          the look of Raven, dark or light
///   theme.toggle
///   theme:NAME                        Rtheme_use(NAME): a theme loaded or built in
///   language:CODE                     Rlocale_set_language(CODE)
///   open:ADDRESS                      Ropen_url (https:, mailto:, a file)
///   copy:TEXT                         the text to the clipboard
///   show:NAME, hide:NAME, toggle:NAME the widget named NAME in the window (hidden: Collapsed)
///   enable:NAME, disable:NAME
///   focus:NAME
///   page:NAME=2, page:NAME=+1         what a Switcher, a TabView, a ComboBox or a ListView
///                                     shows; +1 and -1 step, and go round
///
/// A function bound to one of these names (Raction_bind) replaces it; the
/// default handler receives the others only.
/// enabled R_FALSE turns them all off: a design tool that shows
/// interfaces without running them. On by default.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Raction_set_builtins", ExactSpelling = true)>]
extern unit Raction_set_builtins(int enabled)

/// Returns: R_TRUE when the name is one of the built-in actions (Raction_set_builtins), whether they are on or not.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Raction_is_builtin", ExactSpelling = true)>]
extern int Raction_is_builtin([<MarshalAs(UnmanagedType.LPUTF8Str)>] string name)

/// Opens an address with the program the user has for it: a web
/// page in the browser, a mailto: in the mail program, a file in its
/// application. Returns at once. On iOS and Android the system opens it
/// (a web page, a tel:, a mailto:; not a file: share it with Rshare_show),
/// and Raven must be initialized and this be called on the UI thread.
/// Returns: R_FALSE when the OS could not be asked (nothing tells whether
/// a program then really opened it).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Ropen_url", ExactSpelling = true)>]
extern int Ropen_url([<MarshalAs(UnmanagedType.LPUTF8Str)>] string url)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rclipboard_set_text", ExactSpelling = true)>]
extern unit Rclipboard_set_text([<MarshalAs(UnmanagedType.LPUTF8Str)>] string text)

/// Copies one content in two formats: `html` for the programs that
/// paste formatting (word processors, chat, mail) and `text` for the
/// others (editors, terminals). Each program takes the format it prefers.
/// Where the window system has no clipboard formats, or `html` is NULL,
/// it is Rclipboard_set_text(text).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rclipboard_set_html", ExactSpelling = true)>]
extern unit Rclipboard_set_html([<MarshalAs(UnmanagedType.LPUTF8Str)>] string text, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string html)

/// Returns: The clipboard text, or "" when empty. Valid until the next call.
/// On iOS a read that does not follow a paste of the user (the Paste of a
/// menu, a button, Command-V) shows the system's question "Allow Paste?",
/// and on Android 12+ the system says that the application pasted: read it
/// when the user pastes, not to look at it. Android lets only the
/// application in front read it.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rclipboard_get_text", ExactSpelling = true)>]
extern nativeint Rclipboard_get_text()

/// Returns: R_TRUE when the clipboard holds text, without reading it (no
/// question of the system on iOS): to enable a Paste button.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rclipboard_has_text", ExactSpelling = true)>]
extern int Rclipboard_has_text()

/// Replaces what the clipboard holds with one content in several
/// formats (RDataItem): each program pastes the one it prefers.
/// Returns: R_TRUE when every format was put on the clipboard; R_FALSE when
/// some could not be (a window system that only takes text: X11 and
/// Wayland for now, where the text/plain item, if any, still is).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rclipboard_set_data", ExactSpelling = true)>]
extern int Rclipboard_set_data(nativeint items, int count)

/// Returns: R_TRUE when the clipboard holds this format (Rclipboard_set_data), or one Raven converts to it.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rclipboard_has_data", ExactSpelling = true)>]
extern int Rclipboard_has_data([<MarshalAs(UnmanagedType.LPUTF8Str)>] string mime)

/// What the clipboard holds in one format, converted from the
/// native one when needed (a bitmap given as image/png...).
/// Returns: The bytes, followed by a '\0' that `size` does not count, to
/// release with Rmemory_free; NULL when the clipboard does not hold it.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rclipboard_get_data", ExactSpelling = true)>]
extern nativeint Rclipboard_get_data([<MarshalAs(UnmanagedType.LPUTF8Str)>] string mime, nativeint size)

/// Copies a picture: RGBA8 pixels, straight alpha, rows `stride`
/// bytes apart (0: width * 4). It goes on the clipboard as image/png
/// (and as the bitmaps of the system), so that image editors, documents
/// and mail paste it.
/// Returns: R_FALSE when it could not be put there.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rclipboard_set_image", ExactSpelling = true)>]
extern int Rclipboard_set_image(nativeint rgba, int width, int height, int stride)

/// Returns: R_TRUE when the clipboard holds a picture Rclipboard_get_image can read.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rclipboard_has_image", ExactSpelling = true)>]
extern int Rclipboard_has_image()

/// The picture on the clipboard (copied from any program: PNG,
/// TIFF, a bitmap...), as tightly packed RGBA8 pixels, straight alpha.
/// Returns: The pixels, to release with Rpixels_free; NULL when there is
/// none (or no decoder: RAVEN_WITH_STB_IMAGE off).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rclipboard_get_image", ExactSpelling = true)>]
extern nativeint Rclipboard_get_image(nativeint width, nativeint height)

/// Retrieves and clears the last recorded error.
/// detail   Optional output: human-readable description.
/// severity Optional output: severity of the error.
/// Returns: R_NO_ERROR when nothing was recorded.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rerror_get_last", ExactSpelling = true)>]
extern Error Rerror_get_last(nativeint detail, nativeint severity)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rerror_to_string", ExactSpelling = true)>]
extern nativeint Rerror_to_string(Error error)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rseverity_to_string", ExactSpelling = true)>]
extern nativeint Rseverity_to_string(Severity severity)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rerror_set_callback", ExactSpelling = true)>]
extern unit Rerror_set_callback(ErrorCallback callback)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rset_device_reset_callback", ExactSpelling = true)>]
extern unit Rset_device_reset_callback(DeviceResetCallback callback, nativeint user_data)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwindow_get_frame_stats", ExactSpelling = true)>]
extern unit Rwindow_get_frame_stats(uint32 window, nativeint stats)

/// Opens a top-level window.
/// width,height Client size in logical units.
/// flags        Bitmask of RWindowFlags.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwindow_create", ExactSpelling = true)>]
extern uint32 Rwindow_create([<MarshalAs(UnmanagedType.LPUTF8Str)>] string title, int width, int height, uint32 flags)

/// Closes a window and deletes its content widgets.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwindow_destroy", ExactSpelling = true)>]
extern unit Rwindow_destroy(uint32 window)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwindow_is_valid", ExactSpelling = true)>]
extern int Rwindow_is_valid(uint32 window)

/// Number of windows of the application: every window made with
/// Rwindow_create or from XML that is not destroyed yet, the hidden ones,
/// the splash screen, owned windows (Rwindow_set_owner), the floating
/// windows of dock areas and a window Raven opened to show a dialog
/// included. The window of an inspector (Rwindow_get_inspector) and the
/// one that shows an island in the camera housing are not counted: they
/// belong to their window. A window is no longer counted from the moment
/// it starts to be destroyed (Rwindow_destroy, closed, or with its
/// owner). Menus, lists and popups are inside their window
/// (Rwindow_get_popup_count).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwindow_get_count", ExactSpelling = true)>]
extern int Rwindow_get_count()

/// Returns: The index-th window, from 0 to Rwindow_get_count() - 1, in the
/// order they were created; R_INVALID_ID out of range. Destroying a window
/// moves the ones after it down, and takes the windows it owns with it:
/// to destroy several, read the handles first, then destroy the ones that
/// are still valid (Rwindow_is_valid).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwindow_get_at", ExactSpelling = true)>]
extern uint32 Rwindow_get_at(int index)

/// Sets the root widget of the window. The window takes ownership of
/// the widget; the previous content is deleted.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwindow_set_content", ExactSpelling = true)>]
extern unit Rwindow_set_content(uint32 window, uint32 widget)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwindow_get_content", ExactSpelling = true)>]
extern uint32 Rwindow_get_content(uint32 window)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwindow_set_title", ExactSpelling = true)>]
extern unit Rwindow_set_title(uint32 window, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string title)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwindow_get_title", ExactSpelling = true)>]
extern nativeint Rwindow_get_title(uint32 window)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwindow_set_size", ExactSpelling = true)>]
extern unit Rwindow_set_size(uint32 window, int width, int height)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwindow_get_size", ExactSpelling = true)>]
extern unit Rwindow_get_size(uint32 window, nativeint width, nativeint height)

/// The part of the window the system covers (status bar, notch,
/// home indicator, navigation bar), in logical units. The content of the
/// window is laid out inside it already. All 0 on desktop.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwindow_get_safe_area", ExactSpelling = true)>]
extern unit Rwindow_get_safe_area(uint32 window, nativeint insets)

/// The part of the window the on-screen keyboard covers (only
/// `bottom` is set), in logical units; 0 when it is hidden or there is
/// none (desktop). The content is laid out above it already, and the
/// field that has the focus is scrolled into view above it, by the
/// ScrollBoxes that hold it, when the keyboard comes or changes height,
/// when the window turns, and when another field takes the focus.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwindow_get_keyboard_area", ExactSpelling = true)>]
extern unit Rwindow_get_keyboard_area(uint32 window, nativeint insets)

/// Called when the on-screen keyboard appears, changes height or goes away (mobile). NULL removes it.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwindow_set_keyboard_callback", ExactSpelling = true)>]
extern unit Rwindow_set_keyboard_callback(uint32 window, KeyboardCallback callback, nativeint user_data)

/// No widget of the window has the keyboard focus any more: on mobile, the on-screen keyboard goes away.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwindow_clear_focus", ExactSpelling = true)>]
extern unit Rwindow_clear_focus(uint32 window)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwindow_set_back_callback", ExactSpelling = true)>]
extern unit Rwindow_set_back_callback(uint32 window, BackCallback callback, nativeint user_data)

/// R_TRUE while the application has somewhere to go back to (a page
/// under the one shown). Android 13 and later ask for Back only while the
/// window wants it (predictive back): at the root page the system handles
/// Back itself and animates back to the home screen. Default R_FALSE.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwindow_set_back_enabled", ExactSpelling = true)>]
extern unit Rwindow_set_back_enabled(uint32 window, int enabled)

/// Returns: R_TRUE while Back would be taken: a popup or dialog is open, or Rwindow_set_back_enabled said so.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwindow_wants_back", ExactSpelling = true)>]
extern int Rwindow_wants_back(uint32 window)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwindow_set_min_size", ExactSpelling = true)>]
extern unit Rwindow_set_min_size(uint32 window, int width, int height)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwindow_set_position", ExactSpelling = true)>]
extern unit Rwindow_set_position(uint32 window, int x, int y)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwindow_get_position", ExactSpelling = true)>]
extern unit Rwindow_get_position(uint32 window, nativeint x, nativeint y)

/// Size of the drawable area in pixels.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwindow_get_framebuffer_size", ExactSpelling = true)>]
extern unit Rwindow_get_framebuffer_size(uint32 window, nativeint width, nativeint height)

/// Returns: Pixels per logical unit (monitor scale x global UI scale).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwindow_get_scale", ExactSpelling = true)>]
extern float32 Rwindow_get_scale(uint32 window)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwindow_show", ExactSpelling = true)>]
extern unit Rwindow_show(uint32 window)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwindow_hide", ExactSpelling = true)>]
extern unit Rwindow_hide(uint32 window)

/// Shows the window in front of the others with the keyboard, and
/// makes the application the active one. Rwindow_show alone does not take
/// the keyboard from another application (a prompt that appears while the
/// user types elsewhere); this is for a window the user just asked for (a
/// card opened from a tray icon). Where the system has no such request,
/// the same as Rwindow_show.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwindow_focus", ExactSpelling = true)>]
extern unit Rwindow_focus(uint32 window)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwindow_maximize", ExactSpelling = true)>]
extern unit Rwindow_maximize(uint32 window)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwindow_minimize", ExactSpelling = true)>]
extern unit Rwindow_minimize(uint32 window)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwindow_restore", ExactSpelling = true)>]
extern unit Rwindow_restore(uint32 window)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwindow_is_maximized", ExactSpelling = true)>]
extern int Rwindow_is_maximized(uint32 window)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwindow_is_minimized", ExactSpelling = true)>]
extern int Rwindow_is_minimized(uint32 window)

/// Returns: R_TRUE while the window is the one the user is working in.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwindow_is_active", ExactSpelling = true)>]
extern int Rwindow_is_active(uint32 window)

/// Asks to close the window, as the close button of its title bar
/// does: the close callback is asked first and may refuse.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwindow_close", ExactSpelling = true)>]
extern unit Rwindow_close(uint32 window)

/// Custom headers. Call these from a mouse-down handler, while the left
/// button is held: the window follows the pointer until the button is
/// released (the widget does not receive the release). A
/// R_WIDGET_HEADER_BAR and the widgets given to Rwidget_set_window_drag do
/// it by themselves.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwindow_begin_move", ExactSpelling = true)>]
extern unit Rwindow_begin_move(uint32 window)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwindow_begin_resize", ExactSpelling = true)>]
extern unit Rwindow_begin_resize(uint32 window, WindowEdge edge)

/// Icon of the window (title bar, task bar), from tightly packed
/// RGBA8 pixels; NULL goes back to the default: on Windows the first icon
/// of the executable, when it has one. Windows and X11.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwindow_set_icon", ExactSpelling = true)>]
extern unit Rwindow_set_icon(uint32 window, nativeint rgba, int width, int height)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwindow_set_clear_color", ExactSpelling = true)>]
extern unit Rwindow_set_clear_color(uint32 window, float32 r, float32 g, float32 b, float32 a)

/// Image drawn behind the content, scaled to cover the window:
/// what the glass of a glass theme looks through. R_INVALID_ID removes it.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwindow_set_background", ExactSpelling = true)>]
extern unit Rwindow_set_background(uint32 window, uint32 texture)

/// Chooses what shows behind a window created with
/// R_WINDOW_TRANSPARENT (see RBackdrop). With anything but
/// R_BACKDROP_NONE the window is not cleared with its color and the
/// wallpaper of the theme is not drawn: only what the widgets draw hides
/// the screen. In XML: &lt;Window Backdrop="Blur"&gt;.
/// Returns: R_TRUE when the window system does it; R_FALSE (the window
/// then stays as it was) without R_WINDOW_TRANSPARENT, or when it cannot.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwindow_set_backdrop", ExactSpelling = true)>]
extern int Rwindow_set_backdrop(uint32 window, Backdrop backdrop)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwindow_get_backdrop", ExactSpelling = true)>]
extern Backdrop Rwindow_get_backdrop(uint32 window)

/// Gives the window a theme of its own, by name ("Dark",
/// "WindowsLight", or a theme of Rtheme_load): everything inside it (its
/// content, its island, its menus, lists and dialogs, its background) is
/// drawn with that theme, while the other windows keep the one of the
/// application (Rtheme_use). A widget given Rwidget_set_theme keeps its own.
/// In XML: &lt;Window Theme="..."&gt;.
/// name NULL or "": the theme of the application again.
/// Returns: R_FALSE, after reporting an error, when no theme has that name.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwindow_set_theme", ExactSpelling = true)>]
extern int Rwindow_set_theme(uint32 window, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string name)

/// Returns: Name of the theme the window is drawn with (the one of the application when it has none of its own).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwindow_get_theme", ExactSpelling = true)>]
extern nativeint Rwindow_get_theme(uint32 window)

/// Returns: R_TRUE when the window has a theme of its own (Rwindow_set_theme).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwindow_has_own_theme", ExactSpelling = true)>]
extern int Rwindow_has_own_theme(uint32 window)

/// Opacity of the whole window, its frame included, from 0 to 1:
/// a window that fades, a tool that lets what is under it show.
/// Returns: R_FALSE when the window system cannot do it.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwindow_set_opacity", ExactSpelling = true)>]
extern int Rwindow_set_opacity(uint32 window, float32 opacity)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwindow_get_opacity", ExactSpelling = true)>]
extern float32 Rwindow_get_opacity(uint32 window)

/// Keeps the window above the other windows (splash screens, tools).
/// Returns: R_FALSE when the window system cannot do it.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwindow_set_topmost", ExactSpelling = true)>]
extern int Rwindow_set_topmost(uint32 window, int topmost)

/// Gives the window an owner (a tool window or an inspector of the
/// main window): it stays above its owner, has no button of its own in the
/// taskbar, is minimized and restored with it (where the window system
/// does it: Windows, X11), and is destroyed with it (everywhere: Raven
/// destroys the windows a window owns before the window). R_INVALID_ID
/// gives the window back its independence.
/// Returns: R_FALSE when the window system cannot keep the window with its
/// owner (it is still destroyed with it), or when the owner is not valid
/// or is owned by the window (nothing is changed then).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwindow_set_owner", ExactSpelling = true)>]
extern int Rwindow_set_owner(uint32 window, uint32 owner)

/// Returns: The owner of the window (Rwindow_set_owner), or R_INVALID_ID.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwindow_get_owner", ExactSpelling = true)>]
extern uint32 Rwindow_get_owner(uint32 window)

/// Picture in picture: the window becomes a small floating window
/// that stays above the other windows, on every desktop (every space of
/// macOS, over the applications in full screen too), in a corner of the
/// work area of its monitor. It loses its title bar where the system
/// allows: the empty parts of its content move it, its edges resize it,
/// and its size keeps the proportions it was given. Leaving it gives back
/// the size, place, frame and state the window had.
///
/// Raven does not add a button to leave it: the content shows one, with
/// the built-in action "window.picture_in_picture" (it goes in and out).
/// Returns: R_FALSE when the window system cannot keep a window above the
/// others (Wayland): the window is left as it is.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwindow_set_picture_in_picture", ExactSpelling = true)>]
extern int Rwindow_set_picture_in_picture(uint32 window, int enabled)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwindow_is_picture_in_picture", ExactSpelling = true)>]
extern int Rwindow_is_picture_in_picture(uint32 window)

/// Size (logical units) and corner of the window in picture in
/// picture, for the next time it goes in (now, when it is in). 0, 0 (the
/// default): 320 wide, with the proportions the content has when it goes
/// in. The proportions of width / height are kept while the user resizes.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwindow_set_picture_in_picture_layout", ExactSpelling = true)>]
extern unit Rwindow_set_picture_in_picture_layout(uint32 window, int width, int height, PictureInPictureCorner corner)

/// Centers the window on the work area of its monitor (no task bar).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwindow_center", ExactSpelling = true)>]
extern unit Rwindow_center(uint32 window)

/// Shows (R_TRUE) or hides (R_FALSE) the inspector of the window: a
/// window beside it that lists its widgets as a tree, says what the
/// selected one is (type, name, classes, place and size in the window,
/// desired size, constraints, slot, visibility, state, style, action,
/// children) and what the last frame cost (layout, paint and render
/// times, widgets, instances, draw calls). The selected widget is
/// outlined in the window, with its type and size. "Pick" selects the
/// next widget clicked in the window (that click goes to the inspector
/// only). It follows the window as it changes; closing it hides it, and
/// it goes with the window. Nothing opens it but this function.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwindow_set_inspector", ExactSpelling = true)>]
extern unit Rwindow_set_inspector(uint32 window, int shown)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwindow_is_inspector_shown", ExactSpelling = true)>]
extern int Rwindow_is_inspector_shown(uint32 window)

/// Returns: The window of the inspector of a window (to place it), or R_INVALID_ID when it is hidden.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwindow_get_inspector", ExactSpelling = true)>]
extern uint32 Rwindow_get_inspector(uint32 window)

/// Returns: R_TRUE for a window created with R_WINDOW_SPLASH_SCREEN (IsSplashScreen in XML).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwindow_is_splash_screen", ExactSpelling = true)>]
extern int Rwindow_is_splash_screen(uint32 window)

/// Asks for a new frame even if no widget changed. Thread-safe.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwindow_request_redraw", ExactSpelling = true)>]
extern unit Rwindow_request_redraw(uint32 window)

/// R_TRUE redraws the window every frame (games, live viewports).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwindow_set_continuous_redraw", ExactSpelling = true)>]
extern unit Rwindow_set_continuous_redraw(uint32 window, int enabled)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwindow_set_close_callback", ExactSpelling = true)>]
extern unit Rwindow_set_close_callback(uint32 window, WindowCloseCallback callback, nativeint user_data)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwindow_set_resize_callback", ExactSpelling = true)>]
extern unit Rwindow_set_resize_callback(uint32 window, WindowResizeCallback callback, nativeint user_data)

/// Takes what is dropped on the window from other applications,
/// where no widget takes it (Rwidget_set_drop_callback). NULL removes it.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwindow_set_drop_callback", ExactSpelling = true)>]
extern unit Rwindow_set_drop_callback(uint32 window, DropCallback callback, nativeint user_data)

/// During R_DROP_ENTER / R_DROP_MOVE only: choose Raven's highlight
/// in target-local logical units (window-local for a window callback).
/// Clipped to the target; zero width or height hides it without refusing
/// the drop. Each callback starts with the default highlight again.
/// Dimensions must be finite and nonnegative; coordinates must be finite.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rdrop_set_highlight_rect", ExactSpelling = true)>]
extern unit Rdrop_set_highlight_rect(float32 x, float32 y, float32 width, float32 height)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwindow_set_user_handle", ExactSpelling = true)>]
extern unit Rwindow_set_user_handle(uint32 window, nativeint handle)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwindow_get_user_handle", ExactSpelling = true)>]
extern nativeint Rwindow_get_user_handle(uint32 window)

/// Fills `native` with the OS handles of the window.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwindow_get_native_handle", ExactSpelling = true)>]
extern int Rwindow_get_native_handle(uint32 window, nativeint native)

/// Reads back the last rendered frame as tightly packed RGBA8 pixels.
/// Blocks until the frame is rendered. Free the result with Rpixels_free.
/// The alpha is 255, except for a window that is seen through
/// (R_WINDOW_TRANSPARENT): its pixels are then premultiplied by their
/// alpha, as the window system receives them.
/// Returns: NULL when the backend cannot capture.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwindow_capture", ExactSpelling = true)>]
extern nativeint Rwindow_capture(uint32 window, nativeint width, nativeint height)

/// Widget that has the keyboard focus in the window, or R_INVALID_ID.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwindow_get_focused_widget", ExactSpelling = true)>]
extern uint32 Rwindow_get_focused_widget(uint32 window)

/// Deepest widget under the cursor, or R_INVALID_ID.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwindow_get_hovered_widget", ExactSpelling = true)>]
extern uint32 Rwindow_get_hovered_widget(uint32 window)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwindow_get_mouse_position", ExactSpelling = true)>]
extern unit Rwindow_get_mouse_position(uint32 window, nativeint x, nativeint y)

/// Inject input as if it came from the OS. Positions are in logical units.
/// Useful for automated tests, replays and when Raven is driven by a host
/// application.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwindow_inject_mouse_move", ExactSpelling = true)>]
extern unit Rwindow_inject_mouse_move(uint32 window, float32 x, float32 y)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwindow_inject_mouse_button", ExactSpelling = true)>]
extern unit Rwindow_inject_mouse_button(uint32 window, MouseButton button, int pressed)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwindow_inject_mouse_wheel", ExactSpelling = true)>]
extern unit Rwindow_inject_mouse_wheel(uint32 window, float32 wheel_x, float32 wheel_y)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwindow_inject_key", ExactSpelling = true)>]
extern unit Rwindow_inject_key(uint32 window, Key key, int pressed, uint32 modifiers)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwindow_inject_text", ExactSpelling = true)>]
extern unit Rwindow_inject_text(uint32 window, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string text)

/// The text an input method is composing (preedit: Chinese,
/// Japanese, Korean, dead keys), as the platforms send it. The focused
/// TextInput, SpinBox or TextEditor shows it at its caret, underlined, in
/// place of its selection, but it is not in its text and no changed
/// callback runs. [selection_start, selection_end) are bytes of `text`:
/// the part the input method works on (underlined thicker), or the caret
/// when they are equal; -1 is the end of `text`. NULL or "" ends the
/// composition without typing anything (cancel). The committed text comes
/// through Rwindow_inject_text, which ends the composition too, and so
/// does a change of focus. Ignored when the focus takes no text.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwindow_inject_composition", ExactSpelling = true)>]
extern unit Rwindow_inject_composition(uint32 window, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string text, int selection_start, int selection_end)

/// A drag from another application moves over the window
/// (`inside` R_TRUE) or leaves it.
/// Returns: R_TRUE when a drop at this position would be accepted.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwindow_inject_drag", ExactSpelling = true)>]
extern int Rwindow_inject_drag(uint32 window, float32 x, float32 y, int inside)

/// Drops files and / or text at a position. Returns R_TRUE when a target took them.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwindow_inject_drop", ExactSpelling = true)>]
extern int Rwindow_inject_drop(uint32 window, float32 x, float32 y, nativeint paths, int path_count, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string text)

/// The end of the drag out of the window that the window system
/// holds (Rdrag_begin_external), as it reports it: `operation` is what the
/// target did (an RDragOperation). Returns R_FALSE when no such drag is in
/// progress.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwindow_inject_drag_end", ExactSpelling = true)>]
extern int Rwindow_inject_drag_end(uint32 window, DragOperation operation)

/// Back, as the system sends it (Rwindow_set_back_callback). Returns R_TRUE when something took it.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwindow_inject_back", ExactSpelling = true)>]
extern int Rwindow_inject_back(uint32 window)

/// R_TRUE while the key is held down in the window (cleared when the window loses the keyboard).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwindow_is_key_down", ExactSpelling = true)>]
extern int Rwindow_is_key_down(uint32 window, Key key)

/// R_TRUE while the mouse button is held down over (or captured by) the window.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwindow_is_mouse_button_down", ExactSpelling = true)>]
extern int Rwindow_is_mouse_button_down(uint32 window, MouseButton button)

/// Modifiers (RModifier) of the last input event.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwindow_get_modifiers", ExactSpelling = true)>]
extern uint32 Rwindow_get_modifiers(uint32 window)

/// R_TRUE while the pointer is over the client area.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwindow_is_mouse_inside", ExactSpelling = true)>]
extern int Rwindow_is_mouse_inside(uint32 window)

/// R_TRUE when the keyboard focus is in a text input, spin box or text editor.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwindow_wants_text_input", ExactSpelling = true)>]
extern int Rwindow_wants_text_input(uint32 window)

/// The kind of the focused text input; R_FALSE when there is none.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwindow_get_text_input_info", ExactSpelling = true)>]
extern int Rwindow_get_text_input_info(uint32 window, nativeint info)

/// Its text (UTF-8), valid until it changes; NULL when there is none.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwindow_get_text_input_text", ExactSpelling = true)>]
extern nativeint Rwindow_get_text_input_text(uint32 window)

/// Its selection: start == end is the caret. R_FALSE when there is none.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwindow_get_text_input_selection", ExactSpelling = true)>]
extern int Rwindow_get_text_input_selection(uint32 window, nativeint start, nativeint ``end``)

/// Selects bytes [start, end) of it (end before start puts the caret at end).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwindow_set_text_input_selection", ExactSpelling = true)>]
extern int Rwindow_set_text_input_selection(uint32 window, int start, int ``end``)

/// Replaces bytes [start, end) of it with `text` and puts the caret
/// after it, as typing would (the changed callback runs; MaxLength
/// applies). R_FALSE when there is none or it is read-only.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwindow_replace_text_input", ExactSpelling = true)>]
extern int Rwindow_replace_text_input(uint32 window, int start, int ``end``, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string text)

/// The composition of the input method in progress (UTF-8, valid
/// until it changes) and its selection in bytes; NULL when there is none.
/// Any output pointer may be NULL.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwindow_get_text_composition", ExactSpelling = true)>]
extern nativeint Rwindow_get_text_composition(uint32 window, nativeint selection_start, nativeint selection_end)

/// R_TRUE while a menu, list or dialog is open over the window.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwindow_has_popup", ExactSpelling = true)>]
extern int Rwindow_has_popup(uint32 window)

/// Last painted caret in window pixels (x, y, width, height), including scrolling and scale.
/// Call after Rdraw_frame. Independent of the blink phase. Returns R_FALSE and zeros the
/// outputs when there is no visible editable caret, the window is inactive, or focus changed
/// since painting. Any output pointer may be NULL. While an input method
/// composes, it is the caret inside the composition: where its candidate
/// window goes.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwindow_get_text_input_rect", ExactSpelling = true)>]
extern int Rwindow_get_text_input_rect(uint32 window, nativeint x, nativeint y, nativeint width, nativeint height)

/// Returns: Number of open in-window popups (menus, combo lists, pickers), bottom to top.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwindow_get_popup_count", ExactSpelling = true)>]
extern int Rwindow_get_popup_count(uint32 window)

/// Returns: Root widget of popup `index`, whose rect is in window coordinates; R_INVALID_ID out of range.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwindow_get_popup", ExactSpelling = true)>]
extern uint32 Rwindow_get_popup(uint32 window, int index)

/// R_FALSE: Tab no longer moves the keyboard focus (the application uses it as a shortcut). Default R_TRUE.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwindow_set_tab_navigation", ExactSpelling = true)>]
extern unit Rwindow_set_tab_navigation(uint32 window, int enabled)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwindow_set_event_hook", ExactSpelling = true)>]
extern unit Rwindow_set_event_hook(uint32 window, WindowEventHook hook, nativeint user_data)

/// Starts dragging `data` from `source` (call it while a mouse button
/// is held, typically from a mouse-move event once the pointer has moved
/// a few units). Until the button is released, the widgets with a drop
/// callback (Rwidget_set_drop_callback) under the pointer receive
/// R_DROP_ENTER / MOVE / LEAVE and, on release, R_DROP_DROPPED, with
/// `drag_type` set and `text` = `data`. Returning R_FALSE from the callback
/// refuses the drop there. Escape cancels. `label` follows the pointer.
/// Returns: R_FALSE when the widget is not in a window.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rdrag_begin", ExactSpelling = true)>]
extern int Rdrag_begin(uint32 source, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string ``type``, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string data, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string label)

/// R_TRUE while a drag started by Rdrag_begin is in progress in the window.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rdrag_is_active", ExactSpelling = true)>]
extern int Rdrag_is_active(uint32 window)

/// Type of the drag in progress, or NULL.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rdrag_get_type", ExactSpelling = true)>]
extern nativeint Rdrag_get_type(uint32 window)

/// Data of the drag in progress, or NULL.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rdrag_get_data", ExactSpelling = true)>]
extern nativeint Rdrag_get_data(uint32 window)

/// Ends the drag in progress without dropping (the target receives R_DROP_LEAVE).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rdrag_cancel", ExactSpelling = true)>]
extern unit Rdrag_cancel(uint32 window)

/// Lets the user drag data out of the window, to another
/// application: a picture into a document, files into the file manager,
/// text into an editor. `items` is one content in several formats
/// (RDataItem, copied): the target takes the one it prefers.
/// `operations` is a bitmask of RDragOperation the target may do (0:
/// R_DRAG_OPERATION_COPY).
///
/// Call it as Rdrag_begin, while the mouse button is held (from a mouse
/// move once the pointer has moved a few units). The window system then
/// takes the drag at the next move of the pointer: it shows the picture
/// that follows the pointer (Rdrag_set_image) and the cursor that tells
/// what a drop there does; the button released, `callback` (may be NULL)
/// is told what the target did.
///
/// Called while a drag inside the application (Rdrag_begin) is in progress
/// in the window of `source`, it gives that drag the data for outside:
/// the drag stays inside the window, to its drop targets, and becomes a
/// drag of the window system only when the pointer leaves the window.
/// Brought back over a window of the application, it still comes to the
/// drop targets with the type and data given to Rdrag_begin.
///
/// Implemented on macOS and Windows; elsewhere it returns R_FALSE
/// (Rdrag_external_supported).
/// Returns: R_FALSE when the widget is not in a window or the window
/// system cannot drag out of its windows.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rdrag_begin_external", ExactSpelling = true)>]
extern int Rdrag_begin_external(uint32 source, nativeint items, int count, uint32 operations, DragFinishedCallback callback, nativeint user_data)

/// The picture that follows the pointer during the drag given by
/// Rdrag_begin_external (RGBA8 pixels, straight alpha, tightly packed,
/// copied), held by the pointer at its center. Call it right after
/// Rdrag_begin_external. Without it the system chooses: the picture
/// dragged, the icons of the files, or a generic one.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rdrag_set_image", ExactSpelling = true)>]
extern unit Rdrag_set_image(nativeint rgba, int width, int height)

/// R_TRUE when the window system lets Raven drag data out of its windows (Rdrag_begin_external).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rdrag_external_supported", ExactSpelling = true)>]
extern int Rdrag_external_supported()

/// R_TRUE from Rdrag_begin_external until its callback was called.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rdrag_external_is_active", ExactSpelling = true)>]
extern int Rdrag_external_is_active()

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwindow_register_shortcut", ExactSpelling = true)>]
extern unit Rwindow_register_shortcut(uint32 window, Key key, uint32 modifiers, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string action)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwindow_unregister_shortcut", ExactSpelling = true)>]
extern unit Rwindow_unregister_shortcut(uint32 window, Key key, uint32 modifiers)

/// The name of the application, as a reverse domain name
/// ("com.example.notes"): the folder of its remembered state. May be
/// called before Rinit. Without it, RInitDesc::app_name is used, else
/// "raven". Characters other than letters, digits, '.', '-' and '_'
/// become '_'.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rapp_set_id", ExactSpelling = true)>]
extern unit Rapp_set_id([<MarshalAs(UnmanagedType.LPUTF8Str)>] string id)

/// Returns: The id given to Rapp_set_id, else RInitDesc::app_name, else "raven".
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rapp_get_id", ExactSpelling = true)>]
extern nativeint Rapp_get_id()

/// Remembers the window under `key` (several windows take
/// different keys): what was saved under that key is put back now, the
/// size and place at once and the state of the widgets at the next
/// layout, then the window is saved as it changes. NULL stops remembering
/// it (what was saved stays). To see no jump from the default size,
/// create the window with R_WINDOW_HIDDEN, call this, then Rwindow_show
/// (XML does that for Remember="key").
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwindow_set_remember", ExactSpelling = true)>]
extern unit Rwindow_set_remember(uint32 window, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string key)

/// Returns: The key given to Rwindow_set_remember, or NULL.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwindow_get_remember", ExactSpelling = true)>]
extern nativeint Rwindow_get_remember(uint32 window)

/// Saves the window and its widgets now and writes the file.
/// Returns: R_FALSE when the window is not remembered or the file cannot be written.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwindow_save_state", ExactSpelling = true)>]
extern int Rwindow_save_state(uint32 window)

/// Puts back what was saved for the window now (its widgets
/// included): after the application has built content that was not there
/// at Rwindow_set_remember. Returns: R_FALSE when nothing was saved for it.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwindow_restore_state", ExactSpelling = true)>]
extern int Rwindow_restore_state(uint32 window)

/// Whether a widget, and what it contains, is remembered with its window. Default: R_REMEMBER_DEFAULT.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwidget_set_remember", ExactSpelling = true)>]
extern unit Rwidget_set_remember(uint32 widget, Remember mode)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwidget_get_remember", ExactSpelling = true)>]
extern Remember Rwidget_get_remember(uint32 widget)

/// Keeps a value of the application in the same file (the last
/// file opened, a choice of the user): it is there at the next launch.
/// NULL removes it. Written with the rest (Rstate_save to write now).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rstate_set_string", ExactSpelling = true)>]
extern unit Rstate_set_string([<MarshalAs(UnmanagedType.LPUTF8Str)>] string key, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string value)

/// Returns: The value kept under `key`, or `fallback`. Valid until that value changes.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rstate_get_string", ExactSpelling = true)>]
extern nativeint Rstate_get_string([<MarshalAs(UnmanagedType.LPUTF8Str)>] string key, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string fallback)

/// Forgets everything remembered (windows, widgets and values); the
/// file is emptied at the next save. A window still remembered is saved
/// again when it changes or closes: Rwindow_set_remember(window, NULL)
/// first for a next launch that starts from the defaults.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rstate_clear", ExactSpelling = true)>]
extern unit Rstate_clear()

/// Writes what changed now. Returns: R_FALSE when the file cannot be written.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rstate_save", ExactSpelling = true)>]
extern int Rstate_save()

/// The file of the remembered state. NULL (the default): state.ini
/// in a folder named after Rapp_get_id in RAVEN_STATE_DIR when that
/// variable is set, else in
///   Windows   %APPDATA%
///   macOS     ~/Library/Application Support (iOS: in the sandbox of the application)
///   Linux     $XDG_STATE_HOME, else ~/.local/state
///   Android   the internal storage of the application
///   browsers  /persistent when the application mounted it (Rweb_mount_persistent): kept in IndexedDB
/// A run driven by the environment (RAVEN_HEADLESS, RAVEN_SCRIPT...) has no
/// file unless RAVEN_STATE_DIR is set or a path given here: it remembers in
/// memory only, and Rstate_get_path gives "".
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rstate_set_path", ExactSpelling = true)>]
extern unit Rstate_set_path([<MarshalAs(UnmanagedType.LPUTF8Str)>] string path)

/// Returns: The file of the remembered state (it may not exist yet).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rstate_get_path", ExactSpelling = true)>]
extern nativeint Rstate_get_path()

/// Seconds a change has to settle before it is written. Default: 1.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rstate_set_save_delay", ExactSpelling = true)>]
extern unit Rstate_set_save_delay(float seconds)

/// The settings every window follows, unless it has its own.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtouch_get_settings", ExactSpelling = true)>]
extern unit Rtouch_get_settings(nativeint settings)

/// Changes them; NULL puts back the defaults.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtouch_set_settings", ExactSpelling = true)>]
extern unit Rtouch_set_settings(nativeint settings)

/// The defaults, to start from.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtouch_get_default_settings", ExactSpelling = true)>]
extern unit Rtouch_get_default_settings(nativeint settings)

/// Settings of one window; NULL: it follows Rtouch_set_settings again.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwindow_set_touch_settings", ExactSpelling = true)>]
extern unit Rwindow_set_touch_settings(uint32 window, nativeint settings)

/// The settings the window follows (its own, or those of the application).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwindow_get_touch_settings", ExactSpelling = true)>]
extern unit Rwindow_get_touch_settings(uint32 window, nativeint settings)

/// What a finger does on the widget and what it contains (default R_TOUCH_MODE_AUTO: as its parent says).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwidget_set_touch_mode", ExactSpelling = true)>]
extern unit Rwidget_set_touch_mode(uint32 widget, TouchMode mode)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwidget_get_touch_mode", ExactSpelling = true)>]
extern TouchMode Rwidget_get_touch_mode(uint32 widget)

/// R_FALSE: two fingers (on the screen or a trackpad) neither zoom nor pan the widget (default R_TRUE).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwidget_set_touch_gestures", ExactSpelling = true)>]
extern unit Rwidget_set_touch_gestures(uint32 widget, int enabled)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwidget_get_touch_gestures", ExactSpelling = true)>]
extern int Rwidget_get_touch_gestures(uint32 widget)

/// R_FALSE: the pen is not a mouse on the widget and what it contains; only its pen callback sees it (default R_TRUE).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwidget_set_pen_mouse", ExactSpelling = true)>]
extern unit Rwidget_set_pen_mouse(uint32 widget, int enabled)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwidget_get_pen_mouse", ExactSpelling = true)>]
extern int Rwidget_get_pen_mouse(uint32 widget)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwidget_set_touch_callback", ExactSpelling = true)>]
extern unit Rwidget_set_touch_callback(uint32 widget, TouchCallback callback, nativeint user_data)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwidget_set_pen_callback", ExactSpelling = true)>]
extern unit Rwidget_set_pen_callback(uint32 widget, PenCallback callback, nativeint user_data)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwidget_set_gesture_callback", ExactSpelling = true)>]
extern unit Rwidget_set_gesture_callback(uint32 widget, GestureCallback callback, nativeint user_data)

/// Fingers on the window now.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwindow_get_touch_count", ExactSpelling = true)>]
extern int Rwindow_get_touch_count(uint32 window)

/// R_TRUE while a pen is near the screen over the window.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwindow_is_pen_in_range", ExactSpelling = true)>]
extern int Rwindow_is_pen_in_range(uint32 window)

/// R_TRUE when the pointer last used in the window was a finger (the interface may then be made larger).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwindow_is_touch_active", ExactSpelling = true)>]
extern int Rwindow_is_touch_active(uint32 window)

/// A finger: R_TOUCH_DOWN, then R_TOUCH_MOVE..., then R_TOUCH_UP, with the same `id`.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwindow_inject_touch", ExactSpelling = true)>]
extern unit Rwindow_inject_touch(uint32 window, int id, TouchPhase phase, float32 x, float32 y)

/// A pen: `pressure` 0..1 as the pen would give it, `buttons` a bitmask of RPenButton.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwindow_inject_pen", ExactSpelling = true)>]
extern unit Rwindow_inject_pen(uint32 window, PenPhase phase, float32 x, float32 y, float32 pressure, float32 tilt_x, float32 tilt_y, uint32 buttons, int eraser)

/// A gesture of a trackpad, as the system recognizes it: R_GESTURE_BEGIN,
/// R_GESTURE_UPDATE..., then R_GESTURE_END. (x, y) is the pointer, `scale_delta`
/// and `rotation_delta` (degrees, clockwise) what changed since the previous
/// event, `pan_x`, `pan_y` how far the fingers moved since then.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwindow_inject_trackpad_gesture", ExactSpelling = true)>]
extern unit Rwindow_inject_trackpad_gesture(uint32 window, GestureKind kind, GesturePhase phase, float32 x, float32 y, float32 scale_delta, float32 rotation_delta, float32 pan_x, float32 pan_y, int fingers)

/// Two fingers scrolling on a trackpad: (dx, dy) is how far they moved
/// (logical units), the content following them. Sent as a precise wheel
/// (REvent::wheel_precise) at the pointer.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwindow_inject_trackpad_scroll", ExactSpelling = true)>]
extern unit Rwindow_inject_trackpad_scroll(uint32 window, float32 dx, float32 dy)

/// The fingers that scrolled left the trackpad, on a system that
/// leaves the inertia to the application (Wayland): flicked content keeps
/// going (Touch.Inertia).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwindow_inject_trackpad_scroll_end", ExactSpelling = true)>]
extern unit Rwindow_inject_trackpad_scroll_end(uint32 window)

/// Advances the inertia of flicked content by `seconds` at once,
/// and fires a long press that is due, without waiting (tests).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwindow_advance_touch", ExactSpelling = true)>]
extern unit Rwindow_advance_touch(uint32 window, float seconds)

/// Changes the look of the application. The theme file in use, if
/// it names no look of its own, is laid again over the new one; colors
/// and metrics changed with Rtheme_set_... are lost; what was given to
/// widgets (Rwidget_set_color...) is kept.
///
///   Rlook_set(R_LOOK_NATIVE_LIGHT);   the look of the platform, light
///
/// Theme files that name no look (no Look attribute) follow it too, so a
/// part of a window given one (Theme="paper.xml") changes with it.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rlook_set", ExactSpelling = true)>]
extern unit Rlook_set(Look look)

/// The look given to Rlook_set (R_LOOK_RAVEN_DARK at start).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rlook_get", ExactSpelling = true)>]
extern Look Rlook_get()

/// @deprecated Rlook_set: a built-in theme is a look of Raven.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtheme_apply", ExactSpelling = true)>]
extern unit Rtheme_apply(Theme theme)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtheme_set_color", ExactSpelling = true)>]
extern unit Rtheme_set_color(ColorRole role, float32 r, float32 g, float32 b, float32 a)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtheme_get_color", ExactSpelling = true)>]
extern unit Rtheme_get_color(ColorRole role, nativeint r, nativeint g, nativeint b, nativeint a)

/// Changes a size of the theme in use. It lasts until the look or
/// the theme is chosen again (Rlook_set, Rtheme_use), but not through a
/// switch between light and dark made by Rtheme_follow_system.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtheme_set_metric", ExactSpelling = true)>]
extern unit Rtheme_set_metric(Metric metric, float32 value)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtheme_get_metric", ExactSpelling = true)>]
extern float32 Rtheme_get_metric(Metric metric)

/// Material of every widget that was not given one with
/// Rwidget_set_material. Rtheme_apply sets it: solid for the flat
/// themes, frosted glass for the glass themes.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtheme_set_material", ExactSpelling = true)>]
extern unit Rtheme_set_material(Material material)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtheme_get_material", ExactSpelling = true)>]
extern Material Rtheme_get_material()

/// Font used by widgets that have no font of their own.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtheme_set_font", ExactSpelling = true)>]
extern unit Rtheme_set_font(uint32 font)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtheme_get_font", ExactSpelling = true)>]
extern uint32 Rtheme_get_font()

/// Sets the accent color and everything that follows from it: its
/// hovered and pressed shades, the focus outline, the selection, the links.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtheme_set_accent", ExactSpelling = true)>]
extern unit Rtheme_set_accent(float32 r, float32 g, float32 b)

/// Tells whether the theme is a dark one. It decides the tint of
/// the glass, the colors of the code and which wallpaper the glass themes
/// use. Rtheme_apply and the theme files set it.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtheme_set_dark", ExactSpelling = true)>]
extern unit Rtheme_set_dark(int dark)

/// R_TRUE when the system is in dark mode, R_FALSE in light mode, -1 when the platform does not tell (desktop today).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtheme_get_system_dark", ExactSpelling = true)>]
extern int Rtheme_get_system_dark()

/// Follows the dark or light mode of the system with the Raven look
/// (R_LOOK_RAVEN_DARK / R_LOOK_RAVEN_LIGHT), now and when it changes.
/// Off by default. Does nothing where the platform does not tell (desktop today).
///
/// A switch is Rlook_set, except that the sizes given with
/// Rtheme_set_metric stay. Colors and styles set with Rtheme_set_... are
/// those of one mode and are lost; to keep colors, sizes and styles of
/// the application through the switch, put them in a theme that names no
/// look (Rtheme_load_from_memory, then Rtheme_use): it is laid over the
/// new look.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtheme_follow_system", ExactSpelling = true)>]
extern unit Rtheme_follow_system(int enabled)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtheme_is_dark", ExactSpelling = true)>]
extern int Rtheme_is_dark()

/// Image drawn behind the content of the windows that have no
/// background of their own, or R_INVALID_ID for none (the window color).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtheme_set_wallpaper", ExactSpelling = true)>]
extern unit Rtheme_set_wallpaper(uint32 texture)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtheme_get_wallpaper", ExactSpelling = true)>]
extern uint32 Rtheme_get_wallpaper()

/// Gives a color to the widgets of a type and / or of a class,
/// instead of the color of the theme.
/// widget      Tag of a type of widget ("Button"), or NULL for every type.
/// style_class A class (Rwidget_set_class, Class="..."), or NULL
///                    for the widgets of the type whatever their classes.
///
/// When several styles give the same value to a widget, the one with a
/// type and a class wins over the one with a class, which wins over the
/// one with a type; between equals, the last one set wins.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtheme_set_style_color", ExactSpelling = true)>]
extern unit Rtheme_set_style_color([<MarshalAs(UnmanagedType.LPUTF8Str)>] string widget, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string style_class, ColorRole role, float32 r, float32 g, float32 b, float32 a)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtheme_set_style_metric", ExactSpelling = true)>]
extern unit Rtheme_set_style_metric([<MarshalAs(UnmanagedType.LPUTF8Str)>] string widget, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string style_class, Metric metric, float32 value)

/// R_MATERIAL_DEFAULT removes the material of the style.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtheme_set_style_material", ExactSpelling = true)>]
extern unit Rtheme_set_style_material([<MarshalAs(UnmanagedType.LPUTF8Str)>] string widget, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string style_class, Material material)

/// Removes every style of the theme. Rtheme_apply and Rtheme_use do it too.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtheme_clear_styles", ExactSpelling = true)>]
extern unit Rtheme_clear_styles()

/// Reads a theme file and keeps the theme under its name (the Name
/// attribute, else the name of the file). It does not change the theme in
/// use unless a theme of that name is the one in use.
///
/// The file is watched like the interface files (Rxml_set_live_reload):
/// saving it updates every widget that uses the theme.
/// Returns: The name of the theme, valid until Rshutdown, or NULL after
/// reporting an error.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtheme_load", ExactSpelling = true)>]
extern nativeint Rtheme_load([<MarshalAs(UnmanagedType.LPUTF8Str)>] string path)

/// Same, from a text. `size` may be 0 for a null-terminated text.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtheme_load_from_memory", ExactSpelling = true)>]
extern nativeint Rtheme_load_from_memory(nativeint xml, unativeint size)

/// Makes a named theme the theme of the application: a theme
/// given by Rtheme_load (laid over the look in use when it names no
/// look), or the name of a look ("WindowsLight", "RavenDark"; the old
/// "Dark", "Light", "GlassDark"... too), which is then Rlook_set.
/// Values changed with Rtheme_set_... are lost.
/// Returns: R_FALSE, after reporting an error, when no theme has that name.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtheme_use", ExactSpelling = true)>]
extern int Rtheme_use([<MarshalAs(UnmanagedType.LPUTF8Str)>] string name)

/// Name of the theme in use ("Dark" at start).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtheme_get_name", ExactSpelling = true)>]
extern nativeint Rtheme_get_name()

/// Number of named themes, the four built-in ones included.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtheme_get_count", ExactSpelling = true)>]
extern int Rtheme_get_count()

/// Name of the index-th one, or NULL.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtheme_get_name_at", ExactSpelling = true)>]
extern nativeint Rtheme_get_name_at(int index)

/// Writes the theme in use, with every change made since it was
/// applied, as a theme file.
/// name Name given to the theme in the file; NULL keeps the current one.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtheme_save", ExactSpelling = true)>]
extern int Rtheme_save([<MarshalAs(UnmanagedType.LPUTF8Str)>] string path, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string name)

/// Creates a font from the content of a .ttf / .otf file.
/// The buffer is copied. Glyphs are rasterized on demand, at the exact
/// pixel size needed by each window scale, into a shared atlas.
/// Returns: R_INVALID_ID on failure.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rfont_create", ExactSpelling = true)>]
extern uint32 Rfont_create(nativeint data, unativeint data_size)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rfont_create_from_file", ExactSpelling = true)>]
extern uint32 Rfont_create_from_file([<MarshalAs(UnmanagedType.LPUTF8Str)>] string path)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rfont_destroy", ExactSpelling = true)>]
extern unit Rfont_destroy(uint32 font)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rfont_is_valid", ExactSpelling = true)>]
extern int Rfont_is_valid(uint32 font)

/// Returns: The font embedded in the library (Roboto, Latin and Latin Extended-A).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rfont_get_default", ExactSpelling = true)>]
extern uint32 Rfont_get_default()

/// Returns: The fixed-width font embedded in the library (Roboto Mono, same
/// characters), used by default by the text editors. In XML: Font="monospace".
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rfont_get_monospace", ExactSpelling = true)>]
extern uint32 Rfont_get_monospace()

/// Font used for the characters missing from `font` (symbols, icons,
/// other scripts). Fallbacks can be chained.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rfont_set_fallback", ExactSpelling = true)>]
extern unit Rfont_set_fallback(uint32 font, uint32 fallback)

/// Gives a font the font to use for one of its styles: the bold
/// file of the same family, its italic file. Formatted text (Markdown
/// labels, the Markdown of the text editor) uses them.
///
/// A font that was given none still has the three styles: Raven draws
/// its glyphs thicker for bold and slanted for italic, keeping their
/// advances, so that text does not move when its style changes.
/// variant R_INVALID_ID goes back to the style Raven derives.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rfont_set_variant", ExactSpelling = true)>]
extern unit Rfont_set_variant(uint32 font, FontStyle style, uint32 variant)

/// Returns: The font drawn for a style of `font`: the one given with
/// Rfont_set_variant, else the one Raven derives from it (made on first
/// use; it lives as long as `font` and cannot be deleted by itself).
/// Usable wherever a font is: Rlabel_set_font, Rdraw_text...
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rfont_get_variant", ExactSpelling = true)>]
extern uint32 Rfont_get_variant(uint32 font, FontStyle style)

/// Measures a UTF-8 string, in logical units, at scale 1.
/// font R_INVALID_ID uses the theme font.
/// size Font size; 0 uses R_METRIC_FONT_SIZE.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rfont_measure_text", ExactSpelling = true)>]
extern unit Rfont_measure_text(uint32 font, float32 size, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string text, nativeint width, nativeint height)

/// Creates a texture from the content of an image file (PNG, JPEG,
/// BMP, TGA, GIF, PSD, SVG). Decoding happens on the calling thread. An
/// animated GIF or APNG keeps its frames: an Image showing it plays them.
/// Returns: R_INVALID_ID on failure.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtexture_create", ExactSpelling = true)>]
extern uint32 Rtexture_create(nativeint data, unativeint data_size)

/// Same as Rtexture_create, decoded on a worker thread. The handle
/// is usable at once; widgets showing it draw nothing until it is ready.
/// The buffer is copied.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtexture_create_async", ExactSpelling = true)>]
extern uint32 Rtexture_create_async(nativeint data, unativeint data_size)

/// Draws an SVG image (an icon) into a texture, at `scale` pixels per
/// unit of the SVG. The widgets show it at the size the SVG gives, whatever
/// the scale (Rtexture_get_density).
///
/// 0 or less: at the size it is shown. It is first drawn at a scale of 2;
/// once painted, it is drawn again (on a worker thread) with as many pixels
/// as the screen shows it with: the scale of the monitor of the window, an
/// Image that stretches it, a zoom. It follows when the window moves to a
/// screen of another density or the image grows, and comes down when it is
/// shown much smaller (sides of at most 4096 pixels). Its width and height
/// in pixels (Rtexture_get_size) change then; its size in logical units
/// does not. Rtexture_create, Rtexture_create_from_file and the asynchronous
/// ones read SVG files this way. Paths, fills, strokes and gradients are
/// drawn; text, filters and masks are not.
///
/// currentColor: an SVG painted only in currentColor (fill="currentColor",
/// stroke="currentColor") is drawn in white, keeping its shape and its
/// opacity, and the widgets that show it (Image, the icons of menu items,
/// tabs, tree items, dock panels, tiles, nodes) tint it with the color of
/// their text at draw time: it follows the theme, hover, pressed and
/// disabled without being drawn again. Rdraw_image draws it in its tint
/// color. In an SVG that also uses other colors, currentColor is black.
/// See Rtexture_uses_current_color.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtexture_create_from_svg", ExactSpelling = true)>]
extern uint32 Rtexture_create_from_svg(nativeint svg, unativeint svg_size, float32 scale)

/// R_TRUE when the texture is an SVG painted only in currentColor:
/// white where it is painted, tinted with the color of the text by the
/// widgets that show it (see Rtexture_create_from_svg).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtexture_uses_current_color", ExactSpelling = true)>]
extern int Rtexture_uses_current_color(uint32 texture)

/// Pixels of the texture per logical unit: the scale of an SVG, 1 otherwise.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtexture_get_density", ExactSpelling = true)>]
extern float32 Rtexture_get_density(uint32 texture)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtexture_create_from_file", ExactSpelling = true)>]
extern uint32 Rtexture_create_from_file([<MarshalAs(UnmanagedType.LPUTF8Str)>] string path)

/// Reads and decodes the file on a worker thread.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtexture_create_from_file_async", ExactSpelling = true)>]
extern uint32 Rtexture_create_from_file_async([<MarshalAs(UnmanagedType.LPUTF8Str)>] string path)

/// Downloads an http:// or https:// image and decodes it on a worker
/// thread, as an Image whose Source is a URL does. The handle is usable at
/// once: widgets showing it draw nothing until it is ready (Rtexture_is_ready;
/// a texture that could not be downloaded is ready with a size of 0, and the
/// failure is reported as a warning). Desktops download with WinHTTP or
/// `curl`; iOS and Android through their platform. Android needs the INTERNET
/// permission in the manifest; iOS refuses http:// unless Info.plist allows
/// it (App Transport Security). Up to 32 MiB.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtexture_create_from_url_async", ExactSpelling = true)>]
extern uint32 Rtexture_create_from_url_async([<MarshalAs(UnmanagedType.LPUTF8Str)>] string url)

/// Creates a texture from tightly packed RGBA8 pixels (straight alpha). Its filter is R_FILTER_LINEAR.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtexture_create_from_pixels", ExactSpelling = true)>]
extern uint32 Rtexture_create_from_pixels(nativeint rgba, int width, int height)

/// Replaces the pixels of a texture. The size may change. Use it to
/// show frames produced on the CPU or read back from another renderer.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtexture_update", ExactSpelling = true)>]
extern unit Rtexture_update(uint32 texture, nativeint rgba, int width, int height)

/// Decodes an image file held in memory (PNG, JPEG, BMP, TGA) into
/// tightly packed RGBA8 pixels, without making a texture: for pictures
/// that arrive one after the other and go to Rtexture_update. Thread-safe,
/// so that the decoding can be done away from the UI thread.
/// Returns: The pixels, to release with Rpixels_free; NULL when the data
/// is not an image Raven can read.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rimage_decode", ExactSpelling = true)>]
extern nativeint Rimage_decode(nativeint data, unativeint data_size, nativeint width, nativeint height)

/// Reads what an image file in memory holds without keeping its
/// pixels: its size, its frames (1 for a still image, more for an animated
/// GIF or APNG) and how many times it plays (0: forever). Thread-safe.
/// Each pointer may be NULL.
/// Returns: R_FALSE when the data is not an image Raven can read.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rimage_decode_info", ExactSpelling = true)>]
extern int Rimage_decode_info(nativeint data, unativeint data_size, nativeint width, nativeint height, nativeint frame_count, nativeint loop_count)

/// Decodes one frame of an animated GIF or APNG into tightly packed
/// RGBA8 pixels, composed as it is shown (the frames before it drawn and
/// disposed of). Frame 0 of a still image is the image. Thread-safe.
/// delay Receives the seconds the frame is shown (0 for a still image); may be NULL.
/// Returns: The pixels, to release with Rpixels_free; NULL when the frame does not exist.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rimage_decode_frame", ExactSpelling = true)>]
extern nativeint Rimage_decode_frame(nativeint data, unativeint data_size, int frame, nativeint width, nativeint height, nativeint delay)

/// Releases pixels returned by Raven (Rimage_decode, Rwindow_capture). Thread-safe.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rpixels_free", ExactSpelling = true)>]
extern unit Rpixels_free(nativeint pixels)

/// Encodes tightly packed RGBA8 pixels (what Rwindow_capture
/// returns) as a PNG file in memory. Thread-safe.
/// size Receives the number of bytes.
/// Returns: The bytes of the file, to release with Rpixels_free; NULL when
/// there are no pixels.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rimage_encode_png", ExactSpelling = true)>]
extern nativeint Rimage_encode_png(nativeint rgba, int width, int height, nativeint size)

/// Writes tightly packed RGBA8 pixels to a PNG file: a screenshot
/// of Rwindow_capture, a picture made by the application. Thread-safe.
/// Returns: R_FALSE when the file cannot be written.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rimage_save_png", ExactSpelling = true)>]
extern int Rimage_save_png([<MarshalAs(UnmanagedType.LPUTF8Str)>] string path, nativeint rgba, int width, int height)

/// Returns: R_TRUE once an asynchronous texture is decoded (or failed).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtexture_is_ready", ExactSpelling = true)>]
extern int Rtexture_is_ready(uint32 texture)

/// Blocks until an asynchronous texture is ready.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtexture_wait", ExactSpelling = true)>]
extern unit Rtexture_wait(uint32 texture)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtexture_destroy", ExactSpelling = true)>]
extern unit Rtexture_destroy(uint32 texture)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtexture_is_valid", ExactSpelling = true)>]
extern int Rtexture_is_valid(uint32 texture)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtexture_get_size", ExactSpelling = true)>]
extern unit Rtexture_get_size(uint32 texture, nativeint width, nativeint height)

/// How the texture is smoothed when it is scaled. The textures made
/// from image files start with R_FILTER_MIPMAP, the others with
/// R_FILTER_LINEAR.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtexture_set_filter", ExactSpelling = true)>]
extern unit Rtexture_set_filter(uint32 texture, FilterType filter)

/// An icon shipped with Raven, by its name: "search", "settings",
/// "close"... (Ricon_get_name lists them; "raven:search" works too, as in
/// XML: Source="raven:search"). The icons are the ones of Lucide (ISC
/// License), 24 x 24 logical units, drawn with lines in currentColor: the
/// widgets that show them tint them with the color of their text, so they
/// follow the theme and the states (Rtexture_create_from_svg). Drawn at
/// the density they are shown with, sharp on every screen.
/// Returns: A texture owned by Raven, made on first use and then shared
/// (do not destroy it; if it was, the next call makes it again);
/// R_INVALID_ID, with an error, when there is no icon of that name.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Ricon_get", ExactSpelling = true)>]
extern uint32 Ricon_get([<MarshalAs(UnmanagedType.LPUTF8Str)>] string name)

/// Returns: The number of icons shipped with Raven.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Ricon_get_count", ExactSpelling = true)>]
extern int Ricon_get_count()

/// Returns: The name of an icon, from 0 to Ricon_get_count() - 1, in alphabetical order; NULL out of range.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Ricon_get_name", ExactSpelling = true)>]
extern nativeint Ricon_get_name(int index)

/// Creates a widget. It is not shown until it is added to a parent
/// that belongs to a window (Rwidget_add_child, Rwindow_set_content).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwidget_create", ExactSpelling = true)>]
extern uint32 Rwidget_create(WidgetType ``type``)

/// Deletes a widget and all its descendants.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwidget_destroy", ExactSpelling = true)>]
extern unit Rwidget_destroy(uint32 widget)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwidget_is_valid", ExactSpelling = true)>]
extern int Rwidget_is_valid(uint32 widget)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwidget_get_type", ExactSpelling = true)>]
extern WidgetType Rwidget_get_type(uint32 widget)

/// Appends a child to a panel. The parent takes ownership.
/// A widget that already has a parent is moved.
/// Returns: `child`, so calls can be nested:
///         Rid ok = Rwidget_add_child(row, Rbutton_create("OK"));
///         R_INVALID_ID when the child replaced in a single-child container
///         had a destroy callback that destroyed the container or `child`;
///         `child`, when it is still there, is then not added.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwidget_add_child", ExactSpelling = true)>]
extern uint32 Rwidget_add_child(uint32 parent, uint32 child)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwidget_insert_child", ExactSpelling = true)>]
extern uint32 Rwidget_insert_child(uint32 parent, uint32 child, int index)

/// Detaches a child without deleting it. The caller owns it again.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwidget_remove_child", ExactSpelling = true)>]
extern unit Rwidget_remove_child(uint32 parent, uint32 child)

/// Deletes every child of a panel.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwidget_clear_children", ExactSpelling = true)>]
extern unit Rwidget_clear_children(uint32 parent)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwidget_get_parent", ExactSpelling = true)>]
extern uint32 Rwidget_get_parent(uint32 widget)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwidget_get_child_count", ExactSpelling = true)>]
extern int Rwidget_get_child_count(uint32 widget)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwidget_get_child", ExactSpelling = true)>]
extern uint32 Rwidget_get_child(uint32 widget, int index)

/// Returns: The window showing the widget, or R_INVALID_ID.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwidget_get_window", ExactSpelling = true)>]
extern uint32 Rwidget_get_window(uint32 widget)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwidget_set_name", ExactSpelling = true)>]
extern unit Rwidget_set_name(uint32 widget, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string name)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwidget_get_name", ExactSpelling = true)>]
extern nativeint Rwidget_get_name(uint32 widget)

/// Finds a widget by name.
/// scope A window or a widget; the search covers its whole subtree.
/// Returns: R_INVALID_ID when no widget has that name.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwidget_find", ExactSpelling = true)>]
extern uint32 Rwidget_find(uint32 scope, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string name)

/// Space kept around the child, inside its slot. All panels.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rslot_set_padding", ExactSpelling = true)>]
extern unit Rslot_set_padding(uint32 child, float32 left, float32 top, float32 right, float32 bottom)

/// Alignment of the child inside its slot. Default: fill. All panels.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rslot_set_halign", ExactSpelling = true)>]
extern unit Rslot_set_halign(uint32 child, HAlign align)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rslot_set_valign", ExactSpelling = true)>]
extern unit Rslot_set_valign(uint32 child, VAlign align)

/// The slot takes the desired size of the child along the panel
/// direction (Slate AutoWidth / AutoHeight). This is the default.
/// VBox, HBox.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rslot_set_auto", ExactSpelling = true)>]
extern unit Rslot_set_auto(uint32 child)

/// The slot shares the space left by the auto slots, in proportion
/// to `coefficient` (Slate FillWidth / FillHeight). VBox, HBox.
/// In a Splitter, the coefficient is the relative size of the pane.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rslot_set_fill", ExactSpelling = true)>]
extern unit Rslot_set_fill(uint32 child, float32 coefficient)

/// Upper bound of the slot along the panel direction. 0 = none. VBox, HBox.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rslot_set_max_size", ExactSpelling = true)>]
extern unit Rslot_set_max_size(uint32 child, float32 max_size)

/// Cell of the child. Grid, UniformGrid.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rslot_set_grid", ExactSpelling = true)>]
extern unit Rslot_set_grid(uint32 child, int column, int row)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rslot_set_grid_span", ExactSpelling = true)>]
extern unit Rslot_set_grid_span(uint32 child, int column_span, int row_span)

/// Canvas placement. Anchors are fractions of the canvas size (0..1).
///   - anchors equal on an axis: the child is at anchor + position, with
///     the slot size (or its desired size when the slot size is &lt;= 0);
///   - anchors different on an axis: the child stretches between them,
///     position and size are then the near and far margins.
/// Alignment is the pivot of the child (0,0 = top-left, 0.5,0.5 = center).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rslot_set_anchors", ExactSpelling = true)>]
extern unit Rslot_set_anchors(uint32 child, float32 min_x, float32 min_y, float32 max_x, float32 max_y)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rslot_set_position", ExactSpelling = true)>]
extern unit Rslot_set_position(uint32 child, float32 x, float32 y)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rslot_set_size", ExactSpelling = true)>]
extern unit Rslot_set_size(uint32 child, float32 width, float32 height)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rslot_set_alignment", ExactSpelling = true)>]
extern unit Rslot_set_alignment(uint32 child, float32 x, float32 y)

/// Title of the tab showing the child. TabView.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rslot_set_title", ExactSpelling = true)>]
extern unit Rslot_set_title(uint32 child, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string title)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwidget_set_visibility", ExactSpelling = true)>]
extern unit Rwidget_set_visibility(uint32 widget, Visibility visibility)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwidget_get_visibility", ExactSpelling = true)>]
extern Visibility Rwidget_get_visibility(uint32 widget)

/// A disabled widget ignores input and is drawn dimmed, with its descendants.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwidget_set_enabled", ExactSpelling = true)>]
extern unit Rwidget_set_enabled(uint32 widget, int enabled)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwidget_is_enabled", ExactSpelling = true)>]
extern int Rwidget_is_enabled(uint32 widget)

/// R_FALSE lets mouse events pass through the widget (not its children).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwidget_set_hit_testable", ExactSpelling = true)>]
extern unit Rwidget_set_hit_testable(uint32 widget, int hit_testable)

/// Opacity multiplier applied to the widget and its descendants (0..1).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwidget_set_opacity", ExactSpelling = true)>]
extern unit Rwidget_set_opacity(uint32 widget, float32 opacity)

/// Gives the widget a transition that plays each time it appears:
/// when its window is first drawn, when it is added to a window that is
/// shown, and when it becomes visible again (Rwidget_set_visibility, a
/// tab or a switcher showing it). In XML: Appear="FlyUp" AppearDelay="0.1".
/// delay_seconds Time before it starts. Give growing delays to the
/// items of a group to make them arrive one after the other.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwidget_set_transition", ExactSpelling = true)>]
extern unit Rwidget_set_transition(uint32 widget, Transition transition, float32 delay_seconds)

/// Plays a transition once, now, whatever the widget was given with Rwidget_set_transition.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwidget_play_transition", ExactSpelling = true)>]
extern unit Rwidget_play_transition(uint32 widget, Transition transition, float32 delay_seconds)

/// R_TRUE clips the descendants to the bounds of the widget.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwidget_set_clipping", ExactSpelling = true)>]
extern unit Rwidget_set_clipping(uint32 widget, int clip)

/// Text shown when the cursor rests on the widget. NULL removes it. A label, which otherwise
///  lets the mouse through, takes the hover while it has a tooltip (events it does not use still bubble).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwidget_set_tooltip", ExactSpelling = true)>]
extern unit Rwidget_set_tooltip(uint32 widget, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string text)

/// Returns: The tooltip text of the widget, "" when it has none.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwidget_get_tooltip", ExactSpelling = true)>]
extern nativeint Rwidget_get_tooltip(uint32 widget)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwidget_set_cursor", ExactSpelling = true)>]
extern unit Rwidget_set_cursor(uint32 widget, Cursor cursor)

/// Size constraints, in logical units. They apply to the desired size the
/// widget reports to its parent. A negative value removes the constraint
/// on that axis.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwidget_set_size", ExactSpelling = true)>]
extern unit Rwidget_set_size(uint32 widget, float32 width, float32 height)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwidget_set_min_size", ExactSpelling = true)>]
extern unit Rwidget_set_min_size(uint32 widget, float32 width, float32 height)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwidget_set_max_size", ExactSpelling = true)>]
extern unit Rwidget_set_max_size(uint32 widget, float32 width, float32 height)

/// Bounds of the widget in its window, in logical units, after the last layout.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwidget_get_rect", ExactSpelling = true)>]
extern unit Rwidget_get_rect(uint32 widget, nativeint x, nativeint y, nativeint width, nativeint height)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwidget_get_desired_size", ExactSpelling = true)>]
extern unit Rwidget_get_desired_size(uint32 widget, nativeint width, nativeint height)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwidget_is_hovered", ExactSpelling = true)>]
extern int Rwidget_is_hovered(uint32 widget)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwidget_set_focusable", ExactSpelling = true)>]
extern unit Rwidget_set_focusable(uint32 widget, int focusable)

/// Gives the keyboard focus to the widget, and scrolls it into view (Rwidget_scroll_into_view).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwidget_focus", ExactSpelling = true)>]
extern unit Rwidget_focus(uint32 widget)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwidget_is_focused", ExactSpelling = true)>]
extern int Rwidget_is_focused(uint32 widget)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwidget_set_user_handle", ExactSpelling = true)>]
extern unit Rwidget_set_user_handle(uint32 widget, nativeint handle)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwidget_get_user_handle", ExactSpelling = true)>]
extern nativeint Rwidget_get_user_handle(uint32 widget)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwidget_set_destroy_callback", ExactSpelling = true)>]
extern unit Rwidget_set_destroy_callback(uint32 widget, WidgetDestroyCallback callback, nativeint user_data)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwidget_set_event_callback", ExactSpelling = true)>]
extern unit Rwidget_set_event_callback(uint32 widget, WidgetEventCallback callback, nativeint user_data)

/// Name of the action fired by the main event of the widget: button
/// click, value change, text commit, item activation (see Raction_bind).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwidget_set_action", ExactSpelling = true)>]
extern unit Rwidget_set_action(uint32 widget, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string action)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwidget_get_action", ExactSpelling = true)>]
extern nativeint Rwidget_get_action(uint32 widget)

/// Makes the widget a target for what is dragged from other
/// applications: files from the file manager, text. It is highlighted
/// while a drop on it would be accepted. NULL removes the callback.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwidget_set_drop_callback", ExactSpelling = true)>]
extern unit Rwidget_set_drop_callback(uint32 widget, DropCallback callback, nativeint user_data)

/// In a window created with R_WINDOW_CUSTOM_HEADER: dragging the
/// widget moves the window and a double click maximizes it, as a title bar
/// does. The buttons, fields and other controls inside it keep working.
/// In XML: WindowDrag="true".
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwidget_set_window_drag", ExactSpelling = true)>]
extern unit Rwidget_set_window_drag(uint32 widget, int enabled)

/// Deepest widget of a subtree under a point of its window, or R_INVALID_ID.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwidget_hit_test", ExactSpelling = true)>]
extern uint32 Rwidget_hit_test(uint32 root, float32 x, float32 y)

/// Deepest visible widget of a subtree under a point of its window,
/// whether it reacts to the pointer or not: a label, a panel, a disabled
/// button. What a design tool selects with a click.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwidget_pick", ExactSpelling = true)>]
extern uint32 Rwidget_pick(uint32 root, float32 x, float32 y)

/// Menu opened by a right click on the widget. The widget does not own it.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwidget_set_context_menu", ExactSpelling = true)>]
extern unit Rwidget_set_context_menu(uint32 widget, uint32 menu)

/// Asks for the widget to be laid out and painted again.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwidget_invalidate", ExactSpelling = true)>]
extern unit Rwidget_invalidate(uint32 widget)

/// Overrides a theme color for one widget. R_COLOR_TEXT is also
/// inherited by its descendants.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwidget_set_color", ExactSpelling = true)>]
extern unit Rwidget_set_color(uint32 widget, ColorRole role, float32 r, float32 g, float32 b, float32 a)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwidget_clear_color", ExactSpelling = true)>]
extern unit Rwidget_clear_color(uint32 widget, ColorRole role)

/// The color the widget is drawn with for a role: its own, else
/// the one of the styles of its theme that apply to it, else the one of
/// its theme. What a custom widget should draw itself with.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwidget_get_color", ExactSpelling = true)>]
extern unit Rwidget_get_color(uint32 widget, ColorRole role, nativeint r, nativeint g, nativeint b, nativeint a)

/// Gives one widget a material of its own, whatever the theme:
/// a solid button in a glass window, a panel of clear glass in a flat one.
/// A widget that draws no surface (a box, a label) gets one of this
/// material behind it: any widget can become a panel of glass.
/// In XML: Material="Glass | FrostedGlass | TintedGlass | Solid".
/// material R_MATERIAL_DEFAULT follows the theme again.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwidget_set_material", ExactSpelling = true)>]
extern unit Rwidget_set_material(uint32 widget, Material material)

/// Returns: The material the widget is drawn with: its own, or the one of the theme.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwidget_get_material", ExactSpelling = true)>]
extern Material Rwidget_get_material(uint32 widget)

/// Overrides a theme metric for one widget.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwidget_set_metric", ExactSpelling = true)>]
extern unit Rwidget_set_metric(uint32 widget, Metric metric, float32 value)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwidget_clear_metric", ExactSpelling = true)>]
extern unit Rwidget_clear_metric(uint32 widget, Metric metric)

/// Returns: The metric the widget uses: its own, else the one of a style,
/// else the one of its theme; grown for larger text
/// (Raccessibility_set_text_scale) and for a finger (RTouchSettings::min_touch_size).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwidget_get_metric", ExactSpelling = true)>]
extern float32 Rwidget_get_metric(uint32 widget, Metric metric)

/// Classes of the widget, separated by spaces ("danger large"):
/// the styles of the theme made for these classes apply to it
/// (Rtheme_set_style_color, &lt;Style Class="danger" .../&gt; in a theme file).
/// In XML: Class="...". NULL or "" removes them.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwidget_set_class", ExactSpelling = true)>]
extern unit Rwidget_set_class(uint32 widget, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string classes)

/// Returns: The classes, "" when it has none. Valid until they change.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwidget_get_class", ExactSpelling = true)>]
extern nativeint Rwidget_get_class(uint32 widget)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwidget_add_class", ExactSpelling = true)>]
extern unit Rwidget_add_class(uint32 widget, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string style_class)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwidget_remove_class", ExactSpelling = true)>]
extern unit Rwidget_remove_class(uint32 widget, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string style_class)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwidget_has_class", ExactSpelling = true)>]
extern int Rwidget_has_class(uint32 widget, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string style_class)

/// Gives the widget and everything inside it a theme of their own,
/// by name ("Dark", "GlassLight", or a theme of Rtheme_load): a dark side
/// bar in a light window, a preview of another theme. Menus and lists
/// opened from inside follow. In XML: Theme="...".
/// name NULL or "" follows the parent (the application theme) again.
/// Returns: R_FALSE, after reporting an error, when no theme has that name.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwidget_set_theme", ExactSpelling = true)>]
extern int Rwidget_set_theme(uint32 widget, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string name)

/// Returns: Name of the theme the widget is drawn with.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwidget_get_theme", ExactSpelling = true)>]
extern nativeint Rwidget_get_theme(uint32 widget)

/// Gives the widget and everything inside it a font, for the texts
/// that have none of their own (a label given Rlabel_set_font keeps its
/// own): a tool whose panels wear one font while the interface it shows
/// keeps the font of the application. Menus and lists opened from inside
/// follow.
/// font R_INVALID_ID: the font of the parent (in the end, the one of the theme, Rtheme_set_font) again.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwidget_set_font", ExactSpelling = true)>]
extern unit Rwidget_set_font(uint32 widget, uint32 font)

/// Returns: The font given to the widget itself, or R_INVALID_ID.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwidget_get_font", ExactSpelling = true)>]
extern uint32 Rwidget_get_font(uint32 widget)

/// Gap inserted between neighbouring children.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rpanel_set_spacing", ExactSpelling = true)>]
extern unit Rpanel_set_spacing(uint32 panel, float32 spacing)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rpanel_get_spacing", ExactSpelling = true)>]
extern float32 Rpanel_get_spacing(uint32 panel)

/// Lets a column / row grow to take a share of the free space
/// (Slate FillColumn / FillRow). 0 sizes it to its content (default).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rgrid_set_column_fill", ExactSpelling = true)>]
extern unit Rgrid_set_column_fill(uint32 grid, int column, float32 coefficient)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rgrid_set_row_fill", ExactSpelling = true)>]
extern unit Rgrid_set_row_fill(uint32 grid, int row, float32 coefficient)

/// Places children automatically, left to right then top to bottom,
/// in the given number of columns. 0 uses the grid cell of each slot (default).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Runiform_grid_set_columns", ExactSpelling = true)>]
extern unit Runiform_grid_set_columns(uint32 grid, int columns)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Runiform_grid_set_min_cell_size", ExactSpelling = true)>]
extern unit Runiform_grid_set_min_cell_size(uint32 grid, float32 width, float32 height)

/// Space between the outline and the child.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rborder_set_padding", ExactSpelling = true)>]
extern unit Rborder_set_padding(uint32 border, float32 left, float32 top, float32 right, float32 bottom)

/// Background color (R_COLOR_PANEL of this widget). Alpha 0 draws no background.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rborder_set_background", ExactSpelling = true)>]
extern unit Rborder_set_background(uint32 border, float32 r, float32 g, float32 b, float32 a)

/// Outline width and color. Width 0 draws no outline (default).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rborder_set_outline", ExactSpelling = true)>]
extern unit Rborder_set_outline(uint32 border, float32 width, float32 r, float32 g, float32 b, float32 a)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rborder_set_corner_radius", ExactSpelling = true)>]
extern unit Rborder_set_corner_radius(uint32 border, float32 top_left, float32 top_right, float32 bottom_right, float32 bottom_left)

/// Soft drop shadow behind the border. Blur 0 disables it (default).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rborder_set_shadow", ExactSpelling = true)>]
extern unit Rborder_set_shadow(uint32 border, float32 blur, float32 offset_x, float32 offset_y)

/// What the border is made of. R_MATERIAL_GLASS turns it into a
/// panel of glass tinted by its background color (the alpha of the color
/// is the strength of the tint): floating tool bars, side bars, cards.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rborder_set_material", ExactSpelling = true)>]
extern unit Rborder_set_material(uint32 border, Material material)

/// Keeps the child at a fixed width / height ratio, as large as fits.
/// 0 disables it (default). The fixed, minimum and maximum sizes are set
/// with Rwidget_set_size, Rwidget_set_min_size and Rwidget_set_max_size.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rsize_box_set_aspect_ratio", ExactSpelling = true)>]
extern unit Rsize_box_set_aspect_ratio(uint32 size_box, float32 ratio)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rspacer_set_size", ExactSpelling = true)>]
extern unit Rspacer_set_size(uint32 spacer, float32 width, float32 height)

/// Direction in which children are stacked and scrolled. Default: R_VERTICAL.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rscroll_box_set_orientation", ExactSpelling = true)>]
extern unit Rscroll_box_set_orientation(uint32 scroll_box, Orientation orientation)

/// R_TRUE also scrolls across the stacking direction when the content is too large.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rscroll_box_set_scroll_both", ExactSpelling = true)>]
extern unit Rscroll_box_set_scroll_both(uint32 scroll_box, int enabled)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rscroll_box_set_offset", ExactSpelling = true)>]
extern unit Rscroll_box_set_offset(uint32 scroll_box, float32 x, float32 y)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rscroll_box_get_offset", ExactSpelling = true)>]
extern unit Rscroll_box_get_offset(uint32 scroll_box, nativeint x, nativeint y)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rscroll_box_scroll_to_end", ExactSpelling = true)>]
extern unit Rscroll_box_scroll_to_end(uint32 scroll_box)

/// Scrolls every ScrollBox above the widget so that the widget is
/// visible. The library does it by itself for the focused widget when the
/// focus comes from Tab or Rwidget_focus, and for a text field above the
/// on-screen keyboard (Rwindow_get_keyboard_area).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwidget_scroll_into_view", ExactSpelling = true)>]
extern unit Rwidget_scroll_into_view(uint32 widget)

/// R_HORIZONTAL puts the panes side by side (default), R_VERTICAL stacks them.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rsplitter_set_orientation", ExactSpelling = true)>]
extern unit Rsplitter_set_orientation(uint32 splitter, Orientation orientation)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rsplitter_set_min_pane_size", ExactSpelling = true)>]
extern unit Rsplitter_set_min_pane_size(uint32 splitter, float32 size)

/// Creates a panel that shows what is behind it out of focus,
/// with one child over it. In XML:
///
///   &lt;BackgroundBlur Style="Frosted" Radius="24" CornerRadius="18" Padding="16"&gt;
///       &lt;Label&gt;Over a blurred view of the window&lt;/Label&gt;
///   &lt;/BackgroundBlur&gt;
///
/// It works in any theme and with any material: it is not the glass of
/// the glass themes (which bends and reflects), but the looks of
/// RBlurStyle. Unlike the opacity of a widget, it does not let what is
/// behind show sharp.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rbackground_blur_create", ExactSpelling = true)>]
extern uint32 Rbackground_blur_create()

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rbackground_blur_set_style", ExactSpelling = true)>]
extern unit Rbackground_blur_set_style(uint32 blur, BlurStyle style)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rbackground_blur_get_style", ExactSpelling = true)>]
extern BlurStyle Rbackground_blur_get_style(uint32 blur)

/// How far what is behind goes out of focus, in logical units:
/// 4 softens, 20 hides the details, 60 leaves only colors. A negative
/// value (the default) uses R_METRIC_BLUR_RADIUS of the theme.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rbackground_blur_set_radius", ExactSpelling = true)>]
extern unit Rbackground_blur_set_radius(uint32 blur, float32 radius)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rbackground_blur_get_radius", ExactSpelling = true)>]
extern float32 Rbackground_blur_get_radius(uint32 blur)

/// Color laid over the blur; its alpha is how much of it. Without
/// one, R_BLUR_PLAIN has none and the other styles take theirs from the
/// theme (R_COLOR_PANEL).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rbackground_blur_set_tint", ExactSpelling = true)>]
extern unit Rbackground_blur_set_tint(uint32 blur, float32 r, float32 g, float32 b, float32 a)

/// Removes the tint given with Rbackground_blur_set_tint.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rbackground_blur_clear_tint", ExactSpelling = true)>]
extern unit Rbackground_blur_clear_tint(uint32 blur)

/// Saturation of what is seen through: 1 = as it is, 0 = gray, 1.5 = vivid. Negative = the one of the style.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rbackground_blur_set_saturation", ExactSpelling = true)>]
extern unit Rbackground_blur_set_saturation(uint32 blur, float32 saturation)

/// Fine grain over the blur, 0 = none .. 1. Negative = the one of the style.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rbackground_blur_set_grain", ExactSpelling = true)>]
extern unit Rbackground_blur_set_grain(uint32 blur, float32 grain)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rbackground_blur_set_corner_radius", ExactSpelling = true)>]
extern unit Rbackground_blur_set_corner_radius(uint32 blur, float32 top_left, float32 top_right, float32 bottom_right, float32 bottom_left)

/// Space between the edge and the child.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rbackground_blur_set_padding", ExactSpelling = true)>]
extern unit Rbackground_blur_set_padding(uint32 blur, float32 left, float32 top, float32 right, float32 bottom)

/// Soft shadow under the panel; blur 0 = none (default).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rbackground_blur_set_shadow", ExactSpelling = true)>]
extern unit Rbackground_blur_set_shadow(uint32 blur, float32 shadow_blur)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rswitcher_set_index", ExactSpelling = true)>]
extern unit Rswitcher_set_index(uint32 switcher, int index)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rswitcher_get_index", ExactSpelling = true)>]
extern int Rswitcher_get_index(uint32 switcher)

/// Adds a page. Same as Rwidget_add_child followed by Rslot_set_title.
/// Returns: The index of the new tab, or -1.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtab_view_add_tab", ExactSpelling = true)>]
extern int Rtab_view_add_tab(uint32 tab_view, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string title, uint32 content)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtab_view_set_active", ExactSpelling = true)>]
extern unit Rtab_view_set_active(uint32 tab_view, int index)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtab_view_get_active", ExactSpelling = true)>]
extern int Rtab_view_get_active(uint32 tab_view)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtab_view_set_changed_callback", ExactSpelling = true)>]
extern unit Rtab_view_set_changed_callback(uint32 tab_view, TabChangedCallback callback, nativeint user_data)

/// Documents mode: the major tabs of an application (the level,
/// then one tab per open asset, as in Unreal): tabs on the left with an
/// icon and a close button (a middle click closes too), shrinking when
/// they do not fit, no slide between pages. XML: Documents="true".
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtab_view_set_documents", ExactSpelling = true)>]
extern unit Rtab_view_set_documents(uint32 tab_view, int documents)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtab_view_get_tab_count", ExactSpelling = true)>]
extern int Rtab_view_get_tab_count(uint32 tab_view)

/// The page of a tab, R_INVALID_ID if none.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtab_view_get_tab", ExactSpelling = true)>]
extern uint32 Rtab_view_get_tab(uint32 tab_view, int index)

/// Index of the tab of a page, -1 if none.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtab_view_find_tab", ExactSpelling = true)>]
extern int Rtab_view_find_tab(uint32 tab_view, uint32 content)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtab_view_set_tab_title", ExactSpelling = true)>]
extern unit Rtab_view_set_tab_title(uint32 tab_view, uint32 content, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string title)

/// Icon before the title (documents). R_INVALID_ID removes it; tint: a mask in the text color (always, for an SVG in currentColor). XML: Slot.Icon.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtab_view_set_tab_icon", ExactSpelling = true)>]
extern unit Rtab_view_set_tab_icon(uint32 tab_view, uint32 content, uint32 texture, float32 u0, float32 v0, float32 u1, float32 v1, int tint)

/// R_FALSE: no close button (documents ; the level tab). Tabs can be closed by default.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtab_view_set_tab_closable", ExactSpelling = true)>]
extern unit Rtab_view_set_tab_closable(uint32 tab_view, uint32 content, int closable)

/// Shows the tab of a page (the changed callback is called).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtab_view_show_tab", ExactSpelling = true)>]
extern unit Rtab_view_show_tab(uint32 tab_view, uint32 content)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtab_view_set_close_callback", ExactSpelling = true)>]
extern unit Rtab_view_set_close_callback(uint32 tab_view, TabCloseCallback callback, nativeint user_data)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rexpander_set_title", ExactSpelling = true)>]
extern unit Rexpander_set_title(uint32 expander, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string title)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rexpander_get_title", ExactSpelling = true)>]
extern nativeint Rexpander_get_title(uint32 expander)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rexpander_set_expanded", ExactSpelling = true)>]
extern unit Rexpander_set_expanded(uint32 expander, int expanded)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rexpander_is_expanded", ExactSpelling = true)>]
extern int Rexpander_is_expanded(uint32 expander)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rexpander_set_changed_callback", ExactSpelling = true)>]
extern unit Rexpander_set_changed_callback(uint32 expander, ExpanderChangedCallback callback, nativeint user_data)

/// Direction of every window: R_DIRECTION_AUTO (the default), _LTR or _RTL.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rset_layout_direction", ExactSpelling = true)>]
extern unit Rset_layout_direction(Direction direction)

/// The direction the windows use now: R_DIRECTION_LTR or _RTL.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rget_layout_direction", ExactSpelling = true)>]
extern Direction Rget_layout_direction()

/// Direction of a part of a window: R_DIRECTION_INHERIT, _LTR or _RTL.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwidget_set_direction", ExactSpelling = true)>]
extern unit Rwidget_set_direction(uint32 widget, Direction direction)

/// The direction the widget is laid out in: R_DIRECTION_LTR or _RTL.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwidget_get_direction", ExactSpelling = true)>]
extern Direction Rwidget_get_direction(uint32 widget)

/// Shortcut for Rwidget_create(R_WIDGET_LABEL) + Rlabel_set_text.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rlabel_create", ExactSpelling = true)>]
extern uint32 Rlabel_create([<MarshalAs(UnmanagedType.LPUTF8Str)>] string text)

/// Sets the text. '\n' starts a new line.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rlabel_set_text", ExactSpelling = true)>]
extern unit Rlabel_set_text(uint32 label, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string text)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rlabel_get_text", ExactSpelling = true)>]
extern nativeint Rlabel_get_text(uint32 label)

/// R_INVALID_ID uses the theme font.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rlabel_set_font", ExactSpelling = true)>]
extern unit Rlabel_set_font(uint32 label, uint32 font)

/// Font size in logical units. 0 uses R_METRIC_FONT_SIZE.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rlabel_set_text_size", ExactSpelling = true)>]
extern unit Rlabel_set_text_size(uint32 label, float32 size)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rlabel_set_text_align", ExactSpelling = true)>]
extern unit Rlabel_set_text_align(uint32 label, TextAlign align)

/// R_TRUE wraps the text on the width given by the parent.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rlabel_set_wrap", ExactSpelling = true)>]
extern unit Rlabel_set_wrap(uint32 label, int wrap)

/// Text color (R_COLOR_TEXT of this widget).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rlabel_set_color", ExactSpelling = true)>]
extern unit Rlabel_set_color(uint32 label, float32 r, float32 g, float32 b, float32 a)

/// R_TRUE reads the text as Markdown and shows it formatted
/// (Markdown="true" in XML):
///
///   # titles, **strong**, *emphasis*, `code`, ~~struck~~, [links](url),
///   lists and lists in lists, - [x] task lists, &gt; quotes, --- rules,
///   | tables |, images alone on their line, and ``` blocks of code with
///   the colors of their language (```c, ```python...: the languages of
///   the text editor, raven_text_editor.h).
///
/// The text wraps on the width of the label unless Rlabel_set_wrap said
/// otherwise; put the label in a scroll box for a long document. Strong
/// and emphasized text use the bold and italic of the font
/// (Rfont_set_variant), which Raven derives from the font itself when it
/// was given none. The colors come from the theme: R_COLOR_LINK,
/// R_COLOR_CODE, R_COLOR_SEPARATOR, R_COLOR_ACCENT.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rlabel_set_markdown", ExactSpelling = true)>]
extern unit Rlabel_set_markdown(uint32 label, int enabled)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rlabel_get_markdown", ExactSpelling = true)>]
extern int Rlabel_get_markdown(uint32 label)

/// Markdown: draws the blocks of code whose language is "mermaid"
/// as diagrams (on by default; see MERMAID VIEW in raven_tools.h). Off,
/// they are shown as code. A diagram wider than the label is scaled down.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rlabel_set_mermaid", ExactSpelling = true)>]
extern unit Rlabel_set_mermaid(uint32 label, int enabled)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rlabel_get_mermaid", ExactSpelling = true)>]
extern int Rlabel_get_mermaid(uint32 label)

/// Markdown: shows a floating copy button in the top-right corner
/// of fenced code blocks (on by default; CodeCopy="false" in XML turns it
/// off). Clicking it copies the raw code of the block to the clipboard.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rlabel_set_code_copy", ExactSpelling = true)>]
extern unit Rlabel_set_code_copy(uint32 label, int enabled)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rlabel_get_code_copy", ExactSpelling = true)>]
extern int Rlabel_get_code_copy(uint32 label)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rlabel_set_link_callback", ExactSpelling = true)>]
extern unit Rlabel_set_link_callback(uint32 label, LabelLinkCallback callback, nativeint user_data)

/// The text of a Markdown label without its marks, as a reader sees it. Valid until the next call.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rlabel_get_plain_text", ExactSpelling = true)>]
extern nativeint Rlabel_get_plain_text(uint32 label)

/// R_TRUE lets the user select the text of the label with the
/// mouse, as on a web page (Selectable="true" in XML): drag to select, a
/// double click selects a word, a triple click a paragraph, Shift + click
/// extends the selection; then Ctrl+C (Cmd+C) copies it and Ctrl+A selects
/// everything. A click elsewhere takes the selection away. Plain and
/// Markdown labels alike: a copy of a Markdown label is its text without
/// the marks, and its links are still clicked, not selected. The label
/// takes the mouse (what holds it no longer receives the clicks on it) and
/// the keyboard after a click; Tab passes it by. Default R_FALSE.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rlabel_set_selectable", ExactSpelling = true)>]
extern unit Rlabel_set_selectable(uint32 label, int selectable)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rlabel_get_selectable", ExactSpelling = true)>]
extern int Rlabel_get_selectable(uint32 label)

/// The text selected, as Ctrl+C copies it ("" when nothing is). Valid until the next call.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rlabel_get_selected_text", ExactSpelling = true)>]
extern nativeint Rlabel_get_selected_text(uint32 label)

/// Selects the whole text of a selectable label.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rlabel_select_all", ExactSpelling = true)>]
extern unit Rlabel_select_all(uint32 label)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rlabel_clear_selection", ExactSpelling = true)>]
extern unit Rlabel_clear_selection(uint32 label)

/// Shortcut for Rwidget_create(R_WIDGET_BUTTON) + Rbutton_set_text.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rbutton_create", ExactSpelling = true)>]
extern uint32 Rbutton_create([<MarshalAs(UnmanagedType.LPUTF8Str)>] string text)

/// Sets the content of the button to a label. A button can instead
/// hold any single child widget (Rwidget_add_child), e.g. an HBox with an icon.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rbutton_set_text", ExactSpelling = true)>]
extern unit Rbutton_set_text(uint32 button, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string text)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rbutton_set_style", ExactSpelling = true)>]
extern unit Rbutton_set_style(uint32 button, ButtonStyle style)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rbutton_set_clicked_callback", ExactSpelling = true)>]
extern unit Rbutton_set_clicked_callback(uint32 button, ButtonClickedCallback callback, nativeint user_data)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rcheckbox_create", ExactSpelling = true)>]
extern uint32 Rcheckbox_create([<MarshalAs(UnmanagedType.LPUTF8Str)>] string text)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rcheckbox_set_text", ExactSpelling = true)>]
extern unit Rcheckbox_set_text(uint32 checkbox, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string text)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rcheckbox_get_text", ExactSpelling = true)>]
extern nativeint Rcheckbox_get_text(uint32 checkbox)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rcheckbox_set_checked", ExactSpelling = true)>]
extern unit Rcheckbox_set_checked(uint32 checkbox, int ``checked``)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rcheckbox_is_checked", ExactSpelling = true)>]
extern int Rcheckbox_is_checked(uint32 checkbox)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rcheckbox_set_style", ExactSpelling = true)>]
extern unit Rcheckbox_set_style(uint32 checkbox, CheckboxStyle style)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rcheckbox_set_changed_callback", ExactSpelling = true)>]
extern unit Rcheckbox_set_changed_callback(uint32 checkbox, CheckboxChangedCallback callback, nativeint user_data)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rslider_set_range", ExactSpelling = true)>]
extern unit Rslider_set_range(uint32 slider, float32 minimum, float32 maximum)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rslider_set_value", ExactSpelling = true)>]
extern unit Rslider_set_value(uint32 slider, float32 value)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rslider_get_value", ExactSpelling = true)>]
extern float32 Rslider_get_value(uint32 slider)

/// The range given with Rslider_set_range and the step (NULL for what is not wanted).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rslider_get_range", ExactSpelling = true)>]
extern unit Rslider_get_range(uint32 slider, nativeint minimum, nativeint maximum, nativeint step)

/// Snaps the value to multiples of `step`. 0 = continuous (default).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rslider_set_step", ExactSpelling = true)>]
extern unit Rslider_set_step(uint32 slider, float32 step)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rslider_set_orientation", ExactSpelling = true)>]
extern unit Rslider_set_orientation(uint32 slider, Orientation orientation)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rslider_set_changed_callback", ExactSpelling = true)>]
extern unit Rslider_set_changed_callback(uint32 slider, SliderChangedCallback callback, nativeint user_data)

/// Progress between 0 and 1.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rprogress_bar_set_value", ExactSpelling = true)>]
extern unit Rprogress_bar_set_value(uint32 progress_bar, float32 value)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rprogress_bar_get_value", ExactSpelling = true)>]
extern float32 Rprogress_bar_get_value(uint32 progress_bar)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rimage_set_texture", ExactSpelling = true)>]
extern unit Rimage_set_texture(uint32 image, uint32 texture)

/// Color the image is multiplied by (white by default). An SVG in
/// currentColor (Ricon_get, Rtexture_create_from_svg) is drawn in the color of
/// the text around it until a tint is given; then in the tint. XML: Tint.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rimage_set_tint_color", ExactSpelling = true)>]
extern unit Rimage_set_tint_color(uint32 image, float32 r, float32 g, float32 b, float32 a)

/// R_TRUE: the image is tinted with the text color around it (white icons that follow the theme). XML: TintText.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rimage_set_tint_text", ExactSpelling = true)>]
extern unit Rimage_set_tint_text(uint32 image, int enabled)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rimage_set_stretch", ExactSpelling = true)>]
extern unit Rimage_set_stretch(uint32 image, Stretch stretch)

/// Part of the texture to show, in UV coordinates. Default: 0, 0, 1, 1.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rimage_set_region", ExactSpelling = true)>]
extern unit Rimage_set_region(uint32 image, float32 min_u, float32 min_v, float32 max_u, float32 max_v)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rimage_set_corner_radius", ExactSpelling = true)>]
extern unit Rimage_set_corner_radius(uint32 image, float32 radius)

/// R_TRUE when the texture of the image is an animated GIF or APNG (two frames or more).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rimage_is_animated", ExactSpelling = true)>]
extern int Rimage_is_animated(uint32 image)

/// Returns: The frames of its animation; 1 for a still image, 0 without a texture.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rimage_get_frame_count", ExactSpelling = true)>]
extern int Rimage_get_frame_count(uint32 image)

/// Returns: The seconds one play of its animation lasts (0 for a still image).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rimage_get_duration", ExactSpelling = true)>]
extern float Rimage_get_duration(uint32 image)

/// Returns: The seconds a frame of its animation is shown (0 for a frame that does not exist).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rimage_get_frame_delay", ExactSpelling = true)>]
extern float Rimage_get_frame_delay(uint32 image, int frame)

/// Plays the animation from the frame it is on (from the first
/// again when it had finished). An Image plays as soon as it is given an
/// animated texture, unless XML says Animate="false".
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rimage_play", ExactSpelling = true)>]
extern unit Rimage_play(uint32 image)

/// Stops the animation on the frame it is on.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rimage_pause", ExactSpelling = true)>]
extern unit Rimage_pause(uint32 image)

/// Stops the animation and shows its first frame.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rimage_stop", ExactSpelling = true)>]
extern unit Rimage_stop(uint32 image)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rimage_is_playing", ExactSpelling = true)>]
extern int Rimage_is_playing(uint32 image)

/// Shows a frame (from 0), playing on from it if it plays.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rimage_set_frame", ExactSpelling = true)>]
extern unit Rimage_set_frame(uint32 image, int frame)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rimage_get_frame", ExactSpelling = true)>]
extern int Rimage_get_frame(uint32 image)

/// How many times the animation plays before it stops on its last
/// frame: 0 forever, -1 what the file says (the default). XML: Loop
/// (a number; also Forever, Once).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rimage_set_loop_count", ExactSpelling = true)>]
extern unit Rimage_set_loop_count(uint32 image, int count)

/// Returns: The plays of the animation (0: forever), the file's unless it was set.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rimage_get_loop_count", ExactSpelling = true)>]
extern int Rimage_get_loop_count(uint32 image)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rimage_set_finished_callback", ExactSpelling = true)>]
extern unit Rimage_set_finished_callback(uint32 image, ImageFinishedCallback callback, nativeint user_data)

/// A LottieView with no animation; it plays the one it is given (Rlottie_view_load_file).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rlottie_view_create", ExactSpelling = true)>]
extern uint32 Rlottie_view_create()

/// Loads a Lottie file (.json) and plays it from its start unless
/// autoplay is off. XML: Source (relative to the XML file).
/// Returns: R_FALSE when it cannot be read or is not a Lottie animation (Rlottie_view_get_error); the view is then empty.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rlottie_view_load_file", ExactSpelling = true)>]
extern int Rlottie_view_load_file(uint32 view, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string path)

/// Loads a Lottie animation held in memory (the JSON text, `size` bytes). Returns: R_FALSE as Rlottie_view_load_file.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rlottie_view_load_data", ExactSpelling = true)>]
extern int Rlottie_view_load_data(uint32 view, nativeint data, unativeint size)

/// R_TRUE when the view holds an animation.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rlottie_view_is_loaded", ExactSpelling = true)>]
extern int Rlottie_view_is_loaded(uint32 view)

/// Returns: Why the last load failed (with the byte of the JSON where it went wrong), or "".
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rlottie_view_get_error", ExactSpelling = true)>]
extern nativeint Rlottie_view_get_error(uint32 view)

/// Returns: The name the file gives the animation ("nm"), or "".
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rlottie_view_get_name", ExactSpelling = true)>]
extern nativeint Rlottie_view_get_name(uint32 view)

/// Plays from the frame it is on (from the start of its segment again when it had completed).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rlottie_view_play", ExactSpelling = true)>]
extern unit Rlottie_view_play(uint32 view)

/// Stops on the frame it is on.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rlottie_view_pause", ExactSpelling = true)>]
extern unit Rlottie_view_pause(uint32 view)

/// Stops and goes back to the start of its segment (its end, played backwards).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rlottie_view_stop", ExactSpelling = true)>]
extern unit Rlottie_view_stop(uint32 view)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rlottie_view_is_playing", ExactSpelling = true)>]
extern int Rlottie_view_is_playing(uint32 view)

/// R_FALSE: an animation loaded waits for Rlottie_view_play (default R_TRUE). XML: AutoPlay.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rlottie_view_set_autoplay", ExactSpelling = true)>]
extern unit Rlottie_view_set_autoplay(uint32 view, int autoplay)

/// Shows a frame (from 0 to Rlottie_view_get_frame_count; fractions allowed), playing on from it if it plays. XML: Frame.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rlottie_view_set_frame", ExactSpelling = true)>]
extern unit Rlottie_view_set_frame(uint32 view, float frame)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rlottie_view_get_frame", ExactSpelling = true)>]
extern float Rlottie_view_get_frame(uint32 view)

/// Shows the frame at `progress` (0..1) of its segment. XML: Progress.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rlottie_view_set_progress", ExactSpelling = true)>]
extern unit Rlottie_view_set_progress(uint32 view, float progress)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rlottie_view_get_progress", ExactSpelling = true)>]
extern float Rlottie_view_get_progress(uint32 view)

/// R_TRUE (the default): it starts its segment again when it reaches its end; R_FALSE: it stops there. XML: Loop.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rlottie_view_set_loop", ExactSpelling = true)>]
extern unit Rlottie_view_set_loop(uint32 view, int loop)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rlottie_view_get_loop", ExactSpelling = true)>]
extern int Rlottie_view_get_loop(uint32 view)

/// Speed of the playback (1: as the file says, 2: twice as fast, negative: backwards). XML: Speed.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rlottie_view_set_speed", ExactSpelling = true)>]
extern unit Rlottie_view_set_speed(uint32 view, float32 speed)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rlottie_view_get_speed", ExactSpelling = true)>]
extern float32 Rlottie_view_get_speed(uint32 view)

/// Plays only the frames from `from_frame` to `to_frame` (an intro,
/// then a loop of its middle). `to_frame` &lt;= `from_frame` plays the whole
/// animation again. XML: Segment="from, to".
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rlottie_view_set_segment", ExactSpelling = true)>]
extern unit Rlottie_view_set_segment(uint32 view, float from_frame, float to_frame)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rlottie_view_get_segment", ExactSpelling = true)>]
extern unit Rlottie_view_get_segment(uint32 view, nativeint from_frame, nativeint to_frame)

/// Returns: The frames of the animation (its end frame); 0 without an animation.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rlottie_view_get_frame_count", ExactSpelling = true)>]
extern float Rlottie_view_get_frame_count(uint32 view)

/// Returns: The frames per second of the animation.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rlottie_view_get_frame_rate", ExactSpelling = true)>]
extern float32 Rlottie_view_get_frame_rate(uint32 view)

/// Returns: The seconds one play of the whole animation lasts at speed 1.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rlottie_view_get_duration", ExactSpelling = true)>]
extern float Rlottie_view_get_duration(uint32 view)

/// The size of the animation, in its units (the size the view asks for unless it is given one).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rlottie_view_get_size", ExactSpelling = true)>]
extern unit Rlottie_view_get_size(uint32 view, nativeint width, nativeint height)

/// How the animation fits the view (default R_STRETCH_FIT), as an Image. XML: Stretch.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rlottie_view_set_stretch", ExactSpelling = true)>]
extern unit Rlottie_view_set_stretch(uint32 view, Stretch stretch)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rlottie_view_set_callback", ExactSpelling = true)>]
extern unit Rlottie_view_set_callback(uint32 view, LottieCallback callback, nativeint user_data)

/// Draws a frame of its animation into tightly packed RGBA8 pixels,
/// fitted in `width` x `height` (at most 4096 each), whatever the view
/// shows: a texture of the application, a test.
/// Returns: The pixels, to release with Rpixels_free; NULL without an animation.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rlottie_view_render", ExactSpelling = true)>]
extern nativeint Rlottie_view_render(uint32 view, float frame, int width, int height)

/// Draws a frame of a Lottie animation held in memory into tightly
/// packed RGBA8 pixels, fitted in `width` x `height`, without a widget.
/// Thread-safe.
/// Returns: The pixels, to release with Rpixels_free; NULL when the data is not a Lottie animation.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rlottie_render", ExactSpelling = true)>]
extern nativeint Rlottie_render(nativeint data, unativeint size, float frame, int width, int height)

/// Reads what a Lottie animation held in memory is: its size, its
/// frames per second and its frames. Each pointer may be NULL. Thread-safe.
/// Returns: R_FALSE when the data is not a Lottie animation.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rlottie_get_info", ExactSpelling = true)>]
extern int Rlottie_get_info(nativeint data, unativeint size, nativeint width, nativeint height, nativeint frame_rate, nativeint frame_count)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtext_input_set_text", ExactSpelling = true)>]
extern unit Rtext_input_set_text(uint32 text_input, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string text)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtext_input_get_text", ExactSpelling = true)>]
extern nativeint Rtext_input_get_text(uint32 text_input)

/// Dimmed text shown while the input is empty.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtext_input_set_placeholder", ExactSpelling = true)>]
extern unit Rtext_input_set_placeholder(uint32 text_input, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string text)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtext_input_set_password", ExactSpelling = true)>]
extern unit Rtext_input_set_password(uint32 text_input, int password)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtext_input_is_password", ExactSpelling = true)>]
extern int Rtext_input_is_password(uint32 text_input)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtext_input_is_read_only", ExactSpelling = true)>]
extern int Rtext_input_is_read_only(uint32 text_input)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtext_input_set_read_only", ExactSpelling = true)>]
extern unit Rtext_input_set_read_only(uint32 text_input, int read_only)

/// Maximum number of characters. 0 = no limit (default).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtext_input_set_max_length", ExactSpelling = true)>]
extern unit Rtext_input_set_max_length(uint32 text_input, int max_length)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtext_input_select_all", ExactSpelling = true)>]
extern unit Rtext_input_select_all(uint32 text_input)

/// What it holds: picks the on-screen keyboard on mobile. Default: R_TEXT_INPUT_TYPE_TEXT.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtext_input_set_input_type", ExactSpelling = true)>]
extern unit Rtext_input_set_input_type(uint32 text_input, TextInputType ``type``)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtext_input_get_input_type", ExactSpelling = true)>]
extern TextInputType Rtext_input_get_input_type(uint32 text_input)

/// The return key of the on-screen keyboard (Done, Next, Search...). Default: R_RETURN_KEY_DEFAULT.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtext_input_set_return_key", ExactSpelling = true)>]
extern unit Rtext_input_set_return_key(uint32 text_input, ReturnKey key)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtext_input_get_return_key", ExactSpelling = true)>]
extern ReturnKey Rtext_input_get_return_key(uint32 text_input)

/// Called on every edit.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtext_input_set_changed_callback", ExactSpelling = true)>]
extern unit Rtext_input_set_changed_callback(uint32 text_input, TextChangedCallback callback, nativeint user_data)

/// Called when Enter is pressed. This also fires the action of the widget.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtext_input_set_committed_callback", ExactSpelling = true)>]
extern unit Rtext_input_set_committed_callback(uint32 text_input, TextChangedCallback callback, nativeint user_data)

/// Underlines the misspelled words with a wavy line (R_COLOR_SPELLING);
/// a right click on one offers corrections (see SPELL CHECKING). Off by
/// default. A password is never checked.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtext_input_set_spell_check", ExactSpelling = true)>]
extern unit Rtext_input_set_spell_check(uint32 text_input, int enabled)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtext_input_get_spell_check", ExactSpelling = true)>]
extern int Rtext_input_get_spell_check(uint32 text_input)

/// Language of the spell checking ("en_US", "fr"...). NULL: the default (Rspell_set_language).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtext_input_set_spell_language", ExactSpelling = true)>]
extern unit Rtext_input_set_spell_language(uint32 text_input, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string language)

/// R_TRUE when the system has a spell checker that Raven can use.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rspell_is_supported", ExactSpelling = true)>]
extern int Rspell_is_supported()

/// The languages the checker has dictionaries for.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rspell_get_language_count", ExactSpelling = true)>]
extern int Rspell_get_language_count()

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rspell_get_language_at", ExactSpelling = true)>]
extern nativeint Rspell_get_language_at(int index)

/// The language used when a widget or a call gives none. NULL
/// follows the locale again.
/// Returns: R_FALSE when the checker has no dictionary for it (the default
/// of the system is then used).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rspell_set_language", ExactSpelling = true)>]
extern int Rspell_set_language([<MarshalAs(UnmanagedType.LPUTF8Str)>] string language)

/// The code of the language used by default, as the checker names it; "" when there is no checker.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rspell_get_language", ExactSpelling = true)>]
extern nativeint Rspell_get_language()

/// Checks a text. `language` NULL: the default.
/// Returns: The number of misspelled words, read with Rspell_get_misspelling.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rspell_check", ExactSpelling = true)>]
extern int Rspell_check([<MarshalAs(UnmanagedType.LPUTF8Str)>] string text, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string language)

/// A misspelled word found by the last Rspell_check: bytes [start, end) of its text.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rspell_get_misspelling", ExactSpelling = true)>]
extern int Rspell_get_misspelling(int index, nativeint start, nativeint ``end``)

/// Returns: The number of corrections for a word (best first), read with Rspell_get_suggestion.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rspell_suggest", ExactSpelling = true)>]
extern int Rspell_suggest([<MarshalAs(UnmanagedType.LPUTF8Str)>] string word, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string language)

/// A correction found by the last Rspell_suggest; valid until the next call.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rspell_get_suggestion", ExactSpelling = true)>]
extern nativeint Rspell_get_suggestion(int index)

/// Adds a word to the dictionary of the user, which the system keeps (with Hunspell alone: for the session).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rspell_learn", ExactSpelling = true)>]
extern unit Rspell_learn([<MarshalAs(UnmanagedType.LPUTF8Str)>] string word, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string language)

/// The word is no longer a misspelling, in every language, until the application quits.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rspell_ignore", ExactSpelling = true)>]
extern unit Rspell_ignore([<MarshalAs(UnmanagedType.LPUTF8Str)>] string word)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rspin_box_set_range", ExactSpelling = true)>]
extern unit Rspin_box_set_range(uint32 spin_box, float minimum, float maximum)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rspin_box_set_value", ExactSpelling = true)>]
extern unit Rspin_box_set_value(uint32 spin_box, float value)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rspin_box_get_value", ExactSpelling = true)>]
extern float Rspin_box_get_value(uint32 spin_box)

/// The range and the step (NULL for what is not wanted).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rspin_box_get_range", ExactSpelling = true)>]
extern unit Rspin_box_get_range(uint32 spin_box, nativeint minimum, nativeint maximum, nativeint step)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rspin_box_set_step", ExactSpelling = true)>]
extern unit Rspin_box_set_step(uint32 spin_box, float step)

/// Digits shown after the decimal point. Default: 2.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rspin_box_set_decimals", ExactSpelling = true)>]
extern unit Rspin_box_set_decimals(uint32 spin_box, int decimals)

/// Step buttons in the looks of Raven too: a down button at the left
/// end and an up button at the right end, the value between them (XML
/// `Buttons="True"`). A click steps once; holding a button repeats its step.
/// The platform looks (Windows, GNOME, macOS) always draw their own buttons.
/// Default: R_FALSE (drag to scrub, arrows / wheel to step).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rspin_box_set_buttons", ExactSpelling = true)>]
extern unit Rspin_box_set_buttons(uint32 spin_box, int buttons)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rspin_box_get_buttons", ExactSpelling = true)>]
extern int Rspin_box_get_buttons(uint32 spin_box)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rspin_box_set_changed_callback", ExactSpelling = true)>]
extern unit Rspin_box_set_changed_callback(uint32 spin_box, SpinBoxChangedCallback callback, nativeint user_data)

/// Returns: The index of the new item.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rcombo_box_add_item", ExactSpelling = true)>]
extern int Rcombo_box_add_item(uint32 combo_box, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string text)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rcombo_box_clear_items", ExactSpelling = true)>]
extern unit Rcombo_box_clear_items(uint32 combo_box)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rcombo_box_get_item_count", ExactSpelling = true)>]
extern int Rcombo_box_get_item_count(uint32 combo_box)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rcombo_box_get_item_text", ExactSpelling = true)>]
extern nativeint Rcombo_box_get_item_text(uint32 combo_box, int index)

/// Selects an item. -1 selects nothing.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rcombo_box_set_selected", ExactSpelling = true)>]
extern unit Rcombo_box_set_selected(uint32 combo_box, int index)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rcombo_box_get_selected", ExactSpelling = true)>]
extern int Rcombo_box_get_selected(uint32 combo_box)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rcombo_box_set_changed_callback", ExactSpelling = true)>]
extern unit Rcombo_box_set_changed_callback(uint32 combo_box, ComboBoxChangedCallback callback, nativeint user_data)

/// R_TRUE: the combo box is a text field with its list: the user
/// may type a text that is not one of the items (Editable="true"). The text
/// is Rcombo_box_get_text; choosing an item puts its text there. A typed
/// text equal to an item selects it, any other selects nothing (-1).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rcombo_box_set_editable", ExactSpelling = true)>]
extern unit Rcombo_box_set_editable(uint32 combo_box, int editable)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rcombo_box_is_editable", ExactSpelling = true)>]
extern int Rcombo_box_is_editable(uint32 combo_box)

/// R_TRUE: typing in the combo box filters its list (Searchable="true"):
/// the items that contain what was typed, without regard to case or
/// accents ("zoe" finds "Zoë", "sao" finds "São Paulo"), or a row saying that nothing
/// matches. Up and Down move in the list, Enter chooses, Escape closes it.
/// A searchable combo box that is not editable comes back to the item
/// chosen when nothing is.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rcombo_box_set_searchable", ExactSpelling = true)>]
extern unit Rcombo_box_set_searchable(uint32 combo_box, int searchable)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rcombo_box_is_searchable", ExactSpelling = true)>]
extern int Rcombo_box_is_searchable(uint32 combo_box)

/// The text shown: what was typed in an editable combo box, else the text of the selected item ("" for none).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rcombo_box_get_text", ExactSpelling = true)>]
extern nativeint Rcombo_box_get_text(uint32 combo_box)

/// Editable combo box: sets the text of the field (the item equal to it is selected); otherwise selects the item with this text.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rcombo_box_set_text", ExactSpelling = true)>]
extern unit Rcombo_box_set_text(uint32 combo_box, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string text)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rcombo_box_set_text_changed_callback", ExactSpelling = true)>]
extern unit Rcombo_box_set_text_changed_callback(uint32 combo_box, ComboBoxTextCallback callback, nativeint user_data)

/// Opens (R_TRUE) or closes the list.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rcombo_box_set_open", ExactSpelling = true)>]
extern unit Rcombo_box_set_open(uint32 combo_box, int ``open``)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rcombo_box_is_open", ExactSpelling = true)>]
extern int Rcombo_box_is_open(uint32 combo_box)

/// R_HORIZONTAL draws a horizontal line (default).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rseparator_set_orientation", ExactSpelling = true)>]
extern unit Rseparator_set_orientation(uint32 separator, Orientation orientation)

/// Returns: The index of the new item.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rlist_view_add_item", ExactSpelling = true)>]
extern int Rlist_view_add_item(uint32 list_view, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string text)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rlist_view_set_item_text", ExactSpelling = true)>]
extern unit Rlist_view_set_item_text(uint32 list_view, int index, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string text)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rlist_view_get_item_text", ExactSpelling = true)>]
extern nativeint Rlist_view_get_item_text(uint32 list_view, int index)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rlist_view_remove_item", ExactSpelling = true)>]
extern unit Rlist_view_remove_item(uint32 list_view, int index)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rlist_view_clear_items", ExactSpelling = true)>]
extern unit Rlist_view_clear_items(uint32 list_view)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rlist_view_get_item_count", ExactSpelling = true)>]
extern int Rlist_view_get_item_count(uint32 list_view)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rlist_view_set_virtual_items", ExactSpelling = true)>]
extern unit Rlist_view_set_virtual_items(uint32 list_view, int count, ListItemTextCallback callback, nativeint user_data)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rlist_view_set_item_color_callback", ExactSpelling = true)>]
extern unit Rlist_view_set_item_color_callback(uint32 list_view, ListItemColorCallback callback, nativeint user_data)

/// Selects a row. -1 selects nothing.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rlist_view_set_selected", ExactSpelling = true)>]
extern unit Rlist_view_set_selected(uint32 list_view, int index)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rlist_view_get_selected", ExactSpelling = true)>]
extern int Rlist_view_get_selected(uint32 list_view)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rlist_view_scroll_to_item", ExactSpelling = true)>]
extern unit Rlist_view_scroll_to_item(uint32 list_view, int index)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rlist_view_set_selection_changed_callback", ExactSpelling = true)>]
extern unit Rlist_view_set_selection_changed_callback(uint32 list_view, ListEventCallback callback, nativeint user_data)

/// Called on double click or Enter. This also fires the action of the widget.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rlist_view_set_activated_callback", ExactSpelling = true)>]
extern unit Rlist_view_set_activated_callback(uint32 list_view, ListEventCallback callback, nativeint user_data)

/// Adds an item.
/// parent_item Item to add under, or R_INVALID_ID for a top-level item.
/// Returns: The handle of the new item.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtree_view_add_item", ExactSpelling = true)>]
extern uint32 Rtree_view_add_item(uint32 tree_view, uint32 parent_item, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string text)

/// Deletes an item and its descendants.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtree_item_destroy", ExactSpelling = true)>]
extern unit Rtree_item_destroy(uint32 item)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtree_view_clear_items", ExactSpelling = true)>]
extern unit Rtree_view_clear_items(uint32 tree_view)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtree_item_is_valid", ExactSpelling = true)>]
extern int Rtree_item_is_valid(uint32 item)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtree_item_set_text", ExactSpelling = true)>]
extern unit Rtree_item_set_text(uint32 item, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string text)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtree_item_get_text", ExactSpelling = true)>]
extern nativeint Rtree_item_get_text(uint32 item)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtree_item_set_expanded", ExactSpelling = true)>]
extern unit Rtree_item_set_expanded(uint32 item, int expanded)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtree_item_is_expanded", ExactSpelling = true)>]
extern int Rtree_item_is_expanded(uint32 item)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtree_item_set_user_handle", ExactSpelling = true)>]
extern unit Rtree_item_set_user_handle(uint32 item, nativeint handle)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtree_item_get_user_handle", ExactSpelling = true)>]
extern nativeint Rtree_item_get_user_handle(uint32 item)

/// Top-level items of a tree.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtree_view_get_item_count", ExactSpelling = true)>]
extern int Rtree_view_get_item_count(uint32 tree_view)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtree_view_get_item", ExactSpelling = true)>]
extern uint32 Rtree_view_get_item(uint32 tree_view, int index)

/// Returns: The parent item, or R_INVALID_ID for a top-level item.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtree_item_get_parent", ExactSpelling = true)>]
extern uint32 Rtree_item_get_parent(uint32 item)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtree_item_get_child_count", ExactSpelling = true)>]
extern int Rtree_item_get_child_count(uint32 item)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtree_item_get_child", ExactSpelling = true)>]
extern uint32 Rtree_item_get_child(uint32 item, int index)

/// Selects an item. R_INVALID_ID selects nothing.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtree_view_set_selected_item", ExactSpelling = true)>]
extern unit Rtree_view_set_selected_item(uint32 tree_view, uint32 item)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtree_view_get_selected_item", ExactSpelling = true)>]
extern uint32 Rtree_view_get_selected_item(uint32 tree_view)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtree_view_set_selection_changed_callback", ExactSpelling = true)>]
extern unit Rtree_view_set_selection_changed_callback(uint32 tree_view, TreeEventCallback callback, nativeint user_data)

/// Called on double click or Enter. This also fires the action of the widget.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtree_view_set_activated_callback", ExactSpelling = true)>]
extern unit Rtree_view_set_activated_callback(uint32 tree_view, TreeEventCallback callback, nativeint user_data)

/// Icon drawn before the text of the item (a region u0,v0,u1,v1 of the texture). R_INVALID_ID removes it.
/// An SVG in currentColor (Ricon_get) takes the color of the text. XML: Icon on an Item.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtree_item_set_icon", ExactSpelling = true)>]
extern unit Rtree_item_set_icon(uint32 item, uint32 texture, float32 u0, float32 v0, float32 u1, float32 v1)

/// Color of the text of the item; alpha 0 goes back to the theme.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtree_item_set_text_color", ExactSpelling = true)>]
extern unit Rtree_item_set_text_color(uint32 item, float32 r, float32 g, float32 b, float32 a)

/// Several items can be selected: Ctrl + click adds or removes one,
/// Shift + click selects a range. The selection callback receives the item
/// clicked last (the primary one, Rtree_view_get_selected_item).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtree_view_set_multi_select", ExactSpelling = true)>]
extern unit Rtree_view_set_multi_select(uint32 tree_view, int enabled)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtree_item_set_selected", ExactSpelling = true)>]
extern unit Rtree_item_set_selected(uint32 item, int selected)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtree_item_is_selected", ExactSpelling = true)>]
extern int Rtree_item_is_selected(uint32 item)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtree_view_clear_selection", ExactSpelling = true)>]
extern unit Rtree_view_clear_selection(uint32 tree_view)

/// Selected items, top to bottom.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtree_view_get_selection_count", ExactSpelling = true)>]
extern int Rtree_view_get_selection_count(uint32 tree_view)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtree_view_get_selection", ExactSpelling = true)>]
extern uint32 Rtree_view_get_selection(uint32 tree_view, int index)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtree_view_scroll_to_item", ExactSpelling = true)>]
extern unit Rtree_view_scroll_to_item(uint32 tree_view, uint32 item)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtree_view_set_context_callback", ExactSpelling = true)>]
extern unit Rtree_view_set_context_callback(uint32 tree_view, TreeContextCallback callback, nativeint user_data)

/// Items can be dragged: the selection is given to Rdrag_begin with
/// this type and, as data, the handles of the items in decimal separated
/// by spaces. NULL: no drag (default).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtree_view_set_drag_type", ExactSpelling = true)>]
extern unit Rtree_view_set_drag_type(uint32 tree_view, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string ``type``)

/// Item at a point relative to the tree (drop callbacks give local_x, local_y), or R_INVALID_ID.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtree_view_get_item_at", ExactSpelling = true)>]
extern uint32 Rtree_view_get_item_at(uint32 tree_view, float32 local_x, float32 local_y)

/// Highlights where a drop would go: an item, or the whole tree (`whole_tree`). R_INVALID_ID, 0 removes it.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtree_view_set_drop_highlight", ExactSpelling = true)>]
extern unit Rtree_view_set_drop_highlight(uint32 tree_view, uint32 item, int whole_tree)

/// The menu bar of the system. On macOS, the first MenuBar of a
/// window is shown in the bar at the top of the screen while the window is
/// the active one, after the menu of the application (About, Hide, Quit);
/// it then takes no room in the window. Its shortcuts are those of the
/// system: R_MOD_SUPER is Command, R_MOD_CTRL is Control. Elsewhere it is
/// drawn in the window. On by default; R_FALSE keeps it in the window
/// everywhere. In XML: &lt;MenuBar Native="false"&gt;.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rmenu_bar_set_native", ExactSpelling = true)>]
extern unit Rmenu_bar_set_native(uint32 menu_bar, int native)

/// Returns: R_TRUE while the menu bar is shown by the system instead of the window.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rmenu_bar_is_native", ExactSpelling = true)>]
extern int Rmenu_bar_is_native(uint32 menu_bar)

/// Creates a menu inside a menu bar or as a sub-menu of another menu.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rmenu_add_menu", ExactSpelling = true)>]
extern uint32 Rmenu_add_menu(uint32 menu_bar_or_menu, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string title)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rmenu_set_title", ExactSpelling = true)>]
extern unit Rmenu_set_title(uint32 menu, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string title)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rmenu_add_item", ExactSpelling = true)>]
extern uint32 Rmenu_add_item(uint32 menu, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string text)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rmenu_add_separator", ExactSpelling = true)>]
extern uint32 Rmenu_add_separator(uint32 menu)

/// A noninteractive caption row, skipped by keyboard navigation.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rmenu_add_header", ExactSpelling = true)>]
extern uint32 Rmenu_add_header(uint32 menu, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string text)

/// A vertical divider between titles of an in-window MenuBar. Ignored by native macOS bars.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rmenu_bar_add_divider", ExactSpelling = true)>]
extern uint32 Rmenu_bar_add_divider(uint32 menu_bar)

/// Title color in an in-window bar; alpha 0 restores the theme. Ignored by native macOS bars.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rmenu_set_title_color", ExactSpelling = true)>]
extern unit Rmenu_set_title_color(uint32 menu, float32 r, float32 g, float32 b, float32 a)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rmenu_item_set_text", ExactSpelling = true)>]
extern unit Rmenu_item_set_text(uint32 item, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string text)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rmenu_item_get_text", ExactSpelling = true)>]
extern nativeint Rmenu_item_get_text(uint32 item)

/// Shows a shortcut next to the item and triggers the item when the
/// keys are pressed in the window of its menu bar.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rmenu_item_set_shortcut", ExactSpelling = true)>]
extern unit Rmenu_item_set_shortcut(uint32 item, Key key, uint32 modifiers)

/// Display-only shortcut hint; copied, never binds a key. Overrides
/// the formatted shortcut without changing its binding. NULL restores the
/// formatted shortcut; an empty string hides it. XML: ShortcutText.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rmenu_item_set_shortcut_text", ExactSpelling = true)>]
extern unit Rmenu_item_set_shortcut_text(uint32 item, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string text)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rmenu_item_set_checkable", ExactSpelling = true)>]
extern unit Rmenu_item_set_checkable(uint32 item, int checkable)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rmenu_item_set_checked", ExactSpelling = true)>]
extern unit Rmenu_item_set_checked(uint32 item, int ``checked``)

/// Icon drawn before the text of a menu item (after the check mark column).
/// texture R_INVALID_ID removes it. u0, v0, u1, v1 : region of the texture.
/// tint    R_TRUE: the texture is a mask drawn in the text color (monochrome icons).
///                An SVG in currentColor (Ricon_get) always is. XML: Icon.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rmenu_item_set_icon", ExactSpelling = true)>]
extern unit Rmenu_item_set_icon(uint32 item, uint32 texture, float32 u0, float32 v0, float32 u1, float32 v1, int tint)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rmenu_item_is_checked", ExactSpelling = true)>]
extern int Rmenu_item_is_checked(uint32 item)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rmenu_item_set_clicked_callback", ExactSpelling = true)>]
extern unit Rmenu_item_set_clicked_callback(uint32 item, MenuItemClickedCallback callback, nativeint user_data)

/// Opens a menu as a popup at a position of the window (logical units).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rmenu_open", ExactSpelling = true)>]
extern unit Rmenu_open(uint32 menu, uint32 window, float32 x, float32 y)

/// Closes every open menu and popup of the window.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwindow_close_popups", ExactSpelling = true)>]
extern unit Rwindow_close_popups(uint32 window)

/// Gives the tiles: `count` of them, described by `callback`. The selection is cleared.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtile_view_set_items", ExactSpelling = true)>]
extern unit Rtile_view_set_items(uint32 tile_view, int count, TileItemCallback callback, nativeint user_data)

/// Draws the tiles again (their description changed, not their number).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtile_view_refresh", ExactSpelling = true)>]
extern unit Rtile_view_refresh(uint32 tile_view)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtile_view_get_count", ExactSpelling = true)>]
extern int Rtile_view_get_count(uint32 tile_view)

/// Size of a tile (its name included) and of its icon. Default 112 x 112, icon 64.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtile_view_set_tile_size", ExactSpelling = true)>]
extern unit Rtile_view_set_tile_size(uint32 tile_view, float32 width, float32 height, float32 icon_size)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtile_view_set_empty_text", ExactSpelling = true)>]
extern unit Rtile_view_set_empty_text(uint32 tile_view, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string text)

/// Layout="Rows": width of the box the icon is drawn in (its height is the
/// icon size), for icons that are not square; 0 = square (default). XML: IconWidth.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtile_view_set_icon_width", ExactSpelling = true)>]
extern unit Rtile_view_set_icon_width(uint32 tile_view, float32 width)

/// `count` sections, described by `callback`, all unfolded. Rtile_view_set_items removes them: give them after the tiles.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtile_view_set_sections", ExactSpelling = true)>]
extern unit Rtile_view_set_sections(uint32 tile_view, int count, TileSectionCallback callback, nativeint user_data)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtile_view_get_section_count", ExactSpelling = true)>]
extern int Rtile_view_get_section_count(uint32 tile_view)

/// The section of a tile, or -1 (before the first section).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtile_view_get_section_of", ExactSpelling = true)>]
extern int Rtile_view_get_section_of(uint32 tile_view, int index)

/// Folds or unfolds a section (the toggled callback is not called).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtile_view_set_section_folded", ExactSpelling = true)>]
extern unit Rtile_view_set_section_folded(uint32 tile_view, int section, int folded)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtile_view_is_section_folded", ExactSpelling = true)>]
extern int Rtile_view_is_section_folded(uint32 tile_view, int section)

/// The section whose header is at a point relative to the widget, or -1.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtile_view_get_section_at", ExactSpelling = true)>]
extern int Rtile_view_get_section_at(uint32 tile_view, float32 local_x, float32 local_y)

/// Called when the user folds or unfolds a section (`index`: the section).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtile_view_set_section_toggled_callback", ExactSpelling = true)>]
extern unit Rtile_view_set_section_toggled_callback(uint32 tile_view, TileEventCallback callback, nativeint user_data)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtile_view_set_selected", ExactSpelling = true)>]
extern unit Rtile_view_set_selected(uint32 tile_view, int index, int selected)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtile_view_is_selected", ExactSpelling = true)>]
extern int Rtile_view_is_selected(uint32 tile_view, int index)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtile_view_clear_selection", ExactSpelling = true)>]
extern unit Rtile_view_clear_selection(uint32 tile_view)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtile_view_select_only", ExactSpelling = true)>]
extern unit Rtile_view_select_only(uint32 tile_view, int index)

/// The tile clicked last, or -1.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtile_view_get_current", ExactSpelling = true)>]
extern int Rtile_view_get_current(uint32 tile_view)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtile_view_get_selection_count", ExactSpelling = true)>]
extern int Rtile_view_get_selection_count(uint32 tile_view)

/// Index of the nth selected tile, in order.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtile_view_get_selection", ExactSpelling = true)>]
extern int Rtile_view_get_selection(uint32 tile_view, int nth)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtile_view_scroll_to", ExactSpelling = true)>]
extern unit Rtile_view_scroll_to(uint32 tile_view, int index)

/// Tile at a point relative to the widget (drop callbacks give local_x, local_y), or -1.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtile_view_get_item_at", ExactSpelling = true)>]
extern int Rtile_view_get_item_at(uint32 tile_view, float32 local_x, float32 local_y)

/// Highlights the tile a drop would go to; -1 removes it.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtile_view_set_drop_highlight", ExactSpelling = true)>]
extern unit Rtile_view_set_drop_highlight(uint32 tile_view, int index)

/// Tiles can be dragged: the selected tiles are given to Rdrag_begin
/// with this type and, as data, their indices separated by spaces.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtile_view_set_drag_type", ExactSpelling = true)>]
extern unit Rtile_view_set_drag_type(uint32 tile_view, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string ``type``)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtile_view_set_drag_data_callback", ExactSpelling = true)>]
extern unit Rtile_view_set_drag_data_callback(uint32 tile_view, TileDragDataCallback callback, nativeint user_data)

/// Tiles can be dragged out of the window, to other applications:
/// when the user starts dragging the selected tiles (`index` is the one
/// under the pointer), the callback gives their data by calling
/// Rdrag_begin_external (the pictures, the files they stand for...), and
/// Rdrag_set_image. With a drag type too (Rtile_view_set_drag_type), the
/// drag first goes to the drop targets of the window and only leaves it
/// with the pointer. NULL: the tiles stay in the application (default).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtile_view_set_drag_out_callback", ExactSpelling = true)>]
extern unit Rtile_view_set_drag_out_callback(uint32 tile_view, TileEventCallback callback, nativeint user_data)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtile_view_set_selection_changed_callback", ExactSpelling = true)>]
extern unit Rtile_view_set_selection_changed_callback(uint32 tile_view, TileEventCallback callback, nativeint user_data)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtile_view_set_activated_callback", ExactSpelling = true)>]
extern unit Rtile_view_set_activated_callback(uint32 tile_view, TileEventCallback callback, nativeint user_data)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtile_view_set_context_callback", ExactSpelling = true)>]
extern unit Rtile_view_set_context_callback(uint32 tile_view, TileContextCallback callback, nativeint user_data)

/// Adds a column.
/// width Width in logical units; 0 or less gives the default (120).
/// Returns: The index of the column. The stored rows get an empty cell in it.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtable_add_column", ExactSpelling = true)>]
extern int Rtable_add_column(uint32 table, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string header, float32 width)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtable_get_column_count", ExactSpelling = true)>]
extern int Rtable_get_column_count(uint32 table)

/// Removes the columns and the stored rows.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtable_clear_columns", ExactSpelling = true)>]
extern unit Rtable_clear_columns(uint32 table)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtable_set_column_header", ExactSpelling = true)>]
extern unit Rtable_set_column_header(uint32 table, int column, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string header)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtable_get_column_header", ExactSpelling = true)>]
extern nativeint Rtable_get_column_header(uint32 table, int column)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtable_set_column_width", ExactSpelling = true)>]
extern unit Rtable_set_column_width(uint32 table, int column, float32 width)

/// The width the column has on screen (a filling column takes more than its width).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtable_get_column_width", ExactSpelling = true)>]
extern float32 Rtable_get_column_width(uint32 table, int column)

/// &gt; 0: the column takes this share of the room the others leave; 0: its width only.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtable_set_column_fill", ExactSpelling = true)>]
extern unit Rtable_set_column_fill(uint32 table, int column, float32 fill)

/// R_FALSE: a click on the header does not sort (default R_TRUE).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtable_set_column_sortable", ExactSpelling = true)>]
extern unit Rtable_set_column_sortable(uint32 table, int column, int sortable)

/// Where the texts sit in the cells: 0 left, 0.5 center, 1 right.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtable_set_column_align", ExactSpelling = true)>]
extern unit Rtable_set_column_align(uint32 table, int column, float32 align)

/// Adds a row.
/// cells The texts of the cells, separated by '|' ("Ada|36|London"),
///              or NULL for an empty row; Rtable_set_cell gives a text holding a '|'.
/// Returns: The index of the row.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtable_add_row", ExactSpelling = true)>]
extern int Rtable_add_row(uint32 table, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string cells)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtable_set_cell", ExactSpelling = true)>]
extern unit Rtable_set_cell(uint32 table, int row, int column, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string text)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtable_get_cell", ExactSpelling = true)>]
extern nativeint Rtable_get_cell(uint32 table, int row, int column)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtable_remove_row", ExactSpelling = true)>]
extern unit Rtable_remove_row(uint32 table, int row)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtable_clear_rows", ExactSpelling = true)>]
extern unit Rtable_clear_rows(uint32 table)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtable_get_row_count", ExactSpelling = true)>]
extern int Rtable_get_row_count(uint32 table)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtable_set_virtual_rows", ExactSpelling = true)>]
extern unit Rtable_set_virtual_rows(uint32 table, int count, TableCellTextCallback callback, nativeint user_data)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtable_set_cell_color_callback", ExactSpelling = true)>]
extern unit Rtable_set_cell_color_callback(uint32 table, TableCellColorCallback callback, nativeint user_data)

/// Stored rows: a fixed text color; column -1 colors the row; cells override it.
/// Alpha 0 restores the inherited/theme color. A color from the cell color callback wins over it.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtable_set_cell_text_color", ExactSpelling = true)>]
extern unit Rtable_set_cell_text_color(uint32 table, int row, int column, float32 r, float32 g, float32 b, float32 a)

/// Opt into Ctrl/Cmd toggles and Shift ranges; single selection is the default. Same as Rtable_set_selection_mode(MULTIPLE or SINGLE).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtable_set_multi_select", ExactSpelling = true)>]
extern unit Rtable_set_multi_select(uint32 table, int enabled)

/// Single (default), multiple or no selection (SelectionMode="Multiple" in XML).
/// Going to single keeps the selected row, going to none clears the selection.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtable_set_selection_mode", ExactSpelling = true)>]
extern unit Rtable_set_selection_mode(uint32 table, TableSelectionMode mode)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtable_get_selection_mode", ExactSpelling = true)>]
extern TableSelectionMode Rtable_get_selection_mode(uint32 table)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtable_set_row_selected", ExactSpelling = true)>]
extern unit Rtable_set_row_selected(uint32 table, int row, int selected)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtable_is_row_selected", ExactSpelling = true)>]
extern int Rtable_is_row_selected(uint32 table, int row)

/// Selects (`selected` R_TRUE) or deselects the rows first..last, both
/// included, keeping the others: multiple selection only (in single
/// selection, selecting a range selects `last`).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtable_select_range", ExactSpelling = true)>]
extern unit Rtable_select_range(uint32 table, int first, int last, int selected)

/// Multiple selection: selects every row (Ctrl/Cmd+A). Nothing in the other modes.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtable_select_all", ExactSpelling = true)>]
extern unit Rtable_select_all(uint32 table)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtable_clear_selection", ExactSpelling = true)>]
extern unit Rtable_clear_selection(uint32 table)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtable_get_selection_count", ExactSpelling = true)>]
extern int Rtable_get_selection_count(uint32 table)

/// Selected row at index, top to bottom; -1 outside the selection.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtable_get_selection", ExactSpelling = true)>]
extern int Rtable_get_selection(uint32 table, int index)

/// The selection as runs of consecutive rows, top to bottom: the
/// fast way to go through a large selection (select all of a million rows
/// is one range).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtable_get_selection_range_count", ExactSpelling = true)>]
extern int Rtable_get_selection_range_count(uint32 table)

/// The rows first..last (both included) of a range of the selection. Returns: R_FALSE outside the ranges.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtable_get_selection_range", ExactSpelling = true)>]
extern int Rtable_get_selection_range(uint32 table, int index, nativeint first, nativeint last)

/// Replaces the selection with one row. -1 selects nothing, including in multi-select mode.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtable_set_selected", ExactSpelling = true)>]
extern unit Rtable_set_selected(uint32 table, int row)

/// The selected row (-1: none). In multiple selection, the one
/// selected last, or else the first one; the selection changed callback
/// receives it.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtable_get_selected", ExactSpelling = true)>]
extern int Rtable_get_selected(uint32 table)

/// The row the keyboard is on: the selected row in single
/// selection; in multiple selection the row last clicked or reached with
/// the arrows, which Space toggles (it may be unselected). -1: none.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtable_get_current_row", ExactSpelling = true)>]
extern int Rtable_get_current_row(uint32 table)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtable_scroll_to_row", ExactSpelling = true)>]
extern unit Rtable_scroll_to_row(uint32 table, int row)

/// Sorts by a column (stored rows are moved); -1 shows no sorted column.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtable_sort", ExactSpelling = true)>]
extern unit Rtable_sort(uint32 table, int column, int descending)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtable_get_sort_column", ExactSpelling = true)>]
extern int Rtable_get_sort_column(uint32 table)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtable_is_sort_descending", ExactSpelling = true)>]
extern int Rtable_is_sort_descending(uint32 table)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtable_set_header_visible", ExactSpelling = true)>]
extern unit Rtable_set_header_visible(uint32 table, int visible)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtable_set_grid_lines", ExactSpelling = true)>]
extern unit Rtable_set_grid_lines(uint32 table, int visible)

/// Every other row a little darker.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtable_set_striped", ExactSpelling = true)>]
extern unit Rtable_set_striped(uint32 table, int striped)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtable_set_selection_changed_callback", ExactSpelling = true)>]
extern unit Rtable_set_selection_changed_callback(uint32 table, TableEventCallback callback, nativeint user_data)

/// Called on double click or Enter. This also fires the action of the widget.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtable_set_activated_callback", ExactSpelling = true)>]
extern unit Rtable_set_activated_callback(uint32 table, TableEventCallback callback, nativeint user_data)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtable_set_sort_callback", ExactSpelling = true)>]
extern unit Rtable_set_sort_callback(uint32 table, TableSortCallback callback, nativeint user_data)

/// R_TRUE: the cells of the column are edited in place by the user (default R_FALSE).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtable_set_column_editable", ExactSpelling = true)>]
extern unit Rtable_set_column_editable(uint32 table, int column, int editable)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtable_is_column_editable", ExactSpelling = true)>]
extern int Rtable_is_column_editable(uint32 table, int column)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtable_set_cell_edited_callback", ExactSpelling = true)>]
extern unit Rtable_set_cell_edited_callback(uint32 table, TableCellEditedCallback callback, nativeint user_data)

/// Opens the editor on a cell, its text selected, as F2 does (the
/// row is selected and scrolled into view). Any column can be edited this
/// way, editable or not. Returns: R_TRUE when the editor is open.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtable_edit_cell", ExactSpelling = true)>]
extern int Rtable_edit_cell(uint32 table, int row, int column)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtable_is_editing", ExactSpelling = true)>]
extern int Rtable_is_editing(uint32 table)

/// Closes the editor: `commit` R_TRUE keeps the text (through the
/// cell edited callback), R_FALSE forgets it. Returns: R_FALSE when the text
/// was refused (the editor then stays open), R_TRUE otherwise.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtable_end_edit", ExactSpelling = true)>]
extern int Rtable_end_edit(uint32 table, int commit)

/// The first `count` columns stay in place when the table scrolls
/// sideways; a thin shadow marks where the others pass under them. 0 (the
/// default): every column scrolls.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtable_set_frozen_columns", ExactSpelling = true)>]
extern unit Rtable_set_frozen_columns(uint32 table, int count)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtable_get_frozen_columns", ExactSpelling = true)>]
extern int Rtable_get_frozen_columns(uint32 table)

/// Text (default), check box or progress bar: how the cells of the
/// column are drawn from their texts. A check column is made editable (the
/// user toggles it; Rtable_set_column_editable(R_FALSE) after this shows it
/// only) and centered. For anything else, a cell color callback and the
/// texts are what the table offers: it draws no other widget in its cells.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtable_set_column_kind", ExactSpelling = true)>]
extern unit Rtable_set_column_kind(uint32 table, int column, TableColumnKind kind)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtable_get_column_kind", ExactSpelling = true)>]
extern TableColumnKind Rtable_get_column_kind(uint32 table, int column)

/// A cell of a check column: R_TRUE when its text is "1", "true" or "yes". Any cell can be asked.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtable_is_cell_checked", ExactSpelling = true)>]
extern int Rtable_is_cell_checked(uint32 table, int row, int column)

/// Stored rows: writes "1" or "0" in the cell (no callback is called).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtable_set_cell_checked", ExactSpelling = true)>]
extern unit Rtable_set_cell_checked(uint32 table, int row, int column, int ``checked``)

/// Adds a node at the end of the children of `parent` (0: the top
/// level), with its cells separated by '|' as in Rtable_add_row (NULL:
/// empty). Returns: The number naming the node (&gt; 0), or 0 on error.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtree_table_add_node", ExactSpelling = true)>]
extern int Rtree_table_add_node(uint32 tree_table, int parent, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string cells)

/// Adds a node among the children of `parent` at `index` (from 0; -1 or past the end: last).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtree_table_insert_node", ExactSpelling = true)>]
extern int Rtree_table_insert_node(uint32 tree_table, int parent, int index, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string cells)

/// Removes a node and every node under it.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtree_table_remove_node", ExactSpelling = true)>]
extern unit Rtree_table_remove_node(uint32 tree_table, int node)

/// Moves a node, with its subtree, among the children of `parent` at
/// `index` (-1: last). A node cannot go under itself. Returns: R_TRUE when moved.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtree_table_move_node", ExactSpelling = true)>]
extern int Rtree_table_move_node(uint32 tree_table, int node, int parent, int index)

/// R_TRUE for a node of the tree table (0, the root, included). Virtual: a node expanded or shown.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtree_table_is_node_valid", ExactSpelling = true)>]
extern int Rtree_table_is_node_valid(uint32 tree_table, int node)

/// Stored nodes, shown or not (the root not counted).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtree_table_get_node_count", ExactSpelling = true)>]
extern int Rtree_table_get_node_count(uint32 tree_table)

/// The parent of a node (0 at the top level), -1 for none. Virtual: of a node expanded or shown.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtree_table_get_parent", ExactSpelling = true)>]
extern int Rtree_table_get_parent(uint32 tree_table, int node)

/// Children of a node (0: the top-level nodes). Virtual: asks the application.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtree_table_get_child_count", ExactSpelling = true)>]
extern int Rtree_table_get_child_count(uint32 tree_table, int node)

/// The child of a node at `index`, or 0. Virtual: asks the application.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtree_table_get_child", ExactSpelling = true)>]
extern int Rtree_table_get_child(uint32 tree_table, int node, int index)

/// Level of a node: 0 at the top, -1 for none. Virtual: of a node expanded or shown.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtree_table_get_depth", ExactSpelling = true)>]
extern int Rtree_table_get_depth(uint32 tree_table, int node)

/// The text of a cell of a stored node, shown or not.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtree_table_set_node_cell", ExactSpelling = true)>]
extern unit Rtree_table_set_node_cell(uint32 tree_table, int node, int column, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string text)

/// The text of a cell of a node (virtual: asks the application). "" for none.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtree_table_get_node_cell", ExactSpelling = true)>]
extern nativeint Rtree_table_get_node_cell(uint32 tree_table, int node, int column)

/// An icon before the text of the first column (Ricon_get("folder"), any texture), R_INVALID_ID for none.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtree_table_set_node_icon", ExactSpelling = true)>]
extern unit Rtree_table_set_node_icon(uint32 tree_table, int node, uint32 texture)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtree_table_get_node_icon", ExactSpelling = true)>]
extern uint32 Rtree_table_get_node_icon(uint32 tree_table, int node)

/// A stored node shows a chevron before it has children
/// (HasChildren="true"): opening it calls the expanded callback, where the
/// application adds them (now, or later when they are loaded).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtree_table_set_node_has_children", ExactSpelling = true)>]
extern unit Rtree_table_set_node_has_children(uint32 tree_table, int node, int has_children)

/// Opens or closes a node (a node inside a closed one keeps the state it is given).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtree_table_set_expanded", ExactSpelling = true)>]
extern unit Rtree_table_set_expanded(uint32 tree_table, int node, int expanded)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtree_table_is_expanded", ExactSpelling = true)>]
extern int Rtree_table_is_expanded(uint32 tree_table, int node)

/// Opens a node and every node under it (0: the whole tree). Virtual: asks for every node under it.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtree_table_expand_all", ExactSpelling = true)>]
extern unit Rtree_table_expand_all(uint32 tree_table, int node)

/// Closes a node and every node under it (0: the whole tree).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtree_table_collapse_all", ExactSpelling = true)>]
extern unit Rtree_table_collapse_all(uint32 tree_table, int node)

/// The node shown at a row, 0 for none.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtree_table_get_row_node", ExactSpelling = true)>]
extern int Rtree_table_get_row_node(uint32 tree_table, int row)

/// The row a node is shown at, -1 when it is inside a closed node (or does not exist).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtree_table_get_node_row", ExactSpelling = true)>]
extern int Rtree_table_get_node_row(uint32 tree_table, int node)

/// Opens the parents of a stored node and scrolls to it.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtree_table_reveal_node", ExactSpelling = true)>]
extern unit Rtree_table_reveal_node(uint32 tree_table, int node)

/// Reveals a node and makes it the selection (0: none); the selection callback is not called.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtree_table_select_node", ExactSpelling = true)>]
extern unit Rtree_table_select_node(uint32 tree_table, int node)

/// The node of the selected row (the last one clicked in multiple selection), 0 for none.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtree_table_get_selected_node", ExactSpelling = true)>]
extern int Rtree_table_get_selected_node(uint32 tree_table)

/// Called when the user or the application opens or closes a node (lazy loading).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtree_table_set_expanded_callback", ExactSpelling = true)>]
extern unit Rtree_table_set_expanded_callback(uint32 tree_table, TreeTableExpandCallback callback, nativeint user_data)

/// Makes the tree virtual: the stored nodes are removed and the
/// application gives the tree with the callbacks, asked for the rows
/// drawn only. `has_children` may be NULL (the count is asked then).
/// `child_count` NULL makes the tree stored again, empty.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtree_table_set_virtual", ExactSpelling = true)>]
extern unit Rtree_table_set_virtual(uint32 tree_table, TreeTableChildCountCallback child_count, TreeTableChildCallback child, TreeTableHasChildrenCallback has_children, TreeTableNodeTextCallback cell_text, nativeint user_data)

/// Virtual tree: the icons of the nodes.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtree_table_set_icon_callback", ExactSpelling = true)>]
extern unit Rtree_table_set_icon_callback(uint32 tree_table, TreeTableNodeIconCallback callback, nativeint user_data)

/// Virtual tree: the children of `node` changed (0: anything, after a
/// sort for instance). Their counts are asked again; the nodes that were
/// open stay open, found again by their numbers.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtree_table_refresh", ExactSpelling = true)>]
extern unit Rtree_table_refresh(uint32 tree_table, int node)

/// Vertical lines that join the children of a node (GuideLines="true").
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtree_table_set_guide_lines", ExactSpelling = true)>]
extern unit Rtree_table_set_guide_lines(uint32 tree_table, int visible)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtree_table_get_guide_lines", ExactSpelling = true)>]
extern int Rtree_table_get_guide_lines(uint32 tree_table)

/// Typing the first letters of a name goes to it (TypeSearch, on by default).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtree_table_set_type_search", ExactSpelling = true)>]
extern unit Rtree_table_set_type_search(uint32 tree_table, int enabled)

/// Sets the date (today when the picker is created). An invalid date is refused.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rdate_picker_set_date", ExactSpelling = true)>]
extern unit Rdate_picker_set_date(uint32 date_picker, int year, int month, int day)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rdate_picker_get_date", ExactSpelling = true)>]
extern unit Rdate_picker_get_date(uint32 date_picker, nativeint year, nativeint month, nativeint day)

/// The earliest and the latest dates that can be chosen; 0 for year leaves that side open.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rdate_picker_set_range", ExactSpelling = true)>]
extern unit Rdate_picker_set_range(uint32 date_picker, int min_year, int min_month, int min_day, int max_year, int max_month, int max_day)

/// 0 = Sunday (default), 1 = Monday...
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rdate_picker_set_first_day_of_week", ExactSpelling = true)>]
extern unit Rdate_picker_set_first_day_of_week(uint32 date_picker, int day)

/// How the field writes the date: YYYY, MM, M, DD, D, MMMM (the name
/// of the month), MMM (its first three letters), dddd (the name of the day),
/// ddd; anything else is kept. Default "YYYY-MM-DD"; "D MMMM YYYY" gives "3 November 2026".
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rdate_picker_set_format", ExactSpelling = true)>]
extern unit Rdate_picker_set_format(uint32 date_picker, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string format)

/// The date as the field shows it (valid until the next call).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rdate_picker_get_text", ExactSpelling = true)>]
extern nativeint Rdate_picker_get_text(uint32 date_picker)

/// Opens or closes the calendar.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rdate_picker_set_open", ExactSpelling = true)>]
extern unit Rdate_picker_set_open(uint32 date_picker, int ``open``)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rdate_picker_is_open", ExactSpelling = true)>]
extern int Rdate_picker_is_open(uint32 date_picker)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rdate_picker_set_changed_callback", ExactSpelling = true)>]
extern unit Rdate_picker_set_changed_callback(uint32 date_picker, DateChangedCallback callback, nativeint user_data)

/// The time zone of the date, for the instants below; NULL or "" (default): the zone of the system. TimeZone="..." in XML.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rdate_picker_set_time_zone", ExactSpelling = true)>]
extern unit Rdate_picker_set_time_zone(uint32 date_picker, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string zone)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rdate_picker_get_time_zone", ExactSpelling = true)>]
extern nativeint Rdate_picker_get_time_zone(uint32 date_picker)

/// Shows the date an instant (seconds since 1970, UTC) has in the zone of the picker.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rdate_picker_set_instant", ExactSpelling = true)>]
extern unit Rdate_picker_set_instant(uint32 date_picker, float utc)

/// The first instant of the date in the zone: its midnight (or, where the clocks skip midnight, the time they go to).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rdate_picker_get_instant", ExactSpelling = true)>]
extern float Rdate_picker_get_instant(uint32 date_picker)

/// One date (default) or a range of two. In the range mode the field
/// shows "first – last" in the Format of the picker (the placeholder while
/// there is no range) and the calendar shows two months unless
/// Rdate_picker_set_month_count says another number.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rdate_picker_set_selection_mode", ExactSpelling = true)>]
extern unit Rdate_picker_set_selection_mode(uint32 date_picker, DateSelectionMode mode)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rdate_picker_get_selection_mode", ExactSpelling = true)>]
extern DateSelectionMode Rdate_picker_get_selection_mode(uint32 date_picker)

/// Sets the range (no callback is called): the ends are swapped if the
/// first is the later, and kept inside the bounds of Rdate_picker_set_range.
/// The date (Rdate_picker_get_date) becomes the first day. Selection="YYYY-MM-DD/YYYY-MM-DD" in XML.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rdate_picker_set_selection", ExactSpelling = true)>]
extern unit Rdate_picker_set_selection(uint32 date_picker, int start_year, int start_month, int start_day, int end_year, int end_month, int end_day)

/// The range, first and last day included; R_FALSE (and zeros) when there is none. Any pointer may be NULL.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rdate_picker_get_selection", ExactSpelling = true)>]
extern int Rdate_picker_get_selection(uint32 date_picker, nativeint start_year, nativeint start_month, nativeint start_day, nativeint end_year, nativeint end_month, nativeint end_day)

/// No range any more: the field shows its placeholder.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rdate_picker_clear_selection", ExactSpelling = true)>]
extern unit Rdate_picker_clear_selection(uint32 date_picker)

/// The range as instants of the time zone of the picker: the first
/// instant of the first day, and the first instant of the day after the
/// last one (an end excluded, so that the range holds its last day whole).
/// R_FALSE (and zeros) when there is no range.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rdate_picker_get_selection_instants", ExactSpelling = true)>]
extern int Rdate_picker_get_selection_instants(uint32 date_picker, nativeint start_utc, nativeint end_utc)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rdate_picker_set_selection_callback", ExactSpelling = true)>]
extern unit Rdate_picker_set_selection_callback(uint32 date_picker, DateSelectionCallback callback, nativeint user_data)

/// The months the calendar shows side by side, 1 to 3; 0 (default): 2 for a range, 1 for a date. Months="2" in XML.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rdate_picker_set_month_count", ExactSpelling = true)>]
extern unit Rdate_picker_set_month_count(uint32 date_picker, int months)

/// The months the calendar shows (the default resolved).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rdate_picker_get_month_count", ExactSpelling = true)>]
extern int Rdate_picker_get_month_count(uint32 date_picker)

/// The fewest and the most days a range chosen by the user can have,
/// both ends counted (2 days = 1 night); 0: no limit. The days that would
/// break them cannot be clicked as the second end. MinDays, MaxDays in XML.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rdate_picker_set_selection_limits", ExactSpelling = true)>]
extern unit Rdate_picker_set_selection_limits(uint32 date_picker, int min_days, int max_days)

/// Shown, dimmed, while a range picker has no range; NULL: "Start date – End date" (Raven.DateRangePlaceholder).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rdate_picker_set_placeholder", ExactSpelling = true)>]
extern unit Rdate_picker_set_placeholder(uint32 date_picker, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string text)

/// Adds a preset to the column at the left of the calendar: a click
/// chooses its range at once. Presets="Today|Yesterday|Last7Days|Last30Days|ThisMonth|LastMonth"
/// in XML adds those computed from the day they are used (their names: Raven.DatePresetToday...).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rdate_picker_add_preset", ExactSpelling = true)>]
extern unit Rdate_picker_add_preset(uint32 date_picker, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string label, int start_year, int start_month, int start_day, int end_year, int end_month, int end_day)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rdate_picker_clear_presets", ExactSpelling = true)>]
extern unit Rdate_picker_clear_presets(uint32 date_picker)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rdate_picker_get_preset_count", ExactSpelling = true)>]
extern int Rdate_picker_get_preset_count(uint32 date_picker)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtime_picker_set_time", ExactSpelling = true)>]
extern unit Rtime_picker_set_time(uint32 time_picker, int hour, int minute, int second)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtime_picker_get_time", ExactSpelling = true)>]
extern unit Rtime_picker_get_time(uint32 time_picker, nativeint hour, nativeint minute, nativeint second)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtime_picker_set_seconds_visible", ExactSpelling = true)>]
extern unit Rtime_picker_set_seconds_visible(uint32 time_picker, int visible)

/// Step of the minutes for the arrows and the wheel (default 1).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtime_picker_set_minute_step", ExactSpelling = true)>]
extern unit Rtime_picker_set_minute_step(uint32 time_picker, int step)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtime_picker_set_changed_callback", ExactSpelling = true)>]
extern unit Rtime_picker_set_changed_callback(uint32 time_picker, TimeChangedCallback callback, nativeint user_data)

/// 12 or 24 hours for this picker; R_CLOCK_AUTO (default): the clock of the locale. Clock="Auto|12|24" in XML.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtime_picker_set_clock", ExactSpelling = true)>]
extern unit Rtime_picker_set_clock(uint32 time_picker, Clock clock)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtime_picker_get_clock", ExactSpelling = true)>]
extern Clock Rtime_picker_get_clock(uint32 time_picker)

/// The time as the field shows it: "3:05 PM", "15:05", with the zone when it is shown (valid until the next call).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtime_picker_get_text", ExactSpelling = true)>]
extern nativeint Rtime_picker_get_text(uint32 time_picker)

/// The time zone of the time ("America/New_York", see
/// Rtimezone_is_valid); NULL or "" (default): the zone of the system. An
/// unknown zone is refused. TimeZone="..." in XML.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtime_picker_set_time_zone", ExactSpelling = true)>]
extern unit Rtime_picker_set_time_zone(uint32 time_picker, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string zone)

/// The zone set, "" for none.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtime_picker_get_time_zone", ExactSpelling = true)>]
extern nativeint Rtime_picker_get_time_zone(uint32 time_picker)

/// Writes the zone after the time ("EST", "CET", "UTC+3"). ShowTimeZone="true" in XML.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtime_picker_set_time_zone_visible", ExactSpelling = true)>]
extern unit Rtime_picker_set_time_zone_visible(uint32 time_picker, int visible)

/// The day of the time, for its zone (month 1 to 12); year 0: today (default). Date="YYYY-MM-DD" in XML.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtime_picker_set_date", ExactSpelling = true)>]
extern unit Rtime_picker_set_date(uint32 time_picker, int year, int month, int day)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtime_picker_get_date", ExactSpelling = true)>]
extern unit Rtime_picker_get_date(uint32 time_picker, nativeint year, nativeint month, nativeint day)

/// Shows an instant (seconds since 1970, UTC) in the zone of the picker: its day and its time.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtime_picker_set_instant", ExactSpelling = true)>]
extern unit Rtime_picker_set_instant(uint32 time_picker, float utc)

/// The instant the day and the time are in the zone. A time the
/// clocks skipped is moved forward, a time they repeated is the first
/// (see Rtimezone_from_local).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtime_picker_get_instant", ExactSpelling = true)>]
extern float Rtime_picker_get_instant(uint32 time_picker)

/// Shows a message for `seconds` (0 or less: until Rtoast_hide), with the kind and button set now.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtoast_show", ExactSpelling = true)>]
extern unit Rtoast_show(uint32 toast, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string text, float seconds)

/// Same, with a kind of its own (the kind set by Rtoast_set_kind is left as it is).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtoast_show_kind", ExactSpelling = true)>]
extern unit Rtoast_show_kind(uint32 toast, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string text, ToastKind kind, float seconds)

/// Hides the newest message shown; the next one waiting comes.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtoast_hide", ExactSpelling = true)>]
extern unit Rtoast_hide(uint32 toast)

/// Hides every message, and forgets those waiting.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtoast_clear", ExactSpelling = true)>]
extern unit Rtoast_clear(uint32 toast)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtoast_is_shown", ExactSpelling = true)>]
extern int Rtoast_is_shown(uint32 toast)

/// Returns: The messages shown and waiting.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtoast_get_count", ExactSpelling = true)>]
extern int Rtoast_get_count(uint32 toast)

/// Returns: The newest message shown (the last one, once hidden; the clicked one in the action callback).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtoast_get_text", ExactSpelling = true)>]
extern nativeint Rtoast_get_text(uint32 toast)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtoast_set_queue", ExactSpelling = true)>]
extern unit Rtoast_set_queue(uint32 toast, ToastQueue queue)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtoast_get_queue", ExactSpelling = true)>]
extern ToastQueue Rtoast_get_queue(uint32 toast)

/// How many messages a R_TOAST_STACK shows at once (default 3).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtoast_set_max_visible", ExactSpelling = true)>]
extern unit Rtoast_set_max_visible(uint32 toast, int count)

/// The kind of the next messages (and of the message shown, with R_TOAST_REPLACE).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtoast_set_kind", ExactSpelling = true)>]
extern unit Rtoast_set_kind(uint32 toast, ToastKind kind)

/// A button at the end of the next messages ("Undo"); NULL or "" removes it.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtoast_set_action_text", ExactSpelling = true)>]
extern unit Rtoast_set_action_text(uint32 toast, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string text)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtoast_set_action_callback", ExactSpelling = true)>]
extern unit Rtoast_set_action_callback(uint32 toast, ToastCallback callback, nativeint user_data)

/// Replaces the items: their texts separated by '|'.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rbreadcrumb_set_items", ExactSpelling = true)>]
extern unit Rbreadcrumb_set_items(uint32 breadcrumb, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string items)

/// Returns: The index of the new item, at the end.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rbreadcrumb_add_item", ExactSpelling = true)>]
extern int Rbreadcrumb_add_item(uint32 breadcrumb, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string text)

/// Keeps the first `count` items: Rbreadcrumb_truncate(b, index + 1) goes back to the item clicked.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rbreadcrumb_truncate", ExactSpelling = true)>]
extern unit Rbreadcrumb_truncate(uint32 breadcrumb, int count)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rbreadcrumb_get_item_count", ExactSpelling = true)>]
extern int Rbreadcrumb_get_item_count(uint32 breadcrumb)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rbreadcrumb_get_item_text", ExactSpelling = true)>]
extern nativeint Rbreadcrumb_get_item_text(uint32 breadcrumb, int index)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rbreadcrumb_set_clicked_callback", ExactSpelling = true)>]
extern unit Rbreadcrumb_set_clicked_callback(uint32 breadcrumb, BreadcrumbCallback callback, nativeint user_data)

/// The score, from 0 to the number of stars.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rrating_set_value", ExactSpelling = true)>]
extern unit Rrating_set_value(uint32 rating, float32 value)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rrating_get_value", ExactSpelling = true)>]
extern float32 Rrating_get_value(uint32 rating)

/// Number of stars (default 5, at most 20).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rrating_set_max", ExactSpelling = true)>]
extern unit Rrating_set_max(uint32 rating, int max)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rrating_get_max", ExactSpelling = true)>]
extern int Rrating_get_max(uint32 rating)

/// Half stars can be chosen (a whole star by default).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rrating_set_allow_half", ExactSpelling = true)>]
extern unit Rrating_set_allow_half(uint32 rating, int allow)

/// Shown only, the user cannot change it.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rrating_set_read_only", ExactSpelling = true)>]
extern unit Rrating_set_read_only(uint32 rating, int read_only)

/// Size of a star (default 18).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rrating_set_star_size", ExactSpelling = true)>]
extern unit Rrating_set_star_size(uint32 rating, float32 size)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rrating_set_changed_callback", ExactSpelling = true)>]
extern unit Rrating_set_changed_callback(uint32 rating, RatingChangedCallback callback, nativeint user_data)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rpagination_set_page_count", ExactSpelling = true)>]
extern unit Rpagination_set_page_count(uint32 pagination, int count)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rpagination_get_page_count", ExactSpelling = true)>]
extern int Rpagination_get_page_count(uint32 pagination)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rpagination_set_page", ExactSpelling = true)>]
extern unit Rpagination_set_page(uint32 pagination, int page)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rpagination_get_page", ExactSpelling = true)>]
extern int Rpagination_get_page(uint32 pagination)

/// Page numbers shown around the current one (default 1).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rpagination_set_siblings", ExactSpelling = true)>]
extern unit Rpagination_set_siblings(uint32 pagination, int siblings)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rpagination_set_changed_callback", ExactSpelling = true)>]
extern unit Rpagination_set_changed_callback(uint32 pagination, PageChangedCallback callback, nativeint user_data)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rplot_set_title", ExactSpelling = true)>]
extern unit Rplot_set_title(uint32 plot, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string title)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rplot_get_title", ExactSpelling = true)>]
extern nativeint Rplot_get_title(uint32 plot)

/// Adds a series (its name in the legend; NULL or "": not in the legend). Returns its index.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rplot_add_series", ExactSpelling = true)>]
extern int Rplot_add_series(uint32 plot, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string name)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rplot_remove_series", ExactSpelling = true)>]
extern unit Rplot_remove_series(uint32 plot, int series)

/// Removes every series and every drag line.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rplot_clear", ExactSpelling = true)>]
extern unit Rplot_clear(uint32 plot)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rplot_get_series_count", ExactSpelling = true)>]
extern int Rplot_get_series_count(uint32 plot)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rplot_set_series_name", ExactSpelling = true)>]
extern unit Rplot_set_series_name(uint32 plot, int series, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string name)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rplot_get_series_name", ExactSpelling = true)>]
extern nativeint Rplot_get_series_name(uint32 plot, int series)

/// Replaces the points of a series with `count` points, copied.
/// x The X of the points, or NULL: 0, 1, 2...
/// y The Y of the points. NaN leaves a gap in the line.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rplot_set_series_data", ExactSpelling = true)>]
extern unit Rplot_set_series_data(uint32 plot, int series, nativeint x, nativeint y, int count)

/// Adds points after those of a series (x NULL: numbered after the last one).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rplot_append_series_data", ExactSpelling = true)>]
extern unit Rplot_append_series_data(uint32 plot, int series, nativeint x, nativeint y, int count)

/// Adds one point after those of a series.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rplot_add_point", ExactSpelling = true)>]
extern unit Rplot_add_point(uint32 plot, int series, float x, float y)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rplot_clear_series_data", ExactSpelling = true)>]
extern unit Rplot_clear_series_data(uint32 plot, int series)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rplot_get_point_count", ExactSpelling = true)>]
extern int Rplot_get_point_count(uint32 plot, int series)

/// One point of a series. Returns R_FALSE when there is no such point.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rplot_get_point", ExactSpelling = true)>]
extern int Rplot_get_point(uint32 plot, int series, int index, nativeint x, nativeint y)

/// Keeps only the last `max` points of a series, for data that streams in (0: all of them, the default).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rplot_set_series_max_points", ExactSpelling = true)>]
extern unit Rplot_set_series_max_points(uint32 plot, int series, int max)

/// The color of a series (by default the next one of a palette of ten).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rplot_set_series_color", ExactSpelling = true)>]
extern unit Rplot_set_series_color(uint32 plot, int series, float32 r, float32 g, float32 b, float32 a)

/// How the line is drawn and how wide (default solid, 1.75; width 0 keeps the width).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rplot_set_series_line", ExactSpelling = true)>]
extern unit Rplot_set_series_line(uint32 plot, int series, PlotLine line, float32 width)

/// The mark on each point and its radius (default none, 4; size 0 keeps the size).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rplot_set_series_marker", ExactSpelling = true)>]
extern unit Rplot_set_series_marker(uint32 plot, int series, PlotMarker marker, float32 size)

/// Filled markers (the default) or only their outline.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rplot_set_series_marker_filled", ExactSpelling = true)>]
extern unit Rplot_set_series_marker_filled(uint32 plot, int series, int filled)

/// Draws the line in steps: along at the height of a point, then up or down to the next.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rplot_set_series_step", ExactSpelling = true)>]
extern unit Rplot_set_series_step(uint32 plot, int series, int step)

/// Shades the area between the line and zero, at this opacity (0: none, the default).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rplot_set_series_fill", ExactSpelling = true)>]
extern unit Rplot_set_series_fill(uint32 plot, int series, float32 opacity)

/// The axes a series is drawn against: R_PLOT_X or R_PLOT_X2, R_PLOT_Y or R_PLOT_Y2.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rplot_set_series_axes", ExactSpelling = true)>]
extern unit Rplot_set_series_axes(uint32 plot, int series, PlotAxis x_axis, PlotAxis y_axis)

/// Shows or hides a series (the user does it with a click on its name in the legend).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rplot_set_series_visible", ExactSpelling = true)>]
extern unit Rplot_set_series_visible(uint32 plot, int series, int visible)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rplot_is_series_visible", ExactSpelling = true)>]
extern int Rplot_is_series_visible(uint32 plot, int series)

/// The name written along an axis.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rplot_set_axis_label", ExactSpelling = true)>]
extern unit Rplot_set_axis_label(uint32 plot, PlotAxis axis, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string label)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rplot_get_axis_label", ExactSpelling = true)>]
extern nativeint Rplot_get_axis_label(uint32 plot, PlotAxis axis)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rplot_set_axis_scale", ExactSpelling = true)>]
extern unit Rplot_set_axis_scale(uint32 plot, PlotAxis axis, PlotScale scale)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rplot_get_axis_scale", ExactSpelling = true)>]
extern PlotScale Rplot_get_axis_scale(uint32 plot, PlotAxis axis)

/// R_PLOT_SCALE_SYMLOG: the axis is linear from -threshold to threshold (default 1).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rplot_set_axis_linear_threshold", ExactSpelling = true)>]
extern unit Rplot_set_axis_linear_threshold(uint32 plot, PlotAxis axis, float threshold)

/// Shows this range of an axis; the axis then stops following the data.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rplot_set_axis_range", ExactSpelling = true)>]
extern unit Rplot_set_axis_range(uint32 plot, PlotAxis axis, float min, float max)

/// The range an axis shows now (after the user moved or zoomed it).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rplot_get_axis_range", ExactSpelling = true)>]
extern unit Rplot_get_axis_range(uint32 plot, PlotAxis axis, nativeint min, nativeint max)

/// The axis is fitted to the data whenever it changes (the default, until the view is moved; a double click turns it on again).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rplot_set_axis_auto_fit", ExactSpelling = true)>]
extern unit Rplot_set_axis_auto_fit(uint32 plot, PlotAxis axis, int auto_fit)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rplot_is_axis_auto_fit", ExactSpelling = true)>]
extern int Rplot_is_axis_auto_fit(uint32 plot, PlotAxis axis)

/// How the labels of an axis are written: a printf format for one double ("%.1f s", "%g"), NULL: chosen from the ticks.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rplot_set_axis_format", ExactSpelling = true)>]
extern unit Rplot_set_axis_format(uint32 plot, PlotAxis axis, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string format)

/// 1: shown, 0: hidden, -1: R_PLOT_X and R_PLOT_Y always, the second axes when something uses them (the default).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rplot_set_axis_visible", ExactSpelling = true)>]
extern unit Rplot_set_axis_visible(uint32 plot, PlotAxis axis, int visible)

/// Lines across the data at the ticks of an axis (on for R_PLOT_X and R_PLOT_Y).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rplot_set_axis_grid", ExactSpelling = true)>]
extern unit Rplot_set_axis_grid(uint32 plot, PlotAxis axis, int grid)

/// The values grow the other way (to the left, or down).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rplot_set_axis_inverted", ExactSpelling = true)>]
extern unit Rplot_set_axis_inverted(uint32 plot, PlotAxis axis, int inverted)

/// The user cannot move or zoom this axis (the application still can).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rplot_set_axis_locked", ExactSpelling = true)>]
extern unit Rplot_set_axis_locked(uint32 plot, PlotAxis axis, int locked)

/// Fits every axis that is not locked to the data, and has them follow it again (what a double click does).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rplot_fit", ExactSpelling = true)>]
extern unit Rplot_fit(uint32 plot)

/// Where the legend is (default R_PLOT_LEGEND_TOP_RIGHT).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rplot_set_legend", ExactSpelling = true)>]
extern unit Rplot_set_legend(uint32 plot, PlotLegend legend)

/// Lines across the data through the pointer.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rplot_set_crosshair", ExactSpelling = true)>]
extern unit Rplot_set_crosshair(uint32 plot, int crosshair)

/// The coordinates of the pointer in a corner of the data (on by default).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rplot_set_mouse_text", ExactSpelling = true)>]
extern unit Rplot_set_mouse_text(uint32 plot, int shown)

/// The values of the point under the pointer, written next to it (on by default).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rplot_set_tooltips", ExactSpelling = true)>]
extern unit Rplot_set_tooltips(uint32 plot, int shown)

/// Where the pointer is, in the units of R_PLOT_X and R_PLOT_Y. Returns R_TRUE when it is over the data.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rplot_get_mouse_position", ExactSpelling = true)>]
extern int Rplot_get_mouse_position(uint32 plot, nativeint x, nativeint y)

/// Where a point of the data (R_PLOT_X, R_PLOT_Y) is in the widget, in logical units from its corner.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rplot_data_to_point", ExactSpelling = true)>]
extern unit Rplot_data_to_point(uint32 plot, float x, float y, nativeint point_x, nativeint point_y)

/// The data (R_PLOT_X, R_PLOT_Y) at a point of the widget, in logical units from its corner.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rplot_point_to_data", ExactSpelling = true)>]
extern unit Rplot_point_to_data(uint32 plot, float32 point_x, float32 point_y, nativeint x, nativeint y)

/// Adds a line across the data that the user drags: vertical at an X
/// (axis R_PLOT_X or R_PLOT_X2), horizontal at a Y (R_PLOT_Y or R_PLOT_Y2).
/// Its value is written on it, after `label` (may be NULL). Returns its index.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rplot_add_drag_line", ExactSpelling = true)>]
extern int Rplot_add_drag_line(uint32 plot, PlotAxis axis, float value, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string label)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rplot_remove_drag_line", ExactSpelling = true)>]
extern unit Rplot_remove_drag_line(uint32 plot, int line)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rplot_get_drag_line_count", ExactSpelling = true)>]
extern int Rplot_get_drag_line_count(uint32 plot)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rplot_set_drag_line_value", ExactSpelling = true)>]
extern unit Rplot_set_drag_line_value(uint32 plot, int line, float value)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rplot_get_drag_line_value", ExactSpelling = true)>]
extern float Rplot_get_drag_line_value(uint32 plot, int line)

/// The color of a drag line (by default the accent of the theme).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rplot_set_drag_line_color", ExactSpelling = true)>]
extern unit Rplot_set_drag_line_color(uint32 plot, int line, float32 r, float32 g, float32 b, float32 a)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rplot_set_view_changed_callback", ExactSpelling = true)>]
extern unit Rplot_set_view_changed_callback(uint32 plot, PlotViewCallback callback, nativeint user_data)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rplot_set_drag_line_callback", ExactSpelling = true)>]
extern unit Rplot_set_drag_line_callback(uint32 plot, PlotDragLineCallback callback, nativeint user_data)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rplot_set_series_toggled_callback", ExactSpelling = true)>]
extern unit Rplot_set_series_toggled_callback(uint32 plot, PlotSeriesCallback callback, nativeint user_data)

/// A chart of a kind (Rwidget_create(R_WIDGET_CHART) makes a pie).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rchart_create", ExactSpelling = true)>]
extern uint32 Rchart_create(ChartKind kind)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rchart_set_kind", ExactSpelling = true)>]
extern unit Rchart_set_kind(uint32 chart, ChartKind kind)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rchart_get_kind", ExactSpelling = true)>]
extern ChartKind Rchart_get_kind(uint32 chart)

/// The title over a pie, a donut or a heatmap, under the value of a gauge (a sparkline only tells it to screen readers).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rchart_set_title", ExactSpelling = true)>]
extern unit Rchart_set_title(uint32 chart, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string title)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rchart_get_title", ExactSpelling = true)>]
extern nativeint Rchart_get_title(uint32 chart)

/// How the values are written (the gauge, the middle of a donut, what
/// the pointer shows): a printf format for one double with its unit, "%.0f%%",
/// "$%.2f". NULL: whole numbers as they are, others with up to two decimals.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rchart_set_format", ExactSpelling = true)>]
extern unit Rchart_set_format(uint32 chart, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string format)

/// The color of the arc of a gauge outside any band, and of the line of a sparkline (default: the accent).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rchart_set_color", ExactSpelling = true)>]
extern unit Rchart_set_color(uint32 chart, float32 r, float32 g, float32 b, float32 a)

/// The legend: the slices beside a pie or a donut, the scale of colors under a heatmap (shown by default).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rchart_set_legend", ExactSpelling = true)>]
extern unit Rchart_set_legend(uint32 chart, int shown)

/// Removes the slices, the bands, the grid and the values.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rchart_clear", ExactSpelling = true)>]
extern unit Rchart_clear(uint32 chart)

/// What is under the pointer: a slice, a point of a sparkline, or a
/// cell of a heatmap as row * columns + column; -1 for nothing.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rchart_get_hovered", ExactSpelling = true)>]
extern int Rchart_get_hovered(uint32 chart)

/// Adds a slice (a value of 0 or more). Returns its index, -1 when the value is not valid.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rchart_add_slice", ExactSpelling = true)>]
extern int Rchart_add_slice(uint32 chart, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string label, float value)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rchart_remove_slice", ExactSpelling = true)>]
extern unit Rchart_remove_slice(uint32 chart, int slice)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rchart_get_slice_count", ExactSpelling = true)>]
extern int Rchart_get_slice_count(uint32 chart)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rchart_set_slice_value", ExactSpelling = true)>]
extern unit Rchart_set_slice_value(uint32 chart, int slice, float value)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rchart_get_slice_value", ExactSpelling = true)>]
extern float Rchart_get_slice_value(uint32 chart, int slice)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rchart_set_slice_label", ExactSpelling = true)>]
extern unit Rchart_set_slice_label(uint32 chart, int slice, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string label)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rchart_get_slice_label", ExactSpelling = true)>]
extern nativeint Rchart_get_slice_label(uint32 chart, int slice)

/// The color of a slice; an alpha of 0 gives it back its color of the palette.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rchart_set_slice_color", ExactSpelling = true)>]
extern unit Rchart_set_slice_color(uint32 chart, int slice, float32 r, float32 g, float32 b, float32 a)

/// The sum of the values of the slices.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rchart_get_total", ExactSpelling = true)>]
extern float Rchart_get_total(uint32 chart)

/// The slice lifted as selected, or -1 for none (the user selects one with a click).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rchart_set_selected", ExactSpelling = true)>]
extern unit Rchart_set_selected(uint32 chart, int slice)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rchart_get_selected", ExactSpelling = true)>]
extern int Rchart_get_selected(uint32 chart)

/// The hole of a donut, as a part of its radius, from 0.2 to 0.9 (default 0.62).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rchart_set_hole", ExactSpelling = true)>]
extern unit Rchart_set_hole(uint32 chart, float32 ratio)

/// What the middle of a donut shows when the pointer is not over a
/// slice: `text` in large (NULL or "": the total) over `caption` in small
/// (NULL or "": none).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rchart_set_center_text", ExactSpelling = true)>]
extern unit Rchart_set_center_text(uint32 chart, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string text, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string caption)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rchart_set_slice_clicked_callback", ExactSpelling = true)>]
extern unit Rchart_set_slice_clicked_callback(uint32 chart, ChartSliceCallback callback, nativeint user_data)

/// The range of a gauge (default 0 to 100), and a fixed range for the
/// colors of a heatmap and the height of a sparkline, which otherwise follow
/// their values. min == max goes back to these defaults.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rchart_set_range", ExactSpelling = true)>]
extern unit Rchart_set_range(uint32 chart, float min, float max)

/// The range in use now (a gauge's, or the one of the values of a heatmap or a sparkline).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rchart_get_range", ExactSpelling = true)>]
extern unit Rchart_get_range(uint32 chart, nativeint min, nativeint max)

/// The value of a gauge, kept within its range when drawn.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rchart_set_value", ExactSpelling = true)>]
extern unit Rchart_set_value(uint32 chart, float value)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rchart_get_value", ExactSpelling = true)>]
extern float Rchart_get_value(uint32 chart)

/// Colors a part of the range of a gauge (an alpha of 0: the success,
/// warning and danger colors of the theme, one after the other). The arc
/// takes the color of the band its value is in. Returns the index of the band.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rchart_add_band", ExactSpelling = true)>]
extern int Rchart_add_band(uint32 chart, float from, float ``to``, float32 r, float32 g, float32 b, float32 a)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rchart_clear_bands", ExactSpelling = true)>]
extern unit Rchart_clear_bands(uint32 chart)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rchart_get_band_count", ExactSpelling = true)>]
extern int Rchart_get_band_count(uint32 chart)

/// The cells of a heatmap: `rows` x `columns` values, row after row,
/// copied (NULL: all 0). NaN leaves a cell empty.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rchart_set_grid", ExactSpelling = true)>]
extern unit Rchart_set_grid(uint32 chart, int rows, int columns, nativeint values)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rchart_get_row_count", ExactSpelling = true)>]
extern int Rchart_get_row_count(uint32 chart)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rchart_get_column_count", ExactSpelling = true)>]
extern int Rchart_get_column_count(uint32 chart)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rchart_set_cell", ExactSpelling = true)>]
extern unit Rchart_set_cell(uint32 chart, int row, int column, float32 value)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rchart_get_cell", ExactSpelling = true)>]
extern float32 Rchart_get_cell(uint32 chart, int row, int column)

/// The names of the rows, separated by '|': "Mon|Tue|Wed" (shown at their left).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rchart_set_row_labels", ExactSpelling = true)>]
extern unit Rchart_set_row_labels(uint32 chart, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string labels)

/// The names of the columns, separated by '|' (shown over them, as many as fit).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rchart_set_column_labels", ExactSpelling = true)>]
extern unit Rchart_set_column_labels(uint32 chart, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string labels)

/// The name of a row or of a column, "" when it has none.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rchart_get_row_label", ExactSpelling = true)>]
extern nativeint Rchart_get_row_label(uint32 chart, int row)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rchart_get_column_label", ExactSpelling = true)>]
extern nativeint Rchart_get_column_label(uint32 chart, int column)

/// The colors of the lowest and of the highest values of a heatmap (default: a tint of the accent, the accent).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rchart_set_color_scale", ExactSpelling = true)>]
extern unit Rchart_set_color_scale(uint32 chart, float32 low_r, float32 low_g, float32 low_b, float32 low_a, float32 high_r, float32 high_g, float32 high_b, float32 high_a)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rchart_set_cell_clicked_callback", ExactSpelling = true)>]
extern unit Rchart_set_cell_clicked_callback(uint32 chart, ChartCellCallback callback, nativeint user_data)

/// The values of a sparkline, copied. NaN leaves a gap.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rchart_set_values", ExactSpelling = true)>]
extern unit Rchart_set_values(uint32 chart, nativeint values, int count)

/// Adds a value after the others, for live data; only the last `max_count` are kept (0: all of them).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rchart_push_value", ExactSpelling = true)>]
extern unit Rchart_push_value(uint32 chart, float32 value, int max_count)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rchart_get_value_count", ExactSpelling = true)>]
extern int Rchart_get_value_count(uint32 chart)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rchart_get_value_at", ExactSpelling = true)>]
extern float32 Rchart_get_value_at(uint32 chart, int index)

/// Shades the area under the line of a sparkline (on by default).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rchart_set_fill", ExactSpelling = true)>]
extern unit Rchart_set_fill(uint32 chart, int fill)

/// A dot on the last value of a sparkline (on by default).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rchart_set_marker", ExactSpelling = true)>]
extern unit Rchart_set_marker(uint32 chart, int shown)

/// R_TRUE when PDFium can be loaded (it is, the first time this is asked).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rpdf_is_available", ExactSpelling = true)>]
extern int Rpdf_is_available()

/// Shows a PDF file. `password` may be NULL. Returns R_FALSE when it
/// cannot: Rpdf_view_get_status tells why (a password is needed, not a
/// PDF, no PDFium). The view then shows that instead of pages.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rpdf_view_load_file", ExactSpelling = true)>]
extern int Rpdf_view_load_file(uint32 view, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string path, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string password)

/// Same as Rpdf_view_load_file, from bytes in memory (copied).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rpdf_view_load_memory", ExactSpelling = true)>]
extern int Rpdf_view_load_memory(uint32 view, nativeint data, unativeint data_size, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string password)

/// Closes the document: the view is empty.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rpdf_view_close", ExactSpelling = true)>]
extern unit Rpdf_view_close(uint32 view)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rpdf_view_get_status", ExactSpelling = true)>]
extern PdfStatus Rpdf_view_get_status(uint32 view)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rpdf_view_get_page_count", ExactSpelling = true)>]
extern int Rpdf_view_get_page_count(uint32 view)

/// Size of a page in points (1/72 inch), as it is shown (its rotation applied).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rpdf_view_get_page_size", ExactSpelling = true)>]
extern unit Rpdf_view_get_page_size(uint32 view, int page, nativeint width, nativeint height)

/// Scrolls to the top of a page; it becomes the current page.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rpdf_view_set_page", ExactSpelling = true)>]
extern unit Rpdf_view_set_page(uint32 view, int page)

/// The current page: the one a third down the view.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rpdf_view_get_page", ExactSpelling = true)>]
extern int Rpdf_view_get_page(uint32 view)

/// A zoom of its own (1: the printed size): the fit becomes R_PDF_FIT_NONE.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rpdf_view_set_zoom", ExactSpelling = true)>]
extern unit Rpdf_view_set_zoom(uint32 view, float32 zoom)

/// The zoom the pages show at, the one a fit gives included.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rpdf_view_get_zoom", ExactSpelling = true)>]
extern float32 Rpdf_view_get_zoom(uint32 view)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rpdf_view_set_fit", ExactSpelling = true)>]
extern unit Rpdf_view_set_fit(uint32 view, PdfFit fit)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rpdf_view_get_fit", ExactSpelling = true)>]
extern PdfFit Rpdf_view_get_fit(uint32 view)

/// The title of the document (its information), "" when it has none.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rpdf_view_get_title", ExactSpelling = true)>]
extern nativeint Rpdf_view_get_title(uint32 view)

/// The text of a page (UTF-8), to search it or copy it. Valid until
/// the next call for this view.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rpdf_view_get_page_text", ExactSpelling = true)>]
extern nativeint Rpdf_view_get_page_text(uint32 view, int page)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rpdf_view_set_page_changed_callback", ExactSpelling = true)>]
extern unit Rpdf_view_set_page_changed_callback(uint32 view, PdfPageChangedCallback callback, nativeint user_data)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rcarousel_create", ExactSpelling = true)>]
extern uint32 Rcarousel_create()

/// Shows a page, gliding to it when `animated` (and the animations
/// are on), at once otherwise. The page changed callback is not called.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rcarousel_set_page", ExactSpelling = true)>]
extern unit Rcarousel_set_page(uint32 carousel, int page, int animated)

/// The page shown, -1 when the carousel has none.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rcarousel_get_page", ExactSpelling = true)>]
extern int Rcarousel_get_page(uint32 carousel)

/// Its children.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rcarousel_get_page_count", ExactSpelling = true)>]
extern int Rcarousel_get_page_count(uint32 carousel)

/// Glides to the next / previous page; nothing at the last / first one unless it loops.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rcarousel_next", ExactSpelling = true)>]
extern unit Rcarousel_next(uint32 carousel)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rcarousel_prev", ExactSpelling = true)>]
extern unit Rcarousel_prev(uint32 carousel)

/// R_TRUE: after the last page comes the first one, and before the first the last (default R_FALSE).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rcarousel_set_loop", ExactSpelling = true)>]
extern unit Rcarousel_set_loop(uint32 carousel, int loop)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rcarousel_get_loop", ExactSpelling = true)>]
extern int Rcarousel_get_loop(uint32 carousel)

/// Goes to the next page by itself every `seconds` (0: never, the
/// default); after the last page it comes back to the first. It waits
/// while the pointer is on the carousel, while the pages are dragged and
/// while the keyboard is in it; a page chosen by the user starts the
/// interval again.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rcarousel_set_autoplay", ExactSpelling = true)>]
extern unit Rcarousel_set_autoplay(uint32 carousel, float seconds)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rcarousel_get_autoplay", ExactSpelling = true)>]
extern float Rcarousel_get_autoplay(uint32 carousel)

/// The dots along the bottom edge (the right edge when vertical), one per page (default R_TRUE).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rcarousel_set_indicators_visible", ExactSpelling = true)>]
extern unit Rcarousel_set_indicators_visible(uint32 carousel, int visible)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rcarousel_get_indicators_visible", ExactSpelling = true)>]
extern int Rcarousel_get_indicators_visible(uint32 carousel)

/// The previous / next buttons shown while the pointer is on the carousel (default R_TRUE).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rcarousel_set_arrows_visible", ExactSpelling = true)>]
extern unit Rcarousel_set_arrows_visible(uint32 carousel, int visible)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rcarousel_get_arrows_visible", ExactSpelling = true)>]
extern int Rcarousel_get_arrows_visible(uint32 carousel)

/// R_HORIZONTAL: the pages side by side (default); R_VERTICAL: one above the other.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rcarousel_set_orientation", ExactSpelling = true)>]
extern unit Rcarousel_set_orientation(uint32 carousel, Orientation orientation)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rcarousel_get_orientation", ExactSpelling = true)>]
extern Orientation Rcarousel_get_orientation(uint32 carousel)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rcarousel_set_page_changed_callback", ExactSpelling = true)>]
extern unit Rcarousel_set_page_changed_callback(uint32 carousel, CarouselPageChangedCallback callback, nativeint user_data)

/// Prints the document shown (see Rpdf_print); the job is named after its title.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rpdf_view_print", ExactSpelling = true)>]
extern int Rpdf_view_print(uint32 view, nativeint desc)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rmap_view_create", ExactSpelling = true)>]
extern uint32 Rmap_view_create()

/// Centers the map on a place. The latitude is held within +/-85.0511; the longitude wraps.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rmap_view_set_center", ExactSpelling = true)>]
extern unit Rmap_view_set_center(uint32 map, float latitude, float longitude)

/// The place at the middle of the map (longitude from -180 to 180).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rmap_view_get_center", ExactSpelling = true)>]
extern unit Rmap_view_get_center(uint32 map, nativeint latitude, nativeint longitude)

/// The zoom: 0 shows the whole world in one tile, each step doubles the scale. Fractions are allowed.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rmap_view_set_zoom", ExactSpelling = true)>]
extern unit Rmap_view_set_zoom(uint32 map, float zoom)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rmap_view_get_zoom", ExactSpelling = true)>]
extern float Rmap_view_get_zoom(uint32 map)

/// The zooms the user can reach (default 0 to 19, at most 0 to 24). Tiles are asked for at whole zooms of this range.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rmap_view_set_zoom_range", ExactSpelling = true)>]
extern unit Rmap_view_set_zoom_range(uint32 map, float min_zoom, float max_zoom)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rmap_view_get_zoom_range", ExactSpelling = true)>]
extern unit Rmap_view_get_zoom_range(uint32 map, nativeint min_zoom, nativeint max_zoom)

/// Glides to a place and a zoom (at once when animations are off).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rmap_view_animate_to", ExactSpelling = true)>]
extern unit Rmap_view_animate_to(uint32 map, float latitude, float longitude, float zoom)

/// The place at a point of the widget.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rmap_view_screen_to_latlon", ExactSpelling = true)>]
extern unit Rmap_view_screen_to_latlon(uint32 map, float32 x, float32 y, nativeint latitude, nativeint longitude)

/// Where a place is in the widget (of the copies of the world side by side, the one nearest the middle).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rmap_view_latlon_to_screen", ExactSpelling = true)>]
extern unit Rmap_view_latlon_to_screen(uint32 map, float latitude, float longitude, nativeint x, nativeint y)

/// Called once for each tile the map needs. Answer with
/// Rmap_view_set_tile, Rmap_view_set_tile_data or Rmap_view_set_tile_failed,
/// at once or later. Setting it forgets the tiles of the previous source.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rmap_view_set_tile_callback", ExactSpelling = true)>]
extern unit Rmap_view_set_tile_callback(uint32 map, MapTileCallback callback, nativeint user_data)

/// Called when a tile asked for and not answered yet is no longer wanted (the user went elsewhere). Optional.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rmap_view_set_tile_cancel_callback", ExactSpelling = true)>]
extern unit Rmap_view_set_tile_cancel_callback(uint32 map, MapTileCallback callback, nativeint user_data)

/// The pixels of a tile: `width` x `height` RGBA8, tightly packed
/// (they are copied; any size, shown at the tile size). Thread-safe: from
/// another thread it is applied on the UI thread during the next frame.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rmap_view_set_tile", ExactSpelling = true)>]
extern unit Rmap_view_set_tile(uint32 map, int z, int x, int y, nativeint rgba, int width, int height)

/// A tile as the bytes of an image file (PNG, JPEG...), decoded on the calling thread. Thread-safe.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rmap_view_set_tile_data", ExactSpelling = true)>]
extern unit Rmap_view_set_tile_data(uint32 map, int z, int x, int y, nativeint data, unativeint data_size)

/// There is no such tile: the coarser one stays shown in its place. Thread-safe.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rmap_view_set_tile_failed", ExactSpelling = true)>]
extern unit Rmap_view_set_tile_failed(uint32 map, int z, int x, int y)

/// Reads the tiles from files instead of asking for them: a path
/// where {z}, {x} and {y} are replaced ({-y}: the row counted from the
/// south, as in TMS and MBTiles). The files are read and decoded on a
/// worker thread; a missing file is a tile that failed. NULL or "": the
/// tile callback again. Local files only.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rmap_view_set_tile_path", ExactSpelling = true)>]
extern unit Rmap_view_set_tile_path(uint32 map, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string path_template)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rmap_view_get_tile_path", ExactSpelling = true)>]
extern nativeint Rmap_view_get_tile_path(uint32 map)

/// Logical size of a tile at a whole zoom (default 256, from 16 to 1024): larger tiles show the map larger.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rmap_view_set_tile_size", ExactSpelling = true)>]
extern unit Rmap_view_set_tile_size(uint32 map, int size)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rmap_view_get_tile_size", ExactSpelling = true)>]
extern int Rmap_view_get_tile_size(uint32 map)

/// Memory the decoded tiles may take, in bytes (default 64 MiB). The tiles on screen are always kept.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rmap_view_set_cache_size", ExactSpelling = true)>]
extern unit Rmap_view_set_cache_size(uint32 map, unativeint bytes)

/// Memory the decoded tiles take now, in bytes.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rmap_view_get_cache_usage", ExactSpelling = true)>]
extern unativeint Rmap_view_get_cache_usage(uint32 map)

/// Forgets every tile (they are asked for again): the tiles of the source changed.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rmap_view_clear_tiles", ExactSpelling = true)>]
extern unit Rmap_view_clear_tiles(uint32 map)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rmap_view_get_tile_state", ExactSpelling = true)>]
extern MapTileState Rmap_view_get_tile_state(uint32 map, int z, int x, int y)

/// Adds a pin at a place, with a label written next to it (may be NULL). Returns its id (from 1), or -1.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rmap_view_add_marker", ExactSpelling = true)>]
extern int Rmap_view_add_marker(uint32 map, float latitude, float longitude, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string label)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rmap_view_remove_marker", ExactSpelling = true)>]
extern unit Rmap_view_remove_marker(uint32 map, int marker)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rmap_view_clear_markers", ExactSpelling = true)>]
extern unit Rmap_view_clear_markers(uint32 map)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rmap_view_get_marker_count", ExactSpelling = true)>]
extern int Rmap_view_get_marker_count(uint32 map)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rmap_view_set_marker_position", ExactSpelling = true)>]
extern unit Rmap_view_set_marker_position(uint32 map, int marker, float latitude, float longitude)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rmap_view_set_marker_label", ExactSpelling = true)>]
extern unit Rmap_view_set_marker_label(uint32 map, int marker, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string label)

/// The color of a pin (by default the accent of the theme).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rmap_view_set_marker_color", ExactSpelling = true)>]
extern unit Rmap_view_set_marker_color(uint32 map, int marker, float32 r, float32 g, float32 b, float32 a)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rmap_view_set_marker_clicked_callback", ExactSpelling = true)>]
extern unit Rmap_view_set_marker_clicked_callback(uint32 map, MapMarkerCallback callback, nativeint user_data)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rmap_view_set_view_changed_callback", ExactSpelling = true)>]
extern unit Rmap_view_set_view_changed_callback(uint32 map, MapViewCallback callback, nativeint user_data)

/// A line written in the bottom right corner: the credit most tile
/// licences ask for, such as "(c) OpenStreetMap contributors". NULL or "": none.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rmap_view_set_attribution", ExactSpelling = true)>]
extern unit Rmap_view_set_attribution(uint32 map, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string text)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rmap_view_get_attribution", ExactSpelling = true)>]
extern nativeint Rmap_view_get_attribution(uint32 map)

/// Returns: R_TRUE when web views show pages here (the system has an engine Raven can embed, and Raven runs with a window system).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rsystem_web_view_is_supported", ExactSpelling = true)>]
extern int Rsystem_web_view_is_supported()

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rsystem_web_view_create", ExactSpelling = true)>]
extern uint32 Rsystem_web_view_create()

/// Goes to an address ("https://...", "file:///...", "about:blank"). A file: address may read the files of its folder.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rsystem_web_view_load_url", ExactSpelling = true)>]
extern unit Rsystem_web_view_load_url(uint32 view, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string url)

/// Shows a file of the computer (an .html file, and what it refers to in its folder).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rsystem_web_view_load_file", ExactSpelling = true)>]
extern unit Rsystem_web_view_load_file(uint32 view, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string path)

/// Shows HTML given as text.
/// base_url Where the relative addresses of the text are looked
/// for ("file:///Users/me/app/pages/", "https://example.org/"), or NULL.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rsystem_web_view_load_html", ExactSpelling = true)>]
extern unit Rsystem_web_view_load_html(uint32 view, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string html, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string base_url)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rsystem_web_view_reload", ExactSpelling = true)>]
extern unit Rsystem_web_view_reload(uint32 view)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rsystem_web_view_stop", ExactSpelling = true)>]
extern unit Rsystem_web_view_stop(uint32 view)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rsystem_web_view_go_back", ExactSpelling = true)>]
extern unit Rsystem_web_view_go_back(uint32 view)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rsystem_web_view_go_forward", ExactSpelling = true)>]
extern unit Rsystem_web_view_go_forward(uint32 view)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rsystem_web_view_can_go_back", ExactSpelling = true)>]
extern int Rsystem_web_view_can_go_back(uint32 view)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rsystem_web_view_can_go_forward", ExactSpelling = true)>]
extern int Rsystem_web_view_can_go_forward(uint32 view)

/// Returns: The address of the page shown (the one asked for, where unsupported). Valid until it changes.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rsystem_web_view_get_url", ExactSpelling = true)>]
extern nativeint Rsystem_web_view_get_url(uint32 view)

/// Returns: The title of the page, "" when it has none. Valid until it changes.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rsystem_web_view_get_title", ExactSpelling = true)>]
extern nativeint Rsystem_web_view_get_title(uint32 view)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rsystem_web_view_is_loading", ExactSpelling = true)>]
extern int Rsystem_web_view_is_loading(uint32 view)

/// Returns: Why the last page could not be shown, or "" when all is well.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rsystem_web_view_get_error", ExactSpelling = true)>]
extern nativeint Rsystem_web_view_get_error(uint32 view)

/// Runs JavaScript in the page; the value of its last statement is
/// the result. If it is a promise, the result is what the promise
/// resolves to. The callback (may be NULL) always comes later, never
/// during this call.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rsystem_web_view_run_javascript", ExactSpelling = true)>]
extern unit Rsystem_web_view_run_javascript(uint32 view, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string script, SystemWebViewResultCallback callback, nativeint user_data)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rsystem_web_view_set_message_callback", ExactSpelling = true)>]
extern unit Rsystem_web_view_set_message_callback(uint32 view, SystemWebViewMessageCallback callback, nativeint user_data)

/// Called when something happens in the page. The action of the
/// widget (Rwidget_set_action, OnChanged in XML) is fired as well each
/// time the address changes.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rsystem_web_view_set_event_callback", ExactSpelling = true)>]
extern unit Rsystem_web_view_set_event_callback(uint32 view, SystemWebViewEventCallback callback, nativeint user_data)

/// The view of the system, to go further than these functions:
/// a WKWebView* on macOS and iOS, an ICoreWebView2* on Windows (NULL
/// until WebView2 has made the view, a moment after it is created). NULL
/// where unsupported.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rsystem_web_view_get_native_handle", ExactSpelling = true)>]
extern nativeint Rsystem_web_view_get_native_handle(uint32 view)

/// Returns: R_TRUE when the system can play media here (the framework is there).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rmedia_is_supported", ExactSpelling = true)>]
extern int Rmedia_is_supported()

/// Returns: The framework that plays: "AVFoundation", "Media Foundation", "GStreamer"; "" where none.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rmedia_get_backend_name", ExactSpelling = true)>]
extern nativeint Rmedia_get_backend_name()

/// A player with nothing loaded, for sound or for pictures drawn by the application.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rmedia_player_create", ExactSpelling = true)>]
extern uint32 Rmedia_player_create()

/// Stops and deletes a player made by Rmedia_player_create (the one of a VideoView goes with it).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rmedia_player_destroy", ExactSpelling = true)>]
extern unit Rmedia_player_destroy(uint32 player)

/// Returns: R_TRUE while the player exists (a sound of Rsound_play is gone once it ended).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rmedia_player_is_valid", ExactSpelling = true)>]
extern int Rmedia_player_is_valid(uint32 player)

/// Opens a file; it is then paused at its start (R_MEDIA_LOADING,
/// then R_MEDIA_PAUSED). What was loaded before is stopped.
/// Returns: R_FALSE when it cannot even be opened (the state is then R_MEDIA_ERROR).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rmedia_player_load_file", ExactSpelling = true)>]
extern int Rmedia_player_load_file(uint32 player, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string path)

/// Opens an address ("https://...", "file:///..."), where the system streams it.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rmedia_player_load_url", ExactSpelling = true)>]
extern int Rmedia_player_load_url(uint32 player, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string url)

/// Stops and lets go of what is loaded (R_MEDIA_EMPTY).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rmedia_player_close", ExactSpelling = true)>]
extern unit Rmedia_player_close(uint32 player)

/// Returns: The file or address loaded, "" when none.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rmedia_player_get_source", ExactSpelling = true)>]
extern nativeint Rmedia_player_get_source(uint32 player)

/// Plays. While it loads, it plays as soon as it can; at its end, it starts again.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rmedia_player_play", ExactSpelling = true)>]
extern unit Rmedia_player_play(uint32 player)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rmedia_player_pause", ExactSpelling = true)>]
extern unit Rmedia_player_pause(uint32 player)

/// Pauses and goes back to the start.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rmedia_player_stop", ExactSpelling = true)>]
extern unit Rmedia_player_stop(uint32 player)

/// Goes to a time, in seconds from the start (playing or paused, it stays so).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rmedia_player_seek", ExactSpelling = true)>]
extern unit Rmedia_player_seek(uint32 player, float seconds)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rmedia_player_get_state", ExactSpelling = true)>]
extern MediaState Rmedia_player_get_state(uint32 player)

/// Returns: Seconds from the start.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rmedia_player_get_position", ExactSpelling = true)>]
extern float Rmedia_player_get_position(uint32 player)

/// Returns: Seconds; 0 while it loads, and for a live stream.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rmedia_player_get_duration", ExactSpelling = true)>]
extern float Rmedia_player_get_duration(uint32 player)

/// Returns: R_TRUE when it has a picture; `width` and `height` (may be NULL) receive its size in pixels.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rmedia_player_get_video_size", ExactSpelling = true)>]
extern int Rmedia_player_get_video_size(uint32 player, nativeint width, nativeint height)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rmedia_player_has_audio", ExactSpelling = true)>]
extern int Rmedia_player_has_audio(uint32 player)

/// Returns: Why it cannot be played, "" when all is well.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rmedia_player_get_error", ExactSpelling = true)>]
extern nativeint Rmedia_player_get_error(uint32 player)

/// The loudness, 0 (silent) to 1 (as recorded, the default).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rmedia_player_set_volume", ExactSpelling = true)>]
extern unit Rmedia_player_set_volume(uint32 player, float32 volume)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rmedia_player_get_volume", ExactSpelling = true)>]
extern float32 Rmedia_player_get_volume(uint32 player)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rmedia_player_set_muted", ExactSpelling = true)>]
extern unit Rmedia_player_set_muted(uint32 player, int muted)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rmedia_player_is_muted", ExactSpelling = true)>]
extern int Rmedia_player_is_muted(uint32 player)

/// R_TRUE: at its end it starts again (R_MEDIA_EVENT_ENDED is not sent).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rmedia_player_set_loop", ExactSpelling = true)>]
extern unit Rmedia_player_set_loop(uint32 player, int loop)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rmedia_player_get_loop", ExactSpelling = true)>]
extern int Rmedia_player_get_loop(uint32 player)

/// The speed: 1 normal, 0.5 half, 2 twice (0.25 to 4; the sound follows where the system can).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rmedia_player_set_rate", ExactSpelling = true)>]
extern unit Rmedia_player_set_rate(uint32 player, float32 rate)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rmedia_player_get_rate", ExactSpelling = true)>]
extern float32 Rmedia_player_get_rate(uint32 player)

/// The picture of now, as a texture to draw (Rdraw_image, an
/// Image): brought up to date by this call, so call it each time you
/// draw, from the UI thread. The same texture all along, while the size of
/// the picture stays the same. R_INVALID_ID before the first picture.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rmedia_player_get_texture", ExactSpelling = true)>]
extern uint32 Rmedia_player_get_texture(uint32 player)

/// Returns: The pictures taken from the stream since it was loaded (a measure of the frame rate, a test).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rmedia_player_get_frame_count", ExactSpelling = true)>]
extern int Rmedia_player_get_frame_count(uint32 player)

/// Called when the player changes; `player` is the player itself, even for the player of a VideoView.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rmedia_player_set_event_callback", ExactSpelling = true)>]
extern unit Rmedia_player_set_event_callback(uint32 player, MediaEventCallback callback, nativeint user_data)

/// Plays a sound once, for the interface (a click, a chime), and
/// forgets it: the player it makes deletes itself at the end, or on an
/// error. Several play at once.
/// volume 0 to 1.
/// Returns: That player, valid until the sound ends (to stop it sooner);
/// R_INVALID_ID when it cannot be played.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rsound_play", ExactSpelling = true)>]
extern uint32 Rsound_play([<MarshalAs(UnmanagedType.LPUTF8Str)>] string path, float32 volume)

/// Stops every sound of Rsound_play.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rsound_stop_all", ExactSpelling = true)>]
extern unit Rsound_stop_all()

/// VideoView: the picture of a media player, fitted in the widget as an
/// Image (Rvideo_view_set_stretch), with controls over it when asked:
/// play / pause, the time, a bar to go anywhere in it, the sound and its
/// loudness, and full screen when the application handles it. The
/// keyboard: Space or K plays and pauses, Left / Right go 5 seconds back
/// and forth, Home / End to the start and the end, Up / Down change the
/// loudness, M turns the sound off and on. A sound without picture shows
/// its name. Where media cannot be played (Rmedia_is_supported) it shows
/// why.
///
/// The action of the widget (Rwidget_set_action, OnChanged in XML) is
/// fired each time its state changes.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rvideo_view_create", ExactSpelling = true)>]
extern uint32 Rvideo_view_create()

/// Returns: Its player, for every Rmedia_player_* function (they also take the VideoView itself).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rvideo_view_get_player", ExactSpelling = true)>]
extern uint32 Rvideo_view_get_player(uint32 view)

/// Shortcuts for Rmedia_player_load_file / _load_url on its player; with AutoPlay, it plays.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rvideo_view_load_file", ExactSpelling = true)>]
extern int Rvideo_view_load_file(uint32 view, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string path)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rvideo_view_load_url", ExactSpelling = true)>]
extern int Rvideo_view_load_url(uint32 view, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string url)

/// R_TRUE: what is loaded plays at once (XML AutoPlay). Default R_FALSE.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rvideo_view_set_autoplay", ExactSpelling = true)>]
extern unit Rvideo_view_set_autoplay(uint32 view, int autoplay)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rvideo_view_get_autoplay", ExactSpelling = true)>]
extern int Rvideo_view_get_autoplay(uint32 view)

/// How the picture fills the widget, as an Image: R_STRETCH_FIT (the default) keeps all of it.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rvideo_view_set_stretch", ExactSpelling = true)>]
extern unit Rvideo_view_set_stretch(uint32 view, Stretch stretch)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rvideo_view_get_stretch", ExactSpelling = true)>]
extern Stretch Rvideo_view_get_stretch(uint32 view)

/// R_TRUE shows the controls over the bottom of the picture (XML
/// Controls): always while it does not play, while the pointer moves
/// over it or the keyboard uses them; they hide 3 seconds after. Default R_FALSE.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rvideo_view_set_controls", ExactSpelling = true)>]
extern unit Rvideo_view_set_controls(uint32 view, int shown)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rvideo_view_get_controls", ExactSpelling = true)>]
extern int Rvideo_view_get_controls(uint32 view)

/// Returns: R_TRUE while the controls are shown (they hide while it plays).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rvideo_view_are_controls_visible", ExactSpelling = true)>]
extern int Rvideo_view_are_controls_visible(uint32 view)

/// The controls get a full screen button, which calls this with
/// the state asked for: the application gives the view the room (hides
/// what is around it, makes its window fill the screen) and the button
/// shows the way back. NULL removes the button.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rvideo_view_set_fullscreen_callback", ExactSpelling = true)>]
extern unit Rvideo_view_set_fullscreen_callback(uint32 view, VideoViewFullscreenCallback callback, nativeint user_data)

/// The state the button shows (also set by its clicks).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rvideo_view_set_fullscreen", ExactSpelling = true)>]
extern unit Rvideo_view_set_fullscreen(uint32 view, int fullscreen)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rvideo_view_is_fullscreen", ExactSpelling = true)>]
extern int Rvideo_view_is_fullscreen(uint32 view)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rpdf_document_create", ExactSpelling = true)>]
extern uint32 Rpdf_document_create()

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rpdf_document_delete", ExactSpelling = true)>]
extern unit Rpdf_document_delete(uint32 document)

/// The information of the document, shown by readers (the title in their window).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rpdf_document_set_title", ExactSpelling = true)>]
extern unit Rpdf_document_set_title(uint32 document, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string title)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rpdf_document_set_author", ExactSpelling = true)>]
extern unit Rpdf_document_set_author(uint32 document, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string author)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rpdf_document_set_subject", ExactSpelling = true)>]
extern unit Rpdf_document_set_subject(uint32 document, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string subject)

/// Adds a page of a size in points; drawing goes to it. Returns its index, -1 for an invalid size.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rpdf_document_add_page", ExactSpelling = true)>]
extern int Rpdf_document_add_page(uint32 document, float32 width, float32 height)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rpdf_document_get_page_count", ExactSpelling = true)>]
extern int Rpdf_document_get_page_count(uint32 document)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rpdf_document_set_fill_color", ExactSpelling = true)>]
extern unit Rpdf_document_set_fill_color(uint32 document, float32 r, float32 g, float32 b, float32 a)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rpdf_document_set_stroke_color", ExactSpelling = true)>]
extern unit Rpdf_document_set_stroke_color(uint32 document, float32 r, float32 g, float32 b, float32 a)

/// Width of the lines and outlines, in points (default 1).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rpdf_document_set_line_width", ExactSpelling = true)>]
extern unit Rpdf_document_set_line_width(uint32 document, float32 width)

/// A rectangle, its corners rounded by `radius`; `paint` is a bitmask of RPdfPaint.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rpdf_document_draw_rect", ExactSpelling = true)>]
extern unit Rpdf_document_draw_rect(uint32 document, float32 x, float32 y, float32 width, float32 height, float32 radius, uint32 paint)

/// The ellipse inside a rectangle.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rpdf_document_draw_ellipse", ExactSpelling = true)>]
extern unit Rpdf_document_draw_ellipse(uint32 document, float32 x, float32 y, float32 width, float32 height, uint32 paint)

/// A line in the stroke color.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rpdf_document_draw_line", ExactSpelling = true)>]
extern unit Rpdf_document_draw_line(uint32 document, float32 x1, float32 y1, float32 x2, float32 y2)

/// Adds a TrueType font (.ttf) to the document (the data is
/// copied, and embedded in the file). Returns its number for
/// Rpdf_document_set_font, -1 when it is not a TrueType font.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rpdf_document_add_font", ExactSpelling = true)>]
extern int Rpdf_document_add_font(uint32 document, nativeint data, unativeint data_size)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rpdf_document_add_font_from_file", ExactSpelling = true)>]
extern int Rpdf_document_add_font_from_file(uint32 document, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string path)

/// The font of the text drawn next: an RPdfFont or a number of Rpdf_document_add_font, a size in points, a bitmask of RPdfTextStyle.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rpdf_document_set_font", ExactSpelling = true)>]
extern unit Rpdf_document_set_font(uint32 document, int font, float32 size, uint32 style)

/// Distance between two lines of text in the current font.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rpdf_document_get_line_height", ExactSpelling = true)>]
extern float32 Rpdf_document_get_line_height(uint32 document)

/// Width of a text in the current font, in points (of its widest line).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rpdf_document_measure_text", ExactSpelling = true)>]
extern float32 Rpdf_document_measure_text(uint32 document, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string text)

/// Text in the fill color, the top of its first line at y ('\n'
/// starts a line below). Returns its width.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rpdf_document_draw_text", ExactSpelling = true)>]
extern float32 Rpdf_document_draw_text(uint32 document, float32 x, float32 y, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string text)

/// Text wrapped at the spaces to fit `width`, each line placed by
/// `align` (R_HALIGN_LEFT, R_HALIGN_CENTER or R_HALIGN_RIGHT). Returns the
/// height it took.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rpdf_document_draw_paragraph", ExactSpelling = true)>]
extern float32 Rpdf_document_draw_paragraph(uint32 document, float32 x, float32 y, float32 width, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string text, HAlign align)

/// A picture of RGBA8 pixels stretched over a rectangle. A width or
/// height of 0 keeps the proportions of the picture; both 0: 96 pixels per inch.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rpdf_document_draw_image", ExactSpelling = true)>]
extern unit Rpdf_document_draw_image(uint32 document, float32 x, float32 y, float32 width, float32 height, nativeint rgba, int pixels_width, int pixels_height)

/// What a window shows (Rwindow_capture), as a picture: a report of
/// the screen, a chart. A width and height of 0: the size it has on the
/// screen. Returns R_FALSE when the window cannot be captured.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rpdf_document_draw_window", ExactSpelling = true)>]
extern int Rpdf_document_draw_window(uint32 document, uint32 window, float32 x, float32 y, float32 width, float32 height)

/// Writes the file. Returns R_FALSE when it cannot be written.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rpdf_document_save", ExactSpelling = true)>]
extern int Rpdf_document_save(uint32 document, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string path)

/// The file in memory (followed by a '\0' not counted), to release with Rmemory_free; `size` receives its length.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rpdf_document_save_memory", ExactSpelling = true)>]
extern nativeint Rpdf_document_save_memory(uint32 document, nativeint size)

/// Prints a PDF document with the print system: on macOS the print
/// panel, on Windows the print dialog (the pages are drawn by PDFium, see
/// PDF VIEW), on Linux and the other systems CUPS (lp or lpr) after a
/// dialog of Raven that chooses the printer. It waits until the job is
/// sent. `desc` may be NULL. Returns R_FALSE when cancelled or when it
/// cannot print. Not in the browser.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rpdf_print", ExactSpelling = true)>]
extern int Rpdf_print(nativeint desc, nativeint data, unativeint data_size)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rpdf_print_file", ExactSpelling = true)>]
extern int Rpdf_print_file(nativeint desc, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string path)

/// Prints a document written by the application.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rpdf_document_print", ExactSpelling = true)>]
extern int Rpdf_document_print(uint32 document, nativeint desc)

/// text Initial content, or NULL.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtext_editor_create", ExactSpelling = true)>]
extern uint32 Rtext_editor_create([<MarshalAs(UnmanagedType.LPUTF8Str)>] string text)

/// Replaces the whole text. The history of undo is cleared; the changed callback is not called.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtext_editor_set_text", ExactSpelling = true)>]
extern unit Rtext_editor_set_text(uint32 editor, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string text)

/// Returns: The whole text, lines separated by '\n'. Valid until the next call or the next edit.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtext_editor_get_text", ExactSpelling = true)>]
extern nativeint Rtext_editor_get_text(uint32 editor)

/// Returns: The number of bytes of Rtext_editor_get_text.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtext_editor_get_length", ExactSpelling = true)>]
extern int Rtext_editor_get_length(uint32 editor)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtext_editor_get_line_count", ExactSpelling = true)>]
extern int Rtext_editor_get_line_count(uint32 editor)

/// Returns: One line, without its line break. Valid until the next edit. NULL when `line` is out of range.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtext_editor_get_line", ExactSpelling = true)>]
extern nativeint Rtext_editor_get_line(uint32 editor, int line)

/// Types a text at the cursor, replacing the selection, as the user
/// would (at every cursor when there are several): it can be undone and
/// the changed callback is called.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtext_editor_insert_text", ExactSpelling = true)>]
extern unit Rtext_editor_insert_text(uint32 editor, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string text)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtext_editor_set_cursor", ExactSpelling = true)>]
extern unit Rtext_editor_set_cursor(uint32 editor, int line, int column)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtext_editor_get_cursor", ExactSpelling = true)>]
extern unit Rtext_editor_get_cursor(uint32 editor, nativeint line, nativeint column)

/// Selects from one position to another; the cursor is on the second.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtext_editor_select", ExactSpelling = true)>]
extern unit Rtext_editor_select(uint32 editor, int from_line, int from_column, int to_line, int to_column)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtext_editor_select_all", ExactSpelling = true)>]
extern unit Rtext_editor_select_all(uint32 editor)

/// Start and end of the selection, in the order of the text. Returns R_FALSE when nothing is selected.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtext_editor_get_selection", ExactSpelling = true)>]
extern int Rtext_editor_get_selection(uint32 editor, nativeint from_line, nativeint from_column, nativeint to_line, nativeint to_column)

/// Returns: The selected text, "" when there is none. Valid until the next call or the next edit.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtext_editor_get_selected_text", ExactSpelling = true)>]
extern nativeint Rtext_editor_get_selected_text(uint32 editor)

/// Scrolls so that a line is visible.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtext_editor_scroll_to_line", ExactSpelling = true)>]
extern unit Rtext_editor_scroll_to_line(uint32 editor, int line)

/// Adds a cursor (a caret) to the editor; the main cursor stays
/// the main one. A cursor over another one, or at the place of another
/// caret, becomes one with it. Rtext_editor_set_cursor,
/// Rtext_editor_select and Rtext_editor_set_text go back to one cursor.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtext_editor_add_cursor", ExactSpelling = true)>]
extern unit Rtext_editor_add_cursor(uint32 editor, int line, int column)

/// Adds a cursor that selects from one position to another (its caret on the second).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtext_editor_add_selection", ExactSpelling = true)>]
extern unit Rtext_editor_add_selection(uint32 editor, int from_line, int from_column, int to_line, int to_column)

/// Returns: The number of cursors, the main one included (1 at least).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtext_editor_get_cursor_count", ExactSpelling = true)>]
extern int Rtext_editor_get_cursor_count(uint32 editor)

/// A cursor by its index, in the order of the text (0 for the
/// first): its caret and the anchor of its selection (the same position
/// when nothing is selected). Returns R_FALSE when `index` is out of range.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtext_editor_get_cursor_at", ExactSpelling = true)>]
extern int Rtext_editor_get_cursor_at(uint32 editor, int index, nativeint line, nativeint column, nativeint anchor_line, nativeint anchor_column)

/// Returns: The index of the main cursor, in the order of Rtext_editor_get_cursor_at.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtext_editor_get_main_cursor", ExactSpelling = true)>]
extern int Rtext_editor_get_main_cursor(uint32 editor)

/// Back to the main cursor alone, as Escape does.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtext_editor_clear_cursors", ExactSpelling = true)>]
extern unit Rtext_editor_clear_cursors(uint32 editor)

/// What Ctrl+D does: with nothing selected, selects the word at
/// each caret; else adds a cursor on the next occurrence of the main
/// selection (with its case, a whole word when it was selected so) that no
/// cursor selects, going on from the start of the text. Returns R_FALSE
/// when there is none.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtext_editor_add_next_occurrence", ExactSpelling = true)>]
extern int Rtext_editor_add_next_occurrence(uint32 editor)

/// What Ctrl+Shift+L does: a cursor on every occurrence of the main selection (or of the word at the caret). Returns their number.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtext_editor_select_all_occurrences", ExactSpelling = true)>]
extern int Rtext_editor_select_all_occurrences(uint32 editor)

/// Folds the region that starts at a line: the lines after it, up
/// to the one before the bracket that closes it (or to the last one more
/// indented), are hidden. When the line starts none, or it is folded
/// already, the nearest region around the line is folded. Cursors in it
/// go to the end of its first line. Returns R_FALSE when there is none.
/// Line numbers stay those of the text. Folds follow the lines when text
/// is added or removed elsewhere; editing a hidden line (or the line break
/// of the first line) unfolds its region, and so does a match of the
/// search or a cursor that goes into it.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtext_editor_fold", ExactSpelling = true)>]
extern int Rtext_editor_fold(uint32 editor, int line)

/// Unfolds the region that starts at a line, or what hides it. Returns R_FALSE when nothing was folded there.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtext_editor_unfold", ExactSpelling = true)>]
extern int Rtext_editor_unfold(uint32 editor, int line)

/// Folds every region, those inside others too.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtext_editor_fold_all", ExactSpelling = true)>]
extern unit Rtext_editor_fold_all(uint32 editor)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtext_editor_unfold_all", ExactSpelling = true)>]
extern unit Rtext_editor_unfold_all(uint32 editor)

/// Returns: R_TRUE when a folded region starts at this line.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtext_editor_is_folded", ExactSpelling = true)>]
extern int Rtext_editor_is_folded(uint32 editor, int line)

/// Returns: R_TRUE when the line is hidden in a folded region.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtext_editor_is_line_hidden", ExactSpelling = true)>]
extern int Rtext_editor_is_line_hidden(uint32 editor, int line)

/// Returns: The last line of the region that starts at a line (folded or not), -1 when it starts none.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtext_editor_get_fold_end", ExactSpelling = true)>]
extern int Rtext_editor_get_fold_end(uint32 editor, int line)

/// R_FALSE unfolds everything and stops folding: no markers, and
/// Ctrl+Shift+[ / ] go to the shortcuts of the window. On by default.
/// XML: Folding="false".
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtext_editor_set_folding", ExactSpelling = true)>]
extern unit Rtext_editor_set_folding(uint32 editor, int enabled)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtext_editor_get_folding", ExactSpelling = true)>]
extern int Rtext_editor_get_folding(uint32 editor)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtext_editor_undo", ExactSpelling = true)>]
extern unit Rtext_editor_undo(uint32 editor)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtext_editor_redo", ExactSpelling = true)>]
extern unit Rtext_editor_redo(uint32 editor)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtext_editor_can_undo", ExactSpelling = true)>]
extern int Rtext_editor_can_undo(uint32 editor)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtext_editor_can_redo", ExactSpelling = true)>]
extern int Rtext_editor_can_redo(uint32 editor)

/// A read-only editor can still be scrolled, selected and copied.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtext_editor_set_read_only", ExactSpelling = true)>]
extern unit Rtext_editor_set_read_only(uint32 editor, int read_only)

/// Long lines continue on the next row instead of scrolling sideways. Off by default.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtext_editor_set_word_wrap", ExactSpelling = true)>]
extern unit Rtext_editor_set_word_wrap(uint32 editor, int enabled)

/// Shows the line numbers in a margin. Off by default.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtext_editor_set_line_numbers", ExactSpelling = true)>]
extern unit Rtext_editor_set_line_numbers(uint32 editor, int enabled)

/// Width of a tab, in spaces (4 by default).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtext_editor_set_tab_size", ExactSpelling = true)>]
extern unit Rtext_editor_set_tab_size(uint32 editor, int spaces)

/// R_TRUE makes the Tab key insert spaces instead of a tab character. Off by default.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtext_editor_set_tab_inserts_spaces", ExactSpelling = true)>]
extern unit Rtext_editor_set_tab_inserts_spaces(uint32 editor, int enabled)

/// The same as Rtext_editor_set_language with "XML", "C" or NULL.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtext_editor_set_syntax", ExactSpelling = true)>]
extern unit Rtext_editor_set_syntax(uint32 editor, Syntax syntax)

/// font R_INVALID_ID uses the font of the theme (or the fixed-width
/// font, with a language).
/// size 0 uses the font size of the theme.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtext_editor_set_font", ExactSpelling = true)>]
extern unit Rtext_editor_set_font(uint32 editor, uint32 font, float32 size)

/// Text shown, dimmed, while the editor is empty.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtext_editor_set_placeholder", ExactSpelling = true)>]
extern unit Rtext_editor_set_placeholder(uint32 editor, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string text)

/// Zoom of the text: a factor of its font size, 1 = 100 % (0.5 .. 4).
/// The user zooms with Ctrl + wheel (around the pointer), Ctrl + '+',
/// Ctrl + '-' and Ctrl + 0 (back to 100 %), keypad included. Set by the
/// program, the top of the view stays and the zoom callback is not called.
/// XML: Zoom="1.25".
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtext_editor_set_zoom", ExactSpelling = true)>]
extern unit Rtext_editor_set_zoom(uint32 editor, float32 zoom)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtext_editor_get_zoom", ExactSpelling = true)>]
extern float32 Rtext_editor_get_zoom(uint32 editor)

/// R_FALSE: Ctrl + wheel and the keys do not zoom (the wheel scrolls). On by default. XML: Zoomable="false".
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtext_editor_set_zoomable", ExactSpelling = true)>]
extern unit Rtext_editor_set_zoomable(uint32 editor, int zoomable)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtext_editor_set_zoom_callback", ExactSpelling = true)>]
extern unit Rtext_editor_set_zoom_callback(uint32 editor, TextEditorZoomCallback callback, nativeint user_data)

/// Declares a language, or replaces the one that has this name: to
/// add words to a built-in language, read it with Rlanguage_get, change
/// what you want and register it again. The strings are copied.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rlanguage_register", ExactSpelling = true)>]
extern int Rlanguage_register(nativeint desc)

/// Reads the description of a language. The strings belong to the library. Returns R_FALSE when it is unknown.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rlanguage_get", ExactSpelling = true)>]
extern int Rlanguage_get([<MarshalAs(UnmanagedType.LPUTF8Str)>] string name, nativeint desc)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rlanguage_get_count", ExactSpelling = true)>]
extern int Rlanguage_get_count()

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rlanguage_get_name", ExactSpelling = true)>]
extern nativeint Rlanguage_get_name(int index)

/// Returns: The name of the language of a file, from its extension, or NULL.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rlanguage_for_file", ExactSpelling = true)>]
extern nativeint Rlanguage_for_file([<MarshalAs(UnmanagedType.LPUTF8Str)>] string path)

/// Gives the editor a language, by name ("C++", "Python"...), by
/// another usual name ("cpp", "js") or by the extension of its files
/// ("rs"). NULL or "" removes it. An editor with a language uses the
/// fixed-width font unless it was given a font.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtext_editor_set_language", ExactSpelling = true)>]
extern unit Rtext_editor_set_language(uint32 editor, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string name)

/// Returns: The name of the language of the editor, or "".
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtext_editor_get_language", ExactSpelling = true)>]
extern nativeint Rtext_editor_get_language(uint32 editor)

/// R_TRUE makes the editor an editor of Markdown (the "Markdown"
/// language; Markdown="true" in XML): the text stays as it is written,
/// and what it formats shows while typing, strong text in bold,
/// emphasized text in italic, titles in bold, code, links and marks in
/// their colors. A label with Rlabel_set_markdown shows the same text
/// formatted. R_FALSE removes the language.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtext_editor_set_markdown", ExactSpelling = true)>]
extern unit Rtext_editor_set_markdown(uint32 editor, int enabled)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtext_editor_get_markdown", ExactSpelling = true)>]
extern int Rtext_editor_get_markdown(uint32 editor)

/// Underlines the misspelled words with a wavy line (R_COLOR_SPELLING);
/// a right click on one offers corrections (see SPELL CHECKING in
/// raven_controls.h). Only the lines shown are checked, again when they
/// change. Off by default: it is meant for prose, not for code.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtext_editor_set_spell_check", ExactSpelling = true)>]
extern unit Rtext_editor_set_spell_check(uint32 editor, int enabled)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtext_editor_get_spell_check", ExactSpelling = true)>]
extern int Rtext_editor_get_spell_check(uint32 editor)

/// Language of the spell checking ("en_US", "fr"...). NULL: the default (Rspell_set_language).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtext_editor_set_spell_language", ExactSpelling = true)>]
extern unit Rtext_editor_set_spell_language(uint32 editor, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string language)

/// What the language of the editor makes of the character at a
/// position: the colors come from it. R_TOKEN_TEXT without a language.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtext_editor_get_token", ExactSpelling = true)>]
extern Token Rtext_editor_get_token(uint32 editor, int line, int column)

/// R_FALSE stops the editor from proposing words by itself; Ctrl+Space still does. On by default.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtext_editor_set_completion", ExactSpelling = true)>]
extern unit Rtext_editor_set_completion(uint32 editor, int enabled)

/// Proposes words for what is before the cursor, as Ctrl+Space does.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtext_editor_show_completions", ExactSpelling = true)>]
extern unit Rtext_editor_show_completions(uint32 editor)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtext_editor_is_completing", ExactSpelling = true)>]
extern int Rtext_editor_is_completing(uint32 editor)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtext_editor_set_completion_callback", ExactSpelling = true)>]
extern unit Rtext_editor_set_completion_callback(uint32 editor, CompletionCallback callback, nativeint user_data)

/// Adds a proposal. Only from a completion callback. Proposals that
/// do not start with the prefix are left out; the others keep the order
/// they were added in.
/// detail A few words shown beside it ("function", "int"), or NULL.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtext_editor_add_completion", ExactSpelling = true)>]
extern unit Rtext_editor_add_completion(uint32 editor, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string text, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string detail)

/// Adds a proposal that writes another text than the one it shows
/// and is matched on: "Threshold", listed and filtered as such, that
/// writes "Threshold(" when chosen. Only from a completion callback.
/// insert What replaces the word being typed; NULL or "" is `text`.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtext_editor_add_completion_insert", ExactSpelling = true)>]
extern unit Rtext_editor_add_completion_insert(uint32 editor, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string text, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string detail, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string insert)

/// R_FALSE leaves the words of the language and the names of the
/// text out of the proposals: only the completion callback's are listed
/// (a language server that knows better). On by default.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtext_editor_set_completion_words", ExactSpelling = true)>]
extern unit Rtext_editor_set_completion_words(uint32 editor, int enabled)

/// R_FALSE stops the editor from closing brackets and quotes and
/// from indenting after them. On by default; it only acts with a language.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtext_editor_set_auto_pairs", ExactSpelling = true)>]
extern unit Rtext_editor_set_auto_pairs(uint32 editor, int enabled)

/// Underlines a part of a line and attaches a message to it, shown
/// when the pointer rests there: an error of a compiler, a warning.
/// Markers follow their line when text is added or removed above it, and
/// go away when their own line is edited.
/// to_column -1 for the end of the line.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtext_editor_add_marker", ExactSpelling = true)>]
extern unit Rtext_editor_add_marker(uint32 editor, int line, int from_column, int to_column, MarkerKind kind, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string message)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtext_editor_clear_markers", ExactSpelling = true)>]
extern unit Rtext_editor_clear_markers(uint32 editor)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtext_editor_get_marker_count", ExactSpelling = true)>]
extern int Rtext_editor_get_marker_count(uint32 editor)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtext_editor_set_hover_callback", ExactSpelling = true)>]
extern unit Rtext_editor_set_hover_callback(uint32 editor, TextEditorHoverCallback callback, nativeint user_data)

/// Sets what is searched for, with RSearchFlags, and shows every
/// match of the visible text (theme colors R_COLOR_SEARCH_MATCH and
/// R_COLOR_SEARCH_CURRENT). A match lies on one line: a query with a line
/// break finds nothing. NULL or "" clears the search. The selection does
/// not move; Rtext_editor_find_next goes to a match.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtext_editor_set_search", ExactSpelling = true)>]
extern unit Rtext_editor_set_search(uint32 editor, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string query, uint32 flags)

/// Returns: The text searched for, "" when there is none.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtext_editor_get_search", ExactSpelling = true)>]
extern nativeint Rtext_editor_get_search(uint32 editor)

/// Returns: The RSearchFlags of the search.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtext_editor_get_search_flags", ExactSpelling = true)>]
extern uint32 Rtext_editor_get_search_flags(uint32 editor)

/// Returns: What is wrong with the regular expression searched for (R_SEARCH_REGEX), in English; "" when it is valid. An expression that is not valid finds nothing.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtext_editor_get_search_error", ExactSpelling = true)>]
extern nativeint Rtext_editor_get_search_error(uint32 editor)

/// Selects the next match after the selection (or the cursor),
/// going on from the start of the text after its end, and scrolls to it.
/// Returns R_FALSE when the text has no match.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtext_editor_find_next", ExactSpelling = true)>]
extern int Rtext_editor_find_next(uint32 editor)

/// The same, toward the start: the match before the selection, from the end of the text after its start.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtext_editor_find_previous", ExactSpelling = true)>]
extern int Rtext_editor_find_previous(uint32 editor)

/// Returns: The number of matches in the whole text. Counted once per change of the text or of the search.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtext_editor_get_match_count", ExactSpelling = true)>]
extern int Rtext_editor_get_match_count(uint32 editor)

/// Returns: The index of the selected match (0 for the first in the text), -1 when the selection is not a match.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtext_editor_get_match_index", ExactSpelling = true)>]
extern int Rtext_editor_get_match_index(uint32 editor)

/// Where a match is: its line and the columns of its first byte and
/// of the byte after it. Returns R_FALSE when `index` is out of range.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtext_editor_get_match", ExactSpelling = true)>]
extern int Rtext_editor_get_match(uint32 editor, int index, nativeint line, nativeint from_column, nativeint to_column)

/// Selects a match by its index and scrolls to it. Returns R_FALSE when `index` is out of range.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtext_editor_select_match", ExactSpelling = true)>]
extern int Rtext_editor_select_match(uint32 editor, int index)

/// Replaces the selected match by `replacement` (where $1 is a
/// group of a regular expression: R_SEARCH_REGEX), as one step of the
/// history, then selects the next match. When the selection is not a
/// match, only selects the next one (the user sees what will be replaced).
/// Returns R_TRUE when something was replaced. As with
/// Rtext_editor_insert_text, the changed callback is called.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtext_editor_replace", ExactSpelling = true)>]
extern int Rtext_editor_replace(uint32 editor, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string replacement)

/// Replaces every match by `replacement`, as a single step of the
/// history (one undo puts them all back). Returns the number of matches
/// replaced.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtext_editor_replace_all", ExactSpelling = true)>]
extern int Rtext_editor_replace_all(uint32 editor, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string replacement)

/// Opens the find bar of the editor (Ctrl+F), with the row to
/// replace when `replace` is R_TRUE (Ctrl+H), and gives it the keyboard.
/// Text selected on one line becomes the text searched for.
/// Its texts are English unless the locale has the keys Raven.Find,
/// Raven.Replace, Raven.ReplaceAll, Raven.FindNoResults, Raven.FindCount
/// ("{0} of {1}"), Raven.FindMatchCase, Raven.FindWholeWord,
/// Raven.FindPrevious, Raven.FindNext, Raven.FindClose and
/// Raven.FindToggleReplace.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtext_editor_show_find", ExactSpelling = true)>]
extern unit Rtext_editor_show_find(uint32 editor, int replace)

/// Closes the find bar; the matches are no longer shown, F3 still goes to the next one.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtext_editor_hide_find", ExactSpelling = true)>]
extern unit Rtext_editor_hide_find(uint32 editor)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtext_editor_is_find_shown", ExactSpelling = true)>]
extern int Rtext_editor_is_find_shown(uint32 editor)

/// R_FALSE removes the find bar and its keys (Ctrl+F, Ctrl+H, F3,
/// Cmd+G), which then go to the shortcuts of the window: for an
/// application with its own search, built on Rtext_editor_set_search. On
/// by default. XML: FindBar="false".
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtext_editor_set_find_bar", ExactSpelling = true)>]
extern unit Rtext_editor_set_find_bar(uint32 editor, int enabled)

/// Color of a kind of token in the theme in use, instead of the
/// one Raven picks for dark and for light themes. Theme files set them
/// with &lt;Syntax Keyword="#FF7AB2" String="..."/&gt;.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtheme_set_token_color", ExactSpelling = true)>]
extern unit Rtheme_set_token_color(Token token, float32 r, float32 g, float32 b, float32 a)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtheme_get_token_color", ExactSpelling = true)>]
extern unit Rtheme_get_token_color(Token token, nativeint r, nativeint g, nativeint b, nativeint a)

/// Back to the colors Raven picks.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtheme_clear_token_colors", ExactSpelling = true)>]
extern unit Rtheme_clear_token_colors()

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtext_editor_set_changed_callback", ExactSpelling = true)>]
extern unit Rtext_editor_set_changed_callback(uint32 editor, TextEditorChangedCallback callback, nativeint user_data)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rrich_text_editor_create", ExactSpelling = true)>]
extern uint32 Rrich_text_editor_create()

/// Replaces the document with Markdown (CommonMark: titles, lists, quotes, code, emphasis, links; &lt;u&gt; for underlined). Clears the history. XML: the text inside the element, or Markdown.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rrich_text_editor_set_markdown", ExactSpelling = true)>]
extern unit Rrich_text_editor_set_markdown(uint32 editor, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string markdown)

/// The document as Markdown; set_markdown gives the same document back. Valid until the next call.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rrich_text_editor_get_markdown", ExactSpelling = true)>]
extern nativeint Rrich_text_editor_get_markdown(uint32 editor)

/// Replaces the document with HTML, keeping what it can hold. Clears the history. XML: Html.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rrich_text_editor_set_html", ExactSpelling = true)>]
extern unit Rrich_text_editor_set_html(uint32 editor, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string html)

/// The document as HTML (a fragment: h1-h3, p, ul / ol / li, blockquote, pre, strong, em, u, s, code, a). Valid until the next call.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rrich_text_editor_get_html", ExactSpelling = true)>]
extern nativeint Rrich_text_editor_get_html(uint32 editor)

/// Replaces the document with plain text: a paragraph per line. Clears the history.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rrich_text_editor_set_text", ExactSpelling = true)>]
extern unit Rrich_text_editor_set_text(uint32 editor, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string text)

/// The text without its looks, a line per paragraph. Valid until the next call.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rrich_text_editor_get_text", ExactSpelling = true)>]
extern nativeint Rrich_text_editor_get_text(uint32 editor)

/// Types plain text in place of the selection, as one step of the history (the changed callback is called).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rrich_text_editor_insert_text", ExactSpelling = true)>]
extern unit Rrich_text_editor_insert_text(uint32 editor, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string text)

/// Puts HTML in place of the selection, as pasting it would (one step of the history).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rrich_text_editor_insert_html", ExactSpelling = true)>]
extern unit Rrich_text_editor_insert_html(uint32 editor, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string html)

/// Puts Markdown in place of the selection (one step of the history).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rrich_text_editor_insert_markdown", ExactSpelling = true)>]
extern unit Rrich_text_editor_insert_markdown(uint32 editor, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string markdown)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rrich_text_editor_get_paragraph_count", ExactSpelling = true)>]
extern int Rrich_text_editor_get_paragraph_count(uint32 editor)

/// The text of a paragraph, without its looks. Valid until the next call.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rrich_text_editor_get_paragraph_text", ExactSpelling = true)>]
extern nativeint Rrich_text_editor_get_paragraph_text(uint32 editor, int paragraph)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rrich_text_editor_get_paragraph_block", ExactSpelling = true)>]
extern RichTextBlock Rrich_text_editor_get_paragraph_block(uint32 editor, int paragraph)

/// How deep an item of a list is (0: not in another list).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rrich_text_editor_get_paragraph_indent", ExactSpelling = true)>]
extern int Rrich_text_editor_get_paragraph_indent(uint32 editor, int paragraph)

/// The looks (RRichTextStyle) of the character at `offset` of a paragraph.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rrich_text_editor_get_style_at", ExactSpelling = true)>]
extern uint32 Rrich_text_editor_get_style_at(uint32 editor, int paragraph, int offset)

/// Selects from the anchor to the caret (equal: no selection, the caret there).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rrich_text_editor_set_selection", ExactSpelling = true)>]
extern unit Rrich_text_editor_set_selection(uint32 editor, int anchor_paragraph, int anchor_offset, int caret_paragraph, int caret_offset)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rrich_text_editor_get_selection", ExactSpelling = true)>]
extern unit Rrich_text_editor_get_selection(uint32 editor, nativeint anchor_paragraph, nativeint anchor_offset, nativeint caret_paragraph, nativeint caret_offset)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rrich_text_editor_select_all", ExactSpelling = true)>]
extern unit Rrich_text_editor_select_all(uint32 editor)

/// The selected text, without its looks. Valid until the next call.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rrich_text_editor_get_selected_text", ExactSpelling = true)>]
extern nativeint Rrich_text_editor_get_selected_text(uint32 editor)

/// Turns looks (RRichTextStyle, R_RICH_TEXT_LINK aside) on or off
/// over the selection; with no selection, for what is typed next at the
/// caret.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rrich_text_editor_set_style", ExactSpelling = true)>]
extern unit Rrich_text_editor_set_style(uint32 editor, uint32 style, int enabled)

/// Turns a look off where all the selection has it, else on (Ctrl+B...).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rrich_text_editor_toggle_style", ExactSpelling = true)>]
extern unit Rrich_text_editor_toggle_style(uint32 editor, uint32 style)

/// The looks the whole selection has (with no selection: those
/// that what is typed will have), R_RICH_TEXT_LINK when some of it is a link.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rrich_text_editor_get_style", ExactSpelling = true)>]
extern uint32 Rrich_text_editor_get_style(uint32 editor)

/// Makes the paragraphs of the selection of a kind. Lines of code lose their looks.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rrich_text_editor_set_block", ExactSpelling = true)>]
extern unit Rrich_text_editor_set_block(uint32 editor, RichTextBlock block)

/// The kind of the paragraph of the caret.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rrich_text_editor_get_block", ExactSpelling = true)>]
extern RichTextBlock Rrich_text_editor_get_block(uint32 editor)

/// Indents (`levels` &gt; 0) or outdents the items of lists of the selection (Tab, Shift+Tab).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rrich_text_editor_indent", ExactSpelling = true)>]
extern unit Rrich_text_editor_indent(uint32 editor, int levels)

/// Makes the selection a link to `url` (NULL or "": no link any
/// more). With no selection: the link the caret is in; outside of any, the
/// address is typed as a link.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rrich_text_editor_set_link", ExactSpelling = true)>]
extern unit Rrich_text_editor_set_link(uint32 editor, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string url)

/// The address of the link at the caret (or at the start of the selection), NULL when there is none.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rrich_text_editor_get_link", ExactSpelling = true)>]
extern nativeint Rrich_text_editor_get_link(uint32 editor)

/// Opens the bar where the address of the link of the selection is typed (Ctrl+K).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rrich_text_editor_edit_link", ExactSpelling = true)>]
extern unit Rrich_text_editor_edit_link(uint32 editor)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rrich_text_editor_undo", ExactSpelling = true)>]
extern int Rrich_text_editor_undo(uint32 editor)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rrich_text_editor_redo", ExactSpelling = true)>]
extern int Rrich_text_editor_redo(uint32 editor)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rrich_text_editor_can_undo", ExactSpelling = true)>]
extern int Rrich_text_editor_can_undo(uint32 editor)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rrich_text_editor_can_redo", ExactSpelling = true)>]
extern int Rrich_text_editor_can_redo(uint32 editor)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rrich_text_editor_clear_history", ExactSpelling = true)>]
extern unit Rrich_text_editor_clear_history(uint32 editor)

/// The text can be selected and copied, not changed; links follow on a plain click. XML: ReadOnly.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rrich_text_editor_set_read_only", ExactSpelling = true)>]
extern unit Rrich_text_editor_set_read_only(uint32 editor, int read_only)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rrich_text_editor_is_read_only", ExactSpelling = true)>]
extern int Rrich_text_editor_is_read_only(uint32 editor)

/// Text shown while the document is empty. XML: Placeholder.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rrich_text_editor_set_placeholder", ExactSpelling = true)>]
extern unit Rrich_text_editor_set_placeholder(uint32 editor, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string text)

/// Shows or hides the toolbar (shown by default). XML: Toolbar.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rrich_text_editor_set_toolbar", ExactSpelling = true)>]
extern unit Rrich_text_editor_set_toolbar(uint32 editor, int visible)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rrich_text_editor_get_toolbar", ExactSpelling = true)>]
extern int Rrich_text_editor_get_toolbar(uint32 editor)

/// Formats what is typed as Markdown ("# ", "- ", **bold**...), on by default. XML: MarkdownShortcuts.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rrich_text_editor_set_markdown_shortcuts", ExactSpelling = true)>]
extern unit Rrich_text_editor_set_markdown_shortcuts(uint32 editor, int enabled)

/// Underlines the misspelled words (off by default; widgets/spelling.c, as TextEditor). XML: SpellCheck, SpellLanguage.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rrich_text_editor_set_spell_check", ExactSpelling = true)>]
extern unit Rrich_text_editor_set_spell_check(uint32 editor, int enabled)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rrich_text_editor_set_spell_language", ExactSpelling = true)>]
extern unit Rrich_text_editor_set_spell_language(uint32 editor, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string language)

/// The font of the text (titles are made from it, code is in the monospace font) and its size (0: the theme's). XML: Font, TextSize.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rrich_text_editor_set_font", ExactSpelling = true)>]
extern unit Rrich_text_editor_set_font(uint32 editor, uint32 font, float32 size)

/// Scrolls so that the caret is seen.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rrich_text_editor_scroll_to_caret", ExactSpelling = true)>]
extern unit Rrich_text_editor_scroll_to_caret(uint32 editor)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rrich_text_editor_set_changed_callback", ExactSpelling = true)>]
extern unit Rrich_text_editor_set_changed_callback(uint32 editor, RichTextChangedCallback callback, nativeint user_data)

/// Called when the selection or the caret moved (to update a toolbar of the application).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rrich_text_editor_set_selection_callback", ExactSpelling = true)>]
extern unit Rrich_text_editor_set_selection_callback(uint32 editor, RichTextChangedCallback callback, nativeint user_data)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rrich_text_editor_set_link_callback", ExactSpelling = true)>]
extern unit Rrich_text_editor_set_link_callback(uint32 editor, RichTextLinkCallback callback, nativeint user_data)

/// title Text shown in the bar; NULL shows the title of the window.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rheader_bar_create", ExactSpelling = true)>]
extern uint32 Rheader_bar_create([<MarshalAs(UnmanagedType.LPUTF8Str)>] string title)

/// title NULL shows the title of the window.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rheader_bar_set_title", ExactSpelling = true)>]
extern unit Rheader_bar_set_title(uint32 bar, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string title)

/// buttons Bitmask of RHeaderButtons. All by default; the maximize button only shows on a resizable window.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rheader_bar_set_buttons", ExactSpelling = true)>]
extern unit Rheader_bar_set_buttons(uint32 bar, uint32 buttons)

/// side R_HALIGN_RIGHT: minimize, maximize, close, as on Windows.
/// R_HALIGN_LEFT: three round colored buttons, as on macOS. Until it is
/// set, the side is the one of the system the program runs on (left on
/// macOS, right elsewhere), whatever the look.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rheader_bar_set_button_side", ExactSpelling = true)>]
extern unit Rheader_bar_set_button_side(uint32 bar, HAlign side)

/// align R_HALIGN_CENTER (default) or R_HALIGN_LEFT.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rheader_bar_set_title_align", ExactSpelling = true)>]
extern unit Rheader_bar_set_title_align(uint32 bar, HAlign align)

/// R_TRUE: the title sits in a dark tab hanging from the top edge of
/// the bar (slanted sides, round bottom corners). XML: TitleStyle="Notch".
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rheader_bar_set_title_notch", ExactSpelling = true)>]
extern unit Rheader_bar_set_title_notch(uint32 bar, int notch)

/// R_FALSE removes the background of the bar: for a header that
/// floats above the content (in an Overlay) or sits inside a glass panel.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rheader_bar_set_background", ExactSpelling = true)>]
extern unit Rheader_bar_set_background(uint32 bar, int enabled)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rdock_area_create", ExactSpelling = true)>]
extern uint32 Rdock_area_create()

/// Adds a panel. The dock area takes ownership of the widget.
/// title    Text of its tab.
/// side     Where it goes.
/// relative A panel of the area to split or to share tabs with, or
///                 R_INVALID_ID for the whole area (with R_DOCK_TAB: the
///                 first group of tabs).
/// size     Part of the split space given to the new panel, 0..1
///                 (0 = a half, or a quarter along the whole area).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rdock_area_add_panel", ExactSpelling = true)>]
extern unit Rdock_area_add_panel(uint32 area, uint32 panel, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string title, DockSide side, uint32 relative, float32 size)

/// Moves a panel of the area somewhere else in it.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rdock_area_move_panel", ExactSpelling = true)>]
extern unit Rdock_area_move_panel(uint32 area, uint32 panel, DockSide side, uint32 relative, float32 size)

/// Removes a panel and deletes it.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rdock_area_close_panel", ExactSpelling = true)>]
extern unit Rdock_area_close_panel(uint32 area, uint32 panel)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rdock_area_set_panel_title", ExactSpelling = true)>]
extern unit Rdock_area_set_panel_title(uint32 area, uint32 panel, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string title)

/// Icon drawn before the title of the tab of a panel (and on the chip while it is dragged).
/// texture Texture of the icon, R_INVALID_ID removes it.
/// u0,v0,u1,v1 Region of the texture (0, 0, 1, 1 : all of it).
/// tint    R_TRUE: the texture is a mask drawn in the text color of the tab (monochrome icons).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rdock_area_set_panel_icon", ExactSpelling = true)>]
extern unit Rdock_area_set_panel_icon(uint32 area, uint32 panel, uint32 texture, float32 u0, float32 v0, float32 u1, float32 v1, int tint)

/// R_FALSE removes the close button of the tab of a panel. Panels can be closed by default.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rdock_area_set_panel_closable", ExactSpelling = true)>]
extern unit Rdock_area_set_panel_closable(uint32 area, uint32 panel, int closable)

/// Takes a panel out of the arrangement without deleting it (a
/// window of an application closed from its menu). Its tab disappears
/// and its neighbours take its place; the area remembers where it was.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rdock_area_hide_panel", ExactSpelling = true)>]
extern unit Rdock_area_hide_panel(uint32 area, uint32 panel)

/// Puts a hidden panel back where it was, and brings its tab to the front (also for a panel that is not hidden).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rdock_area_open_panel", ExactSpelling = true)>]
extern unit Rdock_area_open_panel(uint32 area, uint32 panel)

/// Returns: R_TRUE when the panel is in the arrangement (not hidden), shown or behind another tab.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rdock_area_is_panel_open", ExactSpelling = true)>]
extern int Rdock_area_is_panel_open(uint32 area, uint32 panel)

/// R_TRUE: the close button of a tab hides its panel
/// (Rdock_area_hide_panel) instead of deleting it. XML: CloseHides="true".
/// The close callback is asked first either way.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rdock_area_set_close_hides", ExactSpelling = true)>]
extern unit Rdock_area_set_close_hides(uint32 area, int hides)

/// Brings the tab of a panel to the front.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rdock_area_show_panel", ExactSpelling = true)>]
extern unit Rdock_area_show_panel(uint32 area, uint32 panel)

/// Returns: R_TRUE when the panel is the one shown in its group of tabs.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rdock_area_is_panel_shown", ExactSpelling = true)>]
extern int Rdock_area_is_panel_shown(uint32 area, uint32 panel)

/// R_FALSE stops the user from moving the panels (the borders can still be dragged).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rdock_area_set_movable", ExactSpelling = true)>]
extern unit Rdock_area_set_movable(uint32 area, int movable)

/// Describes how the panels are arranged, as a short text to keep
/// in a settings file. Panels are named by their widget name
/// (Rwidget_set_name): unnamed panels are not part of the description.
/// Returns: A string valid until the next call.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rdock_area_save_layout", ExactSpelling = true)>]
extern nativeint Rdock_area_save_layout(uint32 area)

/// Arranges the panels as a saved description says. Panels of the
/// area that the description does not name keep a place; names it has
/// that match no panel are ignored in legacy descriptions. Versioned
/// descriptions with floating cards reject unknown or duplicate names.
/// Returns: R_FALSE when the text is not a layout (nothing is changed).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rdock_area_load_layout", ExactSpelling = true)>]
extern int Rdock_area_load_layout(uint32 area, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string layout)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rdock_area_set_close_callback", ExactSpelling = true)>]
extern unit Rdock_area_set_close_callback(uint32 area, DockCloseCallback callback, nativeint user_data)

/// Tearing: a tab dragged out of the area takes its panel to a
/// window of its own (a floating area of the same family), and a tab
/// dragged from such a window over the area docks it back where it is
/// dropped. A double click on the tab of a floating window, or closing
/// that window, puts its panels back where they were. Dragging the only
/// tab of a floating window moves the window. R_TRUE by default; XML:
/// Tearable="false". The functions of this area that take a panel also
/// work on its panels that are in floating windows.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rdock_area_set_tearable", ExactSpelling = true)>]
extern unit Rdock_area_set_tearable(uint32 area, int tearable)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rdock_area_is_tearable", ExactSpelling = true)>]
extern int Rdock_area_is_tearable(uint32 area)

/// Default for future floats/tears; existing floating panels keep their mode.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rdock_area_set_float_mode", ExactSpelling = true)>]
extern unit Rdock_area_set_float_mode(uint32 area, DockFloatMode mode)

/// How the windows of torn-off panels are made (native windows,
/// R_DOCK_FLOAT_WINDOW; in-window cards are not windows).
/// flags    RWindowFlags they are created with: R_WINDOW_NO_RESIZE,
///                 R_WINDOW_BORDERLESS, R_WINDOW_CUSTOM_HEADER and
///                 R_WINDOW_TRANSPARENT (the others are ignored).
///                 R_WINDOW_DEFAULT by default.
/// callback May be NULL: the floating area is the whole window.
/// Dragging the only tab of such a window still moves it, and closing
/// it (its header bar's close button too) docks its panels back.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rdock_area_set_float_window", ExactSpelling = true)>]
extern unit Rdock_area_set_float_window(uint32 area, uint32 flags, DockFloatWindowCallback callback, nativeint user_data)

/// Floats a panel. Native mode: screen x/y; in-window mode: window-local logical x/y. Returns its containing window.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rdock_area_float_panel", ExactSpelling = true)>]
extern uint32 Rdock_area_float_panel(uint32 area, uint32 panel, int x, int y)

/// A floating panel goes back where it was in the area.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rdock_area_dock_panel", ExactSpelling = true)>]
extern unit Rdock_area_dock_panel(uint32 area, uint32 panel)

/// The window a floating panel is in, R_INVALID_ID when it is docked in the area.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rdock_area_get_panel_window", ExactSpelling = true)>]
extern uint32 Rdock_area_get_panel_window(uint32 area, uint32 panel)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rdock_area_set_changed_callback", ExactSpelling = true)>]
extern unit Rdock_area_set_changed_callback(uint32 area, DockChangedCallback callback, nativeint user_data)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Risland_create", ExactSpelling = true)>]
extern uint32 Risland_create()

/// Unfolds or folds the island. The changed callback is not called.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Risland_set_expanded", ExactSpelling = true)>]
extern unit Risland_set_expanded(uint32 island, int expanded)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Risland_is_expanded", ExactSpelling = true)>]
extern int Risland_is_expanded(uint32 island)

/// Unfolds the island, and folds it back by itself after a while:
/// to tell something to the user. It stays open while the pointer is on it.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Risland_expand_for", ExactSpelling = true)>]
extern unit Risland_expand_for(uint32 island, float seconds)

/// R_TRUE (default): the island unfolds under the pointer and folds back when it leaves.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Risland_set_expand_on_hover", ExactSpelling = true)>]
extern unit Risland_set_expand_on_hover(uint32 island, int enabled)

/// R_TRUE (default): a click on the island unfolds or folds it.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Risland_set_expand_on_click", ExactSpelling = true)>]
extern unit Risland_set_expand_on_click(uint32 island, int enabled)

/// R_TRUE gives the island square upper corners: a notch that hangs
/// from the edge it touches, instead of a capsule that floats under it.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Risland_set_attached", ExactSpelling = true)>]
extern unit Risland_set_attached(uint32 island, int attached)

/// R_TRUE: on a screen with a camera housing at its top (the notch
/// of a MacBook), the island of a window (Rwindow_set_island) lives in the
/// housing itself, in a window of its own anchored to the screen: it stays
/// there when the window is moved, and takes the mouse and the keyboard as
/// usual. Folded, it is the housing grown into two ears: the first Spacer
/// of its folded content becomes the room of the camera (what is before
/// it shows on the left, what is after on the right). Unfolded, its
/// content starts under the camera.
///
/// It is in the housing while its window is the last one of the
/// application the user worked in, is shown, and is on that screen; it
/// goes back into its window otherwise, and on the window systems and
/// screens without a housing (where nothing changes). XML: Notch="true".
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Risland_set_notch", ExactSpelling = true)>]
extern unit Risland_set_notch(uint32 island, int enabled)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Risland_get_notch", ExactSpelling = true)>]
extern int Risland_get_notch(uint32 island)

/// R_TRUE while the island is in the camera housing of the screen.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Risland_is_in_notch", ExactSpelling = true)>]
extern int Risland_is_in_notch(uint32 island)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Risland_set_changed_callback", ExactSpelling = true)>]
extern unit Risland_set_changed_callback(uint32 island, IslandChangedCallback callback, nativeint user_data)

/// Shows a widget (usually an island) floating at the top of a
/// window, in the middle, above its content. The window takes ownership;
/// the previous one is deleted. R_INVALID_ID removes it. The padding of
/// its slot (Rslot_set_padding) is its distance from the top edge.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwindow_set_island", ExactSpelling = true)>]
extern unit Rwindow_set_island(uint32 window, uint32 widget)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwindow_get_island", ExactSpelling = true)>]
extern uint32 Rwindow_get_island(uint32 window)

/// A progress bar on the icon of the application: on the button of
/// the window in the taskbar (Windows), on the icon in the Dock (macOS),
/// on the launcher (Linux). There is one icon for the whole application in
/// the Dock and the launchers: the last window that set it is shown.
/// value From 0 to 1 (not used by NONE and INDETERMINATE).
/// Returns: R_FALSE where the system shows no progress.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwindow_set_taskbar_progress", ExactSpelling = true)>]
extern int Rwindow_set_taskbar_progress(uint32 window, TaskbarProgress state, float32 value)

/// Asks the user to look at the window when it is not the active
/// one: its taskbar button flashes (Windows), the icon bounces in the
/// Dock (macOS), the window is marked urgent (X11, the launchers of
/// Linux). `critical`: until the user comes to the window; otherwise a few
/// times. Nothing happens when the window is already the active one.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwindow_request_attention", ExactSpelling = true)>]
extern int Rwindow_request_attention(uint32 window, int critical)

/// A short text on the icon of the application: a number of unread
/// messages, "!". macOS: the badge of the Dock. Windows: a small round
/// icon on the taskbar buttons of the windows, drawn from the text (one
/// to three characters fit). Linux: a number only (the text is read as
/// one; anything else shows nothing). NULL or "": no badge.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtaskbar_set_badge", ExactSpelling = true)>]
extern int Rtaskbar_set_badge([<MarshalAs(UnmanagedType.LPUTF8Str)>] string text)

/// The menu of the icon of the application in the Dock (macOS),
/// above the entries of the system. A MENU without a parent: its
/// MenuItems fire as when chosen in a window (clicked callback, action),
/// and what changes in it shows the next time the menu opens.
/// R_INVALID_ID: none. R_FALSE where the system has no such menu.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtaskbar_set_menu", ExactSpelling = true)>]
extern int Rtaskbar_set_menu(uint32 menu)

/// The tasks of the jump list of Windows (right click on the button
/// of the application in the taskbar, or on its tile in the Start menu).
/// Choosing one starts the application again with its arguments: the
/// application reads them as any other command line. count 0: none.
/// R_FALSE where there is no jump list.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtaskbar_set_jump_list", ExactSpelling = true)>]
extern int Rtaskbar_set_jump_list(nativeint tasks, int count)

/// Returns: R_TRUE when the system shows tray icons: always on Windows and
/// macOS; on Linux, when a host of StatusNotifierItem runs (the panel of
/// the desktop). An icon made where none runs yet appears when one starts.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtray_is_supported", ExactSpelling = true)>]
extern int Rtray_is_supported()

/// Puts an icon of the application beside the clock. While one
/// exists, the application goes on running when its last window closes
/// (Ris_running): Rquit (or the action app.quit) ends it.
/// Returns: R_INVALID_ID where the system has none.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtray_create", ExactSpelling = true)>]
extern uint32 Rtray_create()

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtray_destroy", ExactSpelling = true)>]
extern unit Rtray_destroy(uint32 tray)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtray_is_valid", ExactSpelling = true)>]
extern int Rtray_is_valid(uint32 tray)

/// The picture, from tightly packed RGBA8 pixels (straight alpha);
/// the system scales it (16 to 32 pixels square fit everywhere). Copied.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtray_set_icon", ExactSpelling = true)>]
extern unit Rtray_set_icon(uint32 tray, nativeint rgba, int width, int height)

/// The text shown when the pointer rests on the icon (and its title for the Linux panels).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtray_set_tooltip", ExactSpelling = true)>]
extern unit Rtray_set_tooltip(uint32 tray, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string text)

/// The menu the system shows for the icon: on a right click
/// (Windows, Linux), on a click (macOS). A MENU without a parent, whose
/// MenuItems fire as when chosen in a window; what changes in it shows
/// the next time it opens. R_INVALID_ID: none.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtray_set_menu", ExactSpelling = true)>]
extern unit Rtray_set_menu(uint32 tray, uint32 menu)

/// Called on a click: the left button (activate), the right one
/// when there is no menu, the middle one. On macOS an icon with a menu
/// opens it instead.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtray_set_clicked_callback", ExactSpelling = true)>]
extern unit Rtray_set_clicked_callback(uint32 tray, TrayClickedCallback callback, nativeint user_data)

/// A short text shown beside the icon (macOS menu bar), drawn by the
/// system in its own font and colors; the item widens to fit it. NULL or
/// "": the icon alone. Systems that show no text there ignore it (the
/// tooltip is the place for it).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtray_set_title", ExactSpelling = true)>]
extern unit Rtray_set_title(uint32 tray, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string text)

/// Where the icon is on the screen, in the units and coordinates of
/// Rwindow_set_position (a window can then open just under it).
/// Returns: R_FALSE when the system does not tell (the outputs are then 0).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtray_get_rect", ExactSpelling = true)>]
extern int Rtray_get_rect(uint32 tray, nativeint x, nativeint y, nativeint width, nativeint height)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rcolor_picker_create", ExactSpelling = true)>]
extern uint32 Rcolor_picker_create()

/// Sets the color (0..1 each). The callback is not called.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rcolor_picker_set_color", ExactSpelling = true)>]
extern unit Rcolor_picker_set_color(uint32 picker, float32 r, float32 g, float32 b, float32 a)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rcolor_picker_get_color", ExactSpelling = true)>]
extern unit Rcolor_picker_get_color(uint32 picker, nativeint r, nativeint g, nativeint b, nativeint a)

/// The same color as hue (0..360), saturation and value (0..1).
/// The picker remembers the hue of a gray and the saturation of black,
/// which red, green and blue cannot tell.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rcolor_picker_set_hsv", ExactSpelling = true)>]
extern unit Rcolor_picker_set_hsv(uint32 picker, float32 hue, float32 saturation, float32 value)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rcolor_picker_get_hsv", ExactSpelling = true)>]
extern unit Rcolor_picker_get_hsv(uint32 picker, nativeint hue, nativeint saturation, nativeint value)

/// Sets the color from text: "#RGB", "#RRGGBB", "#RRGGBBAA" (the
/// '#' may be left out) or one of the color names of the XML attributes.
/// A code without opacity leaves the opacity as it is.
/// Returns: R_FALSE when the text is not a color (the color is unchanged).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rcolor_picker_set_hex", ExactSpelling = true)>]
extern int Rcolor_picker_set_hex(uint32 picker, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string text)

/// Returns: "#RRGGBB", or "#RRGGBBAA" when the opacity is shown and not full. Valid until the color changes.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rcolor_picker_get_hex", ExactSpelling = true)>]
extern nativeint Rcolor_picker_get_hex(uint32 picker)

/// R_TRUE (default) shows the opacity strip and the fourth number. R_FALSE: colors are opaque.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rcolor_picker_set_alpha_enabled", ExactSpelling = true)>]
extern unit Rcolor_picker_set_alpha_enabled(uint32 picker, int enabled)

/// The color shown next to the current one, to compare with what
/// was there before: clicking it comes back to it. Rcolor_picker_set_color
/// does not change it; a popup picker takes it when it opens.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rcolor_picker_set_previous_color", ExactSpelling = true)>]
extern unit Rcolor_picker_set_previous_color(uint32 picker, float32 r, float32 g, float32 b, float32 a)

/// Adds a color to the row of swatches: one click takes it.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rcolor_picker_add_swatch", ExactSpelling = true)>]
extern unit Rcolor_picker_add_swatch(uint32 picker, float32 r, float32 g, float32 b, float32 a)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rcolor_picker_clear_swatches", ExactSpelling = true)>]
extern unit Rcolor_picker_clear_swatches(uint32 picker)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rcolor_picker_get_swatch_count", ExactSpelling = true)>]
extern int Rcolor_picker_get_swatch_count(uint32 picker)

/// R_TRUE turns the widget into a swatch that opens the picker in a popup.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rcolor_picker_set_popup", ExactSpelling = true)>]
extern unit Rcolor_picker_set_popup(uint32 picker, int popup)

/// R_TRUE hides the code and the numbers: only the square, the strips and the swatches.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rcolor_picker_set_compact", ExactSpelling = true)>]
extern unit Rcolor_picker_set_compact(uint32 picker, int compact)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rcolor_picker_set_changed_callback", ExactSpelling = true)>]
extern unit Rcolor_picker_set_changed_callback(uint32 picker, ColorChangedCallback callback, nativeint user_data)

/// Red, green, blue (0..1) to hue (0..360), saturation, value (0..1).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rcolor_rgb_to_hsv", ExactSpelling = true)>]
extern unit Rcolor_rgb_to_hsv(float32 r, float32 g, float32 b, nativeint hue, nativeint saturation, nativeint value)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rcolor_hsv_to_rgb", ExactSpelling = true)>]
extern unit Rcolor_hsv_to_rgb(float32 hue, float32 saturation, float32 value, nativeint r, nativeint g, nativeint b)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtimeline_create", ExactSpelling = true)>]
extern uint32 Rtimeline_create()

/// Length of the sequence. The view and the playhead stay within 0 .. duration.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtimeline_set_duration", ExactSpelling = true)>]
extern unit Rtimeline_set_duration(uint32 timeline, float seconds)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtimeline_get_duration", ExactSpelling = true)>]
extern float Rtimeline_get_duration(uint32 timeline)

/// Moves the playhead. The time callback is not called.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtimeline_set_time", ExactSpelling = true)>]
extern unit Rtimeline_set_time(uint32 timeline, float seconds)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtimeline_get_time", ExactSpelling = true)>]
extern float Rtimeline_get_time(uint32 timeline)

/// Frames per second. With a frame rate the ruler counts in
/// frames ("2:12" is second 2, frame 12) and everything snaps to frames;
/// 0 (default) counts in seconds and snaps to the marks of the ruler.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtimeline_set_frame_rate", ExactSpelling = true)>]
extern unit Rtimeline_set_frame_rate(uint32 timeline, float frames_per_second)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtimeline_get_frame_rate", ExactSpelling = true)>]
extern float Rtimeline_get_frame_rate(uint32 timeline)

/// R_FALSE lets items be placed anywhere (holding Alt while dragging does it for one move).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtimeline_set_snapping", ExactSpelling = true)>]
extern unit Rtimeline_set_snapping(uint32 timeline, int enabled)

/// The part of the sequence that is shown. Zooming is showing less.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtimeline_set_view", ExactSpelling = true)>]
extern unit Rtimeline_set_view(uint32 timeline, float start, float ``end``)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtimeline_get_view", ExactSpelling = true)>]
extern unit Rtimeline_get_view(uint32 timeline, nativeint start, nativeint ``end``)

/// Makes the playhead run by itself, at the speed of the clock,
/// calling the time callback at each frame; at the end it stops, or
/// starts again with Rtimeline_set_loop.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtimeline_set_playing", ExactSpelling = true)>]
extern unit Rtimeline_set_playing(uint32 timeline, int playing)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtimeline_is_playing", ExactSpelling = true)>]
extern int Rtimeline_is_playing(uint32 timeline)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtimeline_set_loop", ExactSpelling = true)>]
extern unit Rtimeline_set_loop(uint32 timeline, int loop)

/// Width of the column of the names of the tracks. 0 (default): fits the longest name.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtimeline_set_header_width", ExactSpelling = true)>]
extern unit Rtimeline_set_header_width(uint32 timeline, float32 width)

/// Returns: The width of the column of the names, as laid out now.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtimeline_get_header_width", ExactSpelling = true)>]
extern float32 Rtimeline_get_header_width(uint32 timeline)

/// Height of the ruler of time (and of the markers' flags band). 0 (default): automatic.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtimeline_set_ruler_height", ExactSpelling = true)>]
extern unit Rtimeline_set_ruler_height(uint32 timeline, float32 height)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtimeline_get_ruler_height", ExactSpelling = true)>]
extern float32 Rtimeline_get_ruler_height(uint32 timeline)

/// Height of the tracks that have none of their own (Rtimeline_set_track_height). 0 (default): automatic.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtimeline_set_default_track_height", ExactSpelling = true)>]
extern unit Rtimeline_set_default_track_height(uint32 timeline, float32 height)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtimeline_get_default_track_height", ExactSpelling = true)>]
extern float32 Rtimeline_get_default_track_height(uint32 timeline)

/// Returns: The track, or 0. Tracks are shown in the order they were added.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtimeline_add_track", ExactSpelling = true)>]
extern int Rtimeline_add_track(uint32 timeline, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string name)

/// Removes a track and everything on it.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtimeline_remove_track", ExactSpelling = true)>]
extern unit Rtimeline_remove_track(uint32 timeline, int track)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtimeline_get_track_count", ExactSpelling = true)>]
extern int Rtimeline_get_track_count(uint32 timeline)

/// Returns: The index-th track from the top, or 0.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtimeline_get_track", ExactSpelling = true)>]
extern int Rtimeline_get_track(uint32 timeline, int index)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtimeline_set_track_name", ExactSpelling = true)>]
extern unit Rtimeline_set_track_name(uint32 timeline, int track, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string name)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtimeline_get_track_name", ExactSpelling = true)>]
extern nativeint Rtimeline_get_track_name(uint32 timeline, int track)

/// Color of the clips and keys of the track that have none of their own.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtimeline_set_track_color", ExactSpelling = true)>]
extern unit Rtimeline_set_track_color(uint32 timeline, int track, float32 r, float32 g, float32 b)

/// Height of the track in logical units; 0 = the default.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtimeline_set_track_height", ExactSpelling = true)>]
extern unit Rtimeline_set_track_height(uint32 timeline, int track, float32 height)

/// A locked track shows its items but does not let the user change them.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtimeline_set_track_locked", ExactSpelling = true)>]
extern unit Rtimeline_set_track_locked(uint32 timeline, int track, int locked)

/// A muted track is drawn dimmed; what muting means is up to the application.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtimeline_set_track_muted", ExactSpelling = true)>]
extern unit Rtimeline_set_track_muted(uint32 timeline, int track, int muted)

/// A property of the look of a track: "ClipStyle" (Solid,
/// Gradient, Tint, Outline), "KeyShape" (Diamond, Circle, Square...),
/// "KeySize", "ClipRadius", "Background" (its lane), or a part and a
/// property ("Clip.Glow", "Key.BorderColor"). "" or "Default" gives back
/// the one of the timeline.
/// Returns: R_FALSE when the name or the value is not one.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtimeline_set_track_style", ExactSpelling = true)>]
extern int Rtimeline_set_track_style(uint32 timeline, int track, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string property, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string value)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtimeline_is_track_muted", ExactSpelling = true)>]
extern int Rtimeline_is_track_muted(uint32 timeline, int track)

/// Returns: The clip, or 0 when the track does not exist.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtimeline_add_clip", ExactSpelling = true)>]
extern int Rtimeline_add_clip(uint32 timeline, int track, float start, float length, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string label)

/// Returns: The key, or 0.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtimeline_add_key", ExactSpelling = true)>]
extern int Rtimeline_add_key(uint32 timeline, int track, float time)

/// A named moment of the whole sequence, shown on the ruler and across the tracks.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtimeline_add_marker", ExactSpelling = true)>]
extern int Rtimeline_add_marker(uint32 timeline, float time, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string label)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtimeline_remove_item", ExactSpelling = true)>]
extern unit Rtimeline_remove_item(uint32 timeline, int item)

/// Removes every track, clip, key and marker.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtimeline_clear", ExactSpelling = true)>]
extern unit Rtimeline_clear(uint32 timeline)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtimeline_get_item_type", ExactSpelling = true)>]
extern TimelineItem Rtimeline_get_item_type(uint32 timeline, int item)

/// Returns: The track of a clip or of a key; 0 for a marker.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtimeline_get_item_track", ExactSpelling = true)>]
extern int Rtimeline_get_item_track(uint32 timeline, int item)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtimeline_get_item_start", ExactSpelling = true)>]
extern float Rtimeline_get_item_start(uint32 timeline, int item)

/// Returns: The length of a clip; 0 for a key or a marker.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtimeline_get_item_length", ExactSpelling = true)>]
extern float Rtimeline_get_item_length(uint32 timeline, int item)

/// Moves an item: to another track (0 = keep), another start, another length (clips; negative = keep).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtimeline_set_item", ExactSpelling = true)>]
extern unit Rtimeline_set_item(uint32 timeline, int item, int track, float start, float length)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtimeline_set_item_label", ExactSpelling = true)>]
extern unit Rtimeline_set_item_label(uint32 timeline, int item, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string label)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtimeline_get_item_label", ExactSpelling = true)>]
extern nativeint Rtimeline_get_item_label(uint32 timeline, int item)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtimeline_set_item_color", ExactSpelling = true)>]
extern unit Rtimeline_set_item_color(uint32 timeline, int item, float32 r, float32 g, float32 b)

/// A property of the look of one clip, key or marker: "Style"
/// (Solid, Gradient, Tint, Outline: clips), "Shape" (keys), or any
/// property of its part ("Background", "BorderColor", "Glow",
/// "CornerRadius", "Foreground" for its label...).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtimeline_set_item_style", ExactSpelling = true)>]
extern int Rtimeline_set_item_style(uint32 timeline, int item, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string property, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string value)

/// The look the timeline starts from (R_PRESET_AUTO by default; Preset="..." in XML).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtimeline_set_preset", ExactSpelling = true)>]
extern unit Rtimeline_set_preset(uint32 timeline, VisualPreset preset)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtimeline_get_preset", ExactSpelling = true)>]
extern VisualPreset Rtimeline_get_preset(uint32 timeline)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtimeline_get_item_count", ExactSpelling = true)>]
extern int Rtimeline_get_item_count(uint32 timeline)

/// Returns: The index-th item, in the order they were added, or 0.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtimeline_get_item", ExactSpelling = true)>]
extern int Rtimeline_get_item(uint32 timeline, int index)

/// Selects an item, alone or (add) with the ones already selected.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtimeline_select", ExactSpelling = true)>]
extern unit Rtimeline_select(uint32 timeline, int item, int add)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtimeline_clear_selection", ExactSpelling = true)>]
extern unit Rtimeline_clear_selection(uint32 timeline)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtimeline_is_selected", ExactSpelling = true)>]
extern int Rtimeline_is_selected(uint32 timeline, int item)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtimeline_get_selection_count", ExactSpelling = true)>]
extern int Rtimeline_get_selection_count(uint32 timeline)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtimeline_get_selected", ExactSpelling = true)>]
extern int Rtimeline_get_selected(uint32 timeline, int index)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtimeline_set_time_callback", ExactSpelling = true)>]
extern unit Rtimeline_set_time_callback(uint32 timeline, TimelineTimeCallback callback, nativeint user_data)

/// Called for each item the user moved, stretched or retimed, as
/// it happens. The action of the widget (OnChanged in XML) fires once
/// per gesture, when the button is released.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtimeline_set_changed_callback", ExactSpelling = true)>]
extern unit Rtimeline_set_changed_callback(uint32 timeline, TimelineItemCallback callback, nativeint user_data)

/// Called when the selection changed; `item` is the item just clicked, or 0.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtimeline_set_selection_callback", ExactSpelling = true)>]
extern unit Rtimeline_set_selection_callback(uint32 timeline, TimelineItemCallback callback, nativeint user_data)

/// Called when an item is double-clicked.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtimeline_set_activated_callback", ExactSpelling = true)>]
extern unit Rtimeline_set_activated_callback(uint32 timeline, TimelineItemCallback callback, nativeint user_data)

/// Called when the user deletes an item (the Delete key), before
/// it is removed: its values can still be read. Without this callback the
/// Delete key does nothing: the application decides what can be deleted.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtimeline_set_removed_callback", ExactSpelling = true)>]
extern unit Rtimeline_set_removed_callback(uint32 timeline, TimelineItemCallback callback, nativeint user_data)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rnode_graph_create", ExactSpelling = true)>]
extern uint32 Rnode_graph_create()

/// x,y Top-left corner of the node, in the units of the canvas.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rnode_graph_add_node", ExactSpelling = true)>]
extern int Rnode_graph_add_node(uint32 graph, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string title, float32 x, float32 y)

/// Removes a node, its pins, their links, and the widget it holds.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rnode_graph_remove_node", ExactSpelling = true)>]
extern unit Rnode_graph_remove_node(uint32 graph, int node)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rnode_graph_clear", ExactSpelling = true)>]
extern unit Rnode_graph_clear(uint32 graph)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rnode_graph_get_node_count", ExactSpelling = true)>]
extern int Rnode_graph_get_node_count(uint32 graph)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rnode_graph_get_node", ExactSpelling = true)>]
extern int Rnode_graph_get_node(uint32 graph, int index)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rnode_graph_set_node_title", ExactSpelling = true)>]
extern unit Rnode_graph_set_node_title(uint32 graph, int node, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string title)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rnode_graph_get_node_title", ExactSpelling = true)>]
extern nativeint Rnode_graph_get_node_title(uint32 graph, int node)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rnode_graph_set_node_position", ExactSpelling = true)>]
extern unit Rnode_graph_set_node_position(uint32 graph, int node, float32 x, float32 y)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rnode_graph_get_node_position", ExactSpelling = true)>]
extern unit Rnode_graph_get_node_position(uint32 graph, int node, nativeint x, nativeint y)

/// Size of a node on the canvas: Raven works it out from its title, its pins and its content.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rnode_graph_get_node_size", ExactSpelling = true)>]
extern unit Rnode_graph_get_node_size(uint32 graph, int node, nativeint width, nativeint height)

/// Color of the header of the node; without one it takes the accent color of the theme.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rnode_graph_set_node_color", ExactSpelling = true)>]
extern unit Rnode_graph_set_node_color(uint32 graph, int node, float32 r, float32 g, float32 b)

/// A property of the look of one node: "HeaderStyle" (Solid,
/// Gradient, Stripe, Tint, None), "HeaderColor", "TitleColor",
/// "Background", "BorderColor", "BorderWidth", "CornerRadius", "Glow",
/// "Icon" (an image file shown before its title), or a part and a property
/// ("Header.Gradient", "Node.ShadowSize"). "" or "Default" gives back the
/// one of the graph.
/// Returns: R_FALSE when the name or the value is not one.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rnode_graph_set_node_style", ExactSpelling = true)>]
extern int Rnode_graph_set_node_style(uint32 graph, int node, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string property, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string value)

/// Puts a widget inside the node, under its pins: the graph owns
/// it from now on. R_INVALID_ID removes (and deletes) the one it had.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rnode_graph_set_node_content", ExactSpelling = true)>]
extern unit Rnode_graph_set_node_content(uint32 graph, int node, uint32 widget)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rnode_graph_get_node_content", ExactSpelling = true)>]
extern uint32 Rnode_graph_get_node_content(uint32 graph, int node)

/// Name of the node, the `Name` of its XML element: what
/// &lt;Link From="name.pin"&gt; and Rnode_graph_find_node look for. Not shown.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rnode_graph_set_node_name", ExactSpelling = true)>]
extern unit Rnode_graph_set_node_name(uint32 graph, int node, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string name)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rnode_graph_get_node_name", ExactSpelling = true)>]
extern nativeint Rnode_graph_get_node_name(uint32 graph, int node)

/// Returns: The node of that name, or 0.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rnode_graph_find_node", ExactSpelling = true)>]
extern int Rnode_graph_find_node(uint32 graph, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string name)

/// Value the application attaches to a node.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rnode_graph_set_node_user_data", ExactSpelling = true)>]
extern unit Rnode_graph_set_node_user_data(uint32 graph, int node, nativeint user_data)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rnode_graph_get_node_user_data", ExactSpelling = true)>]
extern nativeint Rnode_graph_get_node_user_data(uint32 graph, int node)

/// type Free text, or NULL for a pin that links to any type. Returns: The pin, or 0.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rnode_graph_add_input", ExactSpelling = true)>]
extern int Rnode_graph_add_input(uint32 graph, int node, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string label, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string ``type``)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rnode_graph_add_output", ExactSpelling = true)>]
extern int Rnode_graph_add_output(uint32 graph, int node, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string label, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string ``type``)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rnode_graph_remove_pin", ExactSpelling = true)>]
extern unit Rnode_graph_remove_pin(uint32 graph, int pin)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rnode_graph_get_pin_node", ExactSpelling = true)>]
extern int Rnode_graph_get_pin_node(uint32 graph, int pin)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rnode_graph_is_pin_output", ExactSpelling = true)>]
extern int Rnode_graph_is_pin_output(uint32 graph, int pin)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rnode_graph_get_pin_label", ExactSpelling = true)>]
extern nativeint Rnode_graph_get_pin_label(uint32 graph, int pin)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rnode_graph_get_pin_type", ExactSpelling = true)>]
extern nativeint Rnode_graph_get_pin_type(uint32 graph, int pin)

/// Name of the pin for Rnode_graph_find_pin and for the links of XML; a pin without one answers to its label.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rnode_graph_set_pin_name", ExactSpelling = true)>]
extern unit Rnode_graph_set_pin_name(uint32 graph, int pin, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string name)

/// Returns: The pin of a node with that name (or label), or 0.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rnode_graph_find_pin", ExactSpelling = true)>]
extern int Rnode_graph_find_pin(uint32 graph, int node, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string name)

/// Where a pin is on the canvas (the middle of its dot).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rnode_graph_get_pin_position", ExactSpelling = true)>]
extern unit Rnode_graph_get_pin_position(uint32 graph, int pin, nativeint x, nativeint y)

/// Returns: The index-th input (or output) of a node, or 0.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rnode_graph_get_input", ExactSpelling = true)>]
extern int Rnode_graph_get_input(uint32 graph, int node, int index)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rnode_graph_get_output", ExactSpelling = true)>]
extern int Rnode_graph_get_output(uint32 graph, int node, int index)

/// Color of the pins of a type and of the links between them.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rnode_graph_set_type_color", ExactSpelling = true)>]
extern unit Rnode_graph_set_type_color(uint32 graph, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string ``type``, float32 r, float32 g, float32 b)

/// A property of the pins of a type and of their links: "Shape"
/// (Circle, Ring, Square, Diamond, Triangle, Arrow), "Size", "Glow",
/// "LinkShape" (Bezier, Straight, Step, Angled), "LinkWidth", "LinkGlow".
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rnode_graph_set_type_style", ExactSpelling = true)>]
extern int Rnode_graph_set_type_style(uint32 graph, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string ``type``, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string property, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string value)

/// The same for one pin ("Shape", "Size", "Glow", "Color").
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rnode_graph_set_pin_style", ExactSpelling = true)>]
extern int Rnode_graph_set_pin_style(uint32 graph, int pin, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string property, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string value)

/// Links an output to an input, as the user does by dragging.
/// The connect callback is not asked.
/// Returns: The link; 0 when the pins cannot be linked (two inputs, the
/// same node, different types).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rnode_graph_connect", ExactSpelling = true)>]
extern int Rnode_graph_connect(uint32 graph, int output_pin, int input_pin)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rnode_graph_disconnect", ExactSpelling = true)>]
extern unit Rnode_graph_disconnect(uint32 graph, int link)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rnode_graph_get_link_count", ExactSpelling = true)>]
extern int Rnode_graph_get_link_count(uint32 graph)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rnode_graph_get_link", ExactSpelling = true)>]
extern int Rnode_graph_get_link(uint32 graph, int index)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rnode_graph_get_link_output", ExactSpelling = true)>]
extern int Rnode_graph_get_link_output(uint32 graph, int link)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rnode_graph_get_link_input", ExactSpelling = true)>]
extern int Rnode_graph_get_link_input(uint32 graph, int link)

/// Returns: The link that arrives at an input pin, or 0.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rnode_graph_get_input_link", ExactSpelling = true)>]
extern int Rnode_graph_get_input_link(uint32 graph, int input_pin)

/// Adds a group: a titled frame behind the nodes, to say what a part
/// of the graph is for. Dragged by its title, it takes along the nodes and
/// the groups that are whole inside it; its corner resizes it. x, y: its
/// top-left corner on the canvas. Returns its number (never that of a
/// node), or 0.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rnode_graph_add_group", ExactSpelling = true)>]
extern int Rnode_graph_add_group(uint32 graph, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string title, float32 x, float32 y, float32 width, float32 height)

/// Removes a group; what it holds stays.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rnode_graph_remove_group", ExactSpelling = true)>]
extern unit Rnode_graph_remove_group(uint32 graph, int group)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rnode_graph_get_group_count", ExactSpelling = true)>]
extern int Rnode_graph_get_group_count(uint32 graph)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rnode_graph_get_group", ExactSpelling = true)>]
extern int Rnode_graph_get_group(uint32 graph, int index)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rnode_graph_set_group_title", ExactSpelling = true)>]
extern unit Rnode_graph_set_group_title(uint32 graph, int group, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string title)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rnode_graph_get_group_title", ExactSpelling = true)>]
extern nativeint Rnode_graph_get_group_title(uint32 graph, int group)

/// Moves or resizes a group alone: the nodes stay where they are.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rnode_graph_set_group_rect", ExactSpelling = true)>]
extern unit Rnode_graph_set_group_rect(uint32 graph, int group, float32 x, float32 y, float32 width, float32 height)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rnode_graph_get_group_rect", ExactSpelling = true)>]
extern unit Rnode_graph_get_group_rect(uint32 graph, int group, nativeint x, nativeint y, nativeint width, nativeint height)

/// Color of the frame and of its title; a negative component restores the color of the look.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rnode_graph_set_group_color", ExactSpelling = true)>]
extern unit Rnode_graph_set_group_color(uint32 graph, int group, float32 r, float32 g, float32 b)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rnode_graph_is_group_selected", ExactSpelling = true)>]
extern int Rnode_graph_is_group_selected(uint32 graph, int group)

/// The group under a point of the widget (x, y as in the events), the smallest of several, or 0 (a menu for a group).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rnode_graph_get_group_at", ExactSpelling = true)>]
extern int Rnode_graph_get_group_at(uint32 graph, float32 x, float32 y)

/// What the middle of the widget shows: a point of the canvas, and how large (1 = one unit per logical unit).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rnode_graph_set_view", ExactSpelling = true)>]
extern unit Rnode_graph_set_view(uint32 graph, float32 center_x, float32 center_y, float32 zoom)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rnode_graph_get_view", ExactSpelling = true)>]
extern unit Rnode_graph_get_view(uint32 graph, nativeint center_x, nativeint center_y, nativeint zoom)

/// Converts a point of the widget (from its corner, as in the events) to the canvas, and back, with the view as it is shown now.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rnode_graph_to_canvas", ExactSpelling = true)>]
extern unit Rnode_graph_to_canvas(uint32 graph, float32 x, float32 y, nativeint canvas_x, nativeint canvas_y)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rnode_graph_from_canvas", ExactSpelling = true)>]
extern unit Rnode_graph_from_canvas(uint32 graph, float32 canvas_x, float32 canvas_y, nativeint x, nativeint y)

/// Moves and zooms so that every node shows.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rnode_graph_frame_all", ExactSpelling = true)>]
extern unit Rnode_graph_frame_all(uint32 graph)

/// R_FALSE hides the grid of dots (shown by default).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rnode_graph_set_grid_visible", ExactSpelling = true)>]
extern unit Rnode_graph_set_grid_visible(uint32 graph, int visible)

/// R_TRUE shows the whole graph, small, in the bottom right corner
/// (Minimap="true" in XML; hidden by default): its nodes in their colors,
/// and a frame around what the widget shows. A press there brings the
/// view, a drag moves it. A graph too small for it does not show it.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rnode_graph_set_minimap", ExactSpelling = true)>]
extern unit Rnode_graph_set_minimap(uint32 graph, int visible)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rnode_graph_get_minimap", ExactSpelling = true)>]
extern int Rnode_graph_get_minimap(uint32 graph)

/// The pulses of light that run along the links, from output to
/// input. By default they run while the pointer is over the graph, and
/// the window rests the rest of the time. R_TRUE makes them run all the
/// time (the window then draws without pause); R_FALSE stops them.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rnode_graph_set_flow_visible", ExactSpelling = true)>]
extern unit Rnode_graph_set_flow_visible(uint32 graph, int visible)

/// R_TRUE: the user can look but not move, link or delete.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rnode_graph_set_read_only", ExactSpelling = true)>]
extern unit Rnode_graph_set_read_only(uint32 graph, int read_only)

/// The look the graph starts from (R_PRESET_AUTO by default; Preset="..." in XML).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rnode_graph_set_preset", ExactSpelling = true)>]
extern unit Rnode_graph_set_preset(uint32 graph, VisualPreset preset)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rnode_graph_get_preset", ExactSpelling = true)>]
extern VisualPreset Rnode_graph_get_preset(uint32 graph)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rnode_graph_select_node", ExactSpelling = true)>]
extern unit Rnode_graph_select_node(uint32 graph, int node, int add)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rnode_graph_clear_selection", ExactSpelling = true)>]
extern unit Rnode_graph_clear_selection(uint32 graph)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rnode_graph_is_node_selected", ExactSpelling = true)>]
extern int Rnode_graph_is_node_selected(uint32 graph, int node)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rnode_graph_get_selection_count", ExactSpelling = true)>]
extern int Rnode_graph_get_selection_count(uint32 graph)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rnode_graph_get_selected_node", ExactSpelling = true)>]
extern int Rnode_graph_get_selected_node(uint32 graph, int index)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rnode_graph_set_connect_callback", ExactSpelling = true)>]
extern unit Rnode_graph_set_connect_callback(uint32 graph, NodeGraphConnectCallback callback, nativeint user_data)

/// Called after the user made a link, and before a link the user removed goes (its pins can still be read).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rnode_graph_set_linked_callback", ExactSpelling = true)>]
extern unit Rnode_graph_set_linked_callback(uint32 graph, NodeGraphItemCallback callback, nativeint user_data)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rnode_graph_set_unlinked_callback", ExactSpelling = true)>]
extern unit Rnode_graph_set_unlinked_callback(uint32 graph, NodeGraphItemCallback callback, nativeint user_data)

/// Called for each node the user moved, when the button is released.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rnode_graph_set_moved_callback", ExactSpelling = true)>]
extern unit Rnode_graph_set_moved_callback(uint32 graph, NodeGraphItemCallback callback, nativeint user_data)

/// Called when the selection changed; `item` is the node just clicked, or 0.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rnode_graph_set_selection_callback", ExactSpelling = true)>]
extern unit Rnode_graph_set_selection_callback(uint32 graph, NodeGraphItemCallback callback, nativeint user_data)

/// Called when the user deletes a node (the Delete key), before
/// it is removed. Without this callback the Delete key only removes
/// links: the application decides whether nodes can be deleted.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rnode_graph_set_removed_callback", ExactSpelling = true)>]
extern unit Rnode_graph_set_removed_callback(uint32 graph, NodeGraphItemCallback callback, nativeint user_data)

/// Called for each group the user moved or resized, when the button is released; the nodes that moved with it are told as usual.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rnode_graph_set_group_changed_callback", ExactSpelling = true)>]
extern unit Rnode_graph_set_group_changed_callback(uint32 graph, NodeGraphItemCallback callback, nativeint user_data)

/// Called when the user deletes a selected group (the Delete key),
/// before it is removed. Without this callback the Delete key leaves the
/// groups.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rnode_graph_set_group_removed_callback", ExactSpelling = true)>]
extern unit Rnode_graph_set_group_removed_callback(uint32 graph, NodeGraphItemCallback callback, nativeint user_data)

/// Called when the user double-clicks a node (to open what it stands for).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rnode_graph_set_activated_callback", ExactSpelling = true)>]
extern unit Rnode_graph_set_activated_callback(uint32 graph, NodeGraphItemCallback callback, nativeint user_data)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rnode_graph_set_context_callback", ExactSpelling = true)>]
extern unit Rnode_graph_set_context_callback(uint32 graph, NodeGraphContextCallback callback, nativeint user_data)

/// Double click on the empty canvas (`item` 0): the application acts
/// there (a search to add a node...). Without this callback it frames all nodes.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rnode_graph_set_canvas_activated_callback", ExactSpelling = true)>]
extern unit Rnode_graph_set_canvas_activated_callback(uint32 graph, NodeGraphPointCallback callback, nativeint user_data)

/// A wire the user pulled from a pin was released on nothing: `item` is
/// that pin, x, y where it was dropped (to offer a node to connect it to). The
/// wire draws back as usual.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rnode_graph_set_wire_dropped_callback", ExactSpelling = true)>]
extern unit Rnode_graph_set_wire_dropped_callback(uint32 graph, NodeGraphPointCallback callback, nativeint user_data)

/// A pin was clicked, not dragged (`item` is the pin, x, y on the canvas):
/// the application may link in two clicks (Rnode_graph_set_pin_emphasis shows where
/// the second may go). With this callback such a click neither detaches the wire
/// of an input nor counts as a wire dropped on nothing.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rnode_graph_set_pin_clicked_callback", ExactSpelling = true)>]
extern unit Rnode_graph_set_pin_clicked_callback(uint32 graph, NodeGraphPointCallback callback, nativeint user_data)

/// The node under a point of the widget (x, y as in the events: Rnode_graph_to_canvas), or 0.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rnode_graph_get_node_at", ExactSpelling = true)>]
extern int Rnode_graph_get_node_at(uint32 graph, float32 x, float32 y)

/// The pin near a point of the widget (or whose tag is under it: Rnode_graph_set_pin_tag), or 0 (a menu for a pin).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rnode_graph_get_pin_at", ExactSpelling = true)>]
extern int Rnode_graph_get_pin_at(uint32 graph, float32 x, float32 y)

/// The link under a point of the widget, or 0 (hidden links are never under it).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rnode_graph_get_link_at", ExactSpelling = true)>]
extern int Rnode_graph_get_link_at(uint32 graph, float32 x, float32 y)

/// R_TRUE: this input keeps every link made to it (a state that several
/// transitions enter) instead of one. Pulling a wire from it starts a new one.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rnode_graph_set_pin_multiple", ExactSpelling = true)>]
extern unit Rnode_graph_set_pin_multiple(uint32 graph, int pin, int multiple)

/// R_TRUE: the node is running (live debug) : a soft ring breathes around it.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rnode_graph_set_node_active", ExactSpelling = true)>]
extern unit Rnode_graph_set_node_active(uint32 graph, int node, int active)

/// Color of that ring (the success color of the theme by default).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rnode_graph_set_node_active_color", ExactSpelling = true)>]
extern unit Rnode_graph_set_node_active_color(uint32 graph, int node, float32 r, float32 g, float32 b)

/// R_FALSE: the Delete key does not remove this node (the root of a tree, the output of a graph).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rnode_graph_set_node_deletable", ExactSpelling = true)>]
extern unit Rnode_graph_set_node_deletable(uint32 graph, int node, int deletable)

/// Shows a node at once, without the animation a node added to a shown graph pops in with (an application that rebuilds its graph).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rnode_graph_set_node_shown", ExactSpelling = true)>]
extern unit Rnode_graph_set_node_shown(uint32 graph, int node)

/// The same for a link made with Rnode_graph_connect: drawn whole at once instead of growing from its output.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rnode_graph_set_link_shown", ExactSpelling = true)>]
extern unit Rnode_graph_set_link_shown(uint32 graph, int link)

/// An icon before the title: a texture of the application, shared by many nodes and not deleted with them (the "Icon" style loads one per node from a file). R_INVALID_ID removes it.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rnode_graph_set_node_icon", ExactSpelling = true)>]
extern unit Rnode_graph_set_node_icon(uint32 graph, int node, uint32 texture)

/// A short text in a pill on the top right corner of the node ("1", "!"...); NULL or "" removes it.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rnode_graph_set_node_badge", ExactSpelling = true)>]
extern unit Rnode_graph_set_node_badge(uint32 graph, int node, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string text)

/// A short text in a chip of the pin's color outside the node, beside the pin
/// (left of an input, right of an output): the name of what goes out or comes in
/// there, as a net label of a schematic. NULL or "" removes it.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rnode_graph_set_pin_tag", ExactSpelling = true)>]
extern unit Rnode_graph_set_pin_tag(uint32 graph, int pin, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string text)

/// R_TRUE: the link stays (its pins are linked, the application keeps
/// it) but is not drawn and not picked: its two ends are shown otherwise (pin
/// tags naming it, as the labels of a schematic stand for a wire).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rnode_graph_set_link_hidden", ExactSpelling = true)>]
extern unit Rnode_graph_set_link_hidden(uint32 graph, int link, int hidden)

/// How much a pin stands out, as while a wire is pulled: 1 shows it as a pin
/// to go to, -1 steps it back, 0 as usual (an application that links in two clicks).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rnode_graph_set_pin_emphasis", ExactSpelling = true)>]
extern unit Rnode_graph_set_pin_emphasis(uint32 graph, int pin, int emphasis)

/// The pin whose tag (Rnode_graph_set_pin_tag) is under a point of the widget, or 0: the chip only, not the pin.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rnode_graph_get_tag_at", ExactSpelling = true)>]
extern int Rnode_graph_get_tag_at(uint32 graph, float32 x, float32 y)

/// R_TRUE: the pin's tag is drawn as under the pointer (a stronger fill, a
/// thicker edge) — every tag of one net lit while the pointer is on one of them.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rnode_graph_set_pin_tag_lit", ExactSpelling = true)>]
extern unit Rnode_graph_set_pin_tag_lit(uint32 graph, int pin, int lit)

/// Pin labels wider than `width` (logical units) are cut short with an
/// ellipsis and the nodes are laid out with them so (compact ports); 0, the
/// default, shows every label whole.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rnode_graph_set_pin_label_width", ExactSpelling = true)>]
extern unit Rnode_graph_set_pin_label_width(uint32 graph, float32 width)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rnode_graph_get_pin_label_width", ExactSpelling = true)>]
extern float32 Rnode_graph_get_pin_label_width(uint32 graph)

/// Color of the badge pill of one node (Rnode_graph_set_node_badge); its text turns dark or light to suit it. A negative component restores the look's color.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rnode_graph_set_node_badge_color", ExactSpelling = true)>]
extern unit Rnode_graph_set_node_badge_color(uint32 graph, int node, float32 r, float32 g, float32 b)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rblock_editor_create", ExactSpelling = true)>]
extern uint32 Rblock_editor_create()

/// A kind of block, and its block in the palette. Returns its index, -1 on an error.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rblock_editor_add_kind", ExactSpelling = true)>]
extern int Rblock_editor_add_kind(uint32 editor, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string name, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string label, BlockShape shape, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string category)

/// Color of the blocks of a category (Raven picks one from its name otherwise).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rblock_editor_set_category_color", ExactSpelling = true)>]
extern unit Rblock_editor_set_category_color(uint32 editor, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string category, float32 r, float32 g, float32 b)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rblock_editor_set_palette_visible", ExactSpelling = true)>]
extern unit Rblock_editor_set_palette_visible(uint32 editor, int visible)

/// A new block, the top of a script of its own at x, y (canvas units). Returns it, 0 on an error.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rblock_editor_add_block", ExactSpelling = true)>]
extern int Rblock_editor_add_block(uint32 editor, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string kind, float32 x, float32 y)

/// Removes a block and everything that hangs under it.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rblock_editor_remove_block", ExactSpelling = true)>]
extern unit Rblock_editor_remove_block(uint32 editor, int block)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rblock_editor_clear", ExactSpelling = true)>]
extern unit Rblock_editor_clear(uint32 editor)

/// Puts a block (with what is under it) at a place of another one. R_FALSE when it does not fit there.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rblock_editor_attach", ExactSpelling = true)>]
extern int Rblock_editor_attach(uint32 editor, int block, int target, BlockPlace place, int index)

/// Takes a block (with what is under it) out: a script of its own at x, y.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rblock_editor_detach", ExactSpelling = true)>]
extern unit Rblock_editor_detach(uint32 editor, int block, float32 x, float32 y)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rblock_editor_get_script_count", ExactSpelling = true)>]
extern int Rblock_editor_get_script_count(uint32 editor)

/// The top block of a script.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rblock_editor_get_script", ExactSpelling = true)>]
extern int Rblock_editor_get_script(uint32 editor, int index)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rblock_editor_get_kind", ExactSpelling = true)>]
extern nativeint Rblock_editor_get_kind(uint32 editor, int block)

/// The block under it, 0 if none.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rblock_editor_get_next", ExactSpelling = true)>]
extern int Rblock_editor_get_next(uint32 editor, int block)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rblock_editor_get_mouth_count", ExactSpelling = true)>]
extern int Rblock_editor_get_mouth_count(uint32 editor, int block)

/// The first block in a mouth of a C block, 0 if empty.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rblock_editor_get_body", ExactSpelling = true)>]
extern int Rblock_editor_get_body(uint32 editor, int block, int mouth)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rblock_editor_get_slot_count", ExactSpelling = true)>]
extern int Rblock_editor_get_slot_count(uint32 editor, int block)

/// The value block in a slot, 0 if the slot holds a typed value.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rblock_editor_get_input", ExactSpelling = true)>]
extern int Rblock_editor_get_input(uint32 editor, int block, int slot)

/// The typed value of a slot.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rblock_editor_get_value", ExactSpelling = true)>]
extern nativeint Rblock_editor_get_value(uint32 editor, int block, int slot)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rblock_editor_set_value", ExactSpelling = true)>]
extern unit Rblock_editor_set_value(uint32 editor, int block, int slot, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string value)

/// Where a block hangs: the block it hangs from (0: the top of a script).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rblock_editor_get_parent", ExactSpelling = true)>]
extern int Rblock_editor_get_parent(uint32 editor, int block, nativeint place, nativeint index)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rblock_editor_get_position", ExactSpelling = true)>]
extern unit Rblock_editor_get_position(uint32 editor, int block, nativeint x, nativeint y)

/// R_TRUE: the block is running: a halo breathes around it.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rblock_editor_set_block_glow", ExactSpelling = true)>]
extern unit Rblock_editor_set_block_glow(uint32 editor, int block, int glow)

/// Every script as text (valid until the next call).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rblock_editor_save", ExactSpelling = true)>]
extern nativeint Rblock_editor_save(uint32 editor)

/// Replaces the scripts with those of a text from Rblock_editor_save.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rblock_editor_load", ExactSpelling = true)>]
extern int Rblock_editor_load(uint32 editor, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string text)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rblock_editor_set_changed_callback", ExactSpelling = true)>]
extern unit Rblock_editor_set_changed_callback(uint32 editor, BlockEditorCallback callback, nativeint user_data)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rblock_editor_set_clicked_callback", ExactSpelling = true)>]
extern unit Rblock_editor_set_clicked_callback(uint32 editor, BlockEditorCallback callback, nativeint user_data)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rblock_editor_set_context_callback", ExactSpelling = true)>]
extern unit Rblock_editor_set_context_callback(uint32 editor, BlockEditorContextCallback callback, nativeint user_data)

/// The choices of a %m slot of a kind, separated by '\n' ("" : the slot is typed in).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rblock_editor_set_slot_options", ExactSpelling = true)>]
extern unit Rblock_editor_set_slot_options(uint32 editor, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string kind, int slot, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string options)

/// R_FALSE: the kind is not in the palette (its blocks stay where they are).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rblock_editor_set_kind_visible", ExactSpelling = true)>]
extern unit Rblock_editor_set_kind_visible(uint32 editor, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string kind, int visible)

/// A new label for a kind (a function that takes one more input...).
/// The blocks of that kind keep the values of the slots that are still there.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rblock_editor_set_kind_label", ExactSpelling = true)>]
extern int Rblock_editor_set_kind_label(uint32 editor, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string kind, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string label)

/// R_FALSE: the user cannot delete the block (the entry of a function). Not saved.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rblock_editor_set_block_deletable", ExactSpelling = true)>]
extern unit Rblock_editor_set_block_deletable(uint32 editor, int block, int deletable)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rblock_editor_get_selection_count", ExactSpelling = true)>]
extern int Rblock_editor_get_selection_count(uint32 editor)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rblock_editor_get_selected", ExactSpelling = true)>]
extern int Rblock_editor_get_selected(uint32 editor, int index)

/// Selects a block (add: R_FALSE clears the selection first ; block 0 : only clears).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rblock_editor_select", ExactSpelling = true)>]
extern unit Rblock_editor_select(uint32 editor, int block, int add)

/// Pan (canvas units at the top left) and zoom.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rblock_editor_get_view", ExactSpelling = true)>]
extern unit Rblock_editor_get_view(uint32 editor, nativeint x, nativeint y, nativeint zoom)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rblock_editor_set_view", ExactSpelling = true)>]
extern unit Rblock_editor_set_view(uint32 editor, float32 x, float32 y, float32 zoom)

/// The differences between two texts as a unified diff (the format
/// of `diff -u` and `git diff`), with `context` unchanged lines around each
/// change (3 is usual). `left_name` and `right_name` follow `---` and `+++`
/// (NULL: "a" and "b"). `flags`: RDiffFlags. It touches nothing else of
/// the library: it may be called from any thread.
/// Returns: The patch followed by a '\0' (an empty text when the texts are
/// the same), to release with Rmemory_free; NULL when a text is NULL.
/// `size` receives its length in bytes, and may be NULL.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rdiff_unified", ExactSpelling = true)>]
extern nativeint Rdiff_unified([<MarshalAs(UnmanagedType.LPUTF8Str)>] string left, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string right, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string left_name, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string right_name, int context, uint32 flags, nativeint size)

/// The number of changes (runs of lines removed and / or added) between two texts. Any thread.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rdiff_count_changes", ExactSpelling = true)>]
extern int Rdiff_count_changes([<MarshalAs(UnmanagedType.LPUTF8Str)>] string left, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string right, uint32 flags)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rdiff_view_create", ExactSpelling = true)>]
extern uint32 Rdiff_view_create()

/// The two texts to compare (NULL: empty). Lines end with "\n" or "\r\n".
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rdiff_view_set_texts", ExactSpelling = true)>]
extern unit Rdiff_view_set_texts(uint32 diff_view, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string left, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string right)

/// Names shown over the two sides (file names, "Before" / "After"); NULL: none. Their extension chooses the colors of the code.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rdiff_view_set_names", ExactSpelling = true)>]
extern unit Rdiff_view_set_names(uint32 diff_view, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string left_name, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string right_name)

/// Compares two files. Their paths become the names unless names
/// were given. Returns: R_FALSE when a file cannot be read (it is compared
/// as empty).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rdiff_view_load_files", ExactSpelling = true)>]
extern int Rdiff_view_load_files(uint32 diff_view, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string left_path, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string right_path)

/// Shows a patch (unified diff: the output of `git diff`, `diff -u`)
/// instead of two texts: each file with its name, each hunk with its header.
/// Returns: R_FALSE when the text holds no hunk (nothing is shown).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rdiff_view_set_patch", ExactSpelling = true)>]
extern int Rdiff_view_set_patch(uint32 diff_view, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string patch)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rdiff_view_set_mode", ExactSpelling = true)>]
extern unit Rdiff_view_set_mode(uint32 diff_view, DiffViewMode mode)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rdiff_view_get_mode", ExactSpelling = true)>]
extern DiffViewMode Rdiff_view_get_mode(uint32 diff_view)

/// Unchanged lines shown around each change (3 by default); the
/// others are folded. A negative number shows every line.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rdiff_view_set_context", ExactSpelling = true)>]
extern unit Rdiff_view_set_context(uint32 diff_view, int lines)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rdiff_view_get_context", ExactSpelling = true)>]
extern int Rdiff_view_get_context(uint32 diff_view)

/// How lines are compared: RDiffFlags (0 by default). Not used by a patch.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rdiff_view_set_flags", ExactSpelling = true)>]
extern unit Rdiff_view_set_flags(uint32 diff_view, uint32 flags)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rdiff_view_get_flags", ExactSpelling = true)>]
extern uint32 Rdiff_view_get_flags(uint32 diff_view)

/// Marks the words that changed inside a changed line (default R_TRUE).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rdiff_view_set_word_diff", ExactSpelling = true)>]
extern unit Rdiff_view_set_word_diff(uint32 diff_view, int enabled)

/// Shows the numbers of the lines (default R_TRUE).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rdiff_view_set_line_numbers", ExactSpelling = true)>]
extern unit Rdiff_view_set_line_numbers(uint32 diff_view, int visible)

/// Colors the code as the text editor does: a language name of
/// Rlanguage_register ("C", "Python", "JSON"...), "None" for plain text,
/// NULL (default) to guess it from the extension of the names.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rdiff_view_set_language", ExactSpelling = true)>]
extern unit Rdiff_view_set_language(uint32 diff_view, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string language)

/// The number of changes: runs of lines removed and / or added.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rdiff_view_get_change_count", ExactSpelling = true)>]
extern int Rdiff_view_get_change_count(uint32 diff_view)

/// Where a change is: its first line and its number of lines on
/// each side (a count of 0: nothing on that side; the line is then the one
/// after which the other side's lines go). Returns: R_FALSE when there is
/// no such change.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rdiff_view_get_change", ExactSpelling = true)>]
extern int Rdiff_view_get_change(uint32 diff_view, int change, nativeint left_line, nativeint left_count, nativeint right_line, nativeint right_count)

/// Scrolls to a change (from 0) and marks it as the current one.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rdiff_view_go_to_change", ExactSpelling = true)>]
extern unit Rdiff_view_go_to_change(uint32 diff_view, int change)

/// The current change, -1 before the first one is gone to.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rdiff_view_get_current_change", ExactSpelling = true)>]
extern int Rdiff_view_get_current_change(uint32 diff_view)

/// Goes to the next / previous change. Returns: Its index, -1 when there is none.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rdiff_view_next_change", ExactSpelling = true)>]
extern int Rdiff_view_next_change(uint32 diff_view)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rdiff_view_prev_change", ExactSpelling = true)>]
extern int Rdiff_view_prev_change(uint32 diff_view)

/// The rows shown, folds, hunk headers and notes included.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rdiff_view_get_row_count", ExactSpelling = true)>]
extern int Rdiff_view_get_row_count(uint32 diff_view)

/// What a row shows, and the numbers of its lines (0 for a side it
/// has no line of). A fold gives the first line it hides on each side.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rdiff_view_get_row", ExactSpelling = true)>]
extern DiffRowKind Rdiff_view_get_row(uint32 diff_view, int row, nativeint left_line, nativeint right_line)

/// The text of a row on one side (in unified mode the side does not
/// matter for a line); a fold, a hunk, a file or a note give their label.
/// Valid until the next call. "" when there is none.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rdiff_view_get_row_text", ExactSpelling = true)>]
extern nativeint Rdiff_view_get_row_text(uint32 diff_view, int row, DiffSide side)

/// Shows the lines of a fold. Returns: R_FALSE when the row is not a fold.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rdiff_view_expand", ExactSpelling = true)>]
extern int Rdiff_view_expand(uint32 diff_view, int row)

/// The first row at the top of the view; Rdiff_view_scroll_to_row brings one there.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rdiff_view_get_first_visible_row", ExactSpelling = true)>]
extern int Rdiff_view_get_first_visible_row(uint32 diff_view)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rdiff_view_scroll_to_row", ExactSpelling = true)>]
extern unit Rdiff_view_scroll_to_row(uint32 diff_view, int row)

/// Attaches a short note to a line (a review comment, an error): a
/// mark in the gutter and the text in a row under the line, which is never
/// folded away. Several notes may go to one line.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rdiff_view_add_annotation", ExactSpelling = true)>]
extern unit Rdiff_view_add_annotation(uint32 diff_view, DiffSide side, int line, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string text)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rdiff_view_clear_annotations", ExactSpelling = true)>]
extern unit Rdiff_view_clear_annotations(uint32 diff_view)

/// The text selected by the user ("" when none), one line after another.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rdiff_view_get_selected_text", ExactSpelling = true)>]
extern nativeint Rdiff_view_get_selected_text(uint32 diff_view)

/// Called when a line or its number is clicked (the action of the widget is fired too).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rdiff_view_set_line_clicked_callback", ExactSpelling = true)>]
extern unit Rdiff_view_set_line_clicked_callback(uint32 diff_view, DiffViewLineCallback callback, nativeint user_data)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rmermaid_view_create", ExactSpelling = true)>]
extern uint32 Rmermaid_view_create([<MarshalAs(UnmanagedType.LPUTF8Str)>] string source)

/// The text of the diagram (NULL: none). It is read and laid out again.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rmermaid_view_set_source", ExactSpelling = true)>]
extern unit Rmermaid_view_set_source(uint32 view, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string source)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rmermaid_view_get_source", ExactSpelling = true)>]
extern nativeint Rmermaid_view_get_source(uint32 view)

/// Reads the text of a file (a .mmd) as the diagram. Returns: R_FALSE when it cannot be read.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rmermaid_view_load_file", ExactSpelling = true)>]
extern int Rmermaid_view_load_file(uint32 view, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string path)

/// The kind of diagram read; R_MERMAID_NONE for an empty text or an error.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rmermaid_view_get_kind", ExactSpelling = true)>]
extern MermaidKind Rmermaid_view_get_kind(uint32 view)

/// The line (from 1) of the first error of the text; 0 when it was read.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rmermaid_view_get_error_line", ExactSpelling = true)>]
extern int Rmermaid_view_get_error_line(uint32 view)

/// What the error is ("unknown statement \"foo\""); "" when none.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rmermaid_view_get_error", ExactSpelling = true)>]
extern nativeint Rmermaid_view_get_error(uint32 view)

/// "flowchart with 12 nodes and 11 links": the accessible name of the view.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rmermaid_view_get_summary", ExactSpelling = true)>]
extern nativeint Rmermaid_view_get_summary(uint32 view)

/// The nodes of a flowchart or a state diagram (states, the start
/// and end points), the participants of a sequence diagram, the slices of
/// a pie.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rmermaid_view_get_node_count", ExactSpelling = true)>]
extern int Rmermaid_view_get_node_count(uint32 view)

/// A node: its name in the text, its label, and its rectangle in the
/// units of the diagram (Rmermaid_view_get_scale gives the size on screen).
/// Any pointer may be NULL. The texts are valid until the source changes.
/// Returns: R_FALSE when `index` is out of range.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rmermaid_view_get_node", ExactSpelling = true)>]
extern int Rmermaid_view_get_node(uint32 view, int index, nativeint id, nativeint label, nativeint x, nativeint y, nativeint width, nativeint height)

/// Links of a graph, transitions of a state diagram, messages of a sequence diagram.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rmermaid_view_get_edge_count", ExactSpelling = true)>]
extern int Rmermaid_view_get_edge_count(uint32 view)

/// The nodes a link goes from and to (indices of Rmermaid_view_get_node), and its label.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rmermaid_view_get_edge", ExactSpelling = true)>]
extern int Rmermaid_view_get_edge(uint32 view, int index, nativeint from, nativeint ``to``, nativeint label)

/// The size of the diagram in its own units (at the font size of the widget).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rmermaid_view_get_diagram_size", ExactSpelling = true)>]
extern unit Rmermaid_view_get_diagram_size(uint32 view, nativeint width, nativeint height)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rmermaid_view_set_fit", ExactSpelling = true)>]
extern unit Rmermaid_view_set_fit(uint32 view, MermaidFit fit)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rmermaid_view_get_fit", ExactSpelling = true)>]
extern MermaidFit Rmermaid_view_get_fit(uint32 view)

/// A factor applied to the size of the diagram (1 by default; 0.25 to 8).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rmermaid_view_set_zoom", ExactSpelling = true)>]
extern unit Rmermaid_view_set_zoom(uint32 view, float32 zoom)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rmermaid_view_get_zoom", ExactSpelling = true)>]
extern float32 Rmermaid_view_get_zoom(uint32 view)

/// The scale the diagram is drawn at: the zoom, and what the fit made of it.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rmermaid_view_get_scale", ExactSpelling = true)>]
extern float32 Rmermaid_view_get_scale(uint32 view)

/// Writes the view as shown as a PNG file (the window is captured,
/// Rwindow_capture). Returns: R_FALSE when the view is not in a shown
/// window, the backend cannot capture, or the file cannot be written.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rmermaid_view_save_png", ExactSpelling = true)>]
extern int Rmermaid_view_save_png(uint32 view, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string path)

/// Writes the diagram as an SVG file, in the colors of the theme.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rmermaid_view_save_svg", ExactSpelling = true)>]
extern int Rmermaid_view_save_svg(uint32 view, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string path)

/// The diagram as an SVG document, to release with Rmemory_free.
/// `size` receives its length in bytes, and may be NULL.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rmermaid_view_to_svg", ExactSpelling = true)>]
extern nativeint Rmermaid_view_to_svg(uint32 view, nativeint size)

/// Reads a text without drawing it: what an editor checks as the
/// user types. Callable from any thread.
/// error_line Receives the line of the first error (from 1), 0 when none; may be NULL.
/// Returns: The kind of diagram; R_MERMAID_NONE when the text is empty or has an error.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rmermaid_check", ExactSpelling = true)>]
extern MermaidKind Rmermaid_check([<MarshalAs(UnmanagedType.LPUTF8Str)>] string source, nativeint error_line)

/// What the first error of a text is ("unknown statement \"foo\""),
/// to release with Rmemory_free; NULL when the text has none. `size`
/// receives its length in bytes, and may be NULL. Callable from any thread.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rmermaid_check_message", ExactSpelling = true)>]
extern nativeint Rmermaid_check_message([<MarshalAs(UnmanagedType.LPUTF8Str)>] string source, nativeint size)

/// Shows a widget as a dialog of a window. The window takes
/// ownership of `content`: it is deleted when the dialog closes, so read
/// what you need from it before, or in `closed`.
/// The Escape key dismisses the dialog (result 0).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rdialog_open", ExactSpelling = true)>]
extern unit Rdialog_open(uint32 window, uint32 content, DialogClosedCallback closed, nativeint user_data)

/// Closes the dialog that contains a widget (the content itself or
/// anything inside it: the button that was clicked).
/// result Passed to the closed callback and returned by Rdialog_run.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rdialog_close", ExactSpelling = true)>]
extern unit Rdialog_close(uint32 widget, int result)

/// Shows a dialog and waits until it closes. Returns its result.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rdialog_run", ExactSpelling = true)>]
extern int Rdialog_run(uint32 window, uint32 content)

/// Shows a widget as a popup over the window, its top-left corner at
/// x, y (window coordinates; moved to stay inside the window): a search box,
/// a palette, a picker. Unlike a dialog it does not block the window: a click
/// outside it, or Escape, closes it. The application keeps the content (it is
/// not deleted on close) and can open it again. `closed` (may be NULL) is
/// called when it closes, with the result given to Rpopup_close (0 when dismissed).
/// The content draws its own background (a Border with a Background...).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rpopup_open", ExactSpelling = true)>]
extern unit Rpopup_open(uint32 window, uint32 content, float32 x, float32 y, DialogClosedCallback closed, nativeint user_data)

/// Closes the popup that contains a widget (the content or anything inside it).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rpopup_close", ExactSpelling = true)>]
extern unit Rpopup_close(uint32 widget, int result)

/// Returns: R_TRUE while the widget is shown as a popup.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rpopup_is_open", ExactSpelling = true)>]
extern int Rpopup_is_open(uint32 content)

/// Returns: R_TRUE while a dialog is shown in the window.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwindow_has_dialog", ExactSpelling = true)>]
extern int Rwindow_has_dialog(uint32 window)

/// Shows a message with buttons and waits for the answer.
/// window R_INVALID_ID: the first window of the application.
/// title  May be NULL.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rmessage_box", ExactSpelling = true)>]
extern MessageResult Rmessage_box(uint32 window, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string title, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string text, MessageButtons buttons)

/// Asks for a file to open.
/// desc May be NULL.
/// Returns: The path (UTF-8), valid until the next file dialog, or NULL when the user cancelled.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rfile_dialog_open", ExactSpelling = true)>]
extern nativeint Rfile_dialog_open(nativeint desc)

/// Asks where to save a file. An existing file was confirmed by the user.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rfile_dialog_save", ExactSpelling = true)>]
extern nativeint Rfile_dialog_save(nativeint desc)

/// Asks for a folder.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rfile_dialog_select_folder", ExactSpelling = true)>]
extern nativeint Rfile_dialog_select_folder(nativeint desc)

/// What the last file dialog returned: several paths with R_FILE_DIALOG_MULTIPLE.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rfile_dialog_get_result_count", ExactSpelling = true)>]
extern int Rfile_dialog_get_result_count()

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rfile_dialog_get_result", ExactSpelling = true)>]
extern nativeint Rfile_dialog_get_result(int index)

/// Registers a file held in memory under a path: every file Raven
/// reads (XML documents and their Include, Source and Font attributes,
/// themes, textures, fonts, Rfile_read) is looked up here first, so that
/// resources embedded in the executable need no file beside it. A relative
/// path names the file as it is written in the XML once joined to the
/// folder of the document that names it (Rxml_set_base_path for a
/// document given as text), e.g. "ui/editor.xml". Paths compare with '/'
/// and '\\' alike. Memory files are not watched for live reload. Call it
/// after Rinit; Rshutdown forgets every file.
/// copy R_TRUE: Raven keeps a copy; R_FALSE: `data` must outlive Raven (static data).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rfile_register_memory", ExactSpelling = true)>]
extern int Rfile_register_memory([<MarshalAs(UnmanagedType.LPUTF8Str)>] string path, nativeint data, unativeint size, int copy)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rfile_unregister_memory", ExactSpelling = true)>]
extern unit Rfile_unregister_memory([<MarshalAs(UnmanagedType.LPUTF8Str)>] string path)

/// R_TRUE when `path` is a file registered with Rfile_register_memory.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rfile_is_memory", ExactSpelling = true)>]
extern int Rfile_is_memory([<MarshalAs(UnmanagedType.LPUTF8Str)>] string path)

/// Whole files, with UTF-8 paths on every platform.
/// On Android and iOS, a relative path that names no file held in memory
/// and no file on disk is read from the app's package (the APK's assets/,
/// the bundle's resources), and so is every file Raven reads by its path.
/// Returns: Rfile_read: the content followed by a '\0', to release with
/// Rmemory_free; NULL when the file cannot be read. `size` may be NULL.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rfile_read", ExactSpelling = true)>]
extern nativeint Rfile_read([<MarshalAs(UnmanagedType.LPUTF8Str)>] string path, nativeint size)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rfile_write", ExactSpelling = true)>]
extern int Rfile_write([<MarshalAs(UnmanagedType.LPUTF8Str)>] string path, nativeint data, unativeint size)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rfile_browser_create", ExactSpelling = true)>]
extern uint32 Rfile_browser_create()

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rfile_browser_set_mode", ExactSpelling = true)>]
extern unit Rfile_browser_set_mode(uint32 browser, FileBrowserMode mode)

/// Shows a folder. "~" is the home of the user. Returns R_FALSE when it cannot be read.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rfile_browser_set_directory", ExactSpelling = true)>]
extern int Rfile_browser_set_directory(uint32 browser, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string path)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rfile_browser_get_directory", ExactSpelling = true)>]
extern nativeint Rfile_browser_get_directory(uint32 browser)

/// Reads the folder again.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rfile_browser_refresh", ExactSpelling = true)>]
extern unit Rfile_browser_refresh(uint32 browser)

/// Kinds of files the user chooses from; the first one is active. The strings are copied.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rfile_browser_set_filters", ExactSpelling = true)>]
extern unit Rfile_browser_set_filters(uint32 browser, nativeint filters, int count)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rfile_browser_set_show_hidden", ExactSpelling = true)>]
extern unit Rfile_browser_set_show_hidden(uint32 browser, int show)

/// R_TRUE lets several files be selected (Ctrl and Shift with a click).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rfile_browser_set_multiple", ExactSpelling = true)>]
extern unit Rfile_browser_set_multiple(uint32 browser, int multiple)

/// R_FALSE hides the name field, the filter list and the buttons:
/// what remains is an explorer to put in a side panel. Shown by default.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rfile_browser_set_controls_visible", ExactSpelling = true)>]
extern unit Rfile_browser_set_controls_visible(uint32 browser, int visible)

/// R_FALSE hides the list of places on the left.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rfile_browser_set_places_visible", ExactSpelling = true)>]
extern unit Rfile_browser_set_places_visible(uint32 browser, int visible)

/// Name typed in the name field (save mode).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rfile_browser_set_file_name", ExactSpelling = true)>]
extern unit Rfile_browser_set_file_name(uint32 browser, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string name)

/// Added to a name typed without extension, in save mode.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rfile_browser_set_default_extension", ExactSpelling = true)>]
extern unit Rfile_browser_set_default_extension(uint32 browser, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string extension)

/// Paths of the selected entries. The strings are valid until the selection or the folder changes.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rfile_browser_get_selection_count", ExactSpelling = true)>]
extern int Rfile_browser_get_selection_count(uint32 browser)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rfile_browser_get_selection", ExactSpelling = true)>]
extern nativeint Rfile_browser_get_selection(uint32 browser, int index)

/// Selects an entry of the folder by its name.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rfile_browser_select", ExactSpelling = true)>]
extern unit Rfile_browser_select(uint32 browser, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string name)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rfile_browser_set_accepted_callback", ExactSpelling = true)>]
extern unit Rfile_browser_set_accepted_callback(uint32 browser, FileBrowserCallback callback, nativeint user_data)

/// Called by the Cancel button.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rfile_browser_set_cancelled_callback", ExactSpelling = true)>]
extern unit Rfile_browser_set_cancelled_callback(uint32 browser, FileBrowserCallback callback, nativeint user_data)

/// Called when the selection changes; `path` is the entry under the cursor, or NULL.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rfile_browser_set_selection_changed_callback", ExactSpelling = true)>]
extern unit Rfile_browser_set_selection_changed_callback(uint32 browser, FileBrowserCallback callback, nativeint user_data)

/// Returns: R_TRUE when the system took the notification.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rnotification_show", ExactSpelling = true)>]
extern int Rnotification_show([<MarshalAs(UnmanagedType.LPUTF8Str)>] string title, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string body, NotificationUrgency urgency)

/// R_FALSE when the system shows no notifications here (Rnotification_show then always uses
/// the fallback): the null platform, no notification server on Linux, an executable outside of a
/// bundle on macOS.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rnotification_is_supported", ExactSpelling = true)>]
extern int Rnotification_is_supported()

/// Called with the notifications the system could not show; NULL: none.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rnotification_set_fallback", ExactSpelling = true)>]
extern unit Rnotification_set_fallback(NotificationFallback callback, nativeint user_data)

/// Called when the user clicks a notification of Rnotification_show
/// (on the UI thread), as R_NOTIFICATION_ACTIVATED of
/// Rnotification_set_callback, which also tells which one. NULL: none.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rnotification_set_clicked_callback", ExactSpelling = true)>]
extern unit Rnotification_set_clicked_callback(NotificationClickedCallback callback, nativeint user_data)

/// Shows a notification described by `desc` (see RNotificationDesc).
/// Returns: R_TRUE when the system took it; R_FALSE when it went to the fallback (or nowhere).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rnotification_show_desc", ExactSpelling = true)>]
extern int Rnotification_show_desc(nativeint desc)

/// Takes away the notification of that tag, shown by the system or by the fallback toast. The callback is not called.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rnotification_close", ExactSpelling = true)>]
extern unit Rnotification_close([<MarshalAs(UnmanagedType.LPUTF8Str)>] string tag)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rnotification_set_callback", ExactSpelling = true)>]
extern unit Rnotification_set_callback(NotificationCallback callback, nativeint user_data)

/// R_TRUE (the default): a click on a notification (not on one of
/// its buttons) brings its window back before the callback is called:
/// shown again if it was hidden or minimized, in front, with the keyboard.
/// R_FALSE: the application does what it wants in the callback.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rnotification_set_bring_to_front", ExactSpelling = true)>]
extern unit Rnotification_set_bring_to_front(int enabled)

/// A Toast that shows the notifications the system could not show,
/// with their title, icon and buttons; a click on one, or on a button, is
/// reported to Rnotification_set_callback as for the system's. Put it in
/// an Overlay (Queue="Stack" shows several at once). It takes the place
/// of the fallback callback (Rnotification_set_fallback). R_INVALID_ID: none.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rnotification_set_fallback_toast", ExactSpelling = true)>]
extern unit Rnotification_set_fallback_toast(uint32 toast)

/// Whether the notifications of the system have that feature here (R_FALSE where there are none).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rnotification_supports", ExactSpelling = true)>]
extern int Rnotification_supports(NotificationFeature feature)

/// What the user answered, without asking. Cheap: the platform
/// remembers it. On iOS the status of notifications is known shortly after
/// the start (R_PERMISSION_NOT_ASKED until then).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rpermission_get_status", ExactSpelling = true)>]
extern PermissionStatus Rpermission_get_status(Permission permission)

/// Asks the user, with the question of the system, when the status
/// is R_PERMISSION_NOT_ASKED or R_PERMISSION_DENIED; otherwise only answers
/// with the status. Several requests for the same permission share one
/// question. `callback` may be NULL.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rpermission_request", ExactSpelling = true)>]
extern unit Rpermission_request(Permission permission, PermissionCallback callback, nativeint user_data)

/// Opens the page of the application in the Settings of the system,
/// where the user changes what was refused for good (R_PERMISSION_BLOCKED).
/// Returns: R_FALSE when the platform has no such page.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rpermission_open_settings", ExactSpelling = true)>]
extern int Rpermission_open_settings()

/// Returns: The name of a permission or a status ("camera", "granted"...), for logs.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rpermission_to_string", ExactSpelling = true)>]
extern nativeint Rpermission_to_string(Permission permission)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rpermission_status_to_string", ExactSpelling = true)>]
extern nativeint Rpermission_status_to_string(PermissionStatus status)

/// Asks for one file to read (several with R_FILE_DIALOG_MULTIPLE). `desc` may be NULL.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rfile_open_async", ExactSpelling = true)>]
extern unit Rfile_open_async(nativeint desc, DeviceCallback callback, nativeint user_data)

/// Saves `size` bytes (copied: `data` may be freed at once) as a
/// file where the user chooses, proposed under `desc-&gt;file_name`. The
/// callback gives the file as saved: its name, and its path on desktops.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rfile_save_async", ExactSpelling = true)>]
extern unit Rfile_save_async(nativeint desc, nativeint data, unativeint size, DeviceCallback callback, nativeint user_data)

/// Same as Rfile_save_async, for a file that already exists (a path Raven can read), copied where the user chooses.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rfile_export_async", ExactSpelling = true)>]
extern unit Rfile_export_async(nativeint desc, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string path, DeviceCallback callback, nativeint user_data)

/// Asks for a folder: desktops only for now (R_DEVICE_UNSUPPORTED on iOS and Android).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rfile_select_folder_async", ExactSpelling = true)>]
extern unit Rfile_select_folder_async(nativeint desc, DeviceCallback callback, nativeint user_data)

/// Returns: R_TRUE when Rcamera_take_photo can show a camera (none on desktops, nor in the iOS Simulator).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rcamera_is_available", ExactSpelling = true)>]
extern int Rcamera_is_available()

/// Shows the camera of the system to take one photo. It asks for
/// R_PERMISSION_CAMERA first when needed (R_DEVICE_DENIED when refused).
/// The photo is a JPEG file in the cache of the application, with its
/// size in pixels, upright.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rcamera_take_photo", ExactSpelling = true)>]
extern unit Rcamera_take_photo(DeviceCallback callback, nativeint user_data)

/// Shows the photo picker of the system (desktops: a file dialog for
/// images). No permission is needed: the application only sees what the
/// user picks. Each photo is a file Raven can load (iOS: converted to JPEG
/// when it is HEIC).
/// max_count How many photos may be picked; 0: no limit.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rphoto_pick", ExactSpelling = true)>]
extern unit Rphoto_pick(int max_count, DeviceCallback callback, nativeint user_data)

/// Returns: R_TRUE when the device can play haptics (a phone; never a desktop).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rhaptic_is_supported", ExactSpelling = true)>]
extern int Rhaptic_is_supported()

/// A short vibration, as the controls of the system play when
/// touched. Nothing happens where there are none, or when the user turned
/// them off. Returns: R_TRUE when it was handed to the system.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rhaptic_play", ExactSpelling = true)>]
extern int Rhaptic_play(Haptic haptic)

/// Shows the share sheet of the system with a text and / or a file,
/// to send them to another application (mail, chat, Files...). The
/// callback says R_DEVICE_DONE once something was chosen (Android: once the
/// sheet was shown; it does not tell more), R_DEVICE_CANCELLED when it was
/// closed. R_DEVICE_UNSUPPORTED on desktops.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rshare_show", ExactSpelling = true)>]
extern unit Rshare_show(nativeint desc, DeviceCallback callback, nativeint user_data)

/// Sets the function that gets the answers to requests made before
/// a restart. Set it at the start, after Rinit: the answers waiting are
/// then given to it, and those that come later too, on the UI thread at a
/// later frame (never inside this call), each once. Until a callback is
/// set they are kept (Android: also across further restarts, for a day).
/// `callback` NULL keeps them again. Forgotten by Rshutdown.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rdevice_set_restored_callback", ExactSpelling = true)>]
extern unit Rdevice_set_restored_callback(DeviceRestoredCallback callback, nativeint user_data)

/// Shows a texture. R_INVALID_ID shows nothing.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rviewport_set_texture", ExactSpelling = true)>]
extern unit Rviewport_set_texture(uint32 viewport, uint32 texture)

/// How the texture is fitted in the widget. Default: R_STRETCH_FILL.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rviewport_set_stretch", ExactSpelling = true)>]
extern unit Rviewport_set_stretch(uint32 viewport, Stretch stretch)

/// R_TRUE flips the texture vertically (OpenGL framebuffers are bottom-up).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rviewport_set_flip_y", ExactSpelling = true)>]
extern unit Rviewport_set_flip_y(uint32 viewport, int flip)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rviewport_set_draw_callback", ExactSpelling = true)>]
extern unit Rviewport_set_draw_callback(uint32 viewport, ViewportDrawCallback callback, nativeint user_data)

/// Creates (or destroys) the native child window of the viewport.
/// The viewport must already be in a window.
/// Returns: R_TRUE on success.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rviewport_set_native", ExactSpelling = true)>]
extern int Rviewport_set_native(uint32 viewport, int enabled)

/// Fills `native` with the handles of the child window.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rviewport_get_native_handle", ExactSpelling = true)>]
extern int Rviewport_get_native_handle(uint32 viewport, nativeint native)

/// Size of the viewport in pixels after the last layout.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rviewport_get_pixel_size", ExactSpelling = true)>]
extern unit Rviewport_get_pixel_size(uint32 viewport, nativeint width, nativeint height)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rviewport_set_resize_callback", ExactSpelling = true)>]
extern unit Rviewport_set_resize_callback(uint32 viewport, ViewportResizeCallback callback, nativeint user_data)

/// R_TRUE redraws the window every frame while the viewport is
/// visible (game view). R_FALSE redraws only on Rwidget_invalidate (default).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rviewport_set_realtime", ExactSpelling = true)>]
extern unit Rviewport_set_realtime(uint32 viewport, int realtime)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rcustom_set_paint_callback", ExactSpelling = true)>]
extern unit Rcustom_set_paint_callback(uint32 widget, PaintCallback callback, nativeint user_data)

/// Reports the desired size of the widget. Without it the widget asks for 0 x 0.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rcustom_set_measure_callback", ExactSpelling = true)>]
extern unit Rcustom_set_measure_callback(uint32 widget, MeasureCallback callback, nativeint user_data)

/// Filled rectangle with rounded corners (radius 0 = sharp).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rdraw_rect", ExactSpelling = true)>]
extern unit Rdraw_rect(nativeint painter, float32 x, float32 y, float32 width, float32 height, float32 radius, float32 r, float32 g, float32 b, float32 a)

/// Soft shadow or glow: a rounded rectangle blurred by `blur` logical units.
/// Offset the rectangle for a drop shadow, or draw it under a shape for a glow.
/// Nonpositive width, height or blur draws nothing. Uses the same primitive as Border shadows.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rdraw_shadow", ExactSpelling = true)>]
extern unit Rdraw_shadow(nativeint painter, float32 x, float32 y, float32 width, float32 height, float32 radius, float32 blur, float32 r, float32 g, float32 b, float32 a)

/// Outline of a rounded rectangle, drawn inside its bounds.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rdraw_rect_outline", ExactSpelling = true)>]
extern unit Rdraw_rect_outline(nativeint painter, float32 x, float32 y, float32 width, float32 height, float32 radius, float32 thickness, float32 r, float32 g, float32 b, float32 a)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rdraw_circle", ExactSpelling = true)>]
extern unit Rdraw_circle(nativeint painter, float32 center_x, float32 center_y, float32 radius, float32 r, float32 g, float32 b, float32 a)

/// Anti-aliased line with round caps.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rdraw_line", ExactSpelling = true)>]
extern unit Rdraw_line(nativeint painter, float32 x0, float32 y0, float32 x1, float32 y1, float32 thickness, float32 r, float32 g, float32 b, float32 a)

/// Anti-aliased cubic Bezier curve from (x0, y0) to (x1, y1), pulled by two control points.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rdraw_curve", ExactSpelling = true)>]
extern unit Rdraw_curve(nativeint painter, float32 x0, float32 y0, float32 cx0, float32 cy0, float32 cx1, float32 cy1, float32 x1, float32 y1, float32 thickness, float32 r, float32 g, float32 b, float32 a)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rdraw_triangle", ExactSpelling = true)>]
extern unit Rdraw_triangle(nativeint painter, float32 x0, float32 y0, float32 x1, float32 y1, float32 x2, float32 y2, float32 r, float32 g, float32 b, float32 a)

/// Texture stretched to a rectangle and multiplied by a tint color.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rdraw_image", ExactSpelling = true)>]
extern unit Rdraw_image(nativeint painter, uint32 texture, float32 x, float32 y, float32 width, float32 height, float32 r, float32 g, float32 b, float32 a)

/// Draws UTF-8 text; (x, y) is the top-left corner of the first line.
/// font R_INVALID_ID uses the theme font.
/// size 0 uses R_METRIC_FONT_SIZE.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rdraw_text", ExactSpelling = true)>]
extern unit Rdraw_text(nativeint painter, uint32 font, float32 size, float32 x, float32 y, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string text, float32 r, float32 g, float32 b, float32 a)

/// Rounded rectangle of glass. It shows what was drawn before it,
/// frosted and bent along its rim, under a tint: (r, g, b) is the color of
/// the tint and `a` its strength (0 = clear glass, 1 = opaque color).
/// Works with any theme. Needs a backend that implements glass (the Vulkan
/// backend does).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rdraw_glass", ExactSpelling = true)>]
extern unit Rdraw_glass(nativeint painter, float32 x, float32 y, float32 width, float32 height, float32 radius, float32 r, float32 g, float32 b, float32 a)

/// Animates a value from the paint callback of a custom widget.
/// Moves the spring toward `target` by the time elapsed since the last
/// frame and returns its value. While it moves, the window keeps drawing
/// frames by itself. The first call puts the spring on its target.
///
///     static RSpring size;                                  (zeroed)
///     float s = Rdraw_spring(painter, &amp;size, hovered ? 1.0f : 0.0f, R_MOTION_BOUNCY);
///     Rdraw_circle(painter, cx, cy, 20.0f + 8.0f * s, ...);
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rdraw_spring", ExactSpelling = true)>]
extern float32 Rdraw_spring(nativeint painter, nativeint spring, float32 target, Motion motion)

/// Pushes a spring away from its target (units per second): it bounces back.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rspring_kick", ExactSpelling = true)>]
extern unit Rspring_kick(nativeint spring, float32 velocity)

/// Puts a spring at rest on a value, without animation.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rspring_set", ExactSpelling = true)>]
extern unit Rspring_set(nativeint spring, float32 value)

/// Restricts the following draws to a rectangle, intersected with the current one.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rdraw_push_clip_rect", ExactSpelling = true)>]
extern unit Rdraw_push_clip_rect(nativeint painter, float32 x, float32 y, float32 width, float32 height)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rdraw_pop_clip_rect", ExactSpelling = true)>]
extern unit Rdraw_pop_clip_rect(nativeint painter)

/// A shader from SPIR-V code (a fragment shader written with
/// raven_effect.glsl, as in a .spv file): `size` bytes, copied. R_INVALID_ID
/// when the code is not SPIR-V; a backend that refuses it reports an error
/// and the effect is drawn as a rectangle.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rshader_create", ExactSpelling = true)>]
extern uint32 Rshader_create(nativeint spirv, unativeint size, uint32 flags)

/// The same, from a .spv file (UTF-8 path, relative to the current folder).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rshader_create_from_file", ExactSpelling = true)>]
extern uint32 Rshader_create_from_file([<MarshalAs(UnmanagedType.LPUTF8Str)>] string path, uint32 flags)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rshader_destroy", ExactSpelling = true)>]
extern unit Rshader_destroy(uint32 shader)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rshader_is_valid", ExactSpelling = true)>]
extern int Rshader_is_valid(uint32 shader)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rshader_get_flags", ExactSpelling = true)>]
extern uint32 Rshader_get_flags(uint32 shader)

/// A built-in effect, created the first time it is asked for.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Reffect_get", ExactSpelling = true)>]
extern uint32 Reffect_get(Effect effect)

/// A built-in effect by its name ("aurora", "shimmer", "neon", "ripple", "plasma", "grain", "spotlight", "mesh"), or R_INVALID_ID.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Reffect_find", ExactSpelling = true)>]
extern uint32 Reffect_find([<MarshalAs(UnmanagedType.LPUTF8Str)>] string name)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Reffect_get_name", ExactSpelling = true)>]
extern nativeint Reffect_get_name(Effect effect)

/// Its colors and parameters when nothing else is given (Rshader_look_init uses them).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Reffect_get_defaults", ExactSpelling = true)>]
extern unit Reffect_get_defaults(Effect effect, nativeint look)

/// White to white, no parameter, no texture, square corners, animated when the shader is.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rshader_look_init", ExactSpelling = true)>]
extern unit Rshader_look_init(nativeint look)

/// Fills a look with the defaults of the shader when it is a built-in effect (else Rshader_look_init).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rshader_look_defaults", ExactSpelling = true)>]
extern unit Rshader_look_defaults(uint32 shader, nativeint look)

/// From a paint callback: draws the effect over a rectangle of the
/// widget (logical units, from its top left corner).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rdraw_shader", ExactSpelling = true)>]
extern unit Rdraw_shader(nativeint painter, uint32 shader, float32 x, float32 y, float32 width, float32 height, nativeint look)

/// The background of a border becomes an effect (its Background,
/// if any, is drawn under it; its child over it). R_INVALID_ID removes it.
/// XML: Effect="aurora" or Effect="file.spv", EffectColor, EffectColor2,
/// EffectParams="a,b,c,d", EffectAnimate, EffectBackdrop (for a file).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rborder_set_effect", ExactSpelling = true)>]
extern unit Rborder_set_effect(uint32 border, uint32 shader, nativeint look)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rborder_get_effect", ExactSpelling = true)>]
extern uint32 Rborder_get_effect(uint32 border)

/// Creates a window from a document whose root element is &lt;Window&gt;.
/// xml  UTF-8 text. It does not need to be null-terminated.
/// size Size of the text in bytes.
/// Returns: The window, or R_INVALID_ID. Parse errors are reported with
///         their line and column through the error callback (R_ERROR_XML).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwindow_create_from_xml", ExactSpelling = true)>]
extern uint32 Rwindow_create_from_xml(nativeint xml, unativeint size)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwindow_create_from_xml_file", ExactSpelling = true)>]
extern uint32 Rwindow_create_from_xml_file([<MarshalAs(UnmanagedType.LPUTF8Str)>] string path)

/// Creates a widget tree from a document whose root element is a
/// widget. The caller owns the returned widget until it is added to a parent.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwidget_create_from_xml", ExactSpelling = true)>]
extern uint32 Rwidget_create_from_xml(nativeint xml, unativeint size)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwidget_create_from_xml_file", ExactSpelling = true)>]
extern uint32 Rwidget_create_from_xml_file([<MarshalAs(UnmanagedType.LPUTF8Str)>] string path)

/// A folder looked into after the one of the document (see above),
/// and the first one for the documents given from memory. NULL or "": none.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rxml_set_base_path", ExactSpelling = true)>]
extern unit Rxml_set_base_path([<MarshalAs(UnmanagedType.LPUTF8Str)>] string path)

/// Turns auto-loading on or off (see above). It is on by default;
/// the environment variable RAVEN_AUTO_LOAD=0 turns it off without
/// rebuilding. Turned off, the register functions are the only way in;
/// the places where paths are looked for stay the same.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rxml_set_auto_load", ExactSpelling = true)>]
extern unit Rxml_set_auto_load(int enabled)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rxml_get_auto_load", ExactSpelling = true)>]
extern int Rxml_get_auto_load()

/// Turns live reload on or off. It is on by default, except in
/// the browser (Emscripten), where watching files would keep the page
/// drawing; the environment variable RAVEN_LIVE_RELOAD=0 or 1 changes the
/// default without rebuilding. When off, files are never looked at again.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rxml_set_live_reload", ExactSpelling = true)>]
extern unit Rxml_set_live_reload(int enabled)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rxml_get_live_reload", ExactSpelling = true)>]
extern int Rxml_get_live_reload()

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rxml_set_reload_callback", ExactSpelling = true)>]
extern unit Rxml_set_reload_callback(XmlReloadCallback callback, nativeint user_data)

/// Looks at the files now, without waiting for the next look
/// (there are five per second), even when live reload is off.
/// Returns: The number of files found changed.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rxml_check_files", ExactSpelling = true)>]
extern int Rxml_check_files()

/// Reads the &lt;Widget Name="..."&gt; declarations of a document (its
/// root, or the children of a &lt;Widgets&gt; root) so that the tags they
/// declare can be used in the documents loaded afterwards.
/// Returns: The number of tags declared.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rxml_register_widgets", ExactSpelling = true)>]
extern int Rxml_register_widgets(nativeint xml, unativeint size)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rxml_register_widgets_from_file", ExactSpelling = true)>]
extern int Rxml_register_widgets_from_file([<MarshalAs(UnmanagedType.LPUTF8Str)>] string path)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rxml_unregister_widget", ExactSpelling = true)>]
extern unit Rxml_unregister_widget([<MarshalAs(UnmanagedType.LPUTF8Str)>] string name)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rxml_is_widget_registered", ExactSpelling = true)>]
extern int Rxml_is_widget_registered([<MarshalAs(UnmanagedType.LPUTF8Str)>] string name)

/// The declared tags, for tools that list them.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rxml_get_registered_widget_count", ExactSpelling = true)>]
extern int Rxml_get_registered_widget_count()

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rxml_get_registered_widget_name", ExactSpelling = true)>]
extern nativeint Rxml_get_registered_widget_name(int index)

/// Registers a tag (or replaces what it was registered with).
/// Returns: R_FALSE when the name is the one of a widget of Raven, or when too many tags are registered (64).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rxml_register_tag", ExactSpelling = true)>]
extern int Rxml_register_tag([<MarshalAs(UnmanagedType.LPUTF8Str)>] string tag, XmlTagCreateCallback create, XmlTagAttributeCallback set_attribute, nativeint user_data)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rxml_unregister_tag", ExactSpelling = true)>]
extern unit Rxml_unregister_tag([<MarshalAs(UnmanagedType.LPUTF8Str)>] string tag)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rxml_is_tag_registered", ExactSpelling = true)>]
extern int Rxml_is_tag_registered([<MarshalAs(UnmanagedType.LPUTF8Str)>] string tag)

/// The path of a file named in a document: as the attributes
/// Source of Raven read it, looked for where files are looked for (see
/// Rxml_set_base_path): the folder of the document being loaded (while it
/// loads) and its subfolders, the base path, the current folder, PATH.
/// When no place holds it, the path it would have next to the document
/// (else in the base path). For the attributes of the tags made by code
/// that name files.
/// Returns: The path; valid until the next call.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rxml_resolve_path", ExactSpelling = true)>]
extern nativeint Rxml_resolve_path([<MarshalAs(UnmanagedType.LPUTF8Str)>] string path)

/// Sets a property from text, with the names and value syntax of the
/// XML attributes. Handy for scripting and data-driven tools.
/// Returns: R_TRUE when the attribute exists for this widget and the value is valid.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwidget_set_attribute", ExactSpelling = true)>]
extern int Rwidget_set_attribute(uint32 widget, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string name, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string value)

/// A new document with one element.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rxml_document_create", ExactSpelling = true)>]
extern uint32 Rxml_document_create([<MarshalAs(UnmanagedType.LPUTF8Str)>] string root_tag)

/// Reads a text into a document. Comments are kept.
/// error When not NULL, a mistake in the text is described there
/// and nothing is reported; when NULL it goes to the error callback.
/// Returns: The document, or R_INVALID_ID.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rxml_document_parse", ExactSpelling = true)>]
extern uint32 Rxml_document_parse(nativeint xml, unativeint size, nativeint error)

/// Reads a file. The paths written in it are relative to its folder.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rxml_document_load", ExactSpelling = true)>]
extern uint32 Rxml_document_load([<MarshalAs(UnmanagedType.LPUTF8Str)>] string path)

/// Releases a document and its nodes. What was built from it lives on.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rxml_document_destroy", ExactSpelling = true)>]
extern unit Rxml_document_destroy(uint32 document)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rxml_document_is_valid", ExactSpelling = true)>]
extern int Rxml_document_is_valid(uint32 document)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rxml_document_get_root", ExactSpelling = true)>]
extern uint32 Rxml_document_get_root(uint32 document)

/// Writes the document as text, one element per line, indented
/// with tabs. Rxml_node_get_line then says where each node was written.
/// Returns: The text, valid until the next call for this document or its destruction.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rxml_document_to_string", ExactSpelling = true)>]
extern nativeint Rxml_document_to_string(uint32 document)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rxml_document_save", ExactSpelling = true)>]
extern int Rxml_document_save(uint32 document, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string path)

/// Builds the widgets the document describes, as
/// Rwidget_create_from_xml does. When the root is a &lt;Window&gt;, builds what
/// the window would show (R_INVALID_ID when it is empty).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rxml_document_create_widget", ExactSpelling = true)>]
extern uint32 Rxml_document_create_widget(uint32 document)

/// Builds the window the document describes, as Rwindow_create_from_xml does.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rxml_document_create_window", ExactSpelling = true)>]
extern uint32 Rxml_document_create_window(uint32 document)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rxml_node_is_valid", ExactSpelling = true)>]
extern int Rxml_node_is_valid(uint32 node)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rxml_node_get_document", ExactSpelling = true)>]
extern uint32 Rxml_node_get_document(uint32 node)

/// Returns: The tag of an element, "" for a comment.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rxml_node_get_tag", ExactSpelling = true)>]
extern nativeint Rxml_node_get_tag(uint32 node)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rxml_node_set_tag", ExactSpelling = true)>]
extern unit Rxml_node_set_tag(uint32 node, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string tag)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rxml_node_is_comment", ExactSpelling = true)>]
extern int Rxml_node_is_comment(uint32 node)

/// The text inside an element (&lt;Label&gt;this&lt;/Label&gt;), or the text of a comment.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rxml_node_get_text", ExactSpelling = true)>]
extern nativeint Rxml_node_get_text(uint32 node)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rxml_node_set_text", ExactSpelling = true)>]
extern unit Rxml_node_set_text(uint32 node, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string text)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rxml_node_get_parent", ExactSpelling = true)>]
extern uint32 Rxml_node_get_parent(uint32 node)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rxml_node_get_child_count", ExactSpelling = true)>]
extern int Rxml_node_get_child_count(uint32 node)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rxml_node_get_child", ExactSpelling = true)>]
extern uint32 Rxml_node_get_child(uint32 node, int index)

/// Returns: The place of a node among the children of its parent; 0 for the root.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rxml_node_get_index", ExactSpelling = true)>]
extern int Rxml_node_get_index(uint32 node)

/// index Where among the children; -1 for the end.
/// Returns: The new node; R_INVALID_ID (R_ERROR_XML) when it would be nested
///         deeper than a document can be: 256 levels under the root, as
///         when a text is read. The same holds for the functions below.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rxml_node_add_child", ExactSpelling = true)>]
extern uint32 Rxml_node_add_child(uint32 parent, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string tag, int index)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rxml_node_add_comment", ExactSpelling = true)>]
extern uint32 Rxml_node_add_comment(uint32 parent, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string text, int index)

/// Reads a piece of XML (one element and what it contains) and
/// adds it: what a palette, a paste or a template inserts.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rxml_node_add_xml", ExactSpelling = true)>]
extern uint32 Rxml_node_add_xml(uint32 parent, nativeint xml, unativeint size, int index)

/// Removes a node and what it contains. The root stays.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rxml_node_remove", ExactSpelling = true)>]
extern unit Rxml_node_remove(uint32 node)

/// Moves a node, with what it contains, under another parent of
/// the same document or elsewhere under its own.
/// index Where among the children of the new parent, counted once the node has left its place; -1 for the end.
/// Returns: R_FALSE when it cannot be done (the root, a parent that is inside the node, or a place too deep).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rxml_node_move", ExactSpelling = true)>]
extern int Rxml_node_move(uint32 node, uint32 new_parent, int index)

/// Copies a node and what it contains, right after it. Returns the copy.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rxml_node_duplicate", ExactSpelling = true)>]
extern uint32 Rxml_node_duplicate(uint32 node)

/// The node as text. Valid until the next call for this document.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rxml_node_to_string", ExactSpelling = true)>]
extern nativeint Rxml_node_to_string(uint32 node)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rxml_node_get_attribute_count", ExactSpelling = true)>]
extern int Rxml_node_get_attribute_count(uint32 node)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rxml_node_get_attribute_name", ExactSpelling = true)>]
extern nativeint Rxml_node_get_attribute_name(uint32 node, int index)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rxml_node_get_attribute_value", ExactSpelling = true)>]
extern nativeint Rxml_node_get_attribute_value(uint32 node, int index)

/// Returns: The value of an attribute (names are compared without case), or NULL when the node does not have it.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rxml_node_get_attribute", ExactSpelling = true)>]
extern nativeint Rxml_node_get_attribute(uint32 node, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string name)

/// Sets an attribute, added after the others when it is new. A NULL value removes it.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rxml_node_set_attribute", ExactSpelling = true)>]
extern unit Rxml_node_set_attribute(uint32 node, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string name, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string value)

/// Returns: The line of the node, starting at 1, in the text the document
/// was read from or last written to; 0 for a node added since.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rxml_node_get_line", ExactSpelling = true)>]
extern int Rxml_node_get_line(uint32 node)

/// Returns: The widget (the window, for a &lt;Window&gt;) the node became the
/// last time the document was built, or R_INVALID_ID: never built,
/// destroyed since, or not a widget (an &lt;Item&gt;, a comment). A tag declared
/// with &lt;Widget&gt; gives the widget it stands for.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rxml_node_get_widget", ExactSpelling = true)>]
extern uint32 Rxml_node_get_widget(uint32 node)

/// Returns: The node a widget was built from, or R_INVALID_ID: not built
/// from a document, or the document is gone. The widgets inside a tag
/// declared with &lt;Widget&gt; all come from the node where the tag is used.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwidget_get_xml_node", ExactSpelling = true)>]
extern uint32 Rwidget_get_xml_node(uint32 widget)

/// The tags of the library, &lt;Window&gt; included. Those declared with &lt;Widget&gt; are listed by Rxml_get_registered_widget_name.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rxml_get_tag_count", ExactSpelling = true)>]
extern int Rxml_get_tag_count()

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rxml_get_tag_name", ExactSpelling = true)>]
extern nativeint Rxml_get_tag_name(int index)

/// Returns: One line about a tag, "" when there is nothing to say.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rxml_get_tag_description", ExactSpelling = true)>]
extern nativeint Rxml_get_tag_description([<MarshalAs(UnmanagedType.LPUTF8Str)>] string tag)

/// Returns: 0: no child widget; 1: a single one; 2: any number. Declared and unknown tags give 2.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rxml_get_tag_children", ExactSpelling = true)>]
extern int Rxml_get_tag_children([<MarshalAs(UnmanagedType.LPUTF8Str)>] string tag)

/// The attributes of a tag: its own first, then those every widget
/// has, then those of its place in its parent. For a tag declared with
/// &lt;Widget&gt;, its own are its parameters.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rxml_get_attribute_count", ExactSpelling = true)>]
extern int Rxml_get_attribute_count([<MarshalAs(UnmanagedType.LPUTF8Str)>] string tag)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rxml_get_attribute_info", ExactSpelling = true)>]
extern int Rxml_get_attribute_info([<MarshalAs(UnmanagedType.LPUTF8Str)>] string tag, int index, nativeint info)

/// Loads a script given as text (not an XML document): its
/// functions become actions, its globals are initialized.
/// name Names it in the diagnostics (a file name); may be NULL.
/// Returns: R_FALSE when it has an error (nothing of it is installed).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rscript_load", ExactSpelling = true)>]
extern int Rscript_load(nativeint source, unativeint size, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string name)

/// The same from a file (.rvs).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rscript_load_file", ExactSpelling = true)>]
extern int Rscript_load_file([<MarshalAs(UnmanagedType.LPUTF8Str)>] string path)

/// Checks a script, or the scripts of an XML document and the
/// functions its widgets name, without running anything nor building a
/// widget. The diagnostics are reported as usual.
/// source A script, or an XML document (text that starts with '&lt;').
/// Returns: The number of errors.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rscript_check", ExactSpelling = true)>]
extern int Rscript_check(nativeint source, unativeint size, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string name)

/// Returns: The number of errors in the file (a .rvs or an .xml), -1 when it cannot be read.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rscript_check_file", ExactSpelling = true)>]
extern int Rscript_check_file([<MarshalAs(UnmanagedType.LPUTF8Str)>] string path)

/// Formats a script: one statement per line, blocks indented,
/// spaces around operators; comments are kept.
/// indent One level of indentation; NULL for four spaces.
/// Returns: The text, valid until the next call; NULL when the script has a
/// syntax error (it is not changed).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rscript_format", ExactSpelling = true)>]
extern nativeint Rscript_format(nativeint source, unativeint size, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string indent)

/// Removes every script function (their actions are unbound) and every global. Not while a script runs.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rscript_reset", ExactSpelling = true)>]
extern unit Rscript_reset()

/// Returns: R_TRUE when a script function has that name.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rscript_has_function", ExactSpelling = true)>]
extern int Rscript_has_function([<MarshalAs(UnmanagedType.LPUTF8Str)>] string name)

/// R_FALSE: the &lt;Script&gt; elements of the documents are read but not
/// compiled nor run (a design tool that shows interfaces without running
/// them). On by default.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rscript_set_enabled", ExactSpelling = true)>]
extern unit Rscript_set_enabled(int enabled)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rscript_is_enabled", ExactSpelling = true)>]
extern int Rscript_is_enabled()

/// The limits of the scripts. 0 keeps a value.
/// max_instructions Instructions one invocation (an event) may run (10 000 000).
/// max_depth Calls nested (200).
/// max_memory Bytes of strings and arrays alive (64 MB).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rscript_set_limits", ExactSpelling = true)>]
extern unit Rscript_set_limits(uint32 max_instructions, int max_depth, unativeint max_memory)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rscript_set_log_callback", ExactSpelling = true)>]
extern unit Rscript_set_log_callback(ScriptLogCallback callback, nativeint user_data)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rscript_set_diagnostic_callback", ExactSpelling = true)>]
extern unit Rscript_set_diagnostic_callback(ScriptDiagnosticCallback callback, nativeint user_data)

/// Loads a CSV table of translations from a file. Returns the number of keys read, -1 on an error.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rlocale_load_csv", ExactSpelling = true)>]
extern int Rlocale_load_csv([<MarshalAs(UnmanagedType.LPUTF8Str)>] string path)

/// Same, from text in memory (UTF-8).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rlocale_load_csv_from_memory", ExactSpelling = true)>]
extern int Rlocale_load_csv_from_memory(nativeint csv, unativeint size)

/// Forgets every table.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rlocale_clear", ExactSpelling = true)>]
extern unit Rlocale_clear()

/// Adds or replaces one text of one language.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rlocale_set_text", ExactSpelling = true)>]
extern unit Rlocale_set_text([<MarshalAs(UnmanagedType.LPUTF8Str)>] string language, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string key, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string text)

/// Number of languages in the tables, and their codes, in the order of the columns.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rlocale_get_language_count", ExactSpelling = true)>]
extern int Rlocale_get_language_count()

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rlocale_get_language_at", ExactSpelling = true)>]
extern nativeint Rlocale_get_language_at(int index)

/// Chooses the language: an exact code ("pt-BR"), or its first part
/// ("pt") when the tables have no such column. Every widget that shows a key
/// is updated, and the layout of the windows follows its direction (an
/// Arabic, Hebrew, Persian or Urdu language is laid out from right to left,
/// see Rset_layout_direction). Returns R_FALSE when no column matches (the
/// language is set all the same: the texts fall back).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rlocale_set_language", ExactSpelling = true)>]
extern int Rlocale_set_language([<MarshalAs(UnmanagedType.LPUTF8Str)>] string code)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rlocale_get_language", ExactSpelling = true)>]
extern nativeint Rlocale_get_language()

/// The language of the user, from the system ("fr-FR", "en-US"...).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rlocale_get_system_language", ExactSpelling = true)>]
extern nativeint Rlocale_get_system_language()

/// The language whose texts are shown when the current one has none (default: the first column).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rlocale_set_fallback_language", ExactSpelling = true)>]
extern unit Rlocale_set_fallback_language([<MarshalAs(UnmanagedType.LPUTF8Str)>] string code)

/// R_TRUE when the language is written from right to left.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rlocale_is_rtl", ExactSpelling = true)>]
extern int Rlocale_is_rtl()

/// Called after the language or the tables changed (the widgets are already updated).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rlocale_set_changed_callback", ExactSpelling = true)>]
extern unit Rlocale_set_changed_callback(LocaleChangedCallback callback, nativeint user_data)

/// The text of a key in the current language (see the fallbacks above). Never NULL.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtr", ExactSpelling = true)>]
extern nativeint Rtr([<MarshalAs(UnmanagedType.LPUTF8Str)>] string key)

/// R_TRUE when the key has a text in the current language or the fallback one.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtr_exists", ExactSpelling = true)>]
extern int Rtr_exists([<MarshalAs(UnmanagedType.LPUTF8Str)>] string key)

/// The text of a key with its {0} {1} ... replaced by the arguments
/// (translators may put them in any order). "{{" is a brace.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtr_format", ExactSpelling = true)>]
extern nativeint Rtr_format([<MarshalAs(UnmanagedType.LPUTF8Str)>] string key, nativeint args, int arg_count)

/// The plural form of a key for a count: the key followed by the CLDR
/// category of the count in the current language (".zero", ".one", ".two",
/// ".few", ".many", ".other"), else ".other", else the key itself. {n} is
/// replaced by the count, written in the conventions of the language.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtr_plural", ExactSpelling = true)>]
extern nativeint Rtr_plural([<MarshalAs(UnmanagedType.LPUTF8Str)>] string key, int count)

/// Makes a widget show a key: an attribute ("Text", "Tooltip",
/// "Title", "Placeholder"... any attribute that takes a text) is set to the
/// translation now and every time the language changes. NULL or "" stops it.
/// Same as Rwidget_set_attribute(widget, attribute, "@key").
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwidget_set_text_key", ExactSpelling = true)>]
extern unit Rwidget_set_text_key(uint32 widget, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string attribute, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string key)

/// A number written in the conventions of the language: decimal separator and digit grouping ("1 234,5" in French).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rlocale_format_number", ExactSpelling = true)>]
extern nativeint Rlocale_format_number(float value, int decimals)

/// Forces the clock of every time shown (a setting of the
/// application): R_CLOCK_12_HOUR, R_CLOCK_24_HOUR, or R_CLOCK_AUTO (default)
/// to follow the locale. A TimePicker can still choose its own (Clock="24").
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rlocale_set_clock", ExactSpelling = true)>]
extern unit Rlocale_set_clock(Clock clock)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rlocale_get_clock", ExactSpelling = true)>]
extern Clock Rlocale_get_clock()

/// R_TRUE when times are shown on 12 hours with AM and PM. With
/// Rlocale_set_clock, what it forces; else, when the application chose a
/// language (Rlocale_set_language), the usage of that language (from CLDR:
/// en-US, en-CA, en-AU, en-IN, hi, ar, ko, zh-TW, fil... use 12 hours, most
/// others 24); else the setting of the user on the system (Windows, macOS,
/// the LC_TIME of Linux), or the usage of the language of the system.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rlocale_uses_12_hour_clock", ExactSpelling = true)>]
extern int Rlocale_uses_12_hour_clock()

/// "AM" (pm = R_FALSE) or "PM" in the language: the keys Raven.AM / Raven.PM when the tables have them. Never NULL.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rlocale_get_day_period", ExactSpelling = true)>]
extern nativeint Rlocale_get_day_period(int pm)

/// A time of the day (hour 0 to 23) as the locale writes it: "3:05 PM", "15:05", "오후 3:05".
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rlocale_format_time", ExactSpelling = true)>]
extern nativeint Rlocale_format_time(int hour, int minute, int second, int show_seconds)

/// The zone of the system ("Europe/Paris"): the TZ variable, the
/// link /etc/localtime, else what the system says; "UTC" when it says
/// nothing. Valid until the next call.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtimezone_get_system", ExactSpelling = true)>]
extern nativeint Rtimezone_get_system()

/// The folder of the tz database (the files "Europe/Paris"...), or
/// the packed tzdata file of Android, to read instead of the system's: for
/// a database shipped with the application, or tests. It is then the only
/// one read. NULL: the system's (or the TZDIR variable). Forgets the zones
/// read so far.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtimezone_set_directory", ExactSpelling = true)>]
extern unit Rtimezone_set_directory([<MarshalAs(UnmanagedType.LPUTF8Str)>] string path)

/// R_TRUE when the zone is known. Every function takes a name of
/// the tz database, "UTC", a POSIX TZ rule ("EST5EDT,M3.2.0,M11.1.0"), or
/// NULL / "" for the zone of the system.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtimezone_is_valid", ExactSpelling = true)>]
extern int Rtimezone_is_valid([<MarshalAs(UnmanagedType.LPUTF8Str)>] string zone)

/// The date and time an instant shows in a zone (month 1 to 12). R_FALSE for an unknown zone.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtimezone_to_local", ExactSpelling = true)>]
extern int Rtimezone_to_local([<MarshalAs(UnmanagedType.LPUTF8Str)>] string zone, float utc, nativeint year, nativeint month, nativeint day, nativeint hour, nativeint minute, nativeint second)

/// The instant a date and time of a zone is. When the clocks go
/// forward, the times they skip do not exist: such a time is moved forward
/// by the length of the gap (02:30 becomes 03:30). When they go back, the
/// times of the hour repeated happen twice: the first is taken (still in
/// summer time). Rtimezone_count_local tells these cases apart.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtimezone_from_local", ExactSpelling = true)>]
extern float Rtimezone_from_local([<MarshalAs(UnmanagedType.LPUTF8Str)>] string zone, int year, int month, int day, int hour, int minute, int second)

/// How many instants show this date and time in the zone: 1, 0 (skipped when the clocks went forward) or 2 (repeated when they went back).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtimezone_count_local", ExactSpelling = true)>]
extern int Rtimezone_count_local([<MarshalAs(UnmanagedType.LPUTF8Str)>] string zone, int year, int month, int day, int hour, int minute, int second)

/// Seconds the zone is ahead of UTC at an instant (3600 in Paris in winter, -14400 in New York in summer).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtimezone_get_offset", ExactSpelling = true)>]
extern int Rtimezone_get_offset([<MarshalAs(UnmanagedType.LPUTF8Str)>] string zone, float utc)

/// R_TRUE when the zone is on summer (daylight saving) time at the instant.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtimezone_is_daylight_saving", ExactSpelling = true)>]
extern int Rtimezone_is_daylight_saving([<MarshalAs(UnmanagedType.LPUTF8Str)>] string zone, float utc)

/// The abbreviation of the zone at an instant ("CET", "EDT"; "+03" where the database has no name).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtimezone_get_abbreviation", ExactSpelling = true)>]
extern nativeint Rtimezone_get_abbreviation([<MarshalAs(UnmanagedType.LPUTF8Str)>] string zone, float utc)

/// The zone at an instant, to show: "CET, UTC+1", "EDT, UTC-4", "IST, UTC+5:30", "UTC+3" when it has no name.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtimezone_get_label", ExactSpelling = true)>]
extern nativeint Rtimezone_get_label([<MarshalAs(UnmanagedType.LPUTF8Str)>] string zone, float utc)

/// Size of every text, 1 = as designed (0.5 to 4). Controls grow with their text.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Raccessibility_set_text_scale", ExactSpelling = true)>]
extern unit Raccessibility_set_text_scale(float32 scale)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Raccessibility_get_text_scale", ExactSpelling = true)>]
extern float32 Raccessibility_get_text_scale()

/// Themes of high contrast: black and white, yellow focus, thick
/// borders (the dark one, or the light one when the theme in use is light).
/// R_FALSE goes back to the theme used before.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Raccessibility_set_high_contrast", ExactSpelling = true)>]
extern unit Raccessibility_set_high_contrast(int enabled)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Raccessibility_get_high_contrast", ExactSpelling = true)>]
extern int Raccessibility_get_high_contrast()

/// R_TRUE: the focus ring is always shown (not only after the keyboard was used), and thicker.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Raccessibility_set_focus_always_visible", ExactSpelling = true)>]
extern unit Raccessibility_set_focus_always_visible(int enabled)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Raccessibility_get_focus_always_visible", ExactSpelling = true)>]
extern int Raccessibility_get_focus_always_visible()

/// Reduced motion, for the whole application: R_TRUE and nothing
/// moves by itself. Changes are immediate (no spring, no slide, no bounce,
/// no transition), and the effects (raven_shader.h) stand still; they still
/// follow the pointer. Same as Rset_animations_enabled(R_FALSE).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Raccessibility_set_reduce_motion", ExactSpelling = true)>]
extern unit Raccessibility_set_reduce_motion(int enabled)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Raccessibility_get_reduce_motion", ExactSpelling = true)>]
extern int Raccessibility_get_reduce_motion()

/// A filter on the colors of the interface (pictures and viewports keep theirs).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Raccessibility_set_color_filter", ExactSpelling = true)>]
extern unit Raccessibility_set_color_filter(ColorFilter filter)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Raccessibility_get_color_filter", ExactSpelling = true)>]
extern ColorFilter Raccessibility_get_color_filter()

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Raccessibility_get_system_settings", ExactSpelling = true)>]
extern unit Raccessibility_get_system_settings(nativeint settings)

/// Applies the settings of the system (text size, contrast, motion).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Raccessibility_follow_system", ExactSpelling = true)>]
extern unit Raccessibility_follow_system()

/// What the screen reader says of the widget; NULL: what it shows (or the label before it).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwidget_set_accessible_name", ExactSpelling = true)>]
extern unit Rwidget_set_accessible_name(uint32 widget, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string name)

/// The name the screen reader uses (given, or found). Valid until the next call.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwidget_get_accessible_name", ExactSpelling = true)>]
extern nativeint Rwidget_get_accessible_name(uint32 widget)

/// A longer explanation, read after the name.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwidget_set_accessible_description", ExactSpelling = true)>]
extern unit Rwidget_set_accessible_description(uint32 widget, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string description)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwidget_set_accessible_role", ExactSpelling = true)>]
extern unit Rwidget_set_accessible_role(uint32 widget, AccessibleRole role)

/// The role the screen reader sees (given, or the one of the type).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwidget_get_accessible_role", ExactSpelling = true)>]
extern AccessibleRole Rwidget_get_accessible_role(uint32 widget)

/// R_TRUE: hidden from screen readers, with what it contains (decoration).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwidget_set_accessible_hidden", ExactSpelling = true)>]
extern unit Rwidget_set_accessible_hidden(uint32 widget, int hidden)

/// The widget is named by another one (a label): its text is the name.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwidget_set_accessible_labelled_by", ExactSpelling = true)>]
extern unit Rwidget_set_accessible_labelled_by(uint32 widget, uint32 label)

/// Explicit screen-reader press action, including for custom widgets.
/// NULL removes the override. Does not change pointer or keyboard handling.
/// Disabled widgets (including disabled ancestors) cannot be pressed.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwidget_set_accessible_action", ExactSpelling = true)>]
extern unit Rwidget_set_accessible_action(uint32 widget, AccessiblePressCallback press, nativeint user_data)

/// Override the checked state: 1 checked, 0 unchecked, -1 restores the
/// widget's default (not checkable for a custom widget). The application owns
/// this state; a press callback updates it when appropriate.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rwidget_set_accessible_checked", ExactSpelling = true)>]
extern unit Rwidget_set_accessible_checked(uint32 widget, int ``checked``)

/// Has a message read (a save that ended, an error). `assertive`: interrupts what is being read.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Raccessibility_announce", ExactSpelling = true)>]
extern unit Raccessibility_announce([<MarshalAs(UnmanagedType.LPUTF8Str)>] string text, int assertive)

/// R_TRUE when a screen reader is reading the windows of the application.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Raccessibility_is_screen_reader_active", ExactSpelling = true)>]
extern int Raccessibility_is_screen_reader_active()

/// Makes the next Rinit use the host platform. The structure is copied; NULL restores the default.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rhost_platform_register", ExactSpelling = true)>]
extern unit Rhost_platform_register(nativeint desc)

/// Returns: R_TRUE while the running library uses the host platform.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rhost_platform_is_active", ExactSpelling = true)>]
extern int Rhost_platform_is_active()

/// Size of a host window in pixels, and pixels per logical unit.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rhost_window_set_size", ExactSpelling = true)>]
extern unit Rhost_window_set_size(uint32 window, int width, int height, float32 scale)

/// What covers a host window on a phone or a tablet, in pixels: the
/// safe area (status bar, notch, home indicator; NULL: none) and the height
/// of the on-screen keyboard over its bottom (0: hidden). The content is laid
/// out inside them (Rwindow_get_safe_area, Rwindow_get_keyboard_area).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rhost_window_set_insets", ExactSpelling = true)>]
extern unit Rhost_window_set_insets(uint32 window, nativeint safe_area, int keyboard_height)

/// The application's system is in dark (R_TRUE) or light (R_FALSE)
/// mode, -1 when it does not tell (the default): Rtheme_get_system_dark,
/// and Rtheme_follow_system follows it.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rhost_set_system_dark", ExactSpelling = true)>]
extern unit Rhost_set_system_dark(int dark)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rhost_inject_mouse_move", ExactSpelling = true)>]
extern unit Rhost_inject_mouse_move(uint32 window, int x, int y, uint32 modifiers)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rhost_inject_mouse_button", ExactSpelling = true)>]
extern unit Rhost_inject_mouse_button(uint32 window, int x, int y, MouseButton button, int pressed, uint32 modifiers)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rhost_inject_mouse_wheel", ExactSpelling = true)>]
extern unit Rhost_inject_mouse_wheel(uint32 window, float32 wheel_x, float32 wheel_y, uint32 modifiers)

/// The pointer left the window: hover states end.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rhost_inject_mouse_leave", ExactSpelling = true)>]
extern unit Rhost_inject_mouse_leave(uint32 window)

/// repeat R_TRUE for a key held down (auto-repeat).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rhost_inject_key", ExactSpelling = true)>]
extern unit Rhost_inject_key(uint32 window, Key key, int pressed, uint32 modifiers, int repeat)

/// One typed Unicode code point.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rhost_inject_text", ExactSpelling = true)>]
extern unit Rhost_inject_text(uint32 window, uint32 codepoint)

/// The input method of the application's system composes `text`
/// (preedit), with its selection in bytes (see Rwindow_inject_composition).
/// NULL or "" cancels it; the committed text then comes through
/// Rhost_inject_text. Rwindow_get_text_input_rect tells where to put the
/// candidate window.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rhost_inject_composition", ExactSpelling = true)>]
extern unit Rhost_inject_composition(uint32 window, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string text, int selection_start, int selection_end)

/// The window gained or lost the keyboard. Losing it closes popups and drops captures.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rhost_inject_focus", ExactSpelling = true)>]
extern unit Rhost_inject_focus(uint32 window, int focused)

/// The user asked to close the window (its close callback decides).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rhost_inject_close", ExactSpelling = true)>]
extern unit Rhost_inject_close(uint32 window)

/// The user answered a permission_request (or the status changed
/// by itself). The waiting Rpermission_request callbacks get it at the
/// next frame. Any thread.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rhost_permission_answer", ExactSpelling = true)>]
extern unit Rhost_permission_answer(Permission permission, PermissionStatus status)

/// The end of a service_request: the files it gave (copied; paths
/// Raven can read; size 0 is read from the file), at the next frame. Once
/// per request. Any thread.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rhost_service_complete", ExactSpelling = true)>]
extern unit Rhost_service_complete(uint32 request, DeviceResult result, nativeint files, int count)

/// The answer to a request made before the application was started
/// again (an embedder whose process the system ended while its screen was
/// in front), for the Rdevice_set_restored_callback of the application:
/// `service` is the kind of request it was (not R_HOST_SERVICE_SHARE); the
/// files are copied. Kept until the application sets the callback, then
/// given to it at a later frame. Any thread.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rhost_service_restored", ExactSpelling = true)>]
extern unit Rhost_service_restored(HostService service, DeviceResult result, nativeint files, int count)

/// R_TRUE makes what is drawn depend only on what the test does:
/// every frame advances the animations by 1/60 s (Rset_animation_time_step),
/// and the carets of the text fields stay lit instead of blinking. R_FALSE
/// gives the clock back (time step 0).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtest_set_deterministic", ExactSpelling = true)>]
extern unit Rtest_set_deterministic(int enabled)

[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtest_is_deterministic", ExactSpelling = true)>]
extern int Rtest_is_deterministic()

/// Media players (raven_controls.h, VIDEO AND SOUND) made from now
/// on play a fake clip instead of their file: `duration` seconds of
/// `width` x `height` pictures, `fps` per second, computed from the time
/// (the red channel of the top-left pixel is the number of the picture,
/// modulo 256), with a sound track. It plays on the clock of the
/// animations, so with Rtest_set_deterministic each frame is 1/60 s of
/// it. It opens at the first frame after the load; a source whose name
/// contains "invalid" fails then, one that ends in .wav, .mp3, .m4a, .aac,
/// .ogg or .flac has no picture. Rmedia_is_supported is then R_TRUE.
/// A duration of 0 or less gives the media of the system back.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtest_set_fake_media", ExactSpelling = true)>]
extern unit Rtest_set_fake_media(float duration, int width, int height, float fps)

/// Returns: What the goldens of this run are made with, "OS-backend":
/// "macos-metal", "linux-vulkan", "windows-vulkan", "web-webgl"... and
/// "null" with the null backend.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtest_get_platform_tag", ExactSpelling = true)>]
extern nativeint Rtest_get_platform_tag()

/// Finds a widget by name (Rwidget_set_name, Name="" in XML). The
/// path may have several names separated by '/': "settings/ok" is the
/// widget named "ok" inside the one named "settings". In a window, the
/// open popups (menus, dialogs) are searched first, top first, then the
/// content.
/// scope A window or a widget.
/// Returns: R_INVALID_ID when nothing has that name (no error is reported).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtest_find", ExactSpelling = true)>]
extern uint32 Rtest_find(uint32 scope, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string path)

/// Moves the mouse to the middle of the widget, presses and releases the left button.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtest_click", ExactSpelling = true)>]
extern int Rtest_click(uint32 widget)

/// Two clicks in a row on the middle of the widget, seen as a double click.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtest_double_click", ExactSpelling = true)>]
extern int Rtest_double_click(uint32 widget)

/// A click of the right button on the middle of the widget (a context menu).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtest_right_click", ExactSpelling = true)>]
extern int Rtest_right_click(uint32 widget)

/// Clicks at a position of a widget or a window.
/// clicks 1 for a click, 2 for a double click, 3 for a triple click.
/// modifiers RModifier held during the clicks (R_MOD_SHIFT...).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtest_click_at", ExactSpelling = true)>]
extern int Rtest_click_at(uint32 target, float32 x, float32 y, MouseButton button, int clicks, uint32 modifiers)

/// Moves the mouse over the middle of the widget, without clicking.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtest_hover", ExactSpelling = true)>]
extern int Rtest_hover(uint32 widget)

/// Moves the mouse to a position of a widget or a window.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtest_hover_at", ExactSpelling = true)>]
extern int Rtest_hover_at(uint32 target, float32 x, float32 y)

/// Presses the left button on the middle of the widget, moves by
/// (dx, dy) in several steps, and releases: a slider, a splitter, a
/// window dragged by a widget.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtest_drag", ExactSpelling = true)>]
extern int Rtest_drag(uint32 widget, float32 dx, float32 dy)

/// Drags from the middle of one widget to the middle of another (drag and drop).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtest_drag_to", ExactSpelling = true)>]
extern int Rtest_drag_to(uint32 from, uint32 ``to``)

/// Turns the mouse wheel over the middle of the widget: `wheel_y`
/// notches (positive: toward the top, as a wheel turned away from the
/// user), `wheel_x` notches sideways.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtest_scroll", ExactSpelling = true)>]
extern int Rtest_scroll(uint32 widget, float32 wheel_x, float32 wheel_y)

/// Presses and releases a key, with RModifier held. A widget
/// target gets the keyboard focus first; a window sends the key to what
/// has the focus.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtest_key", ExactSpelling = true)>]
extern int Rtest_key(uint32 target, Key key, uint32 modifiers)

/// Types UTF-8 text as a keyboard would. A widget target gets the
/// keyboard focus first. '\n', '\t' and '\b' are sent as the keys Enter,
/// Tab and Backspace.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtest_type_text", ExactSpelling = true)>]
extern int Rtest_type_text(uint32 target, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string text)

/// A finger touches the middle of the widget and leaves at once.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtest_tap", ExactSpelling = true)>]
extern int Rtest_tap(uint32 widget)

/// A finger put on the middle of the widget moves by (dx, dy) in
/// `seconds`, and leaves: a fast swipe flicks a list, which then coasts
/// (Rtest_settle lets it stop).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtest_swipe", ExactSpelling = true)>]
extern int Rtest_swipe(uint32 widget, float32 dx, float32 dy, float seconds)

/// Produces `frames` frames (Rdraw_frame). Returns: R_FALSE once the application quits.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtest_pump", ExactSpelling = true)>]
extern int Rtest_pump(int frames)

/// Returns: R_TRUE when nothing waits for a frame: no posted task, no layout
/// to do, nothing to paint, no animation, no layout spring, no inertia.
/// Windows that redraw all the time (Rwindow_set_continuous_redraw, a
/// realtime viewport) and the timers are not counted.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtest_is_idle", ExactSpelling = true)>]
extern int Rtest_is_idle()

/// Produces frames until Rtest_is_idle, each advancing the
/// animations by the time step (1/60 s unless Rset_animation_time_step
/// gives another), for at most `max_seconds` of that time.
/// Returns: R_FALSE when it was still moving at the end.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtest_settle", ExactSpelling = true)>]
extern int Rtest_settle(float max_seconds)

/// Returns: What the user reads in the widget: the text of a field, else
/// its label (as screen readers say it: the text of a Label, a Button, a
/// Checkbox...). "" when it has none. Valid until the next call.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtest_get_text", ExactSpelling = true)>]
extern nativeint Rtest_get_text(uint32 widget)

/// Returns: R_TRUE when the widget can be seen: in a window, Visible with
/// all that holds it, on the page a Switcher or a TabView shows, and laid
/// out with a size.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtest_is_shown", ExactSpelling = true)>]
extern int Rtest_is_shown(uint32 widget)

/// Returns: R_TRUE for a checked Checkbox, Switch, RadioButton, toggle Button or menu item.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtest_is_checked", ExactSpelling = true)>]
extern int Rtest_is_checked(uint32 widget)

/// Captures a window, or the rectangle of one widget, and compares
/// it with the PNG file `golden_path` (see the top of this file).
/// target A window or a widget.
/// options NULL for the defaults.
/// result Receives the details; may be NULL.
/// Returns: R_TRUE when the capture matches (or the golden was written
/// because RAVEN_UPDATE_GOLDENS=1).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtest_expect_golden", ExactSpelling = true)>]
extern int Rtest_expect_golden(uint32 target, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string golden_path, nativeint options, nativeint result)

/// Compares two RGBA8 images of the same size as Rtest_expect_golden
/// does, without files.
/// diff_rgba When not NULL, receives width * height * 4 bytes: the
/// expected image faded, with the different pixels in red.
/// Returns: The number of pixels farther apart than `channel_tolerance`;
/// -1 when an image is missing.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtest_compare_pixels", ExactSpelling = true)>]
extern int Rtest_compare_pixels(nativeint actual, nativeint expected, int width, int height, int channel_tolerance, nativeint max_channel_difference, nativeint diff_rgba)

/// The widgets as JSON, what a test, a script or an agent reads of
/// the interface. Each widget gives its "type" (its XML tag), "name" and
/// "path" (for Rtest_find) when it has a name, its accessibility "role",
/// its "text" (Rtest_get_text), "label" and "value" when they differ,
/// "bounds" [x, y, width, height] in logical units of its window,
/// "shown", "enabled", and when they apply "focused", "checked",
/// "selected", "expanded", "number"/"minimum"/"maximum", the rows of a
/// list ("items") and its "children", in the order of the layout.
/// target A window or a widget; R_INVALID_ID for every window of
/// the application: {"raven": version, "backend": tag, "windows": [...]},
/// each with its "title", "size", "scale", "content", "popups".
/// Returns: The JSON text, valid until the next call. "" on error.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtest_dump_tree", ExactSpelling = true)>]
extern nativeint Rtest_dump_tree(uint32 target)

/// Rtest_dump_tree written to a file ("-": the standard output).
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtest_save_tree", ExactSpelling = true)>]
extern int Rtest_save_tree(uint32 target, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string path)

/// Captures a window, or the rectangle of a widget, into a PNG
/// file. The null backend draws nothing: its picture is the clear color.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtest_save_png", ExactSpelling = true)>]
extern int Rtest_save_png(uint32 target, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string path)

/// Runs a script of steps, one per line, as RAVEN_SCRIPT does (see
/// "Driving any application headlessly" in README.md):
///
///     click form/user
///     type "ada"
///     key Enter
///     expect status text "Welcome, ada"
///     snap after-login
///
/// The frames are produced by the function (Rdraw_frame) until the script
/// ends. A widget is named by its name or path, by "text:Sign in" (the
/// first one shown that reads it), or a point of the window by "@x,y".
/// script The text of the script.
/// source_name The name its messages give it ("login.script"); may be NULL.
/// Returns: R_TRUE when every step was done and every check was true;
/// R_FALSE otherwise, with the reason in Rtest_get_script_error.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtest_run_script", ExactSpelling = true)>]
extern int Rtest_run_script([<MarshalAs(UnmanagedType.LPUTF8Str)>] string script, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string source_name)

/// Returns: Why the last Rtest_run_script failed ("login.script:4: expect: ..."), "" when it passed.
[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "Rtest_get_script_error", ExactSpelling = true)>]
extern nativeint Rtest_get_script_error()

/// Runs [body]; an exception is reported instead of unwinding into
/// Raven's C frames. Wrap unit-returning raw callback handlers in it;
/// use protectRet for delegates that return a value (close, drop,
/// widget-event...) so an exception returns a fallback instead of
/// unwinding through C.
let protect (what: string) (body: unit -> unit) = Runtime.protect what body

/// Runs a value-returning raw callback body; on exception reports it
/// and returns [fallback].
let protectRet (fallback: 'T) (what: string) (body: unit -> 'T) : 'T = Runtime.protectRet fallback what body

do Library.install ()
