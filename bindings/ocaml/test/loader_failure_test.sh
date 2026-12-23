#!/usr/bin/env bash
# Exercises the dynamic loader with libraries that are missing Rget_version or
# report a different version, in a fresh process each time.
set -euo pipefail

probe=$1
case "$probe" in
  /*|*/*) ;;
  *) probe="./$probe" ;;
esac
if ! command -v cc >/dev/null 2>&1; then
  echo "skip: cc is not available for the loader failure test"
  exit 0
fi
case "$(uname -s)" in
  Linux) shared_flags=(-shared -fPIC); loader_path=LD_LIBRARY_PATH ;;
  Darwin) shared_flags=(-dynamiclib -fPIC); loader_path=DYLD_LIBRARY_PATH ;;
  *) echo "skip: loader failure test is not supported on $(uname -s)"; exit 0 ;;
esac

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

cc "${shared_flags[@]}" -x c - -o "$tmp/libmissing.so" <<'C'
int raven_unrelated(void) { return 0; }
C
cc "${shared_flags[@]}" -x c - -o "$tmp/libwrong.so" <<'C'
const char *Rget_version(void) { return "9.9.9"; }
C

run_fail() {
  local library=$1
  shift
  local output
  if output=$(env "$loader_path=$tmp" RAVEN_LIBRARY="$library" "$probe" 2>&1); then
    echo "loader probe unexpectedly loaded $library" >&2
    exit 1
  fi
  local needle
  for needle in "$@"; do
    if [[ "$output" != *"$needle"* ]]; then
      echo "loader probe output for $library is missing: $needle" >&2
      echo "$output" >&2
      exit 1
    fi
  done
}

run_fail "$tmp/libmissing.so" \
  "Raven library ABI mismatch" "Rget_version" "$tmp/libmissing.so" "RAVEN_LIBRARY"
run_fail "$tmp/libwrong.so" \
  "Raven library ABI mismatch" "9.9.9" "headers expect" "RAVEN_LIBRARY"
run_fail "$tmp/does-not-exist.so" \
  "Raven library not found" "$tmp/does-not-exist.so" "libraven.so" "RAVEN_LIBRARY"
