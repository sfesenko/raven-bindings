#!/usr/bin/env bash
# Shared shell helpers. Source this file; it is not an entry point.

is_windows() {
  case "$(uname -s)" in
    MINGW*|MSYS*|CYGWIN*) return 0 ;;
    *) return 1 ;;
  esac
}

to_posix_path() {
  local path=$1
  if is_windows && command -v cygpath >/dev/null 2>&1; then
    cygpath -u "$path"
  else
    printf '%s\n' "$path"
  fi
}

to_native_path() {
  local path=$1
  if is_windows && command -v cygpath >/dev/null 2>&1; then
    cygpath -m "$path"
  else
    printf '%s\n' "$path"
  fi
}

path_list_sep() {
  if is_windows; then printf ';'; else printf ':'; fi
}

prefer_msys2_toolchain() {
  if is_windows && [[ -d /c/msys64/mingw64/bin ]]; then
    export PATH="/c/msys64/mingw64/bin:$PATH"
  fi
}

find_in_dir() {
  local dir=$1 rel
  shift
  for rel in "$@"; do
    if [[ -f "$dir/$rel" ]]; then
      printf '%s\n' "$dir/$rel"
      return 0
    fi
  done
  return 1
}
