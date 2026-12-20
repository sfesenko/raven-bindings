(* Generated from the C headers by tools/bindgen (Raven 0.3): do not edit. *)


let set_texture ~viewport ~texture =
  if not ((Internal.is_valid_widget viewport) && ((match texture with None -> true | Some value -> Internal.is_valid_texture value))) then ()
  else
    Raw_viewport.rviewport_set_texture ~viewport:(Internal.widget_raw_rid viewport) ~texture:((match texture with None -> Raven_common.Types.r_invalid_id | Some value -> Internal.texture_raw_rid value))

let set_stretch viewport stretch =
  if not ((Internal.is_valid_widget viewport)) then ()
  else
    Raw_viewport.rviewport_set_stretch (Internal.widget_raw_rid viewport) (Types.Stretch.to_int stretch)

let set_flip_y viewport flip =
  if not ((Internal.is_valid_widget viewport)) then ()
  else
    Raw_viewport.rviewport_set_flip_y (Internal.widget_raw_rid viewport) (flip)

let set_native viewport enabled =
  if not ((Internal.is_valid_widget viewport)) then false
  else
    Raw_viewport.rviewport_set_native (Internal.widget_raw_rid viewport) (enabled)

let get_pixel_size viewport =
  if not ((Internal.is_valid_widget viewport)) then (0, 0)
  else
    Raw_viewport.rviewport_get_pixel_size (Internal.widget_raw_rid viewport)

let set_realtime viewport realtime =
  if not ((Internal.is_valid_widget viewport)) then ()
  else
    Raw_viewport.rviewport_set_realtime (Internal.widget_raw_rid viewport) (realtime)
