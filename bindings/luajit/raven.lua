-- Raven for LuaJIT: the object API.
--
-- The declarations of the C headers are in raven.raw; this module adds the
-- App, Window and Widget objects, properties and callbacks. The raw names are
-- still reachable here (raven.Rinit, raven.Rwindow_create_from_xml...), and
-- through raven.raw.
--
-- Neither wrapper objects nor the App state table install a __gc finalizer:
-- destroy widgets with :destroy() (windows with :close()/:destroy()) and end
-- the session with App:shutdown() (App:run() does it) so native widgets and
-- queued callback releases are reclaimed deterministically.
---@class Raven
---@field raw table
---@field ffi table
---@field version string
---@field init fun(options?: table): Raven.App
---@field App table
local raw = require("raven.raw")
local app_module = require("raven.app")

local M = {
	raw = raw,
	ffi = raw.ffi,
	init = app_module.init,
	App = app_module.App,
	version = raw.ffi.string(raw.Rget_version()),
}

return setmetatable(M, { __index = raw })
