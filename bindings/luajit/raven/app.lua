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
	if not shared_classes then
		local specs = require("raven.classes")
		local ok, generated = pcall(require, "raven.generated_classes")
		if ok and type(generated) == "table" then
			for name, spec in pairs(generated) do specs[name] = spec end
		end
		shared_classes = runtime.build(specs, raw)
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
	if backend == "null" then return raw.R_BACKEND_NULL end
	if backend == "custom" then return raw.R_BACKEND_CUSTOM end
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
		_actions = {},
		_to_free = {},
		_wrappers = setmetatable({}, { __mode = "v" }),
		_error_handler = default_error,
		_closed = false,
		_pending_drain = false,
		_pending_shutdown = false,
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
	if runtime.in_callback() then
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
	if not self._pending_shutdown then return end
	if runtime.in_callback() then
		self:_drain_callbacks()
		return
	end
	local raw = self._raw
	raw.Rshutdown()
	if raw.Ris_initialized() ~= 0 then
		error("App:shutdown: Raven refused to shut down", 2)
	end
	self._pending_shutdown = false
	self:_drain_callbacks()
	self._epoch = 0
	if M.active == self then M.active = nil end
end

function App:step(timeout)
	if self._pending_shutdown then
		self:_finish_pending_shutdown()
	else
		self:_drain_callbacks()
	end
	if self._closed then return false end
	local running = self._raw.Rwait_frame(timeout or 0) ~= 0
	runtime.prune_dead(self)
	self:_drain_callbacks()
	if not self._closed then self:_drain_error() end
	return running
end

function App:run()
	if self._closed then
		self:_finish_pending_shutdown()
		self:_drain_callbacks()
		return self._exit_code or 0
	end
	local ok, err = xpcall(function()
		while self:step(-1) do end
	end, debug.traceback)
	local code = self._raw.Rget_exit_code()
	self._exit_code = code
	self:shutdown()
	if not ok then error(err, 0) end
	return code
end

function App:quit(code)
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
	local raw = self._raw
	runtime.assert_ui_thread(self, "App:shutdown")
	local deferred = runtime.in_callback()
	if deferred then
		self._closed = true
		self._pending_shutdown = true
	else
		raw.Rshutdown()
		if raw.Ris_initialized() ~= 0 then
			error("App:shutdown: Raven refused to shut down", 2)
		end
		self._closed = true
	end
	for _, registry in pairs(self._callbacks) do
		for _, bound in pairs(registry) do
			self:_release(bound.callback)
		end
	end
	for _, bound in pairs(self._actions) do
		self:_release(bound.callback)
	end
	self:_release(self._frame)
	self._frame = nil
	self._callbacks = {}
	self._actions = {}
	self._wrappers = setmetatable({}, { __mode = "v" })
	if deferred then
		self:_drain_callbacks()
	else
		self:_drain_callbacks()
		self._epoch = 0
		if M.active == self then M.active = nil end
	end
	return self
end

function App:on_frame(handler)
	if handler == nil and self._closed then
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
	if type(handler) ~= "function" then error("on_frame expects a function or nil", 2) end
	local trampoline = function(delta, user_data)
		runtime.enter_callback()
		local ok, err = xpcall(function()
			local inner_ok, inner_err = xpcall(function()
				handler(delta)
			end, debug.traceback)
			if not inner_ok then self:_report_lua_error(inner_err) end
		end, debug.traceback)
		runtime.leave_callback()
		if not ok then io.stderr:write("[raven] frame callback failed: ", tostring(err), "\n") end
	end
	off(trampoline)
	local callback = ffi.cast("RFrameCallback", trampoline)
	self._raw.Rset_frame_callback(callback, nil)
	local previous = self._frame
	self._frame = callback
	self:_release(previous)
	return self
end

function App:on(action, handler)
	runtime.assert_ui_thread(self, "App:on")
	if handler == nil then return self:off(action) end
	if type(handler) ~= "function" then error("on expects a function or nil", 2) end
	if type(action) ~= "string" or action == "" then
		error("App:on expects a non-empty action name", 2)
	end

	local trampoline = function(sender, name, user_data)
		runtime.enter_callback()
		local ok, err = xpcall(function()
			local widget = self:wrap(sender)
			local action_name = values.text(name)
			local inner_ok, inner_err = xpcall(function()
				return handler(widget, action_name)
			end, debug.traceback)
			if not inner_ok then self:_report_lua_error(inner_err) end
		end, debug.traceback)
		runtime.leave_callback()
		if not ok then io.stderr:write("[raven] action callback failed: ", tostring(err), "\n") end
	end
	off(trampoline)
	local callback = ffi.cast("RActionCallback", trampoline)
	local previous = self._actions[action]
	self._raw.Raction_bind(action, callback, nil)
	self._actions[action] = { callback = callback, handler = handler }
	if previous then self:_release(previous.callback) end
	return self
end

function App:off(action)
	runtime.assert_ui_thread(self, "App:off")
	local bound = self._actions[action]
	if bound then
		self._raw.Raction_unbind(action)
		self._actions[action] = nil
		self:_release(bound.callback)
	end
	return self
end

-- Replaced by the object model in Task 5.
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
	local id = check_created(self, self._raw.Rwindow_create_from_xml(xml, #xml), "window")
	return self:wrap(id)
end

function App:window_file(path)
	if type(path) ~= "string" then error("window_file expects a path", 2) end
	local id = check_created(self, self._raw.Rwindow_create_from_xml_file(path), "window")
	return self:wrap(id)
end

M.App = App

return M
