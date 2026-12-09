# Raven binding API quality

A qualitative comparison of the bindings used by the widget-factory benchmark:

- **Nim** — `Raven/bindings/nim`, used by `RavenSamples/nim`
- **LuaJIT** — `Raven/bindings/luajit`, used by `RavenSamples/luajit`
- **OCaml** — `Raven/bindings/ocaml`, used by `RavenSamples/ocaml`
- **F#** — `Raven/bindings/fsharp`, used by `RavenSamples/fsharp` (direct
  P/Invoke, no C# project reference)

The C sample (`RavenSamples/c`) is included as the direct-API reference, not as
a binding. The standard-Lua C module (`Raven/bindings/lua`) is discussed
separately because the benchmark does **not** use it.

This is a code/API review, not a performance review. Benchmark timings are
mentioned only where an API design choice explains them.

## What “API quality” means here

The ratings weigh:

1. **Coverage and fidelity** — is the whole C API available, and does it stay in sync with the headers?
2. **Default-layer breadth** — how much of that API has typed, idiomatic wrappers, rather than requiring the raw escape hatch?
3. **Type safety** — are handles, enums, flags, booleans and nullable values
   represented in the host language’s type system?
4. **Ownership and lifetime** — are borrowed, owned and freed values
   distinguishable? Are handles and callbacks kept alive correctly?
5. **Callback ergonomics** — can ordinary host-language closures be used, are
   they retained and released, and is thread handoff handled?
6. **Error handling** — are failures discoverable and hard to ignore?
7. **Everyday ergonomics** — strings, structs, out-parameters, options and
   result values.
8. **Documentation and discoverability** — are names, ownership rules and
   examples available where users look?
9. **Idiomatic fit** — does it feel like the host language, or like C with a
   different spelling?
10. **Integration** — build, loading, static/shared, platform support.

## Verdict at a glance

| Binding | API quality | Character | Strongest area | Weakest area |
|---|---|---|---|---|
| **OCaml** | **A−** | Raw Ctypes layer (`Raven.Raw`) under an idiomatic typed layer (`Raven`) | Typed handles, enum variants, result/option model, static/dynamic parity, broad generated default layer | Idiomatic long tail still raw-only; runtime-lock policy conservative; handle validity is a runtime check |
| **Nim** | **B** | Complete C API plus a small closure/string veneer | Coverage, docs, simple integration | Borrowed/owned texts, callback coverage, type safety |
| **F#** | **A−** | Generated direct P/Invoke (`Raven.Raw`) under a generated idiomatic layer (`Raven`) with a hand-written semantic core | No C# dependency, 1,427 typed functions, `Result`/`voption`/`option`, `IDisposable` subscriptions, AOT, static Native AOT linking, tests and a NuGet package | Static linking is Native AOT-only and source-build-only; CLR enums lack `Unknown`; binary buffer APIs and the viewport draw callback remain raw-only |
| **LuaJIT FFI** | **D+** | Raw ABI declarations, deliberately no wrapper | Zero-build integration, full access | Basically everything above the ABI: safety, docs, errors |
| **Standard Lua C module** | **B−** | Real marshalling layer over the same C API | Strings, callbacks, errors, out-params | Not exercised by the benchmark; still C-named and flat |

The C direct API is the reference point: excellent control and transparency for
a C programmer, but no modern-language safety or ergonomics. It is not graded
as a binding.

The official C# binding alone is roughly **B−**: complete and reasonably typed,
but with manual `Keep` lifetime, leak-until-exit `Alloc`, no nullable
annotations, and no error wrapper. It is no longer the F# row's baseline: F#
has its own generated P/Invoke layer and a generated idiomatic API over it.

## Scorecard

Rough 1–5 scores, intended to show shape rather than false precision.
**Type safety** measures compile-time distinctions (handles, enums, flags).
Runtime validity is separate: both typed layers can still carry stale handles,
and raw-only paths use `R_INVALID_ID`, as the binding sections note.

| Dimension | Nim | LuaJIT | OCaml | F# | C direct |
|---|---:|---:|---:|---:|---:|
| Raw coverage / fidelity | 5 | 5 | 5 | 5 | 5 |
| Typed default-layer breadth | 2 | 1 | 5 | 5 | 5 |
| Type safety | 2 | 1 | 4 | 4 | 2 |
| Ownership / lifetime | 2 | 1 | 4 | 4 | 2 |
| Callback ergonomics | 3 | 1 | 4 | 4 | 1 |
| Error handling | 2 | 1 | 4 | 4 | 2 |
| Strings / structs / out-params | 3 | 1 | 3 | 3 | 1 |
| Documentation | 4 | 1 | 4 | 4 | 4 |
| Idiomatic feel | 3 | 2 | 5 | 4 | 5 (C) |
| Integration / portability | 3 | 5 | 4 | 4 | 5 |

## Nim

### What the API is

A 6,452-line generated `importc` layer plus a 141-line helper layer:

- [c.nim](../Raven/bindings/nim/src/raven_gui/c.nim) exposes the C names
  (`Rwindow_create`, `Rlabel_set_text`) and C doc comments.
- [raven_gui.nim](../Raven/bindings/nim/src/raven_gui.nim) adds `text`,
  `fileRead`, `actionBind`, `timerStart`, `errorSetCallback`,
  `windowFromXml`, `widgetFind`.

It is a real nimble package, tested on macOS/Linux, with static and dynamic
linking options.

### Strengths

- **Complete and faithful.** Nearly the whole public API is present under the
  C names, with the C documentation carried over.
- **Good struct story.** `{.bycopy.}` objects start zeroed, matching C’s
  `= {0}` convention, and `addr` works naturally for struct pointers.
- **Useful closure helpers.** Actions, timers and the error callback accept Nim
  closures, which covers the majority of application code.
- **Safe file helper.** `fileRead` returns `Option[string]` and frees the
  library’s buffer, rather than leaking it.
- **Straightforward build.** A clean nimble package; static and shared builds
  are possible.

### Weaknesses

- **It is a C transcription, not a Nim API.** Almost every call still looks
  like C: `Rlabel_set_text(widget, cstring(text))`, `addr r`, `cint(not
  locked)`, `R_INVALID_ID` checks.
- **Borrowed and owned strings have the same type.** Both are `cstring`.
  Only `fileRead` knows about ownership; other functions returning owned
  buffers (`Rclipboard_get_data`, `Rdiff_unified`, PDF memory output) are easy
  to leak. `text` is NUL-terminated and not suitable for length-delimited
  binary data.
- **Strings do not pass as freely as the docs imply.** In practice the sample
  needs many explicit `cstring(...)` conversions.
- **No real type safety.** Enums are `cint` aliases, booleans are `cint`,
  handles are plain `uint32`, and windows/widgets/fonts/timers are
  interchangeable. Flag values can need manual `uint32` conversion and OR-ing.
- **Closures cover only three callback families.** More than a hundred C
  callback types remain raw `{.cdecl.}` procedures with `user_data: pointer`;
  Nim closures cannot be passed to those without a trampoline.
- **Almost no out-parameter wrappers.** A color read still requires four
  locals and `addr`; a size read requires two.
- **Global action dispatch.** `actionBind` keeps a module-level table and
  allocates/does a string lookup on each event. It is not reset by
  `Rshutdown`, and raw `Raction_unbind` leaves stale entries.
- **Threading caveat.** Error callbacks can be called from Raven’s render
  thread; the helper hands a normal Nim closure to that callback. The binding
  does not provide a thread-safe dispatch or clearly resolve this with its
  “call from the starting thread” rule.
- **Thin docs on the important parts.** Ownership and lifetime are often only
  in C comments; some callback documentation is attached to the callback
  typedef rather than the setter.

**Nim verdict:** a good, pragmatic raw binding for a Nim user who is willing to
think in C. It is not an idiomatic Nim API, and its biggest missing abstraction
is ownership-aware text.

## LuaJIT

### What the API is

[raven.lua](../Raven/bindings/luajit/raven.lua) is essentially a 3,159-line
`ffi.cdef` plus `ffi.load`. It exposes:

- every C function under its C name;
- enum constants as numbers;
- structs as cdata;
- callbacks as raw function pointers.

There is no helper layer, no per-function Lua documentation, and no README of
its own.

### Strengths

- **Zero build step.** One `require`, one shared library, full API access.
- **Direct and predictable.** For an expert, the FFI is transparent: what C
  does is what Lua sees.
- **Fast integration.** No generated wrapper, no marshalling layer, and
  very little startup cost.

### Weaknesses

- **It is an ABI, not an API.** Users must know `ffi.cast`, `ffi.new`,
  `ffi.string`, pointer lifetimes and C struct layout.
- **Callbacks are entirely manual.** A callback must be cast to the correct
  function-pointer type and kept referenced by the application; if it is
  collected, Raven calls freed memory. The benchmark sample keeps a table of
  callbacks solely for this reason.
- **No ownership model.** Handles are numbers; returned strings are borrowed
  cdata; pixels and other owned buffers must be freed with the right function.
  There are no finalizers or guards.
- **No error ergonomics.** `RError` values are numbers. Errors raised inside a
  callback cannot be caught around the outer C call; the application must
  install an error callback and protect its own callbacks.
- **Booleans are integers.** `true` cannot be passed where C expects `int`;
  `0` is truthy in Lua, so `while Rdraw_frame() do` is wrong.
- **Out-parameters are manual arrays.** `ffi.new("int[1]")` and `[0]` appear
  throughout application code.
- **Documentation is the weakest of all the bindings.** There is no README
  and no per-function help. The header comment is useful but tiny compared to
  the API.
- **Documentation bug.** The header claims enum names can be passed as strings
  “where a parameter has the type of the enumeration”, but the LuaJIT module
  contains no conversion code. The standard-Lua README repeats the claim.
- **No version check.** `RAVEN_API_VERSION` is declared but not compared with
  the loaded library.

**LuaJIT verdict:** a deliberately raw FFI binding. It is excellent as an
escape hatch and poor as an application API. The benchmark’s LuaJIT row
measures this raw surface, not the more ergonomic standard-Lua C module.

### Important distinction: standard Lua

`Raven/bindings/lua` is a different, substantially better API for Lua:

- strings are copied in both directions;
- callbacks are plain Lua functions, retained and released by the module;
- `user_data` can be any Lua value;
- structs are tables;
- out-parameters are returned as extra results;
- errors raised in callbacks are caught and routed to the error callback;
- the module handles worker-thread callbacks by bringing them to the UI thread.

That is a B−-quality API, but it is **not** what the benchmark’s `luajit` row
uses. A comparison that says “Lua is unsafe” based on `luajit` would be
misleading; the C module fixes most of the raw-FFI problems at the cost of a
build step.

## OCaml

### What the API is

Two layers in one Dune package:

- **`Raven`** — the idiomatic default. `Window`, `Widget`, `Controls`,
  `Text_editor`, `Layout`, `Action`, `Xml`, `Style`, `Core`, `Error` and
  `Types`. Typed abstract handles, enum variant modules with `Unknown of int`,
  typed flag bitmasks, `string option` for nullable texts, `option` for lookup
  absence and `result` for environment failures.
- **`Raven.Raw`** — the complete generated C API: 1,646 functions under their
  C names, Ctypes types, structures, constants and callbacks. It is the
  documented escape hatch for the long tail.

`raven-gui` (dynamic) and `raven-gui-static` share the same virtual raw modules
and the same idiomatic code; choosing static is a link-time choice.

### Strengths

- **Typed handles and enums at the default layer.** `Types.window` and
  `Types.widget` are distinct; `Types.Widget_type.Tab_view`,
  `Types.Visibility.Collapsed` and the other 100 enums are variants with an
  `Unknown of int` fallback; flags are a typed bitmask.
- **Result/option model.** Constructors and loaders return
  `('T, Error.t) result`; `Widget.find` returns `widget option`; invalid
  handles are a runtime state, checked with `is_valid` functions, not a
  compile-time guarantee. `Error.t` carries the code, the severity and the
  detail.
- **No Ctypes in the idiomatic API.** Public `.mli` files contain no `Ctypes`,
  `Unsigned`, `structure ptr`, `unit ptr` or `Foreign.funptr`.
- **Careful callback threading and retention.** Generated calls release the
  OCaml runtime lock; generated callbacks take it and register their thread.
  `Action.bind` returns a subscription, `Core.timer_start` a timer, and
  `Error.set_callback` a replaceable handler; the binding keeps the closures
  alive until release.
- **Genuine static/dynamic parity.** The same idiomatic source and interface
  compile against both implementations.
- **A complete raw layer.** Every public C function remains available under its
  C name, so a missing idiomatic wrapper never blocks an application.

### Weaknesses

- **The idiomatic long tail is still raw-only.** The generated wrappers cover
  the application surface (1,389 `val`s across 22 modules: core, windows,
  widgets, layout, controls, text editor, tables, trees, actions, timers, XML,
  resources, style, dialogs, locale, shell, accessibility, testing...);
  drawing, shaders, PDF, maps, charts, node graphs, viewport and host/device
  internals stay raw-only for now.
- **Sentinel handling is now in the generator, but not universal.**
  `Widget.get_parent`, `Widget.get_child`, `Widget.get_window`,
  `Window.get_content`, `Widget.add_child`, `Resources.font_create`,
  `Resources.texture_create`, `Resources.font_set_variant` and
  `Resources.font_measure_text` now use `option`/`result` (see
  [widget_generated.mli:34](../Raven/bindings/ocaml/src/api/widget_generated.mli),
  [resources_generated.mli:9](../Raven/bindings/ocaml/src/api/resources_generated.mli)).
  Raw-only functions still use `R_INVALID_ID` directly, and a handle can go
  stale after the C object is destroyed; `is_valid` remains a runtime check.
- **Handle validity is not a compile-time guarantee.** The idiomatic conversions
  are `%identity`; passing a stale handle is a programmer error the binding does
  not detect at the boundary. The README now says so.
- **The runtime-lock policy is conservative.** The dynamic raw layer releases
  the lock around every C call. Correct for callbacks, but a per-call cost on
  paths that never call back.
- **The raw layer is Ctypes-shaped by design.** `rid`, `Unsigned`, `unit ptr`
  and `Ctypes.setf` are the price of the escape hatch; the idiomatic layer is
  the default.
- **The dynamic loader raises at module initialization** when the shared
  library is missing, before `Core.init` can be called.

**OCaml verdict:** a real two-layer binding now: a complete generated raw
surface plus a default API with typed handles, enum variants, options, results
and explicit subscription lifetimes. The remaining work is breadth, not
architecture.

## F#

### What the API is

`Raven/bindings/fsharp` is a real F# project, not an F# app over the C#
binding:

- `src/Generated/Raw.fs` — 1,646 direct `[<DllImport>]` declarations, generated
  from the C headers by `tools/bindgen/gen_fsharp.py`, plus the C enums,
  structures and callback delegates. No C# project reference and no C# runtime
  dependency.
- `src/Generated/Api.fs` — the typed types of the idiomatic layer: `[<Struct>]`
  handle wrappers (`Window`, `Widget`, `Resource`, `Timer`) and one F# enum per
  C enum.
- `src/Generated/PublicApi.fs` — 1,427 generated public functions across 24
  modules: Core, Window, Widget, Layout, Controls, TextEditor, Style,
  Resources, Dialogs, Xml, Touch, Shell, Tools, Device, Viewport, Shader,
  Script, Locale, Accessibility, Host, Testing, FileDialogs, DeviceFiles and
  the `R` raw alias.
- `src/Api.fs` — the hand-written semantic core: Core init/frame/timers,
  Window creation and XML, Widget creation/finding, Action and Error callback
  ownership, and the resource/XML helpers.
- `src/Runtime.fs` — `DllImport` resolution (`RAVEN_LIBRARY`, `RAVEN_LIB_DIR`,
  the application directory), UTF-8 text reading and callback protection.

The sample runs the same `ui.xml` and the same scenarios as the other rows, JIT
and AOT. AOT can also link Raven statically: `Raven.FSharp.Static.targets`
passes `DirectPInvoke`/`NativeLibrary` to Native AOT, and the sample's
`./run.sh --static --test` publishes a binary with no `libraven.so` beside it.
This is a source-checkout flow; the NuGet package does not carry static
archives.

### What the F# layer offers

- **Typed handles.** `Widget` and `Window` are distinct `[<Struct>]` types with
  a private representation, not `uint32`.
- **Typed enums and flags.** `WidgetType.TabView`, `Visibility.Collapsed`,
  `Backend.Null`, `WindowFlags` and the other bitmasks with `[<Flags>]`.
- **`Result<'T, RavenError>`** for constructors, loaders, resource creators,
  timers and actions; `RavenError` carries the code, severity and detail of
  Raven's error record.
- **`voption` for absence.** `Widget.find`, `Widget.parent`,
  `Window.getContent`, `Widget.getChild`, `Layout.tabViewGetTab` and the other
  C lookups whose contract returns `R_INVALID_ID` for “nothing”.
- **`option` for default/removal parameters.** `Resources.fontSetVariant`,
  `Resources.fontMeasureText`, `Widget.setFont`, `Controls.imageSetTexture`
  and the other typed wrappers whose C contract accepts `R_INVALID_ID`.
- **`IDisposable` action subscriptions.** `Action.bind` keeps the delegate alive;
  disposing it unbinds the action. Disposing an older subscription after a
  rebind does not remove the newer binding.
- **Generated breadth.** 1,427 typed functions, against 102 in the
  hand-written version, with C doc comments carried into the generated modules.
- **No Ctypes/C# leakage in the idiomatic API.** The raw layer stays public for
  binary buffers, structs and raw callbacks.
- **AOT-friendly.** The sample publishes a native executable and runs the same
  checksums.

### Weaknesses

- **Static linking is Native AOT-only and source-build-only.** JIT cannot link
  `libraven.a`; Native AOT can via `Raven.FSharp.Static.targets`, but the NuGet
  package does not carry static archives, and Linux x64 is the only validated
  static target so far.
- **CLR enums cannot carry `Unknown` explicitly.** OCaml variants keep an
  unrecognized value as `Unknown of int`; F# enums can hold an arbitrary value
  but cannot pattern-match a named `Unknown` case.
- **Binary buffer APIs stay raw-only.** `Rfont_create` from bytes,
  `Rtexture_create` from pixels, shader/SPIR-V and PDF memory buffers still use
  `Raven.Raw`; the generated text-data wrappers skip `size_t` pairs where the
  data is binary.
- **Every application-facing callback setter is typed except viewport
  drawing.** The 105 callback families have generated delegates; the typed
  layer wraps 104 subscription setters in 45 modules, and only
  `Rviewport_set_draw_callback` stays raw-only because its C callback receives
  an `RViewportDrawInfo*` rather than a painter and a size.
- **Handle validity is a runtime property.** Passing a stale handle is not
  detected at the boundary; use `Widget.isValid` or the raw layer.
- **`Window.create` still requires an explicit flags argument.** The doc says
  `WindowFlags.Default` for no flags; F# module functions cannot have optional
  arguments (only type members can).
- **The raw layer is C-shaped by design.** `uint32` handles, `nativeint`
  pointers and texts, and the generated structures; it is the escape hatch, not
  the default API.

The dedicated tests live in `tests/` (`tests/run.sh` or
`dotnet run --project tests/Raven.FSharp.Tests.fsproj`); `dotnet pack` produces
`Raven.FSharp.0.3.1`.

**F# verdict:** a genuine peer of OCaml now. The generated default layer has
the same breadth, the sentinel contracts are modeled with `option`/`voption`/
`Result`, and action/timer lifetimes are explicit. The remaining gaps are
the Native-AOT/source-build static delivery, binary buffer wrappers and the
raw-only viewport draw callback.

### Benchmark implication

The F# row now measures:

```text
F# application code
  + .NET runtime (JIT or AOT)
  + the F# binding (raw generated P/Invoke + idiomatic wrappers)
```

It does not include C# project code. The benchmark label is `fsharp-jit` or
`fsharp-aot`, not `fsharp-csharp-pinvoke`.

The F# and OCaml samples use `Rwindow_create_from_xml_file`; LuaJIT also uses
the file helper, while Nim and C read the file and call
`Rwindow_create_from_xml`. Those rows therefore exercise slightly different
XML-loading paths, so `startup_ms` and `xml_load_ms` should not be read as pure
language deltas.

## OCaml vs F#: head to head

Both bindings now have the same architecture: a complete generated raw layer,
a generated typed idiomatic layer, `Result`/`option`-style failure and absence,
typed handles and enums, and retained callbacks. They are now comparable in
breadth; the remaining differences are representational and operational.

| | OCaml | F# |
|---|---:|---:|
| Raw functions | 1,646 | 1,646 |
| Typed default-layer functions | 1,389 `val`s in 22 modules | 1,427 `let`s in 24 modules |
| Handle representation | abstract types | private `[<Struct>]` wrappers |
| Enums | variants with `Unknown of int` | CLR enums |
| Flags | 13 abstract bitmask modules | 13 `[<Flags>]` enums |
| Absence | `option` for `Widget.find`, `Widget.get_parent`, `Window.get_content`, tab/tree lookups | `voption` for the same lookups |
| Default/removal params | `option` for font/texture parameters | `option` for font/texture parameters |
| Errors | `result` for creators, loaders and resource creators | `result` for creators, loaders and resource creators |
| Callback lifetime | subscription, timer handle, replaceable handler | `IDisposable`, timer table, replaceable handler |
| Static build | yes | yes (Native AOT; source targets) |
| Packaging | opam packages | NuGet package |
| Tests | `dune runtest`, dynamic and static | dedicated `tests/` executable, sample JIT, AOT and static AOT |
| Missing library | raises at module initialization | first P/Invoke fails through the resolver |

### Where each one wins

- **Breadth: tie.** Both generate roughly 1,400 typed functions across the same
  application surface (OCaml 1,389, F# 1,427). F# has a few fewer generated
  text-buffer wrappers; OCaml generates a few more shell/tool helpers.
- **Precision: F#, narrowly.** F# uses `voption` for lookups, which avoids an
  allocation on every hit, and its generated wrappers now cover the same
  `R_INVALID_ID` contracts as OCaml's. OCaml's `option` is more idiomatic for
  ordinary code; F#'s `voption` is the better hot-path representation.
- **Type-level safety at scale: OCaml.** Both have distinct handles and typed
  flags, but OCaml's enum variants carry `Unknown of int`, so an enum value
  added by a newer Raven remains representable and matchable. F# uses CLR
  enums, which cannot express that case explicitly.
- **Integration: OCaml.** Static and dynamic implementations share one source
  API, opam packages exist, and both modes have a `dune runtest` suite. F# has
  AOT, NuGet packaging, a dedicated test executable and static Native AOT from
  a source checkout, but static archives are not packaged and JIT cannot link
  them.
- **Runtime overhead: F#.** No Ctypes conversion and no runtime-lock
  transitions. This is a performance advantage, not an API-quality one; the
  benchmark numbers show it clearly on text and callback paths.

### Ranking

The gap has closed to a photo finish:

```text
1. OCaml  A−   broad, type-safe default API; static/dynamic parity; Unknown variants
2. F#     A−   equal breadth and better hot-path absence; Native AOT static linking
```

OCaml keeps first place on JIT-level static/dynamic parity and open enum
variants. F# is now a genuine peer, not a small hand-written veneer: 1,427
typed functions, `Result`/`voption`/`option`, fixed subscription and timer
lifetimes, a test project, a NuGet package and Native AOT static linking from
a source checkout. A future review could put F# first if packaged static
linking or open enum variants stop mattering for the application.

## C direct (reference)

The C sample is not a binding, but it establishes what the bindings are
wrapping:

- full API and exact ABI;
- explicit ownership, `char*`/`size_t` lengths, out-parameters and callbacks;
- no type-safe handles, no enum checking, no automatic lifetime management;
- excellent control and transparency for a C programmer.

Its API quality is “A for C control, D for modern-language ergonomics.” The C
sample is the right baseline for performance, not for developer experience.

## Cross-cutting findings

### 1. Most bindings are C mirrors, not high-level APIs

Nim, LuaJIT and the C# binding expose the C names and C-style arguments. OCaml
and F# now have a complete raw mirror plus a generated idiomatic default layer:
both expose roughly 1,400 typed functions (OCaml 1,389, F# 1,427). The
standard-Lua module, the C++ header and a few optional wrappers (Odin
`raven_odin`, C3) also make a serious attempt at an object model. The
benchmark still compares the layers each binding actually uses, and the
OCaml/F# samples use the idiomatic layer.

### 2. Ownership is the biggest unsolved problem

- Nim: borrowed and owned `cstring` are identical; only `fileRead` frees.
- LuaJIT: no ownership information at all.
- OCaml: typed handles and nullable-text options in the idiomatic layer; raw
  pointers and manual frees only in `Raven.Raw`.
- F#: typed handles, `Result` and `IDisposable` subscriptions in the idiomatic
  layer; raw `uint32`/`nativeint` in `Raven.Raw`.
- C#: `R.Keep` and `R.Alloc` leak by design; no `IDisposable`.
- Standard Lua: the best of the Lua options, because it copies strings and
  frees library buffers.

### 3. Callback lifetime is the second biggest problem

Only OCaml and F# handle retention systematically (subscriptions, timers,
error handlers); the standard-Lua module also does. Nim handles three callback
families. C# requires `Keep` with no release. LuaJIT requires manual rooting
and can crash on GC. This is the area where a binding can turn a correct C
program into a memory-safety bug.

### 4. Type safety is shallow in most bindings

OCaml and F# now have typed handles, enums, flags, booleans and options in
their idiomatic layers. The C# binding has typed enums. Everywhere else:
- handles are plain `uint32`;
- booleans are integers;
- enums are `cint`/`int` aliases;
- out-parameters are raw pointers or arrays;
- flags are integers.

Those compile-time distinctions do not keep a handle valid forever. Both
generators map the documented `R_INVALID_ID` contracts to `option`/`result`,
but a handle can go stale after the C object is destroyed, and raw-only paths
still use invalid sentinels; `is_valid`/`isValid` remains a runtime check.

### 5. Error handling is still C-style in most bindings

OCaml and F# offer a `Result`/`Option` model over Raven's error record; the
others leave the error callback and return codes to the user. Nim provides a
callback helper; LuaJIT and C# leave more work to the user.

### 6. Documentation quality varies sharply

- Nim and OCaml carry C doc comments and have useful READMEs.
- C# carries XML docs and has a README.
- LuaJIT has no README and no per-function docs; its header comment even
  documents a string-enum feature it does not implement.
- F# has its own README and a complete generated raw layer.

### 7. Performance and API quality pull in opposite directions

OCaml has the most structured API but pays for Ctypes conversion and runtime
lock transitions; its benchmark text-get and callback costs are much higher
than C. LuaJIT is raw and unsafe but has almost no marshalling layer. Nim is
in the middle. This is a design trade-off, not evidence that “OCaml is slow”
or “LuaJIT is well designed.”

## Recommendations, in priority order

1. **Make ownership explicit in generated APIs.**
   Generate distinct borrowed/owned text types or at least paired
   `text`/`ownedText` helpers, with the correct free function. Handle
   length-delimited data separately from NUL-terminated text.

2. **Generate real per-language types where the language supports them.**
   Enums, flags and handles should be distinct types; booleans should be
   booleans; optional values should be `Option`/`option`/nullable where
   appropriate.

3. **Provide a generic callback bridge.**
   A registry/trampoline that accepts closures, retains them, releases them on
   unbind/destroy/shutdown, and optionally dispatches to the UI thread would
   remove the largest safety and ergonomics gap. This matters more than
   wrapping a few more setters by hand.

4. **Add an error wrapper.**
   `last_error` should return an option/result or raise a binding-specific
   exception, and callback exceptions should be observable rather than printed
   and dropped.

5. **Return out-parameters as tuples/records.**
   `get_size`, `get_rect`, `get_color`, `get_cursor` and `get_stats` are the
   most common ergonomic paper cuts. Generate tuple-returning wrappers for
   common cases.

6. **F# now has a real binding.**
   `Raven/bindings/fsharp` has direct P/Invoke over the C headers, typed
   handles/enums, `Result`/`voption`/`option`, `IDisposable` action
   subscriptions and about 1,427 generated functions; the sample no longer
   vendors a C# file. The binding now ships a test executable and a NuGet
   package, and supports static Native AOT linking from a source checkout.
   Remaining work: typed wrappers for binary buffer APIs and the viewport draw
   callback, and packaged static archives.

7. **Give LuaJIT a small helper module and honest docs.**
   At minimum: `text`/`bytes`, callback rooting, out-param helpers, and a
   corrected enum documentation. Keep the raw FFI available as an escape
   hatch. For application code, recommend the standard-Lua C module.

8. **OCaml now has enum variants, options/results and typed handles.**
   The lock/threading design and static/dynamic parity are preserved. The
   generator now maps the documented `R_INVALID_ID` returns and parameters to
   `option`/`result`; the remaining breadth work is the raw-only long tail.

9. **Document performance semantics.**
   API convenience often costs allocations, copies and lock transitions. Say
   so in each binding’s README so users can choose the raw layer deliberately.

## Bottom line

If “API quality” means **safety and a host-language feel**, the ranking is:

```text
OCaml (A−)  >  F# (A−)  >  Nim (B)  >  LuaJIT FFI (D+)
```

The OCaml/F# order is now a photo finish. OCaml keeps first place on
JIT-level static/dynamic parity and open enum variants; F# has equal breadth,
`voption` hot paths, generated text wrappers, a test executable, a NuGet
package and Native AOT static linking from a source checkout. F#'s CLR enums
cannot carry an explicit `Unknown`, so OCaml remains the reference
implementation — narrowly.

If it means **minimal, transparent access to the C ABI**, LuaJIT is excellent
at what it chooses to be, but it is not a high-quality application API.

The most important abstraction is no longer missing from OCaml and F#: both
now have a complete raw layer and a typed, ownership-aware and callback-aware
idiomatic layer. The remaining work across the tree is breadth (the raw-only
long tail) and bringing the same architecture to the other language bindings.
