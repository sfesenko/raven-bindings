#!/usr/bin/env bash
# Build pinned LuaJIT and install pinned Fennel into <prefix>/bin.
#
#   scripts/ci/install-luajit-tools.sh <prefix>
#
# The LuaJIT commit and Fennel release/checksum are pinned here so CI and the
# benchmark workflow use reproducible tools on Linux, macOS and Windows.
set -euo pipefail

if [[ $# -ne 1 ]]; then
  echo "usage: install-luajit-tools.sh <prefix>" >&2
  exit 2
fi

PREFIX=$1
case "$(uname -s)" in
  MINGW*|MSYS*|CYGWIN*)
    if command -v cygpath >/dev/null 2>&1; then
      PREFIX=$(cygpath -u "$PREFIX")
    fi
    ;;
esac
LUAJIT_COMMIT=b82d612fe6d4d9901e63cb9fb9d7ddd201b03180
FENNEL_VERSION=1.6.1
FENNEL_SHA256=8d0c1e838c5604b42151ea8696a41251bebacf299273c3c5b3c99c0c5ad7d6d7
LUAJIT_URL=https://github.com/LuaJIT/LuaJIT.git
FENNEL_URL="https://fennel-lang.org/downloads/fennel-${FENNEL_VERSION}"

for tool in git curl; do
  if ! command -v "$tool" >/dev/null 2>&1; then
    echo "install-luajit-tools.sh: $tool is required" >&2
    exit 1
  fi
done

mkdir -p "$PREFIX/bin"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
src="$tmp/luajit"
mkdir -p "$src"
git -C "$src" init -q
git -C "$src" remote add origin "$LUAJIT_URL"
git -C "$src" -c core.autocrlf=false fetch --depth 1 origin "$LUAJIT_COMMIT"
git -C "$src" -c core.autocrlf=false checkout -q --detach FETCH_HEAD

case "$(uname -s)" in
  MINGW*|MSYS*|CYGWIN*)
    if ! command -v cl >/dev/null 2>&1; then
      echo "install-luajit-tools.sh: MSVC cl.exe is not on PATH (run msvc-dev-cmd first)" >&2
      exit 1
    fi
    if ! command -v cygpath >/dev/null 2>&1; then
      echo "install-luajit-tools.sh: cygpath is required on Windows" >&2
      exit 1
    fi
    src_win=$(cygpath -w "$src/src")
    cmd //c "cd /d \"$src_win\" && msvcbuild.bat"
    cp "$src/src/luajit.exe" "$src/src/lua51.dll" "$PREFIX/bin/"
    LUAJIT="$PREFIX/bin/luajit.exe"
    ;;
  *)
    jobs=$(getconf _NPROCESSORS_ONLN 2>/dev/null || echo 2)
    jobs=${jobs:-2}
    make -C "$src" -j"$jobs"
    cp "$src/src/luajit" "$PREFIX/bin/luajit"
    LUAJIT="$PREFIX/bin/luajit"
    ;;
esac

"$LUAJIT" -v

curl -fsSL --retry 3 "$FENNEL_URL" -o "$tmp/fennel"
if command -v sha256sum >/dev/null 2>&1; then
  printf '%s  %s\n' "$FENNEL_SHA256" "$tmp/fennel" | sha256sum -c -
elif command -v shasum >/dev/null 2>&1; then
  printf '%s  %s\n' "$FENNEL_SHA256" "$tmp/fennel" | shasum -a 256 -c -
else
  echo "install-luajit-tools.sh: no sha256sum or shasum available" >&2
  exit 1
fi

{
  printf '%s\n' '#!/usr/bin/env luajit'
  tail -n +2 "$tmp/fennel"
} > "$PREFIX/bin/fennel"
chmod +x "$PREFIX/bin/fennel"
PATH="$PREFIX/bin:$PATH" "$PREFIX/bin/fennel" --version
echo "install-luajit-tools: LuaJIT $("$LUAJIT" -v 2>&1 | head -1) and Fennel $FENNEL_VERSION -> $PREFIX/bin"
