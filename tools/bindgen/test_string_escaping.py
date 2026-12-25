"""String-literal escaping for header-derived values in F# and OCaml."""

import os
import sys
import unittest

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
sys.path.insert(0, HERE)

import bindgen_shared as shared  # noqa: E402
import cparse  # noqa: E402
import gen_fsharp  # noqa: E402
import gen_ocaml  # noqa: E402

SAMPLE = 'quote" slash\\ line\ncarriage\r tab\t ctrl\x01'


class StringEscapingTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.api = cparse.parse(os.path.join(ROOT, "Raven", "include"))

    def test_normal_strings_are_unchanged(self):
        self.assertEqual(shared.quote_fsharp_string("plain text"), '"plain text"')
        self.assertEqual(shared.quote_ocaml_string("plain text"), '"plain text"')

    def test_fsharp_controls_are_escaped(self):
        self.assertEqual(
            shared.quote_fsharp_string(SAMPLE),
            '"quote\\" slash\\\\ line\\ncarriage\\r tab\\t ctrl\\u0001"')
        self.assertEqual(
            shared.quote_fsharp_string("\0\a\b\f\v\x7f\x80"),
            '"\\u0000\\a\\b\\f\\v\\u007F\\u0080"')
        for control in "\0\a\b\f\v\n\r\t\x01\x7f\x80\x9f":
            self.assertNotIn(control, shared.quote_fsharp_string("a" + control + "b"))

    def test_ocaml_controls_are_escaped(self):
        self.assertEqual(
            shared.quote_ocaml_string(SAMPLE),
            '"quote\\" slash\\\\ line\\ncarriage\\r tab\\t ctrl\\001"')
        self.assertEqual(
            shared.quote_ocaml_string("\0\a\b\f\v\x7f\x80"),
            '"\\000\\007\\b\\012\\011\\127\\194\\128"')
        for control in "\0\a\b\f\v\n\r\t\x01\x7f\x80\x9f":
            self.assertNotIn(control, shared.quote_ocaml_string("a" + control + "b"))
        # OCaml has no \uXXXX escape.
        self.assertNotIn("\\u", shared.quote_ocaml_string(SAMPLE))

    def _decode_ocaml_literal(self, quoted):
        self.assertEqual(quoted[0], '"')
        self.assertEqual(quoted[-1], '"')
        body = quoted[1:-1]
        simple = {"\\\\": b"\\", '\\"': b'"', "b": b"\b",
                  "n": b"\n", "r": b"\r", "t": b"\t"}
        out = bytearray()
        i = 0
        while i < len(body):
            ch = body[i]
            if ch != "\\":
                out.extend(ch.encode("utf-8"))
                i += 1
            elif body[i + 1] in simple:
                out.extend(simple[body[i + 1]])
                i += 2
            else:
                digits = body[i + 1:i + 4]
                self.assertEqual(len(digits), 3)
                self.assertTrue(digits.isdigit(), digits)
                out.append(int(digits, 10))
                i += 4
        return bytes(out)

    def _decode_fsharp_literal(self, quoted):
        self.assertEqual(quoted[0], '"')
        self.assertEqual(quoted[-1], '"')
        body = quoted[1:-1]
        simple = {"\\": "\\", '"': '"', "a": "\a", "b": "\b",
                  "f": "\f", "n": "\n", "r": "\r", "t": "\t",
                  "v": "\v"}
        text = []
        i = 0
        while i < len(body):
            ch = body[i]
            if ch != "\\":
                text.append(ch)
                i += 1
            elif body[i + 1] == "u":
                text.append(chr(int(body[i + 2:i + 6], 16)))
                i += 6
            else:
                text.append(simple[body[i + 1]])
                i += 2
        return "".join(text)

    def test_high_bytes_match_utf8_across_targets(self):
        text = "caf\u00e9 \u0080 \u009f \u4e2d"
        ocaml_literal = shared.quote_ocaml_string(text)
        fsharp_literal = shared.quote_fsharp_string(text)
        # OCaml source literal itself stays ASCII and decodes to UTF-8 bytes.
        self.assertTrue(all(ord(ch) < 0x80 for ch in ocaml_literal))
        self.assertEqual(self._decode_ocaml_literal(ocaml_literal),
                         text.encode("utf-8"))
        # F# decodes to the same text, which marshals to the same UTF-8 bytes.
        self.assertEqual(self._decode_fsharp_literal(fsharp_literal),
                         text)
        self.assertEqual(self._decode_fsharp_literal(fsharp_literal).encode("utf-8"),
                         text.encode("utf-8"))
        self.assertEqual(shared.quote_ocaml_string("\x80"), '"\\194\\128"')
        self.assertEqual(shared.quote_fsharp_string("\x80"), '"\\u0080"')
        self.assertEqual(shared.quote_ocaml_string("\x9f"), '"\\194\\159"')
        self.assertEqual(shared.quote_fsharp_string("\x9f"), '"\\u009F"')

    def test_lone_surrogate_helper_behavior_is_explicit(self):
        self.assertEqual(shared.quote_fsharp_string("\ud800"), '"\\uD800"')
        with self.assertRaises(UnicodeEncodeError):
            shared.quote_ocaml_string("\ud800")

    def test_fsharp_generated_define_is_escaped(self):
        api = self.api
        original = list(api.defines)
        self.addCleanup(setattr, api, "defines", original)
        api.defines = original + [("R_TEST_ESCAPED", "str", SAMPLE)]
        text = gen_fsharp.emit_raw(api)
        expected = "let R_TEST_ESCAPED = %s" % shared.quote_fsharp_string(SAMPLE)
        self.assertIn(expected, text)
        self.assertNotIn('R_TEST_ESCAPED = "quote" slash', text)
        self.assertNotIn("\x01", text.split("let R_TEST_ESCAPED")[1].split("\n")[0])

    def test_ocaml_generated_define_is_escaped(self):
        api = self.api
        original = list(api.defines)
        self.addCleanup(setattr, api, "defines", original)
        api.defines = original + [("R_TEST_ESCAPED", "str", SAMPLE)]
        text = gen_ocaml.emit_types(api)
        expected = "let r_test_escaped = %s" % shared.quote_ocaml_string(SAMPLE)
        self.assertIn(expected, text)
        self.assertNotIn('let r_test_escaped = "quote" slash', text)
        self.assertNotIn("\x01", text.split("let r_test_escaped")[1].split("\n")[0])


if __name__ == "__main__":
    unittest.main()
