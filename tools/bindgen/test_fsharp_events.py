"""The F# event table must account for every raw callback setter."""

import contextlib
import os
import re
import sys
import tempfile
import unittest
from unittest import mock

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
sys.path.insert(0, HERE)

import cparse  # noqa: E402
import gen_fsharp  # noqa: E402

RAW_ONLY = {
    'Rcamera_take_photo':
        'device camera one-shot callback; result and picked-file data are not wrapped by the typed F# API, so use Raven.Raw directly',
    'Rdialog_open':
        'dialog closed callback; Dialogs typed API is synchronous, so use Raven.Raw directly',
    'Rdock_area_set_float_window':
        'float-window callback; the typed DockArea API has no callback form, so use Raven.Raw directly',
    'Rdrag_begin_external':
        'external drag lifecycle callback; not wrapped by typed events, so use Raven.Raw directly',
    'Rlist_view_set_virtual_items':
        'virtual list data model callback; the delegate is called on demand for rows, so use Raven.Raw directly',
    'Rnotification_set_fallback':
        'notification fallback callback; NotificationEvents covers installed callbacks only, so use Raven.Raw directly',
    'Rparallel_for':
        'parallel range callback; runs on worker threads and the calling thread, so use Raven.Raw directly',
    'Rpermission_request':
        'permission request one-shot callback; no typed permission request helper with result handling, so use Raven.Raw directly',
    'Rphoto_pick':
        'device photo picker one-shot callback; result and picked-file data are not wrapped by the typed F# API, so use Raven.Raw directly',
    'Rpopup_open':
        'popup closed callback; only exercised through Raven.Raw in tests',
    'Rshare_show':
        'device share sheet one-shot callback; the completion result is not wrapped by the typed F# API, so use Raven.Raw directly',
    'Rsystem_web_view_run_javascript':
        'async JavaScript result callback; result and error strings are not wrapped by a typed evaluation helper, so use Raven.Raw directly',
    'Rtable_set_virtual_rows':
        'virtual table data model callback; the delegate is called on demand for rows, so use Raven.Raw directly',
    'Rtask_run_async':
        'async task callback; runs on a worker thread and Subscription posts through Rtask_post only, so run tasks through Raven.Raw directly',
    'Rtile_view_set_items':
        'virtual tile item data model callback; the delegate is called on demand, so use Raven.Raw directly',
    'Rtile_view_set_sections':
        'virtual tile section data model callback; the delegate is called on demand, so use Raven.Raw directly',
    'Rviewport_set_draw_callback':
        'raw RViewportDrawInfo*; render-thread typed viewport drawing is out of scope',
    'Rwidget_set_accessible_action':
        'accessibility press callback; configure accessible actions through Raven.Raw directly',
    'Rxml_register_tag':
        'custom XML tag create/attribute callbacks; register tags through Raven.Raw directly',
    'Rdevice_set_restored_callback':
        'answers after an application restart carry RPickedFile* arrays and are not wrapped by the typed device API, so use Raven.Raw directly',
    'Rmedia_player_set_event_callback':
        'media player events have no typed Raven.Types event scope, so use Raven.Raw directly',
    'Rtree_table_set_icon_callback':
        'virtual tree icon callback returns a texture Rid; use Raven.Raw directly',
    'Rtree_table_set_virtual':
        'virtual tree data model callbacks supply node counts, children and text on demand, so use Raven.Raw directly',
}

TYPED_ELSEWHERE = {
    'Raction_bind': 'Action.bind in src/Api.fs',
    'Raction_bind_with_parameters': 'Action.bindWithParameters in src/Api.fs',
    'Raction_set_default_handler': 'Action.setDefaultHandler in src/Api.fs',
    'Rcustom_set_measure_callback': 'Custom.onMeasure in src/Painter.fs',
    'Rcustom_set_paint_callback': 'Custom.onPaint in src/Painter.fs',
    'Rerror_set_callback': 'Error.setCallback in src/Api.fs',
    'Rfile_export_async': 'DeviceFiles.exportFileAsync in src/Api.fs',
    'Rfile_open_async': 'DeviceFiles.openFileAsync in src/Api.fs',
    'Rfile_save_async': 'DeviceFiles.saveFileAsync in src/Api.fs',
    'Rfile_select_folder_async': 'DeviceFiles.selectFolderAsync in src/Api.fs',
    'Rtask_post': 'UiDispatcher.post in src/Subscription.fs (internal helper)',
    'Rtimer_create': 'CoreImpl.timerStart in src/Api.fs',
}

CALLBACK_FIELDS = {
    ('RAllocator', 'alloc'): 'raw unmanaged allocator function pointer; supplied by host C code',
    ('RAllocator', 'free'): 'raw unmanaged deallocator function pointer; supplied by host C code',
    ('RAllocator', 'realloc'): 'raw unmanaged reallocator function pointer; supplied by host C code',
    ('RHostPlatformDesc', 'clipboard_get'): 'raw unmanaged host clipboard_get pointer; supplied by platform host C code',
    ('RHostPlatformDesc', 'clipboard_set'): 'raw unmanaged host clipboard_set pointer; supplied by platform host C code',
    ('RHostPlatformDesc', 'download'): 'raw unmanaged host download pointer; supplied by platform host C code',
    ('RHostPlatformDesc', 'haptic'): 'raw unmanaged host haptic pointer; supplied by platform host C code',
    ('RHostPlatformDesc', 'open_url'): 'raw unmanaged host open_url pointer; supplied by platform host C code',
    ('RHostPlatformDesc', 'permission_request'): 'raw unmanaged host permission_request pointer; supplied by platform host C code',
    ('RHostPlatformDesc', 'permission_status'): 'raw unmanaged host permission_status pointer; supplied by platform host C code',
    ('RHostPlatformDesc', 'service_request'): 'raw unmanaged host service_request pointer; supplied by platform host C code',
    ('RHostPlatformDesc', 'set_cursor'): 'raw unmanaged host set_cursor pointer; supplied by platform host C code',
    ('RHostPlatformDesc', 'wake'): 'raw unmanaged host wake pointer; supplied by platform host C code',
}


class EventInventoryTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.api = cparse.parse(os.path.join(ROOT, "Raven", "include"))
        cls.setters = set(gen_fsharp.event_setters(cls.api))
        cls.events = {entry["setter"] for entry in gen_fsharp.FS_EVENTS}

    def test_raw_only_is_exact(self):
        self.assertEqual(gen_fsharp.FS_RAW_ONLY, RAW_ONLY)

    def test_raw_only_rationales_are_permanent(self):
        import re
        for name, rationale in gen_fsharp.FS_RAW_ONLY.items():
            with self.subTest(setter=name):
                self.assertTrue(rationale.strip(), name)
                self.assertIsNone(
                    re.search(r"\b(yet|todo|slice|pending|temporary)\b",
                              rationale, flags=re.I),
                    "placeholder wording in %s: %s" % (name, rationale))

    def test_typed_elsewhere_is_exact(self):
        self.assertEqual(gen_fsharp.FS_TYPED_ELSEWHERE, TYPED_ELSEWHERE)

    def test_typed_elsewhere_source_validation_accepts_current_sources(self):
        gen_fsharp.validate_typed_elsewhere()

    def test_typed_elsewhere_validation_rejects_missing_wrapper_and_raw_call(self):
        with tempfile.TemporaryDirectory() as root:
            source = os.path.join(root, "src", "Fake.fs")
            os.makedirs(os.path.dirname(source), exist_ok=True)
            entry = {"Rfile_open_async":
                     "DeviceFiles.openFileAsync in src/Fake.fs"}
            with mock.patch.object(
                    gen_fsharp, "FS_TYPED_ELSEWHERE", entry):
                with open(source, "w", encoding="utf-8") as handle:
                    handle.write(
                        "module DeviceFiles\n"
                        "let openFileAsync desc = 0\n")
                with self.assertRaisesRegex(
                        ValueError,
                        "Rfile_open_async does not call raw Rfile_open_async"):
                    gen_fsharp.validate_typed_elsewhere(root)
                with open(source, "w", encoding="utf-8") as handle:
                    handle.write(
                        "module DeviceFiles\n"
                        "let somethingElse desc = R.Rfile_open_async(desc, 0, 0)\n")
                with self.assertRaisesRegex(
                        ValueError,
                        "Rfile_open_async names missing handwritten wrapper openFileAsync"):
                    gen_fsharp.validate_typed_elsewhere(root)
                with self.assertRaisesRegex(
                        ValueError,
                        "references missing handwritten source src/Absent.fs"):
                    with mock.patch.object(
                            gen_fsharp, "FS_TYPED_ELSEWHERE",
                            {"Rfile_open_async":
                             "DeviceFiles.openFileAsync in src/Absent.fs"}):
                        gen_fsharp.validate_typed_elsewhere(root)

    def test_typed_elsewhere_ignores_comments_strings_and_wrong_scope(self):
        with tempfile.TemporaryDirectory() as root:
            source = os.path.join(root, "src", "Fake.fs")
            os.makedirs(os.path.dirname(source), exist_ok=True)
            entry = {"Rfile_open_async":
                     "DeviceFiles.openFileAsync in src/Fake.fs"}
            cases = [
                ("nested-block-commented wrapper",
                 "(* outer (* inner *) \n"
                 "module DeviceFiles\n"
                 "let openFileAsync desc = R.Rfile_open_async(desc, 0, 0) \n"
                 "*)\n"),
                ("line-commented wrapper",
                 "module DeviceFiles\n"
                 "// let openFileAsync desc = R.Rfile_open_async(desc, 0, 0)\n"),
                ("raw call only in string literal",
                 'module DeviceFiles\n'
                 'let openFileAsync desc = "R.Rfile_open_async(desc, 0, 0)"\n'),
                ("raw call only in char/comment",
                 "module DeviceFiles\n"
                 "let openFileAsync desc = (* R.Rfile_open_async *) 0\n"),
                ("wrong-module wrapper",
                 "module Wrong\n"
                 "let openFileAsync desc = R.Rfile_open_async(desc, 0, 0)\n"),
                ("raw only in unrelated function",
                 "module DeviceFiles\n"
                 "let other desc = R.Rfile_open_async(desc, 0, 0)\n"
                 "let openFileAsync desc = 0\n"),
                ("dotted-module spoof",
                 "module Evil.DeviceFiles =\n"
                 "    let openFileAsync desc = R.Rfile_open_async(desc, 0, 0)\n"),
                ("parameter shadows top-level helper",
                 "module DeviceFiles\n"
                 "let private helper desc = R.Rfile_open_async(desc, 0, 0)\n"
                 "let openFileAsync helper = helper 0\n"),
                ("local let shadows top-level helper",
                 "module DeviceFiles\n"
                 "let private helper desc = R.Rfile_open_async(desc, 0, 0)\n"
                 "let openFileAsync desc =\n"
                 "    let helper = desc\n"
                 "    helper 0\n"),
                ("lambda parameter shadows top-level helper",
                 "module DeviceFiles\n"
                 "let private helper desc = R.Rfile_open_async(desc, 0, 0)\n"
                 "let openFileAsync desc =\n"
                 "    (fun helper -> helper desc) 0\n"),
            ]
            with mock.patch.object(gen_fsharp, "FS_TYPED_ELSEWHERE", entry):
                for label, content in cases:
                    with self.subTest(case=label):
                        with open(source, "w", encoding="utf-8") as handle:
                            handle.write(content)
                        with self.assertRaisesRegex(
                                ValueError,
                                "names missing handwritten wrapper|does not call raw"):
                            gen_fsharp.validate_typed_elsewhere(root)
            # The same wrapper through a used helper reaches the raw call.
            with mock.patch.object(gen_fsharp, "FS_TYPED_ELSEWHERE", entry):
                with open(source, "w", encoding="utf-8") as handle:
                    handle.write(
                        "module DeviceFiles\n"
                        "let private helper desc =\n"
                        "    R.Rfile_open_async(desc, 0, 0)\n"
                        "let openFileAsync desc =\n"
                        "    helper desc\n")
                gen_fsharp.validate_typed_elsewhere(root)
            with mock.patch.object(
                    gen_fsharp, "FS_TYPED_ELSEWHERE",
                    {"Rfile_open_async": "A.B.openFileAsync in src/Fake.fs"}):
                with open(source, "w", encoding="utf-8") as handle:
                    handle.write(
                        "module A.B =\n"
                        "    let openFileAsync desc =\n"
                        "        R.Rfile_open_async(desc, 0, 0)\n")
                gen_fsharp.validate_typed_elsewhere(root)

    def test_typed_elsewhere_rejects_deleted_real_wrapper_through_inventory(self):
        missing = {"Rfile_open_async":
                   "DeviceFiles.missingWrapper in src/Api.fs"}
        with mock.patch.object(gen_fsharp, "FS_TYPED_ELSEWHERE", missing):
            with self.assertRaisesRegex(
                    ValueError, "names missing handwritten wrapper missingWrapper"):
                gen_fsharp.validate_event_inventory(self.api)
            with self.assertRaisesRegex(
                    ValueError, "names missing handwritten wrapper missingWrapper"):
                gen_fsharp.generate(self.api)

    def test_event_slots_include_callback_setter_identity(self):
        text = gen_fsharp.emit_events(self.api)
        expected = [
            entry["key"] + "|" + entry["setter"]
            for entry in gen_fsharp.FS_EVENTS
        ]
        self.assertEqual(len(expected), len(set(expected)))
        self.assertIn(
            'EventTokens.rebind webView "event|Rsystem_web_view_set_event_callback" token',
            text)
        self.assertIn(
            'EventTokens.rebind widget "event|Rwidget_set_event_callback" token',
            text)
        # Every rebind/isCurrent/remove/attach line uses the full slot key
        # (event name plus raw setter) for its parameter; no bare event key
        # remains in any token operation.
        token_ops = re.compile(
            r"(?:rebind|isCurrent|remove|attach)\b")
        seen = {slot: 0 for slot in expected}
        for line in text.splitlines():
            if not token_ops.search(line) or "token" not in line:
                continue
            if "let " in line.split("rebind", 1)[0] and "=" in line:
                continue
            slot_match = re.search(r'"([^"]+)"', line)
            if slot_match is None:
                continue
            slot = slot_match.group(1)
            self.assertIn(slot, expected, "bare or unknown slot in: %s" % line)
            if slot in seen:
                seen[slot] += 1
        for slot in expected:
            self.assertEqual(
                seen[slot], 4,
                "expected rebind/isCurrent/remove/attach for %s, saw %d"
                % (slot, seen[slot]))
        self.assertIn(
            "Raven.DestroyImpl.collectWindowCloseSnapshot window.Value", text)
        self.assertIn(
            "Raven.DestroyImpl.collectWidgetCloseSnapshot content", text)
        self.assertIn(
            "Raven.DestroyImpl.deferCloseSnapshots [ before; after ]", text)
        self.assertIn(
            "Raven.DockCloseImpl.register dockArea handler",
            text)
        self.assertIn("Raven.DockCloseImpl.uninstall dockArea token", text)

    def test_callback_fields_exact(self):
        self.assertEqual(gen_fsharp.FS_CALLBACK_FIELDS, CALLBACK_FIELDS)

    def test_every_callback_taking_function_is_accounted_for(self):
        import callback_inventory
        functions = set(callback_inventory.callback_taking_functions(self.api))
        accounted = (self.events
                     | set(gen_fsharp.FS_RAW_ONLY)
                     | set(gen_fsharp.FS_TYPED_ELSEWHERE))
        self.assertEqual(sorted(functions - accounted), [])

    def test_every_callback_field_is_accounted_for(self):
        import callback_inventory
        fields = set(callback_inventory.callback_fields(self.api))
        self.assertEqual(fields, set(gen_fsharp.FS_CALLBACK_FIELDS))

    def test_no_pending_escape_hatch(self):
        self.assertFalse(hasattr(gen_fsharp, "FS_PENDING"))

    def test_collection_covers_every_callback_name(self):
        for name in ("Rerror_set_callback",
                     "Rnotification_set_callback",
                     "Rset_app_event_callback",
                     "Rset_device_reset_callback",
                     "Rset_frame_callback",
                     "Rwindow_set_event_hook"):
            with self.subTest(setter=name):
                self.assertIn(name, self.setters)

    def test_every_setter_is_accounted_for(self):
        accounted = (self.events
                     | set(gen_fsharp.FS_RAW_ONLY)
                     | set(gen_fsharp.FS_TYPED_ELSEWHERE))
        self.assertEqual(sorted(self.setters - accounted), [])

    def test_no_duplicate_module_function_pairs(self):
        pairs = [(entry["module"], entry["name"]) for entry in gen_fsharp.FS_EVENTS]
        duplicates = sorted(pair for pair in set(pairs) if pairs.count(pair) > 1)
        self.assertEqual(duplicates, [])

    def test_every_event_setter_exists_with_its_delegate(self):
        known = {f.name for f in self.api.functions}
        for entry in gen_fsharp.FS_EVENTS:
            with self.subTest(setter=entry["setter"]):
                self.assertIn(entry["setter"], known)
                gen_fsharp.fs_event_param(self.api, entry)

    def test_validation_accepts_the_current_inventory(self):
        gen_fsharp.validate_event_inventory(self.api)

    def test_validation_rejects_every_missing_event_setter(self):
        for setter in sorted(self.events):
            events = [entry for entry in gen_fsharp.FS_EVENTS
                      if entry["setter"] != setter]
            with self.subTest(setter=setter):
                with mock.patch.object(gen_fsharp, "FS_EVENTS", events):
                    with self.assertRaisesRegex(ValueError, setter):
                        gen_fsharp.validate_event_inventory(self.api)

    def test_validation_rejects_duplicate_module_function_pairs(self):
        events = list(gen_fsharp.FS_EVENTS)
        events.append(dict(events[0]))
        with mock.patch.object(gen_fsharp, "FS_EVENTS", events):
            with self.assertRaisesRegex(ValueError, "duplicate F# event subscriptions"):
                gen_fsharp.validate_event_inventory(self.api)

    @contextlib.contextmanager
    def mutated_event(self, setter, params=None, delegate=None):
        function = self.api.function(setter)
        original_params = function.params
        entry = next(e for e in gen_fsharp.FS_EVENTS if e["setter"] == setter)
        original_entry = dict(entry)
        try:
            if params is not None:
                function.params = params
            if delegate is not None:
                entry["delegate"] = delegate
            yield
        finally:
            function.params = original_params
            entry.clear()
            entry.update(original_entry)

    def _params(self, setter):
        return list(self.api.function(setter).params)

    def test_validation_rejects_swapped_sender_setter_params(self):
        params = self._params("Rbutton_set_clicked_callback")
        with self.mutated_event(
                "Rbutton_set_clicked_callback",
                params=[params[1], params[0], params[2]]):
            with self.assertRaisesRegex(ValueError, "shape"):
                gen_fsharp.validate_event_inventory(self.api)

    def test_validation_rejects_wrong_callback_type_or_delegate(self):
        params = self._params("Rbutton_set_clicked_callback")
        wrong_type = [
            params[0],
            type(params[1])("RCheckboxChangedCallback", params[1].name),
            params[2],
        ]
        with self.mutated_event(
                "Rbutton_set_clicked_callback", params=wrong_type):
            with self.assertRaisesRegex(
                    ValueError, "no callback parameter.*RButtonClickedCallback"):
                gen_fsharp.validate_event_inventory(self.api)
        with self.mutated_event(
                "Rbutton_set_clicked_callback",
                delegate="CheckboxChangedCallback"):
            with self.assertRaisesRegex(
                    ValueError, "no callback parameter.*RCheckboxChangedCallback"):
                gen_fsharp.validate_event_inventory(self.api)

    def test_validation_rejects_wrong_third_setter_param(self):
        params = self._params("Rbutton_set_clicked_callback")
        wrong = [params[0], params[1], type(params[2])("int", "user_data")]
        with self.mutated_event("Rbutton_set_clicked_callback", params=wrong):
            with self.assertRaisesRegex(ValueError, "shape"):
                gen_fsharp.validate_event_inventory(self.api)

    def test_validation_rejects_missing_or_wrong_callback_param(self):
        params = self._params("Rbutton_set_clicked_callback")
        cases = {
            "missing": [params[0], params[2]],
            "not-a-callback": [params[0], type(params[1])("int", "callback"), params[2]],
        }
        for label, broken in cases.items():
            with self.subTest(case=label):
                with self.mutated_event(
                        "Rbutton_set_clicked_callback", params=broken):
                    with self.assertRaisesRegex(
                            ValueError, "no callback parameter|event setter must have shape"):
                        gen_fsharp.validate_event_inventory(self.api)

    def test_validation_rejects_global_event_wrong_shape(self):
        setter = "Rset_frame_callback"
        params = self._params(setter)
        cases = {
            "swapped": [params[1], params[0]],
            "leading-sender": [
                type(params[0])("Rid", "window"), params[0], params[1]],
            "missing-void-ptr": [params[0]],
            "wrong-void-ptr": [params[0], type(params[1])("int", "user_data")],
        }
        for label, broken in cases.items():
            with self.subTest(case=label):
                with self.mutated_event(setter, params=broken):
                    with self.assertRaisesRegex(
                            ValueError, "shape|event setter must have|no callback parameter"):
                        gen_fsharp.validate_event_inventory(self.api)


if __name__ == "__main__":
    unittest.main()
