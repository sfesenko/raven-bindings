"""Callback inventories, event shapes and field coverage."""

import os
import sys
import unittest
from unittest import mock

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
sys.path.insert(0, HERE)

import callback_inventory as inventory  # noqa: E402
import cparse  # noqa: E402
import gen_fsharp  # noqa: E402
import gen_luajit_classes as lua  # noqa: E402
import gen_ocaml  # noqa: E402


def synthetic_api(functions=(), callbacks=(), structs=(), enums=()):
    api = cparse.Api()
    api.version = "test"
    api.typedefs = {"Rid": "uint32_t", "Ruint": "uint32_t"}
    for callback in callbacks:
        api.callbacks.append(callback)
    for structure in structs:
        api.structs.append(structure)
    for enum in enums:
        api.enums.append(enum)
    for function in functions:
        api.functions.append(function)
    return api


def simple_chain():
    callback = cparse.Callback(
        "RGoodCallback", "void",
        [cparse.Param("Rid", "sender"), cparse.Param("void*", "user_data")],
        "", "h")
    take = cparse.Function(
        "Rgood_take", "void",
        [cparse.Param("RGoodCallback", "callback"),
         cparse.Param("void*", "user_data")], "", "h")
    setter = cparse.Function(
        "Rgood_set_callback", "void",
        [cparse.Param("Rid", "widget"),
         cparse.Param("RGoodCallback", "callback"),
         cparse.Param("void*", "user_data")], "", "h")
    plain = cparse.Function("Rplain", "void", [], "", "h")
    host = cparse.Struct(
        "RHost", [cparse.Field("fnptr", "wake", None, "")], "", "h")
    return synthetic_api(
        functions=[take, setter, plain], callbacks=[callback],
        structs=[host])


class RealCallbackInventoryTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.api = cparse.parse(os.path.join(ROOT, "Raven", "include"))
        cls.functions = set(inventory.callback_taking_functions(cls.api))
        cls.fields = set(inventory.callback_fields(cls.api))

    def test_real_counts(self):
        self.assertEqual(len(self.functions), 135)
        self.assertEqual(len(self.fields), 13)

    def test_fsharp_inventory_covers_all_callbacks_and_fields(self):
        events = {entry["setter"] for entry in gen_fsharp.FS_EVENTS}
        typed = set(gen_fsharp.FS_TYPED_ELSEWHERE)
        raw = set(gen_fsharp.FS_RAW_ONLY)
        self.assertEqual(len(events), 104)
        self.assertFalse(events & typed)
        self.assertFalse(events & raw)
        self.assertFalse(typed & raw)
        self.assertEqual(events | typed | raw, self.functions)
        self.assertEqual(set(gen_fsharp.FS_CALLBACK_FIELDS), self.fields)
        gen_fsharp.validate_event_inventory(self.api)

    def test_ocaml_inventory_covers_all_callbacks_and_fields(self):
        typed = set(gen_ocaml.OCAML_TYPED_ELSEWHERE)
        raw = set(gen_ocaml.OCAML_RAW_ONLY)
        self.assertEqual(len(typed), 20)
        self.assertEqual(len(raw), 115)
        self.assertFalse(typed & raw)
        self.assertEqual(typed | raw, self.functions)
        self.assertEqual(set(gen_ocaml.OCAML_CALLBACK_FIELDS), self.fields)
        gen_ocaml.validate_callback_inventory(self.api)

    def test_ocaml_generated_wrappers_do_not_handle_callback_functions(self):
        generated = []
        for file, _module, functions in gen_ocaml.grouped_functions(self.api):
            for function in functions:
                if function.name not in self.functions:
                    continue
                if gen_ocaml.idiomatic_function(self.api, file, function) is not None:
                    generated.append(function.name)
        self.assertEqual(generated, [])

    def test_ocaml_rejects_new_generated_callback_wrapper(self):
        original = gen_ocaml.idiomatic_function
        target = "Rlist_view_set_virtual_items"

        def fake(api, file, function):
            if function.name == target:
                return {"name": "fake"}
            return original(api, file, function)

        with mock.patch.object(gen_ocaml, "idiomatic_function", side_effect=fake):
            with self.assertRaisesRegex(ValueError, target):
                gen_ocaml.validate_callback_inventory(self.api)

    def test_lua_inventory_covers_all_callbacks_and_fields(self):
        generated = lua.generated_event_functions(self.api)
        handwritten = set(lua.LUA_HANDWRITTEN_EVENTS)
        raw = set(lua.LUA_RAW_ONLY)
        self.assertEqual(len(generated), 71)
        self.assertEqual(len(handwritten), 11)
        self.assertEqual(len(raw), 53)
        self.assertNotIn("Rviewport_set_draw_callback", generated)
        self.assertIn("Rviewport_set_draw_callback", raw)
        self.assertNotIn("Rcustom_set_paint_callback", generated)
        self.assertIn("Rcustom_set_paint_callback", raw)
        self.assertIn("Rlist_view_set_item_color_callback", handwritten)
        self.assertNotIn("Rlist_view_set_item_color_callback", raw)
        self.assertFalse(set(generated) & handwritten)
        self.assertFalse(set(generated) & raw)
        self.assertFalse(handwritten & raw)
        self.assertEqual(set(generated) | handwritten | raw, self.functions)
        self.assertEqual(set(lua.LUA_CALLBACK_FIELDS), self.fields)
        lua.validate_callback_inventory(self.api)

    def test_lua_generated_events_have_sender_shape(self):
        generated = lua.generated_event_functions(self.api)
        for name in sorted(generated):
            with self.subTest(event=name):
                callback = inventory.validate_event_shape(self.api, name)
                self.assertEqual(callback.params[0].ctype, "Rid")

    def test_lua_generated_output_omits_raw_only_viewport_draw(self):
        text = lua.generate(self.api)["luajit/raven/generated_classes.lua"]
        self.assertNotIn("Rviewport_set_draw_callback", text)
        self.assertIn("Rviewport_set_resize_callback", text)


class CallbackInventoryValidationTest(unittest.TestCase):
    def manifest(self):
        return {
            "typed": {
                "Rgood_take": "typed wrapper in test",
                "Rgood_set_callback": "typed event wrapper in test",
            },
            "raw_only": {},
            "fields": {("RHost", "wake"): "raw structure function pointer"},
        }

    def validate(self, manifest, api=None):
        api = simple_chain() if api is None else api
        inventory.validate_callback_inventory(
            api, "Test", manifest["typed"], manifest["raw_only"],
            manifest["fields"])

    def test_valid_manifest_accepts_structured_entries(self):
        manifest = {
            "typed": {
                "Rgood_take": {"description": "typed wrapper"},
                "Rgood_set_callback": "typed event wrapper in test",
            },
            "raw_only": {},
            "fields": {("RHost", "wake"): {"rationale": "raw fnptr"}},
        }
        self.validate(manifest)

    def test_missing_callback_function_fails(self):
        manifest = self.manifest()
        manifest["typed"] = {}
        with self.assertRaisesRegex(ValueError, "unaccounted.*Rgood_take"):
            self.validate(manifest)

    def test_unknown_manifest_function_fails(self):
        manifest = self.manifest()
        manifest["raw_only"]["Rfuture_callback"] = "not in the API"
        with self.assertRaisesRegex(ValueError, "unknown.*Rfuture_callback"):
            self.validate(manifest)

    def test_non_callback_function_in_manifest_fails(self):
        manifest = self.manifest()
        manifest["raw_only"]["Rplain"] = "not a callback parameter"
        with self.assertRaisesRegex(ValueError, "Rplain"):
            self.validate(manifest)

    def test_overlap_between_typed_and_raw_only_fails(self):
        manifest = self.manifest()
        manifest["raw_only"]["Rgood_take"] = "also raw"
        with self.assertRaisesRegex(ValueError, "both typed and raw-only.*Rgood_take"):
            self.validate(manifest)

    def test_empty_rationales_fail(self):
        manifest = self.manifest()
        manifest["typed"]["Rgood_take"] = "  "
        with self.assertRaisesRegex(ValueError, "empty.*Rgood_take"):
            self.validate(manifest)
        manifest = self.manifest()
        manifest["raw_only"]["Rgood_take"] = ""
        manifest["typed"] = {}
        with self.assertRaisesRegex(ValueError, "empty.*Rgood_take"):
            self.validate(manifest)
        manifest = self.manifest()
        manifest["fields"][("RHost", "wake")] = {"rationale": " "}
        with self.assertRaisesRegex(ValueError, "RHost.wake"):
            self.validate(manifest)

    def test_missing_and_unknown_callback_fields_fail(self):
        manifest = self.manifest()
        manifest["fields"] = {}
        with self.assertRaisesRegex(ValueError, "unaccounted.*RHost.wake"):
            self.validate(manifest)
        manifest = self.manifest()
        manifest["fields"][("RMissing", "field")] = "unknown field"
        with self.assertRaisesRegex(ValueError, "unknown.*RMissing.field"):
            self.validate(manifest)

    def test_unresolved_callback_type_fails(self):
        callback = cparse.Callback(
            "RBadCallback", "void", [cparse.Param("Rid", "sender")], "", "h")
        function = cparse.Function(
            "Rbad_take", "void", [cparse.Param("RUnknownCallback", "callback")],
            "", "h")
        api = synthetic_api(functions=[function], callbacks=[callback])
        with self.assertRaisesRegex(ValueError, "RUnknownCallback"):
            inventory.callback_taking_functions(api)

    def test_malformed_event_callback_sender_fails(self):
        bad_callback = cparse.Callback(
            "RBadCallback", "void",
            [cparse.Param("int", "not_sender"),
             cparse.Param("void*", "user_data")], "", "h")
        setter = cparse.Function(
            "Rbad_set_callback", "void",
            [cparse.Param("Rid", "widget"),
             cparse.Param("RBadCallback", "callback"),
             cparse.Param("void*", "user_data")], "", "h")
        api = synthetic_api(functions=[setter], callbacks=[bad_callback])
        with self.assertRaisesRegex(ValueError, "first parameter.*sender|first parameter.*Rid"):
            inventory.validate_event_shape(api, "Rbad_set_callback")

    def test_malformed_event_setter_shape_fails(self):
        callback = cparse.Callback(
            "RGoodCallback", "void",
            [cparse.Param("Rid", "sender"),
             cparse.Param("void*", "user_data")], "", "h")
        for params in (
                [cparse.Param("RGoodCallback", "callback"),
                 cparse.Param("void*", "user_data")],
                [cparse.Param("Rid", "widget"),
                 cparse.Param("RGoodCallback", "callback")]):
            setter = cparse.Function(
                "Rbad_set_callback", "void", params, "", "h")
            api = synthetic_api(functions=[setter], callbacks=[callback])
            with self.subTest(params=[p.ctype for p in params]):
                with self.assertRaisesRegex(ValueError, "shape"):
                    inventory.validate_event_shape(api, "Rbad_set_callback")

    def test_lua_extraction_rejects_unmarked_malformed_event(self):
        callback = cparse.Callback(
            "RBadCallback", "void",
            [cparse.Param("int", "not_sender"),
             cparse.Param("void*", "user_data")], "", "h")
        setter = cparse.Function(
            "Rdemo_set_changed_callback", "void",
            [cparse.Param("Rid", "widget"),
             cparse.Param("RBadCallback", "callback"),
             cparse.Param("void*", "user_data")], "", "h")
        widget_type = cparse.Enum(
            "RWidgetType", [("R_WIDGET_DEMO", 0, "")], "", "h")
        api = synthetic_api(
            functions=[setter], callbacks=[callback], enums=[widget_type])
        with self.assertRaisesRegex(ValueError, "first parameter"):
            lua.extract([setter], "DEMO", api)

    def test_fsharp_validation_rejects_missing_raw_entry(self):
        raw = dict(gen_fsharp.FS_RAW_ONLY)
        raw.pop("Rpermission_request")
        with mock.patch.object(gen_fsharp, "FS_RAW_ONLY", raw):
            with self.assertRaisesRegex(ValueError, "Rpermission_request"):
                gen_fsharp.validate_event_inventory(
                    cparse.parse(os.path.join(ROOT, "Raven", "include")))

    def test_ocaml_validation_rejects_missing_entries(self):
        api = cparse.parse(os.path.join(ROOT, "Raven", "include"))
        raw = dict(gen_ocaml.OCAML_RAW_ONLY)
        raw.pop("Rblock_editor_set_changed_callback")
        with mock.patch.object(gen_ocaml, "OCAML_RAW_ONLY", raw):
            with self.assertRaisesRegex(ValueError, "Rblock_editor_set_changed_callback"):
                gen_ocaml.validate_callback_inventory(api)
        fields = dict(gen_ocaml.OCAML_CALLBACK_FIELDS)
        fields.pop(("RAllocator", "alloc"))
        with mock.patch.object(gen_ocaml, "OCAML_CALLBACK_FIELDS", fields):
            with self.assertRaisesRegex(ValueError, "RAllocator.alloc"):
                gen_ocaml.validate_callback_inventory(api)

    def test_lua_validation_rejects_missing_and_overlap(self):
        api = cparse.parse(os.path.join(ROOT, "Raven", "include"))
        raw = dict(lua.LUA_RAW_ONLY)
        raw.pop("Raction_bind")
        with mock.patch.object(lua, "LUA_RAW_ONLY", raw):
            with self.assertRaisesRegex(ValueError, "Raction_bind"):
                lua.validate_callback_inventory(api)
        raw = dict(lua.LUA_RAW_ONLY)
        raw["Rbutton_set_clicked_callback"] = "duplicate"
        with mock.patch.object(lua, "LUA_RAW_ONLY", raw):
            with self.assertRaisesRegex(ValueError, "both typed and raw-only"):
                lua.validate_callback_inventory(api)
        fields = dict(lua.LUA_CALLBACK_FIELDS)
        fields.pop(("RHostPlatformDesc", "wake"))
        with mock.patch.object(lua, "LUA_CALLBACK_FIELDS", fields):
            with self.assertRaisesRegex(ValueError, "RHostPlatformDesc.wake"):
                lua.validate_callback_inventory(api)


if __name__ == "__main__":
    unittest.main()
