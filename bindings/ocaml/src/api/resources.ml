(* The idiomatic Resources module: the generated wrappers. *)
include Resources_generated

(** Alias of [font_destroy], returning [unit]. *)
let font_dispose font = font_destroy font

(** Alias of [texture_destroy], returning [unit]. *)
let texture_dispose texture = texture_destroy texture
