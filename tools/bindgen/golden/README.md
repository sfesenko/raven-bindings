# Generator golden fixtures

These files are checked in so emitter drift shows up as a reviewable diff.
After an intentional generator/API change, regenerate them from the current
headers:

```sh
python3 tools/bindgen/test_fsharp_shapes.py --update
python3 tools/bindgen/test_ocaml_golden.py --update
```

- `fsharp/PublicApi.shape.txt`: public modules, type aliases and function
  signatures from `gen_fsharp.emit_idiomatic` (comments and bodies omitted).
- `fsharp/Events.shape.txt`: public event modules and subscription signatures
  from `gen_fsharp.emit_events` (private token helpers omitted).
- `ocaml/generated.sha256`: sorted SHA-256 of every file from
  `gen_ocaml.generate`, as `<sha256>  <relative_path>`.
- `ocaml/*.mli`, `*.ml`, `*.c`: readable copies of representative OCaml
  emitters (idiomatic types, raw/static/dynamic widget outputs, direct stubs).
