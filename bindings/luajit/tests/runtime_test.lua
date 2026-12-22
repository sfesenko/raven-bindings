return function(h)
	h.test("class runtime and property dispatch", function()
		local runtime = require("raven.runtime")

		runtime.specials.test_get = function(self) return rawget(self, "_test") end
		runtime.specials.test_set = function(self, value) rawset(self, "_test", value) end
		runtime.specials.test_ping = function() return "pong" end

		local classes = runtime.build({
			Base = {
				properties = {
					x = { get = { special = "test_get" }, set = { special = "test_set" } },
					readonly = { get = { special = "test_get" } },
					writeonly = { set = { special = "test_set" } },
				},
			},
			Child = {
				base = "Base",
				methods = { ping = { special = "test_ping" } },
			},
		}, {})

		local object = runtime.new_object(nil, 1, classes.Child)
		object.x = 5
		h.eq(object.x, 5, "inherited property")
		h.eq(object:ping(), "pong", "inherited method")
		h.raises(function() object.nope = 1 end, "no property")
		h.raises(function() return object.nope end, "no property or method")
		h.raises(function() object.readonly = 1 end, "read-only")
		h.raises(function() return object.writeonly end, "write-only")
		h.eq(tostring(object), "Child(1)", "tostring")
		h.eq(object == runtime.new_object(nil, 1, classes.Child), true, "equality")
	end)
end
