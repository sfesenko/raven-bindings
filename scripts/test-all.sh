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
    [[ -f "$RAVEN_SHARED_PREFIX/lib/libraven.so" ]] || {
      echo "test-all.sh: no libraven.so in $RAVEN_SHARED_PREFIX" >&2
      exit 1
    }
    SHARED_PREFIX=$RAVEN_SHARED_PREFIX
    SHARED_LIB="$SHARED_PREFIX/lib/libraven.so"
    SHARED_INCLUDE_ROOT="$SHARED_PREFIX"
  elif [[ -f "$RAVEN/build-shared/libraven.so" ]]; then
    SHARED_PREFIX="$RAVEN/build-shared"
    SHARED_LIB="$SHARED_PREFIX/libraven.so"
    SHARED_INCLUDE_ROOT="$RAVEN"
  else
    "$ROOT/scripts/build-raven.sh" shared "$ROOT/.ci"
    SHARED_PREFIX="$ROOT/.ci/raven-shared"
    SHARED_LIB="$SHARED_PREFIX/lib/libraven.so"
    SHARED_INCLUDE_ROOT="$SHARED_PREFIX"
  fi
  RAVEN_LIB_DIR=$(dirname "$SHARED_LIB")
  export RAVEN_LIBRARY="$SHARED_LIB"
  export RAVEN_LIB_DIR
fi

STATIC_LIB=""
STATIC_LIB_DIR=""
if ((need_static)); then
  if [[ -n "${RAVEN_STATIC_PREFIX:-}" ]]; then
    [[ -f "$RAVEN_STATIC_PREFIX/lib/libraven.a" ]] || {
      echo "test-all.sh: no libraven.a in $RAVEN_STATIC_PREFIX" >&2
      exit 1
    }
    STATIC_PREFIX=$RAVEN_STATIC_PREFIX
    STATIC_LIB="$STATIC_PREFIX/lib/libraven.a"
    STATIC_LIB_DIR="$STATIC_PREFIX/lib"
    export RAVEN_STATIC_PREFIX="$STATIC_PREFIX"
  elif [[ -f "$RAVEN/build/libraven.a" ]]; then
    STATIC_PREFIX="$RAVEN/build"
    STATIC_LIB="$STATIC_PREFIX/libraven.a"
    STATIC_LIB_DIR="$STATIC_PREFIX"
    unset RAVEN_STATIC_PREFIX
  else
    "$ROOT/scripts/build-raven.sh" static "$ROOT/.ci"
    STATIC_PREFIX="$ROOT/.ci/raven-static"
    STATIC_LIB="$STATIC_PREFIX/lib/libraven.a"
    STATIC_LIB_DIR="$STATIC_PREFIX/lib"
    export RAVEN_STATIC_PREFIX="$STATIC_PREFIX"
  fi
  export RAVEN_STATIC_LIB="$STATIC_LIB"
fi

run_bindgen() {
  python3 "$ROOT/tools/bindgen/bindgen.py" --check
  python3 -m unittest discover -s "$ROOT/tools/bindgen" -p 'test_*.py'
}

run_fsharp() {
  "$ROOT/bindings/fsharp/tests/run.sh"
  "$ROOT/bindings/fsharp/tools/XmlGen/check.sh"
  "$ROOT/bindings/fsharp-elmish/tests/run.sh"
  "$ROOT/samples/fsharp/widget_factory/run.sh" --test
  "$ROOT/samples/fsharp/counter_elmish/run.sh" --test
  if ((FULL)); then
    "$ROOT/bindings/fsharp-elmish/tests/run.sh" --static --test
    "$ROOT/samples/fsharp/widget_factory/run.sh" --static --test
    "$ROOT/samples/fsharp/counter_elmish/run.sh" --static --test
  fi
}

run_ocaml() {
  (
    cd "$ROOT/bindings/ocaml"
    eval "$(opam env 2>/dev/null || true)"
    dune runtest
  )
  "$ROOT/samples/ocaml/widget_factory/build.sh" --test
  "$ROOT/samples/ocaml/custom_widget/build.sh" --test
  if ((FULL)); then
    "$ROOT/samples/ocaml/widget_factory/build.sh" --static --test
    "$ROOT/samples/ocaml/custom_widget/build.sh" --static --test
  fi
}

run_luajit() {
  (
    cd "$ROOT/bindings/luajit"
    luajit tests/run.lua
  )
  "$ROOT/samples/luajit/widget_factory/run.sh" --test
  "$ROOT/samples/luajit/calc/run.sh" --test
  "$ROOT/samples/luajit/dreamdeck/run.sh" --test
  "$ROOT/samples/luajit/paperterminal/run.sh" --test
}

run_c_nim() {
  RAVEN_DIR="$SHARED_INCLUDE_ROOT" "$ROOT/samples/c/widget_factory/build.sh"
  (
    cd "$ROOT/samples/c/widget_factory"
    ./widget_factory --test
  )
  (
    cd "$ROOT/samples/nim/widget_factory"
    RAVEN_DIR="$RAVEN" RAVEN_LIB_DIR="$RAVEN_LIB_DIR" ./build.sh --test
  )
  if ((FULL)); then
    (
      cd "$ROOT/samples/nim/widget_factory"
      RAVEN_DIR="$RAVEN" RAVEN_LIB_DIR="$STATIC_LIB_DIR" ./build.sh --static --test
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
