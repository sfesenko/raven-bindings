# SDD ledger — plan: review.md

## Identity
- Plan: `review.md` (11 tasks, 34 steps).
- Branch: `feature/fsharp-typed-api` in both repositories.
- Raven base: `a2c8bfb0`; Task 11 docs commit: `2b6ed0d6`.
- Workspace-root base: `a08fac3`; sample README commit: `f4dcff9`; Task 11 docs commit: this commit.

## Tasks
- [x] Task 1: Generator coverage inventory and guard — Raven `875b190a` (broadened to 53 pending setters; 10 generator tests).
- [x] Task 2: Remaining widget callbacks — text, table, tabs, tree, timeline, tiles — Raven `565d32f9` (14 callbacks; pending 39).
- [x] Task 3: Remaining widget callbacks — graph, map, plot, chart, dock, browser, island, window, widget — Raven `b143e16b` (28 callbacks including the window event hook; pending 12).
- [x] Task 4: Global and resource callbacks; Action default handler — Raven `ed475d8c` + `589e9ca3` (device reset, default handler).
- [x] Task 5: Out-parameter and pointer-returning callbacks; viewport exception — Raven `ba21d6ab` (`FS_PENDING` removed; 104 events).
- [x] Task 6: Explicit Elmish dispatch — Raven `95efecaa`, workspace root `777beb6`.
- [x] Task 7: Free pending async dialog pins on shutdown — Raven `5c7bdc1f` + `c43c4ce8`.
- [x] Task 8: Painter.Image runtime test and obsolete aliases — Raven `cdcae0a8` + `c087d4f5`.
- [x] Task 9: Slider test asserts exactly one user message — Raven `bc784a92` (one arrow-key step; wheel is a no-op).
- [x] Task 10: Make the binding cache weak/collectable — Raven `6e25d06c` (`ConditionalWeakTable`, weak per `WidgetRef`).
- [x] Task 11: Documentation, plan reconciliation, final verification — Raven `2b6ed0d6`; workspace root `f4dcff9` and this commit.

## Final verification
All commands passed on `feature/fsharp-typed-api`:

- `python3 tools/bindgen/bindgen.py --check fsharp` -> `1646 functions, 102 enums, 35 structures, 105 callbacks -> 4 files`.
- `python3 -m unittest tools/bindgen/test_fsharp_events.py` -> 10 tests, OK.
- `bindings/fsharp/tests/run.sh` -> `raven F# tests: ok`.
- `bindings/fsharp-elmish/tests/run.sh` -> all checks passed (JIT).
- `bindings/fsharp-elmish/tests/run.sh --static --test` -> all checks passed (Native AOT, linux-x64).
- `bindings/fsharp/tools/XmlGen/check.sh` -> `XmlGen: all checks passed`.
- `dotnet build bindings/fsharp/Raven.FSharp.fsproj -c Release` -> 0 warnings, 0 errors.
- `dotnet build bindings/fsharp-elmish/Raven.FSharp.Elmish.fsproj -c Release` -> 0 warnings, 0 errors.
- `RavenSamples/fsharp/widget_factory/run.sh --test` -> `widget factory: ok`.
- `RavenSamples/fsharp/widget_factory/run.sh --static --test` -> `widget factory: ok` (Native AOT).
- `RavenSamples/fsharp/widget_factory/run.sh --bench` -> benchmark JSON emitted; all workload lengths unchanged.
- `RavenSamples/fsharp/counter_elmish/run.sh --test` -> 9 checks, all ok.
- `RavenSamples/fsharp/counter_elmish/run.sh --static --test` -> 9 checks, all ok (Native AOT).
- `git diff --check` and `git -C Raven diff --check` -> clean.
- `git -C Raven diff --stat a2c8bfb0..HEAD -- bindings/fsharp/src/Runtime.fs bindings/fsharp/src/Generated/Raw.fs` -> empty.

## Final counts
- `FS_EVENTS`: 104 entries in 45 modules.
- `Generated/Events.fs`: 104 typed `on...` callbacks in 45 modules.
- Raw API: 1,646 functions, 105 callback types.
- Typed layer reaches 1,545 raw functions; 101 stay raw-only: 1 callback setter (`Rviewport_set_draw_callback`) plus 100 other functions.
- `Generated/PublicApi.fs`: 1,427 module-level `let`s: 1,336 direct wrappers and 91 `*Impl` forwarders.
- `FS_RAW_ONLY`: exactly 1 entry; `FS_TYPED_ELSEWHERE`: exactly 4 entries.
- `Raven.Raw` and `Runtime.fs` unchanged from `a2c8bfb0`.

## Follow-up (final-review residuals)
- CI now runs `python3 -m unittest tools/bindgen/test_fsharp_events.py` after `bindgen --check fsharp` — Raven `ede68255`.
- Documented the hover/drag-data UTF-8 buffer lifetime: an undisposed subscription leaves its last copy allocated until process exit, and `Core.shutdown` does not free it — Raven `072dd25a`.
- Refreshed `RavenSamples/BINDING_API_QUALITY.md` to the final counts and labeled the historical counts in `raven-plan.md`.
- Accepted as documented: no `Utf8BufferOwner` shutdown hook; lifecycle tests stay representative rather than exhaustive; version stays `0.3.1`.
