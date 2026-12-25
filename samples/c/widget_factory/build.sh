#!/usr/bin/env bash
# Build the direct C widget-factory benchmark.
#
#   ./build.sh
#   ./widget_factory --test
#   ./widget_factory --bench
#
# Environment:
#   RAVEN_DIR       Raven checkout (default: ../../../Raven)
#   RAVEN_LIBRARY   shared Raven library (default: $RAVEN_DIR/build-shared)
#   RAVEN_LIB_DIR   folder holding the link/import library (default: library folder)
#   CC              C compiler (default: cc)
set -euo pipefail

HERE=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
RAVEN_DIR=${RAVEN_DIR:-"$HERE/../../../Raven"}
RAVEN_DIR=$(cd -- "$RAVEN_DIR" && pwd)
CC=${CC:-cc}

if ! command -v "$CC" >/dev/null 2>&1 && command -v gcc >/dev/null 2>&1; then
  CC=gcc
fi

find_in_dir() {
  local dir=$1 rel
  shift
  for rel in "$@"; do
    if [[ -f "$dir/$rel" ]]; then
      printf '%s\n' "$dir/$rel"
      return 0
    fi
  done
  return 1
}

if [[ -z "${RAVEN_LIBRARY:-}" ]]; then
  case "$(uname -s)" in
    Linux) RAVEN_LIBRARY="$RAVEN_DIR/build-shared/libraven.so" ;;
    Darwin) RAVEN_LIBRARY="$RAVEN_DIR/build-shared/libraven.dylib" ;;
    MINGW*|MSYS*|CYGWIN*)
      RAVEN_LIBRARY=$(find_in_dir "$RAVEN_DIR/build-shared" \
        bin/raven.dll raven.dll bin/Release/raven.dll || true)
      RAVEN_LIBRARY=${RAVEN_LIBRARY:-"$RAVEN_DIR/build-shared/bin/raven.dll"}
      ;;
    *) echo "build.sh: set RAVEN_LIBRARY on this platform" >&2; exit 1 ;;
  esac
fi

if [[ ! -f "$RAVEN_LIBRARY" ]]; then
  echo "build.sh: no $RAVEN_LIBRARY; build Raven with -DRAVEN_BUILD_SHARED=ON" >&2
  exit 1
fi

has_import_lib() {
  local dir=$1
  [[ -e "$dir/libraven.dll.a" || -e "$dir/raven.lib" || -e "$dir/libraven.a" \
     || -e "$dir/libraven.so" || -e "$dir/libraven.dylib" ]]
}

if [[ -n "${RAVEN_LIB_DIR:-}" ]]; then
  LIB_DIR=$(cd -- "$RAVEN_LIB_DIR" && pwd)
else
  LIB_DIR=$(cd -- "$(dirname -- "$RAVEN_LIBRARY")" && pwd)
  if ! has_import_lib "$LIB_DIR"; then
    for candidate in "$LIB_DIR/../lib" "$LIB_DIR/.."; do
      if [[ -d "$candidate" ]] && has_import_lib "$candidate"; then
        LIB_DIR=$(cd -- "$candidate" && pwd)
        break
      fi
    done
  fi
fi

CFLAGS=(-O2 -std=c11 -Wall -Wextra -Wpedantic -I "$RAVEN_DIR/include")
LDFLAGS=(-L "$LIB_DIR" -lraven)
EXTRA_LIBS=(-lm)
case "$(uname -s)" in
  MINGW*|MSYS*|CYGWIN*)
    CFLAGS+=(-DRAVEN_USE_DLL)
    ;;
  Linux)
    LDFLAGS+=(-Wl,-rpath,"$LIB_DIR")
    EXTRA_LIBS+=(-ldl)
    ;;
  *)
    LDFLAGS+=(-Wl,-rpath,"$LIB_DIR")
    ;;
esac

OUT="$HERE/widget_factory"
case "$(uname -s)" in
  MINGW*|MSYS*|CYGWIN*) OUT="$OUT.exe" ;;
esac
"$CC" "${CFLAGS[@]}" "$HERE/widget_factory.c" "${LDFLAGS[@]}" "${EXTRA_LIBS[@]}" -o "$OUT"

case "$(uname -s)" in
  MINGW*|MSYS*|CYGWIN*)
    # The executable is linked against the import library; keep the DLL next
    # to it so standalone runs and --test work without changing PATH.
    cp -- "$RAVEN_LIBRARY" "$HERE/raven.dll"
    ;;
esac
