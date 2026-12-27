#!/usr/bin/env bash
# Build pinned LuaJIT and install pinned Fennel into <prefix>/bin.
#
#   scripts/ci/install-luajit-tools.sh <prefix>
#
# The LuaJIT and Fennel commits are pinned here so CI and the benchmark
# workflow use reproducible tools on Linux, macOS and Windows.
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
FENNEL_COMMIT=9af5e47fa7ddea806544d15507412ddc51bd046d
LUAJIT_URL=https://github.com/LuaJIT/LuaJIT.git
FENNEL_URL=https://github.com/bakpakin/Fennel.git

if ! command -v git >/dev/null 2>&1; then
  echo "install-luajit-tools.sh: git is required" >&2
  exit 1
fi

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
    if ! cl_path=$(command -v cl 2>/dev/null); then
      echo "install-luajit-tools.sh: MSVC cl.exe is not on PATH (run setup-msvc-dev first)" >&2
      exit 1
    fi
    if ! command -v cygpath >/dev/null 2>&1; then
      echo "install-luajit-tools.sh: cygpath is required on Windows" >&2
      exit 1
    fi
    # Git's /usr/bin/link.exe shadows MSVC's link.exe when Git Bash starts
    # cmd.exe. Put the MSVC tool directory first for the batch file.
    cl_dir=$(cd -- "$(dirname -- "$cl_path")" && pwd)
    (
      cd "$src/src"
      PATH="$cl_dir:$PATH" cmd //c msvcbuild.bat
    )
    cp "$src/src/luajit.exe" "$src/src/lua51.dll" "$PREFIX/bin/"
    LUAJIT="$PREFIX/bin/luajit.exe"
    ;;
  Darwin)
    # LuaJIT's Makefile requires an explicit deployment target on macOS.
    export MACOSX_DEPLOYMENT_TARGET="${MACOSX_DEPLOYMENT_TARGET:-11.0}"
    jobs=$(getconf _NPROCESSORS_ONLN 2>/dev/null || echo 2)
    jobs=${jobs:-2}
    make -C "$src" -j"$jobs"
    cp "$src/src/luajit" "$PREFIX/bin/luajit"
    LUAJIT="$PREFIX/bin/luajit"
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

fennel_src="$tmp/fennel"
mkdir -p "$fennel_src"
git -C "$fennel_src" init -q
git -C "$fennel_src" remote add origin "$FENNEL_URL"
git -C "$fennel_src" -c core.autocrlf=false fetch --depth 1 origin "$FENNEL_COMMIT"
git -C "$fennel_src" -c core.autocrlf=false checkout -q --detach FETCH_HEAD
(
  cd "$fennel_src"
  FENNEL_PATH='src/?.fnl' "$LUAJIT" bootstrap/aot.lua src/fennel/macros.fnl --macro > bootstrap/macros.lua
  FENNEL_PATH='src/?.fnl' "$LUAJIT" bootstrap/aot.lua src/fennel/match.fnl --macro > bootstrap/match.lua
  FENNEL_PATH='src/?.fnl' "$LUAJIT" bootstrap/aot.lua src/fennel/view.fnl > bootstrap/view.lua
  {
    printf '%s\n' '#!/usr/bin/env luajit'
    printf '%s\n' '-- SPDX-License-Identifier: MIT'
    printf '%s\n' '-- SPDX-FileCopyrightText: Calvin Rose and contributors'
    FENNEL_PATH='src/?.fnl' "$LUAJIT" bootstrap/aot.lua src/launcher.fnl --require-as-include
  } > "$PREFIX/bin/fennel"
)
chmod +x "$PREFIX/bin/fennel"
PATH="$PREFIX/bin:$PATH" "$PREFIX/bin/fennel" --version
echo "install-luajit-tools: LuaJIT $("$LUAJIT" -v 2>&1 | head -1) and Fennel $FENNEL_VERSION -> $PREFIX/bin"
