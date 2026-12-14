(* Generated from the C headers by tools/bindgen: do not edit. *)

open Ctypes

module Raw = struct
  module Impl = Raven_static_desc.Raven_static_style_desc.Functions (Raven_static_style_bindings)
  include Impl
end

include Raw

let rtheme_set_color role ~r ~g ~b ~a =
  Raw.rtheme_set_color role r g b a

let rtheme_get_color role =
  let r_out = allocate float (0.0) in
  let g_out = allocate float (0.0) in
  let b_out = allocate float (0.0) in
  let a_out = allocate float (0.0) in
  Raw.rtheme_get_color role r_out g_out b_out a_out;
  (!@r_out, !@g_out, !@b_out, !@a_out)

let rtheme_set_accent ~r ~g ~b =
  Raw.rtheme_set_accent r g b

let rtheme_set_style_color ~widget ~style_class role ~r ~g ~b ~a =
  Raw.rtheme_set_style_color widget style_class role r g b a

let rtheme_set_style_metric ~widget ~style_class metric value =
  Raw.rtheme_set_style_metric widget style_class metric value

let rtheme_set_style_material ~widget ~style_class material =
  Raw.rtheme_set_style_material widget style_class material

let rtheme_load_from_memory xml =
  Raw.rtheme_load_from_memory xml (Unsigned.Size_t.of_int (String.length xml))

let rtheme_get_name () =
  let result = Raw.rtheme_get_name () in
  Raven_common.Helpers.text_of_opt result
