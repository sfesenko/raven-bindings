#!/usr/bin/env bash
# Build and run the OCaml widget factory.
#
#   ./build.sh             dynamic build and open the window
#   ./build.sh --test      dynamic headless test
#   ./build.sh --static    static build and open the window
#   ./build.sh --static --test
#
# Environment:
#   RAVEN_DIR               Raven checkout (default: ../../../Raven)
#   RAVEN_LIBRARY           shared library for the dynamic build
#   RAVEN_STATIC_PREFIX     installed static Raven prefix
#
# The static build installs the current Raven build into RAVEN_STATIC_PREFIX and
# cleans the OCaml binding first: dune caches the pkg-config flags and does not
# notice a change of PKG_CONFIG_PATH.
set -euo pipefail

HERE=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
RAVEN_DIR=${RAVEN_DIR:-"$HERE/../../../Raven"}
RAVEN_DIR=$(cd -- "$RAVEN_DIR" && pwd)
BINDING_DIR="$HERE/../../../bindings/ocaml"
TEST=()
STATIC=0

native_path() {
  case "$(uname -s)" in
    MINGW*|MSYS*|CYGWIN*)
      if command -v cygpath >/dev/null 2>&1; then
        cygpath -m "$1"
      else
        printf '%s\n' "$1"
      fi
      ;;
    *) printf '%s\n' "$1" ;;
  esac
}

path_list_sep() {
  case "$(uname -s)" in
    MINGW*|MSYS*|CYGWIN*) printf ';' ;;
    *) printf ':' ;;
  esac
}

prefer_msys2_toolchain() {
  case "$(uname -s)" in
    MINGW*|MSYS*|CYGWIN*)
      if [[ -d /c/msys64/mingw64/bin ]]; then
        export PATH="/c/msys64/mingw64/bin:$PATH"
      fi
      ;;
  esac
}

for arg in "$@"; do
  case "$arg" in
    --test) TEST=(--test) ;;
    --static) STATIC=1 ;;
    --run) ;;
    *) echo "build.sh: unknown option $arg" >&2; exit 2 ;;
  esac
done

eval "$(opam env 2>/dev/null || true)"
prefer_msys2_toolchain

if [[ "$STATIC" == 1 ]]; then
  PREFIX="$HERE/_build/ocaml-prefix-static"
  if [[ -n "${RAVEN_STATIC_PREFIX:-}" \
        && -f "$RAVEN_STATIC_PREFIX/lib/pkgconfig/raven.pc" \
        && -f "$RAVEN_STATIC_PREFIX/lib/libraven.a" ]]; then
    # Reuse an already installed static prefix (CI artifact).
    :
  else
    RAVEN_STATIC_PREFIX=${RAVEN_STATIC_PREFIX:-"$HERE/_build/raven-static-prefix"}
    if [[ ! -f "$RAVEN_DIR/build/libraven.a" ]]; then
      echo "build.sh: build Raven first: cmake -S \"$RAVEN_DIR\" -B \"$RAVEN_DIR/build\"" >&2
      exit 1
    fi
    # Always install the current Raven build: a raven.pc of a previous build
    # would link the static library of that build instead.
    rm -rf "$RAVEN_STATIC_PREFIX"
    cmake --install "$RAVEN_DIR/build" --prefix "$RAVEN_STATIC_PREFIX" >/dev/null
  fi
  pkg_config_path=$(native_path "$RAVEN_STATIC_PREFIX/lib/pkgconfig")
  if [[ -n "${PKG_CONFIG_PATH:-}" ]]; then
    pkg_config_path="$pkg_config_path$(path_list_sep)$PKG_CONFIG_PATH"
  fi
  export PKG_CONFIG_PATH="$pkg_config_path"
  # Dune caches the flags that the configure rule wrote and does not track
  # PKG_CONFIG_PATH: only a clean build picks up a new static prefix.
  (cd "$BINDING_DIR" && dune clean && dune build @install)
  if [[ ${#TEST[@]} -gt 0 ]]; then
    # the same regression tests, against the static implementation
    (cd "$BINDING_DIR" && RAVEN_STATIC_TESTS=1 dune runtest)
  fi
  (cd "$BINDING_DIR" && dune install --prefix "$PREFIX" raven-gui raven-gui-static >/dev/null)
  EXE=widget_factory_static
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
    # the regression tests of the binding (nullable texts, callback lifetime,
    # callbacks from Raven's threads)
    (cd "$BINDING_DIR" && dune runtest)
  fi
  EXE=widget_factory
fi

ocaml_path=$(native_path "$PREFIX/lib")
if [[ -n "${OCAMLPATH:-}" ]]; then
  ocaml_path="$ocaml_path$(path_list_sep)$OCAMLPATH"
fi
export OCAMLPATH="$ocaml_path"
cd "$HERE"
eval "$(opam env 2>/dev/null || true)"
prefer_msys2_toolchain
BUILD_TARGETS=("./$EXE.exe")
if [[ "$STATIC" == 1 && ${#TEST[@]} -gt 0 ]]; then
  BUILD_TARGETS+=("./direct_pilot_test.exe")
fi
dune build --root "$HERE" --build-dir "$HERE/_build/dune-$EXE" "${BUILD_TARGETS[@]}"
if [[ "$STATIC" == 1 && ${#TEST[@]} -gt 0 ]]; then
  # The pilot tests the direct stubs, not the window system: run it without a
  # display so that CI runners work.
  RAVEN_HEADLESS=1 "$HERE/_build/dune-$EXE/default/direct_pilot_test.exe"
fi
exec "$HERE/_build/dune-$EXE/default/$EXE.exe" ${TEST[@]+"${TEST[@]}"}
