"""The handle mapping shared by the F# and OCaml generators."""

import os
import sys
import unittest
from unittest import mock

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
sys.path.insert(0, HERE)

import bindgen_core as core  # noqa: E402
import cparse  # noqa: E402


class HandleMappingTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.api = cparse.parse(os.path.join(ROOT, "Raven", "include"))
        cls.by_name = {function.name: function for function in cls.api.functions}

    def return_handle(self, name):
        return core.return_handle(self.by_name[name])

    def param_handle(self, function, parameter):
        f = self.by_name[function]
        p = next(p for p in f.params if p.name == parameter)
        return core.param_handle(f, p)

    def test_specific_returns(self):
        self.assertEqual(self.return_handle("Rfont_create"), "font")
        self.assertEqual(self.return_handle("Rtexture_create"), "texture")
        self.assertEqual(self.return_handle("Ricon_get"), "texture")
        self.assertEqual(self.return_handle("Rshader_create"), "shader")
        self.assertEqual(self.return_handle("Reffect_get"), "shader")
        self.assertEqual(self.return_handle("Reffect_find"), "shader")
        self.assertEqual(self.return_handle("Rborder_get_effect"), "shader")
        self.assertEqual(self.return_handle("Rxml_document_create"), "document")
        self.assertEqual(self.return_handle("Rxml_document_get_root"), "xml_node")
        self.assertEqual(self.return_handle("Rxml_node_get_document"), "document")
        self.assertEqual(self.return_handle("Rwidget_get_font"), "font")
        self.assertEqual(self.return_handle("Rwidget_get_xml_node"), "xml_node")
        self.assertEqual(self.return_handle("Rtheme_get_wallpaper"), "texture")

    def test_specific_parameters(self):
        self.assertEqual(self.param_handle("Rfont_set_fallback", "fallback"), "font")
        self.assertEqual(self.param_handle("Rtheme_set_font", "font"), "font")
        self.assertEqual(self.param_handle("Rwindow_set_background", "texture"), "texture")
        self.assertEqual(self.param_handle("Rimage_set_texture", "texture"), "texture")
        self.assertEqual(self.param_handle("Rdraw_text", "font"), "font")
        self.assertEqual(self.param_handle("Rdraw_shader", "shader"), "shader")
        self.assertEqual(
            self.param_handle("Rborder_get_effect", "border"), "widget")

    def test_generic_resource_fallback(self):
        self.assertEqual(self.return_handle("Rtray_create"), "resource")
        self.assertEqual(self.param_handle("Rtray_set_menu", "tray"), "resource")

    def test_only_trays_and_pdf_documents_are_resources(self):
        for function in self.api.functions:
            if function.ret == "Rid":
                if function.name in core.HANDLE_RETURN_TARGETS:
                    continue
                handle = core.return_handle(function)
                if handle == "resource":
                    self.assertTrue(
                        function.name.startswith(("Rtray_", "Rpdf_document_")),
                        "%s returns a resource" % function.name)
            for parameter in function.params:
                if parameter.ctype != "Rid":
                    continue
                if core.param_handle(function, parameter) != "resource":
                    continue
                self.assertTrue(
                    parameter.name in ("tray", "document")
                    or function.name.startswith("Rpdf_document_"),
                    "%s(%s) is a resource" % (function.name, parameter.name))

    def test_pdf_documents_are_resources(self):
        self.assertEqual(self.return_handle("Rpdf_document_create"), "resource")
        self.assertEqual(
            self.param_handle("Rpdf_document_delete", "document"), "resource")
        self.assertEqual(
            self.param_handle("Rpdf_document_save", "document"), "resource")

    def test_widget_find_scope_is_a_target(self):
        f = self.by_name["Rwidget_find"]
        self.assertEqual(core.param_handle(f, f.params[0]), "target")

    def test_xml_node_get_widget_has_an_explicit_target_waiver(self):
        self.assertIn("Rxml_node_get_widget", core.HANDLE_RETURN_TARGETS)
        self.assertNotIn("Rxml_node_get_widget", core.HANDLE_RETURN_OVERRIDES)
        self.assertNotIn("Rxml_node_get_widget", core.WIDGET_RETURNS)
        self.assertNotIn("Rxml_node_get_widget", core.WINDOW_RETURNS)
        function = self.by_name["Rxml_node_get_widget"]
        with self.assertRaisesRegex(ValueError, "Rxml_node_get_widget.*Target"):
            core.return_handle(function)
        core.validate_handle_tables(self.api)

    def test_handle_validation_rejects_bad_return_target_waivers(self):
        waiver = dict(core.HANDLE_RETURN_TARGETS)
        waiver["Rfuture_widget_or_window"] = "returns a Target"
        with mock.patch.object(core, "HANDLE_RETURN_TARGETS", waiver):
            with self.assertRaisesRegex(ValueError, "Rfuture_widget_or_window"):
                core.validate_handle_tables(self.api)
        waiver = dict(core.HANDLE_RETURN_TARGETS)
        waiver["Rinit"] = "not a Rid return"
        with mock.patch.object(core, "HANDLE_RETURN_TARGETS", waiver):
            with self.assertRaisesRegex(ValueError, "Rinit"):
                core.validate_handle_tables(self.api)

    def test_windows_and_widgets_keep_their_kinds(self):
        self.assertEqual(self.return_handle("Rwindow_create"), "window")
        self.assertEqual(self.return_handle("Rxml_document_create_window"), "window")
        self.assertEqual(self.return_handle("Rwidget_create"), "widget")
        self.assertEqual(self.return_handle("Rxml_document_create_widget"), "widget")
        self.assertEqual(self.param_handle("Rwindow_set_owner", "owner"), "window")

    def test_handle_encoding_constants(self):
        self.assertEqual(core.HANDLE_EPOCH_SHIFT, 32)
        self.assertEqual(core.HANDLE_RID_MASK, 0xFFFFFFFF)
        self.assertEqual(core.HANDLE_EPOCH_MASK, 0x3FFFFFFF)
        self.assertTrue(
            (core.HANDLE_EPOCH_MASK << core.HANDLE_EPOCH_SHIFT)
            & core.HANDLE_RID_MASK == 0)

    def test_handle_encoding_matches_the_emitted_bindings(self):
        with open(os.path.join(ROOT, "bindings", "fsharp", "src", "Generated",
                               "Api.fs"), encoding="utf-8") as handle:
            fsharp = handle.read()
        self.assertIn(">>> %d" % core.HANDLE_EPOCH_SHIFT, fsharp)
        self.assertIn("<<< %d" % core.HANDLE_EPOCH_SHIFT, fsharp)
        self.assertIn("0x%08Xu" % core.HANDLE_RID_MASK, fsharp)
        with open(os.path.join(ROOT, "bindings", "ocaml", "src", "api",
                               "internal_handles.ml"), encoding="utf-8") as handle:
            ocaml = handle.read()
        self.assertIn("let epoch_shift = %d" % core.HANDLE_EPOCH_SHIFT, ocaml)
        self.assertIn("let rid_mask = 0x%x" % core.HANDLE_RID_MASK, ocaml)
        self.assertIn("let epoch_mask = 0x%x" % core.HANDLE_EPOCH_MASK, ocaml)
        with open(os.path.join(ROOT, "bindings", "ocaml", "src", "api",
                               "internal.ml"), encoding="utf-8") as handle:
            self.assertIn("include Internal_handles", handle.read())

    def test_a_widget_parameter_wins_over_an_xml_prefix(self):
        # No header has such a function today; the rule guards a mixed one.
        f = cparse.Function(
            "Rxml_node_future", "void",
            [cparse.Param("Rid", "widget"), cparse.Param("Rid", "node")],
            "", "")
        self.assertEqual(core.param_handle(f, f.params[0]), "widget")
        self.assertEqual(core.param_handle(f, f.params[1]), "xml_node")


if __name__ == "__main__":
    unittest.main()
