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
