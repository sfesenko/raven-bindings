"""Session-tagged handles in the generated F# typed layer."""

import os
import sys
import unittest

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
        self.assertIn("Raven.DestroyImpl.pruneWindowTree window", text)
        self.assertIn("Raven.DestroyImpl.restoreWindowCloseCallback window", text)


if __name__ == "__main__":
    unittest.main()
