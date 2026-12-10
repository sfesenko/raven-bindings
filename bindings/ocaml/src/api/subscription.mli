(** A disposable handle. *)

type t

(** Wraps the cleanup of a subscription. Binding authors use it; application
    code disposes the subscriptions the typed API returns. *)
val create : (unit -> unit) -> t

(** [dispose] runs the cleanup once. It is safe to call from any thread; when
    several threads race, only one runs the cleanup and the others return
    without waiting for it. A callback already in flight may still run after
    [dispose] returns. *)
val dispose : t -> unit

(** Whether [dispose] has run (or is running) in some thread. *)
val is_disposed : t -> bool
