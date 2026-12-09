(* Generated from the C headers by tools/bindgen (Raven 0.3): do not edit. *)
[@@@warning "-33"]

open Ctypes
open Raven_common.Types

module Chunk1 (F : Ctypes.FOREIGN) = struct
  open F
  let rlook_set = foreign "Rlook_set" (int @-> returning (void))
  let rlook_get = foreign "Rlook_get" (void @-> returning (int))
  let rtheme_apply = foreign "Rtheme_apply" (int @-> returning (void))
  let rtheme_set_color = foreign "Rtheme_set_color" (int @-> float @-> float @-> float @-> float @-> returning (void))
  let rtheme_get_color = foreign "Rtheme_get_color" (int @-> ptr float @-> ptr float @-> ptr float @-> ptr float @-> returning (void))
  let rtheme_set_metric = foreign "Rtheme_set_metric" (int @-> float @-> returning (void))
  let rtheme_get_metric = foreign "Rtheme_get_metric" (int @-> returning (float))
  let rtheme_set_material = foreign "Rtheme_set_material" (int @-> returning (void))
  let rtheme_get_material = foreign "Rtheme_get_material" (void @-> returning (int))
  let rtheme_set_font = foreign "Rtheme_set_font" (rid @-> returning (void))
  let rtheme_get_font = foreign "Rtheme_get_font" (void @-> returning (rid))
  let rtheme_set_accent = foreign "Rtheme_set_accent" (float @-> float @-> float @-> returning (void))
  let rtheme_set_dark = foreign "Rtheme_set_dark" (Raven_common.Helpers.bool_typ @-> returning (void))
  let rtheme_get_system_dark = foreign "Rtheme_get_system_dark" (void @-> returning (int))
  let rtheme_follow_system = foreign "Rtheme_follow_system" (Raven_common.Helpers.bool_typ @-> returning (void))
  let rtheme_is_dark = foreign "Rtheme_is_dark" (void @-> returning (Raven_common.Helpers.bool_typ))
end

module Chunk2 (F : Ctypes.FOREIGN) = struct
  open F
  let rtheme_set_wallpaper = foreign "Rtheme_set_wallpaper" (rid @-> returning (void))
  let rtheme_get_wallpaper = foreign "Rtheme_get_wallpaper" (void @-> returning (rid))
  let rtheme_set_style_color = foreign "Rtheme_set_style_color" (string_opt @-> string_opt @-> int @-> float @-> float @-> float @-> float @-> returning (void))
  let rtheme_set_style_metric = foreign "Rtheme_set_style_metric" (string @-> string @-> int @-> float @-> returning (void))
  let rtheme_set_style_material = foreign "Rtheme_set_style_material" (string @-> string @-> int @-> returning (void))
  let rtheme_clear_styles = foreign "Rtheme_clear_styles" (void @-> returning (void))
  let rtheme_load = foreign "Rtheme_load" (string @-> returning (string_opt))
  let rtheme_load_from_memory = foreign "Rtheme_load_from_memory" (string @-> size_t @-> returning (string_opt))
  let rtheme_use = foreign "Rtheme_use" (string @-> returning (Raven_common.Helpers.bool_typ))
  let rtheme_get_name = foreign "Rtheme_get_name" (void @-> returning (Raven_common.Helpers.text_typ))
  let rtheme_get_count = foreign "Rtheme_get_count" (void @-> returning (int))
  let rtheme_get_name_at = foreign "Rtheme_get_name_at" (int @-> returning (string_opt))
  let rtheme_save = foreign "Rtheme_save" (string @-> string_opt @-> returning (int))
end

module Functions (F : Ctypes.FOREIGN) = struct
  module Part1 = Chunk1(F)
  include Part1
  module Part2 = Chunk2(F)
  include Part2
end
