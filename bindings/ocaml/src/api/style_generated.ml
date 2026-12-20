(* Generated from the C headers by tools/bindgen (Raven 0.3): do not edit. *)


let look_set look =
  Raw_style.rlook_set (Types.Look.to_int look)

let look_get () =
  let raw_value = Raw_style.rlook_get () in
  Types.Look.of_int raw_value

let theme_apply theme =
  Raw_style.rtheme_apply (Types.Theme.to_int theme)

let theme_set_color role ~r ~g ~b ~a =
  Raw_style.rtheme_set_color (Types.Color_role.to_int role) ~r:(r) ~g:(g) ~b:(b) ~a:(a)

let theme_get_color role =
  Raw_style.rtheme_get_color (Types.Color_role.to_int role)

let theme_set_metric metric value =
  Raw_style.rtheme_set_metric (Types.Metric.to_int metric) (value)

let theme_get_metric metric =
  Raw_style.rtheme_get_metric (Types.Metric.to_int metric)

let theme_set_material material =
  Raw_style.rtheme_set_material (Types.Material.to_int material)

let theme_get_material () =
  let raw_value = Raw_style.rtheme_get_material () in
  Types.Material.of_int raw_value

let theme_set_font font =
  if not ((Internal.is_valid_font font)) then ()
  else
    Raw_style.rtheme_set_font (Internal.font_raw_rid font)

let theme_get_font () =
  let raw_value = Raw_style.rtheme_get_font () in
  Internal.font_of_rid raw_value

let theme_set_accent ~r ~g ~b =
  Raw_style.rtheme_set_accent ~r:(r) ~g:(g) ~b:(b)

let theme_set_dark dark =
  Raw_style.rtheme_set_dark (dark)

let theme_get_system_dark () =
  Raw_style.rtheme_get_system_dark ()

let theme_follow_system enabled =
  Raw_style.rtheme_follow_system (enabled)

let theme_is_dark () =
  Raw_style.rtheme_is_dark ()

let theme_set_wallpaper texture =
  if not (((match texture with None -> true | Some value -> Internal.is_valid_texture value))) then ()
  else
    Raw_style.rtheme_set_wallpaper ((match texture with None -> Raven_common.Types.r_invalid_id | Some value -> Internal.texture_raw_rid value))

let theme_get_wallpaper () =
  let rid = Raw_style.rtheme_get_wallpaper () in
  if Internal.is_valid_rid rid then
    Some (Internal.texture_of_rid rid)
  else None

let theme_set_style_color ~widget ~style_class role ~r ~g ~b ~a =
  Raw_style.rtheme_set_style_color ~widget:(widget) ~style_class:(style_class) (Types.Color_role.to_int role) ~r:(r) ~g:(g) ~b:(b) ~a:(a)

let theme_set_style_metric ~widget ~style_class metric value =
  Raw_style.rtheme_set_style_metric ~widget:(widget) ~style_class:(style_class) (Types.Metric.to_int metric) (value)

let theme_set_style_material ~widget ~style_class material =
  Raw_style.rtheme_set_style_material ~widget:(widget) ~style_class:(style_class) (Types.Material.to_int material)

let theme_clear_styles () =
  Raw_style.rtheme_clear_styles ()

let theme_load path =
  Raw_style.rtheme_load (path)

let theme_load_from_memory xml =
  Raw_style.rtheme_load_from_memory (xml)

let theme_use name =
  Raw_style.rtheme_use (name)

let theme_get_name () =
  Raw_style.rtheme_get_name ()

let theme_get_count () =
  Raw_style.rtheme_get_count ()

let theme_get_name_at index =
  Raw_style.rtheme_get_name_at (index)

let theme_save path name =
  Raw_style.rtheme_save (path) (name)
