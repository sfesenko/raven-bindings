# raven-bindings

Private bindings for [Raven](https://github.com/oscar-soirey/Raven), a
lightweight multithreaded GUI library in C: F#, F# Elmish, OCaml and LuaJIT,
plus the samples that exercise them.

The repository is maintained independently of upstream. Upstreaming is a
later possibility; see [UPSTREAM.md](UPSTREAM.md) for the mapping and the
sync procedure.

## Engine

Raven is a submodule at `Raven/`, pinned to upstream commit
`f79f60ea1cf40e4442a2108b57370b79a642cd2e` (2026-11-30, upstream `main`).
The submodule's `origin` is upstream Raven; no extra remote is needed for
normal builds.

## Layout

```text
Raven/                  upstream engine submodule (pinned)
bindings/fsharp/        F# binding and generators
bindings/fsharp-elmish/ F# Elmish (MVU) layer
bindings/ocaml/         OCaml binding
bindings/luajit/        LuaJIT binding
tools/bindgen/          parser, driver and the four custom generators
samples/                C, Nim, F#, OCaml and LuaJIT integration samples
scripts/                regen.sh, test-all.sh, bump-raven.sh
docs/                   binding-quality notes and development history
```

Generated files are checked in: `bindings/fsharp/src/Generated/*.fs`,
`bindings/luajit/raven/raw.lua`,
`bindings/luajit/raven/generated_classes.lua`, and the generated OCaml
modules. Never hand-edit them; edit the generator and regenerate.

The LuaJIT object API omits methods that would need pointer or array
marshalling. Those C functions remain available through
`require("raven.raw")`.

## Prerequisites

Git, CMake, .NET 10, OCaml 5.1+, dune 3.20+, ctypes 0.23+, LuaJIT, Fennel
(for the calculator sample's test) and Python 3. The OCaml commands assume an
active opam switch (`eval "$(opam env)"`).

## First checkout

```sh
git clone --recurse-submodules git@github.com:sfesenko/raven-bindings.git
```

For an existing checkout without the engine:

```sh
git submodule update --init
```

## Build and test

```sh
scripts/test-all.sh          # shared build, generation check, all tests
scripts/test-all.sh --full   # also builds the static engine and static tests
```

The script assumes Linux shared-library names (`libraven.so`); adjust for
macOS (`libraven.dylib`) or Windows (`raven.dll`).

## Regenerate

```sh
scripts/regen.sh            # write bindings from Raven/include
scripts/regen.sh --check    # fail when bindings are stale
```

## Bump the engine

```sh
scripts/bump-raven.sh origin/main
```

The script fetches and checks out the new ref, regenerates, runs the full
test suite and commits the new submodule pointer with the regenerated
bindings. Bumping is always an explicit operation.

## Engine patches

If a local engine/header patch is ever needed, create a fork, push the
patched engine commit, change the `.gitmodules` URL to the fork, run
`git submodule sync`, then commit the URL and the new pointer in this
repository.

## Versioning

Tags in this repository record the engine commit they were generated
against.

## Upstreaming

See [UPSTREAM.md](UPSTREAM.md). Samples are not upstreamed; they are
integration tests for this private repository.
