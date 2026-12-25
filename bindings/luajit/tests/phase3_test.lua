return function(h)
	local XML = [[
<Window Title="Phase3" Width="360" Height="200">
    <VBox Spacing="8" Slot.Padding="12">
        <Label Name="out" Text="before"/>
        <Slider Name="slider" Min="0" Max="10" Value="2.5"/>
    </VBox>
</Window>]]

	local function close_script_function(name)
		local raw = require("raven.raw")
		raw.Rscript_reset()
	end

	h.test("unknown error values use RVN_*_UNKNOWN strings", function()
		local raw = require("raven.raw")
		h.eq(raw.ffi.string(raw.Rerror_to_string(999)), "RVN_ERROR_UNKNOWN", "unknown code")
		h.eq(raw.ffi.string(raw.Rseverity_to_string(999)), "RVN_SEVERITY_UNKNOWN", "unknown severity")
	end)

	h.test("last_error reads and clears the single error slot", function()
		local raw = require("raven.raw")
		h.with_app({ backend = "null", headless = true }, function(app)
			raw.Rwidget_set_tooltip(0x12345, "first")
			local first = app:last_error()
			h.eq(first.code, "R_ERROR_INVALID_ID", "first error read")
			h.eq(app:last_error(), nil, "reading clears the slot")
		end)
	end)

	h.test("parameterized action context, returns, failures and stale use", function()
		local raw = require("raven.raw")
		h.with_app({ backend = "null", headless = true }, function(app)
			local win = app:window(XML)
			local label = assert(win:find("out"))
			local captured, seen_sender, seen_name, seen_count
			local arg_ok, bad_index = false, false
			app:on("phase3.add", "(value: number): number", function(context)
				captured = context
				seen_sender = context.sender
				seen_name = context.name
				seen_count = context.argument_count
				local local_ok, local_err = pcall(function() return context:get_text(0) end)
				bad_index = not local_ok and tostring(local_err):find("positive integer", 1, true) ~= nil
				local value = context:get_number(1)
				arg_ok = value == 41
				context:return_number(value + 1)
			end)
			local source = 'fn phase3.call_add() { ui.setText("out", phase3.add(41).toString()); }'
			h.eq(raw.Rscript_load(source, #source, "phase3.rvs") ~= 0, true, "script loads")
			raw.Raction_fire("phase3.call_add", raw.R_INVALID_ID)
			h.eq(label.text, "42", "returned number reaches the script")
			h.eq(arg_ok, true, "1-based getter reads the first argument")
			h.eq(bad_index, true, "1-based getter rejects index 0")
			h.eq(seen_sender, nil, "script call has no sender")
			h.eq(seen_name, "phase3.add", "action name")
			h.eq(seen_count, 1, "argument count")
			h.raises(function() return captured:get_number(1) end, "after the action callback returned")
			h.raises(function() captured:return_number(1) end, "after the action callback returned")
			close_script_function("phase3.add")

			app:on("phase3.greet", "(text: string, flag: bool): string", function(context)
				local text = context:get_text(1)
				local flag = context:get_flag(2)
				context:return_text(text .. (flag and "!" or "."))
			end)
			local greet_source = 'fn phase3.call_greet() { ui.setText("out", phase3.greet("Raven", true)); }'
			h.eq(raw.Rscript_load(greet_source, #greet_source, "phase3_greet.rvs") ~= 0, true, "greet script loads")
			raw.Raction_fire("phase3.call_greet", raw.R_INVALID_ID)
			h.eq(label.text, "Raven!", "text and flag arguments and return_text")
			close_script_function("phase3.greet")

			app:on("phase3.flag", "(flag: bool): bool", function(context)
				context:return_flag(context:get_flag(1))
			end)
			local flag_source =
				'fn phase3.call_flag() { if (phase3.flag(true)) { ui.setText("out", "flag_ok"); } else { ui.setText("out", "flag_bad"); } }'
			h.eq(raw.Rscript_load(flag_source, #flag_source, "phase3_flag.rvs") ~= 0, true, "flag script loads")
			raw.Raction_fire("phase3.call_flag", raw.R_INVALID_ID)
			h.eq(label.text, "flag_ok", "return_flag reaches the script")
			close_script_function("phase3.flag")

			app:on("phase3.explicit_fail", "()", function(context)
				context:fail("phase3 explicit fail")
			end)
			local explicit_source =
				'fn phase3.call_explicit_fail() { ui.setText("out", "before_explicit_fail"); phase3.explicit_fail(); ui.setText("out", "after_explicit_fail"); }'
			h.eq(raw.Rscript_load(explicit_source, #explicit_source, "phase3_explicit_fail.rvs") ~= 0,
				true, "explicit fail script loads")
			raw.Raction_fire("phase3.call_explicit_fail", raw.R_INVALID_ID)
			h.eq(label.text, "before_explicit_fail", "context:fail stops the script")
			close_script_function("phase3.explicit_fail")

			local reported = {}
			app:on_error(function(info) reported[#reported + 1] = info end)
			app:on("phase3.fail", "(value: number)", function()
				error("phase3 handler boom")
			end)
			local fail_source =
				'fn phase3.call_fail() { ui.setText("out", "before_fail"); phase3.fail(1); ui.setText("out", "after_fail"); }'
			h.eq(raw.Rscript_load(fail_source, #fail_source, "phase3_fail.rvs") ~= 0, true, "failing script loads")
			raw.Raction_fire("phase3.call_fail", raw.R_INVALID_ID)
			h.eq(label.text, "before_fail", "Raction_fail stops the script")
			h.eq(#reported, 1, "handler exception reported once")
			if reported[1] then
				h.eq(reported[1].code, "LUA", "handler exception code")
				assert(tostring(reported[1].detail):find("phase3 handler boom", 1, true),
					"handler exception message")
				assert(tostring(reported[1].detail):find("stack traceback", 1, true),
					"handler exception carries the stack")
			end
			app:on_error(nil)
			close_script_function("phase3.fail")

			h.raises(function()
				app:on("phase3.bad", "(bad", function() end)
			end, "cannot bind action")
			h.eq(app._actions["phase3.bad"], nil, "failed registration is not recorded")
		end)
	end)

	h.test("parameterized action reads a widget event argument", function()
		local raw = require("raven.raw")
		h.with_app({ backend = "null", headless = true }, function(app)
			local win = app:window(XML)
			local slider = assert(win:find("slider"))
			local got, count
			local sender_id
			app:on("phase3.slider", "(value: number)", function(context)
				got = context:get_number(1)
				count = context.argument_count
				sender_id = context.sender and context.sender.id
			end)
			raw.Raction_fire("phase3.slider", slider.id)
			h.eq(got, 2.5, "slider value argument")
			h.eq(count, 1, "slider argument count")
			h.eq(sender_id, slider.id, "sender wraps the firing widget")
			app:off("phase3.slider")
		end)
	end)

	h.test("pure argument validation precedes the UI-thread check", function()
		local raw = require("raven.raw")
		h.with_app({ backend = "null", headless = true }, function(app)
			local original = raw.Ris_ui_thread
			raw.Ris_ui_thread = function() return 0 end
			raw.Rwidget_set_tooltip(raw.R_INVALID_ID, "phase3.stale.arg")
			local ok, err
			ok, err = pcall(function() app:on("", function() end) end)
			raw.Ris_ui_thread = original
			assert(not ok and tostring(err):find("non-empty action name", 1, true), tostring(err))
			local stale = app:last_error()
			assert(stale and stale.code == "R_ERROR_INVALID_ID",
				"local validation preserves the stale Raven error")

			raw.Ris_ui_thread = function() return 0 end
			raw.Rwidget_set_tooltip(raw.R_INVALID_ID, "phase3.stale.whitespace")
			ok, err = pcall(function() app:on(" \t ", function() end) end)
			local off_ok, off_err = pcall(function() app:off("\n ") end)
			raw.Ris_ui_thread = original
			assert(not ok and tostring(err):find("non-empty action name", 1, true), tostring(err))
			assert(not off_ok and tostring(off_err):find("non-empty action name", 1, true), tostring(off_err))
			stale = app:last_error()
			assert(stale and stale.code == "R_ERROR_INVALID_ID",
				"whitespace validation preserves the stale Raven error")

			raw.Ris_ui_thread = function() return 0 end
			ok, err = pcall(function() app:on("valid", "(value: number)", function() end) end)
			raw.Ris_ui_thread = original
			assert(not ok and tostring(err):find("UI thread", 1, true), tostring(err))
		end)
	end)

	h.test("whitespace-only action names are local errors before init", function()
		local raven = require("raven")
		local raw = require("raven.raw")
		local app = setmetatable({ _raw = raw, _actions = {}, _closed = false, _epoch = 0 },
			{ __index = raven.App })
		raw.Rwidget_set_tooltip(raw.R_INVALID_ID, "phase3.stale.before_init")
		local on_ok, on_err = pcall(function() app:on(" \t", function() end) end)
		local off_ok, off_err = pcall(function() app:off("\n ") end)
		assert(not on_ok and tostring(on_err):find("non-empty action name", 1, true), tostring(on_err))
		assert(not off_ok and tostring(off_err):find("non-empty action name", 1, true), tostring(off_err))
		local stale = app:last_error()
		assert(stale and stale.code == "R_ERROR_INVALID_OPERATION",
			"before-init local validation preserves the stale Raven error")
	end)

	h.test("int-returning event callbacks accept only explicit true and keep open on failure", function()
		local raw = require("raven.raw")
		h.with_app({ backend = "null", headless = true }, function(app)
			local win = app:window(XML)
			local reported = {}
			app:on_error(function(info) reported[#reported + 1] = info end)
			win:on_close(function() end)
			win:close()
			h.eq(win:is_valid(), true, "nil close result keeps the window open")
			win:on_close(function() return false end)
			win:close()
			h.eq(win:is_valid(), true, "false close result keeps the window open")
			win:on_close(function() error("close callback boom") end)
			win:close()
			h.eq(win:is_valid(), true, "throwing close handler keeps the window open")
			h.eq(#reported, 1, "close handler failure reported once")
			win:on_close(function() return true end)
			win:close()
			h.eq(win:is_valid(), false, "explicit true allows close")
		end)
	end)

	h.test("simple action error reporting stays inside the callback while on_error rebinds and steps", function()
		local raw = require("raven.raw")
		h.with_app({ backend = "null", headless = true }, function(app)
			local calls, reported = 0, nil
			local queued_in_error, pending_in_error, queued_after_fire
			app:on("phase3.simple_rebind", function()
				calls = calls + 1
				error("simple rebind boom")
			end)
			app:on_error(function(info)
				reported = info
				app:on("phase3.simple_rebind", function() calls = calls + 10 end)
				app:step(0)
				queued_in_error = #app._to_free
				pending_in_error = app._pending_drain
			end)
			raw.Raction_fire("phase3.simple_rebind", raw.R_INVALID_ID)
			queued_after_fire = #app._to_free
			h.eq(calls, 1, "old simple handler ran")
			h.eq(queued_in_error, 1, "rebind queues old callback during error reporting")
			h.eq(pending_in_error, true, "drain stays deferred while error handler reports")
			h.eq(queued_after_fire, 1, "old callback not freed before reporting completes")
			h.eq(reported and reported.code, "LUA", "simple failure reported once")
			assert(tostring(reported.detail):find("simple rebind boom", 1, true), reported.detail)
			assert(tostring(reported.detail):find("stack traceback", 1, true), reported.detail)
			app:step(0)
			h.eq(#app._to_free, 0, "old callback freed at the next safe boundary")
			raw.Raction_fire("phase3.simple_rebind", raw.R_INVALID_ID)
			h.eq(calls, 11, "rebound simple handler runs later")
		end)
	end)

	h.test("parameterized action failures report and call Raction_fail inside the callback", function()
		local raw = require("raven.raw")
		local runtime = require("raven.runtime")
		h.with_app({ backend = "null", headless = true }, function(app)
			local win = app:window(XML)
			local slider = assert(win:find("slider"))
			local calls, reported = 0, nil
			local queued_in_error, fail_in_callback, fail_message
			local original_fail = raw.Raction_fail
			local ok, err = pcall(function()
				raw.Raction_fail = function(context, message)
					fail_in_callback = runtime.in_callback()
					fail_message = message
					original_fail(context, message)
				end
				app:on("phase3.param_rebind", "(value: number)", function(context)
					calls = calls + 1
					error("param rebind boom")
				end)
				app:on_error(function(info)
					reported = info
					app:on("phase3.param_rebind", "(value: number)", function(context)
						calls = calls + 10
						context:return_number(context:get_number(1) + 1)
					end)
					app:step(0)
					queued_in_error = #app._to_free
				end)
				raw.Raction_fire("phase3.param_rebind", slider.id)
			end)
			raw.Raction_fail = nil
			if not ok then error(err, 0) end
			h.eq(calls, 1, "old parameterized handler ran")
			h.eq(queued_in_error, 1, "rebind queues old parameterized callback in error handler")
			h.eq(#app._to_free, 1, "old parameterized callback not freed yet")
			h.eq(fail_in_callback, true, "Raction_fail runs inside callback region")
			assert(tostring(fail_message):find("param rebind boom", 1, true), tostring(fail_message))
			h.eq(reported and reported.code, "LUA", "parameterized failure reported once")
			assert(tostring(reported.detail):find("param rebind boom", 1, true), reported.detail)
			assert(tostring(reported.detail):find("stack traceback", 1, true), reported.detail)
			app:step(0)
			h.eq(#app._to_free, 0, "old parameterized callback freed at safe boundary")
			raw.Raction_fire("phase3.param_rebind", slider.id)
			h.eq(calls, 11, "rebound parameterized handler runs later")
		end)
	end)

	h.test("failing error handler stays balanced and still calls Raction_fail", function()
		local raw = require("raven.raw")
		local runtime = require("raven.runtime")
		h.with_app({ backend = "null", headless = true }, function(app)
			local win = app:window(XML)
			local slider = assert(win:find("slider"))
			local fail_calls, fail_in_callback, fail_message = 0, nil, nil
			local simple_reported = false
			local original_fail = raw.Raction_fail
			local ok, err = pcall(function()
				raw.Raction_fail = function(context, message)
					fail_calls = fail_calls + 1
					fail_in_callback = runtime.in_callback()
					fail_message = message
					original_fail(context, message)
				end
				app:on_error(function() error("reporter boom") end)
				app:on("phase3.fail_reporter", "(value: number)", function()
					error("handler boom")
				end)
				raw.Raction_fire("phase3.fail_reporter", slider.id)
				h.eq(runtime.in_callback(), false, "callback depth balanced after reporter failure")
				h.eq(fail_calls, 1, "Raction_fail called once after reporter failure")
				h.eq(fail_in_callback, true, "Raction_fail called inside callback region")
				assert(tostring(fail_message):find("handler boom", 1, true), tostring(fail_message))

				app:on_error(function(info)
					simple_reported = info ~= nil
					error("simple reporter boom")
				end)
				app:on("phase3.fail_simple", function() error("simple handler boom") end)
				raw.Raction_fire("phase3.fail_simple", raw.R_INVALID_ID)
				h.eq(simple_reported, true, "simple error handler ran")
				h.eq(runtime.in_callback(), false, "simple callback depth balanced")
			end)
			raw.Raction_fail = nil
			if not ok then error(err, 0) end
			app:step(0)
		end)
	end)

	h.test("dot-style ActionContext methods work and preserve returns", function()
		local raw = require("raven.raw")
		h.with_app({ backend = "null", headless = true }, function(app)
			local win = app:window(XML)
			local label = assert(win:find("out"))
			app:on("phase3.dot_get", "(text: string, flag: bool, value: number): string", function(context)
				context.return_text(context.get_text(1) .. tostring(context.get_number(3)) ..
					(context.get_flag(2) and "!" or "."))
			end)
			app:on("phase3.dot_num", "(value: number): number", function(context)
				context.return_number(context.get_number(1) + 1)
			end)
			app:on("phase3.dot_flag", "(flag: bool): bool", function(context)
				context.return_flag(context.get_flag(1))
			end)
			app:on("phase3.dot_fail", "()", function(context)
				context.fail("dot fail")
			end)
			local source = [[
fn phase3.call_dot_get() { ui.setText("out", phase3.dot_get("hi", true, 5)); }
fn phase3.call_dot_num() { ui.setText("out", phase3.dot_num(41).toString()); }
fn phase3.call_dot_flag() { if (phase3.dot_flag(true)) { ui.setText("out", "dot_flag_ok"); } else { ui.setText("out", "dot_flag_bad"); } }
fn phase3.call_dot_fail() { ui.setText("out", "dot_before"); phase3.dot_fail(); ui.setText("out", "dot_after"); }
]]
			h.eq(raw.Rscript_load(source, #source, "phase3_dot.rvs") ~= 0, true, "dot script loads")
			raw.Raction_fire("phase3.call_dot_get", raw.R_INVALID_ID)
			h.eq(label.text, "hi5!", "dot getters and return_text")
			raw.Raction_fire("phase3.call_dot_num", raw.R_INVALID_ID)
			h.eq(label.text, "42", "dot get_number and return_number")
			raw.Raction_fire("phase3.call_dot_flag", raw.R_INVALID_ID)
			h.eq(label.text, "dot_flag_ok", "dot get_flag and return_flag")
			raw.Raction_fire("phase3.call_dot_fail", raw.R_INVALID_ID)
			h.eq(label.text, "dot_before", "dot fail stops the script")
			close_script_function("phase3.dot")
		end)
	end)

	h.test("missing arguments and wrong-type/out-of-range getters return defaults and report", function()
		local raw = require("raven.raw")
		h.with_app({ backend = "null", headless = true }, function(app)
			local captured = {}
			local local_index = {}
			app:on("phase3.arg_defaults", "()", function(context)
				captured.missing_number = context:get_number(1)
				captured.missing_number_err = app:last_error()
				captured.missing_text = context:get_text(1)
				captured.missing_text_err = app:last_error()
				captured.missing_flag = context:get_flag(1)
				captured.missing_flag_err = app:last_error()
				captured.argument_count = context.argument_count
				raw.Rwidget_set_tooltip(raw.R_INVALID_ID, "phase3.stale.index")
				local ok_zero, err_zero = pcall(function() context:get_number(0) end)
				local_index.zero_ok, local_index.zero_err = ok_zero, err_zero
				local ok_type, err_type = pcall(function() context:get_number("x") end)
				local_index.type_ok, local_index.type_err = ok_type, err_type
				local_index.stale = app:last_error()
			end)
			app:on("phase3.arg_mismatch", "(value: number)", function(context)
				captured.wrong_text = context:get_text(1)
				captured.wrong_text_err = app:last_error()
				captured.wrong_flag = context:get_flag(1)
				captured.wrong_flag_err = app:last_error()
				captured.out_of_range = context:get_number(2)
				captured.out_of_range_err = app:last_error()
			end)
			local source = [[
fn phase3.call_arg_defaults() { phase3.arg_defaults(); }
fn phase3.call_arg_mismatch() { phase3.arg_mismatch(7); }
]]
			h.eq(raw.Rscript_load(source, #source, "phase3_args.rvs") ~= 0, true, "arg script loads")
			raw.Raction_fire("phase3.call_arg_defaults", raw.R_INVALID_ID)
			raw.Raction_fire("phase3.call_arg_mismatch", raw.R_INVALID_ID)
			h.eq(captured.argument_count, 0, "missing arguments leave count zero")
			h.eq(captured.missing_number, 0, "missing number defaults to 0")
			h.eq(captured.missing_text, "", "missing text defaults to empty")
			h.eq(captured.missing_flag, false, "missing flag defaults to false")
			h.eq(captured.missing_number_err and captured.missing_number_err.code,
				"R_ERROR_INVALID_VALUE", "missing number reports native error")
			h.eq(captured.missing_text_err and captured.missing_text_err.code,
				"R_ERROR_INVALID_VALUE", "missing text reports native error")
			h.eq(captured.missing_flag_err and captured.missing_flag_err.code,
				"R_ERROR_INVALID_VALUE", "missing flag reports native error")
			h.eq(captured.wrong_text, "", "wrong-type text getter defaults to empty")
			h.eq(captured.wrong_flag, false, "wrong-type flag getter defaults to false")
			h.eq(captured.out_of_range, 0, "out-of-range number getter defaults to 0")
			h.eq(captured.wrong_text_err and captured.wrong_text_err.code,
				"R_ERROR_INVALID_VALUE", "wrong type reports native error")
			h.eq(captured.wrong_flag_err and captured.wrong_flag_err.code,
				"R_ERROR_INVALID_VALUE", "wrong type flag reports native error")
			h.eq(captured.out_of_range_err and captured.out_of_range_err.code,
				"R_ERROR_INVALID_VALUE", "out-of-range reports native error")
			h.eq(local_index.zero_ok, false, "zero index rejected locally")
			assert(tostring(local_index.zero_err):find("positive integer", 1, true), tostring(local_index.zero_err))
			h.eq(local_index.type_ok, false, "non-numeric index rejected locally")
			assert(tostring(local_index.type_err):find("positive integer", 1, true), tostring(local_index.type_err))
			h.eq(local_index.stale and local_index.stale.code, "R_ERROR_INVALID_ID",
				"local index validation preserves stale error")
			close_script_function("phase3.arg")
		end)
	end)

	h.test("invalid signature bind preserves the previous action and consumes native error", function()
		local raw = require("raven.raw")
		h.with_app({ backend = "null", headless = true }, function(app)
			local calls = 0
			app:on("phase3.keep_binding", function() calls = calls + 1 end)
			local previous = app._actions["phase3.keep_binding"]
			h.raises(function()
				app:on("phase3.keep_binding", "(bad", function() calls = calls + 100 end)
			end, "cannot bind action")
			h.eq(app._actions["phase3.keep_binding"], previous, "previous binding preserved")
			h.eq(app:last_error(), nil, "native bind error consumed")
			raw.Raction_fire("phase3.keep_binding", raw.R_INVALID_ID)
			h.eq(calls, 1, "previous handler still runs")
			h.eq(#app._to_free, 1, "failed new callback queued")
			app:step(0)
			h.eq(#app._to_free, 0, "failed new callback drained")
		end)
	end)

	h.test("convenience and parameterized action bindings replace each other", function()
		local raw = require("raven.raw")
		h.with_app({ backend = "null", headless = true }, function(app)
			local log = {}
			app:on("phase3.mixed", function(sender, name) log[#log + 1] = "simple:" .. name end)
			raw.Raction_fire("phase3.mixed", raw.R_INVALID_ID)
			app:on("phase3.mixed", "()", function(context)
				log[#log + 1] = "param:" .. context.name
			end)
			raw.Raction_fire("phase3.mixed", raw.R_INVALID_ID)
			app:on("phase3.mixed", function() log[#log + 1] = "simple2" end)
			raw.Raction_fire("phase3.mixed", raw.R_INVALID_ID)
			h.eq(table.concat(log, ","), "simple:phase3.mixed,param:phase3.mixed,simple2",
				"each binding form replaces the previous one")
			h.eq(#app._to_free, 2, "replaced bindings queued")
			app:off("phase3.mixed")
			h.eq(app._actions["phase3.mixed"], nil, "removal clears mixed binding")
			raw.Raction_fire("phase3.mixed", raw.R_INVALID_ID)
			h.eq(#log, 3, "removed binding no longer runs")
			h.eq(#app._to_free, 3, "removed callback queued")
			app:step(0)
			h.eq(#app._to_free, 0, "all replaced callbacks drained")
		end)
	end)

	h.test("App:on requires a handler when a signature is given and validates arguments first", function()
		local raw = require("raven.raw")
		h.with_app({ backend = "null", headless = true }, function(app)
			local calls = 0
			app:on("phase3.on_guard", function() calls = calls + 1 end)
			raw.Rwidget_set_tooltip(raw.R_INVALID_ID, "phase3.stale.on")
			h.raises(function() app:on("phase3.on_guard", "()", nil) end, "function handler")
			local stale = app:last_error()
			assert(stale and stale.code == "R_ERROR_INVALID_ID",
				"missing handler validation preserves stale error")
			raw.Raction_fire("phase3.on_guard", raw.R_INVALID_ID)
			h.eq(calls, 1, "previous binding intact after rejected on")

			local original_thread = raw.Ris_ui_thread
			local ok, err = pcall(function()
				raw.Ris_ui_thread = function() return 0 end
				h.raises(function() app:on("", function() end) end, "non-empty action name")
				h.raises(function() app:on("phase3.arg_bad", 12, function() end) end, "signature must be a string")
				h.raises(function() app:on("phase3.arg_bad", "()", 12) end, "function handler")
				h.raises(function() app:on("phase3.arg_bad", "()", nil) end, "function handler")
			end)
			raw.Ris_ui_thread = original_thread
			if not ok then error(err, 0) end

			app:on("phase3.on_guard", nil)
			h.eq(app._actions["phase3.on_guard"], nil, "explicit nil handler unbinds")
			app:on("phase3.on_guard", function() calls = calls + 1 end)
			app:on("phase3.on_guard")
			h.eq(app._actions["phase3.on_guard"], nil, "omitted handler unbinds")
			app:on("phase3.mixed", nil)
		end)
	end)

	h.test("event handler type validation precedes wrapper and UI-thread checks", function()
		local raw = require("raven.raw")
		h.with_app({ backend = "null", headless = true }, function(app)
			local win = app:window(XML)
			raw.Rwidget_set_tooltip(raw.R_INVALID_ID, "phase3.stale.event")
			local original_thread = raw.Ris_ui_thread
			local ok, err = pcall(function()
				raw.Ris_ui_thread = function() return 0 end
				h.raises(function() win:on_close(5) end, "expects a function or nil")
				h.raises(function() win:on_close("bad") end, "expects a function or nil")
				h.raises(function() return win:on_close(nil) end, "UI thread")
			end)
			raw.Ris_ui_thread = original_thread
			if not ok then error(err, 0) end
			local stale = app:last_error()
			assert(stale and stale.code == "R_ERROR_INVALID_ID",
				"wrong handler type preserves stale error")

			local original_init = raw.Ris_initialized
			ok, err = pcall(function()
				raw.Ris_initialized = function() return 0 end
				h.raises(function() win:on_close(5) end, "expects a function or nil")
				h.raises(function() return win:on_close(nil) end, "not initialized")
			end)
			raw.Ris_initialized = original_init
			if not ok then error(err, 0) end

			win:destroy()
			h.raises(function() win:on_close(5) end, "expects a function or nil")
			h.raises(function() return win:on_close(nil) end, "gone")
		end)
	end)

	h.test("ActionContext validates numbers, flags and indices strictly", function()
		local raw = require("raven.raw")
		h.with_app({ backend = "null", headless = true }, function(app)
			local win = app:window(XML)
			local label = assert(win:find("out"))
			local failures = {}
			local function must_fail(name, fn, pattern)
				local ok, err = pcall(fn)
				if ok or not tostring(err):find(pattern, 1, true) then
					failures[#failures + 1] = ("%s: ok=%s err=%s"):format(
						name, tostring(ok), tostring(err))
				end
			end
			app:on("phase3.strict", "(value: number, flag: bool): bool", function(context)
				must_fail("return_number string", function()
					context:return_number("41")
				end, "finite number")
				must_fail("return_number nan", function()
					context:return_number(0 / 0)
				end, "finite number")
				must_fail("return_number inf", function()
					context:return_number(math.huge)
				end, "finite number")
				must_fail("return_number -inf", function()
					context:return_number(-math.huge)
				end, "finite number")
				must_fail("return_flag string", function()
					context:return_flag("true")
				end, "boolean or 0/1")
				must_fail("return_flag 2", function()
					context:return_flag(2)
				end, "boolean or 0/1")
				must_fail("return_flag table", function()
					context:return_flag({})
				end, "boolean or 0/1")
				local ok_float = pcall(context.return_number, context, 41.5)
				if not ok_float then failures[#failures + 1] = "finite number rejected" end
				local ok_flag = pcall(function()
					context:return_flag(true)
					context:return_flag(0)
					context:return_flag(1)
					context:return_flag(nil)
				end)
				if not ok_flag then failures[#failures + 1] = "boolean/0/1/nil rejected" end
				must_fail("get_number string index", function()
					context:get_number("1")
				end, "positive integer")
				must_fail("get_number fractional", function()
					context:get_number(1.5)
				end, "positive integer")
				must_fail("get_number inf", function()
					context:get_number(math.huge)
				end, "positive integer")
				must_fail("get_text string index", function()
					context:get_text("1")
				end, "positive integer")
				context:return_flag(true)
			end)
			local source = 'fn phase3.call_strict() { if (phase3.strict(41.5, true)) { ui.setText("out", "strict_ok"); } }'
			h.eq(raw.Rscript_load(source, #source, "phase3_strict.rvs") ~= 0, true, "strict script loads")
			raw.Raction_fire("phase3.call_strict", raw.R_INVALID_ID)
			h.eq(#failures, 0, table.concat(failures, "; "))
			h.eq(label.text, "strict_ok", "strict action returns true")
			close_script_function("phase3.strict")
		end)
	end)
end
