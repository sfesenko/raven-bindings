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

-- Wrapper internals live outside the wrapper table so assigning any
-- underscore-prefixed key can always be rejected by __newindex (Lua does not
-- call __newindex for keys that already exist in the table).
local object_states = setmetatable({}, { __mode = "k" })
local INTERNAL_KEYS = {
	_id = true, _app = true, _class = true, _epoch = true, _disposed = true,
}

local function get_internal(object, key)
	local state = object_states[object]
	if state then return state[key] end
	return nil
end

local function set_internal(object, key, value)
	local state = object_states[object]
	if state then
		state[key] = value
		return
	end
	rawset(object, key, value)
end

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

local function is_finite_number(value)
	return type(value) == "number" and value == value
		and value ~= math.huge and value ~= -math.huge
end

local function describe(value)
	if type(value) == "table" then return "table" end
	return tostring(value) .. " (" .. type(value) .. ")"
end

local function positive_integer(value, what)
	if type(value) ~= "number" or not is_finite_number(value)
			or value % 1 ~= 0 or value < 1 then
		error(("%s expects a positive integer index, got %s"):format(what, describe(value)), 3)
	end
	return value
end

local function is_convert_kind(kind)
	if kind == "string" or kind == "number" or kind == "int"
			or kind == "bool" or kind == "index" or kind == "id"
			or kind == "widget" or kind == "tree_item" or kind == "window" then
		return true
	end
	return type(kind) == "string" and kind:sub(1, 5) == "enum:" and #kind > 5
end

-- Native scalars may arrive as Lua numbers or numeric cdata (64-bit/size_t
-- returns from FFI). Convert cdata with tonumber; non-numeric cdata (pointers,
-- structs, arrays) converts to nil and is rejected.
local function native_numeric(value)
	if type(value) == "number" then return value end
	if type(value) == "cdata" then
		local ok, number = pcall(tonumber, value)
		if ok then return number end
	end
	return nil
end

local function native_number(value, what, noun)
	local number = native_numeric(value)
	if type(number) ~= "number" or not is_finite_number(number) then
		error(("%s: native %s did not provide a finite number"):format(what, noun), 3)
	end
	return number
end

local function native_integer(value, what, noun)
	local number = native_numeric(value)
	if type(number) ~= "number" or not is_finite_number(number) or number % 1 ~= 0 then
		error(("%s: native %s did not provide a finite integer"):format(what, noun), 3)
	end
	return number
end

local function native_bool(value, what, noun)
	if type(value) == "boolean" then return value end
	if type(value) == "number" and (value == 0 or value == 1) then
		return value == 1
	end
	error(("%s: native %s did not provide a boolean (0/1)"):format(what, noun), 3)
end

local function native_text(value, what, noun)
	if value == nil then return "" end
	if type(value) == "string" then return value end
	if type(value) == "cdata" then
		local ok, text = pcall(values.text, value)
		if ok and type(text) == "string" then return text end
	end
	error(("%s: native %s did not provide a string"):format(what, noun), 3)
end

local function native_enum_name(raw, type_name, value, what, noun)
	local number = native_numeric(value)
	if type(number) ~= "number" or not is_finite_number(number)
			or number % 1 ~= 0 then
		error(("%s: native %s did not provide a finite integer %s enum value")
			:format(what, noun, type_name), 3)
	end
	local ok, result = pcall(values.enum_name, raw, type_name, number)
	if not ok then error(what .. ": " .. tostring(result), 3) end
	if type(result) ~= "string" then
		error(what .. ": enumeration conversion did not return a name", 3)
	end
	return result
end

local function convert_handle(value, expected, what, app)
	local desc
	if expected == "widget" then
		desc = "a widget object or raw widget id"
	elseif expected == "tree_item" then
		desc = "a TreeItem object or raw tree item id"
	else
		desc = "a Window object or raw window id"
	end
	if type(value) == "number" then
		if not is_finite_number(value) or value % 1 ~= 0 or value < 0 then
			error(("%s expects %s, got %s"):format(what, desc, describe(value)), 3)
		end
		return value
	elseif type(value) == "table" then
		local id = get_internal(value, "_id")
		local class = get_internal(value, "_class")
		if class == nil or id == nil then
			error(("%s expects %s, got %s"):format(what, desc, describe(value)), 3)
		end
		if get_internal(value, "_disposed") then
			error(("%s expects a live %s, got a destroyed object"):format(
				what, expected == "tree_item" and "TreeItem" or
				(expected == "window" and "Window" or "widget")), 3)
		end
		local value_app = get_internal(value, "_app")
		if app and value_app ~= app then
			error(("%s expects a %s from this App session"):format(
				what, expected == "tree_item" and "TreeItem" or
				(expected == "window" and "Window" or "widget")), 3)
		end
		if app and get_internal(value, "_epoch") ~= app._epoch then
			error(("%s expects a live %s from the current App session"):format(
				what, expected == "tree_item" and "TreeItem" or
				(expected == "window" and "Window" or "widget")), 3)
		end
		if expected == "widget" then
			if class.kind == "window" then
				error(what .. " expects a widget, got a Window", 3)
			elseif class.kind == "tree_item" then
				error(("%s expects a widget, got a TreeItem"):format(what), 3)
			elseif class.kind ~= nil and class.kind ~= "widget" then
				error(("%s expects a widget, got %s"):format(what, class.name), 3)
			end
		elseif expected == "tree_item" then
			if class.kind ~= "tree_item" then
				error(("%s expects a TreeItem, got %s"):format(what, class.name), 3)
			end
		elseif class.kind ~= "window" then
			error(("%s expects a Window, got %s"):format(what, class.name), 3)
		end
		return id
	end
	error(("%s expects %s, got %s"):format(what, desc, describe(value)), 3)
end

local function convert_to(raw, kind, value, what, allow_nil, app)
	what = what or "argument"
	if kind == "string" then
		if value == nil then
			if allow_nil then return nil end
			error(what .. " expects a string, got nil", 3)
		end
		if type(value) ~= "string" then
			error(("%s expects a string, got %s"):format(what, describe(value)), 3)
		end
		return value
	elseif kind == "bool" then
		local value_type = type(value)
		if value_type == "boolean" then
			return value and 1 or 0
		elseif value == nil or (value_type == "number" and (value == 0 or value == 1)) then
			return value == 1 and 1 or 0
		end
		error(("%s expects a boolean or 0/1, got %s"):format(what, describe(value)), 3)
	elseif kind == "number" or kind == "int" then
		if not is_finite_number(value) then
			local expected = kind == "int" and "a finite integer" or "a finite number"
			error(("%s expects %s, got %s"):format(what, expected, describe(value)), 3)
		end
		if kind == "int" and value % 1 ~= 0 then
			error(("%s expects a finite integer, got %s"):format(what, describe(value)), 3)
		end
		return value
	elseif kind and kind:sub(1, 5) == "enum:" then
		local enum_name = kind:sub(6)
		local value_type = type(value)
		if value_type ~= "number" and value_type ~= "string" then
			error(("%s expects a %s value (number or name), got %s")
				:format(what, enum_name, describe(value)), 3)
		end
		if value_type == "number" then
			if not is_finite_number(value) or value % 1 ~= 0 then
				error(("%s expects a finite integer %s value, got %s")
					:format(what, enum_name, describe(value)), 3)
			end
		end
		local ok, result = pcall(values.enum, raw, enum_name, value)
		if not ok then error(what .. ": " .. tostring(result), 3) end
		if type(result) ~= "number" or not is_finite_number(result)
				or result % 1 ~= 0 then
			error(("%s: %s conversion did not yield a finite integer")
				:format(what, enum_name), 3)
		end
		return result
	elseif kind == "index" then
		return positive_integer(value, what) - 1
	elseif kind == "id" then
		return positive_integer(value, what)
	elseif kind == "widget" or kind == "tree_item" or kind == "window" then
		return convert_handle(value, kind, what, app)
	end
	error(("unknown value kind %s for %s"):format(tostring(kind), what), 3)
end

local function convert_from(raw, kind, value, what)
	what = what or "result"
	if kind == "string" then
		return native_text(value, what, "call")
	elseif kind == "bool" then
		return native_bool(value, what, "call")
	elseif kind == "number" then
		return native_number(value, what, "call")
	elseif kind == "int" then
		return native_integer(value, what, "call")
	elseif kind and kind:sub(1, 5) == "enum:" then
		return native_enum_name(raw, kind:sub(6), value, what, "call")
	elseif kind == "index" then
		local number = native_integer(value, what, "call")
		if number < 0 then return nil end
		return number + 1
	elseif kind == "id" then
		local number = native_integer(value, what, "call")
		if number <= 0 then return nil end
		return number
	elseif kind == "widget" or kind == "tree_item" or kind == "window" then
		return value
	end
	error(("unknown result kind %s for %s"):format(tostring(kind), what), 3)
end

local function convert_event(raw, app, kind, value, what)
	what = what or "event argument"
	if kind == "string" then
		return native_text(value, what, "callback")
	elseif kind == "bool" then
		return native_bool(value, what, "callback")
	elseif kind == "index" then
		local number = native_integer(value, what, "callback")
		if number < 0 then return nil end
		return number + 1
	elseif kind == "id" then
		local number = native_integer(value, what, "callback")
		if number <= 0 then return nil end
		return number
	elseif kind == "number" then
		return native_number(value, what, "callback")
	elseif kind == "int" then
		return native_integer(value, what, "callback")
	elseif kind == "widget" or kind == "tree_item" or kind == "window" then
		if not app or not app.wrap then return nil end
		return app:wrap(value)
	elseif kind and kind:sub(1, 5) == "enum:" then
		return native_enum_name(raw, kind:sub(6), value, what, "callback")
	end
	error(("unknown event kind %s for %s"):format(tostring(kind), what), 3)
end

local function is_valid(raw, class, id)
	if class.kind == "window" then
		return raw.Rwindow_is_valid(id) ~= 0
	elseif class.kind == "tree_item" then
		return raw.Rtree_item_is_valid ~= nil and raw.Rtree_item_is_valid(id) ~= 0
	end
	return raw.Rwidget_is_valid(id) ~= 0
end

local function is_handle_valid(raw, id)
	return raw.Rwidget_is_valid(id) ~= 0 or raw.Rwindow_is_valid(id) ~= 0
		or (raw.Rtree_item_is_valid ~= nil and raw.Rtree_item_is_valid(id) ~= 0)
end

local function release_registry(app, id)
	local registry = app._callbacks[id]
	if not registry then return end
	app._callbacks[id] = nil
	for _, bound in pairs(registry) do
		bound.buffer = nil
		if bound.callback and app._release then app:_release(bound.callback) end
	end
end

local function forget_id(app, id)
	release_registry(app, id)
	local cached = app._wrappers[id]
	if cached then set_internal(cached, "_disposed", true) end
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
		return is_valid(raw, get_internal(cached, "_class"), id)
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
		if cached then set_internal(cached, "_disposed", true) end
		app._wrappers[id] = nil
	end
	return #dead_callbacks > 0 or #dead_wrappers > 0
end

function M.prune_dead(app)
	return sweep_dead(app)
end

local function destroy_object(self, raw, fn)
	if get_internal(self, "_disposed") then return self end
	local app = get_internal(self, "_app")
	local id = get_internal(self, "_id")
	if not app then
		fn(id)
		set_internal(self, "_disposed", true)
		return self
	end
	if app._closed or app._epoch == 0 or get_internal(self, "_epoch") ~= app._epoch then
		set_internal(self, "_disposed", true)
		if app._wrappers and app._wrappers[id] == self then app._wrappers[id] = nil end
		return self
	end
	local class = get_internal(self, "_class")
	if class.kind == "tree_item" then
		if not is_valid(raw, class, id) then
			set_internal(self, "_disposed", true)
			if app._wrappers and app._wrappers[id] == self then app._wrappers[id] = nil end
			return self
		end
		fn(id)
		set_internal(self, "_disposed", true)
		if app._wrappers and app._wrappers[id] == self then app._wrappers[id] = nil end
		return self
	end
	if not is_valid(raw, class, id) then
		sweep_dead(app)
		set_internal(self, "_disposed", true)
		return self
	end
	local ids
	if class.kind == "window" then
		ids = collect_window_subtree(raw, id, nil)
	else
		ids = collect_widget_subtree(raw, id, nil)
	end
	fn(id)
	set_internal(self, "_disposed", true)
	prune_ids(app, ids)
	return self
end

function M.check(object)
	local app = get_internal(object, "_app")
	if not app then return end
	local class = get_internal(object, "_class")
	local id = get_internal(object, "_id")
	local epoch = get_internal(object, "_epoch")
	-- Per-access checks stay local: the Phase 0 session epoch and the
	-- wrapper's disposed flag. Native-only destruction is reconciled by the
	-- typed prune helpers or the App:step fallback sweep.
	if get_internal(object, "_disposed") or app._closed or app._epoch == 0
			or epoch ~= app._epoch then
		error(("%s %s is gone"):format(class.name, tostring(id)), 3)
	end
end

local function compile_property(raw, name, class, spec)
	local get_spec = spec.get and as_spec(spec.get)
	local set_spec = spec.set and as_spec(spec.set)
	local kind = spec.kind
	local what = ("%s.%s"):format(class.name, name)

	if kind == "any" then
		error(("%s: property kind 'any' is not supported"):format(what), 2)
	end
	if kind ~= nil and kind ~= "table" and not is_convert_kind(kind) then
		error(("%s: unknown property kind %s"):format(what, tostring(kind)), 2)
	end

	if spec.unsupported then
		local function fail(self)
			M.check(self)
			error(("%s is not supported on %s"):format(what, class.name), 2)
		end
		return { get = fail, set = fail, kind = kind }
	end

	local generic_get = get_spec and not get_spec.special and not get_spec.out
	local generic_set = set_spec and not set_spec.special
	if generic_get and not is_convert_kind(kind) then
		error(("%s: getter needs a valid kind, got %s"):format(what, tostring(kind)), 2)
	end
	if generic_set and not is_convert_kind(kind) then
		error(("%s: setter needs a valid kind, got %s"):format(what, tostring(kind)), 2)
	end
	local convert_kind = spec.id and "id" or kind

	local get
	if get_spec then
		if get_spec.special then
			local special = assert(M.specials[get_spec.special], "no special " .. get_spec.special)
			get = function(self, ...)
				local given = select("#", ...)
				if given ~= 0 then
					error(("%s getter expects no arguments, got %d"):format(what, given), 2)
				end
				M.check(self)
				return special(self, nil, false)
			end
		elseif get_spec.out then
			local fn = assert(raw[get_spec.fn], "no C function " .. tostring(get_spec.fn))
			local scalars = get_spec.out
			local names = get_spec.names or {}
			local count = #scalars
			if count == 0 then
				error(("%s: out getter needs at least one output"):format(what), 2)
			end
			local ctypes = {}
			for index = 1, count do ctypes[index] = scalars[index] .. "[1]" end
			local out_kinds = get_spec.out_kinds
			if out_kinds == nil then
				out_kinds = {}
				for index = 1, count do
					out_kinds[index] = (scalars[index] == "float"
						or scalars[index] == "double") and "number" or "int"
				end
			elseif type(out_kinds) ~= "table" or #out_kinds ~= count then
				error(("%s: out_kinds must be a list matching out fields"):format(what), 2)
			else
				for index = 1, count do
					if not is_convert_kind(out_kinds[index]) then
						error(("%s: out_kinds[%d] has unknown kind %s"):format(
							what, index, tostring(out_kinds[index])), 2)
					end
				end
			end
			local out_result = get_spec.out_result
			if out_result ~= nil and (type(out_result) ~= "string" or out_result == "") then
				error(("%s: out_result must be a field name"):format(what), 2)
			end
			get = function(self, ...)
				local given = select("#", ...)
				if given ~= 0 then
					error(("%s getter expects no arguments, got %d"):format(what, given), 2)
				end
				M.check(self)
				local buffers = {}
				for index = 1, count do buffers[index] = ffi.new(ctypes[index]) end
				local call_result = fn(get_internal(self, "_id"),
					unpack(buffers, 1, count))
				local result = {}
				for index = 1, count do
					local field = names[index]
					local field_what = field
						and (what .. "." .. field)
						or ("%s[%d]"):format(what, index)
					local value = convert_from(raw, out_kinds[index],
						buffers[index][0], field_what)
					result[index] = value
					if field then result[field] = value end
				end
				if out_result then
					result[out_result] = native_bool(call_result, what, "call")
				end
				return result
			end
		else
			local fn = assert(raw[get_spec.fn], "no C function " .. tostring(get_spec.fn))
			local empty_count_fn = get_spec.empty_count_fn
			local count_fn
			if empty_count_fn ~= nil then
				if type(empty_count_fn) ~= "string" or empty_count_fn == "" then
					error(("%s: empty_count_fn must be a C function name"):format(what), 2)
				end
				count_fn = assert(raw[empty_count_fn],
					"no C function " .. empty_count_fn)
			end
			get = function(self, ...)
				local given = select("#", ...)
				if given ~= 0 then
					error(("%s getter expects no arguments, got %d"):format(what, given), 2)
				end
				M.check(self)
				local id = get_internal(self, "_id")
				if count_fn then
					local count = native_integer(count_fn(id), what, "call")
					if count <= 0 then return nil end
				end
				return convert_from(raw, convert_kind, fn(id), what)
			end
		end
	else
		get = function()
			error(("%s is write-only"):format(what), 2)
		end
	end

	local set
	if set_spec then
		if set_spec.special then
			local special = assert(M.specials[set_spec.special], "no special " .. set_spec.special)
			set = function(self, ...)
				local given = select("#", ...)
				if given ~= 1 then
					error(("%s setter expects 1 argument, got %d"):format(what, given), 2)
				end
				local value = select(1, ...)
				M.check(self)
				return special(self, value, true)
			end
		else
			local fn = assert(raw[set_spec.fn], "no C function " .. tostring(set_spec.fn))
			set = function(self, ...)
				local given = select("#", ...)
				if given ~= 1 then
					error(("%s setter expects 1 argument, got %d"):format(what, given), 2)
				end
				local value = select(1, ...)
				local app = get_internal(self, "_app")
				local converted = convert_to(raw, convert_kind, value, what, kind == "string", app)
				M.check(self)
				return fn(get_internal(self, "_id"), converted)
			end
		end
	else
		set = function()
			error(("%s is read-only"):format(what), 2)
		end
	end

	return { get = get, set = set, kind = kind }
end

local function compile_method(raw, class, name, spec)
	local what = ("%s:%s"):format(class.name, name)
	if spec.unsupported then
		return function(self)
			M.check(self)
			error(("%s is not supported on %s"):format(what, class.name), 2)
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
	local args = spec.args or {}
	for index, kind in ipairs(args) do
		if not is_convert_kind(kind) then
			error(("%s argument %d has unknown kind %s"):format(what, index, tostring(kind)), 2)
		end
	end
	local id_args = {}
	for _, position in ipairs(spec.id_args or {}) do
		if type(position) ~= "number" or position % 1 ~= 0
				or position < 1 or position > #args or args[position] ~= "index" then
			error(("%s has invalid id_args entry %s"):format(what, tostring(position)), 2)
		end
		id_args[position] = true
	end
	local returns = spec.returns
	if returns ~= nil and returns ~= "widget" and not is_convert_kind(returns) then
		error(("%s has unknown return kind %s"):format(what, tostring(returns)), 2)
	end
	if spec.id_return and returns ~= "index" then
		error(("%s has id_return without an index return"):format(what), 2)
	end
	local return_kind = spec.id_return and "id" or returns
	local arg_count = #args
	if name == "destroy" then
		return function(self, ...)
			local given = select("#", ...)
			if given ~= arg_count then
				error(("%s expects %d argument%s, got %d"):format(
					what, arg_count, arg_count == 1 and "" or "s", given), 2)
			end
			if arg_count > 0 then
				local app = get_internal(self, "_app")
				for index, kind in ipairs(args) do
					convert_to(raw, id_args[index] and "id" or kind,
						select(index, ...), what .. " argument " .. index, false, app)
				end
			end
			return destroy_object(self, raw, fn)
		end
	end
	return function(self, ...)
		local given = select("#", ...)
		if given ~= arg_count then
			error(("%s expects %d argument%s, got %d"):format(
				what, arg_count, arg_count == 1 and "" or "s", given), 2)
		end
		local app = get_internal(self, "_app")
		local converted = {}
		for index, kind in ipairs(args) do
			converted[index] = convert_to(raw, id_args[index] and "id" or kind,
				select(index, ...), what .. " argument " .. index, false, app)
		end
		M.check(self)
		local id = get_internal(self, "_id")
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
		local result = fn(id, unpack(converted, 1, arg_count))
		if prune_after and app then
			local alive
			if target_window then
				alive = raw.Rwindow_is_valid(target_id) ~= 0
			else
				alive = raw.Rwidget_is_valid(target_id) ~= 0
			end
			if not alive then prune_ids(app, prune_after) end
		end
		if returns == "widget" then
			if result == nil or result == 0 or result == raw.R_INVALID_ID then return nil end
			if app and app.wrap then return app:wrap(result) end
			return nil
		elseif return_kind then
			return convert_from(raw, return_kind, result, what)
		end
		return result
	end
end

local function event_failure_value(spec)
	local returns = spec.returns
	if returns == "close" or returns == "accept" or returns == "color" then
		return 0
	end
	return nil
end

local function report_event_error(app, detail)
	local report_ok, report_err = pcall(function()
		if app._report_lua_error then
			app:_report_lua_error(detail)
		else
			io.stderr:write("[raven] lua error: ", tostring(detail), "\n")
		end
	end)
	if not report_ok then
		io.stderr:write("[raven] error handler failed: ", tostring(report_err), "\n")
	end
end

local function marshal_event_return(raw, app, spec, args, received, result, state)
	local returns = spec.returns
	if returns == "close" or returns == "accept" then
		-- Only an explicit true allows/accepts; false, nil, other values and
		-- handler failures keep the default 0.
		return result == true and 1 or 0
	elseif returns == "color" then
		if result == nil or result == false then return 0 end
		if type(result) ~= "table" then
			error("color callback expects { r, g, b, a } or nil/false", 2)
		end
		local outputs = spec.color_outputs or { "r", "g", "b", "a" }
		local color = {}
		for index = 1, #outputs do
			local name = outputs[index]
			local value = result[name]
			if value == nil then value = result[index] end
			if type(value) ~= "number" or not is_finite_number(value) then
				error(("color callback expects a finite number for '%s'")
					:format(name), 2)
			end
			if value < 0 or value > 1 then
				error(("color callback expects '%s' within 0..1, got %s")
					:format(name, tostring(value)), 2)
			end
			color[index] = value
		end
		local offset = #args
		for index = 1, #outputs do
			local pointer = received[offset + index]
			if pointer == nil then
				error("color callback is missing its output pointer", 2)
			end
		end
		for index = 1, #outputs do
			local pointer = received[offset + index]
			pointer[0] = color[index]
		end
		return 1
	elseif returns == "string" then
		if result == nil then return nil end
		if type(result) ~= "string" then
			error("string callback expects a string or nil", 2)
		end
		local buffer = ffi.new("char[?]", #result + 1)
		ffi.copy(buffer, result, #result)
		if state then state.buffer = buffer end
		return ffi.cast("const char*", buffer)
	elseif returns == "widget" then
		if result == nil then return nil end
		if type(result) == "table" then result = get_internal(result, "_id") end
		return result
	end
	return result
end

local EVENT_RETURNS = {
	close = true, accept = true, color = true, string = true, widget = true,
}

local function validate_event_descriptor(class, method, spec)
	local returns = spec.returns
	if returns ~= nil and not EVENT_RETURNS[returns] then
		if returns == "allow_close" then
			error(("%s:%s uses removed return descriptor 'allow_close'; "
				.. "use 'close' or 'accept'"):format(class.name, method), 2)
		end
		error(("%s:%s has unknown return descriptor %s")
			:format(class.name, method, tostring(returns)), 2)
	end
	if spec.color_outputs ~= nil then
		if returns ~= "color" then
			error(("%s:%s has color_outputs without the color return descriptor")
				:format(class.name, method), 2)
		end
		local outputs = spec.color_outputs
		if type(outputs) ~= "table" then
			error(("%s:%s color_outputs must be a list of field names")
				:format(class.name, method), 2)
		end
		local count = #outputs
		if count == 0 then
			error(("%s:%s color_outputs must name at least one output")
				:format(class.name, method), 2)
		end
		local seen = {}
		for index = 1, count do
			local name = outputs[index]
			if type(name) ~= "string" or name == "" then
				error(("%s:%s color_outputs[%d] must be a non-empty string")
					:format(class.name, method, index), 2)
			end
			if seen[name] then
				error(("%s:%s color_outputs repeats %s")
					:format(class.name, method, name), 2)
			end
			seen[name] = true
		end
		for key in pairs(outputs) do
			if type(key) ~= "number" or key % 1 ~= 0
					or key < 1 or key > count then
				error(("%s:%s color_outputs must be a list of field names")
					:format(class.name, method), 2)
			end
		end
	end
end

local function compile_event(raw, class, name, spec)
	local fn = assert(raw[spec.fn], "no C function " .. tostring(spec.fn))
	local args = spec.args or {}
	local method = spec.method or ("on_" .. name)
	for index, kind in ipairs(args) do
		if not is_convert_kind(kind) then
			error(("%s:%s event argument %d has unknown kind %s")
				:format(class.name, method, index, tostring(kind)), 2)
		end
	end
	local id_args = {}
	for _, position in ipairs(spec.id_args or {}) do
		if type(position) ~= "number" or position % 1 ~= 0
				or position < 1 or position > #args or args[position] ~= "index" then
			error(("%s:%s has invalid id_args entry %s")
				:format(class.name, method, tostring(position)), 2)
		end
		id_args[position] = true
	end
	validate_event_descriptor(class, method, spec)

	return method, function(self, handler)
		if handler ~= nil and type(handler) ~= "function" then
			error(("%s:%s expects a function or nil"):format(class.name, method), 2)
		end
		M.check(self)
		local app = get_internal(self, "_app")
		if not app then error("events need an App", 2) end
		M.assert_ui_thread(app, class.name .. ":" .. method)
		local id = get_internal(self, "_id")
		local registry = app._callbacks[id]

		if handler == nil then
			fn(id, nil, nil)
			local previous
			if registry then
				previous = registry[name]
				registry[name] = nil
				if next(registry) == nil then app._callbacks[id] = nil end
			end
			if previous then
				if previous.buffer then previous.buffer = nil end
				if previous.callback and app._release then app:_release(previous.callback) end
			end
			return self
		end

		local argc = #args
		local state = { callback = nil, handler = handler, buffer = nil }
		local trampoline = function(widget_id, ...)
			if app._closed or app._pending_shutdown then
				return event_failure_value(spec)
			end
			local received = { ... }
			M.enter_callback()
			local ok, returned = xpcall(function()
				if spec.returns == "string" and state.buffer then
					state.buffer = nil
				end
				local widget = app.wrap and app:wrap(widget_id) or widget_id
				local callback_args = {}
				for index = 1, argc do
					local kind = id_args[index] and "id" or args[index]
					callback_args[index] = convert_event(
						raw, app, kind, received[index],
						class.name .. ":" .. method .. " argument " .. index)
				end
				local inner_ok, result
				if argc == 0 then
					inner_ok, result = xpcall(function()
						return handler(widget)
					end, debug.traceback)
				else
					inner_ok, result = xpcall(function()
						return handler(widget, unpack(callback_args))
					end, debug.traceback)
				end
				if not inner_ok then
					report_event_error(app, result)
					return event_failure_value(spec)
				end
				return marshal_event_return(
					raw, app, spec, args, received, result, state)
			end, debug.traceback)
			if not ok then
				report_event_error(app, returned)
				returned = event_failure_value(spec)
			end
			M.leave_callback()
			return returned
		end
		off(trampoline)
		local callback = ffi.cast(spec.ctype, trampoline)
		local previous = registry and registry[name]
		fn(id, callback, nil)
		state.callback = callback
		if not registry then
			registry = {}
			app._callbacks[id] = registry
		end
		registry[name] = state
		if previous then
			if previous.buffer then previous.buffer = nil end
			if previous.callback and app._release then app:_release(previous.callback) end
		end
		return self
	end
end

-- Events whose native callbacks run on the render thread (or another worker):
-- the Lua state and App tables are single-threaded, so these stay raw-only.
-- The generator does not emit them as class events; the runtime still exposes
-- an explicit rejecting method for discoverability.
local RAW_ONLY_EVENTS = {
	Viewport = {
		draw = { fn = "Rviewport_set_draw_callback", reason = "render-thread" },
	},
	Custom = {
		paint = {
			fn = "Rcustom_set_paint_callback",
			reason = "raw-painter-pointer",
		},
		measure = {
			fn = "Rcustom_set_measure_callback",
			reason = "raw-output-pointer",
		},
	},
}

local function build_class_index(class)
	local getters = {}
	local setters = {}
	for key, property in pairs(class.properties) do
		getters[key] = property.get
		setters[key] = property.set
	end
	class.getters = getters
	class.setters = setters
	class.aliases = {}
end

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
	for key, raw_only in pairs(raw_only_events or {}) do
		local method_name = "on_" .. key
		class.methods[method_name] = function(self)
			M.check(self)
			error(("%s:%s is a %s callback and is raw-only; use raven.raw.%s directly")
				:format(name, method_name, raw_only.reason, raw_only.fn), 2)
		end
	end
	for key, event in pairs(spec.events or {}) do
		local method_name = event.method or ("on_" .. key)
		if raw_only_events and raw_only_events[key] then
			-- The generator omits raw-only events, but keep rejecting if a
			-- future spec accidentally reintroduces one.
		else
			class.events[key] = event
			local compiled_name, method = compile_event(raw, class, key, event)
			class.methods[compiled_name] = method
		end
	end

	if type(class.widget_type) == "string" then
		class.widget_type = raw[class.widget_type]
	end
	-- Cache the compiled getter/setter/method closures so property and method
	-- access does not normalize the key with gsub on every read or write.
	build_class_index(class)

	classes[name] = class
	return class
end

function M.build(specs, raw)
	local classes = { _specs = specs, _raw = raw, _by_type = {} }
	-- Base and mixin classes (no concrete widget type) are cheap and always needed.
	for name, spec in pairs(specs) do
		if spec.widget_type == nil then
			build_one(specs, raw, classes, name, {})
		end
	end
	-- Concrete widgets are built on first use by class_for, not up front.
	local by_widget_type = {}
	for name, spec in pairs(specs) do
		local widget_type = spec.widget_type
		if widget_type ~= nil then
			if type(widget_type) == "string" then widget_type = raw[widget_type] end
			if widget_type ~= nil then
				local numeric = tonumber(widget_type)
				local previous = by_widget_type[numeric]
				if previous then
					error(("duplicate widget_type %s for classes %s and %s")
						:format(tostring(numeric), previous, tostring(name)), 2)
				end
				by_widget_type[numeric] = tostring(name)
				classes._by_type[numeric] = name
			end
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
	end
	return class
end

local function alias_name(class, key)
	if type(key) ~= "string" or not key:find("-", 1, true) then return nil end
	local cached = class.aliases[key]
	if cached then return cached end
	local normalized = key:gsub("%-", "_")
	if class.getters[normalized] or class.setters[normalized]
			or class.methods[normalized] then
		class.aliases[key] = normalized
		return normalized
	end
	return nil
end

local object_mt = {
	__index = function(self, key)
		local class = get_internal(self, "_class")
		if type(key) == "string" and key:sub(1, 1) == "_" then
			if INTERNAL_KEYS[key] then return get_internal(self, key) end
			error(("%s has no property or method '%s'")
				:format(class and class.name or "object", key), 2)
		end
		local getter = class.getters[key]
		if getter then return getter(self) end
		local method = class.methods[key]
		if method then return method end
		local alias = alias_name(class, key)
		if alias then
			getter = class.getters[alias]
			if getter then return getter(self) end
			method = class.methods[alias]
			if method then return method end
		end
		error(("%s has no property or method '%s'"):format(class.name, tostring(key)), 2)
	end,
	__newindex = function(self, key, value)
		local class = get_internal(self, "_class")
		if type(key) == "string" and key:sub(1, 1) == "_" then
			error(("%s: field '%s' is internal and cannot be assigned")
				:format(class and class.name or "object", key), 2)
		end
		local setter = class.setters[key]
		if not setter then
			local alias = alias_name(class, key)
			if alias then setter = class.setters[alias] end
		end
		if not setter then
			error(("%s has no property '%s'"):format(class.name, tostring(key)), 2)
		end
		setter(self, value)
	end,
	__tostring = function(self)
		return ("%s(%s)"):format(get_internal(self, "_class").name, tostring(get_internal(self, "_id")))
	end,
	__eq = function(a, b)
		return get_internal(a, "_app") == get_internal(b, "_app")
			and get_internal(a, "_disposed") == get_internal(b, "_disposed")
			and get_internal(a, "_epoch") == get_internal(b, "_epoch")
			and get_internal(a, "_id") == get_internal(b, "_id")
			and get_internal(a, "_class") == get_internal(b, "_class")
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
	local object = setmetatable({}, object_mt)
	object_states[object] = {
		_app = app,
		_id = id,
		_class = class,
		_epoch = epoch,
	}
	return object
end

local function app_of(object)
	return get_internal(object, "_app")
end

local function special_index(value, what)
	return positive_integer(value, what) - 1
end

M.specials.id = function(self)
	return get_internal(self, "_id")
end

M.specials.type = function(self)
	local class = get_internal(self, "_class")
	if class.type_name then return class.type_name end
	local raw = app_of(self)._raw
	local widget_type = tonumber(raw.Rwidget_get_type(get_internal(self, "_id")))
	return raw.enums.RWidgetType.names[widget_type] or tostring(widget_type)
end

M.specials.parent = function(self)
	local class = get_internal(self, "_class")
	if class.kind == "window" then return nil end
	local app = app_of(self)
	local raw = app._raw
	local parent = raw.Rwidget_get_parent(get_internal(self, "_id"))
	if parent == 0 or parent == raw.R_INVALID_ID then return nil end
	return app:wrap(parent)
end

M.specials.window = function(self)
	local class = get_internal(self, "_class")
	if class.kind == "window" then return self end
	local app = app_of(self)
	return app:wrap(app._raw.Rwidget_get_window(get_internal(self, "_id")))
end

M.specials.find = function(self, name)
	local app = app_of(self)
	local raw = app._raw
	local found = raw.Rwidget_find(get_internal(self, "_id"), name)
	if found == 0 or found == raw.R_INVALID_ID then return nil end
	return app:wrap(found)
end

M.specials.children = function(self)
	local app = app_of(self)
	local raw = app._raw
	local id = get_internal(self, "_id")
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
	if get_internal(self, "_disposed") or not app or app._closed or app._epoch == 0
			or get_internal(self, "_epoch") ~= app._epoch then
		return false
	end
	if not is_valid(app._raw, get_internal(self, "_class"), get_internal(self, "_id")) then
		-- The explicit validity query noticed native destruction; keep later
		-- per-access checks local by retiring this wrapper now.
		set_internal(self, "_disposed", true)
		local id = get_internal(self, "_id")
		if app._wrappers and app._wrappers[id] == self then app._wrappers[id] = nil end
		return false
	end
	return true
end

M.specials.rect = function(self)
	local raw = app_of(self)._raw
	local buf = ffi.new("float[4]")
	raw.Rwidget_get_rect(get_internal(self, "_id"), buf, buf + 1, buf + 2, buf + 3)
	return {
		x = buf[0], y = buf[1], width = buf[2], height = buf[3],
		buf[0], buf[1], buf[2], buf[3],
	}
end

M.specials.desired_size = function(self)
	local raw = app_of(self)._raw
	local buf = ffi.new("float[2]")
	raw.Rwidget_get_desired_size(get_internal(self, "_id"), buf, buf + 1)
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
	raw.Rslot_set_padding(get_internal(self, "_id"), left, top, right, bottom)
end

M.specials.set_grid = function(self, column, row, column_span, row_span)
	local raw = app_of(self)._raw
	local id = get_internal(self, "_id")
	raw.Rslot_set_grid(id, column or 0, row or 0)
	if column_span or row_span then
		raw.Rslot_set_grid_span(id, column_span or 1, row_span or 1)
	end
end

M.specials.window_size = function(self, value, is_set)
	local raw = app_of(self)._raw
	local id = get_internal(self, "_id")
	if not is_set then
		local buf = ffi.new("int[2]")
		raw.Rwindow_get_size(id, buf, buf + 1)
		return { width = buf[0], height = buf[1], buf[0], buf[1] }
	end
	if type(value) ~= "table" then error("size expects { width, height }", 2) end
	local width = value.width or value[1] or value.w
	local height = value.height or value[2] or value.h
	if not width or not height then error("size expects { width, height }", 2) end
	if width <= 0 or height <= 0 then error("size must be positive", 2) end
	raw.Rwindow_set_size(id, width, height)
end

M.specials.window_position = function(self, value, is_set)
	local raw = app_of(self)._raw
	local id = get_internal(self, "_id")
	if not is_set then
		local buf = ffi.new("int[2]")
		raw.Rwindow_get_position(id, buf, buf + 1)
		return { x = buf[0], y = buf[1], buf[0], buf[1] }
	end
	if type(value) ~= "table" then error("position expects { x, y }", 2) end
	local x = value.x or value[1]
	local y = value.y or value[2]
	if not x or not y then error("position expects { x, y }", 2) end
	raw.Rwindow_set_position(id, x, y)
end

M.specials.window_theme = function(self, value, is_set)
	local raw = app_of(self)._raw
	local id = get_internal(self, "_id")
	if not is_set then return values.text(raw.Rwindow_get_theme(id)) end
	if type(value) ~= "string" then error("theme expects a string", 2) end
	if raw.Rwindow_set_theme(id, value) == 0 then
		error("unknown theme '" .. tostring(value) .. "'", 2)
	end
end

M.specials.window_opacity = function(self, value, is_set)
	local raw = app_of(self)._raw
	local id = get_internal(self, "_id")
	if not is_set then return tonumber(raw.Rwindow_get_opacity(id)) end
	if not is_finite_number(value) then error("opacity expects a number", 2) end
	if raw.Rwindow_set_opacity(id, value) == 0 then
		error("this window cannot be transparent", 2)
	end
end

M.specials.window_topmost = function(self, value)
	local raw = app_of(self)._raw
	local value_type = type(value)
	if value_type ~= "boolean" and value ~= nil
			and not (value_type == "number" and (value == 0 or value == 1)) then
		error(("topmost expects a boolean or 0/1, got %s"):format(describe(value)), 2)
	end
	local enabled = (value == true or value == 1) and 1 or 0
	if raw.Rwindow_set_topmost(get_internal(self, "_id"), enabled) == 0 then
		error("this window cannot stay on top", 2)
	end
end

M.specials.window_backdrop = function(self, value, is_set)
	local app = app_of(self)
	local raw = app._raw
	local id = get_internal(self, "_id")
	if not is_set then
		return convert_from(raw, "enum:RBackdrop",
			raw.Rwindow_get_backdrop(id), "Window.backdrop")
	end
	local backdrop = convert_to(raw, "enum:RBackdrop", value,
		"Window.backdrop", false, app)
	if raw.Rwindow_set_backdrop(id, backdrop) == 0 then
		error("this window cannot use backdrop '" .. tostring(value) .. "'", 2)
	end
end

M.specials.window_content = function(self, value, is_set)
	local app = app_of(self)
	local raw = app._raw
	local id = get_internal(self, "_id")
	if not is_set then
		return app:wrap(raw.Rwindow_get_content(id))
	end
	local child
	if value == nil then
		child = raw.R_INVALID_ID
	else
		local value_class = type(value) == "table"
			and get_internal(value, "_class") or nil
		if value_class ~= nil and value_class.kind == "tree_item" then
			error("window content must be a valid widget of this App session or nil, not a TreeItem", 2)
		end
		if type(value) ~= "table"
				or get_internal(value, "_app") ~= app
				or get_internal(value, "_epoch") ~= app._epoch
				or app._closed
				or app._epoch == 0
				or get_internal(value, "_disposed")
				or value_class == nil
				or value_class.kind ~= nil then
			error("window content must be a valid widget of this App session or nil", 2)
		end
		child = get_internal(value, "_id")
		if child == nil or child == 0 or child == raw.R_INVALID_ID
				or not is_valid(raw, value_class, child) then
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
	local id = get_internal(self, "_id")
	if not is_set then
		local buf = ffi.new("float[3]")
		raw.Rslider_get_range(id, buf, buf + 1, buf + 2)
		return {
			min = buf[0], max = buf[1], step = buf[2],
			buf[0], buf[1], buf[2],
		}
	end
	if type(value) ~= "table" then error("range expects { min, max, step? }", 2) end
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
	if type(value) ~= "table" then error("items expects a table of strings", 2) end
	clear(id)
	for index = 1, #value do
		if type(value[index]) ~= "string" then
			error(("items[%d] expects a string, got %s"):format(index, describe(value[index])), 2)
		end
		add(id, value[index])
	end
end

M.specials.combo_items = function(self, value, is_set)
	local raw = app_of(self)._raw
	local id = get_internal(self, "_id")
	if not is_set then
		return items_get(raw, raw.Rcombo_box_get_item_count(id), raw.Rcombo_box_get_item_text, id)
	end
	items_set(raw, raw.Rcombo_box_clear_items, raw.Rcombo_box_add_item, id, value)
end

M.specials.combo_selected = function(self, value, is_set)
	local raw = app_of(self)._raw
	local id = get_internal(self, "_id")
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
	local index = special_index(value, "ComboBox.selected")
	if index >= count then
		error(("selected out of range 1..%d"):format(count), 2)
	end
	raw.Rcombo_box_set_selected(id, index)
end

M.specials.combo_add_item = function(self, text)
	local raw = app_of(self)._raw
	if type(text) ~= "string" then error("ComboBox:add_item expects a string", 2) end
	local index = raw.Rcombo_box_add_item(get_internal(self, "_id"), text)
	if index < 0 then error("cannot add the item", 2) end
	return index + 1
end

M.specials.combo_clear_items = function(self)
	app_of(self)._raw.Rcombo_box_clear_items(get_internal(self, "_id"))
end

M.specials.combo_item = function(self, index)
	local raw = app_of(self)._raw
	local count = raw.Rcombo_box_get_item_count(get_internal(self, "_id"))
	local raw_index = special_index(index, "ComboBox:item")
	if raw_index >= count then
		error(("item index out of range 1..%d"):format(count), 2)
	end
	return values.text(raw.Rcombo_box_get_item_text(get_internal(self, "_id"), raw_index))
end

M.specials.list_items = function(self, value, is_set)
	local raw = app_of(self)._raw
	local id = get_internal(self, "_id")
	if not is_set then
		return items_get(raw, raw.Rlist_view_get_item_count(id), raw.Rlist_view_get_item_text, id)
	end
	items_set(raw, raw.Rlist_view_clear_items, raw.Rlist_view_add_item, id, value)
end

M.specials.list_selected = function(self, value, is_set)
	local raw = app_of(self)._raw
	local id = get_internal(self, "_id")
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
	local index = special_index(value, "ListView.selected")
	if index >= count then
		error(("selected out of range 1..%d"):format(count), 2)
	end
	raw.Rlist_view_set_selected(id, index)
end

M.specials.list_add_item = function(self, text)
	local raw = app_of(self)._raw
	if type(text) ~= "string" then error("ListView:add_item expects a string", 2) end
	local index = raw.Rlist_view_add_item(get_internal(self, "_id"), text)
	if index < 0 then error("cannot add the item", 2) end
	return index + 1
end

M.specials.list_remove_item = function(self, index)
	local raw = app_of(self)._raw
	local id = get_internal(self, "_id")
	local count = raw.Rlist_view_get_item_count(id)
	local raw_index = special_index(index, "ListView:remove_item")
	if raw_index >= count then
		error(("item index out of range 1..%d"):format(count), 2)
	end
	raw.Rlist_view_remove_item(id, raw_index)
end

M.specials.list_clear_items = function(self)
	app_of(self)._raw.Rlist_view_clear_items(get_internal(self, "_id"))
end

M.specials.list_scroll_to_item = function(self, index)
	local raw = app_of(self)._raw
	local id = get_internal(self, "_id")
	local count = raw.Rlist_view_get_item_count(id)
	local raw_index = special_index(index, "ListView:scroll_to_item")
	if raw_index >= count then
		error(("item index out of range 1..%d"):format(count), 2)
	end
	raw.Rlist_view_scroll_to_item(id, raw_index)
end

M.specials.list_item = function(self, index)
	local raw = app_of(self)._raw
	local count = raw.Rlist_view_get_item_count(get_internal(self, "_id"))
	local raw_index = special_index(index, "ListView:item")
	if raw_index >= count then
		error(("item index out of range 1..%d"):format(count), 2)
	end
	return values.text(raw.Rlist_view_get_item_text(get_internal(self, "_id"), raw_index))
end

function M.wrap(app, id)
	if id == nil or not app or app._closed or app._epoch == 0 then return nil end
	local raw = app._raw
	if id == 0 or id == raw.R_INVALID_ID then return nil end
	local cached = app._wrappers[id]
	if cached then
		if get_internal(cached, "_epoch") == app._epoch
				and is_valid(raw, get_internal(cached, "_class"), id) then
			return cached
		end
		set_internal(cached, "_disposed", true)
		app._wrappers[id] = nil
	end

	local classes = app._classes
	local class
	if raw.Rwidget_is_valid(id) ~= 0 then
		class = M.class_for(classes, tonumber(raw.Rwidget_get_type(id)))
	elseif raw.Rwindow_is_valid(id) ~= 0 then
		class = classes.Window
	elseif raw.Rtree_item_is_valid and raw.Rtree_item_is_valid(id) ~= 0 then
		class = classes.TreeItem
		if not class then
			class = {
				name = "TreeItem",
				kind = "tree_item",
				type_name = "tree_item",
				properties = {},
				methods = {},
				events = {},
				widget_type = nil,
			}
			classes.TreeItem = class
		end
	else
		return nil
	end

	local object = M.new_object(app, id, class)
	app._wrappers[id] = object
	return object
end

return M
