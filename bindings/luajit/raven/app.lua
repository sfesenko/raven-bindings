-- App: the lifecycle of Raven, actions, frames and errors.
local ffi = require("ffi")
local values = require("raven.values")
local runtime = require("raven.runtime")

local M = {}

M.active = nil
M.next_epoch = 0


-- No App or wrapper table installs a __gc finalizer: LuaJIT does not run table
-- finalizers by default, and M.active roots the running App so an App
-- finalizer could never run while it still owned native state. Cleanup is
-- explicit and deterministic: :destroy(), :close(), and run()/shutdown().
-- The classes depend only on the raw module (a singleton), never on the app, so
-- build them once and share them across every App instance.
local shared_classes
local function app_classes(raw)
	local specs = require("raven.classes")
	local generated = require("raven.generated_classes")
	if type(generated) ~= "table" then
		error("raven: raven.generated_classes did not return a table", 2)
	end
	for name in pairs(generated) do
		if specs[name] ~= nil then
			error(("raven: class '%s' is defined in both raven.classes and " ..
				"raven.generated_classes"):format(tostring(name)), 2)
		end
	end
	if not shared_classes then
		local merged = {}
		for name, spec in pairs(specs) do merged[name] = spec end
		for name, spec in pairs(generated) do merged[name] = spec end
		shared_classes = runtime.build(merged, raw)
	end
	return shared_classes
end

local function default_error(info)
	io.stderr:write("[raven] ", tostring(info.severity or "error"), ": ", tostring(info.detail or info.code), "\n")
end

local function off(fn)
	if jit then jit.off(fn) end
	return fn
end

---@class Raven.App
---@field version string
local App = {}
App.__index = App

local function backend_value(raw, backend)
	if type(backend) == "number" then return backend end
	if backend == nil or backend == "vulkan" then return raw.R_BACKEND_VULKAN end
	if backend == "default" then return raw.R_BACKEND_DEFAULT end
	if backend == "null" then return raw.R_BACKEND_NULL end
	if backend == "custom" then return raw.R_BACKEND_CUSTOM end
	if backend == "webgl" then return raw.R_BACKEND_WEBGL end
	if backend == "metal" then return raw.R_BACKEND_METAL end
	error("unknown backend " .. tostring(backend), 3)
end

local function init_desc(raw, options)
	options = values.normalize_table(options or {})
	local desc = ffi.new("RInitDesc")
	desc.backend = backend_value(raw, options.backend)
	desc.app_name = options.app_name or options.name
	desc.worker_threads = options.worker_threads or 0
	desc.disable_render_thread = options.render_thread == false and 1 or 0
	desc.disable_vsync = options.vsync == false and 1 or 0
	desc.enable_validation = options.validation and 1 or 0
	desc.headless = options.headless and 1 or 0
	desc.ui_scale = options.ui_scale or 0
	return desc
end

function M.init(options)
	local raw = require("raven.raw")
	if M.active then error("Raven is already initialized", 2) end
	if raw.Ris_initialized() ~= 0 then error("Raven is already initialized", 2) end

	local app = setmetatable({
		_raw = raw,
		_classes = app_classes(raw),
		_callbacks = {},
		_seen_popups = {},
		_player_views = {},
		_player_owner_views = {},
		_actions = {},
		_to_free = {},
		_wrappers = setmetatable({}, { __mode = "v" }),
		_error_handler = default_error,
		_closed = false,
		_pending_drain = false,
		_pending_shutdown = false,
		_prune_counter = 0,
		_epoch = 0,
	}, App)

	local desc = init_desc(raw, options)
	if raw.Rinit_ex(desc) == 0 then
		local info = app:last_error()
		error("cannot start Raven: " .. (info and (info.code .. ": " .. info.detail) or "unknown error"), 2)
	end
	M.next_epoch = M.next_epoch + 1
	app._epoch = M.next_epoch
	M.active = app
	return app
end

-- Reads and clears Raven's single process-global last-error slot. Read it
-- immediately after a failed native call, before any other native call; the
-- slot is not per-thread and returns RVN_ERROR_UNKNOWN / RVN_SEVERITY_UNKNOWN
-- for values newer than the headers.
function App:last_error()
	local detail = ffi.new("const char*[1]")
	local severity = ffi.new("RSeverity[1]")
	local code = self._raw.Rerror_get_last(detail, severity)
	if code == self._raw.R_NO_ERROR then return nil end
	return {
		code = ffi.string(self._raw.Rerror_to_string(code)),
		severity = ffi.string(self._raw.Rseverity_to_string(severity[0])),
		detail = detail[0] ~= nil and ffi.string(detail[0]) or "",
	}
end

function App:_report_error(info)
	local ok, err = pcall(self._error_handler, info)
	if not ok then
		io.stderr:write("[raven] the error handler failed: ", tostring(err), "\n")
	end
end

function App:_report_lua_error(detail)
	self:_report_error({
		code = "LUA",
		severity = "R_SEVERITY_ERROR",
		detail = detail,
	})
end

function App:_drain_error()
	local info = self:last_error()
	if info then self:_report_error(info) end
end

function App:on_error(handler)
	if handler == nil then
		self._error_handler = default_error
	elseif type(handler) == "function" then
		self._error_handler = handler
	else
		error("on_error expects a function or nil", 2)
	end
	return self
end

-- FFI callbacks are only freed by :free(); a callback must never be freed while
-- C is still running it, so replaced/unbound ones wait here and are released at
-- the top of step (no callback runs there) or in shutdown. While a callback is
-- active on this coroutine's stack, draining is deferred even if a handler calls
-- step/run/shutdown reentrantly.
function App:_release(callback)
	if callback then
		self._to_free[#self._to_free + 1] = callback
		if runtime.in_callback() then self._pending_drain = true end
	end
end

function App:_drain_callbacks()
	if runtime.in_callback() or self._pending_shutdown then
		self._pending_drain = #self._to_free > 0
		return
	end
	self._pending_drain = false
	local pending = self._to_free
	if #pending == 0 then return end
	self._to_free = {}
	for index = 1, #pending do
		pcall(function() pending[index]:free() end)
	end
end

function App:_finish_pending_shutdown()
	if not self._pending_shutdown or runtime.in_callback() then return false end
	local raw = self._raw
	local exit_code = raw.Rget_exit_code()
	raw.Rshutdown()
	if raw.Ris_initialized() ~= 0 then
		self._closed = false
		self._pending_shutdown = false
		self._pending_drain = #self._to_free > 0
		error("App:shutdown: Raven refused to shut down", 2)
	end
	local callbacks = self._callbacks
	local actions = self._actions
	local frame = self._frame
	self._callbacks = {}
	self._actions = {}
	self._seen_popups = {}
	self._player_views = {}
	self._player_owner_views = {}
	self._wrappers = setmetatable({}, { __mode = "v" })
	self._frame = nil
	self._epoch = 0
	self._pending_shutdown = false
	self._pending_drain = false
	self._exit_code = exit_code
	if M.active == self then M.active = nil end
	for _, registry in pairs(callbacks) do
		for _, bound in pairs(registry) do
			bound.buffer = nil
			self:_release(bound.callback)
		end
	end
	for _, bound in pairs(actions) do
		self:_release(bound.callback)
	end
	self:_release(frame)
	self:_drain_callbacks()
	return true
end

function App:step(timeout)
	if self._pending_shutdown then
		if not runtime.in_callback() then self:_finish_pending_shutdown() end
		return false
	end
	if self._closed then
		self:_drain_callbacks()
		return false
	end
	self:_drain_callbacks()
	local running = self._raw.Rwait_frame(timeout or 0) ~= 0
	if self._pending_shutdown then
		if not runtime.in_callback() then self:_finish_pending_shutdown() end
		return false
	end
	if self._closed then
		self:_drain_callbacks()
		return false
	end
	self._prune_counter = (self._prune_counter or 0) + 1
	if self._prune_counter >= 60 then
		self._prune_counter = 0
		runtime.prune_dead(self)
	end
	self:_drain_callbacks()
	if not self._closed and not self._pending_shutdown then self:_drain_error() end
	return running
end

function App:run()
	if self._closed then
		if self._pending_shutdown and not runtime.in_callback() then
			self:_finish_pending_shutdown()
		end
		self:_drain_callbacks()
		return self._exit_code or 0
	end
	local ok, err = xpcall(function()
		while self:step(-1) do end
	end, debug.traceback)
	self:shutdown()
	local code = self._exit_code or 0
	if not ok then error(err, 0) end
	return code
end

function App:quit(code)
	runtime.assert_ui_thread(self, "App:quit")
	self._raw.Rquit(code or 0)
	return self
end

function App:shutdown()
	if self._closed then
		if self._pending_shutdown and not runtime.in_callback() then
			self:_finish_pending_shutdown()
		else
			self:_drain_callbacks()
		end
		return self
	end
	runtime.assert_ui_thread(self, "App:shutdown")
	self._closed = true
	self._pending_shutdown = true
	if runtime.in_callback() then
		return self
	end
	self:_finish_pending_shutdown()
	return self
end

function App:on_frame(handler)
	if handler ~= nil and type(handler) ~= "function" then
		error("on_frame expects a function or nil", 2)
	end
	if handler == nil and self._closed and not self._pending_shutdown then
		local previous = self._frame
		self._frame = nil
		self:_release(previous)
		return self
	end
	runtime.assert_ui_thread(self, "App:on_frame")
	if handler == nil then
		self._raw.Rset_frame_callback(nil, nil)
		local previous = self._frame
		self._frame = nil
		self:_release(previous)
		return self
	end
	local trampoline = function(delta, user_data)
		if self._closed or self._pending_shutdown then return end
		runtime.enter_callback()
		local ok, err = xpcall(function()
			local inner_ok, inner_err = xpcall(function()
				handler(delta)
			end, debug.traceback)
			if not inner_ok then
				local report_ok, report_err = pcall(function()
					self:_report_lua_error(inner_err)
				end)
				if not report_ok then
					io.stderr:write("[raven] error handler failed: ", tostring(report_err), "\n")
				end
			end
		end, debug.traceback)
		if not ok then
			local report_ok, report_err = pcall(function()
				self:_report_lua_error(tostring(err))
			end)
			if not report_ok then
				io.stderr:write("[raven] error handler failed: ", tostring(report_err), "\n")
			end
		end
		runtime.leave_callback()
	end
	off(trampoline)
	local callback = ffi.cast("RFrameCallback", trampoline)
	self._raw.Rset_frame_callback(callback, nil)
	local previous = self._frame
	self._frame = callback
	self:_release(previous)
	return self
end

local function action_context(app, raw, raw_context, state)
	local context = {}
	local function check(what)
		if not state.active then
			error(("ActionContext.%s: used after the action callback returned"):format(what), 3)
		end
	end
	local function method(name, fn)
		return function(first, second)
			if first == context then return fn(second) end
			return fn(first)
		end
	end
	local function to_index(value)
		local index = value
		if type(index) ~= "number" or index ~= index
				or index == math.huge or index == -math.huge
				or index % 1 ~= 0 or index < 1 then
			error("argument index must be a positive integer (1-based)", 2)
		end
		return index - 1
	end
	local function describe(value)
		if type(value) == "table" then return "table" end
		return tostring(value) .. " (" .. type(value) .. ")"
	end
	context.sender = app:wrap(raw.Raction_get_sender(raw_context))
	context.name = values.text(raw.Raction_get_name(raw_context))
	context.argument_count = raw.Raction_get_argument_count(raw_context)
	context.get_number = method("get_number", function(index)
		check("get_number")
		return raw.Raction_get_number(raw_context, to_index(index))
	end)
	context.get_text = method("get_text", function(index)
		check("get_text")
		return values.text(raw.Raction_get_string(raw_context, to_index(index)))
	end)
	context.get_flag = method("get_flag", function(index)
		check("get_flag")
		return raw.Raction_get_bool(raw_context, to_index(index)) ~= 0
	end)
	context.return_number = method("return_number", function(value)
		check("return_number")
		if type(value) ~= "number" or value ~= value
				or value == math.huge or value == -math.huge then
			error(("return_number expects a finite number, got %s"):format(describe(value)), 2)
		end
		raw.Raction_return_number(raw_context, value)
	end)
	context.return_text = method("return_text", function(value)
		check("return_text")
		if type(value) ~= "string" then error("return_text expects a string", 2) end
		raw.Raction_return_string(raw_context, value)
	end)
	context.return_flag = method("return_flag", function(value)
		check("return_flag")
		local value_type = type(value)
		local flag
		if value_type == "boolean" then
			flag = value and 1 or 0
		elseif value == nil or (value_type == "number" and (value == 0 or value == 1)) then
			flag = value == 1 and 1 or 0
		else
			error(("return_flag expects a boolean or 0/1, got %s"):format(describe(value)), 2)
		end
		raw.Raction_return_bool(raw_context, flag)
	end)
	context.fail = method("fail", function(message)
		check("fail")
		if type(message) ~= "string" then error("fail expects a string", 2) end
		raw.Raction_fail(raw_context, message)
	end)
	return context
end

function App:on(action, signature, handler)
	if type(action) ~= "string" or action:match("^%s*$") then
		error("App:on expects a non-empty action name", 2)
	end
	if type(signature) == "function" and handler == nil then
		handler = signature
		signature = nil
	end
	if signature ~= nil and type(signature) ~= "string" then
		error("App:on signature must be a string", 2)
	end
	if handler == nil then
		if signature == nil then
			return self:off(action)
		end
		error("App:on expects a function handler", 2)
	end
	if type(handler) ~= "function" then
		error("App:on expects a function handler", 2)
	end
	runtime.assert_ui_thread(self, "App:on")

	local previous = self._actions[action]
	if signature == nil then
		local trampoline = function(sender, name, user_data)
			if self._closed or self._pending_shutdown then return end
			runtime.enter_callback()
			local ok, err = xpcall(function()
				local widget = self:wrap(sender)
				local action_name = values.text(name)
				local inner_ok, inner_err = xpcall(function()
					return handler(widget, action_name)
				end, debug.traceback)
				if not inner_ok then
					local report_ok, report_err = pcall(function()
						self:_report_lua_error(inner_err)
					end)
					if not report_ok then
						io.stderr:write("[raven] error handler failed: ", tostring(report_err), "\n")
					end
				end
			end, debug.traceback)
			if not ok then
				local report_ok, report_err = pcall(function()
					self:_report_lua_error(tostring(err))
				end)
				if not report_ok then
					io.stderr:write("[raven] error handler failed: ", tostring(report_err), "\n")
				end
			end
			runtime.leave_callback()
		end
		off(trampoline)
		local callback = ffi.cast("RActionCallback", trampoline)
		self._raw.Raction_bind(action, callback, nil)
		self._actions[action] = { callback = callback, handler = handler }
		if previous then self:_release(previous.callback) end
		return self
	end

	local trampoline = function(raw_context, user_data)
		if self._closed or self._pending_shutdown then return end
		runtime.enter_callback()
		local state = { active = true }
		local message
		local ok, trace = xpcall(function()
			local context = action_context(self, self._raw, raw_context, state)
			local inner_ok, inner_trace = xpcall(function()
				handler(context)
			end, function(err)
				message = tostring(err)
				return debug.traceback(message, 2)
			end)
			if not inner_ok then
				local report_ok, report_err = pcall(function()
					self:_report_lua_error(inner_trace)
				end)
				if not report_ok then
					io.stderr:write("[raven] error handler failed: ", tostring(report_err), "\n")
				end
				pcall(self._raw.Raction_fail, raw_context,
					message ~= nil and message or "action handler failed")
			end
		end, debug.traceback)
		if not ok then
			local detail = tostring(trace)
			local report_ok, report_err = pcall(function()
				self:_report_lua_error(detail)
			end)
			if not report_ok then
				io.stderr:write("[raven] error handler failed: ", tostring(report_err), "\n")
			end
			pcall(self._raw.Raction_fail, raw_context, detail)
		end
		state.active = false
		runtime.leave_callback()
	end
	off(trampoline)
	local callback = ffi.cast("RActionParametersCallback", trampoline)
	local accepted = self._raw.Raction_bind_with_parameters(action, signature, callback, nil)
	if tonumber(accepted) == 0 then
		local info = self:last_error()
		self:_release(callback)
		error(("cannot bind action '%s': %s"):format(action,
			info and (info.code .. ": " .. info.detail) or "unknown error"), 2)
	end
	self._actions[action] = { callback = callback, handler = handler, signature = signature }
	if previous then self:_release(previous.callback) end
	return self
end

function App:off(action)
	if type(action) ~= "string" or action:match("^%s*$") then
		error("App:off expects a non-empty action name", 2)
	end
	runtime.assert_ui_thread(self, "App:off")
	local bound = self._actions[action]
	if bound then
		self._raw.Raction_unbind(action)
		self._actions[action] = nil
		self:_release(bound.callback)
	end
	return self
end

-- Wrap a raw handle (widget, window, tree item or media player) as its class object.
function App:wrap(id)
	return runtime.wrap(self, id)
end

local function check_created(app, id, what)
	if id == 0 or id == app._raw.R_INVALID_ID or id == nil then
		local info = app:last_error()
		error(("cannot create %s: %s"):format(what, info and info.detail or "unknown error"), 3)
	end
	return id
end

function App:window(xml)
	if type(xml) ~= "string" then error("window expects an XML string", 2) end
	runtime.assert_ui_thread(self, "App:window")
	local id = check_created(self, self._raw.Rwindow_create_from_xml(xml, #xml), "window")
	return self:wrap(id)
end

function App:window_file(path)
	if type(path) ~= "string" then error("window_file expects a path", 2) end
	runtime.assert_ui_thread(self, "App:window_file")
	local id = check_created(self, self._raw.Rwindow_create_from_xml_file(path), "window")
	return self:wrap(id)
end

-- Create a standalone MediaPlayer (sounds and video/sound players). A VideoView
-- exposes its own player as the `player` property instead.
function App:media_player()
	runtime.assert_ui_thread(self, "App:media_player")
	local id = check_created(self, self._raw.Rmedia_player_create(), "media player")
	return self:wrap(id)
end

M.App = App

return M
