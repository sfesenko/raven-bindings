# Cross-binding fixtures

`scenarios.tsv` is the shared contract for a small set of scenarios that every
typed binding test suite exercises with its own idiomatic API and internal
test hooks. Each line is `id<TAB>description`; the ids are stable and must
appear in the string arguments of the binding's test/check calls (not only in
comments).

The canonical scenarios are:

- `stale_handles`: destroy a created widget or window, verify the old handle is
  invalid/inert, and verify a newly created handle does not alias it or carry
  over its state.
- `destroy_prunes_registry`: bind an event callback, destroy the widget or
  window, and verify the binding's event registry/subscription entry is pruned
  or released.
- `exception_fallbacks`: a callback exception is contained instead of
  unwinding into native code (reported through the binding's error hook where
  one exists), fallback behavior holds where the binding covers a
  return-valued handler (F# and OCaml cover a throwing window-close handler
  keeping the window open; Lua covers a throwing click callback reported via
  its error hook), and later events or callbacks still work.
- `bool_agreement`: representative generated boolean setters and getters agree
  (including Lua `true`/`false`/`0`/`1`/`nil` conversion).
- `error_conversion`: unknown error codes and severities use stable
  `RVN_*_UNKNOWN` strings and `E`/`S` formatting.

Matching named tests live in:

- `bindings/fsharp/tests/Program.fs` (checks named
  `cross-binding fixture <id>`)
- `bindings/ocaml/test/test_raven.ml` (checks named
  `cross-binding fixture <id>: ...`)
- `bindings/luajit/tests/cross_binding_test.lua` (tests named
  `cross-binding fixture <id>`, registered from `tests/run.lua`)

`tools/bindgen/test_cross_binding_fixtures.py` validates that the manifest has
exactly the five required ids with non-empty descriptions, that every binding
test file names each id in a test/check call string, that the Lua runner
requires and executes `tests.cross_binding_test`, and that the F# fixture
runner is invoked from its entry point.

Run the binding suites and consistency checks from the repository root:

```sh
scripts/test-all.sh --full
```

The bindgen-only consistency check is:

```sh
python3 -m unittest discover -s tools/bindgen -p 'test_*.py'
```
