#!/usr/bin/env bash
set -euo pipefail
ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
RAVEN="$ROOT/Raven"
FULL=0
[[ "${1:-}" == "--full" ]] && FULL=1

cmake -S "$RAVEN" -B "$RAVEN/build-shared" -DRAVEN_BUILD_SHARED=ON
cmake --build "$RAVEN/build-shared" --config Release

python3 "$ROOT/tools/bindgen/bindgen.py" --check
python3 -m unittest discover -s "$ROOT/tools/bindgen" -p 'test_*.py'

"$ROOT/bindings/fsharp/tests/run.sh"
"$ROOT/bindings/fsharp/tools/XmlGen/check.sh"
"$ROOT/bindings/fsharp-elmish/tests/run.sh"

(
  cd "$ROOT/bindings/ocaml"
  eval "$(opam env 2>/dev/null || true)"
  RAVEN_LIBRARY="$RAVEN/build-shared/libraven.so" dune runtest
)

(
  cd "$ROOT/bindings/luajit"
  RAVEN_LIBRARY="$RAVEN/build-shared/libraven.so" luajit tests/run.lua
)

"$ROOT/samples/fsharp/widget_factory/run.sh" --test
"$ROOT/samples/fsharp/counter_elmish/run.sh" --test
"$ROOT/samples/ocaml/widget_factory/build.sh" --test
"$ROOT/samples/luajit/widget_factory/run.sh" --test
"$ROOT/samples/luajit/calc/run.sh" --test

if [[ $FULL == 1 ]]; then
  cmake -S "$RAVEN" -B "$RAVEN/build" -DRAVEN_BUILD_SHARED=OFF
  cmake --build "$RAVEN/build" --config Release
  "$ROOT/bindings/fsharp-elmish/tests/run.sh" --static --test
  "$ROOT/samples/fsharp/widget_factory/run.sh" --static --test
  "$ROOT/samples/fsharp/counter_elmish/run.sh" --static --test
  "$ROOT/samples/ocaml/widget_factory/build.sh" --static --test
fi
