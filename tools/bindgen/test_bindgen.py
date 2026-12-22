"""Tests for the bindgen driver: arguments, imports, orphans and atomic writes."""

import contextlib
import gc
import io
import os
import sys
import tempfile
import unittest
import warnings
from types import SimpleNamespace
from unittest import mock

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)

import bindgen  # noqa: E402


FAKE_API = SimpleNamespace(
    functions=[], enums=[], structs=[], callbacks=[], version="test")


def fake_module(outputs):
    return SimpleNamespace(generate=lambda api: dict(outputs))


def run_bindgen(root, argv, generators):
    """Run bindgen with a temporary root and fake generator modules."""
    def load(language, only):
        return generators.get(language, fake_module({}))

    with mock.patch.object(bindgen.cparse, "parse", return_value=FAKE_API), \
            mock.patch.object(bindgen, "load", side_effect=load):
        out = io.StringIO()
        with contextlib.redirect_stdout(out):
            status = bindgen.run(argv, root)
    return status, out.getvalue()


def make_root(test):
    root = tempfile.mkdtemp(prefix="bindgen-test-")
    test.addCleanup(lambda: _remove_tree(root))
    os.makedirs(os.path.join(root, "Raven", "include"))
    return root


def _remove_tree(root):
    for dirpath, dirnames, filenames in os.walk(root, topdown=False):
        for name in filenames:
            os.remove(os.path.join(dirpath, name))
        for name in dirnames:
            os.rmdir(os.path.join(dirpath, name))
    if os.path.isdir(root):
        os.rmdir(root)


def write(path, text):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "w", encoding="utf-8", newline="\n") as handle:
        handle.write(text)


def read(path):
    with open(path, encoding="utf-8") as handle:
        return handle.read()


class ArgumentTest(unittest.TestCase):
    def test_unknown_flag_fails_without_writing(self):
        root = make_root(self)
        with self.assertRaisesRegex(SystemExit, "unknown option --chek"):
            with mock.patch.object(bindgen.cparse, "parse") as parse:
                bindgen.run(["--chek"], root)
        parse.assert_not_called()
        self.assertFalse(os.path.exists(os.path.join(root, "bindings")))

    def test_unknown_language_fails_without_writing(self):
        root = make_root(self)
        with self.assertRaisesRegex(SystemExit, "unknown language cobol"):
            with mock.patch.object(bindgen.cparse, "parse") as parse:
                bindgen.run(["cobol"], root)
        parse.assert_not_called()
        self.assertFalse(os.path.exists(os.path.join(root, "bindings")))

    def test_check_and_language_names_are_accepted(self):
        self.assertEqual(bindgen.parse_args(["--check", "ocaml", "luajit"]),
                         (True, ["ocaml", "luajit"]))


class LoadTest(unittest.TestCase):
    def test_missing_expected_generator_is_reported_as_missing(self):
        error = ModuleNotFoundError("No module named 'gen_fsharp'", name="gen_fsharp")
        with mock.patch.object(bindgen.importlib, "import_module", side_effect=error):
            with self.assertRaisesRegex(SystemExit, "no generator for fsharp"):
                bindgen.load("fsharp", [])

    def test_internal_missing_dependency_is_not_a_missing_generator(self):
        error = ModuleNotFoundError(
            "No module named 'some_dependency'", name="some_dependency")
        with mock.patch.object(bindgen.importlib, "import_module", side_effect=error):
            with self.assertRaises(SystemExit) as caught:
                bindgen.load("fsharp", [])
        message = str(caught.exception)
        self.assertIn("fsharp", message)
        self.assertIn("some_dependency", message)
        self.assertNotIn("no generator", message)

    def test_internal_import_error_is_not_a_missing_generator(self):
        error = ImportError("cannot import name 'Foo' from 'gen_ocaml'")
        with mock.patch.object(bindgen.importlib, "import_module", side_effect=error):
            with self.assertRaises(SystemExit) as caught:
                bindgen.load("ocaml", [])
        message = str(caught.exception)
        self.assertIn("ocaml", message)
        self.assertIn("cannot import name 'Foo'", message)
        self.assertNotIn("no generator", message)

    def test_existing_generator_is_imported(self):
        sentinel = fake_module({"x": "y"})
        with mock.patch.object(bindgen.importlib, "import_module",
                               return_value=sentinel) as importer:
            module = bindgen.load("luajit", ["luajit"])
        self.assertIs(module, sentinel)
        importer.assert_called_once_with("gen_luajit")


class DuplicateOutputTest(unittest.TestCase):
    def test_two_generators_claiming_a_path_are_rejected(self):
        files, owners = {}, {}
        bindgen.add_outputs(files, owners, "fsharp", {"shared/file.txt": "one\n"})
        with self.assertRaises(SystemExit) as caught:
            bindgen.add_outputs(files, owners, "ocaml", {"shared/file.txt": "two\n"})
        message = str(caught.exception)
        self.assertIn("shared/file.txt", message)
        self.assertIn("fsharp", message)
        self.assertIn("ocaml", message)
        self.assertEqual(files["shared/file.txt"], "one\n")

    def test_duplicate_in_full_run_writes_nothing(self):
        root = make_root(self)
        generators = {
            "fsharp": fake_module({"same.txt": "fsharp\n"}),
            "ocaml": fake_module({"same.txt": "ocaml\n"}),
        }
        with self.assertRaisesRegex(SystemExit, "duplicate output path same.txt"):
            run_bindgen(root, [], generators)
        self.assertFalse(os.path.exists(os.path.join(root, "bindings", "same.txt")))


class OrphanTest(unittest.TestCase):
    def build_tree(self, root):
        bindings = os.path.join(root, "bindings")
        expected = "-- Generated from the C headers by tools/bindgen (Raven test): do not edit.\nnew\n"
        raw = os.path.join(bindings, "luajit", "raven", "raw.lua")
        write(raw, expected)
        orphans = {
            "fsharp": os.path.join(bindings, "fsharp", "src", "Generated", "Old.fs"),
            "ocaml": os.path.join(bindings, "ocaml", "src", "api", "old.ml"),
            "luajit": os.path.join(bindings, "luajit", "raven", "old.lua"),
            "luajit_classes": os.path.join(
                bindings, "luajit", "raven", "old_classes.lua"),
            "wrapper": os.path.join(bindings, "ocaml", "src", "api", "old_wrapper.ml"),
        }
        write(orphans["fsharp"],
              "// Generated from the C headers by tools/bindgen (Raven test): do not edit.\n")
        write(orphans["ocaml"], "(* Generated by tools/bindgen: do not edit. *)\n")
        write(orphans["luajit"],
              "-- Generated from the C headers by tools/bindgen (Raven test): do not edit.\n")
        write(orphans["luajit_classes"],
              "-- Generated by tools/bindgen/gen_luajit_classes.py (Raven test): do not edit.\n")
        write(orphans["wrapper"],
              "(* The idiomatic Old_wrapper module: the generated wrappers. *)\n"
              "include Old_wrapper_generated\n")
        hand = os.path.join(bindings, "luajit", "raven", "hand.lua")
        write(hand, "-- hand-written Lua file\n")
        build_copy = os.path.join(bindings, "ocaml", "_build", "default", "stale.ml")
        write(build_copy,
              "(* Generated from the C headers by tools/bindgen (Raven test): do not edit. *)\n")
        return {
            "raw": raw,
            "expected_text": expected,
            "orphans": orphans,
            "hand": hand,
            "build_copy": build_copy,
        }

    def generators(self):
        text = "-- Generated from the C headers by tools/bindgen (Raven test): do not edit.\nnew\n"
        return {"luajit": fake_module({"luajit/raven/raw.lua": text})}

    def test_check_reports_all_orphan_families_and_ignores_handwritten_and_build(self):
        root = make_root(self)
        tree = self.build_tree(root)
        status, output = run_bindgen(root, ["--check"], self.generators())
        self.assertEqual(status, 1)
        self.assertIn("bindings/ has orphan generated files:", output)
        for path in tree["orphans"].values():
            relative = os.path.relpath(path, os.path.join(root, "bindings"))
            self.assertIn(relative.replace(os.sep, "/"), output)
        self.assertNotIn("hand.lua", output)
        self.assertNotIn("stale.ml", output)
        for path in tree["orphans"].values():
            self.assertTrue(os.path.exists(path))

    def test_write_removes_orphan_generated_files_only(self):
        root = make_root(self)
        tree = self.build_tree(root)
        status, output = run_bindgen(root, [], self.generators())
        self.assertEqual(status, 0)
        self.assertIn("removed orphan generated files:", output)
        for path in tree["orphans"].values():
            self.assertFalse(os.path.exists(path), path)
        self.assertTrue(os.path.exists(tree["hand"]))
        self.assertTrue(os.path.exists(tree["build_copy"]))
        self.assertEqual(read(tree["raw"]), tree["expected_text"])

    def test_partial_run_does_not_remove_other_languages_orphans(self):
        root = make_root(self)
        tree = self.build_tree(root)
        status, output = run_bindgen(root, ["luajit"], self.generators())
        self.assertEqual(status, 0)
        self.assertEqual(output.count("removed orphan generated files"), 0)
        for path in tree["orphans"].values():
            self.assertTrue(os.path.exists(path))

    def test_check_reports_stale_and_orphan_together(self):
        root = make_root(self)
        tree = self.build_tree(root)
        write(tree["raw"], "-- old content\n")
        status, output = run_bindgen(root, ["--check"], self.generators())
        self.assertEqual(status, 1)
        self.assertIn("bindings/ is out of date (run tools/bindgen/bindgen.py): luajit/raven/raw.lua",
                      output)
        self.assertIn("bindings/ has orphan generated files:", output)


class AtomicWriteTest(unittest.TestCase):
    def test_successful_write_leaves_no_temporary_file(self):
        root = make_root(self)
        path = os.path.join(root, "dir", "file.txt")
        write(path, "old\n")
        bindgen.write_atomic(path, "new\n")
        self.assertEqual(read(path), "new\n")
        self.assertEqual(os.listdir(os.path.dirname(path)), ["file.txt"])
        self.assertEqual(read(path).count("\r"), 0)

    def test_failed_replace_preserves_existing_file_and_cleans_temp(self):
        root = make_root(self)
        path = os.path.join(root, "file.txt")
        write(path, "old content\n")
        with mock.patch.object(bindgen.os, "replace",
                               side_effect=OSError("replace failed")):
            with self.assertRaisesRegex(OSError, "replace failed"):
                bindgen.write_atomic(path, "new content\n")
        self.assertEqual(read(path), "old content\n")
        self.assertEqual(sorted(os.listdir(root)), ["Raven", "file.txt"])

    def test_failed_write_preserves_existing_file_and_cleans_temp(self):
        root = make_root(self)
        path = os.path.join(root, "file.txt")
        write(path, "old content\n")
        with mock.patch.object(bindgen.os, "fsync",
                               side_effect=OSError("fsync failed")):
            with self.assertRaisesRegex(OSError, "fsync failed"):
                bindgen.write_atomic(path, "new content\n")
        self.assertEqual(read(path), "old content\n")
        self.assertEqual(sorted(os.listdir(root)), ["Raven", "file.txt"])


class ResourceWarningTest(unittest.TestCase):
    def test_run_does_not_leak_open_files(self):
        root = make_root(self)
        text = "-- Generated from the C headers by tools/bindgen (Raven test): do not edit.\nnew\n"
        bindings = os.path.join(root, "bindings")
        write(os.path.join(bindings, "luajit", "raven", "raw.lua"), "-- stale\n")
        write(os.path.join(bindings, "luajit", "raven", "old.lua"), text)
        generators = {"luajit": fake_module({"luajit/raven/raw.lua": text})}
        with warnings.catch_warnings(record=True) as caught:
            warnings.simplefilter("always", ResourceWarning)
            status, _ = run_bindgen(root, ["--check"], generators)
            gc.collect()
        self.assertEqual(status, 1)
        self.assertEqual([str(w.message) for w in caught
                          if issubclass(w.category, ResourceWarning)], [])


if __name__ == "__main__":
    unittest.main()
