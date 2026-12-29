-- Dreamdeck: a mock multi-agent workspace in Raven, driven from LuaJIT.
--
--   scripts/samples.sh luajit dreamdeck              open the window
--   scripts/samples.sh luajit dreamdeck --test       headless checks (selftest.lua)
--
-- The interface is described in ui.xml; this file finds its named widgets and
-- gives them their behavior. Both halves use the same public API: XML builds
-- the tree, Lua keeps the references and reacts to what happens in it.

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

local function hex(color)
  local value = tonumber(color:gsub("#", ""), 16)
  return bit.rshift(value, 16) / 255, bit.band(bit.rshift(value, 8), 255) / 255,
         bit.band(value, 255) / 255
end

local PALETTE = {
  dusk  = { window = "#16102E", panel = "#2A2340", text = "#F2EEDF", dim = "#A7A0B8",
            control = "#3A3F4A", accent = "#D8B24E", border = "#3B2A63",
            tab = "#D9D0F5", code = "#E7E0CD", popup = "#F7F3E6", selection = "#D9D0F5",
            pressed = "#D9D0F5" },
  paper = { window = "#F2EEDF", panel = "#F7F3E6", text = "#2B2822", dim = "#7A7466",
            control = "#E7E0CD", accent = "#E8925A", border = "#3B2A63",
            tab = "#E7D9A8", code = "#E7E0CD", popup = "#F7F3E6", selection = "#D9D0F5",
            pressed = "#D9D0F5" },
}

local TERM_HELP = "commands: help  ls  cat terrain.py  bake  clear"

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

  r.Rtheme_set_dark(1)
  r.Rtheme_set_metric(r.R_METRIC_FONT_SIZE, 13.0)
  r.Rtheme_set_metric(r.R_METRIC_ROW_HEIGHT, 24.0)
  r.Rtheme_set_metric(r.R_METRIC_CONTROL_HEIGHT, 26.0)

  local window = r.Rwindow_create_from_xml_file(scriptDir() .. "ui.xml")
  if window == r.R_INVALID_ID then
    local _, detail = r.Rerror_get_last()
    r.Rshutdown()
    error("cannot create window from ui.xml: " .. text(detail))
  end

  -- The content would like more room than the mockup's 1440x860; pin it so
  -- the panes scroll instead of growing the window past the screen.
  r.Rwindow_set_size(window, 1440, 860)

  local state = { window = window, w = {}, callbacks = {}, timers = {}, paper = false }
  local w = state.w
  local function find(name) return r.Rwidget_find(window, name) end
  for _, name in ipairs({
    "dock", "header.mode", "header.clock",
    "chat.markdown", "chat.input", "chat.send", "chat.threads",
    "chat.status", "chat.tokens", "chat.choice1", "chat.choice2",
    "review.tabs", "review.diff", "review.status", "review.files",
    "term.output", "term.input", "term.progress", "term.badge",
    "graph", "graph.status", "objectives.progress", "objectives.input",
    "studio.model", "studio.temperature", "studio.tools", "studio.review",
    "studio.accent", "studio.status", "objectives.status", "review.commit",
    "minimap", "render",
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
      if not ok then print("dreamdeck: " .. name .. ": " .. tostring(err)) end
    end))
    r.Raction_bind(name, callback, nil)
  end

  local function timer(seconds, repeat_, handler)
    local callback = keep(ffi.cast("RTimerCallback", function(timer_id)
      local ok, err = pcall(handler, timer_id)
      if not ok then print("dreamdeck: timer: " .. tostring(err)) end
    end))
    local id = r.Rtimer_create(seconds, repeat_, callback, nil)
    state.timers[#state.timers + 1] = id
    return id
  end

  local function write_terminal(line)
    local previous = text(r.Rtext_editor_get_text(w["term.output"]))
    r.Rtext_editor_set_text(w["term.output"], previous .. line .. "\n")
  end

  -- ---------------------------------------------------------------- theme
  local function apply_theme()
    local palette = PALETTE[state.paper and "paper" or "dusk"]
    r.Rtheme_set_dark(state.paper and 0 or 1)
    local roles = {
      { r.R_COLOR_WINDOW, palette.window }, { r.R_COLOR_PANEL, palette.panel },
      { r.R_COLOR_TEXT, palette.text }, { r.R_COLOR_TEXT_DISABLED, palette.dim },
      { r.R_COLOR_TEXT_PLACEHOLDER, palette.dim }, { r.R_COLOR_CONTROL, palette.control },
      { r.R_COLOR_CONTROL_HOVERED, palette.control },
      { r.R_COLOR_CONTROL_PRESSED, palette.pressed }, { r.R_COLOR_INPUT, palette.control },
      { r.R_COLOR_ACCENT, palette.accent }, { r.R_COLOR_BORDER, palette.border },
      { r.R_COLOR_SELECTION, palette.selection }, { r.R_COLOR_HEADER, palette.panel },
      { r.R_COLOR_TAB_ACTIVE, palette.tab }, { r.R_COLOR_CODE, palette.code },
      { r.R_COLOR_POPUP, palette.popup }, { r.R_COLOR_POPUP_BORDER, palette.border },
    }
    for _, role in ipairs(roles) do
      local cr, cg, cb = hex(role[2])
      r.Rtheme_set_color(role[1], cr, cg, cb, 1)
    end
    local ar, ag, ab = hex(palette.accent)
    r.Rtheme_set_accent(ar, ag, ab)
    r.Rlabel_set_text(w["header.mode"], state.paper and "PAPER" or "DUSK")
  end

  -- ---------------------------------------------------------------- chat
  local function append_chat(who, message)
    local transcript = text(r.Rlabel_get_text(w["chat.markdown"]))
    r.Rlabel_set_text(w["chat.markdown"],
      transcript .. "\n\n**" .. who .. "**  " .. message)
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
      append_chat("ASSISTANT", "Done. Three octaves, fog at 0.3; the far ridge keeps its silhouette.")
      r.Rlabel_set_text(w["chat.status"], "idle")
      r.Rwidget_invalidate(w["chat.markdown"])
    end)
  end)

  bind("chat.continue", function()
    append_chat("ASSISTANT", "Continuing with the current settings.")
    r.Rlabel_set_text(w["chat.status"], "idle")
  end)

  bind("chat.review", function()
    r.Rtab_view_set_active(w["review.tabs"], 1)
    r.Rlabel_set_text(w["review.status"], "2 files changed since the last review")
    r.Raction_fire("panel.show.review", r.R_INVALID_ID)
  end)

  bind("chat.thread", function()
    r.Rlabel_set_text(w["chat.status"], "thread opened")
  end)

  -- ---------------------------------------------------------------- review
  local hunk = 1
  local function review_hunk(step)
    hunk = math.max(1, math.min(1, hunk + step))
    r.Rlabel_set_text(w["review.status"], string.format("hunk %d/1 · terrain.py", hunk))
  end
  bind("review.prev", function() review_hunk(-1) end)
  bind("review.next", function() review_hunk(1) end)
  bind("review.commit", function()
    r.Rlabel_set_text(w["review.status"], "committed · 2 files reviewed")
    write_terminal("✓ review committed · 2 files")
  end)

  -- ---------------------------------------------------------------- terminal
  bind("term.run", function()
    local line = text(r.Rtext_input_get_text(w["term.input"]))
    r.Rtext_input_set_text(w["term.input"], "")
    if line == "" then return end
    if line == "clear" then
      r.Rtext_editor_set_text(w["term.output"], "~/renderer $ ")
      return
    end
    write_terminal("~/renderer $ " .. line)
    if line == "help" then
      write_terminal(TERM_HELP)
    elseif line == "ls" then
      write_terminal("terrain.py   sky.py   out/")
    elseif line == "cat terrain.py" then
      write_terminal("def ridged(x, octaves=3): ...")
    elseif line == "bake" then
      write_terminal("baking valley-dusk   seed 1129 · 3 octaves · fog 0.3")
      write_terminal("terrain   ████████████████   done   25 ms")
      write_terminal("fog       ████████████████   done    6 ms")
      write_terminal("sky       ████████████████   done    4 ms")
      write_terminal("64 tiles in 2.1 s (was 3.4 s) → out/valley-dusk.png")
      r.Rprogress_bar_set_value(w["term.progress"], 1)
      r.Rlabel_set_text(w["term.badge"], "done")
    else
      write_terminal("command not found: " .. line)
    end
    write_terminal("~/renderer $ ")
  end)

  -- ---------------------------------------------------------------- objectives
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
    local container = r.Rwidget_get_parent(find("obj.1"))
    r.Rwidget_add_child(container, box)
    -- Created in Lua: its callback is set here instead of in XML.
    local callback = keep(ffi.cast("RCheckboxChangedCallback", function()
      update_objectives()
    end))
    r.Rcheckbox_set_changed_callback(box, callback, nil)
    update_objectives()
  end)

  -- ---------------------------------------------------------------- studio
  local function studio_state()
    local model = { "local · 14b", "frontier · fast", "frontier · deep" }
    local index = r.Rcombo_box_get_selected(w["studio.model"]) + 1
    local value = r.Rslider_get_value(w["studio.temperature"])
    local tools = r.Rcheckbox_is_checked(w["studio.tools"]) ~= 0
    local review = r.Rcheckbox_is_checked(w["studio.review"]) ~= 0
    r.Rlabel_set_text(w["studio.status"], string.format("v3 · %s · %.2f · tools %s · review %s",
      model[index] or model[1], value, tools and "on" or "off", review and "on" or "off"))
  end

  bind("studio.changed", studio_state)

  local accent_callback = keep(ffi.cast("RColorChangedCallback", function(_, cr, cg, cb)
    r.Rtheme_set_accent(cr, cg, cb)
    r.Rlabel_set_text(w["studio.status"], string.format("accent #%02X%02X%02X",
      math.floor(cr * 255 + 0.5), math.floor(cg * 255 + 0.5), math.floor(cb * 255 + 0.5)))
  end))
  r.Rcolor_picker_set_changed_callback(find("studio.accent"), accent_callback, nil)

  -- ---------------------------------------------------------------- graph & images
  local graph_callback = keep(ffi.cast("RWidgetEventCallback", function(widget, event)
    if event.type == r.R_EVENT_MOUSE_DOWN then
      r.Rlabel_set_text(w["graph.status"], "inspecting the event graph · click a pin to follow a link")
    end
    return 0
  end))
  r.Rwidget_set_event_callback(w["graph"], graph_callback, nil)

  bind("image.open", function()
    r.Raction_fire("panel.show.review", r.R_INVALID_ID)
    r.Rtab_view_set_active(w["review.tabs"], 1)
    r.Rlabel_set_text(w["review.status"], "valley-dusk.png opened at actual size")
  end)
  bind("image.download", function()
    r.Rlabel_set_text(w["review.status"], "saved to out/valley-dusk.png")
  end)

  -- ---------------------------------------------------------------- header
  bind("theme.toggle", function()
    state.paper = not state.paper
    apply_theme()
  end)

  bind("app.quit", function() r.Rquit(0) end)

  for _, name in ipairs({ "chat", "review", "term", "graph", "objectives", "studio" }) do
    bind("panel.show." .. name, function()
      local panel = find("panel." .. name)
      r.Rdock_area_open_panel(w["dock"], panel)
      r.Rdock_area_show_panel(w["dock"], panel)
    end)
  end

  local clock_callback = keep(ffi.cast("RTimerCallback", function()
    r.Rlabel_set_text(w["header.clock"], os.date("%H:%M"))
  end))
  state.timers[#state.timers + 1] = r.Rtimer_create(1.0, 1, clock_callback, nil)

  -- ---------------------------------------------------------------- minimap
  local paint = keep(ffi.cast("RPaintCallback", function(widget, painter, width, height)
    local font = r.Rfont_get_monospace()
    local function swatch(x, color, label)
      local cr, cg, cb = hex(color)
      r.Rdraw_rect(painter, x, 8, 18, 10, 2, cr, cg, cb, 1)
      r.Rdraw_text(painter, font, 9, x + 24, 6, label, 0.78, 0.78, 0.84, 1)
    end
    swatch(8, "#7EC96F", "running")
    swatch(142, "#D8B24E", "needs you")
    swatch(304, "#E06C75", "blocked")
    r.Rdraw_rect_outline(painter, 4, 4, width - 8, height - 8, 2, 1,
      0.32, 0.30, 0.45, 1)
  end))
  r.Rcustom_set_paint_callback(w["minimap"], paint, nil)

  apply_theme()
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
    print("dreamdeck: ok")
  else
    while r.Rwait_frame(-1.0) ~= 0 do end
  end
  M.stop(state)
end

if not DREAMDECK_NO_MAIN then M.run(arg or {}) end
return M
