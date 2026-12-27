#!/usr/bin/env bash
# Verify the checked-in opam lock files match the current dependencies.
#
#   scripts/ci/check-opam-locks.sh
#
# Expects an opam switch with the compiler version recorded in the lock files
# and the dependencies already installed by scripts/ci/install-opam-deps.sh.
# This script does not install or upgrade packages.
set -euo pipefail
shopt -s nullglob

ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd)

cd "$ROOT/bindings/ocaml"
# Regenerate every lock from scratch in the working tree, then restore the
# original files on exit so a failed `opam lock` never leaves tracked lock
# files deleted. `opam lock` prints `[ERROR] Skipping ...` and exits 0 when
# the installed dependencies do not match an opam file; the stale file would
# otherwise stay in place and pass the diff check. With the files deleted, a
# skipped target shows up below as a missing file, and a new package file
# cannot escape the check.
backup=$(mktemp -d)
restore_locks() {
  local rc=$?
  rm -f ./*.opam.locked
  cp -p "$backup"/*.opam.locked . || true
  rm -rf "$backup"
  return "$rc"
}
trap restore_locks EXIT
cp -p ./*.opam.locked "$backup"/
rm -f ./*.opam.locked
opam lock ./*.opam

# git diff alone misses deleted or newly created lock files.
if ! status=$(git status --porcelain --untracked-files=all -- '*.opam.locked'); then
  echo "check-opam-locks.sh: git status failed" >&2
  exit 1
fi
if [[ -n "$status" ]]; then
  printf '%s\n' "$status" >&2
  echo "check-opam-locks.sh: checked-in opam lock files are stale" >&2
  exit 1
fi
