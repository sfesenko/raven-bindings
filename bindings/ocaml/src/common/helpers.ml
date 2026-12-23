(* Helpers shared by the dynamic and static Raven implementations. *)

open Ctypes

external c_string_length : nativeint -> int = "caml_raven_c_string_length"
external version_at : nativeint -> string = "caml_raven_version_at"

(* Ctypes.string_from_ptr needs a length. C strings returned by Raven are
   NUL-terminated; C strlen finds the terminator instead of an OCaml loop per
   byte (large texts return often). *)
let text pointer =
  if is_null pointer then ""
  else
    let length = c_string_length (raw_address_of_ptr (to_voidp pointer)) in
    string_from_ptr pointer ~length

let validate_version ~expected ~api actual =
  if actual <> expected then
    failwith
      (Printf.sprintf
         "Raven library ABI mismatch: loaded Rget_version() = %S, headers expect %s (RAVEN_API_VERSION %S); set RAVEN_LIBRARY to a matching libraven build"
         actual expected api)

(* A text that Raven does not document as nullable. Its NULL (a contract that
   slipped through) reads as "" rather than as a crash in string_from_ptr, as
   Raven itself returns "" for a missing text. *)
let text_typ : string typ =
  view (ptr char)
    ~read:text
    ~write:(fun value -> coerce string (ptr char) value)

(* A text that may be NULL: Raven's documented non-null returns read as ""
   rather than crash if a header contract slips. *)
let text_of_opt = function
  | Some text -> text
  | None -> ""

(* Raven booleans are ints (R_TRUE / R_FALSE), never C99 bools. *)
let bool_typ : bool typ =
  view int
    ~read:(fun value -> value <> 0)
    ~write:(fun value -> if value then 1 else 0)

(* Raven bitmasks are Ruint values; their constants are OCaml ints, so that
   they combine with lor / land. A 32-bit mask fits an OCaml int. *)
let bits_typ : int typ =
  view uint32_t
    ~read:(fun value -> Unsigned.UInt32.to_int value)
    ~write:(fun value -> Unsigned.UInt32.of_int value)

(* A structure the C function fills. Ctypes.make does not zero, and a call the
   API guard rejects (before Rinit, from a worker thread) returns before
   writing: zero it, so that the caller never reads garbage. One C memset of
   the whole region, not one Ctypes write per byte. *)
external zero_region : nativeint -> int -> unit = "caml_raven_zero_region"

let make_zeroed : type a s. (a, s) structured typ -> (a, s) structured =
 fun typ ->
  let value = make typ in
  zero_region (raw_address_of_ptr (to_voidp (addr value))) (sizeof typ);
  value

let log_exception what exception_ =
  let message = Printexc.to_string exception_ in
  let backtrace = Printexc.get_backtrace () in
  if backtrace = "" then
    Printf.eprintf "raven: %s: %s\n%!" what message
  else
    Printf.eprintf "raven: %s: %s\n%s%!" what message backtrace

let protect what function_ =
  try function_ () with
  | exception_ -> log_exception what exception_

let protect_ret what function_ fallback =
  try function_ () with
  | exception_ ->
      log_exception what exception_;
      fallback

(* The C strings below live in C memory that outlives a minor collection;
   String_val does not, so a structure field can only be filled from a copy. *)
let c_string text =
  let length = String.length text in
  let buffer = CArray.make char (length + 1) in
  for index = 0 to length - 1 do CArray.set buffer index text.[index] done;
  CArray.set buffer length '\000';
  buffer

let with_c_string text function_ =
  let buffer = c_string text in
  let result = function_ (CArray.start buffer) in
  (* Keep the copy reachable while the C call runs. *)
  ignore (Sys.opaque_identity buffer);
  result

let with_c_strings texts function_ =
  let count = Array.length texts in
  let pointers = CArray.make (ptr char) count in
  let buffers =
    Array.init count (fun index ->
        let buffer = c_string texts.(index) in
        CArray.set pointers index (CArray.start buffer);
        buffer)
  in
  let result = function_ (CArray.start pointers) in
  (* Keep the buffers reachable while the call runs. *)
  ignore (Sys.opaque_identity buffers);
  result

let with_floats values function_ =
  let count = Array.length values in
  let buffer = CArray.make float count in
  Array.iteri (fun index value -> CArray.set buffer index value) values;
  let result = function_ (CArray.start buffer) in
  ignore (Sys.opaque_identity buffer);
  result

(* Scoped retention for raw values whose C representation keeps only a raw
   pointer (dynamic function pointers, structure callback fields). Retaining a
   value keeps it reachable while the token lives; [with_retained] releases on
   return or exception, so repeated creation does not grow the table forever. *)
module Callback = struct
  type retained = {
    id : int;
    released : bool Atomic.t;
  }

  let table : (int, Obj.t) Hashtbl.t = Hashtbl.create 16
  let mutex = Mutex.create ()
  let next_id = ref 0

  let with_lock function_ =
    Mutex.lock mutex;
    Fun.protect ~finally:(fun () -> Mutex.unlock mutex) function_

  let retain value =
    let id =
      with_lock (fun () ->
          incr next_id;
          let id = !next_id in
          Hashtbl.replace table id (Obj.repr value);
          id)
    in
    { id; released = Atomic.make false }

  let release token =
    if Atomic.compare_and_set token.released false true then
      with_lock (fun () -> Hashtbl.remove table token.id)

  let release_all () =
    with_lock (fun () -> Hashtbl.reset table)

  let retained_count () = with_lock (fun () -> Hashtbl.length table)

  let with_retained value function_ =
    let token = retain value in
    Fun.protect
      ~finally:(fun () -> release token)
      (fun () -> function_ value)

  (* Creates a dynamic function pointer whose closure is rooted for the
     duration of [function__] and freed afterwards. Use this instead of
     [Helpers.funptr] when the structure or callback is scoped. *)
  let with_funptr :
      type a b c. ?runtime_lock:bool -> ?thread_registration:bool ->
      (a -> b) fn -> (a -> b) ->
      ((a -> b) static_funptr -> c) -> c =
   fun ?(runtime_lock = true) ?(thread_registration = true)
      function_type function_ function__ ->
    let (module Dynamic : Foreign.Funptr with type fn = a -> b) =
      Foreign.dynamic_funptr ~runtime_lock ~thread_registration function_type
    in
    Dynamic.with_fun function_ (fun handle ->
        function__
          (coerce Dynamic.t (static_funptr function_type) handle))
end

(* A raw function pointer like [Foreign.funptr], but with explicit lifetime:
   the closure behind the pointer stays reachable while [function__] runs and
   is freed on return or exception. Keep the pointer in the continuation, or
   retain it explicitly with [Callback.retain] when Rust/Raven keeps a copy. *)
let with_funptr :
    type a b c. ?runtime_lock:bool -> ?thread_registration:bool ->
    (a -> b) fn -> (a -> b) -> ((a -> b) static_funptr -> c) -> c =
 fun ?runtime_lock ?thread_registration function_type function_ function__ ->
  Callback.with_funptr ?runtime_lock ?thread_registration function_type
    function_ function__

(* Compatibility helper: the returned pointer owns the dynamic callback. The
   OCaml value must stay reachable while Raven can call through the pointer;
   dropping the value frees the callback. Prefer [with_funptr] or
   [Callback.with_retained] for a scoped lifetime. *)
let funptr :
    type a b. ?runtime_lock:bool -> ?thread_registration:bool ->
    (a -> b) fn -> (a -> b) -> (a -> b) static_funptr =
 fun ?(runtime_lock = true) ?(thread_registration = true) function_type function_ ->
  let (module Dynamic : Foreign.Funptr with type fn = a -> b) =
    Foreign.dynamic_funptr ~runtime_lock ~thread_registration function_type
  in
  let handle = Dynamic.of_fun function_ in
  let original =
    coerce Dynamic.t (static_funptr function_type) handle
  in
  (* Return a fresh pointer value that does not share the block stored inside
     [handle], so the finaliser can capture [handle] (to call the supported
     [Dynamic.free]) without creating a self-reference that would keep the
     pointer alive. The finaliser frees the ctypes handle explicitly. *)
  let pointer =
    let as_pointer =
      coerce (static_funptr function_type) (ptr void) original
    in
    coerce (ptr void) (static_funptr function_type) as_pointer
  in
  Gc.finalise (fun _ -> Dynamic.free handle) pointer;
  pointer
