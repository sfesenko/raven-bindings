#!/usr/bin/env bash
# Build the widget factory.
#
#   ./build.sh              shared app (linked against libraven.so)
#   ./build.sh --static     static app (libraven.a)
#   ./build.sh --run        build, then start it
#   ./build.sh --test       build, then run the headless test
#   ./build.sh --debug      debug build (release by default)
#
# Environment:
#   RAVEN_DIR       Raven checkout (default: ../../../Raven)
#   RAVEN_LIB_DIR   build folder with libraven.so / libraven.a
set -euo pipefail

HERE=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)

MODE=shared
RUN=0
TEST=0
BUILD_TYPE=release

usage() {
  sed -n '2,15p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'
}

for arg in "$@"; do
  case "$arg" in
    --shared) MODE=shared ;;
    --static) MODE=static ;;
    --run) RUN=1 ;;
    --test) TEST=1 ;;
    --debug) BUILD_TYPE=debug ;;
    --release) BUILD_TYPE=release ;;
    -h|--help) usage; exit 0 ;;
    *) echo "build.sh: unknown option: $arg" >&2; usage >&2; exit 2 ;;
  esac
done

RAVEN_DIR=${RAVEN_DIR:-"$HERE/../../../Raven"}
RAVEN_DIR=$(cd -- "$RAVEN_DIR" && pwd)

if [[ "$MODE" == shared ]]; then
  LIB_DIR=${RAVEN_LIB_DIR:-"$RAVEN_DIR/build-shared"}
  if [[ ! -e "$LIB_DIR/libraven.so" ]]; then
    echo "build.sh: no libraven.so in $LIB_DIR" >&2
    echo "          build Raven with -DRAVEN_BUILD_SHARED=ON, or set RAVEN_LIB_DIR." >&2
    exit 1
  fi
  # Link against libraven.so normally (not -d:ravenDynlib): ldd shows it,
  # and the rpath added by config.nims finds it at run time.
  NIM_MODE=()
  LINK_FLAGS=()
else
  LIB_DIR=${RAVEN_LIB_DIR:-"$RAVEN_DIR/build"}
  if [[ ! -e "$LIB_DIR/libraven.a" ]]; then
    echo "build.sh: no libraven.a in $LIB_DIR" >&2
    echo "          build Raven as a static library, or set RAVEN_LIB_DIR." >&2
    exit 1
  fi
  NIM_MODE=()
  # A static archive does not carry its dependencies.
  LINK_FLAGS=(--passL:-lX11 --passL:-lm --passL:-ldl)
fi

export RAVEN_DIR
export RAVEN_LIB_DIR="$LIB_DIR"

NIM_FLAGS=(-d:"$BUILD_TYPE" --out:"$HERE/widget_factory")
echo "build.sh: $MODE build, Raven in $LIB_DIR"
nim c "${NIM_FLAGS[@]}" "${NIM_MODE[@]}" "${LINK_FLAGS[@]}" "$HERE/widget_factory.nim"

if (( TEST )); then
  "$HERE/widget_factory" --test
elif (( RUN )); then
  "$HERE/widget_factory"
fi
