(* The idiomatic Shader module: the generated wrappers. *)
include Shader_generated

(** Alias of [destroy], returning [unit]. *)
let dispose shader = destroy shader
