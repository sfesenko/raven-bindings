# Building Raven's OCaml bindings

The OCaml binding is generated from Raven's public headers. The API is one
structured `Raven` library with two implementations:

- `raven-gui`: the default implementation, which loads the shared Raven
  library at run time.
- `raven-gui-static`: an implementation that links `libraven.a` at build time.

Both implementations expose exactly the same public modules, so the OCaml
source is the same. Only the link-time Dune dependency changes.

Requires OCaml 5.1+, Dune 3.20+, Ctypes and ctypes-foreign 0.23+, and
integers; the static implementation also needs dune-configurator and
pkg-config (or the `conf-pkg-config` opam package).

## Modules

Functions are grouped by their public C header:

```text
Raven.Accessibility     Raven.Controls      Raven.Core
Raven.Device            Raven.Dialogs       Raven.Draw
Raven.Host              Raven.Layout        Raven.Locale
Raven.Resources         Raven.Script        Raven.Shader
Raven.Shell             Raven.Style         Raven.Testing
Raven.Text_editor       Raven.Tools         Raven.Touch
Raven.Viewport          Raven.Widget        Raven.Window
Raven.Xml
```

`Raven.Types` contains all types, enums, constants, callbacks, and structure
field accessors. `Raven.Helpers` contains backend-independent helpers: `text`,
`text_typ`, `bool_typ`, `bits_typ`, `protect`, `with_c_string`/`with_c_strings`/
`with_floats`, and `funptr`.

```ocaml
open Ctypes
open Raven
open Types

let () =
  if not (Core.rinit r_backend_default) then exit 1;
  let _window = Xml.window_from_xml
      "<Window Title=\"Hi\"><Button Text=\"Quit\" OnClicked=\"quit\"/></Window>"
  in
  Core.action_bind "quit" (fun _sender _action -> Core.rquit 0);
  while Core.rwait_frame (-1.0) do () done;
  Core.rshutdown ()
```

OCaml names are lowercase versions of the C names: `Rinit` is `Core.rinit`,
`Rwindow_create` is `Window.rwindow_create`, and `R_BACKEND_NULL` is
`Types.r_backend_null`.

A text that C may pass or return as NULL is a `string option` (`Ctypes.string_opt`
underneath); every other text is a plain `string`, read through a view that
turns an unexpected NULL into `""`:

```ocaml
Resources.ricon_get_name (-1)          (* None *)
Window.rstate_set_string "key" None    (* a NULL value removes it *)
Controls.rlabel_set_text label "text"  (* plain string: C never takes NULL here *)
```

The C API becomes an OCaml one where the C shape would be error-prone:

```ocaml
(* bools, and bitmasks as ints *)
if not (Core.ris_running ()) then () else ignore (Core.rdraw_frame ());
let flags = r_window_default lor r_window_hidden in
let window = Window.rwindow_create "Title" ~width:800 ~height:600 ~flags in

(* arguments of the same type are labelled *)
Draw.rdraw_text painter font ~size:14. ~x:8. ~y:8. "text" ~r ~g ~b ~a;

(* a text carries its length: no size_t to pass *)
let font = Resources.rfont_create ttf_bytes in

(* output parameters are returned (the C return value first, when not void) *)
let width, height = Window.rwindow_get_size window in
let code, detail, severity = Core.rerror_get_last () in
let focused, info = Window.rwindow_get_text_input_info window in
```

Callbacks are Ctypes closures (`Some callback` or `None`). `Core.action_bind`,
`Core.action_bind_with_parameters`, `Core.action_set_default_handler`,
`Core.timer_start` and `Core.error_set_callback` keep their closure alive until
it is unbound, stopped or replaced. The generated callback setters do not: keep
the value in a module-level binding while Raven may call it, and wrap the
handler in `Raven.Helpers.protect` so an exception does not unwind into C.

## Shared library (default)

```sh
cmake -S Raven -B Raven/build-shared -DRAVEN_BUILD_SHARED=ON
cmake --build Raven/build-shared --parallel

cd Raven/bindings/ocaml
dune build -p raven-gui @install
dune install -p raven-gui --prefix "$HOME/.local/ocaml-raven"
export OCAMLPATH="$HOME/.local/ocaml-raven/lib:${OCAMLPATH:-}"
```

Use `(libraries raven-gui)` in a Dune project. At run time the implementation
looks for `RAVEN_LIBRARY`, then for the normal platform library names:

```sh
RAVEN_LIBRARY="$PWD/Raven/build-shared/libraven.so" dune exec ./my_app.exe
```

## Static library

```sh
cmake -S Raven -B Raven/build -DRAVEN_BUILD_SHARED=OFF
cmake --build Raven/build --parallel
cmake --install Raven/build --prefix /path/to/raven-static

cd Raven/bindings/ocaml
dune clean
export PKG_CONFIG_PATH="/path/to/raven-static/lib/pkgconfig:${PKG_CONFIG_PATH:-}"
dune build @install
dune install --prefix "$HOME/.local/ocaml-raven" raven-gui raven-gui-static
export OCAMLPATH="$HOME/.local/ocaml-raven/lib:${OCAMLPATH:-}"
```

`dune clean` is not optional: Dune caches the flags that the configure rule got
from `pkg-config` and does not track `PKG_CONFIG_PATH`, so an incremental build
would keep linking the previous prefix.

Use both libraries in the final executable:

```lisp
(executable
 (name my_app)
 (libraries raven-gui raven-gui-static))
```

The OCaml source is unchanged; in particular there is no `open Raven_static`.
The executable has no runtime dependency on `libraven.so`. Most static C
marshalling stubs are generated by Ctypes during the Dune build; six
string-heavy functions in `Core`, `Controls`, and `Window` use generated direct
C stubs. A C compiler and the installed `raven.pc` are required; Python is not.

Applications can keep their own library code against `raven-gui` alone and
choose dynamic or static linking in the executable. This is how the widget
factory builds the same `Factory` library both ways.

## Sample and notes

The OCaml widget-factory port is in `RavenSamples/ocaml/widget_factory`:

```sh
cd RavenSamples/ocaml/widget_factory
./build.sh --test           # the binding's regression tests, then the sample
./build.sh
./build.sh --static --test  # clean static build, direct stubs, sample
```

The regression tests of the binding run on their own too; they need the shared
library:

```sh
cd Raven/bindings/ocaml
RAVEN_LIBRARY=/path/to/libraven.so dune runtest
```

They check texts that may be NULL, the OCaml shape (bool, tuples, lengths,
retained function pointers), that a timer handler and the error callback
survive a full major GC, and that a callback from a Raven worker thread runs.
The same tests run against the static implementation:

```sh
cd Raven/bindings/ocaml
PKG_CONFIG_PATH=/path/to/raven-static/lib/pkgconfig RAVEN_STATIC_TESTS=1 dune runtest
```

Raven copies input strings. Function-returned strings are copied into OCaml
strings by Ctypes or by the direct string stub; `char ptr` values in
structures and callback results are borrowed. Pass `None` for optional
callbacks. `Ctypes.make r_init_desc` is uninitialized, so set every field
before `rinit_ex`.

Call Raven from the thread that called `rinit`. Raven calls callbacks from that
thread, from its render thread and from its worker threads: the generated calls
release the OCaml runtime lock while they run in C, and every callback takes it
and registers its thread, so an OCaml closure is safe to call from any of them.
The helpers above retain their closure; a value given to a generated callback
setter must be kept reachable by the application, and its handler wrapped in
`Raven.Helpers.protect`.

Static linking and stripping are separate from the API choice. The static
executable contains the OCaml runtime, Ctypes, and Raven; `strip` removes only
debug information, not the OCaml frame tables required at run time.

The source is portable stock OCaml. OxCaml (0xCaml) can use the same C ABI, but
build the binding in a separate OxCaml switch; do not mix OxCaml and stock OCaml
archives.
