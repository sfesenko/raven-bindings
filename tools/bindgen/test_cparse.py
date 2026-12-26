"""Tests for the C header parser: manifests, inventory and define ordering."""

import os
import shutil
import sys
import tempfile
import unittest

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
sys.path.insert(0, HERE)

import cparse  # noqa: E402


VALID_HEADER = '''#define RAVEN_API_VERSION "0.3"

typedef enum RDemo {
\tR_DEMO_FIRST = 0,
\tR_DEMO_LAST_
} RDemo;

#define R_DEMO_COUNT ((int)R_DEMO_LAST_ - (int)R_DEMO_FIRST)

RAVEN_API int Rdemo_get(void);
'''


def write(path, text):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "w", encoding="utf-8", newline="\n") as handle:
        handle.write(text)


class RealHeadersTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.include_dir = os.path.join(ROOT, "Raven", "include")
        cls.api = cparse.parse(cls.include_dir)
        cls.raven_dir = os.path.join(cls.include_dir, "raven")
        with open(os.path.join(cls.include_dir, "Raven.h"), encoding="utf-8") as handle:
            cls.raven_h = handle.read()

    def test_version_and_counts(self):
        self.assertEqual(self.api.version, "0.3")
        self.assertEqual(len(self.api.functions), 1836)
        self.assertEqual(len(self.api.enums), 109)
        self.assertEqual(len(self.api.structs), 35)
        self.assertEqual(len(self.api.callbacks), 118)

    def test_defines_include_enum_derived_counts(self):
        defines = {name: (kind, value) for name, kind, value in self.api.defines}
        self.assertEqual(defines["R_COLOR_COUNT"], ("int", 43))
        self.assertEqual(defines["R_METRIC_COUNT"], ("int", 20))
        self.assertEqual(defines["RAVEN_VERSION_MAJOR"], ("int", 0))
        self.assertEqual(defines["RAVEN_VERSION_MINOR"], ("int", 3))
        self.assertEqual(defines["RAVEN_VERSION_PATCH"], ("int", 1))
        self.assertEqual(defines["RAVEN_API_VERSION"], ("str", "0.3"))
        self.assertEqual(defines["R_FALSE"], ("int", 0))
        self.assertEqual(defines["R_TRUE"], ("int", 1))
        self.assertEqual(defines["R_INVALID_ID"], ("id", 0xFFFFFFFF))

    def test_skipped_manifest_covers_all_four_with_rationales(self):
        self.assertIsInstance(cparse.SKIPPED_HEADERS, dict)
        self.assertEqual(set(cparse.SKIPPED_HEADERS), {
            "raven_vulkan.h", "raven_backend.h",
            "raven_emscripten.h", "raven_android.h",
        })
        for header, spec in cparse.SKIPPED_HEADERS.items():
            self.assertTrue(spec["reason"].strip(), header)
            self.assertTrue(spec["functions"], header)
        self.assertIn("RAVEN_API", cparse.IGNORED_MACROS)
        self.assertIn("R_ID_INDEX", cparse.IGNORED_MACROS)
        self.assertIn("Rerror_check", cparse.IGNORED_MACROS)

    def test_all_headers_on_disk_are_accounted(self):
        includes = cparse.re.findall(r'#include "raven/([^"]+)"', self.raven_h)
        included = set(includes)
        skipped_included = included & set(cparse.SKIPPED_HEADERS)
        skipped_unbound = set(cparse.SKIPPED_HEADERS) - included
        active = included - set(cparse.SKIPPED_HEADERS)
        on_disk = {name for name in os.listdir(self.raven_dir) if name.endswith(".h")}
        self.assertEqual(len(on_disk), 26)
        self.assertEqual(len(active), 22)
        self.assertEqual(skipped_included, {"raven_vulkan.h", "raven_backend.h"})
        self.assertEqual(skipped_unbound, {"raven_emscripten.h", "raven_android.h"})
        self.assertEqual(on_disk, included | skipped_unbound)
        parsed_headers = {function.header for function in self.api.functions}
        self.assertEqual(parsed_headers, active)

    def test_total_raw_raven_api_symbols_accounted(self):
        total = 0
        for header in sorted(os.listdir(self.raven_dir)):
            if not header.endswith(".h"):
                continue
            path = os.path.join(self.raven_dir, header)
            with open(path, encoding="utf-8") as handle:
                functions, _ = cparse.scan_header_inventory(handle.read())
            total += len(functions)
        skipped = sum(len(spec["functions"]) for spec in cparse.SKIPPED_HEADERS.values())
        self.assertEqual(skipped, 26)
        self.assertEqual(total, 1862)
        self.assertEqual(len(self.api.functions) + skipped, total)


class FixtureTest(unittest.TestCase):
    def make_fixture(self, headers, includes=None, raven_h=True):
        root = tempfile.mkdtemp(prefix="cparse-test-")
        self.addCleanup(shutil.rmtree, root)
        include_dir = os.path.join(root, "include")
        raven_dir = os.path.join(include_dir, "raven")
        os.makedirs(raven_dir)
        if raven_h:
            if includes is None:
                includes = sorted(headers)
            write(os.path.join(include_dir, "Raven.h"),
                  "".join('#include "raven/%s"\n' % name for name in includes))
        for name, text in headers.items():
            write(os.path.join(raven_dir, name), text)
        return include_dir

    def test_valid_fixture_and_define_after_enum(self):
        include_dir = self.make_fixture({"raven_demo.h": VALID_HEADER})
        api = cparse.parse(include_dir)
        self.assertEqual(api.version, "0.3")
        self.assertEqual([f.name for f in api.functions], ["Rdemo_get"])
        defines = {name: (kind, value) for name, kind, value in api.defines}
        self.assertEqual(defines["R_DEMO_COUNT"], ("int", 1))

    def test_missing_version_fails(self):
        header = VALID_HEADER.replace('#define RAVEN_API_VERSION "0.3"\n', "")
        include_dir = self.make_fixture({"raven_demo.h": header})
        with self.assertRaisesRegex(ValueError, "RAVEN_API_VERSION"):
            cparse.parse(include_dir)

    def test_unaccounted_function_symbol_fails(self):
        header = VALID_HEADER + "RAVEN_API int Rmystery(void) const;\n"
        include_dir = self.make_fixture({"raven_demo.h": header})
        with self.assertRaisesRegex(ValueError, "not accounted.*Rmystery"):
            cparse.parse(include_dir)

    def test_unaccounted_value_define_fails(self):
        header = VALID_HEADER + "#define R_DEMO_BAD (R_DOES_NOT_EXIST + 1)\n"
        include_dir = self.make_fixture({"raven_demo.h": header})
        with self.assertRaisesRegex(ValueError, "cannot evaluate macro 'R_DEMO_BAD'"):
            cparse.parse(include_dir)

    def test_unaccounted_function_like_macro_fails(self):
        header = VALID_HEADER + "#define R_DEMO_HELPER(x) ((x) + 1)\n"
        include_dir = self.make_fixture({"raven_demo.h": header})
        with self.assertRaisesRegex(ValueError, "unaccounted function-like macro 'R_DEMO_HELPER'"):
            cparse.parse(include_dir)

    def test_extra_unlisted_header_fails(self):
        include_dir = self.make_fixture(
            {"raven_demo.h": VALID_HEADER, "raven_extra.h": "int extra;\n"},
            includes=["raven_demo.h"])
        with self.assertRaisesRegex(ValueError, "raven/raven_extra.h is neither included"):
            cparse.parse(include_dir)

    def test_missing_include_fails(self):
        include_dir = self.make_fixture(
            {"raven_demo.h": VALID_HEADER}, raven_h=False)
        write(os.path.join(include_dir, "Raven.h"),
              '#include "raven/raven_missing.h"\n')
        with self.assertRaisesRegex(ValueError, "missing header 'raven/raven_missing.h'"):
            cparse.parse(include_dir)

    def test_missing_directories_and_raven_h_fail_clearly(self):
        root = tempfile.mkdtemp(prefix="cparse-test-")
        self.addCleanup(shutil.rmtree, root)
        with self.assertRaisesRegex(ValueError, "include directory not found"):
            cparse.parse(os.path.join(root, "nope"))
        include_dir = os.path.join(root, "include")
        os.makedirs(include_dir)
        with self.assertRaisesRegex(ValueError, "Raven header directory not found"):
            cparse.parse(include_dir)
        os.makedirs(os.path.join(include_dir, "raven"))
        with self.assertRaisesRegex(ValueError, "Raven.h not found"):
            cparse.parse(include_dir)

    def test_malformed_raven_h_fails_clearly(self):
        include_dir = self.make_fixture({"raven_demo.h": VALID_HEADER}, raven_h=False)
        write(os.path.join(include_dir, "Raven.h"), '#include "raven/raven_demo.h\n')
        with self.assertRaisesRegex(ValueError, "malformed or unsupported include"):
            cparse.parse(include_dir)

    def test_commented_raven_h_includes_are_ignored(self):
        cases = {
            "block": '''/*
#include "raven/raven_fake_block.h"
*/
#include "raven/raven_demo.h"
''',
            "line": '''// #include "raven/raven_fake_line.h"
#include "raven/raven_demo.h"
''',
        }
        for label, raven_h in cases.items():
            with self.subTest(comment=label):
                include_dir = self.make_fixture(
                    {"raven_demo.h": VALID_HEADER}, raven_h=False)
                write(os.path.join(include_dir, "Raven.h"), raven_h)
                api = cparse.parse(include_dir)
                self.assertEqual([f.name for f in api.functions], ["Rdemo_get"])

    def test_conditional_raven_h_include_fails_instead_of_binding(self):
        raven_h = '''#ifndef RAVEN_H
#define RAVEN_H
#ifdef RAVEN_FEATURE
#include "raven/raven_demo.h"
#endif
#endif /* RAVEN_H */
'''
        include_dir = self.make_fixture({"raven_demo.h": VALID_HEADER}, raven_h=False)
        write(os.path.join(include_dir, "Raven.h"), raven_h)
        with self.assertRaisesRegex(
                ValueError, r"Raven\.h.*unsupported conditional.*RAVEN_FEATURE"):
            cparse.parse(include_dir)

    def test_raven_h_include_guard_and_known_conditions_are_accepted(self):
        raven_h = '''#ifndef RAVEN_H
#define RAVEN_H
#if defined(__cplusplus)
extern "C" {
#endif
#include "raven/raven_demo.h"
#if defined(__cplusplus)
}
#endif
#endif /* RAVEN_H */
'''
        include_dir = self.make_fixture({"raven_demo.h": VALID_HEADER}, raven_h=False)
        write(os.path.join(include_dir, "Raven.h"), raven_h)
        api = cparse.parse(include_dir)
        self.assertEqual([f.name for f in api.functions], ["Rdemo_get"])

    def test_skipped_header_expected_inventory_is_accepted(self):
        android = '''#ifndef RAVEN_ANDROID_H
#define RAVEN_ANDROID_H
RAVEN_API void Randroid_set_app(struct android_app* app);
#endif
'''
        include_dir = self.make_fixture(
            {"raven_demo.h": VALID_HEADER, "raven_android.h": android},
            includes=["raven_demo.h"])
        api = cparse.parse(include_dir)
        self.assertEqual(len(api.functions), 1)

    def test_new_skipped_function_fails(self):
        android = '''#define RAVEN_ANDROID_H
RAVEN_API void Randroid_set_app(struct android_app* app);
RAVEN_API void Randroid_new_symbol(void);
'''
        include_dir = self.make_fixture(
            {"raven_demo.h": VALID_HEADER, "raven_android.h": android},
            includes=["raven_demo.h"])
        with self.assertRaisesRegex(ValueError, "skipped header raven_android.h.*Randroid_new_symbol"):
            cparse.parse(include_dir)

    def test_new_skipped_define_fails(self):
        android = '''#define RAVEN_ANDROID_H
#define R_ANDROID_NEW_CONSTANT 7
RAVEN_API void Randroid_set_app(struct android_app* app);
'''
        include_dir = self.make_fixture(
            {"raven_demo.h": VALID_HEADER, "raven_android.h": android},
            includes=["raven_demo.h"])
        with self.assertRaisesRegex(ValueError, "skipped header raven_android.h.*R_ANDROID_NEW_CONSTANT"):
            cparse.parse(include_dir)

    def test_comment_scanner_is_string_literal_aware(self):
        source = (
            'const char* a = "http://x";\n'
            'const char* b = "/* not a comment */";\n'
            'const char* c = "escaped \\" // still string";\n'
            '/* comment with "quote" and */ int x;\n'
            'int y; // trailing "comment"\n')
        stripped = cparse._strip_comments(source)
        self.assertEqual(len(stripped), len(source))
        self.assertIn('"http://x"', stripped)
        self.assertIn('"/* not a comment */"', stripped)
        self.assertIn('escaped \\" // still string', stripped)
        self.assertIn("int x;", stripped)
        self.assertIn("int y;", stripped)
        self.assertNotIn("comment with", stripped)
        self.assertNotIn("trailing", stripped)

    def test_url_and_comment_markers_in_string_macros(self):
        header = '''#define RAVEN_API_VERSION "0.3"
#define R_DEMO_URL "http://example.com/x"
#define R_DEMO_GLOB "src/*.c" /* trailing comment with "quote" */
RAVEN_API int Rdemo_get(void);
'''
        include_dir = self.make_fixture({"raven_demo.h": header})
        api = cparse.parse(include_dir)
        defines = {name: (kind, value) for name, kind, value in api.defines}
        self.assertEqual(defines["R_DEMO_URL"], ("str", "http://example.com/x"))
        self.assertEqual(defines["R_DEMO_GLOB"], ("str", "src/*.c"))
        self.assertEqual([f.name for f in api.functions], ["Rdemo_get"])
        inventory_functions, inventory_macros = cparse.scan_header_inventory(header)
        self.assertEqual(inventory_functions, ["Rdemo_get"])
        self.assertEqual({name for name, _fn, _value in inventory_macros},
                         {"RAVEN_API_VERSION", "R_DEMO_URL", "R_DEMO_GLOB"})

    def test_crlf_macro_continuation(self):
        header = ('#define RAVEN_API_VERSION "0.3"\r\n'
                  '#define R_DEMO_SUM (1 + \\\r\n 2)\r\n'
                  'RAVEN_API int Rdemo_get(void);\r\n')
        include_dir = self.make_fixture({})
        path = os.path.join(include_dir, "raven", "raven_demo.h")
        with open(path, "w", encoding="utf-8", newline="") as handle:
            handle.write(header)
        write(os.path.join(include_dir, "Raven.h"),
              '#include "raven/raven_demo.h"\n')
        api = cparse.parse(include_dir)
        defines = {name: (kind, value) for name, kind, value in api.defines}
        self.assertEqual(defines["R_DEMO_SUM"], ("int", 3))
        self.assertEqual([f.name for f in api.functions], ["Rdemo_get"])

    def test_conditional_uses_macro_values_not_definition(self):
        cases = [
            ("zero", 0, 0, 0, 0),
            ("nonzero", 2, 1, 1, 1),
        ]
        for label, level, feature, level_branch, feature_branch in cases:
            with self.subTest(case=label):
                header = (
                    '#define RAVEN_API_VERSION "0.3"\n'
                    '#define RAVEN_LEVEL %d\n'
                    '#define RAVEN_FEATURE %d\n'
                    '#if RAVEN_LEVEL >= 1\n'
                    '#define R_DEMO_LEVEL_BRANCH 1\n'
                    '#else\n'
                    '#define R_DEMO_LEVEL_BRANCH 0\n'
                    '#endif\n'
                    '#if RAVEN_FEATURE\n'
                    '#define R_DEMO_FEATURE_BRANCH 1\n'
                    '#else\n'
                    '#define R_DEMO_FEATURE_BRANCH 0\n'
                    '#endif\n'
                    'RAVEN_API int Rdemo_get(void);\n'
                    % (level, feature))
                include_dir = self.make_fixture({"raven_demo.h": header})
                api = cparse.parse(include_dir)
                defines = {name: (kind, value) for name, kind, value in api.defines}
                self.assertEqual(defines["R_DEMO_LEVEL_BRANCH"],
                                 ("int", level_branch))
                self.assertEqual(defines["R_DEMO_FEATURE_BRANCH"],
                                 ("int", feature_branch))

    def test_conditional_macro_expressions_casts_and_dependencies(self):
        header = '''#define RAVEN_API_VERSION "0.3"
#define RAVEN_BASE 2
#define RAVEN_LEVEL (((int)RAVEN_BASE + 1) * 2 - 1)
#define RAVEN_FEATURE (RAVEN_BASE - 1)
#if RAVEN_LEVEL == 5 && RAVEN_FEATURE && ((1 << 3) == 8)
#define R_DEMO_SELECTED 42
#else
#define R_DEMO_SELECTED 0
#endif
#if (RAVEN_LEVEL > 0 ? RAVEN_FEATURE : 0)
#define R_DEMO_TERNARY 1
#else
#define R_DEMO_TERNARY 0
#endif
RAVEN_API int Rdemo_get(void);
'''
        include_dir = self.make_fixture({"raven_demo.h": header})
        api = cparse.parse(include_dir)
        defines = {name: (kind, value) for name, kind, value in api.defines}
        self.assertEqual(defines["RAVEN_LEVEL"], ("int", 5))
        self.assertEqual(defines["R_DEMO_SELECTED"], ("int", 42))
        self.assertEqual(defines["R_DEMO_TERNARY"], ("int", 1))

    def test_conditional_elif_selection(self):
        for level, expected in ((2, 2), (1, 1), (0, 0)):
            with self.subTest(level=level):
                header = (
                    '#define RAVEN_API_VERSION "0.3"\n'
                    '#define RAVEN_LEVEL %d\n'
                    '#if RAVEN_LEVEL >= 2\n'
                    '#define R_DEMO_BRANCH 2\n'
                    '#elif RAVEN_LEVEL >= 1\n'
                    '#define R_DEMO_BRANCH 1\n'
                    '#else\n'
                    '#define R_DEMO_BRANCH 0\n'
                    '#endif\n'
                    'RAVEN_API int Rdemo_get(void);\n'
                    % level)
                include_dir = self.make_fixture({"raven_demo.h": header})
                api = cparse.parse(include_dir)
                defines = {name: (kind, value) for name, kind, value in api.defines}
                self.assertEqual(defines["R_DEMO_BRANCH"], ("int", expected))

    def test_conditional_defined_ifdef_undef_and_redefinition(self):
        header = '''#define RAVEN_API_VERSION "0.3"
#define RAVEN_FEATURE 0
#if defined(RAVEN_FEATURE)
#define R_DEMO_DEFINED 1
#else
#define R_DEMO_DEFINED 0
#endif
#if defined RAVEN_FEATURE
#define R_DEMO_DEFINED_NO_PARENS 1
#else
#define R_DEMO_DEFINED_NO_PARENS 0
#endif
#ifdef RAVEN_FEATURE
#define R_DEMO_IFDEF 1
#else
#define R_DEMO_IFDEF 0
#endif
#ifndef RAVEN_FEATURE
#define R_DEMO_IFNDEF 1
#else
#define R_DEMO_IFNDEF 0
#endif
#define RAVEN_FLAG 1
#if RAVEN_FLAG
#define R_DEMO_BEFORE_UNDEF 1
#else
#define R_DEMO_BEFORE_UNDEF 0
#endif
#undef RAVEN_FLAG
#if RAVEN_FLAG
#define R_DEMO_AFTER_UNDEF 1
#else
#define R_DEMO_AFTER_UNDEF 0
#endif
#if defined(RAVEN_FLAG)
#define R_DEMO_DEFINED_AFTER_UNDEF 1
#else
#define R_DEMO_DEFINED_AFTER_UNDEF 0
#endif
#define RAVEN_FLAG 0
#define RAVEN_FLAG 2
#if RAVEN_FLAG == 2
#define R_DEMO_REDEFINED 1
#else
#define R_DEMO_REDEFINED 0
#endif
RAVEN_API int Rdemo_get(void);
'''
        include_dir = self.make_fixture({"raven_demo.h": header})
        api = cparse.parse(include_dir)
        defines = {name: (kind, value) for name, kind, value in api.defines}
        self.assertEqual(defines["R_DEMO_DEFINED"], ("int", 1))
        self.assertEqual(defines["R_DEMO_DEFINED_NO_PARENS"], ("int", 1))
        self.assertEqual(defines["R_DEMO_IFDEF"], ("int", 1))
        self.assertEqual(defines["R_DEMO_IFNDEF"], ("int", 0))
        self.assertEqual(defines["R_DEMO_BEFORE_UNDEF"], ("int", 1))
        self.assertEqual(defines["R_DEMO_AFTER_UNDEF"], ("int", 0))
        self.assertEqual(defines["R_DEMO_DEFINED_AFTER_UNDEF"], ("int", 0))
        self.assertEqual(defines["R_DEMO_REDEFINED"], ("int", 1))

    def test_crlf_conditional_macro_values(self):
        header = ('#define RAVEN_API_VERSION "0.3"\r\n'
                  '#define RAVEN_LEVEL 0\r\n'
                  '#if RAVEN_LEVEL >= \\\r\n 1\r\n'
                  '#define R_DEMO_BRANCH 1\r\n'
                  '#else\r\n'
                  '#define R_DEMO_BRANCH 0\r\n'
                  '#endif\r\n'
                  'RAVEN_API int Rdemo_get(void);\r\n')
        include_dir = self.make_fixture({})
        path = os.path.join(include_dir, "raven", "raven_demo.h")
        with open(path, "w", encoding="utf-8", newline="") as handle:
            handle.write(header)
        write(os.path.join(include_dir, "Raven.h"),
              '#include "raven/raven_demo.h"\n')
        api = cparse.parse(include_dir)
        defines = {name: (kind, value) for name, kind, value in api.defines}
        self.assertEqual(defines["R_DEMO_BRANCH"], ("int", 0))
        self.assertEqual([f.name for f in api.functions], ["Rdemo_get"])

    def test_conditional_rejects_non_integer_macro_values(self):
        cases = [
            ("string", '#define RAVEN_VALUE "1"\n'),
            ("empty", '#define RAVEN_VALUE\n'),
            ("function_like", '#define RAVEN_VALUE(x) ((x) + 1)\n'),
        ]
        for label, definition in cases:
            with self.subTest(case=label):
                header = (
                    '#define RAVEN_API_VERSION "0.3"\n'
                    + definition
                    + '#if RAVEN_VALUE\n'
                    '#define R_DEMO_BRANCH 1\n'
                    '#endif\n'
                    'RAVEN_API int Rdemo_get(void);\n')
                include_dir = self.make_fixture({"raven_demo.h": header})
                with self.assertRaisesRegex(
                        ValueError,
                        r"raven_demo\.h.*unsupported conditional.*RAVEN_VALUE"):
                    cparse.parse(include_dir)

    def test_string_macro_continuations(self):
        cases = [
            ("lf", '#define R_DEMO_PATH "http://example.com/\\\npath"\n'),
            ("crlf", '#define R_DEMO_PATH "http://example.com/\\\r\npath"\r\n'),
        ]
        for label, definition in cases:
            with self.subTest(case=label):
                header = (
                    '#define RAVEN_API_VERSION "0.3"\n'
                    + definition
                    + 'RAVEN_API int Rdemo_get(void);\n')
                include_dir = self.make_fixture({})
                path = os.path.join(include_dir, "raven", "raven_demo.h")
                with open(path, "w", encoding="utf-8", newline="") as handle:
                    handle.write(header)
                write(os.path.join(include_dir, "Raven.h"),
                      '#include "raven/raven_demo.h"\n')
                api = cparse.parse(include_dir)
                defines = {name: (kind, value)
                           for name, kind, value in api.defines}
                self.assertEqual(defines["R_DEMO_PATH"],
                                 ("str", "http://example.com/path"))

    def test_string_macro_escapes_hex_octal_and_concatenation(self):
        header = r'''#define RAVEN_API_VERSION "0.3"
#define R_DEMO_ESC "a\"b\\c\'d\?e\n\t\r\a\b\f\v"
#define R_DEMO_HEX "\x41\x42"
#define R_DEMO_OCT "\101\102"
#define R_DEMO_MIXED "\x41\102Z"
#define R_DEMO_CONCAT "hello " "world"
#define R_DEMO_CONCAT_COMMENT "a" /* gap */ "b"
RAVEN_API int Rdemo_get(void);
'''
        include_dir = self.make_fixture({"raven_demo.h": header})
        api = cparse.parse(include_dir)
        defines = {name: (kind, value) for name, kind, value in api.defines}
        self.assertEqual(defines["R_DEMO_ESC"],
                         ("str", 'a"b\\c\'d?e\n\t\r\a\b\f\v'))
        self.assertEqual(defines["R_DEMO_HEX"], ("str", "AB"))
        self.assertEqual(defines["R_DEMO_OCT"], ("str", "AB"))
        self.assertEqual(defines["R_DEMO_MIXED"], ("str", "ABZ"))
        self.assertEqual(defines["R_DEMO_CONCAT"], ("str", "hello world"))
        self.assertEqual(defines["R_DEMO_CONCAT_COMMENT"], ("str", "ab"))

    def test_malformed_string_macros_fail_clearly(self):
        cases = [
            ("unknown_escape", r'"bad \q escape"', "unsupported escape"),
            ("bad_hex", r'"bad \x escape"', "malformed hex escape"),
            ("unterminated", '"unterminated', "malformed string macro"),
            ("trailing_token", '"a" garbage', "malformed string macro"),
        ]
        for label, value, pattern in cases:
            with self.subTest(case=label):
                header = (
                    '#define RAVEN_API_VERSION "0.3"\n'
                    '#define R_DEMO_BAD %s\n'
                    'RAVEN_API int Rdemo_get(void);\n' % value)
                include_dir = self.make_fixture({"raven_demo.h": header})
                with self.assertRaisesRegex(
                        ValueError,
                        r"raven_demo\.h.*%s.*R_DEMO_BAD" % pattern):
                    cparse.parse(include_dir)

    def test_cplusplus_scaffold_and_include_guard(self):
        header = '''#ifndef RAVEN_DEMO_H
#define RAVEN_DEMO_H
#define RAVEN_API_VERSION "0.3"
#ifdef __cplusplus
extern "C" {
#endif
RAVEN_API int Rdemo_get(void);
#ifdef __cplusplus
}
#endif
#endif
'''
        include_dir = self.make_fixture({"raven_demo.h": header})
        api = cparse.parse(include_dir)
        self.assertEqual(api.version, "0.3")
        self.assertEqual([f.name for f in api.functions], ["Rdemo_get"])

    def test_known_export_macro_conditionals(self):
        header = '''#ifndef RAVEN_DEMO_H
#define RAVEN_DEMO_H
#define RAVEN_API_VERSION "0.3"
#if defined(_WIN32)
    #if defined(RAVEN_BUILD_DLL)
        #define RAVEN_API __declspec(dllexport)
    #elif defined(RAVEN_USE_DLL)
        #define RAVEN_API __declspec(dllimport)
    #else
        #define RAVEN_API
    #endif
#elif defined(__GNUC__) && defined(RAVEN_BUILD_DLL)
    #define RAVEN_API __attribute__((visibility("default")))
#else
    #define RAVEN_API
#endif
RAVEN_API int Rdemo_get(void);
#endif
'''
        include_dir = self.make_fixture({"raven_demo.h": header})
        api = cparse.parse(include_dir)
        self.assertEqual([f.name for f in api.functions], ["Rdemo_get"])
        functions, macros = cparse.scan_header_inventory(header, "raven_demo.h")
        self.assertEqual(functions, ["Rdemo_get"])
        self.assertEqual([name for name, _fn, _value in macros],
                         ["RAVEN_DEMO_H", "RAVEN_API_VERSION", "RAVEN_API"])

    def test_unknown_conditional_fails(self):
        header = VALID_HEADER + '''
#ifdef RAVEN_FEATURE
RAVEN_API int Rdemo_future(void);
#endif
'''
        include_dir = self.make_fixture({"raven_demo.h": header})
        with self.assertRaisesRegex(ValueError, "raven_demo.h.*unsupported conditional.*RAVEN_FEATURE"):
            cparse.parse(include_dir)
        with self.assertRaisesRegex(ValueError, "unsupported conditional.*RAVEN_FEATURE"):
            cparse.scan_header_inventory(header)

    def test_struct_declarators_pointer_array_and_nested_fnptr(self):
        header = '''#define RAVEN_API_VERSION "0.3"
#define R_DEMO_N 4
typedef struct RDecl {
    int *a, b;
    const char *x, **y;
    float *p, q[4];
    float arr[R_DEMO_N];
    int (*cb)(int first, int second);
    void (*nested)(int (*inner)(int, int), int base);
} RDecl;
RAVEN_API int Rdemo_get(void);
'''
        include_dir = self.make_fixture({"raven_demo.h": header})
        api = cparse.parse(include_dir)
        decl = api.struct("RDecl")
        fields = {field.name: field for field in decl.fields}
        self.assertEqual(fields["a"].ctype, "int*")
        self.assertEqual(fields["b"].ctype, "int")
        self.assertIsNone(fields["b"].array)
        self.assertEqual(fields["x"].ctype, "const char*")
        self.assertEqual(fields["y"].ctype, "const char**")
        self.assertEqual(fields["p"].ctype, "float*")
        self.assertIsNone(fields["p"].array)
        self.assertEqual(fields["q"].ctype, "float")
        self.assertEqual(fields["q"].array, 4)
        self.assertEqual(fields["arr"].ctype, "float")
        self.assertEqual(fields["arr"].array, 4)
        self.assertEqual(fields["cb"].ctype, "fnptr")
        self.assertIsNone(fields["cb"].array)
        self.assertEqual(fields["cb"].fnptr[0], "int")
        self.assertEqual([(p.ctype, p.name) for p in fields["cb"].fnptr[1]],
                         [("int", "first"), ("int", "second")])
        self.assertEqual(fields["nested"].ctype, "fnptr")
        self.assertEqual(fields["nested"].fnptr[0], "void")
        inner_params = fields["nested"].fnptr[1]
        self.assertEqual([(p.ctype, p.name) for p in inner_params],
                         [("int (*)(int, int)", "inner"), ("int", "base")])

    def test_split_params_top_level_and_unnamed_rejection(self):
        params = cparse.split_params("void (*cb)(int, int), int x")
        self.assertEqual([p.name for p in params], ["cb", "x"])
        self.assertEqual(params[0].ctype, "void (*)(int, int)")
        self.assertEqual(params[1].ctype, "int")
        self.assertEqual(cparse.split_params(""), [])
        self.assertEqual(cparse.split_params("void"), [])
        self.assertEqual([(p.ctype, p.name) for p in cparse.split_params("const char* title, void* user_data")],
                         [("const char*", "title"), ("void*", "user_data")])
        for bad in ("int, float", "int", "void foo(int)"):
            with self.assertRaisesRegex(ValueError, "unnamed parameter|cannot read the parameter"):
                cparse.split_params(bad)
        bad_header = VALID_HEADER + "RAVEN_API void Rdemo_bad(int);\n"
        include_dir = self.make_fixture({"raven_demo.h": bad_header})
        with self.assertRaisesRegex(ValueError, "unnamed parameter|cannot read the parameter"):
            cparse.parse(include_dir)

    def test_duplicate_declarations_fail_with_header_and_name(self):
        cases = [
            ("duplicate enum type",
             VALID_HEADER + "typedef enum RDemo { R_DEMO_OTHER = 0 } RDemo;\n",
             "duplicate enum type name 'RDemo'"),
            ("duplicate enum item within enum",
             '''#define RAVEN_API_VERSION "0.3"
typedef enum RDemo {
    R_DEMO_SAME = 0,
    R_DEMO_SAME = 1
} RDemo;
RAVEN_API int Rdemo_get(void);
''',
             "duplicate enum item 'R_DEMO_SAME'"),
            ("duplicate enum item across enums",
             '''#define RAVEN_API_VERSION "0.3"
typedef enum RDemo {
    R_DEMO_SAME = 0
} RDemo;
typedef enum ROther {
    R_DEMO_SAME = 1
} ROther;
RAVEN_API int Rdemo_get(void);
''',
             "duplicate enum item 'R_DEMO_SAME'"),
            ("duplicate struct",
             '''#define RAVEN_API_VERSION "0.3"
typedef struct RPoint {
    float x;
} RPoint;
typedef struct RPoint {
    float y;
} RPoint;
RAVEN_API int Rdemo_get(void);
''',
             "duplicate struct name 'RPoint'"),
            ("struct and opaque conflict",
             '''#define RAVEN_API_VERSION "0.3"
typedef struct RPoint {
    float x;
} RPoint;
typedef struct RPoint RPoint;
RAVEN_API int Rdemo_get(void);
''',
             "duplicate struct name 'RPoint'"),
            ("duplicate callback",
             '''#define RAVEN_API_VERSION "0.3"
typedef void (*RDemoCallback)(void);
typedef void (*RDemoCallback)(void);
RAVEN_API int Rdemo_get(void);
''',
             "duplicate callback 'RDemoCallback'"),
            ("duplicate function",
             VALID_HEADER + "RAVEN_API int Rdemo_get(void);\n",
             "duplicate function 'Rdemo_get'"),
        ]
        for label, header, pattern in cases:
            with self.subTest(label=label):
                include_dir = self.make_fixture({"raven_demo.h": header})
                with self.assertRaisesRegex(ValueError, "raven_demo.h.*" + pattern):
                    cparse.parse(include_dir)

    def test_scalar_typedefs_drive_classification(self):
        header = '''#define RAVEN_API_VERSION "0.3"
typedef uint32_t RHandle;
typedef int RCount;
RAVEN_API RHandle Rdemo_get(RCount count);
'''
        include_dir = self.make_fixture({"raven_demo.h": header})
        api = cparse.parse(include_dir)
        self.assertEqual(api.typedefs["RHandle"], "uint32_t")
        self.assertEqual(api.typedefs["RCount"], "int")
        self.assertNotIn("RHandle", cparse.SCALARS)
        self.assertEqual(cparse.classify("RHandle", api), ("scalar", "uint32"))
        self.assertEqual(cparse.classify("RCount", api), ("scalar", "int"))
        self.assertEqual(cparse.classify("RHandle*", api), ("out", ("scalar", "uint32")))
        self.assertNotIn("Rid", cparse.SCALARS)
        self.assertNotIn("Ruint", cparse.SCALARS)
        with self.assertRaisesRegex(ValueError, "no binding"):
            cparse.classify("Rid", api)
        with self.assertRaisesRegex(ValueError, "no binding"):
            cparse.classify("Ruint", api)

    def test_rid_only_classifies_when_typedef_is_declared(self):
        header = '''#define RAVEN_API_VERSION "0.3"
typedef uint32_t Rid;
RAVEN_API Rid Rdemo_get(void);
'''
        include_dir = self.make_fixture({"raven_demo.h": header})
        api = cparse.parse(include_dir)
        self.assertEqual(api.typedefs["Rid"], "uint32_t")
        self.assertEqual(cparse.classify("Rid", api), ("scalar", "id"))
        wrong = self.make_fixture({"raven_demo.h": '''#define RAVEN_API_VERSION "0.3"
typedef int Rid;
RAVEN_API Rid Rdemo_get(void);
'''})
        wrong_api = cparse.parse(wrong)
        with self.assertRaisesRegex(ValueError, "typedef Rid is int"):
            cparse.classify("Rid", wrong_api)

    def test_metadata_headers_and_locations(self):
        header = '''#define RAVEN_API_VERSION "0.3"

typedef enum RDemo {
    R_DEMO_FIRST = 0,
    R_DEMO_LAST_
} RDemo;

typedef struct RPoint {
    float x;
    float y;
} RPoint;

typedef void (*RPointCallback)(RPoint* point, void* user_data);

RAVEN_API int Rdemo_get(void);
'''
        include_dir = self.make_fixture({"raven_demo.h": header})
        api = cparse.parse(include_dir)
        enum = api.enum("RDemo")
        struct = api.struct("RPoint")
        callback = api.callback("RPointCallback")
        function = api.function("Rdemo_get")
        self.assertEqual(enum.header, "raven_demo.h")
        self.assertEqual(struct.header, "raven_demo.h")
        self.assertEqual(callback.header, "raven_demo.h")
        self.assertEqual(function.header, "raven_demo.h")
        self.assertEqual(enum.location, cparse.Location("raven_demo.h", 3, 1))
        self.assertEqual(struct.location, cparse.Location("raven_demo.h", 8, 1))
        self.assertEqual(callback.location, cparse.Location("raven_demo.h", 13, 1))
        self.assertEqual(function.location, cparse.Location("raven_demo.h", 15, 1))
        self.assertEqual(struct.fields[0].location, cparse.Location("raven_demo.h", 9, 5))
        self.assertEqual(struct.fields[0].header, "raven_demo.h")
        self.assertIs(api.enum("RDemo"), enum)
        self.assertIs(api.struct("RPoint"), struct)
        self.assertIs(api.callback("RPointCallback"), callback)
        self.assertIs(api.function("Rdemo_get"), function)
        info = cparse.classify("int", api)
        self.assertIsInstance(info, cparse.TypeInfo)
        self.assertEqual(info.kind, "scalar")
        self.assertEqual(info.detail, "int")
        kind, detail = info
        self.assertEqual((kind, detail), ("scalar", "int"))
        self.assertEqual(cparse.doc_lines("a\n@param x b"), ["a", "x b"])

    def test_phase2_splicing_before_comments_and_declarations(self):
        version = '#define RAVEN_API_VERSION "0.3"\n'
        cases = {
            "line_comment_formed_by_splice": (
                version
                + '/\\\n/ RAVEN_API int Rhidden(void);\n'
                + 'RAVEN_API int Rkept(void);\n',
                ["Rkept"], {}),
            "block_comment_closed_by_splice": (
                version
                + '/* comment *\\\n/ RAVEN_API int Rkept(void);\n',
                ["Rkept"], {}),
            "macro_string_comment_splice": (
                version
                + '#define S "a" /* c \\\ncontinued */ "b"\n'
                + 'RAVEN_API int Rdemo_get(void);\n',
                ["Rdemo_get"], {"S": ("str", "ab")}),
            "identifier_splice_function": (
                version
                + 'RAVEN_API int Rde\\\nmo_get(void);\n',
                ["Rdemo_get"], {}),
            "identifier_splice_field": (
                version
                + 'typedef struct RPoint {\n'
                + '    int tit\\\nle;\n'
                + '} RPoint;\n'
                + 'RAVEN_API int Rdemo_get(void);\n',
                ["Rdemo_get"], {"__field__": ("int", "title")}),
        }
        for label, (header, expected_functions, expected_defines) in cases.items():
            with self.subTest(case=label):
                include_dir = self.make_fixture({"raven_demo.h": header})
                api = cparse.parse(include_dir)
                self.assertEqual([f.name for f in api.functions],
                                 expected_functions)
                defines = {name: (kind, value)
                           for name, kind, value in api.defines}
                for name, expected in expected_defines.items():
                    if name == "__field__":
                        field = api.struct("RPoint").fields[0]
                        self.assertEqual((field.ctype, field.name), expected)
                    else:
                        self.assertEqual(defines[name], expected)

    def test_phase2_splicing_preserves_original_locations(self):
        header = (
            '#define RAVEN_API_VERSION "0.3"\n'
            'RAVEN_API int Rde\\\nmo_get(void);\n'
            'RAVEN_API int Rplain(void);\n')
        include_dir = self.make_fixture({"raven_demo.h": header})
        api = cparse.parse(include_dir)
        self.assertEqual(api.function("Rdemo_get").location,
                         cparse.Location("raven_demo.h", 2, 1))
        self.assertEqual(api.function("Rplain").location,
                         cparse.Location("raven_demo.h", 4, 1))

    def test_conditionals_short_circuit_and_skip_semantics(self):
        header = '''#define RAVEN_API_VERSION "0.3"
#if 0 && (1 / 0)
#define R_DEMO_AND 1
#else
#define R_DEMO_AND 0
#endif
#if 1 || (1 / 0)
#define R_DEMO_OR 1
#else
#define R_DEMO_OR 0
#endif
#if 0 ? (1 / 0) : 2
#define R_DEMO_TERNARY 1
#else
#define R_DEMO_TERNARY 0
#endif
RAVEN_API int Rdemo_get(void);
'''
        include_dir = self.make_fixture({"raven_demo.h": header})
        api = cparse.parse(include_dir)
        defines = {name: (kind, value) for name, kind, value in api.defines}
        self.assertEqual(defines["R_DEMO_AND"], ("int", 0))
        self.assertEqual(defines["R_DEMO_OR"], ("int", 1))
        self.assertEqual(defines["R_DEMO_TERNARY"], ("int", 1))
        with self.assertRaisesRegex(
                ValueError, r"raven_demo\.h.*unsupported conditional"):
            cparse.parse(self.make_fixture({"raven_demo.h": (
                '#define RAVEN_API_VERSION "0.3"\n'
                '#if 0 && (1 +)\n'
                '#endif\n'
                'RAVEN_API int Rdemo_get(void);\n')}))
        with self.assertRaisesRegex(
                ValueError, r"raven_demo\.h.*unknown macro 'NEVER_DEFINED'"):
            cparse.parse(self.make_fixture({"raven_demo.h": (
                '#define RAVEN_API_VERSION "0.3"\n'
                '#if 0 && NEVER_DEFINED\n'
                '#endif\n'
                'RAVEN_API int Rdemo_get(void);\n')}))

        with self.assertRaisesRegex(
                ValueError, r"string macro 'R_DEMO_STRING'.*not an integer constant"):
            cparse.parse(self.make_fixture({"raven_demo.h": (
                '#define RAVEN_API_VERSION "0.3"\n'
                '#define R_DEMO_STRING "text"\n'
                '#if 0 && R_DEMO_STRING\n'
                '#endif\n'
                'RAVEN_API int Rdemo_get(void);\n')}))
        with self.assertRaisesRegex(
                ValueError, r"string macro 'R_DEMO_STRING_ALIAS'.*not an integer constant"):
            cparse.parse(self.make_fixture({"raven_demo.h": (
                '#define RAVEN_API_VERSION "0.3"\n'
                '#define R_DEMO_STRING "text"\n'
                '#define R_DEMO_STRING_ALIAS R_DEMO_STRING\n'
                '#if 0 && R_DEMO_STRING_ALIAS\n'
                '#endif\n'
                'RAVEN_API int Rdemo_get(void);\n')}))

    def test_condition_integer_semantics_suffixes_casts_and_errors(self):
        self.assertEqual(cparse.evaluate("-7 % 3", {}), -1)
        self.assertEqual(cparse.evaluate("7 % -3", {}), 1)
        self.assertEqual(cparse.evaluate("-7 / 3", {}), -2)
        self.assertEqual(cparse.evaluate("7 / -3", {}), -2)
        self.assertEqual(cparse.evaluate("(1L << 60) / 3", {}),
                         384307168202282325)
        self.assertEqual(cparse.evaluate("1U - 2U > 0", {}), 1)
        self.assertEqual(cparse.evaluate("1U - 2 > 0", {}), 1)
        self.assertEqual(cparse.evaluate("(unsigned)-1 > 0", {}), 1)
        self.assertEqual(cparse.evaluate("~0U", {}), 0xFFFFFFFF)
        self.assertEqual(cparse.evaluate("1UL - 2UL > 0", {}), 1)
        self.assertEqual(cparse.evaluate("1ULL - 2ULL > 0", {}), 1)
        self.assertEqual(cparse.evaluate("(uint32_t)-1", {}), 0xFFFFFFFF)
        self.assertEqual(cparse.evaluate("(int)0xFFFFFFFF", {}), -1)
        # LP64 casts truncate to the named width.
        self.assertEqual(cparse.evaluate("(uint8_t)300", {}), 44)
        self.assertEqual(cparse.evaluate("(int8_t)200", {}), -56)
        self.assertEqual(cparse.evaluate("(uint16_t)70000", {}), 4464)
        self.assertEqual(cparse.evaluate("(unsigned short)-1", {}), 65535)
        self.assertEqual(cparse.evaluate("(signed char)-1", {}), -1)
        self.assertEqual(cparse.evaluate("(unsigned char)256", {}), 0)
        self.assertEqual(cparse.evaluate("(short)32767", {}), 32767)
        self.assertEqual(cparse.evaluate("(unsigned short)65535", {}), 65535)
        self.assertEqual(cparse.evaluate("(long)-1", {}), -1)
        self.assertEqual(cparse.evaluate("(unsigned long)-1", {}), 0xFFFFFFFFFFFFFFFF)
        self.assertEqual(cparse.evaluate("(long long)0x7FFFFFFF + 1", {}),
                         2147483648)
        self.assertEqual(cparse.evaluate("(int64_t)-1", {}), -1)
        self.assertEqual(cparse.evaluate("(uint64_t)-1", {}), 0xFFFFFFFFFFFFFFFF)
        # Integer promotions and 64-bit long/long long literals.
        self.assertEqual(cparse.evaluate("(char)127 << 1", {}), 254)
        self.assertEqual(cparse.evaluate("(short)32767 << 1", {}), 65534)
        self.assertEqual(cparse.evaluate("1L << 31 > 0", {}), 1)
        self.assertEqual(cparse.evaluate("1LL << 31 > 0", {}), 1)
        self.assertEqual(cparse.evaluate("(unsigned short)65535 + 1", {}), 65536)
        # Usual arithmetic conversions: signed 64 represents unsigned 32.
        self.assertEqual(cparse.evaluate("1L - 2U > 0", {}), 0)
        self.assertEqual(cparse.evaluate("1UL - 2U > 0", {}), 1)
        for expr, pattern in (
                ("(1 << 2000) / 1", r"shift count 2000 out of range"),
                ("1 << 60", r"shift count 60 out of range for 32-bit type"),
                ("1U << 32", r"shift count 32 out of range for 32-bit type"),
                ("08", r"invalid integer literal '08'"),
                ("1 << -1", r"shift count -1 out of range")):
            with self.subTest(expr=expr):
                with self.assertRaisesRegex(ValueError, pattern) as caught:
                    cparse.evaluate(expr, {})
                self.assertIsInstance(caught.exception, ValueError)
        header = (
            '#define RAVEN_API_VERSION "0.3"\n'
            '#if 08\n'
            '#endif\n'
            'RAVEN_API int Rdemo_get(void);\n')
        include_dir = self.make_fixture({"raven_demo.h": header})
        with self.assertRaisesRegex(
                ValueError,
                r"raven_demo\.h.*unsupported conditional.*invalid integer"):
            cparse.parse(include_dir)
        header = (
            '#define RAVEN_API_VERSION "0.3"\n'
            '#define R_DEMO_BAD 08\n'
            'RAVEN_API int Rdemo_get(void);\n')
        include_dir = self.make_fixture({"raven_demo.h": header})
        with self.assertRaisesRegex(
                ValueError,
                r"raven_demo\.h.*cannot evaluate macro 'R_DEMO_BAD'.*invalid integer"):
            cparse.parse(include_dir)

    def test_lp64_base_aware_integer_literal_typing(self):
        self.assertEqual(cparse.evaluate("~0xFFFFFFFF", {}), 0)
        self.assertEqual(cparse.evaluate("0xFFFFFFFF == -1", {}), 1)
        self.assertEqual(cparse.evaluate("0xFFFFFFFF + 1", {}), 0)
        self.assertEqual(cparse.evaluate("~037777777777", {}), 0)
        self.assertEqual(cparse.evaluate("0xFFFFFFFFFFFFFFFF == -1", {}), 1)
        self.assertEqual(cparse.evaluate("2147483648 > 0", {}), 1)
        with self.assertRaisesRegex(
                ValueError, r"integer literal '18446744073709551615' out of range"):
            cparse.evaluate("18446744073709551615", {})
        header = """#define RAVEN_API_VERSION "0.3"
#define R_DEMO_INV (~0xFFFFFFFF)
#define R_DEMO_CMP (0xFFFFFFFF == -1)
#define R_DEMO_ADD (0xFFFFFFFF + 1)
#define R_DEMO_OCT (~037777777777)
RAVEN_API int Rdemo_get(void);
"""
        include_dir = self.make_fixture({"raven_demo.h": header})
        api = cparse.parse(include_dir)
        defines = {name: (kind, value) for name, kind, value in api.defines}
        self.assertEqual(defines["R_DEMO_INV"], ("int", 0))
        self.assertEqual(defines["R_DEMO_CMP"], ("int", 1))
        self.assertEqual(defines["R_DEMO_ADD"], ("int", 0))
        self.assertEqual(defines["R_DEMO_OCT"], ("int", 0))

    def test_invalid_id_known_value_is_unsigned_32_bit(self):
        header = """#define RAVEN_API_VERSION "0.3"
#define R_INVALID_ID ((Rid)-1)
typedef struct RArr {
    int x[R_INVALID_ID + 1 == 0 ? 4 : 1];
} RArr;
RAVEN_API int Rdemo_get(void);
"""
        include_dir = self.make_fixture({"raven_demo.h": header})
        api = cparse.parse(include_dir)
        field = api.struct("RArr").fields[0]
        self.assertEqual(field.array, 4)

    def test_conditional_preprocessor_intmax_semantics(self):
        header = '''#define RAVEN_API_VERSION "0.3"
#if 1 << 31 > 0
#define R_DEMO_SHIFT31 1
#else
#define R_DEMO_SHIFT31 0
#endif
#if 0x7FFFFFFF + 1 > 0
#define R_DEMO_ADD 1
#else
#define R_DEMO_ADD 0
#endif
#if ~0U == 0xFFFFFFFFFFFFFFFF
#define R_DEMO_NOT_U 1
#else
#define R_DEMO_NOT_U 0
#endif
#if 1U << 32 > 0
#define R_DEMO_USHIFT32 1
#else
#define R_DEMO_USHIFT32 0
#endif
#if 1L << 31 > 0
#define R_DEMO_LSHIFT31 1
#else
#define R_DEMO_LSHIFT31 0
#endif
#if 1LL << 31 > 0
#define R_DEMO_LLSHIFT31 1
#else
#define R_DEMO_LLSHIFT31 0
#endif
#if (1 == 1) << 31 > 0
#define R_DEMO_BOOLSHIFT31 1
#else
#define R_DEMO_BOOLSHIFT31 0
#endif
#if (uint8_t)-1 == 0xFFFFFFFFFFFFFFFF
#define R_DEMO_UNSIGNED_CAST 1
#else
#define R_DEMO_UNSIGNED_CAST 0
#endif
#if (int8_t)300 == 300
#define R_DEMO_SIGNED_CAST 1
#else
#define R_DEMO_SIGNED_CAST 0
#endif
#if 1U - 2U > 0
#define R_DEMO_UWRAP 1
#else
#define R_DEMO_UWRAP 0
#endif
RAVEN_API int Rdemo_get(void);
'''
        include_dir = self.make_fixture({"raven_demo.h": header})
        api = cparse.parse(include_dir)
        defines = {name: (kind, value) for name, kind, value in api.defines}
        for name in ("R_DEMO_SHIFT31", "R_DEMO_ADD", "R_DEMO_NOT_U",
                     "R_DEMO_USHIFT32", "R_DEMO_LSHIFT31", "R_DEMO_LLSHIFT31",
                     "R_DEMO_BOOLSHIFT31", "R_DEMO_UNSIGNED_CAST",
                     "R_DEMO_SIGNED_CAST", "R_DEMO_UWRAP"):
            self.assertEqual(defines[name], ("int", 1), name)

    def test_define_redefinition_undef_and_lazy_final_values(self):
        header = '''#define RAVEN_API_VERSION "0.3"
#define R_DEMO_A 1
#define R_DEMO_B R_DEMO_A
#define R_DEMO_GONE 7
#undef R_DEMO_GONE
#undef R_DEMO_NEVER
#define R_DEMO_A 2
#define R_DEMO_LATE R_DEMO_LATER
#define R_DEMO_LATER 9
#define R_DEMO_SUM (R_DEMO_B + R_DEMO_A)
#define R_DEMO_TWICE 1
#define R_DEMO_TWICE 2
#define R_DEMO_REBORN 1
#undef R_DEMO_REBORN
#define R_DEMO_REBORN 8
RAVEN_API int Rdemo_get(void);
'''
        include_dir = self.make_fixture({"raven_demo.h": header})
        api = cparse.parse(include_dir)
        expected = [
            ("RAVEN_API_VERSION", "str", "0.3"),
            ("R_DEMO_A", "int", 2),
            ("R_DEMO_B", "int", 2),
            ("R_DEMO_LATE", "int", 9),
            ("R_DEMO_LATER", "int", 9),
            ("R_DEMO_SUM", "int", 4),
            ("R_DEMO_TWICE", "int", 2),
            ("R_DEMO_REBORN", "int", 8),
        ]
        self.assertEqual(api.defines, expected)

    def test_string_macro_rejects_surrogate_codepoints(self):
        for escape in ("D800", "DFFF"):
            with self.subTest(escape=escape):
                header = (
                    '#define RAVEN_API_VERSION "0.3"\n'
                    '#define R_DEMO_BAD "\\x%s"\n'
                    'RAVEN_API int Rdemo_get(void);\n' % escape)
                include_dir = self.make_fixture({"raven_demo.h": header})
                with self.assertRaisesRegex(
                        ValueError,
                        r"raven_demo\.h.*invalid hex escape.*R_DEMO_BAD"):
                    cparse.parse(include_dir)

    def test_string_macro_escape_diagnostic_arguments(self):
        header = (
            '#define RAVEN_API_VERSION "0.3"\n'
            r'#define R_DEMO_BAD "bad \u0041 escape"' + '\n'
            'RAVEN_API int Rdemo_get(void);\n')
        include_dir = self.make_fixture({"raven_demo.h": header})
        with self.assertRaises(ValueError) as caught:
            cparse.parse(include_dir)
        message = str(caught.exception)
        self.assertIn("unsupported escape '\\u'", message)
        self.assertIn("string macro 'R_DEMO_BAD'", message)

    def test_undef_of_never_defined_macro_keeps_unknown_strictness(self):
        header = (
            '#define RAVEN_API_VERSION "0.3"\n'
            '#undef NEVER_DEFINED\n'
            '#if NEVER_DEFINED\n'
            '#define R_DEMO_BRANCH 1\n'
            '#endif\n'
            'RAVEN_API int Rdemo_get(void);\n')
        include_dir = self.make_fixture({"raven_demo.h": header})
        with self.assertRaisesRegex(
                ValueError,
                r"raven_demo\.h.*unsupported conditional.*unknown macro 'NEVER_DEFINED'"):
            cparse.parse(include_dir)

    def test_forward_macro_references_in_defines(self):
        header = '''#define RAVEN_API_VERSION "0.3"
#define R_DEMO_A R_DEMO_B
#define R_DEMO_B 1
#if R_DEMO_A
#define R_DEMO_C (R_DEMO_D + 1)
#endif
#define R_DEMO_D 41
RAVEN_API int Rdemo_get(void);
'''
        include_dir = self.make_fixture({"raven_demo.h": header})
        api = cparse.parse(include_dir)
        defines = {name: (kind, value) for name, kind, value in api.defines}
        self.assertEqual(defines["R_DEMO_A"], ("int", 1))
        self.assertEqual(defines["R_DEMO_B"], ("int", 1))
        self.assertEqual(defines["R_DEMO_C"], ("int", 42))
        self.assertEqual(defines["R_DEMO_D"], ("int", 41))
        self.assertEqual([name for name, kind, value in api.defines],
                         ["RAVEN_API_VERSION", "R_DEMO_A", "R_DEMO_B",
                          "R_DEMO_C", "R_DEMO_D"])


class RealParserHardeningTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.include_dir = os.path.join(ROOT, "Raven", "include")
        cls.api = cparse.parse(cls.include_dir)

    def test_audited_flags(self):
        expected = {
            "RWindowFlags", "RModifier", "RPenButton", "RPdfPaint",
            "RPdfTextStyle", "RPdfPrintFlags", "RLanguageFlags", "RSearchFlags",
            "RHeaderButtons", "RDiffFlags", "RNotificationFeature",
            "RFileDialogFlags", "RShaderFlags", "RRichTextStyle",
        }
        self.assertEqual(set(cparse.FLAG_ENUMS), expected)
        self.assertEqual({e.name for e in self.api.enums if e.flags}, expected)
        self.assertFalse(self.api.enum("RDragOperation").flags)
        self.assertTrue(self.api.enum("RPdfPrintFlags").flags)

    def test_typedefs_and_classify_real_api(self):
        self.assertEqual(self.api.typedefs["Rid"], "uint32_t")
        self.assertEqual(self.api.typedefs["Ruint"], "uint32_t")
        self.assertEqual(cparse.classify("Rid", self.api), ("scalar", "id"))
        self.assertEqual(cparse.classify("Ruint", self.api), ("scalar", "uint32"))
        self.assertEqual(cparse.classify("uint32_t", self.api), ("scalar", "uint32"))
        self.assertEqual(cparse.classify("Rid*", self.api), ("out", ("scalar", "id")))
        self.assertEqual(cparse.classify("const float*", self.api), ("carray", "float"))

    def test_real_headers_carry_headers_and_locations(self):
        for collection in (self.api.functions, self.api.structs,
                           self.api.enums, self.api.callbacks):
            for item in collection:
                self.assertTrue(item.header.endswith(".h"), item.name)
                self.assertIsNotNone(item.location, item.name)
                self.assertEqual(item.location.header, item.header)
                self.assertGreaterEqual(item.location.line, 1)
                self.assertGreaterEqual(item.location.column, 1)
        for struct in self.api.structs:
            for field in struct.fields:
                self.assertEqual(field.header, struct.header)
                self.assertIsNotNone(field.location, field.name)
        function = self.api.function("Rwindow_create")
        self.assertEqual(function.header, "raven_window.h")
        source_path = os.path.join(self.include_dir, "raven", function.header)
        with open(source_path, encoding="utf-8") as handle:
            lines = handle.readlines()
        line = lines[function.location.line - 1]
        self.assertTrue(line[function.location.column - 1:].startswith("RAVEN_API"))

    def test_real_fixed_array_fields_use_int_lengths(self):
        fields = {(struct.name, field.name): field
                  for struct in self.api.structs for field in struct.fields}
        self.assertEqual(fields[("RTileItem", "uv")].array, 4)
        self.assertEqual(fields[("RXmlError", "message")].array, 160)
        self.assertIsNone(fields[("RInitDesc", "app_name")].array)


if __name__ == "__main__":
    unittest.main()
