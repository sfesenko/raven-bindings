"""Direct C stubs for hot OCaml calls."""

import os
import sys
import unittest

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
sys.path.insert(0, HERE)

import cparse  # noqa: E402
import gen_ocaml  # noqa: E402


class OcamlDirectStubTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.api = cparse.parse(os.path.join(ROOT, "Raven", "include"))

    def test_hot_functions_are_direct(self):
        for file, name in [
            ("widget", "Rwidget_create"),
            ("widget", "Rwidget_destroy"),
            ("widget", "Rwidget_find"),
            ("controls", "Rslider_set_value"),
            ("controls", "Rslider_get_value"),
            ("core", "Raction_fire"),
        ]:
            self.assertTrue(gen_ocaml.is_direct(file, name), name)
        self.assertFalse(gen_ocaml.is_direct("controls", "Rtable_get_cell"))

    def test_widget_direct_ml_and_c_cover_rid_enum_and_text(self):
        functions = gen_ocaml.direct_functions(self.api, "widget")
        ml = gen_ocaml.emit_direct_ml(self.api, "widget", functions)
        c = gen_ocaml.emit_direct_c(self.api, "widget", functions)
        self.assertIn("open Raven_common.Types", ml)
        self.assertIn("external rwidget_create : int -> rid", ml)
        self.assertIn("external rwidget_destroy : rid -> unit", ml)
        self.assertIn(
            "external rwidget_find_set : rid -> nativeint -> rid", ml)
        self.assertIn("external rwidget_find_copy : string -> nativeint", ml)
        self.assertIn("let rwidget_find scope name =", ml)
        self.assertIn("CAMLprim value caml_raven_direct_widget__copy", c)
        self.assertIn("CAMLprim value caml_raven_direct_widget__free", c)
        self.assertIn("(RWidgetType)", c)
        self.assertIn("Long_val", c)
        self.assertIn("integers_copy_uint32", c)
        self.assertIn("value type_", c)

    def test_c_parameter_names_avoid_shadowing_value(self):
        controls = gen_ocaml.direct_functions(self.api, "controls")
        c = gen_ocaml.emit_direct_c(self.api, "controls", controls)
        self.assertNotRegex(c, r"\bvalue value\b")
        self.assertIn("Double_val(value_)", c)

    def test_int_and_bool_direct_conversions(self):
        original = list(gen_ocaml.DIRECT_GROUPS["widget"])
        gen_ocaml.DIRECT_GROUPS["widget"] = original + [
            "Rwidget_is_valid", "Rwidget_get_type", "Rwidget_set_enabled"]
        try:
            functions = gen_ocaml.direct_functions(self.api, "widget")
            c = gen_ocaml.emit_direct_c(self.api, "widget", functions)
            self.assertIn("Bool_val", c)
            self.assertIn("Val_bool(result != 0)", c)
            self.assertIn("Val_long", c)
        finally:
            gen_ocaml.DIRECT_GROUPS["widget"] = original

    def test_float_and_leading_text_arguments_emit_conversions(self):
        controls = gen_ocaml.direct_functions(self.api, "controls")
        controls_c = gen_ocaml.emit_direct_c(self.api, "controls", controls)
        self.assertIn("Double_val", controls_c)
        self.assertIn("caml_copy_double", controls_c)

        core = gen_ocaml.direct_functions(self.api, "core")
        core_ml = gen_ocaml.emit_direct_ml(self.api, "core", core)
        self.assertIn(
            "external raction_fire_set : nativeint -> rid -> unit", core_ml)
        self.assertIn("let raction_fire name sender =", core_ml)

    def test_direct_validation_rejects_wrapped_signature(self):
        original = list(gen_ocaml.DIRECT_GROUPS["widget"])
        gen_ocaml.DIRECT_GROUPS["widget"] = original + ["Rwidget_add_child"]
        try:
            with self.assertRaisesRegex(ValueError, "needs a wrapper"):
                gen_ocaml.direct_functions(self.api, "widget")
        finally:
            gen_ocaml.DIRECT_GROUPS["widget"] = original

    def test_direct_validation_rejects_nullable_text(self):
        original = list(gen_ocaml.DIRECT_GROUPS["widget"])
        gen_ocaml.DIRECT_GROUPS["widget"] = original + ["Rlanguage_for_file"]
        try:
            with self.assertRaisesRegex(ValueError, "text may be NULL"):
                gen_ocaml.direct_functions(self.api, "widget")
        finally:
            gen_ocaml.DIRECT_GROUPS["widget"] = original
