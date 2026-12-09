-- A very small test harness: no dependency, one file, one filter.
local H = { passed = 0, failed = 0 }

local filter = os.getenv("RAVEN_TEST")

function H.test(name, fn)
	if filter and not name:find(filter, 1, true) then return end
	local ok, err = xpcall(fn, debug.traceback)
	if ok then
		H.passed = H.passed + 1
		io.write("ok   ", name, "\n")
	else
		H.failed = H.failed + 1
		io.write("FAIL ", name, "\n", tostring(err), "\n")
	end
end

function H.eq(got, want, what)
	if got ~= want then
		error(("%s: got %s, want %s"):format(what or "value", tostring(got), tostring(want)), 2)
	end
end

function H.raises(fn, pattern)
	local ok, err = pcall(fn)
	if ok then error("expected an error" .. (pattern and (" matching '" .. pattern .. "'") or ""), 2) end
	if pattern and not tostring(err):find(pattern, 1, true) then
		error(("error %q does not contain %q"):format(tostring(err), pattern), 2)
	end
end

function H.with_app(options, fn)
	local raven = require("raven")
	local app = raven.init(options)
	local ok, err = xpcall(function() return fn(app) end, debug.traceback)
	app:shutdown()
	if not ok then error(err, 0) end
end

function H.finish()
	io.write(("%d passed, %d failed\n"):format(H.passed, H.failed))
	if H.failed > 0 then os.exit(1) end
end

return H
