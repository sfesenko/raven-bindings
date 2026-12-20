namespace Raven.Types

#nowarn "9" "51" "760"

open System
open System.Runtime.InteropServices
module R = Raven.Raw

[<CompilationRepresentation(CompilationRepresentationFlags.ModuleSuffix)>]
module FileDialogDesc =
    let rec private withFilters (filters: FileFilter list)
            (body: R.FileFilter[] -> int -> 'a) : 'a =
        match filters with
        | [] -> body [||] 0
        | filter :: rest ->
            Raven.Runtime.withUtf8 filter.Name (fun name ->
                Raven.Runtime.withUtf8 filter.Patterns (fun patterns ->
                    withFilters rest (fun tail count ->
                        let all = Array.zeroCreate<R.FileFilter> (count + 1)
                        all[0].name <- name
                        all[0].patterns <- patterns
                        Array.blit tail 0 all 1 count
                        body all (count + 1))))

    /// Gives [body] the native structure of [desc] while the UTF-8 copies and
    /// the filter array it points at are pinned. Tests inspect the fields.
    let internal withRaw (desc: FileDialogDesc) (body: R.FileDialogDesc -> 'a) : 'a =
        let withText (value: string option) (next: nativeint -> 'a) : 'a =
            match value with
            | None -> next 0n
            | Some text -> Raven.Runtime.withUtf8 text next
        withText desc.Title (fun title ->
            withText desc.Directory (fun directory ->
                withText desc.FileName (fun fileName ->
                    withText desc.DefaultExtension (fun defaultExtension ->
                        withFilters desc.Filters (fun filters filterCount ->
                            let handle =
                                if filterCount = 0 then None
                                else Some (GCHandle.Alloc(filters, GCHandleType.Pinned))
                            try
                                let mutable raw = R.FileDialogDesc()
                                raw.parent <-
                                    (match desc.Parent with
                                     | Some window when window.IsCurrent -> window.Value
                                     | Some _ | None -> R.R_INVALID_ID)
                                raw.title <- title
                                raw.directory <- directory
                                raw.file_name <- fileName
                                raw.filters <-
                                    (match handle with
                                     | Some value -> value.AddrOfPinnedObject()
                                     | None -> 0n)
                                raw.filter_count <- filterCount
                                raw.default_extension <- defaultExtension
                                raw.flags <- uint32 (int desc.Flags)
                                body raw
                            finally
                                match handle with
                                | Some value -> value.Free()
                                | None -> ())))))

namespace Raven

#nowarn "9" "51" "760"

open System
open System.Collections.Generic
open System.Runtime.InteropServices
open System.Text
open FSharp.NativeInterop
module R = Raven.Raw

/// Everything that can fail in the idiomatic API returns
/// Result<'T, RavenError>; invalid handles and misuse raise.
type RavenError = {
    Code : Raven.Types.Error
    Severity : Raven.Types.Severity
    Detail : string
}

module Error =
    let private callback : R.ErrorCallback ref = ref null

    // Release the rooted delegate on Core.shutdown so a later init starts
    // clean (mirrors OCaml clear_callbacks). Only the managed reference is
    // cleared here; the native state is already gone with Rshutdown.
    do Runtime.addCleanup (fun () -> callback.Value <- null)

    /// The last error Raven recorded, or None. Reading it clears it.
    let getLast () : RavenError option =
        let mutable detail = 0n
        let mutable severity = 0
        let code =
            R.Rerror_get_last(
                NativePtr.toNativeInt &&detail,
                NativePtr.toNativeInt &&severity)
        if int code = int Raven.Types.Error.NoError then
            None
        else
            Some {
                Code = enum<Raven.Types.Error> (int code)
                Severity = enum<Raven.Types.Severity> severity
                Detail = Runtime.text detail
            }

    /// getLast, or a synthetic error saying that [what] failed.
    let lastOr (what: string) : RavenError =
        match getLast () with
        | Some error -> error
        | None ->
            { Code = enum<Raven.Types.Error> (-1)
              Severity = Raven.Types.Severity.Error
              Detail = what + " failed" }

    /// A stale or invalid typed handle; produced locally without asking Raven
    /// and without touching Raven's last error.
    let invalidHandle (what: string) : RavenError =
        { Code = Raven.Types.Error.ErrorInvalidId
          Severity = Raven.Types.Severity.Error
          Detail = what + ": stale or invalid handle" }

    let toString (error: RavenError) =
        let severityText =
            R.Rseverity_to_string(enum<R.Severity> (int error.Severity))
            |> Runtime.text
        let severity =
            if severityText = "" then sprintf "S%d" (int error.Severity)
            else severityText
        // CLI enums can hold values the headers never named (forward
        // compatibility, and the synthetic -1 of lastOr): Rerror_to_string
        // then returns NULL, so fall back to a numeric code instead of an
        // empty string. Match on these enums with a wildcard fallback.
        let codeText =
            R.Rerror_to_string(enum<R.Error> (int error.Code))
            |> Runtime.text
        let code =
            if codeText = "" then sprintf "E%d" (int error.Code)
            else codeText
        if error.Detail = "" then severity + ": " + code
        else severity + ": " + code + " (" + error.Detail + ")"

    /// Installs a handler for every error Raven reports, or clears it with
    /// None. The binding keeps the delegate alive.
    let setCallback (handler: (RavenError -> unit) option) =
        match handler with
        | None ->
            callback.Value <- null
            R.Rerror_set_callback null
        | Some handler ->
            let value =
                R.ErrorCallback(fun code severity detail ->
                    Runtime.protect "error callback" (fun () ->
                        handler {
                            Code = enum<Raven.Types.Error> (int code)
                            Severity = enum<Raven.Types.Severity> (int severity)
                            Detail = Runtime.text detail
                        }))
            callback.Value <- value
            R.Rerror_set_callback value

module CoreImpl =
    type InitDesc = {
        AppName : string
        Backend : Raven.Types.Backend
        WorkerThreads : int
        DisableRenderThread : bool
        DisableVsync : bool
        EnableValidation : bool
        Headless : bool
        UiScale : float32
    }

    let defaultInitDesc = {
        AppName = "Raven application"
        Backend = Raven.Types.Backend.Default
        WorkerThreads = 0
        DisableRenderThread = false
        DisableVsync = false
        EnableValidation = false
        Headless = false
        UiScale = 1.0f
    }

    /// Starts Raven. The calling thread becomes the UI thread.
    let init (desc: InitDesc) : Result<unit, RavenError> =
        let mutable raw = R.InitDesc()
        raw.backend <- enum<R.Backend> (int desc.Backend)
        raw.worker_threads <- desc.WorkerThreads
        raw.disable_render_thread <- if desc.DisableRenderThread then 1 else 0
        raw.disable_vsync <- if desc.DisableVsync then 1 else 0
        raw.enable_validation <- if desc.EnableValidation then 1 else 0
        raw.headless <- if desc.Headless then 1 else 0
        raw.ui_scale <- desc.UiScale
        let started =
            Runtime.withUtf8 desc.AppName (fun appName ->
                raw.app_name <- appName
                R.Rinit_ex(NativePtr.toNativeInt &&raw) <> 0)
        if started then begin
            Runtime.beginSession ()
            Ok ()
        end else Error (Error.lastOr "Core.init")

    let isInitialized () = R.Ris_initialized() <> 0
    let isRunning () = R.Ris_running() <> 0
    let drawFrame () = R.Rdraw_frame() <> 0
    let waitFrame (seconds: float) = R.Rwait_frame seconds <> 0
    let quit (code: int) = R.Rquit code
    let getVersion () = Runtime.text (R.Rget_version())
    let getDeltaTime () = R.Rget_delta_time()
    let getTime () = R.Rget_time()

    type MemoryStats = {
        UsedBytes : int
        PeakBytes : int
        ReservedBytes : int
        AllocationCount : int
        TotalAllocations : int64
    }

    let memoryStats () : MemoryStats =
        let mutable stats = R.MemoryStats()
        R.Rmemory_get_stats(NativePtr.toNativeInt &&stats)
        { UsedBytes = int (uint64 stats.used_bytes)
          PeakBytes = int (uint64 stats.peak_bytes)
          ReservedBytes = int (uint64 stats.reserved_bytes)
          AllocationCount = int (uint64 stats.allocation_count)
          TotalAllocations = int64 stats.total_allocations }

    let private timers = Dictionary<uint32, R.TimerCallback>()

    /// Stops Raven and releases the delegates and subscriptions the binding
    /// retains for it, so a later init starts clean.
    let shutdown () =
        R.Rshutdown()
        // Rshutdown refuses to tear anything down off the UI thread or before
        // init. Only invalidate the typed session when Raven really stopped.
        if R.Ris_initialized() = 0 then begin
            Runtime.endSession ()
            timers.Clear()
            Runtime.runCleanups ()
        end

    /// Starts a timer whose handler the binding keeps alive until
    /// timerStop, or until a one-shot timer fires. Eager removal of a
    /// one-shot entry inside its own callback is safe here: the delegate
    /// stays alive for the duration of the invocation (it is rooted by the
    /// call stack), and Raven only fires timers on frames, so the entry is
    /// always inserted before the first fire. OCaml prunes lazily instead;
    /// both keep the closure alive until Raven is done with it.
    let timerStart (seconds: float) (repeating: bool)
            (handler: unit -> unit) : Result<Raven.Types.Timer, RavenError> =
        let mutable id = R.R_INVALID_ID
        let callback = R.TimerCallback(fun _ _ ->
            if not repeating then timers.Remove id |> ignore
            Runtime.protect "timer" handler)
        let created =
            R.Rtimer_create(seconds, (if repeating then 1 else 0), callback, 0n)
        id <- created
        if created = R.R_INVALID_ID then
            Error (Error.lastOr "Core.timerStart")
        else begin
            timers[created] <- callback
            Ok (Raven.Types.Timer.FromRaw created)
        end

    let timerStop (timer: Raven.Types.Timer) =
        if timer.IsCurrent then begin
            let id = timer.Value
            timers.Remove id |> ignore
            if R.Rtimer_is_valid id <> 0 then R.Rtimer_destroy id
        end

module WindowImpl =
    type FrameStats = {
        LayoutMs : float
        PaintMs : float
        RenderMs : float
        WidgetCount : int
        InstanceCount : int
        DrawCallCount : int
        BackdropCount : int
        PaintJobCount : int
        FrameIndex : int64
    }

    /// Opens a window. Pass WindowFlags.Default for no flags.
    let create (title: string) (width: int) (height: int)
            (flags: Raven.Types.WindowFlags) : Result<Raven.Types.Window, RavenError> =
        let id = R.Rwindow_create(title, width, height, uint32 flags)
        if id = R.R_INVALID_ID then Error (Error.lastOr "Window.create")
        else Ok (Raven.Types.Window.FromRaw id)

    let createFromXml (xml: string) : Result<Raven.Types.Window, RavenError> =
        let size = unativeint (Text.Encoding.UTF8.GetByteCount xml)
        let id =
            Runtime.withUtf8 xml (fun pointer ->
                R.Rwindow_create_from_xml(pointer, size))
        if id = R.R_INVALID_ID then Error (Error.lastOr "WindowImpl.createFromXml")
        else Ok (Raven.Types.Window.FromRaw id)

    let createFromXmlFile (path: string) : Result<Raven.Types.Window, RavenError> =
        let id = R.Rwindow_create_from_xml_file path
        if id = R.R_INVALID_ID then Error (Error.lastOr "WindowImpl.createFromXmlFile")
        else Ok (Raven.Types.Window.FromRaw id)

    let destroy (window: Raven.Types.Window) =
        if window.IsCurrent then R.Rwindow_destroy window.Value

    /// The size of the client area of the window, as a pair. Deprecated:
    /// use getSize, which returns a Size.
    [<Obsolete("Use Window.getSize, which returns Size.")>]
    let getSizeTuple (window: Raven.Types.Window) : int * int =
        if window.IsCurrent then
            let mutable width = 0
            let mutable height = 0
            R.Rwindow_get_size(
                window.Value,
                NativePtr.toNativeInt &&width,
                NativePtr.toNativeInt &&height)
            width, height
        else 0, 0

    /// The size of the client area of the window.
    let getSize (window: Raven.Types.Window) : Raven.Types.Size =
        if window.IsCurrent then
            let mutable width = 0
            let mutable height = 0
            R.Rwindow_get_size(
                window.Value,
                NativePtr.toNativeInt &&width,
                NativePtr.toNativeInt &&height)
            { Width = width; Height = height }
        else { Width = 0; Height = 0 }

    let size = getSize

    let setTitle (window: Raven.Types.Window) (title: string) =
        if window.IsCurrent then R.Rwindow_set_title(window.Value, title)

    let getTitle (window: Raven.Types.Window) =
        if window.IsCurrent then
            Runtime.text (R.Rwindow_get_title window.Value)
        else ""

    let setContent (window: Raven.Types.Window) (content: Raven.Types.Widget) =
        if window.IsCurrent && content.IsCurrent then
            R.Rwindow_set_content(window.Value, content.Value)

    let setContinuousRedraw (window: Raven.Types.Window) (enabled: bool) =
        if window.IsCurrent then
            R.Rwindow_set_continuous_redraw(window.Value, if enabled then 1 else 0)

    let show (window: Raven.Types.Window) =
        if window.IsCurrent then R.Rwindow_show window.Value
    let hide (window: Raven.Types.Window) =
        if window.IsCurrent then R.Rwindow_hide window.Value
    let focus (window: Raven.Types.Window) =
        if window.IsCurrent then R.Rwindow_focus window.Value
    let close (window: Raven.Types.Window) =
        if window.IsCurrent then R.Rwindow_close window.Value

    let frameStats (window: Raven.Types.Window) : FrameStats =
        if window.IsCurrent then
            let mutable stats = R.FrameStats()
            R.Rwindow_get_frame_stats(window.Value, NativePtr.toNativeInt &&stats)
            { LayoutMs = stats.layout_ms
              PaintMs = stats.paint_ms
              RenderMs = stats.render_ms
              WidgetCount = int stats.widget_count
              InstanceCount = int stats.instance_count
              DrawCallCount = int stats.draw_call_count
              BackdropCount = int stats.backdrop_count
              PaintJobCount = int stats.paint_job_count
              FrameIndex = int64 stats.frame_index }
        else
            { LayoutMs = 0.0; PaintMs = 0.0; RenderMs = 0.0
              WidgetCount = 0; InstanceCount = 0; DrawCallCount = 0
              BackdropCount = 0; PaintJobCount = 0; FrameIndex = 0L }

    let stateSetPath (path: string option) =
        R.Rstate_set_path(Option.toObj path)

    let stateSetString (key: string) (value: string option) =
        R.Rstate_set_string(key, Option.toObj value)

    let stateGetString (key: string) (fallback: string option) =
        R.Rstate_get_string(key, Option.toObj fallback) |> Runtime.textOption

module WidgetImpl =
    /// Finds a widget by name. scope is a window or a widget; the search
    /// covers the whole subtree of the scope.
    let find (scope: Raven.Types.Target) (name: string) : Raven.Types.Widget voption =
        let id =
            match scope with
            | Raven.Types.WindowTarget window ->
                if window.IsCurrent then R.Rwidget_find(window.Value, name) else R.R_INVALID_ID
            | Raven.Types.WidgetTarget widget ->
                if widget.IsCurrent then R.Rwidget_find(widget.Value, name) else R.R_INVALID_ID
        if id = R.R_INVALID_ID then ValueNone else ValueSome (Raven.Types.Widget.FromRaw id)

    let exists (scope: Raven.Types.Target) (name: string) =
        (find scope name).IsSome

    let equal (left: Raven.Types.Widget) (right: Raven.Types.Widget) =
        left.Packed = right.Packed

    let isValid (widget: Raven.Types.Widget) =
        widget.IsCurrent && R.Rwidget_is_valid widget.Value <> 0

    let create (kind: Raven.Types.WidgetType) : Result<Raven.Types.Widget, RavenError> =
        let id = R.Rwidget_create(enum<R.WidgetType> (int kind))
        if id = R.R_INVALID_ID then Error (Error.lastOr "Widget.create")
        else Ok (Raven.Types.Widget.FromRaw id)

    let destroy (widget: Raven.Types.Widget) =
        if widget.IsCurrent then R.Rwidget_destroy widget.Value

    let getType (widget: Raven.Types.Widget) : Raven.Types.WidgetType =
        if widget.IsCurrent then
            enum<Raven.Types.WidgetType> (int (R.Rwidget_get_type widget.Value))
        else Raven.Types.WidgetType.Vbox

    let parent (widget: Raven.Types.Widget) : Raven.Types.Widget voption =
        if widget.IsCurrent then
            let id = R.Rwidget_get_parent widget.Value
            if id = R.R_INVALID_ID then ValueNone
            else ValueSome (Raven.Types.Widget.FromRaw id)
        else ValueNone

    let setEnabled (widget: Raven.Types.Widget) (enabled: bool) =
        if widget.IsCurrent then
            R.Rwidget_set_enabled(widget.Value, if enabled then 1 else 0)

    let isEnabled (widget: Raven.Types.Widget) =
        widget.IsCurrent && R.Rwidget_is_enabled widget.Value <> 0

    let setVisibility (widget: Raven.Types.Widget) (visibility: Raven.Types.Visibility) =
        if widget.IsCurrent then
            R.Rwidget_set_visibility(widget.Value, enum<R.Visibility> (int visibility))

    let setColor (widget: Raven.Types.Widget) (role: Raven.Types.ColorRole)
            (color: Raven.Types.Color) =
        if widget.IsCurrent then
            R.Rwidget_set_color(
                widget.Value,
                enum<R.ColorRole> (int role),
                color.R, color.G, color.B, color.A)

    /// The former setColor: the four components separately. Deprecated:
    /// use setColor, which takes a Color.
    [<Obsolete("Use Widget.setColor, which takes a Color.")>]
    let setColorFloats (widget: Raven.Types.Widget) (role: Raven.Types.ColorRole)
            (r: float32) (g: float32) (b: float32) (a: float32) =
        if widget.IsCurrent then
            R.Rwidget_set_color(
                widget.Value,
                enum<R.ColorRole> (int role),
                r, g, b, a)

    let setTooltip (widget: Raven.Types.Widget) (text: string option) =
        if widget.IsCurrent then
            R.Rwidget_set_tooltip(widget.Value, Option.toObj text)

module LayoutImpl =
    let tabViewGetActive (tabView: Raven.Types.Widget) =
        if tabView.IsCurrent then R.Rtab_view_get_active tabView.Value else 0

    let tabViewSetActive (tabView: Raven.Types.Widget) (index: int) =
        if tabView.IsCurrent then R.Rtab_view_set_active(tabView.Value, index)

    let tabViewGetTab (tabView: Raven.Types.Widget) (index: int) : Raven.Types.Widget voption =
        if tabView.IsCurrent then
            let id = R.Rtab_view_get_tab(tabView.Value, index)
            if id = R.R_INVALID_ID then ValueNone
            else ValueSome (Raven.Types.Widget.FromRaw id)
        else ValueNone

    let tabViewGetTabCount (tabView: Raven.Types.Widget) =
        if tabView.IsCurrent then R.Rtab_view_get_tab_count tabView.Value else 0

module ControlsImpl =
    let labelCreate (text: string) : Result<Raven.Types.Widget, RavenError> =
        let id = R.Rlabel_create text
        if id = R.R_INVALID_ID then Error (Error.lastOr "Controls.labelCreate")
        else Ok (Raven.Types.Widget.FromRaw id)

    let labelGetText (label: Raven.Types.Widget) =
        if label.IsCurrent then Runtime.text (R.Rlabel_get_text label.Value) else ""

    let labelSetText (label: Raven.Types.Widget) (text: string) =
        if label.IsCurrent then R.Rlabel_set_text(label.Value, text)

    let buttonSetText (button: Raven.Types.Widget) (text: string) =
        if button.IsCurrent then R.Rbutton_set_text(button.Value, text)

    let buttonSetStyle (button: Raven.Types.Widget) (style: Raven.Types.ButtonStyle) =
        if button.IsCurrent then
            R.Rbutton_set_style(button.Value, enum<R.ButtonStyle> (int style))

    let checkboxGetText (checkbox: Raven.Types.Widget) =
        if checkbox.IsCurrent then Runtime.text (R.Rcheckbox_get_text checkbox.Value) else ""

    let checkboxIsChecked (checkbox: Raven.Types.Widget) =
        checkbox.IsCurrent && R.Rcheckbox_is_checked checkbox.Value <> 0

    let sliderGetValue (slider: Raven.Types.Widget) =
        if slider.IsCurrent then R.Rslider_get_value slider.Value else 0.0f

    let sliderSetValue (slider: Raven.Types.Widget) (value: float32) =
        if slider.IsCurrent then R.Rslider_set_value(slider.Value, value)

    let spinBoxGetValue (spinBox: Raven.Types.Widget) =
        if spinBox.IsCurrent then R.Rspin_box_get_value spinBox.Value else 0.0

    let comboBoxGetText (comboBox: Raven.Types.Widget) =
        if comboBox.IsCurrent then Runtime.text (R.Rcombo_box_get_text comboBox.Value) else ""

    let comboBoxGetSelected (comboBox: Raven.Types.Widget) =
        if comboBox.IsCurrent then R.Rcombo_box_get_selected comboBox.Value else -1

    let textInputGetText (textInput: Raven.Types.Widget) =
        if textInput.IsCurrent then Runtime.text (R.Rtext_input_get_text textInput.Value) else ""

    let progressBarSetValue (progressBar: Raven.Types.Widget) (value: float32) =
        if progressBar.IsCurrent then R.Rprogress_bar_set_value(progressBar.Value, value)

    let tableGetCell (table: Raven.Types.Widget) (row: int) (column: int) =
        if table.IsCurrent then
            Runtime.text (R.Rtable_get_cell(table.Value, row, column))
        else ""

    let tableGetRowCount (table: Raven.Types.Widget) =
        if table.IsCurrent then R.Rtable_get_row_count table.Value else 0

    let tableGetSelected (table: Raven.Types.Widget) =
        if table.IsCurrent then R.Rtable_get_selected table.Value else -1

    let tableAddRow (table: Raven.Types.Widget) (cells: string option) =
        if table.IsCurrent then R.Rtable_add_row(table.Value, Option.toObj cells) else 0

    let treeViewGetSelectedItem (treeView: Raven.Types.Widget) : Raven.Types.Widget voption =
        if treeView.IsCurrent then
            let id = R.Rtree_view_get_selected_item treeView.Value
            if id = R.R_INVALID_ID then ValueNone
            else ValueSome (Raven.Types.Widget.FromRaw id)
        else ValueNone

    let treeItemGetText (item: Raven.Types.Widget) =
        if item.IsCurrent then Runtime.text (R.Rtree_item_get_text item.Value) else ""

    let datePickerGetText (datePicker: Raven.Types.Widget) =
        if datePicker.IsCurrent then Runtime.text (R.Rdate_picker_get_text datePicker.Value) else ""

    let colorPickerGetHex (picker: Raven.Types.Widget) =
        if picker.IsCurrent then Runtime.text (R.Rcolor_picker_get_hex picker.Value) else ""

    let colorPickerGetColor (picker: Raven.Types.Widget) : float32 * float32 * float32 * float32 =
        if picker.IsCurrent then
            let mutable r = 0.0f
            let mutable g = 0.0f
            let mutable b = 0.0f
            let mutable a = 0.0f
            R.Rcolor_picker_get_color(
                picker.Value,
                NativePtr.toNativeInt &&r,
                NativePtr.toNativeInt &&g,
                NativePtr.toNativeInt &&b,
                NativePtr.toNativeInt &&a)
            r, g, b, a
        else 0.0f, 0.0f, 0.0f, 0.0f

    let toastShow (toast: Raven.Types.Widget) (text: string) (seconds: float) =
        if toast.IsCurrent then R.Rtoast_show(toast.Value, text, seconds)

    let toastClear (toast: Raven.Types.Widget) =
        if toast.IsCurrent then R.Rtoast_clear toast.Value

module TextEditorImpl =
    let getText (editor: Raven.Types.Widget) =
        if editor.IsCurrent then Runtime.text (R.Rtext_editor_get_text editor.Value) else ""

    let setText (editor: Raven.Types.Widget) (text: string) =
        if editor.IsCurrent then R.Rtext_editor_set_text(editor.Value, text)

    let insertText (editor: Raven.Types.Widget) (text: string) =
        if editor.IsCurrent then R.Rtext_editor_insert_text(editor.Value, text)

    let getLength (editor: Raven.Types.Widget) =
        if editor.IsCurrent then R.Rtext_editor_get_length editor.Value else 0

    let getLineCount (editor: Raven.Types.Widget) =
        if editor.IsCurrent then R.Rtext_editor_get_line_count editor.Value else 0

module StyleImpl =
    let setDark (dark: bool) =
        R.Rtheme_set_dark(if dark then 1 else 0)

    let setMetric (metric: Raven.Types.Metric) (value: float32) =
        R.Rtheme_set_metric(enum<R.Metric> (int metric), value)

module ResourcesImpl =
    /// Loads a font file. Releases the font with fontDestroy.
    let fontCreateFromFile (path: string) : Result<Raven.Types.Font, RavenError> =
        let id = R.Rfont_create_from_file path
        if id = R.R_INVALID_ID then Error (Error.lastOr "Resources.fontCreateFromFile")
        else Ok (Raven.Types.Font.FromRaw id)

    let fontDestroy (font: Raven.Types.Font) =
        if font.IsCurrent then R.Rfont_destroy font.Value

    let textureDestroy (texture: Raven.Types.Texture) =
        if texture.IsCurrent then R.Rtexture_destroy texture.Value

    /// The name of the icon at [index], or None.
    let iconGetName (index: int) : string option =
        R.Ricon_get_name index |> Runtime.textOption

module DialogsImpl =
    /// A message box. Raven shows it and returns the button the user chose.
    /// `window` is None to use the first window of the application; `title`
    /// is None for the default title.
    let messageBox (window: Raven.Types.Window option) (title: string option)
            (text: string) (buttons: Raven.Types.MessageButtons) : Raven.Types.MessageResult =
        if (match window with Some value -> value.IsCurrent | None -> true) then
            R.Rmessage_box(
                (match window with Some value -> value.Value | None -> R.R_INVALID_ID),
                Option.toObj title,
                text,
                enum<R.MessageButtons> (int buttons))
            |> int
            |> enum<Raven.Types.MessageResult>
        else Unchecked.defaultof<Raven.Types.MessageResult>

module FileDialogsImpl =
    let private call (dialog: nativeint -> nativeint)
            (desc: Raven.Types.FileDialogDesc) : string option =
        Raven.Types.FileDialogDesc.withRaw desc (fun raw ->
            let mutable raw = raw
            dialog (NativePtr.toNativeInt &&raw) |> Runtime.textOption)

    /// Asks for files to open. Several paths are returned when the dialog
    /// allows them; the strings are copied before the next dialog.
    let openFile (desc: Raven.Types.FileDialogDesc) : string list =
        Raven.Types.FileDialogDesc.withRaw desc (fun raw ->
            let mutable raw = raw
            let first = R.Rfile_dialog_open(NativePtr.toNativeInt &&raw)
            if first = 0n then []
            else
                let count = R.Rfile_dialog_get_result_count()
                if count <= 0 then [Runtime.text first]
                else
                    [ for index in 0 .. count - 1 ->
                        R.Rfile_dialog_get_result index |> Runtime.text ])

    /// Asks where to save a file; None when the user cancelled.
    let saveFile (desc: Raven.Types.FileDialogDesc) : string option =
        call R.Rfile_dialog_save desc

    /// Asks for a folder; None when the user cancelled.
    let selectFolder (desc: Raven.Types.FileDialogDesc) : string option =
        call R.Rfile_dialog_select_folder desc

module DeviceFilesImpl =
    open System.Threading.Tasks

    /// The native structure and the UTF-8 copies its fields point at. The
    /// async requests keep it alive until their callback fires or
    /// Core.shutdown disposes the active set; Dispose frees everything.
    [<Sealed>]
    type internal PinnedFileDialog(desc: Raven.Types.FileDialogDesc) as this =
        // Every pin not disposed yet is rooted here so shutdown can free the
        // requests whose callback never fires. The lock is shared with the
        // callbacks and shutdown, which may run on different threads.
        static let active = HashSet<PinnedFileDialog>()
        static let activeLock = obj()

        let strings = ResizeArray<nativeint>()
        let mutable raw = R.FileDialogDesc()
        let mutable filters : GCHandle option = None
        let mutable structure : GCHandle option = None

        // Runtime.withUtf8 frees its copy when the call returns. These copies
        // must live until the callback, so they are allocated explicitly and
        // freed by Dispose.
        let pin (text: string) =
            if isNull text then 0n
            else
                let pointer = Marshal.StringToCoTaskMemUTF8 text
                strings.Add pointer
                pointer

        let pinOption (text: string option) =
            match text with
            | Some text -> pin text
            | None -> 0n

        do
            raw.parent <-
                (match desc.Parent with
                 | Some window when window.IsCurrent -> window.Value
                 | Some _ | None -> R.R_INVALID_ID)
            raw.title <- pinOption desc.Title
            raw.directory <- pinOption desc.Directory
            raw.file_name <- pinOption desc.FileName
            raw.default_extension <- pinOption desc.DefaultExtension
            raw.flags <- uint32 (int desc.Flags)
            match desc.Filters with
            | [] -> raw.filters <- 0n
            | list ->
                let array = Array.zeroCreate<R.FileFilter> list.Length
                list |> List.iteri (fun index filter ->
                    array[index].name <- pin filter.Name
                    array[index].patterns <- pin filter.Patterns)
                let handle = GCHandle.Alloc(array, GCHandleType.Pinned)
                filters <- Some handle
                raw.filters <- handle.AddrOfPinnedObject()
                raw.filter_count <- array.Length
            lock activeLock (fun () -> active.Add this |> ignore)

        /// Test hook: the pins that have not been disposed yet.
        static member internal ActiveCount() =
            lock activeLock (fun () -> active.Count)

        /// Frees every pin still active. Runs after Rshutdown, so it must not
        /// call Raven APIs; only managed memory and task allocator pointers.
        static member internal DisposeAll() =
            let pending =
                lock activeLock (fun () ->
                    let pins = Seq.toArray active
                    active.Clear()
                    pins)
            for pin in pending do
                try (pin :> IDisposable).Dispose()
                with error ->
                    // One bad pin must not keep the others alive.
                    Console.Error.WriteLine(
                        sprintf "raven: file dialog shutdown: %s" error.Message)

        member _.Pointer =
            match structure with
            | Some handle -> handle.AddrOfPinnedObject()
            | None ->
                let handle = GCHandle.Alloc(raw, GCHandleType.Pinned)
                structure <- Some handle
                handle.AddrOfPinnedObject()

        interface IDisposable with
            member _.Dispose() =
                // The lock makes repeated disposal safe across the callback
                // and shutdown cleanup threads: the second call sees the
                // handles freed and an empty string list.
                lock activeLock (fun () ->
                    active.Remove this |> ignore
                    match filters with
                    | Some handle ->
                        filters <- None
                        handle.Free()
                    | None -> ()
                    match structure with
                    | Some handle ->
                        structure <- None
                        handle.Free()
                    | None -> ()
                    for pointer in strings do Marshal.FreeCoTaskMem pointer
                    strings.Clear())

    // Shutdown runs this after Rshutdown; freeing the pins never calls Raven.
    do Runtime.addCleanup (fun () -> PinnedFileDialog.DisposeAll())

    /// Test hook: the pins retained for requests Raven has not answered yet.
    let internal activeRequestCount () = PinnedFileDialog.ActiveCount()

    let private copyPicked (files: nativeint) (count: int) : Raven.Types.PickedFile list =
        if files = 0n || count <= 0 then []
        else
            [ for index in 0 .. count - 1 ->
                let raw =
                    Marshal.PtrToStructure<R.PickedFile>(
                        files + nativeint (index * sizeof<R.PickedFile>))
                { Path = Runtime.textOption raw.path
                  Name = Runtime.text raw.name
                  MimeType = Runtime.textOption raw.mime_type
                  Size = raw.size
                  Width = raw.width
                  Height = raw.height } ]

    let private request (desc: Raven.Types.FileDialogDesc)
            (start: nativeint -> R.DeviceCallback -> unit)
            : Async<Raven.Types.PickedFile list * Raven.Types.DeviceResult> =
        async {
            let completion =
                TaskCompletionSource<Raven.Types.PickedFile list * Raven.Types.DeviceResult>(
                    TaskCreationOptions.RunContinuationsAsynchronously)
            let pins = PinnedFileDialog desc
            let mutable subscription : Subscription option = None
            let release () =
                match subscription with
                | Some value -> value.Dispose()
                | None -> ()
            let callback =
                R.DeviceCallback(fun result files count _ ->
                    Runtime.protect "device file request" (fun () ->
                        try
                            let picked = copyPicked files count
                            let outcome =
                                enum<Raven.Types.DeviceResult> (int result)
                            // Release the pins before the await resumes, so
                            // a completed request never counts as active.
                            release ()
                            completion.TrySetResult(picked, outcome) |> ignore
                        with error ->
                            release ()
                            completion.TrySetException error |> ignore))
            subscription <-
                Some (Subscription.Create(
                    box (callback, pins),
                    fun () -> (pins :> IDisposable).Dispose()))
            try start (pins.Pointer) callback
            with error ->
                release ()
                completion.TrySetException error |> ignore
            return! Async.AwaitTask completion.Task
        }

    let openFileAsync (desc: Raven.Types.FileDialogDesc)
            : Async<Raven.Types.PickedFile list * Raven.Types.DeviceResult> =
        request desc (fun raw callback ->
            R.Rfile_open_async(raw, callback, 0n))

    let saveFileAsync (desc: Raven.Types.FileDialogDesc) (data: byte[])
            : Async<Raven.Types.PickedFile list * Raven.Types.DeviceResult> =
        request desc (fun raw callback ->
            Runtime.withPinned data (fun pointer size ->
                R.Rfile_save_async(raw, pointer, size, callback, 0n)))

    let exportFileAsync (desc: Raven.Types.FileDialogDesc) (path: string)
            : Async<Raven.Types.PickedFile list * Raven.Types.DeviceResult> =
        request desc (fun raw callback ->
            R.Rfile_export_async(raw, path, callback, 0n))

    let selectFolderAsync (desc: Raven.Types.FileDialogDesc)
            : Async<Raven.Types.PickedFile list * Raven.Types.DeviceResult> =
        request desc (fun raw callback ->
            R.Rfile_select_folder_async(raw, callback, 0n))

module Action =
    let private bindings = Dictionary<string, R.ActionCallback * obj>()

    // Raction_bind and Raction_bind_with_parameters share one registry: only
    // the current entry of either dictionary owns the native binding.
    let private parameterBindings =
        Dictionary<string, R.ActionParametersCallback * obj>()

    // The handler of the actions no binding takes. Kept while installed so
    // Raven's delegate stays reachable; Core.shutdown drops it.
    let private defaultHandler : (R.ActionCallback * obj) option ref = ref None

    do
        Runtime.addCleanup (fun () ->
            bindings.Clear()
            parameterBindings.Clear()
            defaultHandler.Value <- None)

    type private Subscription(name: string, token: obj) =
        member _.Name = name

        interface IDisposable with
            member _.Dispose() =
                match bindings.TryGetValue name with
                | true, (_, current) when obj.ReferenceEquals(current, token) ->
                    bindings.Remove name |> ignore
                    R.Raction_unbind name
                | _ ->
                    match parameterBindings.TryGetValue name with
                    | true, (_, current) when obj.ReferenceEquals(current, token) ->
                        parameterBindings.Remove name |> ignore
                        R.Raction_unbind name
                    | _ -> ()

    /// Binds [name] to [handler], which receives the widget that fired the
    /// action and the action name. The sender has an invalid handle
    /// (Widget.isValid is false) when a script fires the action. Dispose the
    /// result to unbind it.
    let bind (name: string) (handler: Raven.Types.Widget -> string -> unit)
            : Result<IDisposable, RavenError> =
        if String.IsNullOrWhiteSpace name then
            Error (Error.lastOr "Action.bind")
        else begin
            let callback =
                R.ActionCallback(fun sender action _ ->
                    Runtime.protect ("action " + name) (fun () ->
                        handler (Raven.Types.Widget.FromRaw sender) (Runtime.text action)))
            let token = obj ()
            // The new binding replaces the parameter one natively; dropping
            // the entry makes its subscription stale.
            parameterBindings.Remove name |> ignore
            bindings[name] <- (callback, token)
            R.Raction_bind(name, callback, 0n)
            Ok (new Subscription(name, token) :> IDisposable)
        end

    let private bindParameters (what: string) (name: string) (signature: string)
            (handler: nativeint -> unit) : Result<IDisposable, RavenError> =
        if String.IsNullOrWhiteSpace name then
            Error (Error.lastOr what)
        else begin
            let callback =
                R.ActionParametersCallback(fun context _ ->
                    Runtime.protect (what + " " + name) (fun () ->
                        if R.Raction_get_argument_count context > 0 then
                            handler context))
            let token = obj ()
            match R.Raction_bind_with_parameters(name, signature, callback, 0n) with
            | 0 -> Error (Error.lastOr what)
            | _ ->
                bindings.Remove name |> ignore
                parameterBindings[name] <- (callback, token)
                Ok (new Subscription(name, token) :> IDisposable)
        end

    /// Binds [name] to [handler], which receives the first argument of the
    /// action as a number. Dispose the result to unbind it.
    let bindNumber (name: string) (handler: float -> unit)
            : Result<IDisposable, RavenError> =
        bindParameters "Action.bindNumber" name "(value: number)" (fun context ->
            handler (R.Raction_get_number(context, 0)))

    /// Binds [name] to [handler], which receives the first argument of the
    /// action as text. Dispose the result to unbind it.
    let bindText (name: string) (handler: string -> unit)
            : Result<IDisposable, RavenError> =
        bindParameters "Action.bindText" name "(value: string)" (fun context ->
            handler (Runtime.text (R.Raction_get_string(context, 0))))

    /// Binds [name] to [handler], which receives the first argument of the
    /// action as a boolean. Dispose the result to unbind it.
    let bindFlag (name: string) (handler: bool -> unit)
            : Result<IDisposable, RavenError> =
        bindParameters "Action.bindFlag" name "(value: bool)" (fun context ->
            handler (R.Raction_get_bool(context, 0) <> 0))

    /// Installs the handler of the actions no binding takes: it receives the
    /// widget that fired the action (an invalid handle when a script did) and
    /// the name. Raven does not call it for its built-in actions (app.quit,
    /// window.close, theme.*, ...). Dispose the result to clear it; a stale
    /// subscription leaves a newer handler installed.
    let setDefaultHandler (handler: Raven.Types.Widget -> string -> unit)
            : IDisposable =
        let callback =
            R.ActionCallback(fun sender action _ ->
                Runtime.protect "action default handler" (fun () ->
                    handler (Raven.Types.Widget.FromRaw sender) (Runtime.text action)))
        let token = obj ()
        defaultHandler.Value <- Some (callback, token)
        R.Raction_set_default_handler(callback, 0n)
        Subscription.Create(token, fun () ->
            match defaultHandler.Value with
            | Some (callback, current) when obj.ReferenceEquals(current, token) ->
                // Clear Raven's pointer before dropping the managed root,
                // and keep the delegate alive until the native call returns.
                R.Raction_set_default_handler(null, 0n)
                defaultHandler.Value <- None
                GC.KeepAlive callback
            | _ -> ()) :> IDisposable

    let fire (name: string) =
        R.Raction_fire(name, R.R_INVALID_ID)

    /// Removes the binding of [name], if any.
    let unbind (name: string) =
        bindings.Remove name |> ignore
        parameterBindings.Remove name |> ignore
        R.Raction_unbind name

    let fireFrom (sender: Raven.Types.Widget) (name: string) =
        if sender.IsCurrent then R.Raction_fire(name, sender.Value)

    let isBuiltin (name: string) =
        R.Raction_is_builtin name <> 0

    let setBuiltins (enabled: bool) =
        R.Raction_set_builtins(if enabled then 1 else 0)

module XmlImpl =
    let windowFromXml (xml: string) : Result<Raven.Types.Window, RavenError> =
        WindowImpl.createFromXml xml

    let windowFromXmlFile (path: string) : Result<Raven.Types.Window, RavenError> =
        WindowImpl.createFromXmlFile path

    let widgetFromXml (xml: string) : Result<Raven.Types.Widget, RavenError> =
        let size = unativeint (Text.Encoding.UTF8.GetByteCount xml)
        let id =
            Runtime.withUtf8 xml (fun pointer ->
                R.Rwidget_create_from_xml(pointer, size))
        if id = R.R_INVALID_ID then Error (Error.lastOr "Xml.widgetFromXml")
        else Ok (Raven.Types.Widget.FromRaw id)

    /// The window or widget a node became the last time the document was
    /// built, or ValueNone.
    let nodeGetWidget (node: Raven.Types.XmlNode) : Raven.Types.Target voption =
        if not node.IsCurrent then ValueNone
        else
            let id = R.Rxml_node_get_widget(node.Value)
            if id = R.R_INVALID_ID then ValueNone
            elif R.Rwindow_is_valid id <> 0 then
                ValueSome (Raven.Types.WindowTarget (Raven.Types.Window.FromRaw id))
            else
                ValueSome (Raven.Types.WidgetTarget (Raven.Types.Widget.FromRaw id))
