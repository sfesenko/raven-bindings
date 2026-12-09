(* Generated from the C headers by tools/bindgen (Raven 0.3): do not edit. *)


let create spirv flags =
  let rid = Raw_shader.rshader_create (spirv) (Types.Shader_flags.to_int flags) in
  if Internal.is_valid_rid rid then
    Ok (Internal.resource_of_rid rid)
  else Error (Error.last_or "Rshader_create")

let create_from_file path flags =
  let rid = Raw_shader.rshader_create_from_file (path) (Types.Shader_flags.to_int flags) in
  if Internal.is_valid_rid rid then
    Ok (Internal.resource_of_rid rid)
  else Error (Error.last_or "Rshader_create_from_file")

let destroy shader =
  Raw_shader.rshader_destroy (Internal.resource_to_rid shader)

let is_valid shader =
  Raw_shader.rshader_is_valid (Internal.resource_to_rid shader)

let get_flags shader =
  let raw_value = Raw_shader.rshader_get_flags (Internal.resource_to_rid shader) in
  Types.Shader_flags.of_int raw_value

let effect_get effect_ =
  let rid = Raw_shader.reffect_get (Types.Effect.to_int effect_) in
  if Internal.is_valid_rid rid then
    Some (Internal.resource_of_rid rid)
  else None

let effect_find name =
  let rid = Raw_shader.reffect_find (name) in
  if Internal.is_valid_rid rid then
    Some (Internal.resource_of_rid rid)
  else None

let effect_get_name effect_ =
  Raw_shader.reffect_get_name (Types.Effect.to_int effect_)

let border_get_effect border =
  let rid = Raw_shader.rborder_get_effect (Internal.resource_to_rid border) in
  if Internal.is_valid_rid rid then
    Some (Internal.resource_of_rid rid)
  else None
