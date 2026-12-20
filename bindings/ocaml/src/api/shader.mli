(* The idiomatic Shader module: the generated wrappers. *)
include module type of Shader_generated

(** [dispose shader] is [destroy shader]. *)
val dispose : Types.shader -> unit
