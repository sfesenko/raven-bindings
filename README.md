# Raven GUI bindings

Bindings and samples for [Raven](https://github.com/oscar-soirey/Raven).

## Commands

```sh
git clone --recurse-submodules https://github.com/sfesenko/raven-bindings.git

scripts/test-all.sh
scripts/test-all.sh --full
scripts/regen.sh
scripts/regen.sh --check
scripts/bump-raven.sh origin/main
```

Cross-binding fixture scenarios shared by the F#, OCaml and LuaJIT test
suites are listed in `tests/cross_binding/scenarios.tsv`; see
`tests/cross_binding/README.md` for the contract and matching test locations.
Run all suites with `scripts/test-all.sh --full`.
