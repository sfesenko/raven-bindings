local ffi = require("ffi")

local function callback(app, widget, event)
	local registry = app._callbacks[widget.id]
	assert(registry, "no callback registry for " .. tostring(widget.id))
	local bound = assert(registry[event], "no bound event " .. tostring(event))
	return bound.callback, bound
end

return function(h)
	h.test("generated method/property validation rejects bad calls before native or session checks", function()
		local runtime = require("raven.runtime")
		local calls = 0
		local fake_raw = {
			Rfake_get_number = function() return 7 end,
			Rfake_get_bool = function() return 1 end,
			Rfake_set = function() calls = calls + 1 end,
			Rfake_pair = function() calls = calls + 1 end,
			Rfake_text = function() calls = calls + 1 end,
		}
		local classes = runtime.build({
			Test = {
				properties = {
					n = { get = { fn = "Rfake_get_number" }, set = { fn = "Rfake_set" }, kind = "number" },
					flag = { get = { fn = "Rfake_get_bool" }, set = { fn = "Rfake_set" }, kind = "bool" },
					text = { get = { fn = "Rfake_get_number" }, set = { fn = "Rfake_text" }, kind = "string" },
				},
				methods = {
					pair = { fn = "Rfake_pair", args = { "number", "string" } },
				},
			},
		}, fake_raw)
		local object = runtime.new_object(nil, 1, classes.Test)

		h.raises(function() object:pair(1) end, "Test:pair expects 2 arguments, got 1")
		h.raises(function() object:pair(1, "a", 3) end, "Test:pair expects 2 arguments, got 3")
		h.raises(function() object:pair("x", "a") end, "expects a finite number")
		h.raises(function() object:pair(1, 2) end, "expects a string")
		h.eq(calls, 0, "no native call for bad method calls")

		local setter = classes.Test.properties.n.set
		h.raises(function() setter(object) end, "Test.n setter expects 1 argument, got 0")
		h.raises(function() setter(object, 1, 2) end, "Test.n setter expects 1 argument, got 2")
		h.raises(function() setter(object, "x") end, "expects a finite number")
		h.raises(function() setter(object, nil) end, "expects a finite number")
		h.eq(calls, 0, "no native call for bad property setters")
		h.raises(function() object.flag = "yes" end, "expects a boolean or 0/1")
		h.raises(function() object.flag = 2 end, "expects a boolean or 0/1")
		h.raises(function() object.text = {} end, "expects a string")
		h.eq(calls, 0, "no native call for rejected bool/string values")
		h.raises(function() classes.Test.properties.n.get(object, 1) end, "getter expects no arguments")
		object.n = 4
		h.eq(calls, 1, "valid setter reaches native")
		object.flag = 1
		h.eq(calls, 2, "valid bool setter reaches native")
		object.text = nil
		h.eq(calls, 3, "nullable string setter reaches native")

		h.raises(function()
			runtime.build({
				Bad = { properties = { x = { set = { fn = "Rfake_set" }, kind = "bogus" } } },
			}, fake_raw)
		end, "unknown property kind")
		h.raises(function()
			runtime.build({
				Bad = { properties = { x = { set = { fn = "Rfake_set" } } } },
			}, fake_raw)
		end, "needs a valid kind")
		h.raises(function()
			runtime.build({
				Bad = { methods = { m = { fn = "Rfake_pair", args = { "any" } } } },
			}, fake_raw)
		end, "unknown kind")

		h.with_app({ backend = "null", headless = true }, function(app)
			local label = app:wrap(require("raven.raw").Rlabel_create("stale"))
			local cls = label._class
			label:destroy()
			h.raises(function() label.text = 5 end, "expects a string")
			h.raises(function() label:set_size("bad", 1) end, "expects a finite number")
			h.raises(function() label:set_size(1) end, "expects 2 arguments")
			h.raises(function() cls.properties.text.get(label, 1) end, "getter expects no arguments")
		end)
	end)

	h.test("property conversions, bool agreement and special validation", function()
		local raw = require("raven.raw")
		h.with_app({ backend = "null", headless = true }, function(app)
			local label = app:wrap(raw.Rlabel_create("x"))
			h.raises(function() label.text = 5 end, "expects a string")
			label.text = nil
			h.eq(label.text, "", "explicit nil clears nullable text")
			label.tooltip = nil
			label.tooltip = "hint"
			h.eq(label.tooltip, "hint", "tooltip string round-trip")
			h.raises(function() label.enabled = "yes" end, "boolean or 0/1")
			h.raises(function() label.enabled = 2 end, "boolean or 0/1")
			label.enabled = 0
			h.eq(label.enabled, false, "bool 0")
			label.enabled = 1
			h.eq(label.enabled, true, "bool 1")
			label.enabled = nil
			h.eq(label.enabled, false, "bool nil")
			h.raises(function() label.fill = "x" end, "finite number")
			h.raises(function() label.fill = math.huge end, "finite number")
			h.raises(function() label.text_align = true end, "RTextAlign")
			h.raises(function() label.text_align = raw.ffi.new("int[1]") end, "RTextAlign")
			h.raises(function() label.text_align = math.huge end, "finite integer")
			h.raises(function() label.text_align = 1.5 end, "finite integer")
			label.text_align = "center"

			local carousel = app:wrap(raw.Rcarousel_create())
			carousel.loop = false
			h.eq(carousel.loop, false, "Carousel.loop false")
			carousel.loop = true
			h.eq(carousel.loop, true, "Carousel.loop true")
			carousel.loop = 0
			h.eq(carousel.loop, false, "Carousel.loop 0")
			carousel.loop = 1
			h.eq(carousel.loop, true, "Carousel.loop 1")
			carousel.loop = nil
			h.eq(carousel.loop, false, "Carousel.loop nil")
			h.raises(function() carousel.loop = "yes" end, "boolean or 0/1")
			h.raises(function() carousel.loop = {} end, "boolean or 0/1")

			local tile = app:wrap(raw.Rwidget_create(raw.R_WIDGET_TILE_VIEW))
			tile:set_section_folded(1, true)
			h.eq(type(tile:is_section_folded(1)), "boolean", "TileView section_folded bool getter")
			tile:set_section_folded(1, 0)
			tile:set_section_folded(1, 1)
			tile:set_section_folded(1, nil)
			h.raises(function() tile:set_section_folded(1, "yes") end, "boolean or 0/1")
			h.raises(function() tile:set_section_folded(0, true) end, "positive integer")

			local table_widget = app:wrap(raw.Rwidget_create(raw.R_WIDGET_TABLE))
			local column = table_widget:add_column("A", 120)
			h.eq(column, 1, "first column is 1-based")
			table_widget:set_column_sortable(1, true)
			table_widget:set_column_sortable(1, false)
			table_widget:set_column_sortable(1, 0)
			table_widget:set_column_sortable(1, 1)
			table_widget:set_column_sortable(1, nil)
			h.raises(function() table_widget:set_column_sortable(1, "yes") end, "boolean or 0/1")
			h.raises(function() table_widget:set_column_sortable(0, true) end, "positive integer")

			local plot = app:wrap(raw.Rwidget_create(raw.R_WIDGET_PLOT))
			plot:set_axis_auto_fit("x", true)
			h.eq(plot:is_axis_auto_fit("x"), true, "Plot.axis_auto_fit true")
			plot:set_axis_auto_fit("x", false)
			h.eq(plot:is_axis_auto_fit("x"), false, "Plot.axis_auto_fit false")
			plot:set_axis_auto_fit("x", 1)
			h.eq(plot:is_axis_auto_fit("x"), true, "Plot.axis_auto_fit 1")
			plot:set_axis_auto_fit("x", 0)
			h.eq(plot:is_axis_auto_fit("x"), false, "Plot.axis_auto_fit 0")
			h.raises(function() plot:set_axis_auto_fit("x", "yes") end, "boolean or 0/1")

			local win = app:window([[
<Window Title="Special" Width="200" Height="120"><Label Name="l" Text="x"/></Window>]])
			win.topmost = true
			win.topmost = false
			win.topmost = 0
			win.topmost = 1
			win.topmost = nil
			h.raises(function() win.topmost = "yes" end, "boolean or 0/1")
			h.raises(function() win.size = 5 end, "size expects")
			h.raises(function() win.position = 5 end, "position expects")
			h.raises(function() win.size = { width = "x", height = 10 } end, "size width")
			h.raises(function() win.position = { x = "x", y = 10 } end, "position x")
			h.raises(function() win:find() end, "expects 1 argument")
			h.raises(function() win:find(5) end, "expects a string")
			h.raises(function() win:find("x", 2) end, "expects 1 argument")
			h.raises(function() win:is_valid(1) end, "expects 0 arguments")
			h.raises(function() label:set_grid() end, "expects 2 to 4 arguments")
			h.raises(function() label:set_grid(0, 0, 1, 1, 2) end, "expects 2 to 4 arguments")
			h.raises(function() label:set_grid(0, "row") end, "row")
			h.raises(function() label:set_grid(0, 0, 0) end, "positive integer")
			h.raises(function() win.opacity = "x" end, "opacity expects")
			h.raises(function() win.theme = 5 end, "theme expects")

			local combo = app:wrap(raw.Rwidget_create(raw.R_WIDGET_COMBO_BOX))
			local list = app:wrap(raw.Rwidget_create(raw.R_WIDGET_LIST_VIEW))
			h.raises(function() combo._class.properties.items.get(combo, 1) end,
				"getter expects no arguments")
			h.raises(function() list._class.properties.selected.get(list, 1) end,
				"getter expects no arguments")
			h.raises(function() win._class.properties.content.get(win, 1) end,
				"getter expects no arguments")
			h.raises(function() label._class.properties.id.get(label, 1) end,
				"getter expects no arguments")
			h.eq(combo.selected, nil, "empty combo selected is nil")
			h.eq(#list.items, 0, "empty list items")
		end)
	end)

	h.test("index conversion representative classes and raw 0-based behavior", function()
		local raw = require("raven.raw")
		h.with_app({ backend = "null", headless = true }, function(app)
			-- Table
			local table_widget = app:wrap(raw.Rwidget_create(raw.R_WIDGET_TABLE))
			h.eq(table_widget:add_column("A", 100), 1, "Table.add_column 1-based return")
			h.eq(ffi.string(raw.Rtable_get_column_header(table_widget.id, 0)), "A", "raw column 0 is A")
			h.eq(table_widget:get_column_header(1), "A", "Table.get_column_header 1-based")
			h.eq(table_widget:add_column("B", 100), 2, "second column")
			h.eq(table_widget:add_row("a|b"), 1, "Table.add_row 1-based return")
			h.eq(table_widget:add_row("c|d"), 2, "Table.add_row second return")
			h.eq(ffi.string(raw.Rtable_get_cell(table_widget.id, 0, 1)), "b", "raw cell 0,1")
			table_widget:set_cell(1, 2, "B2")
			h.eq(ffi.string(raw.Rtable_get_cell(table_widget.id, 0, 1)), "B2", "Table.set_cell converted row/column")
			h.eq(table_widget:get_cell(1, 2), "B2", "Table.get_cell converted row/column")
			table_widget.selected = 2
			h.eq(raw.Rtable_get_selected(table_widget.id), 1, "raw selected row is 0-based")
			h.eq(table_widget.selected, 2, "Table.selected is 1-based")
			h.eq(table_widget:get_selection(1), 2, "Table.get_selection converts index and row")
			table_widget:clear_selection()
			h.eq(table_widget.selected, nil, "Table.selected none is nil")
			h.eq(table_widget:get_selection(1), nil, "Table.get_selection none is nil")
			h.eq(table_widget.sort_column, nil, "Table.sort_column none is nil")
			h.raises(function() table_widget:set_cell(0, 1, "x") end, "positive integer")
			h.raises(function() table_widget:remove_row(1.5) end, "positive integer")
			table_widget:remove_row(1)
			h.eq(raw.Rtable_get_row_count(table_widget.id), 1, "Table.remove_row removed raw row 0")

			-- TreeView
			local label = app:wrap(raw.Rlabel_create("x"))
			local tree = app:wrap(raw.Rwidget_create(raw.R_WIDGET_TREE_VIEW))
			local item1 = assert(tree:add_item(raw.R_INVALID_ID, "one"))
			local item2 = assert(tree:add_item(raw.R_INVALID_ID, "two"))
			h.eq(tree:get_item(1) == item1, true, "TreeView.get_item(1)")
			h.eq(tree:get_item(2) == item2, true, "TreeView.get_item(2)")
			h.eq(tree:get_item(3), nil, "TreeView.get_item missing nil")
			raw.Rtree_view_set_selected_item(tree.id, item2._id)
			h.eq(tree.selected_item == item2, true, "TreeView.selected_item getter wraps TreeItem")
			h.eq(tree.selected_item._class.name, "TreeItem", "TreeView.selected_item class")
			h.eq(tree:get_selection(1) == item2, true, "TreeView.get_selection(1)")
			h.eq(tree:get_selection(2), nil, "TreeView.get_selection missing nil")
			tree.selected_item = item1
			h.eq(tree.selected_item == item1, true, "TreeView.selected_item setter accepts TreeItem")
			h.eq(tree:get_selection(1) == item1, true, "TreeView.selected_item updates selection")
			tree.selected_item = item2._id
			h.eq(tree.selected_item == item2, true, "TreeView.selected_item setter accepts raw id")
			h.raises(function() tree.selected_item = 0 end, "raw tree item id")
			h.eq(tree.selected_item == item2, true, "rejected zero raw id keeps selection")
			tree.selected_item = nil
			h.eq(tree.selected_item, nil, "TreeView.selected_item nil clears selection")
			h.raises(function() tree.selected_item = label end, "TreeItem")
			h.raises(function() tree.selected_item = 1.5 end, "raw tree item id")
			h.raises(function() tree:get_item(0) end, "positive integer")
			h.raises(function() tree:scroll_to_item(0) end, "raw tree item id")

			-- Chart (pie slices + heatmap cells)
			local chart = app:wrap(raw.Rwidget_create(raw.R_WIDGET_CHART))
			h.eq(chart:add_slice("A", 1), 1, "Chart.add_slice 1-based return")
			h.eq(chart:add_slice("B", 2), 2, "Chart.add_slice second")
			h.eq(ffi.string(raw.Rchart_get_slice_label(chart.id, 0)), "A", "raw slice 0")
			h.eq(chart:get_slice_label(1), "A", "Chart.get_slice_label 1-based")
			chart:set_slice_label(2, "Bee")
			h.eq(ffi.string(raw.Rchart_get_slice_label(chart.id, 1)), "Bee", "Chart.set_slice_label converted")
			chart:set_slice_value(1, 5)
			h.eq(raw.Rchart_get_slice_value(chart.id, 0), 5, "raw slice value 0")
			h.eq(chart:get_slice_value(1), 5, "Chart.get_slice_value 1-based")
			chart.selected = 2
			h.eq(raw.Rchart_get_selected(chart.id), 1, "raw selected slice 0-based")
			h.eq(chart.selected, 2, "Chart.selected 1-based")
			raw.Rchart_set_selected(chart.id, -1)
			h.eq(chart.selected, nil, "Chart.selected -1 sentinel -> nil")
			h.eq(chart.hovered_index, nil, "Chart.hovered_index -1 sentinel -> nil")
			chart:remove_slice(1)
			h.eq(raw.Rchart_get_slice_count(chart.id), 1, "Chart.remove_slice converted")

			local heatmap = app:wrap(raw.Rchart_create(raw.R_CHART_HEATMAP))
			raw.Rchart_set_grid(heatmap.id, 2, 2, nil)
			heatmap:set_cell(2, 1, 7.5)
			h.eq(raw.Rchart_get_cell(heatmap.id, 1, 0), 7.5, "raw heatmap cell row 1 column 0")
			h.eq(heatmap:get_cell(2, 1), 7.5, "Chart.get_cell 1-based row/column")
			h.eq(type(heatmap:get_row_label(1)), "string", "Chart.get_row_label 1-based")
			h.eq(type(heatmap:get_column_label(1)), "string", "Chart.get_column_label 1-based")

			-- Plot series and drag lines
			local plot = app:wrap(raw.Rwidget_create(raw.R_WIDGET_PLOT))
			h.eq(plot:add_series("s"), 1, "Plot.add_series 1-based return")
			plot:add_point(1, 0, 5)
			h.eq(raw.Rplot_get_point_count(plot.id, 0), 1, "raw series 0 point count")
			h.eq(plot:get_point_count(1), 1, "Plot.get_point_count 1-based")
			plot:set_series_name(1, "S")
			h.eq(ffi.string(raw.Rplot_get_series_name(plot.id, 0)), "S", "raw series 0 name")
			h.eq(plot:get_series_name(1), "S", "Plot.get_series_name 1-based")
			h.eq(plot:add_drag_line("x", 1, "line"), 1, "Plot.add_drag_line 1-based return")
			plot:set_drag_line_value(1, 2.5)
			h.eq(raw.Rplot_get_drag_line_value(plot.id, 0), 2.5, "raw drag line 0 value")
			h.eq(plot:get_drag_line_value(1), 2.5, "Plot.get_drag_line_value 1-based")
			plot:remove_drag_line(1)
			h.eq(raw.Rplot_get_drag_line_count(plot.id), 0, "Plot.remove_drag_line converted")
			h.raises(function() plot:remove_series(0) end, "positive integer")

			-- Timeline track/item IDs and dense list indices
			local timeline = app:wrap(raw.Rtimeline_create())
			local track = timeline:add_track("T")
			h.eq(track, 1, "Timeline first track id is 1")
			h.eq(raw.Rtimeline_get_track_count(timeline.id), 1, "raw timeline track count")
			h.eq(raw.Rtimeline_get_track(timeline.id, 0), track, "raw timeline get_track(0)")
			h.eq(timeline:get_track(1), track, "Timeline.get_track 1-based")
			h.eq(timeline:get_track(2), nil, "Timeline.get_track missing nil")
			local clip = timeline:add_clip(track, 0, 1, "clip")
			h.eq(type(clip), "number", "Timeline clip id")
			h.eq(raw.Rtimeline_get_item_count(timeline.id), 1, "raw timeline item count")
			h.eq(timeline:get_item(1), clip, "Timeline.get_item 1-based")
			h.eq(timeline:get_item_track(clip), track, "Timeline item track id round-trip")
			timeline:set_item_label(clip, "Clip")
			h.eq(ffi.string(raw.Rtimeline_get_item_label(timeline.id, clip)), "Clip", "Timeline raw item id label")
			h.eq(timeline:get_item_label(clip), "Clip", "Timeline.get_item_label")
			timeline:select(clip, false)
			h.eq(timeline:is_selected(clip), true, "Timeline.is_selected id")
			h.eq(timeline:get_selected(1), clip, "Timeline.get_selected 1-based list index")
			h.raises(function() timeline:get_track(0) end, "positive integer")
			h.raises(function() timeline:set_item_label(0, "x") end, "positive integer")

			-- TextEditor lines and columns
			local editor = app:wrap(raw.Rtext_editor_create("one\ntwo"))
			h.eq(editor:get_line(1), "one", "TextEditor.get_line line 1")
			h.eq(editor:get_line(2), "two", "TextEditor.get_line line 2")
			editor:set_cursor(2, 2)
			local line_buf, col_buf = ffi.new("int[1]"), ffi.new("int[1]")
			raw.Rtext_editor_get_cursor(editor.id, line_buf, col_buf)
			h.eq(line_buf[0], 1, "raw cursor line 0-based")
			h.eq(col_buf[0], 1, "raw cursor column 0-based")
			local cursor = editor.cursor
			h.eq(cursor.line, 2, "TextEditor.cursor line 1-based")
			h.eq(cursor.column, 2, "TextEditor.cursor column 1-based")
			h.eq(cursor[1], 2, "TextEditor.cursor positional line")
			h.eq(cursor[2], 2, "TextEditor.cursor positional column")
			local empty_selection = editor.selection
			h.eq(empty_selection.selected, false, "TextEditor.selection no selection flag")
			h.eq(empty_selection.from_line, 2, "empty selection from line 1-based")
			h.eq(empty_selection.to_column, 2, "empty selection to column 1-based")
			editor:select(1, 1, 2, 2)
			local selection = editor.selection
			h.eq(selection.selected, true, "TextEditor.selection selected flag")
			h.eq(selection.from_line, 1, "selection from line 1-based")
			h.eq(selection.from_column, 1, "selection from column 1-based")
			h.eq(selection.to_line, 2, "selection to line 1-based")
			h.eq(selection.to_column, 2, "selection to column 1-based")
			local from_l, from_c, to_l, to_c =
				ffi.new("int[1]"), ffi.new("int[1]"), ffi.new("int[1]"), ffi.new("int[1]")
			h.eq(raw.Rtext_editor_get_selection(editor.id, from_l, from_c, to_l, to_c), 1,
				"raw selection flag")
			h.eq(from_l[0], 0, "raw selection from line 0-based")
			h.eq(to_l[0], 1, "raw selection to line 0-based")
			h.eq(editor:get_fold_end(1), nil, "TextEditor.get_fold_end -1 sentinel -> nil")
			editor:add_marker(1, 1, 2, "error", "message")
			h.eq(editor.marker_count, 1, "TextEditor.marker_count")
			h.raises(function() editor:get_line(0) end, "positive integer")

			-- TileView indices
			local tile = app:wrap(raw.Rwidget_create(raw.R_WIDGET_TILE_VIEW))
			h.eq(tile:get_item_at(0, 0), nil, "TileView.get_item_at -1 sentinel -> nil")
			h.eq(tile:get_section_of(1), nil, "TileView.get_section_of -1 sentinel -> nil")
			h.eq(tile:is_selected(1), false, "TileView.is_selected 1-based")
			h.eq(tile:get_selection(1), nil, "TileView.get_selection none -> nil")
			tile.drop_highlight = 1
			h.raises(function() tile:set_selected(0, true) end, "positive integer")

			-- Empty-widget index getters return nil instead of 1
			local image = app:wrap(raw.Rwidget_create(raw.R_WIDGET_IMAGE))
			h.eq(image.frame_count, 0, "fresh image has no frames")
			h.eq(image.frame, nil, "empty image frame is nil")
			local pixels = ffi.new("uint8_t[4]", 255, 0, 0, 255)
			local texture = raw.Rtexture_create_from_pixels(pixels, 1, 1)
			if texture ~= nil and texture ~= raw.R_INVALID_ID and texture ~= 0 then
				image.texture = texture
				h.eq(image.frame_count, 1, "textured image has one frame")
				h.eq(image.frame, 1, "image frame 1-based")
			end
			local tabs = app:wrap(raw.Rwidget_create(raw.R_WIDGET_TAB_VIEW))
			h.eq(tabs.tab_count, 0, "fresh tabs empty")
			h.eq(tabs.active, nil, "empty tabs active is nil")
			local page = app:wrap(raw.Rlabel_create("page"))
			h.eq(tabs:add_tab("A", page), 1, "tabs add_tab")
			h.eq(tabs.active, 1, "nonempty tabs active 1-based")
			local pdf = app:wrap(raw.Rwidget_create(raw.R_WIDGET_PDF_VIEW))
			h.eq(pdf.page_count, 0, "fresh pdf empty")
			h.eq(pdf.page, nil, "empty pdf page is nil")
		end)
	end)

	h.test("documented boolean properties and int validation", function()
		local raw = require("raven.raw")
		h.with_app({ backend = "null", headless = true }, function(app)
			local spin = app:wrap(raw.Rwidget_create(raw.R_WIDGET_SPIN_BOX))
			h.eq(spin.buttons, false, "SpinBox.buttons default false")
			spin.buttons = true
			h.eq(spin.buttons, true, "SpinBox.buttons true")
			spin.buttons = 0
			h.eq(spin.buttons, false, "SpinBox.buttons 0")
			spin.buttons = 1
			h.eq(spin.buttons, true, "SpinBox.buttons 1")
			h.raises(function() spin.buttons = 2 end, "boolean or 0/1")
			h.raises(function() spin.buttons = "yes" end, "boolean or 0/1")

			local tabs = app:wrap(raw.Rwidget_create(raw.R_WIDGET_TAB_VIEW))
			tabs.documents = true
			tabs.documents = 0
			h.raises(function() tabs.documents = "yes" end, "boolean or 0/1")

			local header = app:wrap(raw.Rheader_bar_create("Title"))
			header.title_notch = true
			header.title_notch = 0
			h.raises(function() header.title_notch = 2 end, "boolean or 0/1")

			local island = app:wrap(raw.Risland_create())
			island.attached = true
			island.attached = 0
			h.raises(function() island.attached = "no" end, "boolean or 0/1")

			local plot = app:wrap(raw.Rwidget_create(raw.R_WIDGET_PLOT))
			plot:set_axis_grid("x", true)
			plot:set_axis_grid("y", 0)
			h.raises(function() plot:set_axis_grid("x", 2) end, "boolean or 0/1")
			h.raises(function() plot:set_axis_grid("x", "yes") end, "boolean or 0/1")

			local date = app:wrap(raw.Rwidget_create(raw.R_WIDGET_DATE_PICKER))
			date:set_date(2024, 2, 29)
			local value = date.date
			h.eq(value.year, 2024, "DatePicker.set_date year")
			h.eq(value.month, 2, "DatePicker.set_date month")
			h.eq(value.day, 29, "DatePicker.set_date day")
			date:set_date(2024.0, 2.0, 29.0)
			h.eq(date.date.year, 2024, "integer-valued floats accepted")
			h.raises(function() date:set_date(2024.5, 2, 29) end, "finite integer")
			date.first_day_of_week = 1.0
			h.raises(function() date.first_day_of_week = 1.5 end, "finite integer")
			local uniform = app:wrap(raw.Rwidget_create(raw.R_WIDGET_UNIFORM_GRID))
			uniform.columns = 3.0
			h.raises(function() uniform.columns = 3.5 end, "finite integer")
			h.eq(uniform:is_valid(), true, "int properties stay usable")
		end)
	end)

	h.test("event callbacks convert index/id arguments to the object convention", function()
		local raw = require("raven.raw")
		h.with_app({ backend = "null", headless = true }, function(app)
			local table_widget = app:wrap(raw.Rwidget_create(raw.R_WIDGET_TABLE))
			local edited
			table_widget:on_cell_edited(function(sender, row, column, text)
				edited = { row, column, text }
				return true
			end)
			local cb = callback(app, table_widget, "cell_edited")
			h.eq(cb(table_widget.id, 0, 1, "x", nil), 1, "cell_edited raw (0,1)")
			h.eq(edited[1], 1, "event row 0 -> 1")
			h.eq(edited[2], 2, "event column 1 -> 2")
			local sorted_column, sorted_descending
			table_widget:on_sort(function(sender, column, descending)
				sorted_column, sorted_descending = column, descending
			end)
			cb = callback(app, table_widget, "sort")
			cb(table_widget.id, 0, 1, nil)
			h.eq(sorted_column, 1, "Table.sort event column converted")
			h.eq(sorted_descending, true, "Table.sort descending true boolean")
			cb(table_widget.id, 0, 0, nil)
			h.eq(sorted_descending, false, "Table.sort descending false boolean is false")
			table_widget:on_sort(function(sender, column) sorted_column = column end)
			cb = callback(app, table_widget, "sort")
			cb(table_widget.id, -1, 0, nil)
			h.eq(sorted_column, nil, "Table.sort event -1 -> nil")

			local chart = app:wrap(raw.Rwidget_create(raw.R_WIDGET_CHART))
			local slice_seen, slice_selected
			chart:on_slice_clicked(function(sender, slice, selected)
				slice_seen, slice_selected = slice, selected
			end)
			cb = callback(app, chart, "slice_clicked")
			cb(chart.id, 0, 1, nil)
			h.eq(slice_seen, 1, "Chart slice event 0 -> 1")
			h.eq(slice_selected, true, "Chart slice selected true boolean")
			cb(chart.id, 0, 0, nil)
			h.eq(slice_selected, false, "Chart slice selected false boolean is false")
			local heatmap = app:wrap(raw.Rchart_create(raw.R_CHART_HEATMAP))
			local cell_seen
			heatmap:on_cell_clicked(function(sender, row, column, value)
				cell_seen = { row, column, value }
			end)
			cb = callback(app, heatmap, "cell_clicked")
			cb(heatmap.id, 1, 0, 3.5, nil)
			h.eq(cell_seen[1], 2, "Chart cell row 1 -> 2")
			h.eq(cell_seen[2], 1, "Chart cell column 0 -> 1")
			h.eq(cell_seen[3], 3.5, "Chart cell value")

			local plot = app:wrap(raw.Rwidget_create(raw.R_WIDGET_PLOT))
			local series_seen, line_seen
			plot:on_series_toggled(function(sender, series) series_seen = series end)
			cb = callback(app, plot, "series_toggled")
			cb(plot.id, 0, 1, nil)
			h.eq(series_seen, 1, "Plot series event 0 -> 1")
			plot:on_drag_line(function(sender, line) line_seen = line end)
			cb = callback(app, plot, "drag_line")
			cb(plot.id, 0, 2.5, nil)
			h.eq(line_seen, 1, "Plot drag line event 0 -> 1")

			local timeline = app:wrap(raw.Rtimeline_create())
			local track = timeline:add_track("T")
			local clip = timeline:add_clip(track, 0, 1, "clip")
			local selected_item
			timeline:on_selection(function(sender, item) selected_item = item end)
			cb = callback(app, timeline, "selection")
			cb(timeline.id, clip, nil)
			h.eq(selected_item, clip, "Timeline item id passed unchanged")
			cb(timeline.id, 0, nil)
			h.eq(selected_item, nil, "Timeline item id 0 -> nil")

			local editor = app:wrap(raw.Rtext_editor_create("text"))
			local hover_pos
			editor:on_hover(function(sender, line, column)
				hover_pos = { line, column }
				return nil
			end)
			cb = callback(app, editor, "hover")
			cb(editor.id, 0, 0, nil)
			h.eq(hover_pos[1], 1, "TextEditor hover line 0 -> 1")
			h.eq(hover_pos[2], 1, "TextEditor hover column 0 -> 1")

			local tile = app:wrap(raw.Rwidget_create(raw.R_WIDGET_TILE_VIEW))
			local tile_seen, tile_missing
			tile:on_selection_changed(function(sender, index) tile_seen = index end)
			cb = callback(app, tile, "selection_changed")
			cb(tile.id, 0, nil)
			h.eq(tile_seen, 1, "TileView event 0 -> 1")
			tile:on_selection_changed(function(sender, index) tile_missing = index end)
			cb = callback(app, tile, "selection_changed")
			cb(tile.id, -1, nil)
			h.eq(tile_missing, nil, "TileView event -1 -> nil")

			local tabs = app:wrap(raw.Rwidget_create(raw.R_WIDGET_TAB_VIEW))
			local tab_index
			tabs:on_changed(function(sender, index) tab_index = index end)
			cb = callback(app, tabs, "changed")
			cb(tabs.id, 0, nil)
			h.eq(tab_index, 1, "TabView changed event 0 -> 1")

			local carousel = app:wrap(raw.Rcarousel_create())
			local page_seen
			carousel:on_page_changed(function(sender, page) page_seen = page end)
			cb = callback(app, carousel, "page_changed")
			cb(carousel.id, 0, nil)
			h.eq(page_seen, 1, "Carousel page event 0 -> 1")

			local pagination = app:wrap(raw.Rwidget_create(raw.R_WIDGET_PAGINATION))
			local page_changed
			pagination:on_changed(function(sender, page) page_changed = page end)
			cb = callback(app, pagination, "changed")
			cb(pagination.id, 0, nil)
			h.eq(page_changed, 1, "Pagination page event 0 -> 1")

			local pdf = app:wrap(raw.Rwidget_create(raw.R_WIDGET_PDF_VIEW))
			local pdf_page
			pdf:on_page_changed(function(sender, page) pdf_page = page end)
			cb = callback(app, pdf, "page_changed")
			cb(pdf.id, 0, nil)
			h.eq(pdf_page, 1, "PdfView page event 0 -> 1")

			local breadcrumb = app:wrap(raw.Rwidget_create(raw.R_WIDGET_BREADCRUMB))
			local crumb
			breadcrumb:on_clicked(function(sender, index) crumb = index end)
			cb = callback(app, breadcrumb, "clicked")
			cb(breadcrumb.id, 0, nil)
			h.eq(crumb, 1, "Breadcrumb clicked event 0 -> 1")

			local diff = app:wrap(raw.Rdiff_view_create())
			local diff_side, diff_line, diff_gutter
			diff:on_line_clicked(function(sender, side, line, in_gutter)
				diff_side, diff_line, diff_gutter = side, line, in_gutter
			end)
			cb = callback(app, diff, "line_clicked")
			cb(diff.id, raw.R_DIFF_RIGHT, 3, 1, nil)
			h.eq(diff_side, "right", "DiffView side event")
			h.eq(diff_line, 3, "DiffView line is already 1-based in C and is not converted twice")
			h.eq(diff_gutter, true, "DiffView in_gutter true boolean")
			cb(diff.id, raw.R_DIFF_RIGHT, 3, 0, nil)
			h.eq(diff_gutter, false, "DiffView in_gutter false boolean is false")
		end)
	end)

	h.test("event conversion errors stay inside callback error handling", function()
		local raw = require("raven.raw")
		local runtime = require("raven.runtime")
		h.with_app({ backend = "null", headless = true }, function(app)
			local reported = {}
			app:on_error(function(info) reported[#reported + 1] = info end)
			local checkbox = app:wrap(raw.Rwidget_create(raw.R_WIDGET_CHECKBOX))
			local ran = false
			checkbox:on_change(function() ran = true end)
			local cb = callback(app, checkbox, "change")
			local ok, err = pcall(function()
				local result = cb(checkbox.id, 2, nil)
				h.eq(result, nil, "void callback returns nil after bool conversion error")
			end)
			if not ok then error(err, 0) end
			h.eq(ran, false, "handler did not run after conversion error")
			h.eq(#reported, 1, "bool conversion error reported once")
			h.eq(reported[1].code, "LUA", "bool conversion error code")
			assert(tostring(reported[1].detail):find("boolean", 1, true))
			h.eq(runtime.in_callback(), false, "callback depth balanced after bool error")
		end)
	end)

	h.test("underscore assignment is rejected, internals remain, unknown lookups raise", function()
		local raw = require("raven.raw")
		h.with_app({ backend = "null", headless = true }, function(app)
			local label = app:wrap(raw.Rlabel_create("x"))
			local id, class, epoch = label._id, label._class, label._epoch
			for _, key in ipairs({ "_id", "_app", "_class", "_epoch", "_disposed", "_foo" }) do
				h.raises(function() label[key] = 123 end, "internal")
			end
			h.eq(label._id, id, "_id unchanged")
			h.eq(label._class, class, "_class unchanged")
			h.eq(label._epoch, epoch, "_epoch unchanged")
			h.eq(rawget(label, "_foo"), nil, "underscore field not created")
			h.eq(label:is_valid(), true, "object remains valid")
			label.text = "still works"
			h.eq(label.text, "still works", "property assignment still works")
			h.raises(function() return label.unknown end, "no property or method")
			h.raises(function() label.unknown = 1 end, "no property")
			h.raises(function() return label["unknown-name"] end, "no property or method")
			h.raises(function() label["unknown-name"] = 1 end, "no property")
			h.eq(type(app._callbacks), "table", "app internals readable with normal access")
		end)
	end)

	h.test("strict native conversion validation for getters and setters", function()
		local raw = require("raven.raw")
		local runtime = require("raven.runtime")
		local ret, out_ret, set_value
		local fake_raw = {
			Rwidget_is_valid = function() return 1 end,
			R_INVALID_ID = 0xFFFFFFFF,
			enums = {
				RDemo = {
					names = { [1] = "one" },
					aliases = { one = 1 },
					values = {},
				},
			},
			Rfake_num = function() return ret end,
			Rfake_int = function() return ret end,
			Rfake_idx = function() return ret end,
			Rfake_id = function() return ret end,
			Rfake_enum = function() return ret end,
			Rfake_set_enum = function(id, value) set_value = value end,
			Rfake_out = function(id, value) value[0] = out_ret end,
		}
		local classes = runtime.build({
			Test = {
				properties = {
					num = { get = { fn = "Rfake_num" }, kind = "number" },
					intp = { get = { fn = "Rfake_int" }, kind = "int" },
					idx = { get = { fn = "Rfake_idx" }, kind = "index" },
					idp = { get = { fn = "Rfake_id" }, kind = "index", id = true },
					en = {
						get = { fn = "Rfake_enum" },
						set = { fn = "Rfake_set_enum" },
						kind = "enum:RDemo",
					},
					outv = {
						get = {
							fn = "Rfake_out",
							out = { "float" },
							names = { "value" },
							out_kinds = { "index" },
						},
						kind = "table",
					},
				},
			},
		}, fake_raw)
		local object = runtime.new_object(nil, 1, classes.Test)

		ret = math.huge
		h.raises(function() return object.num end, "finite number")
		ret = -math.huge
		h.raises(function() return object.num end, "finite number")
		ret = 0 / 0
		h.raises(function() return object.num end, "finite number")
		ret = 1.5
		h.eq(object.num, 1.5, "number kind accepts finite fractional values")

		for _, bad in ipairs({ math.huge, 0 / 0, 1.5 }) do
			ret = bad
			h.raises(function() return object.intp end, "finite integer")
		end
		ret = 2
		h.eq(object.intp, 2, "int kind accepts finite integer")

		ret = 1.5
		h.raises(function() return object.idx end, "finite integer")
		ret = math.huge
		h.raises(function() return object.idx end, "finite integer")
		ret = -1
		h.eq(object.idx, nil, "index -1 sentinel is nil")
		ret = 0
		h.eq(object.idx, 1, "index 0 becomes 1")

		ret = 1.5
		h.raises(function() return object.idp end, "finite integer")
		ret = 0
		h.eq(object.idp, nil, "id 0 is nil")
		ret = 2
		h.eq(object.idp, 2, "id passes through")

		ret = ffi.new("uint64_t", 7)
		h.eq(object.num, 7, "numeric uint64 cdata number accepted")
		ret = ffi.new("size_t", 3)
		h.eq(object.intp, 3, "numeric size_t cdata int accepted")
		ret = ffi.new("uint64_t", 0)
		h.eq(object.idx, 1, "numeric cdata index 0 -> 1")
		ret = ffi.new("uint64_t", 2)
		h.eq(object.idp, 2, "numeric cdata id accepted")
		ret = ffi.new("double", 1.5)
		h.raises(function() return object.intp end, "finite integer")
		ret = ffi.new("double", math.huge)
		h.raises(function() return object.num end, "finite number")
		ret = ffi.new("double", 0 / 0)
		h.raises(function() return object.idx end, "finite integer")
		ret = ffi.new("int[1]")
		h.raises(function() return object.num end, "finite number")
		h.raises(function() return object.intp end, "finite integer")
		h.raises(function() return object.idx end, "finite integer")
		h.raises(function() return object.idp end, "finite integer")

		for _, bad in ipairs({ math.huge, 0 / 0, 1.5, 2 }) do
			ret = bad
			h.raises(function() return object.en end, "RDemo")
		end
		ret = 1
		h.eq(object.en, "one", "enum conversion returns name")
		ret = ffi.new("uint64_t", 1)
		h.eq(object.en, "one", "numeric cdata enum conversion")
		ret = ffi.new("int[1]")
		h.raises(function() return object.en end, "RDemo")
		object.en = "one"
		h.eq(set_value, 1, "enum setter accepts name")
		object.en = 1
		h.eq(set_value, 1, "enum setter accepts number")
		h.raises(function() object.en = raw.ffi.new("int[1]") end, "RDemo")
		h.raises(function() object.en = math.huge end, "finite integer")
		h.raises(function() object.en = 1.5 end, "finite integer")
		h.raises(function() object.en = {} end, "RDemo")
		h.raises(function() object.en = true end, "RDemo")

		out_ret = 0
		h.eq(object.outv.value, 1, "out index converts 0-based to 1-based")
		out_ret = ffi.new("uint64_t", 0)
		h.eq(object.outv.value, 1, "numeric cdata out index converts")
		out_ret = ffi.new("uint64_t", 2)
		h.eq(object.outv.value, 3, "numeric cdata out index 2 -> 3")
		out_ret = ffi.new("double", math.huge)
		h.raises(function() return object.outv end, "finite integer")
		out_ret = 1.5
		h.raises(function() return object.outv end, "finite integer")
	end)

	h.test("strict event conversion validation reports errors and returns fallback", function()
		require("raven.raw") -- define callback typedefs
		local runtime = require("raven.runtime")
		local reported = {}
		local function probe(kinds, line, value)
			local captured
			local fake_raw = {
				R_INVALID_ID = 0xFFFFFFFF,
				Rwidget_is_valid = function() return 1 end,
				Ris_initialized = function() return 1 end,
				Ris_ui_thread = function() return 1 end,
				enums = {
					RDemo = {
						names = { [1] = "one" },
						aliases = { one = 1 },
						values = {},
					},
				},
				Rfake_event = function(id, cb) captured = cb end,
			}
			local classes = runtime.build({
				Test = {
					events = {
						ev = {
							fn = "Rfake_event",
							ctype = "RPlotDragLineCallback",
							args = kinds,
							method = "on_ev",
						},
					},
				},
			}, fake_raw)
			local app = {
				_raw = fake_raw,
				_callbacks = {},
				_wrappers = {},
				_closed = false,
				_epoch = 1,
				_to_free = {},
			}
			app._report_lua_error = function(self, detail)
				reported[#reported + 1] = detail
			end
			app.wrap = function(self, id) return id end
			local object = runtime.new_object(app, 1, classes.Test)
			local seen = {}
			local ran = false
			object:on_ev(function(sender, a, b)
				ran = true
				seen = { a, b }
			end)
			captured(1, line, value, nil)
			h.eq(runtime.in_callback(), false, "callback depth balanced after conversion error")
			return ran, seen, #reported
		end

		local before = #reported
		local ran, _, count = probe({ "number", "number" }, 0, math.huge)
		h.eq(ran, false, "non-finite number event arg rejected")
		h.eq(count, before + 1, "non-finite number error reported")
		before = count
		ran, _, count = probe({ "number", "number" }, 0, 0 / 0)
		h.eq(ran, false, "NaN number event arg rejected")
		h.eq(count, before + 1, "NaN number error reported")
		before = count
		ran, _, count = probe({ "number", "int" }, 0, 1.5)
		h.eq(ran, false, "fractional int event arg rejected")
		h.eq(count, before + 1, "fractional int error reported")
		before = count
		ran, _, count = probe({ "number", "index" }, 0, 1.5)
		h.eq(ran, false, "fractional index event arg rejected")
		h.eq(count, before + 1, "fractional index error reported")
		before = count
		ran, _, count = probe({ "number", "id" }, 0, 0 / 0)
		h.eq(ran, false, "NaN id event arg rejected")
		h.eq(count, before + 1, "NaN id error reported")
		before = count
		ran, _, count = probe({ "number", "enum:RDemo" }, 0, 1.5)
		h.eq(ran, false, "fractional enum event arg rejected")
		h.eq(count, before + 1, "fractional enum error reported")
		before = count
		ran, _, count = probe({ "number", "enum:RDemo" }, 0, 2)
		h.eq(ran, false, "unknown enum event arg rejected")
		h.eq(count, before + 1, "unknown enum error reported")
		before = count
		ran, _, count = probe({ "bool", "number" }, 2, 0)
		h.eq(ran, false, "non-boolean event arg rejected")
		h.eq(count, before + 1, "non-boolean error reported")

		ran, seen = probe({ "number", "index" }, 0, -1)
		h.eq(ran, true, "negative index event arg still reaches handler")
		h.eq(seen[2], nil, "negative index event arg becomes nil")
		ran, seen = probe({ "number", "index" }, 0, 0)
		h.eq(seen[1], 0, "raw line passes through for number kind")
		h.eq(seen[2], 1, "event index 0 -> 1")
		ran, seen = probe({ "number", "id" }, 0, 0)
		h.eq(seen[2], nil, "event id 0 -> nil")
		ran, seen = probe({ "number", "id" }, 0, 2)
		h.eq(seen[2], 2, "event id passes through")
		ran, seen = probe({ "number", "enum:RDemo" }, 0, 1)
		h.eq(seen[2], "one", "event enum becomes name")
		ran, seen = probe({ "bool", "number" }, 0, 0)
		h.eq(seen[1], false, "event bool 0 is false")
		ran, seen = probe({ "bool", "number" }, 1, 0)
		h.eq(seen[1], true, "event bool 1 is true")
	end)

	h.test("MapView cache_usage accepts size_t cdata on a fresh map", function()
		local raw = require("raven.raw")
		h.with_app({ backend = "null", headless = true }, function(app)
			local map = app:wrap(raw.Rwidget_create(raw.R_WIDGET_MAP_VIEW))
			h.eq(type(raw.Rmap_view_get_cache_usage(map.id)), "cdata",
				"raw cache_usage is size_t cdata")
			h.eq(map.cache_usage, 0, "fresh MapView.cache_usage is a Lua number")
			map.cache_size = 4096
			h.eq(type(map.cache_usage), "number", "MapView.cache_usage stays numeric")
		end)
	end)

	h.test("numeric cdata event arguments convert and pointer cdata is rejected", function()
		require("raven.raw")
		local ffi = require("ffi")
		local runtime = require("raven.runtime")
		ffi.cdef[[
			typedef void (*RLuaTest64Callback)(Rid id, uint64_t value, void *user_data);
			typedef void (*RLuaTestPtrCallback)(Rid id, void *value, void *user_data);
		]]
		local reported = {}
		local function probe(ctype, kind, value)
			local captured
			local fake_raw = {
				R_INVALID_ID = 0xFFFFFFFF,
				Rwidget_is_valid = function() return 1 end,
				Ris_initialized = function() return 1 end,
				Ris_ui_thread = function() return 1 end,
				enums = {
					RDemo = {
						names = { [1] = "one" },
						aliases = { one = 1 },
						values = {},
					},
				},
				Rfake_event = function(id, cb) captured = cb end,
			}
			local classes = runtime.build({
				Test = {
					events = {
						ev = {
							fn = "Rfake_event",
							ctype = ctype,
							args = { kind },
							method = "on_ev",
						},
					},
				},
			}, fake_raw)
			local app = {
				_raw = fake_raw,
				_callbacks = {},
				_wrappers = {},
				_closed = false,
				_epoch = 1,
				_to_free = {},
			}
			app._report_lua_error = function(self, detail)
				reported[#reported + 1] = detail
			end
			app.wrap = function(self, id) return id end
			local object = runtime.new_object(app, 1, classes.Test)
			local seen
			local ran = false
			object:on_ev(function(sender, a)
				ran = true
				seen = a
			end)
			captured(1, value, nil)
			h.eq(runtime.in_callback(), false, "callback depth balanced")
			return ran, seen, #reported
		end
		local function u64(value) return ffi.new("uint64_t", value) end
		local ran, seen = probe("RLuaTest64Callback", "number", u64(5))
		h.eq(ran, true, "cdata event number reaches handler")
		h.eq(seen, 5, "cdata event number converts")
		ran, seen = probe("RLuaTest64Callback", "int", u64(6))
		h.eq(seen, 6, "cdata event int converts")
		ran, seen = probe("RLuaTest64Callback", "index", u64(0))
		h.eq(seen, 1, "cdata event index 0 -> 1")
		ran, seen = probe("RLuaTest64Callback", "id", u64(7))
		h.eq(seen, 7, "cdata event id converts")
		ran, seen = probe("RLuaTest64Callback", "enum:RDemo", u64(1))
		h.eq(seen, "one", "cdata event enum converts")
		local before = #reported
		ran, _, count = probe("RLuaTestPtrCallback", "number", ffi.new("int[1]"))
		h.eq(ran, false, "pointer cdata event number rejected")
		h.eq(count, before + 1, "pointer cdata event error reported")
	end)

	h.test("widget, TreeItem and Window handle arguments are validated", function()
		local raw = require("raven.raw")
		local runtime = require("raven.runtime")
		h.with_app({ backend = "null", headless = true }, function(app)
			local win = app:window([[
<Window Title="Handles" Width="200" Height="120"><Label Name="base" Text="x"/></Window>]])
			local label = app:wrap(raw.Rlabel_create("valid"))
			local tree = app:wrap(raw.Rwidget_create(raw.R_WIDGET_TREE_VIEW))
			local item = assert(tree:add_item(raw.R_INVALID_ID, "one"))
			local tabs = app:wrap(raw.Rwidget_create(raw.R_WIDGET_TAB_VIEW))

			h.raises(function() tabs:set_tab_title(win, "x") end,
				"expects a widget, got a Window")
			h.raises(function() tabs:set_tab_title(item, "x") end,
				"expects a widget, got a TreeItem")
			h.eq(tabs:add_tab("A", label), 1, "widget argument accepts Label")
			h.eq(tabs:find_tab(label), 1, "widget argument accepts the same tab widget")

			local child = assert(tree:add_item(item, "child"))
			h.eq(child._class.name, "TreeItem", "TreeItem parent argument accepted")
			tree:scroll_to_item(item)
			tree:set_drop_highlight(item, true)
			h.raises(function() tree:scroll_to_item(label) end,
				"expects a TreeItem, got Label")
			h.raises(function() tree:scroll_to_item(win) end,
				"expects a TreeItem, got Window")
			h.raises(function() tree:add_item(label, "bad") end,
				"expects a TreeItem, got Label")

			local menu = app:wrap(raw.Rwidget_create(raw.R_WIDGET_MENU))
			h.raises(function() menu:open(label, 0, 0) end,
				"expects a Window, got Label")
			h.raises(function() menu:open(item, 0, 0) end,
				"expects a Window, got TreeItem")
			menu:open(win, 0, 0)

			local old_content = win.content
			h.raises(function() win.content = item end, "not a TreeItem")
			h.eq(win.content == old_content, true, "TreeItem rejected without changing content")
			local dead = app:wrap(raw.Rlabel_create("dead"))
			dead:destroy()
			h.raises(function() tabs:add_tab("D", dead) end, "live widget")
			local epoch = app._epoch
			app._epoch = epoch - 1
			local stale = runtime.new_object(app, label._id, label._class)
			app._epoch = epoch
			h.raises(function() tabs:add_tab("S", stale) end, "current App session")
			h.eq(tabs:add_tab("OK", app:wrap(raw.Rlabel_create("ok"))), 2,
				"valid widget still accepted after rejections")
		end)
	end)

	h.test("property tree_item_or_zero kind converts setters and wraps getters", function()
		local raw = require("raven.raw")
		local runtime = require("raven.runtime")
		h.with_app({ backend = "null", headless = true }, function(app)
			local tree = app:wrap(raw.Rwidget_create(raw.R_WIDGET_TREE_VIEW))
			local item = assert(tree:add_item(raw.R_INVALID_ID, "one"))
			local current, last_set = item._id, "unset"
			local fake_raw = setmetatable({
				Rfake_item_get = function() return current end,
				Rfake_item_set = function(_, value) last_set = value end,
			}, { __index = raw })
			local classes = runtime.build({
				Test = {
					properties = {
						item = {
							get = { fn = "Rfake_item_get" },
							set = { fn = "Rfake_item_set" },
							kind = "tree_item_or_zero",
						},
					},
				},
			}, fake_raw)
			local object = runtime.new_object(app, tree._id, classes.Test)
			h.eq(object.item, item, "getter wraps a TreeItem for tree_item_or_zero")
			object.item = item
			h.eq(last_set, item._id, "setter accepts a TreeItem wrapper")
			object.item = 0
			h.eq(last_set, 0, "setter accepts the documented 0 sentinel")
			object.item = nil
			h.eq(last_set, raw.R_INVALID_ID, "nil setter clears to R_INVALID_ID")
			object.item = item._id
			h.eq(last_set, item._id, "setter accepts a raw tree item id")
			h.raises(function() object.item = false end, "raw tree item id")
			current = 0
			h.eq(object.item, nil, "zero getter result becomes nil")
			current = raw.R_INVALID_ID
			h.eq(object.item, nil, "R_INVALID_ID getter result becomes nil")
		end)
	end)

	h.test("runtime build validates event descriptors and color outputs before native", function()
		local runtime = require("raven.runtime")
		local fake_raw = { Rfake_event = function() end }
		local function build(spec)
			return runtime.build({
				Test = { events = { ev = spec } },
			}, fake_raw)
		end
		local base = {
			fn = "Rfake_event",
			ctype = "RPlotDragLineCallback",
			method = "on_ev",
		}
		local function with(extra)
			local spec = {}
			for k, v in pairs(base) do spec[k] = v end
			for k, v in pairs(extra) do spec[k] = v end
			return spec
		end
		h.raises(function() build(with({ returns = "allow_close" })) end,
			"allow_close")
		h.raises(function() build(with({ returns = "bogus" })) end,
			"unknown return descriptor")
		h.raises(function() build(with({ args = { "bogus" } })) end,
			"unknown kind")
		h.raises(function() build(with({ returns = "color", color_outputs = "r" })) end,
			"color_outputs must be a list")
		h.raises(function() build(with({ returns = "color", color_outputs = {} })) end,
			"at least one output")
		h.raises(function() build(with({
			returns = "color", color_outputs = { "r", 1 },
		})) end, "non-empty string")
		h.raises(function() build(with({
			returns = "color", color_outputs = { "r", "r" },
		})) end, "repeats")
		h.raises(function() build(with({
			returns = "color", color_outputs = { "r", extra = "x" },
		})) end, "list of field names")
		h.raises(function() build(with({
			returns = "close", color_outputs = { "r" },
		})) end, "without the color")
		build(with({ returns = "color" }))
		build(with({ returns = "color", color_outputs = { "r", "g" } }))
		build(with({ returns = "close" }))
		build(with({ returns = "accept" }))
		build(with({ returns = "string" }))
		build(with({ returns = "widget" }))
	end)

	h.test("nonempty PdfView page getter converts through audited empty guard", function()
		local runtime = require("raven.runtime")
		local fake_raw = {
			R_INVALID_ID = 0xFFFFFFFF,
			Rpdf_view_get_page = function() return 0 end,
			Rpdf_view_get_page_count = function() return 2 end,
			Rpdf_view_get_page_empty = function() return 0 end,
			Rpdf_view_get_page_empty_count = function() return 0 end,
		}
		local classes = runtime.build({
			PdfView = {
				properties = {
					page = {
						get = {
							fn = "Rpdf_view_get_page",
							empty_count_fn = "Rpdf_view_get_page_count",
						},
						kind = "index",
					},
					empty_page = {
						get = {
							fn = "Rpdf_view_get_page_empty",
							empty_count_fn = "Rpdf_view_get_page_empty_count",
						},
						kind = "index",
					},
				},
			},
		}, fake_raw)
		local object = runtime.new_object(nil, 1, classes.PdfView)
		h.eq(object.page, 1, "nonempty pdf page 0 -> 1")
		h.eq(object.empty_page, nil, "empty pdf page guard returns nil")
	end)

	h.test("per-access checks use local epoch and cached class closures", function()
		local runtime = require("raven.runtime")
		local validityCalls = 0
		local lastSet
		local fake_raw = {
			R_INVALID_ID = 0xFFFFFFFF,
			Rfake_get = function() return "ok" end,
			Rfake_set = function(_, value) lastSet = value end,
			Rfake_ping = function(id) return id + 10 end,
			Rwidget_is_valid = function()
				validityCalls = validityCalls + 1
				return 1
			end,
		}
		local classes = runtime.build({
			Test = {
				properties = {
					label = {
						get = { fn = "Rfake_get" },
						set = { fn = "Rfake_set" },
						kind = "string",
					},
					text_size = {
						get = { fn = "Rfake_get" },
						set = { fn = "Rfake_set" },
						kind = "string",
					},
					only_set = {
						set = { fn = "Rfake_set" },
						kind = "string",
					},
				},
				methods = {
					ping = { fn = "Rfake_ping" },
				},
			},
		}, fake_raw)
		local app = { _raw = fake_raw, _closed = false, _epoch = 1 }
		local object = runtime.new_object(app, 7, classes.Test)
		h.eq(object.label, "ok", "property getter runs compiled closure")
		h.eq(object["text-size"], "ok", "hyphenated property alias resolves")
		object["text-size"] = "changed"
		h.eq(lastSet, "changed", "hyphenated property setter resolves")
		object["only-set"] = "write-only"
		h.eq(lastSet, "write-only", "hyphenated write-only property setter resolves")
		h.eq(object:ping(), 17, "method uses compiled closure")
		h.eq(classes.Test.getters.label ~= nil and classes.Test.setters.label ~= nil,
			true, "class index caches getters and setters")
		h.eq(validityCalls, 0, "property and method access make no native validity call")
		h.raises(function() return object["unknown-name"] end, "no property or method")
	end)
end
