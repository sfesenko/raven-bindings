-- Smoke coverage for every declarative class spec and its generated events.
local function count_keys(t)
	local count = 0
	for _ in pairs(t) do count = count + 1 end
	return count
end

local EXPECTED_GENERATED = {
	"BackgroundBlur", "BlockEditor", "Border", "Breadcrumb", "Carousel",
	"Chart", "ColorPicker", "Custom", "DatePicker", "DiffView", "DockArea",
	"Expander", "FileBrowser", "Grid", "HeaderBar", "Image", "Island",
	"LottieView", "MapView", "Menu", "MenuBar", "MenuItem", "MermaidView",
	"NodeGraph", "Pagination", "PdfView", "Plot", "Rating", "RichTextEditor",
	"ScrollBox",
	"Separator", "SizeBox", "Spacer", "SpinBox", "Splitter", "Switcher",
	"SystemWebView", "Table", "TabView", "TextEditor", "TileView",
	"Timeline", "TimePicker", "Toast", "TreeTable", "TreeView", "UniformGrid",
	"VideoView", "Viewport",
}

local EXPECTED_HANDWRITTEN = {
	"Widget", "Window", "TreeItem", "MediaPlayer", "Label", "Button",
	"TextInput", "Checkbox", "Slider", "ProgressBar", "ComboBox", "ListView",
}

local EXPECTED_GENERATED_EVENTS = 80
local EXPECTED_HANDWRITTEN_EVENTS = 11
local EXPECTED_GENERATED_EVENT_CLASSES = 34
local EXPECTED_HANDWRITTEN_EVENT_CLASSES = 7

local function is_convert_kind(kind)
	if kind == "string" or kind == "number" or kind == "int"
			or kind == "bool" or kind == "index" or kind == "id"
			or kind == "widget" or kind == "tree_item"
			or kind == "tree_item_or_zero" or kind == "window"
			or kind == "media_player" then
		return true
	end
	return type(kind) == "string" and kind:sub(1, 5) == "enum:" and #kind > 5
end

local EVENT_RETURNS = {
	close = true, accept = true, color = true, string = true, widget = true,
}

local function merged_specs()
	local handwritten = require("raven.classes")
	local generated = require("raven.generated_classes")
	local merged = {}
	for name, spec in pairs(handwritten) do merged[name] = spec end
	for name, spec in pairs(generated) do
		if merged[name] ~= nil then
			error("class defined in both handwritten and generated specs: " .. name)
		end
		merged[name] = spec
	end
	return handwritten, generated, merged
end

local function validate_tables(name, spec, raw, generated)
	local where = "class " .. name
	if spec.base ~= nil then
		if type(spec.base) ~= "string" then
			error(where .. ".base must be a string")
		end
	elseif name ~= "Widget" and name ~= "TreeItem" and name ~= "MediaPlayer" then
		-- Only the Widget base, the borrowed TreeItem and the standalone
		-- MediaPlayer omit base.
		if generated[name] == nil then
			error(where .. " has no base")
		end
	end
	if spec.kind ~= nil and type(spec.kind) ~= "string" then
		error(where .. ".kind must be a string")
	end

	if spec.properties ~= nil and type(spec.properties) ~= "table" then
		error(where .. ".properties must be a table")
	end
	for prop_name, prop in pairs(spec.properties or {}) do
		local member = where .. ".properties." .. tostring(prop_name)
		if type(prop) ~= "table" then error(member .. " must be a table") end
		if generated[name] ~= nil and prop.kind == nil then
			error(member .. " has no kind")
		end
		if prop.kind == "any" then error(member .. " has kind 'any'") end
		if prop.kind ~= nil and prop.kind ~= "table"
				and not is_convert_kind(prop.kind) then
			error(member .. " has unknown kind " .. tostring(prop.kind))
		end
		if not (prop.get ~= nil or prop.set ~= nil or prop.unsupported) then
			error(member .. " has neither get, set nor unsupported")
		end
		for _, accessor in ipairs({ prop.get, prop.set }) do
			if accessor ~= nil then
				if type(accessor) ~= "table" then
					error(member .. " accessor must be a table")
				end
				if accessor.fn ~= nil then
					if type(accessor.fn) ~= "string" or raw[accessor.fn] == nil then
						error(member .. " references missing raw function " .. tostring(accessor.fn))
					end
				elseif accessor.special == nil then
					error(member .. " accessor has neither fn nor special")
				end
			end
		end
	end

	if spec.methods ~= nil and type(spec.methods) ~= "table" then
		error(where .. ".methods must be a table")
	end
	for method_name, method in pairs(spec.methods or {}) do
		local member = where .. ".methods." .. tostring(method_name)
		if type(method) ~= "table" then error(member .. " must be a table") end
		if method.fn ~= nil then
			if type(method.fn) ~= "string" or raw[method.fn] == nil then
				error(member .. " references missing raw function " .. tostring(method.fn))
			end
		elseif not method.special and not method.unsupported then
			error(member .. " has neither fn, special nor unsupported")
		end
		for index, kind in ipairs(method.args or {}) do
			if not is_convert_kind(kind) then
				error(("%s argument %d has unknown kind %s")
					:format(member, index, tostring(kind)))
			end
		end
		if method.returns ~= nil and method.returns ~= "widget"
				and not is_convert_kind(method.returns) then
			error(member .. " has unknown return kind " .. tostring(method.returns))
		end
	end

	if spec.events ~= nil and type(spec.events) ~= "table" then
		error(where .. ".events must be a table")
	end
	for event_name, event in pairs(spec.events or {}) do
		local member = where .. ".events." .. tostring(event_name)
		if type(event) ~= "table" then error(member .. " must be a table") end
		if type(event.fn) ~= "string" or raw[event.fn] == nil then
			error(member .. " references missing raw function " .. tostring(event.fn))
		end
		if type(event.ctype) ~= "string" or event.ctype == "" then
			error(member .. " has no ctype")
		end
		if type(event.args) ~= "table" then
			error(member .. " args must be a table")
		end
		for index, kind in ipairs(event.args) do
			if not is_convert_kind(kind) then
				error(("%s argument %d has unknown kind %s")
					:format(member, index, tostring(kind)))
			end
		end
		if type(event.method or ("on_" .. event_name)) ~= "string" then
			error(member .. " has an invalid method name")
		end
		if event.returns ~= nil and not EVENT_RETURNS[event.returns] then
			error(member .. " has unknown return descriptor " .. tostring(event.returns))
		end
	end
end

return function(h)
	h.test("all generated and handwritten class specs are present and well-formed", function()
		local raw = require("raven.raw")
		local handwritten, generated, merged = merged_specs()
		h.eq(count_keys(generated), #EXPECTED_GENERATED, "generated class spec count")
		h.eq(count_keys(handwritten), #EXPECTED_HANDWRITTEN, "handwritten class spec count")
		h.eq(count_keys(merged), #EXPECTED_GENERATED + #EXPECTED_HANDWRITTEN,
			"merged class spec count")
		for _, name in ipairs(EXPECTED_GENERATED) do
			h.eq(generated[name] ~= nil, true, "generated class present: " .. name)
		end
		for _, name in ipairs(EXPECTED_HANDWRITTEN) do
			h.eq(handwritten[name] ~= nil, true, "handwritten class present: " .. name)
		end
		for _, name in ipairs(EXPECTED_GENERATED) do
			local spec = generated[name]
			h.eq(spec.base, "Widget", name .. ".base")
			h.eq(type(spec.widget_type), "string", name .. ".widget_type")
			h.eq(type(spec.type_name), "string", name .. ".type_name")
			h.eq(raw[spec.widget_type] ~= nil, true,
				name .. " widget enum " .. tostring(spec.widget_type))
		end
		local concrete = 0
		for name, spec in pairs(merged) do
			validate_tables(name, spec, raw, generated)
			if spec.widget_type ~= nil then
				h.eq(type(spec.widget_type), "string", name .. ".widget_type string")
				h.eq(raw[spec.widget_type] ~= nil, true,
					name .. " widget type exists: " .. tostring(spec.widget_type))
				h.eq(tonumber(raw[spec.widget_type]) ~= nil, true,
					name .. " widget type is numeric")
				concrete = concrete + 1
			elseif name ~= "Widget" and name ~= "Window" and name ~= "TreeItem"
					and name ~= "MediaPlayer" then
				error("non-special class has no widget_type: " .. name)
			end
		end
		h.eq(concrete, #EXPECTED_GENERATED + 8, "concrete widget class count")
		-- Raw-only callbacks stay absent from class event tables.
		h.eq(generated.Viewport.events == nil or generated.Viewport.events.draw == nil,
			true, "Viewport draw raw-only omitted")
		h.eq(generated.Custom.events == nil or generated.Custom.events.paint == nil,
			true, "Custom paint raw-only omitted")
		h.eq(generated.Custom.events == nil or generated.Custom.events.measure == nil,
			true, "Custom measure raw-only omitted")
	end)

	h.test("every concrete class wraps a valid widget and exposes its spec members", function()
		local raw = require("raven.raw")
		local _, generated, merged = merged_specs()
		h.with_app({ backend = "null", headless = true }, function(app)
			local exercised = {}
			local created = 0
			local generated_created = 0
			local special = {}

			local function validate_members(name, spec, class)
				for prop_name in pairs(spec.properties or {}) do
					h.eq(type(class.properties[prop_name]), "table",
						name .. ".properties." .. tostring(prop_name) .. " exposed")
				end
				for method_name in pairs(spec.methods or {}) do
					h.eq(type(class.methods[method_name]), "function",
						name .. ".methods." .. tostring(method_name) .. " exposed")
				end
				for event_name, event in pairs(spec.events or {}) do
					local method_name = event.method or ("on_" .. event_name)
					h.eq(class.events[event_name] ~= nil, true,
						name .. ".events." .. tostring(event_name) .. " exposed")
					h.eq(type(class.methods[method_name]), "function",
						name .. ".methods." .. tostring(method_name) .. " exposed")
				end
			end

			-- Base Widget fallback: layout containers intentionally use Widget.
			local base_id = raw.Rwidget_create(raw.R_WIDGET_VBOX)
			local base_obj = assert(app:wrap(base_id))
			h.eq(base_obj._class.name, "Widget", "VBox resolves to Widget base class")
			h.eq(base_obj:is_valid(), true, "Widget fallback is valid")
			validate_members("Widget", merged.Widget, base_obj._class)
			base_obj:destroy()
			exercised.Widget = true
			special.Widget = true

			-- Window is a window handle, not an Rwidget type.
			local window = assert(app:window(
				"<Window Title='class-smoke' Width='160' Height='100'><Label Text='x'/></Window>"))
			h.eq(window._class.name, "Window", "window wrapper resolves to Window")
			h.eq(window:is_valid(), true, "Window is valid")
			validate_members("Window", merged.Window, window._class)
			window:destroy()
			exercised.Window = true
			special.Window = true
			created = created + 1

			-- TreeItem is created through a TreeView, not Rwidget_create.
			local tree_id = raw.Rwidget_create(raw.R_WIDGET_TREE_VIEW)
			local tree = assert(app:wrap(tree_id))
			local item = assert(tree:add_item(raw.R_INVALID_ID, "smoke item"))
			h.eq(item._class.name, "TreeItem", "tree item wrapper resolves to TreeItem")
			h.eq(item:is_valid(), true, "TreeItem is valid")
			validate_members("TreeItem", merged.TreeItem, item._class)
			tree:destroy()
			exercised.TreeItem = true
			special.TreeItem = true
			created = created + 1

			-- MediaPlayer is created through App:media_player, not Rwidget_create.
			local player = assert(app:media_player())
			h.eq(player._class.name, "MediaPlayer", "media player wrapper resolves to MediaPlayer")
			h.eq(player:is_valid(), true, "MediaPlayer is valid")
			validate_members("MediaPlayer", merged.MediaPlayer, player._class)
			player:destroy()
			exercised.MediaPlayer = true
			special.MediaPlayer = true
			created = created + 1

			for name, spec in pairs(merged) do
				if spec.widget_type ~= nil then
					local id = raw.Rwidget_create(raw[spec.widget_type])
					local obj = assert(app:wrap(id),
						"cannot wrap " .. name .. " widget " .. tostring(id))
					h.eq(obj._class.name, name, name .. " resolves to expected class")
					h.eq(obj:is_valid(), true, name .. " object is valid")
					validate_members(name, spec, obj._class)
					exercised[name] = true
					created = created + 1
					if generated[name] ~= nil then generated_created = generated_created + 1 end
					obj:destroy()
				end
			end

			h.eq(created, #EXPECTED_GENERATED + 11,
				"instances created (including Window, TreeItem and MediaPlayer)")
			h.eq(generated_created, #EXPECTED_GENERATED, "generated class instances created")
			local exercised_count = count_keys(exercised)
			h.eq(exercised_count, #EXPECTED_GENERATED + #EXPECTED_HANDWRITTEN,
				"all merged classes exercised")
			for name in pairs(merged) do
				h.eq(exercised[name], true, "class exercised: " .. name)
			end
			io.write(("     class smoke: %d classes, %d instances\n")
				:format(exercised_count, created))
		end)
	end)

	h.test("ProgressBar widget type mapping is unique and deterministic", function()
		local raw = require("raven.raw")
		local runtime = require("raven.runtime")
		local handwritten = require("raven.classes")
		local generated = require("raven.generated_classes")
		h.eq(generated.Progressbar, nil, "no generated Progressbar duplicate")
		h.eq(generated.ProgressBar, nil, "ProgressBar stays handwritten")
		h.eq(handwritten.ProgressBar.widget_type, "R_WIDGET_PROGRESSBAR")
		local specs1 = {
			Widget = handwritten.Widget,
			ProgressBar = handwritten.ProgressBar,
			Label = handwritten.Label,
		}
		local specs2 = {
			Label = handwritten.Label,
			ProgressBar = handwritten.ProgressBar,
			Widget = handwritten.Widget,
		}
		for _, specs in ipairs({ specs1, specs2 }) do
			local classes = runtime.build(specs, raw)
			h.eq(classes._by_type[raw.R_WIDGET_PROGRESSBAR], "ProgressBar",
				"ProgressBar owns R_WIDGET_PROGRESSBAR")
			h.eq(runtime.class_for(classes, raw.R_WIDGET_PROGRESSBAR).name,
				"ProgressBar", "class_for resolves ProgressBar")
		end
		local duplicate = {
			Widget = handwritten.Widget,
			ProgressBar = handwritten.ProgressBar,
			Progressbar = {
				base = "Widget",
				widget_type = "R_WIDGET_PROGRESSBAR",
				properties = {},
				methods = {},
				events = {},
			},
		}
		h.raises(function() runtime.build(duplicate, raw) end,
			"duplicate widget_type")
	end)

	h.test("every class event binds, records metadata and unbinds cleanly", function()
		local raw = require("raven.raw")
		local handwritten, generated, merged = merged_specs()
		h.with_app({ backend = "null", headless = true }, function(app)
			local events_bound = 0
			local generated_events_bound = 0
			local handwritten_events_bound = 0
			local generated_classes = 0
			local handwritten_classes = 0
			local classes_with_events = 0

			for name, spec in pairs(merged) do
				local events = spec.events or {}
				if next(events) ~= nil then
					local obj
					if name == "Window" then
						obj = assert(app:window(
							"<Window Title='event-smoke' Width='120' Height='80'/>"))
					elseif spec.widget_type ~= nil then
						local id = raw.Rwidget_create(raw[spec.widget_type])
						obj = assert(app:wrap(id), "cannot wrap event class " .. name)
					else
						error("event class has no concrete widget: " .. name)
					end
					classes_with_events = classes_with_events + 1
					if generated[name] ~= nil then
						generated_classes = generated_classes + 1
					else
						handwritten_classes = handwritten_classes + 1
					end
					for event_name, event in pairs(events) do
						local where = name .. ".events." .. event_name
						local method_name = event.method or ("on_" .. event_name)
						h.eq(type(event.fn), "string", where .. " fn")
						h.eq(raw[event.fn] ~= nil, true, where .. " raw function")
						h.eq(type(event.ctype), "string", where .. " ctype")
						h.eq(type(event.args), "table", where .. " args table")
						h.eq(type(obj._class.events[event_name]), "table",
							where .. " exposed in class events")
						h.eq(type(obj[method_name]), "function",
							where .. " method exists")
						obj[method_name](obj, function() end)
						local registry = app._callbacks[obj.id]
						h.eq(registry ~= nil and registry[event_name] ~= nil, true,
							where .. " registered")
						if registry and registry[event_name] then
							h.eq(registry[event_name].callback ~= nil, true,
								where .. " callback cast")
						end
						obj[method_name](obj, nil)
						h.eq(app._callbacks[obj.id], nil,
							where .. " registry cleanup")
						events_bound = events_bound + 1
						if generated[name] ~= nil then
							generated_events_bound = generated_events_bound + 1
						else
							handwritten_events_bound = handwritten_events_bound + 1
						end
					end
					obj:destroy()
				end
			end

			h.eq(generated_events_bound, EXPECTED_GENERATED_EVENTS,
				"generated events bound")
			h.eq(handwritten_events_bound, EXPECTED_HANDWRITTEN_EVENTS,
				"handwritten events bound")
			h.eq(events_bound, EXPECTED_GENERATED_EVENTS + EXPECTED_HANDWRITTEN_EVENTS,
				"total class events bound")
			h.eq(generated_classes, EXPECTED_GENERATED_EVENT_CLASSES,
				"generated event classes covered")
			h.eq(handwritten_classes, EXPECTED_HANDWRITTEN_EVENT_CLASSES,
				"handwritten event classes covered")
			h.eq(classes_with_events,
				EXPECTED_GENERATED_EVENT_CLASSES + EXPECTED_HANDWRITTEN_EVENT_CLASSES,
				"event classes covered")
			io.write(("     event smoke: %d classes, %d events\n")
				:format(classes_with_events, events_bound))
		end)
	end)
end
