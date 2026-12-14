(* Generated from the C headers by tools/bindgen (Raven 0.3): do not edit. *)


let font_create data =
  let rid = Raw_resources.rfont_create (data) in
  if Internal.is_valid_rid rid then
    Ok (Internal.font_of_rid rid)
  else Error (Error.last_or "Rfont_create")

let font_create_from_file path =
  let rid = Raw_resources.rfont_create_from_file (path) in
  if Internal.is_valid_rid rid then
    Ok (Internal.font_of_rid rid)
  else Error (Error.last_or "Rfont_create_from_file")

let font_destroy font =
  Raw_resources.rfont_destroy (Internal.font_to_rid font)

let font_is_valid font =
  Raw_resources.rfont_is_valid (Internal.font_to_rid font)

let font_get_default () =
  let raw_value = Raw_resources.rfont_get_default () in
  Internal.font_of_rid raw_value

let font_get_monospace () =
  let raw_value = Raw_resources.rfont_get_monospace () in
  Internal.font_of_rid raw_value

let font_set_fallback ~font ~fallback =
  Raw_resources.rfont_set_fallback ~font:(Internal.font_to_rid font) ~fallback:((match fallback with None -> Raven_common.Types.r_invalid_id | Some value -> Internal.font_to_rid value))

let font_set_variant font style variant =
  Raw_resources.rfont_set_variant (Internal.font_to_rid font) (Types.Font_style.to_int style) ((match variant with None -> Raven_common.Types.r_invalid_id | Some value -> Internal.font_to_rid value))

let font_get_variant font style =
  let rid = Raw_resources.rfont_get_variant (Internal.font_to_rid font) (Types.Font_style.to_int style) in
  if Internal.is_valid_rid rid then
    Some (Internal.font_of_rid rid)
  else None

let font_measure_text font size text =
  Raw_resources.rfont_measure_text ((match font with None -> Raven_common.Types.r_invalid_id | Some value -> Internal.font_to_rid value)) (size) (text)

let texture_create data =
  let rid = Raw_resources.rtexture_create (data) in
  if Internal.is_valid_rid rid then
    Ok (Internal.texture_of_rid rid)
  else Error (Error.last_or "Rtexture_create")

let texture_create_async data =
  let rid = Raw_resources.rtexture_create_async (data) in
  if Internal.is_valid_rid rid then
    Ok (Internal.texture_of_rid rid)
  else Error (Error.last_or "Rtexture_create_async")

let texture_create_from_svg svg scale =
  let rid = Raw_resources.rtexture_create_from_svg (svg) (scale) in
  if Internal.is_valid_rid rid then
    Ok (Internal.texture_of_rid rid)
  else Error (Error.last_or "Rtexture_create_from_svg")

let texture_uses_current_color texture =
  Raw_resources.rtexture_uses_current_color (Internal.texture_to_rid texture)

let texture_get_density texture =
  Raw_resources.rtexture_get_density (Internal.texture_to_rid texture)

let texture_create_from_file path =
  let rid = Raw_resources.rtexture_create_from_file (path) in
  if Internal.is_valid_rid rid then
    Ok (Internal.texture_of_rid rid)
  else Error (Error.last_or "Rtexture_create_from_file")

let texture_create_from_file_async path =
  let rid = Raw_resources.rtexture_create_from_file_async (path) in
  if Internal.is_valid_rid rid then
    Ok (Internal.texture_of_rid rid)
  else Error (Error.last_or "Rtexture_create_from_file_async")

let texture_create_from_url_async url =
  let rid = Raw_resources.rtexture_create_from_url_async (url) in
  if Internal.is_valid_rid rid then
    Ok (Internal.texture_of_rid rid)
  else Error (Error.last_or "Rtexture_create_from_url_async")

let image_decode_info data =
  Raw_resources.rimage_decode_info (data)

let texture_is_ready texture =
  Raw_resources.rtexture_is_ready (Internal.texture_to_rid texture)

let texture_wait texture =
  Raw_resources.rtexture_wait (Internal.texture_to_rid texture)

let texture_destroy texture =
  Raw_resources.rtexture_destroy (Internal.texture_to_rid texture)

let texture_is_valid texture =
  Raw_resources.rtexture_is_valid (Internal.texture_to_rid texture)

let texture_get_size texture =
  Raw_resources.rtexture_get_size (Internal.texture_to_rid texture)

let texture_set_filter texture filter =
  Raw_resources.rtexture_set_filter (Internal.texture_to_rid texture) (Types.Filter_type.to_int filter)

let icon_get name =
  let rid = Raw_resources.ricon_get (name) in
  if Internal.is_valid_rid rid then
    Ok (Internal.texture_of_rid rid)
  else Error (Error.last_or "Ricon_get")

let icon_get_count () =
  Raw_resources.ricon_get_count ()

let icon_get_name index =
  Raw_resources.ricon_get_name (index)
