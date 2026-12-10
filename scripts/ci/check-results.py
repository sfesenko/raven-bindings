#!/usr/bin/env python3
"""Check that ci-ok's job results match what change detection selected.

The YAML passes the whole `needs` context as JSON in NEEDS_JSON; the expected
results are derived from needs.changes.outputs, so job wiring lives here and
not in the workflow. The workflow's job list is also compared against the jobs
this script knows, so a job that never made it into ci-ok.needs fails the gate
instead of being ignored. Reads stdin when NEEDS_JSON is unset, which makes the
check runnable locally against a captured or hand-written fixture.
"""

import json
import os
import re
import sys
from pathlib import Path

GATE_JOB = "ci-ok"
SUITE_OUTPUTS = {
    "bindgen": "bindgen",
    "raven": "build",
    "fsharp": "fsharp",
    "ocaml": "ocaml",
    "luajit": "luajit",
    "c-nim": "c_nim",
}
EXPECTED_JOBS = {"changes", *SUITE_OUTPUTS}
WORKFLOW = Path(__file__).resolve().parents[2] / ".github" / "workflows" / "ci.yml"


def fail(message):
    print(f"ci: {message}", file=sys.stderr)
    raise SystemExit(1)


JOB_KEY = re.compile(
    r"  (?:"
    r'"((?:[^"\\]|\\.)*)"'
    r"|'((?:[^']|'')*)'"
    r"|([A-Za-z_][A-Za-z0-9_-]*)"
    r")\s*:\s*.*"
)


def strip_comment(line):
    """Drop a YAML comment, ignoring `#` inside quoted keys."""
    quote = None
    i = 0
    while i < len(line):
        char = line[i]
        if quote == "'":
            if char == "'":
                # A doubled quote is an escaped quote, not the end.
                if i + 1 < len(line) and line[i + 1] == "'":
                    i += 2
                    continue
                quote = None
        elif quote == '"':
            if char == "\\":
                i += 2
                continue
            if char == '"':
                quote = None
        elif char in ("'", '"'):
            quote = char
        elif char == "#" and (i == 0 or line[i - 1].isspace()):
            return line[:i]
        i += 1
    return line


def workflow_jobs():
    """Job ids declared in the workflow, without needing a YAML parser.

    Job ids are the two-space-indented keys under `jobs:`. Quoted keys, inline
    comments and inline values are accepted; any other line at that indentation
    fails the check instead of being skipped, so a job cannot disappear from the
    gate because its key was written in an unexpected but valid form.
    """
    try:
        lines = WORKFLOW.read_text(encoding="utf-8").splitlines()
    except OSError as exc:
        fail(f"cannot read {WORKFLOW}: {exc}")

    jobs = set()
    in_jobs = False
    for number, raw_line in enumerate(lines, 1):
        line = strip_comment(raw_line).rstrip()
        if not line.strip():
            continue
        if not in_jobs:
            if line.strip() == "jobs:":
                in_jobs = True
            continue
        if not line.startswith(" "):
            break
        indent = len(line) - len(line.lstrip(" "))
        if indent > 2:
            continue
        if indent != 2:
            fail(f"cannot parse job key at {WORKFLOW}:{number}: {raw_line.strip()!r}")
        match = JOB_KEY.fullmatch(line)
        if not match:
            fail(f"cannot parse job key at {WORKFLOW}:{number}: {raw_line.strip()!r}")
        double_quoted, single_quoted, plain = match.groups()
        if double_quoted is not None:
            jobs.add(double_quoted)
        elif single_quoted is not None:
            jobs.add(single_quoted.replace("''", "'"))
        else:
            jobs.add(plain)

    if not jobs:
        fail(f"could not parse jobs from {WORKFLOW}")
    return jobs


def load_needs():
    raw = os.environ.get("NEEDS_JSON")
    if raw is None:
        raw = sys.stdin.read()
    try:
        needs = json.loads(raw or "{}")
    except json.JSONDecodeError as exc:
        fail(f"invalid needs JSON: {exc}")
    if not isinstance(needs, dict):
        fail(f"needs JSON must be an object, got {type(needs).__name__}")
    return needs


def main():
    needs = load_needs()

    missing = EXPECTED_JOBS - needs.keys()
    extra = needs.keys() - EXPECTED_JOBS
    if missing or extra:
        fail(
            "ci-ok needs wiring is stale: "
            f"missing {sorted(missing)}, unexpected {sorted(extra)}"
        )

    uncovered = workflow_jobs() - EXPECTED_JOBS - {GATE_JOB}
    if uncovered:
        fail(f"ci-ok does not cover workflow jobs: {sorted(uncovered)}")

    changes = needs["changes"]
    if changes.get("result") != "success":
        fail(f"change detection did not succeed: {changes.get('result')}")

    outputs = changes.get("outputs", {})
    for job, output in SUITE_OUTPUTS.items():
        expected = outputs.get(output)
        if expected not in ("true", "false"):
            fail(f"no expected result for {job}: {expected!r}")
        actual = needs[job].get("result")
        if expected == "true" and actual != "success":
            fail(f"{job} was expected to run but was {actual}")
        if expected == "false" and actual != "skipped":
            fail(f"{job} was expected to skip but was {actual}")

    print("ci: all job results match change detection")


if __name__ == "__main__":
    main()
