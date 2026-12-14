(* Helpers shared by the dynamic and static Raven implementations. *)

open Ctypes

(* Ctypes.string_from_ptr needs a length. C strings returned by Raven are
   NUL-terminated; find the terminator without guessing a maximum. *)
let text pointer =
  if is_null pointer then ""
  else begin
    let rec length n = if !@ (pointer +@ n) = '\000' then n else length (n + 1) in
    string_from_ptr pointer ~length:(length 0)
  end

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

let protect what function_ =
  try function_ () with
  | exception_ ->
      Printf.eprintf "raven: %s: %s\n%!" what (Printexc.to_string exception_)

let protect_ret what function_ fallback =
  try function_ () with
  | exception_ ->
      Printf.eprintf "raven: %s: %s\n%!" what (Printexc.to_string exception_);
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
  function_ (CArray.start (c_string text))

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
  function_ (CArray.start buffer)

(* A structure field of a callback type (RAllocator, RHostPlatformDesc) keeps
   the raw pointer only: the closure behind it must outlive the structure, so
   it is retained for the lifetime of the process. Use Foreign.funptr with
   Ctypes.setf instead when the closure has a shorter life. *)
let retained_functions : Obj.t list ref = ref []
let retained_mutex = Mutex.create ()

let retain handle =
  Mutex.lock retained_mutex;
  Fun.protect
    ~finally:(fun () -> Mutex.unlock retained_mutex)
    (fun () ->
      retained_functions := Obj.repr handle :: !retained_functions)

let funptr :
    type a b. ?runtime_lock:bool -> ?thread_registration:bool ->
    (a -> b) fn -> (a -> b) -> (a -> b) static_funptr =
 fun ?(runtime_lock = true) ?(thread_registration = true) function_type function_ ->
  let (module Callback : Foreign.Funptr with type fn = a -> b) =
    Foreign.dynamic_funptr ~runtime_lock ~thread_registration function_type
  in
  let handle = Callback.of_fun function_ in
  retain handle;
  coerce Callback.t (static_funptr function_type) handle
