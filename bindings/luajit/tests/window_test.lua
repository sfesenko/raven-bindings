local XML = [[
<Window Title="Test" Width="360" Height="200">
    <VBox Spacing="10" Slot.Padding="16">
        <Label Name="title" Text="Hello"/>
    </VBox>
</Window>]]

return function(h)
	h.test("Window properties, methods and callbacks", function()
		local raw = require("raven.raw")

		h.with_app({ backend = "null", headless = true }, function(app)
			local win = app:window(XML)

			win.title = "Renamed"
			h.eq(win.title, "Renamed", "title")
			h.eq(win.size.width, 360, "size width")
			win.size = { width = 400, height = 300 }
			h.eq(win.size.width, 400, "size set")

			local resized, resizes = nil, 0
			win:on_resize(function(_, width, height)
				resized = { width, height }
				resizes = resizes + 1
			end)
			win.size = { 500, 400 }
			h.eq(resized[1], 500, "resize callback width")
			h.eq(resized[2], 400, "resize callback height")
			for index = 1, 200 do
				win.size = { 500 + (index % 2), 400 }
			end
			h.eq(resizes, 201, "resized with the JIT warm")

			win.opacity = 0.5
			h.eq(win.opacity, 0.5, "opacity")
			win.theme = "RavenDark"
			h.eq(win.theme, "RavenDark", "theme")
			h.eq(type(win.scale), "number", "scale")
			h.eq(type(win.active), "boolean", "active")
			win.topmost = true
			h.raises(function() return win.topmost end, "write-only")

			local label = app:wrap(raw.Rlabel_create("content"))
			win.content = label
			h.eq(win.content, label, "content")
			h.eq(rawget(_G, "child"), nil, "no global leak")
			win.content = nil
			h.eq(win.content, nil, "cleared content")

			win:center()
			win:show()
			win:hide()
			win:maximize()
			win:minimize()
			win:restore()
			win:request_redraw()
			win:set_continuous_redraw(false)

			win:on_close(function() return false end)
			win:close()
			h.eq(win:is_valid(), true, "close cancelled")
			win:on_close(nil)
			win:close()
			h.eq(win:is_valid(), false, "close allowed")
		end)
	end)

	h.test("Window methods, stale sessions and destroy/recreate", function()
		local raven = require("raven")
		local raw = require("raven.raw")

		local app = raven.init({ backend = "null", headless = true })
		local win = app:window(XML)
		local label = assert(win:find("title"))

		win:set_size(240, 160)
		h.eq(win.size.width, 240, "Window.set_size writes the window size")
		win:set_min_size(80, 60)
		win:focus()

		local first = app:wrap(raw.Rlabel_create("first"))
		local first_id = first.id
		first:destroy()
		local second = app:wrap(raw.Rlabel_create("second"))
		h.eq(first_id ~= second.id, true, "destroy/recreate gets a new raw id")
		h.eq(first:is_valid(), false, "destroyed wrapper stays invalid")

		h.raises(function() win:set_grid(0, 0, 1, 1) end, "not supported")
		h.raises(function() return win.padding end, "not supported")

		app:shutdown()
		local app2 = raven.init({ backend = "null", headless = true })
		h.eq(win:is_valid(), false, "stale window invalid after re-init")
		h.eq(label:is_valid(), false, "stale widget invalid after re-init")
		h.raises(function() win.title = "stale" end, "gone")
		h.raises(function() return label.text end, "gone")
		h.raises(function()
			win:on_close(function() return false end)
		end, "gone")

		local fresh = app2:window(XML)
		local fresh_label = assert(fresh:find("title"))
		h.raises(function() fresh.content = label end, "App session")
		h.eq(fresh:is_valid(), true, "fresh window remains valid")

		local doomed = app2:window(XML)
		doomed:destroy()
		h.eq(doomed:is_valid(), false, "Window.destroy destroys the window")
		app2:shutdown()
	end)

	h.test("App:window and window_file validate arguments before thread and session checks", function()
		local raw = require("raven.raw")
		h.with_app({ backend = "null", headless = true }, function(app)
			raw.Rwidget_set_tooltip(raw.R_INVALID_ID, "phase3.stale.window")
			local original_thread = raw.Ris_ui_thread
			local ok, err = pcall(function()
				raw.Ris_ui_thread = function() return 0 end
				h.raises(function() app:window(XML) end, "UI thread")
				h.raises(function() app:window_file("/tmp/none.rxml") end, "UI thread")
				h.raises(function() app:window(123) end, "XML string")
				h.raises(function() app:window_file(nil) end, "path")
			end)
			raw.Ris_ui_thread = original_thread
			if not ok then error(err, 0) end
			local stale = app:last_error()
			assert(stale and stale.code == "R_ERROR_INVALID_ID",
				"wrong-thread window guards preserve stale error")
			h.eq(raw.Ris_initialized() ~= 0, true, "wrong-thread creation did not initialize/change native")

			local original_init = raw.Ris_initialized
			ok, err = pcall(function()
				raw.Ris_initialized = function() return 0 end
				h.raises(function() app:window(XML) end, "not initialized")
				h.raises(function() app:window_file("/tmp/none.rxml") end, "not initialized")
				h.raises(function() app:window({}) end, "XML string")
				h.raises(function() app:window_file(42) end, "path")
			end)
			raw.Ris_initialized = original_init
			if not ok then error(err, 0) end

			app:shutdown()
			h.raises(function() app:window(XML) end, "not initialized")
			h.raises(function() app:window_file("/tmp/none.rxml") end, "not initialized")
			h.raises(function() app:window(123) end, "XML string")
			h.raises(function() app:window_file(nil) end, "path")
		end)
	end)
end
