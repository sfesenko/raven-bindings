local XML = [[
<Window Title="Phase2" Width="360" Height="200">
    <VBox Spacing="8" Slot.Padding="12">
        <Button Name="button" Text="Click"/>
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

local function with_raw_overrides(raw, overrides, fn)
	for name in pairs(overrides) do raw[name] = overrides[name] end
	local ok, err = pcall(fn)
	for name in pairs(overrides) do raw[name] = nil end
	if not ok then error(err, 0) end
end

return function(h)
	h.test("reentrant action rebind with nested step keeps the active callback", function()
		local raw = require("raven.raw")
		h.with_app({ backend = "null", headless = true }, function(app)
			local calls, queued_during = 0, nil
			local function first()
				calls = calls + 1
				app:on("reentrant", function() calls = calls + 10 end)
				app:step(0)
				queued_during = #app._to_free
			end
			app:on("reentrant", first)
			raw.Raction_fire("reentrant", raw.R_INVALID_ID)
			h.eq(calls, 1, "old action handler ran")
			h.eq(queued_during, 1, "active callback stays queued during nested step")
			h.eq(#app._to_free, 1, "callback not freed while active")
			app:step(0)
			h.eq(#app._to_free, 0, "callback drained after handler returns")
			raw.Raction_fire("reentrant", raw.R_INVALID_ID)
			h.eq(calls, 11, "new action handler runs next")
		end)
	end)

	h.test("reentrant widget event rebind with nested step keeps the active callback", function()
		local raw = require("raven.raw")
		h.with_app({ backend = "null", headless = true }, function(app)
			local win = app:window(XML)
			local button = assert(win:find("button"))
			local clicks, queued_during = 0, nil
			button:on_click(function(sender)
				clicks = clicks + 1
				sender:on_click(function() clicks = clicks + 10 end)
				app:step(0)
				queued_during = #app._to_free
			end)
			click(app, button)
			h.eq(clicks, 1, "old click handler ran")
			h.eq(queued_during, 1, "active click callback stays queued during nested step")
			h.eq(#app._to_free, 1, "click callback not freed while active")
			app:step(0)
			h.eq(#app._to_free, 0, "click callback drained after handler returns")
			click(app, button)
			h.eq(clicks, 11, "rebound click handler runs next")
		end)
	end)

	h.test("reentrant getters use per-call out buffers", function()
		local runtime = require("raven.runtime")
		local nested_rect, nested_view, nested_range
		local b
		local fake_raw = {
			R_INVALID_ID = 0xFFFFFFFF,
			Rwidget_is_valid = function() return 1 end,
			Rwindow_is_valid = function() return 0 end,
			Rwidget_get_rect = function(id, x, y, width, height)
				if id == 1 then
					x[0], y[0], width[0], height[0] = 10, 20, 30, 40
					nested_rect = b.rect
				else
					x[0], y[0], width[0], height[0] = 1, 2, 3, 4
				end
			end,
			Rfake_get_view = function(id, x, y, zoom)
				if id == 1 then
					x[0], y[0], zoom[0] = 1.5, 2.5, 3.5
					nested_view = b.view
				else
					x[0], y[0], zoom[0] = 7, 8, 9
				end
			end,
			Rslider_get_range = function(id, minimum, maximum, step)
				if id == 1 then
					minimum[0], maximum[0], step[0] = 0, 10, 1
					nested_range = runtime.specials.slider_range(b, nil, false)
				else
					minimum[0], maximum[0], step[0] = -5, 5, 0.5
				end
			end,
		}
		local classes = runtime.build({
			Widget = {
				properties = {
					rect = { get = { special = "rect" } },
					view = {
						get = { fn = "Rfake_get_view", out = { "float", "float", "float" }, names = { "x", "y", "zoom" } },
					},
					range = { get = { special = "slider_range" } },
				},
			},
		}, fake_raw)
		local app = { _raw = fake_raw, _closed = false, _epoch = 1 }
		local a = runtime.new_object(app, 1, classes.Widget)
		b = runtime.new_object(app, 2, classes.Widget)

		local rect = a.rect
		h.eq(rect.x, 10, "outer rect x")
		h.eq(rect.y, 20, "outer rect y")
		h.eq(rect.width, 30, "outer rect width")
		h.eq(rect.height, 40, "outer rect height")
		h.eq(nested_rect.x, 1, "nested rect x")
		h.eq(nested_rect.height, 4, "nested rect height")

		local view = a.view
		h.eq(view.x, 1.5, "outer view x")
		h.eq(view.y, 2.5, "outer view y")
		h.eq(view.zoom, 3.5, "outer view zoom")
		h.eq(nested_view.x, 7, "nested view x")
		h.eq(nested_view.zoom, 9, "nested view zoom")

		local range = a.range
		h.eq(range.min, 0, "outer range min")
		h.eq(range.max, 10, "outer range max")
		h.eq(range.step, 1, "outer range step")
		h.eq(nested_range.min, -5, "nested range min")
		h.eq(nested_range.step, 0.5, "nested range step")
	end)

	h.test("action replacement keeps old handler rooted until native bind succeeds", function()
		local raw = require("raven.raw")
		h.with_app({ backend = "null", headless = true }, function(app)
			local old = function() end
			local new = function() end
			app:on("order", old)
			local seen_during_bind
			with_raw_overrides(raw, {
				Raction_bind = function(action, callback, user_data)
					local bound = app._actions[action]
					seen_during_bind = bound and bound.handler
					raw.C.Raction_bind(action, callback, user_data)
				end,
			}, function()
				app:on("order", new)
			end)
			h.eq(seen_during_bind, old, "old handler remains registered during native bind")
			h.eq(app._actions.order.handler, new, "new handler installed after native bind")
			h.eq(#app._to_free, 1, "old callback queued for release")
			app:step(0)
			h.eq(#app._to_free, 0, "old callback released after safe point")
		end)
	end)

	h.test("registration and shutdown validate initialized/UI-thread state", function()
		local raw = require("raven.raw")
		h.with_app({ backend = "null", headless = true }, function(app)
			local win = app:window(XML)
			local button = assert(win:find("button"))
			local keep_action, keep_callback
			app:on("keep", function() end)
			button:on_click(function() end)
			keep_action = app._actions.keep
			keep_callback = app._callbacks[button.id]

			with_raw_overrides(raw, { Ris_ui_thread = function() return 0 end }, function()
				h.raises(function() app:on("other", function() end) end, "UI thread")
				h.raises(function() app:off("keep") end, "UI thread")
				h.raises(function() app:on_frame(function() end) end, "UI thread")
				h.raises(function() button:on_click(function() end) end, "UI thread")
				h.raises(function() app:shutdown() end, "UI thread")
				h.raises(function() button:destroy() end, "UI thread")
				h.raises(function() win:destroy() end, "UI thread")
				h.eq(app._closed, false, "wrong-thread shutdown leaves App open")
				h.eq(app._actions.keep, keep_action, "action registry intact on refusal")
				h.eq(app._callbacks[button.id], keep_callback, "callback registry intact on refusal")
				h.eq(app._actions.other, nil, "failed registration not recorded")
				h.eq(win:is_valid(), true, "native window still valid")
				h.eq(raw.Ris_initialized() ~= 0, true, "native state still initialized")
			end)

			with_raw_overrides(raw, { Ris_initialized = function() return 0 end }, function()
				h.raises(function() app:on("other", function() end) end, "not initialized")
				h.raises(function() app:off("keep") end, "not initialized")
				h.raises(function() app:on_frame(function() end) end, "not initialized")
				h.raises(function() button:on_click(function() end) end, "not initialized")
				h.raises(function() app:shutdown() end, "not initialized")
				h.eq(app._closed, false, "uninitialized shutdown leaves App open")
				h.eq(app._actions.keep, keep_action, "action registry intact when uninitialized")
				h.eq(app._callbacks[button.id], keep_callback, "callback registry intact when uninitialized")
			end)

			with_raw_overrides(raw, { Rshutdown = function() end }, function()
				h.raises(function() app:shutdown() end, "refused")
				h.eq(app._closed, false, "refused native shutdown leaves App open")
				h.eq(app._actions.keep, keep_action, "action registry intact on native refusal")
				h.eq(app._callbacks[button.id], keep_callback, "callback registry intact on native refusal")
				h.eq(win:is_valid(), true, "native state intact on refusal")
			end)

			local fired = 0
			app:on("keep", function() fired = fired + 1 end)
			raw.Raction_fire("keep", raw.R_INVALID_ID)
			h.eq(fired, 1, "App remains usable after refused shutdown")
		end)
	end)

	h.test("shutdown from a rebinding action handler drains queued callbacks safely", function()
		local raw = require("raven.raw")
		local raven = require("raven")
		for _, boundary in ipairs({ "step", "shutdown" }) do
			local app = raven.init({ backend = "null", headless = true })
			local fired = 0
			app:on("shutdown-self", function()
				fired = fired + 1
				app:on("shutdown-self", function() fired = fired + 10 end)
				app:shutdown()
			end)
			raw.Raction_fire("shutdown-self", raw.R_INVALID_ID)
			h.eq(fired, 1, "handler ran")
			h.eq(app._closed, true, "shutdown closed the App")
			h.eq(app._pending_shutdown, true, "native shutdown deferred while callback active")
			h.eq(raw.Ris_initialized() ~= 0, true, "native state retained while shutdown pending")
			h.eq(app._pending_drain, true, "drain deferred while callback active")
			h.eq(#app._to_free, 1, "replaced callback queued but not freed")
			h.eq(app._actions["shutdown-self"] ~= nil, true, "rebound action retained while pending")
			if boundary == "step" then
				h.eq(app:step(0), false, "pending step returns false after finishing shutdown")
				h.eq(app._pending_drain, false, "step clears deferred drain on closed App")
			else
				h.eq(app:shutdown(), app, "second shutdown is a safe boundary")
				h.eq(app._pending_drain, false, "shutdown clears deferred drain on closed App")
			end
			h.eq(app._pending_shutdown, false, "pending shutdown cleared")
			h.eq(raw.Ris_initialized(), 0, "native shutdown ran at the safe boundary")
			h.eq(next(app._actions), nil, "actions cleared after native shutdown")
			h.eq(#app._to_free, 0, "queued callbacks freed after callback unwound")
			h.eq(app:shutdown(), app, "shutdown remains idempotent")
			h.eq(#app._to_free, 0, "no callbacks left queued")
		end
	end)

	h.test("shutdown from a widget event is deferred until the C dispatch returns", function()
		local raven = require("raven")
		local raw = require("raven.raw")
		local app = raven.init({ backend = "null", headless = true })
		local win = app:window(XML)
		local button = assert(win:find("button"))
		local closed_inside, pending_inside = false, false
		local button_id = button.id
		button:on_click(function()
			app:shutdown()
			closed_inside = app._closed
			pending_inside = app._pending_shutdown
		end)
		click(app, button)
		h.eq(closed_inside, true, "callback observed closed App")
		h.eq(pending_inside, true, "native shutdown deferred during callback")
		h.eq(raw.Ris_initialized() ~= 0, true, "native still alive until a safe boundary")
		h.eq(app._callbacks[button_id] ~= nil, true, "event callback retained while pending")
		h.eq(app._to_free[1], nil, "callback not queued for free while pending")
		app:step(0)
		h.eq(app._pending_shutdown, false, "step finishes deferred shutdown")
		h.eq(raw.Ris_initialized(), 0, "native shutdown ran at the safe boundary")
		h.eq(app._callbacks[button_id], nil, "callbacks cleared after shutdown")
		h.eq(#app._to_free, 0, "queued callbacks drained after shutdown")
		h.eq(app:shutdown(), app, "shutdown remains idempotent")
	end)

	h.test("shutdown from a frame callback is deferred and run returns captured exit code", function()
		local raven = require("raven")
		local raw = require("raven.raw")
		local app = raven.init({ backend = "null", headless = true })
		app:window(XML)
		local frames = 0
		local seen_inside
		app:on_frame(function()
			frames = frames + 1
			app:quit(7)
			app:shutdown()
			seen_inside = { app._closed, app._pending_shutdown, raw.Ris_initialized() ~= 0 }
		end)
		h.eq(app:run(), 7, "run returns exit code captured before native shutdown")
		h.eq(frames, 1, "frame callback ran once before shutdown")
		h.eq(seen_inside[1], true, "frame saw closed state")
		h.eq(seen_inside[2], true, "frame saw pending native shutdown")
		h.eq(seen_inside[3], true, "frame saw native still initialized")
		h.eq(raw.Ris_initialized(), 0, "native shut down after the frame returned")
		h.eq(app._pending_shutdown, false, "pending shutdown cleared")
		h.eq(app._frame, nil, "frame callback cleared")
		h.eq(#app._to_free, 0, "frame callback freed after shutdown")
	end)

	h.test("nested step and shutdown inside a pending callback do nothing", function()
		local raven = require("raven")
		local raw = require("raven.raw")
		for _, kind in ipairs({ "action", "frame", "widget" }) do
			local app = raven.init({ backend = "null", headless = true })
			local observed = {}
			local function inside()
				app:shutdown()
				local step_ok, step_err = pcall(function() return app:step(0) end)
				local shut_ok, shut_err = pcall(function() return app:shutdown() end)
				observed.step_ok, observed.step_err = step_ok, step_err
				observed.shut_ok, observed.shut_err = shut_ok, shut_err
				observed.pending = app._pending_shutdown
				observed.closed = app._closed
				observed.native = raw.Ris_initialized() ~= 0
			end
			if kind == "action" then
				app:on("nested.shutdown", inside)
				raw.Raction_fire("nested.shutdown", raw.R_INVALID_ID)
			elseif kind == "frame" then
				app:on_frame(inside)
				raw.Rdraw_frame()
			else
				local win = app:window(XML)
				local button = assert(win:find("button"))
				button:on_click(inside)
				click(app, button)
			end
			h.eq(observed.step_ok, true, kind .. ": nested step does not throw")
			h.eq(observed.shut_ok, true, kind .. ": nested shutdown does not throw")
			h.eq(observed.pending, true, kind .. ": shutdown stays pending in callback")
			h.eq(observed.closed, true, kind .. ": App stays closed")
			h.eq(observed.native, true, kind .. ": native stays initialized in callback")
			h.eq(app._pending_shutdown, true, kind .. ": pending survives callback")
			app:step(0)
			h.eq(app._pending_shutdown, false, kind .. ": outside step finishes shutdown")
			h.eq(raw.Ris_initialized(), 0, kind .. ": native shutdown after callback")
		end
	end)

	h.test("Rshutdown runs before callbacks are unregistered or freed", function()
		local raven = require("raven")
		local raw = require("raven.raw")
		local app = raven.init({ backend = "null", headless = true })
		local win = app:window(XML)
		local button = assert(win:find("button"))
		local button_id = button.id
		button:on_click(function() end)
		local observed
		local original_shutdown = raw.Rshutdown
		with_raw_overrides(raw, {
			Rshutdown = function()
				observed = {
					initialized = raw.Ris_initialized() ~= 0,
					button_registry = app._callbacks[button_id] ~= nil,
					wrapper = app._wrappers[button_id] ~= nil,
				}
				original_shutdown()
			end,
		}, function()
			app:shutdown()
		end)
		h.eq(observed.initialized, true, "native still initialized inside Rshutdown")
		h.eq(observed.button_registry, true, "callback registry intact during Rshutdown")
		h.eq(observed.wrapper, true, "wrapper cache intact during Rshutdown")
		h.eq(app._callbacks[button_id], nil, "registry cleared after Rshutdown return")
		h.eq(app._wrappers[button_id], nil, "wrapper cache cleared after Rshutdown return")
		h.eq(#app._to_free, 0, "callbacks freed after Rshutdown return")
		h.eq(raw.Ris_initialized(), 0, "native shut down")
	end)

	h.test("refused deferred shutdown restores open state and keeps app usable", function()
		local raven = require("raven")
		local raw = require("raven.raw")
		local app = raven.init({ backend = "null", headless = true })
		local win = app:window(XML)
		local button = assert(win:find("button"))
		local button_id = button.id
		local fired = 0
		local keep_bound
		button:on_click(function() app:shutdown() end)
		win:on_close(function() return false end)
		app:on("refused.keep", function() fired = fired + 1 end)
		app:on_frame(function() end)
		keep_bound = app._actions["refused.keep"]
		with_raw_overrides(raw, { Rshutdown = function() end }, function()
			click(app, button)
			h.eq(app._pending_shutdown, true, "deferred shutdown pending before safe boundary")
			h.raises(function() app:step(0) end, "refused")
			h.eq(app._closed, false, "refused deferred shutdown restores open state")
			h.eq(app._pending_shutdown, false, "refused deferred shutdown clears pending flag")
			h.eq(raw.Ris_initialized() ~= 0, true, "native remains initialized")
			h.eq(app._actions["refused.keep"], keep_bound, "action binding preserved on refusal")
			h.eq(app._callbacks[button_id] ~= nil, true, "widget callback preserved on refusal")
			h.eq(app._callbacks[win.id] ~= nil, true, "window callback registry preserved on refusal")
			h.eq(app._frame ~= nil, true, "frame callback preserved on refusal")
			h.eq(win:is_valid(), true, "window remains valid")
			raw.Raction_fire("refused.keep", raw.R_INVALID_ID)
			h.eq(fired, 1, "app remains usable after refused deferred shutdown")
			h.eq(app:step(0), true, "step still runs after refusal")
		end)
		app:shutdown()
		h.eq(raw.Ris_initialized(), 0, "normal shutdown works after refusal recovery")
	end)

	h.test("refused deferred shutdown keeps frame binding when callback clears frame", function()
		local raven = require("raven")
		local raw = require("raven.raw")
		local app = raven.init({ backend = "null", headless = true })
		app:window(XML)
		local frames = 0
		local clear_result
		local function frame()
			frames = frames + 1
			app:shutdown()
			local ok, err = pcall(function() app:on_frame(nil) end)
			clear_result = { ok = ok, err = tostring(err) }
		end
		app:on_frame(frame)
		local frame_callback = app._frame
		h.eq(type(frame_callback), "cdata", "frame callback bound")

		with_raw_overrides(raw, { Rshutdown = function() end }, function()
			raw.Rdraw_frame()
			h.eq(frames, 1, "frame callback ran once")
			h.eq(app._closed, true, "shutdown closed the App while pending")
			h.eq(app._pending_shutdown, true, "shutdown deferred while callback active")
			h.eq(clear_result.ok, false, "on_frame(nil) refused while shutdown pending")
			h.eq(app._frame, frame_callback, "frame binding retained while pending")
			h.eq(#app._to_free, 0, "frame callback not queued for release while pending")
			h.eq(raw.Ris_initialized() ~= 0, true, "native state retained while pending")

			h.raises(function() app:step(0) end, "refused")
			h.eq(app._closed, false, "refused deferred shutdown restores open state")
			h.eq(app._pending_shutdown, false, "refused deferred shutdown clears pending flag")
			h.eq(app._pending_drain, false, "no deferred drain after refusal")
			h.eq(app._frame, frame_callback, "frame binding intact after refusal")
			h.eq(#app._to_free, 0, "frame callback not freed after refusal")
			local before = frames
			raw.Rdraw_frame()
			h.eq(frames, before + 1, "frame callback still works after refusal")
			h.eq(app._pending_shutdown, true, "frame callback can defer shutdown again")
			h.raises(function() app:step(0) end, "refused")
			app:on_frame(function() end)
			h.eq(app:step(0), true, "app still steps after refusal")
		end)

		app:shutdown()
		h.eq(app._frame, nil, "frame binding cleared after native shutdown succeeds")
		h.eq(#app._to_free, 0, "frame callback freed after native shutdown succeeds")
		h.eq(raw.Ris_initialized(), 0, "native shut down")
	end)

	h.test("event outer error reporting keeps callback depth for the error handler", function()
		local raw = require("raven.raw")
		local values = require("raven.values")
		local input_xml = [[
<Window Title="Phase2 Error" Width="360" Height="200">
    <VBox Spacing="8" Slot.Padding="12">
        <TextInput Name="input" Placeholder="Type"/>
    </VBox>
</Window>]]
		h.with_app({ backend = "null", headless = true }, function(app)
			local win = app:window(input_xml)
			local input = assert(win:find("input"))
			local error_handler_ran, queued_during = false, nil
			input:on_change(function() end)
			app:on_error(function()
				error_handler_ran = true
				input:on_change(function() end)
				app:step(0)
				queued_during = #app._to_free
			end)

			local old_text = values.text
			values.text = function() error("conversion boom") end
			local ok, err = pcall(function()
				raw.Rdraw_frame()
				input:focus()
				raw.Rwindow_inject_text(win.id, "!")
			end)
			values.text = old_text
			if not ok then error(err, 0) end
			h.eq(error_handler_ran, true, "error handler reported outer conversion error")
			h.eq(queued_during, 1, "error handler nested step keeps active callback queued")
			h.eq(#app._to_free, 1, "active callback still queued after unwinding")
			app:step(0)
			h.eq(#app._to_free, 0, "active callback freed at safe boundary")
		end)
	end)

	h.test("viewport render-thread draw callback is rejected from the object model", function()
		local raw = require("raven.raw")
		h.with_app({ backend = "null", headless = true }, function(app)
			local viewport = assert(app:wrap(raw.Rwidget_create(raw.R_WIDGET_VIEWPORT)))
			local class = app._classes.Viewport
			h.eq(class.events.draw, nil, "draw is not exposed as an App event")
			h.eq(class.events.resize ~= nil, true, "UI-thread resize event remains available")
			h.raises(function() viewport:on_draw(function() end) end, "raw-only")
			viewport:on_resize(function() end)
			viewport:on_resize(nil)
		end)
	end)
end
