"""Shared metadata, fail-fast type checks and boolean setter/getter agreement."""

import os
import re
import subprocess
import sys
import unittest
from types import SimpleNamespace
from unittest import mock

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
sys.path.insert(0, HERE)

import bindgen_core as core  # noqa: E402
import bindgen_shared as shared  # noqa: E402
import cparse  # noqa: E402
import gen_fsharp  # noqa: E402
import gen_luajit_classes as lua  # noqa: E402
import gen_ocaml  # noqa: E402


def synthetic_api(enums=(), structs=(), callbacks=(), functions=()):
    return SimpleNamespace(
        version="test", enums=list(enums), structs=list(structs),
        callbacks=list(callbacks), defines=[], functions=list(functions),
        opaque=[], typedefs={}, enum_items={})


def self_parse_fsharp_modules(text):
    modules = {}
    current = None
    for line in text.splitlines():
        match = re.match(r"^module ([A-Za-z0-9_]+) =", line)
        if match:
            current = match.group(1)
            modules.setdefault(current, {})
            continue
        match = re.match(r"^    let ([A-Za-z0-9_]+) (.*)$", line)
        if match and current is not None:
            modules[current][match.group(1)] = match.group(2)
    return modules


class SharedMetadataTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.api = cparse.parse(os.path.join(ROOT, "Raven", "include"))

    def test_scalar_maps_are_shared_aliases(self):
        self.assertIs(gen_fsharp.SCALAR, core.FS_SCALAR_TYPES)
        self.assertIs(gen_ocaml.SCALAR_TYPE, core.OCAML_SCALAR_TYPES)
        self.assertIs(gen_ocaml.SCALAR_TYP, core.OCAML_SCALAR_CTYPES)
        self.assertIs(cparse.SCALARS, core.C_SCALARS)
        self.assertIs(gen_ocaml.MODULES, core.MODULES)
        self.assertIs(gen_ocaml.grouped_functions, core.grouped_functions)

    def test_handle_tables_validate_independently(self):
        core.validate_handle_tables(self.api)
        self.assertTrue(core.WIDGET_RETURNS)
        self.assertTrue(core.WIDGET_FUNCTION_PREFIXES)
        self.assertTrue(core.WIDGET_PARAM_NAMES)

    def test_unknown_rid_returns_and_params_raise(self):
        unknown_return = cparse.Function(
            "Rfuture_create", "Rid", [], "", "raven_core.h")
        with self.assertRaises(ValueError):
            core.return_handle(unknown_return)
        for function_name, parameter_name in (
                ("Rfuture_make", "mystery"),
                ("Rlabel_future", "mystery")):
            f = cparse.Function(
                function_name, "void",
                [cparse.Param("Rid", parameter_name)], "", "raven_controls.h")
            with self.assertRaises(ValueError):
                core.param_handle(f, f.params[0])

    def test_handle_validation_rejects_unknown_table_entries(self):
        returns = set(core.WIDGET_RETURNS) | {"Rfuture_create"}
        with mock.patch.object(core, "WIDGET_RETURNS", returns):
            with self.assertRaisesRegex(ValueError, "Rfuture_create"):
                core.validate_handle_tables(self.api)
        prefixes = tuple(core.WIDGET_FUNCTION_PREFIXES) + ("Rfuture_prefix",)
        with mock.patch.object(core, "WIDGET_FUNCTION_PREFIXES", prefixes):
            with self.assertRaisesRegex(ValueError, "Rfuture_prefix"):
                core.validate_handle_tables(self.api)
        names = set(core.WIDGET_PARAM_NAMES) | {"mystery"}
        with mock.patch.object(core, "WIDGET_PARAM_NAMES", names):
            with self.assertRaisesRegex(ValueError, "mystery"):
                core.validate_handle_tables(self.api)

    def test_fsharp_does_not_import_or_need_gen_ocaml(self):
        with open(os.path.join(HERE, "gen_fsharp.py"), encoding="utf-8") as handle:
            source = handle.read()
        self.assertNotIn("gen_ocaml", source)
        script = (
            "import sys\n"
            "sys.path.insert(0, %r)\n"
            "sys.modules['gen_ocaml'] = None\n"
            "import cparse, gen_fsharp\n"
            "api = cparse.parse(%r)\n"
            "assert 'gen_ocaml' not in sys.modules or sys.modules['gen_ocaml'] is None\n"
            "files = gen_fsharp.generate(api)\n"
            "assert set(files) == {'fsharp/src/Generated/Raw.fs',"
            " 'fsharp/src/Generated/Api.fs',"
            " 'fsharp/src/Generated/PublicApi.fs',"
            " 'fsharp/src/Generated/Events.fs'}\n"
            "import bindgen_core\n"
            "assert 'gen_ocaml' not in sys.modules or sys.modules['gen_ocaml'] is None\n"
        ) % (HERE, os.path.join(ROOT, "Raven", "include"))
        subprocess.check_call([sys.executable, "-c", script])


class FsharpTypeMappingTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.api = cparse.parse(os.path.join(ROOT, "Raven", "include"))

    def test_unsupported_kinds_fail_in_every_raw_context(self):
        unsupported = cparse.TypeInfo("unsupported_kind", None)
        fake_api = synthetic_api()
        param = cparse.Param("mystery_t", "value")
        callback = cparse.Callback("RMysteryCallback", "void", [param], "", "h")
        with mock.patch.object(gen_fsharp, "classify", return_value=unsupported):
            with self.assertRaises(ValueError):
                gen_fsharp.field_type(
                    fake_api, SimpleNamespace(ctype="mystery_t"))
            with self.assertRaises(ValueError):
                gen_fsharp.parameter_type(
                    fake_api,
                    cparse.Function("Rdemo", "void", [param], "", "h"), 0)
            with self.assertRaises(ValueError):
                gen_fsharp.return_type(fake_api, "mystery_t")
            with self.assertRaises(ValueError):
                gen_fsharp.callback_param_type(fake_api, param)
            with self.assertRaises(ValueError):
                gen_fsharp.callback_return_type(fake_api, "mystery_t")
            bad = synthetic_api(structs=[
                cparse.Struct("RBad", [
                    cparse.Field("mystery_t", "field", None, "")], "", "h")])
            with self.assertRaises(ValueError):
                gen_fsharp.emit_raw(bad)

    def test_struct_field_pointer_kinds_still_emit_nativeint(self):
        api = cparse.parse(os.path.join(ROOT, "Raven", "include"))
        for kind, ctype in (
                ("cstr", "const char*"), ("ptr", "void*"),
                ("fnptr", "fnptr"), ("cstr_array", "const char*const*")):
            field = SimpleNamespace(ctype=ctype)
            with mock.patch.object(
                    gen_fsharp, "classify",
                    return_value=cparse.TypeInfo(kind, None)):
                self.assertEqual(gen_fsharp.field_type(api, field), "nativeint")

    def test_unsupported_kind_examples_for_fields_raise(self):
        api = cparse.parse(os.path.join(ROOT, "Raven", "include"))
        for kind, detail in (
                ("out", ("scalar", "int")), ("bytes", None),
                ("cbytes", None), ("carray", "float"), ("cstr_out", None),
                ("owned_str", None), ("callback", "RButtonClickedCallback")):
            field = SimpleNamespace(ctype="example")
            with mock.patch.object(
                    gen_fsharp, "classify",
                    return_value=cparse.TypeInfo(kind, detail)):
                with self.assertRaises(ValueError, msg=kind):
                    gen_fsharp.field_type(api, field)

    def test_raw_signatures_keep_pointer_cstr_and_out_conversions(self):
        raw = gen_fsharp.emit_raw(self.api)
        self.assertIn(
            "type ActionCallback = delegate of sender: uint32 * "
            "action: nativeint * user_data: nativeint -> unit", raw)
        self.assertIn(
            "type TableCellColorCallback = delegate of table: uint32 * "
            "row: int * column: int * r: nativeint * g: nativeint * "
            "b: nativeint * a: nativeint * user_data: nativeint -> int", raw)
        self.assertIn(
            "type MeasureCallback = delegate of widget: uint32 * "
            "width: nativeint * height: nativeint * user_data: nativeint -> unit",
            raw)
        self.assertIn(
            "extern uint32 Rfont_create(nativeint data, unativeint data_size)",
            raw)
        self.assertIn(
            "extern nativeint Rfile_read("
            "[<MarshalAs(UnmanagedType.LPUTF8Str)>] string path, nativeint size)",
            raw)


class FsharpEnumCollisionTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.api = cparse.parse(os.path.join(ROOT, "Raven", "include"))

    def test_current_api_has_no_duplicates(self):
        gen_fsharp.validate_raw_type_names(self.api)
        gen_fsharp.validate_api_type_names(self.api)

    def test_struct_rinsets_in_raw_is_allowed(self):
        raw = gen_fsharp.emit_raw(self.api)
        self.assertIn("type Insets =", raw)
        # Raven.Types keeps the hand-written Insets record from ValueTypes.fs.
        self.assertEqual(gen_fsharp.handwritten_value_type_names() & {"Insets"}, {"Insets"})

    def test_enum_colliding_with_value_types_fails(self):
        enum = cparse.Enum("RInsets", [("R_INSETS_VALUE", 0, "")], "", "h")
        api = synthetic_api(enums=[enum])
        with self.assertRaisesRegex(ValueError, "Insets"):
            gen_fsharp.emit_types(api)
        pixels = cparse.Enum("RPixels", [("R_PIXELS_VALUE", 0, "")], "", "h")
        with self.assertRaisesRegex(ValueError, "Pixels"):
            gen_fsharp.emit_types(synthetic_api(enums=[pixels]))

    def test_enum_colliding_with_api_fixed_type_fails(self):
        enum = cparse.Enum("RWindow", [("R_WINDOW_VALUE", 0, "")], "", "h")
        with self.assertRaisesRegex(ValueError, "Window"):
            gen_fsharp.emit_types(synthetic_api(enums=[enum]))

    def test_duplicate_generated_enum_names_fail(self):
        first = cparse.Enum("RFoo", [("R_FOO_A", 0, "")], "", "h")
        second = cparse.Enum("RFoo", [("R_FOO_B", 1, "")], "", "h")
        api = synthetic_api(enums=[first, second])
        with self.assertRaisesRegex(ValueError, "duplicate"):
            gen_fsharp.emit_types(api)
        with self.assertRaisesRegex(ValueError, "duplicate"):
            gen_fsharp.emit_raw(api)

    def test_enum_and_struct_collision_in_raw_fails(self):
        enum = cparse.Enum("RThing", [("R_THING_A", 0, "")], "", "h")
        struct = cparse.Struct("RThing", [], "", "h")
        with self.assertRaisesRegex(ValueError, "Thing"):
            gen_fsharp.emit_raw(synthetic_api(enums=[enum], structs=[struct]))
        # A raw enum/struct collision does not matter to the handwritten types
        # unless Api.fs also emits a colliding enum.
        gen_fsharp.validate_api_type_names(synthetic_api(enums=[enum]))

    def test_callback_names_collide_in_the_raw_namespace(self):
        callback = cparse.Callback("RThing", "void", [], "", "h")
        enum = cparse.Enum("RThing", [("R_THING_A", 0, "")], "", "h")
        struct = cparse.Struct("RThing", [], "", "h")
        with self.assertRaisesRegex(ValueError, "enum and callback.*Thing"):
            gen_fsharp.validate_raw_type_names(
                synthetic_api(enums=[enum], callbacks=[callback]))
        with self.assertRaisesRegex(ValueError, "structure and callback.*Thing"):
            gen_fsharp.validate_raw_type_names(
                synthetic_api(structs=[struct], callbacks=[callback]))
        with self.assertRaisesRegex(ValueError, "duplicate generated type names.*Thing"):
            gen_fsharp.validate_raw_type_names(
                synthetic_api(callbacks=[callback, callback]))

    def test_handwritten_value_types_fail_fast_when_missing(self):
        with mock.patch.object(
                gen_fsharp, "VALUE_TYPES_PATH",
                os.path.join(HERE, "missing", "ValueTypes.fs")):
            with self.assertRaises(OSError):
                gen_fsharp.handwritten_value_type_names()
            with self.assertRaises(OSError):
                gen_fsharp.validate_api_type_names(self.api)


class OcamlDirectAndBooleanTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.api = cparse.parse(os.path.join(ROOT, "Raven", "include"))
        cls.by_name = {f.name: f for f in cls.api.functions}
        cls.file_by_function = {
            f.name: file
            for file, _module, functions in shared.grouped_functions(cls.api)
            for f in functions
        }
        cls.fsharp_files = gen_fsharp.generate(cls.api)
        cls.fsharp_public = cls.fsharp_files["fsharp/src/Generated/PublicApi.fs"]
        cls.fsharp_modules = self_parse_fsharp_modules(cls.fsharp_public)
        with open(os.path.join(ROOT, "bindings", "fsharp", "src", "Api.fs"),
                  encoding="utf-8") as handle:
            cls.fsharp_handwritten = handle.read()
        cls.ocaml_files = gen_ocaml.generate(cls.api)

    def test_direct_c_copies_text_without_parameter_shadowing(self):
        f = cparse.Function(
            "Rdemo_text", "void",
            [cparse.Param("const char*", "text"),
             cparse.Param("int", "copy")],
            "", "raven_core.h")
        ml = gen_ocaml.emit_direct_ml(self.api, "core", [f])
        self.assertIn("external rdemo_text : string -> int -> unit", ml)
        self.assertNotIn("rdemo_text_copy", ml)
        c = gen_ocaml.emit_direct_c(self.api, "core", [f])
        self.assertIn("caml_string_length(text)", c)
        self.assertIn("String_val(text)", c)
        self.assertIn("caml_stat_alloc", c)
        self.assertIn("caml_stat_free", c)
        self.assertNotIn("caml_raven_direct_core__copy", c)
        # A text parameter named copy gets a distinct C local name too.
        f2 = cparse.Function(
            "Rdemo_text2", "void",
            [cparse.Param("const char*", "copy"),
             cparse.Param("int", "index")],
            "", "raven_core.h")
        c2 = gen_ocaml.emit_direct_c(self.api, "core", [f2])
        self.assertIn("caml_raven_direct_core__rdemo_text2", c2)
        self.assertIn("caml_string_length(copy)", c2)
        self.assertIn("caml_stat_free", c2)

    def test_no_boolean_cache_or_heuristics_remain(self):
        self.assertFalse(hasattr(gen_ocaml, "_BOOLEAN_RETURNS"))
        self.assertFalse(hasattr(gen_ocaml, "boolean_return_name"))
        self.assertEqual(len(shared.BOOLEAN_RETURN_FUNCTIONS), 270)
        self.assertEqual(len(shared.BOOLEAN_PARAMS), 176)
        self.assertEqual(len(shared.BOOLEAN_PROPERTIES), 59)
        shared.validate_boolean_metadata(self.api)
        gen_ocaml.check_api_tables(self.api)

    def test_explicit_boolean_metadata_only(self):
        fake = cparse.Function(
            "Rfuture_is_ready", "int", [],
            "@return R_TRUE when ready, R_FALSE otherwise.", "h")
        api = synthetic_api(functions=[fake])
        self.assertEqual(shared.boolean_returns(api), set())
        self.assertFalse(
            shared.is_boolean_param("Rfuture_set_enabled", "enabled"))
        self.assertFalse(
            shared.is_boolean_param("Rfuture_set_loop", "loop"))

    def test_boolean_returns_do_not_leak_between_apis(self):
        one = synthetic_api(functions=[
            cparse.Function("Rwindow_is_valid", "int", [], "", "h")])
        two = synthetic_api(functions=[
            cparse.Function("Rfuture_is_ready", "int", [], "", "h")])
        self.assertEqual(shared.boolean_returns(one), {"Rwindow_is_valid"})
        self.assertEqual(shared.boolean_returns(two), set())
        self.assertEqual(shared.boolean_returns(one), {"Rwindow_is_valid"})

    def test_invalid_boolean_metadata_fails(self):
        with mock.patch.object(
                shared, "BOOLEAN_RETURN_FUNCTIONS",
                set(shared.BOOLEAN_RETURN_FUNCTIONS) | {"Rmissing_bool"}):
            with self.assertRaisesRegex(ValueError, "Rmissing_bool"):
                shared.validate_boolean_metadata(self.api)
        with mock.patch.object(
                shared, "BOOLEAN_PARAMS",
                set(shared.BOOLEAN_PARAMS) | {("Rmissing_set", "enabled")}):
            with self.assertRaisesRegex(ValueError, "Rmissing_set"):
                shared.validate_boolean_metadata(self.api)
        with mock.patch.object(
                shared, "BOOLEAN_PROPERTIES",
                set(shared.BOOLEAN_PROPERTIES)
                | {("Rwidget_set_enabled", "enabled", "Rwidget_get_window")}):
            with self.assertRaisesRegex(ValueError, "Rwidget_get_window"):
                shared.validate_boolean_metadata(self.api)
        with mock.patch.object(
                shared, "BOOLEAN_PROPERTIES",
                set(shared.BOOLEAN_PROPERTIES)
                | {("Rwidget_set_enabled", "missing", "Rwidget_is_enabled")}):
            with self.assertRaisesRegex(ValueError, "missing"):
                shared.validate_boolean_metadata(self.api)

    def test_boolean_properties_agree_in_shared_metadata(self):
        for setter, parameter, getter in shared.BOOLEAN_PROPERTIES:
            with self.subTest(setter=setter, getter=getter):
                self.assertIn((setter, parameter), shared.BOOLEAN_PARAMS)
                self.assertIn(getter, shared.BOOLEAN_RETURN_FUNCTIONS)
                self.assertEqual(
                    shared.type_expr(
                        self.api, "int", "arg", setter, parameter), "bool")
                self.assertEqual(
                    shared.type_expr(
                        self.api, "int", "return", getter), "bool")
                wrapper = gen_ocaml.idiomatic_function(
                    self.api, self._file_for(setter), self.by_name[setter])
                self.assertIsNotNone(wrapper)
                self.assertIn("bool", [p[1] for p in wrapper["params"]])
                getter_wrapper = gen_ocaml.idiomatic_function(
                    self.api, self._file_for(getter), self.by_name[getter])
                self.assertIsNotNone(getter_wrapper)
                self.assertEqual(getter_wrapper["result"], "bool")

    def _file_for(self, name):
        try:
            return self.file_by_function[name]
        except KeyError:
            self.fail("no module for %s" % name)

    def _fsharp_module(self, file):
        for _header, module_file, module in shared.MODULES:
            if module_file == file:
                return gen_fsharp.module_name(module)
        self.fail("no F# module for %s" % file)

    def _fsharp_name(self, function_name):
        file = self._file_for(function_name)
        function = self.by_name[function_name]
        return (self._fsharp_module(file),
                gen_fsharp.function_name(shared.idiomatic_name(file, function)))

    def _handwritten_block(self, name):
        match = re.search(
            r"^    let %s\b.*?(?=^    let |\Z)" % re.escape(name),
            self.fsharp_handwritten, flags=re.M | re.S)
        if match is None:
            self.fail("hand-written implementation of %s not found" % name)
        return match.group(0)

    def test_boolean_properties_agree_in_fsharp_public_api(self):
        for setter, parameter, getter in sorted(shared.BOOLEAN_PROPERTIES):
            with self.subTest(setter=setter, getter=getter):
                setter_module, setter_name = self._fsharp_name(setter)
                getter_module, getter_name = self._fsharp_name(getter)
                self.assertIn(setter_name,
                              self.fsharp_modules.get(setter_module, {}))
                self.assertIn(getter_name,
                              self.fsharp_modules.get(getter_module, {}))
                setter_signature = self.fsharp_modules[setter_module][setter_name]
                getter_signature = self.fsharp_modules[getter_module][getter_name]
                alias = re.match(r"= ([A-Za-z0-9_]+)\.([A-Za-z0-9_]+)$",
                                 setter_signature)
                if alias is None:
                    self.assertRegex(
                        setter_signature,
                        r"\([^()]*%s[^()]*: bool\)" % re.escape(parameter))
                else:
                    target_name = alias.group(2)
                    block = self._handwritten_block(target_name)
                    self.assertRegex(block, r"\([^()]*:\s*bool\)")
                getter_alias = re.match(r"= ([A-Za-z0-9_]+)\.([A-Za-z0-9_]+)$",
                                        getter_signature)
                if getter_alias is None:
                    self.assertRegex(getter_signature, r":\s*bool\s*=$")
                else:
                    target_name = getter_alias.group(2)
                    block = self._handwritten_block(target_name)
                    self.assertRegex(block, r"<>\s*0")

    def test_documented_boolean_setters_and_getter_agree_across_targets(self):
        expected = {
            "Rspin_box_set_buttons": "buttons",
            "Rtab_view_set_documents": "documents",
            "Rheader_bar_set_title_notch": "notch",
            "Risland_set_attached": "attached",
            "Rplot_set_axis_grid": "grid",
        }
        self.assertIn(
            ("Rspin_box_set_buttons", "buttons", "Rspin_box_get_buttons"),
            shared.BOOLEAN_PROPERTIES)
        for function, parameter in expected.items():
            with self.subTest(function=function):
                self.assertIn((function, parameter), shared.BOOLEAN_PARAMS)
                wrapper = gen_ocaml.idiomatic_function(
                    self.api, self._file_for(function), self.by_name[function])
                self.assertIsNotNone(wrapper)
                self.assertIn("bool", [p[1] for p in wrapper["params"]])
                module, name = self._fsharp_name(function)
                self.assertRegex(
                    self.fsharp_modules[module][name],
                    r"\([^()]*%s[^()]*: bool\)" % re.escape(parameter))
        getter = "Rspin_box_get_buttons"
        self.assertIn(getter, shared.BOOLEAN_RETURN_FUNCTIONS)
        getter_wrapper = gen_ocaml.idiomatic_function(
            self.api, self._file_for(getter), self.by_name[getter])
        self.assertIsNotNone(getter_wrapper)
        self.assertEqual(getter_wrapper["result"], "bool")
        module, name = self._fsharp_name(getter)
        self.assertRegex(self.fsharp_modules[module][name], r":\s*bool\s*=$")

    def test_no_unintended_setter_getter_boolean_disagreement(self):
        returns = shared.boolean_returns(self.api)
        functions = {f.name: f for f in self.api.functions}
        discovered = set()
        accidental = {
            ("Rwindow_set_inspector", "Rwindow_get_inspector"),
            ("Rcarousel_set_page", "Rcarousel_get_page"),
            ("Rwindow_set_text_input_selection",
             "Rwindow_get_text_input_selection"),
            ("Rdate_picker_set_selection",
             "Rdate_picker_get_selection"),
            ("Rrich_text_editor_set_style",
             "Rrich_text_editor_get_style"),
        }
        for f in self.api.functions:
            match = re.match(r"(.+)_set_(.+)$", f.name)
            if not match:
                continue
            prefix, suffix = match.groups()
            for getter_name in (prefix + "_get_" + suffix,
                                prefix + "_is_" + suffix):
                getter = functions.get(getter_name)
                if getter is None:
                    continue
                boolean_params = [
                    p.name for p in f.params
                    if (f.name, p.name) in shared.BOOLEAN_PARAMS]
                setter_bool = bool(boolean_params)
                getter_bool = getter_name in returns
                if setter_bool and getter_bool:
                    for parameter in boolean_params:
                        discovered.add((f.name, parameter, getter_name))
                elif setter_bool != getter_bool:
                    self.assertIn(
                        (f.name, getter_name), accidental,
                        "unintended boolean disagreement: %s -> %s"
                        % (f.name, getter_name))
        self.assertEqual(
            discovered, set(shared.BOOLEAN_PROPERTIES),
            "BOOLEAN_PROPERTIES must match every agreeing setter/getter pair")

    def test_accessibility_getters_are_bool_in_ocaml_and_fsharp(self):
        for expected in (
                "val get_high_contrast : unit -> bool",
                "val get_focus_always_visible : unit -> bool",
                "val get_reduce_motion : unit -> bool"):
            self.assertIn(
                expected,
                self.ocaml_files["ocaml/src/api/accessibility_generated.mli"])
        public = self.fsharp_public
        for name, raw in (
                ("getHighContrast", "Raccessibility_get_high_contrast"),
                ("getFocusAlwaysVisible",
                 "Raccessibility_get_focus_always_visible"),
                ("getReduceMotion", "Raccessibility_get_reduce_motion")):
            self.assertIn("let %s () : bool =" % name, public)
            self.assertIn("(raw_value <> 0)", public)

    def test_lua_uses_shared_boolean_params(self):
        self.assertFalse(hasattr(lua, "BOOL_NAMES"))
        # Unknown/unlisted names are not booleans just because of their name.
        self.assertEqual(
            lua.arg_kind(
                cparse.Param("int", "enabled"), self.api,
                "Rfuture_set_enabled"), "int")
        self.assertEqual(
            lua.arg_kind(
                cparse.Param("int", "loop"), self.api,
                "Rcarousel_set_loop"), "bool")
        self.assertEqual(
            lua.prop_kind(
                cparse.Param("int", "enabled"), self.api,
                "Rwidget_set_enabled"), "bool")
        self.assertEqual(
            lua.prop_kind(
                cparse.Param("int", "enabled"), self.api,
                "Rfuture_set_enabled"), "int")
        text = lua.generate(self.api)["luajit/raven/generated_classes.lua"]
        self.assertIn(
            '["loop"] = { get = { fn = "Rcarousel_get_loop" }, '
            'set = { fn = "Rcarousel_set_loop" }, kind = "bool" }', text)
        self.assertIn(
            '["set_section_folded"] = { fn = "Rtile_view_set_section_folded", '
            'args = { "index", "bool" } }', text)
        self.assertIn(
            '["set_column_sortable"] = { fn = "Rtable_set_column_sortable", '
            'args = { "index", "bool" } }', text)
        self.assertIn(
            '["set_axis_auto_fit"] = { fn = "Rplot_set_axis_auto_fit", '
            'args = { "enum:RPlotAxis", "bool" } }', text)


if __name__ == "__main__":
    unittest.main()
