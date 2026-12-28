#!/usr/bin/env bash
# Build Raven.FSharp.nupkg with the per-platform native libraries.
#
#   ./pack-fsharp.sh --prefixes <dir> [--output <dir>]
#
# <dir> holds the Raven install prefixes from the build matrix:
#   linux-x64/raven-shared/lib/libraven.so
#   linux-x64/raven-static/lib/libraven.a
#   osx-arm64/raven-shared/lib/libraven.dylib
#   osx-arm64/raven-static/lib/libraven.a
#   win-x64/raven-shared/bin/raven.dll
#   win-x64/raven-static/msvc/lib/raven.lib
#
# Shared libraries go to shared/<rid>/ (copied beside the app by
# buildTransitive/Raven.FSharp.targets; JIT builds). Static archives go to
# static/<rid>/ (used by the same targets for Native AOT with RavenStatic=true).
set -euo pipefail

ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
FSPROJ_DIR="$ROOT/bindings/fsharp"
PREFIXES="$ROOT/.ci/prefixes"
OUTPUT="$FSPROJ_DIR/bin/Release"

usage() {
  sed -n '2,16p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'
}

while (($#)); do
  case "$1" in
    --prefixes)
      [[ $# -ge 2 ]] || { usage >&2; exit 2; }
      PREFIXES=$2
      shift
      ;;
    --prefixes=*) PREFIXES=${1#--prefixes=} ;;
    --output)
      [[ $# -ge 2 ]] || { usage >&2; exit 2; }
      OUTPUT=$2
      shift
      ;;
    --output=*) OUTPUT=${1#--output=} ;;
    -h|--help) usage; exit 0 ;;
    *) echo "pack-fsharp.sh: unknown option: $1" >&2; usage >&2; exit 2 ;;
  esac
  shift
done

if [[ ! -d "$PREFIXES" ]]; then
  echo "pack-fsharp.sh: missing prefixes directory: $PREFIXES" >&2
  exit 1
fi
for tool in dotnet python3; do
  if ! command -v "$tool" >/dev/null 2>&1; then
    echo "pack-fsharp.sh: $tool is required" >&2
    exit 1
  fi
done

VERSION=$(sed -n 's:.*<Version>\(.*\)</Version>.*:\1:p' "$FSPROJ_DIR/Raven.FSharp.fsproj" | head -n 1)
if [[ -z "$VERSION" ]]; then
  echo "pack-fsharp.sh: cannot read <Version> from Raven.FSharp.fsproj" >&2
  exit 1
fi

PREFIXES=$(cd -- "$PREFIXES" && pwd)
mkdir -p "$OUTPUT"
OUTPUT=$(cd -- "$OUTPUT" && pwd)

STAGE_SHARED="$FSPROJ_DIR/shared"
STAGE_STATIC="$FSPROJ_DIR/static"
cleanup() {
  rm -rf -- "$STAGE_SHARED" "$STAGE_STATIC"
}
trap cleanup EXIT
cleanup

copy_lib() {
  local src=$1 dest=$2
  if [[ ! -f "$src" ]]; then
    echo "pack-fsharp.sh: missing native library: $src" >&2
    exit 1
  fi
  mkdir -p "$(dirname -- "$dest")"
  # -L: the shared-library install prefixes use version symlinks on Unix.
  cp -L -- "$src" "$dest"
  chmod 644 -- "$dest"
}

copy_lib "$PREFIXES/linux-x64/raven-shared/lib/libraven.so" \
  "$STAGE_SHARED/linux-x64/libraven.so"
copy_lib "$PREFIXES/linux-x64/raven-static/lib/libraven.a" \
  "$STAGE_STATIC/linux-x64/libraven.a"
copy_lib "$PREFIXES/osx-arm64/raven-shared/lib/libraven.dylib" \
  "$STAGE_SHARED/osx-arm64/libraven.dylib"
copy_lib "$PREFIXES/osx-arm64/raven-static/lib/libraven.a" \
  "$STAGE_STATIC/osx-arm64/libraven.a"
copy_lib "$PREFIXES/win-x64/raven-shared/bin/raven.dll" \
  "$STAGE_SHARED/win-x64/raven.dll"
copy_lib "$PREFIXES/win-x64/raven-static/msvc/lib/raven.lib" \
  "$STAGE_STATIC/win-x64/raven.lib"

package="$OUTPUT/Raven.FSharp.$VERSION.nupkg"
rm -f -- "$package"
dotnet pack "$FSPROJ_DIR/Raven.FSharp.fsproj" \
  --configuration Release \
  --output "$OUTPUT" \
  --nologo

if [[ ! -f "$package" ]]; then
  echo "pack-fsharp.sh: expected package not found: $package" >&2
  exit 1
fi

python3 - "$package" <<'PY'
import sys
import zipfile

expected = {
    "buildTransitive/Raven.FSharp.targets",
    "Raven.FSharp.Static.targets",
    "shared/linux-x64/libraven.so",
    "shared/osx-arm64/libraven.dylib",
    "shared/win-x64/raven.dll",
    "static/linux-x64/libraven.a",
    "static/osx-arm64/libraven.a",
    "static/win-x64/raven.lib",
}
with zipfile.ZipFile(sys.argv[1]) as package:
    names = set(package.namelist())
missing = sorted(expected - names)
if missing:
    print(f"pack-fsharp.sh: package is missing: {', '.join(missing)}", file=sys.stderr)
    raise SystemExit(1)
PY

echo "pack-fsharp: $package"
