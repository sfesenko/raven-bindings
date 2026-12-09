#!/usr/bin/env bash
set -euo pipefail
ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
REF=${1:?usage: bump-raven.sh <origin-ref>}

git -C "$ROOT/Raven" fetch origin --tags
git -C "$ROOT/Raven" checkout --detach "$REF"
python3 "$ROOT/tools/bindgen/bindgen.py"
"$ROOT/scripts/test-all.sh" --full

git -C "$ROOT" add Raven bindings
git -C "$ROOT" commit -m "build: bump Raven to $REF"
