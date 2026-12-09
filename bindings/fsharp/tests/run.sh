#!/usr/bin/env bash
# Run the headless F# binding tests.
#
# Environment:
#   RAVEN_DIR       Raven checkout (default: ../../../Raven)
#   RAVEN_LIB_DIR   folder containing the shared library (default: build-shared)
#   RAVEN_LIBRARY   exact shared-library path, overriding RAVEN_LIB_DIR
set -euo pipefail

HERE=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
RAVEN_DIR=${RAVEN_DIR:-"$HERE/../../../Raven"}
RAVEN_LIB_DIR=${RAVEN_LIB_DIR:-"$RAVEN_DIR/build-shared"}

if [[ -n "${RAVEN_LIBRARY:-}" ]]; then
  LIBRARY=$RAVEN_LIBRARY
else
  case "$(uname -s)" in
    Linux) LIBRARY="$RAVEN_LIB_DIR/libraven.so" ;;
    Darwin) LIBRARY="$RAVEN_LIB_DIR/libraven.dylib" ;;
    MINGW*|MSYS*|CYGWIN*) LIBRARY="$RAVEN_LIB_DIR/raven.dll" ;;
    *) echo "run.sh: set RAVEN_LIBRARY on this platform" >&2; exit 1 ;;
  esac
fi

if [[ ! -f "$LIBRARY" ]]; then
  echo "run.sh: no shared Raven library at $LIBRARY" >&2
  echo "        build Raven with -DRAVEN_BUILD_SHARED=ON, or set RAVEN_LIBRARY." >&2
  exit 1
fi

export RAVEN_LIBRARY="$LIBRARY"
export DOTNET_ROLL_FORWARD=${DOTNET_ROLL_FORWARD:-Major}
exec dotnet run --project "$HERE/Raven.FSharp.Tests.fsproj" -c Release --nologo "$@"
