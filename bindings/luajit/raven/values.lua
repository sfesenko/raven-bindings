-- Conversions between Lua values and what the C API expects.
local ffi = require("ffi")

local M = {}

function M.normalize_key(key)
	return (tostring(key):gsub("%-", "_"))
end

local function is_array(value)
	local count = #value
	if count == 0 then return false end
	for key in pairs(value) do
		if type(key) ~= "number" or key < 1 or key > count or key % 1 ~= 0 then return false end
	end
	return true
end

function M.normalize_table(value)
	if type(value) ~= "table" then return value end
	if is_array(value) then return value end
	local normalized = {}
	for key, item in pairs(value) do
		normalized[M.normalize_key(key)] = M.normalize_table(item)
	end
	return normalized
end

function M.text(pointer)
	if pointer == nil then return "" end
	if type(pointer) == "string" then return pointer end
	return ffi.string(pointer)
end

function M.bool(value)
	return value ~= nil and value ~= false and value ~= 0
end

local function enum_table(raw, type_name)
	local enum = raw.enums[type_name]
	if not enum then error("unknown enumeration " .. tostring(type_name), 3) end
	return enum
end

function M.enum(raw, type_name, value)
	if type(value) == "number" then return value end
	if type(value) == "cdata" then return tonumber(value) end
	local enum = enum_table(raw, type_name)
	if type(value) ~= "string" then
		error(("%s: expected a number or a name, got %s"):format(type_name, type(value)), 3)
	end
	local normalized = value:gsub("%-", "_")
	local cname = enum.values[normalized] or enum.values[normalized:upper()]
	if cname then return cname end
	local alias = normalized:lower()
	local number = enum.aliases[alias]
	if number == nil then
		local names = {}
		for name in pairs(enum.aliases) do names[#names + 1] = name end
		table.sort(names)
		error(("%s: no value '%s' (accepted: %s)"):format(type_name, value, table.concat(names, ", ")), 3)
	end
	return number
end

function M.enum_name(raw, type_name, value)
	local enum = enum_table(raw, type_name)
	local name = enum.names[tonumber(value) or value]
	if not name then
		error(("%s: %s is not one of its values"):format(type_name, tostring(value)), 3)
	end
	return name
end

return M
