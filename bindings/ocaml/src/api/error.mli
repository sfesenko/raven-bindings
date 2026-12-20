(** Errors reported by Raven. *)

type severity = Types.Severity.t

type t = {
  code : Types.Error.t;
  severity : severity;
  detail : string;
}

(** [get_last ()] is the last error Raven recorded, or [None] when it recorded
    none. Reading it clears it. *)
val get_last : unit -> t option

(** [last_or what] is [get_last ()], or a synthetic
    [Error_invalid_operation] error whose detail says that [what] failed when
    Raven recorded nothing. *)
val last_or : string -> t

(** An error produced by the binding itself, without asking Raven and without
    clearing Raven's last error: [Error_invalid_value] with [detail]. *)
val invalid_value : string -> t

(** A stale or invalid typed handle, produced locally without asking Raven:
    [Error_invalid_id] with [detail]. *)
val invalid_handle : string -> t

(** A one-line description of the error. *)
val to_string : t -> string

(** Installs a handler for every error Raven reports, or clears it with
    [None]. The handler must not raise: the binding reports an exception on
    standard error instead of letting it unwind into Raven's C frames. *)
val set_callback : (t -> unit) option -> unit
