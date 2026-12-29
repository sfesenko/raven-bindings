#!/usr/bin/env bash
# Tests for scripts/changed-suites.sh base selection.
set -euo pipefail

# changed-suites.sh writes to GITHUB_OUTPUT when it is set. The tests capture
# stdout, so drop the Actions environment that the CI test step inherits.
unset GITHUB_OUTPUT GITHUB_EVENT_NAME GITHUB_REF_NAME GITHUB_BASE_REF \
  GITHUB_REF GITHUB_SHA GITHUB_HEAD_REF

SCRIPT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/changed-suites.sh"
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT
cd "$TMP"

fail() {
  echo "FAIL: $*" >&2
  exit 1
}

git init -q -b master
git config user.email test@example.com
git config user.name test
mkdir -p scripts bindings/ocaml
echo "# base" > README.md
echo "echo ok" > scripts/build.sh
echo "let () = ()" > bindings/ocaml/main.ml
git add -A
git commit -qm base
base_sha=$(git rev-parse HEAD)
git update-ref refs/remotes/origin/master HEAD

run_script() {
  # event ref push_before [default_branch]
  local event=$1 ref=$2 before=$3 default=${4:-master}
  env -u BASE_SHA -u PR_BASE_SHA -u EVENT_NAME -u REF_NAME -u DEFAULT_BRANCH \
    EVENT_NAME="$event" REF_NAME="$ref" DEFAULT_BRANCH="$default" \
    PUSH_BEFORE_SHA="$before" "$SCRIPT"
}

all_false="bindgen=false
build=false
fsharp=false
ocaml=false
luajit=false
c_nim=false"

all_true="bindgen=true
build=true
fsharp=true
ocaml=true
luajit=true
c_nim=true"

zero_sha=0000000000000000000000000000000000000000

# A newly created branch has an all-zero PUSH_BEFORE_SHA. If its content is
# identical to master, CI must be a no-op.
git checkout -q -b feature-same
actual=$(run_script push feature-same "$zero_sha")
[[ "$actual" == "$all_false" ]] || fail "same content as master: expected all false, got:
$actual"

# Docs-only changes on a new branch are still a no-op.
echo "# note" >> README.md
git commit -qam docs
actual=$(run_script push feature-same "$zero_sha")
[[ "$actual" == "$all_false" ]] || fail "docs-only on new branch: expected all false, got:
$actual"

# Same zero base, but with real content changes relative to master: suites run.
echo "echo changed" > scripts/build.sh
git commit -qam change
actual=$(run_script push feature-same "$zero_sha")
[[ "$actual" == "$all_true" ]] || fail "changed content on new branch: expected all true, got:
$actual"

# Build a commit whose tree differs from HEAD only in README.md. Diffing
# against it is a no-op, while the origin/master fallback selects every suite.
git checkout -q -b elsewhere
echo "# other" >> README.md
git commit -qam docs-elsewhere
alt_sha=$(git rev-parse HEAD)
git checkout -q feature-same

# An explicit valid base still takes precedence over origin/master.
actual=$(env -u PR_BASE_SHA -u PUSH_BEFORE_SHA -u EVENT_NAME -u REF_NAME \
  -u DEFAULT_BRANCH BASE_SHA="$alt_sha" "$SCRIPT")
[[ "$actual" == "$all_false" ]] || fail "explicit BASE_SHA: expected all false, got:
$actual"

# A valid PUSH_BEFORE_SHA takes precedence over origin/master too.
actual=$(run_script push feature-same "$alt_sha")
[[ "$actual" == "$all_false" ]] || fail "valid PUSH_BEFORE_SHA: expected all false, got:
$actual"

# Pull requests use PR_BASE_SHA.
actual=$(env -u BASE_SHA -u PUSH_BEFORE_SHA -u EVENT_NAME -u REF_NAME \
  -u DEFAULT_BRANCH PR_BASE_SHA="$alt_sha" EVENT_NAME=pull_request \
  REF_NAME=123/merge "$SCRIPT")
[[ "$actual" == "$all_false" ]] || fail "PR_BASE_SHA: expected all false, got:
$actual"

# Rewritten history: the base and HEAD diverge from a common ancestor. A
# merge-base diff would see only the README change, but the content diff sees
# that scripts/build.sh differs and must run the shared suites.
git checkout -q -b divergent-base "$base_sha"
echo "echo b-change" > scripts/build.sh
git commit -qam b-change
divergent_base_sha=$(git rev-parse HEAD)
git checkout -q -b divergent-head "$base_sha"
echo "# divergent note" >> README.md
git commit -qam divergent-head
actual=$(run_script push divergent-head "$divergent_base_sha")
[[ "$actual" == "$all_true" ]] || fail "divergent history base: expected all true, got:
$actual"

# Simulate a push to master: HEAD moves, and actions/checkout fetches the
# pushed commit as origin/master too.
git checkout -q master
echo "echo on-master" > scripts/build.sh
git commit -qam master-change
master_change_sha=$(git rev-parse HEAD)
git update-ref refs/remotes/origin/master HEAD

# Manual dispatch has no base SHA and no diff: run everything, on any branch.
actual=$(run_script workflow_dispatch master "")
[[ "$actual" == "$all_true" ]] || fail "workflow_dispatch on master: expected all true, got:
$actual"
actual=$(run_script workflow_dispatch feature-same "")
[[ "$actual" == "$all_true" ]] || fail "workflow_dispatch on feature branch: expected all true, got:
$actual"

# A push to master with a zero before SHA (initial push) must run everything.
actual=$(run_script push master "$zero_sha")
[[ "$actual" == "$all_true" ]] || fail "zero-before push to master: expected all true, got:
$actual"

# A push to master whose before SHA is no longer fetched (force push /
# rewritten history) must run everything.
actual=$(run_script push master "deadbeefdeadbeefdeadbeefdeadbeefdeadbeef")
[[ "$actual" == "$all_true" ]] || fail "unknown-before push to master: expected all true, got:
$actual"

# A push to master with a valid before SHA still filters by content.
echo "# master docs" >> README.md
git commit -qam master-docs
master_docs_sha=$(git rev-parse HEAD)
git update-ref refs/remotes/origin/master HEAD
actual=$(run_script push master "$master_change_sha")
[[ "$actual" == "$all_false" ]] || fail "valid push to master: expected all false, got:
$actual"

# Even when origin/master equals HEAD (as in Actions checkout), a valid
# before SHA must be used: a source change selects suites instead of skipping.
echo "echo updated" > scripts/build.sh
git commit -qam master-source
git update-ref refs/remotes/origin/master HEAD
actual=$(run_script push master "$master_docs_sha")
[[ "$actual" == "$all_true" ]] || fail "valid source push to master: expected all true, got:
$actual"

# A renamed default branch is used instead of a hardcoded master.
git update-ref refs/remotes/origin/main "$base_sha"
git checkout -q -b feature-main-same "$base_sha"
actual=$(run_script push feature-main-same "$zero_sha" main)
[[ "$actual" == "$all_false" ]] || fail "default branch main: expected all false, got:
$actual"
actual=$(run_script push feature-main-same "$zero_sha" master)
[[ "$actual" == "$all_true" ]] || fail "non-default branch compared to master: expected all true, got:
$actual"

# If the default branch ref is missing, run everything instead of skipping.
git update-ref -d refs/remotes/origin/master
git update-ref -d refs/remotes/origin/main
actual=$(run_script push feature-main-same "$zero_sha" main)
[[ "$actual" == "$all_true" ]] || fail "missing origin default branch: expected all true, got:
$actual"

echo "ok"
