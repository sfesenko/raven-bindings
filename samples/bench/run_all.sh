#!/usr/bin/env bash
# Run the Raven widget-factory benchmark across implementations.
#
#   ./run_all.sh            use existing builds
#   ./run_all.sh --build    rebuild first
#   ./run_all.sh --iterations N
set -euo pipefail

HERE=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
ROOT=$(cd -- "$HERE/.." && pwd)
ITERATIONS=5
BUILD=0

while [[ $# -gt 0 ]]; do
  case "$1" in
    --build) BUILD=1 ;;
    --iterations) ITERATIONS=$2; shift ;;
    *) echo "unknown arg: $1" >&2; exit 2 ;;
  esac
  shift
done

RAVEN_SHARED=/home/sfesenko/build/lua/imgui/Raven/build-shared/libraven.so
RAVEN_STATIC=${RAVEN_STATIC:-/home/sfesenko/build/lua/imgui/Raven/build/libraven.a}
if [[ ! -f "$RAVEN_STATIC" ]]; then
  RAVEN_STATIC=/home/sfesenko/build/lua/imgui/Raven/build-static/libraven.a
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
  wc -c < "$1" 2>/dev/null | tr -d ' ' || echo unknown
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
echo "variant,iteration,elapsed_s,peak_rss_kb,json" > "$OUT"

run_one() {
  local name=$1; shift
  # remaining args: command...
  local i
  for i in $(seq 1 "$ITERATIONS"); do
    local tfile="$HERE/.time.$name.$i"
    local ofile="$HERE/.out.$name.$i"
    local efile="$HERE/.err.$name.$i"
    /usr/bin/time -f "%e,%M" -o "$tfile" "$@" >"$ofile" 2>"$efile" || true
    local timing json
    timing=$(cat "$tfile")
    json=$(grep -o 'bench: .*' "$ofile" | sed 's/^bench: //')
    json_csv=${json//\"/\"\"}
    printf '%s,%s,%s,"%s"\n' "$name" "$i" "$timing" "$json_csv" >> "$OUT"
    echo "$name iter $i: $timing  $json" >&2
  done
}

if (( BUILD )); then
  (cd "$ROOT/c/widget_factory" && ./build.sh >/dev/null 2>&1)
  # build.sh always writes "widget_factory": keep the static one, then rebuild
  # the shared one so both binaries are the intended variants.
  (cd "$ROOT/nim/widget_factory" && ./build.sh --static >/dev/null 2>&1 && cp widget_factory widget_factory_static && ./build.sh >/dev/null 2>&1)
  (cd "$ROOT/ocaml/widget_factory" && ./build.sh --test >/dev/null 2>&1)
  (cd "$ROOT/ocaml/widget_factory" && ./build.sh --static --test >/dev/null 2>&1)
  (cd "$ROOT/fsharp/widget_factory" && dotnet publish WidgetFactory.fsproj -c Release -r linux-x64 --self-contained true >/dev/null 2>&1)
  cp "$RAVEN_SHARED" "$ROOT/fsharp/widget_factory/bin/Release/net10.0/linux-x64/publish/libraven.so"
  cp "$RAVEN_SHARED" "$ROOT/fsharp/widget_factory/bin/Release/net10.0/linux-x64/libraven.so"
  (cd "$ROOT/fsharp/widget_factory" && dotnet publish WidgetFactory.fsproj -c Release -r linux-x64 --self-contained true \
    -p:RavenStatic=true -p:RavenStaticLibrary="$RAVEN_STATIC" \
    -o "$ROOT/fsharp/widget_factory/bin/Static/linux-x64" >/dev/null 2>&1)
fi

# Direct C baseline (run from its folder so relative assets resolve)
run_one "c-direct" bash -c "cd \"$ROOT/c/widget_factory\" && exec env BENCH_VARIANT=direct \"$ROOT/c/widget_factory/widget_factory\" --bench"

# Nim shared (run from its folder so relative assets resolve)
run_one "nim-shared" bash -c "cd \"$ROOT/nim/widget_factory\" && exec env BENCH_VARIANT=shared \"$ROOT/nim/widget_factory/widget_factory\" --bench"

# Nim static
run_one "nim-static" bash -c "cd \"$ROOT/nim/widget_factory\" && exec env BENCH_VARIANT=static \"$ROOT/nim/widget_factory/widget_factory_static\" --bench"

# LuaJIT
run_one "luajit" bash -c "cd \"$ROOT/luajit/widget_factory\" && exec env RAVEN_LIBRARY=\"$RAVEN_SHARED\" LUA_PATH=\"/home/sfesenko/build/lua/imgui/Raven/bindings/luajit/?.lua;/home/sfesenko/build/lua/imgui/Raven/bindings/luajit/?/init.lua\" BENCH_VARIANT=shared luajit \"$ROOT/luajit/widget_factory/widget_factory.lua\" --bench"

# OCaml dynamic
run_one "ocaml-dynamic" bash -c "cd \"$ROOT/ocaml/widget_factory\" && exec env RAVEN_LIBRARY=\"$RAVEN_SHARED\" BENCH_VARIANT=dynamic \"$ROOT/ocaml/widget_factory/_build/dune-widget_factory/default/widget_factory.exe\" --bench"

# OCaml static
run_one "ocaml-static" bash -c "cd \"$ROOT/ocaml/widget_factory\" && exec env BENCH_VARIANT=static \"$ROOT/ocaml/widget_factory/_build/dune-widget_factory_static/default/widget_factory_static.exe\" --bench"

# F# JIT
run_one "fsharp-jit" env RAVEN_LIBRARY="$RAVEN_SHARED" BENCH_VARIANT=jit DOTNET_ROLL_FORWARD=Major \
  dotnet "$ROOT/fsharp/widget_factory/bin/Release/net10.0/linux-x64/WidgetFactory.dll" --bench

# F# AOT shared
run_one "fsharp-aot-shared" env RAVEN_LIBRARY="$RAVEN_SHARED" BENCH_VARIANT=aot \
  "$ROOT/fsharp/widget_factory/bin/Release/net10.0/linux-x64/publish/WidgetFactory" --bench

# F# AOT static
run_one "fsharp-aot-static" env BENCH_VARIANT=static \
  "$ROOT/fsharp/widget_factory/bin/Static/linux-x64/WidgetFactory" --bench

echo "results: $OUT"
