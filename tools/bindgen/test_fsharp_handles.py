"""Session-tagged handles in the generated F# typed layer."""

import os
import sys
import unittest
from unittest import mock

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
sys.path.insert(0, HERE)

import cparse  # noqa: E402
import gen_fsharp  # noqa: E402


class FsharpHandleTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.api = cparse.parse(os.path.join(ROOT, "Raven", "include"))
        cls.by_name = {f.name: f for f in cls.api.functions}

    def test_handles_are_packed_uint64_with_session_epoch(self):
        text = gen_fsharp.emit_types(self.api)
        self.assertIn("val mutable private value : uint64", text)
        self.assertIn("val private value : uint64", text)
        self.assertIn("member internal this.IsCurrent =", text)
        self.assertIn("Raven.Runtime.currentSessionEpoch()", text)
        self.assertIn("static member FromRaw(value: uint32) =", text)
        self.assertIn("member this.Dispose() =", text)
        self.assertIn("interface IDisposable with", text)
        self.assertIn("Raven.Runtime.destroyHandle", text)
        self.assertIn("Raven.Runtime.isHandleDestroyed this.value", text)

    def test_wrapper_checks_handle_before_calling_c(self):
        f = self.by_name["Rwindow_set_size"]
        wrapper = gen_fsharp.fs_wrapper(self.api, "window", f)
        self.assertIsNotNone(wrapper)
        self.assertTrue(wrapper["guards"])
        out = []
        self.assertTrue(gen_fsharp.emit_wrapper(out, self.api, f, wrapper))
        text = "\n".join(out)
        self.assertIn("if not ((window.IsCurrent)) then", text)
        self.assertIn("else\n", text)
        self.assertIn("R.Rwindow_set_size(window.Value", text)

    def test_events_reject_stale_handles_and_key_by_packed_handle(self):
        text = gen_fsharp.emit_events(self.api)
        self.assertIn("Dictionary<struct (uint64 * string), obj>()", text)
        self.assertIn("if not button.IsCurrent then", text)
        self.assertIn("Raven.Types.Widget.FromRaw", text)
        self.assertIn("Subscription.CreateForHandle(button.Packed", text)
        self.assertIn("addHandleDestroyListener", text)
        self.assertIn("let prune (packed: uint64)", text)
        self.assertIn("addCleanupOnce", text)
        self.assertIn("let attach (widget: Raven.Types.Widget)", text)
        self.assertIn("handleKeys", text)
        self.assertIn("let isCurrent (widget: Raven.Types.Widget)", text)
        self.assertIn("let remove (widget: Raven.Types.Widget)", text)
        self.assertIn("lock gate", text)
        self.assertIn("Raven.Runtime.assertUiThread", text)
        self.assertIn(
            "Raven.DestroyImpl.collectWindowCloseSnapshot window.Value", text)
        self.assertIn(
            "Raven.DestroyImpl.deferCloseSnapshots [ before; after ]", text)
        self.assertIn("Raven.DestroyImpl.restoreWindowCloseCallback window", text)
        native = text.index("Raven.Raw.Rbutton_set_clicked_callback(button.Value, callback")
        slot = "clicked|Rbutton_set_clicked_callback"
        rebind = text.index('EventTokens.rebind button "%s" token' % slot)
        current = text.index('EventTokens.isCurrent button "%s" token' % slot)
        remove = text.index('EventTokens.remove button "%s" token' % slot)
        self.assertLess(native, rebind)
        self.assertLess(current, remove)


    def test_events_assert_ui_thread_before_native_setter(self):
        text = gen_fsharp.emit_events(self.api)
        cases = [
            ("Raven.Runtime.assertUiThread \"Button.onClicked\"",
             "Raven.Raw.Rbutton_set_clicked_callback(button.Value, callback"),
            ("Raven.Runtime.assertUiThread \"WindowEvents.onResize\"",
             "Raven.Raw.Rwindow_set_resize_callback(window.Value, callback"),
            ("Raven.Runtime.assertUiThread \"TrayEvents.onClicked\"",
             "Raven.Raw.Rtray_set_clicked_callback(tray.Value, callback"),
            ("Raven.Runtime.assertUiThread \"CoreEvents.onDeviceReset\"",
             "Raven.Raw.Rset_device_reset_callback(callback"),
        ]
        for guard, native in cases:
            with self.subTest(native=native):
                self.assertIn(guard, text)
                self.assertLess(text.index(guard), text.index(native))
        button_guard = text.index("Raven.Runtime.assertUiThread \"Button.onClicked\"")
        button_invalid = text.index("if not button.IsCurrent then", button_guard)
        button_native = text.index("Raven.Raw.Rbutton_set_clicked_callback(button.Value, callback")
        self.assertLess(button_guard, button_invalid)
        self.assertLess(button_guard, button_native)


    def test_stale_enum_defaults_use_zero(self):
        self.assertEqual(
            gen_fsharp.fs_default_expr("Raven.Types.Modifier", "Rtest", self.api),
            "enum<Raven.Types.Modifier> 0")
        self.assertEqual(
            gen_fsharp.fs_default_expr("Raven.Types.WidgetType", "Rtest", self.api),
            "enum<Raven.Types.WidgetType> 0")
        self.assertEqual(
            gen_fsharp.fs_default_expr("Raven.Types.WindowFlags", "Rtest", self.api),
            "enum<Raven.Types.WindowFlags> 0")
        self.assertEqual(
            gen_fsharp.fs_default_expr("Raven.Types.ErrorCode", "Rtest", self.api),
            "Raven.Types.ErrorCode.ofInt 0")

    def test_unexpressible_stale_default_fails_with_context(self):
        with self.assertRaisesRegex(ValueError, "SomeUnknownType.*Rtest"):
            gen_fsharp.fs_default_expr("SomeUnknownType", "Rtest", self.api)

    def test_tree_item_and_popup_overrides_are_wired(self):
        self.assertIn("drawFrame", gen_fsharp.FS_OVERRIDES["core"])
        self.assertIn("waitFrame", gen_fsharp.FS_OVERRIDES["core"])
        self.assertIn("treeItemDestroy", gen_fsharp.FS_OVERRIDES["controls"])
        self.assertIn("treeViewClearItems", gen_fsharp.FS_OVERRIDES["controls"])
        self.assertIn("windowClosePopups", gen_fsharp.FS_OVERRIDES["controls"])
        self.assertNotIn("windowClosePopups", gen_fsharp.FS_OVERRIDES["shell"])
        self.assertIn("dockAreaClosePanel", gen_fsharp.FS_OVERRIDES["shell"])
        self.assertIn("dockAreaDockPanel", gen_fsharp.FS_OVERRIDES["shell"])
        self.assertIn("dockAreaMovePanel", gen_fsharp.FS_OVERRIDES["shell"])
        self.assertIn("dockAreaFloatPanel", gen_fsharp.FS_OVERRIDES["shell"])
        self.assertIn("documentCreateWindow", gen_fsharp.FS_OVERRIDES["xml"])
        self.assertIn("documentDestroy", gen_fsharp.FS_OVERRIDES["xml"])
        self.assertIn("dialogClose", gen_fsharp.FS_OVERRIDES["dialogs"])
        self.assertIn("popupClose", gen_fsharp.FS_OVERRIDES["dialogs"])
        text = gen_fsharp.emit_idiomatic(self.api)
        self.assertIn("let drawFrame = CoreImpl.drawFrame", text)
        self.assertIn("let waitFrame = CoreImpl.waitFrame", text)
        self.assertIn("let treeItemDestroy = ControlsImpl.treeItemDestroy", text)
        self.assertIn("let treeViewClearItems = ControlsImpl.treeViewClearItems", text)
        self.assertEqual(
            text.count("let windowClosePopups = ControlsImpl.windowClosePopups"), 2)
        self.assertNotIn("R.Rtree_item_destroy", text)
        self.assertNotIn("R.Rwindow_close_popups", text)
        self.assertIn("Raven.Runtime.isTreeItemRaw item.Value", text)
        self.assertIn("Raven.Runtime.isTreeItemRaw value.Value", text)

    def test_tree_item_destroy_cannot_fall_back_to_generated_wrapper(self):
        controls = gen_fsharp.FS_OVERRIDES["controls"]
        with mock.patch.dict(gen_fsharp.FS_OVERRIDES,
                             {"controls": controls - {"treeItemDestroy"}},
                             clear=False):
            with self.assertRaisesRegex(ValueError, "Rtree_item_destroy"):
                gen_fsharp.emit_idiomatic(self.api)

    def test_dispose_invalidates_only_after_successful_destroy(self):
        text = gen_fsharp.emit_types(self.api)
        needle = ("if current && Raven.Runtime.destroyHandle "
                  "Raven.Runtime.HandleKind.Widget packed (uint32 packed) then")
        self.assertIn(needle, text)
        after = text.index(needle)
        self.assertGreater(text.index("this.value <- 0UL", after), after)

    def test_resource_destroyer_checks_tray_validity(self):
        text = gen_fsharp.emit_idiomatic(self.api)
        self.assertIn("if R.Rtray_is_valid raw_value = 0 then true", text)
        self.assertIn("R.Rtray_destroy raw_value", text)
        self.assertIn("R.Rtray_is_valid raw_value = 0)", text)
        self.assertIn("R.Rpdf_document_delete raw_value; true", text)

    def test_generate_validates_shared_nullable_tables(self):
        returns = gen_fsharp.shared.NULLABLE_CSTR_RETURNS
        self.assertIn("Rdrag_get_data", returns)
        with mock.patch.object(
                gen_fsharp.shared, "NULLABLE_CSTR_RETURNS",
                set(returns) - {"Rdrag_get_data"}):
            with self.assertRaisesRegex(
                    ValueError, "Rdrag_get_data.*NULLABLE_CSTR_RETURNS"):
                gen_fsharp.generate(self.api)

    def test_generate_validates_shared_api_tables(self):
        returns = gen_fsharp.shared.BITS_RETURNS
        with mock.patch.object(
                gen_fsharp.shared, "BITS_RETURNS",
                set(returns) | {"Rno_such_function"}):
            with self.assertRaisesRegex(
                    ValueError, "Rno_such_function: in BITS_RETURNS"):
                gen_fsharp.generate(self.api)


if __name__ == "__main__":
    unittest.main()
