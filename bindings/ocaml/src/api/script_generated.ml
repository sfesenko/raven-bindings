(* Generated from the C headers by tools/bindgen (Raven 0.3): do not edit. *)


let load source name =
  Raw_script.rscript_load (source) (name)

let load_file path =
  Raw_script.rscript_load_file (path)

let check source name =
  Raw_script.rscript_check (source) (name)

let check_file path =
  Raw_script.rscript_check_file (path)

let format source indent =
  Raw_script.rscript_format (source) (indent)

let reset () =
  Raw_script.rscript_reset ()

let has_function name =
  Raw_script.rscript_has_function (name)

let set_enabled enabled =
  Raw_script.rscript_set_enabled (enabled)

let is_enabled () =
  Raw_script.rscript_is_enabled ()

let set_limits ~max_instructions ~max_depth ~max_memory =
  let max_memory = Internal.size_t_of_int ~what:"Rscript_set_limits" max_memory in
  Raw_script.rscript_set_limits (Unsigned.UInt32.of_int max_instructions) (max_depth) (max_memory)
