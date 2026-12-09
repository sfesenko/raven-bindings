#!/usr/bin/env python3
"""
Writes the bindings of Raven for other languages from its C headers.

    python3 tools/bindgen/bindgen.py            writes bindings/
    python3 tools/bindgen/bindgen.py --check    fails when bindings/ is not what would be written

The result is part of the repository (bindings/), so that using Raven from
another language does not need Python; run this again after changing a
public header.
"""

import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)

import cparse  # noqa: E402

# Every language the repository publishes bindings for. A generator that is
# missing or that cannot be imported is an error: silently skipping it would
# leave bindings/ stale while --check reports success.
LANGUAGES = ("fsharp", "ocaml", "luajit", "luajit_classes")


def load(language, only):
    """The generator module of a language; an expected one must exist."""
    try:
        return __import__("gen_" + language)
    except ImportError as error:
        if only or language in LANGUAGES:
            raise SystemExit("bindgen: no generator for %s (%s)" % (language, error))
        return None


def main():
    root = os.path.dirname(os.path.dirname(HERE))
    out_dir = os.path.join(root, "bindings")
    check = "--check" in sys.argv
    only = [a for a in sys.argv[1:] if not a.startswith("--")]
    unknown = [language for language in only if language not in LANGUAGES]
    if unknown:
        raise SystemExit("bindgen: unknown language %s (known: %s)"
                         % (", ".join(unknown), ", ".join(LANGUAGES)))
    include_dir = os.path.join(root, "Raven", "include")
    if not os.path.isdir(include_dir):
        raise SystemExit("bindgen: Raven/include not found; run git submodule update --init")
    api = cparse.parse(include_dir)

    files = {}
    for language in LANGUAGES:
        if only and language not in only:
            continue
        module = load(language, only)
        if module is None:
            continue
        files.update(module.generate(api))

    stale = []
    for path, text in sorted(files.items()):
        full = os.path.join(out_dir, path)
        if not text.endswith("\n"):
            text += "\n"
        current = open(full, encoding="utf-8").read() if os.path.exists(full) else None
        if current == text:
            continue
        stale.append(path)
        if not check:
            os.makedirs(os.path.dirname(full), exist_ok=True)
            with open(full, "w", encoding="utf-8", newline="\n") as handle:
                handle.write(text)
    if check and stale:
        print("bindings/ is out of date (run tools/bindgen/bindgen.py): " + ", ".join(stale))
        return 1
    print("%d functions, %d enums, %d structures, %d callbacks -> %d files%s" % (
        len(api.functions), len(api.enums), len(api.structs), len(api.callbacks), len(files),
        "" if check else " (%d written)" % len(stale)))
    return 0


if __name__ == "__main__":
    sys.exit(main())
