#!/usr/bin/env bash
# Verify the checked-in opam lock files match the current dependencies.
#
#   scripts/ci/check-opam-locks.sh
#
# Expects an opam switch with the compiler version recorded in the lock files.
set -euo pipefail

ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd)

cd "$ROOT/bindings/ocaml"
# Sync the switch to the locked dependencies first, then install the local
# package itself: `opam lock` records the versions that are installed, so
# without --locked a cold switch would lock newer repository versions and the
# check would fail on a clean machine. The path form also works when setup-ocaml
# has not pinned the local packages.
opam install . --deps-only --with-test --locked -y
opam install ./raven-gui.opam --locked -y

# Regenerate every lock from scratch. `opam lock` prints `[ERROR] Skipping ...`
# and exits 0 when the installed dependencies do not match an opam file; the
# stale file would otherwise stay in place and pass the diff check. With the
# files deleted, a skipped target shows up below as a missing file, and a new
# package file cannot escape the check.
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
