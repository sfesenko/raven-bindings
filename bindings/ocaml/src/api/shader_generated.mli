(* Generated from the C headers by tools/bindgen (Raven 0.3): do not edit. *)
[@@@warning "-33"]

(** A shader from SPIR-V code (a fragment shader written with
    raven_effect.glsl, as in a .spv file): `size` bytes, copied. R_INVALID_ID
    when the code is not SPIR-V; a backend that refuses it reports an error
    and the effect is drawn as a rectangle.
*)
val create : string -> Types.Shader_flags.t -> (Types.resource, Error.t) result

(** The same, from a .spv file (UTF-8 path, relative to the current folder). *)
val create_from_file : string -> Types.Shader_flags.t -> (Types.resource, Error.t) result

val destroy : Types.resource -> unit

val is_valid : Types.resource -> bool

val get_flags : Types.resource -> Types.Shader_flags.t

(** A built-in effect, created the first time it is asked for. *)
val effect_get : Types.Effect.t -> Types.resource option

(** A built-in effect by its name ("aurora", "shimmer", "neon", "ripple", "plasma", "grain", "spotlight", "mesh"), or R_INVALID_ID. *)
val effect_find : string -> Types.resource option

val effect_get_name : Types.Effect.t -> string

val border_get_effect : Types.resource -> Types.resource option
