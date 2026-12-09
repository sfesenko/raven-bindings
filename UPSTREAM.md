# Upstream notes

- Upstream: <https://github.com/oscar-soirey/Raven>
- Pinned engine: `f79f60ea1cf40e4442a2108b57370b79a642cd2e` (2026-11-30)
- Why the split: the bindings are maintained privately and independently;
  upstreaming happens only after stabilization.

## Mapping for a future upstream PR

| This repository | Upstream path |
| --- | --- |
| `bindings/fsharp` | `Raven/bindings/fsharp` |
| `bindings/fsharp-elmish` | `Raven/bindings/fsharp-elmish` |
| `bindings/ocaml` | `Raven/bindings/ocaml` |
| `bindings/luajit` | `Raven/bindings/luajit` |
| `tools/bindgen/{cparse.py,gen_fsharp.py,gen_ocaml.py,gen_luajit.py,gen_luajit_classes.py}` | `Raven/tools/bindgen/` |
| `tools/bindgen/bindgen.py` | upstream driver plus the custom languages |

README, `bindings/README.md`, CI and package metadata need the corresponding
updates.

## `cparse.py` divergence

The vendored `cparse.py` differs from the version at the pinned commit by an
8-line function-pointer metadata patch: `Field` carries `fnptr` (return type
and parameters) for function-pointer struct fields, and `parse_header`
records it. Show the difference with:

```sh
diff -u <(git -C Raven show HEAD:tools/bindgen/cparse.py) tools/bindgen/cparse.py
```

## LuaJIT provenance

The LuaJIT binding came from branch `bindings-lua` at
`46af8ac593deaa232ca5d43a39c1ded74e245493`, based on upstream
`a4724444`. It was ported to the pinned headers and fully regenerated during
the migration; the old branch is archived and is not an ancestor of `main`.

## Sync procedure

1. `scripts/bump-raven.sh origin/main` (or a release tag).
2. Review the regenerated diff; never hand-edit generated files.
3. Run `scripts/test-all.sh --full`.
4. Commit the pointer and generated files.

## Samples

Samples under `samples/` are not upstreamed. They are integration tests and
usage documentation for this private repository.
