#!/usr/bin/env bash
# Build the direct C widget-factory benchmark.
#
#   ./build.sh
#   ./widget_factory --test
#   ./widget_factory --bench
#
# Environment:
#   RAVEN_DIR       Raven checkout (default: ../../../Raven)
#   RAVEN_LIBRARY   shared libraven.so (default: $RAVEN_DIR/build-shared/libraven.so)
#   CC              C compiler (default: cc)
set -euo pipefail

HERE=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
RAVEN_DIR=${RAVEN_DIR:-"$HERE/../../../Raven"}
RAVEN_DIR=$(cd -- "$RAVEN_DIR" && pwd)
RAVEN_LIBRARY=${RAVEN_LIBRARY:-"$RAVEN_DIR/build-shared/libraven.so"}
CC=${CC:-cc}

if [[ ! -f "$RAVEN_LIBRARY" ]]; then
  echo "build.sh: no $RAVEN_LIBRARY; build Raven with -DRAVEN_BUILD_SHARED=ON" >&2
  exit 1
fi

LIB_DIR=$(cd -- "$(dirname -- "$RAVEN_LIBRARY")" && pwd)
"$CC" -O2 -std=c11 -Wall -Wextra -Wpedantic \
  -DRAVEN_USE_DLL \
  -I "$RAVEN_DIR/include" \
  "$HERE/widget_factory.c" \
  -L "$LIB_DIR" -lraven -Wl,-rpath,"$LIB_DIR" \
  -lm -ldl \
  -o "$HERE/widget_factory"
