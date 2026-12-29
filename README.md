[![CI](https://github.com/sfesenko/raven-bindings/actions/workflows/ci.yml/badge.svg)](https://github.com/sfesenko/raven-bindings/actions/workflows/ci.yml)

# Raven GUI bindings

Bindings and samples for [Raven](https://github.com/oscar-soirey/Raven).

Bindings version: 0.3.1.

## Bindings

- [F#](bindings/fsharp/README.md)
- [F# Elmish](bindings/fsharp-elmish/README.md)
- [OCaml](bindings/ocaml/README.md)
- [LuaJIT](bindings/luajit/README.md)

Samples live in [`samples/`](samples).

## Development

Run all suites with `scripts/test-all.sh --full`. See
[`scripts/test-all.sh --help`](scripts/test-all.sh), the docstrings in
`scripts/bump_raven.py` and `tools/bindgen/bindgen.py`, and
[`tests/cross_binding/README.md`](tests/cross_binding/README.md) for the
development scripts and fixture contract.
