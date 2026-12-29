-- Headless checks for the paperterminal sample.
--
--   scripts/samples.sh luajit paperterminal --test
--
-- The sample is loaded as a module so the checks can walk its widget tree and
-- fire its actions without opening a window or starting a GPU.

local source = debug.getinfo(1, "S").source
if source:sub(1, 1) == "@" then source = source:sub(2) end
local here = source:match("^(.*[/\\])") or "./"

PAPERTERMINAL_NO_MAIN = true
package.path = here .. "?.lua;" .. package.path
local app = require("paperterminal")
local r = app.r
local ffi = require("ffi")

local checks = 0
local function check(condition, message)
  checks = checks + 1
  if not condition then error("paperterminal: " .. message, 2) end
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
local function rect(name)
  local x, y, w, h = ffi.new("float[1]"), ffi.new("float[1]"),
                     ffi.new("float[1]"), ffi.new("float[1]")
  r.Rwidget_get_rect(find(name), x, y, w, h)
  return { x = x[0], y = y[0], w = w[0], h = h[0] }
end
local function near_rect(name, x, y, w, h, what)
  local got = rect(name)
  check(math.abs(got.x - x) < 1 and math.abs(got.y - y) < 1 and
        math.abs(got.w - w) < 1 and math.abs(got.h - h) < 1,
        string.format("%s is at %.0f,%.0f %.0fx%.0f, wanted %d,%d %dx%d",
          what or name, got.x, got.y, got.w, got.h, x, y, w, h))
end
local function text_of(ptr) return ptr == nil and "" or tostring(ffi.string(ptr)) end
local function label(name) return text_of(r.Rlabel_get_text(find(name))) end
local function fire(name)
  r.Raction_fire(name, r.R_INVALID_ID)
  r.Rdraw_frame()
end

-- desktop geometry: a dusk desktop with three framed windows and a taskbar
has("desktop", r.R_WIDGET_CANVAS)
has("sky", r.R_WIDGET_CUSTOM)
near_rect("frame.chat", 8, 8, 580, 760, "chat frame")
near_rect("frame.review", 596, 8, 836, 462, "review frame")
near_rect("frame.term", 596, 478, 836, 290, "terminal frame")
near_rect("taskbar", 0, 776, 1440, 34, "taskbar")

-- all six panes are reachable from the three windows
has("chat.tabs", r.R_WIDGET_TAB_VIEW)
has("term.tabs", r.R_WIDGET_TAB_VIEW)
has("review.tabs", r.R_WIDGET_TAB_VIEW)
has("chat.markdown", r.R_WIDGET_LABEL)
has("chat.input", r.R_WIDGET_TEXT_INPUT)
has("chat.send", r.R_WIDGET_BUTTON)
has("obj.1", r.R_WIDGET_CHECKBOX)
has("objectives.input", r.R_WIDGET_TEXT_INPUT)
has("objectives.progress", r.R_WIDGET_PROGRESSBAR)
has("studio.model", r.R_WIDGET_COMBO_BOX)
has("studio.temperature", r.R_WIDGET_SLIDER)
has("studio.tools", r.R_WIDGET_CHECKBOX)
has("studio.accent", r.R_WIDGET_COLOR_PICKER)
has("review.diff", r.R_WIDGET_DIFF_VIEW)
has("review.commit", r.R_WIDGET_BUTTON)
has("term.output", r.R_WIDGET_TEXT_EDITOR)
has("term.input", r.R_WIDGET_TEXT_INPUT)
has("term.progress", r.R_WIDGET_PROGRESSBAR)
has("graph", r.R_WIDGET_NODE_GRAPH)
has("taskbar.clock", r.R_WIDGET_LABEL)
has("title.chat", r.R_WIDGET_CUSTOM)

-- the extra panes live in tabs on the chat and terminal windows
fire("panel.show.goals")
check(r.Rtab_view_get_active(find("chat.tabs")) == 1, "GOALS tab was not selected")
fire("panel.show.studio")
check(r.Rtab_view_get_active(find("chat.tabs")) == 2, "STUDIO tab was not selected")
fire("panel.show.graph")
check(r.Rtab_view_get_active(find("term.tabs")) == 1, "GRAPH tab was not selected")
fire("panel.show.chat")
check(r.Rtab_view_get_active(find("chat.tabs")) == 0, "CHAT tab was not restored")

-- chat: a message joins the transcript and the token counter moves
local transcript, tokens = label("chat.markdown"), label("chat.tokens")
r.Rtext_input_set_text(find("chat.input"), "What about the sky?")
fire("chat.send")
check(label("chat.markdown"):find("What about the sky?", 1, true) ~= nil,
      "sent message was not added to the transcript")
check(label("chat.tokens") ~= tokens, "token counter did not move")

-- review: the review choice opens the diff and commit writes to the terminal
r.Rtab_view_set_active(find("review.tabs"), 0)
fire("chat.review")
check(r.Rtab_view_get_active(find("review.tabs")) == 1, "review choice did not open the diff")
fire("review.commit")
check(label("review.status"):find("committed", 1, true) ~= nil, "commit did not update the status")
check(text_of(r.Rtext_editor_get_text(find("term.output"))):find("review committed", 1, true) ~= nil,
      "commit did not write to the terminal")

-- terminal commands write output and finish the bake
r.Rtext_input_set_text(find("term.input"), "help")
fire("term.run")
check(text_of(r.Rtext_editor_get_text(find("term.output"))):find("commands:", 1, true) ~= nil,
      "help did not print its commands")
r.Rtext_input_set_text(find("term.input"), "bake")
fire("term.run")
check(text_of(r.Rtext_editor_get_text(find("term.output"))):find("64 tiles", 1, true) ~= nil,
      "bake did not print its summary")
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

-- pressing Enter on an empty prompt still gives feedback
local before_empty = text_of(r.Rtext_editor_get_text(find("term.output")))
r.Rtext_input_set_text(find("term.input"), "")
fire("term.run")
check(text_of(r.Rtext_editor_get_text(find("term.output"))):find("commands:", 1, true) ~= nil,
      "an empty prompt gave no feedback")
check(text_of(r.Rtext_editor_get_text(find("term.output"))) ~= before_empty,
      "an empty prompt did not change the terminal")

-- every taskbar chip toggles its frame, not just the three main ones
fire("panel.toggle.goals")
check(r.Rwidget_get_visibility(find("frame.chat")) == r.R_COLLAPSED,
      "the GOALS chip did not hide its frame")
fire("panel.toggle.goals")
check(r.Rwidget_get_visibility(find("frame.chat")) == r.R_VISIBLE,
      "the GOALS chip did not restore its frame")
fire("panel.show.chat")

-- taskbar chips hide and restore a frame
fire("panel.toggle.review")
check(r.Rwidget_get_visibility(find("frame.review")) == r.R_COLLAPSED,
      "taskbar chip did not hide the review frame")
fire("panel.toggle.review")
check(r.Rwidget_get_visibility(find("frame.review")) == r.R_VISIBLE,
      "taskbar chip did not restore the review frame")

-- the palette never paints the dark near-black boxes from the default theme
local function color_role(name)
  local cr, cg, cb, ca = ffi.new("float[1]"), ffi.new("float[1]"),
                         ffi.new("float[1]"), ffi.new("float[1]")
  r.Rtheme_get_color(r[name], cr, cg, cb, ca)
  return { r = cr[0], g = cg[0], b = cb[0], a = ca[0] }
end
local function luminance(c) return 0.2126 * c.r + 0.7152 * c.g + 0.0722 * c.b end
check(luminance(color_role("R_COLOR_TAB_ACTIVE")) > 0.55, "active tab paints a dark box")
check(luminance(color_role("R_COLOR_CODE")) > 0.55, "inline code paints a dark box")

-- dark controls need dark surfaces: light text on a cream input is invisible
local function widget_color(name, role)
  local c = ffi.new("float[4]")
  r.Rwidget_get_color(find(name), role, c, c + 1, c + 2, c + 3)
  return { r = c[0], g = c[1], b = c[2] }
end
check(luminance(widget_color("frame.term", r.R_COLOR_TEXT)) < 0.4,
      "terminal frame forces light text onto cream controls")
check(luminance(widget_color("taskbar", r.R_COLOR_TEXT)) < 0.4,
      "taskbar forces light text onto cream chips")
for _, name in ipairs({ "term.output", "term.input" }) do
  check(luminance(widget_color(name, r.R_COLOR_INPUT)) < 0.35,
        name .. " has a light input surface")
  check(luminance(widget_color(name, r.R_COLOR_TEXT)) > 0.6,
        name .. " has dark text on its dark surface")
end
check(luminance(widget_color("term.tabs", r.R_COLOR_TEXT)) < 0.4,
      "terminal tabs have light text on a cream tab strip")
check(luminance(widget_color("term.run", r.R_COLOR_CONTROL)) < 0.4,
      "the RUN button has a cream surface at rest")
check(luminance(widget_color("term.run", r.R_COLOR_CONTROL_HOVERED)) < 0.4,
      "the RUN button has a cream hover surface")
check(luminance(widget_color("term.run", r.R_COLOR_TEXT)) > 0.6,
      "the RUN button has dark text")
check(luminance(widget_color("review.next", r.R_COLOR_CONTROL_PRESSED)) > 0.5,
      "a pressed button turns nearly black")

-- the zoom button maximizes a frame and restores it
fire("panel.zoom.chat")
local zoomed = rect("frame.chat")
local taskbar_rect = rect("taskbar")
check(zoomed.w > 1400 and zoomed.h > 750, "zoom did not maximize the chat frame")
check(zoomed.y + zoomed.h >= taskbar_rect.y - 24,
      "maximized frame does not reach the taskbar")
check(r.Rwidget_get_visibility(find("frame.review")) == r.R_COLLAPSED,
      "maximize did not hide the other frames")
check(r.Rwidget_get_visibility(find("frame.term")) == r.R_COLLAPSED,
      "maximize did not hide the other frames")
fire("panel.zoom.chat")
near_rect("frame.chat", 8, 8, 580, 760, "restored chat frame")
check(r.Rwidget_get_visibility(find("frame.review")) == r.R_VISIBLE,
      "restore did not bring the other frames back")
check(r.Rwidget_get_visibility(find("frame.term")) == r.R_VISIBLE,
      "restore did not bring the other frames back")

-- dragging a titlebar moves its frame
r.Rwindow_inject_mouse_move(state.window, 150, 18)
r.Rwindow_inject_mouse_button(state.window, r.R_MOUSE_LEFT, 1)
r.Rdraw_frame()
-- small moves that stay above the titlebar must track the pointer too
r.Rwindow_inject_mouse_move(state.window, 160, 20)
r.Rdraw_frame()
local first_drag = rect("frame.chat")
check(math.abs(first_drag.x - 18) < 2 and math.abs(first_drag.y - 10) < 2,
      string.format("the frame did not follow a small drag: %.0f,%.0f",
        first_drag.x, first_drag.y))
r.Rwindow_inject_mouse_move(state.window, 250, 100)
r.Rdraw_frame()
r.Rwindow_inject_mouse_button(state.window, r.R_MOUSE_LEFT, 0)
r.Rdraw_frame()
local dragged = rect("frame.chat")
check(math.abs(dragged.x - 108) < 2 and math.abs(dragged.y - 90) < 2,
      string.format("dragging left the frame at %.0f,%.0f", dragged.x, dragged.y))

-- a zoomed window cannot be dragged, as in the Tk version
fire("panel.zoom.chat")
local before_zoomed_drag = rect("frame.chat")
r.Rwindow_inject_mouse_move(state.window, 150, 18)
r.Rwindow_inject_mouse_button(state.window, r.R_MOUSE_LEFT, 1)
r.Rdraw_frame()
r.Rwindow_inject_mouse_move(state.window, 250, 100)
r.Rdraw_frame()
r.Rwindow_inject_mouse_button(state.window, r.R_MOUSE_LEFT, 0)
r.Rdraw_frame()
local after_zoomed_drag = rect("frame.chat")
check(after_zoomed_drag.x == before_zoomed_drag.x and after_zoomed_drag.y == before_zoomed_drag.y,
      "a zoomed frame was dragged")
fire("panel.zoom.chat")

-- Enter in a focused input sends the line, like the Tk version
r.Rlabel_set_text(find("chat.status"), "chat idle")
local before_enter = label("chat.markdown")
r.Rtext_input_set_text(find("chat.input"), "sent with Return")
r.Rwidget_focus(find("chat.input"))
r.Rwindow_inject_key(state.window, r.R_KEY_ENTER, 1, 0)
r.Rwindow_inject_key(state.window, r.R_KEY_ENTER, 0, 0)
r.Rdraw_frame()
check(label("chat.markdown") ~= before_enter, "Enter did not send the chat input")

fire("panel.show.term")
r.Rtext_input_set_text(find("term.input"), "ls")
r.Rwidget_focus(find("term.input"))
r.Rwindow_inject_key(state.window, r.R_KEY_ENTER, 1, 0)
r.Rwindow_inject_key(state.window, r.R_KEY_ENTER, 0, 0)
r.Rdraw_frame()
check(text_of(r.Rtext_editor_get_text(find("term.output"))):find("terrain.py   sky.py", 1, true) ~= nil,
      "Enter did not run the terminal line")

-- Alt+E focuses the terminal prompt; the menu shortcuts still work
fire("term.focus")
check(r.Rtab_view_get_active(find("term.tabs")) == 0, "Alt+E did not open the terminal tab")
r.Rwindow_inject_key(state.window, r.R_KEY_R, 1, r.R_MOD_ALT)
r.Rwindow_inject_key(state.window, r.R_KEY_R, 0, r.R_MOD_ALT)
r.Rdraw_frame()
check(r.Rtab_view_get_active(find("review.tabs")) == 1, "Alt+R did not open the review diff")
r.Rwindow_inject_key(state.window, r.R_KEY_ENTER, 1, r.R_MOD_CTRL)
r.Rwindow_inject_key(state.window, r.R_KEY_ENTER, 0, r.R_MOD_CTRL)
r.Rdraw_frame()
check(label("review.status"):find("committed", 1, true) ~= nil,
      "Ctrl+Enter did not commit the review")

app.stop(state)
print(string.format("paperterminal: %d checks ok", checks))
