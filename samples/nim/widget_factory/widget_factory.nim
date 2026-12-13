# A GTK-style "widget factory" for Raven, written in Nim.
#
#   RAVEN_LIB_DIR=/path/to/lib nim c --passL:-lX11 -r widget_factory.nim
#   RAVEN_LIB_DIR=/path/to/lib nim c --passL:-lX11 -r widget_factory.nim --test
#
import std/[algorithm, math, options, os, strutils, monotimes, times]
import raven_gui

const
  xmlFile = "ui.xml"
  benchToken = "token "

proc xmlPath(): string =
  ## The layout next to the executable, whichever directory it is run from.
  getAppDir() / xmlFile

proc percentile(values: seq[float], p: float): float =
  ## Nearest-rank percentile, with the index clamped to the sequence.
  if values.len == 0:
    return 0.0
  var sorted = values
  sorted.sort()
  var index = int(ceil(p / 100.0 * float(sorted.len))) - 1
  if index < 0:
    index = 0
  if index >= sorted.len:
    index = sorted.high
  sorted[index]

proc maxValue(values: seq[float]): float =
  for value in values:
    if value > result:
      result = value

proc msFloat(d: Duration): float =
  ## Sub-millisecond timing: Nim's inMilliseconds truncates to whole ms.
  float(inNanoseconds(d)) / 1_000_000.0

proc activateContainingTab(widget: Rid) =
  ## Make the tab holding `widget` active, so the widget is painted.
  var child = widget
  var parent = Rwidget_get_parent(child)
  while parent != R_INVALID_ID:
    if Rwidget_get_type(parent) == R_WIDGET_TAB_VIEW:
      let count = Rtab_view_get_tab_count(parent)
      for i in 0 ..< int(count):
        if Rtab_view_get_tab(parent, cint(i)) == child:
          Rtab_view_set_active(parent, cint(i))
          return
    child = parent
    parent = Rwidget_get_parent(child)

var
  window: Rid
  # page 1
  page1Status: Rid
  page1FormStatus: Rid
  page1Tree: Rid
  page1People: Rid
  page1Preview: Rid
  page1Color: Rid
  page1Open: Rid
  page1First: Rid
  page1Last: Rid
  page1Address: Rid
  page1Record: Rid
  page1Lock: Rid
  # page 2
  page2Status: Rid
  page2Zoom: Rid
  page2Tree: Rid
  page2Date: Rid
  page2Text: Rid
  page2Preview: Rid
  page2PreviewScroll: Rid
  page2PreviewButton: Rid
  page2RowSwitch: Rid
  page2RowSlider: Rid
  page2RowSpin: Rid
  page2RowColor: Rid
  page2RowCheck: Rid
  # page 3
  inputStatus: Rid
  page3SpinA: Rid
  page3SpinB: Rid
  page3SliderA: Rid
  page3SliderB: Rid
  page3ToggleA: Rid
  page3ToggleB: Rid
  page3People: Rid
  progress: Rid
  progressStatus: Rid
  # chrome
  toast: Rid
  dockStatus: Rid

  progressValue: float = 0.25
  benchActionLen: int = 0
  zoomValue: int = 50
  recording: bool = false
  locked: bool = false
  previewing: bool = false
  toggleA: bool = false
  toggleB: bool = false

proc setText(widget: Rid, text: string) =
  if widget != R_INVALID_ID:
    Rlabel_set_text(widget, cstring(text))

proc notify(text: string) =
  if toast != R_INVALID_ID:
    Rtoast_show(toast, cstring(text), 2.0)

proc say(status: Rid, text: string) =
  setText(status, text)
  notify(text)

proc page1RecordAction(sender: Rid, action: string) =
  if sender == page1Record:
    recording = not recording
    Rbutton_set_text(page1Record, cstring(if recording: "Stop" else: "Record"))
  say(page1Status, if recording: "Recording..." else: "Recording stopped.")

proc page1LockAction(sender: Rid, action: string) =
  locked = not locked
  Rbutton_set_text(page1Lock, cstring(if locked: "Unlock" else: "Lock"))
  for field in [page1First, page1Last, page1Address]:
    if field != R_INVALID_ID:
      Rwidget_set_enabled(field, cint(not locked))
  say(page1Status, if locked: "Identity form locked." else: "Identity form unlocked.")

proc page1OpenAction(sender: Rid, action: string) =
  let selected = Rcombo_box_get_selected(page1Open)
  say(page1Status, "Open menu: " & text(Rcombo_box_get_text(page1Open)) & " (" & $selected & ")")

proc page1FormAction(sender: Rid, action: string) =
  let first = text(Rtext_input_get_text(page1First))
  let last = text(Rtext_input_get_text(page1Last))
  let address = text(Rtext_input_get_text(page1Address))
  setText(page1FormStatus, "First: " & first & "  Last: " & last & "  Address: " & address)
  if first.len > 0 or last.len > 0 or address.len > 0:
    notify("Form changed: " & first & " " & last)

proc page1TreeAction(sender: Rid, action: string) =
  let item = Rtree_view_get_selected_item(page1Tree)
  if item != R_INVALID_ID:
    say(page1Status, "Selected: " & text(Rtree_item_get_text(item)))

proc page1PeopleAction(sender: Rid, action: string) =
  let row = Rtable_get_selected(page1People)
  if row >= 0:
    say(page1Status, "Person: " & text(Rtable_get_cell(page1People, row, 0)) &
      ", age " & text(Rtable_get_cell(page1People, row, 1)))
  else:
    say(page1Status, "No person selected.")

proc page1ColorAction(sender: Rid, action: string) =
  var r, g, b, a: cfloat
  Rcolor_picker_get_color(page1Color, addr r, addr g, addr b, addr a)
  if page1Preview != R_INVALID_ID:
    Rwidget_set_color(page1Preview, R_COLOR_PANEL, r, g, b, a)
  say(page1Status, "Color: " & text(Rcolor_picker_get_hex(page1Color)))

proc page1TabsAction(sender: Rid, action: string) =
  let tab = Rtab_view_get_active(sender)
  say(page1Status, "Tab " & $(tab + 1) & " of the left strip.")

proc page2ZoomInAction(sender: Rid, action: string) =
  zoomValue = min(200, zoomValue + 10)
  setText(page2Zoom, $zoomValue)
  say(page2Status, "Zoom: " & $zoomValue & "%")

proc page2ZoomOutAction(sender: Rid, action: string) =
  zoomValue = max(10, zoomValue - 10)
  setText(page2Zoom, $zoomValue)
  say(page2Status, "Zoom: " & $zoomValue & "%")

proc page2TreeAction(sender: Rid, action: string) =
  let item = Rtree_view_get_selected_item(page2Tree)
  if item != R_INVALID_ID:
    say(page2Status, "Language: " & text(Rtree_item_get_text(item)))

proc page2DateAction(sender: Rid, action: string) =
  say(page2Status, "Date: " & text(Rdate_picker_get_text(page2Date)))

proc syncPreview() =
  if page2Preview != R_INVALID_ID and page2Text != R_INVALID_ID:
    Rlabel_set_text(page2Preview, Rtext_editor_get_text(page2Text))

proc page2TextAction(sender: Rid, action: string) =
  syncPreview()
  let length = Rtext_editor_get_length(sender)
  setText(page2Status, "Markdown: " & $length & " bytes, " &
    $Rtext_editor_get_line_count(sender) & " lines")

proc page2PreviewAction(sender: Rid, action: string) =
  previewing = not previewing
  if page2Text != R_INVALID_ID:
    Rwidget_set_visibility(page2Text, if previewing: R_COLLAPSED else: R_VISIBLE)
  if page2PreviewScroll != R_INVALID_ID:
    Rwidget_set_visibility(page2PreviewScroll, if previewing: R_VISIBLE else: R_COLLAPSED)
  if page2PreviewButton != R_INVALID_ID:
    Rbutton_set_text(page2PreviewButton, cstring(if previewing: "Edit" else: "Preview"))
  if previewing:
    syncPreview()
    setText(page2Status, "Markdown preview")
  else:
    setText(page2Status, "Markdown editor")

proc page2RowAction(sender: Rid, action: string) =
  var message: string
  if sender == page2RowSwitch:
    message = "Row 1 switch: " & (if Rcheckbox_is_checked(page2RowSwitch) != 0: "on" else: "off")
  elif sender == page2RowSlider:
    message = "Row 2 slider: " & formatFloat(Rslider_get_value(page2RowSlider), ffDecimal, 1)
  elif sender == page2RowSpin:
    message = "Row 4 spin: " & formatFloat(Rspin_box_get_value(page2RowSpin), ffDecimal, 1)
  elif sender == page2RowColor:
    message = "Row 5 color: " & text(Rcolor_picker_get_hex(page2RowColor))
  elif sender == page2RowCheck:
    message = "Row 6 checkbox: " & (if Rcheckbox_is_checked(page2RowCheck) != 0: "on" else: "off")
  else:
    message = "Row changed."
  say(page2Status, message)

proc page2MenuAction(sender: Rid, action: string) =
  say(page2Status, "Menu action: " & action)

proc page2ButtonAction(sender: Rid, action: string) =
  say(page2Status, "Button action: " & action)

proc page2TabsAction(sender: Rid, action: string) =
  say(page2Status, "Tab " & $(Rtab_view_get_active(sender) + 1) & " selected.")

proc page3TextAction(sender: Rid, action: string) =
  say(inputStatus, "Entry: " & text(Rtext_input_get_text(sender)))

proc page3ComboAction(sender: Rid, action: string) =
  say(inputStatus, "Combo: " & text(Rcombo_box_get_text(sender)) &
    " (" & $Rcombo_box_get_selected(sender) & ")")

proc page3ToggleAction(sender: Rid, action: string) =
  var state: bool
  var widget: Rid
  if sender == page3ToggleA:
    toggleA = not toggleA
    state = toggleA
    widget = page3ToggleA
  elif sender == page3ToggleB:
    toggleB = not toggleB
    state = toggleB
    widget = page3ToggleB
  else:
    return
  Rbutton_set_style(widget, if state: R_BUTTON_PRIMARY else: R_BUTTON_FLAT)
  say(inputStatus, "Toggle button: " & (if state: "on" else: "off"))

proc page3CheckAction(sender: Rid, action: string) =
  let state = if Rcheckbox_is_checked(sender) != 0: "on" else: "off"
  say(inputStatus, "Choice \"" & text(Rcheckbox_get_text(sender)) & "\": " & state)

proc page3SliderAction(sender: Rid, action: string) =
  say(inputStatus, "Slider: " & formatFloat(Rslider_get_value(sender), ffDecimal, 1))

proc page3SpinAction(sender: Rid, action: string) =
  say(inputStatus, "Spin: " & formatFloat(Rspin_box_get_value(sender), ffDecimal, 1))

proc page3ColorAction(sender: Rid, action: string) =
  say(inputStatus, "Color: " & text(Rcolor_picker_get_hex(sender)))

proc page3PeopleAction(sender: Rid, action: string) =
  let row = Rtable_get_selected(page3People)
  if row >= 0:
    say(inputStatus, "Row: " & text(Rtable_get_cell(page3People, row, 2)))
  else:
    say(inputStatus, "No table row selected.")

proc page3TabsAction(sender: Rid, action: string) =
  say(inputStatus, "Bottom tab " & $(Rtab_view_get_active(sender) + 1) & " selected.")

proc benchActionAction(sender: Rid, action: string) =
  benchActionLen += action.len

proc progressAdvanceAction(sender: Rid, action: string) =
  if action != "progress.advance":
    return
  progressValue = progressValue + 0.1
  if progressValue > 1.0:
    progressValue = 0.0
  if progress != R_INVALID_ID:
    Rprogress_bar_set_value(progress, cfloat(progressValue))
  let percent = formatFloat(progressValue * 100.0, ffDecimal, 0) & "%"
  setText(progressStatus, percent)
  notify("Progress: " & percent)

proc dockActionAction(sender: Rid, action: string) =
  setText(dockStatus, "Dock action fired at " & action)
  notify("Dock action fired")

proc quitApp(sender: Rid, action: string) =
  Rquit(0)

proc main() =
  let test = "--test" in commandLineParams()
  let bench = "--bench" in commandLineParams()
  let variant = getEnv("BENCH_VARIANT", "shared")
  let t0 = getMonoTime()
  var desc: RInitDesc
  desc.backend = if test or bench: R_BACKEND_NULL else: R_BACKEND_DEFAULT
  desc.headless = cint(if test or bench: 1 else: 0)
  if Rinit_ex(addr desc) == 0:
    echo "cannot start Raven"
    quit(1)

  let tInit = getMonoTime()

  # The GTK widget factory is dark; keep the same feel. The default font of
  # the system is too small for a demo window this dense, so raise it and the
  # row/control metrics that follow the text.
  Rtheme_set_dark(1)
  Rtheme_set_metric(R_METRIC_FONT_SIZE, 18.0f)
  Rtheme_set_metric(R_METRIC_ROW_HEIGHT, 30.0f)
  Rtheme_set_metric(R_METRIC_CONTROL_HEIGHT, 34.0f)
  Rtheme_set_metric(R_METRIC_CHECK_SIZE, 18.0f)
  Rtheme_set_metric(R_METRIC_PADDING_X, 12.0f)
  Rtheme_set_metric(R_METRIC_PADDING_Y, 8.0f)

  errorSetCallback(proc (code: RError, severity: RSeverity, detail: string) =
    echo "raven: ", detail)

  let path = xmlPath()
  let xmlText = fileRead(path)
  if xmlText.isNone:
    echo "cannot read " & path
    Rshutdown()
    quit(1)

  window = windowFromXml(xmlText.get())
  if window == R_INVALID_ID:
    echo "cannot create window from " & path
    Rshutdown()
    quit(1)

  let tWindow = getMonoTime()

  page1Status = widgetFind(window, "page1.status")
  page1FormStatus = widgetFind(window, "page1.form.status")
  page1Tree = widgetFind(window, "page1.tree")
  page1People = widgetFind(window, "page1.people")
  page1Preview = widgetFind(window, "page1.preview")
  page1Color = widgetFind(window, "page1.color")
  page1Open = widgetFind(window, "page1.open")
  page1First = widgetFind(window, "page1.first")
  page1Last = widgetFind(window, "page1.last")
  page1Address = widgetFind(window, "page1.address")
  page1Record = widgetFind(window, "page1.record")
  page1Lock = widgetFind(window, "page1.lock")

  page2Status = widgetFind(window, "page2.status")
  page2Zoom = widgetFind(window, "page2.zoom")
  page2Tree = widgetFind(window, "page2.languages")
  page2Date = widgetFind(window, "page2.date")
  page2Text = widgetFind(window, "page2.text")
  page2Preview = widgetFind(window, "page2.preview")
  page2PreviewScroll = widgetFind(window, "page2.preview.scroll")
  page2PreviewButton = widgetFind(window, "page2.preview.button")
  page2RowSwitch = widgetFind(window, "page2.row.switch")
  page2RowSlider = widgetFind(window, "page2.row.slider")
  page2RowSpin = widgetFind(window, "page2.row.spin")
  page2RowColor = widgetFind(window, "page2.row.color")
  page2RowCheck = widgetFind(window, "page2.row.check")

  inputStatus = widgetFind(window, "input.status")
  page3SpinA = widgetFind(window, "page3.spin.a")
  page3SpinB = widgetFind(window, "page3.spin.b")
  page3SliderA = widgetFind(window, "page3.slider.a")
  page3SliderB = widgetFind(window, "page3.slider.b")
  page3ToggleA = widgetFind(window, "page3.toggle.a")
  page3ToggleB = widgetFind(window, "page3.toggle.b")
  page3People = widgetFind(window, "page3.people")
  progress = widgetFind(window, "progress")
  progressStatus = widgetFind(window, "progress.status")

  toast = widgetFind(window, "toast")
  dockStatus = widgetFind(window, "dock.status")

  if progress != R_INVALID_ID:
    Rprogress_bar_set_value(progress, cfloat(progressValue))
  syncPreview()

  actionBind("page1.record", page1RecordAction)
  actionBind("page1.lock", page1LockAction)
  actionBind("page1.open", page1OpenAction)
  actionBind("page1.form", page1FormAction)
  actionBind("page1.tree", page1TreeAction)
  actionBind("page1.people", page1PeopleAction)
  actionBind("page1.color", page1ColorAction)
  actionBind("page1.tabs", page1TabsAction)

  actionBind("page2.zoom.in", page2ZoomInAction)
  actionBind("page2.zoom.out", page2ZoomOutAction)
  actionBind("page2.tree", page2TreeAction)
  actionBind("page2.date", page2DateAction)
  actionBind("page2.text", page2TextAction)
  actionBind("page2.preview", page2PreviewAction)
  actionBind("page2.row", page2RowAction)
  actionBind("page2.menu", page2MenuAction)
  actionBind("page2.button", page2ButtonAction)
  actionBind("page2.tabs", page2TabsAction)

  actionBind("page3.text", page3TextAction)
  actionBind("page3.combo", page3ComboAction)
  actionBind("page3.toggle", page3ToggleAction)
  actionBind("page3.check", page3CheckAction)
  actionBind("page3.slider", page3SliderAction)
  actionBind("page3.spin", page3SpinAction)
  actionBind("page3.color", page3ColorAction)
  actionBind("page3.people", page3PeopleAction)
  actionBind("page3.tabs", page3TabsAction)

  actionBind("bench.action", benchActionAction)
  actionBind("progress.advance", progressAdvanceAction)
  actionBind("dock.action", dockActionAction)
  actionBind("quit", quitApp)

  if test:
    discard Rdraw_frame()
    echo "widget factory: ok"
    Rshutdown()
    return

  if bench:
    discard Rdraw_frame()
    # Sample real painted frames: without this, a frame with no change is
    # skipped and Rwindow_get_frame_stats keeps the previous frame's numbers.
    Rwindow_set_continuous_redraw(window, 1)
    let readyMs = msFloat(getMonoTime() - t0)
    let xmlLoadMs = msFloat(tWindow - tInit)
    let gcStart = getOccupiedMem()
    var memStart, memEnd: RMemoryStats
    Rmemory_get_stats(addr memStart)

    # text set only
    let tTextSet = getMonoTime()
    for i in 0 ..< 100000:
      Rlabel_set_text(page1Status, cstring("bench " & $i))
    let textSetMs = msFloat(getMonoTime() - tTextSet)

    # text get only (consume the returned string)
    let tTextGet = getMonoTime()
    var textLen = 0
    for i in 0 ..< 100000:
      let text = $Rlabel_get_text(page1Status)
      textLen += text.len
    let textGetMs = msFloat(getMonoTime() - tTextGet)

    # text roundtrip
    let tText = getMonoTime()
    for i in 0 ..< 100000:
      Rlabel_set_text(page1Status, cstring("bench " & $i))
      let text = $Rlabel_get_text(page1Status)
      textLen += text.len
    let textMs = msFloat(getMonoTime() - tText)

    # Large text: 16 different 4 KiB payloads, so the library cannot skip the
    # copy as it does when the same text is set again.
    var largeTexts: seq[string]
    for i in 0 ..< 16:
      largeTexts.add(repeat(char(ord('a') + i), 4096))
    var largeLen = 0
    let tLargeSet = getMonoTime()
    for i in 0 ..< 10000:
      Rlabel_set_text(page1Status, cstring(largeTexts[i mod largeTexts.len]))
    let textLargeSetMs = msFloat(getMonoTime() - tLargeSet)

    let tLargeGet = getMonoTime()
    for i in 0 ..< 10000:
      let value = $Rlabel_get_text(page1Status)
      largeLen += value.len
    let textLargeGetMs = msFloat(getMonoTime() - tLargeGet)

    # slider roundtrip
    let tSlider = getMonoTime()
    for i in 0 ..< 100000:
      Rslider_set_value(page3SliderA, cfloat(i mod 100) / 100.0'f32)
      discard Rslider_get_value(page3SliderA)
    let sliderMs = msFloat(getMonoTime() - tSlider)

    # widget lookup by name
    let tFind = getMonoTime()
    var findOk = 0
    for i in 0 ..< 100000:
      if Rwidget_find(window, "page1.status") != R_INVALID_ID:
        inc findOk
    let findMs = msFloat(getMonoTime() - tFind)

    # table read (consume the returned string)
    let rows = Rtable_get_row_count(page1People)
    let tTableRead = getMonoTime()
    var tableLen = 0
    for i in 0 ..< 10000:
      if rows > 0:
        let cell = $Rtable_get_cell(page1People, cint(i mod rows.int), 0)
        tableLen += cell.len
    let tableReadMs = msFloat(getMonoTime() - tTableRead)

    # table populate
    let tTablePop = getMonoTime()
    for i in 0 ..< 5000:
      discard Rtable_add_row(page1People, cstring($i & "|bench|row|" & $i))
    let tablePopMs = msFloat(getMonoTime() - tTablePop)

    # label update to completed frame (200 iterations)
    var labelFrameTimes: seq[float] = @[]
    for i in 0 ..< 200:
      let t = getMonoTime()
      Rlabel_set_text(page1Status, cstring("frame " & $i))
      discard Rdraw_frame()
      labelFrameTimes.add(float(inNanoseconds(getMonoTime() - t)) / 1_000_000.0)

    # frame render, with per-frame wall time and Raven frame stats
    var frameTimes: seq[float] = @[]
    var layoutTimes: seq[float] = @[]
    var paintTimes: seq[float] = @[]
    var renderTimes: seq[float] = @[]
    var frameStats: RFrameStats
    let tFrame = getMonoTime()
    for i in 0 ..< 500:
      let t = getMonoTime()
      discard Rdraw_frame()
      frameTimes.add(float(inNanoseconds(getMonoTime() - t)) / 1_000_000.0)
      Rwindow_get_frame_stats(window, addr frameStats)
      layoutTimes.add(float(frameStats.layout_ms))
      paintTimes.add(float(frameStats.paint_ms))
      renderTimes.add(float(frameStats.render_ms))
    let frameMs = msFloat(getMonoTime() - tFrame)
    let frameDrawCalls = frameStats.draw_call_count
    let frameWidgets = frameStats.widget_count

    # widget lifecycle: create and destroy standalone labels
    let tLifecycle = getMonoTime()
    var widgetLifecycleCount = 0
    for i in 0 ..< 10000:
      let widget = Rwidget_create(R_WIDGET_LABEL)
      if widget != R_INVALID_ID:
        Rwidget_destroy(widget)
        inc widgetLifecycleCount
    let widgetLifecycleMs = msFloat(getMonoTime() - tLifecycle)

    # editor append and append-to-frame scenarios
    var editorAppendMs = 0.0
    var editorAppendLen = 0
    var editorFrameTimes: seq[float] = @[]
    var editorFrameLen = 0
    var editorAppend50kMs = 0.0
    var editorAppend50kLen = 0
    var editorFrame50kTimes: seq[float] = @[]
    var editorFrame50kLen = 0
    if page2Text != R_INVALID_ID:
      actionUnbind("page2.text")
      activateContainingTab(page2Text)
      discard Rdraw_frame()

      Rtext_editor_set_text(page2Text, cstring(""))
      discard Rdraw_frame()
      let tAppend = getMonoTime()
      for i in 0 ..< 10000:
        Rtext_editor_insert_text(page2Text, cstring(benchToken))
      editorAppendMs = msFloat(getMonoTime() - tAppend)
      editorAppendLen = int(Rtext_editor_get_length(page2Text))

      Rtext_editor_set_text(page2Text, cstring(""))
      discard Rdraw_frame()
      for i in 0 ..< 200:
        let t = getMonoTime()
        Rtext_editor_insert_text(page2Text, cstring(benchToken))
        discard Rdraw_frame()
        editorFrameTimes.add(float(inNanoseconds(getMonoTime() - t)) / 1_000_000.0)
      editorFrameLen = int(Rtext_editor_get_length(page2Text))

      let preload = repeat('y', 51200)
      Rtext_editor_set_text(page2Text, cstring(preload))
      discard Rdraw_frame()
      let tAppend50k = getMonoTime()
      for i in 0 ..< 10000:
        Rtext_editor_insert_text(page2Text, cstring(benchToken))
      editorAppend50kMs = msFloat(getMonoTime() - tAppend50k)
      editorAppend50kLen = int(Rtext_editor_get_length(page2Text))

      Rtext_editor_set_text(page2Text, cstring(preload))
      discard Rdraw_frame()
      for i in 0 ..< 200:
        let t = getMonoTime()
        Rtext_editor_insert_text(page2Text, cstring(benchToken))
        discard Rdraw_frame()
        editorFrame50kTimes.add(float(inNanoseconds(getMonoTime() - t)) / 1_000_000.0)
      editorFrame50kLen = int(Rtext_editor_get_length(page2Text))

    # callback dispatch with a realistic action consumer
    let tCbAction = getMonoTime()
    for i in 0 ..< 5000:
      Raction_fire("bench.action", R_INVALID_ID)
    let cbActionMs = msFloat(getMonoTime() - tCbAction)

    # callback storm with the real progress handler
    let tCb = getMonoTime()
    for i in 0 ..< 5000:
      Raction_fire("progress.advance", R_INVALID_ID)
    let cbMs = msFloat(getMonoTime() - tCb)

    Rmemory_get_stats(addr memEnd)
    let gcAllocBytes = int64(getOccupiedMem() - gcStart)

    echo "bench: {\"impl\":\"nim\",\"variant\":\"" & variant & "\",\"startup_ms\":" & $readyMs &
      ",\"xml_load_ms\":" & $xmlLoadMs &
      ",\"text_len\":" & $textLen &
      ",\"text_set_ms\":" & $textSetMs &
      ",\"text_get_ms\":" & $textGetMs &
      ",\"text_roundtrip_ms\":" & $textMs &
      ",\"large_len\":" & $largeLen &
      ",\"text_large_set_ms\":" & $textLargeSetMs &
      ",\"text_large_get_ms\":" & $textLargeGetMs &
      ",\"slider_roundtrip_ms\":" & $sliderMs &
      ",\"find_ok\":" & $findOk &
      ",\"widget_find_ms\":" & $findMs &
      ",\"table_len\":" & $tableLen &
      ",\"table_read_ms\":" & $tableReadMs &
      ",\"table_populate_ms\":" & $tablePopMs &
      ",\"frame_render_ms\":" & $frameMs &
      ",\"frame_p50_ms\":" & $percentile(frameTimes, 50.0) &
      ",\"frame_p95_ms\":" & $percentile(frameTimes, 95.0) &
      ",\"frame_p99_ms\":" & $percentile(frameTimes, 99.0) &
      ",\"frame_max_ms\":" & $maxValue(frameTimes) &
      ",\"frame_layout_p95_ms\":" & $percentile(layoutTimes, 95.0) &
      ",\"frame_paint_p95_ms\":" & $percentile(paintTimes, 95.0) &
      ",\"frame_render_p95_ms\":" & $percentile(renderTimes, 95.0) &
      ",\"frame_draw_calls\":" & $frameDrawCalls &
      ",\"frame_widgets\":" & $frameWidgets &
      ",\"label_frame_p50_ms\":" & $percentile(labelFrameTimes, 50.0) &
      ",\"label_frame_p95_ms\":" & $percentile(labelFrameTimes, 95.0) &
      ",\"label_frame_p99_ms\":" & $percentile(labelFrameTimes, 99.0) &
      ",\"editor_append_ms\":" & $editorAppendMs &
      ",\"editor_append_len\":" & $editorAppendLen &
      ",\"editor_frame_p50_ms\":" & $percentile(editorFrameTimes, 50.0) &
      ",\"editor_frame_p95_ms\":" & $percentile(editorFrameTimes, 95.0) &
      ",\"editor_frame_p99_ms\":" & $percentile(editorFrameTimes, 99.0) &
      ",\"editor_frame_len\":" & $editorFrameLen &
      ",\"editor_append_50k_ms\":" & $editorAppend50kMs &
      ",\"editor_append_50k_len\":" & $editorAppend50kLen &
      ",\"editor_frame_50k_p50_ms\":" & $percentile(editorFrame50kTimes, 50.0) &
      ",\"editor_frame_50k_p95_ms\":" & $percentile(editorFrame50kTimes, 95.0) &
      ",\"editor_frame_50k_p99_ms\":" & $percentile(editorFrame50kTimes, 99.0) &
      ",\"editor_frame_50k_len\":" & $editorFrame50kLen &
      ",\"widget_lifecycle_ms\":" & $widgetLifecycleMs &
      ",\"widget_lifecycle_count\":" & $widgetLifecycleCount &
      ",\"callback_action_ms\":" & $cbActionMs &
      ",\"action_len\":" & $benchActionLen &
      ",\"callback_storm_ms\":" & $cbMs &
      ",\"native_used_bytes\":" & $memEnd.used_bytes &
      ",\"native_peak_bytes\":" & $memEnd.peak_bytes &
      ",\"native_total_allocations\":" & $memEnd.total_allocations &
      ",\"gc_alloc_bytes\":" & $gcAllocBytes & "}"
    Rshutdown()
    return

  while Rwait_frame(-1) != 0:
    discard
  Rshutdown()

main()
