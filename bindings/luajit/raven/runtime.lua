-- The class system: declarative specs in, objects with properties and methods out.
local ffi = require("ffi")
local values = require("raven.values")

local M = {}

M.specials = {}

-- Per-coroutine nesting depth of native callbacks currently on the stack.
-- Replacing/unbinding a callback queues it for release; step/run/shutdown must
-- not free queued callbacks while any callback in this coroutine is active.
local drain_depths = setmetatable({}, { __mode = "k" })
local main_thread = {}

local function current_thread()
	return coroutine.running() or main_thread
end

function M.enter_callback()
	local thread = current_thread()
	drain_depths[thread] = (drain_depths[thread] or 0) + 1
end

function M.leave_callback()
	local thread = current_thread()
	local depth = (drain_depths[thread] or 0) - 1
	if depth <= 0 then
		drain_depths[thread] = nil
	else
		drain_depths[thread] = depth
	end
end

function M.in_callback()
	return (drain_depths[current_thread()] or 0) > 0
end

-- Low-frequency boundary check for registration, unbinding and shutdown.
function M.assert_ui_thread(app, what)
	what = what or "Raven"
	local raw = app and app._raw
	if not raw or app._closed or app._epoch == 0
			or not raw.Ris_initialized or raw.Ris_initialized() == 0 then
		error(("%s: Raven is not initialized"):format(what), 3)
	end
	if not raw.Ris_ui_thread or raw.Ris_ui_thread() == 0 then
		error(("%s must be called from the UI thread"):format(what), 3)
	end
end

local function off(fn)
	if jit then jit.off(fn) end
	return fn
end

local function as_spec(value)
	if type(value) == "string" then return { fn = value } end
	return value or {}
end

local function convert_to(raw, kind, value)
	if kind == "string" then
		if value == nil then return nil end
		return tostring(value)
	elseif kind == "bool" then
		return value and 1 or 0
	elseif kind == "number" or kind == "int" then
		return tonumber(value)
	elseif kind and kind:sub(1, 5) == "enum:" then
		return values.enum(raw, kind:sub(6), value)
	end
	return value
end

local function convert_from(raw, kind, value)
	if kind == "string" then
		return values.text(value)
	elseif kind == "bool" then
		return values.bool(value)
	elseif kind == "number" or kind == "int" then
		return tonumber(value)
	elseif kind and kind:sub(1, 5) == "enum:" then
		return values.enum_name(raw, kind:sub(6), value)
	end
	return value
end

local function convert_event(kind, value)
	if kind == "string" then
		return values.text(value)
	elseif kind == "bool" then
		return values.bool(value)
	elseif kind == "index" then
		return tonumber(value) + 1
	elseif kind == "number" then
		return tonumber(value)
	end
	return value
end

local function is_valid(raw, class, id)
	if class.kind == "window" then
		return raw.Rwindow_is_valid(id) ~= 0
	end
	return raw.Rwidget_is_valid(id) ~= 0
end

local function is_handle_valid(raw, id)
	return raw.Rwidget_is_valid(id) ~= 0 or raw.Rwindow_is_valid(id) ~= 0
end

local function release_registry(app, id)
	local registry = app._callbacks[id]
	if not registry then return end
	app._callbacks[id] = nil
	for _, bound in pairs(registry) do
		if bound.callback and app._release then app:_release(bound.callback) end
	end
end

local function forget_id(app, id)
	release_registry(app, id)
	local cached = app._wrappers[id]
	if cached then rawset(cached, "_disposed", true) end
	app._wrappers[id] = nil
end

local function prune_ids(app, ids)
	for id in pairs(ids) do
		forget_id(app, id)
	end
end

-- Snapshot the id and descendants before a native call destroys them. The
-- typed destroy/content/close hooks prune exactly these known ids afterwards;
-- there is no per-destroy sweep of every managed handle.
local function collect_widget_subtree(raw, id, skip_id, out)
	out = out or {}
	if id == nil or id == 0 or id == raw.R_INVALID_ID or id == skip_id or out[id] then
		return out
	end
	out[id] = true
	local count = raw.Rwidget_get_child_count(id)
	for index = 0, count - 1 do
		collect_widget_subtree(raw, raw.Rwidget_get_child(id, index), skip_id, out)
	end
	return out
end

local function collect_window_subtree(raw, id, skip_id, out)
	out = out or {}
	if id == nil or id == 0 or id == raw.R_INVALID_ID or id == skip_id or out[id] then
		return out
	end
	out[id] = true
	local content = raw.Rwindow_get_content(id)
	if content ~= nil and content ~= 0 and content ~= raw.R_INVALID_ID and content ~= skip_id then
		collect_widget_subtree(raw, content, skip_id, out)
	end
	return out
end

local function handle_is_valid(app, id)
	local cached = app._wrappers[id]
	local raw = app._raw
	if cached then
		return is_valid(raw, rawget(cached, "_class"), id)
	end
	return is_handle_valid(raw, id)
end

-- Fallback sweep for native paths with no typed hook (an OS close dispatched
-- inside the frame loop, a widget destroyed by an event handler, ...). Typed
-- paths use the targeted snapshot/prune helpers above.
local function sweep_dead(app)
	if not app or app._closed or app._epoch == 0 then return false end
	local dead_callbacks = {}
	for id in pairs(app._callbacks) do
		if not handle_is_valid(app, id) then dead_callbacks[#dead_callbacks + 1] = id end
	end
	for index = 1, #dead_callbacks do
		release_registry(app, dead_callbacks[index])
	end
	local dead_wrappers = {}
	for id in pairs(app._wrappers) do
		if not handle_is_valid(app, id) then dead_wrappers[#dead_wrappers + 1] = id end
	end
	for index = 1, #dead_wrappers do
		local id = dead_wrappers[index]
		local cached = app._wrappers[id]
		if cached then rawset(cached, "_disposed", true) end
		app._wrappers[id] = nil
	end
	return #dead_callbacks > 0 or #dead_wrappers > 0
end

function M.prune_dead(app)
	return sweep_dead(app)
end

local function destroy_object(self, raw, fn)
	if rawget(self, "_disposed") then return self end
	local app = rawget(self, "_app")
	local id = rawget(self, "_id")
	if not app then
		fn(id)
		rawset(self, "_disposed", true)
		return self
	end
	if app._closed or app._epoch == 0 or rawget(self, "_epoch") ~= app._epoch then
		rawset(self, "_disposed", true)
		if app._wrappers and app._wrappers[id] == self then app._wrappers[id] = nil end
		return self
	end
	local class = rawget(self, "_class")
	if not is_valid(raw, class, id) then
		sweep_dead(app)
		rawset(self, "_disposed", true)
		return self
	end
	local ids
	if class.kind == "window" then
		ids = collect_window_subtree(raw, id, nil)
	else
		ids = collect_widget_subtree(raw, id, nil)
	end
	fn(id)
	rawset(self, "_disposed", true)
	prune_ids(app, ids)
	return self
end

function M.check(object)
	local app = rawget(object, "_app")
	if not app then return end
	local class = rawget(object, "_class")
	local id = rawget(object, "_id")
	local epoch = rawget(object, "_epoch")
	if rawget(object, "_disposed") or app._closed or app._epoch == 0
			or epoch ~= app._epoch
			or not is_valid(app._raw, class, id) then
		error(("%s %s is gone"):format(class.name, tostring(id)), 3)
	end
end

local function compile_property(raw, name, class, spec)
	local get_spec = spec.get and as_spec(spec.get)
	local set_spec = spec.set and as_spec(spec.set)
	local kind = spec.kind

	if spec.unsupported then
		local function fail(self)
			M.check(self)
			error(("%s.%s is not supported on %s"):format(class.name, name, class.name), 2)
		end
		return { get = fail, set = fail, kind = kind, read_only = false, write_only = false }
	end

	local get
	if get_spec then
		if get_spec.special then
			local special = assert(M.specials[get_spec.special], "no special " .. get_spec.special)
			get = function(self)
				M.check(self)
				return special(self, nil, false)
			end
		elseif get_spec.out then
			local fn = assert(raw[get_spec.fn], "no C function " .. tostring(get_spec.fn))
			local scalars = get_spec.out
			local names = get_spec.names or {}
			local count = #scalars
			local ctypes = {}
			for index = 1, count do ctypes[index] = scalars[index] .. "[1]" end
			get = function(self)
				M.check(self)
				local buffers = {}
				for index = 1, count do buffers[index] = ffi.new(ctypes[index]) end
				fn(rawget(self, "_id"), unpack(buffers, 1, count))
				local result = {}
				for index = 1, count do
					local value = buffers[index][0]
					result[index] = value
					local field = names[index]
					if field then result[field] = value end
				end
				return result
			end
		else
			local fn = assert(raw[get_spec.fn], "no C function " .. tostring(get_spec.fn))
			get = function(self)
				M.check(self)
				return convert_from(raw, kind, fn(rawget(self, "_id")))
			end
		end
	else
		get = function()
			error(("%s.%s is write-only"):format(class.name, name), 2)
		end
	end

	local set
	if set_spec then
		if set_spec.special then
			local special = assert(M.specials[set_spec.special], "no special " .. set_spec.special)
			set = function(self, value)
				M.check(self)
				return special(self, value, true)
			end
		else
			local fn = assert(raw[set_spec.fn], "no C function " .. tostring(set_spec.fn))
			set = function(self, value)
				M.check(self)
				return fn(rawget(self, "_id"), convert_to(raw, kind, value))
			end
		end
	else
		set = function()
			error(("%s.%s is read-only"):format(class.name, name), 2)
		end
	end

	return { get = get, set = set, kind = kind, read_only = set_spec == nil, write_only = get_spec == nil }
end

local function compile_method(raw, class, name, spec)
	if spec.unsupported then
		return function(self)
			M.check(self)
			error(("%s.%s is not supported on %s"):format(class.name, name, class.name), 2)
		end
	end
	if spec.special then
		local special = assert(M.specials[spec.special], "no special " .. spec.special)
		if spec.check == false then
			return function(self, ...)
				return special(self, ...)
			end
		end
		return function(self, ...)
			M.check(self)
			return special(self, ...)
		end
	end

	local fn = assert(raw[spec.fn], "no C function " .. tostring(spec.fn))
	if name == "destroy" then
		return function(self)
			return destroy_object(self, raw, fn)
		end
	end
	local args = spec.args or {}
	local returns = spec.returns
	return function(self, ...)
		M.check(self)
		local given = { ... }
		local converted = {}
		for index, kind in ipairs(args) do
			converted[index] = convert_to(raw, kind, given[index])
		end
		local app = rawget(self, "_app")
		local id = rawget(self, "_id")
		local prune_after, target_window, target_id
		if class.kind == "window" and name == "close" then
			prune_after = collect_window_subtree(raw, id, nil)
			target_window = true
			target_id = id
		elseif name == "set_node_content" and raw.Rnode_graph_get_node_content then
			local old = raw.Rnode_graph_get_node_content(id, converted[1])
			if old ~= nil and old ~= 0 and old ~= raw.R_INVALID_ID then
				prune_after = collect_widget_subtree(raw, old, nil)
				target_id = old
			end
		elseif name == "close_panel" then
			local panel = converted[1]
			if panel ~= nil and panel ~= 0 and panel ~= raw.R_INVALID_ID then
				prune_after = collect_widget_subtree(raw, panel, nil)
				target_id = panel
			end
		end
		local result = fn(id, unpack(converted))
		if prune_after and app then
			local alive
			if target_window then
				alive = raw.Rwindow_is_valid(target_id) ~= 0
			else
				alive = raw.Rwidget_is_valid(target_id) ~= 0
			end
			if not alive then prune_ids(app, prune_after) end
		end
		if returns then return convert_from(raw, returns, result) end
		return result
	end
end

local function compile_event(raw, class, name, spec)
	local fn = assert(raw[spec.fn], "no C function " .. tostring(spec.fn))
	local args = spec.args or {}
	local method = spec.method or ("on_" .. name)

	return method, function(self, handler)
		if handler ~= nil and type(handler) ~= "function" then
			error(("%s:%s expects a function or nil"):format(class.name, method), 2)
		end
		M.check(self)
		local app = rawget(self, "_app")
		if not app then error("events need an App", 2) end
		M.assert_ui_thread(app, class.name .. ":" .. method)
		local id = rawget(self, "_id")
		local registry = app._callbacks[id]

		if handler == nil then
			fn(id, nil, nil)
			local previous
			if registry then
				previous = registry[name]
				registry[name] = nil
				if next(registry) == nil then app._callbacks[id] = nil end
			end
			if previous and previous.callback and app._release then app:_release(previous.callback) end
			return self
		end

		local argc = #args
		local trampoline = function(widget_id, ...)
			if app._closed or app._pending_shutdown then
				if spec.returns == "allow_close" then return 0 end
				return nil
			end
			local received = { ... }
			M.enter_callback()
			local ok, returned = xpcall(function()
				local widget = app.wrap and app:wrap(widget_id) or widget_id
				local inner_ok, result
				if argc == 0 then
					inner_ok, result = xpcall(function()
						return handler(widget)
					end, debug.traceback)
				else
					local callback_args = {}
					for index = 1, argc do
						callback_args[index] = convert_event(args[index], received[index])
					end
					inner_ok, result = xpcall(function()
						return handler(widget, unpack(callback_args))
					end, debug.traceback)
				end
				if not inner_ok then
					if app._report_lua_error then
						app:_report_lua_error(result)
					else
						io.stderr:write("[raven] lua error: ", tostring(result), "\n")
					end
					if spec.returns == "allow_close" then return 0 end
					return
				end
				if spec.returns == "allow_close" then
					-- Only an explicit true accepts/closes; false, nil and
					-- handler failure keep the default 0.
					return result == true and 1 or 0
				end
			end, debug.traceback)
			if not ok then
				-- Keep error reporting inside the entered-callback region: the
				-- error handler may rebind and call step, which must not free
				-- this callback while C is still executing it.
				local report_ok, report_err = pcall(function()
					if app._report_lua_error then
						app:_report_lua_error(returned)
					else
						io.stderr:write("[raven] lua error: ", tostring(returned), "\n")
					end
				end)
				if not report_ok then
					io.stderr:write("[raven] error handler failed: ", tostring(report_err), "\n")
				end
				if spec.returns == "allow_close" then
					returned = 0
				else
					returned = nil
				end
			end
			M.leave_callback()
			return returned
		end
		off(trampoline)
		local callback = ffi.cast(spec.ctype, trampoline)
		local previous = registry and registry[name]
		fn(id, callback, nil)
		if not registry then
			registry = {}
			app._callbacks[id] = registry
		end
		registry[name] = { callback = callback, handler = handler }
		if previous and previous.callback and app._release then app:_release(previous.callback) end
		return self
	end
end

-- Events whose native callbacks run on the render thread (or another worker):
-- the Lua state and App tables are single-threaded, so these stay raw-only.
-- The generator should eventually stop emitting them; the runtime rejects them
-- explicitly until then.
local RAW_ONLY_EVENTS = {
	Viewport = { draw = "render-thread" },
}

local function build_one(specs, raw, classes, name, building)
	if classes[name] then return classes[name] end
	local spec = assert(specs[name], "no class spec " .. name)
	if building[name] then error("class inheritance cycle at " .. name) end

	local class = {
		name = name,
		properties = {},
		methods = {},
		events = {},
		widget_type = spec.widget_type,
		type_name = spec.type_name,
		kind = spec.kind,
		base = spec.base,
	}

	if spec.base then
		building[name] = true
		local base = build_one(specs, raw, classes, spec.base, building)
		building[name] = nil
		class.widget_type = class.widget_type or base.widget_type
		class.type_name = class.type_name or base.type_name
		class.kind = class.kind or base.kind
		for key, value in pairs(base.properties) do class.properties[key] = value end
		for key, value in pairs(base.methods) do class.methods[key] = value end
		for key, value in pairs(base.events) do class.events[key] = value end
	end

	for key, property in pairs(spec.properties or {}) do
		class.properties[key] = compile_property(raw, key, class, property)
	end
	for key, method in pairs(spec.methods or {}) do
		class.methods[key] = compile_method(raw, class, key, method)
	end
	local raw_only_events = RAW_ONLY_EVENTS[name]
	for key, event in pairs(spec.events or {}) do
		local method_name = event.method or ("on_" .. key)
		if raw_only_events and raw_only_events[key] then
			class.methods[method_name] = function(self)
				M.check(self)
				error(("%s:%s is a %s callback and is raw-only; use raven.raw.%s directly")
					:format(name, method_name, raw_only_events[key], event.fn), 2)
			end
		else
			class.events[key] = event
			local compiled_name, method = compile_event(raw, class, key, event)
			class.methods[compiled_name] = method
		end
	end

	if type(class.widget_type) == "string" then
		class.widget_type = raw[class.widget_type]
	end

	classes[name] = class
	return class
end

function M.build(specs, raw)
	local classes = { _specs = specs, _raw = raw, by_widget_type = {}, _by_type = {} }
	-- Base and mixin classes (no concrete widget type) are cheap and always needed.
	for name, spec in pairs(specs) do
		if spec.widget_type == nil then
			build_one(specs, raw, classes, name, {})
		end
	end
	-- Concrete widgets are built on first use by class_for, not up front.
	for name, spec in pairs(specs) do
		local widget_type = spec.widget_type
		if widget_type ~= nil then
			if type(widget_type) == "string" then widget_type = raw[widget_type] end
			if widget_type ~= nil then classes._by_type[tonumber(widget_type)] = name end
		end
	end
	return classes
end

-- The class for a widget type, built on first sight and memoized.
function M.class_for(classes, widget_type)
	local name = classes._by_type[widget_type]
	if not name then return classes.Widget end
	local class = classes[name]
	if not class then
		class = build_one(classes._specs, classes._raw, classes, name, {})
		classes[name] = class
		classes.by_widget_type[widget_type] = class
	end
	return class
end

local object_mt = {
	__index = function(self, key)
		local class = rawget(self, "_class")
		local name = type(key) == "string" and key:gsub("%-", "_") or key
		local property = class.properties[name]
		if property then return property.get(self) end
		local method = class.methods[name]
		if method then return method end
		error(("%s has no property or method '%s'"):format(class.name, tostring(key)), 2)
	end,
	__newindex = function(self, key, value)
		if type(key) == "string" and key:sub(1, 1) == "_" then
			rawset(self, key, value)
			return
		end
		local class = rawget(self, "_class")
		local name = type(key) == "string" and key:gsub("%-", "_") or key
		local property = class.properties[name]
		if not property then
			error(("%s has no property '%s'"):format(class.name, tostring(key)), 2)
		end
		property.set(self, value)
	end,
	__tostring = function(self)
		return ("%s(%s)"):format(rawget(self, "_class").name, tostring(rawget(self, "_id")))
	end,
	__eq = function(a, b)
		return rawget(a, "_app") == rawget(b, "_app")
			and rawget(a, "_disposed") == rawget(b, "_disposed")
			and rawget(a, "_epoch") == rawget(b, "_epoch")
			and rawget(a, "_id") == rawget(b, "_id")
			and rawget(a, "_class") == rawget(b, "_class")
	end,
}

-- Wrapper objects have no __gc finalizer. LuaJIT does not run table finalizers
-- by default, and freeing native widgets from GC could call C at arbitrary
-- points (including while a callback is still on the stack) and let a reused
-- raw id alias a dead wrapper. Destroy widgets explicitly with :destroy();
-- App:run()/App:shutdown() release queued callbacks. Typed close/content
-- replacement prune their known subtrees directly; App:step sweeps anything
-- destroyed natively during event dispatch.
function M.new_object(app, id, class)
	local epoch = app and app._epoch or 0
	return setmetatable({ _app = app, _id = id, _class = class, _epoch = epoch }, object_mt)
end

local function app_of(object)
	return rawget(object, "_app")
end

M.specials.id = function(self)
	return rawget(self, "_id")
end

M.specials.type = function(self)
	local class = rawget(self, "_class")
	if class.type_name then return class.type_name end
	local raw = app_of(self)._raw
	local widget_type = tonumber(raw.Rwidget_get_type(rawget(self, "_id")))
	return raw.enums.RWidgetType.names[widget_type] or tostring(widget_type)
end

M.specials.parent = function(self)
	local class = rawget(self, "_class")
	if class.kind == "window" then return nil end
	local app = app_of(self)
	local raw = app._raw
	local parent = raw.Rwidget_get_parent(rawget(self, "_id"))
	if parent == 0 or parent == raw.R_INVALID_ID then return nil end
	return app:wrap(parent)
end

M.specials.window = function(self)
	local class = rawget(self, "_class")
	if class.kind == "window" then return self end
	local app = app_of(self)
	return app:wrap(app._raw.Rwidget_get_window(rawget(self, "_id")))
end

M.specials.find = function(self, name)
	local app = app_of(self)
	local raw = app._raw
	local found = raw.Rwidget_find(rawget(self, "_id"), name)
	if found == 0 or found == raw.R_INVALID_ID then return nil end
	return app:wrap(found)
end

M.specials.children = function(self)
	local app = app_of(self)
	local raw = app._raw
	local id = rawget(self, "_id")
	M.check(self)
	local count = raw.Rwidget_get_child_count(id)
	local index = 0
	return function()
		while index < count do
			local child = raw.Rwidget_get_child(id, index)
			index = index + 1
			local wrapped = app:wrap(child)
			if wrapped then return wrapped end
		end
		return nil
	end
end

M.specials.is_valid = function(self)
	local app = app_of(self)
	if rawget(self, "_disposed") or not app or app._closed or app._epoch == 0
			or rawget(self, "_epoch") ~= app._epoch then
		return false
	end
	return is_valid(app._raw, rawget(self, "_class"), rawget(self, "_id"))
end

M.specials.rect = function(self)
	local raw = app_of(self)._raw
	local buf = ffi.new("float[4]")
	raw.Rwidget_get_rect(rawget(self, "_id"), buf, buf + 1, buf + 2, buf + 3)
	return {
		x = buf[0], y = buf[1], width = buf[2], height = buf[3],
		buf[0], buf[1], buf[2], buf[3],
	}
end

M.specials.desired_size = function(self)
	local raw = app_of(self)._raw
	local buf = ffi.new("float[2]")
	raw.Rwidget_get_desired_size(rawget(self, "_id"), buf, buf + 1)
	return { width = buf[0], height = buf[1], buf[0], buf[1] }
end

M.specials.padding = function(self, value)
	local raw = app_of(self)._raw
	local left, top, right, bottom
	if type(value) == "number" then
		left, top, right, bottom = value, value, value, value
	elseif type(value) == "table" then
		if value.left or value.top or value.right or value.bottom then
			left, top, right, bottom = value.left or 0, value.top or 0, value.right or 0, value.bottom or 0
		elseif #value == 4 then
			left, top, right, bottom = value[1], value[2], value[3], value[4]
		elseif #value == 2 then
			left, right = value[1], value[1]
			top, bottom = value[2], value[2]
		elseif #value == 1 then
			left, top, right, bottom = value[1], value[1], value[1], value[1]
		else
			error("padding expects a number or a table", 2)
		end
	else
		error("padding expects a number or a table", 2)
	end
	raw.Rslot_set_padding(rawget(self, "_id"), left, top, right, bottom)
end

M.specials.set_grid = function(self, column, row, column_span, row_span)
	local raw = app_of(self)._raw
	local id = rawget(self, "_id")
	raw.Rslot_set_grid(id, column or 0, row or 0)
	if column_span or row_span then
		raw.Rslot_set_grid_span(id, column_span or 1, row_span or 1)
	end
end

M.specials.window_size = function(self, value, is_set)
	local raw = app_of(self)._raw
	local id = rawget(self, "_id")
	if not is_set then
		local buf = ffi.new("int[2]")
		raw.Rwindow_get_size(id, buf, buf + 1)
		return { width = buf[0], height = buf[1], buf[0], buf[1] }
	end
	local width = value.width or value[1] or value.w
	local height = value.height or value[2] or value.h
	if not width or not height then error("size expects { width, height }", 2) end
	if width <= 0 or height <= 0 then error("size must be positive", 2) end
	raw.Rwindow_set_size(id, width, height)
end

M.specials.window_position = function(self, value, is_set)
	local raw = app_of(self)._raw
	local id = rawget(self, "_id")
	if not is_set then
		local buf = ffi.new("int[2]")
		raw.Rwindow_get_position(id, buf, buf + 1)
		return { x = buf[0], y = buf[1], buf[0], buf[1] }
	end
	local x = value.x or value[1]
	local y = value.y or value[2]
	if not x or not y then error("position expects { x, y }", 2) end
	raw.Rwindow_set_position(id, x, y)
end

M.specials.window_theme = function(self, value, is_set)
	local raw = app_of(self)._raw
	local id = rawget(self, "_id")
	if not is_set then return values.text(raw.Rwindow_get_theme(id)) end
	if raw.Rwindow_set_theme(id, value) == 0 then
		error("unknown theme '" .. tostring(value) .. "'", 2)
	end
end

M.specials.window_opacity = function(self, value, is_set)
	local raw = app_of(self)._raw
	local id = rawget(self, "_id")
	if not is_set then return tonumber(raw.Rwindow_get_opacity(id)) end
	if raw.Rwindow_set_opacity(id, value) == 0 then
		error("this window cannot be transparent", 2)
	end
end

M.specials.window_topmost = function(self, value)
	local raw = app_of(self)._raw
	if raw.Rwindow_set_topmost(rawget(self, "_id"), value and 1 or 0) == 0 then
		error("this window cannot stay on top", 2)
	end
end

M.specials.window_backdrop = function(self, value, is_set)
	local raw = app_of(self)._raw
	local id = rawget(self, "_id")
	if not is_set then
		return values.enum_name(raw, "RBackdrop", raw.Rwindow_get_backdrop(id))
	end
	local backdrop = values.enum(raw, "RBackdrop", value)
	if raw.Rwindow_set_backdrop(id, backdrop) == 0 then
		error("this window cannot use backdrop '" .. tostring(value) .. "'", 2)
	end
end

M.specials.window_content = function(self, value, is_set)
	local app = app_of(self)
	local raw = app._raw
	local id = rawget(self, "_id")
	if not is_set then
		return app:wrap(raw.Rwindow_get_content(id))
	end
	local child
	if value == nil then
		child = raw.R_INVALID_ID
	else
		if type(value) ~= "table"
				or rawget(value, "_app") ~= app
				or rawget(value, "_epoch") ~= app._epoch
				or app._closed
				or app._epoch == 0
				or rawget(value, "_disposed")
				or rawget(value, "_class") == nil
				or rawget(value, "_class").kind == "window" then
			error("window content must be a valid widget of this App session or nil", 2)
		end
		child = rawget(value, "_id")
		if child == nil or child == 0 or child == raw.R_INVALID_ID
				or not is_valid(raw, rawget(value, "_class"), child) then
			error("window content must be a valid widget of this App session or nil", 2)
		end
	end
	local old = raw.Rwindow_get_content(id)
	local prune_after
	if old ~= nil and old ~= 0 and old ~= raw.R_INVALID_ID and old ~= child then
		-- A child taken from the old subtree is detached before the subtree is
		-- destroyed, so keep its branch out of the snapshot.
		prune_after = collect_widget_subtree(raw, old, child)
	end
	raw.Rwindow_set_content(id, child)
	if prune_after and raw.Rwindow_get_content(id) == child and raw.Rwidget_is_valid(old) == 0 then
		prune_ids(app, prune_after)
	end
end

M.specials.slider_range = function(self, value, is_set)
	local raw = app_of(self)._raw
	local id = rawget(self, "_id")
	if not is_set then
		local buf = ffi.new("float[3]")
		raw.Rslider_get_range(id, buf, buf + 1, buf + 2)
		return {
			min = buf[0], max = buf[1], step = buf[2],
			buf[0], buf[1], buf[2],
		}
	end
	local minimum = value.min or value[1]
	local maximum = value.max or value[2]
	local step = value.step or value[3]
	if not minimum or not maximum then error("range expects { min, max, step? }", 2) end
	raw.Rslider_set_range(id, minimum, maximum)
	if step ~= nil then raw.Rslider_set_step(id, step) end
end

local function items_get(raw, count, getter, id)
	local items = {}
	for index = 0, count - 1 do
		items[index + 1] = values.text(getter(id, index))
	end
	return items
end

local function items_set(raw, clear, add, id, value)
	if type(value) ~= "table" then error("items expects a table", 2) end
	clear(id)
	for index = 1, #value do add(id, tostring(value[index])) end
end

M.specials.combo_items = function(self, value, is_set)
	local raw = app_of(self)._raw
	local id = rawget(self, "_id")
	if not is_set then
		return items_get(raw, raw.Rcombo_box_get_item_count(id), raw.Rcombo_box_get_item_text, id)
	end
	items_set(raw, raw.Rcombo_box_clear_items, raw.Rcombo_box_add_item, id, value)
end

M.specials.combo_selected = function(self, value, is_set)
	local raw = app_of(self)._raw
	local id = rawget(self, "_id")
	if not is_set then
		local index = raw.Rcombo_box_get_selected(id)
		if index < 0 then return nil end
		return index + 1
	end
	if value == nil then
		raw.Rcombo_box_set_selected(id, -1)
		return
	end
	local count = raw.Rcombo_box_get_item_count(id)
	value = tonumber(value)
	if not value or value < 1 or value > count then
		error(("selected out of range 1..%d"):format(count), 2)
	end
	raw.Rcombo_box_set_selected(id, value - 1)
end

M.specials.combo_add_item = function(self, text)
	local raw = app_of(self)._raw
	local index = raw.Rcombo_box_add_item(rawget(self, "_id"), tostring(text))
	if index < 0 then error("cannot add the item", 2) end
	return index + 1
end

M.specials.combo_clear_items = function(self)
	app_of(self)._raw.Rcombo_box_clear_items(rawget(self, "_id"))
end

M.specials.combo_item = function(self, index)
	local raw = app_of(self)._raw
	local count = raw.Rcombo_box_get_item_count(rawget(self, "_id"))
	index = tonumber(index)
	if not index or index < 1 or index > count then
		error(("item index out of range 1..%d"):format(count), 2)
	end
	return values.text(raw.Rcombo_box_get_item_text(rawget(self, "_id"), index - 1))
end

M.specials.list_items = function(self, value, is_set)
	local raw = app_of(self)._raw
	local id = rawget(self, "_id")
	if not is_set then
		return items_get(raw, raw.Rlist_view_get_item_count(id), raw.Rlist_view_get_item_text, id)
	end
	items_set(raw, raw.Rlist_view_clear_items, raw.Rlist_view_add_item, id, value)
end

M.specials.list_selected = function(self, value, is_set)
	local raw = app_of(self)._raw
	local id = rawget(self, "_id")
	if not is_set then
		local index = raw.Rlist_view_get_selected(id)
		if index < 0 then return nil end
		return index + 1
	end
	if value == nil then
		raw.Rlist_view_set_selected(id, -1)
		return
	end
	local count = raw.Rlist_view_get_item_count(id)
	value = tonumber(value)
	if not value or value < 1 or value > count then
		error(("selected out of range 1..%d"):format(count), 2)
	end
	raw.Rlist_view_set_selected(id, value - 1)
end

M.specials.list_add_item = function(self, text)
	local raw = app_of(self)._raw
	local index = raw.Rlist_view_add_item(rawget(self, "_id"), tostring(text))
	if index < 0 then error("cannot add the item", 2) end
	return index + 1
end

M.specials.list_remove_item = function(self, index)
	local raw = app_of(self)._raw
	local id = rawget(self, "_id")
	local count = raw.Rlist_view_get_item_count(id)
	index = tonumber(index)
	if not index or index < 1 or index > count then
		error(("item index out of range 1..%d"):format(count), 2)
	end
	raw.Rlist_view_remove_item(id, index - 1)
end

M.specials.list_clear_items = function(self)
	app_of(self)._raw.Rlist_view_clear_items(rawget(self, "_id"))
end

M.specials.list_scroll_to_item = function(self, index)
	local raw = app_of(self)._raw
	local id = rawget(self, "_id")
	local count = raw.Rlist_view_get_item_count(id)
	index = tonumber(index)
	if not index or index < 1 or index > count then
		error(("item index out of range 1..%d"):format(count), 2)
	end
	raw.Rlist_view_scroll_to_item(id, index - 1)
end

M.specials.list_item = function(self, index)
	local raw = app_of(self)._raw
	local count = raw.Rlist_view_get_item_count(rawget(self, "_id"))
	index = tonumber(index)
	if not index or index < 1 or index > count then
		error(("item index out of range 1..%d"):format(count), 2)
	end
	return values.text(raw.Rlist_view_get_item_text(rawget(self, "_id"), index - 1))
end

function M.wrap(app, id)
	if id == nil or not app or app._closed or app._epoch == 0 then return nil end
	local raw = app._raw
	if id == 0 or id == raw.R_INVALID_ID then return nil end
	local cached = app._wrappers[id]
	if cached then
		if rawget(cached, "_epoch") == app._epoch
				and is_valid(raw, rawget(cached, "_class"), id) then
			return cached
		end
		rawset(cached, "_disposed", true)
		app._wrappers[id] = nil
	end

	local classes = app._classes
	local class
	if raw.Rwidget_is_valid(id) ~= 0 then
		class = M.class_for(classes, tonumber(raw.Rwidget_get_type(id)))
	elseif raw.Rwindow_is_valid(id) ~= 0 then
		class = classes.Window
	else
		return nil
	end

	local object = M.new_object(app, id, class)
	app._wrappers[id] = object
	return object
end

return M
