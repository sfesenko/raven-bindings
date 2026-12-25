local XML = [[
<Window Title="Lifecycle" Width="320" Height="200">
    <VBox Spacing="8" Slot.Padding="12">
        <Label Name="label" Text="Hello"/>
        <Button Name="button" Text="Press"/>
        <TextInput Name="input" Placeholder="Type"/>
    </VBox>
</Window>]]

return function(h)
	local function snapshot_calls(raw, fn)
		local calls = 0
		local original = raw.Rwindow_get_popup_count
		raw.Rwindow_get_popup_count = function(id)
			calls = calls + 1
			return original(id)
		end
		local ok, err = pcall(fn)
		raw.Rwindow_get_popup_count = original
		if not ok then error(err, 0) end
		return calls
	end

	h.test("widget destroy prunes callbacks/cache and is idempotent", function()
		h.with_app({ backend = "null", headless = true }, function(app)
			local win = app:window(XML)
			local button = assert(win:find("button"))
			local id = button.id

			button:on_click(function() end)
			h.eq(app._callbacks[id] ~= nil, true, "callback registry exists while bound")
			h.eq(app._wrappers[id], button, "wrapper is cached")

			h.eq(button:destroy(), button, "destroy returns the wrapper")
			h.eq(app._callbacks[id], nil, "destroy prunes callback registry")
			h.eq(app._wrappers[id], nil, "destroy prunes wrapper cache")
			h.eq(button:is_valid(), false, "destroyed wrapper invalid")

			local queued = #app._to_free
			h.eq(button:destroy(), button, "double destroy is safe")
			h.eq(app._callbacks[id], nil, "double destroy leaves registry pruned")
			h.eq(#app._to_free, queued, "double destroy queues nothing more")
			h.raises(function() return button.id end, "gone")
			h.raises(function() button:on_click(function() end) end, "gone")
		end)
	end)

	h.test("generated class destroy prunes its callback and wrapper", function()
		local raw = require("raven.raw")
		h.with_app({ backend = "null", headless = true }, function(app)
			local carousel = assert(app:wrap(raw.Rwidget_create(raw.R_WIDGET_CAROUSEL)))
			local id = carousel.id
			carousel:on_page_changed(function() end)
			h.eq(type(app._callbacks[id]), "table", "generated class callback registry")
			h.eq(app._wrappers[id], carousel, "generated class wrapper cached")
			carousel:destroy()
			h.eq(app._callbacks[id], nil, "generated class destroy prunes callbacks")
			h.eq(app._wrappers[id], nil, "generated class destroy prunes wrapper")
			h.eq(carousel:is_valid(), false, "destroyed generated class invalid")
		end)
	end)

	h.test("unsetting the last event removes its registry table", function()
		h.with_app({ backend = "null", headless = true }, function(app)
			local win = app:window(XML)
			local id = win.id

			win:on_close(function() return false end)
			win:on_resize(function() end)
			h.eq(app._callbacks[id].close ~= nil, true, "close bound")
			h.eq(app._callbacks[id].resize ~= nil, true, "resize bound")

			win:on_close(nil)
			h.eq(app._callbacks[id].close, nil, "close unbound")
			h.eq(app._callbacks[id].resize ~= nil, true, "resize kept")
			win:on_resize(nil)
			h.eq(app._callbacks[id], nil, "last event removes the registry table")
		end)
	end)

	h.test("window destroy prunes child callbacks and stale destroy is safe", function()
		local raven = require("raven")
		local app = raven.init({ backend = "null", headless = true })
		local win = app:window(XML)
		local button = assert(win:find("button"))
		local input = assert(win:find("input"))
		local win_id, button_id, input_id = win.id, button.id, input.id

		win:on_close(function() return false end)
		button:on_click(function() end)
		input:on_change(function() end)
		h.eq(app._callbacks[win_id] ~= nil, true, "window registry exists")
		h.eq(app._callbacks[button_id] ~= nil, true, "child registry exists")

		win:destroy()
		h.eq(app._callbacks[win_id], nil, "window registry pruned")
		h.eq(app._callbacks[button_id], nil, "child callback pruned")
		h.eq(app._callbacks[input_id], nil, "nested child callback pruned")
		h.eq(app._wrappers[win_id], nil, "window cache pruned")
		h.eq(app._wrappers[button_id], nil, "child cache pruned")
		h.eq(app._wrappers[input_id], nil, "nested child cache pruned")
		h.eq(win:is_valid(), false, "window invalid")
		h.eq(button:is_valid(), false, "child invalid")
		h.eq(input:is_valid(), false, "nested child invalid")
		h.eq(win:destroy(), win, "window double destroy safe")
		h.eq(button:destroy(), button, "child destroy after parent safe")

		local stale = app:window(XML)
		app:shutdown()
		h.eq(stale:destroy(), stale, "destroy after shutdown is inert")
		h.eq(stale:is_valid(), false, "stale wrapper invalid")
	end)

	h.test("destroy and recreate with the same raw id does not borrow handlers", function()
		require("raven.raw") -- load the callback ctype declarations
		local runtime = require("raven.runtime")
		local alive = true
		local refuse_destroy = false
		local native_callback
		local fake_raw = {
			R_INVALID_ID = 0xFFFFFFFF,
			Ris_initialized = function() return 1 end,
			Ris_ui_thread = function() return 1 end,
			Rwidget_is_valid = function() return alive and 1 or 0 end,
			Rwindow_is_valid = function() return 0 end,
			Rwidget_get_type = function() return 1 end,
			Rwidget_get_child_count = function() return 0 end,
			Rwidget_get_child = function() return 0 end,
			Rwidget_destroy = function()
				if refuse_destroy then return end
				alive = false
				native_callback = nil
			end,
			Rlabel_set_clicked_callback = function(_, callback) native_callback = callback end,
			enums = { RWidgetType = { names = {} } },
		}
		local classes = runtime.build({
			Widget = {
				properties = { id = { get = { special = "id" } } },
				methods = { destroy = { fn = "Rwidget_destroy" } },
			},
			Label = {
				base = "Widget",
				widget_type = 1,
				type_name = "label",
				events = {
					clicked = {
						fn = "Rlabel_set_clicked_callback",
						ctype = "RButtonClickedCallback",
						args = {},
						method = "on_clicked",
					},
				},
			},
		}, fake_raw)
		local app = {
			_raw = fake_raw,
			_classes = classes,
			_callbacks = {},
			_actions = {},
			_to_free = {},
			_wrappers = setmetatable({}, { __mode = "v" }),
			_closed = false,
			_epoch = 1,
		}
		app._release = function(self, callback)
			self._to_free[#self._to_free + 1] = callback
		end

		local first = assert(runtime.wrap(app, 42))
		first:on_clicked(function() end)
		h.eq(app._callbacks[42] ~= nil, true, "first wrapper bound callback")
		h.eq(native_callback ~= nil, true, "native callback set")
		first:destroy()
		h.eq(app._callbacks[42], nil, "destroy removed first registry")
		h.eq(app._wrappers[42], nil, "destroy removed first cache entry")
		h.eq(#app._to_free, 1, "first callback queued for release")
		h.eq(native_callback, nil, "native callback cleared")

		alive = true -- the native pool hands the same raw id out again
		local second = assert(runtime.wrap(app, 42))
		h.eq(second ~= first, true, "same raw id gets a fresh wrapper")
		h.eq(second == first, false, "disposed wrapper does not equal new wrapper")
		h.eq(app._callbacks[42], nil, "new wrapper starts with no handlers")
		h.eq(second.id, 42, "new wrapper is usable")
		h.raises(function() return first.id end, "gone")
		h.raises(function() first:on_clicked(nil) end, "gone")

		local second_fired = 0
		second:on_clicked(function() second_fired = second_fired + 1 end)
		h.eq(type(app._callbacks[42].clicked.handler), "function", "new handler stored separately")
		second:on_clicked(nil)
		h.eq(app._callbacks[42], nil, "new unbind prunes its registry")
		h.eq(second_fired, 0, "new handler not run on bind/unbind")

		second:on_clicked(function() end)
		refuse_destroy = true
		h.eq(second:destroy(), second, "refused destroy returns the wrapper")
		h.eq(second.id, 42, "refused destroy keeps the wrapper usable")
		h.eq(app._callbacks[42] ~= nil, true, "refused destroy keeps callbacks")
		h.eq(app._wrappers[42], second, "refused destroy keeps the wrapper cache")
		refuse_destroy = false
		second:destroy()
		h.raises(function() return second.id end, "gone")
		h.eq(app._callbacks[42], nil, "accepted destroy prunes callbacks")
	end)

	h.test("window content replacement prunes the old subtree", function()
		local raw = require("raven.raw")
		h.with_app({ backend = "null", headless = true }, function(app)
			local win = app:window(XML)
			local old_content = assert(win.content)
			local old_button = assert(win:find("button"))
			local old_label = assert(win:find("label"))
			local content_id, button_id, label_id = old_content.id, old_button.id, old_label.id

			old_button:on_click(function() end)
			h.eq(app._wrappers[content_id], old_content, "old content cached")
			h.eq(app._callbacks[button_id] ~= nil, true, "old child callback exists")

			local replacement = app:wrap(raw.Rbutton_create("Replacement"))
			local replacement_id = replacement.id
			replacement:on_click(function() end)
			win.content = replacement
			h.eq(win.content, replacement, "new content active")
			h.eq(app._callbacks[button_id], nil, "old child callback pruned")
			h.eq(app._wrappers[button_id], nil, "old child wrapper pruned")
			h.eq(app._wrappers[label_id], nil, "old label wrapper pruned")
			h.eq(app._wrappers[content_id], nil, "old content root wrapper pruned")
			h.eq(old_button:is_valid(), false, "old child invalid")
			h.eq(old_content:is_valid(), false, "old root invalid")
			h.eq(old_button:destroy(), old_button, "stale destroy after content replace safe")
			h.eq(app._callbacks[replacement_id] ~= nil, true, "new content callback kept")
			h.eq(app._wrappers[replacement_id], replacement, "new content cached")

			win.content = nil
			h.eq(win.content, nil, "content cleared")
			h.eq(app._callbacks[replacement_id], nil, "cleared content callback pruned")
			h.eq(app._wrappers[replacement_id], nil, "cleared content wrapper pruned")
			h.eq(replacement:is_valid(), false, "cleared content invalid")
			h.eq(replacement:destroy(), replacement, "stale destroy after clear safe")
		end)
	end)

	h.test("window content replacement preserves a detached new child", function()
		h.with_app({ backend = "null", headless = true }, function(app)
			local win = app:window(XML)
			local old_box = assert(win.content)
			local label = assert(win:find("label"))
			local button = assert(win:find("button"))
			local box_id, label_id, button_id = old_box.id, label.id, button.id

			button:on_click(function() end)
			win.content = label
			h.eq(win.content, label, "detached label becomes content")
			h.eq(label:is_valid(), true, "selected child survives")
			h.eq(app._wrappers[label_id], label, "selected child wrapper kept")
			h.eq(app._wrappers[box_id], nil, "old root pruned")
			h.eq(app._wrappers[button_id], nil, "other old child pruned")
			h.eq(app._callbacks[button_id], nil, "other old callback pruned")
			h.eq(old_box:is_valid(), false, "old root invalid")
			h.eq(old_box:destroy(), old_box, "stale root destroy safe")
			h.eq(button:destroy(), button, "stale child destroy safe")
		end)
	end)

	h.test("Window.close prunes callbacks and wrappers when it destroys", function()
		h.with_app({ backend = "null", headless = true }, function(app)
			local win = app:window(XML)
			local button = assert(win:find("button"))
			local win_id, button_id = win.id, button.id
			local allow = false

			win:on_close(function() return allow end)
			button:on_click(function() end)
			win:close()
			h.eq(win:is_valid(), true, "cancelled close keeps window")
			h.eq(app._callbacks[win_id].close ~= nil, true, "cancelled close keeps handler")
			h.eq(app._callbacks[button_id] ~= nil, true, "cancelled close keeps child handler")

			win:on_close(nil)
			allow = true
			win:close()
			h.eq(win:is_valid(), false, "allowed close destroys window")
			h.eq(app._callbacks[win_id], nil, "window close callback pruned")
			h.eq(app._callbacks[button_id], nil, "window close prunes child callback")
			h.eq(app._wrappers[win_id], nil, "window close prunes window cache")
			h.eq(app._wrappers[button_id], nil, "window close prunes child cache")
			h.eq(win:destroy(), win, "stale destroy after close safe")
			h.eq(button:destroy(), button, "stale child destroy after close safe")
		end)
	end)

	h.test("native window close is pruned at the step boundary", function()
		local raw = require("raven.raw")
		h.with_app({ backend = "null", headless = true }, function(app)
			local win = app:window(XML)
			local button = assert(win:find("button"))
			local win_id, button_id = win.id, button.id

			win:on_close(function() return true end)
			button:on_click(function() end)
			raw.Rwindow_close(win_id)
			h.eq(win:is_valid(), false, "native close destroyed window")

			for _ = 1, 60 do app:step(0) end
			h.eq(app._callbacks[win_id], nil, "periodic sweep prunes closed window callbacks")
			h.eq(app._callbacks[button_id], nil, "periodic sweep prunes closed child callbacks")
			h.eq(app._wrappers[win_id], nil, "periodic sweep prunes closed window cache")
			h.eq(app._wrappers[button_id], nil, "periodic sweep prunes closed child cache")
			h.eq(win:destroy(), win, "stale destroy after native close safe")
			h.eq(button:destroy(), button, "stale child destroy after native close safe")

			app:step(0)
			h.eq(#app._to_free, 0, "released callbacks drained after the sweep")
		end)
	end)

	h.test("step fallback sweep is periodic rather than per-frame", function()
		local raw = require("raven.raw")
		h.with_app({ backend = "null", headless = true }, function(app)
			local win = app:window(XML)
			local widget_valid = raw.Rwidget_is_valid
			local window_valid = raw.Rwindow_is_valid
			local calls = 0
			raw.Rwidget_is_valid = function(id)
				calls = calls + 1
				return widget_valid(id)
			end
			raw.Rwindow_is_valid = function(id)
				calls = calls + 1
				return window_valid(id)
			end
			local ok, err = pcall(function()
				for _ = 1, 59 do app:step(0) end
				h.eq(calls, 0, "no validity sweep on ordinary steps")
				app:step(0)
				h.eq(calls > 0, true, "validity sweep runs at the periodic boundary")
			end)
			raw.Rwidget_is_valid = widget_valid
			raw.Rwindow_is_valid = window_valid
			if not ok then error(err, 0) end
			win:destroy()
		end)
	end)

	h.test("content replacement and close keep managed maps bounded", function()
		local raw = require("raven.raw")
		h.with_app({ backend = "null", headless = true }, function(app)
			local win = app:window(XML)
			local previous_id
			for index = 1, 25 do
				local button = app:wrap(raw.Rbutton_create("button" .. index))
				local id = button.id
				button:on_click(function() end)
				win.content = button
				if previous_id then
					h.eq(app._callbacks[previous_id], nil, "previous content callback pruned")
					h.eq(app._wrappers[previous_id], nil, "previous content wrapper pruned")
				end
				previous_id = id
			end
			win.content = nil
			h.eq(app._callbacks[previous_id], nil, "final content callback pruned")
			h.eq(app._wrappers[previous_id], nil, "final content wrapper pruned")
			h.eq(next(app._callbacks), nil, "no callback registries left after content churn")
			local cached = 0
			for _ in pairs(app._wrappers) do cached = cached + 1 end
			h.eq(cached, 1, "only the window wrapper remains cached")
			app:step(0)
			h.eq(#app._to_free, 0, "content churn release queue drained")

			for _ = 1, 25 do
				local other = app:window(XML)
				local button = assert(other:find("button"))
				local window_id, button_id = other.id, button.id
				other:on_close(function() return true end)
				button:on_click(function() end)
				other:close()
				h.eq(app._callbacks[window_id], nil, "closed window callback pruned")
				h.eq(app._callbacks[button_id], nil, "closed window child callback pruned")
				h.eq(app._wrappers[window_id], nil, "closed window wrapper pruned")
				h.eq(app._wrappers[button_id], nil, "closed window child wrapper pruned")
			end
			h.eq(next(app._callbacks), nil, "no callback registries left after close churn")
			app:step(0)
			h.eq(#app._to_free, 0, "close churn release queue drained")
		end)
	end)

	h.test("popup churn keeps _seen_popups bounded and clears on destroy/shutdown", function()
		local raw = require("raven.raw")
		local function seen_stats(app)
			local windows, ids = 0, 0
			for _, entries in pairs(app._seen_popups) do
				windows = windows + 1
				for _ in pairs(entries) do ids = ids + 1 end
			end
			return windows, ids
		end
		local raven = require("raven")
		local app = raven.init({ backend = "null", headless = true })
		local ok, err = xpcall(function()
			local win = app:window(XML)
			local win_id = win.id
			for index = 1, 100 do
				local popup_id = raw.Rbutton_create("popup" .. index)
				local child_id = raw.Rlabel_create("child" .. index)
				raw.Rwidget_add_child(popup_id, child_id)
				raw.Rpopup_open(win_id, popup_id, 0, 0, nil, nil)
				local popup = app:wrap(popup_id)
				local child = app:wrap(child_id)
				h.eq(popup ~= nil and child ~= nil, true, "churn popup wrappers cached")
				popup:on_click(function() end)
				raw.Rpopup_close(popup_id, 0)
				raw.Rwidget_destroy(popup_id)
				if index == 1 then
					local windows, ids = seen_stats(app)
					h.eq(windows, 1, "popup observation remembers its window")
					h.eq(ids <= 2, true, "remembered popup ids stay bounded to one subtree")
				end
			end
			local windows, ids = seen_stats(app)
			h.eq(windows, 1, "window popup set exists after churn")
			h.eq(ids <= 2, true, "100 popup cycles do not accumulate stale ids")
			for _ = 1, 60 do app:step(0) end
			windows, ids = seen_stats(app)
			h.eq(windows, 0, "fallback sweep drops empty window popup set")
			h.eq(ids, 0, "fallback sweep removes stale popup ids")
			h.eq(next(app._callbacks), nil, "sweep prunes churn popup callbacks")

			local live_id = raw.Rbutton_create("live popup")
			raw.Rpopup_open(win_id, live_id, 0, 0, nil, nil)
			app:wrap(live_id)
			windows, ids = seen_stats(app)
			h.eq(windows, 1, "live popup ids remembered before destroy")
			h.eq(ids >= 1, true, "live popup id recorded")
			win:destroy()
			h.eq(app._seen_popups[win_id], nil, "window destroy drops remembered popup set")
			windows, ids = seen_stats(app)
			h.eq(windows, 0, "no remembered window sets after destroy")
			h.eq(ids, 0, "no remembered ids after destroy")

			local other = app:window(XML)
			local other_popup = raw.Rbutton_create("shutdown popup")
			raw.Rpopup_open(other.id, other_popup, 0, 0, nil, nil)
			app:wrap(other_popup)
			local before_windows, before_ids = seen_stats(app)
			h.eq(before_windows >= 1 and before_ids >= 1, true,
				"popup ids remembered before shutdown")
			app:shutdown()
			h.eq(next(app._seen_popups), nil, "shutdown resets remembered popup map")
			local after_windows, after_ids = seen_stats(app)
			h.eq(after_windows, 0, "shutdown leaves no remembered windows")
			h.eq(after_ids, 0, "shutdown leaves no remembered popup ids")
		end, debug.traceback)
		app:shutdown()
		if not ok then error(err, 0) end
	end)

	h.test("Widget.rect snapshots window popups", function()
		local raw = require("raven.raw")
		h.with_app({ backend = "null", headless = true }, function(app)
			local win = app:window(XML)
			local label = assert(win:find("label"))
			local rect
			h.eq(snapshot_calls(raw, function() rect = label.rect end) > 0, true,
				"Widget.rect snapshots window popups")
			h.eq(type(rect), "table", "rect result")
			h.eq(type(rect.width), "number", "rect width")
			win:destroy()
		end)
	end)

	h.test("repeated init/shutdown leaves no registry or cleanup growth", function()
		local raven = require("raven")
		for _ = 1, 25 do
			local app = raven.init({ backend = "null", headless = true })
			local win = app:window(XML)
			local button = assert(win:find("button"))
			local input = assert(win:find("input"))

			app:on("x", function() end)
			app:on_frame(function() end)
			button:on_click(function() end)
			input:on_change(function() end)
			app:shutdown()

			h.eq(next(app._callbacks), nil, "callback registries cleared")
			h.eq(next(app._actions), nil, "actions cleared")
			h.eq(next(app._to_free), nil, "release queue drained")
			h.eq(next(app._wrappers), nil, "wrapper cache cleared")
			h.eq(app._frame, nil, "frame callback cleared")
		end
	end)

	h.test("generic setters validate types before wrapper checks; content keeps its own guard", function()
		h.with_app({ backend = "null", headless = true }, function(app)
			local win = app:window(XML)
			win:destroy()
			h.raises(function() win.content = 5 end, "gone")
			h.raises(function() win.title = 5 end, "string")
			local closed = app:window(XML)
			app:shutdown()
			h.raises(function() closed.content = 5 end, "gone")
			h.raises(function() closed.title = "closed" end, "gone")
		end)
	end)

	h.test("window content rejects primitives, destroyed widgets and Window wrappers", function()
		local raw = require("raven.raw")
		h.with_app({ backend = "null", headless = true }, function(app)
			local win = app:window(XML)
			local content = assert(win.content)
			local content_id = content.id
			local other = app:window(XML)
			local doomed = app:wrap(raw.Rlabel_create("doomed"))
			doomed:destroy()
			raw.Rwidget_set_tooltip(raw.R_INVALID_ID, "phase3.stale.content")
			h.raises(function() win.content = 5 end, "widget of this App session")
			h.raises(function() win.content = "label" end, "widget of this App session")
			h.raises(function() win.content = true end, "widget of this App session")
			h.raises(function() win.content = doomed end, "widget of this App session")
			h.raises(function() win.content = other end, "widget of this App session")
			h.raises(function() win.content = {} end, "widget of this App session")
			h.eq(win.content, content, "old content kept after rejected assignments")
			h.eq(content:is_valid(), true, "old content remains valid")
			h.eq(app._wrappers[content_id], content, "old content wrapper kept")
			h.eq(app._to_free[1], nil, "no callback queued by rejected content")
			local stale = app:last_error()
			assert(stale and stale.code == "R_ERROR_INVALID_ID",
				"content rejection preserves stale error")
		end)
	end)

	h.test("window content replacement keeps the new widget subtree and its callbacks", function()
		local raw = require("raven.raw")
		h.with_app({ backend = "null", headless = true }, function(app)
			local win = app:window(XML)
			local old = assert(win.content)
			local old_button = assert(win:find("button"))
			local old_ids = { old.id, old_button.id }
			old_button:on_click(function() end)

			local new_box = app:wrap(raw.Rwidget_create(raw.R_WIDGET_VBOX))
			local new_button = app:wrap(raw.Rbutton_create("kept"))
			h.eq(raw.Rwidget_add_child(new_box.id, new_button.id) ~= 0, true, "new subtree built")
			local new_box_id, new_button_id = new_box.id, new_button.id
			local clicks = 0
			new_button:on_click(function() clicks = clicks + 1 end)

			win.content = new_box
			h.eq(win.content, new_box, "new container is content")
			h.eq(new_box:is_valid(), true, "new container survives")
			h.eq(new_button:is_valid(), true, "new descendant survives")
			h.eq(new_button.parent, new_box, "new descendant stays attached")
			h.eq(app._wrappers[new_box_id], new_box, "new container wrapper kept")
			h.eq(app._wrappers[new_button_id], new_button, "new child wrapper kept")
			h.eq(app._callbacks[new_button_id] ~= nil, true, "new child callback kept")
			for _, id in ipairs(old_ids) do
				h.eq(app._wrappers[id], nil, "old subtree wrapper pruned")
				h.eq(app._callbacks[id], nil, "old subtree callback pruned")
			end
			h.eq(old:is_valid(), false, "old root invalid")
			app:step(0)
			h.eq(#app._to_free, 0, "old callbacks drained")
			h.eq(clicks, 0, "new callback not fired by replacement")
		end)
	end)

	h.test("refused native content replacement leaves the old tree and error slot untouched", function()
		local raw = require("raven.raw")
		h.with_app({ backend = "null", headless = true }, function(app)
			local win = app:window(XML)
			local old = assert(win.content)
			local old_button = assert(win:find("button"))
			local old_id, old_button_id = old.id, old_button.id
			old_button:on_click(function() end)
			local replacement = app:wrap(raw.Rbutton_create("replacement"))
			local replacement_id = replacement.id

			local original = raw.Rwindow_set_content
			local ok, err = pcall(function()
				raw.Rwindow_set_content = function() end
				raw.Rwidget_set_tooltip(raw.R_INVALID_ID, "phase3.stale.content.refusal")
				win.content = replacement
			end)
			raw.Rwindow_set_content = original
			if not ok then error(err, 0) end

			h.eq(win.content, old, "old content still attached after native no-op")
			h.eq(old:is_valid(), true, "old root still valid")
			h.eq(old_button:is_valid(), true, "old child still valid")
			h.eq(app._wrappers[old_id], old, "old root wrapper kept")
			h.eq(app._wrappers[old_button_id], old_button, "old child wrapper kept")
			h.eq(app._callbacks[old_button_id] ~= nil, true, "old child callback kept")
			h.eq(replacement:is_valid(), true, "new widget itself remains valid")
			h.eq(app._wrappers[replacement_id], replacement, "new widget wrapper unchanged")
			h.eq(#app._to_free, 0, "nothing queued for release on refusal")
			local stale = app:last_error()
			assert(stale and stale.code == "R_ERROR_INVALID_ID",
				"native no-op leaves error slot untouched")
		end)
	end)

	h.test("window destroy prunes the island subtree and its callbacks immediately", function()
		local raw = require("raven.raw")
		h.with_app({ backend = "null", headless = true }, function(app)
			local win = app:window(XML)
			local win_id = win.id
			local island = app:wrap(raw.Risland_create())
			local island_id = island.id
			local island_child = app:wrap(raw.Rbutton_create("island button"))
			local child_id = island_child.id
			h.eq(raw.Rwidget_add_child(island_id, child_id) ~= 0, true, "island child created")
			island:on_changed(function() end)
			island_child:on_click(function() end)
			raw.Rwindow_set_island(win_id, island_id)
			h.eq(raw.Rwindow_get_island(win_id), island_id, "island attached to window")
			h.eq(app._callbacks[island_id] ~= nil, true, "island callback registered")
			h.eq(app._callbacks[child_id] ~= nil, true, "island child callback registered")
			h.eq(app._wrappers[island_id], island, "island wrapper cached")
			h.eq(app._wrappers[child_id], island_child, "island child wrapper cached")

			win:destroy()
			h.eq(app._callbacks[island_id], nil, "island callback pruned immediately")
			h.eq(app._callbacks[child_id], nil, "island child callback pruned immediately")
			h.eq(app._wrappers[island_id], nil, "island wrapper pruned immediately")
			h.eq(app._wrappers[child_id], nil, "island child wrapper pruned immediately")
			h.eq(island:is_valid(), false, "island invalid immediately")
			h.eq(island_child:is_valid(), false, "island child invalid immediately")
			h.raises(function() return island.id end, "gone")
			h.raises(function() return island_child.id end, "gone")
		end)
	end)

	h.test("tree item destroy prunes descendant wrappers immediately", function()
		local raw = require("raven.raw")
		h.with_app({ backend = "null", headless = true }, function(app)
			local tree = app:wrap(raw.Rwidget_create(raw.R_WIDGET_TREE_VIEW))
			local parent = assert(tree:add_item(raw.R_INVALID_ID, "parent"))
			local child = assert(tree:add_item(parent, "child"))
			local grandchild = assert(tree:add_item(child, "grandchild"))
			local parent_id, child_id, grandchild_id = parent.id, child.id, grandchild.id
			h.eq(app._wrappers[parent_id], parent, "parent wrapper cached")
			h.eq(app._wrappers[child_id], child, "child wrapper cached")
			h.eq(app._wrappers[grandchild_id], grandchild, "grandchild wrapper cached")

			parent:destroy()
			h.eq(app._wrappers[parent_id], nil, "parent wrapper pruned immediately")
			h.eq(app._wrappers[child_id], nil, "child wrapper pruned immediately")
			h.eq(app._wrappers[grandchild_id], nil, "grandchild wrapper pruned immediately")
			h.eq(parent:is_valid(), false, "parent invalid immediately")
			h.eq(child:is_valid(), false, "child invalid immediately")
			h.eq(grandchild:is_valid(), false, "grandchild invalid immediately")
			h.raises(function() return child.id end, "gone")
			h.raises(function() return grandchild.id end, "gone")
			h.eq(child:destroy(), child, "stale descendant destroy is safe")
			h.eq(tree:is_valid(), true, "tree stays valid")
			tree:destroy()
		end)
	end)

	h.test("close handler moving content preserves wrappers and callbacks", function()
		local raw = require("raven.raw")
		h.with_app({ backend = "null", headless = true }, function(app)
			local win = app:window(XML)
			local other = app:window(XML)
			local content = assert(win.content)
			local button = assert(win:find("button"))
			local content_id, button_id = content.id, button.id
			button:on_click(function() end)
			win:on_close(function()
				other.content = content
				return true
			end)
			win:close()
			h.eq(win:is_valid(), false, "closed window gone")
			h.eq(other.content, content, "content moved to the other window")
			h.eq(content:is_valid(), true, "moved content remains valid")
			h.eq(button:is_valid(), true, "moved button remains valid")
			h.eq(raw.Rwidget_is_valid(content_id) ~= 0, true, "moved content native-valid")
			h.eq(raw.Rwidget_is_valid(button_id) ~= 0, true, "moved button native-valid")
			h.eq(app._wrappers[content_id], content, "moved content wrapper kept")
			h.eq(app._wrappers[button_id], button, "moved button wrapper kept")
			h.eq(app._callbacks[button_id] ~= nil, true, "moved button callback kept")
			h.eq(app._callbacks[button_id].click.callback ~= nil, true, "moved button C callback alive")
			app:step(0)
			h.eq(app._callbacks[button_id].click.callback ~= nil, true, "live callback not freed by drain")
			h.eq(app._wrappers[button_id], button, "sweep keeps live wrapper")
			other:destroy()
		end)
	end)

	h.test("close handler moving the island preserves wrappers and callbacks", function()
		local raw = require("raven.raw")
		h.with_app({ backend = "null", headless = true }, function(app)
			local win = app:window(XML)
			local other = app:window(XML)
			local island = app:wrap(raw.Risland_create())
			local island_button = app:wrap(raw.Rbutton_create("island button"))
			local island_id, button_id = island.id, island_button.id
			raw.Rwidget_add_child(island_id, button_id)
			island_button:on_click(function() end)
			island:on_changed(function() end)
			raw.Rwindow_set_island(win.id, island_id)
			win:on_close(function()
				raw.Rwindow_set_island(other.id, island_id)
				return true
			end)
			win:close()
			h.eq(win:is_valid(), false, "closed window gone")
			h.eq(raw.Rwindow_get_island(other.id), island_id, "island moved to other window")
			h.eq(island:is_valid(), true, "moved island remains valid")
			h.eq(island_button:is_valid(), true, "moved island child remains valid")
			h.eq(app._wrappers[island_id], island, "moved island wrapper kept")
			h.eq(app._wrappers[button_id], island_button, "moved island child wrapper kept")
			h.eq(app._callbacks[button_id] ~= nil, true, "moved island child callback kept")
			h.eq(app._callbacks[island_id] ~= nil, true, "moved island callback kept")
			h.eq(app._callbacks[island_id].changed.callback ~= nil, true, "moved island C callback alive")
			app:step(0)
			h.eq(app._callbacks[island_id].changed.callback ~= nil, true, "island callback not freed by drain")
			other:destroy()
		end)
	end)

	h.test("tree clear_items and destroy prune tree item wrappers immediately", function()
		local raw = require("raven.raw")
		h.with_app({ backend = "null", headless = true }, function(app)
			local tree = app:wrap(raw.Rwidget_create(raw.R_WIDGET_TREE_VIEW))
			local parent = assert(tree:add_item(raw.R_INVALID_ID, "parent"))
			local child = assert(tree:add_item(parent, "child"))
			local grandchild = assert(tree:add_item(child, "grandchild"))
			local parent_id, child_id, grandchild_id = parent.id, child.id, grandchild.id
			h.eq(app._wrappers[parent_id], parent, "parent cached")
			h.eq(app._wrappers[child_id], child, "child cached")
			h.eq(app._wrappers[grandchild_id], grandchild, "grandchild cached")

			tree:clear_items()
			h.eq(tree:is_valid(), true, "tree remains valid after clear_items")
			h.eq(raw.Rtree_view_get_item_count(tree.id), 0, "tree items cleared")
			h.eq(app._wrappers[parent_id], nil, "cleared parent wrapper pruned immediately")
			h.eq(app._wrappers[child_id], nil, "cleared child wrapper pruned immediately")
			h.eq(app._wrappers[grandchild_id], nil, "cleared grandchild wrapper pruned immediately")
			h.eq(parent:is_valid(), false, "cleared parent invalid immediately")
			h.eq(child:is_valid(), false, "cleared child invalid immediately")
			h.eq(grandchild:is_valid(), false, "cleared grandchild invalid immediately")

			local again = assert(tree:add_item(raw.R_INVALID_ID, "again"))
			local again_child = assert(tree:add_item(again, "nest"))
			local again_id, again_child_id = again.id, again_child.id
			local again_cb = app._wrappers[again_id]
			h.eq(again_cb, again, "new tree item cached")
			tree:destroy()
			h.eq(app._wrappers[again_id], nil, "tree destroy prunes item wrapper immediately")
			h.eq(app._wrappers[again_child_id], nil, "tree destroy prunes descendant wrapper immediately")
			h.eq(again:is_valid(), false, "tree destroy item invalid immediately")
			h.eq(again_child:is_valid(), false, "tree destroy descendant invalid immediately")
		end)
	end)

	h.test("window destroy prunes dialog popup subtree and keeps live app popup", function()
		local raw = require("raven.raw")
		h.with_app({ backend = "null", headless = true }, function(app)
			local win = app:window(XML)
			local dialog_button = app:wrap(raw.Rbutton_create("dialog button"))
			local dialog_button_child = app:wrap(raw.Rlabel_create("dialog child"))
			raw.Rwidget_add_child(dialog_button.id, dialog_button_child.id)
			dialog_button:on_click(function() end)
			local dialog_id, dialog_child_id = dialog_button.id, dialog_button_child.id
			raw.Rdialog_open(win.id, dialog_id, nil, nil)
			h.eq(raw.Rwindow_has_dialog(win.id) ~= 0, true, "dialog opened")

			local popup_button = app:wrap(raw.Rbutton_create("app popup"))
			local popup_child = app:wrap(raw.Rlabel_create("app popup child"))
			raw.Rwidget_add_child(popup_button.id, popup_child.id)
			popup_button:on_click(function() end)
			local popup_id, popup_child_id = popup_button.id, popup_child.id
			raw.Rpopup_open(win.id, popup_id, 0, 0, nil, nil)
			h.eq(raw.Rpopup_is_open(popup_id) ~= 0, true, "app popup opened")

			win:destroy()
			h.eq(app._wrappers[dialog_id], nil, "dialog root wrapper pruned")
			h.eq(app._wrappers[dialog_child_id], nil, "dialog child wrapper pruned")
			h.eq(app._callbacks[dialog_id], nil, "dialog callback pruned")
			h.eq(dialog_button:is_valid(), false, "dialog content destroyed")
			h.eq(dialog_button_child:is_valid(), false, "dialog child destroyed")
			h.eq(app._wrappers[popup_id], popup_button, "app-owned popup wrapper kept")
			h.eq(app._wrappers[popup_child_id], popup_child, "app-owned popup child wrapper kept")
			h.eq(app._callbacks[popup_id] ~= nil, true, "app-owned popup callback kept")
			h.eq(popup_button:is_valid(), true, "app-owned popup content stays alive")
			h.eq(popup_child:is_valid(), true, "app-owned popup child stays alive")
		end)
	end)

	h.test("window close_popups keeps live app popup wrappers and callbacks", function()
		local raw = require("raven.raw")
		h.with_app({ backend = "null", headless = true }, function(app)
			local win = app:window(XML)
			local popup_button = app:wrap(raw.Rbutton_create("app popup"))
			local popup_id = popup_button.id
			popup_button:on_click(function() end)
			raw.Rpopup_open(win.id, popup_id, 0, 0, nil, nil)
			h.eq(raw.Rpopup_is_open(popup_id) ~= 0, true, "app popup opened")
			win:close_popups()
			h.eq(raw.Rpopup_is_open(popup_id), 0, "app popup closed")
			h.eq(app._wrappers[popup_id], popup_button, "live app popup wrapper kept")
			h.eq(app._callbacks[popup_id] ~= nil, true, "live app popup callback kept")
			h.eq(popup_button:is_valid(), true, "app-owned popup content alive after close")
			win:destroy()
		end)
	end)

	h.test("owner destroy prunes owned windows and their subtrees", function()
		local raw = require("raven.raw")
		h.with_app({ backend = "null", headless = true }, function(app)
			local owner = app:window(XML)
			local owned = app:window(XML)
			local button = assert(owned:find("button"))
			local owner_id, owned_id, button_id = owner.id, owned.id, button.id
			button:on_click(function() end)
			raw.Rwindow_set_owner(owned_id, owner_id)
			h.eq(raw.Rwindow_get_owner(owned_id), owner_id, "owner relation recorded")
			h.eq(app._wrappers[owned_id], owned, "owned window wrapper cached")
			h.eq(app._callbacks[button_id] ~= nil, true, "owned child callback registered")

			owner:destroy()
			h.eq(owner:is_valid(), false, "owner destroyed")
			h.eq(owned:is_valid(), false, "owned window destroyed with owner")
			h.eq(button:is_valid(), false, "owned child destroyed with owner")
			h.eq(app._wrappers[owner_id], nil, "owner wrapper pruned")
			h.eq(app._wrappers[owned_id], nil, "owned window wrapper pruned")
			h.eq(app._wrappers[button_id], nil, "owned child wrapper pruned")
			h.eq(app._callbacks[button_id], nil, "owned child callback pruned")
		end)
	end)
	h.test("window destroy skips stale windows when scanning owned subtrees", function()
		local raw = require("raven.raw")
		h.with_app({ backend = "null", headless = true }, function(app)
			local win = app:window(XML)
			local stale = app:window(XML)
			local stale_id = stale.id
			raw.Rwindow_destroy(stale_id)
			h.eq(raw.Rwindow_is_valid(stale_id), 0, "stale window destroyed natively")
			win:destroy()
			h.eq(win:is_valid(), false, "window destroyed")
			h.eq(app:last_error(), nil, "destroy does not pollute the error slot via stale owner scan")
		end)
	end)

	h.test("tree drop highlight accepts 0 sentinel but selection rejects 0", function()
		local raw = require("raven.raw")
		h.with_app({ backend = "null", headless = true }, function(app)
			local tree = app:wrap(raw.Rwidget_create(raw.R_WIDGET_TREE_VIEW))
			local item = assert(tree:add_item(raw.R_INVALID_ID, "item"))
			h.eq(tree:set_drop_highlight(0, false), nil, "drop highlight 0 removes highlight")
			h.eq(tree:set_drop_highlight(item, true), nil, "drop highlight accepts TreeItem")
			h.eq(tree:set_drop_highlight(raw.R_INVALID_ID, false), nil, "drop highlight accepts R_INVALID_ID")
			h.raises(function() tree.selected_item = 0 end, "TreeItem object or raw tree item id")
			h.raises(function() tree:scroll_to_item(0) end, "TreeItem object or raw tree item id")
			tree.selected_item = item
			h.eq(tree.selected_item, item, "selected item round-trips")
			tree.selected_item = nil
			h.eq(tree.selected_item, nil, "nil clears selected item")
			tree:destroy()
		end)
	end)

	h.test("date picker open setter snapshots popups and keeps live app popup", function()
		local raw = require("raven.raw")
		h.with_app({ backend = "null", headless = true }, function(app)
			local animations = raw.Rget_animations_enabled()
			raw.Rset_animations_enabled(0)
			local ok, err = pcall(function()
				local win = app:window(XML)
				local picker = app:wrap(raw.Rwidget_create(raw.R_WIDGET_DATE_PICKER))
				win.content = picker
				picker.open = true
				h.eq(picker.open, true, "date picker opened")
				h.eq(raw.Rwindow_get_popup_count(win.id) > 0, true, "calendar popup exists")
				local calendar_id = raw.Rwindow_get_popup(win.id, 0)
				local calendar = app:wrap(calendar_id)
				h.eq(calendar ~= nil, true, "calendar wrapper cached")

				local popup = app:wrap(raw.Rbutton_create("above calendar"))
				popup:on_click(function() end)
				local popup_id = popup.id
				raw.Rpopup_open(win.id, popup_id, 0, 0, nil, nil)
				h.eq(raw.Rpopup_is_open(popup_id) ~= 0, true, "app popup opened above calendar")

				local calls = 0
				local original = raw.Rwindow_get_popup_count
				raw.Rwindow_get_popup_count = function(id)
					calls = calls + 1
					return original(id)
				end
				local set_ok, set_err = pcall(function() picker.open = false end)
				local snapshot_calls = calls
				raw.Rwindow_get_popup_count = original
				if not set_ok then error(set_err, 0) end
				h.eq(snapshot_calls > 0, true, "property setter snapshots window popups")
				h.eq(picker.open, false, "date picker closed")
				h.eq(raw.Rpopup_is_open(popup_id), 0, "popup above calendar closed")
				h.eq(app._wrappers[popup_id], popup, "live app popup wrapper kept")
				h.eq(app._callbacks[popup_id] ~= nil, true, "live app popup callback kept")
				h.eq(calendar:is_valid(), true, "calendar stays alive as picker-owned popup")
				win:destroy()
			end)
			raw.Rset_animations_enabled(animations)
			if not ok then error(err, 0) end
		end)
	end)

	h.test("menu open snapshots popups for the window argument", function()
		local raw = require("raven.raw")
		h.with_app({ backend = "null", headless = true }, function(app)
			local win = app:window(XML)
			local popup = app:wrap(raw.Rbutton_create("menu close popup"))
			popup:on_click(function() end)
			local popup_id = popup.id
			raw.Rpopup_open(win.id, popup_id, 0, 0, nil, nil)
			h.eq(raw.Rpopup_is_open(popup_id) ~= 0, true, "app popup opened")

			local menu = app:wrap(raw.Rwidget_create(raw.R_WIDGET_MENU))
			local calls = {}
			local original = raw.Rwindow_get_popup_count
			raw.Rwindow_get_popup_count = function(id)
				calls[#calls + 1] = id
				return original(id)
			end
			local ok, err = pcall(function() menu:open(win, 0, 0) end)
			raw.Rwindow_get_popup_count = original
			if not ok then error(err, 0) end
			local saw_window = false
			for _, id in ipairs(calls) do
				if id == win.id then saw_window = true end
			end
			h.eq(saw_window, true, "menu open uses the window argument as popup snapshot target")
			h.eq(raw.Rpopup_is_open(popup_id), 0, "existing popup closed by menu open")
			h.eq(app._wrappers[popup_id], popup, "live app popup wrapper preserved")
			h.eq(app._callbacks[popup_id] ~= nil, true, "live app popup callback preserved")
			h.eq(menu:is_valid(), true, "menu remains valid")
			win:destroy()
		end)
	end)

	h.test("window content replacement prunes popups opened from old subtree", function()
		local raw = require("raven.raw")
		h.with_app({ backend = "null", headless = true }, function(app)
			local win = app:window(XML)
			local picker = app:wrap(raw.Rwidget_create(raw.R_WIDGET_DATE_PICKER))
			win.content = picker
			local live = app:wrap(raw.Rbutton_create("live app popup"))
			live:on_click(function() end)
			local live_id = live.id
			raw.Rpopup_open(win.id, live_id, 0, 0, nil, nil)
			h.eq(raw.Rpopup_is_open(live_id) ~= 0, true, "live app popup open")
			picker.open = true
			h.eq(raw.Rwindow_get_popup_count(win.id) >= 2, true, "calendar popup opened above app popup")
			local calendar_id
			for index = 0, raw.Rwindow_get_popup_count(win.id) - 1 do
				local id = raw.Rwindow_get_popup(win.id, index)
				if id ~= live_id then calendar_id = id end
			end
			assert(calendar_id ~= nil)
			local calendar = app:wrap(calendar_id)
			h.eq(calendar ~= nil, true, "calendar wrapper cached")

			local replacement = app:wrap(raw.Rbutton_create("replacement"))
			win.content = replacement
			h.eq(app._wrappers[calendar_id], nil, "calendar popup wrapper pruned immediately")
			h.eq(calendar:is_valid(), false, "calendar popup destroyed with old subtree")
			h.eq(raw.Rpopup_is_open(live_id) ~= 0, true, "independent app popup stays open")
			h.eq(app._wrappers[live_id], live, "live app popup wrapper kept")
			h.eq(app._callbacks[live_id] ~= nil, true, "live app popup callback kept")
			win:destroy()
		end)
	end)

	h.test("popup snapshot hooks cover visibility, expander, tab, switcher and carousel", function()
		local raw = require("raven.raw")
		h.with_app({ backend = "null", headless = true }, function(app)
			local win = app:window(XML)
			local label = assert(win:find("label"))
			h.eq(snapshot_calls(raw, function()
				label.visibility = "hidden"
			end) > 0, true, "Widget.visibility snapshots window popups")
			label.visibility = "visible"

			local expander = app:wrap(raw.Rwidget_create(raw.R_WIDGET_EXPANDER))
			local expander_child = app:wrap(raw.Rlabel_create("inside"))
			raw.Rwidget_add_child(expander.id, expander_child.id)
			win.content = expander
			expander.expanded = true
			h.eq(snapshot_calls(raw, function()
				expander.expanded = false
			end) > 0, true, "Expander.expanded snapshots window popups")

			local tabs = app:wrap(raw.Rwidget_create(raw.R_WIDGET_TAB_VIEW))
			local page1 = app:wrap(raw.Rlabel_create("page one"))
			local page2 = app:wrap(raw.Rlabel_create("page two"))
			win.content = tabs
			h.eq(snapshot_calls(raw, function()
				tabs:add_tab("One", page1)
			end) > 0, true, "TabView:add_tab snapshots window popups")
			tabs:add_tab("Two", page2)
			h.eq(snapshot_calls(raw, function()
				tabs.active = 2
			end) > 0, true, "TabView.active snapshots window popups")

			local switcher = app:wrap(raw.Rwidget_create(raw.R_WIDGET_SWITCHER))
			local switch1 = app:wrap(raw.Rlabel_create("switch one"))
			local switch2 = app:wrap(raw.Rlabel_create("switch two"))
			raw.Rwidget_add_child(switcher.id, switch1.id)
			raw.Rwidget_add_child(switcher.id, switch2.id)
			win.content = switcher
			h.eq(snapshot_calls(raw, function()
				switcher.index = 2
			end) > 0, true, "Switcher.index snapshots window popups")

			local carousel = app:wrap(raw.Rwidget_create(raw.R_WIDGET_CAROUSEL))
			local slide1 = app:wrap(raw.Rlabel_create("slide one"))
			local slide2 = app:wrap(raw.Rlabel_create("slide two"))
			local slide3 = app:wrap(raw.Rlabel_create("slide three"))
			raw.Rwidget_add_child(carousel.id, slide1.id)
			raw.Rwidget_add_child(carousel.id, slide2.id)
			raw.Rwidget_add_child(carousel.id, slide3.id)
			win.content = carousel
			h.eq(snapshot_calls(raw, function()
				carousel:set_page(2, false)
			end) > 0, true, "Carousel:set_page snapshots window popups")
			h.eq(snapshot_calls(raw, function()
				carousel:next()
			end) > 0, true, "Carousel:next snapshots window popups")
			h.eq(snapshot_calls(raw, function()
				carousel:prev()
			end) > 0, true, "Carousel:prev snapshots window popups")
			win:destroy()
		end)
	end)

	h.test("popup snapshot hooks cover DockArea show_panel and window state/focus methods", function()
		local raw = require("raven.raw")
		h.with_app({ backend = "null", headless = true }, function(app)
			local animations = raw.Rget_animations_enabled()
			raw.Rset_animations_enabled(0)
			local ok, err = pcall(function()
				local win = app:window(XML)
				local dock = app:wrap(raw.Rwidget_create(raw.R_WIDGET_DOCK_AREA))
				local panel = app:wrap(raw.Rbutton_create("panel"))
				win.content = dock
				dock:add_panel(panel, "Panel", "left", raw.R_INVALID_ID, 100)
				dock:hide_panel(panel)
				h.eq(snapshot_calls(raw, function()
					dock:show_panel(panel)
				end) > 0, true, "DockArea:show_panel snapshots window popups")
				for _, method in ipairs({ "hide", "show", "focus", "maximize", "minimize", "restore" }) do
					h.eq(snapshot_calls(raw, function()
						win[method](win)
					end) > 0, true, "Window:" .. method .. " snapshots window popups")
				end
				win:destroy()
			end)
			raw.Rset_animations_enabled(animations)
			if not ok then error(err, 0) end
		end)
	end)

	h.test("visibility, expander, tab, switcher and carousel close subtree popups and keep app popups", function()
		local raw = require("raven.raw")
		h.with_app({ backend = "null", headless = true }, function(app)
			local animations = raw.Rget_animations_enabled()
			raw.Rset_animations_enabled(0)
			local ok, err = pcall(function()
				local win = app:window(XML)
				local live = app:wrap(raw.Rbutton_create("live app popup"))
				live:on_click(function() end)

				local function find_popup(exclude)
					for index = raw.Rwindow_get_popup_count(win.id) - 1, 0, -1 do
						local id = raw.Rwindow_get_popup(win.id, index)
						if id ~= raw.R_INVALID_ID and id ~= exclude then
							return app:wrap(id)
						end
					end
					return nil
				end
				local function check_section(picker, action, label)
					picker.open = true
					local calendar = find_popup(live.id)
					h.eq(calendar ~= nil, true, label .. " calendar popup opened")
					raw.Rpopup_open(win.id, live.id, 0, 0, nil, nil)
					h.eq(raw.Rpopup_is_open(live.id) ~= 0, true, label .. " live app popup opened above calendar")
					action()
					h.eq(raw.Rpopup_is_open(live.id), 0, label .. " closes live app popup above")
					h.eq(app._wrappers[live.id], live, label .. " keeps live app popup wrapper")
					h.eq(app._callbacks[live.id] ~= nil, true, label .. " keeps live app popup callback")
					h.eq(live:is_valid(), true, label .. " keeps live app popup content")
					h.eq(calendar:is_valid(), true, label .. " keeps calendar alive with owner")
				end

				local picker = app:wrap(raw.Rwidget_create(raw.R_WIDGET_DATE_PICKER))
				win.content = picker
				check_section(picker, function()
					picker.visibility = "hidden"
				end, "visibility")
				picker.visibility = "visible"

				local expander = app:wrap(raw.Rwidget_create(raw.R_WIDGET_EXPANDER))
				local exp_picker = app:wrap(raw.Rwidget_create(raw.R_WIDGET_DATE_PICKER))
				raw.Rwidget_add_child(expander.id, exp_picker.id)
				win.content = expander
				expander.expanded = true
				check_section(exp_picker, function()
					expander.expanded = false
				end, "expander")

				local tabs = app:wrap(raw.Rwidget_create(raw.R_WIDGET_TAB_VIEW))
				local page1 = app:wrap(raw.Rwidget_create(raw.R_WIDGET_VBOX))
				local page2 = app:wrap(raw.Rwidget_create(raw.R_WIDGET_VBOX))
				local tab_picker = app:wrap(raw.Rwidget_create(raw.R_WIDGET_DATE_PICKER))
				raw.Rwidget_add_child(page1.id, tab_picker.id)
				win.content = tabs
				tabs:add_tab("One", page1)
				tabs:add_tab("Two", page2)
				tabs.active = 1
				check_section(tab_picker, function()
					tabs.active = 2
				end, "tab view")

				local switcher = app:wrap(raw.Rwidget_create(raw.R_WIDGET_SWITCHER))
				local switch1 = app:wrap(raw.Rwidget_create(raw.R_WIDGET_VBOX))
				local switch2 = app:wrap(raw.Rwidget_create(raw.R_WIDGET_VBOX))
				local switch_picker = app:wrap(raw.Rwidget_create(raw.R_WIDGET_DATE_PICKER))
				raw.Rwidget_add_child(switch1.id, switch_picker.id)
				raw.Rwidget_add_child(switcher.id, switch1.id)
				raw.Rwidget_add_child(switcher.id, switch2.id)
				win.content = switcher
				switcher.index = 1
				check_section(switch_picker, function()
					switcher.index = 2
				end, "switcher")

				local carousel = app:wrap(raw.Rwidget_create(raw.R_WIDGET_CAROUSEL))
				local slide_pickers = {}
				for index = 1, 3 do
					local slide = app:wrap(raw.Rwidget_create(raw.R_WIDGET_VBOX))
					local slide_picker = app:wrap(raw.Rwidget_create(raw.R_WIDGET_DATE_PICKER))
					raw.Rwidget_add_child(slide.id, slide_picker.id)
					raw.Rwidget_add_child(carousel.id, slide.id)
					slide_pickers[index] = slide_picker
				end
				win.content = carousel
				carousel:set_page(1, false)
				check_section(slide_pickers[1], function()
					carousel:set_page(2, false)
				end, "carousel set_page")
				check_section(slide_pickers[2], function()
					carousel:next()
				end, "carousel next")
				check_section(slide_pickers[3], function()
					carousel:prev()
				end, "carousel prev")
				win:destroy()
			end)
			raw.Rset_animations_enabled(animations)
			if not ok then error(err, 0) end
		end)
	end)

	h.test("owner destroy prunes closed internal popup wrappers and keeps live app popups", function()
		local raw = require("raven.raw")
		h.with_app({ backend = "null", headless = true }, function(app)
			local animations = raw.Rget_animations_enabled()
			raw.Rset_animations_enabled(0)
			local ok, err = pcall(function()
				local win = app:window(XML)
				local picker = app:wrap(raw.Rwidget_create(raw.R_WIDGET_DATE_PICKER))
				win.content = picker
				picker.open = true
				local calendar_id = raw.Rwindow_get_popup(win.id, 0)
				local calendar = app:wrap(calendar_id)
				h.eq(calendar ~= nil, true, "calendar wrapper cached")
				picker.open = false
				h.eq(calendar:is_valid(), true, "closed calendar stays alive with owner")

				local live = app:wrap(raw.Rbutton_create("live app popup"))
				live:on_click(function() end)
				raw.Rpopup_open(win.id, live.id, 0, 0, nil, nil)
				h.eq(raw.Rpopup_is_open(live.id) ~= 0, true, "live app popup open")

				picker:destroy()
				h.eq(calendar:is_valid(), false, "calendar destroyed with owner")
				h.eq(app._wrappers[calendar_id], nil, "closed internal calendar wrapper pruned immediately")
				h.eq(raw.Rpopup_is_open(live.id) ~= 0, true, "live app popup stays open")
				h.eq(app._wrappers[live.id], live, "live app popup wrapper kept")
				h.eq(app._callbacks[live.id] ~= nil, true, "live app popup callback kept")
				h.eq(live:is_valid(), true, "live app popup content alive")

				local combo = app:wrap(raw.Rwidget_create(raw.R_WIDGET_COMBO_BOX))
				win.content = combo
				combo:add_item("one")
				combo.open = true
				local list_id = raw.Rwindow_get_popup(
					win.id, raw.Rwindow_get_popup_count(win.id) - 1)
				h.eq(list_id ~= live.id, true, "combo list popup is distinct from live app popup")
				local list = app:wrap(list_id)
				h.eq(list ~= nil, true, "combo list wrapper cached")
				combo.open = false
				combo:destroy()
				h.eq(list:is_valid(), false, "combo list destroyed with owner")
				h.eq(app._wrappers[list_id], nil, "closed internal combo list wrapper pruned immediately")
				h.eq(raw.Rpopup_is_open(live.id) ~= 0, true, "live app popup still open after combo destroy")
				h.eq(app._wrappers[live.id], live, "live app popup wrapper still kept")

				raw.Rpopup_close(live.id, 0)
				h.eq(raw.Rpopup_is_open(live.id), 0, "app popup closed before color picker click")
				local color = app:wrap(raw.Rwidget_create(raw.R_WIDGET_COLOR_PICKER))
				win.content = color
				color.popup = true
				raw.Rtest_pump(2)
				h.eq(raw.Rtest_click(color.id) ~= 0, true, "color picker popup mode clicked")
				local panel_id = raw.Rwindow_get_popup(win.id, 0)
				h.eq(panel_id ~= raw.R_INVALID_ID, true, "color panel popup exists")
				local panel = app:wrap(panel_id)
				h.eq(panel ~= nil, true, "color panel wrapper cached")
				raw.Rpopup_open(win.id, live.id, 0, 0, nil, nil)
				h.eq(raw.Rpopup_is_open(live.id) ~= 0, true, "live app popup opened above color panel")
				color:destroy()
				h.eq(panel:is_valid(), false, "color panel destroyed with owner")
				h.eq(app._wrappers[panel_id], nil, "internal color panel wrapper pruned")
				h.eq(raw.Rpopup_is_open(live.id), 0, "popup above color panel closed")
				h.eq(app._wrappers[live.id], live, "live app popup wrapper survives color panel close")
				h.eq(app._callbacks[live.id] ~= nil, true, "live app popup callback survives color panel close")
				h.eq(live:is_valid(), true, "live app popup content survives color panel close")
				win:destroy()
			end)
			raw.Rset_animations_enabled(animations)
			if not ok then error(err, 0) end
		end)
	end)

end
