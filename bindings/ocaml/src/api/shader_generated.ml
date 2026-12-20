(* Generated from the C headers by tools/bindgen (Raven 0.3): do not edit. *)


let create spirv flags =
  let rid = Raw_shader.rshader_create (spirv) (Types.Shader_flags.to_int flags) in
  if Internal.is_valid_rid rid then
    Ok (Internal.shader_of_rid rid)
  else Error (Error.last_or "Rshader_create")

let create_from_file path flags =
  let rid = Raw_shader.rshader_create_from_file (path) (Types.Shader_flags.to_int flags) in
  if Internal.is_valid_rid rid then
    Ok (Internal.shader_of_rid rid)
  else Error (Error.last_or "Rshader_create_from_file")

let destroy shader =
  if not ((Internal.is_valid_shader shader)) then ()
  else
    begin
      Raw_shader.rshader_destroy (Internal.shader_raw_rid shader);
      Internal.mark_shader_destroyed shader
    end

let is_valid shader =
  if not ((Internal.is_valid_shader shader)) then false
  else
    Raw_shader.rshader_is_valid (Internal.shader_raw_rid shader)

let get_flags shader =
  if not ((Internal.is_valid_shader shader)) then Types.Shader_flags.of_int 0
  else
    let raw_value = Raw_shader.rshader_get_flags (Internal.shader_raw_rid shader) in
    Types.Shader_flags.of_int raw_value

let effect_get effect_ =
  let rid = Raw_shader.reffect_get (Types.Effect.to_int effect_) in
  if Internal.is_valid_rid rid then
    Some (Internal.shader_of_rid rid)
  else None

let effect_find name =
  let rid = Raw_shader.reffect_find (name) in
  if Internal.is_valid_rid rid then
    Some (Internal.shader_of_rid rid)
  else None

let effect_get_name effect_ =
  Raw_shader.reffect_get_name (Types.Effect.to_int effect_)

let border_get_effect border =
  if not ((Internal.is_valid_widget border)) then None
  else
    let rid = Raw_shader.rborder_get_effect (Internal.widget_raw_rid border) in
    if Internal.is_valid_rid rid then
      Some (Internal.shader_of_rid rid)
    else None
