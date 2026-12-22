local ffi = require("ffi")

local function callback(app, widget, event)
	local registry = app._callbacks[widget.id]
	assert(registry, "no callback registry for " .. tostring(widget.id))
	local bound = assert(registry[event], "no bound event " .. tostring(event))
	return bound.callback, bound
end

return function(h)
	h.test("App accepts documented backend names and rejects unknown ones", function()
		local raven = require("raven")
		local raw = require("raven.raw")
		local original = raw.Rinit_ex
		local cases = {
			{ "default", raw.R_BACKEND_DEFAULT },
			{ "webgl", raw.R_BACKEND_WEBGL },
			{ "metal", raw.R_BACKEND_METAL },
			{ "vulkan", raw.R_BACKEND_VULKAN },
			{ "null", raw.R_BACKEND_NULL },
			{ "custom", raw.R_BACKEND_CUSTOM },
			{ 7, 7 },
		}
		local ok, err = pcall(function()
			for _, case in ipairs(cases) do
				local captured
				raw.Rinit_ex = function(desc)
					captured = desc.backend
					return 0
				end
				local init_ok = pcall(function()
					raven.init({ backend = case[1], headless = true })
				end)
				h.eq(init_ok, false, tostring(case[1]) .. " init stub fails cleanly")
				h.eq(captured, case[2], tostring(case[1]) .. " maps to expected constant")
			end
		end)
		raw.Rinit_ex = original
		if not ok then error(err, 0) end
		h.raises(function()
			raven.init({ backend = "bogus", headless = true })
		end, "unknown backend")
	end)

	h.test("class merge does not mutate the cached handwritten specs table", function()
		local classes = require("raven.classes")
		local generated = require("raven.generated_classes")
		local raw = require("raven.raw")
		local before = {}
		for name in pairs(classes) do before[name] = true end
		h.with_app({ backend = "null", headless = true }, function(app)
			for name in pairs(generated) do
				h.eq(classes[name], nil, "generated class not written into raven.classes: " .. name)
			end
			for name in pairs(before) do
				h.eq(classes[name] ~= nil, true, "handwritten class preserved: " .. name)
			end
			h.eq(app._classes._specs.BackgroundBlur ~= nil, true, "merged class table has generated specs")
			h.eq(app:wrap(raw.Rwidget_create(raw.R_WIDGET_BACKGROUND_BLUR))._class.name,
				"BackgroundBlur", "merged spec builds on use")
		end)
	end)

	h.test("class merge rejects duplicates and does not hide generated load errors", function()
		local raven = require("raven")
		local saved = package.loaded["raven.generated_classes"]
		package.loaded["raven.generated_classes"] = { Widget = {} }
		local ok, err = pcall(function()
			raven.init({ backend = "null", headless = true })
		end)
		package.loaded["raven.generated_classes"] = saved
		assert(not ok and tostring(err):find("defined in both", 1, true), tostring(err))

		package.loaded["raven.generated_classes"] = nil
		local old_preload = package.preload["raven.generated_classes"]
		package.preload["raven.generated_classes"] = function()
			error("generated load boom")
		end
		ok, err = pcall(function()
			raven.init({ backend = "null", headless = true })
		end)
		package.preload["raven.generated_classes"] = old_preload
		package.loaded["raven.generated_classes"] = saved
		assert(not ok and tostring(err):find("generated load boom", 1, true), tostring(err))
	end)

	h.test("App guards quit and keeps runtime class table without dead map", function()
		local raven = require("raven")
		local raw = require("raven.raw")
		local runtime = require("raven.runtime")
		local app = raven.init({ backend = "null", headless = true })
		raw.Ris_ui_thread = function() return 0 end
		local ok, err = pcall(function() app:quit(0) end)
		raw.Ris_ui_thread = function() return 1 end
		assert(not ok and tostring(err):find("UI thread", 1, true), tostring(err))
		app:shutdown()
		h.raises(function() app:quit(0) end, "not initialized")
		local classes = runtime.build({
			Widget = { properties = { id = { get = { special = "id" } } } },
		}, raw)
		h.eq(classes.by_widget_type, nil, "by_widget_type dead map removed")
	end)

	h.test("custom paint and measure events are clear raw-only rejections", function()
		local raw = require("raven.raw")
		h.with_app({ backend = "null", headless = true }, function(app)
			local custom = app:wrap(raw.Rwidget_create(raw.R_WIDGET_CUSTOM))
			h.eq(custom._class.name, "Custom", "Custom class still exists")
			h.eq(custom._class.events.paint, nil, "paint is not an App event")
			h.eq(custom._class.events.measure, nil, "measure is not an App event")
			h.raises(function() custom:on_paint(function() end) end, "raw-only")
			h.raises(function() custom:on_measure(function() end) end, "raw-only")
		end)
	end)

	h.test("TreeView and related Rid-returning methods wrap widgets", function()
		local raw = require("raven.raw")
		h.with_app({ backend = "null", headless = true }, function(app)
			local tree = app:wrap(raw.Rwidget_create(raw.R_WIDGET_TREE_VIEW))
			h.eq(tree._class.name, "TreeView", "tree view class")
			local item = assert(tree:add_item(raw.R_INVALID_ID, "one"))
			h.eq(item._class.name, "TreeItem", "tree item wrapper class")
			h.eq(item._id ~= nil, true, "tree item _id")
			h.eq(item:is_valid(), true, "tree item is_valid")
			h.eq(item.text, "one", "tree item text")
			local same = tree:get_item(1)
			h.eq(same == item, true, "get_item returns cached wrapper")
			h.eq(tree:get_item(99), nil, "invalid tree item id returns nil")
			raw.Rtree_view_set_selected_item(tree.id, item._id)
			local selected = assert(tree:get_selection(1))
			h.eq(selected == item, true, "get_selection wraps tree item")
			h.eq(tree:get_selection(99), nil, "missing selection returns nil")

			local win = app:window([[
<Window Title="TreeHit" Width="300" Height="200">
    <VBox><TreeView Name="tree" Height="150"/></VBox>
</Window>]])
			local tree2 = assert(win:find("tree"))
			local hit_item = assert(tree2:add_item(raw.R_INVALID_ID, "hit"))
			raw.Rdraw_frame()
			local hit = assert(tree2:get_item_at(10, 10))
			h.eq(hit == hit_item, true, "get_item_at wraps the item under the point")

			local menu = app:wrap(raw.Rwidget_create(raw.R_WIDGET_MENU))
			local submenu = assert(menu:add_menu("File"))
			local menu_item = assert(menu:add_item("Open"))
			local sep = assert(menu:add_separator())
			local header = assert(menu:add_header("Header"))
			h.eq(submenu._class.name, "Menu", "add_menu returns Menu")
			h.eq(menu_item._class.name, "MenuItem", "add_item returns MenuItem")
			h.eq(sep._class.name, "MenuItem", "add_separator returns MenuItem")
			h.eq(header._class.name, "MenuItem", "add_header returns MenuItem")
			for _, object in ipairs({ submenu, menu_item, sep, header }) do
				h.eq(object:is_valid(), true, "menu object valid")
			end
			h.eq(menu:add_item("") ~= nil, true, "another menu item")

			local bar = app:wrap(raw.Rwidget_create(raw.R_WIDGET_MENU_BAR))
			local divider = assert(bar:add_divider())
			h.eq(divider._class.name, "MenuItem", "add_divider returns MenuItem")
			h.eq(divider:is_valid(), true, "divider valid")

			local dock = app:wrap(raw.Rdock_area_create())
			local panel = app:wrap(raw.Rwidget_create(raw.R_WIDGET_LABEL))
			dock:add_panel(panel.id, "Panel", "left", raw.R_INVALID_ID, 100)
			local float_window = assert(dock:float_panel(panel.id, 10, 10))
			h.eq(float_window._class.name, "Window", "float_panel returns Window")
			h.eq(float_window:is_valid(), true, "float window valid")
			local panel_window = assert(dock:get_panel_window(panel.id))
			h.eq(panel_window._class.name, "Window", "get_panel_window returns Window")
			h.eq(dock:get_panel_window(raw.R_INVALID_ID), nil, "invalid panel window nil")
			h.eq(type(dock:save_layout()), "string", "save_layout converts string")
			h.eq(dock:get_panel_window(0x12345), nil, "invalid panel id -> nil")

			local tabs = app:wrap(raw.Rwidget_create(raw.R_WIDGET_TAB_VIEW))
			local content = app:wrap(raw.Rwidget_create(raw.R_WIDGET_LABEL))
			raw.Rtab_view_add_tab(tabs.id, "A", content.id)
			local tab = assert(tabs:get_tab(1))
			h.eq(tab == content, true, "get_tab wraps window/widget child")
			h.eq(tabs:get_tab(99), nil, "missing tab returns nil")

			local ng = app:wrap(raw.Rnode_graph_create())
			local node = ng:add_node("Node", 10, 10)
			h.eq(ng:get_node_content(node), nil, "no content -> nil")
			local label = app:wrap(raw.Rwidget_create(raw.R_WIDGET_LABEL))
			ng:set_node_content(node, label.id)
			local node_content = assert(ng:get_node_content(node))
			h.eq(node_content == label, true, "get_node_content wraps widget")
		end)
	end)

	h.test("event return descriptors: close, accept and color", function()
		local raw = require("raven.raw")
		local runtime = require("raven.runtime")
		h.with_app({ backend = "null", headless = true }, function(app)
			local reported = {}
			app:on_error(function(info) reported[#reported + 1] = info end)

			local tabs = app:wrap(raw.Rwidget_create(raw.R_WIDGET_TAB_VIEW))
			local content = app:wrap(raw.Rwidget_create(raw.R_WIDGET_LABEL))
			raw.Rtab_view_add_tab(tabs.id, "A", content.id)
			local seen_index, seen_widget
			tabs:on_close(function(sender, index, widget)
				seen_index, seen_widget = index, widget
				return true
			end)
			local cb = callback(app, tabs, "close")
			h.eq(cb(tabs.id, 0, content.id, nil), 1, "tab close true allows")
			h.eq(seen_index, 1, "tab close index argument")
			h.eq(seen_widget == content, true, "tab close child wrapped as widget")
			tabs:on_close(function() return false end)
			cb = callback(app, tabs, "close")
			h.eq(cb(tabs.id, 0, content.id, nil), 0, "tab close false cancels")
			tabs:on_close(function() return nil end)
			cb = callback(app, tabs, "close")
			h.eq(cb(tabs.id, 0, content.id, nil), 0, "tab close nil cancels")
			tabs:on_close(function() error("tab close boom") end)
			cb = callback(app, tabs, "close")
			h.eq(cb(tabs.id, 0, content.id, nil), 0, "tab close failure cancels")
			h.eq(runtime.in_callback(), false, "callback depth balanced after failure")

			local dock = app:wrap(raw.Rdock_area_create())
			local panel = app:wrap(raw.Rwidget_create(raw.R_WIDGET_LABEL))
			local dock_panel
			dock:on_close(function(sender, widget)
				dock_panel = widget
				return false
			end)
			cb = callback(app, dock, "close")
			h.eq(cb(dock.id, panel.id, nil), 0, "dock close false refuses")
			h.eq(dock_panel == panel, true, "dock close panel wrapped")
			dock:on_close(function() return true end)
			cb = callback(app, dock, "close")
			h.eq(cb(dock.id, panel.id, nil), 1, "dock close true allows")

			local table_widget = app:wrap(raw.Rwidget_create(raw.R_WIDGET_TABLE))
			local edited_args
			table_widget:on_cell_edited(function(sender, row, column, text)
				edited_args = { row, column, text }
				return true
			end)
			cb = callback(app, table_widget, "cell_edited")
			h.eq(cb(table_widget.id, 2, 3, "new", nil), 1, "cell_edited true accepts")
			h.eq(edited_args[1], 3, "cell_edited row is 1-based")
			h.eq(edited_args[2], 4, "cell_edited column is 1-based")
			h.eq(edited_args[3], "new", "cell_edited text")
			table_widget:on_cell_edited(function() return false end)
			cb = callback(app, table_widget, "cell_edited")
			h.eq(cb(table_widget.id, 2, 3, "new", nil), 0, "cell_edited false refuses")
			table_widget:on_cell_edited(function() return nil end)
			cb = callback(app, table_widget, "cell_edited")
			h.eq(cb(table_widget.id, 2, 3, "new", nil), 0, "cell_edited nil refuses")
			table_widget:on_cell_edited(function() error("edited boom") end)
			cb = callback(app, table_widget, "cell_edited")
			h.eq(cb(table_widget.id, 2, 3, "new", nil), 0, "cell_edited failure refuses")

			local graph = app:wrap(raw.Rnode_graph_create())
			graph:on_connect(function() return true end)
			cb = callback(app, graph, "connect")
			h.eq(cb(graph.id, 1, 2, nil), 1, "connect true accepts")
			graph:on_connect(function() return false end)
			cb = callback(app, graph, "connect")
			h.eq(cb(graph.id, 1, 2, nil), 0, "connect false refuses")
			graph:on_connect(function() return nil end)
			cb = callback(app, graph, "connect")
			h.eq(cb(graph.id, 1, 2, nil), 0, "connect nil refuses")
			graph:on_connect(function() error("connect boom") end)
			cb = callback(app, graph, "connect")
			h.eq(cb(graph.id, 1, 2, nil), 0, "connect failure refuses")
			h.eq(runtime.in_callback(), false, "callback depth balanced")

			local r, g, b, a = ffi.new("float[1]"), ffi.new("float[1]"), ffi.new("float[1]"), ffi.new("float[1]")
			local color_args
			table_widget:on_cell_color(function(sender, row, column)
				color_args = { row, column }
				return { r = 1, g = 0.25, b = 0.5, a = 0.75 }
			end)
			cb = callback(app, table_widget, "cell_color")
			h.eq(cb(table_widget.id, 4, 5, r, g, b, a, nil), 1, "color keyed writes")
			h.eq(r[0], 1, "color r")
			h.eq(g[0], 0.25, "color g")
			h.eq(b[0], 0.5, "color b")
			h.eq(a[0], 0.75, "color a")
			h.eq(color_args[1], 5, "color row arg is 1-based")
			h.eq(color_args[2], 6, "color column arg is 1-based")

			table_widget:on_cell_color(function() return { 0.1, 0.2, 0.3, 0.4 } end)
			cb = callback(app, table_widget, "cell_color")
			h.eq(cb(table_widget.id, 4, 5, r, g, b, a, nil), 1, "color positional writes")
			h.eq(math.abs(r[0] - 0.1) < 1e-6, true, "positional r")
			h.eq(math.abs(a[0] - 0.4) < 1e-6, true, "positional a")

			table_widget:on_cell_color(function() return nil end)
			cb = callback(app, table_widget, "cell_color")
			h.eq(cb(table_widget.id, 4, 5, r, g, b, a, nil), 0, "color nil writes nothing")
			table_widget:on_cell_color(function() return false end)
			cb = callback(app, table_widget, "cell_color")
			h.eq(cb(table_widget.id, 4, 5, r, g, b, a, nil), 0, "color false writes nothing")
			table_widget:on_cell_color(function() error("color boom") end)
			cb = callback(app, table_widget, "cell_color")
			h.eq(cb(table_widget.id, 4, 5, r, g, b, a, nil), 0, "color failure returns 0")
			local before = #reported
			table_widget:on_cell_color(function() return { r = 1 } end)
			cb = callback(app, table_widget, "cell_color")
			r[0], g[0], b[0], a[0] = 0.5, 0.5, 0.5, 0.5
			h.eq(cb(table_widget.id, 4, 5, r, g, b, a, nil), 0, "bad color shape returns 0")
			h.eq(r[0], 0.5, "bad color writes nothing")
			h.eq(#reported > before, true, "bad color reported")
			for _, bad in ipairs({
				{ 2, 0, 0, 1 },
				{ 0, -1, 0, 1 },
				{ 0, 0, math.huge, 1 },
				{ 0, 0, 0, 0 / 0 },
			}) do
				before = #reported
				r[0], g[0], b[0], a[0] = 0.5, 0.5, 0.5, 0.5
				table_widget:on_cell_color(function() return bad end)
				cb = callback(app, table_widget, "cell_color")
				h.eq(cb(table_widget.id, 4, 5, r, g, b, a, nil), 0,
					"out-of-range or non-finite color returns 0")
				h.eq(r[0], 0.5, "invalid color writes nothing")
				h.eq(g[0], 0.5, "invalid color leaves all outputs unchanged")
				h.eq(#reported, before + 1, "invalid color error reported once")
				h.eq(runtime.in_callback(), false,
					"callback depth balanced after invalid color")
			end
			table_widget:on_cell_color(function() return { r = 0, g = 1, b = 0.5, a = 0 } end)
			cb = callback(app, table_widget, "cell_color")
			h.eq(cb(table_widget.id, 4, 5, r, g, b, a, nil), 1,
				"finite in-range color writes")
			h.eq(r[0], 0, "valid range r")
			h.eq(g[0], 1, "valid range g")
			h.eq(b[0], 0.5, "valid range b")
			h.eq(a[0], 0, "valid range a")
			h.eq(runtime.in_callback(), false, "callback depth balanced after error")

			local list = app:wrap(raw.Rwidget_create(raw.R_WIDGET_LIST_VIEW))
			local seen_index
			list:on_item_color(function(sender, index)
				seen_index = index
				return { 0.2, 0.3, 0.4, 0.5 }
			end)
			cb = callback(app, list, "item_color")
			h.eq(cb(list.id, 0, r, g, b, a, nil), 1, "list item_color writes")
			h.eq(seen_index, 1, "list item_color index is 1-based")
			h.eq(math.abs(r[0] - 0.2) < 1e-6, true, "list color r")
			list:on_item_color(function() return nil end)
			cb = callback(app, list, "item_color")
			h.eq(cb(list.id, 0, r, g, b, a, nil), 0, "list item_color nil writes nothing")
		end)
	end)

	h.test("string-returning callbacks use a stable per-binding UTF-8 buffer", function()
		local raw = require("raven.raw")
		local runtime = require("raven.runtime")
		h.with_app({ backend = "null", headless = true }, function(app)
			local editor = app:wrap(raw.Rtext_editor_create("abc"))
			editor:on_hover(function(sender, line, column)
				return "tip:" .. tostring(line) .. ":" .. tostring(column)
			end)
			local cb, state = callback(app, editor, "hover")
			local pointer = cb(editor.id, 2, 4, nil)
			h.eq(pointer ~= nil, true, "hover returns pointer")
			h.eq(ffi.string(pointer), "tip:3:5", "hover pointer contents with 1-based line/column")
			h.eq(state.buffer ~= nil, true, "buffer retained in binding state")
			local again = cb(editor.id, 5, 6, nil)
			h.eq(ffi.string(again), "tip:6:7", "next call replaces buffer")
			h.eq(pointer ~= again, true, "each call gets a fresh stable buffer")

			local old_state = state
			editor:on_hover(function() return nil end)
			h.eq(old_state.buffer, nil, "replacement releases the previous buffer")
			cb, state = callback(app, editor, "hover")
			local null_pointer = cb(editor.id, 1, 1, nil)
			h.eq(null_pointer == nil, true, "nil result returns NULL")
			h.eq(state.buffer, nil, "nil result stores no buffer")

			editor:on_hover(function() return "again" end)
			cb, state = callback(app, editor, "hover")
			local p = cb(editor.id, 1, 1, nil)
			h.eq(ffi.string(p), "again", "rebound string callback")
			editor:on_hover(nil)
			h.eq(state.buffer, nil, "unbind releases buffer")

			local tile = app:wrap(raw.Rwidget_create(raw.R_WIDGET_TILE_VIEW))
			tile:on_drag_data(function() return "a\nb" end)
			cb = callback(app, tile, "drag_data")
			local drag_pointer = cb(tile.id, nil)
			h.eq(ffi.string(drag_pointer), "a\nb", "tile drag_data string")
			local reported = {}
			app:on_error(function(info) reported[#reported + 1] = info end)
			tile:on_drag_data(function() return 42 end)
			cb = callback(app, tile, "drag_data")
			h.eq(cb(tile.id, nil) == nil, true, "non-string return yields NULL")
			h.eq(#reported, 1, "non-string callback return reported")
			h.eq(runtime.in_callback(), false, "callback depth balanced")
		end)
	end)

	h.test("string callback buffer is released on shutdown", function()
		local raven = require("raven")
		local raw = require("raven.raw")
		local app = raven.init({ backend = "null", headless = true })
		local editor = app:wrap(raw.Rtext_editor_create("abc"))
		editor:on_hover(function() return "value" end)
		local cb = callback(app, editor, "hover")
		local state = app._callbacks[editor.id].hover
		assert(cb(editor.id, 1, 1, nil) ~= nil)
		h.eq(state.buffer ~= nil, true, "buffer held while bound")
		app:shutdown()
		h.eq(state.buffer, nil, "shutdown releases string buffer")
	end)

	h.test("string callback buffer is released on widget destroy", function()
		local raw = require("raven.raw")
		h.with_app({ backend = "null", headless = true }, function(app)
			local editor = app:wrap(raw.Rtext_editor_create("abc"))
			editor:on_hover(function() return "value" end)
			local cb, state = callback(app, editor, "hover")
			assert(cb(editor.id, 1, 1, nil) ~= nil)
			h.eq(state.buffer ~= nil, true, "buffer held while bound")
			local id = editor.id
			editor:destroy()
			h.eq(state.buffer, nil, "destroy releases string buffer")
			h.eq(app._callbacks[id], nil, "destroy prunes callback registry")
		end)
	end)

	h.test("event enum and child-widget arguments marshal as strings and wrappers", function()
		local raw = require("raven.raw")
		local values = require("raven.values")
		local runtime = require("raven.runtime")
		h.with_app({ backend = "null", headless = true }, function(app)
			local web = app:wrap(raw.Rsystem_web_view_create())
			local seen_event
			web:on_event(function(sender, event) seen_event = event end)
			local cb = callback(app, web, "event")
			cb(web.id, raw.R_SYSTEM_WEB_VIEW_LOADING, nil)
			h.eq(type(seen_event), "string", "webview event arg is a string")
			h.eq(seen_event, "loading", "webview event enum name")

			local diff = app:wrap(raw.Rdiff_view_create())
			local seen_side
			diff:on_line_clicked(function(sender, side, line, gutter)
				seen_side = side
			end)
			cb = callback(app, diff, "line_clicked")
			cb(diff.id, raw.R_DIFF_RIGHT, 3, 1, nil)
			h.eq(seen_side, "right", "diff side enum name")

			local tree = app:wrap(raw.Rwidget_create(raw.R_WIDGET_TREE_VIEW))
			local item = assert(tree:add_item(raw.R_INVALID_ID, "row"))
			local seen_item, missing_item
			tree:on_selection_changed(function(sender, changed)
				seen_item = changed
			end)
			cb = callback(app, tree, "selection_changed")
			cb(tree.id, item._id, nil)
			h.eq(seen_item == item, true, "TreeView child id wrapped as TreeItem")
			h.eq(seen_item._class.name, "TreeItem", "TreeItem class")
			h.eq(seen_item:is_valid(), true, "TreeItem valid")
			tree:on_selection_changed(function(sender, changed) missing_item = changed end)
			cb = callback(app, tree, "selection_changed")
			cb(tree.id, raw.R_INVALID_ID, nil)
			h.eq(missing_item, nil, "invalid child id wraps to nil")

			local reported = {}
			app:on_error(function(info) reported[#reported + 1] = info end)
			local original = values.enum_name
			values.enum_name = function() error("enum marshal boom") end
			local ok, err = pcall(function()
				web:on_event(function() end)
			end)
			if not ok then
				values.enum_name = original
				error(err, 0)
			end
			cb = callback(app, web, "event")
			local result = cb(web.id, raw.R_SYSTEM_WEB_VIEW_LOADED, nil)
			values.enum_name = original
			h.eq(result, nil, "void callback returns nil after conversion error")
			h.eq(#reported, 1, "conversion failure reported")
			h.eq(reported[1].code, "LUA", "conversion error code")
			h.eq(runtime.in_callback(), false, "callback depth balanced after conversion error")
		end)
	end)

	h.test("generated collision fixes behave at runtime", function()
		local raw = require("raven.raw")
		h.with_app({ backend = "null", headless = true }, function(app)
			local chart = app:wrap(raw.Rwidget_create(raw.R_WIDGET_CHART))
			h.eq(type(chart.hovered), "boolean", "Chart inherits Widget.hovered")
			h.eq(chart.hovered_index, nil, "Chart.hovered_index is nil when nothing is hovered (-1 sentinel)")
			chart.fill_area = true
			chart.fill = 1
			local spacer = app:wrap(raw.Rwidget_create(raw.R_WIDGET_SPACER))
			spacer:set_size(12, 34)
		end)
	end)
end
