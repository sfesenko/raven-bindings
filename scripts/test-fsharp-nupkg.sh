#!/usr/bin/env bash
# Smoke test the built Raven.FSharp NuGet package from a local feed:
# JIT consumer (shared library copied) and static Native AOT consumer
# (packaged archive selected, no shared library in publish output).
#
#   ./test-fsharp-nupkg.sh [package-dir]
set -euo pipefail

ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
PACKAGE_DIR=${1:-"$ROOT/bindings/fsharp/bin/Release"}
FSPROJ="$ROOT/bindings/fsharp/Raven.FSharp.fsproj"
VERSION=$(sed -n 's:.*<Version>\(.*\)</Version>.*:\1:p' "$FSPROJ" | head -n 1)
if [[ -z "$VERSION" ]]; then
  echo "test-fsharp-nupkg.sh: cannot read <Version> from $FSPROJ" >&2
  exit 1
fi
if [[ ! -d "$PACKAGE_DIR" ]]; then
  echo "test-fsharp-nupkg.sh: missing package directory: $PACKAGE_DIR" >&2
  exit 1
fi
PACKAGE_DIR=$(cd -- "$PACKAGE_DIR" && pwd)
if [[ ! -f "$PACKAGE_DIR/Raven.FSharp.$VERSION.nupkg" ]]; then
  echo "test-fsharp-nupkg.sh: missing $PACKAGE_DIR/Raven.FSharp.$VERSION.nupkg" >&2
  exit 1
fi

if [[ "$(uname -s)" != "Linux" ]]; then
  echo "test-fsharp-nupkg.sh: this smoke test runs on Linux only" >&2
  exit 1
fi

WORK=$(mktemp -d "${TMPDIR:-/tmp}/raven-fsharp-nupkg.XXXXXX")
trap 'rm -rf -- "$WORK"' EXIT
export NUGET_PACKAGES="$WORK/packages"

cat > "$WORK/nuget.config" <<EOF
<?xml version="1.0" encoding="utf-8"?>
<configuration>
  <packageSources>
    <add key="local" value="$PACKAGE_DIR" />
    <add key="nuget.org" value="https://api.nuget.org/v3/index.json" />
  </packageSources>
</configuration>
EOF

cat > "$WORK/App.fsproj" <<EOF
<Project Sdk="Microsoft.NET.Sdk">
  <PropertyGroup>
    <OutputType>Exe</OutputType>
    <TargetFramework>net11.0</TargetFramework>
    <InvariantGlobalization>true</InvariantGlobalization>
  </PropertyGroup>
  <ItemGroup>
    <Compile Include="Program.fs" />
    <PackageReference Include="Raven.FSharp" Version="$VERSION" />
  </ItemGroup>
</Project>
EOF

cat > "$WORK/Program.fs" <<'EOF'
module NupkgSmoke

open Raven
open Raven.Types

[<EntryPoint>]
let main _ =
    match Core.init { Core.defaultInitDesc with Backend = Backend.Null; Headless = true } with
    | Error error ->
        eprintfn "init failed: %s" (Error.toString error)
        1
    | Ok () ->
        Core.shutdown ()
        printfn "nupkg smoke: ok"
        0
EOF

env -u RAVEN_LIBRARY -u RAVEN_LIB_DIR \
  dotnet run --project "$WORK/App.fsproj" --configuration Release --nologo
if ! find "$WORK/bin/Release" -name libraven.so -print -quit | grep -q .; then
  echo "test-fsharp-nupkg.sh: JIT output did not receive libraven.so" >&2
  exit 1
fi

dotnet publish "$WORK/App.fsproj" \
  --configuration Release \
  --runtime linux-x64 \
  --self-contained \
  --output "$WORK/publish" \
  --nologo \
  -p:PublishAot=true \
  -p:RavenStatic=true

for shared in libraven.so libraven.dylib raven.dll; do
  if [[ -e "$WORK/publish/$shared" ]]; then
    echo "test-fsharp-nupkg.sh: static publish contains $shared" >&2
    exit 1
  fi
done

env -u RAVEN_LIBRARY -u RAVEN_LIB_DIR "$WORK/publish/App"
