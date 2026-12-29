#!/usr/bin/env bash
# Decide which CI suites a push or pull request can affect.
#
#   BASE_SHA=<commit> scripts/changed-suites.sh
#
# In GitHub Actions the base is taken from PR_BASE_SHA (pull requests) or
# PUSH_BEFORE_SHA (pushes) when BASE_SHA is not set.
#
# Writes booleans to GITHUB_OUTPUT (or stdout when it is not set):
# bindgen, build, fsharp, ocaml, luajit, c_nim.
#
# A missing, zero or unknown base on a non-default branch (e.g. PUSH_BEFORE_SHA
# on a newly created branch) compares content against the default branch, so a
# branch with the same content as master is a no-op. A missing, zero or unknown
# base on the default branch, and any workflow_dispatch, has no branch
# difference to compare, so every suite runs. Diffs are between trees, not
# commits, so rewritten history and force pushes are handled by content alone.
set -euo pipefail

BASE=${BASE_SHA:-${PR_BASE_SHA:-${PUSH_BEFORE_SHA:-}}}
EVENT_NAME=${EVENT_NAME:-${GITHUB_EVENT_NAME:-}}
REF_NAME=${REF_NAME:-${GITHUB_REF_NAME:-}}
DEFAULT_BRANCH=${DEFAULT_BRANCH:-master}

if [[ -n "$BASE" && ! "$BASE" =~ ^0+$ ]] && git cat-file -e "$BASE^{commit}" 2>/dev/null; then
  base_tree=$(git rev-parse "$BASE^{tree}")
elif [[ "$EVENT_NAME" != "workflow_dispatch" && -n "$REF_NAME" && "$REF_NAME" != "$DEFAULT_BRANCH" ]] &&
  base_tree=$(git rev-parse --verify "origin/$DEFAULT_BRANCH^{tree}" 2>/dev/null); then
  : # new/unknown base on a non-default branch: diff content against default branch
else
  base_tree=$(git hash-object -t tree /dev/null)
fi

changed=$(mktemp)
trap 'rm -f "$changed"' EXIT
if ! git diff -z --name-only --no-renames "$base_tree" HEAD > "$changed"; then
  echo "changed-suites: git diff $base_tree..HEAD failed" >&2
  exit 1
fi

shared=0
bindings=0
bindgen=0
fsharp=0
ocaml=0
luajit=0
c_nim=0
build=0

while IFS= read -r -d '' path; do
  case "$path" in
    *.md|LICENSE|.gitignore|*/LICENSE|*/.gitignore|.github/dependabot.yml) continue ;;
    samples/bench/*) continue ;;
  esac
  case "$path" in
    Raven|Raven/*|.gitmodules|.github/workflows/ci.yml|scripts/*)
      shared=1 ;;
    tools/bindgen/*)
      bindgen=1 ;;
    bindings/fsharp/*|bindings/fsharp-elmish/*)
      bindings=1
      fsharp=1
      build=1 ;;
    bindings/ocaml/*)
      bindings=1
      ocaml=1
      build=1 ;;
    bindings/luajit/*)
      bindings=1
      luajit=1
      build=1 ;;
    samples/fsharp/*)
      fsharp=1
      build=1 ;;
    samples/ocaml/*)
      ocaml=1
      build=1 ;;
    samples/luajit/*)
      luajit=1
      build=1 ;;
    samples/c/*|samples/nim/*)
      c_nim=1
      build=1 ;;
    *)
      # An unknown path (a new build file, sample or tool): run everything
      # rather than silently skipping the suites.
      shared=1 ;;
  esac
done < "$changed"

# Every branch that enables a suite above must also set build: the raven job
# exists only to serve suite jobs.
if ((shared)); then
  bindgen=1
  fsharp=1
  ocaml=1
  luajit=1
  c_nim=1
  build=1
fi
if ((bindings)); then
  bindgen=1
fi

# A suite branch above must also set build; catch a future branch that does not.
if (( (fsharp || ocaml || luajit || c_nim) && ! build )); then
  echo "changed-suites: a suite was selected without build" >&2
  exit 1
fi

bool() {
  if (($1)); then echo true; else echo false; fi
}

{
  echo "bindgen=$(bool "$bindgen")"
  echo "build=$(bool "$build")"
  echo "fsharp=$(bool "$fsharp")"
  echo "ocaml=$(bool "$ocaml")"
  echo "luajit=$(bool "$luajit")"
  echo "c_nim=$(bool "$c_nim")"
} >> "${GITHUB_OUTPUT:-/dev/stdout}"
