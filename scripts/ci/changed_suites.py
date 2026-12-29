#!/usr/bin/env python3
"""Select CI suites from the content diff between a base tree and HEAD.

Writes bindgen, build, fsharp, ocaml, luajit and c_nim booleans to
GITHUB_OUTPUT, or to stdout when it is not set.
"""

import os
import re
import subprocess
import sys


def env(name):
    return os.environ.get(name) or ""


def run(*args, capture=False):
    return subprocess.run(
        ["git", *args],
        check=False,
        stdout=subprocess.PIPE if capture else subprocess.DEVNULL,
        stderr=subprocess.DEVNULL,
    )


def tree_for(ref):
    result = subprocess.run(
        ["git", "rev-parse", "--verify", f"{ref}^{{tree}}"],
        check=False,
        stdout=subprocess.PIPE,
        stderr=subprocess.DEVNULL,
    )
    return result.stdout.decode().strip() if result.returncode == 0 else None


def base_tree():
    base = env("BASE_SHA") or env("PR_BASE_SHA") or env("PUSH_BEFORE_SHA")
    event = env("EVENT_NAME") or env("GITHUB_EVENT_NAME")
    name = env("REF_NAME") or env("GITHUB_REF_NAME")
    default_branch = env("DEFAULT_BRANCH") or "master"

    if base and not re.fullmatch(r"0+", base) and run("cat-file", "-e", f"{base}^{{commit}}").returncode == 0:
        tree = tree_for(base)
        if tree is None:
            raise SystemExit(f"changed-suites: cannot resolve tree for {base}")
        return tree

    if event != "workflow_dispatch" and name and name != default_branch:
        tree = tree_for(f"origin/{default_branch}")
        if tree is not None:
            return tree

    result = subprocess.run(
        ["git", "hash-object", "-t", "tree", "/dev/null"],
        check=True,
        stdout=subprocess.PIPE,
    )
    return result.stdout.decode().strip()


def suites_for(paths):
    flags = {
        "shared": False,
        "bindings": False,
        "bindgen": False,
        "fsharp": False,
        "ocaml": False,
        "luajit": False,
        "c_nim": False,
        "build": False,
    }

    for path in paths:
        if (
            path.endswith(".md")
            or path in ("LICENSE", ".gitignore", ".github/dependabot.yml")
            or path.endswith("/LICENSE")
            or path.endswith("/.gitignore")
            or path.startswith("samples/bench/")
        ):
            continue

        if (
            path == "Raven"
            or path.startswith("Raven/")
            or path in (".gitmodules", ".github/workflows/ci.yml")
            or path.startswith("scripts/")
        ):
            flags["shared"] = True
        elif path.startswith("tools/bindgen/"):
            flags["bindgen"] = True
        elif path.startswith(("bindings/fsharp/", "bindings/fsharp-elmish/")):
            flags["bindings"] = flags["fsharp"] = flags["build"] = True
        elif path.startswith("bindings/ocaml/"):
            flags["bindings"] = flags["ocaml"] = flags["build"] = True
        elif path.startswith("bindings/luajit/"):
            flags["bindings"] = flags["luajit"] = flags["build"] = True
        elif path.startswith("samples/fsharp/"):
            flags["fsharp"] = flags["build"] = True
        elif path.startswith("samples/ocaml/"):
            flags["ocaml"] = flags["build"] = True
        elif path.startswith("samples/luajit/"):
            flags["luajit"] = flags["build"] = True
        elif path.startswith(("samples/c/", "samples/nim/")):
            flags["c_nim"] = flags["build"] = True
        else:
            flags["shared"] = True

    if flags["shared"]:
        for key in ("bindgen", "fsharp", "ocaml", "luajit", "c_nim", "build"):
            flags[key] = True
    if flags["bindings"]:
        flags["bindgen"] = True

    if any(flags[key] for key in ("fsharp", "ocaml", "luajit", "c_nim")) and not flags["build"]:
        raise SystemExit("changed-suites: a suite was selected without build")

    return flags


def main():
    diff = subprocess.run(
        ["git", "diff", "-z", "--name-only", "--no-renames", base_tree(), "HEAD"],
        check=False,
        stdout=subprocess.PIPE,
    )
    if diff.returncode != 0:
        raise SystemExit("changed-suites: git diff against HEAD failed")

    paths = [
        raw.decode("utf-8", "surrogateescape")
        for raw in diff.stdout.split(b"\0")
        if raw
    ]
    flags = suites_for(paths)
    lines = [
        f"bindgen={str(flags['bindgen']).lower()}",
        f"build={str(flags['build']).lower()}",
        f"fsharp={str(flags['fsharp']).lower()}",
        f"ocaml={str(flags['ocaml']).lower()}",
        f"luajit={str(flags['luajit']).lower()}",
        f"c_nim={str(flags['c_nim']).lower()}",
    ]
    output = "\n".join(lines) + "\n"
    destination = env("GITHUB_OUTPUT")
    if destination:
        with open(destination, "a", encoding="utf-8") as handle:
            handle.write(output)
    else:
        sys.stdout.write(output)


if __name__ == "__main__":
    main()
