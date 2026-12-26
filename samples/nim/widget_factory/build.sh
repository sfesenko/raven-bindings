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

native_path() {
  local path=$1
  case "$(uname -s)" in
    MINGW*|MSYS*|CYGWIN*)
      if command -v cygpath >/dev/null 2>&1; then
        cygpath -m "$path"
      else
        printf '%s\n' "$path"
      fi
      ;;
    *) printf '%s\n' "$path" ;;
  esac
}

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

EXE=widget_factory
case "$(uname -s)" in
  MINGW*|MSYS*|CYGWIN*) EXE=widget_factory.exe ;;
esac

if [[ "$MODE" == shared ]]; then
  if [[ -n "${RAVEN_LIB_DIR:-}" ]]; then
    LIB_DIR=$RAVEN_LIB_DIR
  elif [[ -n "${RAVEN_LIBRARY:-}" ]]; then
    raw_lib_dir=$(cd -- "$(dirname -- "$RAVEN_LIBRARY")" && pwd)
    LIB_DIR=$raw_lib_dir
    for candidate in "$raw_lib_dir" "$raw_lib_dir/../lib" "$raw_lib_dir/.."; do
      if [[ -e "$candidate/libraven.dll.a" || -e "$candidate/raven.lib" \
            || -e "$candidate/libraven.a" || -e "$candidate/libraven.so" \
            || -e "$candidate/libraven.dylib" ]]; then
        LIB_DIR=$(cd -- "$candidate" && pwd)
        break
      fi
    done
  else
    LIB_DIR="$RAVEN_DIR/build-shared"
  fi
  if [[ -n "${RAVEN_LIBRARY:-}" ]]; then
    if [[ ! -f "$RAVEN_LIBRARY" ]]; then
      echo "build.sh: no shared Raven library at $RAVEN_LIBRARY" >&2
      exit 1
    fi
  else
    case "$(uname -s)" in
      Linux)
        [[ -e "$LIB_DIR/libraven.so" ]] || {
          echo "build.sh: no libraven.so in $LIB_DIR" >&2
          echo "          build Raven with -DRAVEN_BUILD_SHARED=ON, or set RAVEN_LIB_DIR." >&2
          exit 1
        }
        ;;
      Darwin)
        [[ -e "$LIB_DIR/libraven.dylib" ]] || {
          echo "build.sh: no libraven.dylib in $LIB_DIR" >&2
          echo "          build Raven with -DRAVEN_BUILD_SHARED=ON, or set RAVEN_LIB_DIR." >&2
          exit 1
        }
        ;;
      MINGW*|MSYS*|CYGWIN*)
        [[ -e "$LIB_DIR/libraven.dll.a" || -e "$LIB_DIR/raven.lib" || -e "$LIB_DIR/libraven.a" ]] || {
          echo "build.sh: no raven import library in $LIB_DIR" >&2
          echo "          build Raven with -DRAVEN_BUILD_SHARED=ON, or set RAVEN_LIB_DIR." >&2
          exit 1
        }
        ;;
      *)
        echo "build.sh: set RAVEN_LIBRARY/RAVEN_LIB_DIR on this platform" >&2
        exit 1
        ;;
    esac
  fi
  # Link against libraven normally (not -d:ravenDynlib): ldd shows it,
  # and the rpath added by config.nims finds it at run time.
  LINK_FLAGS=()
else
  LIB_DIR=${RAVEN_LIB_DIR:-"$RAVEN_DIR/build"}
  if [[ ! -e "$LIB_DIR/libraven.a" ]]; then
    echo "build.sh: no libraven.a in $LIB_DIR" >&2
    echo "          build Raven as a static library, or set RAVEN_LIB_DIR." >&2
    exit 1
  fi
  # A static archive does not carry its dependencies.
  case "$(uname -s)" in
    Linux)
      LINK_FLAGS=(--passL:-lX11 --passL:-lm --passL:-ldl --passL:-lpthread)
      ;;
    Darwin)
      LINK_FLAGS=(
        --passL:-framework --passL:AppKit
        --passL:-framework --passL:QuartzCore
        --passL:-framework --passL:Metal
        --passL:-framework --passL:UserNotifications
        --passL:-framework --passL:Foundation
        --passL:-framework --passL:CoreFoundation
        --passL:-lobjc
      )
      ;;
    MINGW*|MSYS*|CYGWIN*)
      LINK_FLAGS=(
        --passL:-lwinhttp
        --passL:-luser32
        --passL:-lgdi32
        --passL:-lshell32
        --passL:-lcomdlg32
        --passL:-lole32
        --passL:-loleaut32
        --passL:-luuid
        --passL:-ladvapi32
      )
      ;;
    *)
      echo "build.sh: set static link dependencies on this platform" >&2
      exit 1
      ;;
  esac
fi

export RAVEN_DIR="$(native_path "$RAVEN_DIR")"
export RAVEN_LIB_DIR="$(native_path "$LIB_DIR")"
NATIVE_HERE="$(native_path "$HERE")"

NIM_FLAGS=(-d:"$BUILD_TYPE" --out:"$NATIVE_HERE/$EXE")
echo "build.sh: $MODE build, Raven in $LIB_DIR"
if [[ "$MODE" == shared ]]; then
  nim c "${NIM_FLAGS[@]}" "$NATIVE_HERE/widget_factory.nim"
else
  nim c "${NIM_FLAGS[@]}" "${LINK_FLAGS[@]}" "$NATIVE_HERE/widget_factory.nim"
fi

case "$(uname -s)" in
  MINGW*|MSYS*|CYGWIN*)
    # Keep the DLL beside the executable for standalone runs and --test.
    DLL=${RAVEN_LIBRARY:-}
    if [[ -z "$DLL" ]]; then
      for candidate in \
        "$LIB_DIR/bin/raven.dll" \
        "$LIB_DIR/raven.dll" \
        "$LIB_DIR/../bin/raven.dll" \
        "$RAVEN_DIR/build-shared/bin/raven.dll"; do
        if [[ -f "$candidate" ]]; then
          DLL=$candidate
          break
        fi
      done
    fi
    if [[ -n "$DLL" && -f "$DLL" ]]; then
      cp -- "$DLL" "$HERE/raven.dll"
    fi
    ;;
esac

if (( TEST )); then
  "$HERE/$EXE" --test
elif (( RUN )); then
  "$HERE/$EXE"
fi
