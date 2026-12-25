local XML = [[
<Window Title="Test" Width="360" Height="200">
    <VBox Spacing="10" Slot.Padding="16">
        <Label Name="title" Text="Hello"/>
        <TextInput Name="name" Placeholder="Your name"/>
        <Button Text="Greet" OnClicked="greet"/>
    </VBox>
</Window>]]

return function(h)
	h.test("window creation, wrapping and Widget navigation", function()
		local raw = require("raven.raw")

		h.with_app({ backend = "null", headless = true }, function(app)
			local win = app:window(XML)
			h.eq(win.type, "window", "window type")
			h.eq(win:is_valid(), true, "window valid")

			local title = assert(win:find("title"))
			h.eq(title.type, "label", "label type")
			h.eq(title.window, win, "label window")
			h.eq(title.parent.type, "vbox", "label parent")

			local count = 0
			for _ in title.parent:children() do count = count + 1 end
			h.eq(count >= 3, true, "children iterator")
			h.eq(win:find("missing"), nil, "missing widget")

			local id = title.id
			raw.Rwidget_destroy(id)
			h.eq(title:is_valid(), false, "destroyed invalid")
			h.raises(function() return title.id end, "gone")

			local created = raw.Rlabel_create("raw")
			local wrapped = assert(app:wrap(created))
			h.eq(wrapped.type, "label", "wrapped raw label")
			raw.Rwidget_destroy(created)
			h.eq(app:wrap(created), nil, "destroyed wrap")

			h.raises(function() app:window("<Window><Nope></Window>") end, "window")
		end)
	end)

	h.test("Widget properties and slot methods", function()
		local raw = require("raven.raw")

		h.with_app({ backend = "null", headless = true }, function(app)
			local win = app:window(XML)
			local label = assert(win:find("title"))

			label.name = "renamed"
			h.eq(win:find("renamed"), label, "renamed")

			raw.Rdraw_frame()
			h.eq(label.rect.width > 0, true, "rect width")
			h.eq(label.desired_size.height > 0, true, "desired height")

			label.visibility = "collapsed"
			h.eq(label.visibility, "collapsed", "visibility")
			label.enabled = false
			h.eq(label.enabled, false, "enabled")
			label.tooltip = "hint"
			h.eq(label.tooltip, "hint", "tooltip")
			label.tooltip = nil
			h.eq(label.tooltip, "", "cleared tooltip")
			label.action = "greet"
			h.eq(label.action, "greet", "action")
			h.eq(type(label.focused), "boolean", "focused")
			h.eq(type(label.hovered), "boolean", "hovered")

			label.padding = 8
			h.raises(function() return label.padding end, "write-only")
			label.fill = 1
			h.raises(function() return label.fill end, "write-only")
			label.halign = "center"
			h.raises(function() return label.halign end, "write-only")
			label.valign = "center"
			h.raises(function() return label.valign end, "write-only")

			label:focus()
			label:set_size(100, 20)
			label:set_min_size(10, 10)
			label:set_max_size(200, 200)
			label:set_grid(0, 0, 1, 1)
			label:set_anchors(0, 0, 1, 1)

			h.raises(function() label.nope = 1 end, "no property")
			h.raises(function() return label.nope end, "no property or method")

			label:destroy()
			h.eq(label:is_valid(), false, "destroyed")
		end)
	end)

	h.test("App run loop and frame callback", function()
		h.with_app({ backend = "null", headless = true }, function(app)
			local win = app:window(XML)
			h.eq(win:is_valid(), true, "window")
			local frames = 0
			app:on_frame(function()
				frames = frames + 1
				if frames >= 2 then app:quit(0) end
			end)
			h.eq(app:run(), 0, "run exit code")
			h.eq(frames >= 2, true, "frame callback")
		end)
	end)

	h.test("window from a file", function()
		h.with_app({ backend = "null", headless = true }, function(app)
			-- Avoid os.tmpname() on Windows (MSVCRT returns a path in the
			-- current drive root): create the temporary file under TEMP/TMPDIR.
			local directory = os.getenv("TMPDIR") or os.getenv("TEMP")
				or os.getenv("TMP") or "."
			local separator = directory:sub(-1):match("[/\\]") and "" or "/"
			local path = directory .. separator .. "raven-widget-test-"
				.. tostring(os.time()) .. "-" .. tostring(math.random(100000, 999999))
				.. ".xml"
			local file = assert(io.open(path, "w"))
			file:write(XML)
			file:close()
			local ok, result = pcall(function() return app:window_file(path) end)
			os.remove(path)
			if not ok then error(result, 0) end
			h.eq(result.type, "window", "file window")
			h.eq(result:find("title") ~= nil, true, "file window content")
		end)
	end)
end
