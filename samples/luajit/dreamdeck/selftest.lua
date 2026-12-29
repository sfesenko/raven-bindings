-- Headless checks for the dreamdeck sample.
--
--   scripts/samples.sh luajit dreamdeck --test
--
-- The sample is loaded as a module so the checks can walk its widget tree and
-- fire its actions without opening a window or starting a GPU.

local source = debug.getinfo(1, "S").source
if source:sub(1, 1) == "@" then source = source:sub(2) end
local here = source:match("^(.*[/\\])") or "./"

DREAMDECK_NO_MAIN = true
package.path = here .. "?.lua;" .. package.path
local app = require("dreamdeck")
local r = app.r

local checks = 0
local function check(condition, message)
  checks = checks + 1
  if not condition then error("dreamdeck: " .. message, 2) end
end

local state = app.start({ test = true })
check(state.window ~= r.R_INVALID_ID, "no window was created")

local function find(name) return r.Rwidget_find(state.window, name) end
local function has(name, kind)
  local widget = find(name)
  check(widget ~= r.R_INVALID_ID, "missing widget " .. name)
  if kind then
    check(r.Rwidget_get_type(widget) == kind, "wrong type for " .. name)
  end
  return widget
end

has("dock", r.R_WIDGET_DOCK_AREA)
has("chat.markdown", r.R_WIDGET_LABEL)
has("chat.input", r.R_WIDGET_TEXT_INPUT)
has("chat.send", r.R_WIDGET_BUTTON)
has("chat.threads", r.R_WIDGET_LIST_VIEW)
has("review.diff", r.R_WIDGET_DIFF_VIEW)
has("review.tabs", r.R_WIDGET_TAB_VIEW)
has("term.output", r.R_WIDGET_TEXT_EDITOR)
has("term.input", r.R_WIDGET_TEXT_INPUT)
has("term.progress", r.R_WIDGET_PROGRESSBAR)
has("graph", r.R_WIDGET_NODE_GRAPH)
has("objectives.progress", r.R_WIDGET_PROGRESSBAR)
has("studio.model", r.R_WIDGET_COMBO_BOX)
has("studio.temperature", r.R_WIDGET_SLIDER)
has("studio.tools", r.R_WIDGET_CHECKBOX)
has("minimap", r.R_WIDGET_CUSTOM)
has("render", r.R_WIDGET_IMAGE)

local ffi = require("ffi")
local function text_of(ptr) return ptr == nil and "" or tostring(ffi.string(ptr)) end
local function label(name) return text_of(r.Rlabel_get_text(find(name))) end
local function fire(name)
  r.Raction_fire(name, r.R_INVALID_ID)
  r.Rdraw_frame()
end

local function color_role(name)
  local cr, cg, cb, ca = ffi.new("float[1]"), ffi.new("float[1]"),
                         ffi.new("float[1]"), ffi.new("float[1]")
  r.Rtheme_get_color(r[name], cr, cg, cb, ca)
  return { r = cr[0], g = cg[0], b = cb[0], a = ca[0] }
end
local function luminance(c) return 0.2126 * c.r + 0.7152 * c.g + 0.0722 * c.b end
local function distance(a, b)
  return math.abs(a.r - b.r) + math.abs(a.g - b.g) + math.abs(a.b - b.b)
end
local function check_legible_theme(which)
  local tab = color_role("R_COLOR_TAB_ACTIVE")
  check(luminance(tab) > 0.55, which .. ": active tab paints a dark box")
check(luminance(color_role("R_COLOR_CONTROL_PRESSED")) > 0.5,
      which .. ": a pressed button paints a dark box")
  local code = color_role("R_COLOR_CODE")
  check(luminance(code) > 0.55 or code.a < 0.5, which .. ": inline code paints a dark box")
  local popup = color_role("R_COLOR_POPUP")
  check(luminance(popup) > 0.55 and popup.a > 0.9, which .. ": popup is not a light opaque surface")
  local selection, accent = color_role("R_COLOR_SELECTION"), color_role("R_COLOR_ACCENT")
  check(distance(selection, accent) > 0.15, which .. ": selection is just the accent color")
end

-- chat: a message joins the transcript and the token counter moves
local transcript = label("chat.markdown")
local tokens = label("chat.tokens")
r.Rtext_input_set_text(find("chat.input"), "What about the sky?")
fire("chat.send")
check(label("chat.markdown"):find("What about the sky?", 1, true) ~= nil,
      "sent message was not added to the transcript")
check(label("chat.tokens") ~= tokens, "token counter did not move")

-- the review choice opens the diff tab
r.Rtab_view_set_active(find("review.tabs"), 0)
fire("chat.review")
check(r.Rtab_view_get_active(find("review.tabs")) == 1, "review choice did not open the diff")
check(label("review.status"):find("2 files", 1, true) ~= nil, "review status did not update")

-- terminal commands write output and finish the bake
r.Rtext_input_set_text(find("term.input"), "help")
fire("term.run")
check(text_of(r.Rtext_editor_get_text(find("term.output"))):find("commands:", 1, true) ~= nil,
      "help did not print its commands")
r.Rtext_input_set_text(find("term.input"), "bake")
fire("term.run")
check(text_of(r.Rtext_editor_get_text(find("term.output"))):find("64 tiles", 1, true) ~= nil,
      "bake did not print its summary")
check(text_of(r.Rlabel_get_text(find("term.badge"))) == "done", "bake badge is not done")
check(r.Rprogress_bar_get_value(find("term.progress")) == 1, "bake progress is not complete")

-- objectives: adding one changes the plan and its progress
r.Rtext_input_set_text(find("objectives.input"), "Compare sky.py")
fire("objective.add")
check(find("obj.4") ~= r.R_INVALID_ID, "new objective checkbox was not added")
check(r.Rprogress_bar_get_value(find("objectives.progress")) == 0.5,
      "objective progress was not recalculated")

-- studio controls report their state
r.Rslider_set_value(find("studio.temperature"), 0.75)
fire("studio.changed")
check(label("studio.status"):find("0.75", 1, true) ~= nil, "studio did not report the slider")

-- the theme button flips between paper and dusk, and both stay legible
check_legible_theme("dusk")
local dusk_backdrop = color_role("R_COLOR_WINDOW")
fire("theme.toggle")
check(label("header.mode") == "PAPER", "theme did not switch to paper")
check_legible_theme("paper")
local paper_backdrop = color_role("R_COLOR_WINDOW")
check(luminance(paper_backdrop) - luminance(dusk_backdrop) > 0.4,
      "the two themes do not change the window backdrop")
fire("theme.toggle")
check(label("header.mode") == "DUSK", "theme did not switch back")
check_legible_theme("dusk")

-- keyboard: Ctrl+T flips the theme through the menu shortcut
r.Rwindow_inject_key(state.window, r.R_KEY_T, 1, r.R_MOD_CTRL)
r.Rwindow_inject_key(state.window, r.R_KEY_T, 0, r.R_MOD_CTRL)
r.Rdraw_frame()
check(label("header.mode") == "PAPER", "the T key did not toggle the theme")
fire("theme.toggle")

-- header chips show hidden panels again
r.Rdock_area_hide_panel(find("dock"), find("panel.graph"))
fire("panel.show.graph")
check(r.Rdock_area_is_panel_shown(find("dock"), find("panel.graph")) ~= 0,
      "the GRAPH chip did not restore its panel")

app.stop(state)
print(string.format("dreamdeck: %d checks ok", checks))
