(* The idiomatic Resources module: the generated wrappers. *)
include module type of Resources_generated

(** [font_dispose font] is [font_destroy font]. *)
val font_dispose : Types.font -> unit

(** [texture_dispose texture] is [texture_destroy texture]. *)
val texture_dispose : Types.texture -> unit
