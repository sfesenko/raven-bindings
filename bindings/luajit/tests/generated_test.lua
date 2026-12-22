return function(h)
	h.test("every generated class enum type resolves through raw.enums", function()
		local raw = require("raven.raw")
		local modules = { require("raven.classes"), require("raven.generated_classes") }

		local function check_enum(ref, where)
			if ref:sub(1, 5) ~= "enum:" then return end
			local name = ref:sub(6)
			if not raw.enums[name] then
				error(("%s references %s, which raw.enums does not define"):format(where, name), 2)
			end
		end

		for _, specs in ipairs(modules) do
			for class_name, spec in pairs(specs) do
				for prop_name, prop in pairs(spec.properties or {}) do
					if prop.kind then check_enum(prop.kind, class_name .. "." .. prop_name) end
				end
				for method_name, method in pairs(spec.methods or {}) do
					for _, arg in ipairs(method.args or {}) do
						check_enum(arg, class_name .. ":" .. method_name)
					end
					if method.returns then check_enum(method.returns, class_name .. ":" .. method_name) end
				end
			end
		end
	end)

	h.test("generated class specs have typed properties, events and descriptors", function()
		local raw = require("raven.raw")
		local generated = require("raven.generated_classes")
		local handwritten = require("raven.classes")
		for _, specs in ipairs({ generated, handwritten }) do
			for class_name, spec in pairs(specs) do
				for prop_name, prop in pairs(spec.properties or {}) do
					local where = class_name .. "." .. prop_name
					if prop.kind == "any" then
						error(("%s exposes unmarshalled 'any' property kind"):format(where), 2)
					end
					if specs == generated and prop.kind == nil then
						error(("%s has no property kind"):format(where), 2)
					end
				end
				for method_name, method in pairs(spec.methods or {}) do
					for _, arg in ipairs(method.args or {}) do
						if arg == "any" then
							error(("%s:%s exposes an unmarshalled 'any' argument"):format(class_name, method_name), 2)
						end
					end
					if method.returns == "any" then
						error(("%s:%s exposes an unmarshalled 'any' return"):format(class_name, method_name), 2)
					end
				end
				for event_name, event in pairs(spec.events or {}) do
					local where = class_name .. ".events." .. event_name
					for _, arg in ipairs(event.args or {}) do
						if arg == "any" then
							error(("%s exposes an unmarshalled 'any' argument"):format(where), 2)
						end
					end
					if event.returns == "allow_close" then
						error(("%s still uses allow_close"):format(where), 2)
					end
					for _, key in ipairs({ "fn", "ctype", "method" }) do
						if event[key] == nil then
							error(("%s is missing %s"):format(where, key), 2)
						end
					end
				end
			end
		end
		local close_descriptors = {
			["Window"] = "close", ["TabView"] = "close", ["DockArea"] = "close",
		}
		for class_name, descriptor in pairs(close_descriptors) do
			local specs = handwritten[class_name] or generated[class_name]
			h.eq(specs.events.close.returns, descriptor, class_name .. ".close descriptor")
		end
		h.eq(generated.Table.events.cell_color.returns, "color", "cell_color descriptor")
		h.eq(generated.Table.events.cell_edited.returns, "accept", "cell_edited descriptor")
		h.eq(generated.NodeGraph.events.connect.returns, "accept", "connect descriptor")
		h.eq(generated.TextEditor.events.hover.returns, "string", "hover descriptor")
		h.eq(generated.TileView.events.drag_data.returns, "string", "drag_data descriptor")
		h.eq(handwritten.ListView.events.item_color.returns, "color", "ListView item_color descriptor")
		h.eq(generated.Custom.events == nil or generated.Custom.events.paint == nil, true, "Custom paint raw-only")
		h.eq(generated.Custom.events == nil or generated.Custom.events.measure == nil, true, "Custom measure raw-only")
		h.eq(generated.Border.properties.effect, nil, "Border.effect omitted")
		h.eq(generated.SystemWebView.properties.native_handle, nil, "native_handle omitted")
		h.eq(generated.NodeGraph.methods.get_node_user_data, nil, "void* return method omitted")
		h.eq(generated.BlockEditor.methods.save.returns, "string", "BlockEditor.save string return")
		h.eq(generated.DockArea.methods.save_layout.returns, "string", "DockArea.save_layout string return")
		h.eq(generated.BlockEditor.properties.view.kind, "table", "out property kind")
		local widget_events = {
			{ generated, "DockArea", "float_panel" },
			{ generated, "DockArea", "get_panel_window" },
			{ generated, "Menu", "add_menu" },
			{ generated, "Menu", "add_item" },
			{ generated, "Menu", "add_separator" },
			{ generated, "Menu", "add_header" },
			{ generated, "MenuBar", "add_divider" },
			{ generated, "NodeGraph", "get_node_content" },
			{ generated, "TabView", "get_tab" },
			{ generated, "TreeView", "add_item" },
			{ generated, "TreeView", "get_item" },
			{ generated, "TreeView", "get_selection" },
			{ generated, "TreeView", "get_item_at" },
		}
		for _, item in ipairs(widget_events) do
			h.eq(item[1][item[2]].methods[item[3]].returns, "widget", item[2] .. "." .. item[3])
		end
		h.eq(generated.Chart.properties.hovered, nil, "Chart hovered collision renamed")
		h.eq(generated.Chart.properties.fill, nil, "Chart fill collision renamed")
		h.eq(generated.Chart.properties.hovered_index ~= nil, true, "Chart hovered_index exposed")
		h.eq(generated.Chart.properties.fill_area ~= nil, true, "Chart fill_area exposed")
		h.eq(generated.Spacer.methods.set_size ~= nil, true, "Spacer set_size override kept")
	end)

	h.test("generated event enum and widget argument kinds are typed", function()
		local generated = require("raven.generated_classes")
		h.eq(generated.SystemWebView.events.event.args[1], "enum:RSystemWebViewEvent", "enum event arg")
		h.eq(generated.DiffView.events.line_clicked.args[1], "enum:RDiffSide", "diff enum arg")
		h.eq(generated.TreeView.events.selection_changed.args[1], "widget", "TreeView item arg")
		h.eq(generated.TabView.events.close.args[2], "widget", "TabView content arg")
		h.eq(generated.DockArea.events.close.args[1], "widget", "DockArea panel arg")
		local raw = require("raven.raw")
		h.eq(generated.Table.events.cell_color.color_outputs[1], "r", "color output r")
		h.eq(#generated.Table.events.cell_color.args, 2, "color args exclude output pointers")
		h.eq(type(raw.Rcustom_set_paint_callback), "function", "raw custom paint still available")
	end)

	h.test("generated class methods do not expose raw 'any' arguments", function()
		local classes = require("raven.generated_classes")
		for class_name, spec in pairs(classes) do
			for method_name, method in pairs(spec.methods or {}) do
				for _, arg in ipairs(method.args or {}) do
					if arg == "any" then
						error(("%s:%s exposes an unmarshalled 'any' argument"):format(class_name, method_name), 2)
					end
				end
			end
		end
	end)
end
