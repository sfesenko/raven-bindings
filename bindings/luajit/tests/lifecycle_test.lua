local XML = [[
<Window Title="Lifecycle" Width="320" Height="200">
    <VBox Spacing="8" Slot.Padding="12">
        <Label Name="label" Text="Hello"/>
        <Button Name="button" Text="Press"/>
        <TextInput Name="input" Placeholder="Type"/>
    </VBox>
</Window>]]

return function(h)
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

			app:step(0)
			h.eq(app._callbacks[win_id], nil, "step prunes closed window callbacks")
			h.eq(app._callbacks[button_id], nil, "step prunes closed child callbacks")
			h.eq(app._wrappers[win_id], nil, "step prunes closed window cache")
			h.eq(app._wrappers[button_id], nil, "step prunes closed child cache")
			h.eq(win:destroy(), win, "stale destroy after native close safe")
			h.eq(button:destroy(), button, "stale child destroy after native close safe")

			app:step(0)
			h.eq(#app._to_free, 0, "released callbacks drained on the next step")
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
end
