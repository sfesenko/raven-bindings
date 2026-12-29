#!/usr/bin/env bash
# Run a sample or the benchmark.
#
#   scripts/samples.sh fsharp  {widget_factory|counter_elmish} [--test] [--bench] [--static]
#   scripts/samples.sh ocaml   {widget_factory|custom_widget} [--test] [--static]
#   scripts/samples.sh luajit  {calc|dreamdeck|paperterminal|widget_factory} [options]
#   scripts/samples.sh c       widget_factory
#   scripts/samples.sh nim     widget_factory [--shared|--static] [--run|--test] [--debug|--release]
#   scripts/samples.sh bench   run [--build] [--iterations N]
#   scripts/samples.sh bench   report [--build-raven] [--iterations N]
set -euo pipefail

ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
SAMPLES="$ROOT/samples"
BENCH="$SAMPLES/bench"
SELF="$ROOT/scripts/samples.sh"
source "$ROOT/scripts/lib/common.sh"

usage() {
  sed -n '2,10p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'
}

samples_fsharp() {
  local sample=$1
  shift
  local here="$SAMPLES/fsharp/$sample"
  local project namespace binary
  case "$sample" in
    widget_factory)
      project=WidgetFactory.fsproj
      namespace=WidgetFactory
      binary=WidgetFactory
      ;;
    counter_elmish)
      project=CounterElmish.fsproj
      namespace=CounterElmish
      binary=CounterElmish
      ;;
    *)
      echo "samples.sh: unknown F# sample: $sample" >&2
      exit 2
      ;;
  esac

  local raven_dir=${RAVEN_DIR:-"$ROOT/Raven"}
  raven_dir=$(cd -- "$raven_dir" && pwd)
  local raven_lib_dir=${RAVEN_LIB_DIR:-"$raven_dir/build-shared"}
  local args=() static=0 arg
  for arg in "$@"; do
    case "$arg" in
      --test) args+=("$arg") ;;
      --bench)
        if [[ "$sample" != widget_factory ]]; then
          echo "samples.sh: --bench is not supported for $sample" >&2
          exit 2
        fi
        args+=("$arg")
        ;;
      --static) static=1 ;;
      -h|--help) usage; exit 0 ;;
      *) echo "samples.sh: unknown option: $arg" >&2; exit 2 ;;
    esac
  done

  if ! command -v dotnet >/dev/null 2>&1; then
    echo "samples.sh: the .NET 11 SDK (or later) is required" >&2
    exit 1
  fi

  echo "xmlgen: checking Ui.fs against ui.xml"
  dotnet run \
    --project "$ROOT/bindings/fsharp/tools/XmlGen/XmlGen.fsproj" \
    -c Release \
    -- \
    --input "$here/ui.xml" \
    --output "$here/Ui.fs" \
    --namespace "$namespace" \
    --check

  if [[ "$sample" == widget_factory ]]; then
    local pattern
    for pattern in 'Dictionary<string, Widget>' 'Widget.find' 'widget "'; do
      if grep -q -- "$pattern" "$here/Program.fs"; then
        echo "samples.sh: Program.fs still contains: $pattern" >&2
        exit 1
      fi
    done
  fi

  if [[ "$static" -eq 1 ]]; then
    local rid
    if [[ -n "${RAVEN_STATIC_RID:-}" ]]; then
      rid=$RAVEN_STATIC_RID
    else
      local os_name arch
      os_name=$(uname -s)
      arch=$(uname -m)
      case "$os_name" in
        Linux)
          case "$arch" in
            x86_64|amd64) rid=linux-x64 ;;
            aarch64|arm64) rid=linux-arm64 ;;
            *) echo "samples.sh: unsupported Linux architecture: $arch; set RAVEN_STATIC_RID" >&2; exit 1 ;;
          esac
          ;;
        Darwin)
          case "$arch" in
            x86_64|amd64) rid=osx-x64 ;;
            arm64|aarch64) rid=osx-arm64 ;;
            *) echo "samples.sh: unsupported macOS architecture: $arch; set RAVEN_STATIC_RID" >&2; exit 1 ;;
          esac
          ;;
        MINGW*|MSYS*|CYGWIN*)
          case "$arch" in
            x86_64|amd64) rid=win-x64 ;;
            aarch64|arm64) rid=win-arm64 ;;
            *) echo "samples.sh: unsupported Windows architecture: $arch; set RAVEN_STATIC_RID" >&2; exit 1 ;;
          esac
          ;;
        *)
          echo "samples.sh: unsupported platform: $os_name; set RAVEN_STATIC_RID" >&2
          exit 1
          ;;
      esac
    fi

    local candidates=() candidate lib=
    if [[ -n "${RAVEN_STATIC_LIB:-}" ]]; then
      candidates=("$RAVEN_STATIC_LIB")
    else
      case "$(uname -s)" in
        MINGW*|MSYS*|CYGWIN*)
          candidates=(
            "$raven_dir/build-static/raven.lib"
            "$raven_dir/build-static/Release/raven.lib"
            "$raven_dir/build/raven.lib"
            "$raven_dir/build/Release/raven.lib"
            "$raven_dir/build-static/libraven.a"
            "$raven_dir/build/libraven.a"
          )
          ;;
        *)
          candidates=(
            "$raven_dir/build-static/libraven.a"
            "$raven_dir/build/libraven.a"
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
      echo "samples.sh: no static Raven archive found" >&2
      for candidate in "${candidates[@]}"; do
        echo "        tried: $candidate" >&2
      done
      echo "        build one with -DRAVEN_BUILD_SHARED=OFF, or set RAVEN_STATIC_LIB." >&2
      exit 1
    fi

    case "$lib" in
      *.a|*.lib) ;;
      *) echo "samples.sh: not a static archive: $lib" >&2; exit 1 ;;
    esac

    local output="$here/bin/Static/$rid"
    rm -rf -- "$output"
    echo "static: publishing $rid with $lib"
    if ! dotnet publish "$here/$project" \
        --configuration Release \
        --runtime "$rid" \
        --self-contained \
        --output "$output" \
        --nologo \
        -p:PublishAot=true \
        -p:RavenStatic=true \
        -p:RavenStaticLibrary="$lib"; then
      echo "samples.sh: static publish failed (is the Native AOT toolchain installed?)" >&2
      exit 1
    fi

    local shared
    for shared in libraven.so libraven.dylib raven.dll; do
      if [[ -e "$output/$shared" ]]; then
        echo "samples.sh: static publish contains the shared library $shared" >&2
        exit 1
      fi
    done

    local binary_path="$output/$binary"
    if [[ ! -x "$binary_path" && -f "$binary_path.exe" ]]; then
      binary_path="$binary_path.exe"
    fi
    if [[ ! -x "$binary_path" && ! -f "$binary_path" ]]; then
      echo "samples.sh: static publish did not produce a native executable" >&2
      exit 1
    fi

    unset RAVEN_LIBRARY RAVEN_LIB_DIR
    export BENCH_VARIANT=${BENCH_VARIANT:-static}
    echo "static: running $binary_path"
    cd "$here"
    exec "$binary_path" ${args[@]+"${args[@]}"}
  fi

  local library
  if [[ -n "${RAVEN_LIBRARY:-}" ]]; then
    library=$RAVEN_LIBRARY
  else
    case "$(uname -s)" in
      Linux) library="$raven_lib_dir/libraven.so" ;;
      Darwin) library="$raven_lib_dir/libraven.dylib" ;;
      MINGW*|MSYS*|CYGWIN*)
        library=
        local candidate
        for candidate in \
          "$raven_lib_dir/raven.dll" \
          "$raven_lib_dir/bin/Release/raven.dll" \
          "$raven_lib_dir/bin/raven.dll" \
          "$raven_lib_dir/bin/Debug/raven.dll"; do
          if [[ -f "$candidate" ]]; then
            library=$candidate
            break
          fi
        done
        library=${library:-"$raven_lib_dir/raven.dll"}
        ;;
      *) echo "samples.sh: set RAVEN_LIBRARY on this platform" >&2; exit 1 ;;
    esac
  fi

  if [[ ! -f "$library" ]]; then
    echo "samples.sh: no shared Raven library at $library" >&2
    echo "        build Raven with -DRAVEN_BUILD_SHARED=ON, or set RAVEN_LIBRARY." >&2
    exit 1
  fi

  dotnet build "$here/$project" --configuration Release --nologo
  local output="$here/bin/Release/net11.0"
  local name
  name=$(basename -- "$library")
  if [[ ! "$library" -ef "$output/$name" ]]; then
    cp -- "$library" "$output/$name"
  fi

  export RAVEN_LIBRARY="$library"
  export DOTNET_ROLL_FORWARD=${DOTNET_ROLL_FORWARD:-Major}
  cd "$here"
  exec dotnet "$output/$binary.dll" ${args[@]+"${args[@]}"}
}

samples_ocaml() {
  local sample=$1
  shift
  local here="$SAMPLES/ocaml/$sample"
  local exe static_exe pilot=0
  case "$sample" in
    widget_factory)
      exe=widget_factory
      static_exe=widget_factory_static
      pilot=1
      ;;
    custom_widget)
      exe=custom_widget
      static_exe=custom_widget_static
      ;;
    *)
      echo "samples.sh: unknown OCaml sample: $sample" >&2
      exit 2
      ;;
  esac

  local raven_dir=${RAVEN_DIR:-"$ROOT/Raven"}
  raven_dir=$(cd -- "$raven_dir" && pwd)
  local binding_dir="$ROOT/bindings/ocaml"
  local test_args=() static=0 arg
  for arg in "$@"; do
    case "$arg" in
      --test) test_args=(--test) ;;
      --static) static=1 ;;
      --run) ;;
      -h|--help) usage; exit 0 ;;
      *) echo "samples.sh: unknown option: $arg" >&2; exit 2 ;;
    esac
  done

  eval "$(opam env 2>/dev/null || true)"
  prefer_msys2_toolchain

  local prefix current_exe
  if [[ "$static" -eq 1 ]]; then
    prefix="$here/_build/ocaml-prefix-static"
    if [[ -n "${RAVEN_STATIC_PREFIX:-}" \
          && -f "$RAVEN_STATIC_PREFIX/lib/pkgconfig/raven.pc" \
          && -f "$RAVEN_STATIC_PREFIX/lib/libraven.a" ]]; then
      :
    else
      RAVEN_STATIC_PREFIX=${RAVEN_STATIC_PREFIX:-"$here/_build/raven-static-prefix"}
      if [[ ! -f "$raven_dir/build/libraven.a" ]]; then
        echo "samples.sh: build Raven first: cmake -S \"$raven_dir\" -B \"$raven_dir/build\"" >&2
        exit 1
      fi
      rm -rf "$RAVEN_STATIC_PREFIX"
      cmake --install "$raven_dir/build" --prefix "$RAVEN_STATIC_PREFIX" >/dev/null
    fi
    local pkg_config_path
    pkg_config_path=$(to_native_path "$RAVEN_STATIC_PREFIX/lib/pkgconfig")
    if [[ -n "${PKG_CONFIG_PATH:-}" ]]; then
      pkg_config_path="$pkg_config_path$(path_list_sep)$PKG_CONFIG_PATH"
    fi
    export PKG_CONFIG_PATH="$pkg_config_path"
    (cd "$binding_dir" && dune build @install)
    if ((${#test_args[@]} > 0)); then
      (cd "$binding_dir" && RAVEN_STATIC_TESTS=1 dune runtest)
    fi
    (cd "$binding_dir" && dune install --prefix "$prefix" raven-gui raven-gui-static >/dev/null)
    current_exe=$static_exe
  else
    prefix="$here/_build/ocaml-prefix-dynamic"
    local raven_library=${RAVEN_LIBRARY:-"$raven_dir/build-shared/libraven.so"}
    if [[ ! -e "$raven_library" ]]; then
      echo "samples.sh: no $raven_library; build Raven with -DRAVEN_BUILD_SHARED=ON" >&2
      exit 1
    fi
    export RAVEN_LIBRARY="$raven_library"
    (cd "$binding_dir" && dune build -p raven-gui @install)
    (cd "$binding_dir" && dune install --prefix "$prefix" -p raven-gui >/dev/null)
    if ((${#test_args[@]} > 0)); then
      (cd "$binding_dir" && dune runtest)
    fi
    current_exe=$exe
  fi

  local ocaml_path
  ocaml_path=$(to_native_path "$prefix/lib")
  if [[ -n "${OCAMLPATH:-}" ]]; then
    ocaml_path="$ocaml_path$(path_list_sep)$OCAMLPATH"
  fi
  export OCAMLPATH="$ocaml_path"
  cd "$here"
  eval "$(opam env 2>/dev/null || true)"
  prefer_msys2_toolchain

  local targets=("./$current_exe.exe")
  if [[ "$static" -eq 1 && ${#test_args[@]} -gt 0 && "$pilot" -eq 1 ]]; then
    targets+=("./direct_pilot_test.exe")
  fi
  dune build --root "$here" --build-dir "$here/_build/dune-$current_exe" "${targets[@]}"
  if [[ "$static" -eq 1 && ${#test_args[@]} -gt 0 && "$pilot" -eq 1 ]]; then
    RAVEN_HEADLESS=1 "$here/_build/dune-$current_exe/default/direct_pilot_test.exe"
  fi
  exec "$here/_build/dune-$current_exe/default/$current_exe.exe" ${test_args[@]+"${test_args[@]}"}
}

samples_luajit() {
  local sample=$1
  shift
  local here="$SAMPLES/luajit/$sample"
  case "$sample" in
    calc|dreamdeck|paperterminal|widget_factory) ;;
    *) echo "samples.sh: unknown LuaJIT sample: $sample" >&2; exit 2 ;;
  esac

  local raven_dir=${RAVEN_DIR:-"$ROOT/Raven"}
  raven_dir=$(cd -- "$raven_dir" && pwd)
  local raven_library=${RAVEN_LIBRARY:-}
  if [[ -z "$raven_library" ]]; then
    case "$(uname -s)" in
      Linux) raven_library="$raven_dir/build-shared/libraven.so" ;;
      Darwin) raven_library="$raven_dir/build-shared/libraven.dylib" ;;
      MINGW*|MSYS*|CYGWIN*)
        raven_library=$(find_in_dir "$raven_dir/build-shared" \
          bin/raven.dll raven.dll bin/Release/raven.dll || true)
        raven_library=${raven_library:-"$raven_dir/build-shared/bin/raven.dll"}
        ;;
      *) echo "samples.sh: set RAVEN_LIBRARY on this platform" >&2; exit 1 ;;
    esac
  fi
  if [[ ! -e "$raven_library" ]]; then
    echo "samples.sh: no $raven_library" >&2
    echo "        build Raven with -DRAVEN_BUILD_SHARED=ON, or set RAVEN_LIBRARY." >&2
    exit 1
  fi

  export RAVEN_LIBRARY="$raven_library"
  cd "$here"
  local lua_path="../../../bindings/luajit/?.lua;../../../bindings/luajit/?/init.lua"
  if [[ "$sample" == calc ]]; then
    lua_path="./?.lua;$lua_path"
  fi
  export LUA_PATH="$lua_path;${LUA_PATH:-;;}"

  case "$sample" in
    calc)
      if [[ "${1:-}" == "--test" ]]; then
        fennel --compile calc.fnl >/dev/null
        exec luajit selftest.lua
      fi
      if [[ "${1:-}" == "--fennel" ]]; then
        exec fennel calc.fnl
      fi
      exec luajit calc.lua "$@"
      ;;
    dreamdeck|paperterminal)
      if [[ "${1:-}" == "--test" ]]; then
        exec luajit selftest.lua
      fi
      exec luajit "$sample.lua" "$@"
      ;;
    widget_factory)
      exec luajit widget_factory.lua "$@"
      ;;
  esac
}

samples_c() {
  local sample=$1
  shift
  if [[ "$sample" != widget_factory ]]; then
    echo "samples.sh: unknown C sample: $sample" >&2
    exit 2
  fi
  local arg
  for arg in "$@"; do
    case "$arg" in
      -h|--help) usage; exit 0 ;;
      *) echo "samples.sh: unknown option: $arg" >&2; exit 2 ;;
    esac
  done

  local here="$SAMPLES/c/widget_factory"
  local raven_dir=${RAVEN_DIR:-"$ROOT/Raven"}
  raven_dir=$(cd -- "$raven_dir" && pwd)
  local cc=${CC:-cc}
  if ! command -v "$cc" >/dev/null 2>&1 && command -v gcc >/dev/null 2>&1; then
    cc=gcc
  fi

  local raven_library=${RAVEN_LIBRARY:-}
  if [[ -z "$raven_library" ]]; then
    case "$(uname -s)" in
      Linux) raven_library="$raven_dir/build-shared/libraven.so" ;;
      Darwin) raven_library="$raven_dir/build-shared/libraven.dylib" ;;
      MINGW*|MSYS*|CYGWIN*)
        raven_library=$(find_in_dir "$raven_dir/build-shared" \
          bin/raven.dll raven.dll bin/Release/raven.dll || true)
        raven_library=${raven_library:-"$raven_dir/build-shared/bin/raven.dll"}
        ;;
      *) echo "samples.sh: set RAVEN_LIBRARY on this platform" >&2; exit 1 ;;
    esac
  fi
  if [[ ! -f "$raven_library" ]]; then
    echo "samples.sh: no $raven_library; build Raven with -DRAVEN_BUILD_SHARED=ON" >&2
    exit 1
  fi

  local lib_dir
  if [[ -n "${RAVEN_LIB_DIR:-}" ]]; then
    lib_dir=$(cd -- "$RAVEN_LIB_DIR" && pwd)
  else
    lib_dir=$(cd -- "$(dirname -- "$raven_library")" && pwd)
    if ! has_c_import_lib "$lib_dir"; then
      local candidate
      for candidate in "$lib_dir/../lib" "$lib_dir/.."; do
        if [[ -d "$candidate" ]] && has_c_import_lib "$candidate"; then
          lib_dir=$(cd -- "$candidate" && pwd)
          break
        fi
      done
    fi
  fi

  local cflags=(-O2 -std=c11 -Wall -Wextra -Wpedantic -I "$raven_dir/include")
  local ldflags=(-L "$lib_dir" -lraven)
  local extra_libs=(-lm)
  case "$(uname -s)" in
    MINGW*|MSYS*|CYGWIN*) cflags+=(-DRAVEN_USE_DLL) ;;
    Linux)
      ldflags+=(-Wl,-rpath,"$lib_dir")
      extra_libs+=(-ldl)
      ;;
    *) ldflags+=(-Wl,-rpath,"$lib_dir") ;;
  esac

  local out="$here/widget_factory"
  case "$(uname -s)" in
    MINGW*|MSYS*|CYGWIN*)
      out="$out.exe"
      ;;
  esac
  "$cc" "${cflags[@]}" "$here/widget_factory.c" "${ldflags[@]}" "${extra_libs[@]}" -o "$out"

  case "$(uname -s)" in
    MINGW*|MSYS*|CYGWIN*) cp -- "$raven_library" "$here/raven.dll" ;;
  esac
}

has_c_import_lib() {
  local dir=$1
  [[ -e "$dir/libraven.dll.a" || -e "$dir/raven.lib" || -e "$dir/libraven.a" \
     || -e "$dir/libraven.so" || -e "$dir/libraven.dylib" ]]
}

samples_nim() {
  local sample=$1
  shift
  if [[ "$sample" != widget_factory ]]; then
    echo "samples.sh: unknown Nim sample: $sample" >&2
    exit 2
  fi
  local here="$SAMPLES/nim/widget_factory"
  local mode=shared run_app=0 test_app=0 build_type=release arg
  for arg in "$@"; do
    case "$arg" in
      --shared) mode=shared ;;
      --static) mode=static ;;
      --run) run_app=1 ;;
      --test) test_app=1 ;;
      --debug) build_type=debug ;;
      --release) build_type=release ;;
      -h|--help) usage; exit 0 ;;
      *) echo "samples.sh: unknown option: $arg" >&2; exit 2 ;;
    esac
  done

  local raven_dir=${RAVEN_DIR:-"$ROOT/Raven"}
  raven_dir=$(cd -- "$raven_dir" && pwd)
  local exe=widget_factory
  case "$(uname -s)" in
    MINGW*|MSYS*|CYGWIN*) exe=widget_factory.exe ;;
  esac

  local lib_dir link_flags=()
  if [[ "$mode" == shared ]]; then
    if [[ -n "${RAVEN_LIB_DIR:-}" ]]; then
      lib_dir=$RAVEN_LIB_DIR
    elif [[ -n "${RAVEN_LIBRARY:-}" ]]; then
      local raw_lib_dir candidate
      raw_lib_dir=$(cd -- "$(dirname -- "$RAVEN_LIBRARY")" && pwd)
      lib_dir=$raw_lib_dir
      for candidate in "$raw_lib_dir" "$raw_lib_dir/../lib" "$raw_lib_dir/.."; do
        if [[ -e "$candidate/libraven.dll.a" || -e "$candidate/raven.lib" \
              || -e "$candidate/libraven.a" || -e "$candidate/libraven.so" \
              || -e "$candidate/libraven.dylib" ]]; then
          lib_dir=$(cd -- "$candidate" && pwd)
          break
        fi
      done
    else
      lib_dir="$raven_dir/build-shared"
    fi
    if [[ -n "${RAVEN_LIBRARY:-}" ]]; then
      if [[ ! -f "$RAVEN_LIBRARY" ]]; then
        echo "samples.sh: no shared Raven library at $RAVEN_LIBRARY" >&2
        exit 1
      fi
    else
      case "$(uname -s)" in
        Linux)
          [[ -e "$lib_dir/libraven.so" ]] || {
            echo "samples.sh: no libraven.so in $lib_dir" >&2
            echo "          build Raven with -DRAVEN_BUILD_SHARED=ON, or set RAVEN_LIB_DIR." >&2
            exit 1
          }
          ;;
        Darwin)
          [[ -e "$lib_dir/libraven.dylib" ]] || {
            echo "samples.sh: no libraven.dylib in $lib_dir" >&2
            echo "          build Raven with -DRAVEN_BUILD_SHARED=ON, or set RAVEN_LIB_DIR." >&2
            exit 1
          }
          ;;
        MINGW*|MSYS*|CYGWIN*)
          [[ -e "$lib_dir/libraven.dll.a" || -e "$lib_dir/raven.lib" || -e "$lib_dir/libraven.a" ]] || {
            echo "samples.sh: no raven import library in $lib_dir" >&2
            echo "          build Raven with -DRAVEN_BUILD_SHARED=ON, or set RAVEN_LIB_DIR." >&2
            exit 1
          }
          ;;
        *)
          echo "samples.sh: set RAVEN_LIBRARY/RAVEN_LIB_DIR on this platform" >&2
          exit 1
          ;;
      esac
    fi
  else
    lib_dir=${RAVEN_LIB_DIR:-"$raven_dir/build"}
    if [[ ! -e "$lib_dir/libraven.a" ]]; then
      echo "samples.sh: no libraven.a in $lib_dir" >&2
      echo "          build Raven as a static library, or set RAVEN_LIB_DIR." >&2
      exit 1
    fi
    case "$(uname -s)" in
      Linux) link_flags=(--passL:-lX11 --passL:-lm --passL:-ldl --passL:-lpthread) ;;
      Darwin)
        link_flags=(
          --passL:-framework --passL:AppKit
          --passL:-framework --passL:QuartzCore
          --passL:-framework --passL:Metal
          --passL:-framework --passL:UserNotifications
          --passL:-framework --passL:Foundation
          --passL:-framework --passL:CoreFoundation
          --passL:-lobjc
        )
        ;;
      MINGW*|MSYS*|CYGWIN*)
        link_flags=(
          --passL:-lwinhttp --passL:-luser32 --passL:-lgdi32 --passL:-lshell32
          --passL:-lcomdlg32 --passL:-lole32 --passL:-loleaut32 --passL:-luuid
          --passL:-ladvapi32
        )
        ;;
      *)
        echo "samples.sh: set static link dependencies on this platform" >&2
        exit 1
        ;;
    esac
  fi

  lib_dir=$(cd -- "$lib_dir" && pwd)
  export RAVEN_DIR="$(to_native_path "$raven_dir")"
  export RAVEN_LIB_DIR="$(to_native_path "$lib_dir")"
  local native_here
  native_here=$(to_native_path "$here")

  local nim_flags=(-d:"$build_type" --out:"$native_here/$exe")
  echo "samples.sh: $mode build, Raven in $lib_dir"
  if [[ "$mode" == shared ]]; then
    nim c "${nim_flags[@]}" "$native_here/widget_factory.nim"
  else
    nim c "${nim_flags[@]}" "${link_flags[@]}" "$native_here/widget_factory.nim"
  fi

  case "$(uname -s)" in
    MINGW*|MSYS*|CYGWIN*)
      local dll=${RAVEN_LIBRARY:-} candidate
      if [[ -z "$dll" ]]; then
        for candidate in \
          "$lib_dir/bin/raven.dll" \
          "$lib_dir/raven.dll" \
          "$lib_dir/../bin/raven.dll" \
          "$raven_dir/build-shared/bin/raven.dll"; do
          if [[ -f "$candidate" ]]; then
            dll=$candidate
            break
          fi
        done
      fi
      if [[ -n "$dll" && -f "$dll" ]]; then
        cp -- "$dll" "$here/raven.dll"
      fi
      ;;
  esac

  cd "$here"
  if ((test_app)); then
    "./$exe" --test
  elif ((run_app)); then
    "./$exe"
  fi
}

samples_bench() {
  local action=$1
  shift
  local iterations build=0 build_raven=0 report=0 arg
  case "$action" in
    run) iterations=5 ;;
    report)
      iterations=9
      report=1
      ;;
    *)
      echo "samples.sh: unknown benchmark action: $action" >&2
      exit 2
      ;;
  esac
  while [[ $# -gt 0 ]]; do
    case "$1" in
      --build)
        if ((report)); then
          echo "samples.sh: unknown arg: $1" >&2
          exit 2
        fi
        build=1
        ;;
      --build-raven)
        if ((!report)); then
          echo "samples.sh: unknown arg: $1" >&2
          exit 2
        fi
        build_raven=1
        ;;
      --iterations)
        [[ $# -ge 2 ]] || { echo "samples.sh: --iterations needs a value" >&2; exit 2; }
        iterations=$2
        shift
        ;;
      -h|--help) usage; exit 0 ;;
      *) echo "samples.sh: unknown arg: $1" >&2; exit 2 ;;
    esac
    shift
  done
  if ! [[ "$iterations" =~ ^[1-9][0-9]*$ ]]; then
    echo "samples.sh: --iterations must be a positive integer" >&2
    exit 2
  fi
  if ((report)); then
    build=1
    if ((build_raven)); then
      "$ROOT/scripts/build-raven.sh" both "$ROOT/.ci"
      export RAVEN_SHARED="$ROOT/.ci/raven-shared/lib/libraven.so"
      export RAVEN_STATIC="$ROOT/.ci/raven-static/lib/libraven.a"
    fi
  fi

  local raven_checkout=${RAVEN_DIR:-"$ROOT/Raven"}
  local raven_shared=${RAVEN_SHARED:-"$raven_checkout/build-shared/libraven.so"}
  local raven_static=${RAVEN_STATIC:-"$raven_checkout/build/libraven.a"}
  if [[ ! -f "$raven_static" ]]; then
    raven_static="$raven_checkout/build-static/libraven.a"
  fi

  absolute_file() {
    local path=$1
    (cd -- "$(dirname -- "$path")" && printf '%s/%s\n' "$PWD" "$(basename -- "$path")")
  }

  if [[ ! -f "$raven_shared" ]]; then
    echo "samples.sh: no shared libraven at $raven_shared" >&2
    exit 1
  fi
  if [[ ! -f "$raven_static" ]]; then
    echo "samples.sh: no static libraven at $raven_static" >&2
    exit 1
  fi
  raven_shared=$(absolute_file "$raven_shared")
  raven_static=$(absolute_file "$raven_static")
  raven_checkout=$(cd -- "$raven_checkout" && pwd)

  local shared_lib_dir static_lib_dir shared_include_root static_prefix=
  shared_lib_dir=$(dirname -- "$raven_shared")
  static_lib_dir=$(dirname -- "$raven_static")
  shared_include_root=$(dirname -- "$shared_lib_dir")
  if [[ ! -d "$shared_include_root/include" ]]; then
    shared_include_root="$raven_checkout"
  fi
  if [[ -f "$(dirname -- "$static_lib_dir")/lib/pkgconfig/raven.pc" ]]; then
    static_prefix=$(dirname -- "$static_lib_dir")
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

  local fsharp_tfm
  fsharp_tfm=$(sed -n 's:.*<TargetFramework>\(.*\)</TargetFramework>.*:\1:p' \
    "$SAMPLES/fsharp/widget_factory/WidgetFactory.fsproj" | head -n 1)
  if [[ -z "$fsharp_tfm" ]]; then
    echo "samples.sh: could not read the F# target framework" >&2
    exit 1
  fi

  native_binary_for() {
    case "$1" in
      c-direct) echo "$SAMPLES/c/widget_factory/widget_factory" ;;
      nim-shared) echo "$SAMPLES/nim/widget_factory/widget_factory" ;;
      nim-static) echo "$SAMPLES/nim/widget_factory/widget_factory_static" ;;
      ocaml-dynamic) echo "$SAMPLES/ocaml/widget_factory/_build/dune-widget_factory/default/widget_factory.exe" ;;
      ocaml-static) echo "$SAMPLES/ocaml/widget_factory/_build/dune-widget_factory_static/default/widget_factory_static.exe" ;;
      fsharp-aot-shared) echo "$SAMPLES/fsharp/widget_factory/bin/Release/$fsharp_tfm/linux-x64/publish/WidgetFactory" ;;
      fsharp-aot-static) echo "$SAMPLES/fsharp/widget_factory/bin/Static/linux-x64/WidgetFactory" ;;
      *) echo "" ;;
    esac
  }

  binary_bytes_for() {
    local path
    case "$1" in
      luajit)
        sum_file_bytes \
          "$SAMPLES/luajit/widget_factory/widget_factory.lua" \
          "$ROOT/bindings/luajit/raven.lua" \
          "$ROOT"/bindings/luajit/raven/*.lua ;;
      fsharp-jit)
        dir_bytes "$SAMPLES/fsharp/widget_factory/bin/Release/$fsharp_tfm/linux-x64" ;;
      *)
        path=$(native_binary_for "$1")
        if [[ -n "$path" ]]; then
          file_bytes "$path"
        else
          echo unknown
        fi
        ;;
    esac
  }

  binary_stripped_bytes_for() {
    local name=$1 path tmp size
    path=$(native_binary_for "$name")
    if [[ -z "$path" ]]; then
      case "$name" in
        luajit|fsharp-jit) binary_bytes_for "$name" ;;
        *) echo unknown ;;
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

  local cpu_model cpu_count governor turbo nim_version luajit_version
  local ocaml_version dotnet_version dotnet_runtime python_version cc_version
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
  python_version=$(python3 --version 2>&1 || true)
  cc_version=$(cc --version 2>/dev/null | head -1 || true)

  {
    echo "date_utc: $(date -u +%Y-%m-%dT%H:%M:%SZ)"
    echo "iterations: $iterations"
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
    echo "libraven: $raven_shared"
    echo "libraven_bytes: $(file_bytes "$raven_shared")"
    echo "libraven_sha256: $(sha256_file "$raven_shared")"
    echo "libraven_static: $raven_static"
    echo "libraven_static_bytes: $(file_bytes "$raven_static")"
    echo "libraven_static_sha256: $(sha256_file "$raven_static")"
  } > "$BENCH/environment.txt"

  local out="$BENCH/results.csv"
  echo "variant,iteration,elapsed_s,peak_rss_kb,binary_bytes,binary_stripped_bytes,json" > "$out"

  cleanup() { rm -f "$BENCH"/.time.* "$BENCH"/.out.* "$BENCH"/.err.*; }
  trap cleanup EXIT

  local failed=0
  run_one() {
    local name=$1
    shift
    local binary_bytes binary_stripped_bytes i
    binary_bytes=$(binary_bytes_for "$name")
    if ! [[ "$binary_bytes" =~ ^[1-9][0-9]*$ ]]; then
      echo "samples.sh: cannot measure binary size for $name (got '$binary_bytes')" >&2
      failed=1
      binary_bytes=0
    fi
    binary_stripped_bytes=$(binary_stripped_bytes_for "$name")
    if ! [[ "$binary_stripped_bytes" =~ ^[1-9][0-9]*$ ]]; then
      echo "samples.sh: cannot measure stripped binary size for $name (got '$binary_stripped_bytes')" >&2
      failed=1
      binary_stripped_bytes=0
    elif ((binary_bytes > 0 && binary_stripped_bytes > binary_bytes)); then
      echo "samples.sh: stripped size for $name exceeds raw size" >&2
      failed=1
      binary_stripped_bytes=0
    fi
    for ((i = 1; i <= iterations; i++)); do
      local tfile="$BENCH/.time.$name.$i"
      local ofile="$BENCH/.out.$name.$i"
      local efile="$BENCH/.err.$name.$i"
      local rc=0 timing json
      if /usr/bin/time -f "%e,%M" -o "$tfile" "$@" >"$ofile" 2>"$efile"; then
        rc=0
      else
        rc=$?
      fi
      timing=$(cat "$tfile" 2>/dev/null || true)
      json=$(grep -o 'bench: .*' "$ofile" | sed 's/^bench: //' || true)
      local json_csv=${json//\"/\"\"}
      printf '%s,%s,%s,%s,%s,"%s"\n' "$name" "$i" "$timing" "$binary_bytes" "$binary_stripped_bytes" "$json_csv" >> "$out"
      echo "$name iter $i: $timing  $json" >&2
      if ((rc != 0)) || [[ -z "$json" ]]; then
        failed=1
        echo "samples.sh: $name iteration $i failed (exit $rc)" >&2
        sed -n '1,20p' "$efile" >&2 || true
      fi
    done
  }

  if ((build)); then
    echo "samples.sh: building benchmark samples" >&2
    RAVEN_DIR="$shared_include_root" RAVEN_LIBRARY="$raven_shared" \
      "$SELF" c widget_factory
    RAVEN_DIR="$raven_checkout" RAVEN_LIB_DIR="$static_lib_dir" \
      "$SELF" nim widget_factory --static
    cp "$SAMPLES/nim/widget_factory/widget_factory" \
      "$SAMPLES/nim/widget_factory/widget_factory_static"
    RAVEN_DIR="$raven_checkout" RAVEN_LIB_DIR="$shared_lib_dir" \
      "$SELF" nim widget_factory
    RAVEN_DIR="$raven_checkout" RAVEN_LIBRARY="$raven_shared" \
      "$SELF" ocaml widget_factory --test
    if [[ -n "$static_prefix" ]]; then
      RAVEN_DIR="$raven_checkout" RAVEN_STATIC_PREFIX="$static_prefix" \
        "$SELF" ocaml widget_factory --static --test
    else
      RAVEN_DIR="$raven_checkout" \
        "$SELF" ocaml widget_factory --static --test
    fi
    (cd "$SAMPLES/fsharp/widget_factory" && \
      dotnet publish WidgetFactory.fsproj -c Release -r linux-x64 --self-contained true)
    cp "$raven_shared" \
      "$SAMPLES/fsharp/widget_factory/bin/Release/$fsharp_tfm/linux-x64/publish/libraven.so"
    cp "$raven_shared" \
      "$SAMPLES/fsharp/widget_factory/bin/Release/$fsharp_tfm/linux-x64/libraven.so"
    (cd "$SAMPLES/fsharp/widget_factory" && \
      dotnet publish WidgetFactory.fsproj -c Release -r linux-x64 --self-contained true \
        -p:RavenStatic=true -p:RavenStaticLibrary="$raven_static" \
        -o "$SAMPLES/fsharp/widget_factory/bin/Static/linux-x64")
  fi

  run_one "c-direct" bash -c "cd \"$SAMPLES/c/widget_factory\" && exec env BENCH_VARIANT=direct \"$SAMPLES/c/widget_factory/widget_factory\" --bench"
  run_one "nim-shared" bash -c "cd \"$SAMPLES/nim/widget_factory\" && exec env BENCH_VARIANT=shared \"$SAMPLES/nim/widget_factory/widget_factory\" --bench"
  run_one "nim-static" bash -c "cd \"$SAMPLES/nim/widget_factory\" && exec env BENCH_VARIANT=static \"$SAMPLES/nim/widget_factory/widget_factory_static\" --bench"
  run_one "luajit" bash -c "cd \"$SAMPLES/luajit/widget_factory\" && exec env RAVEN_LIBRARY=\"$raven_shared\" LUA_PATH=\"$ROOT/bindings/luajit/?.lua;$ROOT/bindings/luajit/?/init.lua\" BENCH_VARIANT=shared luajit \"$SAMPLES/luajit/widget_factory/widget_factory.lua\" --bench"
  run_one "ocaml-dynamic" bash -c "cd \"$SAMPLES/ocaml/widget_factory\" && exec env RAVEN_LIBRARY=\"$raven_shared\" BENCH_VARIANT=dynamic \"$SAMPLES/ocaml/widget_factory/_build/dune-widget_factory/default/widget_factory.exe\" --bench"
  run_one "ocaml-static" bash -c "cd \"$SAMPLES/ocaml/widget_factory\" && exec env BENCH_VARIANT=static \"$SAMPLES/ocaml/widget_factory/_build/dune-widget_factory_static/default/widget_factory_static.exe\" --bench"
  run_one "fsharp-jit" env RAVEN_LIBRARY="$raven_shared" BENCH_VARIANT=jit DOTNET_ROLL_FORWARD=Major \
    dotnet "$SAMPLES/fsharp/widget_factory/bin/Release/$fsharp_tfm/linux-x64/WidgetFactory.dll" --bench
  run_one "fsharp-aot-shared" env RAVEN_LIBRARY="$raven_shared" BENCH_VARIANT=aot \
    "$SAMPLES/fsharp/widget_factory/bin/Release/$fsharp_tfm/linux-x64/publish/WidgetFactory" --bench
  run_one "fsharp-aot-static" env BENCH_VARIANT=static \
    "$SAMPLES/fsharp/widget_factory/bin/Static/linux-x64/WidgetFactory" --bench

  if ((failed)); then
    echo "samples.sh: one or more benchmark iterations failed" >&2
    exit 1
  fi

  echo "results: $out"
  if ((report)); then
    PYTHONDONTWRITEBYTECODE=1 python3 "$BENCH/aggregate.py" --check
    PYTHONDONTWRITEBYTECODE=1 python3 "$BENCH/aggregate.py"
    echo "report: $BENCH/results.md"
  fi
}

if (($# == 0)); then
  usage >&2
  exit 2
fi
case "$1" in
  -h|--help) usage; exit 0 ;;
esac
if (($# < 2)); then
  usage >&2
  exit 2
fi
language=$1
sample=$2
case "$sample" in
  -h|--help) usage; exit 0 ;;
esac
shift 2

case "$language" in
  fsharp) samples_fsharp "$sample" "$@" ;;
  ocaml) samples_ocaml "$sample" "$@" ;;
  luajit) samples_luajit "$sample" "$@" ;;
  c) samples_c "$sample" "$@" ;;
  nim) samples_nim "$sample" "$@" ;;
  bench) samples_bench "$sample" "$@" ;;
  *)
    echo "samples.sh: unknown language: $language" >&2
    usage >&2
    exit 2
    ;;
esac
