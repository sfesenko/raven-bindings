(* The idiomatic Resources module: the generated wrappers. *)
include module type of Resources_generated

(** [font_dispose font] is [font_destroy font]. Safe again once the handle is
    destroyed; Raven refuses to delete built-in, monospace or derived style
    fonts, which stay valid after the call. *)
val font_dispose : Types.font -> unit

(** [texture_dispose texture] is [texture_destroy texture]. *)
val texture_dispose : Types.texture -> unit
