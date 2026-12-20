"""Idiomatic OCaml tables: nullable text, optional handles and results."""

import os
import sys
import unittest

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

    def test_destroy_wrappers_mark_and_prune(self):
        expected = {
            "Rwidget_destroy": ["Internal.after_widget_destroy widget"],
            "Rtree_item_destroy": ["Internal.after_widget_destroy item"],
            "Rwindow_destroy": ["Internal.after_window_destroy window"],
            "Rfont_destroy": ["Internal.mark_font_destroyed font"],
            "Rtexture_destroy": ["Internal.mark_texture_destroyed texture"],
            "Rshader_destroy": ["Internal.mark_shader_destroyed shader"],
            "Rtray_destroy": ["Internal.mark_resource_destroyed tray"],
            "Rpdf_document_delete": [
                "Internal.mark_resource_destroyed document",
            ],
            "Rxml_document_destroy": [
                "Internal.mark_document_destroyed document",
            ],
        }
        for name, hooks in expected.items():
            f = self.function(name)
            wrapper = None
            for file, _module, functions in gen_ocaml.grouped_functions(self.api):
                if any(item.name == name for item in functions):
                    wrapper = gen_ocaml.idiomatic_function(self.api, file, f)
                    break
            self.assertIsNotNone(wrapper, name)
            self.assertEqual(wrapper["after_call"], hooks, name)
            text = "\n".join(gen_ocaml.render_idiomatic(
                self.api, f, wrapper))
            self.assertLess(text.index("Raw_"), text.index(hooks[0]))
            for hook in hooks:
                self.assertIn(hook, text)

    def test_missing_nullable_table_entry_is_rejected(self):
        entry = ("Rtree_view_set_drag_type", "type")
        gen_ocaml.NULLABLE_CSTR_ARGS.remove(entry)
        try:
            with self.assertRaises(ValueError):
                gen_ocaml.check_nullable_tables(self.api)
        finally:
            gen_ocaml.NULLABLE_CSTR_ARGS.add(entry)


if __name__ == "__main__":
    unittest.main()
