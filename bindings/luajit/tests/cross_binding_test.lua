local XML = [[
<Window Title="CrossBinding" Width="360" Height="200">
    <VBox Spacing="8" Slot.Padding="12">
        <Label Name="label" Text="old"/>
        <Button Name="button" Text="Go"/>
    </VBox>
</Window>]]

local function click(app, widget)
	local raw = require("raven.raw")
	raw.Rdraw_frame()
	local rect = widget.rect
	raw.Rwindow_inject_mouse_move(widget.window.id, rect.x + rect.width / 2, rect.y + rect.height / 2)
	raw.Rwindow_inject_mouse_button(widget.window.id, raw.R_MOUSE_LEFT, 1)
	raw.Rwindow_inject_mouse_button(widget.window.id, raw.R_MOUSE_LEFT, 0)
end

return function(h)
	h.test("cross-binding fixture stale_handles", function()
		local raw = require("raven.raw")
		h.with_app({ backend = "null", headless = true }, function(app)
			local old = app:wrap(raw.Rlabel_create("old"))
			old.text = "old"
			local old_id = old.id
			old:destroy()
			h.eq(old:is_valid(), false, "destroyed widget is invalid")
			h.raises(function() return old.id end, "gone")
			h.raises(function() return old.text end, "gone")

			local fresh = app:wrap(raw.Rlabel_create("fresh"))
			h.eq(fresh.id ~= old_id, true, "fresh widget has a distinct id")
			h.eq(fresh:is_valid(), true, "fresh widget is valid")
			h.eq(fresh.text, "fresh", "fresh widget does not inherit old state")

			local old_window = app:window(XML)
			local old_window_id = old_window.id
			old_window.title = "old-window"
			old_window:destroy()
			h.eq(old_window:is_valid(), false, "destroyed window is invalid")
			h.raises(function() return old_window.title end, "gone")
			local fresh_window = app:window(XML)
			h.eq(fresh_window.id ~= old_window_id, true, "fresh window has a distinct id")
			h.eq(fresh_window:is_valid(), true, "fresh window is valid")
			h.eq(fresh_window.title, "CrossBinding", "fresh window has its own title")
			fresh:destroy()
		end)
	end)

	h.test("cross-binding fixture destroy_prunes_registry", function()
		h.with_app({ backend = "null", headless = true }, function(app)
			local win = app:window(XML)
			local button = assert(win:find("button"))
			local win_id, button_id = win.id, button.id

			win:on_close(function() return false end)
			button:on_click(function() end)
			h.eq(app._callbacks[win_id] ~= nil, true, "window callback registry exists")
			h.eq(app._callbacks[button_id] ~= nil, true, "widget callback registry exists")
			h.eq(app._wrappers[button_id], button, "widget wrapper is cached")

			button:destroy()
			h.eq(app._callbacks[button_id], nil, "widget destroy prunes callback registry")
			h.eq(app._wrappers[button_id], nil, "widget destroy prunes wrapper cache")

			win:destroy()
			h.eq(app._callbacks[win_id], nil, "window destroy prunes callback registry")
			h.eq(app._wrappers[win_id], nil, "window destroy prunes wrapper cache")
		end)
	end)

	h.test("cross-binding fixture exception_fallbacks", function()
		local raw = require("raven.raw")
		local runtime = require("raven.runtime")
		h.with_app({ backend = "null", headless = true }, function(app)
			local reported = {}
			app:on_error(function(info) reported[#reported + 1] = info end)
			local win = app:window(XML)
			local button = assert(win:find("button"))

			button:on_click(function() error("cross fixture boom") end)
			click(app, button)
			h.eq(#reported, 1, "throwing click callback reported once")
			h.eq(reported[1] and reported[1].code, "LUA", "callback failure code")
			assert(reported[1] and tostring(reported[1].detail):find("cross fixture boom", 1, true),
				"callback failure detail")
			h.eq(runtime.in_callback(), false, "callback depth balanced after failure")

			local later = 0
			button:on_click(function() later = later + 1 end)
			click(app, button)
			h.eq(later, 1, "later click callback still works")
			h.eq(#reported, 1, "later click does not add another error")
		end)
	end)

	h.test("cross-binding fixture bool_agreement", function()
		local raw = require("raven.raw")
		h.with_app({ backend = "null", headless = true }, function(app)
			local label = app:wrap(raw.Rlabel_create("bool"))
			label.enabled = true
			h.eq(label.enabled, true, "true setter/getter agree")
			label.enabled = false
			h.eq(label.enabled, false, "false setter/getter agree")
			label.enabled = 1
			h.eq(label.enabled, true, "1 setter/getter agree")
			label.enabled = 0
			h.eq(label.enabled, false, "0 setter/getter agree")
			label.enabled = nil
			h.eq(label.enabled, false, "nil setter/getter agree")
		end)
	end)

	h.test("cross-binding fixture error_conversion", function()
		local raw = require("raven.raw")
		h.eq(raw.ffi.string(raw.Rerror_to_string(999)), "RVN_ERROR_UNKNOWN",
			"unknown error code string")
		h.eq(raw.ffi.string(raw.Rseverity_to_string(998)), "RVN_SEVERITY_UNKNOWN",
			"unknown severity string")
		h.with_app({ backend = "null", headless = true }, function(app)
			raw.Rwidget_set_tooltip(raw.R_INVALID_ID, "cross fixture error")
			local info = app:last_error()
			h.eq(info ~= nil, true, "last_error returns an error record")
			h.eq(type(info.code), "string", "last_error code string")
			h.eq(type(info.severity), "string", "last_error severity string")
			h.eq(info.code, "R_ERROR_INVALID_ID", "last_error maps known code")
			h.eq(app:last_error(), nil, "last_error read clears the slot")
		end)
	end)
end
