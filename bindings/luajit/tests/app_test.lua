return function(h)
	h.test("app lifecycle, actions and errors", function()
		local raven = require("raven")
		local raw = require("raven.raw")

		h.eq(type(raven.version), "string", "version")

		h.with_app({ backend = "null", headless = true }, function(app)
			h.eq(app:step(0), true, "runs with no windows")
			h.raises(function() raven.init({ backend = "null" }) end, "already")

			local calls = {}
			app:on("x", function(sender, action) calls[#calls + 1] = { sender, action } end)
			raw.Raction_fire("x", raw.R_INVALID_ID)
			h.eq(#calls, 1, "action fired")
			h.eq(calls[1][1], nil, "no sender")
			h.eq(calls[1][2], "x", "action name")
			app:off("x")
			raw.Raction_fire("x", raw.R_INVALID_ID)
			h.eq(#calls, 1, "action unbound")

			raw.Rwidget_set_tooltip(0x12345, "x")
			local error_info = app:last_error()
			h.eq(error_info.code, "R_ERROR_INVALID_ID", "last error code")

			local reported
			app:on_error(function(info) reported = info end)
			raw.Rwidget_set_tooltip(0x12345, "x")
			app:step(0)
			h.eq(reported.code, "R_ERROR_INVALID_ID", "error handler")

			local lua_error
			app:on_error(function(info) lua_error = info end)
			app:on("boom", function() error("boom") end)
			raw.Raction_fire("boom", raw.R_INVALID_ID)
			h.eq(lua_error.code, "LUA", "lua error reported")
			assert(tostring(lua_error.detail):find("boom", 1, true), lua_error.detail)

			app:quit(3)
			h.eq(app:run(), 3, "exit code")
		end)
	end)

	h.test("action callback rebind and churn", function()
		local raven = require("raven")
		local raw = require("raven.raw")

		h.with_app({ backend = "null", headless = true }, function(app)
			local fired = 0
			for _ = 1, 300 do
				app:on("tick", function() fired = fired + 1 end)
				app:step(0) -- drains the callback replaced above
			end
			raw.Raction_fire("tick", raw.R_INVALID_ID)
			h.eq(fired, 1, "rebound action still fires once")

			app:off("tick")
			app:step(0)
			raw.Raction_fire("tick", raw.R_INVALID_ID)
			h.eq(fired, 1, "unbound action does not fire")
		end)
	end)

	h.test("frame callback rebind is safe", function()
		local raven = require("raven")

		h.with_app({ backend = "null", headless = true }, function(app)
			local win = app:window([[
<Window Title="Test" Width="360" Height="200">
    <VBox Spacing="10" Slot.Padding="16">
        <Label Name="title" Text="Hello"/>
    </VBox>
</Window>]])
			local frames = 0
			for _ = 1, 100 do
				app:on_frame(function() frames = frames + 1 end)
			end
			app:on_frame(function()
				frames = frames + 1
				app:quit(0)
			end)
			h.eq(app:run(), 0, "run exit code")
			h.eq(frames >= 1, true, "rebound frame callback fired")
			app:on_frame(nil)
		end)
	end)
end
