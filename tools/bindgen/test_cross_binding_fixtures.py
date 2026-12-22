"""Consistency checks for the shared cross-binding fixture manifest."""

import os
import re
import unittest

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
MANIFEST = os.path.join(ROOT, "tests", "cross_binding", "scenarios.tsv")
README = os.path.join(ROOT, "tests", "cross_binding", "README.md")
BINDING_FILES = {
    "fsharp": os.path.join(ROOT, "bindings", "fsharp", "tests", "Program.fs"),
    "ocaml": os.path.join(ROOT, "bindings", "ocaml", "test", "test_raven.ml"),
    "luajit": os.path.join(
        ROOT, "bindings", "luajit", "tests", "cross_binding_test.lua"),
}
LUA_RUNNER = os.path.join(ROOT, "bindings", "luajit", "tests", "run.lua")
REQUIRED_SCENARIOS = {
    "stale_handles",
    "destroy_prunes_registry",
    "exception_fallbacks",
    "bool_agreement",
    "error_conversion",
}
CALL_PATTERNS = {
    "fsharp": r"(?:check|checkf)",
    "ocaml": r"(?:check|checkf)",
    "luajit": r"(?:h[.:])?test",
}


def read_manifest():
    entries = {}
    with open(MANIFEST, encoding="utf-8") as handle:
        for line_number, line in enumerate(handle, 1):
            text = line.rstrip("\r\n")
            if not text.strip():
                continue
            parts = text.split("\t")
            if len(parts) != 2:
                raise AssertionError(
                    f"{MANIFEST}:{line_number}: expected id<TAB>description")
            scenario_id, description = parts
            if not scenario_id.strip():
                raise AssertionError(
                    f"{MANIFEST}:{line_number}: empty scenario id")
            if scenario_id in entries:
                raise AssertionError(
                    f"{MANIFEST}:{line_number}: duplicate scenario {scenario_id}")
            if not description.strip():
                raise AssertionError(
                    f"{MANIFEST}:{line_number}: empty description for "
                    f"{scenario_id}")
            entries[scenario_id] = description
    return entries


def strip_comments(source, *, line_markers=(), block_markers=(),
                   quotes=('"',), nested_blocks=False):
    """Blank comments while keeping strings and line structure."""
    out = list(source)
    n = len(source)
    i = 0

    def blank(start, end):
        for index in range(start, end):
            if out[index] not in ("\r", "\n"):
                out[index] = " "

    while i < n:
        matched_block = None
        for opener, closer in block_markers:
            if source.startswith(opener, i):
                matched_block = (opener, closer)
                break
        if matched_block is not None:
            opener, closer = matched_block
            start = i
            i += len(opener)
            depth = 1
            while i < n and depth:
                if nested_blocks and source.startswith(opener, i):
                    depth += 1
                    i += len(opener)
                elif source.startswith(closer, i):
                    depth -= 1
                    i += len(closer)
                else:
                    i += 1
            blank(start, i)
            continue
        if any(source.startswith(marker, i) for marker in line_markers):
            start = i
            while i < n and source[i] != "\n":
                i += 1
            blank(start, i)
            continue
        if source[i] in quotes:
            quote = source[i]
            i += 1
            while i < n:
                if source[i] == "\\":
                    i += 2
                elif source[i] == quote:
                    i += 1
                    break
                else:
                    i += 1
            continue
        i += 1
    return "".join(out)


def call_string_arguments(source, call_pattern):
    pattern = re.compile(
        r"(?<![\w.])(?:%s)\s*\(?\s*"
        r'(?:"((?:[^"\\\n]|\\.)*)"|\'((?:[^\'\\\n]|\\.)*)\')' % call_pattern)
    arguments = []
    for match in pattern.finditer(source):
        arguments.append(match.group(1) if match.group(1) is not None
                         else match.group(2))
    return arguments


def binding_call_arguments(binding, source):
    if binding == "luajit":
        stripped = strip_comments(
            source, line_markers=("--",), block_markers=(("--[[", "]]"),),
            quotes=('"', "'"))
    else:
        stripped = strip_comments(
            source, line_markers=("//",),
            block_markers=(("(*", "*)"),), nested_blocks=True)
    return call_string_arguments(stripped, CALL_PATTERNS[binding]), stripped


class CrossBindingFixturesTest(unittest.TestCase):
    def test_manifest_has_exactly_the_required_scenarios(self):
        self.assertTrue(os.path.isfile(MANIFEST), MANIFEST)
        entries = read_manifest()
        self.assertEqual(set(entries), REQUIRED_SCENARIOS)
        for scenario_id, description in entries.items():
            self.assertTrue(description.strip(), scenario_id)

    def test_binding_tests_contain_every_scenario_id_in_test_or_check_names(self):
        missing_paths = [
            path for path in BINDING_FILES.values() if not os.path.isfile(path)
        ]
        self.assertFalse(missing_paths, f"missing binding test files: {missing_paths}")
        missing_markers = []
        for binding, path in BINDING_FILES.items():
            with open(path, encoding="utf-8") as handle:
                source = handle.read()
            arguments, _stripped = binding_call_arguments(binding, source)
            self.assertTrue(
                arguments,
                f"{binding}:{path}: no test/check call string arguments found")
            for scenario_id in sorted(REQUIRED_SCENARIOS):
                if not any(scenario_id in argument for argument in arguments):
                    missing_markers.append(
                        f"{binding}:{path}:{scenario_id} (must be in a "
                        "test/check name or message string, not a comment)")
        self.assertFalse(
            missing_markers,
            "missing scenario markers: " + ", ".join(missing_markers),
        )

    def test_fsharp_fixture_runner_is_invoked(self):
        with open(BINDING_FILES["fsharp"], encoding="utf-8") as handle:
            source = handle.read()
        _arguments, stripped = binding_call_arguments("fsharp", source)
        self.assertRegex(
            stripped,
            r"(?m)^\s*let\s+runCrossBindingFixtures\s*\(\s*\)")
        entry_point = stripped.index("[<EntryPoint>]")
        self.assertRegex(
            stripped[entry_point:],
            r"(?m)^\s*runCrossBindingFixtures\s*\(\s*\)\s*$")

    def test_lua_runner_requires_and_executes_cross_binding_test(self):
        self.assertTrue(os.path.isfile(LUA_RUNNER), LUA_RUNNER)
        with open(LUA_RUNNER, encoding="utf-8") as handle:
            runner = handle.read()
        stripped = strip_comments(
            runner, line_markers=("--",), block_markers=(("--[[", "]]"),),
            quotes=('"', "'"))
        self.assertRegex(
            stripped,
            r'require\s*\(?\s*["\']tests\.cross_binding_test["\']\s*\)?'
            r'\s*\(\s*h\s*\)')

    def test_readme_references_the_fixture_contract(self):
        self.assertTrue(os.path.isfile(README), README)
        with open(README, encoding="utf-8") as handle:
            readme = handle.read()
        self.assertIn("scenarios.tsv", readme)
        self.assertIn("scripts/test-all.sh --full", readme)
        self.assertIn("cross-binding fixture", readme)
        for scenario_id in sorted(REQUIRED_SCENARIOS):
            self.assertIn(scenario_id, readme)


if __name__ == "__main__":
    unittest.main()
