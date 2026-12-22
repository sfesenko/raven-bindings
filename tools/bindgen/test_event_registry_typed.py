"""Typed event registry checks: no Obj.t slots in event paths."""

import os
import re
import unittest

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
API = os.path.join(ROOT, "bindings", "ocaml", "src", "api")


def read(name):
    with open(os.path.join(API, name), encoding="utf-8") as handle:
        return handle.read()


class TypedEventRegistryTest(unittest.TestCase):
    def test_no_obj_t_slots_in_event_api(self):
        for name in ("event_registry.mli", "event_registry.ml", "events.ml",
                     "painter.ml", "testing.ml"):
            self.assertNotIn("Obj.t", read(name), name)

    def test_no_obj_casts_in_event_paths(self):
        for name in ("event_registry.ml", "events.ml", "painter.ml"):
            source = read(name)
            for cast in ("Obj.obj", "Obj.repr", "Obj.magic"):
                self.assertNotIn(cast, source, "%s uses %s" % (name, cast))
        testing = read("testing.ml")
        self.assertNotIn("Obj.obj", testing)
        self.assertNotIn("Obj.magic", testing)
        # The weak-pointer test helper still exposes an Obj.t Weak.t, but the
        # event callback path must not erase its type.
        occurrences = [m.start() for m in re.finditer(r"Obj\.repr", testing)]
        self.assertEqual(len(occurrences), 1, testing)
        helper = testing.index("let test_window_close_hook_weak")
        self.assertGreater(occurrences[0], helper)

    def test_registry_exposes_typed_descriptors_and_boxes(self):
        interface = read("event_registry.mli")
        self.assertIn("type handler = ..", interface)
        self.assertIn("type callback = ..", interface)
        self.assertIn("val event :", interface)
        self.assertIn("val widget_key :", interface)
        self.assertIn("val window_key :", interface)
        self.assertIn("val global_key :", interface)
        self.assertIn("val get : 'h slot -> 'h option", interface)
        self.assertIn("val callback : ('h, 'c) key -> 'c option", interface)

    def test_shared_descriptors_keep_exact_event_names(self):
        source = read("event_registry.ml")
        for name in (
                "button.clicked", "checkbox.changed", "slider.changed",
                "text_input.changed", "text_input.committed", "tab_view.changed",
                "list_view.selection_changed", "window.close", "window.resize",
                "xml.reload", "core.frame", "core.device_reset"):
            self.assertIn('~name:"%s"' % name, source)
        for descriptor in (
                "button_clicked_event", "checkbox_changed_event",
                "slider_changed_event", "text_input_changed_event",
                "text_input_committed_event", "tab_view_changed_event",
                "list_view_selection_changed_event", "window_close_event",
                "window_resize_event", "xml_reload_event", "core_frame_event",
                "core_device_reset_event"):
            self.assertIn("val %s :" % descriptor, read("event_registry.mli"))
            self.assertIn(descriptor, read("events.ml"))
        self.assertIn("window_close_event", read("testing.ml"))
        self.assertIn("core_device_reset_event", read("testing.ml"))
        self.assertIn("xml_reload_event", read("testing.ml"))

    def test_events_and_testing_use_shared_descriptors(self):
        events = read("events.ml")
        testing = read("testing.ml")
        for old_key in ("Event_registry.Widget (", "Event_registry.Window (",
                        "Event_registry.Global "):
            self.assertNotIn(old_key, events)
            self.assertNotIn(old_key, testing)

    def test_destroyed_key_still_validates_retained_descriptor(self):
        source = read("event_registry.ml")
        interface = read("event_registry.mli")
        branch_start = source.index("if not (valid_key key) then begin")
        branch = source[branch_start:source.index("end else begin", branch_start)]
        self.assertIn("Hashtbl.find_opt table key", branch)
        self.assertIn("entry.event_id <> event.id", branch)
        self.assertIn("descriptor_mismatch ()", branch)
        self.assertLess(branch.index("descriptor_mismatch ()"),
                        branch.index("Subscription.create"))
        self.assertIn("even when the object is", interface)
        self.assertIn("already gone", interface)
        testing = read("testing.ml")
        self.assertIn("let test_event_rebind_descriptor_alias", testing)
        self.assertIn("val test_event_rebind_descriptor_alias",
                      read("testing.mli"))
        test_raven = read("../../test/test_raven.ml")
        self.assertIn(
            "event descriptor mismatch raises for a destroyed key before prune",
            test_raven)


if __name__ == "__main__":
    unittest.main()
