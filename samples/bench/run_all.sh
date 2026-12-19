#!/usr/bin/env bash
# Run the Raven widget-factory benchmark across implementations.
#
#   ./run_all.sh            use existing builds
#   ./run_all.sh --build    rebuild the sample binaries first
#   ./run_all.sh --iterations N
#
# Environment:
#   RAVEN_DIR       Raven checkout (default: ../../Raven)
#   RAVEN_SHARED    shared libraven.so (default: $RAVEN_DIR/build-shared)
#   RAVEN_STATIC    static libraven.a (default: $RAVEN_DIR/build or build-static)
set -euo pipefail

HERE=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
ROOT=$(cd -- "$HERE/.." && pwd)
BINDINGS_DIR="$ROOT/../bindings"
ITERATIONS=5
BUILD=0

while [[ $# -gt 0 ]]; do
  case "$1" in
    --build) BUILD=1 ;;
    --iterations)
      [[ $# -ge 2 ]] || { echo "run_all.sh: --iterations needs a value" >&2; exit 2; }
      ITERATIONS=$2
      shift
      ;;
    -h|--help)
      sed -n '2,13p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'
      exit 0
      ;;
    *) echo "run_all.sh: unknown arg: $1" >&2; exit 2 ;;
  esac
  shift
done

if ! [[ "$ITERATIONS" =~ ^[1-9][0-9]*$ ]]; then
  echo "run_all.sh: --iterations must be a positive integer" >&2
  exit 2
fi

RAVEN_CHECKOUT=${RAVEN_DIR:-"$HERE/../../Raven"}
RAVEN_SHARED=${RAVEN_SHARED:-"$RAVEN_CHECKOUT/build-shared/libraven.so"}
RAVEN_STATIC=${RAVEN_STATIC:-"$RAVEN_CHECKOUT/build/libraven.a"}
if [[ ! -f "$RAVEN_STATIC" ]]; then
  RAVEN_STATIC="$RAVEN_CHECKOUT/build-static/libraven.a"
fi

absolute_file() {
  local path=$1
  (cd -- "$(dirname -- "$path")" && printf '%s/%s\n' "$PWD" "$(basename -- "$path")")
}

if [[ ! -f "$RAVEN_SHARED" ]]; then
  echo "run_all.sh: no shared libraven at $RAVEN_SHARED" >&2
  exit 1
fi
if [[ ! -f "$RAVEN_STATIC" ]]; then
  echo "run_all.sh: no static libraven at $RAVEN_STATIC" >&2
  exit 1
fi
RAVEN_SHARED=$(absolute_file "$RAVEN_SHARED")
RAVEN_STATIC=$(absolute_file "$RAVEN_STATIC")
RAVEN_CHECKOUT=$(cd -- "$RAVEN_CHECKOUT" && pwd)

SHARED_LIB_DIR=$(dirname -- "$RAVEN_SHARED")
STATIC_LIB_DIR=$(dirname -- "$RAVEN_STATIC")

# An installed prefix has include/ next to lib/; a source-tree build keeps the
# headers in the checkout instead.
SHARED_INCLUDE_ROOT=$(dirname -- "$SHARED_LIB_DIR")
if [[ ! -d "$SHARED_INCLUDE_ROOT/include" ]]; then
  SHARED_INCLUDE_ROOT="$RAVEN_CHECKOUT"
fi

STATIC_PREFIX=""
if [[ -f "$(dirname -- "$STATIC_LIB_DIR")/lib/pkgconfig/raven.pc" ]]; then
  STATIC_PREFIX=$(dirname -- "$STATIC_LIB_DIR")
fi

sha256_file() {
  if command -v sha256sum >/dev/null 2>&1; then
    sha256sum "$1" | awk '{print $1}'
  elif command -v shasum >/dev/null 2>&1; then
    shasum -a 256 "$1" | awk '{print $1}'
  else
    echo unknown
  fi
}

file_bytes() {
  if [[ ! -f "$1" ]]; then
    echo unknown
    return 0
  fi
  wc -c < "$1" | tr -d ' '
}

sum_file_bytes() {
  local total=0 size file
  for file in "$@"; do
    size=$(file_bytes "$file")
    if ! [[ "$size" =~ ^[0-9]+$ ]]; then
      echo unknown
      return 0
    fi
    total=$((total + size))
  done
  echo "$total"
}

# Size of the deployed F# JIT directory without debug/docs or the shared Raven
# library, matching the other variants' executable-only measurement.
dir_bytes() {
  local total=0 size file
  while IFS= read -r -d '' file; do
    size=$(wc -c < "$file" | tr -d ' ')
    total=$((total + size))
  done < <(find "$1" -type f \
    ! -name '*.pdb' ! -name '*.dbg' ! -name '*.xml' ! -name 'libraven.so' \
    -print0)
  echo "$total"
}

native_binary_for() {
  case "$1" in
    c-direct)
      echo "$ROOT/c/widget_factory/widget_factory" ;;
    nim-shared)
      echo "$ROOT/nim/widget_factory/widget_factory" ;;
    nim-static)
      echo "$ROOT/nim/widget_factory/widget_factory_static" ;;
    ocaml-dynamic)
      echo "$ROOT/ocaml/widget_factory/_build/dune-widget_factory/default/widget_factory.exe" ;;
    ocaml-static)
      echo "$ROOT/ocaml/widget_factory/_build/dune-widget_factory_static/default/widget_factory_static.exe" ;;
    fsharp-aot-shared)
      echo "$ROOT/fsharp/widget_factory/bin/Release/$fsharp_tfm/linux-x64/publish/WidgetFactory" ;;
    fsharp-aot-static)
      echo "$ROOT/fsharp/widget_factory/bin/Static/linux-x64/WidgetFactory" ;;
    *)
      echo "" ;;
  esac
}

binary_bytes_for() {
  local path
  case "$1" in
    luajit)
      sum_file_bytes \
        "$ROOT/luajit/widget_factory/widget_factory.lua" \
        "$BINDINGS_DIR/luajit/raven.lua" \
        "$BINDINGS_DIR"/luajit/raven/*.lua ;;
    fsharp-jit)
      dir_bytes "$ROOT/fsharp/widget_factory/bin/Release/$fsharp_tfm/linux-x64" ;;
    *)
      path=$(native_binary_for "$1")
      if [[ -n "$path" ]]; then
        file_bytes "$path"
      else
        echo unknown
      fi ;;
  esac
}

binary_stripped_bytes_for() {
  local name=$1 path tmp size
  path=$(native_binary_for "$name")
  if [[ -z "$path" ]]; then
    case "$name" in
      luajit)
        # Lua sources, no native binary to strip.
        binary_bytes_for "$name" ;;
      fsharp-jit)
        # Self-contained managed deployment; its native runtime libraries are
        # already stripped and managed assemblies are not ELF objects.
        binary_bytes_for "$name" ;;
      *)
        echo unknown ;;
    esac
    return 0
  fi
  if [[ ! -f "$path" ]]; then
    echo unknown
    return 0
  fi
  if ! command -v strip >/dev/null 2>&1; then
    echo unknown
    return 0
  fi
  tmp=$(mktemp "${TMPDIR:-/tmp}/raven-bench-strip.XXXXXX") || { echo unknown; return 0; }
  if ! cp -- "$path" "$tmp" || ! chmod u+w "$tmp"; then
    rm -f -- "$tmp"
    echo unknown
    return 0
  fi
  if ! strip --strip-all "$tmp" 2>/dev/null; then
    rm -f -- "$tmp"
    echo unknown
    return 0
  fi
  size=$(file_bytes "$tmp")
  rm -f -- "$tmp"
  echo "$size"
}

cpu_model=$(awk -F: '/model name/ {gsub(/^[ \t]+/, "", $2); print $2; exit}' /proc/cpuinfo 2>/dev/null || true)
if [[ -z "${cpu_model:-}" ]]; then
  cpu_model=$(sysctl -n machdep.cpu.brand_string 2>/dev/null || echo unknown)
fi
cpu_count=$(nproc 2>/dev/null || sysctl -n hw.ncpu 2>/dev/null || echo unknown)
governor=unknown
if [[ -r /sys/devices/system/cpu/cpu0/cpufreq/scaling_governor ]]; then
  governor=$(cat /sys/devices/system/cpu/cpu0/cpufreq/scaling_governor)
fi
turbo=unknown
if [[ -r /sys/devices/system/cpu/intel_pstate/no_turbo ]]; then
  if [[ $(cat /sys/devices/system/cpu/intel_pstate/no_turbo) == 1 ]]; then turbo=off; else turbo=on; fi
elif [[ -r /sys/devices/system/cpu/cpufreq/boost ]]; then
  if [[ $(cat /sys/devices/system/cpu/cpufreq/boost) == 1 ]]; then turbo=on; else turbo=off; fi
fi
nim_version=$(nim --version 2>/dev/null | head -1 || true)
luajit_version=$(luajit -v 2>&1 | head -1 || true)
ocaml_version=$(opam exec -- ocamlc -version 2>/dev/null || ocamlc -version 2>/dev/null || true)
dotnet_version=$(dotnet --version 2>/dev/null || true)
dotnet_runtime=$(dotnet --list-runtimes 2>/dev/null | awk '$1 == "Microsoft.NETCore.App" { print $2; exit }' || true)
fsharp_tfm=$(sed -n 's:.*<TargetFramework>\(.*\)</TargetFramework>.*:\1:p' \
  "$ROOT/fsharp/widget_factory/WidgetFactory.fsproj" | head -n 1)
if [[ -z "$fsharp_tfm" ]]; then
  echo "run_all.sh: could not read the F# target framework" >&2
  exit 1
fi
python_version=$(python3 --version 2>&1 || true)
cc_version=$(cc --version 2>/dev/null | head -1 || true)

{
  echo "date_utc: $(date -u +%Y-%m-%dT%H:%M:%SZ)"
  echo "iterations: $ITERATIONS"
  echo "uname: $(uname -a)"
  echo "cpu_model: $cpu_model"
  echo "cpu_count: $cpu_count"
  echo "cpu_governor: $governor"
  echo "cpu_turbo: $turbo"
  echo "nim: $nim_version"
  echo "luajit: $luajit_version"
  echo "ocaml: $ocaml_version"
  echo "dotnet: $dotnet_version"
  echo "dotnet_runtime: $dotnet_runtime"
  echo "fsharp_tfm: $fsharp_tfm"
  echo "python: $python_version"
  echo "cc: $cc_version"
  echo "libraven: $RAVEN_SHARED"
  echo "libraven_bytes: $(file_bytes "$RAVEN_SHARED")"
  echo "libraven_sha256: $(sha256_file "$RAVEN_SHARED")"
  echo "libraven_static: $RAVEN_STATIC"
  echo "libraven_static_bytes: $(file_bytes "$RAVEN_STATIC")"
  echo "libraven_static_sha256: $(sha256_file "$RAVEN_STATIC")"
} > "$HERE/environment.txt"

OUT="$HERE/results.csv"
echo "variant,iteration,elapsed_s,peak_rss_kb,binary_bytes,binary_stripped_bytes,json" > "$OUT"

cleanup() { rm -f "$HERE"/.time.* "$HERE"/.out.* "$HERE"/.err.*; }
trap cleanup EXIT

FAILED=0
run_one() {
  local name=$1; shift
  # remaining args: command...
  local binary_bytes binary_stripped_bytes i
  binary_bytes=$(binary_bytes_for "$name")
  if ! [[ "$binary_bytes" =~ ^[1-9][0-9]*$ ]]; then
    echo "run_all.sh: cannot measure binary size for $name (got '$binary_bytes')" >&2
    FAILED=1
    binary_bytes=0
  fi
  binary_stripped_bytes=$(binary_stripped_bytes_for "$name")
  if ! [[ "$binary_stripped_bytes" =~ ^[1-9][0-9]*$ ]]; then
    echo "run_all.sh: cannot measure stripped binary size for $name (got '$binary_stripped_bytes')" >&2
    FAILED=1
    binary_stripped_bytes=0
  elif (( binary_bytes > 0 && binary_stripped_bytes > binary_bytes )); then
    echo "run_all.sh: stripped size for $name exceeds raw size" >&2
    FAILED=1
    binary_stripped_bytes=0
  fi
  for i in $(seq 1 "$ITERATIONS"); do
    local tfile="$HERE/.time.$name.$i"
    local ofile="$HERE/.out.$name.$i"
    local efile="$HERE/.err.$name.$i"
    local rc=0 timing json
    if /usr/bin/time -f "%e,%M" -o "$tfile" "$@" >"$ofile" 2>"$efile"; then
      rc=0
    else
      rc=$?
    fi
    timing=$(cat "$tfile" 2>/dev/null || true)
    json=$(grep -o 'bench: .*' "$ofile" | sed 's/^bench: //' || true)
    json_csv=${json//\"/\"\"}
    printf '%s,%s,%s,%s,%s,"%s"\n' "$name" "$i" "$timing" "$binary_bytes" "$binary_stripped_bytes" "$json_csv" >> "$OUT"
    echo "$name iter $i: $timing  $json" >&2
    if (( rc != 0 )) || [[ -z "$json" ]]; then
      FAILED=1
      echo "run_all.sh: $name iteration $i failed (exit $rc)" >&2
      sed -n '1,20p' "$efile" >&2 || true
    fi
  done
}

if (( BUILD )); then
  echo "run_all.sh: building benchmark samples" >&2
  (cd "$ROOT/c/widget_factory" && \
    RAVEN_DIR="$SHARED_INCLUDE_ROOT" RAVEN_LIBRARY="$RAVEN_SHARED" ./build.sh)
  # build.sh always writes "widget_factory": keep the static one, then rebuild
  # the shared one so both binaries are the intended variants.
  (cd "$ROOT/nim/widget_factory" && \
    RAVEN_DIR="$RAVEN_CHECKOUT" RAVEN_LIB_DIR="$STATIC_LIB_DIR" ./build.sh --static && \
    cp widget_factory widget_factory_static && \
    RAVEN_DIR="$RAVEN_CHECKOUT" RAVEN_LIB_DIR="$SHARED_LIB_DIR" ./build.sh)
  (cd "$ROOT/ocaml/widget_factory" && \
    RAVEN_DIR="$RAVEN_CHECKOUT" RAVEN_LIBRARY="$RAVEN_SHARED" ./build.sh --test)
  if [[ -n "$STATIC_PREFIX" ]]; then
    (cd "$ROOT/ocaml/widget_factory" && \
      RAVEN_DIR="$RAVEN_CHECKOUT" RAVEN_STATIC_PREFIX="$STATIC_PREFIX" ./build.sh --static --test)
  else
    (cd "$ROOT/ocaml/widget_factory" && \
      RAVEN_DIR="$RAVEN_CHECKOUT" ./build.sh --static --test)
  fi
  (cd "$ROOT/fsharp/widget_factory" && \
    dotnet publish WidgetFactory.fsproj -c Release -r linux-x64 --self-contained true)
  cp "$RAVEN_SHARED" "$ROOT/fsharp/widget_factory/bin/Release/$fsharp_tfm/linux-x64/publish/libraven.so"
  cp "$RAVEN_SHARED" "$ROOT/fsharp/widget_factory/bin/Release/$fsharp_tfm/linux-x64/libraven.so"
  (cd "$ROOT/fsharp/widget_factory" && \
    dotnet publish WidgetFactory.fsproj -c Release -r linux-x64 --self-contained true \
      -p:RavenStatic=true -p:RavenStaticLibrary="$RAVEN_STATIC" \
      -o "$ROOT/fsharp/widget_factory/bin/Static/linux-x64")
fi

# Direct C baseline (run from its folder so relative assets resolve)
run_one "c-direct" bash -c "cd \"$ROOT/c/widget_factory\" && exec env BENCH_VARIANT=direct \"$ROOT/c/widget_factory/widget_factory\" --bench"

# Nim shared (run from its folder so relative assets resolve)
run_one "nim-shared" bash -c "cd \"$ROOT/nim/widget_factory\" && exec env BENCH_VARIANT=shared \"$ROOT/nim/widget_factory/widget_factory\" --bench"

# Nim static
run_one "nim-static" bash -c "cd \"$ROOT/nim/widget_factory\" && exec env BENCH_VARIANT=static \"$ROOT/nim/widget_factory/widget_factory_static\" --bench"

# LuaJIT
run_one "luajit" bash -c "cd \"$ROOT/luajit/widget_factory\" && exec env RAVEN_LIBRARY=\"$RAVEN_SHARED\" LUA_PATH=\"$BINDINGS_DIR/luajit/?.lua;$BINDINGS_DIR/luajit/?/init.lua\" BENCH_VARIANT=shared luajit \"$ROOT/luajit/widget_factory/widget_factory.lua\" --bench"

# OCaml dynamic
run_one "ocaml-dynamic" bash -c "cd \"$ROOT/ocaml/widget_factory\" && exec env RAVEN_LIBRARY=\"$RAVEN_SHARED\" BENCH_VARIANT=dynamic \"$ROOT/ocaml/widget_factory/_build/dune-widget_factory/default/widget_factory.exe\" --bench"

# OCaml static
run_one "ocaml-static" bash -c "cd \"$ROOT/ocaml/widget_factory\" && exec env BENCH_VARIANT=static \"$ROOT/ocaml/widget_factory/_build/dune-widget_factory_static/default/widget_factory_static.exe\" --bench"

# F# JIT
run_one "fsharp-jit" env RAVEN_LIBRARY="$RAVEN_SHARED" BENCH_VARIANT=jit DOTNET_ROLL_FORWARD=Major \
  dotnet "$ROOT/fsharp/widget_factory/bin/Release/$fsharp_tfm/linux-x64/WidgetFactory.dll" --bench

# F# AOT shared
run_one "fsharp-aot-shared" env RAVEN_LIBRARY="$RAVEN_SHARED" BENCH_VARIANT=aot \
  "$ROOT/fsharp/widget_factory/bin/Release/$fsharp_tfm/linux-x64/publish/WidgetFactory" --bench

# F# AOT static
run_one "fsharp-aot-static" env BENCH_VARIANT=static \
  "$ROOT/fsharp/widget_factory/bin/Static/linux-x64/WidgetFactory" --bench

if (( FAILED )); then
  echo "run_all.sh: one or more benchmark iterations failed" >&2
  exit 1
fi

echo "results: $OUT"
