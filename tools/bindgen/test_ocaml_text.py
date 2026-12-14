"""Text-return fast path of the OCaml generator."""

import os
import sys
import unittest

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
sys.path.insert(0, HERE)

import cparse  # noqa: E402
import gen_ocaml  # noqa: E402


class OcamlTextReturnTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.api = cparse.parse(os.path.join(ROOT, "Raven", "include"))
        cls.by_name = {f.name: f for f in cls.api.functions}

    def function(self, name):
        return self.by_name[name]

    def test_non_null_text_return_uses_builtin_string_opt(self):
        f = self.function("Rlabel_get_text")
        self.assertEqual(
            gen_ocaml.type_expr(self.api, f.ret, "return", f.name), "string")
        self.assertEqual(
            gen_ocaml.typ_expr(self.api, f.ret, "return", f.name), "string_opt")
        call = gen_ocaml.public_call(self.api, f, raw_text_option=True)
        self.assertEqual(call["result"], "string")
        self.assertEqual(
            call["results"][0][1],
            "Raven_common.Helpers.text_of_opt result")
        self.assertTrue(call["wrapper"])

    def test_nullable_text_return_stays_option(self):
        f = self.function("Ricon_get_name")
        self.assertEqual(
            gen_ocaml.type_expr(self.api, f.ret, "return", f.name),
            "string option")
        call = gen_ocaml.public_call(self.api, f, raw_text_option=True)
        self.assertEqual(call["results"][0][1], "result")
        self.assertFalse(call["wrapper"])

    def test_nullable_size_pair_return_stays_option(self):
        f = self.function("Rscript_format")
        self.assertEqual(
            gen_ocaml.type_expr(self.api, f.ret, "return", f.name),
            "string option")
        call = gen_ocaml.public_call(self.api, f, raw_text_option=True)
        self.assertEqual(call["results"][0][1], "result")

    def test_callback_text_argument_keeps_view(self):
        f = self.function("Rlabel_get_text")
        self.assertEqual(
            gen_ocaml.typ_expr(self.api, f.ret, "callback_arg", f.name),
            "Raven_common.Helpers.text_typ")

    def test_direct_membership(self):
        self.assertTrue(gen_ocaml.is_direct("controls", "Rlabel_get_text"))
        self.assertFalse(gen_ocaml.is_direct("controls", "Rtable_get_cell"))
