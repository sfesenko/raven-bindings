-- Raven for LuaJIT: the object API.
--
-- The declarations of the C headers are in raven.raw; this module adds the
-- App, Window and Widget objects, properties and callbacks. The raw names are
-- still reachable here (raven.Rinit, raven.Rwindow_create_from_xml...), and
-- through raven.raw.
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
