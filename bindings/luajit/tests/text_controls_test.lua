local XML = [[
<Window Title="Controls" Width="400" Height="300">
    <VBox Spacing="8" Slot.Padding="12">
        <Label Name="label" Text="Hello"/>
        <Button Name="button" Text="Greet"/>
        <TextInput Name="input" Placeholder="Type"/>
        <Checkbox Name="check" Text="Check"/>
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
	h.test("Label, Button, TextInput and Checkbox", function()
		local raw = require("raven.raw")

		h.with_app({ backend = "null", headless = true }, function(app)
			local win = app:window(XML)
			local label = assert(win:find("label"))
			local button = assert(win:find("button"))
			local input = assert(win:find("input"))
			local checkbox = assert(win:find("check"))

			label.text = "Hi"
			h.eq(label.text, "Hi", "label text")
			label.text_size = 20
			h.raises(function() return label.text_size end, "write-only")
			label.text_align = "center"
			h.raises(function() return label.text_align end, "write-only")
			label.wrap = true
			h.raises(function() return label.wrap end, "write-only")
			label.markdown = true
			h.eq(label.markdown, true, "markdown")
			label.selectable = true
			h.eq(label.selectable, true, "selectable")
			h.eq(type(label.plain_text), "string", "plain text")
			h.eq(type(label.selected_text), "string", "selected text")
			label:select_all()
			label:clear_selection()
			label["select-all"](label)
			label["clear-selection"](label)

			button.text = "Press"
			h.raises(function() return button.text end, "write-only")
			button.style = "primary"
			h.raises(function() return button.style end, "write-only")
			local clicked, clicks = nil, 0
			button:on_click(function(sender)
				clicked = sender
				clicks = clicks + 1
			end)
			click(app, button)
			h.eq(clicked, button, "button clicked")
			for _ = 1, 200 do
				raw.Rwindow_inject_mouse_button(win.id, raw.R_MOUSE_LEFT, 1)
				raw.Rwindow_inject_mouse_button(win.id, raw.R_MOUSE_LEFT, 0)
			end
			h.eq(clicks, 201, "clicked with the JIT warm")
			button:on_click(nil)

			input.text = "Zoé"
			h.eq(input.text, "Zoé", "input text")
			input.placeholder = "Name"
			h.raises(function() return input.placeholder end, "write-only")
			input.password = true
			h.eq(input.password, true, "password")
			input.read_only = true
			h.eq(input.read_only, true, "read only")
			input.read_only = false
			input["read-only"] = true
			h.eq(input["read-only"], true, "hyphen property")
			input["read-only"] = false
			input.max_length = 20
			h.raises(function() return input.max_length end, "write-only")
			local changed, submitted
			input:on_change(function(_, text) changed = text end)
			input:on_submit(function(_, text) submitted = text end)
			input:focus()
			raw.Rwindow_inject_text(win.id, "!")
			h.eq(input.text, "Zoé!", "typed text")
			h.eq(changed, "Zoé!", "changed callback")
			raw.Rwindow_inject_key(win.id, raw.R_KEY_ENTER, 1, 0)
			raw.Rwindow_inject_key(win.id, raw.R_KEY_ENTER, 0, 0)
			h.eq(submitted, "Zoé!", "submitted callback")

			checkbox.checked = true
			h.eq(checkbox.checked, true, "checked")
			checkbox.style = "switch"
			h.raises(function() return checkbox.style end, "write-only")
			local toggled
			checkbox:on_change(function(_, checked) toggled = checked end)
			click(app, checkbox)
			h.eq(toggled, false, "checkbox changed")
		end)
	end)

	h.test("widget event rebind and unbind", function()
		h.with_app({ backend = "null", headless = true }, function(app)
			local win = app:window(XML)
			local button = assert(win:find("button"))
			local clicks = 0
			for _ = 1, 100 do
				button:on_click(function() clicks = clicks + 1 end)
			end
			click(app, button)
			h.eq(clicks, 1, "rebound click fires once")

			button:on_click(nil)
			click(app, button)
			h.eq(clicks, 1, "unbound click does not fire")
		end)
	end)
end
