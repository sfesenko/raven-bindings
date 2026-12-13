#!/usr/bin/env bash
# Build the benchmark and regenerate results.md/results_spread.md.
#
#   ./report.sh                          use existing Raven builds
#   ./report.sh --build-raven            build Raven into .ci first
#   ./report.sh --iterations 9
#
# The report is written from samples/bench/results.csv after every variant has
# produced the expected JSON and checksums.
set -euo pipefail

HERE=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
ROOT=$(cd -- "$HERE/../.." && pwd)
ITERATIONS=9
BUILD_RAVEN=0

while [[ $# -gt 0 ]]; do
  case "$1" in
    --build-raven) BUILD_RAVEN=1 ;;
    --iterations)
      [[ $# -ge 2 ]] || { echo "report.sh: --iterations needs a value" >&2; exit 2; }
      ITERATIONS=$2
      shift
      ;;
    -h|--help)
      sed -n '2,9p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'
      exit 0
      ;;
    *) echo "report.sh: unknown arg: $1" >&2; exit 2 ;;
  esac
  shift
done

if ! [[ "$ITERATIONS" =~ ^[1-9][0-9]*$ ]]; then
  echo "report.sh: --iterations must be a positive integer" >&2
  exit 2
fi

if (( BUILD_RAVEN )); then
  "$ROOT/scripts/build-raven.sh" both "$ROOT/.ci"
  export RAVEN_SHARED="$ROOT/.ci/raven-shared/lib/libraven.so"
  export RAVEN_STATIC="$ROOT/.ci/raven-static/lib/libraven.a"
fi

"$HERE/run_all.sh" --build --iterations "$ITERATIONS"
PYTHONDONTWRITEBYTECODE=1 python3 "$HERE/aggregate.py" --check
PYTHONDONTWRITEBYTECODE=1 python3 "$HERE/aggregate.py"
echo "report: $HERE/results.md"
