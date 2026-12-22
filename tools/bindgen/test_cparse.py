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
        self.assertEqual(len(self.api.functions), 1646)
        self.assertEqual(len(self.api.enums), 102)
        self.assertEqual(len(self.api.structs), 35)
        self.assertEqual(len(self.api.callbacks), 105)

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
        self.assertEqual(total, 1672)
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
            "RFileDialogFlags", "RShaderFlags",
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
