#!/usr/bin/env bash
# Install the locked OCaml dependencies into the active opam switch.
#
#   scripts/ci/install-opam-deps.sh
set -euo pipefail

ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd)

cd "$ROOT/bindings/ocaml"
# Install every dependency of the local packages, including test dependencies,
# and the local package itself. `--locked` keeps the switch aligned with the
# checked-in lock files.
opam install . --deps-only --with-test --locked -y
opam install ./raven-gui.opam --locked -y
