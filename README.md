[![CI](https://github.com/sfesenko/raven-bindings/actions/workflows/ci.yml/badge.svg)](https://github.com/sfesenko/raven-bindings/actions/workflows/ci.yml)

# Raven GUI bindings

Bindings and samples for [Raven](https://github.com/oscar-soirey/Raven).

Bindings version: 0.3.1.

All package metadata (the OCaml opam/dune files, both F# package projects,
the LuaJIT rockspec and this line) tracks the Raven submodule version.

## Commands

```sh
git clone --recurse-submodules https://github.com/sfesenko/raven-bindings.git

scripts/test-all.sh
scripts/test-all.sh --full
scripts/regen.sh
scripts/regen.sh --check
scripts/bump_raven.py origin/main
scripts/bump_raven.py origin/main --dry-run
```

Cross-binding fixture scenarios shared by the F#, OCaml and LuaJIT test
suites are listed in `tests/cross_binding/scenarios.tsv`; see
`tests/cross_binding/README.md` for the contract and matching test locations.
Run all suites with `scripts/test-all.sh --full`.

## Platforms

- CI runs the full `--full` suite on **Linux (`ubuntu-24.04` x64)** for pushes
  and pull requests. Manual `workflow_dispatch` runs can also enable
  **Windows (`windows-latest` x64)** and **macOS (`macos-latest` arm64)**.
- Each selected OS builds Raven shared + static once per revision and runs the
  same F#, OCaml, LuaJIT and C/Nim suites, including the OCaml static
  build/tests and F# Native AOT static builds/tests. The Python bindgen suite
  runs on Linux. The F# NuGet package contains the libraries for the selected
  platforms.

## Layers and guarantees

Each binding has two layers:

- **Raw** (`Raven.Raw` in F# and OCaml; `require("raven.raw")` in LuaJIT) is
  the C API itself. It exposes raw `Rid` handles, C pointers and structures,
  callbacks and 0-based indices where C uses them. It performs no session,
  handle, ownership, UI-thread or callback-exception checks: callers must keep
  handles and callbacks alive, follow C's ownership rules and call from a
  valid Raven session. Raw structs and callback signatures are layout- and
  ABI-coupled to the matching Raven headers.
- **Typed** (`Raven` in F# and OCaml; `require("raven")` in LuaJIT) adds
  session-tagged handles with client-side stale/invalid checks (no extra
  native validity call), UI-thread guards at mutation and registration
  boundaries, explicit disposal and callback ownership, local argument
  validation, `Result`/`option`/`voption` (or Lua `nil`/error) failure
  surfaces, contained callback exceptions and deterministic cleanup on
  shutdown. For the long tail that the typed layer does not wrap, the raw
  layer remains available; each binding documents its typed coverage and
  explicit raw-only inventory.

The bindings are generated from Raven's headers and share their ABI version
(`RAVEN_API_VERSION`, plus `Rget_version()` at runtime). Ship a `libraven`
built from the matching headers and rebuild the bindings after a Raven bump.
The OCaml and LuaJIT dynamic loaders check `Rget_version()` against the
generated header version at load time and reject a mismatch with
`RAVEN_LIBRARY` guidance. The F# binding resolves the platform library through
`RAVEN_LIBRARY`, `RAVEN_LIB_DIR` or the normal loader path, reports every
candidate on failure and exposes `Core.getVersion()`; it does not negotiate
ABI versions at load time, so match the native build to the package version.
