#!/usr/bin/env bash
# Print the cache key for the per-OS Raven shared/static prefixes.
#
#   scripts/ci/raven-cache-key.sh <runner-os-label> <runner-arch>
#
# ImageVersion comes from the GitHub-hosted runner environment so toolchain
# updates in a floating runner image invalidate cached archives.
set -euo pipefail

if [[ $# -ne 2 ]]; then
  echo "usage: raven-cache-key.sh <runner-os-label> <runner-arch>" >&2
  exit 2
fi

ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd)
cd "$ROOT"

build_hash=$(git rev-parse HEAD:scripts/build-raven.sh)
revision=$(git rev-parse HEAD:Raven)
image_version=${ImageVersion:-unknown}
printf 'raven-v4-%s-%s-%s-%s-%s\n' "$1" "$2" "$image_version" "$revision" "$build_hash"
