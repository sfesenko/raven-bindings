// The public typed F# API.
//
// Generated from the C headers by tools/bindgen (Raven 0.3): do not edit.
// The application-facing modules are generated; the hand-written
// implementations live in CoreImpl, WindowImpl and the other *Impl modules.

#nowarn "9" "46" "51"

namespace Raven

open System
open FSharp.NativeInterop

module R = Raven.Raw

module Core =
    type InitDesc = Raven.Types.InitDesc
    type MemoryStats = Raven.Types.MemoryStats

    let defaultInitDesc = CoreImpl.defaultInitDesc
    let drawFrame = CoreImpl.drawFrame
    let init = CoreImpl.init
    let memoryStats = CoreImpl.memoryStats
    let shutdown = CoreImpl.shutdown
    let timerStart = CoreImpl.timerStart
    let timerStop = CoreImpl.timerStop
    let waitFrame = CoreImpl.waitFrame

    let isInitialized () : bool =
        let raw_value = R.Ris_initialized()
        (raw_value <> 0)

    /// Returns: The library version, e.g. "0.1.0".
    let getVersion () : string =
        let raw_value = R.Rget_version()
        Runtime.text raw_value

    /// Walks the whole heap of Raven and verifies its structure.
    /// Returns: R_FALSE when it is corrupted (a buffer overrun wrote over a block
    /// header). Slow: for tests and for hunting a bug. Thread-safe.
    let memoryCheck () : bool =
        let raw_value = R.Rmemory_check()
        (raw_value <> 0)

    /// Returns to the OS the regions of the heap that hold nothing. Thread-safe.
    let memoryTrim () : unit =
        R.Rmemory_trim()

    /// Makes Rdraw_frame and Rwait_frame return R_FALSE. Thread-safe.
    let quit (exit_code: int) : unit =
        R.Rquit(exit_code)

    /// Returns: The code given to Rquit, 0 when the last window was closed.
    let getExitCode () : int =
        let raw_value = R.Rget_exit_code()
        raw_value

    /// Returns: R_FALSE once Rquit was called or every window is closed.
    let isRunning () : bool =
        let raw_value = R.Ris_running()
        (raw_value <> 0)

    /// Processes the pending OS events without producing a frame.
    /// Rdraw_frame does it already: only useful to keep the windows responsive
    /// during a long operation.
    let pollEvents () : unit =
        try
            Runtime.withNativeDispatch (fun () ->
                R.Rpoll_events())
        finally
            if Runtime.isUiThread() then
                Raven.DestroyImpl.flushPendingPrunes()

    /// Sleeps until an OS event, a posted task, a timer or a pending
    /// redraw, and processes the OS events. Rwait_frame does it already.
    /// timeout_seconds Maximum wait. Negative waits without limit.
    let waitEvents (timeout_seconds: float) : unit =
        try
            Runtime.withNativeDispatch (fun () ->
                R.Rwait_events(timeout_seconds))
        finally
            if Runtime.isUiThread() then
                Raven.DestroyImpl.flushPendingPrunes()

    /// Returns: Seconds between the last two frames.
    let getDeltaTime () : float =
        let raw_value = R.Rget_delta_time()
        raw_value

    /// Returns: Seconds elapsed since Rinit, from a monotonic clock. Thread-safe.
    let getTime () : float =
        let raw_value = R.Rget_time()
        raw_value

    /// Returns: R_TRUE between R_APP_DID_PAUSE and R_APP_WILL_RESUME: the application is in the background.
    let isAppPaused () : bool =
        let raw_value = R.Ris_app_paused()
        (raw_value <> 0)

    /// Handles an RAppEvent as if the system had sent it: for tests,
    /// and for a host application (raven_host.h) that knows the lifecycle.
    /// UI thread.
    let injectAppEvent (event: Raven.Types.AppEvent) : unit =
        try
            Runtime.withNativeDispatch (fun () ->
                R.Rinject_app_event(enum<R.AppEvent> (int event)))
        finally
            if Runtime.isUiThread() then
                Raven.DestroyImpl.flushPendingPrunes()

    /// Scale of the whole interface, on top of the one of the monitor
    /// (RInitDesc.ui_scale at start): every window is laid out again. 0.25 .. 4.
    let setUiScale (scale: float32) : unit =
        R.Rset_ui_scale(scale)

    /// R_TRUE: every frame waits for the vertical synchronization of the
    /// screen (no tearing, no wasted frames); R_FALSE: as fast as possible
    /// (RInitDesc.disable_vsync at start). Takes effect at the next frame.
    let setVsync (enabled: bool) : unit =
        R.Rset_vsync((if enabled then 1 else 0))

    let getVsync () : bool =
        let raw_value = R.Rget_vsync()
        (raw_value <> 0)

    let getUiScale () : float32 =
        let raw_value = R.Rget_ui_scale()
        raw_value

    /// R_FALSE makes every change immediate: for users who ask for
    /// reduced motion (Raccessibility_set_reduce_motion), and for tests that
    /// read the state right after an input.
    let setAnimationsEnabled (enabled: bool) : unit =
        R.Rset_animations_enabled((if enabled then 1 else 0))

    let getAnimationsEnabled () : bool =
        let raw_value = R.Rget_animations_enabled()
        (raw_value <> 0)

    /// Multiplies the speed of every animation. 1 is the default, 0.25 a slow motion.
    let setAnimationSpeed (speed: float32) : unit =
        R.Rset_animation_speed(speed)

    let getAnimationSpeed () : float32 =
        let raw_value = R.Rget_animation_speed()
        raw_value

    /// When positive, each frame advances the animations by exactly this
    /// many seconds instead of the time really elapsed: frames rendered one by
    /// one for a video or a screenshot, deterministic tests. 0 follows the clock.
    let setAnimationTimeStep (seconds: float) : unit =
        R.Rset_animation_time_step(seconds)

    /// Wakes Rwait_frame and Rwait_events from any thread.
    let wakeUp () : unit =
        R.Rwake_up()

    let getWorkerThreadCount () : int =
        let raw_value = R.Rget_worker_thread_count()
        raw_value

    let isUiThread () : bool =
        let raw_value = R.Ris_ui_thread()
        (raw_value <> 0)

    /// Opens an address with the program the user has for it: a web
    /// page in the browser, a mailto: in the mail program, a file in its
    /// application. Returns at once. On iOS and Android the system opens it
    /// (a web page, a tel:, a mailto:; not a file: share it with Rshare_show),
    /// and Raven must be initialized and this be called on the UI thread.
    /// Returns: R_FALSE when the OS could not be asked (nothing tells whether
    /// a program then really opened it).
    let openUrl (url: string) : bool =
        let raw_value = R.Ropen_url(url)
        (raw_value <> 0)

    let clipboardSetText (text: string) : unit =
        R.Rclipboard_set_text(text)

    /// Copies one content in two formats: `html` for the programs that
    /// paste formatting (word processors, chat, mail) and `text` for the
    /// others (editors, terminals). Each program takes the format it prefers.
    /// Where the window system has no clipboard formats, or `html` is NULL,
    /// it is Rclipboard_set_text(text).
    let clipboardSetHtml (text: string) (html: string option) : unit =
        R.Rclipboard_set_html(text, Option.toObj html)

    /// Returns: The clipboard text, or "" when empty. Valid until the next call.
    /// On iOS a read that does not follow a paste of the user (the Paste of a
    /// menu, a button, Command-V) shows the system's question "Allow Paste?",
    /// and on Android 12+ the system says that the application pasted: read it
    /// when the user pastes, not to look at it. Android lets only the
    /// application in front read it.
    let clipboardGetText () : string =
        let raw_value = R.Rclipboard_get_text()
        Runtime.text raw_value

    /// Returns: R_TRUE when the clipboard holds text, without reading it (no
    /// question of the system on iOS): to enable a Paste button.
    let clipboardHasText () : bool =
        let raw_value = R.Rclipboard_has_text()
        (raw_value <> 0)

    /// Returns: R_TRUE when the clipboard holds this format (Rclipboard_set_data), or one Raven converts to it.
    let clipboardHasData (mime: string) : bool =
        let raw_value = R.Rclipboard_has_data(mime)
        (raw_value <> 0)

    /// Returns: R_TRUE when the clipboard holds a picture Rclipboard_get_image can read.
    let clipboardHasImage () : bool =
        let raw_value = R.Rclipboard_has_image()
        (raw_value <> 0)

    let errorToString (error: Raven.Types.Error) : string =
        let raw_value = R.Rerror_to_string(enum<R.Error> (int error))
        Runtime.text raw_value

    let severityToString (severity: Raven.Types.Severity) : string =
        let raw_value = R.Rseverity_to_string(enum<R.Severity> (int severity))
        Runtime.text raw_value


module Window =
    type FrameStats = Raven.Types.FrameStats

    let close = WindowImpl.close
    let create = WindowImpl.create
    let createFromXml = WindowImpl.createFromXml
    let createFromXmlFile = WindowImpl.createFromXmlFile
    let destroy = WindowImpl.destroy
    let focus = WindowImpl.focus
    let frameStats = WindowImpl.frameStats
    let getSize = WindowImpl.getSize
    #nowarn "44"
    [<System.Obsolete("Use Window.getSize, which returns Size.")>]
    let getSizeTuple = WindowImpl.getSizeTuple
    #warnon "44"
    let getTitle = WindowImpl.getTitle
    let hide = WindowImpl.hide
    let setContent = WindowImpl.setContent
    let setContinuousRedraw = WindowImpl.setContinuousRedraw
    let setOwner = WindowImpl.setOwner
    let setTitle = WindowImpl.setTitle
    let show = WindowImpl.show
    let size = WindowImpl.size
    let stateGetString = WindowImpl.stateGetString
    let stateSetPath = WindowImpl.stateSetPath
    let stateSetString = WindowImpl.stateSetString

    let isValid (window: Raven.Types.Window) : bool =
        if not ((window.IsCurrent)) then
            false
        else
            let raw_value = R.Rwindow_is_valid(window.Value)
            (raw_value <> 0)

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
    let getCount () : int =
        let raw_value = R.Rwindow_get_count()
        raw_value

    /// Returns: The index-th window, from 0 to Rwindow_get_count() - 1, in the
    /// order they were created; R_INVALID_ID out of range. Destroying a window
    /// moves the ones after it down, and takes the windows it owns with it:
    /// to destroy several, read the handles first, then destroy the ones that
    /// are still valid (Rwindow_is_valid).
    let getAt (index: int) : Raven.Types.Window voption =
        let raw_value = R.Rwindow_get_at(index)
        if raw_value = R.R_INVALID_ID then ValueNone
        else ValueSome (Raven.Types.Window.FromRaw raw_value)

    let getContent (window: Raven.Types.Window) : Raven.Types.Widget voption =
        if not ((window.IsCurrent)) then
            ValueNone
        else
            let raw_value = R.Rwindow_get_content(window.Value)
            if raw_value = R.R_INVALID_ID then ValueNone
            else ValueSome (Raven.Types.Widget.FromRaw raw_value)

    let setSize (window: Raven.Types.Window) (width: int) (height: int) : unit =
        if not ((window.IsCurrent)) then
            ()
        else
            R.Rwindow_set_size(window.Value, width, height)

    /// No widget of the window has the keyboard focus any more: on mobile, the on-screen keyboard goes away.
    let clearFocus (window: Raven.Types.Window) : unit =
        if not ((window.IsCurrent)) then
            ()
        else
            R.Rwindow_clear_focus(window.Value)

    /// R_TRUE while the application has somewhere to go back to (a page
    /// under the one shown). Android 13 and later ask for Back only while the
    /// window wants it (predictive back): at the root page the system handles
    /// Back itself and animates back to the home screen. Default R_FALSE.
    let setBackEnabled (window: Raven.Types.Window) (enabled: bool) : unit =
        if not ((window.IsCurrent)) then
            ()
        else
            R.Rwindow_set_back_enabled(window.Value, (if enabled then 1 else 0))

    /// Returns: R_TRUE while Back would be taken: a popup or dialog is open, or Rwindow_set_back_enabled said so.
    let wantsBack (window: Raven.Types.Window) : bool =
        if not ((window.IsCurrent)) then
            false
        else
            let raw_value = R.Rwindow_wants_back(window.Value)
            (raw_value <> 0)

    let setMinSize (window: Raven.Types.Window) (width: int) (height: int) : unit =
        if not ((window.IsCurrent)) then
            ()
        else
            R.Rwindow_set_min_size(window.Value, width, height)

    let setPosition (window: Raven.Types.Window) (x: int) (y: int) : unit =
        if not ((window.IsCurrent)) then
            ()
        else
            R.Rwindow_set_position(window.Value, x, y)

    let getPosition (window: Raven.Types.Window) : int * int =
        if not ((window.IsCurrent)) then
            (0, 0)
        else
            let mutable out_x = 0
            let mutable out_y = 0
            R.Rwindow_get_position(window.Value, NativePtr.toNativeInt &&out_x, NativePtr.toNativeInt &&out_y)
            out_x, out_y

    /// Size of the drawable area in pixels.
    let getFramebufferSize (window: Raven.Types.Window) : int * int =
        if not ((window.IsCurrent)) then
            (0, 0)
        else
            let mutable out_width = 0
            let mutable out_height = 0
            R.Rwindow_get_framebuffer_size(window.Value, NativePtr.toNativeInt &&out_width, NativePtr.toNativeInt &&out_height)
            out_width, out_height

    /// Returns: Pixels per logical unit (monitor scale x global UI scale).
    let getScale (window: Raven.Types.Window) : float32 =
        if not ((window.IsCurrent)) then
            0.0f
        else
            let raw_value = R.Rwindow_get_scale(window.Value)
            raw_value

    let maximize (window: Raven.Types.Window) : unit =
        if not ((window.IsCurrent)) then
            ()
        else
            R.Rwindow_maximize(window.Value)

    let minimize (window: Raven.Types.Window) : unit =
        if not ((window.IsCurrent)) then
            ()
        else
            R.Rwindow_minimize(window.Value)

    let restore (window: Raven.Types.Window) : unit =
        if not ((window.IsCurrent)) then
            ()
        else
            R.Rwindow_restore(window.Value)

    let isMaximized (window: Raven.Types.Window) : bool =
        if not ((window.IsCurrent)) then
            false
        else
            let raw_value = R.Rwindow_is_maximized(window.Value)
            (raw_value <> 0)

    let isMinimized (window: Raven.Types.Window) : bool =
        if not ((window.IsCurrent)) then
            false
        else
            let raw_value = R.Rwindow_is_minimized(window.Value)
            (raw_value <> 0)

    /// Returns: R_TRUE while the window is the one the user is working in.
    let isActive (window: Raven.Types.Window) : bool =
        if not ((window.IsCurrent)) then
            false
        else
            let raw_value = R.Rwindow_is_active(window.Value)
            (raw_value <> 0)

    /// Custom headers. Call these from a mouse-down handler, while the left
    /// button is held: the window follows the pointer until the button is
    /// released (the widget does not receive the release). A
    /// R_WIDGET_HEADER_BAR and the widgets given to Rwidget_set_window_drag do
    /// it by themselves.
    let beginMove (window: Raven.Types.Window) : unit =
        if not ((window.IsCurrent)) then
            ()
        else
            R.Rwindow_begin_move(window.Value)

    let beginResize (window: Raven.Types.Window) (edge: Raven.Types.WindowEdge) : unit =
        if not ((window.IsCurrent)) then
            ()
        else
            R.Rwindow_begin_resize(window.Value, enum<R.WindowEdge> (int edge))

    let setClearColor (window: Raven.Types.Window) (r: float32) (g: float32) (b: float32) (a: float32) : unit =
        if not ((window.IsCurrent)) then
            ()
        else
            R.Rwindow_set_clear_color(window.Value, r, g, b, a)

    /// Image drawn behind the content, scaled to cover the window:
    /// what the glass of a glass theme looks through. R_INVALID_ID removes it.
    let setBackground (window: Raven.Types.Window) (texture: Raven.Types.Texture option) : unit =
        if not ((window.IsCurrent) && ((match texture with None -> true | Some value -> value.IsCurrent))) then
            ()
        else
            R.Rwindow_set_background(window.Value, (match texture with Some value -> value.Value | None -> R.R_INVALID_ID))

    /// Chooses what shows behind a window created with
    /// R_WINDOW_TRANSPARENT (see RBackdrop). With anything but
    /// R_BACKDROP_NONE the window is not cleared with its color and the
    /// wallpaper of the theme is not drawn: only what the widgets draw hides
    /// the screen. In XML: &lt;Window Backdrop="Blur"&gt;.
    /// Returns: R_TRUE when the window system does it; R_FALSE (the window
    /// then stays as it was) without R_WINDOW_TRANSPARENT, or when it cannot.
    let setBackdrop (window: Raven.Types.Window) (backdrop: Raven.Types.Backdrop) : bool =
        if not ((window.IsCurrent)) then
            false
        else
            let raw_value = R.Rwindow_set_backdrop(window.Value, enum<R.Backdrop> (int backdrop))
            (raw_value <> 0)

    let getBackdrop (window: Raven.Types.Window) : Raven.Types.Backdrop =
        if not ((window.IsCurrent)) then
            enum<Raven.Types.Backdrop> 0
        else
            let raw_value = R.Rwindow_get_backdrop(window.Value)
            enum<Raven.Types.Backdrop> (int raw_value)

    /// Gives the window a theme of its own, by name ("Dark",
    /// "WindowsLight", or a theme of Rtheme_load): everything inside it (its
    /// content, its island, its menus, lists and dialogs, its background) is
    /// drawn with that theme, while the other windows keep the one of the
    /// application (Rtheme_use). A widget given Rwidget_set_theme keeps its own.
    /// In XML: &lt;Window Theme="..."&gt;.
    /// name NULL or "": the theme of the application again.
    /// Returns: R_FALSE, after reporting an error, when no theme has that name.
    let setTheme (window: Raven.Types.Window) (name: string option) : bool =
        if not ((window.IsCurrent)) then
            false
        else
            let raw_value = R.Rwindow_set_theme(window.Value, Option.toObj name)
            (raw_value <> 0)

    /// Returns: Name of the theme the window is drawn with (the one of the application when it has none of its own).
    let getTheme (window: Raven.Types.Window) : string =
        if not ((window.IsCurrent)) then
            ""
        else
            let raw_value = R.Rwindow_get_theme(window.Value)
            Runtime.text raw_value

    /// Returns: R_TRUE when the window has a theme of its own (Rwindow_set_theme).
    let hasOwnTheme (window: Raven.Types.Window) : bool =
        if not ((window.IsCurrent)) then
            false
        else
            let raw_value = R.Rwindow_has_own_theme(window.Value)
            (raw_value <> 0)

    /// Opacity of the whole window, its frame included, from 0 to 1:
    /// a window that fades, a tool that lets what is under it show.
    /// Returns: R_FALSE when the window system cannot do it.
    let setOpacity (window: Raven.Types.Window) (opacity: float32) : bool =
        if not ((window.IsCurrent)) then
            false
        else
            let raw_value = R.Rwindow_set_opacity(window.Value, opacity)
            (raw_value <> 0)

    let getOpacity (window: Raven.Types.Window) : float32 =
        if not ((window.IsCurrent)) then
            0.0f
        else
            let raw_value = R.Rwindow_get_opacity(window.Value)
            raw_value

    /// Keeps the window above the other windows (splash screens, tools).
    /// Returns: R_FALSE when the window system cannot do it.
    let setTopmost (window: Raven.Types.Window) (topmost: bool) : bool =
        if not ((window.IsCurrent)) then
            false
        else
            let raw_value = R.Rwindow_set_topmost(window.Value, (if topmost then 1 else 0))
            (raw_value <> 0)

    /// Returns: The owner of the window (Rwindow_set_owner), or R_INVALID_ID.
    let getOwner (window: Raven.Types.Window) : Raven.Types.Window voption =
        if not ((window.IsCurrent)) then
            ValueNone
        else
            let raw_value = R.Rwindow_get_owner(window.Value)
            if raw_value = R.R_INVALID_ID then ValueNone
            else ValueSome (Raven.Types.Window.FromRaw raw_value)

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
    let setPictureInPicture (window: Raven.Types.Window) (enabled: bool) : bool =
        if not ((window.IsCurrent)) then
            false
        else
            let raw_value = R.Rwindow_set_picture_in_picture(window.Value, (if enabled then 1 else 0))
            (raw_value <> 0)

    let isPictureInPicture (window: Raven.Types.Window) : bool =
        if not ((window.IsCurrent)) then
            false
        else
            let raw_value = R.Rwindow_is_picture_in_picture(window.Value)
            (raw_value <> 0)

    /// Size (logical units) and corner of the window in picture in
    /// picture, for the next time it goes in (now, when it is in). 0, 0 (the
    /// default): 320 wide, with the proportions the content has when it goes
    /// in. The proportions of width / height are kept while the user resizes.
    let setPictureInPictureLayout (window: Raven.Types.Window) (width: int) (height: int) (corner: Raven.Types.PictureInPictureCorner) : unit =
        if not ((window.IsCurrent)) then
            ()
        else
            R.Rwindow_set_picture_in_picture_layout(window.Value, width, height, enum<R.PictureInPictureCorner> (int corner))

    /// Centers the window on the work area of its monitor (no task bar).
    let center (window: Raven.Types.Window) : unit =
        if not ((window.IsCurrent)) then
            ()
        else
            R.Rwindow_center(window.Value)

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
    let setInspector (window: Raven.Types.Window) (shown: bool) : unit =
        if not ((window.IsCurrent)) then
            ()
        else
            R.Rwindow_set_inspector(window.Value, (if shown then 1 else 0))

    let isInspectorShown (window: Raven.Types.Window) : bool =
        if not ((window.IsCurrent)) then
            false
        else
            let raw_value = R.Rwindow_is_inspector_shown(window.Value)
            (raw_value <> 0)

    /// Returns: The window of the inspector of a window (to place it), or R_INVALID_ID when it is hidden.
    let getInspector (window: Raven.Types.Window) : Raven.Types.Window voption =
        if not ((window.IsCurrent)) then
            ValueNone
        else
            let raw_value = R.Rwindow_get_inspector(window.Value)
            if raw_value = R.R_INVALID_ID then ValueNone
            else ValueSome (Raven.Types.Window.FromRaw raw_value)

    /// Returns: R_TRUE for a window created with R_WINDOW_SPLASH_SCREEN (IsSplashScreen in XML).
    let isSplashScreen (window: Raven.Types.Window) : bool =
        if not ((window.IsCurrent)) then
            false
        else
            let raw_value = R.Rwindow_is_splash_screen(window.Value)
            (raw_value <> 0)

    /// Asks for a new frame even if no widget changed. Thread-safe.
    let requestRedraw (window: Raven.Types.Window) : unit =
        if not ((window.IsCurrent)) then
            ()
        else
            R.Rwindow_request_redraw(window.Value)

    /// During R_DROP_ENTER / R_DROP_MOVE only: choose Raven's highlight
    /// in target-local logical units (window-local for a window callback).
    /// Clipped to the target; zero width or height hides it without refusing
    /// the drop. Each callback starts with the default highlight again.
    /// Dimensions must be finite and nonnegative; coordinates must be finite.
    let dropSetHighlightRect (x: float32) (y: float32) (width: float32) (height: float32) : unit =
        R.Rdrop_set_highlight_rect(x, y, width, height)

    /// Widget that has the keyboard focus in the window, or R_INVALID_ID.
    let getFocusedWidget (window: Raven.Types.Window) : Raven.Types.Widget voption =
        if not ((window.IsCurrent)) then
            ValueNone
        else
            let raw_value = R.Rwindow_get_focused_widget(window.Value)
            if raw_value = R.R_INVALID_ID then ValueNone
            else ValueSome (Raven.Types.Widget.FromRaw raw_value)

    /// Deepest widget under the cursor, or R_INVALID_ID.
    let getHoveredWidget (window: Raven.Types.Window) : Raven.Types.Widget voption =
        if not ((window.IsCurrent)) then
            ValueNone
        else
            let raw_value = R.Rwindow_get_hovered_widget(window.Value)
            if raw_value = R.R_INVALID_ID then ValueNone
            else ValueSome (Raven.Types.Widget.FromRaw raw_value)

    let getMousePosition (window: Raven.Types.Window) : float32 * float32 =
        if not ((window.IsCurrent)) then
            (0.0f, 0.0f)
        else
            let mutable out_x = 0.0f
            let mutable out_y = 0.0f
            R.Rwindow_get_mouse_position(window.Value, NativePtr.toNativeInt &&out_x, NativePtr.toNativeInt &&out_y)
            out_x, out_y

    /// Inject input as if it came from the OS. Positions are in logical units.
    /// Useful for automated tests, replays and when Raven is driven by a host
    /// application.
    let injectMouseMove (window: Raven.Types.Window) (x: float32) (y: float32) : unit =
        if not ((window.IsCurrent)) then
            ()
        else
            try
                Runtime.withNativeDispatch (fun () ->
                    R.Rwindow_inject_mouse_move(window.Value, x, y))
            finally
                if Runtime.isUiThread() then
                    Raven.DestroyImpl.flushPendingPrunes()

    let injectMouseButton (window: Raven.Types.Window) (button: Raven.Types.MouseButton) (pressed: bool) : unit =
        if not ((window.IsCurrent)) then
            ()
        else
            try
                Runtime.withNativeDispatch (fun () ->
                    R.Rwindow_inject_mouse_button(window.Value, enum<R.MouseButton> (int button), (if pressed then 1 else 0)))
            finally
                if Runtime.isUiThread() then
                    Raven.DestroyImpl.flushPendingPrunes()

    let injectMouseWheel (window: Raven.Types.Window) (wheel_x: float32) (wheel_y: float32) : unit =
        if not ((window.IsCurrent)) then
            ()
        else
            try
                Runtime.withNativeDispatch (fun () ->
                    R.Rwindow_inject_mouse_wheel(window.Value, wheel_x, wheel_y))
            finally
                if Runtime.isUiThread() then
                    Raven.DestroyImpl.flushPendingPrunes()

    let injectKey (window: Raven.Types.Window) (key: Raven.Types.Key) (pressed: bool) (modifiers: Raven.Types.Modifier) : unit =
        if not ((window.IsCurrent)) then
            ()
        else
            try
                Runtime.withNativeDispatch (fun () ->
                    R.Rwindow_inject_key(window.Value, enum<R.Key> (int key), (if pressed then 1 else 0), uint32 (int modifiers)))
            finally
                if Runtime.isUiThread() then
                    Raven.DestroyImpl.flushPendingPrunes()

    let injectText (window: Raven.Types.Window) (text: string) : unit =
        if not ((window.IsCurrent)) then
            ()
        else
            try
                Runtime.withNativeDispatch (fun () ->
                    R.Rwindow_inject_text(window.Value, text))
            finally
                if Runtime.isUiThread() then
                    Raven.DestroyImpl.flushPendingPrunes()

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
    let injectComposition (window: Raven.Types.Window) (text: string option) (selection_start: int) (selection_end: int) : unit =
        if not ((window.IsCurrent)) then
            ()
        else
            try
                Runtime.withNativeDispatch (fun () ->
                    R.Rwindow_inject_composition(window.Value, Option.toObj text, selection_start, selection_end))
            finally
                if Runtime.isUiThread() then
                    Raven.DestroyImpl.flushPendingPrunes()

    /// A drag from another application moves over the window
    /// (`inside` R_TRUE) or leaves it.
    /// Returns: R_TRUE when a drop at this position would be accepted.
    let injectDrag (window: Raven.Types.Window) (x: float32) (y: float32) (inside: bool) : bool =
        if not ((window.IsCurrent)) then
            false
        else
            try
                Runtime.withNativeDispatch (fun () ->
                    let raw_value = R.Rwindow_inject_drag(window.Value, x, y, (if inside then 1 else 0))
                    (raw_value <> 0))
            finally
                if Runtime.isUiThread() then
                    Raven.DestroyImpl.flushPendingPrunes()

    /// The end of the drag out of the window that the window system
    /// holds (Rdrag_begin_external), as it reports it: `operation` is what the
    /// target did (an RDragOperation). Returns R_FALSE when no such drag is in
    /// progress.
    let injectDragEnd (window: Raven.Types.Window) (operation: Raven.Types.DragOperation) : bool =
        if not ((window.IsCurrent)) then
            false
        else
            try
                Runtime.withNativeDispatch (fun () ->
                    let raw_value = R.Rwindow_inject_drag_end(window.Value, enum<R.DragOperation> (int operation))
                    (raw_value <> 0))
            finally
                if Runtime.isUiThread() then
                    Raven.DestroyImpl.flushPendingPrunes()

    /// Back, as the system sends it (Rwindow_set_back_callback). Returns R_TRUE when something took it.
    let injectBack (window: Raven.Types.Window) : bool =
        if not ((window.IsCurrent)) then
            false
        else
            try
                Runtime.withNativeDispatch (fun () ->
                    let raw_value = R.Rwindow_inject_back(window.Value)
                    (raw_value <> 0))
            finally
                if Runtime.isUiThread() then
                    Raven.DestroyImpl.flushPendingPrunes()

    /// R_TRUE while the key is held down in the window (cleared when the window loses the keyboard).
    let isKeyDown (window: Raven.Types.Window) (key: Raven.Types.Key) : bool =
        if not ((window.IsCurrent)) then
            false
        else
            let raw_value = R.Rwindow_is_key_down(window.Value, enum<R.Key> (int key))
            (raw_value <> 0)

    /// R_TRUE while the mouse button is held down over (or captured by) the window.
    let isMouseButtonDown (window: Raven.Types.Window) (button: Raven.Types.MouseButton) : bool =
        if not ((window.IsCurrent)) then
            false
        else
            let raw_value = R.Rwindow_is_mouse_button_down(window.Value, enum<R.MouseButton> (int button))
            (raw_value <> 0)

    /// Modifiers (RModifier) of the last input event.
    let getModifiers (window: Raven.Types.Window) : Raven.Types.Modifier =
        if not ((window.IsCurrent)) then
            enum<Raven.Types.Modifier> 0
        else
            let raw_value = R.Rwindow_get_modifiers(window.Value)
            enum<Raven.Types.Modifier> (int raw_value)

    /// R_TRUE while the pointer is over the client area.
    let isMouseInside (window: Raven.Types.Window) : bool =
        if not ((window.IsCurrent)) then
            false
        else
            let raw_value = R.Rwindow_is_mouse_inside(window.Value)
            (raw_value <> 0)

    /// R_TRUE when the keyboard focus is in a text input, spin box or text editor.
    let wantsTextInput (window: Raven.Types.Window) : bool =
        if not ((window.IsCurrent)) then
            false
        else
            let raw_value = R.Rwindow_wants_text_input(window.Value)
            (raw_value <> 0)

    /// Its text (UTF-8), valid until it changes; NULL when there is none.
    let getTextInputText (window: Raven.Types.Window) : string option =
        if not ((window.IsCurrent)) then
            None
        else
            let raw_value = R.Rwindow_get_text_input_text(window.Value)
            Runtime.textOption raw_value

    /// Its selection: start == end is the caret. R_FALSE when there is none.
    let getTextInputSelection (window: Raven.Types.Window) : bool * int * int =
        if not ((window.IsCurrent)) then
            (false, 0, 0)
        else
            let mutable out_start = 0
            let mutable out_end = 0
            let raw_value = R.Rwindow_get_text_input_selection(window.Value, NativePtr.toNativeInt &&out_start, NativePtr.toNativeInt &&out_end)
            (raw_value <> 0), out_start, out_end

    /// Selects bytes [start, end) of it (end before start puts the caret at end).
    let setTextInputSelection (window: Raven.Types.Window) (start: int) (end_: int) : bool =
        if not ((window.IsCurrent)) then
            false
        else
            let raw_value = R.Rwindow_set_text_input_selection(window.Value, start, end_)
            (raw_value <> 0)

    /// Replaces bytes [start, end) of it with `text` and puts the caret
    /// after it, as typing would (the changed callback runs; MaxLength
    /// applies). R_FALSE when there is none or it is read-only.
    let replaceTextInput (window: Raven.Types.Window) (start: int) (end_: int) (text: string) : bool =
        if not ((window.IsCurrent)) then
            false
        else
            let raw_value = R.Rwindow_replace_text_input(window.Value, start, end_, text)
            (raw_value <> 0)

    /// The composition of the input method in progress (UTF-8, valid
    /// until it changes) and its selection in bytes; NULL when there is none.
    /// Any output pointer may be NULL.
    let getTextComposition (window: Raven.Types.Window) : string option * int * int =
        if not ((window.IsCurrent)) then
            (None, 0, 0)
        else
            let mutable out_selection_start = 0
            let mutable out_selection_end = 0
            let raw_value = R.Rwindow_get_text_composition(window.Value, NativePtr.toNativeInt &&out_selection_start, NativePtr.toNativeInt &&out_selection_end)
            Runtime.textOption raw_value, out_selection_start, out_selection_end

    /// R_TRUE while a menu, list or dialog is open over the window.
    let hasPopup (window: Raven.Types.Window) : bool =
        if not ((window.IsCurrent)) then
            false
        else
            let raw_value = R.Rwindow_has_popup(window.Value)
            (raw_value <> 0)

    /// Last painted caret in window pixels (x, y, width, height), including scrolling and scale.
    /// Call after Rdraw_frame. Independent of the blink phase. Returns R_FALSE and zeros the
    /// outputs when there is no visible editable caret, the window is inactive, or focus changed
    /// since painting. Any output pointer may be NULL. While an input method
    /// composes, it is the caret inside the composition: where its candidate
    /// window goes.
    let getTextInputRect (window: Raven.Types.Window) : bool * int * int * int * int =
        if not ((window.IsCurrent)) then
            (false, 0, 0, 0, 0)
        else
            let mutable out_x = 0
            let mutable out_y = 0
            let mutable out_width = 0
            let mutable out_height = 0
            let raw_value = R.Rwindow_get_text_input_rect(window.Value, NativePtr.toNativeInt &&out_x, NativePtr.toNativeInt &&out_y, NativePtr.toNativeInt &&out_width, NativePtr.toNativeInt &&out_height)
            (raw_value <> 0), out_x, out_y, out_width, out_height

    /// Returns: Number of open in-window popups (menus, combo lists, pickers), bottom to top.
    let getPopupCount (window: Raven.Types.Window) : int =
        if not ((window.IsCurrent)) then
            0
        else
            let raw_value = R.Rwindow_get_popup_count(window.Value)
            raw_value

    /// Returns: Root widget of popup `index`, whose rect is in window coordinates; R_INVALID_ID out of range.
    let getPopup (window: Raven.Types.Window) (index: int) : Raven.Types.Widget voption =
        if not ((window.IsCurrent)) then
            ValueNone
        else
            let raw_value = R.Rwindow_get_popup(window.Value, index)
            if raw_value = R.R_INVALID_ID then ValueNone
            else ValueSome (Raven.Types.Widget.FromRaw raw_value)

    /// R_FALSE: Tab no longer moves the keyboard focus (the application uses it as a shortcut). Default R_TRUE.
    let setTabNavigation (window: Raven.Types.Window) (enabled: bool) : unit =
        if not ((window.IsCurrent)) then
            ()
        else
            R.Rwindow_set_tab_navigation(window.Value, (if enabled then 1 else 0))

    /// Starts dragging `data` from `source` (call it while a mouse button
    /// is held, typically from a mouse-move event once the pointer has moved
    /// a few units). Until the button is released, the widgets with a drop
    /// callback (Rwidget_set_drop_callback) under the pointer receive
    /// R_DROP_ENTER / MOVE / LEAVE and, on release, R_DROP_DROPPED, with
    /// `drag_type` set and `text` = `data`. Returning R_FALSE from the callback
    /// refuses the drop there. Escape cancels. `label` follows the pointer.
    /// Returns: R_FALSE when the widget is not in a window.
    let dragBegin (source: Raven.Types.Widget) (type_: string) (data: string) (label: string) : bool =
        if not ((source.IsCurrent)) then
            false
        else
            let raw_value = R.Rdrag_begin(source.Value, type_, data, label)
            (raw_value <> 0)

    /// R_TRUE while a drag started by Rdrag_begin is in progress in the window.
    let dragIsActive (window: Raven.Types.Window) : bool =
        if not ((window.IsCurrent)) then
            false
        else
            let raw_value = R.Rdrag_is_active(window.Value)
            (raw_value <> 0)

    /// Type of the drag in progress, or NULL.
    let dragGetType (window: Raven.Types.Window) : string option =
        if not ((window.IsCurrent)) then
            None
        else
            let raw_value = R.Rdrag_get_type(window.Value)
            Runtime.textOption raw_value

    /// Data of the drag in progress, or NULL.
    let dragGetData (window: Raven.Types.Window) : string option =
        if not ((window.IsCurrent)) then
            None
        else
            let raw_value = R.Rdrag_get_data(window.Value)
            Runtime.textOption raw_value

    /// Ends the drag in progress without dropping (the target receives R_DROP_LEAVE).
    let dragCancel (window: Raven.Types.Window) : unit =
        if not ((window.IsCurrent)) then
            ()
        else
            R.Rdrag_cancel(window.Value)

    /// R_TRUE when the window system lets Raven drag data out of its windows (Rdrag_begin_external).
    let dragExternalSupported () : bool =
        let raw_value = R.Rdrag_external_supported()
        (raw_value <> 0)

    /// R_TRUE from Rdrag_begin_external until its callback was called.
    let dragExternalIsActive () : bool =
        let raw_value = R.Rdrag_external_is_active()
        (raw_value <> 0)

    let registerShortcut (window: Raven.Types.Window) (key: Raven.Types.Key) (modifiers: Raven.Types.Modifier) (action: string) : unit =
        if not ((window.IsCurrent)) then
            ()
        else
            R.Rwindow_register_shortcut(window.Value, enum<R.Key> (int key), uint32 (int modifiers), action)

    let unregisterShortcut (window: Raven.Types.Window) (key: Raven.Types.Key) (modifiers: Raven.Types.Modifier) : unit =
        if not ((window.IsCurrent)) then
            ()
        else
            R.Rwindow_unregister_shortcut(window.Value, enum<R.Key> (int key), uint32 (int modifiers))

    /// The name of the application, as a reverse domain name
    /// ("com.example.notes"): the folder of its remembered state. May be
    /// called before Rinit. Without it, RInitDesc::app_name is used, else
    /// "raven". Characters other than letters, digits, '.', '-' and '_'
    /// become '_'.
    let appSetId (id: string) : unit =
        R.Rapp_set_id(id)

    /// Returns: The id given to Rapp_set_id, else RInitDesc::app_name, else "raven".
    let appGetId () : string =
        let raw_value = R.Rapp_get_id()
        Runtime.text raw_value

    /// Remembers the window under `key` (several windows take
    /// different keys): what was saved under that key is put back now, the
    /// size and place at once and the state of the widgets at the next
    /// layout, then the window is saved as it changes. NULL stops remembering
    /// it (what was saved stays). To see no jump from the default size,
    /// create the window with R_WINDOW_HIDDEN, call this, then Rwindow_show
    /// (XML does that for Remember="key").
    let setRemember (window: Raven.Types.Window) (key: string option) : unit =
        if not ((window.IsCurrent)) then
            ()
        else
            R.Rwindow_set_remember(window.Value, Option.toObj key)

    /// Returns: The key given to Rwindow_set_remember, or NULL.
    let getRemember (window: Raven.Types.Window) : string option =
        if not ((window.IsCurrent)) then
            None
        else
            let raw_value = R.Rwindow_get_remember(window.Value)
            Runtime.textOption raw_value

    /// Saves the window and its widgets now and writes the file.
    /// Returns: R_FALSE when the window is not remembered or the file cannot be written.
    let saveState (window: Raven.Types.Window) : bool =
        if not ((window.IsCurrent)) then
            false
        else
            let raw_value = R.Rwindow_save_state(window.Value)
            (raw_value <> 0)

    /// Puts back what was saved for the window now (its widgets
    /// included): after the application has built content that was not there
    /// at Rwindow_set_remember. Returns: R_FALSE when nothing was saved for it.
    let restoreState (window: Raven.Types.Window) : bool =
        if not ((window.IsCurrent)) then
            false
        else
            let raw_value = R.Rwindow_restore_state(window.Value)
            (raw_value <> 0)

    /// Whether a widget, and what it contains, is remembered with its window. Default: R_REMEMBER_DEFAULT.
    let widgetSetRemember (widget: Raven.Types.Widget) (mode: Raven.Types.Remember) : unit =
        if not ((widget.IsCurrent)) then
            ()
        else
            R.Rwidget_set_remember(widget.Value, enum<R.Remember> (int mode))

    let widgetGetRemember (widget: Raven.Types.Widget) : Raven.Types.Remember =
        if not ((widget.IsCurrent)) then
            enum<Raven.Types.Remember> 0
        else
            let raw_value = R.Rwidget_get_remember(widget.Value)
            enum<Raven.Types.Remember> (int raw_value)

    /// Forgets everything remembered (windows, widgets and values); the
    /// file is emptied at the next save. A window still remembered is saved
    /// again when it changes or closes: Rwindow_set_remember(window, NULL)
    /// first for a next launch that starts from the defaults.
    let stateClear () : unit =
        R.Rstate_clear()

    /// Writes what changed now. Returns: R_FALSE when the file cannot be written.
    let stateSave () : bool =
        let raw_value = R.Rstate_save()
        (raw_value <> 0)

    /// Returns: The file of the remembered state (it may not exist yet).
    let stateGetPath () : string =
        let raw_value = R.Rstate_get_path()
        Runtime.text raw_value

    /// Seconds a change has to settle before it is written. Default: 1.
    let stateSetSaveDelay (seconds: float) : unit =
        R.Rstate_set_save_delay(seconds)

    /// Captures what the window shows as RGBA8 pixels. The binding copies the native buffer and frees it; the returned Pixels owns only managed memory.
    let capture (window: Raven.Types.Window) : Raven.Types.Pixels voption =
        if not window.IsCurrent then ValueNone
        else
            let mutable out_width = 0
            let mutable out_height = 0
            let raw_value = R.Rwindow_capture(window.Value, NativePtr.toNativeInt &&out_width, NativePtr.toNativeInt &&out_height)
            Buffers.pixels raw_value out_width out_height


module Touch =
    /// What a finger does on the widget and what it contains (default R_TOUCH_MODE_AUTO: as its parent says).
    let widgetSetTouchMode (widget: Raven.Types.Widget) (mode: Raven.Types.TouchMode) : unit =
        if not ((widget.IsCurrent)) then
            ()
        else
            R.Rwidget_set_touch_mode(widget.Value, enum<R.TouchMode> (int mode))

    let widgetGetTouchMode (widget: Raven.Types.Widget) : Raven.Types.TouchMode =
        if not ((widget.IsCurrent)) then
            enum<Raven.Types.TouchMode> 0
        else
            let raw_value = R.Rwidget_get_touch_mode(widget.Value)
            enum<Raven.Types.TouchMode> (int raw_value)

    /// R_FALSE: two fingers (on the screen or a trackpad) neither zoom nor pan the widget (default R_TRUE).
    let widgetSetTouchGestures (widget: Raven.Types.Widget) (enabled: bool) : unit =
        if not ((widget.IsCurrent)) then
            ()
        else
            R.Rwidget_set_touch_gestures(widget.Value, (if enabled then 1 else 0))

    let widgetGetTouchGestures (widget: Raven.Types.Widget) : bool =
        if not ((widget.IsCurrent)) then
            false
        else
            let raw_value = R.Rwidget_get_touch_gestures(widget.Value)
            (raw_value <> 0)

    /// R_FALSE: the pen is not a mouse on the widget and what it contains; only its pen callback sees it (default R_TRUE).
    let widgetSetPenMouse (widget: Raven.Types.Widget) (enabled: bool) : unit =
        if not ((widget.IsCurrent)) then
            ()
        else
            R.Rwidget_set_pen_mouse(widget.Value, (if enabled then 1 else 0))

    let widgetGetPenMouse (widget: Raven.Types.Widget) : bool =
        if not ((widget.IsCurrent)) then
            false
        else
            let raw_value = R.Rwidget_get_pen_mouse(widget.Value)
            (raw_value <> 0)

    /// Fingers on the window now.
    let windowGetTouchCount (window: Raven.Types.Window) : int =
        if not ((window.IsCurrent)) then
            0
        else
            let raw_value = R.Rwindow_get_touch_count(window.Value)
            raw_value

    /// R_TRUE while a pen is near the screen over the window.
    let windowIsPenInRange (window: Raven.Types.Window) : bool =
        if not ((window.IsCurrent)) then
            false
        else
            let raw_value = R.Rwindow_is_pen_in_range(window.Value)
            (raw_value <> 0)

    /// R_TRUE when the pointer last used in the window was a finger (the interface may then be made larger).
    let windowIsTouchActive (window: Raven.Types.Window) : bool =
        if not ((window.IsCurrent)) then
            false
        else
            let raw_value = R.Rwindow_is_touch_active(window.Value)
            (raw_value <> 0)

    /// A finger: R_TOUCH_DOWN, then R_TOUCH_MOVE..., then R_TOUCH_UP, with the same `id`.
    let windowInjectTouch (window: Raven.Types.Window) (id: int) (phase: Raven.Types.TouchPhase) (x: float32) (y: float32) : unit =
        if not ((window.IsCurrent)) then
            ()
        else
            try
                Runtime.withNativeDispatch (fun () ->
                    R.Rwindow_inject_touch(window.Value, id, enum<R.TouchPhase> (int phase), x, y))
            finally
                if Runtime.isUiThread() then
                    Raven.DestroyImpl.flushPendingPrunes()

    /// A pen: `pressure` 0..1 as the pen would give it, `buttons` a bitmask of RPenButton.
    let windowInjectPen (window: Raven.Types.Window) (phase: Raven.Types.PenPhase) (x: float32) (y: float32) (pressure: float32) (tilt_x: float32) (tilt_y: float32) (buttons: Raven.Types.PenButton) (eraser: bool) : unit =
        if not ((window.IsCurrent)) then
            ()
        else
            try
                Runtime.withNativeDispatch (fun () ->
                    R.Rwindow_inject_pen(window.Value, enum<R.PenPhase> (int phase), x, y, pressure, tilt_x, tilt_y, uint32 (int buttons), (if eraser then 1 else 0)))
            finally
                if Runtime.isUiThread() then
                    Raven.DestroyImpl.flushPendingPrunes()

    /// A gesture of a trackpad, as the system recognizes it: R_GESTURE_BEGIN,
    /// R_GESTURE_UPDATE..., then R_GESTURE_END. (x, y) is the pointer, `scale_delta`
    /// and `rotation_delta` (degrees, clockwise) what changed since the previous
    /// event, `pan_x`, `pan_y` how far the fingers moved since then.
    let windowInjectTrackpadGesture (window: Raven.Types.Window) (kind: Raven.Types.GestureKind) (phase: Raven.Types.GesturePhase) (x: float32) (y: float32) (scale_delta: float32) (rotation_delta: float32) (pan_x: float32) (pan_y: float32) (fingers: int) : unit =
        if not ((window.IsCurrent)) then
            ()
        else
            try
                Runtime.withNativeDispatch (fun () ->
                    R.Rwindow_inject_trackpad_gesture(window.Value, enum<R.GestureKind> (int kind), enum<R.GesturePhase> (int phase), x, y, scale_delta, rotation_delta, pan_x, pan_y, fingers))
            finally
                if Runtime.isUiThread() then
                    Raven.DestroyImpl.flushPendingPrunes()

    /// Two fingers scrolling on a trackpad: (dx, dy) is how far they moved
    /// (logical units), the content following them. Sent as a precise wheel
    /// (REvent::wheel_precise) at the pointer.
    let windowInjectTrackpadScroll (window: Raven.Types.Window) (dx: float32) (dy: float32) : unit =
        if not ((window.IsCurrent)) then
            ()
        else
            try
                Runtime.withNativeDispatch (fun () ->
                    R.Rwindow_inject_trackpad_scroll(window.Value, dx, dy))
            finally
                if Runtime.isUiThread() then
                    Raven.DestroyImpl.flushPendingPrunes()

    /// The fingers that scrolled left the trackpad, on a system that
    /// leaves the inertia to the application (Wayland): flicked content keeps
    /// going (Touch.Inertia).
    let windowInjectTrackpadScrollEnd (window: Raven.Types.Window) : unit =
        if not ((window.IsCurrent)) then
            ()
        else
            try
                Runtime.withNativeDispatch (fun () ->
                    R.Rwindow_inject_trackpad_scroll_end(window.Value))
            finally
                if Runtime.isUiThread() then
                    Raven.DestroyImpl.flushPendingPrunes()

    /// Advances the inertia of flicked content by `seconds` at once,
    /// and fires a long press that is due, without waiting (tests).
    let windowAdvanceTouch (window: Raven.Types.Window) (seconds: float) : unit =
        if not ((window.IsCurrent)) then
            ()
        else
            R.Rwindow_advance_touch(window.Value, seconds)


module Style =
    let setDark = StyleImpl.setDark
    let setMetric = StyleImpl.setMetric

    /// Changes the look of the application. The theme file in use, if
    /// it names no look of its own, is laid again over the new one; colors
    /// and metrics changed with Rtheme_set_... are lost; what was given to
    /// widgets (Rwidget_set_color...) is kept.
    ///
    ///   Rlook_set(R_LOOK_NATIVE_LIGHT);   the look of the platform, light
    ///
    /// Theme files that name no look (no Look attribute) follow it too, so a
    /// part of a window given one (Theme="paper.xml") changes with it.
    let lookSet (look: Raven.Types.Look) : unit =
        R.Rlook_set(enum<R.Look> (int look))

    /// The look given to Rlook_set (R_LOOK_RAVEN_DARK at start).
    let lookGet () : Raven.Types.Look =
        let raw_value = R.Rlook_get()
        enum<Raven.Types.Look> (int raw_value)

    /// @deprecated Rlook_set: a built-in theme is a look of Raven.
    let themeApply (theme: Raven.Types.Theme) : unit =
        R.Rtheme_apply(enum<R.Theme> (int theme))

    let themeSetColor (role: Raven.Types.ColorRole) (r: float32) (g: float32) (b: float32) (a: float32) : unit =
        R.Rtheme_set_color(enum<R.ColorRole> (int role), r, g, b, a)

    let themeGetColor (role: Raven.Types.ColorRole) : float32 * float32 * float32 * float32 =
        let mutable out_r = 0.0f
        let mutable out_g = 0.0f
        let mutable out_b = 0.0f
        let mutable out_a = 0.0f
        R.Rtheme_get_color(enum<R.ColorRole> (int role), NativePtr.toNativeInt &&out_r, NativePtr.toNativeInt &&out_g, NativePtr.toNativeInt &&out_b, NativePtr.toNativeInt &&out_a)
        out_r, out_g, out_b, out_a

    /// Changes a size of the theme in use. It lasts until the look or
    /// the theme is chosen again (Rlook_set, Rtheme_use), but not through a
    /// switch between light and dark made by Rtheme_follow_system.
    let themeSetMetric (metric: Raven.Types.Metric) (value: float32) : unit =
        R.Rtheme_set_metric(enum<R.Metric> (int metric), value)

    let themeGetMetric (metric: Raven.Types.Metric) : float32 =
        let raw_value = R.Rtheme_get_metric(enum<R.Metric> (int metric))
        raw_value

    /// Material of every widget that was not given one with
    /// Rwidget_set_material. Rtheme_apply sets it: solid for the flat
    /// themes, frosted glass for the glass themes.
    let themeSetMaterial (material: Raven.Types.Material) : unit =
        R.Rtheme_set_material(enum<R.Material> (int material))

    let themeGetMaterial () : Raven.Types.Material =
        let raw_value = R.Rtheme_get_material()
        enum<Raven.Types.Material> (int raw_value)

    /// Font used by widgets that have no font of their own.
    let themeSetFont (font: Raven.Types.Font) : unit =
        if not ((font.IsCurrent)) then
            ()
        else
            R.Rtheme_set_font(font.Value)

    let themeGetFont () : Raven.Types.Font =
        let raw_value = R.Rtheme_get_font()
        Raven.Types.Font.FromRaw raw_value

    /// Sets the accent color and everything that follows from it: its
    /// hovered and pressed shades, the focus outline, the selection, the links.
    let themeSetAccent (r: float32) (g: float32) (b: float32) : unit =
        R.Rtheme_set_accent(r, g, b)

    /// Tells whether the theme is a dark one. It decides the tint of
    /// the glass, the colors of the code and which wallpaper the glass themes
    /// use. Rtheme_apply and the theme files set it.
    let themeSetDark (dark: bool) : unit =
        R.Rtheme_set_dark((if dark then 1 else 0))

    /// R_TRUE when the system is in dark mode, R_FALSE in light mode, -1 when the platform does not tell (desktop today).
    let themeGetSystemDark () : int =
        let raw_value = R.Rtheme_get_system_dark()
        raw_value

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
    let themeFollowSystem (enabled: bool) : unit =
        R.Rtheme_follow_system((if enabled then 1 else 0))

    let themeIsDark () : bool =
        let raw_value = R.Rtheme_is_dark()
        (raw_value <> 0)

    /// Image drawn behind the content of the windows that have no
    /// background of their own, or R_INVALID_ID for none (the window color).
    let themeSetWallpaper (texture: Raven.Types.Texture option) : unit =
        if not (((match texture with None -> true | Some value -> value.IsCurrent))) then
            ()
        else
            R.Rtheme_set_wallpaper((match texture with Some value -> value.Value | None -> R.R_INVALID_ID))

    let themeGetWallpaper () : Raven.Types.Texture voption =
        let raw_value = R.Rtheme_get_wallpaper()
        if raw_value = R.R_INVALID_ID then ValueNone
        else ValueSome (Raven.Types.Texture.FromRaw raw_value)

    /// Gives a color to the widgets of a type and / or of a class,
    /// instead of the color of the theme.
    /// widget      Tag of a type of widget ("Button"), or NULL for every type.
    /// style_class A class (Rwidget_set_class, Class="..."), or NULL
    ///                    for the widgets of the type whatever their classes.
    ///
    /// When several styles give the same value to a widget, the one with a
    /// type and a class wins over the one with a class, which wins over the
    /// one with a type; between equals, the last one set wins.
    let themeSetStyleColor (widget: string option) (style_class: string option) (role: Raven.Types.ColorRole) (r: float32) (g: float32) (b: float32) (a: float32) : unit =
        R.Rtheme_set_style_color(Option.toObj widget, Option.toObj style_class, enum<R.ColorRole> (int role), r, g, b, a)

    let themeSetStyleMetric (widget: string) (style_class: string) (metric: Raven.Types.Metric) (value: float32) : unit =
        R.Rtheme_set_style_metric(widget, style_class, enum<R.Metric> (int metric), value)

    /// R_MATERIAL_DEFAULT removes the material of the style.
    let themeSetStyleMaterial (widget: string) (style_class: string) (material: Raven.Types.Material) : unit =
        R.Rtheme_set_style_material(widget, style_class, enum<R.Material> (int material))

    /// Removes every style of the theme. Rtheme_apply and Rtheme_use do it too.
    let themeClearStyles () : unit =
        R.Rtheme_clear_styles()

    /// Reads a theme file and keeps the theme under its name (the Name
    /// attribute, else the name of the file). It does not change the theme in
    /// use unless a theme of that name is the one in use.
    ///
    /// The file is watched like the interface files (Rxml_set_live_reload):
    /// saving it updates every widget that uses the theme.
    /// Returns: The name of the theme, valid until Rshutdown, or NULL after
    /// reporting an error.
    let themeLoad (path: string) : string option =
        let raw_value = R.Rtheme_load(path)
        Runtime.textOption raw_value

    /// Same, from a text. `size` may be 0 for a null-terminated text.
    let themeLoadFromMemory (xml: string) : string option =
        let data_bytes = System.Text.Encoding.UTF8.GetBytes(xml)
        Runtime.withPinned data_bytes (fun data_ptr data_len ->
            let raw_value = R.Rtheme_load_from_memory(data_ptr, data_len)
            Runtime.textOption raw_value
        )

    /// Makes a named theme the theme of the application: a theme
    /// given by Rtheme_load (laid over the look in use when it names no
    /// look), or the name of a look ("WindowsLight", "RavenDark"; the old
    /// "Dark", "Light", "GlassDark"... too), which is then Rlook_set.
    /// Values changed with Rtheme_set_... are lost.
    /// Returns: R_FALSE, after reporting an error, when no theme has that name.
    let themeUse (name: string) : bool =
        let raw_value = R.Rtheme_use(name)
        (raw_value <> 0)

    /// Name of the theme in use ("Dark" at start).
    let themeGetName () : string =
        let raw_value = R.Rtheme_get_name()
        Runtime.text raw_value

    /// Number of named themes, the four built-in ones included.
    let themeGetCount () : int =
        let raw_value = R.Rtheme_get_count()
        raw_value

    /// Name of the index-th one, or NULL.
    let themeGetNameAt (index: int) : string option =
        let raw_value = R.Rtheme_get_name_at(index)
        Runtime.textOption raw_value

    /// Writes the theme in use, with every change made since it was
    /// applied, as a theme file.
    /// name Name given to the theme in the file; NULL keeps the current one.
    let themeSave (path: string) (name: string option) : int =
        let raw_value = R.Rtheme_save(path, Option.toObj name)
        raw_value


module Resources =
    let fontCreateFromFile = ResourcesImpl.fontCreateFromFile
    let fontDestroy = ResourcesImpl.fontDestroy
    let iconGetName = ResourcesImpl.iconGetName
    let textureDestroy = ResourcesImpl.textureDestroy

    /// Creates a font from the content of a .ttf / .otf file.
    /// The buffer is copied. Glyphs are rasterized on demand, at the exact
    /// pixel size needed by each window scale, into a shared atlas.
    /// Returns: R_INVALID_ID on failure.
    let fontCreate (data: byte[]) : Result<Raven.Types.Font, RavenError> =
        let data_bytes = data
        Runtime.withPinned data_bytes (fun data_ptr data_len ->
            let raw_value = R.Rfont_create(data_ptr, data_len)
            if raw_value = R.R_INVALID_ID then
                Error (Raven.Error.lastOr "Rfont_create")
            else Ok (Raven.Types.Font.FromRaw raw_value)
        )

    let fontIsValid (font: Raven.Types.Font) : bool =
        if not ((font.IsCurrent)) then
            false
        else
            let raw_value = R.Rfont_is_valid(font.Value)
            (raw_value <> 0)

    /// Returns: The font embedded in the library (Roboto, Latin and Latin Extended-A).
    let fontGetDefault () : Raven.Types.Font =
        let raw_value = R.Rfont_get_default()
        Raven.Types.Font.FromRaw raw_value

    /// Returns: The fixed-width font embedded in the library (Roboto Mono, same
    /// characters), used by default by the text editors. In XML: Font="monospace".
    let fontGetMonospace () : Raven.Types.Font =
        let raw_value = R.Rfont_get_monospace()
        Raven.Types.Font.FromRaw raw_value

    /// Font used for the characters missing from `font` (symbols, icons,
    /// other scripts). Fallbacks can be chained.
    let fontSetFallback (font: Raven.Types.Font) (fallback: Raven.Types.Font option) : unit =
        if not ((font.IsCurrent) && ((match fallback with None -> true | Some value -> value.IsCurrent))) then
            ()
        else
            R.Rfont_set_fallback(font.Value, (match fallback with Some value -> value.Value | None -> R.R_INVALID_ID))

    /// Gives a font the font to use for one of its styles: the bold
    /// file of the same family, its italic file. Formatted text (Markdown
    /// labels, the Markdown of the text editor) uses them.
    ///
    /// A font that was given none still has the three styles: Raven draws
    /// its glyphs thicker for bold and slanted for italic, keeping their
    /// advances, so that text does not move when its style changes.
    /// variant R_INVALID_ID goes back to the style Raven derives.
    let fontSetVariant (font: Raven.Types.Font) (style: Raven.Types.FontStyle) (variant: Raven.Types.Font option) : unit =
        if not ((font.IsCurrent) && ((match variant with None -> true | Some value -> value.IsCurrent))) then
            ()
        else
            R.Rfont_set_variant(font.Value, enum<R.FontStyle> (int style), (match variant with Some value -> value.Value | None -> R.R_INVALID_ID))

    /// Returns: The font drawn for a style of `font`: the one given with
    /// Rfont_set_variant, else the one Raven derives from it (made on first
    /// use; it lives as long as `font` and cannot be deleted by itself).
    /// Usable wherever a font is: Rlabel_set_font, Rdraw_text...
    let fontGetVariant (font: Raven.Types.Font) (style: Raven.Types.FontStyle) : Raven.Types.Font voption =
        if not ((font.IsCurrent)) then
            ValueNone
        else
            let raw_value = R.Rfont_get_variant(font.Value, enum<R.FontStyle> (int style))
            if raw_value = R.R_INVALID_ID then ValueNone
            else ValueSome (Raven.Types.Font.FromRaw raw_value)

    /// Measures a UTF-8 string, in logical units, at scale 1.
    /// font R_INVALID_ID uses the theme font.
    /// size Font size; 0 uses R_METRIC_FONT_SIZE.
    let fontMeasureText (font: Raven.Types.Font option) (size: float32) (text: string) : float32 * float32 =
        if not (((match font with None -> true | Some value -> value.IsCurrent))) then
            (0.0f, 0.0f)
        else
            let mutable out_width = 0.0f
            let mutable out_height = 0.0f
            R.Rfont_measure_text((match font with Some value -> value.Value | None -> R.R_INVALID_ID), size, text, NativePtr.toNativeInt &&out_width, NativePtr.toNativeInt &&out_height)
            out_width, out_height

    /// Creates a texture from the content of an image file (PNG, JPEG,
    /// BMP, TGA, GIF, PSD, SVG). Decoding happens on the calling thread. An
    /// animated GIF or APNG keeps its frames: an Image showing it plays them.
    /// Returns: R_INVALID_ID on failure.
    let textureCreate (data: byte[]) : Result<Raven.Types.Texture, RavenError> =
        let data_bytes = data
        Runtime.withPinned data_bytes (fun data_ptr data_len ->
            let raw_value = R.Rtexture_create(data_ptr, data_len)
            if raw_value = R.R_INVALID_ID then
                Error (Raven.Error.lastOr "Rtexture_create")
            else Ok (Raven.Types.Texture.FromRaw raw_value)
        )

    /// Same as Rtexture_create, decoded on a worker thread. The handle
    /// is usable at once; widgets showing it draw nothing until it is ready.
    /// The buffer is copied.
    let textureCreateAsync (data: byte[]) : Result<Raven.Types.Texture, RavenError> =
        let data_bytes = data
        Runtime.withPinned data_bytes (fun data_ptr data_len ->
            let raw_value = R.Rtexture_create_async(data_ptr, data_len)
            if raw_value = R.R_INVALID_ID then
                Error (Raven.Error.lastOr "Rtexture_create_async")
            else Ok (Raven.Types.Texture.FromRaw raw_value)
        )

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
    let textureCreateFromSvg (svg: string) (scale: float32) : Result<Raven.Types.Texture, RavenError> =
        let data_bytes = System.Text.Encoding.UTF8.GetBytes(svg)
        Runtime.withPinned data_bytes (fun data_ptr data_len ->
            let raw_value = R.Rtexture_create_from_svg(data_ptr, data_len, scale)
            if raw_value = R.R_INVALID_ID then
                Error (Raven.Error.lastOr "Rtexture_create_from_svg")
            else Ok (Raven.Types.Texture.FromRaw raw_value)
        )

    /// R_TRUE when the texture is an SVG painted only in currentColor:
    /// white where it is painted, tinted with the color of the text by the
    /// widgets that show it (see Rtexture_create_from_svg).
    let textureUsesCurrentColor (texture: Raven.Types.Texture) : bool =
        if not ((texture.IsCurrent)) then
            false
        else
            let raw_value = R.Rtexture_uses_current_color(texture.Value)
            (raw_value <> 0)

    /// Pixels of the texture per logical unit: the scale of an SVG, 1 otherwise.
    let textureGetDensity (texture: Raven.Types.Texture) : float32 =
        if not ((texture.IsCurrent)) then
            0.0f
        else
            let raw_value = R.Rtexture_get_density(texture.Value)
            raw_value

    let textureCreateFromFile (path: string) : Result<Raven.Types.Texture, RavenError> =
        let raw_value = R.Rtexture_create_from_file(path)
        if raw_value = R.R_INVALID_ID then
            Error (Raven.Error.lastOr "Rtexture_create_from_file")
        else Ok (Raven.Types.Texture.FromRaw raw_value)

    /// Reads and decodes the file on a worker thread.
    let textureCreateFromFileAsync (path: string) : Result<Raven.Types.Texture, RavenError> =
        let raw_value = R.Rtexture_create_from_file_async(path)
        if raw_value = R.R_INVALID_ID then
            Error (Raven.Error.lastOr "Rtexture_create_from_file_async")
        else Ok (Raven.Types.Texture.FromRaw raw_value)

    /// Downloads an http:// or https:// image and decodes it on a worker
    /// thread, as an Image whose Source is a URL does. The handle is usable at
    /// once: widgets showing it draw nothing until it is ready (Rtexture_is_ready;
    /// a texture that could not be downloaded is ready with a size of 0, and the
    /// failure is reported as a warning). Desktops download with WinHTTP or
    /// `curl`; iOS and Android through their platform. Android needs the INTERNET
    /// permission in the manifest; iOS refuses http:// unless Info.plist allows
    /// it (App Transport Security). Up to 32 MiB.
    let textureCreateFromUrlAsync (url: string) : Result<Raven.Types.Texture, RavenError> =
        let raw_value = R.Rtexture_create_from_url_async(url)
        if raw_value = R.R_INVALID_ID then
            Error (Raven.Error.lastOr "Rtexture_create_from_url_async")
        else Ok (Raven.Types.Texture.FromRaw raw_value)

    /// Reads what an image file in memory holds without keeping its
    /// pixels: its size, its frames (1 for a still image, more for an animated
    /// GIF or APNG) and how many times it plays (0: forever). Thread-safe.
    /// Each pointer may be NULL.
    /// Returns: R_FALSE when the data is not an image Raven can read.
    let imageDecodeInfo (data: byte[]) : bool * int * int * int * int =
        let data_bytes = data
        Runtime.withPinned data_bytes (fun data_ptr data_len ->
            let mutable out_width = 0
            let mutable out_height = 0
            let mutable out_frame_count = 0
            let mutable out_loop_count = 0
            let raw_value = R.Rimage_decode_info(data_ptr, data_len, NativePtr.toNativeInt &&out_width, NativePtr.toNativeInt &&out_height, NativePtr.toNativeInt &&out_frame_count, NativePtr.toNativeInt &&out_loop_count)
            (raw_value <> 0), out_width, out_height, out_frame_count, out_loop_count
        )

    /// Returns: R_TRUE once an asynchronous texture is decoded (or failed).
    let textureIsReady (texture: Raven.Types.Texture) : bool =
        if not ((texture.IsCurrent)) then
            false
        else
            let raw_value = R.Rtexture_is_ready(texture.Value)
            (raw_value <> 0)

    /// Blocks until an asynchronous texture is ready.
    let textureWait (texture: Raven.Types.Texture) : unit =
        if not ((texture.IsCurrent)) then
            ()
        else
            R.Rtexture_wait(texture.Value)

    let textureIsValid (texture: Raven.Types.Texture) : bool =
        if not ((texture.IsCurrent)) then
            false
        else
            let raw_value = R.Rtexture_is_valid(texture.Value)
            (raw_value <> 0)

    let textureGetSize (texture: Raven.Types.Texture) : int * int =
        if not ((texture.IsCurrent)) then
            (0, 0)
        else
            let mutable out_width = 0
            let mutable out_height = 0
            R.Rtexture_get_size(texture.Value, NativePtr.toNativeInt &&out_width, NativePtr.toNativeInt &&out_height)
            out_width, out_height

    /// How the texture is smoothed when it is scaled. The textures made
    /// from image files start with R_FILTER_MIPMAP, the others with
    /// R_FILTER_LINEAR.
    let textureSetFilter (texture: Raven.Types.Texture) (filter: Raven.Types.FilterType) : unit =
        if not ((texture.IsCurrent)) then
            ()
        else
            R.Rtexture_set_filter(texture.Value, enum<R.FilterType> (int filter))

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
    let iconGet (name: string) : Result<Raven.Types.Texture, RavenError> =
        let raw_value = R.Ricon_get(name)
        if raw_value = R.R_INVALID_ID then
            Error (Raven.Error.lastOr "Ricon_get")
        else Ok (Raven.Types.Texture.FromRaw raw_value)

    /// Returns: The number of icons shipped with Raven.
    let iconGetCount () : int =
        let raw_value = R.Ricon_get_count()
        raw_value

    /// Decodes an image into tightly packed RGBA8 pixels. The binding copies the native buffer and frees it; the returned Pixels owns only managed memory.
    let imageDecode (data: byte[]) : Raven.Types.Pixels voption =
        let data_bytes = data
        Runtime.withPinned data_bytes (fun data_ptr data_len ->
            let mutable out_width = 0
            let mutable out_height = 0
            let raw_value = R.Rimage_decode(data_ptr, data_len, NativePtr.toNativeInt &&out_width, NativePtr.toNativeInt &&out_height)
            Buffers.pixels raw_value out_width out_height
        )

    /// Decodes one frame of an animated image into tightly packed RGBA8 pixels. The binding copies the native buffer and frees it; the returned Pixels owns only managed memory.
    let imageDecodeFrame (data: byte[]) (frame: int) : (Raven.Types.Pixels * float) voption =
        let data_bytes = data
        Runtime.withPinned data_bytes (fun data_ptr data_len ->
            let mutable out_width = 0
            let mutable out_height = 0
            let mutable out_delay = 0.0
            let raw_value = R.Rimage_decode_frame(data_ptr, data_len, frame, NativePtr.toNativeInt &&out_width, NativePtr.toNativeInt &&out_height, NativePtr.toNativeInt &&out_delay)
            match Buffers.pixels raw_value out_width out_height with
            | ValueSome pixels -> ValueSome (pixels, out_delay)
            | ValueNone -> ValueNone
        )

    /// Encodes tightly packed RGBA8 pixels as PNG bytes. The binding copies the native buffer and frees it.
    let imageEncodePng (pixels: Raven.Types.Pixels) : byte[] voption =
        Raven.Types.Pixels.validate pixels
        let data_bytes = pixels.Data
        Runtime.withPinned data_bytes (fun data_ptr _data_len ->
            let mutable out_size = 0un
            let raw_value = R.Rimage_encode_png(data_ptr, pixels.Width, pixels.Height, NativePtr.toNativeInt &&out_size)
            Buffers.pngBytes raw_value out_size
        )

    /// Writes tightly packed RGBA8 pixels to a PNG file: a screenshot
    /// of Rwindow_capture, a picture made by the application. Thread-safe.
    /// Returns: R_FALSE when the file cannot be written.
    let imageSavePng (path: string) (pixels: Raven.Types.Pixels) : bool =
        Raven.Types.Pixels.validate pixels
        let data_bytes = pixels.Data
        Runtime.withPinned data_bytes (fun data_ptr _data_len ->
            let raw_value = R.Rimage_save_png(path, data_ptr, pixels.Width, pixels.Height)
            (raw_value <> 0)
        )

    /// Creates a texture from tightly packed RGBA8 pixels (straight alpha). Its filter is R_FILTER_LINEAR.
    let textureCreateFromPixels (pixels: Raven.Types.Pixels) : Result<Raven.Types.Texture, RavenError> =
        Raven.Types.Pixels.validate pixels
        let data_bytes = pixels.Data
        Runtime.withPinned data_bytes (fun data_ptr _data_len ->
            let raw_value = R.Rtexture_create_from_pixels(data_ptr, pixels.Width, pixels.Height)
            if raw_value = R.R_INVALID_ID then
                Error (Raven.Error.lastOr "Rtexture_create_from_pixels")
            else Ok (Raven.Types.Texture.FromRaw raw_value)
        )

    /// Replaces the pixels of a texture. The size may change. Use it to
    /// show frames produced on the CPU or read back from another renderer.
    let textureUpdate (texture: Raven.Types.Texture) (pixels: Raven.Types.Pixels) : unit =
        if not texture.IsCurrent then ()
        else
            Raven.Types.Pixels.validate pixels
            let data_bytes = pixels.Data
            Runtime.withPinned data_bytes (fun data_ptr _data_len ->
                R.Rtexture_update(texture.Value, data_ptr, pixels.Width, pixels.Height)
            )

    /// Reads a whole file. The binding copies the native buffer and frees it; an existing empty file is an empty array.
    let fileRead (path: string) : byte[] voption =
        let mutable out_size = 0un
        let raw_value = R.Rfile_read(path, NativePtr.toNativeInt &&out_size)
        Buffers.fileBytes raw_value out_size

    /// Creates a font from the content of a .ttf / .otf file.
    /// The buffer is copied. Glyphs are rasterized on demand, at the exact
    /// pixel size needed by each window scale, into a shared atlas.
    /// Returns: R_INVALID_ID on failure.
    let fontCreateSpan (data: ReadOnlySpan<byte>) : Result<Raven.Types.Font, RavenError> =
        Runtime.withReadOnlySpan data (fun data_ptr data_len ->
            let raw_value = R.Rfont_create(data_ptr, data_len)
            if raw_value = R.R_INVALID_ID then
                Error (Raven.Error.lastOr "Rfont_create")
            else Ok (Raven.Types.Font.FromRaw raw_value)
        )

    /// Creates a texture from the content of an image file (PNG, JPEG,
    /// BMP, TGA, GIF, PSD, SVG). Decoding happens on the calling thread. An
    /// animated GIF or APNG keeps its frames: an Image showing it plays them.
    /// Returns: R_INVALID_ID on failure.
    let textureCreateSpan (data: ReadOnlySpan<byte>) : Result<Raven.Types.Texture, RavenError> =
        Runtime.withReadOnlySpan data (fun data_ptr data_len ->
            let raw_value = R.Rtexture_create(data_ptr, data_len)
            if raw_value = R.R_INVALID_ID then
                Error (Raven.Error.lastOr "Rtexture_create")
            else Ok (Raven.Types.Texture.FromRaw raw_value)
        )

    /// Same as Rtexture_create, decoded on a worker thread. The handle
    /// is usable at once; widgets showing it draw nothing until it is ready.
    /// The buffer is copied.
    let textureCreateAsyncSpan (data: ReadOnlySpan<byte>) : Result<Raven.Types.Texture, RavenError> =
        Runtime.withReadOnlySpan data (fun data_ptr data_len ->
            let raw_value = R.Rtexture_create_async(data_ptr, data_len)
            if raw_value = R.R_INVALID_ID then
                Error (Raven.Error.lastOr "Rtexture_create_async")
            else Ok (Raven.Types.Texture.FromRaw raw_value)
        )

    /// Reads what an image file in memory holds without keeping its
    /// pixels: its size, its frames (1 for a still image, more for an animated
    /// GIF or APNG) and how many times it plays (0: forever). Thread-safe.
    /// Each pointer may be NULL.
    /// Returns: R_FALSE when the data is not an image Raven can read.
    let imageDecodeInfoSpan (data: ReadOnlySpan<byte>) : bool * int * int * int * int =
        Runtime.withReadOnlySpan data (fun data_ptr data_len ->
            let mutable out_width = 0
            let mutable out_height = 0
            let mutable out_frame_count = 0
            let mutable out_loop_count = 0
            let raw_value = R.Rimage_decode_info(data_ptr, data_len, NativePtr.toNativeInt &&out_width, NativePtr.toNativeInt &&out_height, NativePtr.toNativeInt &&out_frame_count, NativePtr.toNativeInt &&out_loop_count)
            (raw_value <> 0), out_width, out_height, out_frame_count, out_loop_count
        )

    /// Decodes an image into tightly packed RGBA8 pixels. The binding copies the native buffer and frees it; the returned Pixels owns only managed memory.
    let imageDecodeSpan (data: ReadOnlySpan<byte>) : Raven.Types.Pixels voption =
        Runtime.withReadOnlySpan data (fun data_ptr data_len ->
            let mutable out_width = 0
            let mutable out_height = 0
            let raw_value = R.Rimage_decode(data_ptr, data_len, NativePtr.toNativeInt &&out_width, NativePtr.toNativeInt &&out_height)
            Buffers.pixels raw_value out_width out_height
        )

    /// Decodes one frame of an animated image into tightly packed RGBA8 pixels. The binding copies the native buffer and frees it; the returned Pixels owns only managed memory.
    let imageDecodeFrameSpan (data: ReadOnlySpan<byte>) (frame: int) : (Raven.Types.Pixels * float) voption =
        Runtime.withReadOnlySpan data (fun data_ptr data_len ->
            let mutable out_width = 0
            let mutable out_height = 0
            let mutable out_delay = 0.0
            let raw_value = R.Rimage_decode_frame(data_ptr, data_len, frame, NativePtr.toNativeInt &&out_width, NativePtr.toNativeInt &&out_height, NativePtr.toNativeInt &&out_delay)
            match Buffers.pixels raw_value out_width out_height with
            | ValueSome pixels -> ValueSome (pixels, out_delay)
            | ValueNone -> ValueNone
        )


module Widget =
    let addChild = WidgetImpl.addChild
    let clearChildren = WidgetImpl.clearChildren
    let create = WidgetImpl.create
    let destroy = WidgetImpl.destroy
    let equal = WidgetImpl.equal
    let exists = WidgetImpl.exists
    let find = WidgetImpl.find
    let getType = WidgetImpl.getType
    let insertChild = WidgetImpl.insertChild
    let isEnabled = WidgetImpl.isEnabled
    let isValid = WidgetImpl.isValid
    let parent = WidgetImpl.parent
    let setColor = WidgetImpl.setColor
    #nowarn "44"
    [<System.Obsolete("Use Widget.setColor, which takes a Color.")>]
    let setColorFloats = WidgetImpl.setColorFloats
    #warnon "44"
    let setEnabled = WidgetImpl.setEnabled
    let setTooltip = WidgetImpl.setTooltip
    let setVisibility = WidgetImpl.setVisibility

    /// Detaches a child without deleting it. The caller owns it again.
    let removeChild (parent: Raven.Types.Widget) (child: Raven.Types.Widget) : unit =
        if not ((parent.IsCurrent) && (child.IsCurrent)) then
            ()
        else
            R.Rwidget_remove_child(parent.Value, child.Value)

    let getParent (widget: Raven.Types.Widget) : Raven.Types.Widget voption =
        if not ((widget.IsCurrent)) then
            ValueNone
        else
            let raw_value = R.Rwidget_get_parent(widget.Value)
            if raw_value = R.R_INVALID_ID then ValueNone
            else ValueSome (Raven.Types.Widget.FromRaw raw_value)

    let getChildCount (widget: Raven.Types.Widget) : int =
        if not ((widget.IsCurrent)) then
            0
        else
            let raw_value = R.Rwidget_get_child_count(widget.Value)
            raw_value

    let getChild (widget: Raven.Types.Widget) (index: int) : Raven.Types.Widget voption =
        if not ((widget.IsCurrent)) then
            ValueNone
        else
            let raw_value = R.Rwidget_get_child(widget.Value, index)
            if raw_value = R.R_INVALID_ID then ValueNone
            else ValueSome (Raven.Types.Widget.FromRaw raw_value)

    /// Returns: The window showing the widget, or R_INVALID_ID.
    let getWindow (widget: Raven.Types.Widget) : Raven.Types.Window voption =
        if not ((widget.IsCurrent)) then
            ValueNone
        else
            let raw_value = R.Rwidget_get_window(widget.Value)
            if raw_value = R.R_INVALID_ID then ValueNone
            else ValueSome (Raven.Types.Window.FromRaw raw_value)

    let setName (widget: Raven.Types.Widget) (name: string) : unit =
        if not ((widget.IsCurrent)) then
            ()
        else
            R.Rwidget_set_name(widget.Value, name)

    let getName (widget: Raven.Types.Widget) : string =
        if not ((widget.IsCurrent)) then
            ""
        else
            let raw_value = R.Rwidget_get_name(widget.Value)
            Runtime.text raw_value

    /// Space kept around the child, inside its slot. All panels.
    let slotSetPadding (child: Raven.Types.Widget) (left: float32) (top: float32) (right: float32) (bottom: float32) : unit =
        if not ((child.IsCurrent)) then
            ()
        else
            R.Rslot_set_padding(child.Value, left, top, right, bottom)

    /// Alignment of the child inside its slot. Default: fill. All panels.
    let slotSetHalign (child: Raven.Types.Widget) (align: Raven.Types.HAlign) : unit =
        if not ((child.IsCurrent)) then
            ()
        else
            R.Rslot_set_halign(child.Value, enum<R.HAlign> (int align))

    let slotSetValign (child: Raven.Types.Widget) (align: Raven.Types.VAlign) : unit =
        if not ((child.IsCurrent)) then
            ()
        else
            R.Rslot_set_valign(child.Value, enum<R.VAlign> (int align))

    /// The slot takes the desired size of the child along the panel
    /// direction (Slate AutoWidth / AutoHeight). This is the default.
    /// VBox, HBox.
    let slotSetAuto (child: Raven.Types.Widget) : unit =
        if not ((child.IsCurrent)) then
            ()
        else
            R.Rslot_set_auto(child.Value)

    /// The slot shares the space left by the auto slots, in proportion
    /// to `coefficient` (Slate FillWidth / FillHeight). VBox, HBox.
    /// In a Splitter, the coefficient is the relative size of the pane.
    let slotSetFill (child: Raven.Types.Widget) (coefficient: float32) : unit =
        if not ((child.IsCurrent)) then
            ()
        else
            R.Rslot_set_fill(child.Value, coefficient)

    /// Upper bound of the slot along the panel direction. 0 = none. VBox, HBox.
    let slotSetMaxSize (child: Raven.Types.Widget) (max_size: float32) : unit =
        if not ((child.IsCurrent)) then
            ()
        else
            R.Rslot_set_max_size(child.Value, max_size)

    /// Cell of the child. Grid, UniformGrid.
    let slotSetGrid (child: Raven.Types.Widget) (column: int) (row: int) : unit =
        if not ((child.IsCurrent)) then
            ()
        else
            R.Rslot_set_grid(child.Value, column, row)

    let slotSetGridSpan (child: Raven.Types.Widget) (column_span: int) (row_span: int) : unit =
        if not ((child.IsCurrent)) then
            ()
        else
            R.Rslot_set_grid_span(child.Value, column_span, row_span)

    /// Canvas placement. Anchors are fractions of the canvas size (0..1).
    ///   - anchors equal on an axis: the child is at anchor + position, with
    ///     the slot size (or its desired size when the slot size is &lt;= 0);
    ///   - anchors different on an axis: the child stretches between them,
    ///     position and size are then the near and far margins.
    /// Alignment is the pivot of the child (0,0 = top-left, 0.5,0.5 = center).
    let slotSetAnchors (child: Raven.Types.Widget) (min_x: float32) (min_y: float32) (max_x: float32) (max_y: float32) : unit =
        if not ((child.IsCurrent)) then
            ()
        else
            R.Rslot_set_anchors(child.Value, min_x, min_y, max_x, max_y)

    let slotSetPosition (child: Raven.Types.Widget) (x: float32) (y: float32) : unit =
        if not ((child.IsCurrent)) then
            ()
        else
            R.Rslot_set_position(child.Value, x, y)

    let slotSetSize (child: Raven.Types.Widget) (width: float32) (height: float32) : unit =
        if not ((child.IsCurrent)) then
            ()
        else
            R.Rslot_set_size(child.Value, width, height)

    let slotSetAlignment (child: Raven.Types.Widget) (x: float32) (y: float32) : unit =
        if not ((child.IsCurrent)) then
            ()
        else
            R.Rslot_set_alignment(child.Value, x, y)

    /// Title of the tab showing the child. TabView.
    let slotSetTitle (child: Raven.Types.Widget) (title: string) : unit =
        if not ((child.IsCurrent)) then
            ()
        else
            R.Rslot_set_title(child.Value, title)

    let getVisibility (widget: Raven.Types.Widget) : Raven.Types.Visibility =
        if not ((widget.IsCurrent)) then
            enum<Raven.Types.Visibility> 0
        else
            let raw_value = R.Rwidget_get_visibility(widget.Value)
            enum<Raven.Types.Visibility> (int raw_value)

    /// R_FALSE lets mouse events pass through the widget (not its children).
    let setHitTestable (widget: Raven.Types.Widget) (hit_testable: bool) : unit =
        if not ((widget.IsCurrent)) then
            ()
        else
            R.Rwidget_set_hit_testable(widget.Value, (if hit_testable then 1 else 0))

    /// Opacity multiplier applied to the widget and its descendants (0..1).
    let setOpacity (widget: Raven.Types.Widget) (opacity: float32) : unit =
        if not ((widget.IsCurrent)) then
            ()
        else
            R.Rwidget_set_opacity(widget.Value, opacity)

    /// Gives the widget a transition that plays each time it appears:
    /// when its window is first drawn, when it is added to a window that is
    /// shown, and when it becomes visible again (Rwidget_set_visibility, a
    /// tab or a switcher showing it). In XML: Appear="FlyUp" AppearDelay="0.1".
    /// delay_seconds Time before it starts. Give growing delays to the
    /// items of a group to make them arrive one after the other.
    let setTransition (widget: Raven.Types.Widget) (transition: Raven.Types.Transition) (delay_seconds: float32) : unit =
        if not ((widget.IsCurrent)) then
            ()
        else
            R.Rwidget_set_transition(widget.Value, enum<R.Transition> (int transition), delay_seconds)

    /// Plays a transition once, now, whatever the widget was given with Rwidget_set_transition.
    let playTransition (widget: Raven.Types.Widget) (transition: Raven.Types.Transition) (delay_seconds: float32) : unit =
        if not ((widget.IsCurrent)) then
            ()
        else
            R.Rwidget_play_transition(widget.Value, enum<R.Transition> (int transition), delay_seconds)

    /// R_TRUE clips the descendants to the bounds of the widget.
    let setClipping (widget: Raven.Types.Widget) (clip: bool) : unit =
        if not ((widget.IsCurrent)) then
            ()
        else
            R.Rwidget_set_clipping(widget.Value, (if clip then 1 else 0))

    /// Returns: The tooltip text of the widget, "" when it has none.
    let getTooltip (widget: Raven.Types.Widget) : string =
        if not ((widget.IsCurrent)) then
            ""
        else
            let raw_value = R.Rwidget_get_tooltip(widget.Value)
            Runtime.text raw_value

    let setCursor (widget: Raven.Types.Widget) (cursor: Raven.Types.Cursor) : unit =
        if not ((widget.IsCurrent)) then
            ()
        else
            R.Rwidget_set_cursor(widget.Value, enum<R.Cursor> (int cursor))

    /// Size constraints, in logical units. They apply to the desired size the
    /// widget reports to its parent. A negative value removes the constraint
    /// on that axis.
    let setSize (widget: Raven.Types.Widget) (width: float32) (height: float32) : unit =
        if not ((widget.IsCurrent)) then
            ()
        else
            R.Rwidget_set_size(widget.Value, width, height)

    let setMinSize (widget: Raven.Types.Widget) (width: float32) (height: float32) : unit =
        if not ((widget.IsCurrent)) then
            ()
        else
            R.Rwidget_set_min_size(widget.Value, width, height)

    let setMaxSize (widget: Raven.Types.Widget) (width: float32) (height: float32) : unit =
        if not ((widget.IsCurrent)) then
            ()
        else
            R.Rwidget_set_max_size(widget.Value, width, height)

    /// Bounds of the widget in its window, in logical units, after the last layout.
    let getRect (widget: Raven.Types.Widget) : float32 * float32 * float32 * float32 =
        if not ((widget.IsCurrent)) then
            (0.0f, 0.0f, 0.0f, 0.0f)
        else
            let mutable out_x = 0.0f
            let mutable out_y = 0.0f
            let mutable out_width = 0.0f
            let mutable out_height = 0.0f
            R.Rwidget_get_rect(widget.Value, NativePtr.toNativeInt &&out_x, NativePtr.toNativeInt &&out_y, NativePtr.toNativeInt &&out_width, NativePtr.toNativeInt &&out_height)
            out_x, out_y, out_width, out_height

    let getDesiredSize (widget: Raven.Types.Widget) : float32 * float32 =
        if not ((widget.IsCurrent)) then
            (0.0f, 0.0f)
        else
            let mutable out_width = 0.0f
            let mutable out_height = 0.0f
            R.Rwidget_get_desired_size(widget.Value, NativePtr.toNativeInt &&out_width, NativePtr.toNativeInt &&out_height)
            out_width, out_height

    let isHovered (widget: Raven.Types.Widget) : bool =
        if not ((widget.IsCurrent)) then
            false
        else
            let raw_value = R.Rwidget_is_hovered(widget.Value)
            (raw_value <> 0)

    let setFocusable (widget: Raven.Types.Widget) (focusable: bool) : unit =
        if not ((widget.IsCurrent)) then
            ()
        else
            R.Rwidget_set_focusable(widget.Value, (if focusable then 1 else 0))

    /// Gives the keyboard focus to the widget, and scrolls it into view (Rwidget_scroll_into_view).
    let focus (widget: Raven.Types.Widget) : unit =
        if not ((widget.IsCurrent)) then
            ()
        else
            R.Rwidget_focus(widget.Value)

    let isFocused (widget: Raven.Types.Widget) : bool =
        if not ((widget.IsCurrent)) then
            false
        else
            let raw_value = R.Rwidget_is_focused(widget.Value)
            (raw_value <> 0)

    /// Name of the action fired by the main event of the widget: button
    /// click, value change, text commit, item activation (see Raction_bind).
    let setAction (widget: Raven.Types.Widget) (action: string) : unit =
        if not ((widget.IsCurrent)) then
            ()
        else
            R.Rwidget_set_action(widget.Value, action)

    let getAction (widget: Raven.Types.Widget) : string =
        if not ((widget.IsCurrent)) then
            ""
        else
            let raw_value = R.Rwidget_get_action(widget.Value)
            Runtime.text raw_value

    /// In a window created with R_WINDOW_CUSTOM_HEADER: dragging the
    /// widget moves the window and a double click maximizes it, as a title bar
    /// does. The buttons, fields and other controls inside it keep working.
    /// In XML: WindowDrag="true".
    let setWindowDrag (widget: Raven.Types.Widget) (enabled: bool) : unit =
        if not ((widget.IsCurrent)) then
            ()
        else
            R.Rwidget_set_window_drag(widget.Value, (if enabled then 1 else 0))

    /// Deepest widget of a subtree under a point of its window, or R_INVALID_ID.
    let hitTest (root: Raven.Types.Widget) (x: float32) (y: float32) : Raven.Types.Widget voption =
        if not ((root.IsCurrent)) then
            ValueNone
        else
            let raw_value = R.Rwidget_hit_test(root.Value, x, y)
            if raw_value = R.R_INVALID_ID then ValueNone
            else ValueSome (Raven.Types.Widget.FromRaw raw_value)

    /// Deepest visible widget of a subtree under a point of its window,
    /// whether it reacts to the pointer or not: a label, a panel, a disabled
    /// button. What a design tool selects with a click.
    let pick (root: Raven.Types.Widget) (x: float32) (y: float32) : Raven.Types.Widget voption =
        if not ((root.IsCurrent)) then
            ValueNone
        else
            let raw_value = R.Rwidget_pick(root.Value, x, y)
            if raw_value = R.R_INVALID_ID then ValueNone
            else ValueSome (Raven.Types.Widget.FromRaw raw_value)

    /// Menu opened by a right click on the widget. The widget does not own it.
    let setContextMenu (widget: Raven.Types.Widget) (menu: Raven.Types.Widget option) : unit =
        if not ((widget.IsCurrent) && ((match menu with None -> true | Some value -> value.IsCurrent))) then
            ()
        else
            R.Rwidget_set_context_menu(widget.Value, (match menu with Some value -> value.Value | None -> R.R_INVALID_ID))

    /// Asks for the widget to be laid out and painted again.
    let invalidate (widget: Raven.Types.Widget) : unit =
        if not ((widget.IsCurrent)) then
            ()
        else
            R.Rwidget_invalidate(widget.Value)

    let clearColor (widget: Raven.Types.Widget) (role: Raven.Types.ColorRole) : unit =
        if not ((widget.IsCurrent)) then
            ()
        else
            R.Rwidget_clear_color(widget.Value, enum<R.ColorRole> (int role))

    /// The color the widget is drawn with for a role: its own, else
    /// the one of the styles of its theme that apply to it, else the one of
    /// its theme. What a custom widget should draw itself with.
    let getColor (widget: Raven.Types.Widget) (role: Raven.Types.ColorRole) : float32 * float32 * float32 * float32 =
        if not ((widget.IsCurrent)) then
            (0.0f, 0.0f, 0.0f, 0.0f)
        else
            let mutable out_r = 0.0f
            let mutable out_g = 0.0f
            let mutable out_b = 0.0f
            let mutable out_a = 0.0f
            R.Rwidget_get_color(widget.Value, enum<R.ColorRole> (int role), NativePtr.toNativeInt &&out_r, NativePtr.toNativeInt &&out_g, NativePtr.toNativeInt &&out_b, NativePtr.toNativeInt &&out_a)
            out_r, out_g, out_b, out_a

    /// Gives one widget a material of its own, whatever the theme:
    /// a solid button in a glass window, a panel of clear glass in a flat one.
    /// A widget that draws no surface (a box, a label) gets one of this
    /// material behind it: any widget can become a panel of glass.
    /// In XML: Material="Glass | FrostedGlass | TintedGlass | Solid".
    /// material R_MATERIAL_DEFAULT follows the theme again.
    let setMaterial (widget: Raven.Types.Widget) (material: Raven.Types.Material) : unit =
        if not ((widget.IsCurrent)) then
            ()
        else
            R.Rwidget_set_material(widget.Value, enum<R.Material> (int material))

    /// Returns: The material the widget is drawn with: its own, or the one of the theme.
    let getMaterial (widget: Raven.Types.Widget) : Raven.Types.Material =
        if not ((widget.IsCurrent)) then
            enum<Raven.Types.Material> 0
        else
            let raw_value = R.Rwidget_get_material(widget.Value)
            enum<Raven.Types.Material> (int raw_value)

    /// Overrides a theme metric for one widget.
    let setMetric (widget: Raven.Types.Widget) (metric: Raven.Types.Metric) (value: float32) : unit =
        if not ((widget.IsCurrent)) then
            ()
        else
            R.Rwidget_set_metric(widget.Value, enum<R.Metric> (int metric), value)

    let clearMetric (widget: Raven.Types.Widget) (metric: Raven.Types.Metric) : unit =
        if not ((widget.IsCurrent)) then
            ()
        else
            R.Rwidget_clear_metric(widget.Value, enum<R.Metric> (int metric))

    /// Returns: The metric the widget uses: its own, else the one of a style,
    /// else the one of its theme; grown for larger text
    /// (Raccessibility_set_text_scale) and for a finger (RTouchSettings::min_touch_size).
    let getMetric (widget: Raven.Types.Widget) (metric: Raven.Types.Metric) : float32 =
        if not ((widget.IsCurrent)) then
            0.0f
        else
            let raw_value = R.Rwidget_get_metric(widget.Value, enum<R.Metric> (int metric))
            raw_value

    /// Classes of the widget, separated by spaces ("danger large"):
    /// the styles of the theme made for these classes apply to it
    /// (Rtheme_set_style_color, &lt;Style Class="danger" .../&gt; in a theme file).
    /// In XML: Class="...". NULL or "" removes them.
    let setClass (widget: Raven.Types.Widget) (classes: string option) : unit =
        if not ((widget.IsCurrent)) then
            ()
        else
            R.Rwidget_set_class(widget.Value, Option.toObj classes)

    /// Returns: The classes, "" when it has none. Valid until they change.
    let getClass (widget: Raven.Types.Widget) : string =
        if not ((widget.IsCurrent)) then
            ""
        else
            let raw_value = R.Rwidget_get_class(widget.Value)
            Runtime.text raw_value

    let addClass (widget: Raven.Types.Widget) (style_class: string) : unit =
        if not ((widget.IsCurrent)) then
            ()
        else
            R.Rwidget_add_class(widget.Value, style_class)

    let removeClass (widget: Raven.Types.Widget) (style_class: string) : unit =
        if not ((widget.IsCurrent)) then
            ()
        else
            R.Rwidget_remove_class(widget.Value, style_class)

    let hasClass (widget: Raven.Types.Widget) (style_class: string) : bool =
        if not ((widget.IsCurrent)) then
            false
        else
            let raw_value = R.Rwidget_has_class(widget.Value, style_class)
            (raw_value <> 0)

    /// Gives the widget and everything inside it a theme of their own,
    /// by name ("Dark", "GlassLight", or a theme of Rtheme_load): a dark side
    /// bar in a light window, a preview of another theme. Menus and lists
    /// opened from inside follow. In XML: Theme="...".
    /// name NULL or "" follows the parent (the application theme) again.
    /// Returns: R_FALSE, after reporting an error, when no theme has that name.
    let setTheme (widget: Raven.Types.Widget) (name: string option) : bool =
        if not ((widget.IsCurrent)) then
            false
        else
            let raw_value = R.Rwidget_set_theme(widget.Value, Option.toObj name)
            (raw_value <> 0)

    /// Returns: Name of the theme the widget is drawn with.
    let getTheme (widget: Raven.Types.Widget) : string =
        if not ((widget.IsCurrent)) then
            ""
        else
            let raw_value = R.Rwidget_get_theme(widget.Value)
            Runtime.text raw_value

    /// Gives the widget and everything inside it a font, for the texts
    /// that have none of their own (a label given Rlabel_set_font keeps its
    /// own): a tool whose panels wear one font while the interface it shows
    /// keeps the font of the application. Menus and lists opened from inside
    /// follow.
    /// font R_INVALID_ID: the font of the parent (in the end, the one of the theme, Rtheme_set_font) again.
    let setFont (widget: Raven.Types.Widget) (font: Raven.Types.Font option) : unit =
        if not ((widget.IsCurrent) && ((match font with None -> true | Some value -> value.IsCurrent))) then
            ()
        else
            R.Rwidget_set_font(widget.Value, (match font with Some value -> value.Value | None -> R.R_INVALID_ID))

    /// Returns: The font given to the widget itself, or R_INVALID_ID.
    let getFont (widget: Raven.Types.Widget) : Raven.Types.Font voption =
        if not ((widget.IsCurrent)) then
            ValueNone
        else
            let raw_value = R.Rwidget_get_font(widget.Value)
            if raw_value = R.R_INVALID_ID then ValueNone
            else ValueSome (Raven.Types.Font.FromRaw raw_value)


module Layout =
    let tabViewGetActive = LayoutImpl.tabViewGetActive
    let tabViewGetTab = LayoutImpl.tabViewGetTab
    let tabViewGetTabCount = LayoutImpl.tabViewGetTabCount
    let tabViewSetActive = LayoutImpl.tabViewSetActive

    /// Gap inserted between neighbouring children.
    let panelSetSpacing (panel: Raven.Types.Widget) (spacing: float32) : unit =
        if not ((panel.IsCurrent)) then
            ()
        else
            R.Rpanel_set_spacing(panel.Value, spacing)

    let panelGetSpacing (panel: Raven.Types.Widget) : float32 =
        if not ((panel.IsCurrent)) then
            0.0f
        else
            let raw_value = R.Rpanel_get_spacing(panel.Value)
            raw_value

    /// Lets a column / row grow to take a share of the free space
    /// (Slate FillColumn / FillRow). 0 sizes it to its content (default).
    let gridSetColumnFill (grid: Raven.Types.Widget) (column: int) (coefficient: float32) : unit =
        if not ((grid.IsCurrent)) then
            ()
        else
            R.Rgrid_set_column_fill(grid.Value, column, coefficient)

    let gridSetRowFill (grid: Raven.Types.Widget) (row: int) (coefficient: float32) : unit =
        if not ((grid.IsCurrent)) then
            ()
        else
            R.Rgrid_set_row_fill(grid.Value, row, coefficient)

    /// Places children automatically, left to right then top to bottom,
    /// in the given number of columns. 0 uses the grid cell of each slot (default).
    let uniformGridSetColumns (grid: Raven.Types.Widget) (columns: int) : unit =
        if not ((grid.IsCurrent)) then
            ()
        else
            R.Runiform_grid_set_columns(grid.Value, columns)

    let uniformGridSetMinCellSize (grid: Raven.Types.Widget) (width: float32) (height: float32) : unit =
        if not ((grid.IsCurrent)) then
            ()
        else
            R.Runiform_grid_set_min_cell_size(grid.Value, width, height)

    /// Space between the outline and the child.
    let borderSetPadding (border: Raven.Types.Widget) (left: float32) (top: float32) (right: float32) (bottom: float32) : unit =
        if not ((border.IsCurrent)) then
            ()
        else
            R.Rborder_set_padding(border.Value, left, top, right, bottom)

    /// Background color (R_COLOR_PANEL of this widget). Alpha 0 draws no background.
    let borderSetBackground (border: Raven.Types.Widget) (r: float32) (g: float32) (b: float32) (a: float32) : unit =
        if not ((border.IsCurrent)) then
            ()
        else
            R.Rborder_set_background(border.Value, r, g, b, a)

    /// Outline width and color. Width 0 draws no outline (default).
    let borderSetOutline (border: Raven.Types.Widget) (width: float32) (r: float32) (g: float32) (b: float32) (a: float32) : unit =
        if not ((border.IsCurrent)) then
            ()
        else
            R.Rborder_set_outline(border.Value, width, r, g, b, a)

    let borderSetCornerRadius (border: Raven.Types.Widget) (top_left: float32) (top_right: float32) (bottom_right: float32) (bottom_left: float32) : unit =
        if not ((border.IsCurrent)) then
            ()
        else
            R.Rborder_set_corner_radius(border.Value, top_left, top_right, bottom_right, bottom_left)

    /// Soft drop shadow behind the border. Blur 0 disables it (default).
    let borderSetShadow (border: Raven.Types.Widget) (blur: float32) (offset_x: float32) (offset_y: float32) : unit =
        if not ((border.IsCurrent)) then
            ()
        else
            R.Rborder_set_shadow(border.Value, blur, offset_x, offset_y)

    /// What the border is made of. R_MATERIAL_GLASS turns it into a
    /// panel of glass tinted by its background color (the alpha of the color
    /// is the strength of the tint): floating tool bars, side bars, cards.
    let borderSetMaterial (border: Raven.Types.Widget) (material: Raven.Types.Material) : unit =
        if not ((border.IsCurrent)) then
            ()
        else
            R.Rborder_set_material(border.Value, enum<R.Material> (int material))

    /// Keeps the child at a fixed width / height ratio, as large as fits.
    /// 0 disables it (default). The fixed, minimum and maximum sizes are set
    /// with Rwidget_set_size, Rwidget_set_min_size and Rwidget_set_max_size.
    let sizeBoxSetAspectRatio (size_box: Raven.Types.Widget) (ratio: float32) : unit =
        if not ((size_box.IsCurrent)) then
            ()
        else
            R.Rsize_box_set_aspect_ratio(size_box.Value, ratio)

    let spacerSetSize (spacer: Raven.Types.Widget) (width: float32) (height: float32) : unit =
        if not ((spacer.IsCurrent)) then
            ()
        else
            R.Rspacer_set_size(spacer.Value, width, height)

    /// Direction in which children are stacked and scrolled. Default: R_VERTICAL.
    let scrollBoxSetOrientation (scroll_box: Raven.Types.Widget) (orientation: Raven.Types.Orientation) : unit =
        if not ((scroll_box.IsCurrent)) then
            ()
        else
            R.Rscroll_box_set_orientation(scroll_box.Value, enum<R.Orientation> (int orientation))

    /// R_TRUE also scrolls across the stacking direction when the content is too large.
    let scrollBoxSetScrollBoth (scroll_box: Raven.Types.Widget) (enabled: bool) : unit =
        if not ((scroll_box.IsCurrent)) then
            ()
        else
            R.Rscroll_box_set_scroll_both(scroll_box.Value, (if enabled then 1 else 0))

    let scrollBoxSetOffset (scroll_box: Raven.Types.Widget) (x: float32) (y: float32) : unit =
        if not ((scroll_box.IsCurrent)) then
            ()
        else
            R.Rscroll_box_set_offset(scroll_box.Value, x, y)

    let scrollBoxGetOffset (scroll_box: Raven.Types.Widget) : float32 * float32 =
        if not ((scroll_box.IsCurrent)) then
            (0.0f, 0.0f)
        else
            let mutable out_x = 0.0f
            let mutable out_y = 0.0f
            R.Rscroll_box_get_offset(scroll_box.Value, NativePtr.toNativeInt &&out_x, NativePtr.toNativeInt &&out_y)
            out_x, out_y

    let scrollBoxScrollToEnd (scroll_box: Raven.Types.Widget) : unit =
        if not ((scroll_box.IsCurrent)) then
            ()
        else
            R.Rscroll_box_scroll_to_end(scroll_box.Value)

    /// Scrolls every ScrollBox above the widget so that the widget is
    /// visible. The library does it by itself for the focused widget when the
    /// focus comes from Tab or Rwidget_focus, and for a text field above the
    /// on-screen keyboard (Rwindow_get_keyboard_area).
    let widgetScrollIntoView (widget: Raven.Types.Widget) : unit =
        if not ((widget.IsCurrent)) then
            ()
        else
            R.Rwidget_scroll_into_view(widget.Value)

    /// R_HORIZONTAL puts the panes side by side (default), R_VERTICAL stacks them.
    let splitterSetOrientation (splitter: Raven.Types.Widget) (orientation: Raven.Types.Orientation) : unit =
        if not ((splitter.IsCurrent)) then
            ()
        else
            R.Rsplitter_set_orientation(splitter.Value, enum<R.Orientation> (int orientation))

    let splitterSetMinPaneSize (splitter: Raven.Types.Widget) (size: float32) : unit =
        if not ((splitter.IsCurrent)) then
            ()
        else
            R.Rsplitter_set_min_pane_size(splitter.Value, size)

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
    let backgroundBlurCreate () : Result<Raven.Types.Widget, RavenError> =
        let raw_value = R.Rbackground_blur_create()
        if raw_value = R.R_INVALID_ID then
            Error (Raven.Error.lastOr "Rbackground_blur_create")
        else Ok (Raven.Types.Widget.FromRaw raw_value)

    let backgroundBlurSetStyle (blur: Raven.Types.Widget) (style: Raven.Types.BlurStyle) : unit =
        if not ((blur.IsCurrent)) then
            ()
        else
            R.Rbackground_blur_set_style(blur.Value, enum<R.BlurStyle> (int style))

    let backgroundBlurGetStyle (blur: Raven.Types.Widget) : Raven.Types.BlurStyle =
        if not ((blur.IsCurrent)) then
            enum<Raven.Types.BlurStyle> 0
        else
            let raw_value = R.Rbackground_blur_get_style(blur.Value)
            enum<Raven.Types.BlurStyle> (int raw_value)

    /// How far what is behind goes out of focus, in logical units:
    /// 4 softens, 20 hides the details, 60 leaves only colors. A negative
    /// value (the default) uses R_METRIC_BLUR_RADIUS of the theme.
    let backgroundBlurSetRadius (blur: Raven.Types.Widget) (radius: float32) : unit =
        if not ((blur.IsCurrent)) then
            ()
        else
            R.Rbackground_blur_set_radius(blur.Value, radius)

    let backgroundBlurGetRadius (blur: Raven.Types.Widget) : float32 =
        if not ((blur.IsCurrent)) then
            0.0f
        else
            let raw_value = R.Rbackground_blur_get_radius(blur.Value)
            raw_value

    /// Color laid over the blur; its alpha is how much of it. Without
    /// one, R_BLUR_PLAIN has none and the other styles take theirs from the
    /// theme (R_COLOR_PANEL).
    let backgroundBlurSetTint (blur: Raven.Types.Widget) (r: float32) (g: float32) (b: float32) (a: float32) : unit =
        if not ((blur.IsCurrent)) then
            ()
        else
            R.Rbackground_blur_set_tint(blur.Value, r, g, b, a)

    /// Removes the tint given with Rbackground_blur_set_tint.
    let backgroundBlurClearTint (blur: Raven.Types.Widget) : unit =
        if not ((blur.IsCurrent)) then
            ()
        else
            R.Rbackground_blur_clear_tint(blur.Value)

    /// Saturation of what is seen through: 1 = as it is, 0 = gray, 1.5 = vivid. Negative = the one of the style.
    let backgroundBlurSetSaturation (blur: Raven.Types.Widget) (saturation: float32) : unit =
        if not ((blur.IsCurrent)) then
            ()
        else
            R.Rbackground_blur_set_saturation(blur.Value, saturation)

    /// Fine grain over the blur, 0 = none .. 1. Negative = the one of the style.
    let backgroundBlurSetGrain (blur: Raven.Types.Widget) (grain: float32) : unit =
        if not ((blur.IsCurrent)) then
            ()
        else
            R.Rbackground_blur_set_grain(blur.Value, grain)

    let backgroundBlurSetCornerRadius (blur: Raven.Types.Widget) (top_left: float32) (top_right: float32) (bottom_right: float32) (bottom_left: float32) : unit =
        if not ((blur.IsCurrent)) then
            ()
        else
            R.Rbackground_blur_set_corner_radius(blur.Value, top_left, top_right, bottom_right, bottom_left)

    /// Space between the edge and the child.
    let backgroundBlurSetPadding (blur: Raven.Types.Widget) (left: float32) (top: float32) (right: float32) (bottom: float32) : unit =
        if not ((blur.IsCurrent)) then
            ()
        else
            R.Rbackground_blur_set_padding(blur.Value, left, top, right, bottom)

    /// Soft shadow under the panel; blur 0 = none (default).
    let backgroundBlurSetShadow (blur: Raven.Types.Widget) (shadow_blur: float32) : unit =
        if not ((blur.IsCurrent)) then
            ()
        else
            R.Rbackground_blur_set_shadow(blur.Value, shadow_blur)

    let switcherSetIndex (switcher: Raven.Types.Widget) (index: int) : unit =
        if not ((switcher.IsCurrent)) then
            ()
        else
            R.Rswitcher_set_index(switcher.Value, index)

    let switcherGetIndex (switcher: Raven.Types.Widget) : int =
        if not ((switcher.IsCurrent)) then
            0
        else
            let raw_value = R.Rswitcher_get_index(switcher.Value)
            raw_value

    /// Adds a page. Same as Rwidget_add_child followed by Rslot_set_title.
    /// Returns: The index of the new tab, or -1.
    let tabViewAddTab (tab_view: Raven.Types.Widget) (title: string) (content: Raven.Types.Widget) : int =
        if not ((tab_view.IsCurrent) && (content.IsCurrent)) then
            0
        else
            let raw_value = R.Rtab_view_add_tab(tab_view.Value, title, content.Value)
            raw_value

    /// Documents mode: the major tabs of an application (the level,
    /// then one tab per open asset, as in Unreal): tabs on the left with an
    /// icon and a close button (a middle click closes too), shrinking when
    /// they do not fit, no slide between pages. XML: Documents="true".
    let tabViewSetDocuments (tab_view: Raven.Types.Widget) (documents: bool) : unit =
        if not ((tab_view.IsCurrent)) then
            ()
        else
            R.Rtab_view_set_documents(tab_view.Value, (if documents then 1 else 0))

    /// Index of the tab of a page, -1 if none.
    let tabViewFindTab (tab_view: Raven.Types.Widget) (content: Raven.Types.Widget) : int =
        if not ((tab_view.IsCurrent) && (content.IsCurrent)) then
            0
        else
            let raw_value = R.Rtab_view_find_tab(tab_view.Value, content.Value)
            raw_value

    let tabViewSetTabTitle (tab_view: Raven.Types.Widget) (content: Raven.Types.Widget) (title: string) : unit =
        if not ((tab_view.IsCurrent) && (content.IsCurrent)) then
            ()
        else
            R.Rtab_view_set_tab_title(tab_view.Value, content.Value, title)

    /// Icon before the title (documents). R_INVALID_ID removes it; tint: a mask in the text color (always, for an SVG in currentColor). XML: Slot.Icon.
    let tabViewSetTabIcon (tab_view: Raven.Types.Widget) (content: Raven.Types.Widget) (texture: Raven.Types.Texture option) (u0: float32) (v0: float32) (u1: float32) (v1: float32) (tint: bool) : unit =
        if not ((tab_view.IsCurrent) && (content.IsCurrent) && ((match texture with None -> true | Some value -> value.IsCurrent))) then
            ()
        else
            R.Rtab_view_set_tab_icon(tab_view.Value, content.Value, (match texture with Some value -> value.Value | None -> R.R_INVALID_ID), u0, v0, u1, v1, (if tint then 1 else 0))

    /// R_FALSE: no close button (documents ; the level tab). Tabs can be closed by default.
    let tabViewSetTabClosable (tab_view: Raven.Types.Widget) (content: Raven.Types.Widget) (closable: bool) : unit =
        if not ((tab_view.IsCurrent) && (content.IsCurrent)) then
            ()
        else
            R.Rtab_view_set_tab_closable(tab_view.Value, content.Value, (if closable then 1 else 0))

    /// Shows the tab of a page (the changed callback is called).
    let tabViewShowTab (tab_view: Raven.Types.Widget) (content: Raven.Types.Widget) : unit =
        if not ((tab_view.IsCurrent) && (content.IsCurrent)) then
            ()
        else
            R.Rtab_view_show_tab(tab_view.Value, content.Value)

    let expanderSetTitle (expander: Raven.Types.Widget) (title: string) : unit =
        if not ((expander.IsCurrent)) then
            ()
        else
            R.Rexpander_set_title(expander.Value, title)

    let expanderGetTitle (expander: Raven.Types.Widget) : string =
        if not ((expander.IsCurrent)) then
            ""
        else
            let raw_value = R.Rexpander_get_title(expander.Value)
            Runtime.text raw_value

    let expanderSetExpanded (expander: Raven.Types.Widget) (expanded: bool) : unit =
        if not ((expander.IsCurrent)) then
            ()
        else
            R.Rexpander_set_expanded(expander.Value, (if expanded then 1 else 0))

    let expanderIsExpanded (expander: Raven.Types.Widget) : bool =
        if not ((expander.IsCurrent)) then
            false
        else
            let raw_value = R.Rexpander_is_expanded(expander.Value)
            (raw_value <> 0)

    /// Direction of every window: R_DIRECTION_AUTO (the default), _LTR or _RTL.
    let setLayoutDirection (direction: Raven.Types.Direction) : unit =
        R.Rset_layout_direction(enum<R.Direction> (int direction))

    /// The direction the windows use now: R_DIRECTION_LTR or _RTL.
    let getLayoutDirection () : Raven.Types.Direction =
        let raw_value = R.Rget_layout_direction()
        enum<Raven.Types.Direction> (int raw_value)

    /// Direction of a part of a window: R_DIRECTION_INHERIT, _LTR or _RTL.
    let widgetSetDirection (widget: Raven.Types.Widget) (direction: Raven.Types.Direction) : unit =
        if not ((widget.IsCurrent)) then
            ()
        else
            R.Rwidget_set_direction(widget.Value, enum<R.Direction> (int direction))

    /// The direction the widget is laid out in: R_DIRECTION_LTR or _RTL.
    let widgetGetDirection (widget: Raven.Types.Widget) : Raven.Types.Direction =
        if not ((widget.IsCurrent)) then
            enum<Raven.Types.Direction> 0
        else
            let raw_value = R.Rwidget_get_direction(widget.Value)
            enum<Raven.Types.Direction> (int raw_value)


module Controls =
    let buttonSetStyle = ControlsImpl.buttonSetStyle
    let buttonSetText = ControlsImpl.buttonSetText
    let checkboxGetText = ControlsImpl.checkboxGetText
    let checkboxIsChecked = ControlsImpl.checkboxIsChecked
    let colorPickerGetColor = ControlsImpl.colorPickerGetColor
    let colorPickerGetHex = ControlsImpl.colorPickerGetHex
    let comboBoxGetSelected = ControlsImpl.comboBoxGetSelected
    let comboBoxGetText = ControlsImpl.comboBoxGetText
    let datePickerGetText = ControlsImpl.datePickerGetText
    let labelCreate = ControlsImpl.labelCreate
    let labelGetText = ControlsImpl.labelGetText
    let labelSetText = ControlsImpl.labelSetText
    let progressBarSetValue = ControlsImpl.progressBarSetValue
    let sliderGetValue = ControlsImpl.sliderGetValue
    let sliderSetValue = ControlsImpl.sliderSetValue
    let spinBoxGetValue = ControlsImpl.spinBoxGetValue
    let tableAddRow = ControlsImpl.tableAddRow
    let tableGetCell = ControlsImpl.tableGetCell
    let tableGetRowCount = ControlsImpl.tableGetRowCount
    let tableGetSelected = ControlsImpl.tableGetSelected
    let textInputGetText = ControlsImpl.textInputGetText
    let toastClear = ControlsImpl.toastClear
    let toastShow = ControlsImpl.toastShow
    let treeItemDestroy = ControlsImpl.treeItemDestroy
    let treeItemGetText = ControlsImpl.treeItemGetText
    let treeViewClearItems = ControlsImpl.treeViewClearItems
    let treeViewGetSelectedItem = ControlsImpl.treeViewGetSelectedItem
    let windowClosePopups = ControlsImpl.windowClosePopups

    /// R_INVALID_ID uses the theme font.
    let labelSetFont (label: Raven.Types.Widget) (font: Raven.Types.Font option) : unit =
        if not ((label.IsCurrent) && ((match font with None -> true | Some value -> value.IsCurrent))) then
            ()
        else
            R.Rlabel_set_font(label.Value, (match font with Some value -> value.Value | None -> R.R_INVALID_ID))

    /// Font size in logical units. 0 uses R_METRIC_FONT_SIZE.
    let labelSetTextSize (label: Raven.Types.Widget) (size: float32) : unit =
        if not ((label.IsCurrent)) then
            ()
        else
            R.Rlabel_set_text_size(label.Value, size)

    let labelSetTextAlign (label: Raven.Types.Widget) (align: Raven.Types.TextAlign) : unit =
        if not ((label.IsCurrent)) then
            ()
        else
            R.Rlabel_set_text_align(label.Value, enum<R.TextAlign> (int align))

    /// R_TRUE wraps the text on the width given by the parent.
    let labelSetWrap (label: Raven.Types.Widget) (wrap: bool) : unit =
        if not ((label.IsCurrent)) then
            ()
        else
            R.Rlabel_set_wrap(label.Value, (if wrap then 1 else 0))

    /// Text color (R_COLOR_TEXT of this widget).
    let labelSetColor (label: Raven.Types.Widget) (r: float32) (g: float32) (b: float32) (a: float32) : unit =
        if not ((label.IsCurrent)) then
            ()
        else
            R.Rlabel_set_color(label.Value, r, g, b, a)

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
    let labelSetMarkdown (label: Raven.Types.Widget) (enabled: bool) : unit =
        if not ((label.IsCurrent)) then
            ()
        else
            R.Rlabel_set_markdown(label.Value, (if enabled then 1 else 0))

    let labelGetMarkdown (label: Raven.Types.Widget) : bool =
        if not ((label.IsCurrent)) then
            false
        else
            let raw_value = R.Rlabel_get_markdown(label.Value)
            (raw_value <> 0)

    /// Markdown: draws the blocks of code whose language is "mermaid"
    /// as diagrams (on by default; see MERMAID VIEW in raven_tools.h). Off,
    /// they are shown as code. A diagram wider than the label is scaled down.
    let labelSetMermaid (label: Raven.Types.Widget) (enabled: bool) : unit =
        if not ((label.IsCurrent)) then
            ()
        else
            R.Rlabel_set_mermaid(label.Value, (if enabled then 1 else 0))

    let labelGetMermaid (label: Raven.Types.Widget) : bool =
        if not ((label.IsCurrent)) then
            false
        else
            let raw_value = R.Rlabel_get_mermaid(label.Value)
            (raw_value <> 0)

    /// Markdown: shows a floating copy button in the top-right corner
    /// of fenced code blocks (on by default; CodeCopy="false" in XML turns it
    /// off). Clicking it copies the raw code of the block to the clipboard.
    let labelSetCodeCopy (label: Raven.Types.Widget) (enabled: bool) : unit =
        if not ((label.IsCurrent)) then
            ()
        else
            R.Rlabel_set_code_copy(label.Value, (if enabled then 1 else 0))

    let labelGetCodeCopy (label: Raven.Types.Widget) : bool =
        if not ((label.IsCurrent)) then
            false
        else
            let raw_value = R.Rlabel_get_code_copy(label.Value)
            (raw_value <> 0)

    /// The text of a Markdown label without its marks, as a reader sees it. Valid until the next call.
    let labelGetPlainText (label: Raven.Types.Widget) : string =
        if not ((label.IsCurrent)) then
            ""
        else
            let raw_value = R.Rlabel_get_plain_text(label.Value)
            Runtime.text raw_value

    /// R_TRUE lets the user select the text of the label with the
    /// mouse, as on a web page (Selectable="true" in XML): drag to select, a
    /// double click selects a word, a triple click a paragraph, Shift + click
    /// extends the selection; then Ctrl+C (Cmd+C) copies it and Ctrl+A selects
    /// everything. A click elsewhere takes the selection away. Plain and
    /// Markdown labels alike: a copy of a Markdown label is its text without
    /// the marks, and its links are still clicked, not selected. The label
    /// takes the mouse (what holds it no longer receives the clicks on it) and
    /// the keyboard after a click; Tab passes it by. Default R_FALSE.
    let labelSetSelectable (label: Raven.Types.Widget) (selectable: bool) : unit =
        if not ((label.IsCurrent)) then
            ()
        else
            R.Rlabel_set_selectable(label.Value, (if selectable then 1 else 0))

    let labelGetSelectable (label: Raven.Types.Widget) : bool =
        if not ((label.IsCurrent)) then
            false
        else
            let raw_value = R.Rlabel_get_selectable(label.Value)
            (raw_value <> 0)

    /// The text selected, as Ctrl+C copies it ("" when nothing is). Valid until the next call.
    let labelGetSelectedText (label: Raven.Types.Widget) : string =
        if not ((label.IsCurrent)) then
            ""
        else
            let raw_value = R.Rlabel_get_selected_text(label.Value)
            Runtime.text raw_value

    /// Selects the whole text of a selectable label.
    let labelSelectAll (label: Raven.Types.Widget) : unit =
        if not ((label.IsCurrent)) then
            ()
        else
            R.Rlabel_select_all(label.Value)

    let labelClearSelection (label: Raven.Types.Widget) : unit =
        if not ((label.IsCurrent)) then
            ()
        else
            R.Rlabel_clear_selection(label.Value)

    /// Shortcut for Rwidget_create(R_WIDGET_BUTTON) + Rbutton_set_text.
    let buttonCreate (text: string) : Result<Raven.Types.Widget, RavenError> =
        let raw_value = R.Rbutton_create(text)
        if raw_value = R.R_INVALID_ID then
            Error (Raven.Error.lastOr "Rbutton_create")
        else Ok (Raven.Types.Widget.FromRaw raw_value)

    let checkboxCreate (text: string) : Result<Raven.Types.Widget, RavenError> =
        let raw_value = R.Rcheckbox_create(text)
        if raw_value = R.R_INVALID_ID then
            Error (Raven.Error.lastOr "Rcheckbox_create")
        else Ok (Raven.Types.Widget.FromRaw raw_value)

    let checkboxSetText (checkbox: Raven.Types.Widget) (text: string) : unit =
        if not ((checkbox.IsCurrent)) then
            ()
        else
            R.Rcheckbox_set_text(checkbox.Value, text)

    let checkboxSetChecked (checkbox: Raven.Types.Widget) (``checked``: bool) : unit =
        if not ((checkbox.IsCurrent)) then
            ()
        else
            R.Rcheckbox_set_checked(checkbox.Value, (if checked then 1 else 0))

    let checkboxSetStyle (checkbox: Raven.Types.Widget) (style: Raven.Types.CheckboxStyle) : unit =
        if not ((checkbox.IsCurrent)) then
            ()
        else
            R.Rcheckbox_set_style(checkbox.Value, enum<R.CheckboxStyle> (int style))

    let sliderSetRange (slider: Raven.Types.Widget) (minimum: float32) (maximum: float32) : unit =
        if not ((slider.IsCurrent)) then
            ()
        else
            R.Rslider_set_range(slider.Value, minimum, maximum)

    /// The range given with Rslider_set_range and the step (NULL for what is not wanted).
    let sliderGetRange (slider: Raven.Types.Widget) : float32 * float32 * float32 =
        if not ((slider.IsCurrent)) then
            (0.0f, 0.0f, 0.0f)
        else
            let mutable out_minimum = 0.0f
            let mutable out_maximum = 0.0f
            let mutable out_step = 0.0f
            R.Rslider_get_range(slider.Value, NativePtr.toNativeInt &&out_minimum, NativePtr.toNativeInt &&out_maximum, NativePtr.toNativeInt &&out_step)
            out_minimum, out_maximum, out_step

    /// Snaps the value to multiples of `step`. 0 = continuous (default).
    let sliderSetStep (slider: Raven.Types.Widget) (step: float32) : unit =
        if not ((slider.IsCurrent)) then
            ()
        else
            R.Rslider_set_step(slider.Value, step)

    let sliderSetOrientation (slider: Raven.Types.Widget) (orientation: Raven.Types.Orientation) : unit =
        if not ((slider.IsCurrent)) then
            ()
        else
            R.Rslider_set_orientation(slider.Value, enum<R.Orientation> (int orientation))

    let progressBarGetValue (progress_bar: Raven.Types.Widget) : float32 =
        if not ((progress_bar.IsCurrent)) then
            0.0f
        else
            let raw_value = R.Rprogress_bar_get_value(progress_bar.Value)
            raw_value

    let imageSetTexture (image: Raven.Types.Widget) (texture: Raven.Types.Texture option) : unit =
        if not ((image.IsCurrent) && ((match texture with None -> true | Some value -> value.IsCurrent))) then
            ()
        else
            R.Rimage_set_texture(image.Value, (match texture with Some value -> value.Value | None -> R.R_INVALID_ID))

    /// Color the image is multiplied by (white by default). An SVG in
    /// currentColor (Ricon_get, Rtexture_create_from_svg) is drawn in the color of
    /// the text around it until a tint is given; then in the tint. XML: Tint.
    let imageSetTintColor (image: Raven.Types.Widget) (r: float32) (g: float32) (b: float32) (a: float32) : unit =
        if not ((image.IsCurrent)) then
            ()
        else
            R.Rimage_set_tint_color(image.Value, r, g, b, a)

    /// R_TRUE: the image is tinted with the text color around it (white icons that follow the theme). XML: TintText.
    let imageSetTintText (image: Raven.Types.Widget) (enabled: bool) : unit =
        if not ((image.IsCurrent)) then
            ()
        else
            R.Rimage_set_tint_text(image.Value, (if enabled then 1 else 0))

    let imageSetStretch (image: Raven.Types.Widget) (stretch: Raven.Types.Stretch) : unit =
        if not ((image.IsCurrent)) then
            ()
        else
            R.Rimage_set_stretch(image.Value, enum<R.Stretch> (int stretch))

    /// Part of the texture to show, in UV coordinates. Default: 0, 0, 1, 1.
    let imageSetRegion (image: Raven.Types.Widget) (min_u: float32) (min_v: float32) (max_u: float32) (max_v: float32) : unit =
        if not ((image.IsCurrent)) then
            ()
        else
            R.Rimage_set_region(image.Value, min_u, min_v, max_u, max_v)

    let imageSetCornerRadius (image: Raven.Types.Widget) (radius: float32) : unit =
        if not ((image.IsCurrent)) then
            ()
        else
            R.Rimage_set_corner_radius(image.Value, radius)

    /// R_TRUE when the texture of the image is an animated GIF or APNG (two frames or more).
    let imageIsAnimated (image: Raven.Types.Widget) : bool =
        if not ((image.IsCurrent)) then
            false
        else
            let raw_value = R.Rimage_is_animated(image.Value)
            (raw_value <> 0)

    /// Returns: The frames of its animation; 1 for a still image, 0 without a texture.
    let imageGetFrameCount (image: Raven.Types.Widget) : int =
        if not ((image.IsCurrent)) then
            0
        else
            let raw_value = R.Rimage_get_frame_count(image.Value)
            raw_value

    /// Returns: The seconds one play of its animation lasts (0 for a still image).
    let imageGetDuration (image: Raven.Types.Widget) : float =
        if not ((image.IsCurrent)) then
            0.0
        else
            let raw_value = R.Rimage_get_duration(image.Value)
            raw_value

    /// Returns: The seconds a frame of its animation is shown (0 for a frame that does not exist).
    let imageGetFrameDelay (image: Raven.Types.Widget) (frame: int) : float =
        if not ((image.IsCurrent)) then
            0.0
        else
            let raw_value = R.Rimage_get_frame_delay(image.Value, frame)
            raw_value

    /// Plays the animation from the frame it is on (from the first
    /// again when it had finished). An Image plays as soon as it is given an
    /// animated texture, unless XML says Animate="false".
    let imagePlay (image: Raven.Types.Widget) : unit =
        if not ((image.IsCurrent)) then
            ()
        else
            R.Rimage_play(image.Value)

    /// Stops the animation on the frame it is on.
    let imagePause (image: Raven.Types.Widget) : unit =
        if not ((image.IsCurrent)) then
            ()
        else
            R.Rimage_pause(image.Value)

    /// Stops the animation and shows its first frame.
    let imageStop (image: Raven.Types.Widget) : unit =
        if not ((image.IsCurrent)) then
            ()
        else
            R.Rimage_stop(image.Value)

    let imageIsPlaying (image: Raven.Types.Widget) : bool =
        if not ((image.IsCurrent)) then
            false
        else
            let raw_value = R.Rimage_is_playing(image.Value)
            (raw_value <> 0)

    /// Shows a frame (from 0), playing on from it if it plays.
    let imageSetFrame (image: Raven.Types.Widget) (frame: int) : unit =
        if not ((image.IsCurrent)) then
            ()
        else
            R.Rimage_set_frame(image.Value, frame)

    let imageGetFrame (image: Raven.Types.Widget) : int =
        if not ((image.IsCurrent)) then
            0
        else
            let raw_value = R.Rimage_get_frame(image.Value)
            raw_value

    /// How many times the animation plays before it stops on its last
    /// frame: 0 forever, -1 what the file says (the default). XML: Loop
    /// (a number; also Forever, Once).
    let imageSetLoopCount (image: Raven.Types.Widget) (count: int) : unit =
        if not ((image.IsCurrent)) then
            ()
        else
            R.Rimage_set_loop_count(image.Value, count)

    /// Returns: The plays of the animation (0: forever), the file's unless it was set.
    let imageGetLoopCount (image: Raven.Types.Widget) : int =
        if not ((image.IsCurrent)) then
            0
        else
            let raw_value = R.Rimage_get_loop_count(image.Value)
            raw_value

    /// A LottieView with no animation; it plays the one it is given (Rlottie_view_load_file).
    let lottieViewCreate () : Result<Raven.Types.Widget, RavenError> =
        let raw_value = R.Rlottie_view_create()
        if raw_value = R.R_INVALID_ID then
            Error (Raven.Error.lastOr "Rlottie_view_create")
        else Ok (Raven.Types.Widget.FromRaw raw_value)

    /// Loads a Lottie file (.json) and plays it from its start unless
    /// autoplay is off. XML: Source (relative to the XML file).
    /// Returns: R_FALSE when it cannot be read or is not a Lottie animation (Rlottie_view_get_error); the view is then empty.
    let lottieViewLoadFile (view: Raven.Types.Widget) (path: string) : bool =
        if not ((view.IsCurrent)) then
            false
        else
            let raw_value = R.Rlottie_view_load_file(view.Value, path)
            (raw_value <> 0)

    /// R_TRUE when the view holds an animation.
    let lottieViewIsLoaded (view: Raven.Types.Widget) : bool =
        if not ((view.IsCurrent)) then
            false
        else
            let raw_value = R.Rlottie_view_is_loaded(view.Value)
            (raw_value <> 0)

    /// Returns: Why the last load failed (with the byte of the JSON where it went wrong), or "".
    let lottieViewGetError (view: Raven.Types.Widget) : string =
        if not ((view.IsCurrent)) then
            ""
        else
            let raw_value = R.Rlottie_view_get_error(view.Value)
            Runtime.text raw_value

    /// Returns: The name the file gives the animation ("nm"), or "".
    let lottieViewGetName (view: Raven.Types.Widget) : string =
        if not ((view.IsCurrent)) then
            ""
        else
            let raw_value = R.Rlottie_view_get_name(view.Value)
            Runtime.text raw_value

    /// Plays from the frame it is on (from the start of its segment again when it had completed).
    let lottieViewPlay (view: Raven.Types.Widget) : unit =
        if not ((view.IsCurrent)) then
            ()
        else
            R.Rlottie_view_play(view.Value)

    /// Stops on the frame it is on.
    let lottieViewPause (view: Raven.Types.Widget) : unit =
        if not ((view.IsCurrent)) then
            ()
        else
            R.Rlottie_view_pause(view.Value)

    /// Stops and goes back to the start of its segment (its end, played backwards).
    let lottieViewStop (view: Raven.Types.Widget) : unit =
        if not ((view.IsCurrent)) then
            ()
        else
            R.Rlottie_view_stop(view.Value)

    let lottieViewIsPlaying (view: Raven.Types.Widget) : bool =
        if not ((view.IsCurrent)) then
            false
        else
            let raw_value = R.Rlottie_view_is_playing(view.Value)
            (raw_value <> 0)

    /// R_FALSE: an animation loaded waits for Rlottie_view_play (default R_TRUE). XML: AutoPlay.
    let lottieViewSetAutoplay (view: Raven.Types.Widget) (autoplay: bool) : unit =
        if not ((view.IsCurrent)) then
            ()
        else
            R.Rlottie_view_set_autoplay(view.Value, (if autoplay then 1 else 0))

    /// Shows a frame (from 0 to Rlottie_view_get_frame_count; fractions allowed), playing on from it if it plays. XML: Frame.
    let lottieViewSetFrame (view: Raven.Types.Widget) (frame: float) : unit =
        if not ((view.IsCurrent)) then
            ()
        else
            R.Rlottie_view_set_frame(view.Value, frame)

    let lottieViewGetFrame (view: Raven.Types.Widget) : float =
        if not ((view.IsCurrent)) then
            0.0
        else
            let raw_value = R.Rlottie_view_get_frame(view.Value)
            raw_value

    /// Shows the frame at `progress` (0..1) of its segment. XML: Progress.
    let lottieViewSetProgress (view: Raven.Types.Widget) (progress: float) : unit =
        if not ((view.IsCurrent)) then
            ()
        else
            R.Rlottie_view_set_progress(view.Value, progress)

    let lottieViewGetProgress (view: Raven.Types.Widget) : float =
        if not ((view.IsCurrent)) then
            0.0
        else
            let raw_value = R.Rlottie_view_get_progress(view.Value)
            raw_value

    /// R_TRUE (the default): it starts its segment again when it reaches its end; R_FALSE: it stops there. XML: Loop.
    let lottieViewSetLoop (view: Raven.Types.Widget) (loop: bool) : unit =
        if not ((view.IsCurrent)) then
            ()
        else
            R.Rlottie_view_set_loop(view.Value, (if loop then 1 else 0))

    let lottieViewGetLoop (view: Raven.Types.Widget) : bool =
        if not ((view.IsCurrent)) then
            false
        else
            let raw_value = R.Rlottie_view_get_loop(view.Value)
            (raw_value <> 0)

    /// Speed of the playback (1: as the file says, 2: twice as fast, negative: backwards). XML: Speed.
    let lottieViewSetSpeed (view: Raven.Types.Widget) (speed: float32) : unit =
        if not ((view.IsCurrent)) then
            ()
        else
            R.Rlottie_view_set_speed(view.Value, speed)

    let lottieViewGetSpeed (view: Raven.Types.Widget) : float32 =
        if not ((view.IsCurrent)) then
            0.0f
        else
            let raw_value = R.Rlottie_view_get_speed(view.Value)
            raw_value

    /// Plays only the frames from `from_frame` to `to_frame` (an intro,
    /// then a loop of its middle). `to_frame` &lt;= `from_frame` plays the whole
    /// animation again. XML: Segment="from, to".
    let lottieViewSetSegment (view: Raven.Types.Widget) (from_frame: float) (to_frame: float) : unit =
        if not ((view.IsCurrent)) then
            ()
        else
            R.Rlottie_view_set_segment(view.Value, from_frame, to_frame)

    let lottieViewGetSegment (view: Raven.Types.Widget) : float * float =
        if not ((view.IsCurrent)) then
            (0.0, 0.0)
        else
            let mutable out_from_frame = 0.0
            let mutable out_to_frame = 0.0
            R.Rlottie_view_get_segment(view.Value, NativePtr.toNativeInt &&out_from_frame, NativePtr.toNativeInt &&out_to_frame)
            out_from_frame, out_to_frame

    /// Returns: The frames of the animation (its end frame); 0 without an animation.
    let lottieViewGetFrameCount (view: Raven.Types.Widget) : float =
        if not ((view.IsCurrent)) then
            0.0
        else
            let raw_value = R.Rlottie_view_get_frame_count(view.Value)
            raw_value

    /// Returns: The frames per second of the animation.
    let lottieViewGetFrameRate (view: Raven.Types.Widget) : float32 =
        if not ((view.IsCurrent)) then
            0.0f
        else
            let raw_value = R.Rlottie_view_get_frame_rate(view.Value)
            raw_value

    /// Returns: The seconds one play of the whole animation lasts at speed 1.
    let lottieViewGetDuration (view: Raven.Types.Widget) : float =
        if not ((view.IsCurrent)) then
            0.0
        else
            let raw_value = R.Rlottie_view_get_duration(view.Value)
            raw_value

    /// The size of the animation, in its units (the size the view asks for unless it is given one).
    let lottieViewGetSize (view: Raven.Types.Widget) : float32 * float32 =
        if not ((view.IsCurrent)) then
            (0.0f, 0.0f)
        else
            let mutable out_width = 0.0f
            let mutable out_height = 0.0f
            R.Rlottie_view_get_size(view.Value, NativePtr.toNativeInt &&out_width, NativePtr.toNativeInt &&out_height)
            out_width, out_height

    /// How the animation fits the view (default R_STRETCH_FIT), as an Image. XML: Stretch.
    let lottieViewSetStretch (view: Raven.Types.Widget) (stretch: Raven.Types.Stretch) : unit =
        if not ((view.IsCurrent)) then
            ()
        else
            R.Rlottie_view_set_stretch(view.Value, enum<R.Stretch> (int stretch))

    let textInputSetText (text_input: Raven.Types.Widget) (text: string) : unit =
        if not ((text_input.IsCurrent)) then
            ()
        else
            R.Rtext_input_set_text(text_input.Value, text)

    /// Dimmed text shown while the input is empty.
    let textInputSetPlaceholder (text_input: Raven.Types.Widget) (text: string) : unit =
        if not ((text_input.IsCurrent)) then
            ()
        else
            R.Rtext_input_set_placeholder(text_input.Value, text)

    let textInputSetPassword (text_input: Raven.Types.Widget) (password: bool) : unit =
        if not ((text_input.IsCurrent)) then
            ()
        else
            R.Rtext_input_set_password(text_input.Value, (if password then 1 else 0))

    let textInputIsPassword (text_input: Raven.Types.Widget) : bool =
        if not ((text_input.IsCurrent)) then
            false
        else
            let raw_value = R.Rtext_input_is_password(text_input.Value)
            (raw_value <> 0)

    let textInputIsReadOnly (text_input: Raven.Types.Widget) : bool =
        if not ((text_input.IsCurrent)) then
            false
        else
            let raw_value = R.Rtext_input_is_read_only(text_input.Value)
            (raw_value <> 0)

    let textInputSetReadOnly (text_input: Raven.Types.Widget) (read_only: bool) : unit =
        if not ((text_input.IsCurrent)) then
            ()
        else
            R.Rtext_input_set_read_only(text_input.Value, (if read_only then 1 else 0))

    /// Maximum number of characters. 0 = no limit (default).
    let textInputSetMaxLength (text_input: Raven.Types.Widget) (max_length: int) : unit =
        if not ((text_input.IsCurrent)) then
            ()
        else
            R.Rtext_input_set_max_length(text_input.Value, max_length)

    let textInputSelectAll (text_input: Raven.Types.Widget) : unit =
        if not ((text_input.IsCurrent)) then
            ()
        else
            R.Rtext_input_select_all(text_input.Value)

    /// What it holds: picks the on-screen keyboard on mobile. Default: R_TEXT_INPUT_TYPE_TEXT.
    let textInputSetInputType (text_input: Raven.Types.Widget) (type_: Raven.Types.TextInputType) : unit =
        if not ((text_input.IsCurrent)) then
            ()
        else
            R.Rtext_input_set_input_type(text_input.Value, enum<R.TextInputType> (int type_))

    let textInputGetInputType (text_input: Raven.Types.Widget) : Raven.Types.TextInputType =
        if not ((text_input.IsCurrent)) then
            enum<Raven.Types.TextInputType> 0
        else
            let raw_value = R.Rtext_input_get_input_type(text_input.Value)
            enum<Raven.Types.TextInputType> (int raw_value)

    /// The return key of the on-screen keyboard (Done, Next, Search...). Default: R_RETURN_KEY_DEFAULT.
    let textInputSetReturnKey (text_input: Raven.Types.Widget) (key: Raven.Types.ReturnKey) : unit =
        if not ((text_input.IsCurrent)) then
            ()
        else
            R.Rtext_input_set_return_key(text_input.Value, enum<R.ReturnKey> (int key))

    let textInputGetReturnKey (text_input: Raven.Types.Widget) : Raven.Types.ReturnKey =
        if not ((text_input.IsCurrent)) then
            enum<Raven.Types.ReturnKey> 0
        else
            let raw_value = R.Rtext_input_get_return_key(text_input.Value)
            enum<Raven.Types.ReturnKey> (int raw_value)

    /// Underlines the misspelled words with a wavy line (R_COLOR_SPELLING);
    /// a right click on one offers corrections (see SPELL CHECKING). Off by
    /// default. A password is never checked.
    let textInputSetSpellCheck (text_input: Raven.Types.Widget) (enabled: bool) : unit =
        if not ((text_input.IsCurrent)) then
            ()
        else
            R.Rtext_input_set_spell_check(text_input.Value, (if enabled then 1 else 0))

    let textInputGetSpellCheck (text_input: Raven.Types.Widget) : bool =
        if not ((text_input.IsCurrent)) then
            false
        else
            let raw_value = R.Rtext_input_get_spell_check(text_input.Value)
            (raw_value <> 0)

    /// Language of the spell checking ("en_US", "fr"...). NULL: the default (Rspell_set_language).
    let textInputSetSpellLanguage (text_input: Raven.Types.Widget) (language: string option) : unit =
        if not ((text_input.IsCurrent)) then
            ()
        else
            R.Rtext_input_set_spell_language(text_input.Value, Option.toObj language)

    /// R_TRUE when the system has a spell checker that Raven can use.
    let spellIsSupported () : bool =
        let raw_value = R.Rspell_is_supported()
        (raw_value <> 0)

    /// The languages the checker has dictionaries for.
    let spellGetLanguageCount () : int =
        let raw_value = R.Rspell_get_language_count()
        raw_value

    let spellGetLanguageAt (index: int) : string option =
        let raw_value = R.Rspell_get_language_at(index)
        Runtime.textOption raw_value

    /// The language used when a widget or a call gives none. NULL
    /// follows the locale again.
    /// Returns: R_FALSE when the checker has no dictionary for it (the default
    /// of the system is then used).
    let spellSetLanguage (language: string option) : bool =
        let raw_value = R.Rspell_set_language(Option.toObj language)
        (raw_value <> 0)

    /// The code of the language used by default, as the checker names it; "" when there is no checker.
    let spellGetLanguage () : string =
        let raw_value = R.Rspell_get_language()
        Runtime.text raw_value

    /// Checks a text. `language` NULL: the default.
    /// Returns: The number of misspelled words, read with Rspell_get_misspelling.
    let spellCheck (text: string) (language: string option) : int =
        let raw_value = R.Rspell_check(text, Option.toObj language)
        raw_value

    /// A misspelled word found by the last Rspell_check: bytes [start, end) of its text.
    let spellGetMisspelling (index: int) : int * int * int =
        let mutable out_start = 0
        let mutable out_end = 0
        let raw_value = R.Rspell_get_misspelling(index, NativePtr.toNativeInt &&out_start, NativePtr.toNativeInt &&out_end)
        raw_value, out_start, out_end

    /// Returns: The number of corrections for a word (best first), read with Rspell_get_suggestion.
    let spellSuggest (word: string) (language: string) : int =
        let raw_value = R.Rspell_suggest(word, language)
        raw_value

    /// A correction found by the last Rspell_suggest; valid until the next call.
    let spellGetSuggestion (index: int) : string option =
        let raw_value = R.Rspell_get_suggestion(index)
        Runtime.textOption raw_value

    /// Adds a word to the dictionary of the user, which the system keeps (with Hunspell alone: for the session).
    let spellLearn (word: string) (language: string) : unit =
        R.Rspell_learn(word, language)

    /// The word is no longer a misspelling, in every language, until the application quits.
    let spellIgnore (word: string) : unit =
        R.Rspell_ignore(word)

    let spinBoxSetRange (spin_box: Raven.Types.Widget) (minimum: float) (maximum: float) : unit =
        if not ((spin_box.IsCurrent)) then
            ()
        else
            R.Rspin_box_set_range(spin_box.Value, minimum, maximum)

    let spinBoxSetValue (spin_box: Raven.Types.Widget) (value: float) : unit =
        if not ((spin_box.IsCurrent)) then
            ()
        else
            R.Rspin_box_set_value(spin_box.Value, value)

    /// The range and the step (NULL for what is not wanted).
    let spinBoxGetRange (spin_box: Raven.Types.Widget) : float * float * float =
        if not ((spin_box.IsCurrent)) then
            (0.0, 0.0, 0.0)
        else
            let mutable out_minimum = 0.0
            let mutable out_maximum = 0.0
            let mutable out_step = 0.0
            R.Rspin_box_get_range(spin_box.Value, NativePtr.toNativeInt &&out_minimum, NativePtr.toNativeInt &&out_maximum, NativePtr.toNativeInt &&out_step)
            out_minimum, out_maximum, out_step

    let spinBoxSetStep (spin_box: Raven.Types.Widget) (step: float) : unit =
        if not ((spin_box.IsCurrent)) then
            ()
        else
            R.Rspin_box_set_step(spin_box.Value, step)

    /// Digits shown after the decimal point. Default: 2.
    let spinBoxSetDecimals (spin_box: Raven.Types.Widget) (decimals: int) : unit =
        if not ((spin_box.IsCurrent)) then
            ()
        else
            R.Rspin_box_set_decimals(spin_box.Value, decimals)

    /// Step buttons in the looks of Raven too: a down button at the left
    /// end and an up button at the right end, the value between them (XML
    /// `Buttons="True"`). A click steps once; holding a button repeats its step.
    /// The platform looks (Windows, GNOME, macOS) always draw their own buttons.
    /// Default: R_FALSE (drag to scrub, arrows / wheel to step).
    let spinBoxSetButtons (spin_box: Raven.Types.Widget) (buttons: bool) : unit =
        if not ((spin_box.IsCurrent)) then
            ()
        else
            R.Rspin_box_set_buttons(spin_box.Value, (if buttons then 1 else 0))

    let spinBoxGetButtons (spin_box: Raven.Types.Widget) : bool =
        if not ((spin_box.IsCurrent)) then
            false
        else
            let raw_value = R.Rspin_box_get_buttons(spin_box.Value)
            (raw_value <> 0)

    /// Returns: The index of the new item.
    let comboBoxAddItem (combo_box: Raven.Types.Widget) (text: string) : int =
        if not ((combo_box.IsCurrent)) then
            0
        else
            let raw_value = R.Rcombo_box_add_item(combo_box.Value, text)
            raw_value

    let comboBoxClearItems (combo_box: Raven.Types.Widget) : unit =
        if not ((combo_box.IsCurrent)) then
            ()
        else
            R.Rcombo_box_clear_items(combo_box.Value)

    let comboBoxGetItemCount (combo_box: Raven.Types.Widget) : int =
        if not ((combo_box.IsCurrent)) then
            0
        else
            let raw_value = R.Rcombo_box_get_item_count(combo_box.Value)
            raw_value

    let comboBoxGetItemText (combo_box: Raven.Types.Widget) (index: int) : string =
        if not ((combo_box.IsCurrent)) then
            ""
        else
            let raw_value = R.Rcombo_box_get_item_text(combo_box.Value, index)
            Runtime.text raw_value

    /// Selects an item. -1 selects nothing.
    let comboBoxSetSelected (combo_box: Raven.Types.Widget) (index: int) : unit =
        if not ((combo_box.IsCurrent)) then
            ()
        else
            R.Rcombo_box_set_selected(combo_box.Value, index)

    /// R_TRUE: the combo box is a text field with its list: the user
    /// may type a text that is not one of the items (Editable="true"). The text
    /// is Rcombo_box_get_text; choosing an item puts its text there. A typed
    /// text equal to an item selects it, any other selects nothing (-1).
    let comboBoxSetEditable (combo_box: Raven.Types.Widget) (editable: bool) : unit =
        if not ((combo_box.IsCurrent)) then
            ()
        else
            R.Rcombo_box_set_editable(combo_box.Value, (if editable then 1 else 0))

    let comboBoxIsEditable (combo_box: Raven.Types.Widget) : bool =
        if not ((combo_box.IsCurrent)) then
            false
        else
            let raw_value = R.Rcombo_box_is_editable(combo_box.Value)
            (raw_value <> 0)

    /// R_TRUE: typing in the combo box filters its list (Searchable="true"):
    /// the items that contain what was typed, without regard to case or
    /// accents ("zoe" finds "Zoë", "sao" finds "São Paulo"), or a row saying that nothing
    /// matches. Up and Down move in the list, Enter chooses, Escape closes it.
    /// A searchable combo box that is not editable comes back to the item
    /// chosen when nothing is.
    let comboBoxSetSearchable (combo_box: Raven.Types.Widget) (searchable: bool) : unit =
        if not ((combo_box.IsCurrent)) then
            ()
        else
            R.Rcombo_box_set_searchable(combo_box.Value, (if searchable then 1 else 0))

    let comboBoxIsSearchable (combo_box: Raven.Types.Widget) : bool =
        if not ((combo_box.IsCurrent)) then
            false
        else
            let raw_value = R.Rcombo_box_is_searchable(combo_box.Value)
            (raw_value <> 0)

    /// Editable combo box: sets the text of the field (the item equal to it is selected); otherwise selects the item with this text.
    let comboBoxSetText (combo_box: Raven.Types.Widget) (text: string) : unit =
        if not ((combo_box.IsCurrent)) then
            ()
        else
            R.Rcombo_box_set_text(combo_box.Value, text)

    /// Opens (R_TRUE) or closes the list.
    let comboBoxSetOpen (combo_box: Raven.Types.Widget) (open_: bool) : unit =
        if not ((combo_box.IsCurrent)) then
            ()
        else
            R.Rcombo_box_set_open(combo_box.Value, (if open_ then 1 else 0))

    let comboBoxIsOpen (combo_box: Raven.Types.Widget) : bool =
        if not ((combo_box.IsCurrent)) then
            false
        else
            let raw_value = R.Rcombo_box_is_open(combo_box.Value)
            (raw_value <> 0)

    /// R_HORIZONTAL draws a horizontal line (default).
    let separatorSetOrientation (separator: Raven.Types.Widget) (orientation: Raven.Types.Orientation) : unit =
        if not ((separator.IsCurrent)) then
            ()
        else
            R.Rseparator_set_orientation(separator.Value, enum<R.Orientation> (int orientation))

    /// Returns: The index of the new item.
    let listViewAddItem (list_view: Raven.Types.Widget) (text: string) : int =
        if not ((list_view.IsCurrent)) then
            0
        else
            let raw_value = R.Rlist_view_add_item(list_view.Value, text)
            raw_value

    let listViewSetItemText (list_view: Raven.Types.Widget) (index: int) (text: string) : unit =
        if not ((list_view.IsCurrent)) then
            ()
        else
            R.Rlist_view_set_item_text(list_view.Value, index, text)

    let listViewGetItemText (list_view: Raven.Types.Widget) (index: int) : string =
        if not ((list_view.IsCurrent)) then
            ""
        else
            let raw_value = R.Rlist_view_get_item_text(list_view.Value, index)
            Runtime.text raw_value

    let listViewRemoveItem (list_view: Raven.Types.Widget) (index: int) : unit =
        if not ((list_view.IsCurrent)) then
            ()
        else
            R.Rlist_view_remove_item(list_view.Value, index)

    let listViewClearItems (list_view: Raven.Types.Widget) : unit =
        if not ((list_view.IsCurrent)) then
            ()
        else
            R.Rlist_view_clear_items(list_view.Value)

    let listViewGetItemCount (list_view: Raven.Types.Widget) : int =
        if not ((list_view.IsCurrent)) then
            0
        else
            let raw_value = R.Rlist_view_get_item_count(list_view.Value)
            raw_value

    /// Selects a row. -1 selects nothing.
    let listViewSetSelected (list_view: Raven.Types.Widget) (index: int) : unit =
        if not ((list_view.IsCurrent)) then
            ()
        else
            R.Rlist_view_set_selected(list_view.Value, index)

    let listViewGetSelected (list_view: Raven.Types.Widget) : int =
        if not ((list_view.IsCurrent)) then
            0
        else
            let raw_value = R.Rlist_view_get_selected(list_view.Value)
            raw_value

    let listViewScrollToItem (list_view: Raven.Types.Widget) (index: int) : unit =
        if not ((list_view.IsCurrent)) then
            ()
        else
            R.Rlist_view_scroll_to_item(list_view.Value, index)

    /// Adds an item.
    /// parent_item Item to add under, or R_INVALID_ID for a top-level item.
    /// Returns: The handle of the new item.
    let treeViewAddItem (tree_view: Raven.Types.Widget) (parent_item: Raven.Types.Widget option) (text: string) : Result<Raven.Types.Widget, RavenError> =
        if not ((tree_view.IsCurrent) && ((match parent_item with None -> true | Some value -> value.IsCurrent && Raven.Runtime.isTreeItemRaw value.Value))) then
            Error (Raven.Error.invalidHandle "Rtree_view_add_item")
        else
            let raw_value = R.Rtree_view_add_item(tree_view.Value, (match parent_item with Some value -> value.Value | None -> R.R_INVALID_ID), text)
            if raw_value = R.R_INVALID_ID then
                Error (Raven.Error.lastOr "Rtree_view_add_item")
            else Ok (Raven.Types.Widget.FromRaw raw_value)

    let treeItemIsValid (item: Raven.Types.Widget) : bool =
        if not (((item.IsCurrent && Raven.Runtime.isTreeItemRaw item.Value))) then
            false
        else
            let raw_value = R.Rtree_item_is_valid(item.Value)
            (raw_value <> 0)

    let treeItemSetText (item: Raven.Types.Widget) (text: string) : unit =
        if not (((item.IsCurrent && Raven.Runtime.isTreeItemRaw item.Value))) then
            ()
        else
            R.Rtree_item_set_text(item.Value, text)

    let treeItemSetExpanded (item: Raven.Types.Widget) (expanded: bool) : unit =
        if not (((item.IsCurrent && Raven.Runtime.isTreeItemRaw item.Value))) then
            ()
        else
            R.Rtree_item_set_expanded(item.Value, (if expanded then 1 else 0))

    let treeItemIsExpanded (item: Raven.Types.Widget) : bool =
        if not (((item.IsCurrent && Raven.Runtime.isTreeItemRaw item.Value))) then
            false
        else
            let raw_value = R.Rtree_item_is_expanded(item.Value)
            (raw_value <> 0)

    /// Top-level items of a tree.
    let treeViewGetItemCount (tree_view: Raven.Types.Widget) : int =
        if not ((tree_view.IsCurrent)) then
            0
        else
            let raw_value = R.Rtree_view_get_item_count(tree_view.Value)
            raw_value

    let treeViewGetItem (tree_view: Raven.Types.Widget) (index: int) : Raven.Types.Widget voption =
        if not ((tree_view.IsCurrent)) then
            ValueNone
        else
            let raw_value = R.Rtree_view_get_item(tree_view.Value, index)
            if raw_value = R.R_INVALID_ID then ValueNone
            else ValueSome (Raven.Types.Widget.FromRaw raw_value)

    /// Returns: The parent item, or R_INVALID_ID for a top-level item.
    let treeItemGetParent (item: Raven.Types.Widget) : Raven.Types.Widget voption =
        if not (((item.IsCurrent && Raven.Runtime.isTreeItemRaw item.Value))) then
            ValueNone
        else
            let raw_value = R.Rtree_item_get_parent(item.Value)
            if raw_value = R.R_INVALID_ID then ValueNone
            else ValueSome (Raven.Types.Widget.FromRaw raw_value)

    let treeItemGetChildCount (item: Raven.Types.Widget) : int =
        if not (((item.IsCurrent && Raven.Runtime.isTreeItemRaw item.Value))) then
            0
        else
            let raw_value = R.Rtree_item_get_child_count(item.Value)
            raw_value

    let treeItemGetChild (item: Raven.Types.Widget) (index: int) : Raven.Types.Widget voption =
        if not (((item.IsCurrent && Raven.Runtime.isTreeItemRaw item.Value))) then
            ValueNone
        else
            let raw_value = R.Rtree_item_get_child(item.Value, index)
            if raw_value = R.R_INVALID_ID then ValueNone
            else ValueSome (Raven.Types.Widget.FromRaw raw_value)

    /// Selects an item. R_INVALID_ID selects nothing.
    let treeViewSetSelectedItem (tree_view: Raven.Types.Widget) (item: Raven.Types.Widget option) : unit =
        if not ((tree_view.IsCurrent) && ((match item with None -> true | Some value -> value.IsCurrent && Raven.Runtime.isTreeItemRaw value.Value))) then
            ()
        else
            R.Rtree_view_set_selected_item(tree_view.Value, (match item with Some value -> value.Value | None -> R.R_INVALID_ID))

    /// Icon drawn before the text of the item (a region u0,v0,u1,v1 of the texture). R_INVALID_ID removes it.
    /// An SVG in currentColor (Ricon_get) takes the color of the text. XML: Icon on an Item.
    let treeItemSetIcon (item: Raven.Types.Widget) (texture: Raven.Types.Texture option) (u0: float32) (v0: float32) (u1: float32) (v1: float32) : unit =
        if not (((item.IsCurrent && Raven.Runtime.isTreeItemRaw item.Value)) && ((match texture with None -> true | Some value -> value.IsCurrent))) then
            ()
        else
            R.Rtree_item_set_icon(item.Value, (match texture with Some value -> value.Value | None -> R.R_INVALID_ID), u0, v0, u1, v1)

    /// Color of the text of the item; alpha 0 goes back to the theme.
    let treeItemSetTextColor (item: Raven.Types.Widget) (r: float32) (g: float32) (b: float32) (a: float32) : unit =
        if not (((item.IsCurrent && Raven.Runtime.isTreeItemRaw item.Value))) then
            ()
        else
            R.Rtree_item_set_text_color(item.Value, r, g, b, a)

    /// Several items can be selected: Ctrl + click adds or removes one,
    /// Shift + click selects a range. The selection callback receives the item
    /// clicked last (the primary one, Rtree_view_get_selected_item).
    let treeViewSetMultiSelect (tree_view: Raven.Types.Widget) (enabled: bool) : unit =
        if not ((tree_view.IsCurrent)) then
            ()
        else
            R.Rtree_view_set_multi_select(tree_view.Value, (if enabled then 1 else 0))

    let treeItemSetSelected (item: Raven.Types.Widget) (selected: bool) : unit =
        if not (((item.IsCurrent && Raven.Runtime.isTreeItemRaw item.Value))) then
            ()
        else
            R.Rtree_item_set_selected(item.Value, (if selected then 1 else 0))

    let treeItemIsSelected (item: Raven.Types.Widget) : bool =
        if not (((item.IsCurrent && Raven.Runtime.isTreeItemRaw item.Value))) then
            false
        else
            let raw_value = R.Rtree_item_is_selected(item.Value)
            (raw_value <> 0)

    let treeViewClearSelection (tree_view: Raven.Types.Widget) : unit =
        if not ((tree_view.IsCurrent)) then
            ()
        else
            R.Rtree_view_clear_selection(tree_view.Value)

    /// Selected items, top to bottom.
    let treeViewGetSelectionCount (tree_view: Raven.Types.Widget) : int =
        if not ((tree_view.IsCurrent)) then
            0
        else
            let raw_value = R.Rtree_view_get_selection_count(tree_view.Value)
            raw_value

    let treeViewGetSelection (tree_view: Raven.Types.Widget) (index: int) : Raven.Types.Widget voption =
        if not ((tree_view.IsCurrent)) then
            ValueNone
        else
            let raw_value = R.Rtree_view_get_selection(tree_view.Value, index)
            if raw_value = R.R_INVALID_ID then ValueNone
            else ValueSome (Raven.Types.Widget.FromRaw raw_value)

    let treeViewScrollToItem (tree_view: Raven.Types.Widget) (item: Raven.Types.Widget) : unit =
        if not ((tree_view.IsCurrent) && ((item.IsCurrent && Raven.Runtime.isTreeItemRaw item.Value))) then
            ()
        else
            R.Rtree_view_scroll_to_item(tree_view.Value, item.Value)

    /// Items can be dragged: the selection is given to Rdrag_begin with
    /// this type and, as data, the handles of the items in decimal separated
    /// by spaces. NULL: no drag (default).
    let treeViewSetDragType (tree_view: Raven.Types.Widget) (type_: string option) : unit =
        if not ((tree_view.IsCurrent)) then
            ()
        else
            R.Rtree_view_set_drag_type(tree_view.Value, Option.toObj type_)

    /// Item at a point relative to the tree (drop callbacks give local_x, local_y), or R_INVALID_ID.
    let treeViewGetItemAt (tree_view: Raven.Types.Widget) (local_x: float32) (local_y: float32) : Raven.Types.Widget voption =
        if not ((tree_view.IsCurrent)) then
            ValueNone
        else
            let raw_value = R.Rtree_view_get_item_at(tree_view.Value, local_x, local_y)
            if raw_value = R.R_INVALID_ID then ValueNone
            else ValueSome (Raven.Types.Widget.FromRaw raw_value)

    /// Highlights where a drop would go: an item, or the whole tree (`whole_tree`). R_INVALID_ID, 0 removes it.
    let treeViewSetDropHighlight (tree_view: Raven.Types.Widget) (item: Raven.Types.Widget option) (whole_tree: bool) : unit =
        if not ((tree_view.IsCurrent) && ((match item with None -> true | Some value -> value.IsCurrent && Raven.Runtime.isTreeItemRaw value.Value))) then
            ()
        else
            R.Rtree_view_set_drop_highlight(tree_view.Value, (match item with Some value -> value.Value | None -> R.R_INVALID_ID), (if whole_tree then 1 else 0))

    /// The menu bar of the system. On macOS, the first MenuBar of a
    /// window is shown in the bar at the top of the screen while the window is
    /// the active one, after the menu of the application (About, Hide, Quit);
    /// it then takes no room in the window. Its shortcuts are those of the
    /// system: R_MOD_SUPER is Command, R_MOD_CTRL is Control. Elsewhere it is
    /// drawn in the window. On by default; R_FALSE keeps it in the window
    /// everywhere. In XML: &lt;MenuBar Native="false"&gt;.
    let menuBarSetNative (menu_bar: Raven.Types.Widget) (native: bool) : unit =
        if not ((menu_bar.IsCurrent)) then
            ()
        else
            R.Rmenu_bar_set_native(menu_bar.Value, (if native then 1 else 0))

    /// Returns: R_TRUE while the menu bar is shown by the system instead of the window.
    let menuBarIsNative (menu_bar: Raven.Types.Widget) : bool =
        if not ((menu_bar.IsCurrent)) then
            false
        else
            let raw_value = R.Rmenu_bar_is_native(menu_bar.Value)
            (raw_value <> 0)

    /// Creates a menu inside a menu bar or as a sub-menu of another menu.
    let menuAddMenu (menu_bar_or_menu: Raven.Types.Widget) (title: string) : Result<Raven.Types.Widget, RavenError> =
        if not ((menu_bar_or_menu.IsCurrent)) then
            Error (Raven.Error.invalidHandle "Rmenu_add_menu")
        else
            let raw_value = R.Rmenu_add_menu(menu_bar_or_menu.Value, title)
            if raw_value = R.R_INVALID_ID then
                Error (Raven.Error.lastOr "Rmenu_add_menu")
            else Ok (Raven.Types.Widget.FromRaw raw_value)

    let menuSetTitle (menu: Raven.Types.Widget) (title: string) : unit =
        if not ((menu.IsCurrent)) then
            ()
        else
            R.Rmenu_set_title(menu.Value, title)

    let menuAddItem (menu: Raven.Types.Widget) (text: string) : Result<Raven.Types.Widget, RavenError> =
        if not ((menu.IsCurrent)) then
            Error (Raven.Error.invalidHandle "Rmenu_add_item")
        else
            let raw_value = R.Rmenu_add_item(menu.Value, text)
            if raw_value = R.R_INVALID_ID then
                Error (Raven.Error.lastOr "Rmenu_add_item")
            else Ok (Raven.Types.Widget.FromRaw raw_value)

    let menuAddSeparator (menu: Raven.Types.Widget) : Result<Raven.Types.Widget, RavenError> =
        if not ((menu.IsCurrent)) then
            Error (Raven.Error.invalidHandle "Rmenu_add_separator")
        else
            let raw_value = R.Rmenu_add_separator(menu.Value)
            if raw_value = R.R_INVALID_ID then
                Error (Raven.Error.lastOr "Rmenu_add_separator")
            else Ok (Raven.Types.Widget.FromRaw raw_value)

    /// A noninteractive caption row, skipped by keyboard navigation.
    let menuAddHeader (menu: Raven.Types.Widget) (text: string) : Result<Raven.Types.Widget, RavenError> =
        if not ((menu.IsCurrent)) then
            Error (Raven.Error.invalidHandle "Rmenu_add_header")
        else
            let raw_value = R.Rmenu_add_header(menu.Value, text)
            if raw_value = R.R_INVALID_ID then
                Error (Raven.Error.lastOr "Rmenu_add_header")
            else Ok (Raven.Types.Widget.FromRaw raw_value)

    /// A vertical divider between titles of an in-window MenuBar. Ignored by native macOS bars.
    let menuBarAddDivider (menu_bar: Raven.Types.Widget) : Result<Raven.Types.Widget, RavenError> =
        if not ((menu_bar.IsCurrent)) then
            Error (Raven.Error.invalidHandle "Rmenu_bar_add_divider")
        else
            let raw_value = R.Rmenu_bar_add_divider(menu_bar.Value)
            if raw_value = R.R_INVALID_ID then
                Error (Raven.Error.lastOr "Rmenu_bar_add_divider")
            else Ok (Raven.Types.Widget.FromRaw raw_value)

    /// Title color in an in-window bar; alpha 0 restores the theme. Ignored by native macOS bars.
    let menuSetTitleColor (menu: Raven.Types.Widget) (r: float32) (g: float32) (b: float32) (a: float32) : unit =
        if not ((menu.IsCurrent)) then
            ()
        else
            R.Rmenu_set_title_color(menu.Value, r, g, b, a)

    let menuItemSetText (item: Raven.Types.Widget) (text: string) : unit =
        if not ((item.IsCurrent)) then
            ()
        else
            R.Rmenu_item_set_text(item.Value, text)

    let menuItemGetText (item: Raven.Types.Widget) : string =
        if not ((item.IsCurrent)) then
            ""
        else
            let raw_value = R.Rmenu_item_get_text(item.Value)
            Runtime.text raw_value

    /// Shows a shortcut next to the item and triggers the item when the
    /// keys are pressed in the window of its menu bar.
    let menuItemSetShortcut (item: Raven.Types.Widget) (key: Raven.Types.Key) (modifiers: Raven.Types.Modifier) : unit =
        if not ((item.IsCurrent)) then
            ()
        else
            R.Rmenu_item_set_shortcut(item.Value, enum<R.Key> (int key), uint32 (int modifiers))

    /// Display-only shortcut hint; copied, never binds a key. Overrides
    /// the formatted shortcut without changing its binding. NULL restores the
    /// formatted shortcut; an empty string hides it. XML: ShortcutText.
    let menuItemSetShortcutText (item: Raven.Types.Widget) (text: string option) : unit =
        if not ((item.IsCurrent)) then
            ()
        else
            R.Rmenu_item_set_shortcut_text(item.Value, Option.toObj text)

    let menuItemSetCheckable (item: Raven.Types.Widget) (checkable: bool) : unit =
        if not ((item.IsCurrent)) then
            ()
        else
            R.Rmenu_item_set_checkable(item.Value, (if checkable then 1 else 0))

    let menuItemSetChecked (item: Raven.Types.Widget) (``checked``: bool) : unit =
        if not ((item.IsCurrent)) then
            ()
        else
            R.Rmenu_item_set_checked(item.Value, (if checked then 1 else 0))

    /// Icon drawn before the text of a menu item (after the check mark column).
    /// texture R_INVALID_ID removes it. u0, v0, u1, v1 : region of the texture.
    /// tint    R_TRUE: the texture is a mask drawn in the text color (monochrome icons).
    ///                An SVG in currentColor (Ricon_get) always is. XML: Icon.
    let menuItemSetIcon (item: Raven.Types.Widget) (texture: Raven.Types.Texture option) (u0: float32) (v0: float32) (u1: float32) (v1: float32) (tint: bool) : unit =
        if not ((item.IsCurrent) && ((match texture with None -> true | Some value -> value.IsCurrent))) then
            ()
        else
            R.Rmenu_item_set_icon(item.Value, (match texture with Some value -> value.Value | None -> R.R_INVALID_ID), u0, v0, u1, v1, (if tint then 1 else 0))

    let menuItemIsChecked (item: Raven.Types.Widget) : bool =
        if not ((item.IsCurrent)) then
            false
        else
            let raw_value = R.Rmenu_item_is_checked(item.Value)
            (raw_value <> 0)

    /// Opens a menu as a popup at a position of the window (logical units).
    let menuOpen (menu: Raven.Types.Widget) (window: Raven.Types.Window) (x: float32) (y: float32) : unit =
        if not ((menu.IsCurrent) && (window.IsCurrent)) then
            ()
        else
            R.Rmenu_open(menu.Value, window.Value, x, y)

    /// Draws the tiles again (their description changed, not their number).
    let tileViewRefresh (tile_view: Raven.Types.Widget) : unit =
        if not ((tile_view.IsCurrent)) then
            ()
        else
            R.Rtile_view_refresh(tile_view.Value)

    let tileViewGetCount (tile_view: Raven.Types.Widget) : int =
        if not ((tile_view.IsCurrent)) then
            0
        else
            let raw_value = R.Rtile_view_get_count(tile_view.Value)
            raw_value

    /// Size of a tile (its name included) and of its icon. Default 112 x 112, icon 64.
    let tileViewSetTileSize (tile_view: Raven.Types.Widget) (width: float32) (height: float32) (icon_size: float32) : unit =
        if not ((tile_view.IsCurrent)) then
            ()
        else
            R.Rtile_view_set_tile_size(tile_view.Value, width, height, icon_size)

    let tileViewSetEmptyText (tile_view: Raven.Types.Widget) (text: string) : unit =
        if not ((tile_view.IsCurrent)) then
            ()
        else
            R.Rtile_view_set_empty_text(tile_view.Value, text)

    /// Layout="Rows": width of the box the icon is drawn in (its height is the
    /// icon size), for icons that are not square; 0 = square (default). XML: IconWidth.
    let tileViewSetIconWidth (tile_view: Raven.Types.Widget) (width: float32) : unit =
        if not ((tile_view.IsCurrent)) then
            ()
        else
            R.Rtile_view_set_icon_width(tile_view.Value, width)

    let tileViewGetSectionCount (tile_view: Raven.Types.Widget) : int =
        if not ((tile_view.IsCurrent)) then
            0
        else
            let raw_value = R.Rtile_view_get_section_count(tile_view.Value)
            raw_value

    /// The section of a tile, or -1 (before the first section).
    let tileViewGetSectionOf (tile_view: Raven.Types.Widget) (index: int) : int =
        if not ((tile_view.IsCurrent)) then
            0
        else
            let raw_value = R.Rtile_view_get_section_of(tile_view.Value, index)
            raw_value

    /// Folds or unfolds a section (the toggled callback is not called).
    let tileViewSetSectionFolded (tile_view: Raven.Types.Widget) (section: int) (folded: bool) : unit =
        if not ((tile_view.IsCurrent)) then
            ()
        else
            R.Rtile_view_set_section_folded(tile_view.Value, section, (if folded then 1 else 0))

    let tileViewIsSectionFolded (tile_view: Raven.Types.Widget) (section: int) : bool =
        if not ((tile_view.IsCurrent)) then
            false
        else
            let raw_value = R.Rtile_view_is_section_folded(tile_view.Value, section)
            (raw_value <> 0)

    /// The section whose header is at a point relative to the widget, or -1.
    let tileViewGetSectionAt (tile_view: Raven.Types.Widget) (local_x: float32) (local_y: float32) : int =
        if not ((tile_view.IsCurrent)) then
            0
        else
            let raw_value = R.Rtile_view_get_section_at(tile_view.Value, local_x, local_y)
            raw_value

    let tileViewSetSelected (tile_view: Raven.Types.Widget) (index: int) (selected: bool) : unit =
        if not ((tile_view.IsCurrent)) then
            ()
        else
            R.Rtile_view_set_selected(tile_view.Value, index, (if selected then 1 else 0))

    let tileViewIsSelected (tile_view: Raven.Types.Widget) (index: int) : bool =
        if not ((tile_view.IsCurrent)) then
            false
        else
            let raw_value = R.Rtile_view_is_selected(tile_view.Value, index)
            (raw_value <> 0)

    let tileViewClearSelection (tile_view: Raven.Types.Widget) : unit =
        if not ((tile_view.IsCurrent)) then
            ()
        else
            R.Rtile_view_clear_selection(tile_view.Value)

    let tileViewSelectOnly (tile_view: Raven.Types.Widget) (index: int) : unit =
        if not ((tile_view.IsCurrent)) then
            ()
        else
            R.Rtile_view_select_only(tile_view.Value, index)

    /// The tile clicked last, or -1.
    let tileViewGetCurrent (tile_view: Raven.Types.Widget) : int =
        if not ((tile_view.IsCurrent)) then
            0
        else
            let raw_value = R.Rtile_view_get_current(tile_view.Value)
            raw_value

    let tileViewGetSelectionCount (tile_view: Raven.Types.Widget) : int =
        if not ((tile_view.IsCurrent)) then
            0
        else
            let raw_value = R.Rtile_view_get_selection_count(tile_view.Value)
            raw_value

    /// Index of the nth selected tile, in order.
    let tileViewGetSelection (tile_view: Raven.Types.Widget) (nth: int) : int =
        if not ((tile_view.IsCurrent)) then
            0
        else
            let raw_value = R.Rtile_view_get_selection(tile_view.Value, nth)
            raw_value

    let tileViewScrollTo (tile_view: Raven.Types.Widget) (index: int) : unit =
        if not ((tile_view.IsCurrent)) then
            ()
        else
            R.Rtile_view_scroll_to(tile_view.Value, index)

    /// Tile at a point relative to the widget (drop callbacks give local_x, local_y), or -1.
    let tileViewGetItemAt (tile_view: Raven.Types.Widget) (local_x: float32) (local_y: float32) : int =
        if not ((tile_view.IsCurrent)) then
            0
        else
            let raw_value = R.Rtile_view_get_item_at(tile_view.Value, local_x, local_y)
            raw_value

    /// Highlights the tile a drop would go to; -1 removes it.
    let tileViewSetDropHighlight (tile_view: Raven.Types.Widget) (index: int) : unit =
        if not ((tile_view.IsCurrent)) then
            ()
        else
            R.Rtile_view_set_drop_highlight(tile_view.Value, index)

    /// Tiles can be dragged: the selected tiles are given to Rdrag_begin
    /// with this type and, as data, their indices separated by spaces.
    let tileViewSetDragType (tile_view: Raven.Types.Widget) (type_: string) : unit =
        if not ((tile_view.IsCurrent)) then
            ()
        else
            R.Rtile_view_set_drag_type(tile_view.Value, type_)

    /// Adds a column.
    /// width Width in logical units; 0 or less gives the default (120).
    /// Returns: The index of the column. The stored rows get an empty cell in it.
    let tableAddColumn (table: Raven.Types.Widget) (header: string) (width: float32) : int =
        if not ((table.IsCurrent)) then
            0
        else
            let raw_value = R.Rtable_add_column(table.Value, header, width)
            raw_value

    let tableGetColumnCount (table: Raven.Types.Widget) : int =
        if not ((table.IsCurrent)) then
            0
        else
            let raw_value = R.Rtable_get_column_count(table.Value)
            raw_value

    /// Removes the columns and the stored rows.
    let tableClearColumns (table: Raven.Types.Widget) : unit =
        if not ((table.IsCurrent)) then
            ()
        else
            R.Rtable_clear_columns(table.Value)

    let tableSetColumnHeader (table: Raven.Types.Widget) (column: int) (header: string) : unit =
        if not ((table.IsCurrent)) then
            ()
        else
            R.Rtable_set_column_header(table.Value, column, header)

    let tableGetColumnHeader (table: Raven.Types.Widget) (column: int) : string =
        if not ((table.IsCurrent)) then
            ""
        else
            let raw_value = R.Rtable_get_column_header(table.Value, column)
            Runtime.text raw_value

    let tableSetColumnWidth (table: Raven.Types.Widget) (column: int) (width: float32) : unit =
        if not ((table.IsCurrent)) then
            ()
        else
            R.Rtable_set_column_width(table.Value, column, width)

    /// The width the column has on screen (a filling column takes more than its width).
    let tableGetColumnWidth (table: Raven.Types.Widget) (column: int) : float32 =
        if not ((table.IsCurrent)) then
            0.0f
        else
            let raw_value = R.Rtable_get_column_width(table.Value, column)
            raw_value

    /// &gt; 0: the column takes this share of the room the others leave; 0: its width only.
    let tableSetColumnFill (table: Raven.Types.Widget) (column: int) (fill: float32) : unit =
        if not ((table.IsCurrent)) then
            ()
        else
            R.Rtable_set_column_fill(table.Value, column, fill)

    /// R_FALSE: a click on the header does not sort (default R_TRUE).
    let tableSetColumnSortable (table: Raven.Types.Widget) (column: int) (sortable: bool) : unit =
        if not ((table.IsCurrent)) then
            ()
        else
            R.Rtable_set_column_sortable(table.Value, column, (if sortable then 1 else 0))

    /// Where the texts sit in the cells: 0 left, 0.5 center, 1 right.
    let tableSetColumnAlign (table: Raven.Types.Widget) (column: int) (align: float32) : unit =
        if not ((table.IsCurrent)) then
            ()
        else
            R.Rtable_set_column_align(table.Value, column, align)

    let tableSetCell (table: Raven.Types.Widget) (row: int) (column: int) (text: string) : unit =
        if not ((table.IsCurrent)) then
            ()
        else
            R.Rtable_set_cell(table.Value, row, column, text)

    let tableRemoveRow (table: Raven.Types.Widget) (row: int) : unit =
        if not ((table.IsCurrent)) then
            ()
        else
            R.Rtable_remove_row(table.Value, row)

    let tableClearRows (table: Raven.Types.Widget) : unit =
        if not ((table.IsCurrent)) then
            ()
        else
            R.Rtable_clear_rows(table.Value)

    /// Stored rows: a fixed text color; column -1 colors the row; cells override it.
    /// Alpha 0 restores the inherited/theme color. A color from the cell color callback wins over it.
    let tableSetCellTextColor (table: Raven.Types.Widget) (row: int) (column: int) (r: float32) (g: float32) (b: float32) (a: float32) : unit =
        if not ((table.IsCurrent)) then
            ()
        else
            R.Rtable_set_cell_text_color(table.Value, row, column, r, g, b, a)

    /// Opt into Ctrl/Cmd toggles and Shift ranges; single selection is the default. Same as Rtable_set_selection_mode(MULTIPLE or SINGLE).
    let tableSetMultiSelect (table: Raven.Types.Widget) (enabled: bool) : unit =
        if not ((table.IsCurrent)) then
            ()
        else
            R.Rtable_set_multi_select(table.Value, (if enabled then 1 else 0))

    /// Single (default), multiple or no selection (SelectionMode="Multiple" in XML).
    /// Going to single keeps the selected row, going to none clears the selection.
    let tableSetSelectionMode (table: Raven.Types.Widget) (mode: Raven.Types.TableSelectionMode) : unit =
        if not ((table.IsCurrent)) then
            ()
        else
            R.Rtable_set_selection_mode(table.Value, enum<R.TableSelectionMode> (int mode))

    let tableGetSelectionMode (table: Raven.Types.Widget) : Raven.Types.TableSelectionMode =
        if not ((table.IsCurrent)) then
            enum<Raven.Types.TableSelectionMode> 0
        else
            let raw_value = R.Rtable_get_selection_mode(table.Value)
            enum<Raven.Types.TableSelectionMode> (int raw_value)

    let tableSetRowSelected (table: Raven.Types.Widget) (row: int) (selected: bool) : unit =
        if not ((table.IsCurrent)) then
            ()
        else
            R.Rtable_set_row_selected(table.Value, row, (if selected then 1 else 0))

    let tableIsRowSelected (table: Raven.Types.Widget) (row: int) : bool =
        if not ((table.IsCurrent)) then
            false
        else
            let raw_value = R.Rtable_is_row_selected(table.Value, row)
            (raw_value <> 0)

    /// Selects (`selected` R_TRUE) or deselects the rows first..last, both
    /// included, keeping the others: multiple selection only (in single
    /// selection, selecting a range selects `last`).
    let tableSelectRange (table: Raven.Types.Widget) (first: int) (last: int) (selected: bool) : unit =
        if not ((table.IsCurrent)) then
            ()
        else
            R.Rtable_select_range(table.Value, first, last, (if selected then 1 else 0))

    /// Multiple selection: selects every row (Ctrl/Cmd+A). Nothing in the other modes.
    let tableSelectAll (table: Raven.Types.Widget) : unit =
        if not ((table.IsCurrent)) then
            ()
        else
            R.Rtable_select_all(table.Value)

    let tableClearSelection (table: Raven.Types.Widget) : unit =
        if not ((table.IsCurrent)) then
            ()
        else
            R.Rtable_clear_selection(table.Value)

    let tableGetSelectionCount (table: Raven.Types.Widget) : int =
        if not ((table.IsCurrent)) then
            0
        else
            let raw_value = R.Rtable_get_selection_count(table.Value)
            raw_value

    /// Selected row at index, top to bottom; -1 outside the selection.
    let tableGetSelection (table: Raven.Types.Widget) (index: int) : int =
        if not ((table.IsCurrent)) then
            0
        else
            let raw_value = R.Rtable_get_selection(table.Value, index)
            raw_value

    /// The selection as runs of consecutive rows, top to bottom: the
    /// fast way to go through a large selection (select all of a million rows
    /// is one range).
    let tableGetSelectionRangeCount (table: Raven.Types.Widget) : int =
        if not ((table.IsCurrent)) then
            0
        else
            let raw_value = R.Rtable_get_selection_range_count(table.Value)
            raw_value

    /// The rows first..last (both included) of a range of the selection. Returns: R_FALSE outside the ranges.
    let tableGetSelectionRange (table: Raven.Types.Widget) (index: int) : bool * int * int =
        if not ((table.IsCurrent)) then
            (false, 0, 0)
        else
            let mutable out_first = 0
            let mutable out_last = 0
            let raw_value = R.Rtable_get_selection_range(table.Value, index, NativePtr.toNativeInt &&out_first, NativePtr.toNativeInt &&out_last)
            (raw_value <> 0), out_first, out_last

    /// Replaces the selection with one row. -1 selects nothing, including in multi-select mode.
    let tableSetSelected (table: Raven.Types.Widget) (row: int) : unit =
        if not ((table.IsCurrent)) then
            ()
        else
            R.Rtable_set_selected(table.Value, row)

    /// The row the keyboard is on: the selected row in single
    /// selection; in multiple selection the row last clicked or reached with
    /// the arrows, which Space toggles (it may be unselected). -1: none.
    let tableGetCurrentRow (table: Raven.Types.Widget) : int =
        if not ((table.IsCurrent)) then
            0
        else
            let raw_value = R.Rtable_get_current_row(table.Value)
            raw_value

    let tableScrollToRow (table: Raven.Types.Widget) (row: int) : unit =
        if not ((table.IsCurrent)) then
            ()
        else
            R.Rtable_scroll_to_row(table.Value, row)

    /// Sorts by a column (stored rows are moved); -1 shows no sorted column.
    let tableSort (table: Raven.Types.Widget) (column: int) (descending: bool) : unit =
        if not ((table.IsCurrent)) then
            ()
        else
            R.Rtable_sort(table.Value, column, (if descending then 1 else 0))

    let tableGetSortColumn (table: Raven.Types.Widget) : int =
        if not ((table.IsCurrent)) then
            0
        else
            let raw_value = R.Rtable_get_sort_column(table.Value)
            raw_value

    let tableIsSortDescending (table: Raven.Types.Widget) : bool =
        if not ((table.IsCurrent)) then
            false
        else
            let raw_value = R.Rtable_is_sort_descending(table.Value)
            (raw_value <> 0)

    let tableSetHeaderVisible (table: Raven.Types.Widget) (visible: bool) : unit =
        if not ((table.IsCurrent)) then
            ()
        else
            R.Rtable_set_header_visible(table.Value, (if visible then 1 else 0))

    let tableSetGridLines (table: Raven.Types.Widget) (visible: bool) : unit =
        if not ((table.IsCurrent)) then
            ()
        else
            R.Rtable_set_grid_lines(table.Value, (if visible then 1 else 0))

    /// Every other row a little darker.
    let tableSetStriped (table: Raven.Types.Widget) (striped: bool) : unit =
        if not ((table.IsCurrent)) then
            ()
        else
            R.Rtable_set_striped(table.Value, (if striped then 1 else 0))

    /// R_TRUE: the cells of the column are edited in place by the user (default R_FALSE).
    let tableSetColumnEditable (table: Raven.Types.Widget) (column: int) (editable: bool) : unit =
        if not ((table.IsCurrent)) then
            ()
        else
            R.Rtable_set_column_editable(table.Value, column, (if editable then 1 else 0))

    let tableIsColumnEditable (table: Raven.Types.Widget) (column: int) : bool =
        if not ((table.IsCurrent)) then
            false
        else
            let raw_value = R.Rtable_is_column_editable(table.Value, column)
            (raw_value <> 0)

    /// Opens the editor on a cell, its text selected, as F2 does (the
    /// row is selected and scrolled into view). Any column can be edited this
    /// way, editable or not. Returns: R_TRUE when the editor is open.
    let tableEditCell (table: Raven.Types.Widget) (row: int) (column: int) : bool =
        if not ((table.IsCurrent)) then
            false
        else
            let raw_value = R.Rtable_edit_cell(table.Value, row, column)
            (raw_value <> 0)

    let tableIsEditing (table: Raven.Types.Widget) : bool =
        if not ((table.IsCurrent)) then
            false
        else
            let raw_value = R.Rtable_is_editing(table.Value)
            (raw_value <> 0)

    /// Closes the editor: `commit` R_TRUE keeps the text (through the
    /// cell edited callback), R_FALSE forgets it. Returns: R_FALSE when the text
    /// was refused (the editor then stays open), R_TRUE otherwise.
    let tableEndEdit (table: Raven.Types.Widget) (commit: bool) : bool =
        if not ((table.IsCurrent)) then
            false
        else
            let raw_value = R.Rtable_end_edit(table.Value, (if commit then 1 else 0))
            (raw_value <> 0)

    /// The first `count` columns stay in place when the table scrolls
    /// sideways; a thin shadow marks where the others pass under them. 0 (the
    /// default): every column scrolls.
    let tableSetFrozenColumns (table: Raven.Types.Widget) (count: int) : unit =
        if not ((table.IsCurrent)) then
            ()
        else
            R.Rtable_set_frozen_columns(table.Value, count)

    let tableGetFrozenColumns (table: Raven.Types.Widget) : int =
        if not ((table.IsCurrent)) then
            0
        else
            let raw_value = R.Rtable_get_frozen_columns(table.Value)
            raw_value

    /// Text (default), check box or progress bar: how the cells of the
    /// column are drawn from their texts. A check column is made editable (the
    /// user toggles it; Rtable_set_column_editable(R_FALSE) after this shows it
    /// only) and centered. For anything else, a cell color callback and the
    /// texts are what the table offers: it draws no other widget in its cells.
    let tableSetColumnKind (table: Raven.Types.Widget) (column: int) (kind: Raven.Types.TableColumnKind) : unit =
        if not ((table.IsCurrent)) then
            ()
        else
            R.Rtable_set_column_kind(table.Value, column, enum<R.TableColumnKind> (int kind))

    let tableGetColumnKind (table: Raven.Types.Widget) (column: int) : Raven.Types.TableColumnKind =
        if not ((table.IsCurrent)) then
            enum<Raven.Types.TableColumnKind> 0
        else
            let raw_value = R.Rtable_get_column_kind(table.Value, column)
            enum<Raven.Types.TableColumnKind> (int raw_value)

    /// A cell of a check column: R_TRUE when its text is "1", "true" or "yes". Any cell can be asked.
    let tableIsCellChecked (table: Raven.Types.Widget) (row: int) (column: int) : bool =
        if not ((table.IsCurrent)) then
            false
        else
            let raw_value = R.Rtable_is_cell_checked(table.Value, row, column)
            (raw_value <> 0)

    /// Stored rows: writes "1" or "0" in the cell (no callback is called).
    let tableSetCellChecked (table: Raven.Types.Widget) (row: int) (column: int) (``checked``: bool) : unit =
        if not ((table.IsCurrent)) then
            ()
        else
            R.Rtable_set_cell_checked(table.Value, row, column, (if checked then 1 else 0))

    /// Adds a node at the end of the children of `parent` (0: the top
    /// level), with its cells separated by '|' as in Rtable_add_row (NULL:
    /// empty). Returns: The number naming the node (&gt; 0), or 0 on error.
    let treeTableAddNode (tree_table: Raven.Types.Widget) (parent: int) (cells: string option) : int =
        if not ((tree_table.IsCurrent)) then
            0
        else
            let raw_value = R.Rtree_table_add_node(tree_table.Value, parent, Option.toObj cells)
            raw_value

    /// Adds a node among the children of `parent` at `index` (from 0; -1 or past the end: last).
    let treeTableInsertNode (tree_table: Raven.Types.Widget) (parent: int) (index: int) (cells: string option) : int =
        if not ((tree_table.IsCurrent)) then
            0
        else
            let raw_value = R.Rtree_table_insert_node(tree_table.Value, parent, index, Option.toObj cells)
            raw_value

    /// Removes a node and every node under it.
    let treeTableRemoveNode (tree_table: Raven.Types.Widget) (node: int) : unit =
        if not ((tree_table.IsCurrent)) then
            ()
        else
            R.Rtree_table_remove_node(tree_table.Value, node)

    /// Moves a node, with its subtree, among the children of `parent` at
    /// `index` (-1: last). A node cannot go under itself. Returns: R_TRUE when moved.
    let treeTableMoveNode (tree_table: Raven.Types.Widget) (node: int) (parent: int) (index: int) : bool =
        if not ((tree_table.IsCurrent)) then
            false
        else
            let raw_value = R.Rtree_table_move_node(tree_table.Value, node, parent, index)
            (raw_value <> 0)

    /// R_TRUE for a node of the tree table (0, the root, included). Virtual: a node expanded or shown.
    let treeTableIsNodeValid (tree_table: Raven.Types.Widget) (node: int) : bool =
        if not ((tree_table.IsCurrent)) then
            false
        else
            let raw_value = R.Rtree_table_is_node_valid(tree_table.Value, node)
            (raw_value <> 0)

    /// Stored nodes, shown or not (the root not counted).
    let treeTableGetNodeCount (tree_table: Raven.Types.Widget) : int =
        if not ((tree_table.IsCurrent)) then
            0
        else
            let raw_value = R.Rtree_table_get_node_count(tree_table.Value)
            raw_value

    /// The parent of a node (0 at the top level), -1 for none. Virtual: of a node expanded or shown.
    let treeTableGetParent (tree_table: Raven.Types.Widget) (node: int) : int =
        if not ((tree_table.IsCurrent)) then
            0
        else
            let raw_value = R.Rtree_table_get_parent(tree_table.Value, node)
            raw_value

    /// Children of a node (0: the top-level nodes). Virtual: asks the application.
    let treeTableGetChildCount (tree_table: Raven.Types.Widget) (node: int) : int =
        if not ((tree_table.IsCurrent)) then
            0
        else
            let raw_value = R.Rtree_table_get_child_count(tree_table.Value, node)
            raw_value

    /// The child of a node at `index`, or 0. Virtual: asks the application.
    let treeTableGetChild (tree_table: Raven.Types.Widget) (node: int) (index: int) : int =
        if not ((tree_table.IsCurrent)) then
            0
        else
            let raw_value = R.Rtree_table_get_child(tree_table.Value, node, index)
            raw_value

    /// Level of a node: 0 at the top, -1 for none. Virtual: of a node expanded or shown.
    let treeTableGetDepth (tree_table: Raven.Types.Widget) (node: int) : int =
        if not ((tree_table.IsCurrent)) then
            0
        else
            let raw_value = R.Rtree_table_get_depth(tree_table.Value, node)
            raw_value

    /// The text of a cell of a stored node, shown or not.
    let treeTableSetNodeCell (tree_table: Raven.Types.Widget) (node: int) (column: int) (text: string) : unit =
        if not ((tree_table.IsCurrent)) then
            ()
        else
            R.Rtree_table_set_node_cell(tree_table.Value, node, column, text)

    /// The text of a cell of a node (virtual: asks the application). "" for none.
    let treeTableGetNodeCell (tree_table: Raven.Types.Widget) (node: int) (column: int) : string =
        if not ((tree_table.IsCurrent)) then
            ""
        else
            let raw_value = R.Rtree_table_get_node_cell(tree_table.Value, node, column)
            Runtime.text raw_value

    /// An icon before the text of the first column (Ricon_get("folder"), any texture), R_INVALID_ID for none.
    let treeTableSetNodeIcon (tree_table: Raven.Types.Widget) (node: int) (texture: Raven.Types.Texture option) : unit =
        if not ((tree_table.IsCurrent) && ((match texture with None -> true | Some value -> value.IsCurrent))) then
            ()
        else
            R.Rtree_table_set_node_icon(tree_table.Value, node, (match texture with Some value -> value.Value | None -> R.R_INVALID_ID))

    let treeTableGetNodeIcon (tree_table: Raven.Types.Widget) (node: int) : Raven.Types.Texture voption =
        if not ((tree_table.IsCurrent)) then
            ValueNone
        else
            let raw_value = R.Rtree_table_get_node_icon(tree_table.Value, node)
            if raw_value = R.R_INVALID_ID then ValueNone
            else ValueSome (Raven.Types.Texture.FromRaw raw_value)

    /// A stored node shows a chevron before it has children
    /// (HasChildren="true"): opening it calls the expanded callback, where the
    /// application adds them (now, or later when they are loaded).
    let treeTableSetNodeHasChildren (tree_table: Raven.Types.Widget) (node: int) (has_children: bool) : unit =
        if not ((tree_table.IsCurrent)) then
            ()
        else
            R.Rtree_table_set_node_has_children(tree_table.Value, node, (if has_children then 1 else 0))

    /// Opens or closes a node (a node inside a closed one keeps the state it is given).
    let treeTableSetExpanded (tree_table: Raven.Types.Widget) (node: int) (expanded: bool) : unit =
        if not ((tree_table.IsCurrent)) then
            ()
        else
            R.Rtree_table_set_expanded(tree_table.Value, node, (if expanded then 1 else 0))

    let treeTableIsExpanded (tree_table: Raven.Types.Widget) (node: int) : bool =
        if not ((tree_table.IsCurrent)) then
            false
        else
            let raw_value = R.Rtree_table_is_expanded(tree_table.Value, node)
            (raw_value <> 0)

    /// Opens a node and every node under it (0: the whole tree). Virtual: asks for every node under it.
    let treeTableExpandAll (tree_table: Raven.Types.Widget) (node: int) : unit =
        if not ((tree_table.IsCurrent)) then
            ()
        else
            R.Rtree_table_expand_all(tree_table.Value, node)

    /// Closes a node and every node under it (0: the whole tree).
    let treeTableCollapseAll (tree_table: Raven.Types.Widget) (node: int) : unit =
        if not ((tree_table.IsCurrent)) then
            ()
        else
            R.Rtree_table_collapse_all(tree_table.Value, node)

    /// The node shown at a row, 0 for none.
    let treeTableGetRowNode (tree_table: Raven.Types.Widget) (row: int) : int =
        if not ((tree_table.IsCurrent)) then
            0
        else
            let raw_value = R.Rtree_table_get_row_node(tree_table.Value, row)
            raw_value

    /// The row a node is shown at, -1 when it is inside a closed node (or does not exist).
    let treeTableGetNodeRow (tree_table: Raven.Types.Widget) (node: int) : int =
        if not ((tree_table.IsCurrent)) then
            0
        else
            let raw_value = R.Rtree_table_get_node_row(tree_table.Value, node)
            raw_value

    /// Opens the parents of a stored node and scrolls to it.
    let treeTableRevealNode (tree_table: Raven.Types.Widget) (node: int) : unit =
        if not ((tree_table.IsCurrent)) then
            ()
        else
            R.Rtree_table_reveal_node(tree_table.Value, node)

    /// Reveals a node and makes it the selection (0: none); the selection callback is not called.
    let treeTableSelectNode (tree_table: Raven.Types.Widget) (node: int) : unit =
        if not ((tree_table.IsCurrent)) then
            ()
        else
            R.Rtree_table_select_node(tree_table.Value, node)

    /// The node of the selected row (the last one clicked in multiple selection), 0 for none.
    let treeTableGetSelectedNode (tree_table: Raven.Types.Widget) : int =
        if not ((tree_table.IsCurrent)) then
            0
        else
            let raw_value = R.Rtree_table_get_selected_node(tree_table.Value)
            raw_value

    /// Virtual tree: the children of `node` changed (0: anything, after a
    /// sort for instance). Their counts are asked again; the nodes that were
    /// open stay open, found again by their numbers.
    let treeTableRefresh (tree_table: Raven.Types.Widget) (node: int) : unit =
        if not ((tree_table.IsCurrent)) then
            ()
        else
            R.Rtree_table_refresh(tree_table.Value, node)

    /// Vertical lines that join the children of a node (GuideLines="true").
    let treeTableSetGuideLines (tree_table: Raven.Types.Widget) (visible: bool) : unit =
        if not ((tree_table.IsCurrent)) then
            ()
        else
            R.Rtree_table_set_guide_lines(tree_table.Value, (if visible then 1 else 0))

    let treeTableGetGuideLines (tree_table: Raven.Types.Widget) : bool =
        if not ((tree_table.IsCurrent)) then
            false
        else
            let raw_value = R.Rtree_table_get_guide_lines(tree_table.Value)
            (raw_value <> 0)

    /// Typing the first letters of a name goes to it (TypeSearch, on by default).
    let treeTableSetTypeSearch (tree_table: Raven.Types.Widget) (enabled: bool) : unit =
        if not ((tree_table.IsCurrent)) then
            ()
        else
            R.Rtree_table_set_type_search(tree_table.Value, (if enabled then 1 else 0))

    /// Sets the date (today when the picker is created). An invalid date is refused.
    let datePickerSetDate (date_picker: Raven.Types.Widget) (year: int) (month: int) (day: int) : unit =
        if not ((date_picker.IsCurrent)) then
            ()
        else
            R.Rdate_picker_set_date(date_picker.Value, year, month, day)

    let datePickerGetDate (date_picker: Raven.Types.Widget) : int * int * int =
        if not ((date_picker.IsCurrent)) then
            (0, 0, 0)
        else
            let mutable out_year = 0
            let mutable out_month = 0
            let mutable out_day = 0
            R.Rdate_picker_get_date(date_picker.Value, NativePtr.toNativeInt &&out_year, NativePtr.toNativeInt &&out_month, NativePtr.toNativeInt &&out_day)
            out_year, out_month, out_day

    /// The earliest and the latest dates that can be chosen; 0 for year leaves that side open.
    let datePickerSetRange (date_picker: Raven.Types.Widget) (min_year: int) (min_month: int) (min_day: int) (max_year: int) (max_month: int) (max_day: int) : unit =
        if not ((date_picker.IsCurrent)) then
            ()
        else
            R.Rdate_picker_set_range(date_picker.Value, min_year, min_month, min_day, max_year, max_month, max_day)

    /// 0 = Sunday (default), 1 = Monday...
    let datePickerSetFirstDayOfWeek (date_picker: Raven.Types.Widget) (day: int) : unit =
        if not ((date_picker.IsCurrent)) then
            ()
        else
            R.Rdate_picker_set_first_day_of_week(date_picker.Value, day)

    /// How the field writes the date: YYYY, MM, M, DD, D, MMMM (the name
    /// of the month), MMM (its first three letters), dddd (the name of the day),
    /// ddd; anything else is kept. Default "YYYY-MM-DD"; "D MMMM YYYY" gives "3 November 2026".
    let datePickerSetFormat (date_picker: Raven.Types.Widget) (format: string) : unit =
        if not ((date_picker.IsCurrent)) then
            ()
        else
            R.Rdate_picker_set_format(date_picker.Value, format)

    /// Opens or closes the calendar.
    let datePickerSetOpen (date_picker: Raven.Types.Widget) (open_: bool) : unit =
        if not ((date_picker.IsCurrent)) then
            ()
        else
            R.Rdate_picker_set_open(date_picker.Value, (if open_ then 1 else 0))

    let datePickerIsOpen (date_picker: Raven.Types.Widget) : bool =
        if not ((date_picker.IsCurrent)) then
            false
        else
            let raw_value = R.Rdate_picker_is_open(date_picker.Value)
            (raw_value <> 0)

    /// The time zone of the date, for the instants below; NULL or "" (default): the zone of the system. TimeZone="..." in XML.
    let datePickerSetTimeZone (date_picker: Raven.Types.Widget) (zone: string option) : unit =
        if not ((date_picker.IsCurrent)) then
            ()
        else
            R.Rdate_picker_set_time_zone(date_picker.Value, Option.toObj zone)

    let datePickerGetTimeZone (date_picker: Raven.Types.Widget) : string =
        if not ((date_picker.IsCurrent)) then
            ""
        else
            let raw_value = R.Rdate_picker_get_time_zone(date_picker.Value)
            Runtime.text raw_value

    /// Shows the date an instant (seconds since 1970, UTC) has in the zone of the picker.
    let datePickerSetInstant (date_picker: Raven.Types.Widget) (utc: float) : unit =
        if not ((date_picker.IsCurrent)) then
            ()
        else
            R.Rdate_picker_set_instant(date_picker.Value, utc)

    /// The first instant of the date in the zone: its midnight (or, where the clocks skip midnight, the time they go to).
    let datePickerGetInstant (date_picker: Raven.Types.Widget) : float =
        if not ((date_picker.IsCurrent)) then
            0.0
        else
            let raw_value = R.Rdate_picker_get_instant(date_picker.Value)
            raw_value

    /// One date (default) or a range of two. In the range mode the field
    /// shows "first – last" in the Format of the picker (the placeholder while
    /// there is no range) and the calendar shows two months unless
    /// Rdate_picker_set_month_count says another number.
    let datePickerSetSelectionMode (date_picker: Raven.Types.Widget) (mode: Raven.Types.DateSelectionMode) : unit =
        if not ((date_picker.IsCurrent)) then
            ()
        else
            R.Rdate_picker_set_selection_mode(date_picker.Value, enum<R.DateSelectionMode> (int mode))

    let datePickerGetSelectionMode (date_picker: Raven.Types.Widget) : Raven.Types.DateSelectionMode =
        if not ((date_picker.IsCurrent)) then
            enum<Raven.Types.DateSelectionMode> 0
        else
            let raw_value = R.Rdate_picker_get_selection_mode(date_picker.Value)
            enum<Raven.Types.DateSelectionMode> (int raw_value)

    /// Sets the range (no callback is called): the ends are swapped if the
    /// first is the later, and kept inside the bounds of Rdate_picker_set_range.
    /// The date (Rdate_picker_get_date) becomes the first day. Selection="YYYY-MM-DD/YYYY-MM-DD" in XML.
    let datePickerSetSelection (date_picker: Raven.Types.Widget) (start_year: int) (start_month: int) (start_day: int) (end_year: int) (end_month: int) (end_day: int) : unit =
        if not ((date_picker.IsCurrent)) then
            ()
        else
            R.Rdate_picker_set_selection(date_picker.Value, start_year, start_month, start_day, end_year, end_month, end_day)

    /// The range, first and last day included; R_FALSE (and zeros) when there is none. Any pointer may be NULL.
    let datePickerGetSelection (date_picker: Raven.Types.Widget) : bool * int * int * int * int * int * int =
        if not ((date_picker.IsCurrent)) then
            (false, 0, 0, 0, 0, 0, 0)
        else
            let mutable out_start_year = 0
            let mutable out_start_month = 0
            let mutable out_start_day = 0
            let mutable out_end_year = 0
            let mutable out_end_month = 0
            let mutable out_end_day = 0
            let raw_value = R.Rdate_picker_get_selection(date_picker.Value, NativePtr.toNativeInt &&out_start_year, NativePtr.toNativeInt &&out_start_month, NativePtr.toNativeInt &&out_start_day, NativePtr.toNativeInt &&out_end_year, NativePtr.toNativeInt &&out_end_month, NativePtr.toNativeInt &&out_end_day)
            (raw_value <> 0), out_start_year, out_start_month, out_start_day, out_end_year, out_end_month, out_end_day

    /// No range any more: the field shows its placeholder.
    let datePickerClearSelection (date_picker: Raven.Types.Widget) : unit =
        if not ((date_picker.IsCurrent)) then
            ()
        else
            R.Rdate_picker_clear_selection(date_picker.Value)

    /// The range as instants of the time zone of the picker: the first
    /// instant of the first day, and the first instant of the day after the
    /// last one (an end excluded, so that the range holds its last day whole).
    /// R_FALSE (and zeros) when there is no range.
    let datePickerGetSelectionInstants (date_picker: Raven.Types.Widget) : bool * float * float =
        if not ((date_picker.IsCurrent)) then
            (false, 0.0, 0.0)
        else
            let mutable out_start_utc = 0.0
            let mutable out_end_utc = 0.0
            let raw_value = R.Rdate_picker_get_selection_instants(date_picker.Value, NativePtr.toNativeInt &&out_start_utc, NativePtr.toNativeInt &&out_end_utc)
            (raw_value <> 0), out_start_utc, out_end_utc

    /// The months the calendar shows side by side, 1 to 3; 0 (default): 2 for a range, 1 for a date. Months="2" in XML.
    let datePickerSetMonthCount (date_picker: Raven.Types.Widget) (months: int) : unit =
        if not ((date_picker.IsCurrent)) then
            ()
        else
            R.Rdate_picker_set_month_count(date_picker.Value, months)

    /// The months the calendar shows (the default resolved).
    let datePickerGetMonthCount (date_picker: Raven.Types.Widget) : int =
        if not ((date_picker.IsCurrent)) then
            0
        else
            let raw_value = R.Rdate_picker_get_month_count(date_picker.Value)
            raw_value

    /// The fewest and the most days a range chosen by the user can have,
    /// both ends counted (2 days = 1 night); 0: no limit. The days that would
    /// break them cannot be clicked as the second end. MinDays, MaxDays in XML.
    let datePickerSetSelectionLimits (date_picker: Raven.Types.Widget) (min_days: int) (max_days: int) : unit =
        if not ((date_picker.IsCurrent)) then
            ()
        else
            R.Rdate_picker_set_selection_limits(date_picker.Value, min_days, max_days)

    /// Shown, dimmed, while a range picker has no range; NULL: "Start date – End date" (Raven.DateRangePlaceholder).
    let datePickerSetPlaceholder (date_picker: Raven.Types.Widget) (text: string option) : unit =
        if not ((date_picker.IsCurrent)) then
            ()
        else
            R.Rdate_picker_set_placeholder(date_picker.Value, Option.toObj text)

    /// Adds a preset to the column at the left of the calendar: a click
    /// chooses its range at once. Presets="Today|Yesterday|Last7Days|Last30Days|ThisMonth|LastMonth"
    /// in XML adds those computed from the day they are used (their names: Raven.DatePresetToday...).
    let datePickerAddPreset (date_picker: Raven.Types.Widget) (label: string) (start_year: int) (start_month: int) (start_day: int) (end_year: int) (end_month: int) (end_day: int) : unit =
        if not ((date_picker.IsCurrent)) then
            ()
        else
            R.Rdate_picker_add_preset(date_picker.Value, label, start_year, start_month, start_day, end_year, end_month, end_day)

    let datePickerClearPresets (date_picker: Raven.Types.Widget) : unit =
        if not ((date_picker.IsCurrent)) then
            ()
        else
            R.Rdate_picker_clear_presets(date_picker.Value)

    let datePickerGetPresetCount (date_picker: Raven.Types.Widget) : int =
        if not ((date_picker.IsCurrent)) then
            0
        else
            let raw_value = R.Rdate_picker_get_preset_count(date_picker.Value)
            raw_value

    let timePickerSetTime (time_picker: Raven.Types.Widget) (hour: int) (minute: int) (second: int) : unit =
        if not ((time_picker.IsCurrent)) then
            ()
        else
            R.Rtime_picker_set_time(time_picker.Value, hour, minute, second)

    let timePickerGetTime (time_picker: Raven.Types.Widget) : int * int * int =
        if not ((time_picker.IsCurrent)) then
            (0, 0, 0)
        else
            let mutable out_hour = 0
            let mutable out_minute = 0
            let mutable out_second = 0
            R.Rtime_picker_get_time(time_picker.Value, NativePtr.toNativeInt &&out_hour, NativePtr.toNativeInt &&out_minute, NativePtr.toNativeInt &&out_second)
            out_hour, out_minute, out_second

    let timePickerSetSecondsVisible (time_picker: Raven.Types.Widget) (visible: bool) : unit =
        if not ((time_picker.IsCurrent)) then
            ()
        else
            R.Rtime_picker_set_seconds_visible(time_picker.Value, (if visible then 1 else 0))

    /// Step of the minutes for the arrows and the wheel (default 1).
    let timePickerSetMinuteStep (time_picker: Raven.Types.Widget) (step: int) : unit =
        if not ((time_picker.IsCurrent)) then
            ()
        else
            R.Rtime_picker_set_minute_step(time_picker.Value, step)

    /// 12 or 24 hours for this picker; R_CLOCK_AUTO (default): the clock of the locale. Clock="Auto|12|24" in XML.
    let timePickerSetClock (time_picker: Raven.Types.Widget) (clock: Raven.Types.Clock) : unit =
        if not ((time_picker.IsCurrent)) then
            ()
        else
            R.Rtime_picker_set_clock(time_picker.Value, enum<R.Clock> (int clock))

    let timePickerGetClock (time_picker: Raven.Types.Widget) : Raven.Types.Clock =
        if not ((time_picker.IsCurrent)) then
            enum<Raven.Types.Clock> 0
        else
            let raw_value = R.Rtime_picker_get_clock(time_picker.Value)
            enum<Raven.Types.Clock> (int raw_value)

    /// The time as the field shows it: "3:05 PM", "15:05", with the zone when it is shown (valid until the next call).
    let timePickerGetText (time_picker: Raven.Types.Widget) : string =
        if not ((time_picker.IsCurrent)) then
            ""
        else
            let raw_value = R.Rtime_picker_get_text(time_picker.Value)
            Runtime.text raw_value

    /// The time zone of the time ("America/New_York", see
    /// Rtimezone_is_valid); NULL or "" (default): the zone of the system. An
    /// unknown zone is refused. TimeZone="..." in XML.
    let timePickerSetTimeZone (time_picker: Raven.Types.Widget) (zone: string option) : unit =
        if not ((time_picker.IsCurrent)) then
            ()
        else
            R.Rtime_picker_set_time_zone(time_picker.Value, Option.toObj zone)

    /// The zone set, "" for none.
    let timePickerGetTimeZone (time_picker: Raven.Types.Widget) : string =
        if not ((time_picker.IsCurrent)) then
            ""
        else
            let raw_value = R.Rtime_picker_get_time_zone(time_picker.Value)
            Runtime.text raw_value

    /// Writes the zone after the time ("EST", "CET", "UTC+3"). ShowTimeZone="true" in XML.
    let timePickerSetTimeZoneVisible (time_picker: Raven.Types.Widget) (visible: bool) : unit =
        if not ((time_picker.IsCurrent)) then
            ()
        else
            R.Rtime_picker_set_time_zone_visible(time_picker.Value, (if visible then 1 else 0))

    /// The day of the time, for its zone (month 1 to 12); year 0: today (default). Date="YYYY-MM-DD" in XML.
    let timePickerSetDate (time_picker: Raven.Types.Widget) (year: int) (month: int) (day: int) : unit =
        if not ((time_picker.IsCurrent)) then
            ()
        else
            R.Rtime_picker_set_date(time_picker.Value, year, month, day)

    let timePickerGetDate (time_picker: Raven.Types.Widget) : int * int * int =
        if not ((time_picker.IsCurrent)) then
            (0, 0, 0)
        else
            let mutable out_year = 0
            let mutable out_month = 0
            let mutable out_day = 0
            R.Rtime_picker_get_date(time_picker.Value, NativePtr.toNativeInt &&out_year, NativePtr.toNativeInt &&out_month, NativePtr.toNativeInt &&out_day)
            out_year, out_month, out_day

    /// Shows an instant (seconds since 1970, UTC) in the zone of the picker: its day and its time.
    let timePickerSetInstant (time_picker: Raven.Types.Widget) (utc: float) : unit =
        if not ((time_picker.IsCurrent)) then
            ()
        else
            R.Rtime_picker_set_instant(time_picker.Value, utc)

    /// The instant the day and the time are in the zone. A time the
    /// clocks skipped is moved forward, a time they repeated is the first
    /// (see Rtimezone_from_local).
    let timePickerGetInstant (time_picker: Raven.Types.Widget) : float =
        if not ((time_picker.IsCurrent)) then
            0.0
        else
            let raw_value = R.Rtime_picker_get_instant(time_picker.Value)
            raw_value

    /// Same, with a kind of its own (the kind set by Rtoast_set_kind is left as it is).
    let toastShowKind (toast: Raven.Types.Widget) (text: string) (kind: Raven.Types.ToastKind) (seconds: float) : unit =
        if not ((toast.IsCurrent)) then
            ()
        else
            R.Rtoast_show_kind(toast.Value, text, enum<R.ToastKind> (int kind), seconds)

    /// Hides the newest message shown; the next one waiting comes.
    let toastHide (toast: Raven.Types.Widget) : unit =
        if not ((toast.IsCurrent)) then
            ()
        else
            R.Rtoast_hide(toast.Value)

    let toastIsShown (toast: Raven.Types.Widget) : bool =
        if not ((toast.IsCurrent)) then
            false
        else
            let raw_value = R.Rtoast_is_shown(toast.Value)
            (raw_value <> 0)

    /// Returns: The messages shown and waiting.
    let toastGetCount (toast: Raven.Types.Widget) : int =
        if not ((toast.IsCurrent)) then
            0
        else
            let raw_value = R.Rtoast_get_count(toast.Value)
            raw_value

    /// Returns: The newest message shown (the last one, once hidden; the clicked one in the action callback).
    let toastGetText (toast: Raven.Types.Widget) : string =
        if not ((toast.IsCurrent)) then
            ""
        else
            let raw_value = R.Rtoast_get_text(toast.Value)
            Runtime.text raw_value

    let toastSetQueue (toast: Raven.Types.Widget) (queue: Raven.Types.ToastQueue) : unit =
        if not ((toast.IsCurrent)) then
            ()
        else
            R.Rtoast_set_queue(toast.Value, enum<R.ToastQueue> (int queue))

    let toastGetQueue (toast: Raven.Types.Widget) : Raven.Types.ToastQueue =
        if not ((toast.IsCurrent)) then
            enum<Raven.Types.ToastQueue> 0
        else
            let raw_value = R.Rtoast_get_queue(toast.Value)
            enum<Raven.Types.ToastQueue> (int raw_value)

    /// How many messages a R_TOAST_STACK shows at once (default 3).
    let toastSetMaxVisible (toast: Raven.Types.Widget) (count: int) : unit =
        if not ((toast.IsCurrent)) then
            ()
        else
            R.Rtoast_set_max_visible(toast.Value, count)

    /// The kind of the next messages (and of the message shown, with R_TOAST_REPLACE).
    let toastSetKind (toast: Raven.Types.Widget) (kind: Raven.Types.ToastKind) : unit =
        if not ((toast.IsCurrent)) then
            ()
        else
            R.Rtoast_set_kind(toast.Value, enum<R.ToastKind> (int kind))

    /// A button at the end of the next messages ("Undo"); NULL or "" removes it.
    let toastSetActionText (toast: Raven.Types.Widget) (text: string option) : unit =
        if not ((toast.IsCurrent)) then
            ()
        else
            R.Rtoast_set_action_text(toast.Value, Option.toObj text)

    /// Replaces the items: their texts separated by '|'.
    let breadcrumbSetItems (breadcrumb: Raven.Types.Widget) (items: string) : unit =
        if not ((breadcrumb.IsCurrent)) then
            ()
        else
            R.Rbreadcrumb_set_items(breadcrumb.Value, items)

    /// Returns: The index of the new item, at the end.
    let breadcrumbAddItem (breadcrumb: Raven.Types.Widget) (text: string) : int =
        if not ((breadcrumb.IsCurrent)) then
            0
        else
            let raw_value = R.Rbreadcrumb_add_item(breadcrumb.Value, text)
            raw_value

    /// Keeps the first `count` items: Rbreadcrumb_truncate(b, index + 1) goes back to the item clicked.
    let breadcrumbTruncate (breadcrumb: Raven.Types.Widget) (count: int) : unit =
        if not ((breadcrumb.IsCurrent)) then
            ()
        else
            R.Rbreadcrumb_truncate(breadcrumb.Value, count)

    let breadcrumbGetItemCount (breadcrumb: Raven.Types.Widget) : int =
        if not ((breadcrumb.IsCurrent)) then
            0
        else
            let raw_value = R.Rbreadcrumb_get_item_count(breadcrumb.Value)
            raw_value

    let breadcrumbGetItemText (breadcrumb: Raven.Types.Widget) (index: int) : string =
        if not ((breadcrumb.IsCurrent)) then
            ""
        else
            let raw_value = R.Rbreadcrumb_get_item_text(breadcrumb.Value, index)
            Runtime.text raw_value

    /// The score, from 0 to the number of stars.
    let ratingSetValue (rating: Raven.Types.Widget) (value: float32) : unit =
        if not ((rating.IsCurrent)) then
            ()
        else
            R.Rrating_set_value(rating.Value, value)

    let ratingGetValue (rating: Raven.Types.Widget) : float32 =
        if not ((rating.IsCurrent)) then
            0.0f
        else
            let raw_value = R.Rrating_get_value(rating.Value)
            raw_value

    /// Number of stars (default 5, at most 20).
    let ratingSetMax (rating: Raven.Types.Widget) (max: int) : unit =
        if not ((rating.IsCurrent)) then
            ()
        else
            R.Rrating_set_max(rating.Value, max)

    let ratingGetMax (rating: Raven.Types.Widget) : int =
        if not ((rating.IsCurrent)) then
            0
        else
            let raw_value = R.Rrating_get_max(rating.Value)
            raw_value

    /// Half stars can be chosen (a whole star by default).
    let ratingSetAllowHalf (rating: Raven.Types.Widget) (allow: bool) : unit =
        if not ((rating.IsCurrent)) then
            ()
        else
            R.Rrating_set_allow_half(rating.Value, (if allow then 1 else 0))

    /// Shown only, the user cannot change it.
    let ratingSetReadOnly (rating: Raven.Types.Widget) (read_only: bool) : unit =
        if not ((rating.IsCurrent)) then
            ()
        else
            R.Rrating_set_read_only(rating.Value, (if read_only then 1 else 0))

    /// Size of a star (default 18).
    let ratingSetStarSize (rating: Raven.Types.Widget) (size: float32) : unit =
        if not ((rating.IsCurrent)) then
            ()
        else
            R.Rrating_set_star_size(rating.Value, size)

    let paginationSetPageCount (pagination: Raven.Types.Widget) (count: int) : unit =
        if not ((pagination.IsCurrent)) then
            ()
        else
            R.Rpagination_set_page_count(pagination.Value, count)

    let paginationGetPageCount (pagination: Raven.Types.Widget) : int =
        if not ((pagination.IsCurrent)) then
            0
        else
            let raw_value = R.Rpagination_get_page_count(pagination.Value)
            raw_value

    let paginationSetPage (pagination: Raven.Types.Widget) (page: int) : unit =
        if not ((pagination.IsCurrent)) then
            ()
        else
            R.Rpagination_set_page(pagination.Value, page)

    let paginationGetPage (pagination: Raven.Types.Widget) : int =
        if not ((pagination.IsCurrent)) then
            0
        else
            let raw_value = R.Rpagination_get_page(pagination.Value)
            raw_value

    /// Page numbers shown around the current one (default 1).
    let paginationSetSiblings (pagination: Raven.Types.Widget) (siblings: int) : unit =
        if not ((pagination.IsCurrent)) then
            ()
        else
            R.Rpagination_set_siblings(pagination.Value, siblings)

    let plotSetTitle (plot: Raven.Types.Widget) (title: string) : unit =
        if not ((plot.IsCurrent)) then
            ()
        else
            R.Rplot_set_title(plot.Value, title)

    let plotGetTitle (plot: Raven.Types.Widget) : string =
        if not ((plot.IsCurrent)) then
            ""
        else
            let raw_value = R.Rplot_get_title(plot.Value)
            Runtime.text raw_value

    /// Adds a series (its name in the legend; NULL or "": not in the legend). Returns its index.
    let plotAddSeries (plot: Raven.Types.Widget) (name: string option) : int =
        if not ((plot.IsCurrent)) then
            0
        else
            let raw_value = R.Rplot_add_series(plot.Value, Option.toObj name)
            raw_value

    let plotRemoveSeries (plot: Raven.Types.Widget) (series: int) : unit =
        if not ((plot.IsCurrent)) then
            ()
        else
            R.Rplot_remove_series(plot.Value, series)

    /// Removes every series and every drag line.
    let plotClear (plot: Raven.Types.Widget) : unit =
        if not ((plot.IsCurrent)) then
            ()
        else
            R.Rplot_clear(plot.Value)

    let plotGetSeriesCount (plot: Raven.Types.Widget) : int =
        if not ((plot.IsCurrent)) then
            0
        else
            let raw_value = R.Rplot_get_series_count(plot.Value)
            raw_value

    let plotSetSeriesName (plot: Raven.Types.Widget) (series: int) (name: string) : unit =
        if not ((plot.IsCurrent)) then
            ()
        else
            R.Rplot_set_series_name(plot.Value, series, name)

    let plotGetSeriesName (plot: Raven.Types.Widget) (series: int) : string =
        if not ((plot.IsCurrent)) then
            ""
        else
            let raw_value = R.Rplot_get_series_name(plot.Value, series)
            Runtime.text raw_value

    /// Adds one point after those of a series.
    let plotAddPoint (plot: Raven.Types.Widget) (series: int) (x: float) (y: float) : unit =
        if not ((plot.IsCurrent)) then
            ()
        else
            R.Rplot_add_point(plot.Value, series, x, y)

    let plotClearSeriesData (plot: Raven.Types.Widget) (series: int) : unit =
        if not ((plot.IsCurrent)) then
            ()
        else
            R.Rplot_clear_series_data(plot.Value, series)

    let plotGetPointCount (plot: Raven.Types.Widget) (series: int) : int =
        if not ((plot.IsCurrent)) then
            0
        else
            let raw_value = R.Rplot_get_point_count(plot.Value, series)
            raw_value

    /// One point of a series. Returns R_FALSE when there is no such point.
    let plotGetPoint (plot: Raven.Types.Widget) (series: int) (index: int) : bool * float * float =
        if not ((plot.IsCurrent)) then
            (false, 0.0, 0.0)
        else
            let mutable out_x = 0.0
            let mutable out_y = 0.0
            let raw_value = R.Rplot_get_point(plot.Value, series, index, NativePtr.toNativeInt &&out_x, NativePtr.toNativeInt &&out_y)
            (raw_value <> 0), out_x, out_y

    /// Keeps only the last `max` points of a series, for data that streams in (0: all of them, the default).
    let plotSetSeriesMaxPoints (plot: Raven.Types.Widget) (series: int) (max: int) : unit =
        if not ((plot.IsCurrent)) then
            ()
        else
            R.Rplot_set_series_max_points(plot.Value, series, max)

    /// The color of a series (by default the next one of a palette of ten).
    let plotSetSeriesColor (plot: Raven.Types.Widget) (series: int) (r: float32) (g: float32) (b: float32) (a: float32) : unit =
        if not ((plot.IsCurrent)) then
            ()
        else
            R.Rplot_set_series_color(plot.Value, series, r, g, b, a)

    /// How the line is drawn and how wide (default solid, 1.75; width 0 keeps the width).
    let plotSetSeriesLine (plot: Raven.Types.Widget) (series: int) (line: Raven.Types.PlotLine) (width: float32) : unit =
        if not ((plot.IsCurrent)) then
            ()
        else
            R.Rplot_set_series_line(plot.Value, series, enum<R.PlotLine> (int line), width)

    /// The mark on each point and its radius (default none, 4; size 0 keeps the size).
    let plotSetSeriesMarker (plot: Raven.Types.Widget) (series: int) (marker: Raven.Types.PlotMarker) (size: float32) : unit =
        if not ((plot.IsCurrent)) then
            ()
        else
            R.Rplot_set_series_marker(plot.Value, series, enum<R.PlotMarker> (int marker), size)

    /// Filled markers (the default) or only their outline.
    let plotSetSeriesMarkerFilled (plot: Raven.Types.Widget) (series: int) (filled: bool) : unit =
        if not ((plot.IsCurrent)) then
            ()
        else
            R.Rplot_set_series_marker_filled(plot.Value, series, (if filled then 1 else 0))

    /// Draws the line in steps: along at the height of a point, then up or down to the next.
    let plotSetSeriesStep (plot: Raven.Types.Widget) (series: int) (step: int) : unit =
        if not ((plot.IsCurrent)) then
            ()
        else
            R.Rplot_set_series_step(plot.Value, series, step)

    /// Shades the area between the line and zero, at this opacity (0: none, the default).
    let plotSetSeriesFill (plot: Raven.Types.Widget) (series: int) (opacity: float32) : unit =
        if not ((plot.IsCurrent)) then
            ()
        else
            R.Rplot_set_series_fill(plot.Value, series, opacity)

    /// The axes a series is drawn against: R_PLOT_X or R_PLOT_X2, R_PLOT_Y or R_PLOT_Y2.
    let plotSetSeriesAxes (plot: Raven.Types.Widget) (series: int) (x_axis: Raven.Types.PlotAxis) (y_axis: Raven.Types.PlotAxis) : unit =
        if not ((plot.IsCurrent)) then
            ()
        else
            R.Rplot_set_series_axes(plot.Value, series, enum<R.PlotAxis> (int x_axis), enum<R.PlotAxis> (int y_axis))

    /// Shows or hides a series (the user does it with a click on its name in the legend).
    let plotSetSeriesVisible (plot: Raven.Types.Widget) (series: int) (visible: bool) : unit =
        if not ((plot.IsCurrent)) then
            ()
        else
            R.Rplot_set_series_visible(plot.Value, series, (if visible then 1 else 0))

    let plotIsSeriesVisible (plot: Raven.Types.Widget) (series: int) : bool =
        if not ((plot.IsCurrent)) then
            false
        else
            let raw_value = R.Rplot_is_series_visible(plot.Value, series)
            (raw_value <> 0)

    /// The name written along an axis.
    let plotSetAxisLabel (plot: Raven.Types.Widget) (axis: Raven.Types.PlotAxis) (label: string) : unit =
        if not ((plot.IsCurrent)) then
            ()
        else
            R.Rplot_set_axis_label(plot.Value, enum<R.PlotAxis> (int axis), label)

    let plotGetAxisLabel (plot: Raven.Types.Widget) (axis: Raven.Types.PlotAxis) : string =
        if not ((plot.IsCurrent)) then
            ""
        else
            let raw_value = R.Rplot_get_axis_label(plot.Value, enum<R.PlotAxis> (int axis))
            Runtime.text raw_value

    let plotSetAxisScale (plot: Raven.Types.Widget) (axis: Raven.Types.PlotAxis) (scale: Raven.Types.PlotScale) : unit =
        if not ((plot.IsCurrent)) then
            ()
        else
            R.Rplot_set_axis_scale(plot.Value, enum<R.PlotAxis> (int axis), enum<R.PlotScale> (int scale))

    let plotGetAxisScale (plot: Raven.Types.Widget) (axis: Raven.Types.PlotAxis) : Raven.Types.PlotScale =
        if not ((plot.IsCurrent)) then
            enum<Raven.Types.PlotScale> 0
        else
            let raw_value = R.Rplot_get_axis_scale(plot.Value, enum<R.PlotAxis> (int axis))
            enum<Raven.Types.PlotScale> (int raw_value)

    /// R_PLOT_SCALE_SYMLOG: the axis is linear from -threshold to threshold (default 1).
    let plotSetAxisLinearThreshold (plot: Raven.Types.Widget) (axis: Raven.Types.PlotAxis) (threshold: float) : unit =
        if not ((plot.IsCurrent)) then
            ()
        else
            R.Rplot_set_axis_linear_threshold(plot.Value, enum<R.PlotAxis> (int axis), threshold)

    /// Shows this range of an axis; the axis then stops following the data.
    let plotSetAxisRange (plot: Raven.Types.Widget) (axis: Raven.Types.PlotAxis) (min: float) (max: float) : unit =
        if not ((plot.IsCurrent)) then
            ()
        else
            R.Rplot_set_axis_range(plot.Value, enum<R.PlotAxis> (int axis), min, max)

    /// The range an axis shows now (after the user moved or zoomed it).
    let plotGetAxisRange (plot: Raven.Types.Widget) (axis: Raven.Types.PlotAxis) : float * float =
        if not ((plot.IsCurrent)) then
            (0.0, 0.0)
        else
            let mutable out_min = 0.0
            let mutable out_max = 0.0
            R.Rplot_get_axis_range(plot.Value, enum<R.PlotAxis> (int axis), NativePtr.toNativeInt &&out_min, NativePtr.toNativeInt &&out_max)
            out_min, out_max

    /// The axis is fitted to the data whenever it changes (the default, until the view is moved; a double click turns it on again).
    let plotSetAxisAutoFit (plot: Raven.Types.Widget) (axis: Raven.Types.PlotAxis) (auto_fit: bool) : unit =
        if not ((plot.IsCurrent)) then
            ()
        else
            R.Rplot_set_axis_auto_fit(plot.Value, enum<R.PlotAxis> (int axis), (if auto_fit then 1 else 0))

    let plotIsAxisAutoFit (plot: Raven.Types.Widget) (axis: Raven.Types.PlotAxis) : bool =
        if not ((plot.IsCurrent)) then
            false
        else
            let raw_value = R.Rplot_is_axis_auto_fit(plot.Value, enum<R.PlotAxis> (int axis))
            (raw_value <> 0)

    /// How the labels of an axis are written: a printf format for one double ("%.1f s", "%g"), NULL: chosen from the ticks.
    let plotSetAxisFormat (plot: Raven.Types.Widget) (axis: Raven.Types.PlotAxis) (format: string option) : unit =
        if not ((plot.IsCurrent)) then
            ()
        else
            R.Rplot_set_axis_format(plot.Value, enum<R.PlotAxis> (int axis), Option.toObj format)

    /// 1: shown, 0: hidden, -1: R_PLOT_X and R_PLOT_Y always, the second axes when something uses them (the default).
    let plotSetAxisVisible (plot: Raven.Types.Widget) (axis: Raven.Types.PlotAxis) (visible: int) : unit =
        if not ((plot.IsCurrent)) then
            ()
        else
            R.Rplot_set_axis_visible(plot.Value, enum<R.PlotAxis> (int axis), visible)

    /// Lines across the data at the ticks of an axis (on for R_PLOT_X and R_PLOT_Y).
    let plotSetAxisGrid (plot: Raven.Types.Widget) (axis: Raven.Types.PlotAxis) (grid: bool) : unit =
        if not ((plot.IsCurrent)) then
            ()
        else
            R.Rplot_set_axis_grid(plot.Value, enum<R.PlotAxis> (int axis), (if grid then 1 else 0))

    /// The values grow the other way (to the left, or down).
    let plotSetAxisInverted (plot: Raven.Types.Widget) (axis: Raven.Types.PlotAxis) (inverted: bool) : unit =
        if not ((plot.IsCurrent)) then
            ()
        else
            R.Rplot_set_axis_inverted(plot.Value, enum<R.PlotAxis> (int axis), (if inverted then 1 else 0))

    /// The user cannot move or zoom this axis (the application still can).
    let plotSetAxisLocked (plot: Raven.Types.Widget) (axis: Raven.Types.PlotAxis) (locked: bool) : unit =
        if not ((plot.IsCurrent)) then
            ()
        else
            R.Rplot_set_axis_locked(plot.Value, enum<R.PlotAxis> (int axis), (if locked then 1 else 0))

    /// Fits every axis that is not locked to the data, and has them follow it again (what a double click does).
    let plotFit (plot: Raven.Types.Widget) : unit =
        if not ((plot.IsCurrent)) then
            ()
        else
            R.Rplot_fit(plot.Value)

    /// Where the legend is (default R_PLOT_LEGEND_TOP_RIGHT).
    let plotSetLegend (plot: Raven.Types.Widget) (legend: Raven.Types.PlotLegend) : unit =
        if not ((plot.IsCurrent)) then
            ()
        else
            R.Rplot_set_legend(plot.Value, enum<R.PlotLegend> (int legend))

    /// Lines across the data through the pointer.
    let plotSetCrosshair (plot: Raven.Types.Widget) (crosshair: bool) : unit =
        if not ((plot.IsCurrent)) then
            ()
        else
            R.Rplot_set_crosshair(plot.Value, (if crosshair then 1 else 0))

    /// The coordinates of the pointer in a corner of the data (on by default).
    let plotSetMouseText (plot: Raven.Types.Widget) (shown: bool) : unit =
        if not ((plot.IsCurrent)) then
            ()
        else
            R.Rplot_set_mouse_text(plot.Value, (if shown then 1 else 0))

    /// The values of the point under the pointer, written next to it (on by default).
    let plotSetTooltips (plot: Raven.Types.Widget) (shown: bool) : unit =
        if not ((plot.IsCurrent)) then
            ()
        else
            R.Rplot_set_tooltips(plot.Value, (if shown then 1 else 0))

    /// Where the pointer is, in the units of R_PLOT_X and R_PLOT_Y. Returns R_TRUE when it is over the data.
    let plotGetMousePosition (plot: Raven.Types.Widget) : bool * float * float =
        if not ((plot.IsCurrent)) then
            (false, 0.0, 0.0)
        else
            let mutable out_x = 0.0
            let mutable out_y = 0.0
            let raw_value = R.Rplot_get_mouse_position(plot.Value, NativePtr.toNativeInt &&out_x, NativePtr.toNativeInt &&out_y)
            (raw_value <> 0), out_x, out_y

    /// Where a point of the data (R_PLOT_X, R_PLOT_Y) is in the widget, in logical units from its corner.
    let plotDataToPoint (plot: Raven.Types.Widget) (x: float) (y: float) : float32 * float32 =
        if not ((plot.IsCurrent)) then
            (0.0f, 0.0f)
        else
            let mutable out_point_x = 0.0f
            let mutable out_point_y = 0.0f
            R.Rplot_data_to_point(plot.Value, x, y, NativePtr.toNativeInt &&out_point_x, NativePtr.toNativeInt &&out_point_y)
            out_point_x, out_point_y

    /// The data (R_PLOT_X, R_PLOT_Y) at a point of the widget, in logical units from its corner.
    let plotPointToData (plot: Raven.Types.Widget) (point_x: float32) (point_y: float32) : float * float =
        if not ((plot.IsCurrent)) then
            (0.0, 0.0)
        else
            let mutable out_x = 0.0
            let mutable out_y = 0.0
            R.Rplot_point_to_data(plot.Value, point_x, point_y, NativePtr.toNativeInt &&out_x, NativePtr.toNativeInt &&out_y)
            out_x, out_y

    /// Adds a line across the data that the user drags: vertical at an X
    /// (axis R_PLOT_X or R_PLOT_X2), horizontal at a Y (R_PLOT_Y or R_PLOT_Y2).
    /// Its value is written on it, after `label` (may be NULL). Returns its index.
    let plotAddDragLine (plot: Raven.Types.Widget) (axis: Raven.Types.PlotAxis) (value: float) (label: string option) : int =
        if not ((plot.IsCurrent)) then
            0
        else
            let raw_value = R.Rplot_add_drag_line(plot.Value, enum<R.PlotAxis> (int axis), value, Option.toObj label)
            raw_value

    let plotRemoveDragLine (plot: Raven.Types.Widget) (line: int) : unit =
        if not ((plot.IsCurrent)) then
            ()
        else
            R.Rplot_remove_drag_line(plot.Value, line)

    let plotGetDragLineCount (plot: Raven.Types.Widget) : int =
        if not ((plot.IsCurrent)) then
            0
        else
            let raw_value = R.Rplot_get_drag_line_count(plot.Value)
            raw_value

    let plotSetDragLineValue (plot: Raven.Types.Widget) (line: int) (value: float) : unit =
        if not ((plot.IsCurrent)) then
            ()
        else
            R.Rplot_set_drag_line_value(plot.Value, line, value)

    let plotGetDragLineValue (plot: Raven.Types.Widget) (line: int) : float =
        if not ((plot.IsCurrent)) then
            0.0
        else
            let raw_value = R.Rplot_get_drag_line_value(plot.Value, line)
            raw_value

    /// The color of a drag line (by default the accent of the theme).
    let plotSetDragLineColor (plot: Raven.Types.Widget) (line: int) (r: float32) (g: float32) (b: float32) (a: float32) : unit =
        if not ((plot.IsCurrent)) then
            ()
        else
            R.Rplot_set_drag_line_color(plot.Value, line, r, g, b, a)

    /// A chart of a kind (Rwidget_create(R_WIDGET_CHART) makes a pie).
    let chartCreate (kind: Raven.Types.ChartKind) : Result<Raven.Types.Widget, RavenError> =
        let raw_value = R.Rchart_create(enum<R.ChartKind> (int kind))
        if raw_value = R.R_INVALID_ID then
            Error (Raven.Error.lastOr "Rchart_create")
        else Ok (Raven.Types.Widget.FromRaw raw_value)

    let chartSetKind (chart: Raven.Types.Widget) (kind: Raven.Types.ChartKind) : unit =
        if not ((chart.IsCurrent)) then
            ()
        else
            R.Rchart_set_kind(chart.Value, enum<R.ChartKind> (int kind))

    let chartGetKind (chart: Raven.Types.Widget) : Raven.Types.ChartKind =
        if not ((chart.IsCurrent)) then
            enum<Raven.Types.ChartKind> 0
        else
            let raw_value = R.Rchart_get_kind(chart.Value)
            enum<Raven.Types.ChartKind> (int raw_value)

    /// The title over a pie, a donut or a heatmap, under the value of a gauge (a sparkline only tells it to screen readers).
    let chartSetTitle (chart: Raven.Types.Widget) (title: string) : unit =
        if not ((chart.IsCurrent)) then
            ()
        else
            R.Rchart_set_title(chart.Value, title)

    let chartGetTitle (chart: Raven.Types.Widget) : string =
        if not ((chart.IsCurrent)) then
            ""
        else
            let raw_value = R.Rchart_get_title(chart.Value)
            Runtime.text raw_value

    /// How the values are written (the gauge, the middle of a donut, what
    /// the pointer shows): a printf format for one double with its unit, "%.0f%%",
    /// "$%.2f". NULL: whole numbers as they are, others with up to two decimals.
    let chartSetFormat (chart: Raven.Types.Widget) (format: string option) : unit =
        if not ((chart.IsCurrent)) then
            ()
        else
            R.Rchart_set_format(chart.Value, Option.toObj format)

    /// The color of the arc of a gauge outside any band, and of the line of a sparkline (default: the accent).
    let chartSetColor (chart: Raven.Types.Widget) (r: float32) (g: float32) (b: float32) (a: float32) : unit =
        if not ((chart.IsCurrent)) then
            ()
        else
            R.Rchart_set_color(chart.Value, r, g, b, a)

    /// The legend: the slices beside a pie or a donut, the scale of colors under a heatmap (shown by default).
    let chartSetLegend (chart: Raven.Types.Widget) (shown: bool) : unit =
        if not ((chart.IsCurrent)) then
            ()
        else
            R.Rchart_set_legend(chart.Value, (if shown then 1 else 0))

    /// Removes the slices, the bands, the grid and the values.
    let chartClear (chart: Raven.Types.Widget) : unit =
        if not ((chart.IsCurrent)) then
            ()
        else
            R.Rchart_clear(chart.Value)

    /// What is under the pointer: a slice, a point of a sparkline, or a
    /// cell of a heatmap as row * columns + column; -1 for nothing.
    let chartGetHovered (chart: Raven.Types.Widget) : int =
        if not ((chart.IsCurrent)) then
            0
        else
            let raw_value = R.Rchart_get_hovered(chart.Value)
            raw_value

    /// Adds a slice (a value of 0 or more). Returns its index, -1 when the value is not valid.
    let chartAddSlice (chart: Raven.Types.Widget) (label: string) (value: float) : int =
        if not ((chart.IsCurrent)) then
            0
        else
            let raw_value = R.Rchart_add_slice(chart.Value, label, value)
            raw_value

    let chartRemoveSlice (chart: Raven.Types.Widget) (slice: int) : unit =
        if not ((chart.IsCurrent)) then
            ()
        else
            R.Rchart_remove_slice(chart.Value, slice)

    let chartGetSliceCount (chart: Raven.Types.Widget) : int =
        if not ((chart.IsCurrent)) then
            0
        else
            let raw_value = R.Rchart_get_slice_count(chart.Value)
            raw_value

    let chartSetSliceValue (chart: Raven.Types.Widget) (slice: int) (value: float) : unit =
        if not ((chart.IsCurrent)) then
            ()
        else
            R.Rchart_set_slice_value(chart.Value, slice, value)

    let chartGetSliceValue (chart: Raven.Types.Widget) (slice: int) : float =
        if not ((chart.IsCurrent)) then
            0.0
        else
            let raw_value = R.Rchart_get_slice_value(chart.Value, slice)
            raw_value

    let chartSetSliceLabel (chart: Raven.Types.Widget) (slice: int) (label: string) : unit =
        if not ((chart.IsCurrent)) then
            ()
        else
            R.Rchart_set_slice_label(chart.Value, slice, label)

    let chartGetSliceLabel (chart: Raven.Types.Widget) (slice: int) : string =
        if not ((chart.IsCurrent)) then
            ""
        else
            let raw_value = R.Rchart_get_slice_label(chart.Value, slice)
            Runtime.text raw_value

    /// The color of a slice; an alpha of 0 gives it back its color of the palette.
    let chartSetSliceColor (chart: Raven.Types.Widget) (slice: int) (r: float32) (g: float32) (b: float32) (a: float32) : unit =
        if not ((chart.IsCurrent)) then
            ()
        else
            R.Rchart_set_slice_color(chart.Value, slice, r, g, b, a)

    /// The sum of the values of the slices.
    let chartGetTotal (chart: Raven.Types.Widget) : float =
        if not ((chart.IsCurrent)) then
            0.0
        else
            let raw_value = R.Rchart_get_total(chart.Value)
            raw_value

    /// The slice lifted as selected, or -1 for none (the user selects one with a click).
    let chartSetSelected (chart: Raven.Types.Widget) (slice: int) : unit =
        if not ((chart.IsCurrent)) then
            ()
        else
            R.Rchart_set_selected(chart.Value, slice)

    let chartGetSelected (chart: Raven.Types.Widget) : int =
        if not ((chart.IsCurrent)) then
            0
        else
            let raw_value = R.Rchart_get_selected(chart.Value)
            raw_value

    /// The hole of a donut, as a part of its radius, from 0.2 to 0.9 (default 0.62).
    let chartSetHole (chart: Raven.Types.Widget) (ratio: float32) : unit =
        if not ((chart.IsCurrent)) then
            ()
        else
            R.Rchart_set_hole(chart.Value, ratio)

    /// What the middle of a donut shows when the pointer is not over a
    /// slice: `text` in large (NULL or "": the total) over `caption` in small
    /// (NULL or "": none).
    let chartSetCenterText (chart: Raven.Types.Widget) (text: string option) (caption: string option) : unit =
        if not ((chart.IsCurrent)) then
            ()
        else
            R.Rchart_set_center_text(chart.Value, Option.toObj text, Option.toObj caption)

    /// The range of a gauge (default 0 to 100), and a fixed range for the
    /// colors of a heatmap and the height of a sparkline, which otherwise follow
    /// their values. min == max goes back to these defaults.
    let chartSetRange (chart: Raven.Types.Widget) (min: float) (max: float) : unit =
        if not ((chart.IsCurrent)) then
            ()
        else
            R.Rchart_set_range(chart.Value, min, max)

    /// The range in use now (a gauge's, or the one of the values of a heatmap or a sparkline).
    let chartGetRange (chart: Raven.Types.Widget) : float * float =
        if not ((chart.IsCurrent)) then
            (0.0, 0.0)
        else
            let mutable out_min = 0.0
            let mutable out_max = 0.0
            R.Rchart_get_range(chart.Value, NativePtr.toNativeInt &&out_min, NativePtr.toNativeInt &&out_max)
            out_min, out_max

    /// The value of a gauge, kept within its range when drawn.
    let chartSetValue (chart: Raven.Types.Widget) (value: float) : unit =
        if not ((chart.IsCurrent)) then
            ()
        else
            R.Rchart_set_value(chart.Value, value)

    let chartGetValue (chart: Raven.Types.Widget) : float =
        if not ((chart.IsCurrent)) then
            0.0
        else
            let raw_value = R.Rchart_get_value(chart.Value)
            raw_value

    /// Colors a part of the range of a gauge (an alpha of 0: the success,
    /// warning and danger colors of the theme, one after the other). The arc
    /// takes the color of the band its value is in. Returns the index of the band.
    let chartAddBand (chart: Raven.Types.Widget) (from: float) (to_: float) (r: float32) (g: float32) (b: float32) (a: float32) : int =
        if not ((chart.IsCurrent)) then
            0
        else
            let raw_value = R.Rchart_add_band(chart.Value, from, to_, r, g, b, a)
            raw_value

    let chartClearBands (chart: Raven.Types.Widget) : unit =
        if not ((chart.IsCurrent)) then
            ()
        else
            R.Rchart_clear_bands(chart.Value)

    let chartGetBandCount (chart: Raven.Types.Widget) : int =
        if not ((chart.IsCurrent)) then
            0
        else
            let raw_value = R.Rchart_get_band_count(chart.Value)
            raw_value

    let chartGetRowCount (chart: Raven.Types.Widget) : int =
        if not ((chart.IsCurrent)) then
            0
        else
            let raw_value = R.Rchart_get_row_count(chart.Value)
            raw_value

    let chartGetColumnCount (chart: Raven.Types.Widget) : int =
        if not ((chart.IsCurrent)) then
            0
        else
            let raw_value = R.Rchart_get_column_count(chart.Value)
            raw_value

    let chartSetCell (chart: Raven.Types.Widget) (row: int) (column: int) (value: float32) : unit =
        if not ((chart.IsCurrent)) then
            ()
        else
            R.Rchart_set_cell(chart.Value, row, column, value)

    let chartGetCell (chart: Raven.Types.Widget) (row: int) (column: int) : float32 =
        if not ((chart.IsCurrent)) then
            0.0f
        else
            let raw_value = R.Rchart_get_cell(chart.Value, row, column)
            raw_value

    /// The names of the rows, separated by '|': "Mon|Tue|Wed" (shown at their left).
    let chartSetRowLabels (chart: Raven.Types.Widget) (labels: string) : unit =
        if not ((chart.IsCurrent)) then
            ()
        else
            R.Rchart_set_row_labels(chart.Value, labels)

    /// The names of the columns, separated by '|' (shown over them, as many as fit).
    let chartSetColumnLabels (chart: Raven.Types.Widget) (labels: string) : unit =
        if not ((chart.IsCurrent)) then
            ()
        else
            R.Rchart_set_column_labels(chart.Value, labels)

    /// The name of a row or of a column, "" when it has none.
    let chartGetRowLabel (chart: Raven.Types.Widget) (row: int) : string =
        if not ((chart.IsCurrent)) then
            ""
        else
            let raw_value = R.Rchart_get_row_label(chart.Value, row)
            Runtime.text raw_value

    let chartGetColumnLabel (chart: Raven.Types.Widget) (column: int) : string =
        if not ((chart.IsCurrent)) then
            ""
        else
            let raw_value = R.Rchart_get_column_label(chart.Value, column)
            Runtime.text raw_value

    /// The colors of the lowest and of the highest values of a heatmap (default: a tint of the accent, the accent).
    let chartSetColorScale (chart: Raven.Types.Widget) (low_r: float32) (low_g: float32) (low_b: float32) (low_a: float32) (high_r: float32) (high_g: float32) (high_b: float32) (high_a: float32) : unit =
        if not ((chart.IsCurrent)) then
            ()
        else
            R.Rchart_set_color_scale(chart.Value, low_r, low_g, low_b, low_a, high_r, high_g, high_b, high_a)

    /// Adds a value after the others, for live data; only the last `max_count` are kept (0: all of them).
    let chartPushValue (chart: Raven.Types.Widget) (value: float32) (max_count: int) : unit =
        if not ((chart.IsCurrent)) then
            ()
        else
            R.Rchart_push_value(chart.Value, value, max_count)

    let chartGetValueCount (chart: Raven.Types.Widget) : int =
        if not ((chart.IsCurrent)) then
            0
        else
            let raw_value = R.Rchart_get_value_count(chart.Value)
            raw_value

    let chartGetValueAt (chart: Raven.Types.Widget) (index: int) : float32 =
        if not ((chart.IsCurrent)) then
            0.0f
        else
            let raw_value = R.Rchart_get_value_at(chart.Value, index)
            raw_value

    /// Shades the area under the line of a sparkline (on by default).
    let chartSetFill (chart: Raven.Types.Widget) (fill: bool) : unit =
        if not ((chart.IsCurrent)) then
            ()
        else
            R.Rchart_set_fill(chart.Value, (if fill then 1 else 0))

    /// A dot on the last value of a sparkline (on by default).
    let chartSetMarker (chart: Raven.Types.Widget) (shown: bool) : unit =
        if not ((chart.IsCurrent)) then
            ()
        else
            R.Rchart_set_marker(chart.Value, (if shown then 1 else 0))

    /// R_TRUE when PDFium can be loaded (it is, the first time this is asked).
    let pdfIsAvailable () : bool =
        let raw_value = R.Rpdf_is_available()
        (raw_value <> 0)

    /// Shows a PDF file. `password` may be NULL. Returns R_FALSE when it
    /// cannot: Rpdf_view_get_status tells why (a password is needed, not a
    /// PDF, no PDFium). The view then shows that instead of pages.
    let pdfViewLoadFile (view: Raven.Types.Widget) (path: string) (password: string option) : bool =
        if not ((view.IsCurrent)) then
            false
        else
            let raw_value = R.Rpdf_view_load_file(view.Value, path, Option.toObj password)
            (raw_value <> 0)

    /// Same as Rpdf_view_load_file, from bytes in memory (copied).
    let pdfViewLoadMemory (view: Raven.Types.Widget) (data: byte[]) (password: string option) : bool =
        if not ((view.IsCurrent)) then
            false
        else
            let data_bytes = data
            Runtime.withPinned data_bytes (fun data_ptr data_len ->
                let raw_value = R.Rpdf_view_load_memory(view.Value, data_ptr, data_len, Option.toObj password)
                (raw_value <> 0)
            )

    /// Closes the document: the view is empty.
    let pdfViewClose (view: Raven.Types.Widget) : unit =
        if not ((view.IsCurrent)) then
            ()
        else
            R.Rpdf_view_close(view.Value)

    let pdfViewGetStatus (view: Raven.Types.Widget) : Raven.Types.PdfStatus =
        if not ((view.IsCurrent)) then
            enum<Raven.Types.PdfStatus> 0
        else
            let raw_value = R.Rpdf_view_get_status(view.Value)
            enum<Raven.Types.PdfStatus> (int raw_value)

    let pdfViewGetPageCount (view: Raven.Types.Widget) : int =
        if not ((view.IsCurrent)) then
            0
        else
            let raw_value = R.Rpdf_view_get_page_count(view.Value)
            raw_value

    /// Size of a page in points (1/72 inch), as it is shown (its rotation applied).
    let pdfViewGetPageSize (view: Raven.Types.Widget) (page: int) : float32 * float32 =
        if not ((view.IsCurrent)) then
            (0.0f, 0.0f)
        else
            let mutable out_width = 0.0f
            let mutable out_height = 0.0f
            R.Rpdf_view_get_page_size(view.Value, page, NativePtr.toNativeInt &&out_width, NativePtr.toNativeInt &&out_height)
            out_width, out_height

    /// Scrolls to the top of a page; it becomes the current page.
    let pdfViewSetPage (view: Raven.Types.Widget) (page: int) : unit =
        if not ((view.IsCurrent)) then
            ()
        else
            R.Rpdf_view_set_page(view.Value, page)

    /// The current page: the one a third down the view.
    let pdfViewGetPage (view: Raven.Types.Widget) : int =
        if not ((view.IsCurrent)) then
            0
        else
            let raw_value = R.Rpdf_view_get_page(view.Value)
            raw_value

    /// A zoom of its own (1: the printed size): the fit becomes R_PDF_FIT_NONE.
    let pdfViewSetZoom (view: Raven.Types.Widget) (zoom: float32) : unit =
        if not ((view.IsCurrent)) then
            ()
        else
            R.Rpdf_view_set_zoom(view.Value, zoom)

    /// The zoom the pages show at, the one a fit gives included.
    let pdfViewGetZoom (view: Raven.Types.Widget) : float32 =
        if not ((view.IsCurrent)) then
            0.0f
        else
            let raw_value = R.Rpdf_view_get_zoom(view.Value)
            raw_value

    let pdfViewSetFit (view: Raven.Types.Widget) (fit: Raven.Types.PdfFit) : unit =
        if not ((view.IsCurrent)) then
            ()
        else
            R.Rpdf_view_set_fit(view.Value, enum<R.PdfFit> (int fit))

    let pdfViewGetFit (view: Raven.Types.Widget) : Raven.Types.PdfFit =
        if not ((view.IsCurrent)) then
            enum<Raven.Types.PdfFit> 0
        else
            let raw_value = R.Rpdf_view_get_fit(view.Value)
            enum<Raven.Types.PdfFit> (int raw_value)

    /// The title of the document (its information), "" when it has none.
    let pdfViewGetTitle (view: Raven.Types.Widget) : string =
        if not ((view.IsCurrent)) then
            ""
        else
            let raw_value = R.Rpdf_view_get_title(view.Value)
            Runtime.text raw_value

    /// The text of a page (UTF-8), to search it or copy it. Valid until
    /// the next call for this view.
    let pdfViewGetPageText (view: Raven.Types.Widget) (page: int) : string =
        if not ((view.IsCurrent)) then
            ""
        else
            let raw_value = R.Rpdf_view_get_page_text(view.Value, page)
            Runtime.text raw_value

    let carouselCreate () : Result<Raven.Types.Widget, RavenError> =
        let raw_value = R.Rcarousel_create()
        if raw_value = R.R_INVALID_ID then
            Error (Raven.Error.lastOr "Rcarousel_create")
        else Ok (Raven.Types.Widget.FromRaw raw_value)

    /// Shows a page, gliding to it when `animated` (and the animations
    /// are on), at once otherwise. The page changed callback is not called.
    let carouselSetPage (carousel: Raven.Types.Widget) (page: int) (animated: bool) : unit =
        if not ((carousel.IsCurrent)) then
            ()
        else
            R.Rcarousel_set_page(carousel.Value, page, (if animated then 1 else 0))

    /// The page shown, -1 when the carousel has none.
    let carouselGetPage (carousel: Raven.Types.Widget) : int =
        if not ((carousel.IsCurrent)) then
            0
        else
            let raw_value = R.Rcarousel_get_page(carousel.Value)
            raw_value

    /// Its children.
    let carouselGetPageCount (carousel: Raven.Types.Widget) : int =
        if not ((carousel.IsCurrent)) then
            0
        else
            let raw_value = R.Rcarousel_get_page_count(carousel.Value)
            raw_value

    /// Glides to the next / previous page; nothing at the last / first one unless it loops.
    let carouselNext (carousel: Raven.Types.Widget) : unit =
        if not ((carousel.IsCurrent)) then
            ()
        else
            R.Rcarousel_next(carousel.Value)

    let carouselPrev (carousel: Raven.Types.Widget) : unit =
        if not ((carousel.IsCurrent)) then
            ()
        else
            R.Rcarousel_prev(carousel.Value)

    /// R_TRUE: after the last page comes the first one, and before the first the last (default R_FALSE).
    let carouselSetLoop (carousel: Raven.Types.Widget) (loop: bool) : unit =
        if not ((carousel.IsCurrent)) then
            ()
        else
            R.Rcarousel_set_loop(carousel.Value, (if loop then 1 else 0))

    let carouselGetLoop (carousel: Raven.Types.Widget) : bool =
        if not ((carousel.IsCurrent)) then
            false
        else
            let raw_value = R.Rcarousel_get_loop(carousel.Value)
            (raw_value <> 0)

    /// Goes to the next page by itself every `seconds` (0: never, the
    /// default); after the last page it comes back to the first. It waits
    /// while the pointer is on the carousel, while the pages are dragged and
    /// while the keyboard is in it; a page chosen by the user starts the
    /// interval again.
    let carouselSetAutoplay (carousel: Raven.Types.Widget) (seconds: float) : unit =
        if not ((carousel.IsCurrent)) then
            ()
        else
            R.Rcarousel_set_autoplay(carousel.Value, seconds)

    let carouselGetAutoplay (carousel: Raven.Types.Widget) : float =
        if not ((carousel.IsCurrent)) then
            0.0
        else
            let raw_value = R.Rcarousel_get_autoplay(carousel.Value)
            raw_value

    /// The dots along the bottom edge (the right edge when vertical), one per page (default R_TRUE).
    let carouselSetIndicatorsVisible (carousel: Raven.Types.Widget) (visible: bool) : unit =
        if not ((carousel.IsCurrent)) then
            ()
        else
            R.Rcarousel_set_indicators_visible(carousel.Value, (if visible then 1 else 0))

    let carouselGetIndicatorsVisible (carousel: Raven.Types.Widget) : bool =
        if not ((carousel.IsCurrent)) then
            false
        else
            let raw_value = R.Rcarousel_get_indicators_visible(carousel.Value)
            (raw_value <> 0)

    /// The previous / next buttons shown while the pointer is on the carousel (default R_TRUE).
    let carouselSetArrowsVisible (carousel: Raven.Types.Widget) (visible: bool) : unit =
        if not ((carousel.IsCurrent)) then
            ()
        else
            R.Rcarousel_set_arrows_visible(carousel.Value, (if visible then 1 else 0))

    let carouselGetArrowsVisible (carousel: Raven.Types.Widget) : bool =
        if not ((carousel.IsCurrent)) then
            false
        else
            let raw_value = R.Rcarousel_get_arrows_visible(carousel.Value)
            (raw_value <> 0)

    /// R_HORIZONTAL: the pages side by side (default); R_VERTICAL: one above the other.
    let carouselSetOrientation (carousel: Raven.Types.Widget) (orientation: Raven.Types.Orientation) : unit =
        if not ((carousel.IsCurrent)) then
            ()
        else
            R.Rcarousel_set_orientation(carousel.Value, enum<R.Orientation> (int orientation))

    let carouselGetOrientation (carousel: Raven.Types.Widget) : Raven.Types.Orientation =
        if not ((carousel.IsCurrent)) then
            enum<Raven.Types.Orientation> 0
        else
            let raw_value = R.Rcarousel_get_orientation(carousel.Value)
            enum<Raven.Types.Orientation> (int raw_value)

    let mapViewCreate () : Result<Raven.Types.Widget, RavenError> =
        let raw_value = R.Rmap_view_create()
        if raw_value = R.R_INVALID_ID then
            Error (Raven.Error.lastOr "Rmap_view_create")
        else Ok (Raven.Types.Widget.FromRaw raw_value)

    /// Centers the map on a place. The latitude is held within +/-85.0511; the longitude wraps.
    let mapViewSetCenter (map: Raven.Types.Widget) (latitude: float) (longitude: float) : unit =
        if not ((map.IsCurrent)) then
            ()
        else
            R.Rmap_view_set_center(map.Value, latitude, longitude)

    /// The place at the middle of the map (longitude from -180 to 180).
    let mapViewGetCenter (map: Raven.Types.Widget) : float * float =
        if not ((map.IsCurrent)) then
            (0.0, 0.0)
        else
            let mutable out_latitude = 0.0
            let mutable out_longitude = 0.0
            R.Rmap_view_get_center(map.Value, NativePtr.toNativeInt &&out_latitude, NativePtr.toNativeInt &&out_longitude)
            out_latitude, out_longitude

    /// The zoom: 0 shows the whole world in one tile, each step doubles the scale. Fractions are allowed.
    let mapViewSetZoom (map: Raven.Types.Widget) (zoom: float) : unit =
        if not ((map.IsCurrent)) then
            ()
        else
            R.Rmap_view_set_zoom(map.Value, zoom)

    let mapViewGetZoom (map: Raven.Types.Widget) : float =
        if not ((map.IsCurrent)) then
            0.0
        else
            let raw_value = R.Rmap_view_get_zoom(map.Value)
            raw_value

    /// The zooms the user can reach (default 0 to 19, at most 0 to 24). Tiles are asked for at whole zooms of this range.
    let mapViewSetZoomRange (map: Raven.Types.Widget) (min_zoom: float) (max_zoom: float) : unit =
        if not ((map.IsCurrent)) then
            ()
        else
            R.Rmap_view_set_zoom_range(map.Value, min_zoom, max_zoom)

    let mapViewGetZoomRange (map: Raven.Types.Widget) : float * float =
        if not ((map.IsCurrent)) then
            (0.0, 0.0)
        else
            let mutable out_min_zoom = 0.0
            let mutable out_max_zoom = 0.0
            R.Rmap_view_get_zoom_range(map.Value, NativePtr.toNativeInt &&out_min_zoom, NativePtr.toNativeInt &&out_max_zoom)
            out_min_zoom, out_max_zoom

    /// Glides to a place and a zoom (at once when animations are off).
    let mapViewAnimateTo (map: Raven.Types.Widget) (latitude: float) (longitude: float) (zoom: float) : unit =
        if not ((map.IsCurrent)) then
            ()
        else
            R.Rmap_view_animate_to(map.Value, latitude, longitude, zoom)

    /// The place at a point of the widget.
    let mapViewScreenToLatlon (map: Raven.Types.Widget) (x: float32) (y: float32) : float * float =
        if not ((map.IsCurrent)) then
            (0.0, 0.0)
        else
            let mutable out_latitude = 0.0
            let mutable out_longitude = 0.0
            R.Rmap_view_screen_to_latlon(map.Value, x, y, NativePtr.toNativeInt &&out_latitude, NativePtr.toNativeInt &&out_longitude)
            out_latitude, out_longitude

    /// Where a place is in the widget (of the copies of the world side by side, the one nearest the middle).
    let mapViewLatlonToScreen (map: Raven.Types.Widget) (latitude: float) (longitude: float) : float32 * float32 =
        if not ((map.IsCurrent)) then
            (0.0f, 0.0f)
        else
            let mutable out_x = 0.0f
            let mutable out_y = 0.0f
            R.Rmap_view_latlon_to_screen(map.Value, latitude, longitude, NativePtr.toNativeInt &&out_x, NativePtr.toNativeInt &&out_y)
            out_x, out_y

    /// A tile as the bytes of an image file (PNG, JPEG...), decoded on the calling thread. Thread-safe.
    let mapViewSetTileData (map: Raven.Types.Widget) (z: int) (x: int) (y: int) (data: byte[]) : unit =
        if not ((map.IsCurrent)) then
            ()
        else
            let data_bytes = data
            Runtime.withPinned data_bytes (fun data_ptr data_len ->
                R.Rmap_view_set_tile_data(map.Value, z, x, y, data_ptr, data_len)
            )

    /// There is no such tile: the coarser one stays shown in its place. Thread-safe.
    let mapViewSetTileFailed (map: Raven.Types.Widget) (z: int) (x: int) (y: int) : unit =
        if not ((map.IsCurrent)) then
            ()
        else
            R.Rmap_view_set_tile_failed(map.Value, z, x, y)

    /// Reads the tiles from files instead of asking for them: a path
    /// where {z}, {x} and {y} are replaced ({-y}: the row counted from the
    /// south, as in TMS and MBTiles). The files are read and decoded on a
    /// worker thread; a missing file is a tile that failed. NULL or "": the
    /// tile callback again. Local files only.
    let mapViewSetTilePath (map: Raven.Types.Widget) (path_template: string option) : unit =
        if not ((map.IsCurrent)) then
            ()
        else
            R.Rmap_view_set_tile_path(map.Value, Option.toObj path_template)

    let mapViewGetTilePath (map: Raven.Types.Widget) : string =
        if not ((map.IsCurrent)) then
            ""
        else
            let raw_value = R.Rmap_view_get_tile_path(map.Value)
            Runtime.text raw_value

    /// Logical size of a tile at a whole zoom (default 256, from 16 to 1024): larger tiles show the map larger.
    let mapViewSetTileSize (map: Raven.Types.Widget) (size: int) : unit =
        if not ((map.IsCurrent)) then
            ()
        else
            R.Rmap_view_set_tile_size(map.Value, size)

    let mapViewGetTileSize (map: Raven.Types.Widget) : int =
        if not ((map.IsCurrent)) then
            0
        else
            let raw_value = R.Rmap_view_get_tile_size(map.Value)
            raw_value

    /// Forgets every tile (they are asked for again): the tiles of the source changed.
    let mapViewClearTiles (map: Raven.Types.Widget) : unit =
        if not ((map.IsCurrent)) then
            ()
        else
            R.Rmap_view_clear_tiles(map.Value)

    let mapViewGetTileState (map: Raven.Types.Widget) (z: int) (x: int) (y: int) : Raven.Types.MapTileState =
        if not ((map.IsCurrent)) then
            enum<Raven.Types.MapTileState> 0
        else
            let raw_value = R.Rmap_view_get_tile_state(map.Value, z, x, y)
            enum<Raven.Types.MapTileState> (int raw_value)

    /// Adds a pin at a place, with a label written next to it (may be NULL). Returns its id (from 1), or -1.
    let mapViewAddMarker (map: Raven.Types.Widget) (latitude: float) (longitude: float) (label: string option) : int =
        if not ((map.IsCurrent)) then
            0
        else
            let raw_value = R.Rmap_view_add_marker(map.Value, latitude, longitude, Option.toObj label)
            raw_value

    let mapViewRemoveMarker (map: Raven.Types.Widget) (marker: int) : unit =
        if not ((map.IsCurrent)) then
            ()
        else
            R.Rmap_view_remove_marker(map.Value, marker)

    let mapViewClearMarkers (map: Raven.Types.Widget) : unit =
        if not ((map.IsCurrent)) then
            ()
        else
            R.Rmap_view_clear_markers(map.Value)

    let mapViewGetMarkerCount (map: Raven.Types.Widget) : int =
        if not ((map.IsCurrent)) then
            0
        else
            let raw_value = R.Rmap_view_get_marker_count(map.Value)
            raw_value

    let mapViewSetMarkerPosition (map: Raven.Types.Widget) (marker: int) (latitude: float) (longitude: float) : unit =
        if not ((map.IsCurrent)) then
            ()
        else
            R.Rmap_view_set_marker_position(map.Value, marker, latitude, longitude)

    let mapViewSetMarkerLabel (map: Raven.Types.Widget) (marker: int) (label: string) : unit =
        if not ((map.IsCurrent)) then
            ()
        else
            R.Rmap_view_set_marker_label(map.Value, marker, label)

    /// The color of a pin (by default the accent of the theme).
    let mapViewSetMarkerColor (map: Raven.Types.Widget) (marker: int) (r: float32) (g: float32) (b: float32) (a: float32) : unit =
        if not ((map.IsCurrent)) then
            ()
        else
            R.Rmap_view_set_marker_color(map.Value, marker, r, g, b, a)

    /// A line written in the bottom right corner: the credit most tile
    /// licences ask for, such as "(c) OpenStreetMap contributors". NULL or "": none.
    let mapViewSetAttribution (map: Raven.Types.Widget) (text: string option) : unit =
        if not ((map.IsCurrent)) then
            ()
        else
            R.Rmap_view_set_attribution(map.Value, Option.toObj text)

    let mapViewGetAttribution (map: Raven.Types.Widget) : string =
        if not ((map.IsCurrent)) then
            ""
        else
            let raw_value = R.Rmap_view_get_attribution(map.Value)
            Runtime.text raw_value

    /// Returns: R_TRUE when web views show pages here (the system has an engine Raven can embed, and Raven runs with a window system).
    let systemWebViewIsSupported () : bool =
        let raw_value = R.Rsystem_web_view_is_supported()
        (raw_value <> 0)

    let systemWebViewCreate () : Result<Raven.Types.Widget, RavenError> =
        let raw_value = R.Rsystem_web_view_create()
        if raw_value = R.R_INVALID_ID then
            Error (Raven.Error.lastOr "Rsystem_web_view_create")
        else Ok (Raven.Types.Widget.FromRaw raw_value)

    /// Goes to an address ("https://...", "file:///...", "about:blank"). A file: address may read the files of its folder.
    let systemWebViewLoadUrl (view: Raven.Types.Widget) (url: string) : unit =
        if not ((view.IsCurrent)) then
            ()
        else
            R.Rsystem_web_view_load_url(view.Value, url)

    /// Shows a file of the computer (an .html file, and what it refers to in its folder).
    let systemWebViewLoadFile (view: Raven.Types.Widget) (path: string) : unit =
        if not ((view.IsCurrent)) then
            ()
        else
            R.Rsystem_web_view_load_file(view.Value, path)

    /// Shows HTML given as text.
    /// base_url Where the relative addresses of the text are looked
    /// for ("file:///Users/me/app/pages/", "https://example.org/"), or NULL.
    let systemWebViewLoadHtml (view: Raven.Types.Widget) (html: string) (base_url: string option) : unit =
        if not ((view.IsCurrent)) then
            ()
        else
            R.Rsystem_web_view_load_html(view.Value, html, Option.toObj base_url)

    let systemWebViewReload (view: Raven.Types.Widget) : unit =
        if not ((view.IsCurrent)) then
            ()
        else
            R.Rsystem_web_view_reload(view.Value)

    let systemWebViewStop (view: Raven.Types.Widget) : unit =
        if not ((view.IsCurrent)) then
            ()
        else
            R.Rsystem_web_view_stop(view.Value)

    let systemWebViewGoBack (view: Raven.Types.Widget) : unit =
        if not ((view.IsCurrent)) then
            ()
        else
            R.Rsystem_web_view_go_back(view.Value)

    let systemWebViewGoForward (view: Raven.Types.Widget) : unit =
        if not ((view.IsCurrent)) then
            ()
        else
            R.Rsystem_web_view_go_forward(view.Value)

    let systemWebViewCanGoBack (view: Raven.Types.Widget) : bool =
        if not ((view.IsCurrent)) then
            false
        else
            let raw_value = R.Rsystem_web_view_can_go_back(view.Value)
            (raw_value <> 0)

    let systemWebViewCanGoForward (view: Raven.Types.Widget) : bool =
        if not ((view.IsCurrent)) then
            false
        else
            let raw_value = R.Rsystem_web_view_can_go_forward(view.Value)
            (raw_value <> 0)

    /// Returns: The address of the page shown (the one asked for, where unsupported). Valid until it changes.
    let systemWebViewGetUrl (view: Raven.Types.Widget) : string =
        if not ((view.IsCurrent)) then
            ""
        else
            let raw_value = R.Rsystem_web_view_get_url(view.Value)
            Runtime.text raw_value

    /// Returns: The title of the page, "" when it has none. Valid until it changes.
    let systemWebViewGetTitle (view: Raven.Types.Widget) : string =
        if not ((view.IsCurrent)) then
            ""
        else
            let raw_value = R.Rsystem_web_view_get_title(view.Value)
            Runtime.text raw_value

    let systemWebViewIsLoading (view: Raven.Types.Widget) : bool =
        if not ((view.IsCurrent)) then
            false
        else
            let raw_value = R.Rsystem_web_view_is_loading(view.Value)
            (raw_value <> 0)

    /// Returns: Why the last page could not be shown, or "" when all is well.
    let systemWebViewGetError (view: Raven.Types.Widget) : string =
        if not ((view.IsCurrent)) then
            ""
        else
            let raw_value = R.Rsystem_web_view_get_error(view.Value)
            Runtime.text raw_value

    /// Returns: R_TRUE when the system can play media here (the framework is there).
    let mediaIsSupported () : bool =
        let raw_value = R.Rmedia_is_supported()
        (raw_value <> 0)

    /// Returns: The framework that plays: "AVFoundation", "Media Foundation", "GStreamer"; "" where none.
    let mediaGetBackendName () : string =
        let raw_value = R.Rmedia_get_backend_name()
        Runtime.text raw_value

    /// A player with nothing loaded, for sound or for pictures drawn by the application.
    let mediaPlayerCreate () : Result<Raven.Types.MediaPlayer, RavenError> =
        let raw_value = R.Rmedia_player_create()
        if raw_value = R.R_INVALID_ID then
            Error (Raven.Error.lastOr "Rmedia_player_create")
        else Ok (Raven.Types.MediaPlayer.FromRaw raw_value)

    /// Stops and deletes a player made by Rmedia_player_create (the one of a VideoView goes with it).
    let mediaPlayerDestroy (player: Raven.Types.MediaPlayer) : unit =
        if not ((player.IsCurrent)) then
            ()
        else
            Runtime.destroyHandle Runtime.HandleKind.MediaPlayer player.Packed player.Value |> ignore

    /// Returns: R_TRUE while the player exists (a sound of Rsound_play is gone once it ended).
    let mediaPlayerIsValid (player: Raven.Types.MediaPlayer) : bool =
        if not ((player.IsCurrent)) then
            false
        else
            let raw_value = R.Rmedia_player_is_valid(player.Value)
            (raw_value <> 0)

    /// Opens a file; it is then paused at its start (R_MEDIA_LOADING,
    /// then R_MEDIA_PAUSED). What was loaded before is stopped.
    /// Returns: R_FALSE when it cannot even be opened (the state is then R_MEDIA_ERROR).
    let mediaPlayerLoadFile (player: Raven.Types.MediaPlayer) (path: string) : bool =
        if not ((player.IsCurrent)) then
            false
        else
            let raw_value = R.Rmedia_player_load_file(player.Value, path)
            (raw_value <> 0)

    /// Opens an address ("https://...", "file:///..."), where the system streams it.
    let mediaPlayerLoadUrl (player: Raven.Types.MediaPlayer) (url: string) : bool =
        if not ((player.IsCurrent)) then
            false
        else
            let raw_value = R.Rmedia_player_load_url(player.Value, url)
            (raw_value <> 0)

    /// Stops and lets go of what is loaded (R_MEDIA_EMPTY).
    let mediaPlayerClose (player: Raven.Types.MediaPlayer) : unit =
        if not ((player.IsCurrent)) then
            ()
        else
            R.Rmedia_player_close(player.Value)

    /// Returns: The file or address loaded, "" when none.
    let mediaPlayerGetSource (player: Raven.Types.MediaPlayer) : string =
        if not ((player.IsCurrent)) then
            ""
        else
            let raw_value = R.Rmedia_player_get_source(player.Value)
            Runtime.text raw_value

    /// Plays. While it loads, it plays as soon as it can; at its end, it starts again.
    let mediaPlayerPlay (player: Raven.Types.MediaPlayer) : unit =
        if not ((player.IsCurrent)) then
            ()
        else
            R.Rmedia_player_play(player.Value)

    let mediaPlayerPause (player: Raven.Types.MediaPlayer) : unit =
        if not ((player.IsCurrent)) then
            ()
        else
            R.Rmedia_player_pause(player.Value)

    /// Pauses and goes back to the start.
    let mediaPlayerStop (player: Raven.Types.MediaPlayer) : unit =
        if not ((player.IsCurrent)) then
            ()
        else
            R.Rmedia_player_stop(player.Value)

    /// Goes to a time, in seconds from the start (playing or paused, it stays so).
    let mediaPlayerSeek (player: Raven.Types.MediaPlayer) (seconds: float) : unit =
        if not ((player.IsCurrent)) then
            ()
        else
            R.Rmedia_player_seek(player.Value, seconds)

    let mediaPlayerGetState (player: Raven.Types.MediaPlayer) : Raven.Types.MediaState =
        if not ((player.IsCurrent)) then
            enum<Raven.Types.MediaState> 0
        else
            let raw_value = R.Rmedia_player_get_state(player.Value)
            enum<Raven.Types.MediaState> (int raw_value)

    /// Returns: Seconds from the start.
    let mediaPlayerGetPosition (player: Raven.Types.MediaPlayer) : float =
        if not ((player.IsCurrent)) then
            0.0
        else
            let raw_value = R.Rmedia_player_get_position(player.Value)
            raw_value

    /// Returns: Seconds; 0 while it loads, and for a live stream.
    let mediaPlayerGetDuration (player: Raven.Types.MediaPlayer) : float =
        if not ((player.IsCurrent)) then
            0.0
        else
            let raw_value = R.Rmedia_player_get_duration(player.Value)
            raw_value

    /// Returns: R_TRUE when it has a picture; `width` and `height` (may be NULL) receive its size in pixels.
    let mediaPlayerGetVideoSize (player: Raven.Types.MediaPlayer) : bool * int * int =
        if not ((player.IsCurrent)) then
            (false, 0, 0)
        else
            let mutable out_width = 0
            let mutable out_height = 0
            let raw_value = R.Rmedia_player_get_video_size(player.Value, NativePtr.toNativeInt &&out_width, NativePtr.toNativeInt &&out_height)
            (raw_value <> 0), out_width, out_height

    let mediaPlayerHasAudio (player: Raven.Types.MediaPlayer) : bool =
        if not ((player.IsCurrent)) then
            false
        else
            let raw_value = R.Rmedia_player_has_audio(player.Value)
            (raw_value <> 0)

    /// Returns: Why it cannot be played, "" when all is well.
    let mediaPlayerGetError (player: Raven.Types.MediaPlayer) : string =
        if not ((player.IsCurrent)) then
            ""
        else
            let raw_value = R.Rmedia_player_get_error(player.Value)
            Runtime.text raw_value

    /// The loudness, 0 (silent) to 1 (as recorded, the default).
    let mediaPlayerSetVolume (player: Raven.Types.MediaPlayer) (volume: float32) : unit =
        if not ((player.IsCurrent)) then
            ()
        else
            R.Rmedia_player_set_volume(player.Value, volume)

    let mediaPlayerGetVolume (player: Raven.Types.MediaPlayer) : float32 =
        if not ((player.IsCurrent)) then
            0.0f
        else
            let raw_value = R.Rmedia_player_get_volume(player.Value)
            raw_value

    let mediaPlayerSetMuted (player: Raven.Types.MediaPlayer) (muted: bool) : unit =
        if not ((player.IsCurrent)) then
            ()
        else
            R.Rmedia_player_set_muted(player.Value, (if muted then 1 else 0))

    let mediaPlayerIsMuted (player: Raven.Types.MediaPlayer) : bool =
        if not ((player.IsCurrent)) then
            false
        else
            let raw_value = R.Rmedia_player_is_muted(player.Value)
            (raw_value <> 0)

    /// R_TRUE: at its end it starts again (R_MEDIA_EVENT_ENDED is not sent).
    let mediaPlayerSetLoop (player: Raven.Types.MediaPlayer) (loop: bool) : unit =
        if not ((player.IsCurrent)) then
            ()
        else
            R.Rmedia_player_set_loop(player.Value, (if loop then 1 else 0))

    let mediaPlayerGetLoop (player: Raven.Types.MediaPlayer) : bool =
        if not ((player.IsCurrent)) then
            false
        else
            let raw_value = R.Rmedia_player_get_loop(player.Value)
            (raw_value <> 0)

    /// The speed: 1 normal, 0.5 half, 2 twice (0.25 to 4; the sound follows where the system can).
    let mediaPlayerSetRate (player: Raven.Types.MediaPlayer) (rate: float32) : unit =
        if not ((player.IsCurrent)) then
            ()
        else
            R.Rmedia_player_set_rate(player.Value, rate)

    let mediaPlayerGetRate (player: Raven.Types.MediaPlayer) : float32 =
        if not ((player.IsCurrent)) then
            0.0f
        else
            let raw_value = R.Rmedia_player_get_rate(player.Value)
            raw_value

    /// The picture of now, as a texture to draw (Rdraw_image, an
    /// Image): brought up to date by this call, so call it each time you
    /// draw, from the UI thread. The same texture all along, while the size of
    /// the picture stays the same. R_INVALID_ID before the first picture.
    let mediaPlayerGetTexture (player: Raven.Types.MediaPlayer) : Raven.Types.Texture voption =
        if not ((player.IsCurrent)) then
            ValueNone
        else
            let raw_value = R.Rmedia_player_get_texture(player.Value)
            if raw_value = R.R_INVALID_ID then ValueNone
            else ValueSome (Raven.Types.Texture.FromRaw raw_value)

    /// Returns: The pictures taken from the stream since it was loaded (a measure of the frame rate, a test).
    let mediaPlayerGetFrameCount (player: Raven.Types.MediaPlayer) : int =
        if not ((player.IsCurrent)) then
            0
        else
            let raw_value = R.Rmedia_player_get_frame_count(player.Value)
            raw_value

    /// Plays a sound once, for the interface (a click, a chime), and
    /// forgets it: the player it makes deletes itself at the end, or on an
    /// error. Several play at once.
    /// volume 0 to 1.
    /// Returns: That player, valid until the sound ends (to stop it sooner);
    /// R_INVALID_ID when it cannot be played.
    let soundPlay (path: string) (volume: float32) : Result<Raven.Types.MediaPlayer, RavenError> =
        let raw_value = R.Rsound_play(path, volume)
        if raw_value = R.R_INVALID_ID then
            Error (Raven.Error.lastOr "Rsound_play")
        else Ok (Raven.Types.MediaPlayer.FromRaw raw_value)

    /// Stops every sound of Rsound_play.
    let soundStopAll () : unit =
        R.Rsound_stop_all()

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
    let videoViewCreate () : Result<Raven.Types.Widget, RavenError> =
        let raw_value = R.Rvideo_view_create()
        if raw_value = R.R_INVALID_ID then
            Error (Raven.Error.lastOr "Rvideo_view_create")
        else Ok (Raven.Types.Widget.FromRaw raw_value)

    /// Returns: Its player, for every Rmedia_player_* function (they also take the VideoView itself).
    let videoViewGetPlayer (view: Raven.Types.Widget) : Raven.Types.MediaPlayer voption =
        if not ((view.IsCurrent)) then
            ValueNone
        else
            let raw_value = R.Rvideo_view_get_player(view.Value)
            if raw_value = R.R_INVALID_ID then ValueNone
            else ValueSome (Raven.Types.MediaPlayer.FromRaw raw_value)

    /// Shortcuts for Rmedia_player_load_file / _load_url on its player; with AutoPlay, it plays.
    let videoViewLoadFile (view: Raven.Types.Widget) (path: string) : bool =
        if not ((view.IsCurrent)) then
            false
        else
            let raw_value = R.Rvideo_view_load_file(view.Value, path)
            (raw_value <> 0)

    let videoViewLoadUrl (view: Raven.Types.Widget) (url: string) : bool =
        if not ((view.IsCurrent)) then
            false
        else
            let raw_value = R.Rvideo_view_load_url(view.Value, url)
            (raw_value <> 0)

    /// R_TRUE: what is loaded plays at once (XML AutoPlay). Default R_FALSE.
    let videoViewSetAutoplay (view: Raven.Types.Widget) (autoplay: bool) : unit =
        if not ((view.IsCurrent)) then
            ()
        else
            R.Rvideo_view_set_autoplay(view.Value, (if autoplay then 1 else 0))

    let videoViewGetAutoplay (view: Raven.Types.Widget) : bool =
        if not ((view.IsCurrent)) then
            false
        else
            let raw_value = R.Rvideo_view_get_autoplay(view.Value)
            (raw_value <> 0)

    /// How the picture fills the widget, as an Image: R_STRETCH_FIT (the default) keeps all of it.
    let videoViewSetStretch (view: Raven.Types.Widget) (stretch: Raven.Types.Stretch) : unit =
        if not ((view.IsCurrent)) then
            ()
        else
            R.Rvideo_view_set_stretch(view.Value, enum<R.Stretch> (int stretch))

    let videoViewGetStretch (view: Raven.Types.Widget) : Raven.Types.Stretch =
        if not ((view.IsCurrent)) then
            enum<Raven.Types.Stretch> 0
        else
            let raw_value = R.Rvideo_view_get_stretch(view.Value)
            enum<Raven.Types.Stretch> (int raw_value)

    /// R_TRUE shows the controls over the bottom of the picture (XML
    /// Controls): always while it does not play, while the pointer moves
    /// over it or the keyboard uses them; they hide 3 seconds after. Default R_FALSE.
    let videoViewSetControls (view: Raven.Types.Widget) (shown: bool) : unit =
        if not ((view.IsCurrent)) then
            ()
        else
            R.Rvideo_view_set_controls(view.Value, (if shown then 1 else 0))

    let videoViewGetControls (view: Raven.Types.Widget) : bool =
        if not ((view.IsCurrent)) then
            false
        else
            let raw_value = R.Rvideo_view_get_controls(view.Value)
            (raw_value <> 0)

    /// Returns: R_TRUE while the controls are shown (they hide while it plays).
    let videoViewAreControlsVisible (view: Raven.Types.Widget) : bool =
        if not ((view.IsCurrent)) then
            false
        else
            let raw_value = R.Rvideo_view_are_controls_visible(view.Value)
            (raw_value <> 0)

    /// The state the button shows (also set by its clicks).
    let videoViewSetFullscreen (view: Raven.Types.Widget) (fullscreen: bool) : unit =
        if not ((view.IsCurrent)) then
            ()
        else
            R.Rvideo_view_set_fullscreen(view.Value, (if fullscreen then 1 else 0))

    let videoViewIsFullscreen (view: Raven.Types.Widget) : bool =
        if not ((view.IsCurrent)) then
            false
        else
            let raw_value = R.Rvideo_view_is_fullscreen(view.Value)
            (raw_value <> 0)

    let pdfDocumentCreate () : Result<Raven.Types.Resource, RavenError> =
        let raw_value = R.Rpdf_document_create()
        if raw_value = R.R_INVALID_ID then
            Error (Raven.Error.lastOr "Rpdf_document_create")
        else
            let handle = Raven.Types.Resource.FromRaw raw_value
            Runtime.registerResourceDestroy handle.Packed (fun () -> R.Rpdf_document_delete raw_value; true)
            Ok handle

    let pdfDocumentDelete (document: Raven.Types.Resource) : unit =
        if not ((document.IsCurrent)) then
            ()
        else
            Runtime.destroyHandle Runtime.HandleKind.Resource document.Packed document.Value |> ignore

    /// The information of the document, shown by readers (the title in their window).
    let pdfDocumentSetTitle (document: Raven.Types.Resource) (title: string) : unit =
        if not ((document.IsCurrent)) then
            ()
        else
            R.Rpdf_document_set_title(document.Value, title)

    let pdfDocumentSetAuthor (document: Raven.Types.Resource) (author: string) : unit =
        if not ((document.IsCurrent)) then
            ()
        else
            R.Rpdf_document_set_author(document.Value, author)

    let pdfDocumentSetSubject (document: Raven.Types.Resource) (subject: string) : unit =
        if not ((document.IsCurrent)) then
            ()
        else
            R.Rpdf_document_set_subject(document.Value, subject)

    /// Adds a page of a size in points; drawing goes to it. Returns its index, -1 for an invalid size.
    let pdfDocumentAddPage (document: Raven.Types.Resource) (width: float32) (height: float32) : int =
        if not ((document.IsCurrent)) then
            0
        else
            let raw_value = R.Rpdf_document_add_page(document.Value, width, height)
            raw_value

    let pdfDocumentGetPageCount (document: Raven.Types.Resource) : int =
        if not ((document.IsCurrent)) then
            0
        else
            let raw_value = R.Rpdf_document_get_page_count(document.Value)
            raw_value

    let pdfDocumentSetFillColor (document: Raven.Types.Resource) (r: float32) (g: float32) (b: float32) (a: float32) : unit =
        if not ((document.IsCurrent)) then
            ()
        else
            R.Rpdf_document_set_fill_color(document.Value, r, g, b, a)

    let pdfDocumentSetStrokeColor (document: Raven.Types.Resource) (r: float32) (g: float32) (b: float32) (a: float32) : unit =
        if not ((document.IsCurrent)) then
            ()
        else
            R.Rpdf_document_set_stroke_color(document.Value, r, g, b, a)

    /// Width of the lines and outlines, in points (default 1).
    let pdfDocumentSetLineWidth (document: Raven.Types.Resource) (width: float32) : unit =
        if not ((document.IsCurrent)) then
            ()
        else
            R.Rpdf_document_set_line_width(document.Value, width)

    /// A rectangle, its corners rounded by `radius`; `paint` is a bitmask of RPdfPaint.
    let pdfDocumentDrawRect (document: Raven.Types.Resource) (x: float32) (y: float32) (width: float32) (height: float32) (radius: float32) (paint: Raven.Types.PdfPaint) : unit =
        if not ((document.IsCurrent)) then
            ()
        else
            R.Rpdf_document_draw_rect(document.Value, x, y, width, height, radius, uint32 (int paint))

    /// The ellipse inside a rectangle.
    let pdfDocumentDrawEllipse (document: Raven.Types.Resource) (x: float32) (y: float32) (width: float32) (height: float32) (paint: Raven.Types.PdfPaint) : unit =
        if not ((document.IsCurrent)) then
            ()
        else
            R.Rpdf_document_draw_ellipse(document.Value, x, y, width, height, uint32 (int paint))

    /// A line in the stroke color.
    let pdfDocumentDrawLine (document: Raven.Types.Resource) (x1: float32) (y1: float32) (x2: float32) (y2: float32) : unit =
        if not ((document.IsCurrent)) then
            ()
        else
            R.Rpdf_document_draw_line(document.Value, x1, y1, x2, y2)

    /// Adds a TrueType font (.ttf) to the document (the data is
    /// copied, and embedded in the file). Returns its number for
    /// Rpdf_document_set_font, -1 when it is not a TrueType font.
    let pdfDocumentAddFont (document: Raven.Types.Resource) (data: byte[]) : int =
        if not ((document.IsCurrent)) then
            0
        else
            let data_bytes = data
            Runtime.withPinned data_bytes (fun data_ptr data_len ->
                let raw_value = R.Rpdf_document_add_font(document.Value, data_ptr, data_len)
                raw_value
            )

    let pdfDocumentAddFontFromFile (document: Raven.Types.Resource) (path: string) : int =
        if not ((document.IsCurrent)) then
            0
        else
            let raw_value = R.Rpdf_document_add_font_from_file(document.Value, path)
            raw_value

    /// The font of the text drawn next: an RPdfFont or a number of Rpdf_document_add_font, a size in points, a bitmask of RPdfTextStyle.
    let pdfDocumentSetFont (document: Raven.Types.Resource) (font: int) (size: float32) (style: Raven.Types.PdfTextStyle) : unit =
        if not ((document.IsCurrent)) then
            ()
        else
            R.Rpdf_document_set_font(document.Value, font, size, uint32 (int style))

    /// Distance between two lines of text in the current font.
    let pdfDocumentGetLineHeight (document: Raven.Types.Resource) : float32 =
        if not ((document.IsCurrent)) then
            0.0f
        else
            let raw_value = R.Rpdf_document_get_line_height(document.Value)
            raw_value

    /// Width of a text in the current font, in points (of its widest line).
    let pdfDocumentMeasureText (document: Raven.Types.Resource) (text: string) : float32 =
        if not ((document.IsCurrent)) then
            0.0f
        else
            let raw_value = R.Rpdf_document_measure_text(document.Value, text)
            raw_value

    /// Text in the fill color, the top of its first line at y ('\n'
    /// starts a line below). Returns its width.
    let pdfDocumentDrawText (document: Raven.Types.Resource) (x: float32) (y: float32) (text: string) : float32 =
        if not ((document.IsCurrent)) then
            0.0f
        else
            let raw_value = R.Rpdf_document_draw_text(document.Value, x, y, text)
            raw_value

    /// Text wrapped at the spaces to fit `width`, each line placed by
    /// `align` (R_HALIGN_LEFT, R_HALIGN_CENTER or R_HALIGN_RIGHT). Returns the
    /// height it took.
    let pdfDocumentDrawParagraph (document: Raven.Types.Resource) (x: float32) (y: float32) (width: float32) (text: string) (align: Raven.Types.HAlign) : float32 =
        if not ((document.IsCurrent)) then
            0.0f
        else
            let raw_value = R.Rpdf_document_draw_paragraph(document.Value, x, y, width, text, enum<R.HAlign> (int align))
            raw_value

    /// What a window shows (Rwindow_capture), as a picture: a report of
    /// the screen, a chart. A width and height of 0: the size it has on the
    /// screen. Returns R_FALSE when the window cannot be captured.
    let pdfDocumentDrawWindow (document: Raven.Types.Resource) (window: Raven.Types.Window) (x: float32) (y: float32) (width: float32) (height: float32) : bool =
        if not ((document.IsCurrent) && (window.IsCurrent)) then
            false
        else
            let raw_value = R.Rpdf_document_draw_window(document.Value, window.Value, x, y, width, height)
            (raw_value <> 0)

    /// Writes the file. Returns R_FALSE when it cannot be written.
    let pdfDocumentSave (document: Raven.Types.Resource) (path: string) : bool =
        if not ((document.IsCurrent)) then
            false
        else
            let raw_value = R.Rpdf_document_save(document.Value, path)
            (raw_value <> 0)


module TextEditor =
    let getLength = TextEditorImpl.getLength
    let getLineCount = TextEditorImpl.getLineCount
    let getText = TextEditorImpl.getText
    let insertText = TextEditorImpl.insertText
    let setText = TextEditorImpl.setText

    /// text Initial content, or NULL.
    let create (text: string option) : Result<Raven.Types.Widget, RavenError> =
        let raw_value = R.Rtext_editor_create(Option.toObj text)
        if raw_value = R.R_INVALID_ID then
            Error (Raven.Error.lastOr "Rtext_editor_create")
        else Ok (Raven.Types.Widget.FromRaw raw_value)

    /// Returns: One line, without its line break. Valid until the next edit. NULL when `line` is out of range.
    let getLine (editor: Raven.Types.Widget) (line: int) : string option =
        if not ((editor.IsCurrent)) then
            None
        else
            let raw_value = R.Rtext_editor_get_line(editor.Value, line)
            Runtime.textOption raw_value

    let setCursor (editor: Raven.Types.Widget) (line: int) (column: int) : unit =
        if not ((editor.IsCurrent)) then
            ()
        else
            R.Rtext_editor_set_cursor(editor.Value, line, column)

    let getCursor (editor: Raven.Types.Widget) : int * int =
        if not ((editor.IsCurrent)) then
            (0, 0)
        else
            let mutable out_line = 0
            let mutable out_column = 0
            R.Rtext_editor_get_cursor(editor.Value, NativePtr.toNativeInt &&out_line, NativePtr.toNativeInt &&out_column)
            out_line, out_column

    /// Selects from one position to another; the cursor is on the second.
    let select (editor: Raven.Types.Widget) (from_line: int) (from_column: int) (to_line: int) (to_column: int) : unit =
        if not ((editor.IsCurrent)) then
            ()
        else
            R.Rtext_editor_select(editor.Value, from_line, from_column, to_line, to_column)

    let selectAll (editor: Raven.Types.Widget) : unit =
        if not ((editor.IsCurrent)) then
            ()
        else
            R.Rtext_editor_select_all(editor.Value)

    /// Start and end of the selection, in the order of the text. Returns R_FALSE when nothing is selected.
    let getSelection (editor: Raven.Types.Widget) : bool * int * int * int * int =
        if not ((editor.IsCurrent)) then
            (false, 0, 0, 0, 0)
        else
            let mutable out_from_line = 0
            let mutable out_from_column = 0
            let mutable out_to_line = 0
            let mutable out_to_column = 0
            let raw_value = R.Rtext_editor_get_selection(editor.Value, NativePtr.toNativeInt &&out_from_line, NativePtr.toNativeInt &&out_from_column, NativePtr.toNativeInt &&out_to_line, NativePtr.toNativeInt &&out_to_column)
            (raw_value <> 0), out_from_line, out_from_column, out_to_line, out_to_column

    /// Returns: The selected text, "" when there is none. Valid until the next call or the next edit.
    let getSelectedText (editor: Raven.Types.Widget) : string =
        if not ((editor.IsCurrent)) then
            ""
        else
            let raw_value = R.Rtext_editor_get_selected_text(editor.Value)
            Runtime.text raw_value

    /// Scrolls so that a line is visible.
    let scrollToLine (editor: Raven.Types.Widget) (line: int) : unit =
        if not ((editor.IsCurrent)) then
            ()
        else
            R.Rtext_editor_scroll_to_line(editor.Value, line)

    /// Adds a cursor (a caret) to the editor; the main cursor stays
    /// the main one. A cursor over another one, or at the place of another
    /// caret, becomes one with it. Rtext_editor_set_cursor,
    /// Rtext_editor_select and Rtext_editor_set_text go back to one cursor.
    let addCursor (editor: Raven.Types.Widget) (line: int) (column: int) : unit =
        if not ((editor.IsCurrent)) then
            ()
        else
            R.Rtext_editor_add_cursor(editor.Value, line, column)

    /// Adds a cursor that selects from one position to another (its caret on the second).
    let addSelection (editor: Raven.Types.Widget) (from_line: int) (from_column: int) (to_line: int) (to_column: int) : unit =
        if not ((editor.IsCurrent)) then
            ()
        else
            R.Rtext_editor_add_selection(editor.Value, from_line, from_column, to_line, to_column)

    /// Returns: The number of cursors, the main one included (1 at least).
    let getCursorCount (editor: Raven.Types.Widget) : int =
        if not ((editor.IsCurrent)) then
            0
        else
            let raw_value = R.Rtext_editor_get_cursor_count(editor.Value)
            raw_value

    /// A cursor by its index, in the order of the text (0 for the
    /// first): its caret and the anchor of its selection (the same position
    /// when nothing is selected). Returns R_FALSE when `index` is out of range.
    let getCursorAt (editor: Raven.Types.Widget) (index: int) : bool * int * int * int * int =
        if not ((editor.IsCurrent)) then
            (false, 0, 0, 0, 0)
        else
            let mutable out_line = 0
            let mutable out_column = 0
            let mutable out_anchor_line = 0
            let mutable out_anchor_column = 0
            let raw_value = R.Rtext_editor_get_cursor_at(editor.Value, index, NativePtr.toNativeInt &&out_line, NativePtr.toNativeInt &&out_column, NativePtr.toNativeInt &&out_anchor_line, NativePtr.toNativeInt &&out_anchor_column)
            (raw_value <> 0), out_line, out_column, out_anchor_line, out_anchor_column

    /// Returns: The index of the main cursor, in the order of Rtext_editor_get_cursor_at.
    let getMainCursor (editor: Raven.Types.Widget) : int =
        if not ((editor.IsCurrent)) then
            0
        else
            let raw_value = R.Rtext_editor_get_main_cursor(editor.Value)
            raw_value

    /// Back to the main cursor alone, as Escape does.
    let clearCursors (editor: Raven.Types.Widget) : unit =
        if not ((editor.IsCurrent)) then
            ()
        else
            R.Rtext_editor_clear_cursors(editor.Value)

    /// What Ctrl+D does: with nothing selected, selects the word at
    /// each caret; else adds a cursor on the next occurrence of the main
    /// selection (with its case, a whole word when it was selected so) that no
    /// cursor selects, going on from the start of the text. Returns R_FALSE
    /// when there is none.
    let addNextOccurrence (editor: Raven.Types.Widget) : bool =
        if not ((editor.IsCurrent)) then
            false
        else
            let raw_value = R.Rtext_editor_add_next_occurrence(editor.Value)
            (raw_value <> 0)

    /// What Ctrl+Shift+L does: a cursor on every occurrence of the main selection (or of the word at the caret). Returns their number.
    let selectAllOccurrences (editor: Raven.Types.Widget) : int =
        if not ((editor.IsCurrent)) then
            0
        else
            let raw_value = R.Rtext_editor_select_all_occurrences(editor.Value)
            raw_value

    /// Folds the region that starts at a line: the lines after it, up
    /// to the one before the bracket that closes it (or to the last one more
    /// indented), are hidden. When the line starts none, or it is folded
    /// already, the nearest region around the line is folded. Cursors in it
    /// go to the end of its first line. Returns R_FALSE when there is none.
    /// Line numbers stay those of the text. Folds follow the lines when text
    /// is added or removed elsewhere; editing a hidden line (or the line break
    /// of the first line) unfolds its region, and so does a match of the
    /// search or a cursor that goes into it.
    let fold (editor: Raven.Types.Widget) (line: int) : bool =
        if not ((editor.IsCurrent)) then
            false
        else
            let raw_value = R.Rtext_editor_fold(editor.Value, line)
            (raw_value <> 0)

    /// Unfolds the region that starts at a line, or what hides it. Returns R_FALSE when nothing was folded there.
    let unfold (editor: Raven.Types.Widget) (line: int) : bool =
        if not ((editor.IsCurrent)) then
            false
        else
            let raw_value = R.Rtext_editor_unfold(editor.Value, line)
            (raw_value <> 0)

    /// Folds every region, those inside others too.
    let foldAll (editor: Raven.Types.Widget) : unit =
        if not ((editor.IsCurrent)) then
            ()
        else
            R.Rtext_editor_fold_all(editor.Value)

    let unfoldAll (editor: Raven.Types.Widget) : unit =
        if not ((editor.IsCurrent)) then
            ()
        else
            R.Rtext_editor_unfold_all(editor.Value)

    /// Returns: R_TRUE when a folded region starts at this line.
    let isFolded (editor: Raven.Types.Widget) (line: int) : bool =
        if not ((editor.IsCurrent)) then
            false
        else
            let raw_value = R.Rtext_editor_is_folded(editor.Value, line)
            (raw_value <> 0)

    /// Returns: R_TRUE when the line is hidden in a folded region.
    let isLineHidden (editor: Raven.Types.Widget) (line: int) : bool =
        if not ((editor.IsCurrent)) then
            false
        else
            let raw_value = R.Rtext_editor_is_line_hidden(editor.Value, line)
            (raw_value <> 0)

    /// Returns: The last line of the region that starts at a line (folded or not), -1 when it starts none.
    let getFoldEnd (editor: Raven.Types.Widget) (line: int) : int =
        if not ((editor.IsCurrent)) then
            0
        else
            let raw_value = R.Rtext_editor_get_fold_end(editor.Value, line)
            raw_value

    /// R_FALSE unfolds everything and stops folding: no markers, and
    /// Ctrl+Shift+[ / ] go to the shortcuts of the window. On by default.
    /// XML: Folding="false".
    let setFolding (editor: Raven.Types.Widget) (enabled: bool) : unit =
        if not ((editor.IsCurrent)) then
            ()
        else
            R.Rtext_editor_set_folding(editor.Value, (if enabled then 1 else 0))

    let getFolding (editor: Raven.Types.Widget) : bool =
        if not ((editor.IsCurrent)) then
            false
        else
            let raw_value = R.Rtext_editor_get_folding(editor.Value)
            (raw_value <> 0)

    let undo (editor: Raven.Types.Widget) : unit =
        if not ((editor.IsCurrent)) then
            ()
        else
            R.Rtext_editor_undo(editor.Value)

    let redo (editor: Raven.Types.Widget) : unit =
        if not ((editor.IsCurrent)) then
            ()
        else
            R.Rtext_editor_redo(editor.Value)

    let canUndo (editor: Raven.Types.Widget) : bool =
        if not ((editor.IsCurrent)) then
            false
        else
            let raw_value = R.Rtext_editor_can_undo(editor.Value)
            (raw_value <> 0)

    let canRedo (editor: Raven.Types.Widget) : bool =
        if not ((editor.IsCurrent)) then
            false
        else
            let raw_value = R.Rtext_editor_can_redo(editor.Value)
            (raw_value <> 0)

    /// A read-only editor can still be scrolled, selected and copied.
    let setReadOnly (editor: Raven.Types.Widget) (read_only: bool) : unit =
        if not ((editor.IsCurrent)) then
            ()
        else
            R.Rtext_editor_set_read_only(editor.Value, (if read_only then 1 else 0))

    /// Long lines continue on the next row instead of scrolling sideways. Off by default.
    let setWordWrap (editor: Raven.Types.Widget) (enabled: bool) : unit =
        if not ((editor.IsCurrent)) then
            ()
        else
            R.Rtext_editor_set_word_wrap(editor.Value, (if enabled then 1 else 0))

    /// Shows the line numbers in a margin. Off by default.
    let setLineNumbers (editor: Raven.Types.Widget) (enabled: bool) : unit =
        if not ((editor.IsCurrent)) then
            ()
        else
            R.Rtext_editor_set_line_numbers(editor.Value, (if enabled then 1 else 0))

    /// Width of a tab, in spaces (4 by default).
    let setTabSize (editor: Raven.Types.Widget) (spaces: int) : unit =
        if not ((editor.IsCurrent)) then
            ()
        else
            R.Rtext_editor_set_tab_size(editor.Value, spaces)

    /// R_TRUE makes the Tab key insert spaces instead of a tab character. Off by default.
    let setTabInsertsSpaces (editor: Raven.Types.Widget) (enabled: bool) : unit =
        if not ((editor.IsCurrent)) then
            ()
        else
            R.Rtext_editor_set_tab_inserts_spaces(editor.Value, (if enabled then 1 else 0))

    /// The same as Rtext_editor_set_language with "XML", "C" or NULL.
    let setSyntax (editor: Raven.Types.Widget) (syntax: Raven.Types.Syntax) : unit =
        if not ((editor.IsCurrent)) then
            ()
        else
            R.Rtext_editor_set_syntax(editor.Value, enum<R.Syntax> (int syntax))

    /// font R_INVALID_ID uses the font of the theme (or the fixed-width
    /// font, with a language).
    /// size 0 uses the font size of the theme.
    let setFont (editor: Raven.Types.Widget) (font: Raven.Types.Font option) (size: float32) : unit =
        if not ((editor.IsCurrent) && ((match font with None -> true | Some value -> value.IsCurrent))) then
            ()
        else
            R.Rtext_editor_set_font(editor.Value, (match font with Some value -> value.Value | None -> R.R_INVALID_ID), size)

    /// Text shown, dimmed, while the editor is empty.
    let setPlaceholder (editor: Raven.Types.Widget) (text: string) : unit =
        if not ((editor.IsCurrent)) then
            ()
        else
            R.Rtext_editor_set_placeholder(editor.Value, text)

    /// Zoom of the text: a factor of its font size, 1 = 100 % (0.5 .. 4).
    /// The user zooms with Ctrl + wheel (around the pointer), Ctrl + '+',
    /// Ctrl + '-' and Ctrl + 0 (back to 100 %), keypad included. Set by the
    /// program, the top of the view stays and the zoom callback is not called.
    /// XML: Zoom="1.25".
    let setZoom (editor: Raven.Types.Widget) (zoom: float32) : unit =
        if not ((editor.IsCurrent)) then
            ()
        else
            R.Rtext_editor_set_zoom(editor.Value, zoom)

    let getZoom (editor: Raven.Types.Widget) : float32 =
        if not ((editor.IsCurrent)) then
            0.0f
        else
            let raw_value = R.Rtext_editor_get_zoom(editor.Value)
            raw_value

    /// R_FALSE: Ctrl + wheel and the keys do not zoom (the wheel scrolls). On by default. XML: Zoomable="false".
    let setZoomable (editor: Raven.Types.Widget) (zoomable: bool) : unit =
        if not ((editor.IsCurrent)) then
            ()
        else
            R.Rtext_editor_set_zoomable(editor.Value, (if zoomable then 1 else 0))

    let languageGetCount () : int =
        let raw_value = R.Rlanguage_get_count()
        raw_value

    let languageGetName (index: int) : string option =
        let raw_value = R.Rlanguage_get_name(index)
        Runtime.textOption raw_value

    /// Returns: The name of the language of a file, from its extension, or NULL.
    let languageForFile (path: string) : string option =
        let raw_value = R.Rlanguage_for_file(path)
        Runtime.textOption raw_value

    /// Gives the editor a language, by name ("C++", "Python"...), by
    /// another usual name ("cpp", "js") or by the extension of its files
    /// ("rs"). NULL or "" removes it. An editor with a language uses the
    /// fixed-width font unless it was given a font.
    let setLanguage (editor: Raven.Types.Widget) (name: string option) : unit =
        if not ((editor.IsCurrent)) then
            ()
        else
            R.Rtext_editor_set_language(editor.Value, Option.toObj name)

    /// Returns: The name of the language of the editor, or "".
    let getLanguage (editor: Raven.Types.Widget) : string =
        if not ((editor.IsCurrent)) then
            ""
        else
            let raw_value = R.Rtext_editor_get_language(editor.Value)
            Runtime.text raw_value

    /// R_TRUE makes the editor an editor of Markdown (the "Markdown"
    /// language; Markdown="true" in XML): the text stays as it is written,
    /// and what it formats shows while typing, strong text in bold,
    /// emphasized text in italic, titles in bold, code, links and marks in
    /// their colors. A label with Rlabel_set_markdown shows the same text
    /// formatted. R_FALSE removes the language.
    let setMarkdown (editor: Raven.Types.Widget) (enabled: bool) : unit =
        if not ((editor.IsCurrent)) then
            ()
        else
            R.Rtext_editor_set_markdown(editor.Value, (if enabled then 1 else 0))

    let getMarkdown (editor: Raven.Types.Widget) : bool =
        if not ((editor.IsCurrent)) then
            false
        else
            let raw_value = R.Rtext_editor_get_markdown(editor.Value)
            (raw_value <> 0)

    /// Underlines the misspelled words with a wavy line (R_COLOR_SPELLING);
    /// a right click on one offers corrections (see SPELL CHECKING in
    /// raven_controls.h). Only the lines shown are checked, again when they
    /// change. Off by default: it is meant for prose, not for code.
    let setSpellCheck (editor: Raven.Types.Widget) (enabled: bool) : unit =
        if not ((editor.IsCurrent)) then
            ()
        else
            R.Rtext_editor_set_spell_check(editor.Value, (if enabled then 1 else 0))

    let getSpellCheck (editor: Raven.Types.Widget) : bool =
        if not ((editor.IsCurrent)) then
            false
        else
            let raw_value = R.Rtext_editor_get_spell_check(editor.Value)
            (raw_value <> 0)

    /// Language of the spell checking ("en_US", "fr"...). NULL: the default (Rspell_set_language).
    let setSpellLanguage (editor: Raven.Types.Widget) (language: string option) : unit =
        if not ((editor.IsCurrent)) then
            ()
        else
            R.Rtext_editor_set_spell_language(editor.Value, Option.toObj language)

    /// What the language of the editor makes of the character at a
    /// position: the colors come from it. R_TOKEN_TEXT without a language.
    let getToken (editor: Raven.Types.Widget) (line: int) (column: int) : Raven.Types.Token =
        if not ((editor.IsCurrent)) then
            enum<Raven.Types.Token> 0
        else
            let raw_value = R.Rtext_editor_get_token(editor.Value, line, column)
            enum<Raven.Types.Token> (int raw_value)

    /// R_FALSE stops the editor from proposing words by itself; Ctrl+Space still does. On by default.
    let setCompletion (editor: Raven.Types.Widget) (enabled: bool) : unit =
        if not ((editor.IsCurrent)) then
            ()
        else
            R.Rtext_editor_set_completion(editor.Value, (if enabled then 1 else 0))

    /// Proposes words for what is before the cursor, as Ctrl+Space does.
    let showCompletions (editor: Raven.Types.Widget) : unit =
        if not ((editor.IsCurrent)) then
            ()
        else
            R.Rtext_editor_show_completions(editor.Value)

    let isCompleting (editor: Raven.Types.Widget) : bool =
        if not ((editor.IsCurrent)) then
            false
        else
            let raw_value = R.Rtext_editor_is_completing(editor.Value)
            (raw_value <> 0)

    /// Adds a proposal. Only from a completion callback. Proposals that
    /// do not start with the prefix are left out; the others keep the order
    /// they were added in.
    /// detail A few words shown beside it ("function", "int"), or NULL.
    let addCompletion (editor: Raven.Types.Widget) (text: string) (detail: string option) : unit =
        if not ((editor.IsCurrent)) then
            ()
        else
            R.Rtext_editor_add_completion(editor.Value, text, Option.toObj detail)

    /// Adds a proposal that writes another text than the one it shows
    /// and is matched on: "Threshold", listed and filtered as such, that
    /// writes "Threshold(" when chosen. Only from a completion callback.
    /// insert What replaces the word being typed; NULL or "" is `text`.
    let addCompletionInsert (editor: Raven.Types.Widget) (text: string) (detail: string option) (insert: string option) : unit =
        if not ((editor.IsCurrent)) then
            ()
        else
            R.Rtext_editor_add_completion_insert(editor.Value, text, Option.toObj detail, Option.toObj insert)

    /// R_FALSE leaves the words of the language and the names of the
    /// text out of the proposals: only the completion callback's are listed
    /// (a language server that knows better). On by default.
    let setCompletionWords (editor: Raven.Types.Widget) (enabled: bool) : unit =
        if not ((editor.IsCurrent)) then
            ()
        else
            R.Rtext_editor_set_completion_words(editor.Value, (if enabled then 1 else 0))

    /// R_FALSE stops the editor from closing brackets and quotes and
    /// from indenting after them. On by default; it only acts with a language.
    let setAutoPairs (editor: Raven.Types.Widget) (enabled: bool) : unit =
        if not ((editor.IsCurrent)) then
            ()
        else
            R.Rtext_editor_set_auto_pairs(editor.Value, (if enabled then 1 else 0))

    /// Underlines a part of a line and attaches a message to it, shown
    /// when the pointer rests there: an error of a compiler, a warning.
    /// Markers follow their line when text is added or removed above it, and
    /// go away when their own line is edited.
    /// to_column -1 for the end of the line.
    let addMarker (editor: Raven.Types.Widget) (line: int) (from_column: int) (to_column: int) (kind: Raven.Types.MarkerKind) (message: string) : unit =
        if not ((editor.IsCurrent)) then
            ()
        else
            R.Rtext_editor_add_marker(editor.Value, line, from_column, to_column, enum<R.MarkerKind> (int kind), message)

    let clearMarkers (editor: Raven.Types.Widget) : unit =
        if not ((editor.IsCurrent)) then
            ()
        else
            R.Rtext_editor_clear_markers(editor.Value)

    let getMarkerCount (editor: Raven.Types.Widget) : int =
        if not ((editor.IsCurrent)) then
            0
        else
            let raw_value = R.Rtext_editor_get_marker_count(editor.Value)
            raw_value

    /// Sets what is searched for, with RSearchFlags, and shows every
    /// match of the visible text (theme colors R_COLOR_SEARCH_MATCH and
    /// R_COLOR_SEARCH_CURRENT). A match lies on one line: a query with a line
    /// break finds nothing. NULL or "" clears the search. The selection does
    /// not move; Rtext_editor_find_next goes to a match.
    let setSearch (editor: Raven.Types.Widget) (query: string option) (flags: Raven.Types.SearchFlags) : unit =
        if not ((editor.IsCurrent)) then
            ()
        else
            R.Rtext_editor_set_search(editor.Value, Option.toObj query, uint32 (int flags))

    /// Returns: The text searched for, "" when there is none.
    let getSearch (editor: Raven.Types.Widget) : string =
        if not ((editor.IsCurrent)) then
            ""
        else
            let raw_value = R.Rtext_editor_get_search(editor.Value)
            Runtime.text raw_value

    /// Returns: The RSearchFlags of the search.
    let getSearchFlags (editor: Raven.Types.Widget) : Raven.Types.SearchFlags =
        if not ((editor.IsCurrent)) then
            enum<Raven.Types.SearchFlags> 0
        else
            let raw_value = R.Rtext_editor_get_search_flags(editor.Value)
            enum<Raven.Types.SearchFlags> (int raw_value)

    /// Returns: What is wrong with the regular expression searched for (R_SEARCH_REGEX), in English; "" when it is valid. An expression that is not valid finds nothing.
    let getSearchError (editor: Raven.Types.Widget) : string =
        if not ((editor.IsCurrent)) then
            ""
        else
            let raw_value = R.Rtext_editor_get_search_error(editor.Value)
            Runtime.text raw_value

    /// Selects the next match after the selection (or the cursor),
    /// going on from the start of the text after its end, and scrolls to it.
    /// Returns R_FALSE when the text has no match.
    let findNext (editor: Raven.Types.Widget) : bool =
        if not ((editor.IsCurrent)) then
            false
        else
            let raw_value = R.Rtext_editor_find_next(editor.Value)
            (raw_value <> 0)

    /// The same, toward the start: the match before the selection, from the end of the text after its start.
    let findPrevious (editor: Raven.Types.Widget) : bool =
        if not ((editor.IsCurrent)) then
            false
        else
            let raw_value = R.Rtext_editor_find_previous(editor.Value)
            (raw_value <> 0)

    /// Returns: The number of matches in the whole text. Counted once per change of the text or of the search.
    let getMatchCount (editor: Raven.Types.Widget) : int =
        if not ((editor.IsCurrent)) then
            0
        else
            let raw_value = R.Rtext_editor_get_match_count(editor.Value)
            raw_value

    /// Returns: The index of the selected match (0 for the first in the text), -1 when the selection is not a match.
    let getMatchIndex (editor: Raven.Types.Widget) : int =
        if not ((editor.IsCurrent)) then
            0
        else
            let raw_value = R.Rtext_editor_get_match_index(editor.Value)
            raw_value

    /// Where a match is: its line and the columns of its first byte and
    /// of the byte after it. Returns R_FALSE when `index` is out of range.
    let getMatch (editor: Raven.Types.Widget) (index: int) : bool * int * int * int =
        if not ((editor.IsCurrent)) then
            (false, 0, 0, 0)
        else
            let mutable out_line = 0
            let mutable out_from_column = 0
            let mutable out_to_column = 0
            let raw_value = R.Rtext_editor_get_match(editor.Value, index, NativePtr.toNativeInt &&out_line, NativePtr.toNativeInt &&out_from_column, NativePtr.toNativeInt &&out_to_column)
            (raw_value <> 0), out_line, out_from_column, out_to_column

    /// Selects a match by its index and scrolls to it. Returns R_FALSE when `index` is out of range.
    let selectMatch (editor: Raven.Types.Widget) (index: int) : bool =
        if not ((editor.IsCurrent)) then
            false
        else
            let raw_value = R.Rtext_editor_select_match(editor.Value, index)
            (raw_value <> 0)

    /// Replaces the selected match by `replacement` (where $1 is a
    /// group of a regular expression: R_SEARCH_REGEX), as one step of the
    /// history, then selects the next match. When the selection is not a
    /// match, only selects the next one (the user sees what will be replaced).
    /// Returns R_TRUE when something was replaced. As with
    /// Rtext_editor_insert_text, the changed callback is called.
    let replace (editor: Raven.Types.Widget) (replacement: string) : bool =
        if not ((editor.IsCurrent)) then
            false
        else
            let raw_value = R.Rtext_editor_replace(editor.Value, replacement)
            (raw_value <> 0)

    /// Replaces every match by `replacement`, as a single step of the
    /// history (one undo puts them all back). Returns the number of matches
    /// replaced.
    let replaceAll (editor: Raven.Types.Widget) (replacement: string) : int =
        if not ((editor.IsCurrent)) then
            0
        else
            let raw_value = R.Rtext_editor_replace_all(editor.Value, replacement)
            raw_value

    /// Opens the find bar of the editor (Ctrl+F), with the row to
    /// replace when `replace` is R_TRUE (Ctrl+H), and gives it the keyboard.
    /// Text selected on one line becomes the text searched for.
    /// Its texts are English unless the locale has the keys Raven.Find,
    /// Raven.Replace, Raven.ReplaceAll, Raven.FindNoResults, Raven.FindCount
    /// ("{0} of {1}"), Raven.FindMatchCase, Raven.FindWholeWord,
    /// Raven.FindPrevious, Raven.FindNext, Raven.FindClose and
    /// Raven.FindToggleReplace.
    let showFind (editor: Raven.Types.Widget) (replace: bool) : unit =
        if not ((editor.IsCurrent)) then
            ()
        else
            R.Rtext_editor_show_find(editor.Value, (if replace then 1 else 0))

    /// Closes the find bar; the matches are no longer shown, F3 still goes to the next one.
    let hideFind (editor: Raven.Types.Widget) : unit =
        if not ((editor.IsCurrent)) then
            ()
        else
            R.Rtext_editor_hide_find(editor.Value)

    let isFindShown (editor: Raven.Types.Widget) : bool =
        if not ((editor.IsCurrent)) then
            false
        else
            let raw_value = R.Rtext_editor_is_find_shown(editor.Value)
            (raw_value <> 0)

    /// R_FALSE removes the find bar and its keys (Ctrl+F, Ctrl+H, F3,
    /// Cmd+G), which then go to the shortcuts of the window: for an
    /// application with its own search, built on Rtext_editor_set_search. On
    /// by default. XML: FindBar="false".
    let setFindBar (editor: Raven.Types.Widget) (enabled: bool) : unit =
        if not ((editor.IsCurrent)) then
            ()
        else
            R.Rtext_editor_set_find_bar(editor.Value, (if enabled then 1 else 0))

    /// Color of a kind of token in the theme in use, instead of the
    /// one Raven picks for dark and for light themes. Theme files set them
    /// with &lt;Syntax Keyword="#FF7AB2" String="..."/&gt;.
    let themeSetTokenColor (token: Raven.Types.Token) (r: float32) (g: float32) (b: float32) (a: float32) : unit =
        R.Rtheme_set_token_color(enum<R.Token> (int token), r, g, b, a)

    let themeGetTokenColor (token: Raven.Types.Token) : float32 * float32 * float32 * float32 =
        let mutable out_r = 0.0f
        let mutable out_g = 0.0f
        let mutable out_b = 0.0f
        let mutable out_a = 0.0f
        R.Rtheme_get_token_color(enum<R.Token> (int token), NativePtr.toNativeInt &&out_r, NativePtr.toNativeInt &&out_g, NativePtr.toNativeInt &&out_b, NativePtr.toNativeInt &&out_a)
        out_r, out_g, out_b, out_a

    /// Back to the colors Raven picks.
    let themeClearTokenColors () : unit =
        R.Rtheme_clear_token_colors()

    let richTextEditorCreate () : Result<Raven.Types.Widget, RavenError> =
        let raw_value = R.Rrich_text_editor_create()
        if raw_value = R.R_INVALID_ID then
            Error (Raven.Error.lastOr "Rrich_text_editor_create")
        else Ok (Raven.Types.Widget.FromRaw raw_value)

    /// Replaces the document with Markdown (CommonMark: titles, lists, quotes, code, emphasis, links; &lt;u&gt; for underlined). Clears the history. XML: the text inside the element, or Markdown.
    let richTextEditorSetMarkdown (editor: Raven.Types.Widget) (markdown: string) : unit =
        if not ((editor.IsCurrent)) then
            ()
        else
            R.Rrich_text_editor_set_markdown(editor.Value, markdown)

    /// The document as Markdown; set_markdown gives the same document back. Valid until the next call.
    let richTextEditorGetMarkdown (editor: Raven.Types.Widget) : string =
        if not ((editor.IsCurrent)) then
            ""
        else
            let raw_value = R.Rrich_text_editor_get_markdown(editor.Value)
            Runtime.text raw_value

    /// Replaces the document with HTML, keeping what it can hold. Clears the history. XML: Html.
    let richTextEditorSetHtml (editor: Raven.Types.Widget) (html: string) : unit =
        if not ((editor.IsCurrent)) then
            ()
        else
            R.Rrich_text_editor_set_html(editor.Value, html)

    /// The document as HTML (a fragment: h1-h3, p, ul / ol / li, blockquote, pre, strong, em, u, s, code, a). Valid until the next call.
    let richTextEditorGetHtml (editor: Raven.Types.Widget) : string =
        if not ((editor.IsCurrent)) then
            ""
        else
            let raw_value = R.Rrich_text_editor_get_html(editor.Value)
            Runtime.text raw_value

    /// Replaces the document with plain text: a paragraph per line. Clears the history.
    let richTextEditorSetText (editor: Raven.Types.Widget) (text: string) : unit =
        if not ((editor.IsCurrent)) then
            ()
        else
            R.Rrich_text_editor_set_text(editor.Value, text)

    /// The text without its looks, a line per paragraph. Valid until the next call.
    let richTextEditorGetText (editor: Raven.Types.Widget) : string =
        if not ((editor.IsCurrent)) then
            ""
        else
            let raw_value = R.Rrich_text_editor_get_text(editor.Value)
            Runtime.text raw_value

    /// Types plain text in place of the selection, as one step of the history (the changed callback is called).
    let richTextEditorInsertText (editor: Raven.Types.Widget) (text: string) : unit =
        if not ((editor.IsCurrent)) then
            ()
        else
            R.Rrich_text_editor_insert_text(editor.Value, text)

    /// Puts HTML in place of the selection, as pasting it would (one step of the history).
    let richTextEditorInsertHtml (editor: Raven.Types.Widget) (html: string) : unit =
        if not ((editor.IsCurrent)) then
            ()
        else
            R.Rrich_text_editor_insert_html(editor.Value, html)

    /// Puts Markdown in place of the selection (one step of the history).
    let richTextEditorInsertMarkdown (editor: Raven.Types.Widget) (markdown: string) : unit =
        if not ((editor.IsCurrent)) then
            ()
        else
            R.Rrich_text_editor_insert_markdown(editor.Value, markdown)

    let richTextEditorGetParagraphCount (editor: Raven.Types.Widget) : int =
        if not ((editor.IsCurrent)) then
            0
        else
            let raw_value = R.Rrich_text_editor_get_paragraph_count(editor.Value)
            raw_value

    /// The text of a paragraph, without its looks. Valid until the next call.
    let richTextEditorGetParagraphText (editor: Raven.Types.Widget) (paragraph: int) : string =
        if not ((editor.IsCurrent)) then
            ""
        else
            let raw_value = R.Rrich_text_editor_get_paragraph_text(editor.Value, paragraph)
            Runtime.text raw_value

    let richTextEditorGetParagraphBlock (editor: Raven.Types.Widget) (paragraph: int) : Raven.Types.RichTextBlock =
        if not ((editor.IsCurrent)) then
            enum<Raven.Types.RichTextBlock> 0
        else
            let raw_value = R.Rrich_text_editor_get_paragraph_block(editor.Value, paragraph)
            enum<Raven.Types.RichTextBlock> (int raw_value)

    /// How deep an item of a list is (0: not in another list).
    let richTextEditorGetParagraphIndent (editor: Raven.Types.Widget) (paragraph: int) : int =
        if not ((editor.IsCurrent)) then
            0
        else
            let raw_value = R.Rrich_text_editor_get_paragraph_indent(editor.Value, paragraph)
            raw_value

    /// The looks (RRichTextStyle) of the character at `offset` of a paragraph.
    let richTextEditorGetStyleAt (editor: Raven.Types.Widget) (paragraph: int) (offset: int) : Raven.Types.RichTextStyle =
        if not ((editor.IsCurrent)) then
            enum<Raven.Types.RichTextStyle> 0
        else
            let raw_value = R.Rrich_text_editor_get_style_at(editor.Value, paragraph, offset)
            enum<Raven.Types.RichTextStyle> (int raw_value)

    /// Selects from the anchor to the caret (equal: no selection, the caret there).
    let richTextEditorSetSelection (editor: Raven.Types.Widget) (anchor_paragraph: int) (anchor_offset: int) (caret_paragraph: int) (caret_offset: int) : unit =
        if not ((editor.IsCurrent)) then
            ()
        else
            R.Rrich_text_editor_set_selection(editor.Value, anchor_paragraph, anchor_offset, caret_paragraph, caret_offset)

    let richTextEditorGetSelection (editor: Raven.Types.Widget) : int * int * int * int =
        if not ((editor.IsCurrent)) then
            (0, 0, 0, 0)
        else
            let mutable out_anchor_paragraph = 0
            let mutable out_anchor_offset = 0
            let mutable out_caret_paragraph = 0
            let mutable out_caret_offset = 0
            R.Rrich_text_editor_get_selection(editor.Value, NativePtr.toNativeInt &&out_anchor_paragraph, NativePtr.toNativeInt &&out_anchor_offset, NativePtr.toNativeInt &&out_caret_paragraph, NativePtr.toNativeInt &&out_caret_offset)
            out_anchor_paragraph, out_anchor_offset, out_caret_paragraph, out_caret_offset

    let richTextEditorSelectAll (editor: Raven.Types.Widget) : unit =
        if not ((editor.IsCurrent)) then
            ()
        else
            R.Rrich_text_editor_select_all(editor.Value)

    /// The selected text, without its looks. Valid until the next call.
    let richTextEditorGetSelectedText (editor: Raven.Types.Widget) : string =
        if not ((editor.IsCurrent)) then
            ""
        else
            let raw_value = R.Rrich_text_editor_get_selected_text(editor.Value)
            Runtime.text raw_value

    /// Turns looks (RRichTextStyle, R_RICH_TEXT_LINK aside) on or off
    /// over the selection; with no selection, for what is typed next at the
    /// caret.
    let richTextEditorSetStyle (editor: Raven.Types.Widget) (style: Raven.Types.RichTextStyle) (enabled: bool) : unit =
        if not ((editor.IsCurrent)) then
            ()
        else
            R.Rrich_text_editor_set_style(editor.Value, uint32 (int style), (if enabled then 1 else 0))

    /// Turns a look off where all the selection has it, else on (Ctrl+B...).
    let richTextEditorToggleStyle (editor: Raven.Types.Widget) (style: Raven.Types.RichTextStyle) : unit =
        if not ((editor.IsCurrent)) then
            ()
        else
            R.Rrich_text_editor_toggle_style(editor.Value, uint32 (int style))

    /// The looks the whole selection has (with no selection: those
    /// that what is typed will have), R_RICH_TEXT_LINK when some of it is a link.
    let richTextEditorGetStyle (editor: Raven.Types.Widget) : Raven.Types.RichTextStyle =
        if not ((editor.IsCurrent)) then
            enum<Raven.Types.RichTextStyle> 0
        else
            let raw_value = R.Rrich_text_editor_get_style(editor.Value)
            enum<Raven.Types.RichTextStyle> (int raw_value)

    /// Makes the paragraphs of the selection of a kind. Lines of code lose their looks.
    let richTextEditorSetBlock (editor: Raven.Types.Widget) (block: Raven.Types.RichTextBlock) : unit =
        if not ((editor.IsCurrent)) then
            ()
        else
            R.Rrich_text_editor_set_block(editor.Value, enum<R.RichTextBlock> (int block))

    /// The kind of the paragraph of the caret.
    let richTextEditorGetBlock (editor: Raven.Types.Widget) : Raven.Types.RichTextBlock =
        if not ((editor.IsCurrent)) then
            enum<Raven.Types.RichTextBlock> 0
        else
            let raw_value = R.Rrich_text_editor_get_block(editor.Value)
            enum<Raven.Types.RichTextBlock> (int raw_value)

    /// Indents (`levels` &gt; 0) or outdents the items of lists of the selection (Tab, Shift+Tab).
    let richTextEditorIndent (editor: Raven.Types.Widget) (levels: int) : unit =
        if not ((editor.IsCurrent)) then
            ()
        else
            R.Rrich_text_editor_indent(editor.Value, levels)

    /// Makes the selection a link to `url` (NULL or "": no link any
    /// more). With no selection: the link the caret is in; outside of any, the
    /// address is typed as a link.
    let richTextEditorSetLink (editor: Raven.Types.Widget) (url: string option) : unit =
        if not ((editor.IsCurrent)) then
            ()
        else
            R.Rrich_text_editor_set_link(editor.Value, Option.toObj url)

    /// The address of the link at the caret (or at the start of the selection), NULL when there is none.
    let richTextEditorGetLink (editor: Raven.Types.Widget) : string option =
        if not ((editor.IsCurrent)) then
            None
        else
            let raw_value = R.Rrich_text_editor_get_link(editor.Value)
            Runtime.textOption raw_value

    /// Opens the bar where the address of the link of the selection is typed (Ctrl+K).
    let richTextEditorEditLink (editor: Raven.Types.Widget) : unit =
        if not ((editor.IsCurrent)) then
            ()
        else
            R.Rrich_text_editor_edit_link(editor.Value)

    let richTextEditorUndo (editor: Raven.Types.Widget) : bool =
        if not ((editor.IsCurrent)) then
            false
        else
            let raw_value = R.Rrich_text_editor_undo(editor.Value)
            (raw_value <> 0)

    let richTextEditorRedo (editor: Raven.Types.Widget) : bool =
        if not ((editor.IsCurrent)) then
            false
        else
            let raw_value = R.Rrich_text_editor_redo(editor.Value)
            (raw_value <> 0)

    let richTextEditorCanUndo (editor: Raven.Types.Widget) : bool =
        if not ((editor.IsCurrent)) then
            false
        else
            let raw_value = R.Rrich_text_editor_can_undo(editor.Value)
            (raw_value <> 0)

    let richTextEditorCanRedo (editor: Raven.Types.Widget) : bool =
        if not ((editor.IsCurrent)) then
            false
        else
            let raw_value = R.Rrich_text_editor_can_redo(editor.Value)
            (raw_value <> 0)

    let richTextEditorClearHistory (editor: Raven.Types.Widget) : unit =
        if not ((editor.IsCurrent)) then
            ()
        else
            R.Rrich_text_editor_clear_history(editor.Value)

    /// The text can be selected and copied, not changed; links follow on a plain click. XML: ReadOnly.
    let richTextEditorSetReadOnly (editor: Raven.Types.Widget) (read_only: bool) : unit =
        if not ((editor.IsCurrent)) then
            ()
        else
            R.Rrich_text_editor_set_read_only(editor.Value, (if read_only then 1 else 0))

    let richTextEditorIsReadOnly (editor: Raven.Types.Widget) : bool =
        if not ((editor.IsCurrent)) then
            false
        else
            let raw_value = R.Rrich_text_editor_is_read_only(editor.Value)
            (raw_value <> 0)

    /// Text shown while the document is empty. XML: Placeholder.
    let richTextEditorSetPlaceholder (editor: Raven.Types.Widget) (text: string) : unit =
        if not ((editor.IsCurrent)) then
            ()
        else
            R.Rrich_text_editor_set_placeholder(editor.Value, text)

    /// Shows or hides the toolbar (shown by default). XML: Toolbar.
    let richTextEditorSetToolbar (editor: Raven.Types.Widget) (visible: bool) : unit =
        if not ((editor.IsCurrent)) then
            ()
        else
            R.Rrich_text_editor_set_toolbar(editor.Value, (if visible then 1 else 0))

    let richTextEditorGetToolbar (editor: Raven.Types.Widget) : bool =
        if not ((editor.IsCurrent)) then
            false
        else
            let raw_value = R.Rrich_text_editor_get_toolbar(editor.Value)
            (raw_value <> 0)

    /// Formats what is typed as Markdown ("# ", "- ", **bold**...), on by default. XML: MarkdownShortcuts.
    let richTextEditorSetMarkdownShortcuts (editor: Raven.Types.Widget) (enabled: bool) : unit =
        if not ((editor.IsCurrent)) then
            ()
        else
            R.Rrich_text_editor_set_markdown_shortcuts(editor.Value, (if enabled then 1 else 0))

    /// Underlines the misspelled words (off by default; widgets/spelling.c, as TextEditor). XML: SpellCheck, SpellLanguage.
    let richTextEditorSetSpellCheck (editor: Raven.Types.Widget) (enabled: bool) : unit =
        if not ((editor.IsCurrent)) then
            ()
        else
            R.Rrich_text_editor_set_spell_check(editor.Value, (if enabled then 1 else 0))

    let richTextEditorSetSpellLanguage (editor: Raven.Types.Widget) (language: string) : unit =
        if not ((editor.IsCurrent)) then
            ()
        else
            R.Rrich_text_editor_set_spell_language(editor.Value, language)

    /// The font of the text (titles are made from it, code is in the monospace font) and its size (0: the theme's). XML: Font, TextSize.
    let richTextEditorSetFont (editor: Raven.Types.Widget) (font: Raven.Types.Font option) (size: float32) : unit =
        if not ((editor.IsCurrent) && ((match font with None -> true | Some value -> value.IsCurrent))) then
            ()
        else
            R.Rrich_text_editor_set_font(editor.Value, (match font with Some value -> value.Value | None -> R.R_INVALID_ID), size)

    /// Scrolls so that the caret is seen.
    let richTextEditorScrollToCaret (editor: Raven.Types.Widget) : unit =
        if not ((editor.IsCurrent)) then
            ()
        else
            R.Rrich_text_editor_scroll_to_caret(editor.Value)


module Shell =
    let dockAreaClosePanel = ShellImpl.dockAreaClosePanel
    let dockAreaDockPanel = ShellImpl.dockAreaDockPanel
    let dockAreaFloatPanel = ShellImpl.dockAreaFloatPanel
    let dockAreaMovePanel = ShellImpl.dockAreaMovePanel
    let windowSetIsland = ShellImpl.windowSetIsland
    let windowClosePopups = ControlsImpl.windowClosePopups

    /// title Text shown in the bar; NULL shows the title of the window.
    let headerBarCreate (title: string option) : Result<Raven.Types.Widget, RavenError> =
        let raw_value = R.Rheader_bar_create(Option.toObj title)
        if raw_value = R.R_INVALID_ID then
            Error (Raven.Error.lastOr "Rheader_bar_create")
        else Ok (Raven.Types.Widget.FromRaw raw_value)

    /// title NULL shows the title of the window.
    let headerBarSetTitle (bar: Raven.Types.Widget) (title: string option) : unit =
        if not ((bar.IsCurrent)) then
            ()
        else
            R.Rheader_bar_set_title(bar.Value, Option.toObj title)

    /// buttons Bitmask of RHeaderButtons. All by default; the maximize button only shows on a resizable window.
    let headerBarSetButtons (bar: Raven.Types.Widget) (buttons: Raven.Types.HeaderButtons) : unit =
        if not ((bar.IsCurrent)) then
            ()
        else
            R.Rheader_bar_set_buttons(bar.Value, uint32 (int buttons))

    /// side R_HALIGN_RIGHT: minimize, maximize, close, as on Windows.
    /// R_HALIGN_LEFT: three round colored buttons, as on macOS. Until it is
    /// set, the side is the one of the system the program runs on (left on
    /// macOS, right elsewhere), whatever the look.
    let headerBarSetButtonSide (bar: Raven.Types.Widget) (side: Raven.Types.HAlign) : unit =
        if not ((bar.IsCurrent)) then
            ()
        else
            R.Rheader_bar_set_button_side(bar.Value, enum<R.HAlign> (int side))

    /// align R_HALIGN_CENTER (default) or R_HALIGN_LEFT.
    let headerBarSetTitleAlign (bar: Raven.Types.Widget) (align: Raven.Types.HAlign) : unit =
        if not ((bar.IsCurrent)) then
            ()
        else
            R.Rheader_bar_set_title_align(bar.Value, enum<R.HAlign> (int align))

    /// R_TRUE: the title sits in a dark tab hanging from the top edge of
    /// the bar (slanted sides, round bottom corners). XML: TitleStyle="Notch".
    let headerBarSetTitleNotch (bar: Raven.Types.Widget) (notch: bool) : unit =
        if not ((bar.IsCurrent)) then
            ()
        else
            R.Rheader_bar_set_title_notch(bar.Value, (if notch then 1 else 0))

    /// R_FALSE removes the background of the bar: for a header that
    /// floats above the content (in an Overlay) or sits inside a glass panel.
    let headerBarSetBackground (bar: Raven.Types.Widget) (enabled: bool) : unit =
        if not ((bar.IsCurrent)) then
            ()
        else
            R.Rheader_bar_set_background(bar.Value, (if enabled then 1 else 0))

    let dockAreaCreate () : Result<Raven.Types.Widget, RavenError> =
        let raw_value = R.Rdock_area_create()
        if raw_value = R.R_INVALID_ID then
            Error (Raven.Error.lastOr "Rdock_area_create")
        else Ok (Raven.Types.Widget.FromRaw raw_value)

    /// Adds a panel. The dock area takes ownership of the widget.
    /// title    Text of its tab.
    /// side     Where it goes.
    /// relative A panel of the area to split or to share tabs with, or
    ///                 R_INVALID_ID for the whole area (with R_DOCK_TAB: the
    ///                 first group of tabs).
    /// size     Part of the split space given to the new panel, 0..1
    ///                 (0 = a half, or a quarter along the whole area).
    let dockAreaAddPanel (area: Raven.Types.Widget) (panel: Raven.Types.Widget) (title: string) (side: Raven.Types.DockSide) (relative: Raven.Types.Widget option) (size: float32) : unit =
        if not ((area.IsCurrent) && (panel.IsCurrent) && ((match relative with None -> true | Some value -> value.IsCurrent))) then
            ()
        else
            R.Rdock_area_add_panel(area.Value, panel.Value, title, enum<R.DockSide> (int side), (match relative with Some value -> value.Value | None -> R.R_INVALID_ID), size)

    let dockAreaSetPanelTitle (area: Raven.Types.Widget) (panel: Raven.Types.Widget) (title: string) : unit =
        if not ((area.IsCurrent) && (panel.IsCurrent)) then
            ()
        else
            R.Rdock_area_set_panel_title(area.Value, panel.Value, title)

    /// Icon drawn before the title of the tab of a panel (and on the chip while it is dragged).
    /// texture Texture of the icon, R_INVALID_ID removes it.
    /// u0,v0,u1,v1 Region of the texture (0, 0, 1, 1 : all of it).
    /// tint    R_TRUE: the texture is a mask drawn in the text color of the tab (monochrome icons).
    let dockAreaSetPanelIcon (area: Raven.Types.Widget) (panel: Raven.Types.Widget) (texture: Raven.Types.Texture option) (u0: float32) (v0: float32) (u1: float32) (v1: float32) (tint: bool) : unit =
        if not ((area.IsCurrent) && (panel.IsCurrent) && ((match texture with None -> true | Some value -> value.IsCurrent))) then
            ()
        else
            R.Rdock_area_set_panel_icon(area.Value, panel.Value, (match texture with Some value -> value.Value | None -> R.R_INVALID_ID), u0, v0, u1, v1, (if tint then 1 else 0))

    /// R_FALSE removes the close button of the tab of a panel. Panels can be closed by default.
    let dockAreaSetPanelClosable (area: Raven.Types.Widget) (panel: Raven.Types.Widget) (closable: bool) : unit =
        if not ((area.IsCurrent) && (panel.IsCurrent)) then
            ()
        else
            R.Rdock_area_set_panel_closable(area.Value, panel.Value, (if closable then 1 else 0))

    /// Takes a panel out of the arrangement without deleting it (a
    /// window of an application closed from its menu). Its tab disappears
    /// and its neighbours take its place; the area remembers where it was.
    let dockAreaHidePanel (area: Raven.Types.Widget) (panel: Raven.Types.Widget) : unit =
        if not ((area.IsCurrent) && (panel.IsCurrent)) then
            ()
        else
            R.Rdock_area_hide_panel(area.Value, panel.Value)

    /// Puts a hidden panel back where it was, and brings its tab to the front (also for a panel that is not hidden).
    let dockAreaOpenPanel (area: Raven.Types.Widget) (panel: Raven.Types.Widget) : unit =
        if not ((area.IsCurrent) && (panel.IsCurrent)) then
            ()
        else
            R.Rdock_area_open_panel(area.Value, panel.Value)

    /// Returns: R_TRUE when the panel is in the arrangement (not hidden), shown or behind another tab.
    let dockAreaIsPanelOpen (area: Raven.Types.Widget) (panel: Raven.Types.Widget) : bool =
        if not ((area.IsCurrent) && (panel.IsCurrent)) then
            false
        else
            let raw_value = R.Rdock_area_is_panel_open(area.Value, panel.Value)
            (raw_value <> 0)

    /// R_TRUE: the close button of a tab hides its panel
    /// (Rdock_area_hide_panel) instead of deleting it. XML: CloseHides="true".
    /// The close callback is asked first either way.
    let dockAreaSetCloseHides (area: Raven.Types.Widget) (hides: bool) : unit =
        if not ((area.IsCurrent)) then
            ()
        else
            R.Rdock_area_set_close_hides(area.Value, (if hides then 1 else 0))

    /// Brings the tab of a panel to the front.
    let dockAreaShowPanel (area: Raven.Types.Widget) (panel: Raven.Types.Widget) : unit =
        if not ((area.IsCurrent) && (panel.IsCurrent)) then
            ()
        else
            R.Rdock_area_show_panel(area.Value, panel.Value)

    /// Returns: R_TRUE when the panel is the one shown in its group of tabs.
    let dockAreaIsPanelShown (area: Raven.Types.Widget) (panel: Raven.Types.Widget) : bool =
        if not ((area.IsCurrent) && (panel.IsCurrent)) then
            false
        else
            let raw_value = R.Rdock_area_is_panel_shown(area.Value, panel.Value)
            (raw_value <> 0)

    /// R_FALSE stops the user from moving the panels (the borders can still be dragged).
    let dockAreaSetMovable (area: Raven.Types.Widget) (movable: bool) : unit =
        if not ((area.IsCurrent)) then
            ()
        else
            R.Rdock_area_set_movable(area.Value, (if movable then 1 else 0))

    /// Describes how the panels are arranged, as a short text to keep
    /// in a settings file. Panels are named by their widget name
    /// (Rwidget_set_name): unnamed panels are not part of the description.
    /// Returns: A string valid until the next call.
    let dockAreaSaveLayout (area: Raven.Types.Widget) : string =
        if not ((area.IsCurrent)) then
            ""
        else
            let raw_value = R.Rdock_area_save_layout(area.Value)
            Runtime.text raw_value

    /// Arranges the panels as a saved description says. Panels of the
    /// area that the description does not name keep a place; names it has
    /// that match no panel are ignored in legacy descriptions. Versioned
    /// descriptions with floating cards reject unknown or duplicate names.
    /// Returns: R_FALSE when the text is not a layout (nothing is changed).
    let dockAreaLoadLayout (area: Raven.Types.Widget) (layout: string) : bool =
        if not ((area.IsCurrent)) then
            false
        else
            let raw_value = R.Rdock_area_load_layout(area.Value, layout)
            (raw_value <> 0)

    /// Tearing: a tab dragged out of the area takes its panel to a
    /// window of its own (a floating area of the same family), and a tab
    /// dragged from such a window over the area docks it back where it is
    /// dropped. A double click on the tab of a floating window, or closing
    /// that window, puts its panels back where they were. Dragging the only
    /// tab of a floating window moves the window. R_TRUE by default; XML:
    /// Tearable="false". The functions of this area that take a panel also
    /// work on its panels that are in floating windows.
    let dockAreaSetTearable (area: Raven.Types.Widget) (tearable: bool) : unit =
        if not ((area.IsCurrent)) then
            ()
        else
            R.Rdock_area_set_tearable(area.Value, (if tearable then 1 else 0))

    let dockAreaIsTearable (area: Raven.Types.Widget) : bool =
        if not ((area.IsCurrent)) then
            false
        else
            let raw_value = R.Rdock_area_is_tearable(area.Value)
            (raw_value <> 0)

    /// Default for future floats/tears; existing floating panels keep their mode.
    let dockAreaSetFloatMode (area: Raven.Types.Widget) (mode: Raven.Types.DockFloatMode) : unit =
        if not ((area.IsCurrent)) then
            ()
        else
            R.Rdock_area_set_float_mode(area.Value, enum<R.DockFloatMode> (int mode))

    /// The window a floating panel is in, R_INVALID_ID when it is docked in the area.
    let dockAreaGetPanelWindow (area: Raven.Types.Widget) (panel: Raven.Types.Widget) : Raven.Types.Window voption =
        if not ((area.IsCurrent) && (panel.IsCurrent)) then
            ValueNone
        else
            let raw_value = R.Rdock_area_get_panel_window(area.Value, panel.Value)
            if raw_value = R.R_INVALID_ID then ValueNone
            else ValueSome (Raven.Types.Window.FromRaw raw_value)

    let islandCreate () : Result<Raven.Types.Widget, RavenError> =
        let raw_value = R.Risland_create()
        if raw_value = R.R_INVALID_ID then
            Error (Raven.Error.lastOr "Risland_create")
        else Ok (Raven.Types.Widget.FromRaw raw_value)

    /// Unfolds or folds the island. The changed callback is not called.
    let islandSetExpanded (island: Raven.Types.Widget) (expanded: bool) : unit =
        if not ((island.IsCurrent)) then
            ()
        else
            R.Risland_set_expanded(island.Value, (if expanded then 1 else 0))

    let islandIsExpanded (island: Raven.Types.Widget) : bool =
        if not ((island.IsCurrent)) then
            false
        else
            let raw_value = R.Risland_is_expanded(island.Value)
            (raw_value <> 0)

    /// Unfolds the island, and folds it back by itself after a while:
    /// to tell something to the user. It stays open while the pointer is on it.
    let islandExpandFor (island: Raven.Types.Widget) (seconds: float) : unit =
        if not ((island.IsCurrent)) then
            ()
        else
            R.Risland_expand_for(island.Value, seconds)

    /// R_TRUE (default): the island unfolds under the pointer and folds back when it leaves.
    let islandSetExpandOnHover (island: Raven.Types.Widget) (enabled: bool) : unit =
        if not ((island.IsCurrent)) then
            ()
        else
            R.Risland_set_expand_on_hover(island.Value, (if enabled then 1 else 0))

    /// R_TRUE (default): a click on the island unfolds or folds it.
    let islandSetExpandOnClick (island: Raven.Types.Widget) (enabled: bool) : unit =
        if not ((island.IsCurrent)) then
            ()
        else
            R.Risland_set_expand_on_click(island.Value, (if enabled then 1 else 0))

    /// R_TRUE gives the island square upper corners: a notch that hangs
    /// from the edge it touches, instead of a capsule that floats under it.
    let islandSetAttached (island: Raven.Types.Widget) (attached: bool) : unit =
        if not ((island.IsCurrent)) then
            ()
        else
            R.Risland_set_attached(island.Value, (if attached then 1 else 0))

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
    let islandSetNotch (island: Raven.Types.Widget) (enabled: bool) : unit =
        if not ((island.IsCurrent)) then
            ()
        else
            R.Risland_set_notch(island.Value, (if enabled then 1 else 0))

    let islandGetNotch (island: Raven.Types.Widget) : bool =
        if not ((island.IsCurrent)) then
            false
        else
            let raw_value = R.Risland_get_notch(island.Value)
            (raw_value <> 0)

    /// R_TRUE while the island is in the camera housing of the screen.
    let islandIsInNotch (island: Raven.Types.Widget) : bool =
        if not ((island.IsCurrent)) then
            false
        else
            let raw_value = R.Risland_is_in_notch(island.Value)
            (raw_value <> 0)

    let windowGetIsland (window: Raven.Types.Window) : Raven.Types.Widget voption =
        if not ((window.IsCurrent)) then
            ValueNone
        else
            let raw_value = R.Rwindow_get_island(window.Value)
            if raw_value = R.R_INVALID_ID then ValueNone
            else ValueSome (Raven.Types.Widget.FromRaw raw_value)

    /// A progress bar on the icon of the application: on the button of
    /// the window in the taskbar (Windows), on the icon in the Dock (macOS),
    /// on the launcher (Linux). There is one icon for the whole application in
    /// the Dock and the launchers: the last window that set it is shown.
    /// value From 0 to 1 (not used by NONE and INDETERMINATE).
    /// Returns: R_FALSE where the system shows no progress.
    let windowSetTaskbarProgress (window: Raven.Types.Window) (state: Raven.Types.TaskbarProgress) (value: float32) : bool =
        if not ((window.IsCurrent)) then
            false
        else
            let raw_value = R.Rwindow_set_taskbar_progress(window.Value, enum<R.TaskbarProgress> (int state), value)
            (raw_value <> 0)

    /// Asks the user to look at the window when it is not the active
    /// one: its taskbar button flashes (Windows), the icon bounces in the
    /// Dock (macOS), the window is marked urgent (X11, the launchers of
    /// Linux). `critical`: until the user comes to the window; otherwise a few
    /// times. Nothing happens when the window is already the active one.
    let windowRequestAttention (window: Raven.Types.Window) (critical: bool) : bool =
        if not ((window.IsCurrent)) then
            false
        else
            let raw_value = R.Rwindow_request_attention(window.Value, (if critical then 1 else 0))
            (raw_value <> 0)

    /// A short text on the icon of the application: a number of unread
    /// messages, "!". macOS: the badge of the Dock. Windows: a small round
    /// icon on the taskbar buttons of the windows, drawn from the text (one
    /// to three characters fit). Linux: a number only (the text is read as
    /// one; anything else shows nothing). NULL or "": no badge.
    let taskbarSetBadge (text: string option) : bool =
        let raw_value = R.Rtaskbar_set_badge(Option.toObj text)
        (raw_value <> 0)

    /// The menu of the icon of the application in the Dock (macOS),
    /// above the entries of the system. A MENU without a parent: its
    /// MenuItems fire as when chosen in a window (clicked callback, action),
    /// and what changes in it shows the next time the menu opens.
    /// R_INVALID_ID: none. R_FALSE where the system has no such menu.
    let taskbarSetMenu (menu: Raven.Types.Widget option) : bool =
        if not (((match menu with None -> true | Some value -> value.IsCurrent))) then
            false
        else
            let raw_value = R.Rtaskbar_set_menu((match menu with Some value -> value.Value | None -> R.R_INVALID_ID))
            (raw_value <> 0)

    /// Returns: R_TRUE when the system shows tray icons: always on Windows and
    /// macOS; on Linux, when a host of StatusNotifierItem runs (the panel of
    /// the desktop). An icon made where none runs yet appears when one starts.
    let trayIsSupported () : bool =
        let raw_value = R.Rtray_is_supported()
        (raw_value <> 0)

    /// Puts an icon of the application beside the clock. While one
    /// exists, the application goes on running when its last window closes
    /// (Ris_running): Rquit (or the action app.quit) ends it.
    /// Returns: R_INVALID_ID where the system has none.
    let trayCreate () : Result<Raven.Types.Resource, RavenError> =
        let raw_value = R.Rtray_create()
        if raw_value = R.R_INVALID_ID then
            Error (Raven.Error.lastOr "Rtray_create")
        else
            let handle = Raven.Types.Resource.FromRaw raw_value
            Runtime.registerResourceDestroy handle.Packed (fun () ->
                if R.Rtray_is_valid raw_value = 0 then true
                else
                    R.Rtray_destroy raw_value
                    R.Rtray_is_valid raw_value = 0)
            Ok handle

    let trayDestroy (tray: Raven.Types.Resource) : unit =
        if not ((tray.IsCurrent)) then
            ()
        else
            Runtime.destroyHandle Runtime.HandleKind.Resource tray.Packed tray.Value |> ignore

    let trayIsValid (tray: Raven.Types.Resource) : bool =
        if not ((tray.IsCurrent)) then
            false
        else
            let raw_value = R.Rtray_is_valid(tray.Value)
            (raw_value <> 0)

    /// The text shown when the pointer rests on the icon (and its title for the Linux panels).
    let traySetTooltip (tray: Raven.Types.Resource) (text: string) : unit =
        if not ((tray.IsCurrent)) then
            ()
        else
            R.Rtray_set_tooltip(tray.Value, text)

    /// The menu the system shows for the icon: on a right click
    /// (Windows, Linux), on a click (macOS). A MENU without a parent, whose
    /// MenuItems fire as when chosen in a window; what changes in it shows
    /// the next time it opens. R_INVALID_ID: none.
    let traySetMenu (tray: Raven.Types.Resource) (menu: Raven.Types.Widget option) : unit =
        if not ((tray.IsCurrent) && ((match menu with None -> true | Some value -> value.IsCurrent))) then
            ()
        else
            R.Rtray_set_menu(tray.Value, (match menu with Some value -> value.Value | None -> R.R_INVALID_ID))

    /// A short text shown beside the icon (macOS menu bar), drawn by the
    /// system in its own font and colors; the item widens to fit it. NULL or
    /// "": the icon alone. Systems that show no text there ignore it (the
    /// tooltip is the place for it).
    let traySetTitle (tray: Raven.Types.Resource) (text: string option) : unit =
        if not ((tray.IsCurrent)) then
            ()
        else
            R.Rtray_set_title(tray.Value, Option.toObj text)

    /// Where the icon is on the screen, in the units and coordinates of
    /// Rwindow_set_position (a window can then open just under it).
    /// Returns: R_FALSE when the system does not tell (the outputs are then 0).
    let trayGetRect (tray: Raven.Types.Resource) : bool * int * int * int * int =
        if not ((tray.IsCurrent)) then
            (false, 0, 0, 0, 0)
        else
            let mutable out_x = 0
            let mutable out_y = 0
            let mutable out_width = 0
            let mutable out_height = 0
            let raw_value = R.Rtray_get_rect(tray.Value, NativePtr.toNativeInt &&out_x, NativePtr.toNativeInt &&out_y, NativePtr.toNativeInt &&out_width, NativePtr.toNativeInt &&out_height)
            (raw_value <> 0), out_x, out_y, out_width, out_height


module Tools =
    let colorPickerCreate () : Result<Raven.Types.Widget, RavenError> =
        let raw_value = R.Rcolor_picker_create()
        if raw_value = R.R_INVALID_ID then
            Error (Raven.Error.lastOr "Rcolor_picker_create")
        else Ok (Raven.Types.Widget.FromRaw raw_value)

    /// Sets the color (0..1 each). The callback is not called.
    let colorPickerSetColor (picker: Raven.Types.Widget) (r: float32) (g: float32) (b: float32) (a: float32) : unit =
        if not ((picker.IsCurrent)) then
            ()
        else
            R.Rcolor_picker_set_color(picker.Value, r, g, b, a)

    let colorPickerGetColor (picker: Raven.Types.Widget) : float32 * float32 * float32 * float32 =
        if not ((picker.IsCurrent)) then
            (0.0f, 0.0f, 0.0f, 0.0f)
        else
            let mutable out_r = 0.0f
            let mutable out_g = 0.0f
            let mutable out_b = 0.0f
            let mutable out_a = 0.0f
            R.Rcolor_picker_get_color(picker.Value, NativePtr.toNativeInt &&out_r, NativePtr.toNativeInt &&out_g, NativePtr.toNativeInt &&out_b, NativePtr.toNativeInt &&out_a)
            out_r, out_g, out_b, out_a

    /// The same color as hue (0..360), saturation and value (0..1).
    /// The picker remembers the hue of a gray and the saturation of black,
    /// which red, green and blue cannot tell.
    let colorPickerSetHsv (picker: Raven.Types.Widget) (hue: float32) (saturation: float32) (value: float32) : unit =
        if not ((picker.IsCurrent)) then
            ()
        else
            R.Rcolor_picker_set_hsv(picker.Value, hue, saturation, value)

    let colorPickerGetHsv (picker: Raven.Types.Widget) : float32 * float32 * float32 =
        if not ((picker.IsCurrent)) then
            (0.0f, 0.0f, 0.0f)
        else
            let mutable out_hue = 0.0f
            let mutable out_saturation = 0.0f
            let mutable out_value = 0.0f
            R.Rcolor_picker_get_hsv(picker.Value, NativePtr.toNativeInt &&out_hue, NativePtr.toNativeInt &&out_saturation, NativePtr.toNativeInt &&out_value)
            out_hue, out_saturation, out_value

    /// Sets the color from text: "#RGB", "#RRGGBB", "#RRGGBBAA" (the
    /// '#' may be left out) or one of the color names of the XML attributes.
    /// A code without opacity leaves the opacity as it is.
    /// Returns: R_FALSE when the text is not a color (the color is unchanged).
    let colorPickerSetHex (picker: Raven.Types.Widget) (text: string) : bool =
        if not ((picker.IsCurrent)) then
            false
        else
            let raw_value = R.Rcolor_picker_set_hex(picker.Value, text)
            (raw_value <> 0)

    /// Returns: "#RRGGBB", or "#RRGGBBAA" when the opacity is shown and not full. Valid until the color changes.
    let colorPickerGetHex (picker: Raven.Types.Widget) : string =
        if not ((picker.IsCurrent)) then
            ""
        else
            let raw_value = R.Rcolor_picker_get_hex(picker.Value)
            Runtime.text raw_value

    /// R_TRUE (default) shows the opacity strip and the fourth number. R_FALSE: colors are opaque.
    let colorPickerSetAlphaEnabled (picker: Raven.Types.Widget) (enabled: bool) : unit =
        if not ((picker.IsCurrent)) then
            ()
        else
            R.Rcolor_picker_set_alpha_enabled(picker.Value, (if enabled then 1 else 0))

    /// The color shown next to the current one, to compare with what
    /// was there before: clicking it comes back to it. Rcolor_picker_set_color
    /// does not change it; a popup picker takes it when it opens.
    let colorPickerSetPreviousColor (picker: Raven.Types.Widget) (r: float32) (g: float32) (b: float32) (a: float32) : unit =
        if not ((picker.IsCurrent)) then
            ()
        else
            R.Rcolor_picker_set_previous_color(picker.Value, r, g, b, a)

    /// Adds a color to the row of swatches: one click takes it.
    let colorPickerAddSwatch (picker: Raven.Types.Widget) (r: float32) (g: float32) (b: float32) (a: float32) : unit =
        if not ((picker.IsCurrent)) then
            ()
        else
            R.Rcolor_picker_add_swatch(picker.Value, r, g, b, a)

    let colorPickerClearSwatches (picker: Raven.Types.Widget) : unit =
        if not ((picker.IsCurrent)) then
            ()
        else
            R.Rcolor_picker_clear_swatches(picker.Value)

    let colorPickerGetSwatchCount (picker: Raven.Types.Widget) : int =
        if not ((picker.IsCurrent)) then
            0
        else
            let raw_value = R.Rcolor_picker_get_swatch_count(picker.Value)
            raw_value

    /// R_TRUE turns the widget into a swatch that opens the picker in a popup.
    let colorPickerSetPopup (picker: Raven.Types.Widget) (popup: bool) : unit =
        if not ((picker.IsCurrent)) then
            ()
        else
            R.Rcolor_picker_set_popup(picker.Value, (if popup then 1 else 0))

    /// R_TRUE hides the code and the numbers: only the square, the strips and the swatches.
    let colorPickerSetCompact (picker: Raven.Types.Widget) (compact: bool) : unit =
        if not ((picker.IsCurrent)) then
            ()
        else
            R.Rcolor_picker_set_compact(picker.Value, (if compact then 1 else 0))

    /// Red, green, blue (0..1) to hue (0..360), saturation, value (0..1).
    let colorRgbToHsv (r: float32) (g: float32) (b: float32) : float32 * float32 * float32 =
        let mutable out_hue = 0.0f
        let mutable out_saturation = 0.0f
        let mutable out_value = 0.0f
        R.Rcolor_rgb_to_hsv(r, g, b, NativePtr.toNativeInt &&out_hue, NativePtr.toNativeInt &&out_saturation, NativePtr.toNativeInt &&out_value)
        out_hue, out_saturation, out_value

    let colorHsvToRgb (hue: float32) (saturation: float32) (value: float32) : float32 * float32 * float32 =
        let mutable out_r = 0.0f
        let mutable out_g = 0.0f
        let mutable out_b = 0.0f
        R.Rcolor_hsv_to_rgb(hue, saturation, value, NativePtr.toNativeInt &&out_r, NativePtr.toNativeInt &&out_g, NativePtr.toNativeInt &&out_b)
        out_r, out_g, out_b

    let timelineCreate () : Result<Raven.Types.Widget, RavenError> =
        let raw_value = R.Rtimeline_create()
        if raw_value = R.R_INVALID_ID then
            Error (Raven.Error.lastOr "Rtimeline_create")
        else Ok (Raven.Types.Widget.FromRaw raw_value)

    /// Length of the sequence. The view and the playhead stay within 0 .. duration.
    let timelineSetDuration (timeline: Raven.Types.Widget) (seconds: float) : unit =
        if not ((timeline.IsCurrent)) then
            ()
        else
            R.Rtimeline_set_duration(timeline.Value, seconds)

    let timelineGetDuration (timeline: Raven.Types.Widget) : float =
        if not ((timeline.IsCurrent)) then
            0.0
        else
            let raw_value = R.Rtimeline_get_duration(timeline.Value)
            raw_value

    /// Moves the playhead. The time callback is not called.
    let timelineSetTime (timeline: Raven.Types.Widget) (seconds: float) : unit =
        if not ((timeline.IsCurrent)) then
            ()
        else
            R.Rtimeline_set_time(timeline.Value, seconds)

    let timelineGetTime (timeline: Raven.Types.Widget) : float =
        if not ((timeline.IsCurrent)) then
            0.0
        else
            let raw_value = R.Rtimeline_get_time(timeline.Value)
            raw_value

    /// Frames per second. With a frame rate the ruler counts in
    /// frames ("2:12" is second 2, frame 12) and everything snaps to frames;
    /// 0 (default) counts in seconds and snaps to the marks of the ruler.
    let timelineSetFrameRate (timeline: Raven.Types.Widget) (frames_per_second: float) : unit =
        if not ((timeline.IsCurrent)) then
            ()
        else
            R.Rtimeline_set_frame_rate(timeline.Value, frames_per_second)

    let timelineGetFrameRate (timeline: Raven.Types.Widget) : float =
        if not ((timeline.IsCurrent)) then
            0.0
        else
            let raw_value = R.Rtimeline_get_frame_rate(timeline.Value)
            raw_value

    /// R_FALSE lets items be placed anywhere (holding Alt while dragging does it for one move).
    let timelineSetSnapping (timeline: Raven.Types.Widget) (enabled: bool) : unit =
        if not ((timeline.IsCurrent)) then
            ()
        else
            R.Rtimeline_set_snapping(timeline.Value, (if enabled then 1 else 0))

    /// The part of the sequence that is shown. Zooming is showing less.
    let timelineSetView (timeline: Raven.Types.Widget) (start: float) (end_: float) : unit =
        if not ((timeline.IsCurrent)) then
            ()
        else
            R.Rtimeline_set_view(timeline.Value, start, end_)

    let timelineGetView (timeline: Raven.Types.Widget) : float * float =
        if not ((timeline.IsCurrent)) then
            (0.0, 0.0)
        else
            let mutable out_start = 0.0
            let mutable out_end = 0.0
            R.Rtimeline_get_view(timeline.Value, NativePtr.toNativeInt &&out_start, NativePtr.toNativeInt &&out_end)
            out_start, out_end

    /// Makes the playhead run by itself, at the speed of the clock,
    /// calling the time callback at each frame; at the end it stops, or
    /// starts again with Rtimeline_set_loop.
    let timelineSetPlaying (timeline: Raven.Types.Widget) (playing: bool) : unit =
        if not ((timeline.IsCurrent)) then
            ()
        else
            R.Rtimeline_set_playing(timeline.Value, (if playing then 1 else 0))

    let timelineIsPlaying (timeline: Raven.Types.Widget) : bool =
        if not ((timeline.IsCurrent)) then
            false
        else
            let raw_value = R.Rtimeline_is_playing(timeline.Value)
            (raw_value <> 0)

    let timelineSetLoop (timeline: Raven.Types.Widget) (loop: bool) : unit =
        if not ((timeline.IsCurrent)) then
            ()
        else
            R.Rtimeline_set_loop(timeline.Value, (if loop then 1 else 0))

    /// Width of the column of the names of the tracks. 0 (default): fits the longest name.
    let timelineSetHeaderWidth (timeline: Raven.Types.Widget) (width: float32) : unit =
        if not ((timeline.IsCurrent)) then
            ()
        else
            R.Rtimeline_set_header_width(timeline.Value, width)

    /// Returns: The width of the column of the names, as laid out now.
    let timelineGetHeaderWidth (timeline: Raven.Types.Widget) : float32 =
        if not ((timeline.IsCurrent)) then
            0.0f
        else
            let raw_value = R.Rtimeline_get_header_width(timeline.Value)
            raw_value

    /// Height of the ruler of time (and of the markers' flags band). 0 (default): automatic.
    let timelineSetRulerHeight (timeline: Raven.Types.Widget) (height: float32) : unit =
        if not ((timeline.IsCurrent)) then
            ()
        else
            R.Rtimeline_set_ruler_height(timeline.Value, height)

    let timelineGetRulerHeight (timeline: Raven.Types.Widget) : float32 =
        if not ((timeline.IsCurrent)) then
            0.0f
        else
            let raw_value = R.Rtimeline_get_ruler_height(timeline.Value)
            raw_value

    /// Height of the tracks that have none of their own (Rtimeline_set_track_height). 0 (default): automatic.
    let timelineSetDefaultTrackHeight (timeline: Raven.Types.Widget) (height: float32) : unit =
        if not ((timeline.IsCurrent)) then
            ()
        else
            R.Rtimeline_set_default_track_height(timeline.Value, height)

    let timelineGetDefaultTrackHeight (timeline: Raven.Types.Widget) : float32 =
        if not ((timeline.IsCurrent)) then
            0.0f
        else
            let raw_value = R.Rtimeline_get_default_track_height(timeline.Value)
            raw_value

    /// Returns: The track, or 0. Tracks are shown in the order they were added.
    let timelineAddTrack (timeline: Raven.Types.Widget) (name: string) : int =
        if not ((timeline.IsCurrent)) then
            0
        else
            let raw_value = R.Rtimeline_add_track(timeline.Value, name)
            raw_value

    /// Removes a track and everything on it.
    let timelineRemoveTrack (timeline: Raven.Types.Widget) (track: int) : unit =
        if not ((timeline.IsCurrent)) then
            ()
        else
            R.Rtimeline_remove_track(timeline.Value, track)

    let timelineGetTrackCount (timeline: Raven.Types.Widget) : int =
        if not ((timeline.IsCurrent)) then
            0
        else
            let raw_value = R.Rtimeline_get_track_count(timeline.Value)
            raw_value

    /// Returns: The index-th track from the top, or 0.
    let timelineGetTrack (timeline: Raven.Types.Widget) (index: int) : int =
        if not ((timeline.IsCurrent)) then
            0
        else
            let raw_value = R.Rtimeline_get_track(timeline.Value, index)
            raw_value

    let timelineSetTrackName (timeline: Raven.Types.Widget) (track: int) (name: string) : unit =
        if not ((timeline.IsCurrent)) then
            ()
        else
            R.Rtimeline_set_track_name(timeline.Value, track, name)

    let timelineGetTrackName (timeline: Raven.Types.Widget) (track: int) : string =
        if not ((timeline.IsCurrent)) then
            ""
        else
            let raw_value = R.Rtimeline_get_track_name(timeline.Value, track)
            Runtime.text raw_value

    /// Color of the clips and keys of the track that have none of their own.
    let timelineSetTrackColor (timeline: Raven.Types.Widget) (track: int) (r: float32) (g: float32) (b: float32) : unit =
        if not ((timeline.IsCurrent)) then
            ()
        else
            R.Rtimeline_set_track_color(timeline.Value, track, r, g, b)

    /// Height of the track in logical units; 0 = the default.
    let timelineSetTrackHeight (timeline: Raven.Types.Widget) (track: int) (height: float32) : unit =
        if not ((timeline.IsCurrent)) then
            ()
        else
            R.Rtimeline_set_track_height(timeline.Value, track, height)

    /// A locked track shows its items but does not let the user change them.
    let timelineSetTrackLocked (timeline: Raven.Types.Widget) (track: int) (locked: bool) : unit =
        if not ((timeline.IsCurrent)) then
            ()
        else
            R.Rtimeline_set_track_locked(timeline.Value, track, (if locked then 1 else 0))

    /// A muted track is drawn dimmed; what muting means is up to the application.
    let timelineSetTrackMuted (timeline: Raven.Types.Widget) (track: int) (muted: bool) : unit =
        if not ((timeline.IsCurrent)) then
            ()
        else
            R.Rtimeline_set_track_muted(timeline.Value, track, (if muted then 1 else 0))

    /// A property of the look of a track: "ClipStyle" (Solid,
    /// Gradient, Tint, Outline), "KeyShape" (Diamond, Circle, Square...),
    /// "KeySize", "ClipRadius", "Background" (its lane), or a part and a
    /// property ("Clip.Glow", "Key.BorderColor"). "" or "Default" gives back
    /// the one of the timeline.
    /// Returns: R_FALSE when the name or the value is not one.
    let timelineSetTrackStyle (timeline: Raven.Types.Widget) (track: int) (property: string) (value: string) : bool =
        if not ((timeline.IsCurrent)) then
            false
        else
            let raw_value = R.Rtimeline_set_track_style(timeline.Value, track, property, value)
            (raw_value <> 0)

    let timelineIsTrackMuted (timeline: Raven.Types.Widget) (track: int) : bool =
        if not ((timeline.IsCurrent)) then
            false
        else
            let raw_value = R.Rtimeline_is_track_muted(timeline.Value, track)
            (raw_value <> 0)

    /// Returns: The clip, or 0 when the track does not exist.
    let timelineAddClip (timeline: Raven.Types.Widget) (track: int) (start: float) (length: float) (label: string) : int =
        if not ((timeline.IsCurrent)) then
            0
        else
            let raw_value = R.Rtimeline_add_clip(timeline.Value, track, start, length, label)
            raw_value

    /// Returns: The key, or 0.
    let timelineAddKey (timeline: Raven.Types.Widget) (track: int) (time: float) : int =
        if not ((timeline.IsCurrent)) then
            0
        else
            let raw_value = R.Rtimeline_add_key(timeline.Value, track, time)
            raw_value

    /// A named moment of the whole sequence, shown on the ruler and across the tracks.
    let timelineAddMarker (timeline: Raven.Types.Widget) (time: float) (label: string) : int =
        if not ((timeline.IsCurrent)) then
            0
        else
            let raw_value = R.Rtimeline_add_marker(timeline.Value, time, label)
            raw_value

    let timelineRemoveItem (timeline: Raven.Types.Widget) (item: int) : unit =
        if not ((timeline.IsCurrent)) then
            ()
        else
            R.Rtimeline_remove_item(timeline.Value, item)

    /// Removes every track, clip, key and marker.
    let timelineClear (timeline: Raven.Types.Widget) : unit =
        if not ((timeline.IsCurrent)) then
            ()
        else
            R.Rtimeline_clear(timeline.Value)

    let timelineGetItemType (timeline: Raven.Types.Widget) (item: int) : Raven.Types.TimelineItem =
        if not ((timeline.IsCurrent)) then
            enum<Raven.Types.TimelineItem> 0
        else
            let raw_value = R.Rtimeline_get_item_type(timeline.Value, item)
            enum<Raven.Types.TimelineItem> (int raw_value)

    /// Returns: The track of a clip or of a key; 0 for a marker.
    let timelineGetItemTrack (timeline: Raven.Types.Widget) (item: int) : int =
        if not ((timeline.IsCurrent)) then
            0
        else
            let raw_value = R.Rtimeline_get_item_track(timeline.Value, item)
            raw_value

    let timelineGetItemStart (timeline: Raven.Types.Widget) (item: int) : float =
        if not ((timeline.IsCurrent)) then
            0.0
        else
            let raw_value = R.Rtimeline_get_item_start(timeline.Value, item)
            raw_value

    /// Returns: The length of a clip; 0 for a key or a marker.
    let timelineGetItemLength (timeline: Raven.Types.Widget) (item: int) : float =
        if not ((timeline.IsCurrent)) then
            0.0
        else
            let raw_value = R.Rtimeline_get_item_length(timeline.Value, item)
            raw_value

    /// Moves an item: to another track (0 = keep), another start, another length (clips; negative = keep).
    let timelineSetItem (timeline: Raven.Types.Widget) (item: int) (track: int) (start: float) (length: float) : unit =
        if not ((timeline.IsCurrent)) then
            ()
        else
            R.Rtimeline_set_item(timeline.Value, item, track, start, length)

    let timelineSetItemLabel (timeline: Raven.Types.Widget) (item: int) (label: string) : unit =
        if not ((timeline.IsCurrent)) then
            ()
        else
            R.Rtimeline_set_item_label(timeline.Value, item, label)

    let timelineGetItemLabel (timeline: Raven.Types.Widget) (item: int) : string =
        if not ((timeline.IsCurrent)) then
            ""
        else
            let raw_value = R.Rtimeline_get_item_label(timeline.Value, item)
            Runtime.text raw_value

    let timelineSetItemColor (timeline: Raven.Types.Widget) (item: int) (r: float32) (g: float32) (b: float32) : unit =
        if not ((timeline.IsCurrent)) then
            ()
        else
            R.Rtimeline_set_item_color(timeline.Value, item, r, g, b)

    /// A property of the look of one clip, key or marker: "Style"
    /// (Solid, Gradient, Tint, Outline: clips), "Shape" (keys), or any
    /// property of its part ("Background", "BorderColor", "Glow",
    /// "CornerRadius", "Foreground" for its label...).
    let timelineSetItemStyle (timeline: Raven.Types.Widget) (item: int) (property: string) (value: string) : bool =
        if not ((timeline.IsCurrent)) then
            false
        else
            let raw_value = R.Rtimeline_set_item_style(timeline.Value, item, property, value)
            (raw_value <> 0)

    /// The look the timeline starts from (R_PRESET_AUTO by default; Preset="..." in XML).
    let timelineSetPreset (timeline: Raven.Types.Widget) (preset: Raven.Types.VisualPreset) : unit =
        if not ((timeline.IsCurrent)) then
            ()
        else
            R.Rtimeline_set_preset(timeline.Value, enum<R.VisualPreset> (int preset))

    let timelineGetPreset (timeline: Raven.Types.Widget) : Raven.Types.VisualPreset =
        if not ((timeline.IsCurrent)) then
            enum<Raven.Types.VisualPreset> 0
        else
            let raw_value = R.Rtimeline_get_preset(timeline.Value)
            enum<Raven.Types.VisualPreset> (int raw_value)

    let timelineGetItemCount (timeline: Raven.Types.Widget) : int =
        if not ((timeline.IsCurrent)) then
            0
        else
            let raw_value = R.Rtimeline_get_item_count(timeline.Value)
            raw_value

    /// Returns: The index-th item, in the order they were added, or 0.
    let timelineGetItem (timeline: Raven.Types.Widget) (index: int) : int =
        if not ((timeline.IsCurrent)) then
            0
        else
            let raw_value = R.Rtimeline_get_item(timeline.Value, index)
            raw_value

    /// Selects an item, alone or (add) with the ones already selected.
    let timelineSelect (timeline: Raven.Types.Widget) (item: int) (add: bool) : unit =
        if not ((timeline.IsCurrent)) then
            ()
        else
            R.Rtimeline_select(timeline.Value, item, (if add then 1 else 0))

    let timelineClearSelection (timeline: Raven.Types.Widget) : unit =
        if not ((timeline.IsCurrent)) then
            ()
        else
            R.Rtimeline_clear_selection(timeline.Value)

    let timelineIsSelected (timeline: Raven.Types.Widget) (item: int) : bool =
        if not ((timeline.IsCurrent)) then
            false
        else
            let raw_value = R.Rtimeline_is_selected(timeline.Value, item)
            (raw_value <> 0)

    let timelineGetSelectionCount (timeline: Raven.Types.Widget) : int =
        if not ((timeline.IsCurrent)) then
            0
        else
            let raw_value = R.Rtimeline_get_selection_count(timeline.Value)
            raw_value

    let timelineGetSelected (timeline: Raven.Types.Widget) (index: int) : int =
        if not ((timeline.IsCurrent)) then
            0
        else
            let raw_value = R.Rtimeline_get_selected(timeline.Value, index)
            raw_value

    let nodeGraphCreate () : Result<Raven.Types.Widget, RavenError> =
        let raw_value = R.Rnode_graph_create()
        if raw_value = R.R_INVALID_ID then
            Error (Raven.Error.lastOr "Rnode_graph_create")
        else Ok (Raven.Types.Widget.FromRaw raw_value)

    /// x,y Top-left corner of the node, in the units of the canvas.
    let nodeGraphAddNode (graph: Raven.Types.Widget) (title: string) (x: float32) (y: float32) : int =
        if not ((graph.IsCurrent)) then
            0
        else
            let raw_value = R.Rnode_graph_add_node(graph.Value, title, x, y)
            raw_value

    /// Removes a node, its pins, their links, and the widget it holds.
    let nodeGraphRemoveNode (graph: Raven.Types.Widget) (node: int) : unit =
        if not ((graph.IsCurrent)) then
            ()
        else
            R.Rnode_graph_remove_node(graph.Value, node)

    let nodeGraphClear (graph: Raven.Types.Widget) : unit =
        if not ((graph.IsCurrent)) then
            ()
        else
            R.Rnode_graph_clear(graph.Value)

    let nodeGraphGetNodeCount (graph: Raven.Types.Widget) : int =
        if not ((graph.IsCurrent)) then
            0
        else
            let raw_value = R.Rnode_graph_get_node_count(graph.Value)
            raw_value

    let nodeGraphGetNode (graph: Raven.Types.Widget) (index: int) : int =
        if not ((graph.IsCurrent)) then
            0
        else
            let raw_value = R.Rnode_graph_get_node(graph.Value, index)
            raw_value

    let nodeGraphSetNodeTitle (graph: Raven.Types.Widget) (node: int) (title: string) : unit =
        if not ((graph.IsCurrent)) then
            ()
        else
            R.Rnode_graph_set_node_title(graph.Value, node, title)

    let nodeGraphGetNodeTitle (graph: Raven.Types.Widget) (node: int) : string =
        if not ((graph.IsCurrent)) then
            ""
        else
            let raw_value = R.Rnode_graph_get_node_title(graph.Value, node)
            Runtime.text raw_value

    let nodeGraphSetNodePosition (graph: Raven.Types.Widget) (node: int) (x: float32) (y: float32) : unit =
        if not ((graph.IsCurrent)) then
            ()
        else
            R.Rnode_graph_set_node_position(graph.Value, node, x, y)

    let nodeGraphGetNodePosition (graph: Raven.Types.Widget) (node: int) : float32 * float32 =
        if not ((graph.IsCurrent)) then
            (0.0f, 0.0f)
        else
            let mutable out_x = 0.0f
            let mutable out_y = 0.0f
            R.Rnode_graph_get_node_position(graph.Value, node, NativePtr.toNativeInt &&out_x, NativePtr.toNativeInt &&out_y)
            out_x, out_y

    /// Size of a node on the canvas: Raven works it out from its title, its pins and its content.
    let nodeGraphGetNodeSize (graph: Raven.Types.Widget) (node: int) : float32 * float32 =
        if not ((graph.IsCurrent)) then
            (0.0f, 0.0f)
        else
            let mutable out_width = 0.0f
            let mutable out_height = 0.0f
            R.Rnode_graph_get_node_size(graph.Value, node, NativePtr.toNativeInt &&out_width, NativePtr.toNativeInt &&out_height)
            out_width, out_height

    /// Color of the header of the node; without one it takes the accent color of the theme.
    let nodeGraphSetNodeColor (graph: Raven.Types.Widget) (node: int) (r: float32) (g: float32) (b: float32) : unit =
        if not ((graph.IsCurrent)) then
            ()
        else
            R.Rnode_graph_set_node_color(graph.Value, node, r, g, b)

    /// A property of the look of one node: "HeaderStyle" (Solid,
    /// Gradient, Stripe, Tint, None), "HeaderColor", "TitleColor",
    /// "Background", "BorderColor", "BorderWidth", "CornerRadius", "Glow",
    /// "Icon" (an image file shown before its title), or a part and a property
    /// ("Header.Gradient", "Node.ShadowSize"). "" or "Default" gives back the
    /// one of the graph.
    /// Returns: R_FALSE when the name or the value is not one.
    let nodeGraphSetNodeStyle (graph: Raven.Types.Widget) (node: int) (property: string) (value: string) : bool =
        if not ((graph.IsCurrent)) then
            false
        else
            let raw_value = R.Rnode_graph_set_node_style(graph.Value, node, property, value)
            (raw_value <> 0)

    /// Puts a widget inside the node, under its pins: the graph owns
    /// it from now on. R_INVALID_ID removes (and deletes) the one it had.
    let nodeGraphSetNodeContent (graph: Raven.Types.Widget) (node: int) (widget: Raven.Types.Widget option) : unit =
        if not ((graph.IsCurrent) && ((match widget with None -> true | Some value -> value.IsCurrent))) then
            ()
        else
            R.Rnode_graph_set_node_content(graph.Value, node, (match widget with Some value -> value.Value | None -> R.R_INVALID_ID))

    let nodeGraphGetNodeContent (graph: Raven.Types.Widget) (node: int) : Raven.Types.Widget voption =
        if not ((graph.IsCurrent)) then
            ValueNone
        else
            let raw_value = R.Rnode_graph_get_node_content(graph.Value, node)
            if raw_value = R.R_INVALID_ID then ValueNone
            else ValueSome (Raven.Types.Widget.FromRaw raw_value)

    /// Name of the node, the `Name` of its XML element: what
    /// &lt;Link From="name.pin"&gt; and Rnode_graph_find_node look for. Not shown.
    let nodeGraphSetNodeName (graph: Raven.Types.Widget) (node: int) (name: string) : unit =
        if not ((graph.IsCurrent)) then
            ()
        else
            R.Rnode_graph_set_node_name(graph.Value, node, name)

    let nodeGraphGetNodeName (graph: Raven.Types.Widget) (node: int) : string =
        if not ((graph.IsCurrent)) then
            ""
        else
            let raw_value = R.Rnode_graph_get_node_name(graph.Value, node)
            Runtime.text raw_value

    /// Returns: The node of that name, or 0.
    let nodeGraphFindNode (graph: Raven.Types.Widget) (name: string) : int =
        if not ((graph.IsCurrent)) then
            0
        else
            let raw_value = R.Rnode_graph_find_node(graph.Value, name)
            raw_value

    /// type Free text, or NULL for a pin that links to any type. Returns: The pin, or 0.
    let nodeGraphAddInput (graph: Raven.Types.Widget) (node: int) (label: string) (type_: string option) : int =
        if not ((graph.IsCurrent)) then
            0
        else
            let raw_value = R.Rnode_graph_add_input(graph.Value, node, label, Option.toObj type_)
            raw_value

    let nodeGraphAddOutput (graph: Raven.Types.Widget) (node: int) (label: string) (type_: string option) : int =
        if not ((graph.IsCurrent)) then
            0
        else
            let raw_value = R.Rnode_graph_add_output(graph.Value, node, label, Option.toObj type_)
            raw_value

    let nodeGraphRemovePin (graph: Raven.Types.Widget) (pin: int) : unit =
        if not ((graph.IsCurrent)) then
            ()
        else
            R.Rnode_graph_remove_pin(graph.Value, pin)

    let nodeGraphGetPinNode (graph: Raven.Types.Widget) (pin: int) : int =
        if not ((graph.IsCurrent)) then
            0
        else
            let raw_value = R.Rnode_graph_get_pin_node(graph.Value, pin)
            raw_value

    let nodeGraphIsPinOutput (graph: Raven.Types.Widget) (pin: int) : bool =
        if not ((graph.IsCurrent)) then
            false
        else
            let raw_value = R.Rnode_graph_is_pin_output(graph.Value, pin)
            (raw_value <> 0)

    let nodeGraphGetPinLabel (graph: Raven.Types.Widget) (pin: int) : string =
        if not ((graph.IsCurrent)) then
            ""
        else
            let raw_value = R.Rnode_graph_get_pin_label(graph.Value, pin)
            Runtime.text raw_value

    let nodeGraphGetPinType (graph: Raven.Types.Widget) (pin: int) : string =
        if not ((graph.IsCurrent)) then
            ""
        else
            let raw_value = R.Rnode_graph_get_pin_type(graph.Value, pin)
            Runtime.text raw_value

    /// Name of the pin for Rnode_graph_find_pin and for the links of XML; a pin without one answers to its label.
    let nodeGraphSetPinName (graph: Raven.Types.Widget) (pin: int) (name: string) : unit =
        if not ((graph.IsCurrent)) then
            ()
        else
            R.Rnode_graph_set_pin_name(graph.Value, pin, name)

    /// Returns: The pin of a node with that name (or label), or 0.
    let nodeGraphFindPin (graph: Raven.Types.Widget) (node: int) (name: string) : int =
        if not ((graph.IsCurrent)) then
            0
        else
            let raw_value = R.Rnode_graph_find_pin(graph.Value, node, name)
            raw_value

    /// Where a pin is on the canvas (the middle of its dot).
    let nodeGraphGetPinPosition (graph: Raven.Types.Widget) (pin: int) : float32 * float32 =
        if not ((graph.IsCurrent)) then
            (0.0f, 0.0f)
        else
            let mutable out_x = 0.0f
            let mutable out_y = 0.0f
            R.Rnode_graph_get_pin_position(graph.Value, pin, NativePtr.toNativeInt &&out_x, NativePtr.toNativeInt &&out_y)
            out_x, out_y

    /// Returns: The index-th input (or output) of a node, or 0.
    let nodeGraphGetInput (graph: Raven.Types.Widget) (node: int) (index: int) : int =
        if not ((graph.IsCurrent)) then
            0
        else
            let raw_value = R.Rnode_graph_get_input(graph.Value, node, index)
            raw_value

    let nodeGraphGetOutput (graph: Raven.Types.Widget) (node: int) (index: int) : int =
        if not ((graph.IsCurrent)) then
            0
        else
            let raw_value = R.Rnode_graph_get_output(graph.Value, node, index)
            raw_value

    /// Color of the pins of a type and of the links between them.
    let nodeGraphSetTypeColor (graph: Raven.Types.Widget) (type_: string) (r: float32) (g: float32) (b: float32) : unit =
        if not ((graph.IsCurrent)) then
            ()
        else
            R.Rnode_graph_set_type_color(graph.Value, type_, r, g, b)

    /// A property of the pins of a type and of their links: "Shape"
    /// (Circle, Ring, Square, Diamond, Triangle, Arrow), "Size", "Glow",
    /// "LinkShape" (Bezier, Straight, Step, Angled), "LinkWidth", "LinkGlow".
    let nodeGraphSetTypeStyle (graph: Raven.Types.Widget) (type_: string) (property: string) (value: string) : bool =
        if not ((graph.IsCurrent)) then
            false
        else
            let raw_value = R.Rnode_graph_set_type_style(graph.Value, type_, property, value)
            (raw_value <> 0)

    /// The same for one pin ("Shape", "Size", "Glow", "Color").
    let nodeGraphSetPinStyle (graph: Raven.Types.Widget) (pin: int) (property: string) (value: string) : bool =
        if not ((graph.IsCurrent)) then
            false
        else
            let raw_value = R.Rnode_graph_set_pin_style(graph.Value, pin, property, value)
            (raw_value <> 0)

    /// Links an output to an input, as the user does by dragging.
    /// The connect callback is not asked.
    /// Returns: The link; 0 when the pins cannot be linked (two inputs, the
    /// same node, different types).
    let nodeGraphConnect (graph: Raven.Types.Widget) (output_pin: int) (input_pin: int) : int =
        if not ((graph.IsCurrent)) then
            0
        else
            let raw_value = R.Rnode_graph_connect(graph.Value, output_pin, input_pin)
            raw_value

    let nodeGraphDisconnect (graph: Raven.Types.Widget) (link: int) : unit =
        if not ((graph.IsCurrent)) then
            ()
        else
            R.Rnode_graph_disconnect(graph.Value, link)

    let nodeGraphGetLinkCount (graph: Raven.Types.Widget) : int =
        if not ((graph.IsCurrent)) then
            0
        else
            let raw_value = R.Rnode_graph_get_link_count(graph.Value)
            raw_value

    let nodeGraphGetLink (graph: Raven.Types.Widget) (index: int) : int =
        if not ((graph.IsCurrent)) then
            0
        else
            let raw_value = R.Rnode_graph_get_link(graph.Value, index)
            raw_value

    let nodeGraphGetLinkOutput (graph: Raven.Types.Widget) (link: int) : int =
        if not ((graph.IsCurrent)) then
            0
        else
            let raw_value = R.Rnode_graph_get_link_output(graph.Value, link)
            raw_value

    let nodeGraphGetLinkInput (graph: Raven.Types.Widget) (link: int) : int =
        if not ((graph.IsCurrent)) then
            0
        else
            let raw_value = R.Rnode_graph_get_link_input(graph.Value, link)
            raw_value

    /// Returns: The link that arrives at an input pin, or 0.
    let nodeGraphGetInputLink (graph: Raven.Types.Widget) (input_pin: int) : int =
        if not ((graph.IsCurrent)) then
            0
        else
            let raw_value = R.Rnode_graph_get_input_link(graph.Value, input_pin)
            raw_value

    /// Adds a group: a titled frame behind the nodes, to say what a part
    /// of the graph is for. Dragged by its title, it takes along the nodes and
    /// the groups that are whole inside it; its corner resizes it. x, y: its
    /// top-left corner on the canvas. Returns its number (never that of a
    /// node), or 0.
    let nodeGraphAddGroup (graph: Raven.Types.Widget) (title: string) (x: float32) (y: float32) (width: float32) (height: float32) : int =
        if not ((graph.IsCurrent)) then
            0
        else
            let raw_value = R.Rnode_graph_add_group(graph.Value, title, x, y, width, height)
            raw_value

    /// Removes a group; what it holds stays.
    let nodeGraphRemoveGroup (graph: Raven.Types.Widget) (group: int) : unit =
        if not ((graph.IsCurrent)) then
            ()
        else
            R.Rnode_graph_remove_group(graph.Value, group)

    let nodeGraphGetGroupCount (graph: Raven.Types.Widget) : int =
        if not ((graph.IsCurrent)) then
            0
        else
            let raw_value = R.Rnode_graph_get_group_count(graph.Value)
            raw_value

    let nodeGraphGetGroup (graph: Raven.Types.Widget) (index: int) : int =
        if not ((graph.IsCurrent)) then
            0
        else
            let raw_value = R.Rnode_graph_get_group(graph.Value, index)
            raw_value

    let nodeGraphSetGroupTitle (graph: Raven.Types.Widget) (group: int) (title: string) : unit =
        if not ((graph.IsCurrent)) then
            ()
        else
            R.Rnode_graph_set_group_title(graph.Value, group, title)

    let nodeGraphGetGroupTitle (graph: Raven.Types.Widget) (group: int) : string =
        if not ((graph.IsCurrent)) then
            ""
        else
            let raw_value = R.Rnode_graph_get_group_title(graph.Value, group)
            Runtime.text raw_value

    /// Moves or resizes a group alone: the nodes stay where they are.
    let nodeGraphSetGroupRect (graph: Raven.Types.Widget) (group: int) (x: float32) (y: float32) (width: float32) (height: float32) : unit =
        if not ((graph.IsCurrent)) then
            ()
        else
            R.Rnode_graph_set_group_rect(graph.Value, group, x, y, width, height)

    let nodeGraphGetGroupRect (graph: Raven.Types.Widget) (group: int) : float32 * float32 * float32 * float32 =
        if not ((graph.IsCurrent)) then
            (0.0f, 0.0f, 0.0f, 0.0f)
        else
            let mutable out_x = 0.0f
            let mutable out_y = 0.0f
            let mutable out_width = 0.0f
            let mutable out_height = 0.0f
            R.Rnode_graph_get_group_rect(graph.Value, group, NativePtr.toNativeInt &&out_x, NativePtr.toNativeInt &&out_y, NativePtr.toNativeInt &&out_width, NativePtr.toNativeInt &&out_height)
            out_x, out_y, out_width, out_height

    /// Color of the frame and of its title; a negative component restores the color of the look.
    let nodeGraphSetGroupColor (graph: Raven.Types.Widget) (group: int) (r: float32) (g: float32) (b: float32) : unit =
        if not ((graph.IsCurrent)) then
            ()
        else
            R.Rnode_graph_set_group_color(graph.Value, group, r, g, b)

    let nodeGraphIsGroupSelected (graph: Raven.Types.Widget) (group: int) : bool =
        if not ((graph.IsCurrent)) then
            false
        else
            let raw_value = R.Rnode_graph_is_group_selected(graph.Value, group)
            (raw_value <> 0)

    /// The group under a point of the widget (x, y as in the events), the smallest of several, or 0 (a menu for a group).
    let nodeGraphGetGroupAt (graph: Raven.Types.Widget) (x: float32) (y: float32) : int =
        if not ((graph.IsCurrent)) then
            0
        else
            let raw_value = R.Rnode_graph_get_group_at(graph.Value, x, y)
            raw_value

    /// What the middle of the widget shows: a point of the canvas, and how large (1 = one unit per logical unit).
    let nodeGraphSetView (graph: Raven.Types.Widget) (center_x: float32) (center_y: float32) (zoom: float32) : unit =
        if not ((graph.IsCurrent)) then
            ()
        else
            R.Rnode_graph_set_view(graph.Value, center_x, center_y, zoom)

    let nodeGraphGetView (graph: Raven.Types.Widget) : float32 * float32 * float32 =
        if not ((graph.IsCurrent)) then
            (0.0f, 0.0f, 0.0f)
        else
            let mutable out_center_x = 0.0f
            let mutable out_center_y = 0.0f
            let mutable out_zoom = 0.0f
            R.Rnode_graph_get_view(graph.Value, NativePtr.toNativeInt &&out_center_x, NativePtr.toNativeInt &&out_center_y, NativePtr.toNativeInt &&out_zoom)
            out_center_x, out_center_y, out_zoom

    /// Converts a point of the widget (from its corner, as in the events) to the canvas, and back, with the view as it is shown now.
    let nodeGraphToCanvas (graph: Raven.Types.Widget) (x: float32) (y: float32) : float32 * float32 =
        if not ((graph.IsCurrent)) then
            (0.0f, 0.0f)
        else
            let mutable out_canvas_x = 0.0f
            let mutable out_canvas_y = 0.0f
            R.Rnode_graph_to_canvas(graph.Value, x, y, NativePtr.toNativeInt &&out_canvas_x, NativePtr.toNativeInt &&out_canvas_y)
            out_canvas_x, out_canvas_y

    let nodeGraphFromCanvas (graph: Raven.Types.Widget) (canvas_x: float32) (canvas_y: float32) : float32 * float32 =
        if not ((graph.IsCurrent)) then
            (0.0f, 0.0f)
        else
            let mutable out_x = 0.0f
            let mutable out_y = 0.0f
            R.Rnode_graph_from_canvas(graph.Value, canvas_x, canvas_y, NativePtr.toNativeInt &&out_x, NativePtr.toNativeInt &&out_y)
            out_x, out_y

    /// Moves and zooms so that every node shows.
    let nodeGraphFrameAll (graph: Raven.Types.Widget) : unit =
        if not ((graph.IsCurrent)) then
            ()
        else
            R.Rnode_graph_frame_all(graph.Value)

    /// R_FALSE hides the grid of dots (shown by default).
    let nodeGraphSetGridVisible (graph: Raven.Types.Widget) (visible: bool) : unit =
        if not ((graph.IsCurrent)) then
            ()
        else
            R.Rnode_graph_set_grid_visible(graph.Value, (if visible then 1 else 0))

    /// R_TRUE shows the whole graph, small, in the bottom right corner
    /// (Minimap="true" in XML; hidden by default): its nodes in their colors,
    /// and a frame around what the widget shows. A press there brings the
    /// view, a drag moves it. A graph too small for it does not show it.
    let nodeGraphSetMinimap (graph: Raven.Types.Widget) (visible: bool) : unit =
        if not ((graph.IsCurrent)) then
            ()
        else
            R.Rnode_graph_set_minimap(graph.Value, (if visible then 1 else 0))

    let nodeGraphGetMinimap (graph: Raven.Types.Widget) : bool =
        if not ((graph.IsCurrent)) then
            false
        else
            let raw_value = R.Rnode_graph_get_minimap(graph.Value)
            (raw_value <> 0)

    /// The pulses of light that run along the links, from output to
    /// input. By default they run while the pointer is over the graph, and
    /// the window rests the rest of the time. R_TRUE makes them run all the
    /// time (the window then draws without pause); R_FALSE stops them.
    let nodeGraphSetFlowVisible (graph: Raven.Types.Widget) (visible: bool) : unit =
        if not ((graph.IsCurrent)) then
            ()
        else
            R.Rnode_graph_set_flow_visible(graph.Value, (if visible then 1 else 0))

    /// R_TRUE: the user can look but not move, link or delete.
    let nodeGraphSetReadOnly (graph: Raven.Types.Widget) (read_only: bool) : unit =
        if not ((graph.IsCurrent)) then
            ()
        else
            R.Rnode_graph_set_read_only(graph.Value, (if read_only then 1 else 0))

    /// The look the graph starts from (R_PRESET_AUTO by default; Preset="..." in XML).
    let nodeGraphSetPreset (graph: Raven.Types.Widget) (preset: Raven.Types.VisualPreset) : unit =
        if not ((graph.IsCurrent)) then
            ()
        else
            R.Rnode_graph_set_preset(graph.Value, enum<R.VisualPreset> (int preset))

    let nodeGraphGetPreset (graph: Raven.Types.Widget) : Raven.Types.VisualPreset =
        if not ((graph.IsCurrent)) then
            enum<Raven.Types.VisualPreset> 0
        else
            let raw_value = R.Rnode_graph_get_preset(graph.Value)
            enum<Raven.Types.VisualPreset> (int raw_value)

    let nodeGraphSelectNode (graph: Raven.Types.Widget) (node: int) (add: bool) : unit =
        if not ((graph.IsCurrent)) then
            ()
        else
            R.Rnode_graph_select_node(graph.Value, node, (if add then 1 else 0))

    let nodeGraphClearSelection (graph: Raven.Types.Widget) : unit =
        if not ((graph.IsCurrent)) then
            ()
        else
            R.Rnode_graph_clear_selection(graph.Value)

    let nodeGraphIsNodeSelected (graph: Raven.Types.Widget) (node: int) : bool =
        if not ((graph.IsCurrent)) then
            false
        else
            let raw_value = R.Rnode_graph_is_node_selected(graph.Value, node)
            (raw_value <> 0)

    let nodeGraphGetSelectionCount (graph: Raven.Types.Widget) : int =
        if not ((graph.IsCurrent)) then
            0
        else
            let raw_value = R.Rnode_graph_get_selection_count(graph.Value)
            raw_value

    let nodeGraphGetSelectedNode (graph: Raven.Types.Widget) (index: int) : int =
        if not ((graph.IsCurrent)) then
            0
        else
            let raw_value = R.Rnode_graph_get_selected_node(graph.Value, index)
            raw_value

    /// The node under a point of the widget (x, y as in the events: Rnode_graph_to_canvas), or 0.
    let nodeGraphGetNodeAt (graph: Raven.Types.Widget) (x: float32) (y: float32) : int =
        if not ((graph.IsCurrent)) then
            0
        else
            let raw_value = R.Rnode_graph_get_node_at(graph.Value, x, y)
            raw_value

    /// The pin near a point of the widget (or whose tag is under it: Rnode_graph_set_pin_tag), or 0 (a menu for a pin).
    let nodeGraphGetPinAt (graph: Raven.Types.Widget) (x: float32) (y: float32) : int =
        if not ((graph.IsCurrent)) then
            0
        else
            let raw_value = R.Rnode_graph_get_pin_at(graph.Value, x, y)
            raw_value

    /// The link under a point of the widget, or 0 (hidden links are never under it).
    let nodeGraphGetLinkAt (graph: Raven.Types.Widget) (x: float32) (y: float32) : int =
        if not ((graph.IsCurrent)) then
            0
        else
            let raw_value = R.Rnode_graph_get_link_at(graph.Value, x, y)
            raw_value

    /// R_TRUE: this input keeps every link made to it (a state that several
    /// transitions enter) instead of one. Pulling a wire from it starts a new one.
    let nodeGraphSetPinMultiple (graph: Raven.Types.Widget) (pin: int) (multiple: bool) : unit =
        if not ((graph.IsCurrent)) then
            ()
        else
            R.Rnode_graph_set_pin_multiple(graph.Value, pin, (if multiple then 1 else 0))

    /// R_TRUE: the node is running (live debug) : a soft ring breathes around it.
    let nodeGraphSetNodeActive (graph: Raven.Types.Widget) (node: int) (active: bool) : unit =
        if not ((graph.IsCurrent)) then
            ()
        else
            R.Rnode_graph_set_node_active(graph.Value, node, (if active then 1 else 0))

    /// Color of that ring (the success color of the theme by default).
    let nodeGraphSetNodeActiveColor (graph: Raven.Types.Widget) (node: int) (r: float32) (g: float32) (b: float32) : unit =
        if not ((graph.IsCurrent)) then
            ()
        else
            R.Rnode_graph_set_node_active_color(graph.Value, node, r, g, b)

    /// R_FALSE: the Delete key does not remove this node (the root of a tree, the output of a graph).
    let nodeGraphSetNodeDeletable (graph: Raven.Types.Widget) (node: int) (deletable: bool) : unit =
        if not ((graph.IsCurrent)) then
            ()
        else
            R.Rnode_graph_set_node_deletable(graph.Value, node, (if deletable then 1 else 0))

    /// Shows a node at once, without the animation a node added to a shown graph pops in with (an application that rebuilds its graph).
    let nodeGraphSetNodeShown (graph: Raven.Types.Widget) (node: int) : unit =
        if not ((graph.IsCurrent)) then
            ()
        else
            R.Rnode_graph_set_node_shown(graph.Value, node)

    /// The same for a link made with Rnode_graph_connect: drawn whole at once instead of growing from its output.
    let nodeGraphSetLinkShown (graph: Raven.Types.Widget) (link: int) : unit =
        if not ((graph.IsCurrent)) then
            ()
        else
            R.Rnode_graph_set_link_shown(graph.Value, link)

    /// An icon before the title: a texture of the application, shared by many nodes and not deleted with them (the "Icon" style loads one per node from a file). R_INVALID_ID removes it.
    let nodeGraphSetNodeIcon (graph: Raven.Types.Widget) (node: int) (texture: Raven.Types.Texture option) : unit =
        if not ((graph.IsCurrent) && ((match texture with None -> true | Some value -> value.IsCurrent))) then
            ()
        else
            R.Rnode_graph_set_node_icon(graph.Value, node, (match texture with Some value -> value.Value | None -> R.R_INVALID_ID))

    /// A short text in a pill on the top right corner of the node ("1", "!"...); NULL or "" removes it.
    let nodeGraphSetNodeBadge (graph: Raven.Types.Widget) (node: int) (text: string option) : unit =
        if not ((graph.IsCurrent)) then
            ()
        else
            R.Rnode_graph_set_node_badge(graph.Value, node, Option.toObj text)

    /// A short text in a chip of the pin's color outside the node, beside the pin
    /// (left of an input, right of an output): the name of what goes out or comes in
    /// there, as a net label of a schematic. NULL or "" removes it.
    let nodeGraphSetPinTag (graph: Raven.Types.Widget) (pin: int) (text: string option) : unit =
        if not ((graph.IsCurrent)) then
            ()
        else
            R.Rnode_graph_set_pin_tag(graph.Value, pin, Option.toObj text)

    /// R_TRUE: the link stays (its pins are linked, the application keeps
    /// it) but is not drawn and not picked: its two ends are shown otherwise (pin
    /// tags naming it, as the labels of a schematic stand for a wire).
    let nodeGraphSetLinkHidden (graph: Raven.Types.Widget) (link: int) (hidden: bool) : unit =
        if not ((graph.IsCurrent)) then
            ()
        else
            R.Rnode_graph_set_link_hidden(graph.Value, link, (if hidden then 1 else 0))

    /// How much a pin stands out, as while a wire is pulled: 1 shows it as a pin
    /// to go to, -1 steps it back, 0 as usual (an application that links in two clicks).
    let nodeGraphSetPinEmphasis (graph: Raven.Types.Widget) (pin: int) (emphasis: int) : unit =
        if not ((graph.IsCurrent)) then
            ()
        else
            R.Rnode_graph_set_pin_emphasis(graph.Value, pin, emphasis)

    /// The pin whose tag (Rnode_graph_set_pin_tag) is under a point of the widget, or 0: the chip only, not the pin.
    let nodeGraphGetTagAt (graph: Raven.Types.Widget) (x: float32) (y: float32) : int =
        if not ((graph.IsCurrent)) then
            0
        else
            let raw_value = R.Rnode_graph_get_tag_at(graph.Value, x, y)
            raw_value

    /// R_TRUE: the pin's tag is drawn as under the pointer (a stronger fill, a
    /// thicker edge) — every tag of one net lit while the pointer is on one of them.
    let nodeGraphSetPinTagLit (graph: Raven.Types.Widget) (pin: int) (lit: bool) : unit =
        if not ((graph.IsCurrent)) then
            ()
        else
            R.Rnode_graph_set_pin_tag_lit(graph.Value, pin, (if lit then 1 else 0))

    /// Pin labels wider than `width` (logical units) are cut short with an
    /// ellipsis and the nodes are laid out with them so (compact ports); 0, the
    /// default, shows every label whole.
    let nodeGraphSetPinLabelWidth (graph: Raven.Types.Widget) (width: float32) : unit =
        if not ((graph.IsCurrent)) then
            ()
        else
            R.Rnode_graph_set_pin_label_width(graph.Value, width)

    let nodeGraphGetPinLabelWidth (graph: Raven.Types.Widget) : float32 =
        if not ((graph.IsCurrent)) then
            0.0f
        else
            let raw_value = R.Rnode_graph_get_pin_label_width(graph.Value)
            raw_value

    /// Color of the badge pill of one node (Rnode_graph_set_node_badge); its text turns dark or light to suit it. A negative component restores the look's color.
    let nodeGraphSetNodeBadgeColor (graph: Raven.Types.Widget) (node: int) (r: float32) (g: float32) (b: float32) : unit =
        if not ((graph.IsCurrent)) then
            ()
        else
            R.Rnode_graph_set_node_badge_color(graph.Value, node, r, g, b)

    let blockEditorCreate () : Result<Raven.Types.Widget, RavenError> =
        let raw_value = R.Rblock_editor_create()
        if raw_value = R.R_INVALID_ID then
            Error (Raven.Error.lastOr "Rblock_editor_create")
        else Ok (Raven.Types.Widget.FromRaw raw_value)

    /// A kind of block, and its block in the palette. Returns its index, -1 on an error.
    let blockEditorAddKind (editor: Raven.Types.Widget) (name: string) (label: string) (shape: Raven.Types.BlockShape) (category: string) : int =
        if not ((editor.IsCurrent)) then
            0
        else
            let raw_value = R.Rblock_editor_add_kind(editor.Value, name, label, enum<R.BlockShape> (int shape), category)
            raw_value

    /// Color of the blocks of a category (Raven picks one from its name otherwise).
    let blockEditorSetCategoryColor (editor: Raven.Types.Widget) (category: string) (r: float32) (g: float32) (b: float32) : unit =
        if not ((editor.IsCurrent)) then
            ()
        else
            R.Rblock_editor_set_category_color(editor.Value, category, r, g, b)

    let blockEditorSetPaletteVisible (editor: Raven.Types.Widget) (visible: bool) : unit =
        if not ((editor.IsCurrent)) then
            ()
        else
            R.Rblock_editor_set_palette_visible(editor.Value, (if visible then 1 else 0))

    /// A new block, the top of a script of its own at x, y (canvas units). Returns it, 0 on an error.
    let blockEditorAddBlock (editor: Raven.Types.Widget) (kind: string) (x: float32) (y: float32) : int =
        if not ((editor.IsCurrent)) then
            0
        else
            let raw_value = R.Rblock_editor_add_block(editor.Value, kind, x, y)
            raw_value

    /// Removes a block and everything that hangs under it.
    let blockEditorRemoveBlock (editor: Raven.Types.Widget) (block: int) : unit =
        if not ((editor.IsCurrent)) then
            ()
        else
            R.Rblock_editor_remove_block(editor.Value, block)

    let blockEditorClear (editor: Raven.Types.Widget) : unit =
        if not ((editor.IsCurrent)) then
            ()
        else
            R.Rblock_editor_clear(editor.Value)

    /// Puts a block (with what is under it) at a place of another one. R_FALSE when it does not fit there.
    let blockEditorAttach (editor: Raven.Types.Widget) (block: int) (target: int) (place: Raven.Types.BlockPlace) (index: int) : bool =
        if not ((editor.IsCurrent)) then
            false
        else
            let raw_value = R.Rblock_editor_attach(editor.Value, block, target, enum<R.BlockPlace> (int place), index)
            (raw_value <> 0)

    /// Takes a block (with what is under it) out: a script of its own at x, y.
    let blockEditorDetach (editor: Raven.Types.Widget) (block: int) (x: float32) (y: float32) : unit =
        if not ((editor.IsCurrent)) then
            ()
        else
            R.Rblock_editor_detach(editor.Value, block, x, y)

    let blockEditorGetScriptCount (editor: Raven.Types.Widget) : int =
        if not ((editor.IsCurrent)) then
            0
        else
            let raw_value = R.Rblock_editor_get_script_count(editor.Value)
            raw_value

    /// The top block of a script.
    let blockEditorGetScript (editor: Raven.Types.Widget) (index: int) : int =
        if not ((editor.IsCurrent)) then
            0
        else
            let raw_value = R.Rblock_editor_get_script(editor.Value, index)
            raw_value

    let blockEditorGetKind (editor: Raven.Types.Widget) (block: int) : string option =
        if not ((editor.IsCurrent)) then
            None
        else
            let raw_value = R.Rblock_editor_get_kind(editor.Value, block)
            Runtime.textOption raw_value

    /// The block under it, 0 if none.
    let blockEditorGetNext (editor: Raven.Types.Widget) (block: int) : int =
        if not ((editor.IsCurrent)) then
            0
        else
            let raw_value = R.Rblock_editor_get_next(editor.Value, block)
            raw_value

    let blockEditorGetMouthCount (editor: Raven.Types.Widget) (block: int) : int =
        if not ((editor.IsCurrent)) then
            0
        else
            let raw_value = R.Rblock_editor_get_mouth_count(editor.Value, block)
            raw_value

    /// The first block in a mouth of a C block, 0 if empty.
    let blockEditorGetBody (editor: Raven.Types.Widget) (block: int) (mouth: int) : int =
        if not ((editor.IsCurrent)) then
            0
        else
            let raw_value = R.Rblock_editor_get_body(editor.Value, block, mouth)
            raw_value

    let blockEditorGetSlotCount (editor: Raven.Types.Widget) (block: int) : int =
        if not ((editor.IsCurrent)) then
            0
        else
            let raw_value = R.Rblock_editor_get_slot_count(editor.Value, block)
            raw_value

    /// The value block in a slot, 0 if the slot holds a typed value.
    let blockEditorGetInput (editor: Raven.Types.Widget) (block: int) (slot: int) : int =
        if not ((editor.IsCurrent)) then
            0
        else
            let raw_value = R.Rblock_editor_get_input(editor.Value, block, slot)
            raw_value

    /// The typed value of a slot.
    let blockEditorGetValue (editor: Raven.Types.Widget) (block: int) (slot: int) : string option =
        if not ((editor.IsCurrent)) then
            None
        else
            let raw_value = R.Rblock_editor_get_value(editor.Value, block, slot)
            Runtime.textOption raw_value

    let blockEditorSetValue (editor: Raven.Types.Widget) (block: int) (slot: int) (value: string) : unit =
        if not ((editor.IsCurrent)) then
            ()
        else
            R.Rblock_editor_set_value(editor.Value, block, slot, value)

    let blockEditorGetPosition (editor: Raven.Types.Widget) (block: int) : float32 * float32 =
        if not ((editor.IsCurrent)) then
            (0.0f, 0.0f)
        else
            let mutable out_x = 0.0f
            let mutable out_y = 0.0f
            R.Rblock_editor_get_position(editor.Value, block, NativePtr.toNativeInt &&out_x, NativePtr.toNativeInt &&out_y)
            out_x, out_y

    /// R_TRUE: the block is running: a halo breathes around it.
    let blockEditorSetBlockGlow (editor: Raven.Types.Widget) (block: int) (glow: bool) : unit =
        if not ((editor.IsCurrent)) then
            ()
        else
            R.Rblock_editor_set_block_glow(editor.Value, block, (if glow then 1 else 0))

    /// Every script as text (valid until the next call).
    let blockEditorSave (editor: Raven.Types.Widget) : string =
        if not ((editor.IsCurrent)) then
            ""
        else
            let raw_value = R.Rblock_editor_save(editor.Value)
            Runtime.text raw_value

    /// Replaces the scripts with those of a text from Rblock_editor_save.
    let blockEditorLoad (editor: Raven.Types.Widget) (text: string) : int =
        if not ((editor.IsCurrent)) then
            0
        else
            let raw_value = R.Rblock_editor_load(editor.Value, text)
            raw_value

    /// The choices of a %m slot of a kind, separated by '\n' ("" : the slot is typed in).
    let blockEditorSetSlotOptions (editor: Raven.Types.Widget) (kind: string) (slot: int) (options: string) : unit =
        if not ((editor.IsCurrent)) then
            ()
        else
            R.Rblock_editor_set_slot_options(editor.Value, kind, slot, options)

    /// R_FALSE: the kind is not in the palette (its blocks stay where they are).
    let blockEditorSetKindVisible (editor: Raven.Types.Widget) (kind: string) (visible: bool) : unit =
        if not ((editor.IsCurrent)) then
            ()
        else
            R.Rblock_editor_set_kind_visible(editor.Value, kind, (if visible then 1 else 0))

    /// A new label for a kind (a function that takes one more input...).
    /// The blocks of that kind keep the values of the slots that are still there.
    let blockEditorSetKindLabel (editor: Raven.Types.Widget) (kind: string) (label: string) : bool =
        if not ((editor.IsCurrent)) then
            false
        else
            let raw_value = R.Rblock_editor_set_kind_label(editor.Value, kind, label)
            (raw_value <> 0)

    /// R_FALSE: the user cannot delete the block (the entry of a function). Not saved.
    let blockEditorSetBlockDeletable (editor: Raven.Types.Widget) (block: int) (deletable: bool) : unit =
        if not ((editor.IsCurrent)) then
            ()
        else
            R.Rblock_editor_set_block_deletable(editor.Value, block, (if deletable then 1 else 0))

    let blockEditorGetSelectionCount (editor: Raven.Types.Widget) : int =
        if not ((editor.IsCurrent)) then
            0
        else
            let raw_value = R.Rblock_editor_get_selection_count(editor.Value)
            raw_value

    let blockEditorGetSelected (editor: Raven.Types.Widget) (index: int) : int =
        if not ((editor.IsCurrent)) then
            0
        else
            let raw_value = R.Rblock_editor_get_selected(editor.Value, index)
            raw_value

    /// Selects a block (add: R_FALSE clears the selection first ; block 0 : only clears).
    let blockEditorSelect (editor: Raven.Types.Widget) (block: int) (add: bool) : unit =
        if not ((editor.IsCurrent)) then
            ()
        else
            R.Rblock_editor_select(editor.Value, block, (if add then 1 else 0))

    /// Pan (canvas units at the top left) and zoom.
    let blockEditorGetView (editor: Raven.Types.Widget) : float32 * float32 * float32 =
        if not ((editor.IsCurrent)) then
            (0.0f, 0.0f, 0.0f)
        else
            let mutable out_x = 0.0f
            let mutable out_y = 0.0f
            let mutable out_zoom = 0.0f
            R.Rblock_editor_get_view(editor.Value, NativePtr.toNativeInt &&out_x, NativePtr.toNativeInt &&out_y, NativePtr.toNativeInt &&out_zoom)
            out_x, out_y, out_zoom

    let blockEditorSetView (editor: Raven.Types.Widget) (x: float32) (y: float32) (zoom: float32) : unit =
        if not ((editor.IsCurrent)) then
            ()
        else
            R.Rblock_editor_set_view(editor.Value, x, y, zoom)

    /// The number of changes (runs of lines removed and / or added) between two texts. Any thread.
    let diffCountChanges (left: string) (right: string) (flags: Raven.Types.DiffFlags) : int =
        let raw_value = R.Rdiff_count_changes(left, right, uint32 (int flags))
        raw_value

    let diffViewCreate () : Result<Raven.Types.Widget, RavenError> =
        let raw_value = R.Rdiff_view_create()
        if raw_value = R.R_INVALID_ID then
            Error (Raven.Error.lastOr "Rdiff_view_create")
        else Ok (Raven.Types.Widget.FromRaw raw_value)

    /// The two texts to compare (NULL: empty). Lines end with "\n" or "\r\n".
    let diffViewSetTexts (diff_view: Raven.Types.Widget) (left: string option) (right: string option) : unit =
        if not ((diff_view.IsCurrent)) then
            ()
        else
            R.Rdiff_view_set_texts(diff_view.Value, Option.toObj left, Option.toObj right)

    /// Names shown over the two sides (file names, "Before" / "After"); NULL: none. Their extension chooses the colors of the code.
    let diffViewSetNames (diff_view: Raven.Types.Widget) (left_name: string option) (right_name: string option) : unit =
        if not ((diff_view.IsCurrent)) then
            ()
        else
            R.Rdiff_view_set_names(diff_view.Value, Option.toObj left_name, Option.toObj right_name)

    /// Compares two files. Their paths become the names unless names
    /// were given. Returns: R_FALSE when a file cannot be read (it is compared
    /// as empty).
    let diffViewLoadFiles (diff_view: Raven.Types.Widget) (left_path: string) (right_path: string) : bool =
        if not ((diff_view.IsCurrent)) then
            false
        else
            let raw_value = R.Rdiff_view_load_files(diff_view.Value, left_path, right_path)
            (raw_value <> 0)

    /// Shows a patch (unified diff: the output of `git diff`, `diff -u`)
    /// instead of two texts: each file with its name, each hunk with its header.
    /// Returns: R_FALSE when the text holds no hunk (nothing is shown).
    let diffViewSetPatch (diff_view: Raven.Types.Widget) (patch: string) : bool =
        if not ((diff_view.IsCurrent)) then
            false
        else
            let raw_value = R.Rdiff_view_set_patch(diff_view.Value, patch)
            (raw_value <> 0)

    let diffViewSetMode (diff_view: Raven.Types.Widget) (mode: Raven.Types.DiffViewMode) : unit =
        if not ((diff_view.IsCurrent)) then
            ()
        else
            R.Rdiff_view_set_mode(diff_view.Value, enum<R.DiffViewMode> (int mode))

    let diffViewGetMode (diff_view: Raven.Types.Widget) : Raven.Types.DiffViewMode =
        if not ((diff_view.IsCurrent)) then
            enum<Raven.Types.DiffViewMode> 0
        else
            let raw_value = R.Rdiff_view_get_mode(diff_view.Value)
            enum<Raven.Types.DiffViewMode> (int raw_value)

    /// Unchanged lines shown around each change (3 by default); the
    /// others are folded. A negative number shows every line.
    let diffViewSetContext (diff_view: Raven.Types.Widget) (lines: int) : unit =
        if not ((diff_view.IsCurrent)) then
            ()
        else
            R.Rdiff_view_set_context(diff_view.Value, lines)

    let diffViewGetContext (diff_view: Raven.Types.Widget) : int =
        if not ((diff_view.IsCurrent)) then
            0
        else
            let raw_value = R.Rdiff_view_get_context(diff_view.Value)
            raw_value

    /// How lines are compared: RDiffFlags (0 by default). Not used by a patch.
    let diffViewSetFlags (diff_view: Raven.Types.Widget) (flags: Raven.Types.DiffFlags) : unit =
        if not ((diff_view.IsCurrent)) then
            ()
        else
            R.Rdiff_view_set_flags(diff_view.Value, uint32 (int flags))

    let diffViewGetFlags (diff_view: Raven.Types.Widget) : Raven.Types.DiffFlags =
        if not ((diff_view.IsCurrent)) then
            enum<Raven.Types.DiffFlags> 0
        else
            let raw_value = R.Rdiff_view_get_flags(diff_view.Value)
            enum<Raven.Types.DiffFlags> (int raw_value)

    /// Marks the words that changed inside a changed line (default R_TRUE).
    let diffViewSetWordDiff (diff_view: Raven.Types.Widget) (enabled: bool) : unit =
        if not ((diff_view.IsCurrent)) then
            ()
        else
            R.Rdiff_view_set_word_diff(diff_view.Value, (if enabled then 1 else 0))

    /// Shows the numbers of the lines (default R_TRUE).
    let diffViewSetLineNumbers (diff_view: Raven.Types.Widget) (visible: bool) : unit =
        if not ((diff_view.IsCurrent)) then
            ()
        else
            R.Rdiff_view_set_line_numbers(diff_view.Value, (if visible then 1 else 0))

    /// Colors the code as the text editor does: a language name of
    /// Rlanguage_register ("C", "Python", "JSON"...), "None" for plain text,
    /// NULL (default) to guess it from the extension of the names.
    let diffViewSetLanguage (diff_view: Raven.Types.Widget) (language: string option) : unit =
        if not ((diff_view.IsCurrent)) then
            ()
        else
            R.Rdiff_view_set_language(diff_view.Value, Option.toObj language)

    /// The number of changes: runs of lines removed and / or added.
    let diffViewGetChangeCount (diff_view: Raven.Types.Widget) : int =
        if not ((diff_view.IsCurrent)) then
            0
        else
            let raw_value = R.Rdiff_view_get_change_count(diff_view.Value)
            raw_value

    /// Where a change is: its first line and its number of lines on
    /// each side (a count of 0: nothing on that side; the line is then the one
    /// after which the other side's lines go). Returns: R_FALSE when there is
    /// no such change.
    let diffViewGetChange (diff_view: Raven.Types.Widget) (change: int) : bool * int * int * int * int =
        if not ((diff_view.IsCurrent)) then
            (false, 0, 0, 0, 0)
        else
            let mutable out_left_line = 0
            let mutable out_left_count = 0
            let mutable out_right_line = 0
            let mutable out_right_count = 0
            let raw_value = R.Rdiff_view_get_change(diff_view.Value, change, NativePtr.toNativeInt &&out_left_line, NativePtr.toNativeInt &&out_left_count, NativePtr.toNativeInt &&out_right_line, NativePtr.toNativeInt &&out_right_count)
            (raw_value <> 0), out_left_line, out_left_count, out_right_line, out_right_count

    /// Scrolls to a change (from 0) and marks it as the current one.
    let diffViewGoToChange (diff_view: Raven.Types.Widget) (change: int) : unit =
        if not ((diff_view.IsCurrent)) then
            ()
        else
            R.Rdiff_view_go_to_change(diff_view.Value, change)

    /// The current change, -1 before the first one is gone to.
    let diffViewGetCurrentChange (diff_view: Raven.Types.Widget) : int =
        if not ((diff_view.IsCurrent)) then
            0
        else
            let raw_value = R.Rdiff_view_get_current_change(diff_view.Value)
            raw_value

    /// Goes to the next / previous change. Returns: Its index, -1 when there is none.
    let diffViewNextChange (diff_view: Raven.Types.Widget) : int =
        if not ((diff_view.IsCurrent)) then
            0
        else
            let raw_value = R.Rdiff_view_next_change(diff_view.Value)
            raw_value

    let diffViewPrevChange (diff_view: Raven.Types.Widget) : int =
        if not ((diff_view.IsCurrent)) then
            0
        else
            let raw_value = R.Rdiff_view_prev_change(diff_view.Value)
            raw_value

    /// The rows shown, folds, hunk headers and notes included.
    let diffViewGetRowCount (diff_view: Raven.Types.Widget) : int =
        if not ((diff_view.IsCurrent)) then
            0
        else
            let raw_value = R.Rdiff_view_get_row_count(diff_view.Value)
            raw_value

    /// What a row shows, and the numbers of its lines (0 for a side it
    /// has no line of). A fold gives the first line it hides on each side.
    let diffViewGetRow (diff_view: Raven.Types.Widget) (row: int) : Raven.Types.DiffRowKind * int * int =
        if not ((diff_view.IsCurrent)) then
            (enum<Raven.Types.DiffRowKind> 0, 0, 0)
        else
            let mutable out_left_line = 0
            let mutable out_right_line = 0
            let raw_value = R.Rdiff_view_get_row(diff_view.Value, row, NativePtr.toNativeInt &&out_left_line, NativePtr.toNativeInt &&out_right_line)
            enum<Raven.Types.DiffRowKind> (int raw_value), out_left_line, out_right_line

    /// The text of a row on one side (in unified mode the side does not
    /// matter for a line); a fold, a hunk, a file or a note give their label.
    /// Valid until the next call. "" when there is none.
    let diffViewGetRowText (diff_view: Raven.Types.Widget) (row: int) (side: Raven.Types.DiffSide) : string =
        if not ((diff_view.IsCurrent)) then
            ""
        else
            let raw_value = R.Rdiff_view_get_row_text(diff_view.Value, row, enum<R.DiffSide> (int side))
            Runtime.text raw_value

    /// Shows the lines of a fold. Returns: R_FALSE when the row is not a fold.
    let diffViewExpand (diff_view: Raven.Types.Widget) (row: int) : bool =
        if not ((diff_view.IsCurrent)) then
            false
        else
            let raw_value = R.Rdiff_view_expand(diff_view.Value, row)
            (raw_value <> 0)

    /// The first row at the top of the view; Rdiff_view_scroll_to_row brings one there.
    let diffViewGetFirstVisibleRow (diff_view: Raven.Types.Widget) : int =
        if not ((diff_view.IsCurrent)) then
            0
        else
            let raw_value = R.Rdiff_view_get_first_visible_row(diff_view.Value)
            raw_value

    let diffViewScrollToRow (diff_view: Raven.Types.Widget) (row: int) : unit =
        if not ((diff_view.IsCurrent)) then
            ()
        else
            R.Rdiff_view_scroll_to_row(diff_view.Value, row)

    /// Attaches a short note to a line (a review comment, an error): a
    /// mark in the gutter and the text in a row under the line, which is never
    /// folded away. Several notes may go to one line.
    let diffViewAddAnnotation (diff_view: Raven.Types.Widget) (side: Raven.Types.DiffSide) (line: int) (text: string) : unit =
        if not ((diff_view.IsCurrent)) then
            ()
        else
            R.Rdiff_view_add_annotation(diff_view.Value, enum<R.DiffSide> (int side), line, text)

    let diffViewClearAnnotations (diff_view: Raven.Types.Widget) : unit =
        if not ((diff_view.IsCurrent)) then
            ()
        else
            R.Rdiff_view_clear_annotations(diff_view.Value)

    /// The text selected by the user ("" when none), one line after another.
    let diffViewGetSelectedText (diff_view: Raven.Types.Widget) : string =
        if not ((diff_view.IsCurrent)) then
            ""
        else
            let raw_value = R.Rdiff_view_get_selected_text(diff_view.Value)
            Runtime.text raw_value

    let mermaidViewCreate (source: string) : Result<Raven.Types.Widget, RavenError> =
        let raw_value = R.Rmermaid_view_create(source)
        if raw_value = R.R_INVALID_ID then
            Error (Raven.Error.lastOr "Rmermaid_view_create")
        else Ok (Raven.Types.Widget.FromRaw raw_value)

    /// The text of the diagram (NULL: none). It is read and laid out again.
    let mermaidViewSetSource (view: Raven.Types.Widget) (source: string option) : unit =
        if not ((view.IsCurrent)) then
            ()
        else
            R.Rmermaid_view_set_source(view.Value, Option.toObj source)

    let mermaidViewGetSource (view: Raven.Types.Widget) : string =
        if not ((view.IsCurrent)) then
            ""
        else
            let raw_value = R.Rmermaid_view_get_source(view.Value)
            Runtime.text raw_value

    /// Reads the text of a file (a .mmd) as the diagram. Returns: R_FALSE when it cannot be read.
    let mermaidViewLoadFile (view: Raven.Types.Widget) (path: string) : bool =
        if not ((view.IsCurrent)) then
            false
        else
            let raw_value = R.Rmermaid_view_load_file(view.Value, path)
            (raw_value <> 0)

    /// The kind of diagram read; R_MERMAID_NONE for an empty text or an error.
    let mermaidViewGetKind (view: Raven.Types.Widget) : Raven.Types.MermaidKind =
        if not ((view.IsCurrent)) then
            enum<Raven.Types.MermaidKind> 0
        else
            let raw_value = R.Rmermaid_view_get_kind(view.Value)
            enum<Raven.Types.MermaidKind> (int raw_value)

    /// The line (from 1) of the first error of the text; 0 when it was read.
    let mermaidViewGetErrorLine (view: Raven.Types.Widget) : int =
        if not ((view.IsCurrent)) then
            0
        else
            let raw_value = R.Rmermaid_view_get_error_line(view.Value)
            raw_value

    /// What the error is ("unknown statement \"foo\""); "" when none.
    let mermaidViewGetError (view: Raven.Types.Widget) : string =
        if not ((view.IsCurrent)) then
            ""
        else
            let raw_value = R.Rmermaid_view_get_error(view.Value)
            Runtime.text raw_value

    /// "flowchart with 12 nodes and 11 links": the accessible name of the view.
    let mermaidViewGetSummary (view: Raven.Types.Widget) : string =
        if not ((view.IsCurrent)) then
            ""
        else
            let raw_value = R.Rmermaid_view_get_summary(view.Value)
            Runtime.text raw_value

    /// The nodes of a flowchart or a state diagram (states, the start
    /// and end points), the participants of a sequence diagram, the slices of
    /// a pie.
    let mermaidViewGetNodeCount (view: Raven.Types.Widget) : int =
        if not ((view.IsCurrent)) then
            0
        else
            let raw_value = R.Rmermaid_view_get_node_count(view.Value)
            raw_value

    /// A node: its name in the text, its label, and its rectangle in the
    /// units of the diagram (Rmermaid_view_get_scale gives the size on screen).
    /// Any pointer may be NULL. The texts are valid until the source changes.
    /// Returns: R_FALSE when `index` is out of range.
    let mermaidViewGetNode (view: Raven.Types.Widget) (index: int) : bool * string option * string option * float32 * float32 * float32 * float32 =
        if not ((view.IsCurrent)) then
            (false, None, None, 0.0f, 0.0f, 0.0f, 0.0f)
        else
            let mutable out_id = 0n
            let mutable out_label = 0n
            let mutable out_x = 0.0f
            let mutable out_y = 0.0f
            let mutable out_width = 0.0f
            let mutable out_height = 0.0f
            let raw_value = R.Rmermaid_view_get_node(view.Value, index, NativePtr.toNativeInt &&out_id, NativePtr.toNativeInt &&out_label, NativePtr.toNativeInt &&out_x, NativePtr.toNativeInt &&out_y, NativePtr.toNativeInt &&out_width, NativePtr.toNativeInt &&out_height)
            (raw_value <> 0), Runtime.textOption out_id, Runtime.textOption out_label, out_x, out_y, out_width, out_height

    /// Links of a graph, transitions of a state diagram, messages of a sequence diagram.
    let mermaidViewGetEdgeCount (view: Raven.Types.Widget) : int =
        if not ((view.IsCurrent)) then
            0
        else
            let raw_value = R.Rmermaid_view_get_edge_count(view.Value)
            raw_value

    /// The nodes a link goes from and to (indices of Rmermaid_view_get_node), and its label.
    let mermaidViewGetEdge (view: Raven.Types.Widget) (index: int) : int * int * int * string option =
        if not ((view.IsCurrent)) then
            (0, 0, 0, None)
        else
            let mutable out_from = 0
            let mutable out_to = 0
            let mutable out_label = 0n
            let raw_value = R.Rmermaid_view_get_edge(view.Value, index, NativePtr.toNativeInt &&out_from, NativePtr.toNativeInt &&out_to, NativePtr.toNativeInt &&out_label)
            raw_value, out_from, out_to, Runtime.textOption out_label

    /// The size of the diagram in its own units (at the font size of the widget).
    let mermaidViewGetDiagramSize (view: Raven.Types.Widget) : float32 * float32 =
        if not ((view.IsCurrent)) then
            (0.0f, 0.0f)
        else
            let mutable out_width = 0.0f
            let mutable out_height = 0.0f
            R.Rmermaid_view_get_diagram_size(view.Value, NativePtr.toNativeInt &&out_width, NativePtr.toNativeInt &&out_height)
            out_width, out_height

    let mermaidViewSetFit (view: Raven.Types.Widget) (fit: Raven.Types.MermaidFit) : unit =
        if not ((view.IsCurrent)) then
            ()
        else
            R.Rmermaid_view_set_fit(view.Value, enum<R.MermaidFit> (int fit))

    let mermaidViewGetFit (view: Raven.Types.Widget) : Raven.Types.MermaidFit =
        if not ((view.IsCurrent)) then
            enum<Raven.Types.MermaidFit> 0
        else
            let raw_value = R.Rmermaid_view_get_fit(view.Value)
            enum<Raven.Types.MermaidFit> (int raw_value)

    /// A factor applied to the size of the diagram (1 by default; 0.25 to 8).
    let mermaidViewSetZoom (view: Raven.Types.Widget) (zoom: float32) : unit =
        if not ((view.IsCurrent)) then
            ()
        else
            R.Rmermaid_view_set_zoom(view.Value, zoom)

    let mermaidViewGetZoom (view: Raven.Types.Widget) : float32 =
        if not ((view.IsCurrent)) then
            0.0f
        else
            let raw_value = R.Rmermaid_view_get_zoom(view.Value)
            raw_value

    /// The scale the diagram is drawn at: the zoom, and what the fit made of it.
    let mermaidViewGetScale (view: Raven.Types.Widget) : float32 =
        if not ((view.IsCurrent)) then
            0.0f
        else
            let raw_value = R.Rmermaid_view_get_scale(view.Value)
            raw_value

    /// Writes the view as shown as a PNG file (the window is captured,
    /// Rwindow_capture). Returns: R_FALSE when the view is not in a shown
    /// window, the backend cannot capture, or the file cannot be written.
    let mermaidViewSavePng (view: Raven.Types.Widget) (path: string) : bool =
        if not ((view.IsCurrent)) then
            false
        else
            let raw_value = R.Rmermaid_view_save_png(view.Value, path)
            (raw_value <> 0)

    /// Writes the diagram as an SVG file, in the colors of the theme.
    let mermaidViewSaveSvg (view: Raven.Types.Widget) (path: string) : bool =
        if not ((view.IsCurrent)) then
            false
        else
            let raw_value = R.Rmermaid_view_save_svg(view.Value, path)
            (raw_value <> 0)

    /// Reads a text without drawing it: what an editor checks as the
    /// user types. Callable from any thread.
    /// error_line Receives the line of the first error (from 1), 0 when none; may be NULL.
    /// Returns: The kind of diagram; R_MERMAID_NONE when the text is empty or has an error.
    let mermaidCheck (source: string) : Raven.Types.MermaidKind * int =
        let mutable out_error_line = 0
        let raw_value = R.Rmermaid_check(source, NativePtr.toNativeInt &&out_error_line)
        enum<Raven.Types.MermaidKind> (int raw_value), out_error_line


module Dialogs =
    let dialogClose = DialogsImpl.dialogClose
    let messageBox = DialogsImpl.messageBox
    let popupClose = DialogsImpl.popupClose

    /// Shows a dialog and waits until it closes. Returns its result.
    let dialogRun (window: Raven.Types.Window) (content: Raven.Types.Widget) : int =
        if not ((window.IsCurrent) && (content.IsCurrent)) then
            0
        else
            let raw_value = R.Rdialog_run(window.Value, content.Value)
            raw_value

    /// Returns: R_TRUE while the widget is shown as a popup.
    let popupIsOpen (content: Raven.Types.Widget) : bool =
        if not ((content.IsCurrent)) then
            false
        else
            let raw_value = R.Rpopup_is_open(content.Value)
            (raw_value <> 0)

    /// Returns: R_TRUE while a dialog is shown in the window.
    let windowHasDialog (window: Raven.Types.Window) : bool =
        if not ((window.IsCurrent)) then
            false
        else
            let raw_value = R.Rwindow_has_dialog(window.Value)
            (raw_value <> 0)

    /// What the last file dialog returned: several paths with R_FILE_DIALOG_MULTIPLE.
    let fileDialogGetResultCount () : int =
        let raw_value = R.Rfile_dialog_get_result_count()
        raw_value

    let fileDialogGetResult (index: int) : string option =
        let raw_value = R.Rfile_dialog_get_result(index)
        Runtime.textOption raw_value

    let fileUnregisterMemory (path: string) : unit =
        R.Rfile_unregister_memory(path)

    /// R_TRUE when `path` is a file registered with Rfile_register_memory.
    let fileIsMemory (path: string) : bool =
        let raw_value = R.Rfile_is_memory(path)
        (raw_value <> 0)

    let fileWrite (path: string) (data: byte[]) : int =
        let data_bytes = data
        Runtime.withPinned data_bytes (fun data_ptr data_len ->
            let raw_value = R.Rfile_write(path, data_ptr, data_len)
            raw_value
        )

    let fileBrowserCreate () : Result<Raven.Types.Widget, RavenError> =
        let raw_value = R.Rfile_browser_create()
        if raw_value = R.R_INVALID_ID then
            Error (Raven.Error.lastOr "Rfile_browser_create")
        else Ok (Raven.Types.Widget.FromRaw raw_value)

    let fileBrowserSetMode (browser: Raven.Types.Widget) (mode: Raven.Types.FileBrowserMode) : unit =
        if not ((browser.IsCurrent)) then
            ()
        else
            R.Rfile_browser_set_mode(browser.Value, enum<R.FileBrowserMode> (int mode))

    /// Shows a folder. "~" is the home of the user. Returns R_FALSE when it cannot be read.
    let fileBrowserSetDirectory (browser: Raven.Types.Widget) (path: string) : bool =
        if not ((browser.IsCurrent)) then
            false
        else
            let raw_value = R.Rfile_browser_set_directory(browser.Value, path)
            (raw_value <> 0)

    let fileBrowserGetDirectory (browser: Raven.Types.Widget) : string =
        if not ((browser.IsCurrent)) then
            ""
        else
            let raw_value = R.Rfile_browser_get_directory(browser.Value)
            Runtime.text raw_value

    /// Reads the folder again.
    let fileBrowserRefresh (browser: Raven.Types.Widget) : unit =
        if not ((browser.IsCurrent)) then
            ()
        else
            R.Rfile_browser_refresh(browser.Value)

    let fileBrowserSetShowHidden (browser: Raven.Types.Widget) (show: bool) : unit =
        if not ((browser.IsCurrent)) then
            ()
        else
            R.Rfile_browser_set_show_hidden(browser.Value, (if show then 1 else 0))

    /// R_TRUE lets several files be selected (Ctrl and Shift with a click).
    let fileBrowserSetMultiple (browser: Raven.Types.Widget) (multiple: bool) : unit =
        if not ((browser.IsCurrent)) then
            ()
        else
            R.Rfile_browser_set_multiple(browser.Value, (if multiple then 1 else 0))

    /// R_FALSE hides the name field, the filter list and the buttons:
    /// what remains is an explorer to put in a side panel. Shown by default.
    let fileBrowserSetControlsVisible (browser: Raven.Types.Widget) (visible: bool) : unit =
        if not ((browser.IsCurrent)) then
            ()
        else
            R.Rfile_browser_set_controls_visible(browser.Value, (if visible then 1 else 0))

    /// R_FALSE hides the list of places on the left.
    let fileBrowserSetPlacesVisible (browser: Raven.Types.Widget) (visible: bool) : unit =
        if not ((browser.IsCurrent)) then
            ()
        else
            R.Rfile_browser_set_places_visible(browser.Value, (if visible then 1 else 0))

    /// Name typed in the name field (save mode).
    let fileBrowserSetFileName (browser: Raven.Types.Widget) (name: string) : unit =
        if not ((browser.IsCurrent)) then
            ()
        else
            R.Rfile_browser_set_file_name(browser.Value, name)

    /// Added to a name typed without extension, in save mode.
    let fileBrowserSetDefaultExtension (browser: Raven.Types.Widget) (extension: string) : unit =
        if not ((browser.IsCurrent)) then
            ()
        else
            R.Rfile_browser_set_default_extension(browser.Value, extension)

    /// Paths of the selected entries. The strings are valid until the selection or the folder changes.
    let fileBrowserGetSelectionCount (browser: Raven.Types.Widget) : int =
        if not ((browser.IsCurrent)) then
            0
        else
            let raw_value = R.Rfile_browser_get_selection_count(browser.Value)
            raw_value

    let fileBrowserGetSelection (browser: Raven.Types.Widget) (index: int) : string option =
        if not ((browser.IsCurrent)) then
            None
        else
            let raw_value = R.Rfile_browser_get_selection(browser.Value, index)
            Runtime.textOption raw_value

    /// Selects an entry of the folder by its name.
    let fileBrowserSelect (browser: Raven.Types.Widget) (name: string) : unit =
        if not ((browser.IsCurrent)) then
            ()
        else
            R.Rfile_browser_select(browser.Value, name)

    /// Returns: R_TRUE when the system took the notification.
    let notificationShow (title: string) (body: string) (urgency: Raven.Types.NotificationUrgency) : bool =
        let raw_value = R.Rnotification_show(title, body, enum<R.NotificationUrgency> (int urgency))
        (raw_value <> 0)

    /// R_FALSE when the system shows no notifications here (Rnotification_show then always uses
    /// the fallback): the null platform, no notification server on Linux, an executable outside of a
    /// bundle on macOS.
    let notificationIsSupported () : bool =
        let raw_value = R.Rnotification_is_supported()
        (raw_value <> 0)

    /// Takes away the notification of that tag, shown by the system or by the fallback toast. The callback is not called.
    let notificationClose (tag: string) : unit =
        R.Rnotification_close(tag)

    /// R_TRUE (the default): a click on a notification (not on one of
    /// its buttons) brings its window back before the callback is called:
    /// shown again if it was hidden or minimized, in front, with the keyboard.
    /// R_FALSE: the application does what it wants in the callback.
    let notificationSetBringToFront (enabled: bool) : unit =
        R.Rnotification_set_bring_to_front((if enabled then 1 else 0))

    /// A Toast that shows the notifications the system could not show,
    /// with their title, icon and buttons; a click on one, or on a button, is
    /// reported to Rnotification_set_callback as for the system's. Put it in
    /// an Overlay (Queue="Stack" shows several at once). It takes the place
    /// of the fallback callback (Rnotification_set_fallback). R_INVALID_ID: none.
    let notificationSetFallbackToast (toast: Raven.Types.Widget option) : unit =
        if not (((match toast with None -> true | Some value -> value.IsCurrent))) then
            ()
        else
            R.Rnotification_set_fallback_toast((match toast with Some value -> value.Value | None -> R.R_INVALID_ID))

    /// Whether the notifications of the system have that feature here (R_FALSE where there are none).
    let notificationSupports (feature: Raven.Types.NotificationFeature) : bool =
        let raw_value = R.Rnotification_supports(enum<R.NotificationFeature> (int feature))
        (raw_value <> 0)


module Device =
    /// What the user answered, without asking. Cheap: the platform
    /// remembers it. On iOS the status of notifications is known shortly after
    /// the start (R_PERMISSION_NOT_ASKED until then).
    let permissionGetStatus (permission: Raven.Types.Permission) : Raven.Types.PermissionStatus =
        let raw_value = R.Rpermission_get_status(enum<R.Permission> (int permission))
        enum<Raven.Types.PermissionStatus> (int raw_value)

    /// Opens the page of the application in the Settings of the system,
    /// where the user changes what was refused for good (R_PERMISSION_BLOCKED).
    /// Returns: R_FALSE when the platform has no such page.
    let permissionOpenSettings () : bool =
        let raw_value = R.Rpermission_open_settings()
        (raw_value <> 0)

    /// Returns: The name of a permission or a status ("camera", "granted"...), for logs.
    let permissionToString (permission: Raven.Types.Permission) : string =
        let raw_value = R.Rpermission_to_string(enum<R.Permission> (int permission))
        Runtime.text raw_value

    let permissionStatusToString (status: Raven.Types.PermissionStatus) : string =
        let raw_value = R.Rpermission_status_to_string(enum<R.PermissionStatus> (int status))
        Runtime.text raw_value

    /// Returns: R_TRUE when Rcamera_take_photo can show a camera (none on desktops, nor in the iOS Simulator).
    let cameraIsAvailable () : bool =
        let raw_value = R.Rcamera_is_available()
        (raw_value <> 0)

    /// Returns: R_TRUE when the device can play haptics (a phone; never a desktop).
    let hapticIsSupported () : bool =
        let raw_value = R.Rhaptic_is_supported()
        (raw_value <> 0)

    /// A short vibration, as the controls of the system play when
    /// touched. Nothing happens where there are none, or when the user turned
    /// them off. Returns: R_TRUE when it was handed to the system.
    let hapticPlay (haptic: Raven.Types.Haptic) : bool =
        let raw_value = R.Rhaptic_play(enum<R.Haptic> (int haptic))
        (raw_value <> 0)


module Viewport =
    /// Shows a texture. R_INVALID_ID shows nothing.
    let setTexture (viewport: Raven.Types.Widget) (texture: Raven.Types.Texture option) : unit =
        if not ((viewport.IsCurrent) && ((match texture with None -> true | Some value -> value.IsCurrent))) then
            ()
        else
            R.Rviewport_set_texture(viewport.Value, (match texture with Some value -> value.Value | None -> R.R_INVALID_ID))

    /// How the texture is fitted in the widget. Default: R_STRETCH_FILL.
    let setStretch (viewport: Raven.Types.Widget) (stretch: Raven.Types.Stretch) : unit =
        if not ((viewport.IsCurrent)) then
            ()
        else
            R.Rviewport_set_stretch(viewport.Value, enum<R.Stretch> (int stretch))

    /// R_TRUE flips the texture vertically (OpenGL framebuffers are bottom-up).
    let setFlipY (viewport: Raven.Types.Widget) (flip: bool) : unit =
        if not ((viewport.IsCurrent)) then
            ()
        else
            R.Rviewport_set_flip_y(viewport.Value, (if flip then 1 else 0))

    /// Creates (or destroys) the native child window of the viewport.
    /// The viewport must already be in a window.
    /// Returns: R_TRUE on success.
    let setNative (viewport: Raven.Types.Widget) (enabled: bool) : bool =
        if not ((viewport.IsCurrent)) then
            false
        else
            let raw_value = R.Rviewport_set_native(viewport.Value, (if enabled then 1 else 0))
            (raw_value <> 0)

    /// Size of the viewport in pixels after the last layout.
    let getPixelSize (viewport: Raven.Types.Widget) : int * int =
        if not ((viewport.IsCurrent)) then
            (0, 0)
        else
            let mutable out_width = 0
            let mutable out_height = 0
            R.Rviewport_get_pixel_size(viewport.Value, NativePtr.toNativeInt &&out_width, NativePtr.toNativeInt &&out_height)
            out_width, out_height

    /// R_TRUE redraws the window every frame while the viewport is
    /// visible (game view). R_FALSE redraws only on Rwidget_invalidate (default).
    let setRealtime (viewport: Raven.Types.Widget) (realtime: bool) : unit =
        if not ((viewport.IsCurrent)) then
            ()
        else
            R.Rviewport_set_realtime(viewport.Value, (if realtime then 1 else 0))


module Shader =
    /// A shader from SPIR-V code (a fragment shader written with
    /// raven_effect.glsl, as in a .spv file): `size` bytes, copied. R_INVALID_ID
    /// when the code is not SPIR-V; a backend that refuses it reports an error
    /// and the effect is drawn as a rectangle.
    let create (spirv: byte[]) (flags: Raven.Types.ShaderFlags) : Result<Raven.Types.Shader, RavenError> =
        let data_bytes = spirv
        Runtime.withPinned data_bytes (fun data_ptr data_len ->
            let raw_value = R.Rshader_create(data_ptr, data_len, uint32 (int flags))
            if raw_value = R.R_INVALID_ID then
                Error (Raven.Error.lastOr "Rshader_create")
            else Ok (Raven.Types.Shader.FromRaw raw_value)
        )

    /// The same, from a .spv file (UTF-8 path, relative to the current folder).
    let createFromFile (path: string) (flags: Raven.Types.ShaderFlags) : Result<Raven.Types.Shader, RavenError> =
        let raw_value = R.Rshader_create_from_file(path, uint32 (int flags))
        if raw_value = R.R_INVALID_ID then
            Error (Raven.Error.lastOr "Rshader_create_from_file")
        else Ok (Raven.Types.Shader.FromRaw raw_value)

    let destroy (shader: Raven.Types.Shader) : unit =
        if not ((shader.IsCurrent)) then
            ()
        else
            Runtime.destroyHandle Runtime.HandleKind.Shader shader.Packed shader.Value |> ignore

    let isValid (shader: Raven.Types.Shader) : bool =
        if not ((shader.IsCurrent)) then
            false
        else
            let raw_value = R.Rshader_is_valid(shader.Value)
            (raw_value <> 0)

    let getFlags (shader: Raven.Types.Shader) : Raven.Types.ShaderFlags =
        if not ((shader.IsCurrent)) then
            enum<Raven.Types.ShaderFlags> 0
        else
            let raw_value = R.Rshader_get_flags(shader.Value)
            enum<Raven.Types.ShaderFlags> (int raw_value)

    /// A built-in effect, created the first time it is asked for.
    let effectGet (effect_: Raven.Types.Effect) : Raven.Types.Shader voption =
        let raw_value = R.Reffect_get(enum<R.Effect> (int effect_))
        if raw_value = R.R_INVALID_ID then ValueNone
        else ValueSome (Raven.Types.Shader.FromRaw raw_value)

    /// A built-in effect by its name ("aurora", "shimmer", "neon", "ripple", "plasma", "grain", "spotlight", "mesh"), or R_INVALID_ID.
    let effectFind (name: string) : Raven.Types.Shader voption =
        let raw_value = R.Reffect_find(name)
        if raw_value = R.R_INVALID_ID then ValueNone
        else ValueSome (Raven.Types.Shader.FromRaw raw_value)

    let effectGetName (effect_: Raven.Types.Effect) : string =
        let raw_value = R.Reffect_get_name(enum<R.Effect> (int effect_))
        Runtime.text raw_value

    let borderGetEffect (border: Raven.Types.Widget) : Raven.Types.Shader voption =
        if not ((border.IsCurrent)) then
            ValueNone
        else
            let raw_value = R.Rborder_get_effect(border.Value)
            if raw_value = R.R_INVALID_ID then ValueNone
            else ValueSome (Raven.Types.Shader.FromRaw raw_value)


module Xml =
    let documentCreateWindow = XmlImpl.documentCreateWindow
    let documentDestroy = XmlImpl.documentDestroy
    let nodeGetWidget = XmlImpl.nodeGetWidget
    let widgetFromXml = XmlImpl.widgetFromXml
    let windowFromXml = XmlImpl.windowFromXml
    let windowFromXmlFile = XmlImpl.windowFromXmlFile

    /// Creates a widget tree from a document whose root element is a
    /// widget. The caller owns the returned widget until it is added to a parent.
    let widgetCreateFromXml (xml: string) : Result<Raven.Types.Widget, RavenError> =
        let data_bytes = System.Text.Encoding.UTF8.GetBytes(xml)
        Runtime.withPinned data_bytes (fun data_ptr data_len ->
            let raw_value = R.Rwidget_create_from_xml(data_ptr, data_len)
            if raw_value = R.R_INVALID_ID then
                Error (Raven.Error.lastOr "Rwidget_create_from_xml")
            else Ok (Raven.Types.Widget.FromRaw raw_value)
        )

    let widgetCreateFromXmlFile (path: string) : Result<Raven.Types.Widget, RavenError> =
        let raw_value = R.Rwidget_create_from_xml_file(path)
        if raw_value = R.R_INVALID_ID then
            Error (Raven.Error.lastOr "Rwidget_create_from_xml_file")
        else Ok (Raven.Types.Widget.FromRaw raw_value)

    /// A folder looked into after the one of the document (see above),
    /// and the first one for the documents given from memory. NULL or "": none.
    let setBasePath (path: string option) : unit =
        R.Rxml_set_base_path(Option.toObj path)

    /// Turns auto-loading on or off (see above). It is on by default;
    /// the environment variable RAVEN_AUTO_LOAD=0 turns it off without
    /// rebuilding. Turned off, the register functions are the only way in;
    /// the places where paths are looked for stay the same.
    let setAutoLoad (enabled: bool) : unit =
        R.Rxml_set_auto_load((if enabled then 1 else 0))

    let getAutoLoad () : bool =
        let raw_value = R.Rxml_get_auto_load()
        (raw_value <> 0)

    /// Turns live reload on or off. It is on by default, except in
    /// the browser (Emscripten), where watching files would keep the page
    /// drawing; the environment variable RAVEN_LIVE_RELOAD=0 or 1 changes the
    /// default without rebuilding. When off, files are never looked at again.
    let setLiveReload (enabled: bool) : unit =
        R.Rxml_set_live_reload((if enabled then 1 else 0))

    let getLiveReload () : bool =
        let raw_value = R.Rxml_get_live_reload()
        (raw_value <> 0)

    /// Looks at the files now, without waiting for the next look
    /// (there are five per second), even when live reload is off.
    /// Returns: The number of files found changed.
    let checkFiles () : int =
        let raw_value = R.Rxml_check_files()
        raw_value

    /// Reads the &lt;Widget Name="..."&gt; declarations of a document (its
    /// root, or the children of a &lt;Widgets&gt; root) so that the tags they
    /// declare can be used in the documents loaded afterwards.
    /// Returns: The number of tags declared.
    let registerWidgets (xml: string) : int =
        let data_bytes = System.Text.Encoding.UTF8.GetBytes(xml)
        Runtime.withPinned data_bytes (fun data_ptr data_len ->
            let raw_value = R.Rxml_register_widgets(data_ptr, data_len)
            raw_value
        )

    let registerWidgetsFromFile (path: string) : int =
        let raw_value = R.Rxml_register_widgets_from_file(path)
        raw_value

    let unregisterWidget (name: string) : unit =
        R.Rxml_unregister_widget(name)

    let isWidgetRegistered (name: string) : bool =
        let raw_value = R.Rxml_is_widget_registered(name)
        (raw_value <> 0)

    /// The declared tags, for tools that list them.
    let getRegisteredWidgetCount () : int =
        let raw_value = R.Rxml_get_registered_widget_count()
        raw_value

    let getRegisteredWidgetName (index: int) : string option =
        let raw_value = R.Rxml_get_registered_widget_name(index)
        Runtime.textOption raw_value

    let unregisterTag (tag: string) : unit =
        R.Rxml_unregister_tag(tag)

    let isTagRegistered (tag: string) : bool =
        let raw_value = R.Rxml_is_tag_registered(tag)
        (raw_value <> 0)

    /// The path of a file named in a document: as the attributes
    /// Source of Raven read it, looked for where files are looked for (see
    /// Rxml_set_base_path): the folder of the document being loaded (while it
    /// loads) and its subfolders, the base path, the current folder, PATH.
    /// When no place holds it, the path it would have next to the document
    /// (else in the base path). For the attributes of the tags made by code
    /// that name files.
    /// Returns: The path; valid until the next call.
    let resolvePath (path: string) : string =
        let raw_value = R.Rxml_resolve_path(path)
        Runtime.text raw_value

    /// Sets a property from text, with the names and value syntax of the
    /// XML attributes. Handy for scripting and data-driven tools.
    /// Returns: R_TRUE when the attribute exists for this widget and the value is valid.
    let widgetSetAttribute (widget: Raven.Types.Widget) (name: string) (value: string) : bool =
        if not ((widget.IsCurrent)) then
            false
        else
            let raw_value = R.Rwidget_set_attribute(widget.Value, name, value)
            (raw_value <> 0)

    /// A new document with one element.
    let documentCreate (root_tag: string) : Result<Raven.Types.Document, RavenError> =
        let raw_value = R.Rxml_document_create(root_tag)
        if raw_value = R.R_INVALID_ID then
            Error (Raven.Error.lastOr "Rxml_document_create")
        else Ok (Raven.Types.Document.FromRaw raw_value)

    /// Reads a file. The paths written in it are relative to its folder.
    let documentLoad (path: string) : Result<Raven.Types.Document, RavenError> =
        let raw_value = R.Rxml_document_load(path)
        if raw_value = R.R_INVALID_ID then
            Error (Raven.Error.lastOr "Rxml_document_load")
        else Ok (Raven.Types.Document.FromRaw raw_value)

    let documentIsValid (document: Raven.Types.Document) : bool =
        if not ((document.IsCurrent)) then
            false
        else
            let raw_value = R.Rxml_document_is_valid(document.Value)
            (raw_value <> 0)

    let documentGetRoot (document: Raven.Types.Document) : Raven.Types.XmlNode voption =
        if not ((document.IsCurrent)) then
            ValueNone
        else
            let raw_value = R.Rxml_document_get_root(document.Value)
            if raw_value = R.R_INVALID_ID then ValueNone
            else ValueSome (Raven.Types.XmlNode.FromRaw raw_value)

    /// Writes the document as text, one element per line, indented
    /// with tabs. Rxml_node_get_line then says where each node was written.
    /// Returns: The text, valid until the next call for this document or its destruction.
    let documentToString (document: Raven.Types.Document) : string option =
        if not ((document.IsCurrent)) then
            None
        else
            let raw_value = R.Rxml_document_to_string(document.Value)
            Runtime.textOption raw_value

    let documentSave (document: Raven.Types.Document) (path: string) : int =
        if not ((document.IsCurrent)) then
            0
        else
            let raw_value = R.Rxml_document_save(document.Value, path)
            raw_value

    /// Builds the widgets the document describes, as
    /// Rwidget_create_from_xml does. When the root is a &lt;Window&gt;, builds what
    /// the window would show (R_INVALID_ID when it is empty).
    let documentCreateWidget (document: Raven.Types.Document) : Result<Raven.Types.Widget, RavenError> =
        if not ((document.IsCurrent)) then
            Error (Raven.Error.invalidHandle "Rxml_document_create_widget")
        else
            let raw_value = R.Rxml_document_create_widget(document.Value)
            if raw_value = R.R_INVALID_ID then
                Error (Raven.Error.lastOr "Rxml_document_create_widget")
            else Ok (Raven.Types.Widget.FromRaw raw_value)

    let nodeIsValid (node: Raven.Types.XmlNode) : bool =
        if not ((node.IsCurrent)) then
            false
        else
            let raw_value = R.Rxml_node_is_valid(node.Value)
            (raw_value <> 0)

    let nodeGetDocument (node: Raven.Types.XmlNode) : Raven.Types.Document voption =
        if not ((node.IsCurrent)) then
            ValueNone
        else
            let raw_value = R.Rxml_node_get_document(node.Value)
            if raw_value = R.R_INVALID_ID then ValueNone
            else ValueSome (Raven.Types.Document.FromRaw raw_value)

    /// Returns: The tag of an element, "" for a comment.
    let nodeGetTag (node: Raven.Types.XmlNode) : string =
        if not ((node.IsCurrent)) then
            ""
        else
            let raw_value = R.Rxml_node_get_tag(node.Value)
            Runtime.text raw_value

    let nodeSetTag (node: Raven.Types.XmlNode) (tag: string) : unit =
        if not ((node.IsCurrent)) then
            ()
        else
            R.Rxml_node_set_tag(node.Value, tag)

    let nodeIsComment (node: Raven.Types.XmlNode) : bool =
        if not ((node.IsCurrent)) then
            false
        else
            let raw_value = R.Rxml_node_is_comment(node.Value)
            (raw_value <> 0)

    /// The text inside an element (&lt;Label&gt;this&lt;/Label&gt;), or the text of a comment.
    let nodeGetText (node: Raven.Types.XmlNode) : string =
        if not ((node.IsCurrent)) then
            ""
        else
            let raw_value = R.Rxml_node_get_text(node.Value)
            Runtime.text raw_value

    let nodeSetText (node: Raven.Types.XmlNode) (text: string) : unit =
        if not ((node.IsCurrent)) then
            ()
        else
            R.Rxml_node_set_text(node.Value, text)

    let nodeGetParent (node: Raven.Types.XmlNode) : Raven.Types.XmlNode voption =
        if not ((node.IsCurrent)) then
            ValueNone
        else
            let raw_value = R.Rxml_node_get_parent(node.Value)
            if raw_value = R.R_INVALID_ID then ValueNone
            else ValueSome (Raven.Types.XmlNode.FromRaw raw_value)

    let nodeGetChildCount (node: Raven.Types.XmlNode) : int =
        if not ((node.IsCurrent)) then
            0
        else
            let raw_value = R.Rxml_node_get_child_count(node.Value)
            raw_value

    let nodeGetChild (node: Raven.Types.XmlNode) (index: int) : Raven.Types.XmlNode voption =
        if not ((node.IsCurrent)) then
            ValueNone
        else
            let raw_value = R.Rxml_node_get_child(node.Value, index)
            if raw_value = R.R_INVALID_ID then ValueNone
            else ValueSome (Raven.Types.XmlNode.FromRaw raw_value)

    /// Returns: The place of a node among the children of its parent; 0 for the root.
    let nodeGetIndex (node: Raven.Types.XmlNode) : int =
        if not ((node.IsCurrent)) then
            0
        else
            let raw_value = R.Rxml_node_get_index(node.Value)
            raw_value

    /// index Where among the children; -1 for the end.
    /// Returns: The new node; R_INVALID_ID (R_ERROR_XML) when it would be nested
    ///         deeper than a document can be: 256 levels under the root, as
    ///         when a text is read. The same holds for the functions below.
    let nodeAddChild (parent: Raven.Types.XmlNode) (tag: string) (index: int) : Result<Raven.Types.XmlNode, RavenError> =
        if not ((parent.IsCurrent)) then
            Error (Raven.Error.invalidHandle "Rxml_node_add_child")
        else
            let raw_value = R.Rxml_node_add_child(parent.Value, tag, index)
            if raw_value = R.R_INVALID_ID then
                Error (Raven.Error.lastOr "Rxml_node_add_child")
            else Ok (Raven.Types.XmlNode.FromRaw raw_value)

    let nodeAddComment (parent: Raven.Types.XmlNode) (text: string) (index: int) : Result<Raven.Types.XmlNode, RavenError> =
        if not ((parent.IsCurrent)) then
            Error (Raven.Error.invalidHandle "Rxml_node_add_comment")
        else
            let raw_value = R.Rxml_node_add_comment(parent.Value, text, index)
            if raw_value = R.R_INVALID_ID then
                Error (Raven.Error.lastOr "Rxml_node_add_comment")
            else Ok (Raven.Types.XmlNode.FromRaw raw_value)

    /// Reads a piece of XML (one element and what it contains) and
    /// adds it: what a palette, a paste or a template inserts.
    let nodeAddXml (parent: Raven.Types.XmlNode) (xml: string) (index: int) : Result<Raven.Types.XmlNode, RavenError> =
        if not ((parent.IsCurrent)) then
            Error (Raven.Error.invalidHandle "Rxml_node_add_xml")
        else
            let data_bytes = System.Text.Encoding.UTF8.GetBytes(xml)
            Runtime.withPinned data_bytes (fun data_ptr data_len ->
                let raw_value = R.Rxml_node_add_xml(parent.Value, data_ptr, data_len, index)
                if raw_value = R.R_INVALID_ID then
                    Error (Raven.Error.lastOr "Rxml_node_add_xml")
                else Ok (Raven.Types.XmlNode.FromRaw raw_value)
            )

    /// Removes a node and what it contains. The root stays.
    let nodeRemove (node: Raven.Types.XmlNode) : unit =
        if not ((node.IsCurrent)) then
            ()
        else
            R.Rxml_node_remove(node.Value)

    /// Moves a node, with what it contains, under another parent of
    /// the same document or elsewhere under its own.
    /// index Where among the children of the new parent, counted once the node has left its place; -1 for the end.
    /// Returns: R_FALSE when it cannot be done (the root, a parent that is inside the node, or a place too deep).
    let nodeMove (node: Raven.Types.XmlNode) (new_parent: Raven.Types.XmlNode) (index: int) : bool =
        if not ((node.IsCurrent) && (new_parent.IsCurrent)) then
            false
        else
            let raw_value = R.Rxml_node_move(node.Value, new_parent.Value, index)
            (raw_value <> 0)

    /// Copies a node and what it contains, right after it. Returns the copy.
    let nodeDuplicate (node: Raven.Types.XmlNode) : Result<Raven.Types.XmlNode, RavenError> =
        if not ((node.IsCurrent)) then
            Error (Raven.Error.invalidHandle "Rxml_node_duplicate")
        else
            let raw_value = R.Rxml_node_duplicate(node.Value)
            if raw_value = R.R_INVALID_ID then
                Error (Raven.Error.lastOr "Rxml_node_duplicate")
            else Ok (Raven.Types.XmlNode.FromRaw raw_value)

    /// The node as text. Valid until the next call for this document.
    let nodeToString (node: Raven.Types.XmlNode) : string =
        if not ((node.IsCurrent)) then
            ""
        else
            let raw_value = R.Rxml_node_to_string(node.Value)
            Runtime.text raw_value

    let nodeGetAttributeCount (node: Raven.Types.XmlNode) : int =
        if not ((node.IsCurrent)) then
            0
        else
            let raw_value = R.Rxml_node_get_attribute_count(node.Value)
            raw_value

    let nodeGetAttributeName (node: Raven.Types.XmlNode) (index: int) : string option =
        if not ((node.IsCurrent)) then
            None
        else
            let raw_value = R.Rxml_node_get_attribute_name(node.Value, index)
            Runtime.textOption raw_value

    let nodeGetAttributeValue (node: Raven.Types.XmlNode) (index: int) : string option =
        if not ((node.IsCurrent)) then
            None
        else
            let raw_value = R.Rxml_node_get_attribute_value(node.Value, index)
            Runtime.textOption raw_value

    /// Returns: The value of an attribute (names are compared without case), or NULL when the node does not have it.
    let nodeGetAttribute (node: Raven.Types.XmlNode) (name: string) : string option =
        if not ((node.IsCurrent)) then
            None
        else
            let raw_value = R.Rxml_node_get_attribute(node.Value, name)
            Runtime.textOption raw_value

    /// Sets an attribute, added after the others when it is new. A NULL value removes it.
    let nodeSetAttribute (node: Raven.Types.XmlNode) (name: string) (value: string option) : unit =
        if not ((node.IsCurrent)) then
            ()
        else
            R.Rxml_node_set_attribute(node.Value, name, Option.toObj value)

    /// Returns: The line of the node, starting at 1, in the text the document
    /// was read from or last written to; 0 for a node added since.
    let nodeGetLine (node: Raven.Types.XmlNode) : int =
        if not ((node.IsCurrent)) then
            0
        else
            let raw_value = R.Rxml_node_get_line(node.Value)
            raw_value

    /// Returns: The node a widget was built from, or R_INVALID_ID: not built
    /// from a document, or the document is gone. The widgets inside a tag
    /// declared with &lt;Widget&gt; all come from the node where the tag is used.
    let widgetGetXmlNode (widget: Raven.Types.Widget) : Raven.Types.XmlNode voption =
        if not ((widget.IsCurrent)) then
            ValueNone
        else
            let raw_value = R.Rwidget_get_xml_node(widget.Value)
            if raw_value = R.R_INVALID_ID then ValueNone
            else ValueSome (Raven.Types.XmlNode.FromRaw raw_value)

    /// The tags of the library, &lt;Window&gt; included. Those declared with &lt;Widget&gt; are listed by Rxml_get_registered_widget_name.
    let getTagCount () : int =
        let raw_value = R.Rxml_get_tag_count()
        raw_value

    let getTagName (index: int) : string option =
        let raw_value = R.Rxml_get_tag_name(index)
        Runtime.textOption raw_value

    /// Returns: One line about a tag, "" when there is nothing to say.
    let getTagDescription (tag: string) : string =
        let raw_value = R.Rxml_get_tag_description(tag)
        Runtime.text raw_value

    /// Returns: 0: no child widget; 1: a single one; 2: any number. Declared and unknown tags give 2.
    let getTagChildren (tag: string) : int =
        let raw_value = R.Rxml_get_tag_children(tag)
        raw_value

    /// The attributes of a tag: its own first, then those every widget
    /// has, then those of its place in its parent. For a tag declared with
    /// &lt;Widget&gt;, its own are its parameters.
    let getAttributeCount (tag: string) : int =
        let raw_value = R.Rxml_get_attribute_count(tag)
        raw_value


module Script =
    /// Loads a script given as text (not an XML document): its
    /// functions become actions, its globals are initialized.
    /// name Names it in the diagnostics (a file name); may be NULL.
    /// Returns: R_FALSE when it has an error (nothing of it is installed).
    let load (source: string) (name: string option) : bool =
        let data_bytes = System.Text.Encoding.UTF8.GetBytes(source)
        Runtime.withPinned data_bytes (fun data_ptr data_len ->
            let raw_value = R.Rscript_load(data_ptr, data_len, Option.toObj name)
            (raw_value <> 0)
        )

    /// The same from a file (.rvs).
    let loadFile (path: string) : bool =
        let raw_value = R.Rscript_load_file(path)
        (raw_value <> 0)

    /// Checks a script, or the scripts of an XML document and the
    /// functions its widgets name, without running anything nor building a
    /// widget. The diagnostics are reported as usual.
    /// source A script, or an XML document (text that starts with '&lt;').
    /// Returns: The number of errors.
    let check (source: string) (name: string option) : int =
        let data_bytes = System.Text.Encoding.UTF8.GetBytes(source)
        Runtime.withPinned data_bytes (fun data_ptr data_len ->
            let raw_value = R.Rscript_check(data_ptr, data_len, Option.toObj name)
            raw_value
        )

    /// Returns: The number of errors in the file (a .rvs or an .xml), -1 when it cannot be read.
    let checkFile (path: string) : int =
        let raw_value = R.Rscript_check_file(path)
        raw_value

    /// Formats a script: one statement per line, blocks indented,
    /// spaces around operators; comments are kept.
    /// indent One level of indentation; NULL for four spaces.
    /// Returns: The text, valid until the next call; NULL when the script has a
    /// syntax error (it is not changed).
    let format (source: string) (indent: string option) : string option =
        let data_bytes = System.Text.Encoding.UTF8.GetBytes(source)
        Runtime.withPinned data_bytes (fun data_ptr data_len ->
            let raw_value = R.Rscript_format(data_ptr, data_len, Option.toObj indent)
            Runtime.textOption raw_value
        )

    /// Removes every script function (their actions are unbound) and every global. Not while a script runs.
    let reset () : unit =
        R.Rscript_reset()

    /// Returns: R_TRUE when a script function has that name.
    let hasFunction (name: string) : bool =
        let raw_value = R.Rscript_has_function(name)
        (raw_value <> 0)

    /// R_FALSE: the &lt;Script&gt; elements of the documents are read but not
    /// compiled nor run (a design tool that shows interfaces without running
    /// them). On by default.
    let setEnabled (enabled: bool) : unit =
        R.Rscript_set_enabled((if enabled then 1 else 0))

    let isEnabled () : bool =
        let raw_value = R.Rscript_is_enabled()
        (raw_value <> 0)


module Locale =
    /// Loads a CSV table of translations from a file. Returns the number of keys read, -1 on an error.
    let loadCsv (path: string) : int =
        let raw_value = R.Rlocale_load_csv(path)
        raw_value

    /// Same, from text in memory (UTF-8).
    let loadCsvFromMemory (csv: string) : int =
        let data_bytes = System.Text.Encoding.UTF8.GetBytes(csv)
        Runtime.withPinned data_bytes (fun data_ptr data_len ->
            let raw_value = R.Rlocale_load_csv_from_memory(data_ptr, data_len)
            raw_value
        )

    /// Forgets every table.
    let clear () : unit =
        R.Rlocale_clear()

    /// Adds or replaces one text of one language.
    let setText (language: string) (key: string) (text: string) : unit =
        R.Rlocale_set_text(language, key, text)

    /// Number of languages in the tables, and their codes, in the order of the columns.
    let getLanguageCount () : int =
        let raw_value = R.Rlocale_get_language_count()
        raw_value

    let getLanguageAt (index: int) : string option =
        let raw_value = R.Rlocale_get_language_at(index)
        Runtime.textOption raw_value

    /// Chooses the language: an exact code ("pt-BR"), or its first part
    /// ("pt") when the tables have no such column. Every widget that shows a key
    /// is updated, and the layout of the windows follows its direction (an
    /// Arabic, Hebrew, Persian or Urdu language is laid out from right to left,
    /// see Rset_layout_direction). Returns R_FALSE when no column matches (the
    /// language is set all the same: the texts fall back).
    let setLanguage (code: string) : bool =
        let raw_value = R.Rlocale_set_language(code)
        (raw_value <> 0)

    let getLanguage () : string =
        let raw_value = R.Rlocale_get_language()
        Runtime.text raw_value

    /// The language of the user, from the system ("fr-FR", "en-US"...).
    let getSystemLanguage () : string =
        let raw_value = R.Rlocale_get_system_language()
        Runtime.text raw_value

    /// The language whose texts are shown when the current one has none (default: the first column).
    let setFallbackLanguage (code: string) : unit =
        R.Rlocale_set_fallback_language(code)

    /// R_TRUE when the language is written from right to left.
    let isRtl () : bool =
        let raw_value = R.Rlocale_is_rtl()
        (raw_value <> 0)

    /// The text of a key in the current language (see the fallbacks above). Never NULL.
    let tr (key: string) : string =
        let raw_value = R.Rtr(key)
        Runtime.text raw_value

    /// R_TRUE when the key has a text in the current language or the fallback one.
    let trExists (key: string) : bool =
        let raw_value = R.Rtr_exists(key)
        (raw_value <> 0)

    /// The plural form of a key for a count: the key followed by the CLDR
    /// category of the count in the current language (".zero", ".one", ".two",
    /// ".few", ".many", ".other"), else ".other", else the key itself. {n} is
    /// replaced by the count, written in the conventions of the language.
    let trPlural (key: string) (count: int) : string =
        let raw_value = R.Rtr_plural(key, count)
        Runtime.text raw_value

    /// Makes a widget show a key: an attribute ("Text", "Tooltip",
    /// "Title", "Placeholder"... any attribute that takes a text) is set to the
    /// translation now and every time the language changes. NULL or "" stops it.
    /// Same as Rwidget_set_attribute(widget, attribute, "@key").
    let widgetSetTextKey (widget: Raven.Types.Widget) (attribute: string) (key: string option) : unit =
        if not ((widget.IsCurrent)) then
            ()
        else
            R.Rwidget_set_text_key(widget.Value, attribute, Option.toObj key)

    /// A number written in the conventions of the language: decimal separator and digit grouping ("1 234,5" in French).
    let formatNumber (value: float) (decimals: int) : string =
        let raw_value = R.Rlocale_format_number(value, decimals)
        Runtime.text raw_value

    /// Forces the clock of every time shown (a setting of the
    /// application): R_CLOCK_12_HOUR, R_CLOCK_24_HOUR, or R_CLOCK_AUTO (default)
    /// to follow the locale. A TimePicker can still choose its own (Clock="24").
    let setClock (clock: Raven.Types.Clock) : unit =
        R.Rlocale_set_clock(enum<R.Clock> (int clock))

    let getClock () : Raven.Types.Clock =
        let raw_value = R.Rlocale_get_clock()
        enum<Raven.Types.Clock> (int raw_value)

    /// R_TRUE when times are shown on 12 hours with AM and PM. With
    /// Rlocale_set_clock, what it forces; else, when the application chose a
    /// language (Rlocale_set_language), the usage of that language (from CLDR:
    /// en-US, en-CA, en-AU, en-IN, hi, ar, ko, zh-TW, fil... use 12 hours, most
    /// others 24); else the setting of the user on the system (Windows, macOS,
    /// the LC_TIME of Linux), or the usage of the language of the system.
    let uses12HourClock () : bool =
        let raw_value = R.Rlocale_uses_12_hour_clock()
        (raw_value <> 0)

    /// "AM" (pm = R_FALSE) or "PM" in the language: the keys Raven.AM / Raven.PM when the tables have them. Never NULL.
    let getDayPeriod (pm: bool) : string =
        let raw_value = R.Rlocale_get_day_period((if pm then 1 else 0))
        Runtime.text raw_value

    /// A time of the day (hour 0 to 23) as the locale writes it: "3:05 PM", "15:05", "오후 3:05".
    let formatTime (hour: int) (minute: int) (second: int) (show_seconds: bool) : string =
        let raw_value = R.Rlocale_format_time(hour, minute, second, (if show_seconds then 1 else 0))
        Runtime.text raw_value

    /// The zone of the system ("Europe/Paris"): the TZ variable, the
    /// link /etc/localtime, else what the system says; "UTC" when it says
    /// nothing. Valid until the next call.
    let timezoneGetSystem () : string =
        let raw_value = R.Rtimezone_get_system()
        Runtime.text raw_value

    /// The folder of the tz database (the files "Europe/Paris"...), or
    /// the packed tzdata file of Android, to read instead of the system's: for
    /// a database shipped with the application, or tests. It is then the only
    /// one read. NULL: the system's (or the TZDIR variable). Forgets the zones
    /// read so far.
    let timezoneSetDirectory (path: string option) : unit =
        R.Rtimezone_set_directory(Option.toObj path)

    /// R_TRUE when the zone is known. Every function takes a name of
    /// the tz database, "UTC", a POSIX TZ rule ("EST5EDT,M3.2.0,M11.1.0"), or
    /// NULL / "" for the zone of the system.
    let timezoneIsValid (zone: string option) : bool =
        let raw_value = R.Rtimezone_is_valid(Option.toObj zone)
        (raw_value <> 0)

    /// The date and time an instant shows in a zone (month 1 to 12). R_FALSE for an unknown zone.
    let timezoneToLocal (zone: string option) (utc: float) : bool * int * int * int * int * int * int =
        let mutable out_year = 0
        let mutable out_month = 0
        let mutable out_day = 0
        let mutable out_hour = 0
        let mutable out_minute = 0
        let mutable out_second = 0
        let raw_value = R.Rtimezone_to_local(Option.toObj zone, utc, NativePtr.toNativeInt &&out_year, NativePtr.toNativeInt &&out_month, NativePtr.toNativeInt &&out_day, NativePtr.toNativeInt &&out_hour, NativePtr.toNativeInt &&out_minute, NativePtr.toNativeInt &&out_second)
        (raw_value <> 0), out_year, out_month, out_day, out_hour, out_minute, out_second

    /// The instant a date and time of a zone is. When the clocks go
    /// forward, the times they skip do not exist: such a time is moved forward
    /// by the length of the gap (02:30 becomes 03:30). When they go back, the
    /// times of the hour repeated happen twice: the first is taken (still in
    /// summer time). Rtimezone_count_local tells these cases apart.
    let timezoneFromLocal (zone: string option) (year: int) (month: int) (day: int) (hour: int) (minute: int) (second: int) : float =
        let raw_value = R.Rtimezone_from_local(Option.toObj zone, year, month, day, hour, minute, second)
        raw_value

    /// How many instants show this date and time in the zone: 1, 0 (skipped when the clocks went forward) or 2 (repeated when they went back).
    let timezoneCountLocal (zone: string option) (year: int) (month: int) (day: int) (hour: int) (minute: int) (second: int) : int =
        let raw_value = R.Rtimezone_count_local(Option.toObj zone, year, month, day, hour, minute, second)
        raw_value

    /// Seconds the zone is ahead of UTC at an instant (3600 in Paris in winter, -14400 in New York in summer).
    let timezoneGetOffset (zone: string option) (utc: float) : int =
        let raw_value = R.Rtimezone_get_offset(Option.toObj zone, utc)
        raw_value

    /// R_TRUE when the zone is on summer (daylight saving) time at the instant.
    let timezoneIsDaylightSaving (zone: string option) (utc: float) : bool =
        let raw_value = R.Rtimezone_is_daylight_saving(Option.toObj zone, utc)
        (raw_value <> 0)

    /// The abbreviation of the zone at an instant ("CET", "EDT"; "+03" where the database has no name).
    let timezoneGetAbbreviation (zone: string option) (utc: float) : string =
        let raw_value = R.Rtimezone_get_abbreviation(Option.toObj zone, utc)
        Runtime.text raw_value

    /// The zone at an instant, to show: "CET, UTC+1", "EDT, UTC-4", "IST, UTC+5:30", "UTC+3" when it has no name.
    let timezoneGetLabel (zone: string option) (utc: float) : string =
        let raw_value = R.Rtimezone_get_label(Option.toObj zone, utc)
        Runtime.text raw_value


module Accessibility =
    /// Size of every text, 1 = as designed (0.5 to 4). Controls grow with their text.
    let setTextScale (scale: float32) : unit =
        R.Raccessibility_set_text_scale(scale)

    let getTextScale () : float32 =
        let raw_value = R.Raccessibility_get_text_scale()
        raw_value

    /// Themes of high contrast: black and white, yellow focus, thick
    /// borders (the dark one, or the light one when the theme in use is light).
    /// R_FALSE goes back to the theme used before.
    let setHighContrast (enabled: bool) : unit =
        R.Raccessibility_set_high_contrast((if enabled then 1 else 0))

    let getHighContrast () : bool =
        let raw_value = R.Raccessibility_get_high_contrast()
        (raw_value <> 0)

    /// R_TRUE: the focus ring is always shown (not only after the keyboard was used), and thicker.
    let setFocusAlwaysVisible (enabled: bool) : unit =
        R.Raccessibility_set_focus_always_visible((if enabled then 1 else 0))

    let getFocusAlwaysVisible () : bool =
        let raw_value = R.Raccessibility_get_focus_always_visible()
        (raw_value <> 0)

    /// Reduced motion, for the whole application: R_TRUE and nothing
    /// moves by itself. Changes are immediate (no spring, no slide, no bounce,
    /// no transition), and the effects (raven_shader.h) stand still; they still
    /// follow the pointer. Same as Rset_animations_enabled(R_FALSE).
    let setReduceMotion (enabled: bool) : unit =
        R.Raccessibility_set_reduce_motion((if enabled then 1 else 0))

    let getReduceMotion () : bool =
        let raw_value = R.Raccessibility_get_reduce_motion()
        (raw_value <> 0)

    /// A filter on the colors of the interface (pictures and viewports keep theirs).
    let setColorFilter (filter: Raven.Types.ColorFilter) : unit =
        R.Raccessibility_set_color_filter(enum<R.ColorFilter> (int filter))

    let getColorFilter () : Raven.Types.ColorFilter =
        let raw_value = R.Raccessibility_get_color_filter()
        enum<Raven.Types.ColorFilter> (int raw_value)

    /// Applies the settings of the system (text size, contrast, motion).
    let followSystem () : unit =
        R.Raccessibility_follow_system()

    /// What the screen reader says of the widget; NULL: what it shows (or the label before it).
    let widgetSetAccessibleName (widget: Raven.Types.Widget) (name: string option) : unit =
        if not ((widget.IsCurrent)) then
            ()
        else
            R.Rwidget_set_accessible_name(widget.Value, Option.toObj name)

    /// The name the screen reader uses (given, or found). Valid until the next call.
    let widgetGetAccessibleName (widget: Raven.Types.Widget) : string =
        if not ((widget.IsCurrent)) then
            ""
        else
            let raw_value = R.Rwidget_get_accessible_name(widget.Value)
            Runtime.text raw_value

    /// A longer explanation, read after the name.
    let widgetSetAccessibleDescription (widget: Raven.Types.Widget) (description: string) : unit =
        if not ((widget.IsCurrent)) then
            ()
        else
            R.Rwidget_set_accessible_description(widget.Value, description)

    let widgetSetAccessibleRole (widget: Raven.Types.Widget) (role: Raven.Types.AccessibleRole) : unit =
        if not ((widget.IsCurrent)) then
            ()
        else
            R.Rwidget_set_accessible_role(widget.Value, enum<R.AccessibleRole> (int role))

    /// The role the screen reader sees (given, or the one of the type).
    let widgetGetAccessibleRole (widget: Raven.Types.Widget) : Raven.Types.AccessibleRole =
        if not ((widget.IsCurrent)) then
            enum<Raven.Types.AccessibleRole> 0
        else
            let raw_value = R.Rwidget_get_accessible_role(widget.Value)
            enum<Raven.Types.AccessibleRole> (int raw_value)

    /// R_TRUE: hidden from screen readers, with what it contains (decoration).
    let widgetSetAccessibleHidden (widget: Raven.Types.Widget) (hidden: bool) : unit =
        if not ((widget.IsCurrent)) then
            ()
        else
            R.Rwidget_set_accessible_hidden(widget.Value, (if hidden then 1 else 0))

    /// The widget is named by another one (a label): its text is the name.
    let widgetSetAccessibleLabelledBy (widget: Raven.Types.Widget) (label: Raven.Types.Widget) : unit =
        if not ((widget.IsCurrent) && (label.IsCurrent)) then
            ()
        else
            R.Rwidget_set_accessible_labelled_by(widget.Value, label.Value)

    /// Override the checked state: 1 checked, 0 unchecked, -1 restores the
    /// widget's default (not checkable for a custom widget). The application owns
    /// this state; a press callback updates it when appropriate.
    let widgetSetAccessibleChecked (widget: Raven.Types.Widget) (``checked``: int) : unit =
        if not ((widget.IsCurrent)) then
            ()
        else
            R.Rwidget_set_accessible_checked(widget.Value, checked)

    /// Has a message read (a save that ended, an error). `assertive`: interrupts what is being read.
    let announce (text: string) (assertive: bool) : unit =
        R.Raccessibility_announce(text, (if assertive then 1 else 0))

    /// R_TRUE when a screen reader is reading the windows of the application.
    let isScreenReaderActive () : bool =
        let raw_value = R.Raccessibility_is_screen_reader_active()
        (raw_value <> 0)


module Host =
    /// Returns: R_TRUE while the running library uses the host platform.
    let platformIsActive () : bool =
        let raw_value = R.Rhost_platform_is_active()
        (raw_value <> 0)

    /// Size of a host window in pixels, and pixels per logical unit.
    let windowSetSize (window: Raven.Types.Window) (width: int) (height: int) (scale: float32) : unit =
        if not ((window.IsCurrent)) then
            ()
        else
            R.Rhost_window_set_size(window.Value, width, height, scale)

    /// The application's system is in dark (R_TRUE) or light (R_FALSE)
    /// mode, -1 when it does not tell (the default): Rtheme_get_system_dark,
    /// and Rtheme_follow_system follows it.
    let setSystemDark (dark: int) : unit =
        R.Rhost_set_system_dark(dark)

    let injectMouseMove (window: Raven.Types.Window) (x: int) (y: int) (modifiers: Raven.Types.Modifier) : unit =
        if not ((window.IsCurrent)) then
            ()
        else
            try
                Runtime.withNativeDispatch (fun () ->
                    R.Rhost_inject_mouse_move(window.Value, x, y, uint32 (int modifiers)))
            finally
                if Runtime.isUiThread() then
                    Raven.DestroyImpl.flushPendingPrunes()

    let injectMouseButton (window: Raven.Types.Window) (x: int) (y: int) (button: Raven.Types.MouseButton) (pressed: bool) (modifiers: Raven.Types.Modifier) : unit =
        if not ((window.IsCurrent)) then
            ()
        else
            try
                Runtime.withNativeDispatch (fun () ->
                    R.Rhost_inject_mouse_button(window.Value, x, y, enum<R.MouseButton> (int button), (if pressed then 1 else 0), uint32 (int modifiers)))
            finally
                if Runtime.isUiThread() then
                    Raven.DestroyImpl.flushPendingPrunes()

    let injectMouseWheel (window: Raven.Types.Window) (wheel_x: float32) (wheel_y: float32) (modifiers: Raven.Types.Modifier) : unit =
        if not ((window.IsCurrent)) then
            ()
        else
            try
                Runtime.withNativeDispatch (fun () ->
                    R.Rhost_inject_mouse_wheel(window.Value, wheel_x, wheel_y, uint32 (int modifiers)))
            finally
                if Runtime.isUiThread() then
                    Raven.DestroyImpl.flushPendingPrunes()

    /// The pointer left the window: hover states end.
    let injectMouseLeave (window: Raven.Types.Window) : unit =
        if not ((window.IsCurrent)) then
            ()
        else
            try
                Runtime.withNativeDispatch (fun () ->
                    R.Rhost_inject_mouse_leave(window.Value))
            finally
                if Runtime.isUiThread() then
                    Raven.DestroyImpl.flushPendingPrunes()

    /// repeat R_TRUE for a key held down (auto-repeat).
    let injectKey (window: Raven.Types.Window) (key: Raven.Types.Key) (pressed: bool) (modifiers: Raven.Types.Modifier) (repeat: bool) : unit =
        if not ((window.IsCurrent)) then
            ()
        else
            try
                Runtime.withNativeDispatch (fun () ->
                    R.Rhost_inject_key(window.Value, enum<R.Key> (int key), (if pressed then 1 else 0), uint32 (int modifiers), (if repeat then 1 else 0)))
            finally
                if Runtime.isUiThread() then
                    Raven.DestroyImpl.flushPendingPrunes()

    /// One typed Unicode code point.
    let injectText (window: Raven.Types.Window) (codepoint: int) : unit =
        if not ((window.IsCurrent)) then
            ()
        else
            try
                Runtime.withNativeDispatch (fun () ->
                    R.Rhost_inject_text(window.Value, uint32 codepoint))
            finally
                if Runtime.isUiThread() then
                    Raven.DestroyImpl.flushPendingPrunes()

    /// The input method of the application's system composes `text`
    /// (preedit), with its selection in bytes (see Rwindow_inject_composition).
    /// NULL or "" cancels it; the committed text then comes through
    /// Rhost_inject_text. Rwindow_get_text_input_rect tells where to put the
    /// candidate window.
    let injectComposition (window: Raven.Types.Window) (text: string option) (selection_start: int) (selection_end: int) : unit =
        if not ((window.IsCurrent)) then
            ()
        else
            try
                Runtime.withNativeDispatch (fun () ->
                    R.Rhost_inject_composition(window.Value, Option.toObj text, selection_start, selection_end))
            finally
                if Runtime.isUiThread() then
                    Raven.DestroyImpl.flushPendingPrunes()

    /// The window gained or lost the keyboard. Losing it closes popups and drops captures.
    let injectFocus (window: Raven.Types.Window) (focused: bool) : unit =
        if not ((window.IsCurrent)) then
            ()
        else
            try
                Runtime.withNativeDispatch (fun () ->
                    R.Rhost_inject_focus(window.Value, (if focused then 1 else 0)))
            finally
                if Runtime.isUiThread() then
                    Raven.DestroyImpl.flushPendingPrunes()

    /// The user asked to close the window (its close callback decides).
    let injectClose (window: Raven.Types.Window) : unit =
        if not ((window.IsCurrent)) then
            ()
        else
            try
                Runtime.withNativeDispatch (fun () ->
                    R.Rhost_inject_close(window.Value))
            finally
                if Runtime.isUiThread() then
                    Raven.DestroyImpl.flushPendingPrunes()

    /// The user answered a permission_request (or the status changed
    /// by itself). The waiting Rpermission_request callbacks get it at the
    /// next frame. Any thread.
    let permissionAnswer (permission: Raven.Types.Permission) (status: Raven.Types.PermissionStatus) : unit =
        R.Rhost_permission_answer(enum<R.Permission> (int permission), enum<R.PermissionStatus> (int status))


module Testing =
    /// R_TRUE makes what is drawn depend only on what the test does:
    /// every frame advances the animations by 1/60 s (Rset_animation_time_step),
    /// and the carets of the text fields stay lit instead of blinking. R_FALSE
    /// gives the clock back (time step 0).
    let testSetDeterministic (enabled: bool) : unit =
        try
            Runtime.withNativeDispatch (fun () ->
                R.Rtest_set_deterministic((if enabled then 1 else 0)))
        finally
            if Runtime.isUiThread() then
                Raven.DestroyImpl.flushPendingPrunes()

    let testIsDeterministic () : bool =
        try
            Runtime.withNativeDispatch (fun () ->
                let raw_value = R.Rtest_is_deterministic()
                (raw_value <> 0))
        finally
            if Runtime.isUiThread() then
                Raven.DestroyImpl.flushPendingPrunes()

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
    let testSetFakeMedia (duration: float) (width: int) (height: int) (fps: float) : unit =
        try
            Runtime.withNativeDispatch (fun () ->
                R.Rtest_set_fake_media(duration, width, height, fps))
        finally
            if Runtime.isUiThread() then
                Raven.DestroyImpl.flushPendingPrunes()

    /// Returns: What the goldens of this run are made with, "OS-backend":
    /// "macos-metal", "linux-vulkan", "windows-vulkan", "web-webgl"... and
    /// "null" with the null backend.
    let testGetPlatformTag () : string =
        try
            Runtime.withNativeDispatch (fun () ->
                let raw_value = R.Rtest_get_platform_tag()
                Runtime.text raw_value)
        finally
            if Runtime.isUiThread() then
                Raven.DestroyImpl.flushPendingPrunes()

    /// Finds a widget by name (Rwidget_set_name, Name="" in XML). The
    /// path may have several names separated by '/': "settings/ok" is the
    /// widget named "ok" inside the one named "settings". In a window, the
    /// open popups (menus, dialogs) are searched first, top first, then the
    /// content.
    /// scope A window or a widget.
    /// Returns: R_INVALID_ID when nothing has that name (no error is reported).
    let testFind (scope: Raven.Types.Target) (path: string) : Raven.Types.Widget voption =
        if not (((match scope with | Raven.Types.WindowTarget window -> window.IsCurrent | Raven.Types.WidgetTarget widget -> widget.IsCurrent))) then
            ValueNone
        else
            try
                Runtime.withNativeDispatch (fun () ->
                    let raw_value = R.Rtest_find((match scope with | Raven.Types.WindowTarget window -> window.Value | Raven.Types.WidgetTarget widget -> widget.Value), path)
                    if raw_value = R.R_INVALID_ID then ValueNone
                    else ValueSome (Raven.Types.Widget.FromRaw raw_value))
            finally
                if Runtime.isUiThread() then
                    Raven.DestroyImpl.flushPendingPrunes()

    /// Moves the mouse to the middle of the widget, presses and releases the left button.
    let testClick (widget: Raven.Types.Widget) : int =
        if not ((widget.IsCurrent)) then
            0
        else
            try
                Runtime.withNativeDispatch (fun () ->
                    let raw_value = R.Rtest_click(widget.Value)
                    raw_value)
            finally
                if Runtime.isUiThread() then
                    Raven.DestroyImpl.flushPendingPrunes()

    /// Two clicks in a row on the middle of the widget, seen as a double click.
    let testDoubleClick (widget: Raven.Types.Widget) : int =
        if not ((widget.IsCurrent)) then
            0
        else
            try
                Runtime.withNativeDispatch (fun () ->
                    let raw_value = R.Rtest_double_click(widget.Value)
                    raw_value)
            finally
                if Runtime.isUiThread() then
                    Raven.DestroyImpl.flushPendingPrunes()

    /// A click of the right button on the middle of the widget (a context menu).
    let testRightClick (widget: Raven.Types.Widget) : int =
        if not ((widget.IsCurrent)) then
            0
        else
            try
                Runtime.withNativeDispatch (fun () ->
                    let raw_value = R.Rtest_right_click(widget.Value)
                    raw_value)
            finally
                if Runtime.isUiThread() then
                    Raven.DestroyImpl.flushPendingPrunes()

    /// Clicks at a position of a widget or a window.
    /// clicks 1 for a click, 2 for a double click, 3 for a triple click.
    /// modifiers RModifier held during the clicks (R_MOD_SHIFT...).
    let testClickAt (target: Raven.Types.Target) (x: float32) (y: float32) (button: Raven.Types.MouseButton) (clicks: int) (modifiers: Raven.Types.Modifier) : int =
        if not (((match target with | Raven.Types.WindowTarget window -> window.IsCurrent | Raven.Types.WidgetTarget widget -> widget.IsCurrent))) then
            0
        else
            try
                Runtime.withNativeDispatch (fun () ->
                    let raw_value = R.Rtest_click_at((match target with | Raven.Types.WindowTarget window -> window.Value | Raven.Types.WidgetTarget widget -> widget.Value), x, y, enum<R.MouseButton> (int button), clicks, uint32 (int modifiers))
                    raw_value)
            finally
                if Runtime.isUiThread() then
                    Raven.DestroyImpl.flushPendingPrunes()

    /// Moves the mouse over the middle of the widget, without clicking.
    let testHover (widget: Raven.Types.Widget) : int =
        if not ((widget.IsCurrent)) then
            0
        else
            try
                Runtime.withNativeDispatch (fun () ->
                    let raw_value = R.Rtest_hover(widget.Value)
                    raw_value)
            finally
                if Runtime.isUiThread() then
                    Raven.DestroyImpl.flushPendingPrunes()

    /// Moves the mouse to a position of a widget or a window.
    let testHoverAt (target: Raven.Types.Target) (x: float32) (y: float32) : int =
        if not (((match target with | Raven.Types.WindowTarget window -> window.IsCurrent | Raven.Types.WidgetTarget widget -> widget.IsCurrent))) then
            0
        else
            try
                Runtime.withNativeDispatch (fun () ->
                    let raw_value = R.Rtest_hover_at((match target with | Raven.Types.WindowTarget window -> window.Value | Raven.Types.WidgetTarget widget -> widget.Value), x, y)
                    raw_value)
            finally
                if Runtime.isUiThread() then
                    Raven.DestroyImpl.flushPendingPrunes()

    /// Presses the left button on the middle of the widget, moves by
    /// (dx, dy) in several steps, and releases: a slider, a splitter, a
    /// window dragged by a widget.
    let testDrag (widget: Raven.Types.Widget) (dx: float32) (dy: float32) : int =
        if not ((widget.IsCurrent)) then
            0
        else
            try
                Runtime.withNativeDispatch (fun () ->
                    let raw_value = R.Rtest_drag(widget.Value, dx, dy)
                    raw_value)
            finally
                if Runtime.isUiThread() then
                    Raven.DestroyImpl.flushPendingPrunes()

    /// Drags from the middle of one widget to the middle of another (drag and drop).
    let testDragTo (from: Raven.Types.Widget) (to_: Raven.Types.Widget) : int =
        if not ((from.IsCurrent) && (to_.IsCurrent)) then
            0
        else
            try
                Runtime.withNativeDispatch (fun () ->
                    let raw_value = R.Rtest_drag_to(from.Value, to_.Value)
                    raw_value)
            finally
                if Runtime.isUiThread() then
                    Raven.DestroyImpl.flushPendingPrunes()

    /// Turns the mouse wheel over the middle of the widget: `wheel_y`
    /// notches (positive: toward the top, as a wheel turned away from the
    /// user), `wheel_x` notches sideways.
    let testScroll (widget: Raven.Types.Widget) (wheel_x: float32) (wheel_y: float32) : int =
        if not ((widget.IsCurrent)) then
            0
        else
            try
                Runtime.withNativeDispatch (fun () ->
                    let raw_value = R.Rtest_scroll(widget.Value, wheel_x, wheel_y)
                    raw_value)
            finally
                if Runtime.isUiThread() then
                    Raven.DestroyImpl.flushPendingPrunes()

    /// Presses and releases a key, with RModifier held. A widget
    /// target gets the keyboard focus first; a window sends the key to what
    /// has the focus.
    let testKey (target: Raven.Types.Target) (key: Raven.Types.Key) (modifiers: Raven.Types.Modifier) : int =
        if not (((match target with | Raven.Types.WindowTarget window -> window.IsCurrent | Raven.Types.WidgetTarget widget -> widget.IsCurrent))) then
            0
        else
            try
                Runtime.withNativeDispatch (fun () ->
                    let raw_value = R.Rtest_key((match target with | Raven.Types.WindowTarget window -> window.Value | Raven.Types.WidgetTarget widget -> widget.Value), enum<R.Key> (int key), uint32 (int modifiers))
                    raw_value)
            finally
                if Runtime.isUiThread() then
                    Raven.DestroyImpl.flushPendingPrunes()

    /// Types UTF-8 text as a keyboard would. A widget target gets the
    /// keyboard focus first. '\n', '\t' and '\b' are sent as the keys Enter,
    /// Tab and Backspace.
    let testTypeText (target: Raven.Types.Target) (text: string) : int =
        if not (((match target with | Raven.Types.WindowTarget window -> window.IsCurrent | Raven.Types.WidgetTarget widget -> widget.IsCurrent))) then
            0
        else
            try
                Runtime.withNativeDispatch (fun () ->
                    let raw_value = R.Rtest_type_text((match target with | Raven.Types.WindowTarget window -> window.Value | Raven.Types.WidgetTarget widget -> widget.Value), text)
                    raw_value)
            finally
                if Runtime.isUiThread() then
                    Raven.DestroyImpl.flushPendingPrunes()

    /// A finger touches the middle of the widget and leaves at once.
    let testTap (widget: Raven.Types.Widget) : int =
        if not ((widget.IsCurrent)) then
            0
        else
            try
                Runtime.withNativeDispatch (fun () ->
                    let raw_value = R.Rtest_tap(widget.Value)
                    raw_value)
            finally
                if Runtime.isUiThread() then
                    Raven.DestroyImpl.flushPendingPrunes()

    /// A finger put on the middle of the widget moves by (dx, dy) in
    /// `seconds`, and leaves: a fast swipe flicks a list, which then coasts
    /// (Rtest_settle lets it stop).
    let testSwipe (widget: Raven.Types.Widget) (dx: float32) (dy: float32) (seconds: float) : int =
        if not ((widget.IsCurrent)) then
            0
        else
            try
                Runtime.withNativeDispatch (fun () ->
                    let raw_value = R.Rtest_swipe(widget.Value, dx, dy, seconds)
                    raw_value)
            finally
                if Runtime.isUiThread() then
                    Raven.DestroyImpl.flushPendingPrunes()

    /// Produces `frames` frames (Rdraw_frame). Returns: R_FALSE once the application quits.
    let testPump (frames: int) : bool =
        try
            Runtime.withNativeDispatch (fun () ->
                let raw_value = R.Rtest_pump(frames)
                (raw_value <> 0))
        finally
            if Runtime.isUiThread() then
                Raven.DestroyImpl.flushPendingPrunes()

    /// Returns: R_TRUE when nothing waits for a frame: no posted task, no layout
    /// to do, nothing to paint, no animation, no layout spring, no inertia.
    /// Windows that redraw all the time (Rwindow_set_continuous_redraw, a
    /// realtime viewport) and the timers are not counted.
    let testIsIdle () : bool =
        try
            Runtime.withNativeDispatch (fun () ->
                let raw_value = R.Rtest_is_idle()
                (raw_value <> 0))
        finally
            if Runtime.isUiThread() then
                Raven.DestroyImpl.flushPendingPrunes()

    /// Produces frames until Rtest_is_idle, each advancing the
    /// animations by the time step (1/60 s unless Rset_animation_time_step
    /// gives another), for at most `max_seconds` of that time.
    /// Returns: R_FALSE when it was still moving at the end.
    let testSettle (max_seconds: float) : bool =
        try
            Runtime.withNativeDispatch (fun () ->
                let raw_value = R.Rtest_settle(max_seconds)
                (raw_value <> 0))
        finally
            if Runtime.isUiThread() then
                Raven.DestroyImpl.flushPendingPrunes()

    /// Returns: What the user reads in the widget: the text of a field, else
    /// its label (as screen readers say it: the text of a Label, a Button, a
    /// Checkbox...). "" when it has none. Valid until the next call.
    let testGetText (widget: Raven.Types.Widget) : string =
        if not ((widget.IsCurrent)) then
            ""
        else
            try
                Runtime.withNativeDispatch (fun () ->
                    let raw_value = R.Rtest_get_text(widget.Value)
                    Runtime.text raw_value)
            finally
                if Runtime.isUiThread() then
                    Raven.DestroyImpl.flushPendingPrunes()

    /// Returns: R_TRUE when the widget can be seen: in a window, Visible with
    /// all that holds it, on the page a Switcher or a TabView shows, and laid
    /// out with a size.
    let testIsShown (widget: Raven.Types.Widget) : bool =
        if not ((widget.IsCurrent)) then
            false
        else
            try
                Runtime.withNativeDispatch (fun () ->
                    let raw_value = R.Rtest_is_shown(widget.Value)
                    (raw_value <> 0))
            finally
                if Runtime.isUiThread() then
                    Raven.DestroyImpl.flushPendingPrunes()

    /// Returns: R_TRUE for a checked Checkbox, Switch, RadioButton, toggle Button or menu item.
    let testIsChecked (widget: Raven.Types.Widget) : bool =
        if not ((widget.IsCurrent)) then
            false
        else
            try
                Runtime.withNativeDispatch (fun () ->
                    let raw_value = R.Rtest_is_checked(widget.Value)
                    (raw_value <> 0))
            finally
                if Runtime.isUiThread() then
                    Raven.DestroyImpl.flushPendingPrunes()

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
    let testDumpTree (target: Raven.Types.Target option) : string =
        if not (((match target with | Some (Raven.Types.WindowTarget window) -> window.IsCurrent | Some (Raven.Types.WidgetTarget widget) -> widget.IsCurrent | None -> true))) then
            ""
        else
            try
                Runtime.withNativeDispatch (fun () ->
                    let raw_value = R.Rtest_dump_tree((match target with | Some (Raven.Types.WindowTarget window) -> window.Value | Some (Raven.Types.WidgetTarget widget) -> widget.Value | None -> R.R_INVALID_ID))
                    Runtime.text raw_value)
            finally
                if Runtime.isUiThread() then
                    Raven.DestroyImpl.flushPendingPrunes()

    /// Rtest_dump_tree written to a file ("-": the standard output).
    let testSaveTree (target: Raven.Types.Target option) (path: string) : bool =
        if not (((match target with | Some (Raven.Types.WindowTarget window) -> window.IsCurrent | Some (Raven.Types.WidgetTarget widget) -> widget.IsCurrent | None -> true))) then
            false
        else
            try
                Runtime.withNativeDispatch (fun () ->
                    let raw_value = R.Rtest_save_tree((match target with | Some (Raven.Types.WindowTarget window) -> window.Value | Some (Raven.Types.WidgetTarget widget) -> widget.Value | None -> R.R_INVALID_ID), path)
                    (raw_value <> 0))
            finally
                if Runtime.isUiThread() then
                    Raven.DestroyImpl.flushPendingPrunes()

    /// Captures a window, or the rectangle of a widget, into a PNG
    /// file. The null backend draws nothing: its picture is the clear color.
    let testSavePng (target: Raven.Types.Target) (path: string) : bool =
        if not (((match target with | Raven.Types.WindowTarget window -> window.IsCurrent | Raven.Types.WidgetTarget widget -> widget.IsCurrent))) then
            false
        else
            try
                Runtime.withNativeDispatch (fun () ->
                    let raw_value = R.Rtest_save_png((match target with | Raven.Types.WindowTarget window -> window.Value | Raven.Types.WidgetTarget widget -> widget.Value), path)
                    (raw_value <> 0))
            finally
                if Runtime.isUiThread() then
                    Raven.DestroyImpl.flushPendingPrunes()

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
    let testRunScript (script: string) (source_name: string option) : bool =
        try
            Runtime.withNativeDispatch (fun () ->
                let raw_value = R.Rtest_run_script(script, Option.toObj source_name)
                (raw_value <> 0))
        finally
            if Runtime.isUiThread() then
                Raven.DestroyImpl.flushPendingPrunes()

    /// Returns: Why the last Rtest_run_script failed ("login.script:4: expect: ..."), "" when it passed.
    let testGetScriptError () : string =
        try
            Runtime.withNativeDispatch (fun () ->
                let raw_value = R.Rtest_get_script_error()
                Runtime.text raw_value)
        finally
            if Runtime.isUiThread() then
                Raven.DestroyImpl.flushPendingPrunes()

/// The file dialogs that wait for the user: desktops only. Phones use DeviceFiles.
module FileDialogs =
    let openFile = FileDialogsImpl.openFile
    let tryOpenFile = FileDialogsImpl.tryOpenFile
    let saveFile = FileDialogsImpl.saveFile
    let selectFolder = FileDialogsImpl.selectFolder

/// The asynchronous file APIs of the device: the only ones on iOS and Android.
module DeviceFiles =
    let openFileAsync = DeviceFilesImpl.openFileAsync
    let saveFileAsync = DeviceFilesImpl.saveFileAsync
    let exportFileAsync = DeviceFilesImpl.exportFileAsync
    let selectFolderAsync = DeviceFilesImpl.selectFolderAsync
