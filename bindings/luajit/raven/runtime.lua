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
			or kind == "widget" or kind == "tree_item" or kind == "window"
			or kind == "media_player" or kind == "tree_item_or_zero" then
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

local function convert_handle(value, expected, what, app, allow_zero)
	local desc, label
	if expected == "widget" then
		desc, label = "a widget object or raw widget id", "widget"
	elseif expected == "tree_item" then
		desc, label = "a TreeItem object or raw tree item id", "TreeItem"
	elseif expected == "media_player" then
		desc, label = "a MediaPlayer object or raw media player id", "MediaPlayer"
	else
		desc, label = "a Window object or raw window id", "Window"
	end
	if type(value) == "number" then
		local minimum = allow_zero and 0 or 1
		if not is_finite_number(value) or value % 1 ~= 0 or value < minimum then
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
				what, label), 3)
		end
		local value_app = get_internal(value, "_app")
		if app and value_app ~= app then
			error(("%s expects a %s from this App session"):format(
				what, label), 3)
		end
		if app and get_internal(value, "_epoch") ~= app._epoch then
			error(("%s expects a live %s from the current App session"):format(
				what, label), 3)
		end
		if expected == "widget" then
			if class.kind == "window" then
				error(what .. " expects a widget, got a Window", 3)
			elseif class.kind == "tree_item" then
				error(("%s expects a widget, got a TreeItem"):format(what), 3)
			elseif class.kind == "media_player" then
				error(("%s expects a widget, got a MediaPlayer"):format(what), 3)
			elseif class.kind ~= nil and class.kind ~= "widget" then
				error(("%s expects a widget, got %s"):format(what, class.name), 3)
			end
		elseif expected == "tree_item" then
			if class.kind ~= "tree_item" then
				error(("%s expects a TreeItem, got %s"):format(what, class.name), 3)
			end
		elseif expected == "media_player" then
			if class.kind ~= "media_player" then
				error(("%s expects a MediaPlayer, got %s"):format(what, class.name), 3)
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
	elseif kind == "widget" or kind == "tree_item" or kind == "window"
			or kind == "media_player" then
		if value == nil and allow_nil then
			return raw.R_INVALID_ID
		end
		return convert_handle(value, kind, what, app)
	elseif kind == "tree_item_or_zero" then
		if value == nil and allow_nil then
			return raw.R_INVALID_ID
		end
		return convert_handle(value, "tree_item", what, app, true)
	end
	error(("unknown value kind %s for %s"):format(tostring(kind), what), 3)
end

local function special_integer(value, what)
	if type(value) ~= "number" or not is_finite_number(value)
			or value % 1 ~= 0 then
		error(("%s expects a finite integer, got %s"):format(what, describe(value)), 3)
	end
	return value
end

local function special_nonnegative_integer(value, what)
	local number = special_integer(value, what)
	if number < 0 then
		error(("%s expects a non-negative integer, got %s"):format(what, describe(value)), 3)
	end
	return number
end

local function special_string(value, what)
	if type(value) ~= "string" then
		error(("%s expects a string, got %s"):format(what, describe(value)), 3)
	end
	return value
end

local function special_number(value, what)
	if not is_finite_number(value) then
		error(("%s expects a finite number, got %s"):format(what, describe(value)), 3)
	end
	return value
end

local function special_arity(what, given, minimum, maximum)
	if minimum == maximum then
		if given ~= minimum then
			error(("%s expects %d argument%s, got %d"):format(
				what, minimum, minimum == 1 and "" or "s", given), 3)
		end
	elseif given < minimum or given > maximum then
		error(("%s expects %d to %d arguments, got %d"):format(
			what, minimum, maximum, given), 3)
	end
end

-- Special methods are hand-written, but their public call boundaries still
-- validate argument count and types before touching a session or native state.
local function validate_special_method_args(name, what, ...)
	local given = select("#", ...)
	if name == "find" then
		special_arity(what, given, 1, 1)
		special_string(select(1, ...), what .. " argument 1")
	elseif name == "children" or name == "is_valid"
			or name == "combo_clear_items" or name == "list_clear_items" then
		special_arity(what, given, 0, 0)
	elseif name == "set_grid" then
		if given < 2 or given > 4 then
			error(("%s expects 2 to 4 arguments, got %d"):format(what, given), 3)
		end
		special_nonnegative_integer(select(1, ...), what .. " column")
		special_nonnegative_integer(select(2, ...), what .. " row")
		if given >= 3 then
			positive_integer(select(3, ...), what .. " column_span")
		end
		if given >= 4 then
			positive_integer(select(4, ...), what .. " row_span")
		end
	elseif name == "combo_add_item" or name == "list_add_item" then
		special_arity(what, given, 1, 1)
		special_string(select(1, ...), what .. " argument 1")
	elseif name == "combo_item" or name == "list_item"
			or name == "list_remove_item" or name == "list_scroll_to_item" then
		special_arity(what, given, 1, 1)
		positive_integer(select(1, ...), what .. " argument 1")
	end
	-- Unknown extension specials keep their historical call convention.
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
	elseif kind == "widget" or kind == "tree_item" or kind == "tree_item_or_zero"
			or kind == "window" or kind == "media_player" then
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
	elseif kind == "widget" or kind == "tree_item" or kind == "window"
			or kind == "media_player" then
		if not app or not app.wrap then return nil end
		local object = app:wrap(value)
		if object and kind ~= "widget" then
			local object_class = get_internal(object, "_class")
			local wanted = kind == "tree_item" and "tree_item"
				or kind == "window" and "window" or "media_player"
			if object_class == nil or object_class.kind ~= wanted then return nil end
		end
		return object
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
	elseif class.kind == "media_player" then
		return raw.Rmedia_player_is_valid ~= nil
			and raw.Rmedia_player_is_valid(id) ~= 0
	end
	return raw.Rwidget_is_valid(id) ~= 0
end

local function is_handle_valid(raw, id)
	return raw.Rwidget_is_valid(id) ~= 0 or raw.Rwindow_is_valid(id) ~= 0
		or (raw.Rtree_item_is_valid ~= nil and raw.Rtree_item_is_valid(id) ~= 0)
		or (raw.Rmedia_player_is_valid ~= nil
			and raw.Rmedia_player_is_valid(id) ~= 0)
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

local function handle_is_valid(app, id)
	local cached = app._wrappers[id]
	local raw = app._raw
	if cached then
		return is_valid(raw, get_internal(cached, "_class"), id)
	end
	return is_handle_valid(raw, id)
end

local function forget_player_owner(app, id)
	local by_player = app and app._player_views
	local by_view = app and app._player_owner_views
	if not by_player then return end
	local view_id = by_player[id]
	if view_id ~= nil then
		by_player[id] = nil
		if by_view then by_view[view_id] = nil end
	end
	local player_id = by_view and by_view[id]
	if player_id ~= nil then
		by_view[id] = nil
		by_player[player_id] = nil
	end
end

local function remember_video_view_player(raw, app, view_id)
	if not app or not app._player_views or not raw.Rvideo_view_get_player then return end
	if raw.Rwidget_is_valid and raw.Rwidget_is_valid(view_id) == 0 then return end
	local player_id = raw.Rvideo_view_get_player(view_id)
	if player_id == nil or player_id == 0 or player_id == raw.R_INVALID_ID then return end
	app._player_views[player_id] = view_id
	if app._player_owner_views then app._player_owner_views[view_id] = player_id end
end

local function forget_id(app, id)
	release_registry(app, id)
	local cached = app._wrappers[id]
	if cached then set_internal(cached, "_disposed", true) end
	app._wrappers[id] = nil
	forget_player_owner(app, id)
	local seen = app._seen_popups
	if seen then
		for window_id, entries in pairs(seen) do
			entries[id] = nil
			if next(entries) == nil then seen[window_id] = nil end
		end
		-- Once a window itself is gone its remembered popup ids are no longer
		-- useful, even for app-owned popups that outlive the window.
		if seen[id] ~= nil then seen[id] = nil end
	end
end

local function prune_seen_popup_window(app, window_id)
	local seen = app and app._seen_popups
	local remembered = seen and seen[window_id]
	if not remembered then return nil, false end
	local stale = {}
	for id in pairs(remembered) do
		if not handle_is_valid(app, id) then stale[#stale + 1] = id end
	end
	for index = 1, #stale do forget_id(app, stale[index]) end
	if next(remembered) == nil then
		seen[window_id] = nil
		return nil, true
	end
	return remembered, #stale > 0
end

-- Prune only handles whose native object is confirmed gone. A close callback
-- may move a widget or island to another window before returning; those
-- wrappers and their callback registrations must survive the snapshot prune.
local function prune_ids(app, ids)
	for id in pairs(ids) do
		if not handle_is_valid(app, id) then
			forget_id(app, id)
		end
	end
end

-- Snapshot the id and descendants before a native call destroys them. The
-- typed destroy/content/close hooks prune exactly these known ids afterwards;
-- there is no per-destroy sweep of every managed handle.
local function collect_tree_item_subtree(raw, id, out)
	out = out or {}
	if id == nil or id == 0 or id == raw.R_INVALID_ID or out[id] then
		return out
	end
	out[id] = true
	if not raw.Rtree_item_get_child_count or not raw.Rtree_item_get_child then
		return out
	end
	local count = raw.Rtree_item_get_child_count(id)
	for index = 0, count - 1 do
		collect_tree_item_subtree(raw, raw.Rtree_item_get_child(id, index), out)
	end
	return out
end

local function collect_tree_items_of_view(raw, id, out)
	out = out or {}
	if raw.Rtree_view_get_item_count and raw.Rtree_view_get_item then
		local count = raw.Rtree_view_get_item_count(id)
		for index = 0, count - 1 do
			collect_tree_item_subtree(raw, raw.Rtree_view_get_item(id, index), out)
		end
	end
	return out
end

local function collect_widget_subtree(raw, id, skip_id, out)
	out = out or {}
	if id == nil or id == 0 or id == raw.R_INVALID_ID or id == skip_id or out[id] then
		return out
	end
	out[id] = true
	local widget_type = raw.Rwidget_get_type and raw.Rwidget_get_type(id) or nil
	if raw.R_WIDGET_TREE_VIEW ~= nil and widget_type == raw.R_WIDGET_TREE_VIEW then
		collect_tree_items_of_view(raw, id, out)
	elseif raw.R_WIDGET_VIDEO_VIEW ~= nil and widget_type == raw.R_WIDGET_VIDEO_VIEW
			and raw.Rvideo_view_get_player then
		local player_id = raw.Rvideo_view_get_player(id)
		if player_id ~= nil and player_id ~= 0 and player_id ~= raw.R_INVALID_ID then
			out[player_id] = true
		end
	end
	local count = raw.Rwidget_get_child_count(id)
	for index = 0, count - 1 do
		collect_widget_subtree(raw, raw.Rwidget_get_child(id, index), skip_id, out)
	end
	return out
end

local function remember_popup_ids(app, window_id, ids)
	if not app or next(ids) == nil then return end
	local seen = app._seen_popups
	if not seen then
		seen = {}
		app._seen_popups = seen
	end
	local window_seen = seen[window_id]
	if not window_seen then
		window_seen = {}
		seen[window_id] = window_seen
	end
	for id in pairs(ids) do window_seen[id] = true end
end

local function collect_popups(raw, window_id, skip_id, out, app)
	out = out or {}
	local remembered = prune_seen_popup_window(app, window_id)
	if remembered then
		-- Internal popup widgets (date calendar, combo list, color panel) are
		-- childless and only appear in the window popup list while open. Keep
		-- every live popup subtree id seen for this window so a later owner
		-- destroy can still prune wrappers of closed internal popups. Stale ids
		-- are pruned as soon as they are observed again.
		for id in pairs(remembered) do
			if id ~= skip_id then out[id] = true end
		end
	end
	if raw.Rwindow_get_popup_count and raw.Rwindow_get_popup then
		local count = raw.Rwindow_get_popup_count(window_id)
		for index = 0, count - 1 do
			local popup = raw.Rwindow_get_popup(window_id, index)
			if popup ~= nil and popup ~= 0 and popup ~= raw.R_INVALID_ID
					and popup ~= skip_id then
				-- Collect each popup into a fresh set so remembered ids only
				-- include popups, not the caller's prefilled subtree ids.
				local subtree = collect_widget_subtree(raw, popup, skip_id, {})
				remember_popup_ids(app, window_id, subtree)
				for id in pairs(subtree) do out[id] = true end
			end
		end
	end
	return out
end

local function collect_popups_for_window(raw, window_id, skip_id, out, app)
	out = out or {}
	if window_id == nil or window_id == 0 or window_id == raw.R_INVALID_ID then
		return out
	end
	if raw.Rwindow_is_valid and raw.Rwindow_is_valid(window_id) == 0 then
		return out
	end
	return collect_popups(raw, window_id, skip_id, out, app)
end

local function collect_popups_for_widget(raw, widget_id, skip_id, out, app)
	out = out or {}
	if widget_id == nil or widget_id == 0 or widget_id == raw.R_INVALID_ID
			or not raw.Rwidget_get_window then
		return out
	end
	if raw.Rwidget_is_valid and raw.Rwidget_is_valid(widget_id) == 0 then
		return out
	end
	local window = raw.Rwidget_get_window(widget_id)
	return collect_popups_for_window(raw, window, skip_id, out, app)
end

local function collect_popups_for_media_player(raw, app, player_id, out)
	out = out or {}
	local view_id = app and app._player_views and app._player_views[player_id]
	if view_id ~= nil and raw.Rwidget_is_valid and raw.Rwidget_is_valid(view_id) ~= 0
			and raw.Rvideo_view_get_player
			and raw.Rvideo_view_get_player(view_id) == player_id then
		return collect_popups_for_widget(raw, view_id, nil, out, app)
	end
	return out
end

local function collect_popups_for_target(raw, class, id, out, extra_windows, app)
	out = out or {}
	if class.kind == "window" then
		collect_popups_for_window(raw, id, nil, out, app)
	elseif class.kind == "media_player" then
		collect_popups_for_media_player(raw, app, id, out)
	elseif class.kind == nil or class.kind == "widget" then
		collect_popups_for_widget(raw, id, nil, out, app)
	end
	for _, window_id in ipairs(extra_windows or {}) do
		collect_popups_for_window(raw, window_id, nil, out, app)
	end
	return out
end

local function collect_window_subtree(raw, app, id, skip_id, out)
	out = out or {}
	if id == nil or id == 0 or id == raw.R_INVALID_ID or id == skip_id or out[id] then
		return out
	end
	out[id] = true
	local content = raw.Rwindow_get_content(id)
	if content ~= nil and content ~= 0 and content ~= raw.R_INVALID_ID and content ~= skip_id then
		collect_widget_subtree(raw, content, skip_id, out)
	end
	if raw.Rwindow_get_island then
		local island = raw.Rwindow_get_island(id)
		if island ~= nil and island ~= 0 and island ~= raw.R_INVALID_ID and island ~= skip_id then
			collect_widget_subtree(raw, island, skip_id, out)
		end
	end
	collect_popups(raw, id, skip_id, out, app)
	-- Owned windows are tracked through their wrappers: Rwindow_set_owner is
	-- raw-only in the object model, so query each known window's native owner.
	if app and app._wrappers and raw.Rwindow_get_owner then
		local owned = {}
		for window_id, object in pairs(app._wrappers) do
			local owner_class = get_internal(object, "_class")
			if owner_class and owner_class.kind == "window" and window_id ~= id
					and not out[window_id]
					and not get_internal(object, "_disposed")
					and (not raw.Rwindow_is_valid or raw.Rwindow_is_valid(window_id) ~= 0) then
				local owner = raw.Rwindow_get_owner(window_id)
				if owner == id then owned[#owned + 1] = window_id end
			end
		end
		for index = 1, #owned do
			collect_window_subtree(raw, app, owned[index], skip_id, out)
		end
	end
	return out
end

-- Fallback sweep for native paths with no typed hook (an OS close dispatched
-- inside the frame loop, a widget destroyed by an event handler, ...). Typed
-- paths use the targeted snapshot/prune helpers above.
local function sweep_dead(app)
	if not app or app._closed or app._epoch == 0 then return false end
	local dead = {}
	for id in pairs(app._callbacks) do
		if not handle_is_valid(app, id) then dead[id] = true end
	end
	for id in pairs(app._wrappers) do
		if not handle_is_valid(app, id) then dead[id] = true end
	end
	for id in pairs(dead) do forget_id(app, id) end
	local changed = next(dead) ~= nil
	-- Ownership maps can outlive weak wrapper entries. Drop pairs whose
	-- VideoView or media-player native handle is gone.
	local owners = app._player_views
	if owners then
		local raw = app._raw
		local stale_players = {}
		for player_id, view_id in pairs(owners) do
			if (raw.Rmedia_player_is_valid
					and raw.Rmedia_player_is_valid(player_id) == 0)
					or (raw.Rwidget_is_valid
						and raw.Rwidget_is_valid(view_id) == 0) then
				stale_players[#stale_players + 1] = player_id
			end
		end
		for index = 1, #stale_players do
			forget_id(app, stale_players[index])
			changed = true
		end
	end
	local seen = app._seen_popups
	if seen then
		local window_ids = {}
		for window_id in pairs(seen) do window_ids[#window_ids + 1] = window_id end
		for index = 1, #window_ids do
			local _, seen_changed = prune_seen_popup_window(app, window_ids[index])
			changed = changed or seen_changed
		end
	end
	return changed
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
		M.assert_ui_thread(app, class.name .. ":destroy")
		local ids = collect_tree_item_subtree(raw, id)
		fn(id)
		if is_valid(raw, class, id) then return self end
		set_internal(self, "_disposed", true)
		prune_ids(app, ids)
		return self
	end
	if class.kind == "media_player" then
		if not is_valid(raw, class, id) then
			set_internal(self, "_disposed", true)
			if app._wrappers and app._wrappers[id] == self then app._wrappers[id] = nil end
			return self
		end
		M.assert_ui_thread(app, class.name .. ":destroy")
		fn(id)
		if is_valid(raw, class, id) then return self end
		prune_ids(app, { [id] = true })
		return self
	end
	if not is_valid(raw, class, id) then
		sweep_dead(app)
		set_internal(self, "_disposed", true)
		return self
	end
	M.assert_ui_thread(app, class.name .. ":destroy")
	local ids
	if class.kind == "window" then
		ids = collect_window_subtree(raw, app, id, nil)
	else
		ids = collect_widget_subtree(raw, id, nil)
		collect_popups_for_target(raw, class, id, ids, nil, app)
	end
	fn(id)
	-- Confirm native destruction before invalidating managed state; a refused
	-- destroy keeps the wrapper and its callbacks alive.
	if is_valid(raw, class, id) then return self end
	set_internal(self, "_disposed", true)
	if class.kind == "window" and app._seen_popups then
		app._seen_popups[id] = nil
	end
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

-- Methods, property setters and special methods that can synchronously close
-- popups or dialogs (including app-owned popups that stay alive): snapshot the
-- popup subtrees first, then prune only the handles confirmed gone after the
-- native call returns. Object-model entry points that reach popup closure in
-- Raven's C call graph are required to be covered by test_luajit.py; fn= hooks
-- read this table directly and specials call special_popup_call with the listed
-- name. Entries must have a live object-API hook path (dead entries fail the
-- audit). Raw-only popup closers not exposed by a typed hook (for example
-- Rdialog_close, Rpopup_close, Rwidget_remove_child, Rwidget_add_child,
-- Rwindow_set_island, Rwindow_set_picture_in_picture, Rwindow_clear_focus,
-- Rset_ui_scale) rely on the App step fallback sweep; this list is
-- illustrative rather than exhaustive.
local POPUP_SNAPSHOT_FUNCTIONS = {
	Rbutton_set_text = true,
	Rcarousel_next = true,
	Rcarousel_prev = true,
	Rcarousel_set_page = true,
	Rcolor_picker_set_compact = true,
	Rcolor_picker_set_popup = true,
	Rcombo_box_clear_items = true,
	Rcombo_box_set_open = true,
	Rdate_picker_set_open = true,
	Rdock_area_add_panel = true,
	Rdock_area_close_panel = true,
	Rdock_area_dock_panel = true,
	Rdock_area_float_panel = true,
	Rdock_area_hide_panel = true,
	Rdock_area_load_layout = true,
	Rdock_area_move_panel = true,
	Rdock_area_open_panel = true,
	Rdock_area_save_layout = true,
	Rdock_area_show_panel = true,
	Rexpander_set_expanded = true,
	Rfile_browser_select = true,
	Rfile_browser_set_directory = true,
	Risland_expand_for = true,
	Risland_set_expanded = true,
	Risland_set_notch = true,
	Rlabel_set_selectable = true,
	Rlist_view_scroll_to_item = true,
	Rmap_view_animate_to = true,
	Rmedia_player_close = true,
	Rmedia_player_load_file = true,
	Rmedia_player_load_url = true,
	Rmedia_player_pause = true,
	Rmedia_player_play = true,
	Rmedia_player_seek = true,
	Rmedia_player_set_muted = true,
	Rmedia_player_set_volume = true,
	Rmedia_player_stop = true,
	Rmenu_open = true,
	Rmermaid_view_save_png = true,
	Rnode_graph_clear = true,
	Rnode_graph_remove_node = true,
	Rnode_graph_set_node_content = true,
	Rscroll_box_scroll_to_end = true,
	Rscroll_box_set_offset = true,
	Rswitcher_set_index = true,
	Rtab_view_add_tab = true,
	Rtab_view_set_active = true,
	Rtab_view_show_tab = true,
	Rtable_clear_columns = true,
	Rtable_clear_rows = true,
	Rtable_edit_cell = true,
	Rtable_end_edit = true,
	Rtable_get_column_width = true,
	Rtable_remove_row = true,
	Rtable_scroll_to_row = true,
	Rtable_set_column_kind = true,
	Rtable_sort = true,
	Rtext_editor_add_cursor = true,
	Rtext_editor_add_next_occurrence = true,
	Rtext_editor_add_selection = true,
	Rtext_editor_find_next = true,
	Rtext_editor_find_previous = true,
	Rtext_editor_insert_text = true,
	Rtext_editor_redo = true,
	Rtext_editor_replace = true,
	Rtext_editor_replace_all = true,
	Rtext_editor_scroll_to_line = true,
	Rtext_editor_select_all_occurrences = true,
	Rtext_editor_select_match = true,
	Rtext_editor_set_completion = true,
	Rtext_editor_set_language = true,
	Rtext_editor_set_markdown = true,
	Rtext_editor_set_syntax = true,
	Rtext_editor_set_zoom = true,
	Rtext_editor_show_completions = true,
	Rtext_editor_show_find = true,
	Rtext_editor_undo = true,
	Rtimeline_clear = true,
	Rtoast_clear = true,
	Rtoast_hide = true,
	Rtoast_show = true,
	Rtoast_show_kind = true,
	Rviewport_set_native = true,
	Rwidget_focus = true,
	Rwidget_get_rect = true,
	Rwidget_set_enabled = true,
	Rwidget_set_visibility = true,
	Rwindow_close_popups = true,
	Rwindow_focus = true,
	Rwindow_hide = true,
	Rwindow_maximize = true,
	Rwindow_minimize = true,
	Rwindow_restore = true,
	Rwindow_set_size = true,
	Rwindow_show = true,
	Rdate_picker_set_selection = true,
	Rdate_picker_set_selection_mode = true,
	Rnode_graph_set_minimap = true,
	Rrich_text_editor_indent = true,
	Rrich_text_editor_insert_html = true,
	Rrich_text_editor_insert_markdown = true,
	Rrich_text_editor_insert_text = true,
	Rrich_text_editor_redo = true,
	Rrich_text_editor_select_all = true,
	Rrich_text_editor_set_block = true,
	Rrich_text_editor_set_html = true,
	Rrich_text_editor_set_link = true,
	Rrich_text_editor_set_markdown = true,
	Rrich_text_editor_set_selection = true,
	Rrich_text_editor_set_style = true,
	Rrich_text_editor_set_text = true,
	Rrich_text_editor_toggle_style = true,
	Rrich_text_editor_undo = true,
	Rtree_table_collapse_all = true,
	Rtree_table_expand_all = true,
	Rtree_table_move_node = true,
	Rtree_table_refresh = true,
	Rtree_table_remove_node = true,
	Rtree_table_reveal_node = true,
	Rtree_table_select_node = true,
	Rtree_table_set_expanded = true,
	Rvideo_view_load_file = true,
	Rvideo_view_load_url = true,
	Rvideo_view_set_autoplay = true,
	Rvideo_view_set_controls = true,
	Rvideo_view_set_fullscreen = true,
	Rvideo_view_set_fullscreen_callback = true,
}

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
				local result = fn(id)
				if convert_kind == "widget" or convert_kind == "tree_item"
						or convert_kind == "tree_item_or_zero"
						or convert_kind == "window"
						or convert_kind == "media_player" then
					if result == nil or result == 0 or result == raw.R_INVALID_ID then
						return nil
					end
					local app = get_internal(self, "_app")
					if not app or not app.wrap then return nil end
					local object = app:wrap(result)
					if not object then return nil end
					local object_class = get_internal(object, "_class")
					if (convert_kind == "tree_item"
							or convert_kind == "tree_item_or_zero")
							and object_class.kind ~= "tree_item" then
						return nil
					elseif convert_kind == "window" and object_class.kind ~= "window" then
						return nil
					elseif convert_kind == "media_player"
							and object_class.kind ~= "media_player" then
						return nil
					elseif convert_kind == "widget"
							and (object_class.kind == "window" or object_class.kind == "tree_item"
								or object_class.kind == "media_player") then
						return nil
					end
					return object
				end
				return convert_from(raw, convert_kind, result, what)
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
			local snapshots_popups = POPUP_SNAPSHOT_FUNCTIONS[set_spec.fn]
			set = function(self, ...)
				local given = select("#", ...)
				if given ~= 1 then
					error(("%s setter expects 1 argument, got %d"):format(what, given), 2)
				end
				local value = select(1, ...)
				local app = get_internal(self, "_app")
				local allow_nil = kind == "string" or kind == "tree_item"
					or kind == "tree_item_or_zero"
				local converted = convert_to(raw, convert_kind, value, what, allow_nil, app)
				M.check(self)
				local id = get_internal(self, "_id")
				local prune_after
				if snapshots_popups then
					prune_after = collect_popups_for_target(raw, class, id, {}, nil, app)
				end
				local result = fn(id, converted)
				if prune_after and app then prune_ids(app, prune_after) end
				return result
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
				validate_special_method_args(spec.special, what, ...)
				return special(self, ...)
			end
		end
		return function(self, ...)
			validate_special_method_args(spec.special, what, ...)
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
		local prune_after, prune_always, target_window, target_id
		if class.kind == "window" and name == "close" then
			prune_after = collect_window_subtree(raw, app, id, nil)
			target_window = true
			target_id = id
		elseif name == "set_node_content" and raw.Rnode_graph_get_node_content then
			local old = raw.Rnode_graph_get_node_content(id, converted[1])
			if old ~= nil and old ~= 0 and old ~= raw.R_INVALID_ID then
				prune_after = collect_widget_subtree(raw, old, nil)
				collect_popups_for_widget(raw, old, nil, prune_after, app)
				target_id = old
			end
		elseif name == "close_panel" then
			local panel = converted[1]
			if panel ~= nil and panel ~= 0 and panel ~= raw.R_INVALID_ID then
				prune_after = collect_widget_subtree(raw, panel, nil)
				collect_popups_for_widget(raw, panel, nil, prune_after, app)
				target_id = panel
			end
		elseif spec.fn == "Rtree_view_clear_items" then
			prune_after = collect_tree_items_of_view(raw, id)
			prune_always = true
		elseif POPUP_SNAPSHOT_FUNCTIONS[spec.fn] then
			local extra_windows = {}
			for index, kind in ipairs(args) do
				if kind == "window" then extra_windows[#extra_windows + 1] = converted[index] end
			end
			prune_after = collect_popups_for_target(
				raw, class, id, {}, extra_windows, app)
			prune_always = true
		end
		local result = fn(id, unpack(converted, 1, arg_count))
		if prune_after and app then
			if prune_always then
				prune_ids(app, prune_after)
			else
				local alive
				if target_window then
					alive = raw.Rwindow_is_valid(target_id) ~= 0
				else
					alive = raw.Rwidget_is_valid(target_id) ~= 0
				end
				if not alive then
					if target_window and app._seen_popups then
						app._seen_popups[target_id] = nil
					end
					prune_ids(app, prune_after)
				end
			end
		end
		if returns == "widget" or returns == "media_player" then
			if result == nil or result == 0 or result == raw.R_INVALID_ID then return nil end
			local object = app and app.wrap and app:wrap(result)
			if not object then return nil end
			if returns == "media_player" then
				local object_class = get_internal(object, "_class")
				if object_class == nil or object_class.kind ~= "media_player" then
					return nil
				end
			end
			return object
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

-- Shared popup snapshot/prune path for hand-written specials that call raw
-- popup-closing entry points. The raw function name is looked up in
-- POPUP_SNAPSHOT_FUNCTIONS, and test_luajit.py verifies every special hook
-- name is listed there and exercises the raw API.
local function special_popup_call(self, fn_name, fn)
	local app = app_of(self)
	local raw = app._raw
	local prune_after
	if POPUP_SNAPSHOT_FUNCTIONS[fn_name] then
		prune_after = collect_popups_for_target(
			raw, get_internal(self, "_class"), get_internal(self, "_id"), {}, nil, app)
	end
	local result = fn(raw)
	if prune_after and app then prune_ids(app, prune_after) end
	return result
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
		local id = get_internal(self, "_id")
		set_internal(self, "_disposed", true)
		forget_id(app, id)
		return false
	end
	return true
end

M.specials.rect = function(self)
	local id = get_internal(self, "_id")
	local buf = ffi.new("float[4]")
	special_popup_call(self, "Rwidget_get_rect", function(raw)
		raw.Rwidget_get_rect(id, buf, buf + 1, buf + 2, buf + 3)
	end)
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
		special_number(value, "padding")
		left, top, right, bottom = value, value, value, value
	elseif type(value) == "table" then
		if value.left ~= nil or value.top ~= nil
				or value.right ~= nil or value.bottom ~= nil then
			local function named(name)
				local item = value[name]
				if item == nil then return 0 end
				return special_number(item, "padding " .. name)
			end
			left, top, right, bottom =
				named("left"), named("top"), named("right"), named("bottom")
		elseif #value == 4 then
			left = special_number(value[1], "padding[1]")
			top = special_number(value[2], "padding[2]")
			right = special_number(value[3], "padding[3]")
			bottom = special_number(value[4], "padding[4]")
		elseif #value == 2 then
			left = special_number(value[1], "padding[1]")
			right = left
			top = special_number(value[2], "padding[2]")
			bottom = top
		elseif #value == 1 then
			left = special_number(value[1], "padding[1]")
			top, right, bottom = left, left, left
		else
			error("padding expects a number or a table", 2)
		end
	else
		error("padding expects a number or a table", 2)
	end
	raw.Rslot_set_padding(get_internal(self, "_id"), left, top, right, bottom)
end

M.specials.set_grid = function(self, ...)
	local given = select("#", ...)
	if given < 2 or given > 4 then
		error(("Widget:set_grid expects 2 to 4 arguments, got %d"):format(given), 2)
	end
	local column = special_nonnegative_integer(select(1, ...), "Widget:set_grid column")
	local row = special_nonnegative_integer(select(2, ...), "Widget:set_grid row")
	local column_span = given >= 3
		and positive_integer(select(3, ...), "Widget:set_grid column_span") or nil
	local row_span = given >= 4
		and positive_integer(select(4, ...), "Widget:set_grid row_span") or nil
	local raw = app_of(self)._raw
	local id = get_internal(self, "_id")
	raw.Rslot_set_grid(id, column, row)
	if column_span ~= nil or row_span ~= nil then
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
	local width = value.width
	if width == nil then width = value[1] end
	if width == nil then width = value.w end
	local height = value.height
	if height == nil then height = value[2] end
	if height == nil then height = value.h end
	if width == nil or height == nil then error("size expects { width, height }", 2) end
	width = special_integer(width, "size width")
	height = special_integer(height, "size height")
	if width <= 0 or height <= 0 then error("size must be positive", 2) end
	special_popup_call(self, "Rwindow_set_size", function(_raw)
		_raw.Rwindow_set_size(id, width, height)
	end)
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
	local x = value.x
	if x == nil then x = value[1] end
	local y = value.y
	if y == nil then y = value[2] end
	if x == nil or y == nil then error("position expects { x, y }", 2) end
	raw.Rwindow_set_position(id,
		special_integer(x, "position x"), special_integer(y, "position y"))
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
		-- destroyed, so keep its branch out of the snapshot. Popups opened from
		-- the old subtree are closed (and dialogs may be destroyed) too.
		prune_after = collect_widget_subtree(raw, old, child)
		collect_popups_for_window(raw, id, child, prune_after, app)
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
	local minimum = value.min
	if minimum == nil then minimum = value[1] end
	local maximum = value.max
	if maximum == nil then maximum = value[2] end
	local step = value.step
	if step == nil then step = value[3] end
	if minimum == nil or maximum == nil then
		error("range expects { min, max, step? }", 2)
	end
	minimum = special_number(minimum, "range min")
	maximum = special_number(maximum, "range max")
	if step ~= nil then
		step = special_number(step, "range step")
	end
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
	local items = {}
	for index = 1, #value do
		if type(value[index]) ~= "string" then
			error(("items[%d] expects a string, got %s"):format(index, describe(value[index])), 2)
		end
		items[index] = value[index]
	end
	clear(id)
	for index = 1, #items do
		add(id, items[index])
	end
end

M.specials.combo_items = function(self, value, is_set)
	local raw = app_of(self)._raw
	local id = get_internal(self, "_id")
	if not is_set then
		return items_get(raw, raw.Rcombo_box_get_item_count(id), raw.Rcombo_box_get_item_text, id)
	end
	special_popup_call(self, "Rcombo_box_clear_items", function(_raw)
		items_set(_raw, _raw.Rcombo_box_clear_items, _raw.Rcombo_box_add_item, id, value)
	end)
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
	local id = get_internal(self, "_id")
	special_popup_call(self, "Rcombo_box_clear_items", function(raw)
		raw.Rcombo_box_clear_items(id)
	end)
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
	special_popup_call(self, "Rlist_view_scroll_to_item", function(_raw)
		_raw.Rlist_view_scroll_to_item(id, raw_index)
	end)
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
	elseif raw.Rmedia_player_is_valid and raw.Rmedia_player_is_valid(id) ~= 0 then
		class = classes.MediaPlayer
		if not class then return nil end
	else
		return nil
	end

	local object = M.new_object(app, id, class)
	app._wrappers[id] = object
	if raw.R_WIDGET_VIDEO_VIEW ~= nil and class.widget_type == raw.R_WIDGET_VIDEO_VIEW then
		remember_video_view_player(raw, app, id)
	end
	if class.kind ~= "window" and class.kind ~= "tree_item"
			and class.kind ~= "media_player"
			and raw.Rwidget_get_window then
		local window = raw.Rwidget_get_window(id)
		if window ~= nil and window ~= 0 and window ~= raw.R_INVALID_ID
				and (not raw.Rwindow_is_valid
					or raw.Rwindow_is_valid(window) ~= 0) then
			collect_popups(raw, window, nil, {}, app)
		end
	end
	return object
end

return M
