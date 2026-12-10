#!/usr/bin/env bash
# Build and run the OCaml custom-widget sample.
#
#   ./build.sh             dynamic build and open the window
#   ./build.sh --test      dynamic headless test
#   ./build.sh --static    static build and open the window
#   ./build.sh --static --test
set -euo pipefail

HERE=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
RAVEN_DIR=${RAVEN_DIR:-"$HERE/../../../Raven"}
RAVEN_DIR=$(cd -- "$RAVEN_DIR" && pwd)
BINDING_DIR="$HERE/../../../bindings/ocaml"
TEST=()
STATIC=0

for arg in "$@"; do
  case "$arg" in
    --test) TEST=(--test) ;;
    --static) STATIC=1 ;;
    --run) ;;
    *) echo "build.sh: unknown option $arg" >&2; exit 2 ;;
  esac
done

eval "$(opam env 2>/dev/null || true)"

if [[ "$STATIC" == 1 ]]; then
  PREFIX="$HERE/_build/ocaml-prefix-static"
  if [[ -n "${RAVEN_STATIC_PREFIX:-}" \
        && -f "$RAVEN_STATIC_PREFIX/lib/pkgconfig/raven.pc" \
        && -f "$RAVEN_STATIC_PREFIX/lib/libraven.a" ]]; then
    :
  else
    RAVEN_STATIC_PREFIX=${RAVEN_STATIC_PREFIX:-"$HERE/_build/raven-static-prefix"}
    if [[ ! -f "$RAVEN_DIR/build/libraven.a" ]]; then
      echo "build.sh: build Raven first: cmake -S \"$RAVEN_DIR\" -B \"$RAVEN_DIR/build\"" >&2
      exit 1
    fi
    rm -rf "$RAVEN_STATIC_PREFIX"
    cmake --install "$RAVEN_DIR/build" --prefix "$RAVEN_STATIC_PREFIX" >/dev/null
  fi
  export PKG_CONFIG_PATH="$RAVEN_STATIC_PREFIX/lib/pkgconfig:${PKG_CONFIG_PATH:-}"
  (cd "$BINDING_DIR" && dune clean && dune build @install)
  if [[ ${#TEST[@]} -gt 0 ]]; then
    (cd "$BINDING_DIR" && RAVEN_STATIC_TESTS=1 dune runtest)
  fi
  (cd "$BINDING_DIR" && dune install --prefix "$PREFIX" raven-gui raven-gui-static >/dev/null)
  EXE=custom_widget_static
else
  PREFIX="$HERE/_build/ocaml-prefix-dynamic"
  RAVEN_LIBRARY=${RAVEN_LIBRARY:-"$RAVEN_DIR/build-shared/libraven.so"}
  if [[ ! -e "$RAVEN_LIBRARY" ]]; then
    echo "build.sh: no $RAVEN_LIBRARY; build Raven with -DRAVEN_BUILD_SHARED=ON" >&2
    exit 1
  fi
  export RAVEN_LIBRARY
  (cd "$BINDING_DIR" && dune build -p raven-gui @install)
  (cd "$BINDING_DIR" && dune install --prefix "$PREFIX" -p raven-gui >/dev/null)
  if [[ ${#TEST[@]} -gt 0 ]]; then
    (cd "$BINDING_DIR" && dune runtest)
  fi
  EXE=custom_widget
fi

export OCAMLPATH="$PREFIX/lib:${OCAMLPATH:-}"
cd "$HERE"
eval "$(opam env 2>/dev/null || true)"
dune build --root "$HERE" --build-dir "$HERE/_build/dune-$EXE" "./$EXE.exe"
exec "$HERE/_build/dune-$EXE/default/$EXE.exe" "${TEST[@]}"
