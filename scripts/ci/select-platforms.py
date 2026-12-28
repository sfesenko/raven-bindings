#!/usr/bin/env python3
"""Select the CI runner platforms for a workflow run.

Reads EVENT_NAME and INPUT_LINUX/INPUT_WINDOWS/INPUT_MACOS and writes
ci_oses (JSON list) and ocaml_matrix (JSON matrix include) to GITHUB_OUTPUT,
or stdout when GITHUB_OUTPUT is unset.

Automatic runs (push, pull_request) default to Linux only. Manual runs use the
workflow_dispatch checkboxes and must select at least one platform.
"""

import json
import os
import sys

# (workflow input name, runner OS label, opam root on that runner)
PLATFORMS = (
    ("linux", "ubuntu-24.04", "~/.opam"),
    ("windows", "windows-latest", "C:/.opam"),
    ("macos", "macos-latest", "~/.opam"),
)


def fail(message):
    print(f"select-platforms: {message}", file=sys.stderr)
    raise SystemExit(1)


def select_oses(event_name, inputs):
    if event_name != "workflow_dispatch":
        return ["ubuntu-24.04"]
    selected = []
    for name, os_name, _ in PLATFORMS:
        value = inputs.get(name, "")
        if value not in ("true", "false"):
            fail(f"input {name} must be 'true' or 'false', got {value!r}")
        if value == "true":
            selected.append(os_name)
    if not selected:
        fail("no platforms selected; enable at least one of: linux, windows, macos")
    return selected


def ocaml_matrix(oses):
    roots = {os_name: opam_root for _, os_name, opam_root in PLATFORMS}
    return {
        "include": [
            {"os": os_name, "opam_root": roots[os_name]}
            for os_name in oses
        ]
    }


def main():
    event_name = os.environ.get("EVENT_NAME", "")
    inputs = {
        name: os.environ.get(f"INPUT_{name.upper()}", "")
        for name, _, _ in PLATFORMS
    }
    oses = select_oses(event_name, inputs)
    outputs = {
        "ci_oses": json.dumps(oses, separators=(",", ":")),
        "ocaml_matrix": json.dumps(
            ocaml_matrix(oses), separators=(",", ":")),
    }
    lines = "".join(f"{key}={value}\n" for key, value in outputs.items())
    output_path = os.environ.get("GITHUB_OUTPUT")
    if output_path:
        with open(output_path, "a", encoding="utf-8") as handle:
            handle.write(lines)
    else:
        sys.stdout.write(lines)


if __name__ == "__main__":
    main()
