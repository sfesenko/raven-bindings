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
