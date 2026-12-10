(** A straight-alpha RGBA color: each component goes from 0 to 1. *)

type t = {
  r : float;
  g : float;
  b : float;
  a : float;
}

val rgba : float -> float -> float -> float -> t
