-- A GTK-style widget factory for Raven, in LuaJIT.
--
--   scripts/samples.sh luajit widget_factory              shared libraven.so
--   scripts/samples.sh luajit widget_factory --test       headless test
--
-- The library comes from RAVEN_LIBRARY, the layout from the folder of this
-- script.

local ffi = require("ffi")
local r = require("raven")

local function now_ms()
  if ffi.os == "Windows" then
    ffi.cdef[[
      int QueryPerformanceCounter(unsigned long long *counter);
      int QueryPerformanceFrequency(unsigned long long *frequency);
    ]]
    local frequency = ffi.new("unsigned long long[1]")
    local counter = ffi.new("unsigned long long[1]")
    ffi.C.QueryPerformanceFrequency(frequency)
    return function()
      ffi.C.QueryPerformanceCounter(counter)
      return tonumber(counter[0]) * 1000.0 / tonumber(frequency[0])
    end
  end
  ffi.cdef[[ struct timespec { long tv_sec; long tv_nsec; }; int clock_gettime(int clk_id, struct timespec *tp); ]]
  local clock_id = ffi.os == "OSX" and 6 or 1
  local ts = ffi.new("struct timespec")
  return function()
    ffi.C.clock_gettime(clock_id, ts)
    return tonumber(ts.tv_sec) * 1000.0 + tonumber(ts.tv_nsec) / 1e6
  end
end
now_ms = now_ms()

local function text(ptr)
  if ptr == nil then return "" end
  return ffi.string(ptr)
end

local function percentile(values, p)
  if #values == 0 then return 0.0 end
  local sorted = {}
  for i = 1, #values do sorted[i] = values[i] end
  table.sort(sorted)
  local index = math.ceil(p / 100.0 * #sorted)
  if index < 1 then index = 1 end
  if index > #sorted then index = #sorted end
  return sorted[index]
end

local function maxValue(values)
  local result = 0.0
  for i = 1, #values do
    if values[i] > result then result = values[i] end
  end
  return result
end

local function activateContainingTab(widget)
  local child = widget
  local parent = r.Rwidget_get_parent(child)
  while parent ~= r.R_INVALID_ID do
    if r.Rwidget_get_type(parent) == r.R_WIDGET_TAB_VIEW then
      local count = tonumber(r.Rtab_view_get_tab_count(parent))
      for i = 0, count - 1 do
        if r.Rtab_view_get_tab(parent, i) == child then
          r.Rtab_view_set_active(parent, i)
          return
        end
      end
    end
    child = parent
    parent = r.Rwidget_get_parent(child)
  end
end

local window
local toast
local benchActionLen = 0

local page1 = {}
local page2 = {}
local page3 = {}
local progress = 0.25
local zoomValue = 50
local recording = false
local locked = false
local previewing = false
local toggleA = false
local toggleB = false

local function setText(widget, value)
  if widget and widget ~= r.R_INVALID_ID then
    r.Rlabel_set_text(widget, value)
  end
end

local function notify(message)
  if toast and toast ~= r.R_INVALID_ID then
    r.Rtoast_show(toast, message, 2.0)
  end
end

local function say(widget, message)
  setText(widget, message)
  notify(message)
end

local callbacks = {}
local function bind(name, handler)
  local callback = ffi.cast("RActionCallback", function(sender, action, user_data)
    handler(sender, text(action))
  end)
  callbacks[#callbacks + 1] = callback
  r.Raction_bind(name, callback, nil)
end

local function benchActionAction(_sender, action)
  benchActionLen = benchActionLen + #action
end

local function page1RecordAction(sender, action)
  if sender == page1.record then
    recording = not recording
    r.Rbutton_set_text(page1.record, recording and "Stop" or "Record")
  end
  say(page1.status, recording and "Recording..." or "Recording stopped.")
end

local function page1LockAction(sender, action)
  locked = not locked
  r.Rbutton_set_text(page1.lock, locked and "Unlock" or "Lock")
  for _, field in ipairs({ page1.first, page1.last, page1.address }) do
    if field and field ~= r.R_INVALID_ID then
      r.Rwidget_set_enabled(field, locked and 0 or 1)
    end
  end
  say(page1.status, locked and "Identity form locked." or "Identity form unlocked.")
end

local function page1OpenAction(sender, action)
  local selected = r.Rcombo_box_get_selected(page1.open)
  say(page1.status, "Open menu: " .. text(r.Rcombo_box_get_text(page1.open)) ..
    " (" .. tonumber(selected) .. ")")
end

local function page1FormAction(sender, action)
  local first = text(r.Rtext_input_get_text(page1.first))
  local last = text(r.Rtext_input_get_text(page1.last))
  local address = text(r.Rtext_input_get_text(page1.address))
  setText(page1.formStatus, "First: " .. first .. "  Last: " .. last .. "  Address: " .. address)
  if #first > 0 or #last > 0 or #address > 0 then
    notify("Form changed: " .. first .. " " .. last)
  end
end

local function page1TreeAction(sender, action)
  local item = r.Rtree_view_get_selected_item(page1.tree)
  if item ~= r.R_INVALID_ID then
    say(page1.status, "Selected: " .. text(r.Rtree_item_get_text(item)))
  end
end

local function page1PeopleAction(sender, action)
  local row = tonumber(r.Rtable_get_selected(page1.people))
  if row >= 0 then
    say(page1.status, "Person: " .. text(r.Rtable_get_cell(page1.people, row, 0)) ..
      ", age " .. text(r.Rtable_get_cell(page1.people, row, 1)))
  else
    say(page1.status, "No person selected.")
  end
end

local function page1ColorAction(sender, action)
  local cr, cg, cb, ca = ffi.new("float[1]"), ffi.new("float[1]"), ffi.new("float[1]"), ffi.new("float[1]")
  r.Rcolor_picker_get_color(page1.color, cr, cg, cb, ca)
  if page1.preview and page1.preview ~= r.R_INVALID_ID then
    r.Rwidget_set_color(page1.preview, r.R_COLOR_PANEL, cr[0], cg[0], cb[0], ca[0])
  end
  say(page1.status, "Color: " .. text(r.Rcolor_picker_get_hex(page1.color)))
end

local function page1TabsAction(sender, action)
  say(page1.status, "Tab " .. (tonumber(r.Rtab_view_get_active(sender)) + 1) .. " of the left strip.")
end

local function page2ZoomInAction(sender, action)
  zoomValue = math.min(200, zoomValue + 10)
  setText(page2.zoom, tostring(zoomValue))
  say(page2.status, "Zoom: " .. zoomValue .. "%")
end

local function page2ZoomOutAction(sender, action)
  zoomValue = math.max(10, zoomValue - 10)
  setText(page2.zoom, tostring(zoomValue))
  say(page2.status, "Zoom: " .. zoomValue .. "%")
end

local function page2TreeAction(sender, action)
  local item = r.Rtree_view_get_selected_item(page2.tree)
  if item ~= r.R_INVALID_ID then
    say(page2.status, "Language: " .. text(r.Rtree_item_get_text(item)))
  end
end

local function page2DateAction(sender, action)
  say(page2.status, "Date: " .. text(r.Rdate_picker_get_text(page2.date)))
end

local function syncPreview()
  if page2.preview and page2.preview ~= r.R_INVALID_ID and
     page2.text and page2.text ~= r.R_INVALID_ID then
    r.Rlabel_set_text(page2.preview, r.Rtext_editor_get_text(page2.text))
  end
end

local function page2TextAction(sender, action)
  syncPreview()
  local length = tonumber(r.Rtext_editor_get_length(sender))
  local lines = tonumber(r.Rtext_editor_get_line_count(sender))
  setText(page2.status, "Markdown: " .. length .. " bytes, " .. lines .. " lines")
end

local function page2PreviewAction(sender, action)
  previewing = not previewing
  if page2.text ~= r.R_INVALID_ID then
    r.Rwidget_set_visibility(page2.text, previewing and r.R_COLLAPSED or r.R_VISIBLE)
  end
  if page2.previewScroll ~= r.R_INVALID_ID then
    r.Rwidget_set_visibility(page2.previewScroll, previewing and r.R_VISIBLE or r.R_COLLAPSED)
  end
  if page2.previewButton ~= r.R_INVALID_ID then
    r.Rbutton_set_text(page2.previewButton, previewing and "Edit" or "Preview")
  end
  if previewing then
    syncPreview()
    setText(page2.status, "Markdown preview")
  else
    setText(page2.status, "Markdown editor")
  end
end

local function page2RowAction(sender, action)
  local message
  if sender == page2.rowSwitch then
    message = "Row 1 switch: " .. (tonumber(r.Rcheckbox_is_checked(page2.rowSwitch)) ~= 0 and "on" or "off")
  elseif sender == page2.rowSlider then
    message = string.format("Row 2 slider: %.1f", tonumber(r.Rslider_get_value(page2.rowSlider)))
  elseif sender == page2.rowSpin then
    message = string.format("Row 4 spin: %.1f", tonumber(r.Rspin_box_get_value(page2.rowSpin)))
  elseif sender == page2.rowColor then
    message = "Row 5 color: " .. text(r.Rcolor_picker_get_hex(page2.rowColor))
  elseif sender == page2.rowCheck then
    message = "Row 6 checkbox: " .. (tonumber(r.Rcheckbox_is_checked(page2.rowCheck)) ~= 0 and "on" or "off")
  else
    message = "Row changed."
  end
  say(page2.status, message)
end

local function page2MenuAction(sender, action)
  say(page2.status, "Menu action: " .. action)
end

local function page2ButtonAction(sender, action)
  say(page2.status, "Button action: " .. action)
end

local function page2TabsAction(sender, action)
  say(page2.status, "Tab " .. (tonumber(r.Rtab_view_get_active(sender)) + 1) .. " selected.")
end

local function page3TextAction(sender, action)
  say(page3.status, "Entry: " .. text(r.Rtext_input_get_text(sender)))
end

local function page3ComboAction(sender, action)
  say(page3.status, "Combo: " .. text(r.Rcombo_box_get_text(sender)) ..
    " (" .. tonumber(r.Rcombo_box_get_selected(sender)) .. ")")
end

local function page3ToggleAction(sender, action)
  local state, widget
  if sender == page3.toggleA then
    toggleA = not toggleA
    state, widget = toggleA, page3.toggleA
  elseif sender == page3.toggleB then
    toggleB = not toggleB
    state, widget = toggleB, page3.toggleB
  else
    return
  end
  r.Rbutton_set_style(widget, state and r.R_BUTTON_PRIMARY or r.R_BUTTON_FLAT)
  say(page3.status, "Toggle button: " .. (state and "on" or "off"))
end

local function page3CheckAction(sender, action)
  local state = tonumber(r.Rcheckbox_is_checked(sender)) ~= 0 and "on" or "off"
  say(page3.status, 'Choice "' .. text(r.Rcheckbox_get_text(sender)) .. '": ' .. state)
end

local function page3SliderAction(sender, action)
  say(page3.status, string.format("Slider: %.1f", tonumber(r.Rslider_get_value(sender))))
end

local function page3SpinAction(sender, action)
  say(page3.status, string.format("Spin: %.1f", tonumber(r.Rspin_box_get_value(sender))))
end

local function page3ColorAction(sender, action)
  say(page3.status, "Color: " .. text(r.Rcolor_picker_get_hex(sender)))
end

local function page3PeopleAction(sender, action)
  local row = tonumber(r.Rtable_get_selected(page3.people))
  if row >= 0 then
    say(page3.status, "Row: " .. text(r.Rtable_get_cell(page3.people, row, 2)))
  else
    say(page3.status, "No table row selected.")
  end
end

local function page3TabsAction(sender, action)
  say(page3.status, "Bottom tab " .. (tonumber(r.Rtab_view_get_active(sender)) + 1) .. " selected.")
end

local function progressAdvanceAction(sender, action)
  if action ~= "progress.advance" then return end
  progress = progress + 0.1
  if progress > 1.0 then progress = 0.0 end
  if page3.progress ~= r.R_INVALID_ID then
    r.Rprogress_bar_set_value(page3.progress, progress)
  end
  local percent = string.format("%.0f%%", progress * 100.0)
  setText(page3.progressStatus, percent)
  notify("Progress: " .. percent)
end

local function dockActionAction(sender, action)
  setText(page3.dockStatus, "Dock action fired at " .. action)
  notify("Dock action fired")
end

local function quitApp(sender, action)
  r.Rquit(0)
end

local function scriptDir()
  local source = debug.getinfo(1, "S").source
  if source:sub(1, 1) == "@" then source = source:sub(2) end
  return source:match("^(.*[/\\])") or "./"
end

local function main()
  local test = false
  local bench = false
  for _, value in ipairs(arg or {}) do
    if value == "--test" then test = true end
    if value == "--bench" then bench = true end
  end
  local t0 = now_ms()

  if test or bench then
    local desc = ffi.new("RInitDesc")
    desc.backend = r.R_BACKEND_NULL
    desc.headless = 1
    if r.Rinit_ex(desc) == 0 then
      error("cannot start Raven")
    end
  else
    if r.Rinit(r.R_BACKEND_DEFAULT) == 0 then
      error("cannot start Raven")
    end
  end

  local tInit = now_ms()

  r.Rtheme_set_dark(0)
  r.Rtheme_set_metric(r.R_METRIC_FONT_SIZE, 18.0)
  r.Rtheme_set_metric(r.R_METRIC_ROW_HEIGHT, 30.0)
  r.Rtheme_set_metric(r.R_METRIC_CONTROL_HEIGHT, 34.0)
  r.Rtheme_set_metric(r.R_METRIC_CHECK_SIZE, 18.0)
  r.Rtheme_set_metric(r.R_METRIC_PADDING_X, 12.0)
  r.Rtheme_set_metric(r.R_METRIC_PADDING_Y, 8.0)

  local path = scriptDir() .. "ui.xml"
  window = r.Rwindow_create_from_xml_file(path)
  if window == r.R_INVALID_ID then
    r.Rshutdown()
    error("cannot create window from " .. path)
  end

  local tWindow = now_ms()

  local function find(name) return r.Rwidget_find(window, name) end

  page1.status = find("page1.status")
  page1.formStatus = find("page1.form.status")
  page1.tree = find("page1.tree")
  page1.people = find("page1.people")
  page1.preview = find("page1.preview")
  page1.color = find("page1.color")
  page1.open = find("page1.open")
  page1.first = find("page1.first")
  page1.last = find("page1.last")
  page1.address = find("page1.address")
  page1.record = find("page1.record")
  page1.lock = find("page1.lock")

  page2.status = find("page2.status")
  page2.zoom = find("page2.zoom")
  page2.tree = find("page2.languages")
  page2.date = find("page2.date")
  page2.text = find("page2.text")
  page2.preview = find("page2.preview")
  page2.previewScroll = find("page2.preview.scroll")
  page2.previewButton = find("page2.preview.button")
  page2.rowSwitch = find("page2.row.switch")
  page2.rowSlider = find("page2.row.slider")
  page2.rowSpin = find("page2.row.spin")
  page2.rowColor = find("page2.row.color")
  page2.rowCheck = find("page2.row.check")

  page3.status = find("input.status")
  page3.spinA = find("page3.spin.a")
  page3.spinB = find("page3.spin.b")
  page3.sliderA = find("page3.slider.a")
  page3.sliderB = find("page3.slider.b")
  page3.toggleA = find("page3.toggle.a")
  page3.toggleB = find("page3.toggle.b")
  page3.people = find("page3.people")
  page3.progress = find("progress")
  page3.progressStatus = find("progress.status")
  page3.dockStatus = find("dock.status")
  toast = find("toast")

  if page3.progress ~= r.R_INVALID_ID then
    r.Rprogress_bar_set_value(page3.progress, progress)
  end
  syncPreview()

  bind("page1.record", page1RecordAction)
  bind("page1.lock", page1LockAction)
  bind("page1.open", page1OpenAction)
  bind("page1.form", page1FormAction)
  bind("page1.tree", page1TreeAction)
  bind("page1.people", page1PeopleAction)
  bind("page1.color", page1ColorAction)
  bind("page1.tabs", page1TabsAction)

  bind("page2.zoom.in", page2ZoomInAction)
  bind("page2.zoom.out", page2ZoomOutAction)
  bind("page2.tree", page2TreeAction)
  bind("page2.date", page2DateAction)
  bind("page2.text", page2TextAction)
  bind("page2.preview", page2PreviewAction)
  bind("page2.row", page2RowAction)
  bind("page2.menu", page2MenuAction)
  bind("page2.button", page2ButtonAction)
  bind("page2.tabs", page2TabsAction)

  bind("page3.text", page3TextAction)
  bind("page3.combo", page3ComboAction)
  bind("page3.toggle", page3ToggleAction)
  bind("page3.check", page3CheckAction)
  bind("page3.slider", page3SliderAction)
  bind("page3.spin", page3SpinAction)
  bind("page3.color", page3ColorAction)
  bind("page3.people", page3PeopleAction)
  bind("page3.tabs", page3TabsAction)

  bind("bench.action", benchActionAction)
  bind("progress.advance", progressAdvanceAction)
  bind("dock.action", dockActionAction)
  bind("quit", quitApp)

  if bench then
    r.Rdraw_frame()
    local variant = os.getenv("BENCH_VARIANT") or "shared"
    local readyMs = now_ms() - t0
    local xmlLoadMs = tWindow - tInit

    -- Warm the JIT so the first measured scenario is not paying for
    -- compilation of the binding calls.
    for i = 0, 4999 do
      r.Rlabel_set_text(page1.status, "warm")
      text(r.Rlabel_get_text(page1.status))
      r.Rslider_set_value(page3.sliderA, 0.5)
      r.Rslider_get_value(page3.sliderA)
      r.Rwidget_find(window, "page1.status")
    end
    for i = 0, 999 do
      r.Rtable_get_cell(page1.people, 0, 0)
      r.Raction_fire("bench.action", r.R_INVALID_ID)
    end
    for i = 0, 99 do
      r.Raction_fire("progress.advance", r.R_INVALID_ID)
    end
    r.Rtoast_clear(toast)
    for i = 0, 49 do
      r.Rdraw_frame()
    end
    benchActionLen = 0
    r.Rwindow_set_continuous_redraw(window, 1)

    local memStart = ffi.new("RMemoryStats")
    r.Rmemory_get_stats(memStart)
    local gcStart = collectgarbage("count")

    local t = now_ms()
    for i = 0, 99999 do
      r.Rlabel_set_text(page1.status, "bench " .. i)
    end
    local textSetMs = now_ms() - t

    local tGet = now_ms()
    local textLen = 0
    for i = 0, 99999 do
      local value = text(r.Rlabel_get_text(page1.status))
      textLen = textLen + #value
    end
    local textGetMs = now_ms() - tGet

    local tRound = now_ms()
    for i = 0, 99999 do
      r.Rlabel_set_text(page1.status, "bench " .. i)
      local value = text(r.Rlabel_get_text(page1.status))
      textLen = textLen + #value
    end
    local textMs = now_ms() - tRound

    local largeTexts = {}
    for i = 1, 16 do
      largeTexts[i] = string.rep(string.char(96 + i), 4096)
    end
    local tLargeSet = now_ms()
    for i = 0, 9999 do
      r.Rlabel_set_text(page1.status, largeTexts[(i % #largeTexts) + 1])
    end
    local textLargeSetMs = now_ms() - tLargeSet

    local tLargeGet = now_ms()
    local largeLen = 0
    for i = 0, 9999 do
      local value = text(r.Rlabel_get_text(page1.status))
      largeLen = largeLen + #value
    end
    local textLargeGetMs = now_ms() - tLargeGet

    local t2 = now_ms()
    for i = 0, 99999 do
      r.Rslider_set_value(page3.sliderA, (i % 100) / 100.0)
      r.Rslider_get_value(page3.sliderA)
    end
    local sliderMs = now_ms() - t2

    local tFind = now_ms()
    local findOk = 0
    for i = 0, 99999 do
      if r.Rwidget_find(window, "page1.status") ~= r.R_INVALID_ID then
        findOk = findOk + 1
      end
    end
    local findMs = now_ms() - tFind

    local rows = r.Rtable_get_row_count(page1.people)
    local t3 = now_ms()
    local tableLen = 0
    for i = 0, 9999 do
      if rows > 0 then
        local cell = text(r.Rtable_get_cell(page1.people, i % rows, 0))
        tableLen = tableLen + #cell
      end
    end
    local tableReadMs = now_ms() - t3

    local t4 = now_ms()
    for i = 0, 4999 do
      r.Rtable_add_row(page1.people, i .. "|bench|row|" .. i)
    end
    local tablePopMs = now_ms() - t4

    local labelFrameTimes = {}
    for i = 0, 199 do
      local ft = now_ms()
      r.Rlabel_set_text(page1.status, "frame " .. i)
      r.Rdraw_frame()
      labelFrameTimes[#labelFrameTimes + 1] = now_ms() - ft
    end

    local frameTimes, layoutTimes, paintTimes, renderTimes = {}, {}, {}, {}
    local stats = ffi.new("RFrameStats")
    local t5 = now_ms()
    for i = 0, 499 do
      local ft = now_ms()
      r.Rdraw_frame()
      frameTimes[#frameTimes + 1] = now_ms() - ft
      r.Rwindow_get_frame_stats(window, stats)
      layoutTimes[#layoutTimes + 1] = stats.layout_ms
      paintTimes[#paintTimes + 1] = stats.paint_ms
      renderTimes[#renderTimes + 1] = stats.render_ms
    end
    local frameMs = now_ms() - t5
    local frameDrawCalls = tonumber(stats.draw_call_count)
    local frameWidgets = tonumber(stats.widget_count)

    local tLifecycle = now_ms()
    local widgetLifecycleCount = 0
    for i = 0, 9999 do
      local widget = r.Rwidget_create(r.R_WIDGET_LABEL)
      if widget ~= r.R_INVALID_ID then
        r.Rwidget_destroy(widget)
        widgetLifecycleCount = widgetLifecycleCount + 1
      end
    end
    local widgetLifecycleMs = now_ms() - tLifecycle

    local editorAppendMs = 0.0
    local editorAppendLen = 0
    local editorFrameTimes = {}
    local editorFrameLen = 0
    local editorAppend50kMs = 0.0
    local editorAppend50kLen = 0
    local editorFrame50kTimes = {}
    local editorFrame50kLen = 0
    if page2.text ~= r.R_INVALID_ID then
      r.Raction_unbind("page2.text")
      activateContainingTab(page2.text)
      r.Rdraw_frame()

      r.Rtext_editor_set_text(page2.text, "")
      r.Rdraw_frame()
      local ta = now_ms()
      for i = 0, 9999 do
        r.Rtext_editor_insert_text(page2.text, "token ")
      end
      editorAppendMs = now_ms() - ta
      editorAppendLen = tonumber(r.Rtext_editor_get_length(page2.text))

      r.Rtext_editor_set_text(page2.text, "")
      r.Rdraw_frame()
      for i = 0, 199 do
        local ft = now_ms()
        r.Rtext_editor_insert_text(page2.text, "token ")
        r.Rdraw_frame()
        editorFrameTimes[#editorFrameTimes + 1] = now_ms() - ft
      end
      editorFrameLen = tonumber(r.Rtext_editor_get_length(page2.text))

      local preload = string.rep("y", 51200)
      r.Rtext_editor_set_text(page2.text, preload)
      r.Rdraw_frame()
      local tb = now_ms()
      for i = 0, 9999 do
        r.Rtext_editor_insert_text(page2.text, "token ")
      end
      editorAppend50kMs = now_ms() - tb
      editorAppend50kLen = tonumber(r.Rtext_editor_get_length(page2.text))

      r.Rtext_editor_set_text(page2.text, preload)
      r.Rdraw_frame()
      for i = 0, 199 do
        local ft = now_ms()
        r.Rtext_editor_insert_text(page2.text, "token ")
        r.Rdraw_frame()
        editorFrame50kTimes[#editorFrame50kTimes + 1] = now_ms() - ft
      end
      editorFrame50kLen = tonumber(r.Rtext_editor_get_length(page2.text))
    end

    local t6 = now_ms()
    for i = 0, 4999 do
      r.Raction_fire("bench.action", r.R_INVALID_ID)
    end
    local cbActionMs = now_ms() - t6

    local t7 = now_ms()
    for i = 0, 4999 do
      r.Raction_fire("progress.advance", r.R_INVALID_ID)
    end
    local cbMs = now_ms() - t7

    local memEnd = ffi.new("RMemoryStats")
    r.Rmemory_get_stats(memEnd)
    local gcAllocBytes = math.floor((collectgarbage("count") - gcStart) * 1024)

    print(string.format("bench: {\"impl\":\"luajit\",\"variant\":\"%s\",\"startup_ms\":%.3f,\"xml_load_ms\":%.3f,\"text_len\":%d,\"text_set_ms\":%.3f,\"text_get_ms\":%.3f,\"text_roundtrip_ms\":%.3f,\"large_len\":%d,\"text_large_set_ms\":%.3f,\"text_large_get_ms\":%.3f,\"slider_roundtrip_ms\":%.3f,\"find_ok\":%d,\"widget_find_ms\":%.3f,\"table_len\":%d,\"table_read_ms\":%.3f,\"table_populate_ms\":%.3f,\"frame_render_ms\":%.3f,\"frame_p50_ms\":%.6f,\"frame_p95_ms\":%.6f,\"frame_p99_ms\":%.6f,\"frame_max_ms\":%.6f,\"frame_layout_p95_ms\":%.6f,\"frame_paint_p95_ms\":%.6f,\"frame_render_p95_ms\":%.6f,\"frame_draw_calls\":%d,\"frame_widgets\":%d,\"label_frame_p50_ms\":%.6f,\"label_frame_p95_ms\":%.6f,\"label_frame_p99_ms\":%.6f,\"editor_append_ms\":%.3f,\"editor_append_len\":%d,\"editor_frame_p50_ms\":%.6f,\"editor_frame_p95_ms\":%.6f,\"editor_frame_p99_ms\":%.6f,\"editor_frame_len\":%d,\"editor_append_50k_ms\":%.3f,\"editor_append_50k_len\":%d,\"editor_frame_50k_p50_ms\":%.6f,\"editor_frame_50k_p95_ms\":%.6f,\"editor_frame_50k_p99_ms\":%.6f,\"editor_frame_50k_len\":%d,\"widget_lifecycle_ms\":%.3f,\"widget_lifecycle_count\":%d,\"callback_action_ms\":%.3f,\"action_len\":%d,\"callback_storm_ms\":%.3f,\"native_used_bytes\":%d,\"native_peak_bytes\":%d,\"native_total_allocations\":%d,\"gc_alloc_bytes\":%d}",
      variant, readyMs, xmlLoadMs, textLen, textSetMs, textGetMs, textMs, largeLen, textLargeSetMs, textLargeGetMs, sliderMs, findOk, findMs, tableLen, tableReadMs, tablePopMs, frameMs,
      percentile(frameTimes, 50), percentile(frameTimes, 95), percentile(frameTimes, 99), maxValue(frameTimes),
      percentile(layoutTimes, 95), percentile(paintTimes, 95), percentile(renderTimes, 95), frameDrawCalls, frameWidgets,
      percentile(labelFrameTimes, 50), percentile(labelFrameTimes, 95), percentile(labelFrameTimes, 99),
      editorAppendMs, editorAppendLen, percentile(editorFrameTimes, 50), percentile(editorFrameTimes, 95), percentile(editorFrameTimes, 99), editorFrameLen,
      editorAppend50kMs, editorAppend50kLen, percentile(editorFrame50kTimes, 50), percentile(editorFrame50kTimes, 95), percentile(editorFrame50kTimes, 99), editorFrame50kLen,
      widgetLifecycleMs, widgetLifecycleCount, cbActionMs, benchActionLen, cbMs,
      tonumber(memEnd.used_bytes), tonumber(memEnd.peak_bytes), tonumber(memEnd.total_allocations), gcAllocBytes))
    r.Rshutdown()
    return
  end

  if test then
    r.Rdraw_frame()
    print("widget factory: ok")
    r.Rshutdown()
    return
  end

  while r.Rwait_frame(-1.0) ~= 0 do end
  r.Rshutdown()
end

main()
