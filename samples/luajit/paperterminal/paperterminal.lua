-- Paperterminal: a DreamCoder-style desktop mockup in Raven, driven from LuaJIT.
--
--   scripts/samples.sh luajit paperterminal              open the window
--   scripts/samples.sh luajit paperterminal --test       headless checks (selftest.lua)
--
-- ui.xml describes the desktop, the three framed windows and the taskbar.
-- This file paints the procedurally drawn parts and wires up scripted behavior.

local ffi = require("ffi")
local r = require("raven")

local M = { r = r, ffi = ffi }

local function scriptDir()
  local source = debug.getinfo(1, "S").source
  if source:sub(1, 1) == "@" then source = source:sub(2) end
  return source:match("^(.*[/\\])") or "./"
end

local function text(ptr)
  if ptr == nil then return "" end
  return ffi.string(ptr)
end

local function rgb(value)
  local n = tonumber(value:gsub("#", ""), 16)
  return { bit.rshift(n, 16) / 255, bit.band(bit.rshift(n, 8), 255) / 255,
           bit.band(n, 255) / 255 }
end

local function mix(a, b, t)
  return { a[1] + (b[1] - a[1]) * t, a[2] + (b[2] - a[2]) * t,
           a[3] + (b[3] - a[3]) * t }
end

local PALETTE = {
  window = "#16102E", panel = "#F2EEDF", text = "#2B2822", dim = "#7A7466",
  control = "#E7E0CD", accent = "#D8B24E", border = "#3B2A63",
  tab = "#D9D0F5", code = "#E7E0CD", popup = "#F7F3E6", selection = "#D9D0F5",
  pressed = "#D9D0F5",
}

local TITLE = {
  chat   = { name = "Valley renderer", doc = "/ Fog tuning",
             from = "#E8925A", to = "#8F6FAE" },
  review = { name = "Review", doc = "/ Revision 0",
             from = "#D8B24E", to = "#A87F2C" },
  term   = { name = "Terminal", doc = "/ ~/renderer",
             from = "#4A5560", to = "#2F3338" },
}

local REPLIES = {
  "Continuing with the current settings.",
  "Done. Three octaves, fog at 0.3; the far ridge keeps its silhouette.",
  "Fog tuned. Re-bake when you are ready to compare timings.",
}

function M.start(options)
  local options = options or {}
  if options.test then
    local desc = ffi.new("RInitDesc")
    desc.backend = r.R_BACKEND_NULL
    desc.headless = 1
    if r.Rinit_ex(desc) == 0 then error("cannot start Raven headlessly") end
  else
    if r.Rinit(r.R_BACKEND_DEFAULT) == 0 then error("cannot start Raven") end
  end

  r.Rtheme_set_dark(0)
  r.Rtheme_set_metric(r.R_METRIC_FONT_SIZE, 12.0)
  r.Rtheme_set_metric(r.R_METRIC_ROW_HEIGHT, 22.0)
  r.Rtheme_set_metric(r.R_METRIC_CONTROL_HEIGHT, 24.0)

  local window = r.Rwindow_create_from_xml_file(scriptDir() .. "ui.xml")
  if window == r.R_INVALID_ID then
    local _, detail = r.Rerror_get_last()
    r.Rshutdown()
    error("cannot create window from ui.xml: " .. text(detail))
  end
  r.Rwindow_set_size(window, 1440, 810)

  local state = { window = window, w = {}, callbacks = {}, timers = {},
                  reply = 1, hot_close = {}, drag = nil, zoom = {} }
  local w = state.w
  local function find(name) return r.Rwidget_find(window, name) end
  for _, name in ipairs({
    "desktop", "sky", "frame.chat", "frame.review", "frame.term", "taskbar",
    "title.chat", "title.review", "title.term", "taskbar.art", "taskbar.clock",
    "chat.tabs", "chat.scroll", "chat.markdown", "chat.input", "chat.send", "chat.status",
    "chat.tokens", "objectives.status", "objectives.progress", "objectives.input",
    "studio.model", "studio.temperature", "studio.tools", "studio.review",
    "studio.accent", "studio.status", "review.tabs", "review.status",
    "review.diff", "review.files", "term.tabs", "term.output", "term.input",
    "term.run", "term.progress", "term.badge", "graph", "graph.status",
  }) do
    w[name] = find(name)
  end

  local function keep(callback)
    state.callbacks[#state.callbacks + 1] = callback
    return callback
  end

  local function bind(name, handler)
    local callback = keep(ffi.cast("RActionCallback", function(sender, action)
      local ok, err = pcall(handler, sender, text(action))
      if not ok then print("paperterminal: " .. name .. ": " .. tostring(err)) end
    end))
    r.Raction_bind(name, callback, nil)
  end

  local function timer(seconds, repeat_, handler)
    local callback = keep(ffi.cast("RTimerCallback", function(id)
      local ok, err = pcall(handler, id)
      if not ok then print("paperterminal: timer: " .. tostring(err)) end
    end))
    local id = r.Rtimer_create(seconds, repeat_, callback, nil)
    state.timers[#state.timers + 1] = id
    return id
  end

  -- ------------------------------------------------------------------ palette
  -- The roles the widgets draw with: keeping these explicit avoids the dark
  -- near-black defaults for tabs, inline code and popups.
  local roles = {
    { r.R_COLOR_WINDOW, PALETTE.window }, { r.R_COLOR_PANEL, PALETTE.panel },
    { r.R_COLOR_TEXT, PALETTE.text }, { r.R_COLOR_TEXT_DISABLED, PALETTE.dim },
    { r.R_COLOR_TEXT_PLACEHOLDER, PALETTE.dim }, { r.R_COLOR_CONTROL, PALETTE.control },
    { r.R_COLOR_CONTROL_HOVERED, PALETTE.control },
    { r.R_COLOR_CONTROL_PRESSED, PALETTE.pressed }, { r.R_COLOR_INPUT, PALETTE.panel },
    { r.R_COLOR_ACCENT, PALETTE.accent }, { r.R_COLOR_BORDER, PALETTE.border },
    { r.R_COLOR_SELECTION, PALETTE.selection }, { r.R_COLOR_HEADER, PALETTE.control },
    { r.R_COLOR_TAB_ACTIVE, PALETTE.tab }, { r.R_COLOR_CODE, PALETTE.code },
    { r.R_COLOR_POPUP, PALETTE.popup }, { r.R_COLOR_POPUP_BORDER, PALETTE.border },
    { r.R_COLOR_SUCCESS, "#7EC96F" }, { r.R_COLOR_WARNING, "#D8B24E" },
    { r.R_COLOR_DANGER, "#E06C75" }, { r.R_COLOR_LINK, "#4F6FA8" },
    { r.R_COLOR_SEPARATOR, "#C9C1AC" }, { r.R_COLOR_SWITCH, "#7EC96F" },
  }
  for _, role in ipairs(roles) do
    local c = rgb(role[2])
    r.Rtheme_set_color(role[1], c[1], c[2], c[3], 1)
  end
  local accent = rgb(PALETTE.accent)
  r.Rtheme_set_accent(accent[1], accent[2], accent[3])

  -- R_COLOR_TEXT is inherited by descendants, so a light override on a whole
  -- frame puts light text on its cream inputs and buttons. Give only the dark
  -- terminal controls their own dark surfaces and light ink; the taskbar's
  -- cream chips keep the default dark text.
  local function set_colors(name, assignments)
    for role, color in pairs(assignments) do
      local c = rgb(color)
      r.Rwidget_set_color(w[name], role, c[1], c[2], c[3], 1)
    end
  end
  set_colors("term.output", { [r.R_COLOR_INPUT] = "#1E1E1E", [r.R_COLOR_TEXT] = "#F2EEDF" })
  set_colors("term.input", { [r.R_COLOR_INPUT] = "#1E1E1E", [r.R_COLOR_TEXT] = "#F2EEDF" })
  set_colors("term.run", { [r.R_COLOR_CONTROL] = "#3A3F4A",
                           [r.R_COLOR_CONTROL_HOVERED] = "#3A3F4A",
                           [r.R_COLOR_CONTROL_PRESSED] = "#4A5560",
                           [r.R_COLOR_CONTROL_BORDER] = "#1E1E1E",
                           [r.R_COLOR_TEXT] = "#F2EEDF" })
  set_colors("term.tabs", { [r.R_COLOR_TEXT] = "#2B2822" })

  -- ------------------------------------------------------------------- painting
  local mono = r.Rfont_get_monospace()
  local serif = r.Rfont_get_default()

  local sky_callback = keep(ffi.cast("RPaintCallback", function(widget, painter, width, height)
    local stops = { { 0, rgb("#16102E") }, { 0.45, rgb("#3A1546") }, { 1, rgb("#6A2A4A") } }
    local function gradient_at(t)
      for i = 1, #stops - 1 do
        if t <= stops[i + 1][1] then
          local span = stops[i + 1][1] - stops[i][1]
          return mix(stops[i][2], stops[i + 1][2], (t - stops[i][1]) / span)
        end
      end
      return stops[#stops][2]
    end
    for y = 0, height - 1, 4 do
      local c = gradient_at(y / math.max(1, height - 1))
      r.Rdraw_rect(painter, 0, y, width, math.min(4, height - y), 0,
        c[1], c[2], c[3], 1)
    end
    -- deterministic stars
    local seed = 1129
    for _ = 1, 90 do
      seed = (seed * 1103515245 + 12345) % 2147483648
      local x = (seed / 2147483648) * width
      seed = (seed * 1103515245 + 12345) % 2147483648
      local y = (seed / 2147483648) * height * 0.8
      r.Rdraw_circle(painter, x, y, 0.8, 0.86, 0.82, 0.72, 0.35)
    end
    -- a warm glow behind the moon, pre-blended since canvas shapes do not alpha
    local moon_x, moon_y = width * 0.5, height * 0.58
    for i = 24, 1, -1 do
      local radius = 30 + i * 5
      local strength = 0.28 * (1 - (i - 1) / 24)
      local base = gradient_at(moon_y / height)
      local c = mix(base, rgb("#F5D76E"), strength)
      r.Rdraw_circle(painter, moon_x, moon_y, radius, c[1], c[2], c[3], 1)
    end
    r.Rdraw_circle(painter, moon_x, moon_y, 32, 0.96, 0.84, 0.43, 1)
    r.Rdraw_circle(painter, moon_x - 9, moon_y - 7, 4, 0.77, 0.64, 0.26, 1)
    r.Rdraw_circle(painter, moon_x + 8, moon_y + 6, 3, 0.77, 0.64, 0.26, 1)
    r.Rdraw_rect(painter, 0, height - 26, width, 1, 0, 0.77, 0.64, 0.26, 0.7)
  end))
  r.Rcustom_set_paint_callback(w["sky"], sky_callback, nil)

  local function title_paint(name)
    local title = TITLE[name]
    return keep(ffi.cast("RPaintCallback", function(widget, painter, width, height)
      local from, to = rgb(title.from), rgb(title.to)
      for x = 0, width - 1, 4 do
        local c = mix(from, to, x / math.max(1, width - 1))
        r.Rdraw_rect(painter, x, 0, math.min(4, width - x), height, 0,
          c[1], c[2], c[3], 1)
      end
      -- stipple: dots on a 6 px grid
      for y = 2, height - 2, 6 do
        for x = 2, width - 2, 6 do
          if ((x + y) / 6) % 3 == 0 then
            r.Rdraw_rect(painter, x, y, 1, 1, 0, 0.05, 0.03, 0.08, 0.16)
          end
        end
      end
      -- the Tk windows have two buttons: close (×) and zoom (□)
      local buttons = { { "#E06C75", "×" }, { "#F2EEDF", "□" } }
      for i, button in ipairs(buttons) do
        local hot = state.hot_close[name] == i
        local c = rgb(button[1])
        local x = 4 + (i - 1) * 22
        r.Rdraw_rect(painter, x, 3, 18, 16, 0, c[1], c[2], c[3],
          hot and 1 or 0.92)
        r.Rdraw_rect_outline(painter, x, 3, 18, 16, 0, 1, 0.2, 0.15, 0.18, 0.6)
        r.Rdraw_text(painter, mono, 10, x + 5, 4, button[2], 0.17, 0.14, 0.16, 1)
      end
      -- title: {name} / {doc}, with a rule under the name
      r.Rdraw_text(painter, serif, 11, 76, 3, title.name .. " " .. title.doc,
        0.96, 0.94, 0.86, 1)
      r.Rdraw_line(painter, 76, height - 3, 76 + 17 * #title.name, height - 3, 1,
        0.96, 0.94, 0.86, 0.35)
    end))
  end

  local function frame_origin(name)
    local x, y, fw, fh = ffi.new("float[1]"), ffi.new("float[1]"),
                         ffi.new("float[1]"), ffi.new("float[1]")
    r.Rwidget_get_rect(w["frame." .. name], x, y, fw, fh)
    return x[0], y[0]
  end

  local function title_events(name)
    return keep(ffi.cast("RWidgetEventCallback", function(widget, event)
      local kind = tonumber(event.type)
      if kind == r.R_EVENT_MOUSE_MOVE then
        -- while dragging, let the move bubble to the desktop tracker: staying
        -- over the titlebar must still move the frame, or it jumps
        if state.drag then return 0 end
        local x, y = event.local_x, event.local_y
        local hot = 0
        if y >= 3 and y <= 19 then
          for i = 1, 2 do
            local bx = 4 + (i - 1) * 22
            if x >= bx and x <= bx + 18 then hot = i end
          end
        end
        if state.hot_close[name] ~= hot then
          state.hot_close[name] = hot
          r.Rwidget_invalidate(widget)
        end
        return 1
      elseif kind == r.R_EVENT_MOUSE_DOWN then
        local x, y = event.local_x, event.local_y
        if y >= 3 and y <= 19 then
          for i = 1, 2 do
            local bx = 4 + (i - 1) * 22
            if x >= bx and x <= bx + 18 then
              if i == 1 then r.Raction_fire("panel.hide." .. name, r.R_INVALID_ID) end
              if i == 2 then r.Raction_fire("panel.zoom." .. name, r.R_INVALID_ID) end
              return 1
            end
          end
        end
        -- a maximized frame stays put, as in the Tk version
        if state.zoom[name] then return 1 end
        -- the rest of the titlebar drags the window; the desktop tracks the move
        local fx, fy = frame_origin(name)
        state.active = name
        state.drag = { frame = w["frame." .. name], grab_x = event.x - fx,
                       grab_y = event.y - fy }
        return 1
      elseif kind == r.R_EVENT_MOUSE_UP then
        state.drag = nil
      end
      return 0
    end))
  end

  for _, name in ipairs({ "chat", "review", "term" }) do
    r.Rcustom_set_paint_callback(w["title." .. name], title_paint(name), nil)
    r.Rwidget_set_event_callback(w["title." .. name], title_events(name), nil)
  end

  -- Mouse events bubble to the desktop, so it can keep dragging a frame even
  -- when the pointer leaves its titlebar. Keys not consumed by a widget land
  -- here too: these are the Tk prototype's shortcuts.
  local desktop_events = keep(ffi.cast("RWidgetEventCallback", function(widget, event)
    local kind = tonumber(event.type)
    if kind == r.R_EVENT_MOUSE_MOVE and state.drag then
      local x, y, fw, fh = ffi.new("float[1]"), ffi.new("float[1]"),
                           ffi.new("float[1]"), ffi.new("float[1]")
      r.Rwidget_get_rect(state.drag.frame, x, y, fw, fh)
      local px = math.floor(math.max(0, math.min(1432 - fw[0],
        event.x - state.drag.grab_x)) + 0.5)
      local py = math.floor(math.max(0, math.min(752,
        event.y - state.drag.grab_y)) + 0.5)
      r.Rslot_set_position(state.drag.frame, px, py)
      return 1
    elseif kind == r.R_EVENT_MOUSE_UP then
      state.drag = nil
    elseif kind == r.R_EVENT_KEY_DOWN and event["repeat"] == 0 then
      local key, mod = tonumber(event.key), tonumber(event.modifiers)
      if mod == r.R_MOD_ALT then
        local action
        if key == r.R_KEY_1 then action = "chat.continue"
        elseif key == r.R_KEY_R then action = "chat.review"
        elseif key == r.R_KEY_P then action = "review.prev"
        elseif key == r.R_KEY_N then action = "review.next"
        elseif key == r.R_KEY_E then action = "term.focus" end
        if action then
          r.Raction_fire(action, r.R_INVALID_ID)
          return 1
        end
      elseif key == r.R_KEY_ESCAPE then
        r.Raction_fire("panel.hide." .. (state.active or "chat"), r.R_INVALID_ID)
        return 1
      end
    end
    return 0
  end))
  r.Rwidget_set_event_callback(w["desktop"], desktop_events, nil)

  local taskbar_art = keep(ffi.cast("RPaintCallback", function(widget, painter, width, height)
    local cx, cy = width * 0.5, height * 0.5
    -- the strip is 18 px tall: keep every ring inside its 9 px half-height
    for i = 9, 1, -1 do
      local strength = 0.22 * (1 - (i - 1) / 9)
      local c = mix(rgb("#3A3F4A"), rgb("#F5D76E"), strength)
      r.Rdraw_circle(painter, cx, cy, 6 + i * 0.33, c[1], c[2], c[3], 1)
    end
    r.Rdraw_circle(painter, cx, cy, 6, 0.96, 0.84, 0.43, 1)
    r.Rdraw_circle(painter, cx - 2, cy - 1, 1.5, 0.77, 0.64, 0.26, 1)
    r.Rdraw_circle(painter, cx + 2, cy + 1, 1, 0.77, 0.64, 0.26, 1)
    local segments = { "#7EC96F", "#7EC96F", "#7EC96F", "#D8B24E", "#D8B24E", "#4A4F5A" }
    for i, color in ipairs(segments) do
      local c = rgb(color)
      r.Rdraw_rect(painter, width - 150 + (i - 1) * 16, cy - 4, 12, 8, 1,
        c[1], c[2], c[3], 1)
    end
    r.Rdraw_rect(painter, width - 190, cy - 8, 22, 16, 1, 0.10, 0.09, 0.12, 1)
    r.Rdraw_text(painter, mono, 10, width - 185, cy - 7, "E", 0.96, 0.94, 0.86, 1)
  end))
  r.Rcustom_set_paint_callback(w["taskbar.art"], taskbar_art, nil)

  -- ---------------------------------------------------------------------- chat
  local function append_chat(who, message)
    local transcript = text(r.Rlabel_get_text(w["chat.markdown"]))
    r.Rlabel_set_text(w["chat.markdown"],
      transcript .. "\n\n**" .. who .. "**  " .. message)
    r.Rscroll_box_scroll_to_end(w["chat.scroll"])
    r.Rwidget_invalidate(w["chat.markdown"])
  end

  local function tokens_add(amount)
    local current = text(r.Rlabel_get_text(w["chat.tokens"]))
    local count = tonumber((current:gsub("[^0-9]", ""))) or 0
    r.Rlabel_set_text(w["chat.tokens"], string.format("%d tokens", count + amount))
  end

  bind("chat.send", function()
    if text(r.Rlabel_get_text(w["chat.status"])) == "thinking" then return end
    local message = text(r.Rtext_input_get_text(w["chat.input"]))
    if message == "" then return end
    r.Rtext_input_set_text(w["chat.input"], "")
    append_chat("YOU", message)
    r.Rlabel_set_text(w["chat.status"], "thinking")
    tokens_add(28)
    timer(0.6, 0, function()
      append_chat("ASSISTANT", REPLIES[(state.reply - 1) % #REPLIES + 1])
      state.reply = state.reply + 1
      r.Rlabel_set_text(w["chat.status"], "chat idle")
    end)
  end)

  bind("chat.continue", function()
    append_chat("ASSISTANT", REPLIES[1])
  end)

  bind("chat.review", function()
    r.Rtab_view_set_active(w["review.tabs"], 1)
    r.Rlabel_set_text(w["review.status"], "2 files changed since the last review")
    r.Raction_fire("panel.show.review", r.R_INVALID_ID)
  end)

  -- --------------------------------------------------------------- objectives
  local function update_objectives()
    local total, done = 0, 0
    for i = 1, 64 do
      local box = find("obj." .. i)
      if box == r.R_INVALID_ID then break end
      total = total + 1
      if r.Rcheckbox_is_checked(box) ~= 0 then done = done + 1 end
    end
    if total > 0 then r.Rprogress_bar_set_value(w["objectives.progress"], done / total) end
    r.Rlabel_set_text(w["objectives.status"], string.format("%d of %d complete", done, total))
  end

  bind("objective.changed", update_objectives)

  bind("objective.add", function()
    local title = text(r.Rtext_input_get_text(w["objectives.input"]))
    if title == "" then return end
    r.Rtext_input_set_text(w["objectives.input"], "")
    local index = 1
    while find("obj." .. index) ~= r.R_INVALID_ID do index = index + 1 end
    local box = r.Rwidget_create(r.R_WIDGET_CHECKBOX)
    r.Rwidget_set_name(box, "obj." .. index)
    r.Rcheckbox_set_text(box, title)
    r.Rwidget_add_child(r.Rwidget_get_parent(find("obj.1")), box)
    local callback = keep(ffi.cast("RCheckboxChangedCallback", function()
      update_objectives()
    end))
    r.Rcheckbox_set_changed_callback(box, callback, nil)
    update_objectives()
  end)

  -- ------------------------------------------------------------------- studio
  local function studio_state()
    local models = { "local · 14b", "frontier · fast", "frontier · deep" }
    local index = r.Rcombo_box_get_selected(w["studio.model"]) + 1
    local value = r.Rslider_get_value(w["studio.temperature"])
    local tools = r.Rcheckbox_is_checked(w["studio.tools"]) ~= 0
    local review = r.Rcheckbox_is_checked(w["studio.review"]) ~= 0
    r.Rlabel_set_text(w["studio.status"], string.format("v3 · %s · %.2f · tools %s · review %s",
      models[index] or models[1], value, tools and "on" or "off", review and "on" or "off"))
  end

  bind("studio.changed", studio_state)

  local accent_callback = keep(ffi.cast("RColorChangedCallback", function(_, cr, cg, cb)
    r.Rtheme_set_accent(cr, cg, cb)
    r.Rlabel_set_text(w["studio.status"], string.format("accent #%02X%02X%02X",
      math.floor(cr * 255 + 0.5), math.floor(cg * 255 + 0.5), math.floor(cb * 255 + 0.5)))
  end))
  r.Rcolor_picker_set_changed_callback(w["studio.accent"], accent_callback, nil)

  -- ------------------------------------------------------------------- review
  local hunk = 1
  local function review_hunk(step)
    hunk = math.max(1, math.min(1, hunk + step))
    r.Rlabel_set_text(w["review.status"], string.format("hunk %d/1 · terrain.py", hunk))
  end
  bind("review.prev", function() review_hunk(-1) end)
  bind("review.next", function() review_hunk(1) end)
  bind("review.commit", function()
    r.Rlabel_set_text(w["review.status"], "committed · 2 files reviewed")
    local previous = text(r.Rtext_editor_get_text(w["term.output"]))
    r.Rtext_editor_set_text(w["term.output"],
      previous .. "✓ review committed · 2 files\n~/renderer $\n")
  end)

  -- ----------------------------------------------------------------- terminal
  bind("term.run", function()
    local line = text(r.Rtext_input_get_text(w["term.input"]))
    r.Rtext_input_set_text(w["term.input"], "")
    local out = function(s)
      local previous = text(r.Rtext_editor_get_text(w["term.output"]))
      r.Rtext_editor_set_text(w["term.output"], previous .. s .. "\n")
    end
    if line == "" then
      out("commands: help · ls · cat terrain.py · bake · clear")
      out("~/renderer $ ")
      return
    end
    if line == "clear" then
      r.Rtext_editor_set_text(w["term.output"], "~/renderer $ ")
      return
    end
    out("~/renderer $ " .. line)
    if line == "help" then
      out("commands: help  ls  cat terrain.py  bake  ./bake.sh  clear")
    elseif line == "ls" then
      out("terrain.py   sky.py   out/")
    elseif line == "cat terrain.py" then
      out("def ridged(x, octaves=3): ...")
    elseif line == "bake" or line == "./bake.sh" then
      out("baking valley-dusk   seed 1129 · 3 octaves · fog 0.3")
      out("terrain   ████████████████   done   25 ms")
      out("fog       ████████████████   done    6 ms")
      out("sky       ████████████████   done    4 ms")
      out("64 tiles in 2.1 s (was 3.4 s) → out/valley-dusk.png")
      r.Rprogress_bar_set_value(w["term.progress"], 1)
      r.Rlabel_set_text(w["term.badge"], "done")
    else
      out("command not found: " .. line)
    end
    out("~/renderer $ ")
  end)

  local graph_callback = keep(ffi.cast("RWidgetEventCallback", function(widget, event)
    if event.type == r.R_EVENT_MOUSE_DOWN then
      r.Rlabel_set_text(w["graph.status"], "inspecting the event graph · click a pin to follow a link")
    end
    return 0
  end))
  r.Rwidget_set_event_callback(w["graph"], graph_callback, nil)

  -- ---------------------------------------------------------------- panels/chips
  local TABS = { goals = { w["chat.tabs"], 1 }, studio = { w["chat.tabs"], 2 },
                 graph = { w["term.tabs"], 1 }, chat = { w["chat.tabs"], 0 },
                 term = { w["term.tabs"], 0 } }
  local FRAMES = { chat = w["frame.chat"], review = w["frame.review"], term = w["frame.term"] }
  local function frame_for(name)
    return FRAMES[name] or (name == "goals" or name == "studio") and w["frame.chat"] or w["frame.term"]
  end
  local function show(name)
    local entry = TABS[name]
    if entry then r.Rtab_view_set_active(entry[1], entry[2]) end
    r.Rwidget_set_visibility(frame_for(name), r.R_VISIBLE)
  end
  for _, name in ipairs({ "chat", "review", "term", "goals", "studio", "graph" }) do
    bind("panel.show." .. name, function() show(name) end)
    bind("panel.hide." .. name, function()
      r.Rwidget_set_visibility(frame_for(name), r.R_COLLAPSED)
    end)
    bind("panel.toggle." .. name, function()
      local frame = frame_for(name)
      if r.Rwidget_get_visibility(frame) == r.R_VISIBLE then
        r.Rwidget_set_visibility(frame, r.R_COLLAPSED)
      else
        show(name)
      end
    end)
  end

  -- Zoom mirrors the Tk window's square button: the frame fills the desktop
  -- above the taskbar, and the other frames are hidden so it is really on top
  -- (Raven has no z-order API for Canvas children). Restore brings them back.
  local function rect_of(widget)
    local x, y, fw, fh = ffi.new("float[1]"), ffi.new("float[1]"),
                         ffi.new("float[1]"), ffi.new("float[1]")
    r.Rwidget_get_rect(widget, x, y, fw, fh)
    return x[0], y[0], fw[0], fh[0]
  end
  for _, name in ipairs({ "chat", "review", "term" }) do
    bind("panel.zoom." .. name, function()
      local frame = FRAMES[name]
      if state.zoom[name] then
        local saved = state.zoom[name]
        r.Rslot_set_position(frame, saved.x, saved.y)
        r.Rslot_set_size(frame, saved.w, saved.h)
        for other, visible in pairs(saved.others) do
          r.Rwidget_set_visibility(FRAMES[other],
            visible and r.R_VISIBLE or r.R_COLLAPSED)
        end
        state.zoom[name] = nil
      else
        local x, y, fw, fh = rect_of(frame)
        local dx, dy, dw = rect_of(w["desktop"])
        local _, taskbar_y = rect_of(w["taskbar"])
        state.zoom[name] = { x = x, y = y, w = fw, h = fh, others = {} }
        for other, other_frame in pairs(FRAMES) do
          if other ~= name then
            state.zoom[name].others[other] =
              r.Rwidget_get_visibility(other_frame) == r.R_VISIBLE
            r.Rwidget_set_visibility(other_frame, r.R_COLLAPSED)
          end
        end
        r.Rslot_set_position(frame, dx + 8, dy + 8)
        r.Rslot_set_size(frame, dw - 16, taskbar_y - dy - 16)
      end
    end)
  end

  bind("term.focus", function()
    show("term")
    r.Rwidget_focus(w["term.input"])
  end)

  -- Return sends the line; Ctrl+Enter is the review commit from the Tk version.
  local function input_events(action)
    return keep(ffi.cast("RWidgetEventCallback", function(widget, event)
      -- clicking an input must actually focus it before Return is pressed
      if event.type == r.R_EVENT_MOUSE_DOWN then
        r.Rwidget_focus(widget)
        return 0
      end
      if event.type ~= r.R_EVENT_KEY_DOWN or event["repeat"] ~= 0 then return 0 end
      if tonumber(event.key) ~= r.R_KEY_ENTER then return 0 end
      if tonumber(event.modifiers) == r.R_MOD_CTRL then
        r.Raction_fire("review.commit", r.R_INVALID_ID)
      else
        r.Raction_fire(action, r.R_INVALID_ID)
      end
      return 1
    end))
  end
  r.Rwidget_set_event_callback(w["chat.input"], input_events("chat.send"), nil)
  r.Rwidget_set_event_callback(w["term.input"], input_events("term.run"), nil)

  local clock_callback = keep(ffi.cast("RTimerCallback", function()
    r.Rlabel_set_text(w["taskbar.clock"], os.date("%H:%M"))
  end))
  state.timers[#state.timers + 1] = r.Rtimer_create(1.0, 1, clock_callback, nil)

  update_objectives()
  studio_state()
  r.Rdraw_frame()
  return state
end

function M.stop(state)
  if state then
    for _, timer in ipairs(state.timers) do r.Rtimer_destroy(timer) end
  end
  r.Rshutdown()
end

function M.run(args)
  local test = false
  for _, value in ipairs(args or {}) do
    if value == "--test" then test = true end
  end
  local state = M.start({ test = test })
  if test then
    r.Rdraw_frame()
    print("paperterminal: ok")
  else
    while r.Rwait_frame(-1.0) ~= 0 do end
  end
  M.stop(state)
end

if not PAPERTERMINAL_NO_MAIN then M.run(arg or {}) end
return M
