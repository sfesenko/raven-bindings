(* Generated from the C headers by tools/bindgen (Raven 0.3): do not edit. *)
[@@@warning "-33"]

open Ctypes
open Raven_common.Types

(* The C calls, with the C shape: the public values below wrap them. *)
module Raw = struct
  let rlook_set = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rlook_set" (int @-> returning (void))
  let rlook_get = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rlook_get" (void @-> returning (int))
  let rtheme_apply = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtheme_apply" (int @-> returning (void))
  let rtheme_set_color = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtheme_set_color" (int @-> float @-> float @-> float @-> float @-> returning (void))
  let rtheme_get_color = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtheme_get_color" (int @-> ptr float @-> ptr float @-> ptr float @-> ptr float @-> returning (void))
  let rtheme_set_metric = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtheme_set_metric" (int @-> float @-> returning (void))
  let rtheme_get_metric = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtheme_get_metric" (int @-> returning (float))
  let rtheme_set_material = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtheme_set_material" (int @-> returning (void))
  let rtheme_get_material = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtheme_get_material" (void @-> returning (int))
  let rtheme_set_font = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtheme_set_font" (rid @-> returning (void))
  let rtheme_get_font = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtheme_get_font" (void @-> returning (rid))
  let rtheme_set_accent = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtheme_set_accent" (float @-> float @-> float @-> returning (void))
  let rtheme_set_dark = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtheme_set_dark" (Raven_common.Helpers.bool_typ @-> returning (void))
  let rtheme_get_system_dark = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtheme_get_system_dark" (void @-> returning (int))
  let rtheme_follow_system = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtheme_follow_system" (Raven_common.Helpers.bool_typ @-> returning (void))
  let rtheme_is_dark = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtheme_is_dark" (void @-> returning (Raven_common.Helpers.bool_typ))
  let rtheme_set_wallpaper = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtheme_set_wallpaper" (rid @-> returning (void))
  let rtheme_get_wallpaper = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtheme_get_wallpaper" (void @-> returning (rid))
  let rtheme_set_style_color = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtheme_set_style_color" (string_opt @-> string_opt @-> int @-> float @-> float @-> float @-> float @-> returning (void))
  let rtheme_set_style_metric = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtheme_set_style_metric" (string @-> string @-> int @-> float @-> returning (void))
  let rtheme_set_style_material = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtheme_set_style_material" (string @-> string @-> int @-> returning (void))
  let rtheme_clear_styles = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtheme_clear_styles" (void @-> returning (void))
  let rtheme_load = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtheme_load" (string @-> returning (string_opt))
  let rtheme_load_from_memory = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtheme_load_from_memory" (string @-> size_t @-> returning (string_opt))
  let rtheme_use = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtheme_use" (string @-> returning (Raven_common.Helpers.bool_typ))
  let rtheme_get_name = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtheme_get_name" (void @-> returning (string_opt))
  let rtheme_get_count = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtheme_get_count" (void @-> returning (int))
  let rtheme_get_name_at = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtheme_get_name_at" (int @-> returning (string_opt))
  let rtheme_save = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtheme_save" (string @-> string_opt @-> returning (int))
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
