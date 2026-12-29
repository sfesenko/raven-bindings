#!/usr/bin/env python3
"""Bump the Raven submodule and all binding package metadata transactionally.

All package metadata (the OCaml opam/dune files, both F# package projects, the
LuaJIT rockspec and the README bindings version line) tracks the Raven
submodule version.

Usage:
  scripts/bump_raven.py <origin-ref> [--dry-run]

The checkout, version rewrite, bindgen regeneration and full test suite run in
a temporary git worktree (with its own temporary Raven clone). Nothing in the
main worktree is changed unless regeneration and every test succeed and the
run is not a dry run. On success the validated commit is fast-forwarded onto
the current branch and the submodule is moved to the new commit.
"""

import argparse
import os
import re
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
RAVEN_ORIGIN_DEFAULT = "https://github.com/oscar-soirey/Raven.git"
VERSION_RE = re.compile(r"^\s*project\s*\(\s*raven\s+VERSION\s+(\d+\.\d+\.\d+)\b",
                        re.MULTILINE)
ROCKSPEC_RE = re.compile(r"^raven-gui-([0-9][0-9A-Za-z._+-]*-\d+)\.rockspec$")

METADATA_FILES = (
    "README.md",
    "bindings/ocaml/dune-project",
    "bindings/ocaml/raven-gui.opam",
    "bindings/ocaml/raven-gui-static.opam",
    "bindings/ocaml/raven-gui.opam.locked",
    "bindings/ocaml/raven-gui-static.opam.locked",
    "bindings/fsharp/Raven.FSharp.fsproj",
    "bindings/fsharp-elmish/Raven.FSharp.Elmish.fsproj",
)


class BumpError(Exception):
    """A failed bump; the main worktree has not been changed."""


def parse_cmake_version(text):
    match = VERSION_RE.search(text)
    if match is None:
        raise BumpError("could not find 'project(raven VERSION X.Y.Z' in Raven/CMakeLists.txt")
    return match.group(1)


def read_raven_version(root):
    path = Path(root) / "Raven" / "CMakeLists.txt"
    try:
        return parse_cmake_version(path.read_text(encoding="utf-8"))
    except OSError as exc:
        raise BumpError(f"cannot read {path}: {exc}") from exc


def _replace_once(path, text, pattern, replacement, label, flags=re.MULTILINE):
    updated, count = re.subn(pattern, replacement, text, count=1, flags=flags)
    if count != 1:
        raise BumpError(f"{path}: expected exactly one {label}")
    return updated


def _prepare_rewrites(root, version):
    root = Path(root)
    if not re.fullmatch(r"\d+\.\d+\.\d+", version):
        raise BumpError(f"invalid Raven version: {version!r}")
    texts = {}
    for rel in METADATA_FILES:
        path = root / rel
        if not path.is_file():
            raise BumpError(f"missing version metadata: {rel}")
        texts[rel] = path.read_text(encoding="utf-8")

    texts["README.md"] = _replace_once(
        "README.md", texts["README.md"],
        r"^Bindings version: [0-9]+\.[0-9]+\.[0-9]+\.$",
        f"Bindings version: {version}.", "Bindings version line")
    texts["bindings/ocaml/dune-project"] = _replace_once(
        "bindings/ocaml/dune-project", texts["bindings/ocaml/dune-project"],
        r"^\(version [^)]+\)$", f"(version {version})", "(version ...) line")
    for rel in (
            "bindings/ocaml/raven-gui.opam",
            "bindings/ocaml/raven-gui-static.opam",
            "bindings/ocaml/raven-gui.opam.locked",
            "bindings/ocaml/raven-gui-static.opam.locked"):
        texts[rel] = _replace_once(
            rel, texts[rel], r'^version: "[^"]+"$',
            f'version: "{version}"', 'version: "..." line')
    static_lock = "bindings/ocaml/raven-gui-static.opam.locked"
    texts[static_lock] = _replace_once(
        static_lock, texts[static_lock],
        r'^(\s*"raven-gui" \{= )"[^"]+"(\}.*)$',
        rf'\g<1>"{version}"\g<2>', '"raven-gui" version constraint')
    for rel in (
            "bindings/fsharp/Raven.FSharp.fsproj",
            "bindings/fsharp-elmish/Raven.FSharp.Elmish.fsproj"):
        texts[rel] = _replace_once(
            rel, texts[rel], r"(<Version>)[^<]+(</Version>)",
            rf"\g<1>{version}\g<2>", "<Version> element")

    luajit = root / "bindings" / "luajit"
    rockspecs = sorted(luajit.glob("raven-gui-*.rockspec")) if luajit.is_dir() else []
    if len(rockspecs) != 1:
        names = ", ".join(p.name for p in rockspecs) or "none"
        raise BumpError(
            f"expected exactly one raven-gui-*.rockspec in bindings/luajit, found: {names}")
    old_rockspec = rockspecs[0]
    match = ROCKSPEC_RE.match(old_rockspec.name)
    if match is None:
        raise BumpError(f"unexpected rockspec filename: {old_rockspec.name}")
    old_rockspec_version = match.group(1)
    rockspec_text = old_rockspec.read_text(encoding="utf-8")
    if f'version = "{old_rockspec_version}"' not in rockspec_text:
        raise BumpError(
            f"{old_rockspec.name}: version does not match its filename")
    new_rockspec_version = f"{version}-1"
    new_rockspec = luajit / f"raven-gui-{new_rockspec_version}.rockspec"
    new_rel = f"bindings/luajit/{new_rockspec.name}"
    old_rel = f"bindings/luajit/{old_rockspec.name}"
    updated = rockspec_text
    updated = _replace_once(
        old_rel, updated,
        r"bindings/luajit/raven-gui-[^\s]+\.rockspec",
        new_rel, "rockspec upload comment path")
    updated = _replace_once(
        old_rel, updated, r'^version = "[^"]+"$',
        f'version = "{new_rockspec_version}"', "version = line")
    updated = _replace_once(
        old_rel, updated, r'^(\s*tag = )"v[^"]+"(,)$',
        rf'\g<1>"v{version}"\g<2>', "tag = line")
    texts[old_rel] = updated
    return texts, old_rel, new_rel, old_rockspec, new_rockspec


def rewrite_versions(root, version):
    """Rewrite every package metadata version for [version].

    Returns the list of relative paths that changed (including the old and new
    rockspec paths when it was renamed). All metadata is validated before any
    file is written, so a missing or ambiguous file leaves the tree untouched.
    """
    root = Path(root)
    texts, old_rel, new_rel, old_rockspec, new_rockspec = _prepare_rewrites(
        root, version)
    changed = []
    for rel in METADATA_FILES:
        path = root / rel
        original = path.read_text(encoding="utf-8")
        if texts[rel] != original:
            path.write_text(texts[rel], encoding="utf-8")
            changed.append(rel)
    rockspec_text = texts[old_rel]
    original_rockspec = old_rockspec.read_text(encoding="utf-8")
    if old_rockspec != new_rockspec:
        old_rockspec.unlink()
        changed.append(old_rel)
        new_rockspec.write_text(rockspec_text, encoding="utf-8")
        changed.append(new_rel)
    elif rockspec_text != original_rockspec:
        old_rockspec.write_text(rockspec_text, encoding="utf-8")
        changed.append(old_rel)
    return changed


def commit_message(ref, version):
    return f"build: bump Raven to {ref}\n\nBindings version {version}."


def command_argv(command):
    argv = [str(item) for item in command]
    if os.name == "nt" and argv and argv[0].lower().endswith(".sh"):
        script = argv[0].replace("\\", "/")
        if len(script) >= 2 and script[1] == ":":
            script = "/" + script[0].lower() + script[2:]
        argv = ["bash", script, *argv[1:]]
    return argv


def bash_executable():
    candidates = []
    git = shutil.which("git")
    if git:
        git_root = Path(git).resolve().parent.parent
        candidates.extend([git_root / "bin" / "bash.exe",
                           git_root / "usr" / "bin" / "bash.exe"])
    found = shutil.which("bash")
    if found and "system32" not in found.lower():
        candidates.append(Path(found))
    candidates.append(Path(r"C:\Program Files\Git\bin\bash.exe"))
    for candidate in candidates:
        if candidate.is_file():
            return str(candidate)
    return "bash"


def run(command, cwd=None, env=None, capture=False):
    argv = command_argv(command)
    if os.name == "nt" and argv and argv[0] == "bash":
        argv[0] = bash_executable()
    result = subprocess.run(
        argv, cwd=cwd, env=env, text=True,
        capture_output=capture)
    if result.returncode != 0:
        detail = ""
        if capture:
            output = (result.stdout or "") + (result.stderr or "")
            if output.strip():
                detail = "\n" + output.strip()
        raise BumpError(
            f"command failed ({result.returncode}): {' '.join(map(str, command))}{detail}")
    return result


def git(repo, *args, capture=True):
    return run(["git", "-C", str(repo), *args], capture=capture)


def tracked_status(repo):
    return git(repo, "status", "--porcelain", "--untracked-files=no").stdout.strip()


def ensure_main_clean(root):
    status = tracked_status(root)
    if status:
        raise BumpError(
            "main worktree has tracked changes; commit or stash them first:\n" + status)
    raven = root / "Raven"
    if (raven / ".git").exists():
        status = tracked_status(raven)
        if status:
            raise BumpError(
                "Raven submodule has tracked changes; commit or reset them first:\n"
                + status)


def _submodule_url(root):
    try:
        url = git(root, "config", "-f", ".gitmodules",
                  "submodule.Raven.url").stdout.strip()
        if url:
            return url
    except BumpError:
        pass
    return RAVEN_ORIGIN_DEFAULT


def _prepare_worktree(root, temp_root, base, ref):
    worktree = Path(temp_root) / "worktree"
    try:
        git(root, "worktree", "add", "--detach", str(worktree), base,
            capture=False)
        main_raven = root / "Raven"
        temp_raven = worktree / "Raven"
        if (main_raven / "CMakeLists.txt").is_file():
            run(["git", "clone", "--local", "--no-hardlinks", "--no-checkout",
                 str(main_raven), str(temp_raven)], capture=False)
            try:
                origin = run(["git", "-C", str(main_raven), "remote",
                              "get-url", "origin"], capture=True).stdout.strip()
            except BumpError:
                origin = _submodule_url(root)
            run(["git", "-C", str(temp_raven), "remote", "set-url", "origin",
                 origin or _submodule_url(root)], capture=False)
        else:
            run(["git", "clone", "--no-checkout", "--origin", "origin",
                 _submodule_url(root), str(temp_raven)], capture=False)
        run(["git", "-C", str(temp_raven), "fetch", "--force", "--tags",
             "origin"], capture=False)
        run(["git", "-C", str(temp_raven), "checkout", "--detach", ref],
            capture=False)
        return worktree, temp_raven
    except BaseException:
        subprocess.run(
            ["git", "-C", str(root), "worktree", "remove", "--force",
             str(worktree)],
            stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        subprocess.run(["git", "-C", str(root), "worktree", "prune"],
                       stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        shutil.rmtree(worktree, ignore_errors=True)
        raise


def _cleanup(root, temp_root, worktree, temp_raven):
    _ = temp_raven
    if worktree is not None:
        subprocess.run(
            ["git", "-C", str(root), "worktree", "remove", "--force", str(worktree)],
            stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    subprocess.run(["git", "-C", str(root), "worktree", "prune"],
                   stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    shutil.rmtree(temp_root, ignore_errors=True)
    subprocess.run(["git", "-C", str(root), "worktree", "prune"],
                   stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)


def _check_temp_status(worktree, temp_raven):
    raven_status = tracked_status(temp_raven)
    if raven_status:
        raise BumpError(
            "tests changed tracked files inside the Raven submodule:\n" + raven_status)
    out = git(worktree, "status", "--porcelain",
              "--untracked-files=all").stdout
    unexpected = []
    for line in out.splitlines():
        if not line.strip():
            continue
        path = line[3:].strip()
        if " -> " in path:
            path = path.split(" -> ", 1)[1].strip()
        if path in ("Raven", "README.md") or path.startswith("bindings/"):
            continue
        unexpected.append(line)
    if unexpected:
        raise BumpError(
            "bump produced unexpected changes:\n" + "\n".join(unexpected))


def _apply_commit(root, base, worktree, commit, new_raven_sha):
    ensure_main_clean(root)
    current = git(root, "rev-parse", "HEAD").stdout.strip()
    if current != base:
        raise BumpError(
            "main worktree HEAD moved during the bump; refusing to apply")
    main_raven = root / "Raven"
    if not (main_raven / "CMakeLists.txt").is_file():
        raise BumpError(
            "Raven submodule is not initialized in the main worktree; run "
            "'git submodule update --init Raven' first")
    old_raven_sha = git(main_raven, "rev-parse", "HEAD").stdout.strip()
    run(["git", "-C", str(main_raven), "fetch", "--no-tags",
         str(worktree / "Raven"), "HEAD"], capture=False)
    run(["git", "-C", str(main_raven), "cat-file", "-e",
         f"{new_raven_sha}^{{commit}}"], capture=False)
    git(root, "merge", "--ff-only", commit, capture=False)
    try:
        git(main_raven, "checkout", "--detach", new_raven_sha, capture=False)
    except BumpError:
        rollback_errors = []
        try:
            git(root, "reset", "--hard", base, capture=False)
        except BumpError as exc:
            rollback_errors.append(str(exc))
        try:
            git(main_raven, "checkout", "--detach", old_raven_sha,
                capture=False)
        except BumpError as exc:
            rollback_errors.append(str(exc))
        if rollback_errors:
            raise BumpError(
                "submodule update failed and rollback was incomplete: "
                + "; ".join(rollback_errors))
        raise


def bump(ref, dry_run=False, root=ROOT):
    root = Path(root).resolve()
    ensure_main_clean(root)
    base = git(root, "rev-parse", "HEAD").stdout.strip()
    temp_root = Path(tempfile.mkdtemp(prefix="raven-bump-"))
    worktree = None
    temp_raven = None
    try:
        worktree, temp_raven = _prepare_worktree(root, temp_root, base, ref)
        version = read_raven_version(worktree)
        changed = rewrite_versions(worktree, version)
        print(f"bump: Raven {version} from {ref}; metadata: "
              + ", ".join(changed))
        env = {
            name: value for name, value in os.environ.items()
            if not name.startswith("RAVEN_")
        }
        env["PYTHONDONTWRITEBYTECODE"] = "1"
        run([sys.executable, worktree / "tools" / "bindgen" / "bindgen.py"],
            cwd=worktree, env=env, capture=False)
        run([worktree / "scripts" / "test-all.sh", "--full"], cwd=worktree,
            env=env, capture=False)
        _check_temp_status(worktree, temp_raven)
        if dry_run:
            status = git(worktree, "status", "--short").stdout
            print("dry run: verified; main worktree left unchanged")
            if status.strip():
                print(status.rstrip())
            return None
        git(worktree, "add", "-A", "--", "Raven", "bindings", "README.md",
            capture=False)
        staged = git(worktree, "diff", "--cached", "--name-only").stdout.strip()
        if not staged:
            raise BumpError("no changes to commit")
        git(worktree, "commit", "-m", commit_message(ref, version), capture=False)
        commit = git(worktree, "rev-parse", "HEAD").stdout.strip()
        new_raven_sha = git(temp_raven, "rev-parse", "HEAD").stdout.strip()
        _apply_commit(root, base, worktree, commit, new_raven_sha)
        print(f"bump: committed {commit} on the current branch")
        return commit
    finally:
        _cleanup(root, temp_root, worktree, temp_raven)


def main(argv=None):
    parser = argparse.ArgumentParser(
        description="Bump Raven and all binding version metadata transactionally.")
    parser.add_argument("ref", help="Raven origin ref to bump to, e.g. origin/main")
    parser.add_argument("--dry-run", action="store_true",
                        help="verify the bump in a temporary worktree without committing")
    args = parser.parse_args(argv)
    try:
        bump(args.ref, dry_run=args.dry_run)
    except BumpError as exc:
        print(f"bump_raven: {exc}", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
