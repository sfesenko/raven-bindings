#!/usr/bin/env bash
# Run the calculator sample with LuaJIT.
#
#   ./run.sh            open the window (Lua version)
#   ./run.sh --fennel   open the window (Fennel version)
#   ./run.sh --test     headless arithmetic checks and Fennel compile check
#
# Environment:
#   RAVEN_DIR       Raven checkout (default: ../../../Raven)
#   RAVEN_LIBRARY   libraven.so to load
set -euo pipefail

HERE=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
RAVEN_DIR=${RAVEN_DIR:-"$HERE/../../../Raven"}
RAVEN_DIR=$(cd -- "$RAVEN_DIR" && pwd)

if [[ -z "${RAVEN_LIBRARY:-}" ]]; then
  case "$(uname -s)" in
    Linux) RAVEN_LIBRARY="$RAVEN_DIR/build-shared/libraven.so" ;;
    Darwin) RAVEN_LIBRARY="$RAVEN_DIR/build-shared/libraven.dylib" ;;
    MINGW*|MSYS*|CYGWIN*)
      RAVEN_LIBRARY=
      for candidate in \
        "$RAVEN_DIR/build-shared/bin/raven.dll" \
        "$RAVEN_DIR/build-shared/raven.dll" \
        "$RAVEN_DIR/build-shared/bin/Release/raven.dll"; do
        if [[ -f "$candidate" ]]; then
          RAVEN_LIBRARY=$candidate
          break
        fi
      done
      RAVEN_LIBRARY=${RAVEN_LIBRARY:-"$RAVEN_DIR/build-shared/bin/raven.dll"}
      ;;
    *) echo "run.sh: set RAVEN_LIBRARY on this platform" >&2; exit 1 ;;
  esac
fi
if [[ ! -e "$RAVEN_LIBRARY" ]]; then
  echo "run.sh: no $RAVEN_LIBRARY" >&2
  echo "        build Raven with -DRAVEN_BUILD_SHARED=ON, or set RAVEN_LIBRARY." >&2
  exit 1
fi

export RAVEN_LIBRARY

cd -- "$HERE"
# Relative paths stay valid for a native Windows LuaJIT as well as POSIX.
export LUA_PATH="./?.lua;../../../bindings/luajit/?.lua;../../../bindings/luajit/?/init.lua;${LUA_PATH:-;;}"
if [[ "${1:-}" == "--test" ]]; then
  fennel --compile calc.fnl >/dev/null
  exec luajit selftest.lua
fi
if [[ "${1:-}" == "--fennel" ]]; then
  exec fennel calc.fnl
fi
exec luajit calc.lua "$@"
