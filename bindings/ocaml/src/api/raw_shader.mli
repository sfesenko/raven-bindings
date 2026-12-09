(* Generated from the C headers by tools/bindgen (Raven 0.3): do not edit. *)
[@@@warning "-33"]

open Ctypes
open Raven_common.Types

(** A shader from SPIR-V code (a fragment shader written with
    raven_effect.glsl, as in a .spv file): `size` bytes, copied. R_INVALID_ID
    when the code is not SPIR-V; a backend that refuses it reports an error
    and the effect is drawn as a rectangle.

    The length of [spirv] is used.
*)
val rshader_create : string -> int -> rid

(** The same, from a .spv file (UTF-8 path, relative to the current folder). *)
val rshader_create_from_file : string -> int -> rid

val rshader_destroy : rid -> unit

val rshader_is_valid : rid -> bool

(** Compare with [land] and the [Types.r_shader_*] constants. *)
val rshader_get_flags : rid -> int

(** A built-in effect, created the first time it is asked for. *)
val reffect_get : int -> rid

(** A built-in effect by its name ("aurora", "shimmer", "neon", "ripple", "plasma", "grain", "spotlight", "mesh"), or R_INVALID_ID. *)
val reffect_find : string -> rid

val reffect_get_name : int -> string

(** Its colors and parameters when nothing else is given (Rshader_look_init uses them). *)
val reffect_get_defaults : int -> r_shader_look structure

(** White to white, no parameter, no texture, square corners, animated when the shader is. *)
val rshader_look_init : r_shader_look structure ptr -> unit

(** Fills a look with the defaults of the shader when it is a built-in effect (else Rshader_look_init). *)
val rshader_look_defaults : rid -> r_shader_look structure ptr -> unit

(** From a paint callback: draws the effect over a rectangle of the
    widget (logical units, from its top left corner).
*)
val rdraw_shader : r_painter structure ptr -> rid -> x:float -> y:float -> width:float -> height:float -> r_shader_look structure ptr -> unit

(** The background of a border becomes an effect (its Background,
    if any, is drawn under it; its child over it). R_INVALID_ID removes it.
    XML: Effect="aurora" or Effect="file.spv", EffectColor, EffectColor2,
    EffectParams="a,b,c,d", EffectAnimate, EffectBackdrop (for a file).
*)
val rborder_set_effect : border:rid -> shader:rid -> r_shader_look structure ptr -> unit

val rborder_get_effect : rid -> rid
