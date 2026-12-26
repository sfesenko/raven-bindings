#!/usr/bin/env bash
# Build Raven and install the shared and/or static library into a prefix.
#
#   ./build-raven.sh [shared|static|both|static-msvc] [prefix]
#
# Defaults: both, <repo>/.ci. Initializes the Raven submodule when it is not
# checked out. `static-msvc` builds the MSVC /MT static archive for Native AOT
# under <prefix>/raven-static/msvc (Windows only).
set -euo pipefail

ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
RAVEN="$ROOT/Raven"
TARGET=${1:-both}
PREFIX=${2:-"$ROOT/.ci"}

case "$TARGET" in
  shared|static|both|static-msvc) ;;
  *) echo "build-raven.sh: expected shared, static, both or static-msvc" >&2; exit 2 ;;
esac

if [[ ! -f "$RAVEN/CMakeLists.txt" ]]; then
  git -C "$ROOT" submodule update --init --recursive Raven
fi

cmake_base=(
  -DCMAKE_BUILD_TYPE=Release
  -DRAVEN_BUILD_EXAMPLES=OFF
  -DRAVEN_BUILD_TESTS=OFF
  -DRAVEN_BUILD_TOOLS=OFF
)

build_shared() {
  cmake -S "$RAVEN" -B "$RAVEN/build-shared" \
    "${cmake_base[@]}" \
    -DRAVEN_BUILD_SHARED=ON
  cmake --build "$RAVEN/build-shared" --config Release --parallel
  rm -rf "$PREFIX/raven-shared"
  cmake --install "$RAVEN/build-shared" --prefix "$PREFIX/raven-shared" >/dev/null
  rm -rf "$PREFIX/raven-shared/share"
  echo "build-raven: shared -> $PREFIX/raven-shared"
}

build_static() {
  cmake -S "$RAVEN" -B "$RAVEN/build" \
    "${cmake_base[@]}" \
    -DRAVEN_BUILD_SHARED=OFF
  cmake --build "$RAVEN/build" --config Release --parallel
  rm -rf "$PREFIX/raven-static"
  cmake --install "$RAVEN/build" --prefix "$PREFIX/raven-static" >/dev/null
  rm -rf "$PREFIX/raven-static/share"
  echo "build-raven: static -> $PREFIX/raven-static"
}

build_static_msvc() {
  cmake -S "$RAVEN" -B "$RAVEN/build-static-msvc" \
    "${cmake_base[@]}" \
    -DRAVEN_BUILD_SHARED=OFF \
    -DRAVEN_MSVC_STATIC_RUNTIME=ON \
    -DCMAKE_C_COMPILER=cl
  cmake --build "$RAVEN/build-static-msvc" --config Release --parallel
  rm -rf "$PREFIX/raven-static/msvc"
  cmake --install "$RAVEN/build-static-msvc" --prefix "$PREFIX/raven-static/msvc" >/dev/null
  rm -rf "$PREFIX/raven-static/msvc/share"
  echo "build-raven: static-msvc -> $PREFIX/raven-static/msvc"
}

case "$TARGET" in
  shared) build_shared ;;
  static) build_static ;;
  both)
    build_shared
    build_static
    ;;
  static-msvc) build_static_msvc ;;
esac
