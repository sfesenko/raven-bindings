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
source "$ROOT/scripts/lib/common.sh"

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
  PYTHONDONTWRITEBYTECODE=1 "$python" "$ROOT/scripts/ci/test_changed_suites.py"
}

fsharp_static_rid() {
  if [[ -n "${RAVEN_STATIC_RID:-}" ]]; then
    printf '%s\n' "$RAVEN_STATIC_RID"
    return 0
  fi
  local os_name arch
  os_name=$(uname -s)
  arch=$(uname -m)
  case "$os_name" in
    Linux)
      case "$arch" in
        x86_64|amd64) printf 'linux-x64\n' ;;
        aarch64|arm64) printf 'linux-arm64\n' ;;
        *) echo "test-all.sh: unsupported Linux architecture: $arch; set RAVEN_STATIC_RID" >&2; return 1 ;;
      esac
      ;;
    Darwin)
      case "$arch" in
        x86_64|amd64) printf 'osx-x64\n' ;;
        arm64|aarch64) printf 'osx-arm64\n' ;;
        *) echo "test-all.sh: unsupported macOS architecture: $arch; set RAVEN_STATIC_RID" >&2; return 1 ;;
      esac
      ;;
    MINGW*|MSYS*|CYGWIN*)
      case "$arch" in
        x86_64|amd64) printf 'win-x64\n' ;;
        aarch64|arm64) printf 'win-arm64\n' ;;
        *) echo "test-all.sh: unsupported Windows architecture: $arch; set RAVEN_STATIC_RID" >&2; return 1 ;;
      esac
      ;;
    *)
      echo "test-all.sh: unsupported platform: $os_name; set RAVEN_STATIC_RID" >&2
      return 1
      ;;
  esac
}

fsharp_static_lib() {
  local candidates=() candidate lib=
  if [[ -n "${RAVEN_STATIC_LIB:-}" ]]; then
    candidates=("$RAVEN_STATIC_LIB")
  else
    case "$(uname -s)" in
      MINGW*|MSYS*|CYGWIN*)
        candidates=(
          "$RAVEN/build-static/raven.lib"
          "$RAVEN/build-static/Release/raven.lib"
          "$RAVEN/build/raven.lib"
          "$RAVEN/build/Release/raven.lib"
          "$RAVEN/build-static/libraven.a"
          "$RAVEN/build/libraven.a"
        )
        ;;
      *)
        candidates=(
          "$RAVEN/build-static/libraven.a"
          "$RAVEN/build/libraven.a"
        )
        ;;
    esac
  fi
  for candidate in "${candidates[@]}"; do
    if [[ -f "$candidate" ]]; then
      lib=$(cd -- "$(dirname -- "$candidate")" && pwd)/$(basename -- "$candidate")
      break
    fi
  done
  if [[ -z "$lib" ]]; then
    echo "test-all.sh: no static Raven archive found" >&2
    for candidate in "${candidates[@]}"; do
      echo "        tried: $candidate" >&2
    done
    return 1
  fi
  case "$lib" in
    *.a|*.lib) ;;
    *) echo "test-all.sh: not a static archive: $lib" >&2; return 1 ;;
  esac
  printf '%s\n' "$lib"
}

run_fsharp_entry() {
  local kind=$1
  shift
  local dir project binary static_test=0
  case "$kind" in
    tests)
      dir="$ROOT/bindings/fsharp/tests"
      project=Raven.FSharp.Tests.fsproj
      binary=Raven.FSharp.Tests
      static_test=1
      ;;
    elmish)
      dir="$ROOT/bindings/fsharp-elmish/tests"
      project=Elmish.Tests.fsproj
      binary=Raven.FSharp.Elmish.Tests
      ;;
  esac

  local args=() static=0 arg
  for arg in "$@"; do
    case "$arg" in
      --test)
        if [[ "$kind" == elmish ]]; then
          args+=("$arg")
        fi
        ;;
      --static) static=1 ;;
      -h|--help) usage; exit 0 ;;
      *) echo "test-all.sh: unknown option: $arg" >&2; exit 2 ;;
    esac
  done

  if ! command -v dotnet >/dev/null 2>&1; then
    echo "test-all.sh: the .NET 11 SDK (or later) is required" >&2
    exit 1
  fi

  if ((static)); then
    local rid lib
    rid=$(fsharp_static_rid)
    lib=$(fsharp_static_lib)
    local output="$dir/bin/Static/$rid"
    rm -rf -- "$output"
    echo "static: publishing $rid with $lib"
    if ! dotnet publish "$dir/$project" \
        --configuration Release \
        --runtime "$rid" \
        --self-contained \
        --output "$output" \
        --nologo \
        -p:PublishAot=true \
        -p:RavenStatic=true \
        -p:RavenStaticLibrary="$lib"; then
      echo "test-all.sh: static publish failed (is the Native AOT toolchain installed?)" >&2
      exit 1
    fi

    local shared
    for shared in libraven.so libraven.dylib raven.dll; do
      if [[ -e "$output/$shared" ]]; then
        echo "test-all.sh: static publish contains the shared library $shared" >&2
        exit 1
      fi
    done

    local binary_path="$output/$binary"
    if [[ ! -x "$binary_path" && -f "$binary_path.exe" ]]; then
      binary_path="$binary_path.exe"
    fi
    if [[ ! -x "$binary_path" && ! -f "$binary_path" ]]; then
      echo "test-all.sh: static publish did not produce a native executable" >&2
      exit 1
    fi

    echo "static: running $binary_path"
    if ((static_test)); then
      env -u RAVEN_LIBRARY -u RAVEN_LIB_DIR RAVEN_STATIC_TEST=1 \
        "$binary_path" ${args[@]+"${args[@]}"}
    else
      env -u RAVEN_LIBRARY -u RAVEN_LIB_DIR \
        "$binary_path" ${args[@]+"${args[@]}"}
    fi
    return 0
  fi

  local library
  if [[ -n "${RAVEN_LIBRARY:-}" ]]; then
    library=$RAVEN_LIBRARY
  else
    local lib_dir=${RAVEN_LIB_DIR:-"$RAVEN/build-shared"}
    case "$(uname -s)" in
      Linux) library="$lib_dir/libraven.so" ;;
      Darwin) library="$lib_dir/libraven.dylib" ;;
      MINGW*|MSYS*|CYGWIN*)
        library=
        local candidate
        for candidate in \
          "$lib_dir/raven.dll" \
          "$lib_dir/bin/Release/raven.dll" \
          "$lib_dir/bin/raven.dll" \
          "$lib_dir/bin/Debug/raven.dll"; do
          if [[ -f "$candidate" ]]; then
            library=$candidate
            break
          fi
        done
        library=${library:-"$lib_dir/raven.dll"}
        ;;
      *) echo "test-all.sh: set RAVEN_LIBRARY on this platform" >&2; exit 1 ;;
    esac
  fi

  if [[ ! -f "$library" ]]; then
    echo "test-all.sh: no shared Raven library at $library" >&2
    echo "        build Raven with -DRAVEN_BUILD_SHARED=ON, or set RAVEN_LIBRARY." >&2
    exit 1
  fi
  export RAVEN_LIBRARY="$library"
  export DOTNET_ROLL_FORWARD=${DOTNET_ROLL_FORWARD:-Major}

  if [[ "$kind" == tests ]]; then
    dotnet run --project "$dir/$project" -c Release --nologo
  else
    dotnet build "$dir/$project" --configuration Release --nologo
    local output="$dir/bin/Release/net11.0"
    local name
    name=$(basename -- "$library")
    if [[ ! "$library" -ef "$output/$name" ]]; then
      cp -- "$library" "$output/$name"
    fi
    dotnet "$output/$binary.dll" ${args[@]+"${args[@]}"}
  fi
}

run_xmlgen_check() {
  local here="$ROOT/bindings/fsharp/tools/XmlGen"
  local project="$here/XmlGen.fsproj"
  local fixture="$here/fixtures/ui.xml"
  local expected="$here/fixtures/Ui.expected.fs"
  XMLGEN_TEMP=$(mktemp -d)
  trap 'rm -rf -- "${XMLGEN_TEMP:-}"' EXIT
  local temp=$XMLGEN_TEMP
  local failures=0

  pass() { echo "ok: $1"; }
  fail() { echo "FAIL: $1" >&2; failures=$((failures + 1)); }
  gen() { dotnet run --project "$project" -c Release --no-build -- "$@"; }
  expect_ok() {
    local label=$1
    shift
    if gen "$@" >"$temp/output.log" 2>&1; then
      pass "$label"
    else
      fail "$label: $(cat "$temp/output.log")"
    fi
  }
  expect_error() {
    local label=$1 pattern=$2
    shift 2
    if gen "$@" >"$temp/output.log" 2>&1; then
      fail "$label: expected the generator to fail"
    elif ! grep -qF -- "$pattern" "$temp/output.log"; then
      fail "$label: missing '$pattern' in: $(cat "$temp/output.log")"
    else
      pass "$label"
    fi
  }

  if ! dotnet build "$project" -c Release --nologo >"$temp/build.log" 2>&1; then
    cat "$temp/build.log" >&2
    exit 1
  fi

  cp -- "$expected" "$temp/Ui.current.fs"
  expect_ok "fixture matches generated output" \
    --input "$fixture" \
    --output "$temp/Ui.current.fs" \
    --namespace Fixture \
    --check
  awk '{ printf "%s\r\n", $0 }' "$expected" >"$temp/Ui.crlf.fs"
  expect_ok "CRLF-checked-out fixture still matches generated output" \
    --input "$fixture" \
    --output "$temp/Ui.crlf.fs" \
    --namespace Fixture \
    --check

  local expected_lf="$temp/Ui.expected.lf.fs"
  tr -d '\r' < "$expected" > "$expected_lf"

  local occurrences
  occurrences=$(grep -cF '"counter.increment"' "$expected_lf" || true)
  if [[ "$occurrences" -eq 2 ]]; then
    pass "repeated identical action names dedupe"
  else
    fail "repeated identical action names dedupe: expected 2 occurrences, found $occurrences"
  fi

  cat >"$temp/action-collision.xml" <<'EOF'
<Window Title="Action collision" Width="320" Height="200">
    <Button Name="one" Text="One" OnClicked="page.one"/>
    <Button Name="two" Text="Two" OnClicked="page-one"/>
</Window>
EOF
  expect_error \
    "different action names that sanitize alike fail" \
    "duplicate action case 'PageOne'" \
    --input "$temp/action-collision.xml" \
    --output "$temp/action-collision.fs" \
    --namespace Collision

  cat >"$temp/field-collision.xml" <<'EOF'
<Window Title="Field collision" Width="320" Height="200">
    <Label Name="page.one" Text="one"/>
    <Label Name="page-one" Text="two"/>
</Window>
EOF
  expect_error \
    "duplicate sanitized field names fail" \
    "duplicate field name 'PageOne'" \
    --input "$temp/field-collision.xml" \
    --output "$temp/field-collision.fs" \
    --namespace Collision

  local action case_name
  while IFS= read -r action; do
    case_name=$(grep -F "| \"$action\" -> Some " "$expected_lf" | head -n 1 | sed 's/.*Some //' || true)
    if [[ -z "$case_name" ]]; then
      fail "action '$action': tryParse has no branch"
      continue
    fi
    if ! grep -Fxq "    | $case_name" "$expected_lf"; then
      fail "action '$action': UiAction is missing case '$case_name'"
    elif ! grep -Fxq "        | $case_name -> \"$action\"" "$expected_lf"; then
      fail "action '$action': name '$case_name' does not return '$action'"
    else
      pass "action '$action' round-trips through '$case_name'"
    fi
  done < <(
    grep -oE '(On[A-Za-z]+|Action)="[^"]+"' "$fixture" |
      sed -E 's/^[A-Za-z]+="//; s/"$//' |
      sort -u
  )

  sed 's/Name="count"/Name="total"/' "$fixture" >"$temp/renamed.xml"
  cp -- "$expected" "$temp/Ui.renamed.fs"
  expect_error \
    "renamed XML Name fails --check" \
    "is out of date" \
    --input "$temp/renamed.xml" \
    --output "$temp/Ui.renamed.fs" \
    --namespace Fixture \
    --check

  if [[ "$failures" -ne 0 ]]; then
    echo "XmlGen: $failures check(s) failed" >&2
    exit 1
  fi
  echo "XmlGen: all checks passed"
}

run_fsharp() {
  run_fsharp_entry tests
  run_xmlgen_check
  run_fsharp_entry elmish
  "$ROOT/scripts/samples.sh" fsharp widget_factory --test
  "$ROOT/scripts/samples.sh" fsharp counter_elmish --test
  if ((FULL)); then
    run_fsharp_entry tests --static --test
    run_fsharp_entry elmish --static --test
    "$ROOT/scripts/samples.sh" fsharp widget_factory --static --test
    "$ROOT/scripts/samples.sh" fsharp counter_elmish --static --test
  fi
}

run_ocaml() {
  (
    cd "$ROOT/bindings/ocaml"
    eval "$(opam env 2>/dev/null || true)"
    prefer_msys2_toolchain
    dune runtest
  )
  "$ROOT/scripts/samples.sh" ocaml widget_factory --test
  "$ROOT/scripts/samples.sh" ocaml custom_widget --test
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
      env -u RAVEN_LIBRARY -u RAVEN_LIB_DIR RAVEN_STATIC_TESTS=1 dune runtest
    )
    "$ROOT/scripts/samples.sh" ocaml widget_factory --static --test
    "$ROOT/scripts/samples.sh" ocaml custom_widget --static --test
  fi
}

run_luajit() {
  (
    cd "$ROOT/bindings/luajit"
    luajit tests/run.lua
    luajit example.lua --test
  )
  "$ROOT/scripts/samples.sh" luajit widget_factory --test
  "$ROOT/scripts/samples.sh" luajit calc --test
  "$ROOT/scripts/samples.sh" luajit dreamdeck --test
  "$ROOT/scripts/samples.sh" luajit paperterminal --test
}

run_c_nim() {
  RAVEN_DIR="$(to_native_path "$SHARED_INCLUDE_ROOT")" \
    "$ROOT/scripts/samples.sh" c widget_factory
  local c_exe=widget_factory
  if is_windows; then c_exe=widget_factory.exe; fi
  (
    cd "$ROOT/samples/c/widget_factory"
    "./$c_exe" --test
  )
  RAVEN_DIR="$(to_native_path "$RAVEN")" \
    RAVEN_LIB_DIR="$RAVEN_LIB_DIR" \
    "$ROOT/scripts/samples.sh" nim widget_factory --test
  if ((FULL)); then
    RAVEN_DIR="$(to_native_path "$RAVEN")" \
      RAVEN_LIB_DIR="$STATIC_LIB_DIR" \
      "$ROOT/scripts/samples.sh" nim widget_factory --static --test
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
