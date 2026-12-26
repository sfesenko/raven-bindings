#!/usr/bin/env bash
# Build and run the F# widget factory.
set -euo pipefail

HERE=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
RAVEN_DIR=${RAVEN_DIR:-"$HERE/../../../Raven"}
RAVEN_LIB_DIR=${RAVEN_LIB_DIR:-"$RAVEN_DIR/build-shared"}
ARGS=()
STATIC=0

usage() {
  cat <<'EOF'
Build and run the F# widget factory.

  ./run.sh                    open the window (shared library, JIT)
  ./run.sh --test             build and run the headless test
  ./run.sh --bench            run the benchmark
  ./run.sh --static           publish a native static AOT binary and open it
  ./run.sh --static --test    publish and run the static headless test
  ./run.sh --static --bench   publish and run the static benchmark

Environment:
  RAVEN_DIR         Raven checkout (default: ../../../Raven)
  RAVEN_LIB_DIR     folder containing the shared library (default: build-shared)
  RAVEN_LIBRARY     exact shared-library path, overriding RAVEN_LIB_DIR
  RAVEN_STATIC_LIB  exact static archive; otherwise build-static or build is used
  RAVEN_STATIC_RID  override the runtime identifier chosen from the host
EOF
}

for arg in "$@"; do
  case "$arg" in
    --test|--bench) ARGS+=("$arg") ;;
    --static) STATIC=1 ;;
    -h|--help) usage; exit 0 ;;
    *) echo "run.sh: unknown option: $arg" >&2; exit 2 ;;
  esac
done

if ! command -v dotnet >/dev/null 2>&1; then
  echo "run.sh: the .NET 11 SDK (or later) is required" >&2
  exit 1
fi

# Generated Ui.fs must match ui.xml before anything is built.
echo "xmlgen: checking Ui.fs against ui.xml"
dotnet run \
  --project "$HERE/../../../bindings/fsharp/tools/XmlGen/XmlGen.fsproj" \
  -c Release \
  -- \
  --input "$HERE/ui.xml" \
  --output "$HERE/Ui.fs" \
  --namespace WidgetFactory \
  --check

# The sample must keep using the generated refs, not a name-to-widget map.
for pattern in 'Dictionary<string, Widget>' 'Widget.find' 'widget "'; do
  if grep -q -- "$pattern" "$HERE/Program.fs"; then
    echo "run.sh: Program.fs still contains: $pattern" >&2
    exit 1
  fi
done

if [[ "$STATIC" -eq 1 ]]; then
  if [[ -n "${RAVEN_STATIC_RID:-}" ]]; then
    RID=$RAVEN_STATIC_RID
  else
    OS_NAME=$(uname -s)
    ARCH=$(uname -m)
    case "$OS_NAME" in
      Linux)
        case "$ARCH" in
          x86_64|amd64) RID=linux-x64 ;;
          aarch64|arm64) RID=linux-arm64 ;;
          *) echo "run.sh: unsupported Linux architecture: $ARCH; set RAVEN_STATIC_RID" >&2; exit 1 ;;
        esac
        ;;
      Darwin)
        case "$ARCH" in
          x86_64|amd64) RID=osx-x64 ;;
          arm64|aarch64) RID=osx-arm64 ;;
          *) echo "run.sh: unsupported macOS architecture: $ARCH; set RAVEN_STATIC_RID" >&2; exit 1 ;;
        esac
        ;;
      MINGW*|MSYS*|CYGWIN*)
        case "$ARCH" in
          x86_64|amd64) RID=win-x64 ;;
          aarch64|arm64) RID=win-arm64 ;;
          *) echo "run.sh: unsupported Windows architecture: $ARCH; set RAVEN_STATIC_RID" >&2; exit 1 ;;
        esac
        ;;
      *)
        echo "run.sh: unsupported platform: $OS_NAME; set RAVEN_STATIC_RID" >&2
        exit 1
        ;;
    esac
  fi

  if [[ -n "${RAVEN_STATIC_LIB:-}" ]]; then
    CANDIDATES=("$RAVEN_STATIC_LIB")
  else
    case "$(uname -s)" in
      MINGW*|MSYS*|CYGWIN*)
        CANDIDATES=(
          "$RAVEN_DIR/build-static/raven.lib"
          "$RAVEN_DIR/build-static/Release/raven.lib"
          "$RAVEN_DIR/build/raven.lib"
          "$RAVEN_DIR/build/Release/raven.lib"
          "$RAVEN_DIR/build-static/libraven.a"
          "$RAVEN_DIR/build/libraven.a"
        )
        ;;
      *)
        CANDIDATES=(
          "$RAVEN_DIR/build-static/libraven.a"
          "$RAVEN_DIR/build/libraven.a"
        )
        ;;
    esac
  fi

  LIB=
  for candidate in "${CANDIDATES[@]}"; do
    if [[ -f "$candidate" ]]; then
      LIB=$(cd -- "$(dirname -- "$candidate")" && pwd)/$(basename -- "$candidate")
      break
    fi
  done

  if [[ -z "$LIB" ]]; then
    echo "run.sh: no static Raven archive found" >&2
    for candidate in "${CANDIDATES[@]}"; do
      echo "        tried: $candidate" >&2
    done
    echo "        build one with -DRAVEN_BUILD_SHARED=OFF, or set RAVEN_STATIC_LIB." >&2
    exit 1
  fi

  case "$LIB" in
    *.a|*.lib) ;;
    *) echo "run.sh: not a static archive: $LIB" >&2; exit 1 ;;
  esac

  OUTPUT="$HERE/bin/Static/$RID"
  rm -rf -- "$OUTPUT"
  echo "static: publishing $RID with $LIB"
  if ! dotnet publish "$HERE/WidgetFactory.fsproj" \
      --configuration Release \
      --runtime "$RID" \
      --self-contained \
      --output "$OUTPUT" \
      --nologo \
      -p:PublishAot=true \
      -p:RavenStatic=true \
      -p:RavenStaticLibrary="$LIB"; then
    echo "run.sh: static publish failed (is the Native AOT toolchain installed?)" >&2
    exit 1
  fi

  for shared in libraven.so libraven.dylib raven.dll; do
    if [[ -e "$OUTPUT/$shared" ]]; then
      echo "run.sh: static publish contains the shared library $shared" >&2
      exit 1
    fi
  done

  BINARY="$OUTPUT/WidgetFactory"
  if [[ ! -x "$BINARY" && -f "$BINARY.exe" ]]; then
    BINARY="$BINARY.exe"
  fi
  if [[ ! -x "$BINARY" && ! -f "$BINARY" ]]; then
    echo "run.sh: static publish did not produce a native executable" >&2
    exit 1
  fi

  # Prove that the program does not need the resolver or a shared library.
  unset RAVEN_LIBRARY RAVEN_LIB_DIR
  export BENCH_VARIANT=${BENCH_VARIANT:-static}
  echo "static: running $BINARY"
  exec "$BINARY" ${ARGS[@]+"${ARGS[@]}"}
fi

if [[ -n "${RAVEN_LIBRARY:-}" ]]; then
  LIBRARY=$RAVEN_LIBRARY
else
  case "$(uname -s)" in
    Linux) LIBRARY="$RAVEN_LIB_DIR/libraven.so" ;;
    Darwin) LIBRARY="$RAVEN_LIB_DIR/libraven.dylib" ;;
    MINGW*|MSYS*|CYGWIN*)
      # Visual Studio puts the DLL under bin/<Configuration>; single-config
      # Windows generators may use bin/ or the library directory itself.
      LIBRARY=
      for candidate in \
        "$RAVEN_LIB_DIR/raven.dll" \
        "$RAVEN_LIB_DIR/bin/Release/raven.dll" \
        "$RAVEN_LIB_DIR/bin/raven.dll" \
        "$RAVEN_LIB_DIR/bin/Debug/raven.dll"; do
        if [[ -f "$candidate" ]]; then
          LIBRARY=$candidate
          break
        fi
      done
      LIBRARY=${LIBRARY:-"$RAVEN_LIB_DIR/raven.dll"}
      ;;
    *) echo "run.sh: set RAVEN_LIBRARY on this platform" >&2; exit 1 ;;
  esac
fi

if [[ ! -f "$LIBRARY" ]]; then
  echo "run.sh: no shared Raven library at $LIBRARY" >&2
  echo "        build Raven with -DRAVEN_BUILD_SHARED=ON, or set RAVEN_LIBRARY." >&2
  exit 1
fi

dotnet build "$HERE/WidgetFactory.fsproj" --configuration Release --nologo
OUTPUT="$HERE/bin/Release/net11.0"
NAME=$(basename -- "$LIBRARY")

# The binding resolves "raven" through RAVEN_LIBRARY, and P/Invoke also probes
# the application directory: copy the selected library there.
if [[ ! "$LIBRARY" -ef "$OUTPUT/$NAME" ]]; then
  cp -- "$LIBRARY" "$OUTPUT/$NAME"
fi

export RAVEN_LIBRARY="$LIBRARY"
# A project targeting .NET 11 also runs on a later installed runtime.
export DOTNET_ROLL_FORWARD=${DOTNET_ROLL_FORWARD:-Major}
exec dotnet "$OUTPUT/WidgetFactory.dll" ${ARGS[@]+"${ARGS[@]}"}
