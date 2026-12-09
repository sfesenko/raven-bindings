"""The F# event table must account for every raw callback setter."""

import os
import sys
import unittest
from unittest import mock

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
sys.path.insert(0, HERE)

import cparse  # noqa: E402
import gen_fsharp  # noqa: E402

RAW_ONLY = {
    "Rviewport_set_draw_callback": "raw RViewportDrawInfo*; typed viewport drawing is out of scope",
}

TYPED_ELSEWHERE = {
    "Raction_set_default_handler": "Action.setDefaultHandler in src/Api.fs",
    "Rerror_set_callback": "Error.setCallback in src/Api.fs",
    "Rcustom_set_paint_callback": "Custom.onPaint in src/Painter.fs",
    "Rcustom_set_measure_callback": "Custom.onMeasure in src/Painter.fs",
}


class EventInventoryTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.api = cparse.parse(os.path.join(ROOT, "Raven", "include"))
        cls.setters = set(gen_fsharp.event_setters(cls.api))
        cls.events = {entry["setter"] for entry in gen_fsharp.FS_EVENTS}

    def test_raw_only_is_exact(self):
        self.assertEqual(gen_fsharp.FS_RAW_ONLY, RAW_ONLY)

    def test_typed_elsewhere_is_exact(self):
        self.assertEqual(gen_fsharp.FS_TYPED_ELSEWHERE, TYPED_ELSEWHERE)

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


if __name__ == "__main__":
    unittest.main()
