"""LuaJIT generator, pump manifest, metadata and descriptor tests."""

import os
import re
import shutil
import subprocess
import sys
import unittest
from unittest import mock

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
sys.path.insert(0, HERE)

import callback_inventory  # noqa: E402
import cparse  # noqa: E402
import gen_luajit  # noqa: E402
import gen_luajit_classes as lua  # noqa: E402
import luajit_pumps  # noqa: E402


def synthetic_api(functions=(), callbacks=(), enums=()):
    api = cparse.Api()
    api.version = "test"
    api.typedefs = {"Rid": "uint32_t", "Ruint": "uint32_t"}
    for callback in callbacks:
        api.callbacks.append(callback)
    for enum in enums:
        api.enums.append(enum)
    for function in functions:
        api.functions.append(function)
    return api


def demo_enum():
    return cparse.Enum("RWidgetType", [("R_WIDGET_DEMO", 0x0200, "")], "", "h")


class LuajitGeneratorTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.api = cparse.parse(os.path.join(ROOT, "Raven", "include"))

    def copy_api(self):
        return cparse.parse(os.path.join(ROOT, "Raven", "include"))

    def generated_text(self):
        return lua.generate(self.api)["luajit/raven/generated_classes.lua"]

    def generated_map(self):
        return lua._generated_spec_map(lua._collect_specs(self.api))

    def test_string_defines_are_escaped_for_lua(self):
        value = 'quote" slash\\ line\ncarriage\r tab\t ctrl\x01'
        expected = '"quote\\" slash\\\\ line\\ncarriage\\r tab\\t ctrl\\001"'
        self.assertEqual(gen_luajit.lua_string(value), expected)
        api = self.copy_api()
        api.defines = list(api.defines) + [("R_TEST_ESCAPED", "str", value)]
        text = gen_luajit.generate(api)["luajit/raven/raw.lua"]
        self.assertIn("R_TEST_ESCAPED = %s," % expected, text)
        self.assertNotIn('R_TEST_ESCAPED = "quote" slash', text)

    def test_duplicate_enum_values_fail_generation(self):
        enum = cparse.Enum(
            "R_DUPLICATE", [("R_DUPLICATE_A", 7, ""), ("R_DUPLICATE_B", 7, "")],
            "", "h")
        with self.assertRaisesRegex(ValueError, "R_DUPLICATE.*7.*R_DUPLICATE_B"):
            gen_luajit.enum_aliases(enum)
        api = self.copy_api()
        widget_enum = api.enum("RWidgetType")
        widget_enum.items.append(
            ("R_WIDGET_DUPLICATE", widget_enum.items[0][1], ""))
        with self.assertRaisesRegex(ValueError, "RWidgetType.*duplicate value"):
            gen_luajit.generate(api)

    def test_pump_manifest_covers_all_callbacks_and_indirect_invokers(self):
        gen_luajit.validate_pumps(self.api)
        callback_functions = set(callback_inventory.callback_taking_functions(self.api))
        self.assertEqual(len(callback_functions), 135)
        self.assertEqual(set(luajit_pumps.CALLBACK_PUMPS), callback_functions)
        self.assertEqual(callback_functions - set(gen_luajit.PUMPS), set())
        expected_indirect = {
            "Raction_fire", "Rdialog_close", "Rdialog_run", "Rdock_area_close_panel",
            "Rdock_area_dock_panel", "Rdock_area_float_panel", "Rdock_area_hide_panel",
            "Rdock_area_load_layout", "Rdock_area_move_panel", "Rdock_area_open_panel",
            "Rdrag_begin", "Rdrag_cancel", "Rdraw_frame", "Rfile_browser_select",
            "Rfile_browser_set_directory", "Rfile_dialog_open", "Rfile_dialog_save",
            "Rfile_dialog_select_folder", "Rhost_inject_close",
            "Rhost_inject_composition", "Rhost_inject_focus", "Rhost_inject_key",
            "Rhost_inject_mouse_button", "Rhost_inject_mouse_leave",
            "Rhost_inject_mouse_move", "Rhost_inject_mouse_wheel", "Rhost_inject_text",
            "Rhost_window_set_size", "Rinject_app_event", "Rlocale_clear",
            "Rlocale_load_csv", "Rlocale_load_csv_from_memory",
            "Rlocale_set_fallback_language", "Rlocale_set_language",
            "Rlocale_set_text", "Rmap_view_animate_to", "Rmessage_box",
            "Rnode_graph_clear", "Rnode_graph_remove_node",
            "Rnode_graph_set_node_content", "Rnotification_show",
            "Rnotification_show_desc", "Rpoll_events", "Rpopup_close", "Rscript_check",
            "Rscript_check_file", "Rscript_load", "Rscript_load_file", "Rscript_reset",
            "Rshutdown", "Rtab_view_show_tab", "Rtable_edit_cell", "Rtable_end_edit",
            "Rtest_click", "Rtest_click_at", "Rtest_double_click", "Rtest_drag",
            "Rtest_drag_to", "Rtest_dump_tree", "Rtest_expect_golden", "Rtest_hover",
            "Rtest_hover_at", "Rtest_key", "Rtest_pump", "Rtest_right_click",
            "Rtest_run_script", "Rtest_save_png", "Rtest_save_tree", "Rtest_scroll",
            "Rtest_settle", "Rtest_swipe", "Rtest_tap", "Rtest_type_text",
            "Rtext_editor_insert_text", "Rtext_editor_redo", "Rtext_editor_replace",
            "Rtext_editor_replace_all", "Rtext_editor_undo", "Rtoast_clear",
            "Rtoast_hide", "Rtoast_show", "Rtoast_show_kind", "Rtree_item_destroy",
            "Rtree_view_clear_items", "Rwait_events", "Rwait_frame",
            "Rwidget_add_child", "Rwidget_clear_children", "Rwidget_create_from_xml",
            "Rwidget_create_from_xml_file", "Rwidget_destroy", "Rwidget_insert_child",
            "Rwidget_set_attribute", "Rwindow_advance_touch", "Rwindow_close",
            "Rwindow_close_popups", "Rwindow_create_from_xml",
            "Rwindow_create_from_xml_file", "Rwindow_destroy", "Rwindow_inject_back",
            "Rwindow_inject_composition", "Rwindow_inject_drag",
            "Rwindow_inject_drag_end", "Rwindow_inject_drop", "Rwindow_inject_key",
            "Rwindow_inject_mouse_button", "Rwindow_inject_mouse_move",
            "Rwindow_inject_mouse_wheel", "Rwindow_inject_pen", "Rwindow_inject_text",
            "Rwindow_inject_touch", "Rwindow_inject_trackpad_gesture",
            "Rwindow_inject_trackpad_scroll", "Rwindow_inject_trackpad_scroll_end",
            "Rwindow_replace_text_input", "Rwindow_set_content", "Rwindow_set_island",
            "Rwindow_set_size", "Rxml_check_files", "Rxml_document_create_widget",
            "Rxml_document_create_window", "Rxml_document_load", "Rxml_document_parse",
            "Rxml_set_live_reload",
        }
        self.assertEqual(len(luajit_pumps.INDIRECT_PUMPS), 124)
        self.assertEqual(len(luajit_pumps.PUMPS), 259)
        self.assertEqual(set(luajit_pumps.INDIRECT_PUMPS), expected_indirect)
        self.assertEqual(set(luajit_pumps.INDIRECT_PUMPS) & callback_functions, set())
        self.assertEqual(
            set(gen_luajit.PUMPS),
            callback_functions | set(luajit_pumps.INDIRECT_PUMPS))
        for manifest in (luajit_pumps.CALLBACK_PUMPS, luajit_pumps.INDIRECT_PUMPS):
            for name, rationale in manifest.items():
                self.assertTrue(
                    isinstance(rationale, str) and rationale.strip(), name)

        bad = dict(luajit_pumps.PUMPS)
        bad["Rfuture_pump_function"] = "fixture"
        with mock.patch.object(gen_luajit, "PUMPS", bad):
            with self.assertRaisesRegex(ValueError, "Rfuture_pump_function"):
                gen_luajit.validate_pumps(self.api)

        missing_callback = sorted(callback_functions)[0]
        bad = dict(luajit_pumps.PUMPS)
        del bad[missing_callback]
        with mock.patch.object(gen_luajit, "PUMPS", bad):
            with self.assertRaisesRegex(ValueError, "omits callback-taking.*" + missing_callback):
                gen_luajit.validate_pumps(self.api)

        bad = dict(luajit_pumps.PUMPS)
        del bad["Rhost_inject_close"]
        with mock.patch.object(gen_luajit, "PUMPS", bad):
            with self.assertRaisesRegex(ValueError, "omits explicit indirect invokers: Rhost_inject_close"):
                gen_luajit.validate_pumps(self.api)

        callback_name = "Rbutton_set_clicked_callback"
        overlap_indirect = dict(luajit_pumps.INDIRECT_PUMPS)
        overlap_indirect[callback_name] = "fixture"
        with mock.patch.object(gen_luajit, "PUMPS", luajit_pumps.PUMPS), \
                mock.patch.object(gen_luajit, "CALLBACK_PUMPS",
                                  luajit_pumps.CALLBACK_PUMPS), \
                mock.patch.object(gen_luajit, "INDIRECT_PUMPS",
                                  overlap_indirect):
            with self.assertRaisesRegex(
                    ValueError, "CALLBACK_PUMPS and INDIRECT_PUMPS overlap: " + callback_name):
                gen_luajit.validate_pumps(self.api)

        misclassified_callbacks = dict(luajit_pumps.CALLBACK_PUMPS)
        misclassified_callbacks["Rwait_events"] = "fixture"
        misclassified_indirect = dict(luajit_pumps.INDIRECT_PUMPS)
        del misclassified_indirect["Rwait_events"]
        with mock.patch.object(gen_luajit, "PUMPS", luajit_pumps.PUMPS), \
                mock.patch.object(gen_luajit, "CALLBACK_PUMPS",
                                  misclassified_callbacks), \
                mock.patch.object(gen_luajit, "INDIRECT_PUMPS",
                                  misclassified_indirect):
            with self.assertRaisesRegex(
                    ValueError, "CALLBACK_PUMPS lists non-callback API functions: Rwait_events"):
                gen_luajit.validate_pumps(self.api)

        missing_callback_manifest = dict(luajit_pumps.CALLBACK_PUMPS)
        del missing_callback_manifest[missing_callback]
        with mock.patch.object(gen_luajit, "PUMPS", luajit_pumps.PUMPS), \
                mock.patch.object(gen_luajit, "CALLBACK_PUMPS",
                                  missing_callback_manifest), \
                mock.patch.object(gen_luajit, "INDIRECT_PUMPS",
                                  luajit_pumps.INDIRECT_PUMPS):
            with self.assertRaisesRegex(
                    ValueError, "CALLBACK_PUMPS omits callback-taking API functions: " + missing_callback):
                gen_luajit.validate_pumps(self.api)

        missing_indirect_manifest = dict(luajit_pumps.INDIRECT_PUMPS)
        del missing_indirect_manifest["Rhost_inject_close"]
        with mock.patch.object(gen_luajit, "PUMPS", luajit_pumps.PUMPS), \
                mock.patch.object(gen_luajit, "CALLBACK_PUMPS",
                                  luajit_pumps.CALLBACK_PUMPS), \
                mock.patch.object(gen_luajit, "INDIRECT_PUMPS",
                                  missing_indirect_manifest):
            with self.assertRaisesRegex(
                    ValueError, "PUMPS entries must be listed in CALLBACK_PUMPS or INDIRECT_PUMPS: Rhost_inject_close"):
                gen_luajit.validate_pumps(self.api)

        text = gen_luajit.generate(self.api)["luajit/raven/raw.lua"]
        self.assertIn('"Rtest_run_script"', text)
        self.assertIn('"Rhost_inject_close"', text)
        self.assertIn('"Rwait_events"', text)
        self.assertIn("missing", text)
        self.assertIn("RAVEN_LIBRARY", text)
        self.assertIn("libraven.dylib", text)
        self.assertIn("raven.dll", text)
        self.assertIn("Rget_version", text)
        self.assertIn("ABI mismatch", text)

    def test_pump_manifest_synthetic_missing_callback_and_indirect_fail(self):
        callback = cparse.Callback(
            "RDemoCallback", "void",
            [cparse.Param("Rid", "sender"),
             cparse.Param("void*", "user_data")], "", "h")
        setter = cparse.Function(
            "Rdemo_set_cb", "void",
            [cparse.Param("Rid", "widget"),
             cparse.Param("RDemoCallback", "cb"),
             cparse.Param("void*", "user_data")], "", "h")
        indirect = cparse.Function("Rdemo_indirect", "void", [], "", "h")
        api = synthetic_api(functions=[setter, indirect], callbacks=[callback],
                            enums=[demo_enum()])
        with mock.patch.object(gen_luajit, "PUMPS", {}), \
                mock.patch.object(gen_luajit, "CALLBACK_PUMPS", {}), \
                mock.patch.object(gen_luajit, "INDIRECT_PUMPS", {}):
            with self.assertRaisesRegex(ValueError, "omits callback-taking.*Rdemo_set_cb"):
                gen_luajit.validate_pumps(api)

        with mock.patch.object(gen_luajit, "PUMPS",
                               {"Rdemo_set_cb": "fixture"}), \
                mock.patch.object(gen_luajit, "CALLBACK_PUMPS",
                                  {"Rdemo_set_cb": "fixture"}), \
                mock.patch.object(gen_luajit, "INDIRECT_PUMPS",
                                  {"Rdemo_indirect": "fixture"}):
            with self.assertRaisesRegex(ValueError, "omits explicit indirect invokers: Rdemo_indirect"):
                gen_luajit.validate_pumps(api)

    def test_raw_load_reports_missing_symbol_with_library_hint(self):
        luajit = shutil.which("luajit")
        if luajit is None:
            self.skipTest("luajit not installed")
        script = (
            'local ffi = require("ffi"); '
            'ffi.load = function() return {} end; '
            'local ok, err = pcall(require, "raven.raw"); '
            'if ok then os.exit(2) end; '
            'local text = tostring(err); '
            'if not text:find("missing", 1, true) '
            'or not text:find("RAVEN_LIBRARY", 1, true) then '
            'io.stderr:write(text); os.exit(3) end'
        )
        result = subprocess.run(
            [luajit, "-e", script], cwd=os.path.join(ROOT, "bindings", "luajit"),
            capture_output=True, text=True)
        self.assertEqual(result.returncode, 0, result.stderr)

    def test_raw_load_rejects_abi_version_mismatch(self):
        luajit = shutil.which("luajit")
        if luajit is None:
            self.skipTest("luajit not installed")
        script = (
            'local ffi = require("ffi"); '
            'ffi.load = function() return { Rget_version = function() return "9.9.9" end } end; '
            'local ok, err = pcall(require, "raven.raw"); '
            'if ok then os.exit(2) end; '
            'local text = tostring(err); '
            'if not text:find("ABI mismatch", 1, true) '
            'or not text:find("RAVEN_LIBRARY", 1, true) then '
            'io.stderr:write(text); os.exit(3) end'
        )
        result = subprocess.run(
            [luajit, "-e", script], cwd=os.path.join(ROOT, "bindings", "luajit"),
            capture_output=True, text=True)
        self.assertEqual(result.returncode, 0, result.stderr)

    def test_raw_load_candidates_empty_environment_and_missing_version(self):
        luajit = shutil.which("luajit")
        if luajit is None:
            self.skipTest("luajit not installed")
        with open(os.path.join(
                ROOT, "bindings", "luajit", "raven", "raw.lua"),
                encoding="utf-8") as handle:
            raw_text = handle.read()
        match = re.search(
            r"RAVEN_VERSION_MAJOR = (\d+),\n\s*RAVEN_VERSION_MINOR = (\d+),"
            r"\n\s*RAVEN_VERSION_PATCH = (\d+),", raw_text)
        self.assertIsNotNone(match, "version constants missing from raw.lua")
        version = ".".join(match.groups())

        def run_lua(script, extra_env=None):
            env = os.environ.copy()
            env["RAVEN_LIBRARY"] = ""
            if extra_env:
                env.update(extra_env)
            return subprocess.run(
                [luajit, "-e", script],
                cwd=os.path.join(ROOT, "bindings", "luajit"),
                env=env, capture_output=True, text=True)

        failed_candidates = """
local ffi = require("ffi")
local called = {}
ffi.load = function(name)
    called[#called + 1] = name
    error("missing fake library")
end
local ok, err = pcall(require, "raven.raw")
if ok then os.exit(2) end
local text = tostring(err)
local expected = { "raven", "libraven.so", "libraven.so.0",
    "libraven.dylib", "raven.dll", "libraven.dll" }
if #called ~= #expected then
    io.stderr:write("candidates: " .. table.concat(called, ","))
    os.exit(3)
end
for index, name in ipairs(expected) do
    if called[index] ~= name or not text:find(name, 1, true) then
        io.stderr:write("wrong candidate at " .. index .. ": " .. tostring(called[index]))
        os.exit(4)
    end
end
if not text:find("RAVEN_LIBRARY", 1, true) then os.exit(5) end
"""
        result = run_lua(failed_candidates)
        self.assertEqual(result.returncode, 0, result.stderr)

        fallback_script = """
local ffi = require("ffi")
local called = {}
local version = %r
local function fake_library()
    return setmetatable({ Rget_version = function() return version end }, {
        __index = function() return function() end end,
    })
end
ffi.load = function(name)
    called[#called + 1] = name
    if name == "libraven.so" then return fake_library() end
    error("absent")
end
require("raven.raw")
if #called ~= 2 or called[1] ~= "raven" or called[2] ~= "libraven.so" then
    io.stderr:write("fallback order: " .. table.concat(called, ","))
    os.exit(3)
end
""" % version
        result = run_lua(fallback_script)
        self.assertEqual(result.returncode, 0, result.stderr)

        explicit_script = """
local ffi = require("ffi")
local called = {}
local version = %r
local function fake_library()
    return setmetatable({ Rget_version = function() return version end }, {
        __index = function() return function() end end,
    })
end
ffi.load = function(name)
    called[#called + 1] = name
    if name == "/custom/libraven.so" then return fake_library() end
    error("unexpected candidate")
end
require("raven.raw")
if #called ~= 1 or called[1] ~= "/custom/libraven.so" then
    io.stderr:write("explicit order: " .. table.concat(called, ","))
    os.exit(3)
end
""" % version
        result = run_lua(explicit_script, {"RAVEN_LIBRARY": "/custom/libraven.so"})
        self.assertEqual(result.returncode, 0, result.stderr)

        missing_version = """
local ffi = require("ffi")
ffi.load = function() return {} end
local ok, err = pcall(require, "raven.raw")
if ok then os.exit(2) end
local text = tostring(err)
if not text:find("missing or incompatible Rget_version", 1, true)
        or not text:find("RAVEN_LIBRARY", 1, true) then
    io.stderr:write(text)
    os.exit(3)
end
"""
        result = run_lua(missing_version)
        self.assertEqual(result.returncode, 0, result.stderr)

    def test_generated_raw_loads_real_library(self):
        luajit = shutil.which("luajit")
        if luajit is None:
            self.skipTest("luajit not installed")
        candidates = [
            os.environ.get("RAVEN_LIBRARY"),
            os.path.join(ROOT, ".ci", "raven-shared", "lib", "libraven.so"),
            os.path.join(ROOT, "Raven", "build-shared", "libraven.so"),
        ]
        library = next((path for path in candidates if path and os.path.exists(path)), None)
        if library is None:
            self.skipTest("libraven.so not built")
        env = os.environ.copy()
        env["RAVEN_LIBRARY"] = library
        result = subprocess.run(
            [luajit, "-e", 'require("raven.raw"); io.write("loaded")'],
            cwd=os.path.join(ROOT, "bindings", "luajit"), env=env,
            capture_output=True, text=True)
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertIn("loaded", result.stdout)

    def test_handwritten_names_match_classes_lua_and_reject_overlap(self):
        parsed = lua.parse_classes_lua()
        self.assertEqual(set(parsed), lua.HANDWRITTEN)
        self.assertIn("ListView", parsed)
        self.assertIn("TreeItem", parsed)
        self.assertEqual(parsed["ProgressBar"]["widget_type"], "R_WIDGET_PROGRESSBAR")
        self.assertNotIn("Progressbar", self.generated_map())
        self.assertEqual(
            [base for base, _spec in lua._collect_specs(self.api)
             if lua.key(lua.camel(base)) == lua.key("ProgressBar")], [])
        with mock.patch.object(lua, "HANDWRITTEN", set(lua.HANDWRITTEN) - {"Label"}):
            with self.assertRaisesRegex(ValueError, "Label"):
                lua.validate_handwritten_classes()
        specs = {"Label": {
            "base": "Widget", "properties": {}, "methods": {}, "events": {},
        }}
        with self.assertRaisesRegex(ValueError, "both hand-written and generated"):
            lua.validate_class_collisions(specs, handwritten=parsed)

    def test_class_collision_checks_and_documented_overrides(self):
        parsed = lua.parse_classes_lua()
        with self.assertRaisesRegex(ValueError, "property/method collision"):
            lua.validate_class_collisions({
                "Demo": {
                    "base": "Widget",
                    "properties": {"x": {}},
                    "methods": {"x": {}},
                    "events": {},
                }
            }, handwritten=parsed)
        with self.assertRaisesRegex(ValueError, "collides"):
            lua.validate_class_collisions({
                "Demo": {
                    "base": "Widget",
                    "properties": {},
                    "methods": {"x": {}},
                    "events": {"change": {"method": "x"}},
                }
            }, handwritten=parsed)
        with self.assertRaisesRegex(ValueError, "overrides an inherited member"):
            lua.validate_class_collisions({
                "Demo": {
                    "base": "Widget",
                    "properties": {},
                    "methods": {"focus": {}},
                    "events": {},
                }
            }, handwritten=parsed)
        with self.assertRaisesRegex(ValueError, "overrides an inherited member"):
            lua.validate_class_collisions({
                "Demo": {
                    "base": "Widget",
                    "properties": {"hovered": {}},
                    "methods": {},
                    "events": {},
                }
            }, handwritten=parsed)
        # Explicit identical Spacer.set_size override is allowed.
        lua.validate_class_collisions({
            "Spacer": {
                "base": "Widget",
                "properties": {},
                "methods": {"set_size": {
                    "fn": "Rspacer_set_size",
                    "args": ["number", "number"],
                }},
                "events": {},
            }
        }, handwritten=parsed)

        with self.assertRaisesRegex(ValueError, "both hand-written and generated"):
            lua.validate_class_collisions({
                "progressbar": {
                    "base": "Widget",
                    "widget_type": "R_WIDGET_OTHER",
                    "properties": {}, "methods": {}, "events": {},
                }
            }, handwritten=parsed)
        with self.assertRaisesRegex(ValueError, "duplicate widget_type R_WIDGET_LABEL"):
            lua.validate_class_collisions({
                "Demo": {
                    "base": "Widget",
                    "widget_type": "R_WIDGET_LABEL",
                    "properties": {}, "methods": {}, "events": {},
                }
            }, handwritten=parsed)

        api = synthetic_api(enums=[demo_enum()], functions=[
            cparse.Function("Rdemo_get_x", "int",
                            [cparse.Param("Rid", "widget")], "", "h"),
            cparse.Function("Rdemo_x", "void",
                            [cparse.Param("Rid", "widget")], "", "h"),
        ])
        with self.assertRaisesRegex(ValueError, "property/method name collision"):
            lua.extract(api.functions, "DEMO", api)

        api = synthetic_api(enums=[demo_enum()], functions=[
            cparse.Function("Rdemo_get_x", "int",
                            [cparse.Param("Rid", "widget")], "", "h"),
            cparse.Function("Rdemo_is_x", "int",
                            [cparse.Param("Rid", "widget")], "", "h"),
        ])
        with self.assertRaisesRegex(ValueError, "duplicate property x"):
            lua.extract(api.functions, "DEMO", api)

    def test_real_generated_specs_pass_collision_checks_and_rename_chart(self):
        text = self.generated_text()
        self.assertIn("return {", text)
        specs = self.generated_map()
        emitted = {name: spec for name, spec in specs.items()}
        lua.validate_class_collisions(emitted)
        chart = specs["Chart"]["properties"]
        self.assertNotIn("hovered", chart)
        self.assertNotIn("fill", chart)
        self.assertIn("hovered_index", chart)
        self.assertIn("fill_area", chart)

    def test_event_descriptors_and_removed_any_args(self):
        specs = self.generated_map()
        for class_name, spec in specs.items():
            for event_name, event in spec["events"].items():
                self.assertNotIn("any", event["args"],
                                 "%s.%s" % (class_name, event_name))
        self.assertEqual(specs["Custom"]["events"], {})
        self.assertNotIn("Rcustom_set_paint_callback",
                         lua.generated_event_functions(self.api))
        self.assertIn("Rcustom_set_paint_callback", lua.LUA_RAW_ONLY)
        self.assertIn("Rcustom_set_measure_callback", lua.LUA_RAW_ONLY)
        self.assertIn("Rlist_view_set_item_color_callback", lua.LUA_HANDWRITTEN_EVENTS)
        self.assertNotIn("Rlist_view_set_item_color_callback", lua.LUA_RAW_ONLY)
        self.assertEqual(specs["Table"]["events"]["cell_color"]["returns"], "color")
        self.assertEqual(specs["Table"]["events"]["cell_color"]["color_outputs"],
                         ["r", "g", "b", "a"])
        self.assertEqual(specs["Table"]["events"]["cell_color"]["args"],
                         ["index", "index"])
        self.assertEqual(specs["TextEditor"]["events"]["hover"]["args"],
                         ["index", "index"])
        self.assertEqual(specs["DiffView"]["events"]["line_clicked"]["args"],
                         ["enum:RDiffSide", "number", "bool"])
        self.assertEqual(specs["Table"]["events"]["sort"]["args"],
                         ["index", "bool"])
        self.assertEqual(specs["Chart"]["events"]["slice_clicked"]["args"],
                         ["index", "bool"])
        self.assertEqual(specs["Table"]["methods"]["set_cell"]["args"],
                         ["index", "index", "string"])
        self.assertEqual(specs["Table"]["methods"]["add_row"]["returns"], "index")
        self.assertEqual(specs["Chart"]["methods"]["add_slice"]["returns"], "index")
        self.assertEqual(specs["Chart"]["methods"]["get_cell"]["args"],
                         ["index", "index"])
        self.assertEqual(specs["Plot"]["methods"]["set_series_color"]["args"][0],
                         "index")
        self.assertEqual(specs["Timeline"]["methods"]["add_track"]["returns"], "index")
        self.assertTrue(specs["Timeline"]["methods"]["add_track"].get("id_return"))
        self.assertEqual(specs["Timeline"]["methods"]["set_track_name"]["id_args"], [1])
        self.assertEqual(specs["Timeline"]["methods"]["get_track"]["args"], ["index"])
        self.assertEqual(specs["TileView"]["methods"]["set_selected"]["args"],
                         ["index", "bool"])
        self.assertEqual(specs["Table"]["properties"]["selected"]["kind"], "index")
        self.assertEqual(specs["Chart"]["properties"]["hovered_index"]["kind"],
                         "index")
        self.assertEqual(specs["Table"]["events"]["cell_edited"]["returns"], "accept")
        self.assertEqual(specs["NodeGraph"]["events"]["connect"]["returns"], "accept")
        for class_name, event_name in (
                ("TabView", "close"), ("DockArea", "close")):
            self.assertEqual(specs[class_name]["events"][event_name]["returns"], "close")
        self.assertEqual(specs["TextEditor"]["events"]["hover"]["returns"], "string")
        self.assertEqual(specs["TileView"]["events"]["drag_data"]["returns"], "string")
        self.assertEqual(specs["SystemWebView"]["events"]["event"]["args"],
                         ["enum:RSystemWebViewEvent"])
        self.assertEqual(specs["DiffView"]["events"]["line_clicked"]["args"][0],
                         "enum:RDiffSide")
        self.assertEqual(specs["TreeView"]["events"]["selection_changed"]["args"],
                         ["widget"])
        self.assertEqual(specs["TabView"]["events"]["close"]["args"],
                         ["index", "widget"])
        self.assertEqual(specs["DockArea"]["events"]["close"]["args"], ["widget"])
        text = self.generated_text()
        self.assertNotIn("allow_close", text)

    def test_integer_returning_callback_without_descriptor_fails(self):
        callback = cparse.Callback(
            "RBadCallback", "int",
            [cparse.Param("Rid", "sender"), cparse.Param("void*", "user_data")],
            "", "h")
        setter = cparse.Function(
            "Rdemo_set_bad_callback", "void",
            [cparse.Param("Rid", "widget"),
             cparse.Param("RBadCallback", "callback"),
             cparse.Param("void*", "user_data")], "", "h")
        api = synthetic_api(functions=[setter], callbacks=[callback],
                            enums=[demo_enum()])
        with self.assertRaisesRegex(ValueError, "explicit return descriptor"):
            lua.extract([setter], "DEMO", api)

    def test_property_method_filtering_and_returns(self):
        specs = self.generated_map()
        for class_name, spec in specs.items():
            for prop_name, prop in spec["properties"].items():
                self.assertNotIn(prop.get("kind"), (None, "any"),
                                 "%s.%s" % (class_name, prop_name))
            for method_name, method in spec["methods"].items():
                self.assertNotIn("any", method.get("args", []),
                                 "%s.%s" % (class_name, method_name))
                self.assertNotEqual(method.get("returns"), "any",
                                    "%s.%s" % (class_name, method_name))
        self.assertNotIn("effect", specs["Border"]["properties"])
        self.assertNotIn("native_handle", specs["SystemWebView"]["properties"])
        self.assertNotIn("selected_item", specs["TreeView"]["properties"])
        self.assertNotIn("get_node_user_data", specs["NodeGraph"]["methods"])
        self.assertEqual(specs["BlockEditor"]["methods"]["save"]["returns"], "string")
        self.assertEqual(specs["DockArea"]["methods"]["save_layout"]["returns"], "string")
        self.assertEqual(specs["BlockEditor"]["properties"]["view"]["kind"], "table")

    def test_thirteen_rid_return_methods_are_explicit_widget_returns(self):
        specs = self.generated_map()
        expected = {
            ("DockArea", "float_panel"),
            ("DockArea", "get_panel_window"),
            ("Menu", "add_menu"),
            ("Menu", "add_item"),
            ("Menu", "add_separator"),
            ("Menu", "add_header"),
            ("MenuBar", "add_divider"),
            ("NodeGraph", "get_node_content"),
            ("TabView", "get_tab"),
            ("TreeView", "add_item"),
            ("TreeView", "get_item"),
            ("TreeView", "get_selection"),
            ("TreeView", "get_item_at"),
        }
        actual = {
            (class_name, method_name)
            for class_name, spec in specs.items()
            for method_name, method in spec["methods"].items()
            if method.get("returns") == "widget"
        }
        self.assertEqual(actual, expected)
        self.assertEqual(len(lua.RID_RETURN_METHODS), 13)

    def test_generated_classes_lua_contains_every_generated_class_and_smoke_registration(self):
        specs = self.generated_map()
        self.assertEqual(len(specs), 45)
        path = os.path.join(
            ROOT, "bindings", "luajit", "raven", "generated_classes.lua")
        with open(path, encoding="utf-8") as handle:
            text = handle.read()
        keys = set(re.findall(r"^\t([A-Za-z_]\w*) = \{", text, re.MULTILINE))
        self.assertEqual(keys, set(specs))
        smoke_path = os.path.join(
            ROOT, "bindings", "luajit", "tests", "generated_classes_test.lua")
        with open(smoke_path, encoding="utf-8") as handle:
            smoke = handle.read()
        for name in sorted(specs):
            self.assertIn('"%s"' % name, smoke, name)
        run_path = os.path.join(
            ROOT, "bindings", "luajit", "tests", "run.lua")
        with open(run_path, encoding="utf-8") as handle:
            self.assertIn("tests.generated_classes_test", handle.read())

    def test_out_metadata_and_empty_guards_are_explicit(self):
        specs = self.generated_map()
        for class_name, spec in specs.items():
            for prop_name, prop in spec["properties"].items():
                if "out" in prop:
                    scalars, _names, _fn, out_kinds = prop["out"]
                    self.assertEqual(len(out_kinds), len(scalars),
                                     "%s.%s" % (class_name, prop_name))
        editor = specs["TextEditor"]["properties"]
        self.assertEqual(editor["cursor"]["out"][3], ["index", "index"])
        self.assertEqual(editor["selection"]["out"][3],
                         ["index", "index", "index", "index"])
        self.assertEqual(editor["selection"]["out_result"], "selected")
        self.assertEqual(specs["DatePicker"]["properties"]["date"]["out"][3],
                         ["int", "int", "int"])
        self.assertEqual(specs["Chart"]["properties"]["range"]["out"][3],
                         ["number", "number"])
        self.assertEqual(specs["Image"]["properties"]["frame"]["empty_count_fn"],
                         "Rimage_get_frame_count")
        self.assertEqual(specs["TabView"]["properties"]["active"]["empty_count_fn"],
                         "Rtab_view_get_tab_count")
        self.assertEqual(specs["PdfView"]["properties"]["page"]["empty_count_fn"],
                         "Rpdf_view_get_page_count")
        self.assertEqual(specs["TreeView"]["methods"]["add_item"]["args"][0],
                         "tree_item")
        self.assertEqual(specs["TreeView"]["methods"]["scroll_to_item"]["args"],
                         ["tree_item"])
        self.assertEqual(specs["TreeView"]["methods"]["set_drop_highlight"]["args"][0],
                         "tree_item")
        self.assertEqual(specs["Menu"]["methods"]["open"]["args"][0], "window")

    def test_callback_bool_params_are_audited_in_generated_specs(self):
        self.assertEqual(lua.CALLBACK_BOOL_PARAMS, {
            ("RKeyboardCallback", "visible"),
            ("RExpanderChangedCallback", "expanded"),
            ("RCheckboxChangedCallback", "checked"),
            ("RPlotSeriesCallback", "visible"),
            ("RIslandChangedCallback", "expanded"),
            ("RTableSortCallback", "descending"),
            ("RChartSliceCallback", "selected"),
            ("RDiffViewLineCallback", "in_gutter"),
            ("RXmlReloadCallback", "ok"),
        })
        specs = self.generated_map()
        self.assertEqual(specs["Table"]["events"]["sort"]["args"], ["index", "bool"])
        self.assertEqual(specs["Chart"]["events"]["slice_clicked"]["args"],
                         ["index", "bool"])
        self.assertEqual(specs["DiffView"]["events"]["line_clicked"]["args"],
                         ["enum:RDiffSide", "number", "bool"])

    def test_generation_validates_handwritten_and_inventory(self):
        with mock.patch.object(lua, "HANDWRITTEN", set(lua.HANDWRITTEN) - {"Button"}):
            with self.assertRaisesRegex(ValueError, "Button"):
                lua.validate_callback_inventory(self.api)
        stale = set(lua.INDEX_RETURNS) | {"Rbad_index_return"}
        with mock.patch.object(lua, "INDEX_RETURNS", stale):
            with self.assertRaisesRegex(ValueError, "INDEX_RETURNS names missing function"):
                lua.validate_callback_inventory(self.api)
        bad_param = dict(lua.INDEX_PARAMS)
        bad_param["Rtable_get_column_header"] = {"not_a_parameter"}
        with mock.patch.object(lua, "INDEX_PARAMS", bad_param):
            with self.assertRaisesRegex(ValueError, "has no parameter not_a_parameter"):
                lua.validate_callback_inventory(self.api)


if __name__ == "__main__":
    unittest.main()
