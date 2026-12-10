(** A disposable handle. *)

type t

(** Wraps the cleanup of a subscription. Binding authors use it; application
    code disposes the subscriptions the typed API returns. *)
val create : (unit -> unit) -> t

(** Runs the cleanup once. Safe to call from any thread; a second call does
    nothing. *)
val dispose : t -> unit

val is_disposed : t -> bool
