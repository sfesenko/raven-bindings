(* Generated from the C headers by tools/bindgen (Raven 0.3): do not edit. *)
[@@@warning "-33"]

open Ctypes
open Raven_common.Types

(** Loads a script given as text (not an XML document): its
    functions become actions, its globals are initialized.
    name Names it in the diagnostics (a file name); may be NULL.
    Returns: R_FALSE when it has an error (nothing of it is installed).

    The length of [source] is used.
*)
val rscript_load : string -> string option -> bool

(** The same from a file (.rvs). *)
val rscript_load_file : string -> bool

(** Checks a script, or the scripts of an XML document and the
    functions its widgets name, without running anything nor building a
    widget. The diagnostics are reported as usual.
    source A script, or an XML document (text that starts with '<').
    Returns: The number of errors.

    The length of [source] is used.
*)
val rscript_check : string -> string option -> int

(** Returns: The number of errors in the file (a .rvs or an .xml), -1 when it cannot be read. *)
val rscript_check_file : string -> int

(** Formats a script: one statement per line, blocks indented,
    spaces around operators; comments are kept.
    indent One level of indentation; NULL for four spaces.
    Returns: The text, valid until the next call; NULL when the script has a
    syntax error (it is not changed).

    The length of [source] is used.
*)
val rscript_format : string -> string option -> string option

(** Removes every script function (their actions are unbound) and every global. Not while a script runs. *)
val rscript_reset : unit -> unit

(** Returns: R_TRUE when a script function has that name. *)
val rscript_has_function : string -> bool

(** R_FALSE: the <Script> elements of the documents are read but not
    compiled nor run (a design tool that shows interfaces without running
    them). On by default.
*)
val rscript_set_enabled : bool -> unit

val rscript_is_enabled : unit -> bool

(** The limits of the scripts. 0 keeps a value.
    max_instructions Instructions one invocation (an event) may run (10 000 000).
    max_depth Calls nested (200).
    max_memory Bytes of strings and arrays alive (64 MB).
*)
val rscript_set_limits : Unsigned.uint32 -> int -> Unsigned.size_t -> unit

val rscript_set_log_callback : r_script_log_callback option -> unit ptr -> unit

val rscript_set_diagnostic_callback : r_script_diagnostic_callback option -> unit ptr -> unit
