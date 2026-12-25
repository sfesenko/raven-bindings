#!/usr/bin/env bash
# Verify XmlGen output, action dedupe and drift detection against the fixture.
set -euo pipefail

HERE=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
PROJECT="$HERE/XmlGen.fsproj"
FIXTURE="$HERE/fixtures/ui.xml"
EXPECTED="$HERE/fixtures/Ui.expected.fs"
TEMP=$(mktemp -d)
trap 'rm -rf -- "$TEMP"' EXIT

failures=0

pass() {
  echo "ok: $1"
}

fail() {
  echo "FAIL: $1" >&2
  failures=$((failures + 1))
}

gen() {
  dotnet run --project "$PROJECT" -c Release --no-build -- "$@"
}

expect_ok() {
  local label=$1
  shift
  if gen "$@" >"$TEMP/output.log" 2>&1; then
    pass "$label"
  else
    fail "$label: $(cat "$TEMP/output.log")"
  fi
}

expect_error() {
  local label=$1
  local pattern=$2
  shift 2

  if gen "$@" >"$TEMP/output.log" 2>&1; then
    fail "$label: expected the generator to fail"
  elif ! grep -qF -- "$pattern" "$TEMP/output.log"; then
    fail "$label: missing '$pattern' in: $(cat "$TEMP/output.log")"
  else
    pass "$label"
  fi
}

if ! dotnet build "$PROJECT" -c Release --nologo >"$TEMP/build.log" 2>&1; then
  cat "$TEMP/build.log" >&2
  exit 1
fi

# The checked-in fixture must match the generator. Line-ending differences from
# a Windows checkout are ignored by --check; generate always emits LF.
cp -- "$EXPECTED" "$TEMP/Ui.current.fs"
expect_ok "fixture matches generated output" \
  --input "$FIXTURE" \
  --output "$TEMP/Ui.current.fs" \
  --namespace Fixture \
  --check
awk '{ printf "%s\r\n", $0 }' "$EXPECTED" >"$TEMP/Ui.crlf.fs"
expect_ok "CRLF-checked-out fixture still matches generated output" \
  --input "$FIXTURE" \
  --output "$TEMP/Ui.crlf.fs" \
  --namespace Fixture \
  --check

# Use an LF copy for the platform-independent shell line checks.
EXPECTED_LF="$TEMP/Ui.expected.lf.fs"
tr -d '\r' < "$EXPECTED" > "$EXPECTED_LF"

# The fixture repeats counter.increment; it must appear once in name and once
# in tryParse, not once per occurrence in the XML.
occurrences=$(grep -cF '"counter.increment"' "$EXPECTED_LF" || true)

if [[ "$occurrences" -eq 2 ]]; then
  pass "repeated identical action names dedupe"
else
  fail "repeated identical action names dedupe: expected 2 occurrences, found $occurrences"
fi

cat >"$TEMP/action-collision.xml" <<'EOF'
<Window Title="Action collision" Width="320" Height="200">
    <Button Name="one" Text="One" OnClicked="page.one"/>
    <Button Name="two" Text="Two" OnClicked="page-one"/>
</Window>
EOF

expect_error \
  "different action names that sanitize alike fail" \
  "duplicate action case 'PageOne'" \
  --input "$TEMP/action-collision.xml" \
  --output "$TEMP/action-collision.fs" \
  --namespace Collision

cat >"$TEMP/field-collision.xml" <<'EOF'
<Window Title="Field collision" Width="320" Height="200">
    <Label Name="page.one" Text="one"/>
    <Label Name="page-one" Text="two"/>
</Window>
EOF

expect_error \
  "duplicate sanitized field names fail" \
  "duplicate field name 'PageOne'" \
  --input "$TEMP/field-collision.xml" \
  --output "$TEMP/field-collision.fs" \
  --namespace Collision

# Every action in the fixture must have a DU case, a name branch and a
# tryParse branch that returns that case.
while IFS= read -r action; do
  case_name=$(grep -F "| \"$action\" -> Some " "$EXPECTED_LF" | head -n 1 | sed 's/.*Some //' || true)

  if [[ -z "$case_name" ]]; then
    fail "action '$action': tryParse has no branch"
    continue
  fi

  if ! grep -Fxq "    | $case_name" "$EXPECTED_LF"; then
    fail "action '$action': UiAction is missing case '$case_name'"
  elif ! grep -Fxq "        | $case_name -> \"$action\"" "$EXPECTED_LF"; then
    fail "action '$action': name '$case_name' does not return '$action'"
  else
    pass "action '$action' round-trips through '$case_name'"
  fi
done < <(
  grep -oE '(On[A-Za-z]+|Action)="[^"]+"' "$FIXTURE" |
    sed -E 's/^[A-Za-z]+="//; s/"$//' |
    sort -u
)

# Drift in a widget name must break --check.
sed 's/Name="count"/Name="total"/' "$FIXTURE" >"$TEMP/renamed.xml"
cp -- "$EXPECTED" "$TEMP/Ui.renamed.fs"

expect_error \
  "renamed XML Name fails --check" \
  "is out of date" \
  --input "$TEMP/renamed.xml" \
  --output "$TEMP/Ui.renamed.fs" \
  --namespace Fixture \
  --check

if [[ "$failures" -ne 0 ]]; then
  echo "XmlGen: $failures check(s) failed" >&2
  exit 1
fi

echo "XmlGen: all checks passed"
