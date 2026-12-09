(* Generated from the C headers by tools/bindgen: do not edit. *)

module Raw = struct
  module Impl = Raven_static_desc.Raven_static_script_desc.Functions (Raven_static_script_bindings)
  include Impl
end

include Raw

let rscript_load source name =
  Raw.rscript_load source (Unsigned.Size_t.of_int (String.length source)) name

let rscript_check source name =
  Raw.rscript_check source (Unsigned.Size_t.of_int (String.length source)) name

let rscript_format source indent =
  Raw.rscript_format source (Unsigned.Size_t.of_int (String.length source)) indent
