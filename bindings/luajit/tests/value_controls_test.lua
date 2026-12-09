local XML = [[
<Window Title="Values" Width="400" Height="300">
    <VBox Spacing="8" Slot.Padding="12">
        <Slider Name="slider" Min="0" Max="10" Value="0.5"/>
        <ProgressBar Name="progress" Value="0.25"/>
        <ComboBox Name="combo"/>
        <ListView Name="list"/>
    </VBox>
</Window>]]

return function(h)
	h.test("Slider, ProgressBar, ComboBox and ListView", function()
		h.with_app({ backend = "null", headless = true }, function(app)
			local win = app:window(XML)
			local slider = assert(win:find("slider"))
			local progress = assert(win:find("progress"))
			local combo = assert(win:find("combo"))
			local list = assert(win:find("list"))

			slider.value = 0.5
			h.eq(slider.value, 0.5, "slider value")
			slider.range = { 0, 10, 1 }
			h.eq(slider.range.max, 10, "slider max")
			h.eq(slider.range.step, 1, "slider step")
			slider.orientation = "vertical"
			h.raises(function() return slider.orientation end, "write-only")
			slider:on_change(function() end)
			slider:on_change(nil)

			progress.value = 0.75
			h.eq(progress.value, 0.75, "progress value")

			combo.items = { "one", "two" }
			h.eq(#combo.items, 2, "combo items")
			combo.selected = 2
			h.eq(combo.selected, 2, "combo selected")
			h.eq(combo:item(1), "one", "combo item")
			combo.selected = nil
			h.eq(combo.selected, nil, "combo none")
			h.raises(function() combo.selected = 3 end, "out of range")
			h.eq(combo:add_item("three"), 3, "combo add")
			h.eq(combo:add_item("four"), 4, "combo add second")
			h.eq(combo:item(3), "three", "combo added item")
			combo:clear_items()
			h.eq(#combo.items, 0, "combo clear")
			combo:on_change(function() end)
			combo:on_change(nil)

			list.items = { "a", "b", "c" }
			h.eq(#list.items, 3, "list items")
			h.eq(list:add_item("d"), 4, "list add")
			list:remove_item(2)
			h.eq(list.items[2], "c", "list remove")
			h.eq(list.items[3], "d", "list remove tail")
			list.selected = 1
			h.eq(list.selected, 1, "list selected")
			list.selected = nil
			h.eq(list.selected, nil, "list none")
			h.raises(function() list.selected = 99 end, "out of range")
			list:scroll_to_item(1)
			h.eq(list:item(2), "c", "list item")
			list:on_change(function() end)
			list:on_change(nil)
			list:on_activate(function() end)
			list:on_activate(nil)
		end)
	end)
end
