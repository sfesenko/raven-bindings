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
end
