"""Golden shape snapshots for the generated F# PublicApi and Events modules.

The snapshots keep the public surface (module declarations, type aliases and
function/member signatures) and drop comments, attributes and implementation
bodies.  Regenerate after an intentional API change with:

    python3 tools/bindgen/test_fsharp_shapes.py --update
"""

import difflib
import os
import re
import sys
import unittest

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
sys.path.insert(0, HERE)

import cparse  # noqa: E402
import gen_fsharp  # noqa: E402

GOLDEN_DIR = os.path.join(HERE, "golden", "fsharp")
PUBLIC_API_GOLDEN = os.path.join(GOLDEN_DIR, "PublicApi.shape.txt")
EVENTS_GOLDEN = os.path.join(GOLDEN_DIR, "Events.shape.txt")


def _normalize(line):
    return re.sub(r"\s+", " ", line.strip())


def extract_fsharp_shape(text, public_only=True):
    """Return a deterministic public-surface shape snapshot of F# module text."""
    out = []
    in_module = False
    public_module = False
    for raw in text.splitlines():
        raw = raw.rstrip()
        if not raw.strip():
            continue
        stripped = raw.strip()
        indent = len(raw) - len(raw.lstrip(" "))
        if stripped.startswith(("//", "#", "[<", "open ", "do ")):
            continue
        line = _normalize(stripped)

        if indent == 0:
            if stripped.startswith("module "):
                private = re.match(r"^module\s+(private|internal)\b", stripped)
                if public_only and private:
                    in_module = False
                    public_module = False
                    continue
                in_module = True
                public_module = True
                out.append(line)
            elif stripped.startswith("type "):
                in_module = False
                public_module = True
                out.append(line)
            elif stripped.startswith("namespace "):
                in_module = False
                public_module = True
                out.append(line)
            else:
                in_module = False
                public_module = False
            continue

        if not in_module or not public_module:
            continue

        if indent == 4:
            if stripped.startswith(("type ", "member ", "static member ")):
                if stripped.startswith("type private "):
                    continue
                out.append(line)
            elif stripped.startswith("let "):
                if stripped.startswith(("let private ", "let internal ")):
                    continue
                # Multi-line declarations end in '='; one-line bindings in
                # PublicApi are implementation aliases such as
                # "let create = WindowImpl.create", so keep the line as-is.
                out.append(line)
    return "\n".join(out) + "\n"


def compare_shape(actual, golden_path):
    with open(golden_path, encoding="utf-8") as handle:
        expected = handle.read()
    if actual != expected:
        diff = "".join(difflib.unified_diff(
            expected.splitlines(keepends=True),
            actual.splitlines(keepends=True),
            fromfile=os.path.relpath(golden_path, HERE) + " (golden)",
            tofile="regenerated",
        ))
        raise AssertionError(
            "%s is stale; update with "
            "`python3 tools/bindgen/test_fsharp_shapes.py --update`\n%s"
            % (golden_path, diff))


def write_goldens():
    api = cparse.parse(os.path.join(ROOT, "Raven", "include"))
    os.makedirs(GOLDEN_DIR, exist_ok=True)
    with open(PUBLIC_API_GOLDEN, "w", encoding="utf-8") as handle:
        handle.write(extract_fsharp_shape(gen_fsharp.emit_idiomatic(api)))
    with open(EVENTS_GOLDEN, "w", encoding="utf-8") as handle:
        handle.write(extract_fsharp_shape(gen_fsharp.emit_events(api)))


class FSharpShapeGoldenTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.api = cparse.parse(os.path.join(ROOT, "Raven", "include"))
        cls.public_api = gen_fsharp.emit_idiomatic(cls.api)
        cls.events = gen_fsharp.emit_events(cls.api)

    def test_public_api_shape_matches_golden(self):
        compare_shape(extract_fsharp_shape(self.public_api), PUBLIC_API_GOLDEN)

    def test_events_shape_matches_golden(self):
        compare_shape(extract_fsharp_shape(self.events), EVENTS_GOLDEN)

    def test_public_api_shape_covers_key_surfaces(self):
        shape = extract_fsharp_shape(self.public_api)
        for expected in (
                "module Core =",
                "module Window =",
                "module Touch =",
                "module Style =",
                "module Resources =",
                "module Widget =",
                "module Layout =",
                "module Controls =",
                "module TextEditor =",
                "module Shell =",
                "module Tools =",
                "module Dialogs =",
                "module Device =",
                "module Viewport =",
                "module Shader =",
                "module Xml =",
                "module Script =",
                "module Locale =",
                "module Accessibility =",
                "module Host =",
                "module Testing =",
                "module FileDialogs =",
                "module DeviceFiles =",
                "let getHighContrast () : bool =",
                "let getFocusAlwaysVisible () : bool =",
                "let getReduceMotion () : bool =",
                "let create = WindowImpl.create",
                "let create = WidgetImpl.create",
                "let tabViewGetActive = LayoutImpl.tabViewGetActive",
                "let tabViewGetTabCount = LayoutImpl.tabViewGetTabCount",
                "let fontCreateSpan (data: ReadOnlySpan<byte>) : Result<Raven.Types.Font, RavenError> =",
                "let textureCreateSpan (data: ReadOnlySpan<byte>) : Result<Raven.Types.Texture, RavenError> =",
                "let imageDecodeSpan (data: ReadOnlySpan<byte>) : Raven.Types.Pixels voption ="):
            self.assertIn(expected, shape)
        self.assertNotIn("raw_value", shape)
        self.assertNotIn("///", shape)

    def test_events_shape_covers_subscription_surface(self):
        shape = extract_fsharp_shape(self.events)
        for expected in (
                "module Button =",
                "let onClicked (button: Raven.Types.Widget) "
                "(handler: unit -> unit) : IDisposable =",
                "module Checkbox =",
                "let onChanged (checkbox: Raven.Types.Widget) "
                "(handler: bool -> unit) : IDisposable =",
                "module WindowEvents =",
                "let onClose (window: Raven.Types.Window) "
                "(handler: unit -> bool) : IDisposable =",
                "module TextEditorEvents =",
                "let onHover (editor: Raven.Types.Widget) "
                "(handler: int -> int -> string option) : IDisposable =",
                "module TileView =",
                "let onDragData (tileView: Raven.Types.Widget) "
                "(handler: unit -> string option) : IDisposable ="):
            self.assertIn(expected, shape)
        self.assertNotIn("module private EventTokens", shape)
        self.assertNotIn("module internal EventTestHooks", shape)
        self.assertNotIn("subscriptions[", shape)

    def test_extraction_detects_changed_public_signature(self):
        original = extract_fsharp_shape(self.public_api)
        altered = self.public_api.replace(
            "let getHighContrast () : bool =",
            "let getHighContrast () : int =", 1)
        self.assertNotEqual(altered, self.public_api)
        changed = extract_fsharp_shape(altered)
        self.assertNotEqual(changed, original)
        with self.assertRaises(AssertionError):
            compare_shape(changed, PUBLIC_API_GOLDEN)

    def test_extraction_detects_changed_module_and_event_handler(self):
        without_module = self.public_api.replace("module Accessibility =\n", "", 1)
        self.assertNotEqual(
            extract_fsharp_shape(without_module),
            extract_fsharp_shape(self.public_api))
        altered_event = self.events.replace(
            "let onHover (editor: Raven.Types.Widget) (handler: int -> int -> string option) : IDisposable =",
            "let onHover (editor: Raven.Types.Widget) (handler: int -> string) : IDisposable =",
            1)
        self.assertNotEqual(altered_event, self.events)
        with self.assertRaises(AssertionError):
            compare_shape(extract_fsharp_shape(altered_event), EVENTS_GOLDEN)

    def test_extracted_shape_ignores_docs_and_bodies(self):
        altered = self.public_api.replace(
            "let isRunning () : bool =\n        let raw_value = R.Ris_running()\n        (raw_value <> 0)",
            "let isRunning () : bool =\n        // different body\n        R.Ris_running() <> 0",
            1)
        self.assertNotEqual(altered, self.public_api)
        self.assertEqual(
            extract_fsharp_shape(altered),
            extract_fsharp_shape(self.public_api))


if __name__ == "__main__":
    if "--update" in sys.argv[1:]:
        write_goldens()
        print("wrote %s and %s" % (PUBLIC_API_GOLDEN, EVENTS_GOLDEN))
    else:
        unittest.main()
