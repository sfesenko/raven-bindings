module WidgetFactory.Program

open System
open System.Diagnostics
open System.Globalization
open System.IO
open System.Text
open Raven
open Raven.Types

[<System.Diagnostics.DebuggerDisplay("{ToString()}")>]
type State =
    { mutable Window: Window voption
      mutable Ui: Ui voption
      mutable ProgressValue: float
      mutable ZoomValue: int
      mutable Recording: bool
      mutable Locked: bool
      mutable Previewing: bool
      mutable ToggleA: bool
      mutable ToggleB: bool }
    override this.ToString() =
        let flag value = if value then "true" else "false"
        "State { ProgressValue = " + this.ProgressValue.ToString()
        + "; ZoomValue = " + this.ZoomValue.ToString()
        + "; Recording = " + flag this.Recording
        + "; Locked = " + flag this.Locked
        + "; Previewing = " + flag this.Previewing
        + "; ToggleA = " + flag this.ToggleA
        + "; ToggleB = " + flag this.ToggleB
        + "; HasWindow = " + flag this.Window.IsSome
        + "; HasUi = " + flag this.Ui.IsSome + " }"

let private state =
    { Window = ValueNone
      Ui = ValueNone
      ProgressValue = 0.25
      ZoomValue = 50
      Recording = false
      Locked = false
      Previewing = false
      ToggleA = false
      ToggleB = false }

let private window () =
    match state.Window with
    | ValueSome window -> window
    | ValueNone -> failwith "the window is not created yet"

let private ui () =
    match state.Ui with
    | ValueSome ui -> ui
    | ValueNone -> failwith "the ui is not mounted yet"

let private page1Status () = (ui ()).Page1Status.Get()

let private bindAction name (handler: Widget -> string -> unit) =
    match Action.bind name handler with
    | Ok _ -> ()
    | Error error -> failwith ("cannot bind " + name + ": " + Error.toString error)

let private setErrorCallback (handler: string -> unit) =
    Error.setCallback(Some(fun error -> handler error.Detail))

let private setText (target: WidgetRef) message =
    Controls.labelSetText (target.Get()) message

let private notify message =
    Controls.toastShow ((ui ()).Toast.Get()) message 2.0

let private say (status: WidgetRef) message =
    setText status message
    notify message

let private sayWidget (target: Widget) message =
    Controls.labelSetText target message
    notify message

let private sayPage1 message = sayWidget (page1Status ()) message

let private onOff value = if value then "on" else "off"

let private oneDecimal (value: float) =
    value.ToString("0.0", CultureInfo.InvariantCulture)

let private nowMs () =
    float (Stopwatch.GetTimestamp()) * 1000.0 / float Stopwatch.Frequency

let private percentile (values: ResizeArray<float>) p =
    if values.Count = 0 then
        0.0
    else
        let sorted = values.ToArray()
        Array.sortInPlace sorted
        let index = int (Math.Ceiling(p / 100.0 * float sorted.Length)) - 1
        let index = max 0 (min (sorted.Length - 1) index)
        sorted[index]

let private maxValue (values: ResizeArray<float>) =
    let mutable result = 0.0
    for value in values do
        if value > result then result <- value
    result

let private activateContainingTab (widget: Widget) =
    let rec walk (child: Widget) =
        match Widget.parent child with
        | ValueSome parent ->
            if Widget.getType parent = WidgetType.TabView then
                let count = Layout.tabViewGetTabCount parent
                let rec find index =
                    if index < count then
                        match Layout.tabViewGetTab parent index with
                        | ValueSome tab when Widget.equal tab child ->
                            Layout.tabViewSetActive parent index
                            true
                        | _ ->
                            find (index + 1)
                    else
                        false
                if not (find 0) then walk parent
            else
                walk parent
        | ValueNone -> ()
    walk widget

let private page1RecordAction (_sender: Widget) (_action: string) =
    state.Recording <- not state.Recording
    Controls.buttonSetText ((ui ()).Page1Record.Get()) (if state.Recording then "Stop" else "Record")
    sayPage1 (if state.Recording then "Recording..." else "Recording stopped.")

let private page1LockAction (_sender: Widget) (_action: string) =
    state.Locked <- not state.Locked
    Controls.buttonSetText ((ui ()).Page1Lock.Get()) (if state.Locked then "Unlock" else "Lock")

    for target in [ (ui ()).Page1First; (ui ()).Page1Last; (ui ()).Page1Address ] do
        Widget.setEnabled (target.Get()) (not state.Locked)

    sayPage1 (if state.Locked then "Identity form locked." else "Identity form unlocked.")

let private page1OpenAction (_sender: Widget) (_action: string) =
    let selected = Controls.comboBoxGetSelected ((ui ()).Page1Open.Get())
    let choice = Controls.comboBoxGetText ((ui ()).Page1Open.Get())
    sayPage1 $"Open menu: {choice} ({selected})"

let private page1FormAction (_sender: Widget) (_action: string) =
    let first = Controls.textInputGetText ((ui ()).Page1First.Get())
    let last = Controls.textInputGetText ((ui ()).Page1Last.Get())
    let address = Controls.textInputGetText ((ui ()).Page1Address.Get())

    setText (ui ()).Page1FormStatus $"First: {first}  Last: {last}  Address: {address}"

    if first <> "" || last <> "" || address <> "" then
        notify $"Form changed: {first} {last}"

let private page1TreeAction (_sender: Widget) (_action: string) =
    match Controls.treeViewGetSelectedItem ((ui ()).Page1Tree.Get()) with
    | ValueSome item ->
        sayPage1 $"Selected: {Controls.treeItemGetText item}"
    | ValueNone -> ()

let private page1PeopleAction (_sender: Widget) (_action: string) =
    let table = (ui ()).Page1People.Get()
    let row = Controls.tableGetSelected table

    if row >= 0 then
        let name = Controls.tableGetCell table row 0
        let age = Controls.tableGetCell table row 1
        sayPage1 $"Person: {name}, age {age}"
    else
        sayPage1 "No person selected."

let private page1ColorAction (_sender: Widget) (_action: string) =
    let picker = (ui ()).Page1Color.Get()
    let r, g, b, a = Controls.colorPickerGetColor picker
    Widget.setColor ((ui ()).Page1Preview.Get()) ColorRole.Panel
        { R = r; G = g; B = b; A = a }
    let hex = Controls.colorPickerGetHex picker
    sayPage1 $"Color: {hex}"

let private page1TabsAction (sender: Widget) (_action: string) =
    sayPage1 $"Tab {Layout.tabViewGetActive sender + 1} of the left strip."

let private page2ZoomInAction (_sender: Widget) (_action: string) =
    state.ZoomValue <- min 200 (state.ZoomValue + 10)
    setText (ui ()).Page2Zoom (string state.ZoomValue)
    say (ui ()).Page2Status ("Zoom: " + string state.ZoomValue + "%")

let private page2ZoomOutAction (_sender: Widget) (_action: string) =
    state.ZoomValue <- max 10 (state.ZoomValue - 10)
    setText (ui ()).Page2Zoom (string state.ZoomValue)
    say (ui ()).Page2Status ("Zoom: " + string state.ZoomValue + "%")

let private page2TreeAction (_sender: Widget) (_action: string) =
    match Controls.treeViewGetSelectedItem ((ui ()).Page2Languages.Get()) with
    | ValueSome item ->
        say (ui ()).Page2Status $"Language: {Controls.treeItemGetText item}"
    | ValueNone -> ()

let private page2DateAction (_sender: Widget) (_action: string) =
    let date = Controls.datePickerGetText ((ui ()).Page2Date.Get())
    say (ui ()).Page2Status $"Date: {date}"

let private syncPreview () =
    let source = TextEditor.getText ((ui ()).Page2Text.Get())
    Controls.labelSetText ((ui ()).Page2Preview.Get()) source

let private page2TextAction (sender: Widget) (_action: string) =
    syncPreview ()

    let length = TextEditor.getLength sender
    let lines = TextEditor.getLineCount sender
    setText (ui ()).Page2Status $"Markdown: {length} bytes, {lines} lines"

let private page2PreviewAction (_sender: Widget) (_action: string) =
    state.Previewing <- not state.Previewing

    Widget.setVisibility
        ((ui ()).Page2Text.Get())
        (if state.Previewing then Visibility.Collapsed else Visibility.Visible)

    Widget.setVisibility
        ((ui ()).Page2PreviewScroll.Get())
        (if state.Previewing then Visibility.Visible else Visibility.Collapsed)

    Controls.buttonSetText
        ((ui ()).Page2PreviewButton.Get())
        (if state.Previewing then "Edit" else "Preview")

    if state.Previewing then
        syncPreview ()
        setText (ui ()).Page2Status "Markdown preview"
    else
        setText (ui ()).Page2Status "Markdown editor"

let private page2RowAction (sender: Widget) (_action: string) =
    let message =
        if Widget.equal sender ((ui ()).Page2RowSwitch.Get()) then
            $"Row 1 switch: {onOff (Controls.checkboxIsChecked sender)}"
        elif Widget.equal sender ((ui ()).Page2RowSlider.Get()) then
            $"Row 2 slider: {oneDecimal (float (Controls.sliderGetValue sender))}"
        elif Widget.equal sender ((ui ()).Page2RowSpin.Get()) then
            $"Row 4 spin: {oneDecimal (Controls.spinBoxGetValue sender)}"
        elif Widget.equal sender ((ui ()).Page2RowColor.Get()) then
            $"Row 5 color: {Controls.colorPickerGetHex sender}"
        elif Widget.equal sender ((ui ()).Page2RowCheck.Get()) then
            $"Row 6 checkbox: {onOff (Controls.checkboxIsChecked sender)}"
        else
            "Row changed."

    say (ui ()).Page2Status message

let private page2MenuAction (_sender: Widget) action =
    say (ui ()).Page2Status $"Menu action: {action}"

let private page2ButtonAction (_sender: Widget) action =
    say (ui ()).Page2Status $"Button action: {action}"

let private page2TabsAction (sender: Widget) (_action: string) =
    say (ui ()).Page2Status $"Tab {Layout.tabViewGetActive sender + 1} selected."

let private page3TextAction (sender: Widget) (_action: string) =
    say (ui ()).InputStatus $"Entry: {Controls.textInputGetText sender}"

let private page3ComboAction (sender: Widget) (_action: string) =
    let selected = Controls.comboBoxGetSelected sender
    say (ui ()).InputStatus $"Combo: {Controls.comboBoxGetText sender} ({selected})"

let private page3ToggleAction (sender: Widget) (_action: string) =
    if Widget.equal sender ((ui ()).Page3ToggleA.Get()) then
        state.ToggleA <- not state.ToggleA
        Controls.buttonSetStyle sender (if state.ToggleA then ButtonStyle.Primary else ButtonStyle.Flat)
        say (ui ()).InputStatus $"Toggle button: {onOff state.ToggleA}"
    elif Widget.equal sender ((ui ()).Page3ToggleB.Get()) then
        state.ToggleB <- not state.ToggleB
        Controls.buttonSetStyle sender (if state.ToggleB then ButtonStyle.Primary else ButtonStyle.Flat)
        say (ui ()).InputStatus $"Toggle button: {onOff state.ToggleB}"

let private page3CheckAction (sender: Widget) (_action: string) =
    let label = Controls.checkboxGetText sender
    let value = onOff (Controls.checkboxIsChecked sender)
    say (ui ()).InputStatus $"Choice \"{label}\": {value}"

let private page3SliderAction (sender: Widget) (_action: string) =
    say (ui ()).InputStatus $"Slider: {oneDecimal (float (Controls.sliderGetValue sender))}"

let private page3SpinAction (sender: Widget) (_action: string) =
    say (ui ()).InputStatus $"Spin: {oneDecimal (Controls.spinBoxGetValue sender)}"

let private page3ColorAction (sender: Widget) (_action: string) =
    say (ui ()).InputStatus $"Color: {Controls.colorPickerGetHex sender}"

let private page3PeopleAction (_sender: Widget) (_action: string) =
    let table = (ui ()).Page3People.Get()
    let row = Controls.tableGetSelected table

    if row >= 0 then
        let name = Controls.tableGetCell table row 2
        say (ui ()).InputStatus $"Row: {name}"
    else
        say (ui ()).InputStatus "No table row selected."

let private page3TabsAction (sender: Widget) (_action: string) =
    say (ui ()).InputStatus $"Bottom tab {Layout.tabViewGetActive sender + 1} selected."

let private page3ButtonAction (_sender: Widget) action =
    say (ui ()).InputStatus $"Button action: {action}"

let mutable private benchActionLen = 0

let private benchActionAction (_sender: Widget) (action: string) =
    benchActionLen <- benchActionLen + action.Length

let private progressAdvanceAction (_sender: Widget) (action: string) =
    if action = "progress.advance" then
        state.ProgressValue <- state.ProgressValue + 0.1

        if state.ProgressValue > 1.0 then
            state.ProgressValue <- 0.0

        Controls.progressBarSetValue ((ui ()).Progress.Get()) (float32 state.ProgressValue)
        let percent = (state.ProgressValue * 100.0).ToString("0", CultureInfo.InvariantCulture)
        setText (ui ()).ProgressStatus (percent + "%")
        notify ("Progress: " + percent + "%")

let private dockAction (_sender: Widget) action =
    setText (ui ()).DockStatus $"Dock action fired at {action}"
    notify "Dock action fired"

let private quitApp (_sender: Widget) (_action: string) = Core.quit 0

let private startRaven test =
    let desc =
        { Core.defaultInitDesc with
            Backend = if test then Backend.Null else Backend.Default
            Headless = test }
    match Core.init desc with
    | Ok () -> true
    | Error error ->
        Console.Error.WriteLine($"cannot start Raven: {Error.toString error}")
        false

let private configureRaven () =
    setErrorCallback (fun detail -> Console.Error.WriteLine($"raven: {detail}"))
    Style.setDark true
    Style.setMetric Metric.FontSize 18.0f
    Style.setMetric Metric.RowHeight 30.0f
    Style.setMetric Metric.ControlHeight 34.0f
    Style.setMetric Metric.CheckSize 18.0f
    Style.setMetric Metric.PaddingX 12.0f
    Style.setMetric Metric.PaddingY 8.0f

let private loadWindow () =
    let path = Path.Combine(AppContext.BaseDirectory, "ui.xml")

    match Window.createFromXmlFile path with
    | Error error -> failwith $"cannot create window from {path}: {Error.toString error}"
    | Ok window ->
        state.Window <- ValueSome window

        match Ui.mount window with
        | Ok mounted -> state.Ui <- ValueSome mounted
        | Error missing ->
            failwith ("ui.xml is missing: " + String.concat ", " missing)

        Window.setContinuousRedraw window false

let private bindActions () =
    bindAction "page1.record" page1RecordAction
    bindAction "page1.lock" page1LockAction
    bindAction "page1.open" page1OpenAction
    bindAction "page1.form" page1FormAction
    bindAction "page1.tree" page1TreeAction
    bindAction "page1.people" page1PeopleAction
    bindAction "page1.color" page1ColorAction
    bindAction "page1.tabs" page1TabsAction

    bindAction "page2.zoom.in" page2ZoomInAction
    bindAction "page2.zoom.out" page2ZoomOutAction
    bindAction "page2.tree" page2TreeAction
    bindAction "page2.date" page2DateAction
    bindAction "page2.text" page2TextAction
    bindAction "page2.preview" page2PreviewAction
    bindAction "page2.row" page2RowAction
    bindAction "page2.menu" page2MenuAction
    bindAction "page2.button" page2ButtonAction
    bindAction "page2.tabs" page2TabsAction

    bindAction "page3.text" page3TextAction
    bindAction "page3.combo" page3ComboAction
    bindAction "page3.toggle" page3ToggleAction
    bindAction "page3.check" page3CheckAction
    bindAction "page3.slider" page3SliderAction
    bindAction "page3.spin" page3SpinAction
    bindAction "page3.color" page3ColorAction
    bindAction "page3.people" page3PeopleAction
    bindAction "page3.tabs" page3TabsAction
    bindAction "page3.button" page3ButtonAction

    bindAction "bench.action" benchActionAction
    bindAction "progress.advance" progressAdvanceAction
    bindAction "dock.action" dockAction
    bindAction "quit" quitApp

let private expectWidgetLabel name (target: Widget) expected =
    let actual = Controls.labelGetText target

    if actual <> expected then
        failwith $"{name}: expected {expected}, got {actual}"

let private expectLabel (target: WidgetRef) expected =
    expectWidgetLabel target.Name (target.Get()) expected

let private expectPage1Status expected =
    expectWidgetLabel "page1.status" (page1Status ()) expected

let private runHeadlessTest () =
    Core.drawFrame () |> ignore

    Action.fireFrom ((ui ()).Page1Record.Get()) "page1.record"
    expectPage1Status "Recording..."

    Action.fireFrom ((ui ()).Page1Color.Get()) "page1.color"
    let colorStatus = Controls.labelGetText (page1Status ())

    if not (colorStatus.StartsWith("Color: ", StringComparison.Ordinal)) then
        failwith $"the color action did not run (status: {colorStatus})"

    Action.fireFrom ((ui ()).Page1Lock.Get()) "page1.lock"
    expectPage1Status "Identity form locked."

    if Widget.isEnabled ((ui ()).Page1First.Get()) then
        failwith "the identity form stayed enabled after Lock"

    Action.fireFrom ((ui ()).Page1Open.Get()) "page1.open"
    expectPage1Status "Open menu: Open (0)"

    Action.fire "dock.action"
    expectLabel (ui ()).DockStatus "Dock action fired at dock.action"

    Action.fireFrom ((ui ()).Page2PreviewButton.Get()) "page2.preview"
    expectLabel (ui ()).Page2Status "Markdown preview"

    Action.fire "progress.advance"
    expectLabel (ui ()).ProgressStatus "35%"

    Action.fireFrom ((ui ()).Page3ToggleA.Get()) "page3.toggle"
    expectLabel (ui ()).InputStatus "Toggle button: on"

    Action.fireFrom ((ui ()).Page3SpinA.Get()) "page3.spin"
    expectLabel (ui ()).InputStatus "Spin: 50.0"

    Action.fireFrom ((ui ()).Page2RowSpin.Get()) "page2.row"
    expectLabel (ui ()).Page2Status "Row 4 spin: 50.0"

    Console.WriteLine("widget factory: ok")

[<EntryPoint>]
let main argv =
    let test = Array.contains "--test" argv
    let bench = Array.contains "--bench" argv

    let overallSw = Stopwatch.StartNew()

    if not (startRaven (test || bench)) then
        1
    else
        let exitCode =
            try
                configureRaven ()
                let xmlSw = Stopwatch.StartNew()
                loadWindow ()
                xmlSw.Stop()
                Controls.progressBarSetValue ((ui ()).Progress.Get()) (float32 state.ProgressValue)
                syncPreview ()
                bindActions ()

                if bench then
                    Core.drawFrame () |> ignore
                    let variant =
                        match Environment.GetEnvironmentVariable("BENCH_VARIANT") with
                        | null
                        | "" -> "shared"
                        | value -> value
                    let readyMs = overallSw.Elapsed.TotalMilliseconds
                    let xmlLoadMs = xmlSw.Elapsed.TotalMilliseconds

                    // Warm the JIT only. The AOT row runs the same code with no
                    // JIT to warm.
                    if variant = "jit" then
                        let warmStatus = page1Status ()
                        let warmSlider = (ui ()).Page3SliderA.Get()
                        let warmPeople = (ui ()).Page1People.Get()
                        for _ in 0 .. 29999 do
                            Controls.labelSetText warmStatus "warm"
                            Controls.labelGetText warmStatus |> ignore
                            Controls.sliderSetValue warmSlider 0.5f
                            Controls.sliderGetValue warmSlider |> ignore
                            WidgetRef(window (), "page1.status").TryGet() |> ignore
                        for _ in 0 .. 999 do
                            Controls.tableGetCell warmPeople 0 0 |> ignore
                            Action.fire "bench.action"
                        for _ in 0 .. 99 do
                            Action.fire "progress.advance"
                        Controls.toastClear ((ui ()).Toast.Get())
                        for _ in 0 .. 49 do
                            Core.drawFrame () |> ignore

                    benchActionLen <- 0
                    Window.setContinuousRedraw (window ()) true

                    let memStart = Core.memoryStats ()
                    let gcStart = GC.GetAllocatedBytesForCurrentThread()

                    let statusWidget = page1Status ()

                    let textSetSw = Stopwatch.StartNew()
                    for i in 0 .. 99999 do
                        Controls.labelSetText statusWidget ("bench " + string i)
                    textSetSw.Stop()
                    let textSetMs = textSetSw.Elapsed.TotalMilliseconds

                    let textGetSw = Stopwatch.StartNew()
                    let mutable textLen = 0
                    for _ in 0 .. 99999 do
                        let value = Controls.labelGetText statusWidget
                        textLen <- textLen + value.Length
                    textGetSw.Stop()
                    let textGetMs = textGetSw.Elapsed.TotalMilliseconds

                    let textSw = Stopwatch.StartNew()
                    for i in 0 .. 99999 do
                        Controls.labelSetText statusWidget ("bench " + string i)
                        let value = Controls.labelGetText statusWidget
                        textLen <- textLen + value.Length
                    textSw.Stop()
                    let textMs = textSw.Elapsed.TotalMilliseconds

                    let largeTexts = Array.init 16 (fun i -> String(char (int 'a' + i), 4096))
                    let textLargeSetSw = Stopwatch.StartNew()
                    for i in 0 .. 9999 do
                        Controls.labelSetText statusWidget largeTexts[i % 16]
                    textLargeSetSw.Stop()
                    let textLargeSetMs = textLargeSetSw.Elapsed.TotalMilliseconds

                    let textLargeGetSw = Stopwatch.StartNew()
                    let mutable largeLen = 0
                    for _ in 0 .. 9999 do
                        let value = Controls.labelGetText statusWidget
                        largeLen <- largeLen + value.Length
                    textLargeGetSw.Stop()
                    let textLargeGetMs = textLargeGetSw.Elapsed.TotalMilliseconds

                    let findSw = Stopwatch.StartNew()
                    let mutable findOk = 0
                    for _ in 0 .. 99999 do
                        if (WidgetRef(window (), "page1.status").TryGet()).IsSome then
                            findOk <- findOk + 1
                    findSw.Stop()
                    let findMs = findSw.Elapsed.TotalMilliseconds

                    let sliderSw = Stopwatch.StartNew()
                    let sliderWidget = (ui ()).Page3SliderA.Get()
                    for i in 0 .. 99999 do
                        Controls.sliderSetValue sliderWidget (float32 (i % 100) / 100.0f)
                        Controls.sliderGetValue sliderWidget |> ignore
                    sliderSw.Stop()
                    let sliderMs = sliderSw.Elapsed.TotalMilliseconds

                    let peopleWidget = (ui ()).Page1People.Get()
                    let rows = Controls.tableGetRowCount peopleWidget
                    let tableReadSw = Stopwatch.StartNew()
                    let mutable tableLen = 0
                    for i in 0 .. 9999 do
                        if rows > 0 then
                            let cell = Controls.tableGetCell peopleWidget (i % rows) 0
                            tableLen <- tableLen + cell.Length
                    tableReadSw.Stop()
                    let tableReadMs = tableReadSw.Elapsed.TotalMilliseconds

                    let tablePopSw = Stopwatch.StartNew()
                    for i in 0 .. 4999 do
                        Controls.tableAddRow peopleWidget (Some (string i + "|bench|row|" + string i)) |> ignore
                    tablePopSw.Stop()
                    let tablePopMs = tablePopSw.Elapsed.TotalMilliseconds

                    let labelFrameTimes = ResizeArray<float>()
                    for i in 0 .. 199 do
                        let t = nowMs ()
                        Controls.labelSetText statusWidget ("frame " + string i)
                        Core.drawFrame () |> ignore
                        labelFrameTimes.Add(nowMs () - t)

                    let frameTimes = ResizeArray<float>()
                    let layoutTimes = ResizeArray<float>()
                    let paintTimes = ResizeArray<float>()
                    let renderTimes = ResizeArray<float>()
                    let mutable frameStats = Window.frameStats (window ())
                    let frameSw = Stopwatch.StartNew()
                    for _ in 0 .. 499 do
                        let t = nowMs ()
                        Core.drawFrame () |> ignore
                        frameTimes.Add(nowMs () - t)
                        frameStats <- Window.frameStats (window ())
                        layoutTimes.Add(frameStats.LayoutMs)
                        paintTimes.Add(frameStats.PaintMs)
                        renderTimes.Add(frameStats.RenderMs)
                    frameSw.Stop()
                    let frameMs = frameSw.Elapsed.TotalMilliseconds
                    let frameDrawCalls = frameStats.DrawCallCount
                    let frameWidgets = frameStats.WidgetCount

                    let lifecycleSw = Stopwatch.StartNew()
                    let mutable lifecycleCount = 0
                    for _ in 0 .. 9999 do
                        match Widget.create WidgetType.Label with
                        | Ok created ->
                            Widget.destroy created
                            lifecycleCount <- lifecycleCount + 1
                        | Error _ -> ()
                    lifecycleSw.Stop()
                    let widgetLifecycleMs = lifecycleSw.Elapsed.TotalMilliseconds

                    let editor = (ui ()).Page2Text.Get()
                    let editorFrameTimes = ResizeArray<float>()
                    let editorFrame50kTimes = ResizeArray<float>()
                    Action.unbind "page2.text"
                    activateContainingTab editor
                    Core.drawFrame () |> ignore

                    TextEditor.setText editor ""
                    Core.drawFrame () |> ignore
                    let appendSw = Stopwatch.StartNew()
                    for _ in 0 .. 9999 do
                        TextEditor.insertText editor "token "
                    appendSw.Stop()
                    let editorAppendMs = appendSw.Elapsed.TotalMilliseconds
                    let editorAppendLen = TextEditor.getLength editor

                    TextEditor.setText editor ""
                    Core.drawFrame () |> ignore
                    for _ in 0 .. 199 do
                        let t = nowMs ()
                        TextEditor.insertText editor "token "
                        Core.drawFrame () |> ignore
                        editorFrameTimes.Add(nowMs () - t)
                    let editorFrameLen = TextEditor.getLength editor

                    let preload = String('y', 51200)
                    TextEditor.setText editor preload
                    Core.drawFrame () |> ignore
                    let append50kSw = Stopwatch.StartNew()
                    for _ in 0 .. 9999 do
                        TextEditor.insertText editor "token "
                    append50kSw.Stop()
                    let editorAppend50kMs = append50kSw.Elapsed.TotalMilliseconds
                    let editorAppend50kLen = TextEditor.getLength editor

                    TextEditor.setText editor preload
                    Core.drawFrame () |> ignore
                    for _ in 0 .. 199 do
                        let t = nowMs ()
                        TextEditor.insertText editor "token "
                        Core.drawFrame () |> ignore
                        editorFrame50kTimes.Add(nowMs () - t)
                    let editorFrame50kLen = TextEditor.getLength editor

                    benchActionLen <- 0
                    let cbActionSw = Stopwatch.StartNew()
                    for _ in 0 .. 4999 do
                        Action.fire "bench.action"
                    cbActionSw.Stop()
                    let cbActionMs = cbActionSw.Elapsed.TotalMilliseconds

                    let cbSw = Stopwatch.StartNew()
                    for _ in 0 .. 4999 do
                        Action.fire "progress.advance"
                    cbSw.Stop()
                    let cbMs = cbSw.Elapsed.TotalMilliseconds

                    let memEnd = Core.memoryStats ()
                    let gcAllocBytes = GC.GetAllocatedBytesForCurrentThread() - gcStart

                    let json = StringBuilder()
                    json.Append("bench: {\"impl\":\"fsharp\",\"variant\":\"").Append(variant).Append("\"") |> ignore
                    let add (name: string) (value: string) =
                        json.Append(",\"").Append(name).Append("\":").Append(value) |> ignore
                    let addF3 name (value: float) =
                        add name (value.ToString("F3", CultureInfo.InvariantCulture))
                    let addF6 name (value: float) =
                        add name (value.ToString("F6", CultureInfo.InvariantCulture))
                    let addInt name (value: int) =
                        add name (value.ToString(CultureInfo.InvariantCulture))
                    let addInt64 name (value: int64) =
                        add name (value.ToString(CultureInfo.InvariantCulture))

                    addF3 "startup_ms" readyMs
                    addF3 "xml_load_ms" xmlLoadMs
                    addInt "text_len" textLen
                    addF3 "text_set_ms" textSetMs
                    addF3 "text_get_ms" textGetMs
                    addF3 "text_roundtrip_ms" textMs
                    addInt "large_len" largeLen
                    addF3 "text_large_set_ms" textLargeSetMs
                    addF3 "text_large_get_ms" textLargeGetMs
                    addF3 "slider_roundtrip_ms" sliderMs
                    addInt "find_ok" findOk
                    addF3 "widget_find_ms" findMs
                    addInt "table_len" tableLen
                    addF3 "table_read_ms" tableReadMs
                    addF3 "table_populate_ms" tablePopMs
                    addF3 "frame_render_ms" frameMs
                    addF6 "frame_p50_ms" (percentile frameTimes 50.0)
                    addF6 "frame_p95_ms" (percentile frameTimes 95.0)
                    addF6 "frame_p99_ms" (percentile frameTimes 99.0)
                    addF6 "frame_max_ms" (maxValue frameTimes)
                    addF6 "frame_layout_p95_ms" (percentile layoutTimes 95.0)
                    addF6 "frame_paint_p95_ms" (percentile paintTimes 95.0)
                    addF6 "frame_render_p95_ms" (percentile renderTimes 95.0)
                    addInt "frame_draw_calls" frameDrawCalls
                    addInt "frame_widgets" frameWidgets
                    addF6 "label_frame_p50_ms" (percentile labelFrameTimes 50.0)
                    addF6 "label_frame_p95_ms" (percentile labelFrameTimes 95.0)
                    addF6 "label_frame_p99_ms" (percentile labelFrameTimes 99.0)
                    addF3 "editor_append_ms" editorAppendMs
                    addInt "editor_append_len" editorAppendLen
                    addF6 "editor_frame_p50_ms" (percentile editorFrameTimes 50.0)
                    addF6 "editor_frame_p95_ms" (percentile editorFrameTimes 95.0)
                    addF6 "editor_frame_p99_ms" (percentile editorFrameTimes 99.0)
                    addInt "editor_frame_len" editorFrameLen
                    addF3 "editor_append_50k_ms" editorAppend50kMs
                    addInt "editor_append_50k_len" editorAppend50kLen
                    addF6 "editor_frame_50k_p50_ms" (percentile editorFrame50kTimes 50.0)
                    addF6 "editor_frame_50k_p95_ms" (percentile editorFrame50kTimes 95.0)
                    addF6 "editor_frame_50k_p99_ms" (percentile editorFrame50kTimes 99.0)
                    addInt "editor_frame_50k_len" editorFrame50kLen
                    addF3 "widget_lifecycle_ms" widgetLifecycleMs
                    addInt "widget_lifecycle_count" lifecycleCount
                    addF3 "callback_action_ms" cbActionMs
                    addInt "action_len" benchActionLen
                    addF3 "callback_storm_ms" cbMs
                    addInt64 "native_used_bytes" (int64 memEnd.UsedBytes)
                    addInt64 "native_peak_bytes" (int64 memEnd.PeakBytes)
                    addInt64 "native_total_allocations" (int64 memEnd.TotalAllocations)
                    addInt64 "gc_alloc_bytes" gcAllocBytes
                    json.Append("}") |> ignore
                    Console.WriteLine(json.ToString())
                    0
                elif test then
                    runHeadlessTest ()
                    0
                else
                    while Core.waitFrame -1.0 do
                        ()

                    0
            with error ->
                Console.Error.WriteLine($"widget factory: {error.Message}")
                1

        Core.shutdown ()
        exitCode
