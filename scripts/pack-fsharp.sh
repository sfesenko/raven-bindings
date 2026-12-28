#!/usr/bin/env bash
# Build Raven.FSharp.nupkg with the native libraries that are available.
#
#   ./pack-fsharp.sh --prefixes <dir> [--output <dir>]
#
# <dir> holds Raven install prefixes for any non-empty subset of:
#   linux-x64/raven-shared/lib/libraven.so
#   linux-x64/raven-static/lib/libraven.a
#   osx-arm64/raven-shared/lib/libraven.dylib
#   osx-arm64/raven-static/lib/libraven.a
#   win-x64/raven-shared/bin/raven.dll
#   win-x64/raven-static/msvc/lib/raven.lib
#
# Every present platform must have both its shared and static library; absent
# platforms are omitted from the package.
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
  sed -n '2,19p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'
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
  mkdir -p "$(dirname -- "$dest")"
  # -L: the shared-library install prefixes use version symlinks on Unix.
  cp -L -- "$src" "$dest"
  chmod 644 -- "$dest"
}

set_rid_layout() {
  case "$1" in
    linux-x64)
      SHARED_SRC=raven-shared/lib/libraven.so
      STATIC_SRC=raven-static/lib/libraven.a
      SHARED_NAME=libraven.so
      STATIC_NAME=libraven.a
      ;;
    osx-arm64)
      SHARED_SRC=raven-shared/lib/libraven.dylib
      STATIC_SRC=raven-static/lib/libraven.a
      SHARED_NAME=libraven.dylib
      STATIC_NAME=libraven.a
      ;;
    win-x64)
      SHARED_SRC=raven-shared/bin/raven.dll
      STATIC_SRC=raven-static/msvc/lib/raven.lib
      SHARED_NAME=raven.dll
      STATIC_NAME=raven.lib
      ;;
    *)
      echo "pack-fsharp.sh: unknown RID: $1" >&2
      exit 1
      ;;
  esac
}

staged_rids=()
for rid in linux-x64 osx-arm64 win-x64; do
  if [[ ! -d "$PREFIXES/$rid" ]]; then
    continue
  fi
  set_rid_layout "$rid"
  shared_src="$PREFIXES/$rid/$SHARED_SRC"
  static_src="$PREFIXES/$rid/$STATIC_SRC"
  if [[ ! -f "$shared_src" || ! -f "$static_src" ]]; then
    echo "pack-fsharp.sh: incomplete prefix for $rid: expected $shared_src and $static_src" >&2
    exit 1
  fi
  copy_lib "$shared_src" "$STAGE_SHARED/$rid/$SHARED_NAME"
  copy_lib "$static_src" "$STAGE_STATIC/$rid/$STATIC_NAME"
  staged_rids+=("$rid")
done

if ((${#staged_rids[@]} == 0)); then
  echo "pack-fsharp.sh: no Raven prefixes found in $PREFIXES" >&2
  exit 1
fi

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

python3 - "$package" "${staged_rids[@]}" <<'PY'
import sys
import zipfile

rid_files = {
    "linux-x64": ("libraven.so", "libraven.a"),
    "osx-arm64": ("libraven.dylib", "libraven.a"),
    "win-x64": ("raven.dll", "raven.lib"),
}

expected = {
    "buildTransitive/Raven.FSharp.targets",
    "Raven.FSharp.Static.targets",
}
for rid in sys.argv[2:]:
    shared, static = rid_files[rid]
    expected.add(f"shared/{rid}/{shared}")
    expected.add(f"static/{rid}/{static}")

with zipfile.ZipFile(sys.argv[1]) as package:
    names = set(package.namelist())
missing = sorted(expected - names)
if missing:
    print(f"pack-fsharp.sh: package is missing: {', '.join(missing)}", file=sys.stderr)
    raise SystemExit(1)
PY

echo "pack-fsharp: $package"
