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

RAVEN_LIBRARY=${RAVEN_LIBRARY:-"$RAVEN_DIR/build-shared/libraven.so"}
if [[ ! -e "$RAVEN_LIBRARY" ]]; then
  echo "run.sh: no $RAVEN_LIBRARY" >&2
  echo "        build Raven with -DRAVEN_BUILD_SHARED=ON, or set RAVEN_LIBRARY." >&2
  exit 1
fi

export RAVEN_LIBRARY
export LUA_PATH="$HERE/?.lua;$HERE/../../../bindings/luajit/?.lua;$HERE/../../../bindings/luajit/?/init.lua;${LUA_PATH:-;;}"

cd -- "$HERE"
if [[ "${1:-}" == "--test" ]]; then
  fennel --compile calc.fnl >/dev/null
  exec luajit selftest.lua
fi
if [[ "${1:-}" == "--fennel" ]]; then
  exec fennel calc.fnl
fi
exec luajit calc.lua "$@"
