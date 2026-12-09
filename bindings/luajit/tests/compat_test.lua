return function(h)
	h.test("raw module is generated, re-exported and pumped", function()
		local raven = require("raven")
		local raw = require("raven.raw")

		h.eq(raven.Rinit, raw.Rinit, "raven re-exports raw")
		h.eq(type(raw.Rinit), "cdata", "raw C function")
		h.eq(raw.enums.RButtonStyle.aliases.primary, raw.R_BUTTON_PRIMARY, "RButtonStyle alias")
		h.eq(raw.enums.RButtonStyle.names[raw.R_BUTTON_PRIMARY], "primary", "RButtonStyle reverse")
		h.eq(raw.enums.RWidgetType ~= nil, true, "RWidgetType kept")
		h.eq(raw.enums.RKey, nil, "unused enums not emitted")
		h.eq(type(raw.Rwindow_inject_mouse_button), "function", "injection pump")
	end)
end
