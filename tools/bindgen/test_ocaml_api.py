"""Idiomatic OCaml tables: nullable text, optional handles and results."""

import os
import sys
import unittest
from types import SimpleNamespace
from unittest import mock

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
sys.path.insert(0, HERE)

import cparse  # noqa: E402
import gen_ocaml  # noqa: E402


class OcamlApiTablesTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.api = cparse.parse(os.path.join(ROOT, "Raven", "include"))
        cls.by_name = {f.name: f for f in cls.api.functions}

    def function(self, name):
        return self.by_name[name]

    def idiomatic(self, file, name):
        return gen_ocaml.idiomatic_function(self.api, file, self.function(name))

    def test_nullable_text_parameters(self):
        for file, name, parameter in (
                ("controls", "Rtree_view_set_drag_type", "type"),
                ("tools", "Rnode_graph_add_output", "type")):
            f = self.function(name)
            p = next(p for p in f.params if p.name == parameter)
            self.assertEqual(
                gen_ocaml.type_expr(self.api, p.ctype, "arg", f.name, p.name),
                "string option",
                "%s(%s)" % (name, parameter))
            self.assertEqual(
                gen_ocaml.typ_expr(self.api, p.ctype, "arg", f.name, p.name),
                "string_opt",
                "%s(%s)" % (name, parameter))
            call = gen_ocaml.public_call(self.api, f)
            self.assertIn("string option", [p[1] for p in call["params"]])
            wrapper = self.idiomatic(file, name)
            self.assertIsNotNone(wrapper)
            self.assertIn("string option", [p[1] for p in wrapper["params"]])

    def test_nullable_text_table_is_option_everywhere(self):
        for function, parameter in gen_ocaml.NULLABLE_CSTR_ARGS:
            f = self.by_name[function]
            p = next(p for p in f.params if p.name == parameter)
            self.assertEqual(
                gen_ocaml.type_expr(self.api, p.ctype, "arg", f.name, p.name),
                "string option",
                "%s(%s)" % (function, parameter))

    def test_float_panel_reports_failure(self):
        wrapper = self.idiomatic("shell", "Rdock_area_float_panel")
        self.assertIsNotNone(wrapper)
        self.assertTrue(wrapper["create"])
        self.assertEqual(wrapper["result"], "(Types.window, Error.t) result")

    def test_optional_handle_parameters(self):
        for file, name, parameter, expected in (
                ("widget", "Rwidget_set_context_menu", "menu", "Types.widget option"),
                ("resources", "Rfont_set_fallback", "fallback", "Types.font option")):
            wrapper = self.idiomatic(file, name)
            self.assertIsNotNone(wrapper)
            types = {p[0]: p[1] for p in wrapper["params"]}
            self.assertEqual(types[parameter], expected, "%s(%s)" % (name, parameter))
            self.assertTrue(
                any("Raven_common.Types.r_invalid_id" in conversion
                    for _label, conversion in wrapper["call_args"]),
                "%s(%s) conversion" % (name, parameter))

    def test_handle_parameters_guard_before_the_native_call(self):
        wrapper = self.idiomatic("window", "Rwindow_get_title")
        self.assertIsNotNone(wrapper)
        self.assertTrue(wrapper["guards"])
        lines = gen_ocaml.render_idiomatic(
            self.api, self.function("Rwindow_get_title"), wrapper)
        self.assertIn('if not ((Internal.is_valid_window window)) then ""',
                      "\n".join(lines))

    def test_creator_with_handle_parameters_returns_an_invalid_handle_error(self):
        wrapper = self.idiomatic("widget", "Rwidget_add_child")
        self.assertIsNotNone(wrapper)
        self.assertTrue(wrapper["guards"])
        lines = gen_ocaml.render_idiomatic(
            self.api, self.function("Rwidget_add_child"), wrapper)
        self.assertIn("Error (Error.invalid_handle \"Rwidget_add_child\")",
                      "\n".join(lines))

    def test_every_handle_has_generated_equality_and_hash(self):
        text = gen_ocaml.emit_idiomatic_types_ml(self.api)
        interface = gen_ocaml.emit_idiomatic_types_mli(self.api)
        for handle in gen_ocaml.IDIOMATIC_HANDLES:
            self.assertIn("let equal_%s " % handle, text)
            self.assertIn("let hash_%s " % handle, text)
            self.assertIn("val equal_%s :" % handle, interface)
            self.assertIn("val hash_%s :" % handle, interface)

    def wrapper_for(self, name):
        f = self.function(name)
        for file, _module, functions in gen_ocaml.grouped_functions(self.api):
            if any(item.name == name for item in functions):
                wrapper = gen_ocaml.idiomatic_function(self.api, file, f)
                return f, wrapper
        self.fail("no module for %s" % name)

    def test_transactional_wrappers_use_lifecycle_helpers(self):
        expected = {
            "Rwidget_destroy": ["Internal.destroy_widget widget"],
            "Rtree_item_destroy": ["Internal.destroy_tree_item item"],
            "Rwindow_destroy": ["Internal.destroy_window window"],
            "Rwidget_clear_children": ["Internal.clear_widget_children parent"],
            "Rwindow_set_content": [
                "Internal.set_window_content ~window ~widget",
            ],
            "Rtree_view_clear_items": [
                "Internal.clear_tree_view_items tree_view",
            ],
            "Rdialog_close": ["Internal.dialog_close widget result"],
            "Rpopup_close": ["Internal.popup_close widget result"],
            "Rwindow_close_popups": [
                "Internal.close_window_popups window",
            ],
            "Rdock_area_close_panel": [
                "Internal.dock_area_close_panel ~area ~panel",
            ],
            "Rfont_destroy": ["Internal.destroy_font font"],
            "Rtexture_destroy": ["Internal.destroy_texture texture"],
            "Rshader_destroy": ["Internal.destroy_shader shader"],
            "Rtray_destroy": ["Internal.destroy_tray tray"],
            "Rpdf_document_delete": [
                "Internal.destroy_pdf_document document",
            ],
            "Rxml_document_destroy": ["Internal.destroy_document document"],
            "Rwindow_set_owner": [
                "Internal.set_window_owner ~window ~owner",
            ],
            "Rwindow_set_island": [
                "Internal.set_window_island ~window ~widget",
            ],
        }
        for name, body in expected.items():
            f, wrapper = self.wrapper_for(name)
            self.assertIsNotNone(wrapper, name)
            self.assertEqual(wrapper["body"], body, name)
            text = "\n".join(gen_ocaml.render_idiomatic(
                self.api, f, wrapper))
            self.assertIn(body[0], text)
            self.assertNotIn("mark_widget_destroyed", text, name)
            self.assertNotIn("mark_font_destroyed", text, name)
        # No destroy wrapper bypasses the centralized tag-aware dispatch.
        for name in ("Rwidget_destroy", "Rtree_item_destroy"):
            f, wrapper = self.wrapper_for(name)
            text = "\n".join(gen_ocaml.render_idiomatic(
                self.api, f, wrapper))
            self.assertNotIn("r_widget.rwidget_destroy", text.lower())
            self.assertNotIn("r_tree_item_destroy", text)

    def test_add_child_snapshots_and_prunes_only_after_success(self):
        for name, raw_call in (
                ("Rwidget_add_child", "rwidget_add_child"),
                ("Rwidget_insert_child", "rwidget_insert_child")):
            f, wrapper = self.wrapper_for(name)
            self.assertIsNotNone(wrapper, name)
            self.assertTrue(wrapper["body"], name)
            text = "\n".join(gen_ocaml.render_idiomatic(
                self.api, f, wrapper))
            self.assertIn("Internal.require_ui_thread", text, name)
            self.assertIn("Internal.collect_replaced_children", text, name)
            self.assertIn("Internal.clear_last_error", text, name)
            self.assertIn("Internal.add_child_result", text, name)
            self.assertIn("Internal.prune_destroyed_widgets stale", text, name)
            self.assertIn("Raw_widget." + raw_call, text, name)
            self.assertLess(text.index("collect_replaced_children"),
                            text.index("Internal.clear_last_error"), name)
            self.assertLess(text.index("Internal.clear_last_error"),
                            text.index("Raw_widget." + raw_call), name)
            self.assertLess(text.index("Raw_widget." + raw_call),
                            text.index("Internal.add_child_result"), name)
            self.assertLess(text.index("Internal.add_child_result"),
                            text.index("prune_destroyed_widgets"), name)

    def test_window_close_uses_snapshot_cleanup_helper(self):
        f, wrapper = self.wrapper_for("Rwindow_close")
        self.assertIsNotNone(wrapper)
        self.assertEqual(wrapper["body"], ["Internal.close_window window"])
        text = "\n".join(gen_ocaml.render_idiomatic(self.api, f, wrapper))
        self.assertIn("Internal.close_window window", text)

    def test_wrapper_body_table_names_existing_functions(self):
        for name in gen_ocaml.WRAPPER_BODIES:
            self.assertIn(name, self.by_name)
            _f, wrapper = self.wrapper_for(name)
            self.assertIsNotNone(wrapper, name)

    def test_popup_snapshot_table_names_existing_functions(self):
        for name, expression in gen_ocaml.POPUP_SNAPSHOT_CALLS.items():
            self.assertIn(name, self.by_name, name)
            _f, wrapper = self.wrapper_for(name)
            self.assertIsNotNone(wrapper, name)
            self.assertEqual(wrapper["popup_snapshot"], expression, name)
            text = "\n".join(gen_ocaml.render_idiomatic(
                self.api, _f, wrapper))
            self.assertIn("Internal.finish_popup_snapshots", text, name)
            self.assertLess(text.index(expression),
                            text.index("Internal.finish_popup_snapshots"),
                            name)

    def test_popup_snapshot_table_covers_public_popup_closers(self):
        import re

        def functions_of(source):
            with open(os.path.join(ROOT, source), encoding="utf-8") as handle:
                text = handle.read()
            text = re.sub(r"/\*.*?\*/", "", text, flags=re.S)
            text = re.sub(r"//[^\n]*", "", text)
            funcs = {}
            pattern = re.compile(
                r"(?m)^[ \t]*(?:static\s+)?"
                r"(?:[A-Za-z_][\w \t\*]*?)\b(rvn_\w+|R[a-z]\w*)"
                r"\s*\([^;{}]*\)\s*\{")
            for match in pattern.finditer(text):
                name = match.group(1)
                start = match.end() - 1
                depth = 0
                index = start
                while index < len(text):
                    char = text[index]
                    if char == "{":
                        depth += 1
                    elif char == "}":
                        depth -= 1
                        if depth == 0:
                            break
                    index += 1
                funcs[name] = text[start + 1:index]
            names = set(funcs)
            return {
                name: {
                    ident
                    for ident in re.findall(r"\b([A-Za-z_]\w*)\s*\(", body)
                    if ident in names and ident != name
                }
                for name, body in funcs.items()
            }

        covered = (set(gen_ocaml.POPUP_SNAPSHOT_CALLS)
                   | set(gen_ocaml.WRAPPER_BODIES)
                   | set(gen_ocaml.OCAML_RAW_ONLY))
        sources = (
            "Raven/src/widgets/text_editor.c",
            "Raven/src/widgets/combo_box.c",
            "Raven/src/widgets/date_picker.c",
            "Raven/src/widgets/menu.c",
            "Raven/src/widgets/color_picker.c",
            "Raven/src/widgets/dialogs.c",
            "Raven/src/widget/widget.c",
        )
        targets = {
            "rvn_window_close_popup",
            "rvn_window_close_popups",
            "rvn_ed_complete_close",
        }
        for source in sources:
            calls = functions_of(source)
            reachable = set(targets)
            changed = True
            while changed:
                changed = False
                for name, callees in calls.items():
                    if name not in reachable and callees & reachable:
                        reachable.add(name)
                        changed = True
            for name in sorted(reachable):
                if re.match(r"^R[a-z]", name):
                    self.assertIn(name, covered, source)
        # The window implementation also closes popups from layout/paint and
        # notch hooks; audit its direct public popup-closing entry points
        # explicitly instead of requiring snapshots on every window setter.
        window_source = "Raven/src/widget/window.c"
        calls = functions_of(window_source)
        direct = {
            name
            for name, callees in calls.items()
            if re.match(r"^R[a-z]", name) and callees & targets
        }
        self.assertEqual(
            direct,
            {"Rwindow_close_popups", "Rwindow_set_picture_in_picture",
             "Rset_ui_scale"},
            window_source)
        for name in sorted(direct):
            self.assertIn(name, covered, window_source)


    def test_window_wrappers_note_the_window_and_track_returned_handles(self):
        f, wrapper = self.wrapper_for("Rwindow_set_title")
        text = "\n".join(gen_ocaml.render_idiomatic(self.api, f, wrapper))
        self.assertIn("Internal.note_window_raw", text)
        f, wrapper = self.wrapper_for("Rwindow_get_inspector")
        text = "\n".join(gen_ocaml.render_idiomatic(self.api, f, wrapper))
        self.assertIn("Internal.track_window_rid", text)
        self.assertIn("Internal.note_window_raw", text)

    def test_unsupported_result_default_is_a_generation_error(self):
        for type_name in (
                "Opaque_unknown", "int -> int", "char",
                "Types.Not_a_module", "Raven_common.Types.unknown",
                "int * Opaque_unknown"):
            with self.assertRaises(ValueError) as raised:
                gen_ocaml.ocaml_default_expr(type_name, "Rboxed_weird")
            message = str(raised.exception)
            self.assertIn("Rboxed_weird", message, type_name)
            self.assertIn(type_name.split(" * ")[-1], message, type_name)
            self.assertNotIn("Obj.magic", message)
        for type_name in (
                "unit", "bool", "int", "float", "string",
                "Types.window option", "(Types.widget, Error.t) result",
                "Types.Widget_type.t", "Types.window",
                "Raven_common.Types.r_memory_stats structure",
                "int * string"):
            self.assertNotIn("Obj.magic",
                             gen_ocaml.ocaml_default_expr(
                                 type_name, "Rsupported"))

    def test_missing_nullable_table_entry_is_rejected(self):
        entry = ("Rtree_view_set_drag_type", "type")
        gen_ocaml.NULLABLE_CSTR_ARGS.remove(entry)
        try:
            with self.assertRaises(ValueError):
                gen_ocaml.check_nullable_tables(self.api)
        finally:
            gen_ocaml.NULLABLE_CSTR_ARGS.add(entry)

    def test_internal_unsigned_conversion_bounds(self):
        path = os.path.join(ROOT, "bindings", "ocaml", "src", "api",
                            "internal.ml")
        with open(path, encoding="utf-8") as handle:
            text = handle.read()
        self.assertNotIn("value > max_int", text)
        self.assertNotIn("event_window_close", text)
        self.assertNotIn("event_core_device_reset", text)
        self.assertNotIn("event_xml_reload", text)
        start = text.index("let size_t_of_int")
        end = text.index("(* Called by the generated destroy", start)
        section = text[start:end]
        self.assertIn("if value < 0 then", section)
        self.assertIn(
            "Unsigned.Size_t.compare value (Unsigned.Size_t.of_int max_int) > 0",
            section)
        self.assertIn(
            "Unsigned.UInt64.compare value (Unsigned.UInt64.of_int max_int) > 0",
            section)
        self.assertIn("let int_of_size_t", section)
        self.assertIn("let int_of_uint64", section)

    def test_typed_elsewhere_callback_cannot_get_generated_wrapper(self):
        original = gen_ocaml.idiomatic_function
        target = "Rbutton_set_clicked_callback"
        self.assertIn(target, gen_ocaml.OCAML_TYPED_ELSEWHERE)

        def fake(api, file, function):
            if function.name == target:
                return {"name": "fake"}
            return original(api, file, function)

        with mock.patch.object(gen_ocaml, "idiomatic_function",
                               side_effect=fake):
            with self.assertRaisesRegex(ValueError, target):
                gen_ocaml.validate_callback_inventory(self.api)

    def test_typed_elsewhere_source_references_are_validated(self):
        with mock.patch.dict(
                gen_ocaml.OCAML_TYPED_ELSEWHERE,
                {"Raction_bind": "Missing.ml action_bind"}):
            with self.assertRaisesRegex(ValueError, "Missing.ml"):
                gen_ocaml.validate_callback_inventory(self.api)
        with mock.patch.dict(
                gen_ocaml.OCAML_TYPED_ELSEWHERE,
                {"Raction_bind": "Events.ml"}):
            with self.assertRaisesRegex(ValueError, "Raction_bind"):
                gen_ocaml.validate_callback_inventory(self.api)

    def test_size_t_and_uint64_wrappers(self):
        set_size = self.idiomatic("controls", "Rmap_view_set_cache_size")
        self.assertIsNotNone(set_size)
        self.assertEqual(
            set_size["params"],
            [("map", "Types.widget", None), ("bytes", "int", None)])
        self.assertEqual(set_size["result"], "unit")
        self.assertEqual(
            set_size["pre"],
            ['let bytes = Internal.size_t_of_int ~what:"Rmap_view_set_cache_size" bytes in'])
        self.assertEqual(
            set_size["call_args"],
            [(None, "Internal.widget_raw_rid map"), (None, "bytes")])
        text = "\n".join(gen_ocaml.render_idiomatic(
            self.api, self.function("Rmap_view_set_cache_size"), set_size))
        self.assertIn("Internal.size_t_of_int", text)
        self.assertIn("Raw_controls.rmap_view_set_cache_size", text)
        self.assertLess(text.index("Internal.size_t_of_int"),
                        text.index("Internal.is_valid_widget"))
        self.assertLess(text.index("Internal.is_valid_widget"),
                        text.index("Raw_controls.rmap_view_set_cache_size"))

        usage = self.idiomatic("controls", "Rmap_view_get_cache_usage")
        self.assertIsNotNone(usage)
        self.assertEqual(usage["params"], [("map", "Types.widget", None)])
        self.assertEqual(usage["result"], "int")
        text = "\n".join(gen_ocaml.render_idiomatic(
            self.api, self.function("Rmap_view_get_cache_usage"), usage))
        self.assertIn("Internal.int_of_size_t", text)
        self.assertIn('if not ((Internal.is_valid_widget map)) then 0', text)
        self.assertLess(text.index("Raw_controls.rmap_view_get_cache_usage"),
                        text.index("Internal.int_of_size_t"))

        limits = self.idiomatic("script", "Rscript_set_limits")
        self.assertIsNotNone(limits)
        self.assertEqual(
            [param[:2] for param in limits["params"]],
            [("max_instructions", "int"), ("max_depth", "int"),
             ("max_memory", "int")])
        self.assertEqual(
            [param[2] for param in limits["params"]],
            ["max_instructions", "max_depth", "max_memory"])
        self.assertEqual(limits["result"], "unit")
        self.assertEqual(
            limits["pre"],
            ['let max_memory = Internal.size_t_of_int ~what:"Rscript_set_limits" max_memory in'])
        text = "\n".join(gen_ocaml.render_idiomatic(
            self.api, self.function("Rscript_set_limits"), limits))
        self.assertIn("(Unsigned.UInt32.of_int max_instructions)", text)
        self.assertIn("(max_memory)", text)
        self.assertNotIn("~max_instructions:", text.split("Raw_script.rscript_set_limits", 1)[1])
        self.assertLess(text.index("Internal.size_t_of_int"),
                        text.index("Raw_script.rscript_set_limits"))

    def test_size_t_raw_types_stay_unsigned(self):
        set_size = self.function("Rmap_view_set_cache_size")
        params = {p.name: p for p in set_size.params}
        self.assertEqual(
            gen_ocaml.type_expr(self.api, params["bytes"].ctype, "arg",
                                set_size.name, "bytes"),
            "Unsigned.size_t")
        usage = self.function("Rmap_view_get_cache_usage")
        self.assertEqual(
            gen_ocaml.type_expr(self.api, usage.ret, "return", usage.name),
            "Unsigned.size_t")
        limits = self.function("Rscript_set_limits")
        params = {p.name: p for p in limits.params}
        self.assertEqual(
            gen_ocaml.type_expr(self.api, params["max_memory"].ctype, "arg",
                                limits.name, "max_memory"),
            "Unsigned.size_t")
        self.assertIn("val rmap_view_set_cache_size : rid -> Unsigned.size_t -> unit",
                      gen_ocaml.emit_interface(self.api, "controls",
                                               [set_size]))
        self.assertIn("val rmap_view_get_cache_usage : rid -> Unsigned.size_t",
                      gen_ocaml.emit_interface(self.api, "controls", [usage]))
        self.assertIn(
            "val rscript_set_limits : Unsigned.uint32 -> int -> Unsigned.size_t -> unit",
            gen_ocaml.emit_interface(self.api, "script", [limits]))

    def test_synthetic_uint64_wrapper_checks_argument_and_result(self):
        f = cparse.Function(
            "Rscript_probe_uint64", "uint64_t",
            [cparse.Param("uint64_t", "value")], "", "")
        wrapper = gen_ocaml.idiomatic_function(self.api, "script", f)
        self.assertIsNotNone(wrapper)
        self.assertEqual(wrapper["params"], [("value", "int", None)])
        self.assertEqual(wrapper["result"], "int")
        self.assertEqual(
            wrapper["pre"],
            ['let value = Internal.uint64_of_int ~what:"Rscript_probe_uint64" value in'])
        text = "\n".join(gen_ocaml.render_idiomatic(self.api, f, wrapper))
        self.assertIn("Internal.uint64_of_int ~what:\"Rscript_probe_uint64\" value", text)
        self.assertIn("Internal.int_of_uint64 ~what:\"Rscript_probe_uint64\" raw_value", text)
        self.assertLess(text.index("Internal.uint64_of_int"),
                        text.index("Raw_script.rscript_probe_uint64"))
        self.assertLess(text.index("Raw_script.rscript_probe_uint64"),
                        text.index("Internal.int_of_uint64"))

    def test_synthetic_uint64_out_parameter_converts_result(self):
        f = cparse.Function(
            "Rscript_probe_out_uint64", "int",
            [cparse.Param("uint64_t*", "size")], "", "")
        wrapper = gen_ocaml.idiomatic_function(self.api, "script", f)
        self.assertIsNotNone(wrapper)
        self.assertEqual(wrapper["result"], "int * int")
        self.assertIn('Internal.int_of_uint64 ~what:"Rscript_probe_out_uint64"',
                      "\n".join(gen_ocaml.render_idiomatic(self.api, f, wrapper)))

    def test_stale_handle_defaults_for_converted_numeric_results(self):
        self.assertEqual(gen_ocaml.ocaml_default_expr("int", "Rexample"), "0")
        usage = self.idiomatic("controls", "Rmap_view_get_cache_usage")
        self.assertEqual(gen_ocaml.ocaml_default_expr(usage["result"], "Rmap_view_get_cache_usage"),
                         "0")

    def test_handle_metadata_drives_types_and_internal_module(self):
        metadata = gen_ocaml.HANDLE_METADATA
        snapshot = list(metadata.items())
        try:
            metadata["probe"] = {
                "doc": "A probe handle.\nSecond line.",
                "ocaml_type": "probe",
            }
            mli = gen_ocaml.emit_idiomatic_types_mli(self.api)
            ml = gen_ocaml.emit_idiomatic_types_ml(self.api)
            internal = gen_ocaml.emit_internal_handles(self.api)
            self.assertIn("(** A probe handle.\n    Second line. *)", mli)
            self.assertIn("type probe", mli)
            self.assertIn("val equal_probe : probe -> probe -> bool", mli)
            self.assertIn("val hash_probe : probe -> int", mli)
            self.assertIn("type probe", ml)
            self.assertIn('external probe_to_packed : probe -> int = "%identity"', ml)
            self.assertIn("let equal_probe left right", ml)
            self.assertIn('external probe_to_packed : Types.probe -> int = "%identity"',
                          internal)
            self.assertIn('external probe_of_packed : int -> Types.probe = "%identity"',
                          internal)
            self.assertIn("let destroyed_probes = Atomic.make Packed_set.empty", internal)
            self.assertIn("destroyed_probes;", internal)
            self.assertIn("let probe_of_rid rid = probe_of_packed (handle_of_rid rid)",
                          internal)
            self.assertIn("let probe_to_rid handle =", internal)
            self.assertIn("rid_of_packed_with destroyed_probes (probe_to_packed handle)",
                          internal)
            self.assertIn("let probe_raw_rid handle =", internal)
            self.assertIn("let is_valid_probe handle =", internal)
            self.assertIn("let mark_probe_destroyed handle =", internal)

            metadata["probe"]["doc"] = "A changed probe handle."
            changed = gen_ocaml.emit_idiomatic_types_mli(self.api)
            self.assertIn("(** A changed probe handle. *)", changed)
            self.assertNotIn("A probe handle.", changed)

            del metadata["probe"]
            removed_mli = gen_ocaml.emit_idiomatic_types_mli(self.api)
            removed_ml = gen_ocaml.emit_idiomatic_types_ml(self.api)
            removed_internal = gen_ocaml.emit_internal_handles(self.api)
            for text in (removed_mli, removed_ml, removed_internal):
                self.assertNotIn("probe", text)
        finally:
            metadata.clear()
            metadata.update(snapshot)

    def test_handle_metadata_is_validated(self):
        metadata = gen_ocaml.HANDLE_METADATA
        snapshot = list(metadata.items())
        try:
            metadata["bad"] = {"doc": "No type."}
            with self.assertRaises(ValueError):
                gen_ocaml.validate_handle_metadata()
            metadata["bad"] = {"doc": "Duplicate.", "ocaml_type": "window"}
            with self.assertRaises(ValueError):
                gen_ocaml.validate_handle_metadata()
            metadata["bad"] = {"doc": "", "ocaml_type": "bad"}
            with self.assertRaises(ValueError):
                gen_ocaml.validate_handle_metadata()
        finally:
            metadata.clear()
            metadata.update(snapshot)

    def test_generated_handle_modules_match_the_table(self):
        base = os.path.join(ROOT, "bindings", "ocaml", "src", "api")
        with open(os.path.join(base, "types.ml"), encoding="utf-8") as handle:
            types_ml = handle.read()
        with open(os.path.join(base, "types.mli"), encoding="utf-8") as handle:
            types_mli = handle.read()
        with open(os.path.join(base, "internal_handles.ml"), encoding="utf-8") as handle:
            internal = handle.read()
        with open(os.path.join(base, "internal.ml"), encoding="utf-8") as handle:
            self.assertIn("include Internal_handles", handle.read())
        for kind, data in gen_ocaml.HANDLE_METADATA.items():
            ocaml_type = data["ocaml_type"]
            self.assertIn("type %s" % ocaml_type, types_mli)
            self.assertIn("type %s" % ocaml_type, types_ml)
            self.assertIn("val equal_%s : %s -> %s -> bool"
                          % (kind, ocaml_type, ocaml_type), types_mli)
            self.assertIn("val hash_%s : %s -> int" % (kind, ocaml_type), types_mli)
            self.assertIn('external %s_to_packed : %s -> int = "%%identity"'
                          % (kind, ocaml_type), types_ml)
            self.assertIn("let equal_%s left right" % kind, types_ml)
            self.assertIn("let hash_%s value" % kind, types_ml)
            self.assertIn('external %s_to_packed : Types.%s -> int = "%%identity"'
                          % (kind, ocaml_type), internal)
            self.assertIn('external %s_of_packed : int -> Types.%s = "%%identity"'
                          % (kind, ocaml_type), internal)
            self.assertIn("let destroyed_%ss = Atomic.make Packed_set.empty" % kind,
                          internal)
            self.assertIn("let %s_of_rid rid = %s_of_packed (handle_of_rid rid)"
                          % (kind, kind), internal)
            self.assertIn("let %s_to_rid handle =" % kind, internal)
            self.assertIn("let %s_raw_rid handle =" % kind, internal)
            self.assertIn("let is_valid_%s handle =" % kind, internal)
            self.assertIn("let mark_%s_destroyed handle =" % kind, internal)

    def test_every_enum_value_maps_both_ways(self):
        text = gen_ocaml.emit_idiomatic_types_ml(self.api)
        for enum in self.api.enums:
            module = gen_ocaml.enum_module(enum.name)
            start = text.index("module %s = struct" % module)
            end = text.index("\nend\n", start)
            block = text[start:end]
            if not enum.flags:
                self.assertIn("| value -> Unknown value", block, enum.name)
            for item, value, _doc in enum.items:
                variant = gen_ocaml.enum_variant(enum, item)
                if enum.flags:
                    self.assertIn("  let %s = %d" % (variant.lower(), value),
                                  block, "%s.%s" % (enum.name, item))
                else:
                    self.assertIn("    | %d -> %s" % (value, variant),
                                  block, "%s.%s" % (enum.name, item))
                    self.assertIn("    | %s -> %d" % (variant, value),
                                  block, "%s.%s" % (enum.name, item))


def synthetic_enum_api(enum):
    return SimpleNamespace(
        version="test", enums=[enum], structs=[], callbacks=[], defines=[],
        functions=[], opaque=[], typedefs={}, enum_items={})


class OcamlEnumValidationTest(unittest.TestCase):
    def test_duplicate_enum_values_are_rejected(self):
        enum = cparse.Enum(
            "RDemo", [("R_DEMO_FIRST", 7, ""), ("R_DEMO_SECOND", 7, "")],
            "", "h")
        api = synthetic_enum_api(enum)
        with self.assertRaisesRegex(
                ValueError,
                r"RDemo: duplicate enum value 7 \(R_DEMO_FIRST, R_DEMO_SECOND\)"):
            gen_ocaml.emit_idiomatic_types_ml(api)
        real = cparse.parse(os.path.join(ROOT, "Raven", "include"))
        real.enums.append(enum)
        with self.assertRaisesRegex(ValueError, "duplicate enum value"):
            gen_ocaml.generate(real)

    def test_duplicate_variant_names_are_rejected(self):
        enum = cparse.Enum(
            "RDemo", [("R_DEMO_FOO", 1, ""), ("R_DEMO_foo", 2, "")],
            "", "h")
        api = synthetic_enum_api(enum)
        with self.assertRaisesRegex(
                ValueError,
                r"RDemo: duplicate enum variant 'Foo' \(R_DEMO_FOO, R_DEMO_foo\)"):
            gen_ocaml.emit_idiomatic_types_mli(api)
        real = cparse.parse(os.path.join(ROOT, "Raven", "include"))
        real.enums.append(enum)
        with self.assertRaisesRegex(ValueError, "duplicate enum variant"):
            gen_ocaml.generate(real)

    def test_duplicate_flag_values_are_rejected(self):
        enum = cparse.Enum(
            "RDemoFlags", [("R_DEMO_FLAG_A", 1, ""), ("R_DEMO_FLAG_B", 1, "")],
            "", "h")
        enum.flags = True
        with self.assertRaisesRegex(ValueError, "duplicate enum value 1"):
            gen_ocaml.emit_idiomatic_types_ml(synthetic_enum_api(enum))

    def test_real_enums_have_unique_values_and_variants(self):
        api = cparse.parse(os.path.join(ROOT, "Raven", "include"))
        gen_ocaml.validate_enum_mappings(api)


if __name__ == "__main__":
    unittest.main()
