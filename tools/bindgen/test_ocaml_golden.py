"""Golden fixtures for the OCaml generator.

`generated.sha256` records every file emitted by `gen_ocaml.generate` after
the same trailing-newline normalization that `bindgen.py` applies before
writing `bindings/`, so any emitter drift is caught and the hashes also match
the checked-in files under `bindings/ocaml/`.  A few small representative
outputs are also checked in for readable diffs.

The hash paths are relative to `bindings/`, so from the repository root:

    (cd bindings && sha256sum -c ../tools/bindgen/golden/ocaml/generated.sha256)

Regenerate after an intentional output change with:

    python3 tools/bindgen/test_ocaml_golden.py --update
"""

import difflib
import hashlib
import os
import sys
import unittest

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
sys.path.insert(0, HERE)

import cparse  # noqa: E402
import gen_ocaml  # noqa: E402

GOLDEN_DIR = os.path.join(HERE, "golden", "ocaml")
HASH_GOLDEN = os.path.join(GOLDEN_DIR, "generated.sha256")

# Generated path -> readable fixture name.  Kept small enough to diff by hand.
REPRESENTATIVE = {
    "ocaml/src/api/types.mli": "types.mli",
    "ocaml/src/api/types.ml": "types.ml",
    "ocaml/src/api/widget_generated.mli": "widget_generated.mli",
    "ocaml/src/api/raw_widget.mli": "raw_widget.mli",
    "ocaml/src/dynamic/raven_dynamic_raw_widget.ml": "dynamic_raw_widget.ml",
    "ocaml/src/static/desc/raven_static_widget_desc.ml": "static_widget_desc.ml",
    "ocaml/src/static/impl/raven_static_widget_direct.ml": "static_widget_direct.ml",
    "ocaml/src/static/impl/raven_direct_widget_stubs.c": "direct_widget_stubs.c",
}


def normalize_generated(files):
    """Apply bindgen's trailing-newline rule before hashing or writing."""
    normalized = {}
    for path, text in files.items():
        normalized[path] = text if text.endswith("\n") else text + "\n"
    return normalized


def snapshot_hashes(files):
    normalized = normalize_generated(files)
    lines = []
    for path in sorted(normalized):
        digest = hashlib.sha256(normalized[path].encode("utf-8")).hexdigest()
        lines.append("%s  %s" % (digest, path))
    return "\n".join(lines) + "\n"


def parse_hash_golden():
    entries = {}
    with open(HASH_GOLDEN, encoding="utf-8") as handle:
        for line in handle.read().splitlines():
            digest, path = line.split("  ", 1)
            entries[path] = digest
    return entries


def compare_text(actual, golden_path, label):
    with open(golden_path, encoding="utf-8") as handle:
        expected = handle.read()
    if actual != expected:
        diff = "".join(difflib.unified_diff(
            expected.splitlines(keepends=True),
            actual.splitlines(keepends=True),
            fromfile=os.path.relpath(golden_path, HERE) + " (golden)",
            tofile="regenerated " + label,
        ))
        raise AssertionError(
            "%s is stale; update with "
            "`python3 tools/bindgen/test_ocaml_golden.py --update`\n%s"
            % (golden_path, diff))


def write_goldens():
    api = cparse.parse(os.path.join(ROOT, "Raven", "include"))
    files = normalize_generated(gen_ocaml.generate(api))
    os.makedirs(GOLDEN_DIR, exist_ok=True)
    with open(HASH_GOLDEN, "w", encoding="utf-8", newline="\n") as handle:
        handle.write(snapshot_hashes(files))
    for path, name in REPRESENTATIVE.items():
        with open(os.path.join(GOLDEN_DIR, name), "w", encoding="utf-8",
                  newline="\n") as handle:
            handle.write(files[path])


class OcamlGoldenTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.api = cparse.parse(os.path.join(ROOT, "Raven", "include"))
        cls.raw_files = gen_ocaml.generate(cls.api)
        cls.files = normalize_generated(cls.raw_files)
        cls.hashes = snapshot_hashes(cls.files)

    def test_all_generated_ocaml_files_match_hash_golden(self):
        compare_text(self.hashes, HASH_GOLDEN, "generated.sha256")
        entries = parse_hash_golden()
        self.assertEqual(set(entries), set(self.files))
        self.assertEqual(len(entries), len(self.files))
        self.assertGreaterEqual(len(entries), 150)
        for path, text in self.files.items():
            self.assertTrue(text.endswith("\n"), path)
            digest = hashlib.sha256(text.encode("utf-8")).hexdigest()
            self.assertEqual(entries[path], digest, path)

    def test_bulk_perf_and_layout_guards_are_generated(self):
        files = self.raw_files
        for path, needle in (
                ("src/common/helpers.ml", "caml_raven_c_string_length"),
                ("src/common/helpers.ml", "Sys.opaque_identity buffer"),
                ("src/dynamic/loader.ml", "validate_version"),
                ("src/common/zero_stubs.c", "caml_raven_version_at")):
            with open(os.path.join(ROOT, "bindings", "ocaml", path),
                      encoding="utf-8") as handle:
                self.assertIn(needle, handle.read(), path)
        self.assertIn(
            '"sizeof(RFileDialogDesc)"',
            files["ocaml/src/static/impl/layout_check.ml"])
        self.assertIn(
            'offsetof(RFileDialogDesc, title)',
            files["ocaml/src/static/impl/layout_check.ml"])
        self.assertIn(
            '~release_runtime_lock:true "Rlabel_get_text"',
            files["ocaml/src/dynamic/raven_dynamic_raw_controls.ml"])
        self.assertNotIn(
            "~release_runtime_lock:false",
            files["ocaml/src/dynamic/raven_dynamic_raw_controls.ml"])
        self.assertNotIn(
            "~release_runtime_lock:false",
            files["ocaml/src/dynamic/raven_dynamic_raw_dialogs.ml"])
        controls = files["ocaml/src/static/impl/raven_direct_controls_stubs.c"]
        self.assertIn("caml_raven_direct_controls__rlabel_set_text", controls)
        self.assertIn("caml_stat_alloc", controls)
        self.assertIn("caml_stat_free", controls)
        getter = controls.split("CAMLprim value caml_raven_direct_controls__rlabel_get_text", 1)[1]
        getter = getter.split("\n}\n", 1)[0]
        self.assertIn("caml_enter_blocking_section", getter)
        self.assertIn("caml_leave_blocking_section", getter)
        self.assertLess(
            getter.index("caml_leave_blocking_section"),
            getter.index("caml_copy_string"))
        casts = files["ocaml/src/static/impl/stub_generator.ml"]
        self.assertIn("#define Rpermission_request", casts)
        self.assertIn("Cstubs.unlocked", casts)
        self.assertNotIn("strip_borrowed_locks", casts)

    def test_hash_golden_matches_checked_in_bindings(self):
        """The hashes cover the actual files bindgen wrote under bindings/."""
        entries = parse_hash_golden()
        self.assertEqual(set(entries), set(self.files))
        for path, expected in entries.items():
            self.assertTrue(path.startswith("ocaml/"), path)
            real_path = os.path.join(ROOT, "bindings", path)
            with open(real_path, "rb") as handle:
                actual = handle.read()
            self.assertEqual(
                hashlib.sha256(actual).hexdigest(), expected,
                "%s does not match generated.sha256" % real_path)

    def test_representative_emitter_outputs_match_golden(self):
        for path, name in REPRESENTATIVE.items():
            with self.subTest(path=path):
                self.assertIn(path, self.files)
                compare_text(
                    self.files[path],
                    os.path.join(GOLDEN_DIR, name),
                    name)

    def test_representative_table_has_no_orphan_goldens(self):
        for name in os.listdir(GOLDEN_DIR):
            if name.endswith((".mli", ".ml", ".c")):
                self.assertIn(name, set(REPRESENTATIVE.values()))

    def test_mutating_emitter_output_changes_hashes_and_fails(self):
        altered = dict(self.files)
        path = "ocaml/src/api/widget_generated.mli"
        original = altered[path]
        mutated = original.replace("val ", "val_mutated_", 1)
        self.assertNotEqual(mutated, original)
        altered[path] = mutated
        altered_hashes = snapshot_hashes(altered)
        self.assertNotEqual(altered_hashes, self.hashes)
        with self.assertRaises(AssertionError):
            compare_text(altered_hashes, HASH_GOLDEN, "altered hashes")
        with self.assertRaises(AssertionError):
            compare_text(
                altered[path],
                os.path.join(GOLDEN_DIR, REPRESENTATIVE[path]),
                REPRESENTATIVE[path])


if __name__ == "__main__":
    if "--update" in sys.argv[1:]:
        write_goldens()
        print("wrote %s and %d representative files"
              % (HASH_GOLDEN, len(REPRESENTATIVE)))
    else:
        unittest.main()
