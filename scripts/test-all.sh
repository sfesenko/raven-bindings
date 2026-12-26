#!/usr/bin/env bash
# Run the binding and sample test suites.
#
#   ./test-all.sh                  all suites, dynamic builds
#   ./test-all.sh --full           all suites, including static builds
#   ./test-all.sh --suite fsharp   one suite (comma-separated names accepted)
#
# Suites: bindgen, fsharp, ocaml, luajit, c-nim.
#
# Raven is built once into .ci/raven-shared and .ci/raven-static unless
# RAVEN_SHARED_PREFIX / RAVEN_STATIC_PREFIX point at existing installs.
set -euo pipefail
ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
RAVEN="$ROOT/Raven"
FULL=0
SUITES=()

usage() {
  sed -n '2,11p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'
}

while (($#)); do
  case "$1" in
    --full) FULL=1 ;;
    --suite)
      [[ $# -ge 2 ]] || { usage >&2; exit 2; }
      IFS=',' read -r -a requested <<< "$2"
      SUITES+=("${requested[@]}")
      shift
      ;;
    --suite=*)
      IFS=',' read -r -a requested <<< "${1#--suite=}"
      SUITES+=("${requested[@]}")
      ;;
    -h|--help) usage; exit 0 ;;
    *) echo "test-all.sh: unknown option: $1" >&2; usage >&2; exit 2 ;;
  esac
  shift
done

if ((${#SUITES[@]} == 0)); then
  SUITES=(bindgen fsharp ocaml luajit c-nim)
fi

for suite in "${SUITES[@]}"; do
  case "$suite" in
    bindgen|fsharp|ocaml|luajit|c-nim) ;;
    *) echo "test-all.sh: unknown suite: $suite" >&2; exit 2 ;;
  esac
done

has_suite() {
  local wanted
  for wanted in "${SUITES[@]}"; do
    [[ "$wanted" == "$1" ]] && return 0
  done
  return 1
}

is_windows() {
  case "$(uname -s)" in
    MINGW*|MSYS*|CYGWIN*) return 0 ;;
    *) return 1 ;;
  esac
}

to_posix_path() {
  local path=$1
  if is_windows && command -v cygpath >/dev/null 2>&1; then
    cygpath -u "$path"
  else
    printf '%s\n' "$path"
  fi
}

to_native_path() {
  local path=$1
  if is_windows && command -v cygpath >/dev/null 2>&1; then
    cygpath -m "$path"
  else
    printf '%s\n' "$path"
  fi
}

path_list_sep() {
  if is_windows; then printf ';'; else printf ':'; fi
}

prefer_msys2_toolchain() {
  if is_windows && [[ -d /c/msys64/mingw64/bin ]]; then
    export PATH="/c/msys64/mingw64/bin:$PATH"
  fi
}

find_shared_library() {
  local root=$1 rel
  for rel in \
    lib/libraven.so \
    lib/libraven.dylib \
    bin/raven.dll \
    lib/raven.dll \
    libraven.so \
    libraven.dylib \
    raven.dll \
    bin/Release/raven.dll; do
    if [[ -f "$root/$rel" ]]; then
      printf '%s\n' "$root/$rel"
      return 0
    fi
  done
  return 1
}

find_static_library() {
  local root=$1 rel
  for rel in lib/libraven.a lib/raven.lib lib/libraven.lib libraven.a raven.lib; do
    if [[ -f "$root/$rel" ]]; then
      printf '%s\n' "$root/$rel"
      return 0
    fi
  done
  return 1
}

need_shared=0
need_static=0
if has_suite luajit || has_suite fsharp || has_suite ocaml || has_suite c-nim; then
  need_shared=1
fi
if ((FULL)) && { has_suite fsharp || has_suite ocaml || has_suite c-nim; }; then
  need_static=1
fi

SHARED_LIB=""
SHARED_INCLUDE_ROOT=""
if ((need_shared)); then
  if [[ -n "${RAVEN_SHARED_PREFIX:-}" ]]; then
    RAVEN_SHARED_PREFIX=$(to_posix_path "$RAVEN_SHARED_PREFIX")
    SHARED_LIB=$(find_shared_library "$RAVEN_SHARED_PREFIX" || true)
    [[ -n "$SHARED_LIB" ]] || {
      echo "test-all.sh: no shared Raven library in $RAVEN_SHARED_PREFIX" >&2
      exit 1
    }
    SHARED_PREFIX=$RAVEN_SHARED_PREFIX
    SHARED_INCLUDE_ROOT="$SHARED_PREFIX"
  elif SHARED_LIB=$(find_shared_library "$RAVEN/build-shared"); then
    SHARED_PREFIX="$RAVEN/build-shared"
    SHARED_INCLUDE_ROOT="$RAVEN"
  else
    "$ROOT/scripts/build-raven.sh" shared "$ROOT/.ci"
    SHARED_PREFIX="$ROOT/.ci/raven-shared"
    SHARED_INCLUDE_ROOT="$SHARED_PREFIX"
    SHARED_LIB=$(find_shared_library "$SHARED_PREFIX")
  fi
  SHARED_LIB=$(cd -- "$(dirname -- "$SHARED_LIB")" && pwd)/$(basename -- "$SHARED_LIB")
  SHARED_LIB_DIR=$(dirname "$SHARED_LIB")
  SHARED_LINK_DIR=$SHARED_LIB_DIR
  if is_windows; then
    # DLLs are loaded from PATH on Windows.
    export PATH="$SHARED_LIB_DIR:$PATH"
    if [[ -d "$SHARED_PREFIX/lib" ]]; then
      for import_lib in \
        "$SHARED_PREFIX/lib/libraven.dll.a" \
        "$SHARED_PREFIX/lib/raven.lib" \
        "$SHARED_PREFIX/lib/libraven.a"; do
        if [[ -e "$import_lib" ]]; then
          SHARED_LINK_DIR=$(cd -- "$SHARED_PREFIX/lib" && pwd)
          break
        fi
      done
    fi
  fi
  export RAVEN_LIBRARY="$(to_native_path "$SHARED_LIB")"
  export RAVEN_LIB_DIR="$(to_native_path "$SHARED_LINK_DIR")"
fi

STATIC_LIB=""
STATIC_LIB_DIR=""
STATIC_PREFIX=""
if ((need_static)); then
  if [[ -n "${RAVEN_STATIC_PREFIX:-}" ]]; then
    RAVEN_STATIC_PREFIX=$(to_posix_path "$RAVEN_STATIC_PREFIX")
    STATIC_LIB=$(find_static_library "$RAVEN_STATIC_PREFIX" || true)
    [[ -n "$STATIC_LIB" ]] || {
      echo "test-all.sh: no static Raven library in $RAVEN_STATIC_PREFIX" >&2
      exit 1
    }
    STATIC_PREFIX=$RAVEN_STATIC_PREFIX
    export RAVEN_STATIC_PREFIX="$(to_native_path "$STATIC_PREFIX")"
  elif STATIC_LIB=$(find_static_library "$RAVEN/build"); then
    STATIC_PREFIX="$RAVEN/build"
    unset RAVEN_STATIC_PREFIX
  else
    "$ROOT/scripts/build-raven.sh" static "$ROOT/.ci"
    STATIC_PREFIX="$ROOT/.ci/raven-static"
    STATIC_LIB=$(find_static_library "$STATIC_PREFIX")
    export RAVEN_STATIC_PREFIX="$(to_native_path "$STATIC_PREFIX")"
  fi
  STATIC_LIB=$(cd -- "$(dirname -- "$STATIC_LIB")" && pwd)/$(basename -- "$STATIC_LIB")
  STATIC_LIB_DIR=$(dirname "$STATIC_LIB")
  export RAVEN_STATIC_LIB="$(to_native_path "$STATIC_LIB")"
fi

run_bindgen() {
  local python=python3
  if ! command -v python3 >/dev/null 2>&1; then
    python=python
  fi
  PYTHONDONTWRITEBYTECODE=1 "$python" "$ROOT/tools/bindgen/bindgen.py" --check
  PYTHONDONTWRITEBYTECODE=1 "$python" -m unittest discover \
    -s "$ROOT/tools/bindgen" -p 'test_*.py'
}

run_fsharp() {
  "$ROOT/bindings/fsharp/tests/run.sh"
  "$ROOT/bindings/fsharp/tools/XmlGen/check.sh"
  "$ROOT/bindings/fsharp-elmish/tests/run.sh"
  "$ROOT/samples/fsharp/widget_factory/run.sh" --test
  "$ROOT/samples/fsharp/counter_elmish/run.sh" --test
  if ((FULL)); then
    "$ROOT/bindings/fsharp/tests/run.sh" --static --test
    "$ROOT/bindings/fsharp-elmish/tests/run.sh" --static --test
    "$ROOT/samples/fsharp/widget_factory/run.sh" --static --test
    "$ROOT/samples/fsharp/counter_elmish/run.sh" --static --test
  fi
}

run_ocaml() {
  (
    cd "$ROOT/bindings/ocaml"
    eval "$(opam env 2>/dev/null || true)"
    prefer_msys2_toolchain
    dune runtest
  )
  "$ROOT/samples/ocaml/widget_factory/build.sh" --test
  "$ROOT/samples/ocaml/custom_widget/build.sh" --test
  if ((FULL)); then
    local ocaml_static_prefix=$STATIC_PREFIX
    if [[ ! -f "$ocaml_static_prefix/lib/pkgconfig/raven.pc" ]]; then
      if [[ -f "$RAVEN/build/libraven.a" || -f "$RAVEN/build/raven.lib" ]]; then
        ocaml_static_prefix="$ROOT/.ci/ocaml-static-prefix"
        rm -rf "$ocaml_static_prefix"
        cmake --install "$RAVEN/build" --prefix "$ocaml_static_prefix" >/dev/null
      else
        echo "test-all.sh: OCaml static tests need lib/pkgconfig/raven.pc in the static Raven prefix" >&2
        exit 1
      fi
    fi
    (
      cd "$ROOT/bindings/ocaml"
      eval "$(opam env 2>/dev/null || true)"
      prefer_msys2_toolchain
      local pkg_config_path
      pkg_config_path=$(to_native_path "$ocaml_static_prefix/lib/pkgconfig")
      if [[ -n "${PKG_CONFIG_PATH:-}" ]]; then
        pkg_config_path="$pkg_config_path$(path_list_sep)$PKG_CONFIG_PATH"
      fi
      export PKG_CONFIG_PATH="$pkg_config_path"
      dune clean
      env -u RAVEN_LIBRARY -u RAVEN_LIB_DIR RAVEN_STATIC_TESTS=1 dune runtest
    )
    "$ROOT/samples/ocaml/widget_factory/build.sh" --static --test
    "$ROOT/samples/ocaml/custom_widget/build.sh" --static --test
  fi
}

run_luajit() {
  (
    cd "$ROOT/bindings/luajit"
    luajit tests/run.lua
    luajit example.lua --test
  )
  "$ROOT/samples/luajit/widget_factory/run.sh" --test
  "$ROOT/samples/luajit/calc/run.sh" --test
  "$ROOT/samples/luajit/dreamdeck/run.sh" --test
  "$ROOT/samples/luajit/paperterminal/run.sh" --test
}

run_c_nim() {
  RAVEN_DIR="$(to_native_path "$SHARED_INCLUDE_ROOT")" \
    "$ROOT/samples/c/widget_factory/build.sh"
  local c_exe=widget_factory
  if is_windows; then c_exe=widget_factory.exe; fi
  (
    cd "$ROOT/samples/c/widget_factory"
    "./$c_exe" --test
  )
  (
    cd "$ROOT/samples/nim/widget_factory"
    RAVEN_DIR="$(to_native_path "$RAVEN")" \
      RAVEN_LIB_DIR="$RAVEN_LIB_DIR" ./build.sh --test
  )
  if ((FULL)); then
    (
      cd "$ROOT/samples/nim/widget_factory"
      RAVEN_DIR="$(to_native_path "$RAVEN")" \
        RAVEN_LIB_DIR="$STATIC_LIB_DIR" ./build.sh --static --test
    )
  fi
}

for suite in "${SUITES[@]}"; do
  case "$suite" in
    bindgen) run_bindgen ;;
    fsharp) run_fsharp ;;
    ocaml) run_ocaml ;;
    luajit) run_luajit ;;
    c-nim) run_c_nim ;;
  esac
done
