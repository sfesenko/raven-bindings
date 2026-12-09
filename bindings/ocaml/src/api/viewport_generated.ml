(* Generated from the C headers by tools/bindgen (Raven 0.3): do not edit. *)


let set_texture ~viewport ~texture =
  Raw_viewport.rviewport_set_texture ~viewport:(Internal.widget_to_rid viewport) ~texture:((match texture with None -> Raven_common.Types.r_invalid_id | Some value -> Internal.resource_to_rid value))

let set_stretch viewport stretch =
  Raw_viewport.rviewport_set_stretch (Internal.widget_to_rid viewport) (Types.Stretch.to_int stretch)

let set_flip_y viewport flip =
  Raw_viewport.rviewport_set_flip_y (Internal.widget_to_rid viewport) (flip)

let set_native viewport enabled =
  Raw_viewport.rviewport_set_native (Internal.widget_to_rid viewport) (enabled)

let get_pixel_size viewport =
  Raw_viewport.rviewport_get_pixel_size (Internal.widget_to_rid viewport)

let set_realtime viewport realtime =
  Raw_viewport.rviewport_set_realtime (Internal.widget_to_rid viewport) (realtime)
