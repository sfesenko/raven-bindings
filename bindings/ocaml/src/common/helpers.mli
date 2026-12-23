(* Helpers shared by the dynamic and static Raven implementations. *)

open Ctypes

(** [text pointer] is the NUL-terminated text at [pointer], or [""] when
    [pointer] is null. Raven owns the pointer; the result is a copy. *)
val text : char ptr -> string

(** The Ctypes type of a text that Raven does not document as nullable: a NULL
    reads as [""], so that a contract that changed under the binding cannot
    crash it. *)
val text_typ : string typ

(** [text_of_opt None] is [""]; [text_of_opt (Some text)] is [text]. *)
val text_of_opt : string option -> string

(** [version_at address] calls the function at [address] returning a
    NUL-terminated text (no arguments) and copies its result ("" for NULL). *)
val version_at : nativeint -> string

(** [validate_version ~expected ~api actual] compares a library version to
    the header version and raises [Failure] with ABI guidance on a mismatch. *)
val validate_version : expected:string -> api:string -> string -> unit

(** The Ctypes type of a Raven boolean: an [int] that is 0 or not 0. *)
val bool_typ : bool typ

(** The Ctypes type of a Raven bitmask: a [Ruint] seen as an [int]. *)
val bits_typ : int typ

(** [make_zeroed t] is a zeroed [Ctypes.make t]: for a structure a C function
    fills, so that a call it rejects (the API guard, before [Rinit]) leaves
    zeros rather than uninitialised memory. *)
val make_zeroed : ('a, 's) structured typ -> ('a, 's) structured

(** [log_exception what exception_] reports [exception_] on standard error,
    with the OCaml backtrace when backtrace recording is enabled. *)
val log_exception : string -> exn -> unit

(** [protect what function_] runs [function_] and reports an exception on
    standard error instead of letting it unwind into Raven's C frames. *)
val protect : string -> (unit -> unit) -> unit

(** [protect_ret what function_ fallback] is [protect] for a callback whose C
    return value decides what Raven does; an exception returns [fallback]. *)
val protect_ret : string -> (unit -> 'a) -> 'a -> 'a

(** [with_c_string text f] gives [f] a NUL-terminated copy of [text] that lives
    while [f] runs: for a structure field of type [char ptr], which C must be
    able to read after the call. *)
val with_c_string : string -> (char ptr -> 'a) -> 'a

(** [with_c_strings texts f] is [with_c_string] for several texts: [f]
    receives a C array of NUL-terminated texts, as a [const char* const*]
    argument wants it (with [Array.length texts] as its count). *)
val with_c_strings : string array -> (char ptr ptr -> 'a) -> 'a

(** [with_floats values f] gives [f] a copy of [values] as a [float array]
    for a [const float*] argument. *)
val with_floats : float array -> (float ptr -> 'a) -> 'a

(** Scoped retention of OCaml values behind raw C pointers. *)
module Callback : sig
  type retained

  (** Keeps [value] reachable until {!release}; the token is idempotent. *)
  val retain : 'a -> retained

  (** Drops the retention. Calling it twice is a no-op. *)
  val release : retained -> unit

  (** Drops every token. For shutdown and tests. *)
  val release_all : unit -> unit

  (** Number of retained values; for tests. *)
  val retained_count : unit -> int

  (** [with_retained value f] retains [value] while [f value] runs and releases
      it on return or exception. *)
  val with_retained : 'a -> ('a -> 'b) -> 'b

  (** [with_funptr function_type function_ f] creates a raw function pointer
      for [function_], keeps its closure reachable while [f pointer] runs and
      frees it on return or exception. The pointer must not be used after [f]
      returns; retain the closure longer with {!retain} if Raven keeps a copy. *)
  val with_funptr :
    ?runtime_lock:bool -> ?thread_registration:bool ->
    ('a -> 'b) fn -> ('a -> 'b) -> (('a -> 'b) static_funptr -> 'c) -> 'c
end

(** [with_funptr function_type function_ f] is {!Callback.with_funptr}. *)
val with_funptr :
  ?runtime_lock:bool -> ?thread_registration:bool ->
  ('a -> 'b) fn -> ('a -> 'b) -> (('a -> 'b) static_funptr -> 'c) -> 'c

(** [funptr function_type function_] makes a raw C function pointer that calls
    [function_]. The returned value owns the dynamic callback: keep the
    [static_funptr] value reachable while Raven may call through it (dropping
    it frees the callback); for a callback stored in a structure that outlives
    one call, use {!Callback.with_funptr} or retain the value explicitly with
    {!Callback.retain}. The closure takes the OCaml runtime lock and registers
    its thread when Raven calls it (pass [~runtime_lock:false] when OCaml calls
    the pointer itself, since the lock is then already held). *)
val funptr :
  ?runtime_lock:bool -> ?thread_registration:bool ->
  ('a -> 'b) fn -> ('a -> 'b) -> ('a -> 'b) static_funptr
