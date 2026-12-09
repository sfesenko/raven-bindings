(* Generated from the C headers by tools/bindgen (Raven 0.3): do not edit. *)
[@@@warning "-33"]

open Ctypes
open Raven_common.Types

module Chunk1 (F : Ctypes.FOREIGN) = struct
  open F
  let rscript_load = foreign "Rscript_load" (string @-> size_t @-> string_opt @-> returning (Raven_common.Helpers.bool_typ))
  let rscript_load_file = foreign "Rscript_load_file" (string @-> returning (Raven_common.Helpers.bool_typ))
  let rscript_check = foreign "Rscript_check" (string @-> size_t @-> string_opt @-> returning (int))
  let rscript_check_file = foreign "Rscript_check_file" (string @-> returning (int))
  let rscript_format = foreign "Rscript_format" (string @-> size_t @-> string_opt @-> returning (string_opt))
  let rscript_reset = foreign "Rscript_reset" (void @-> returning (void))
  let rscript_has_function = foreign "Rscript_has_function" (string @-> returning (Raven_common.Helpers.bool_typ))
  let rscript_set_enabled = foreign "Rscript_set_enabled" (Raven_common.Helpers.bool_typ @-> returning (void))
  let rscript_is_enabled = foreign "Rscript_is_enabled" (void @-> returning (Raven_common.Helpers.bool_typ))
  let rscript_set_limits = foreign "Rscript_set_limits" (uint32_t @-> int @-> size_t @-> returning (void))
  let rscript_set_log_callback = foreign "Rscript_set_log_callback" (r_script_log_callback @-> ptr void @-> returning (void))
  let rscript_set_diagnostic_callback = foreign "Rscript_set_diagnostic_callback" (r_script_diagnostic_callback @-> ptr void @-> returning (void))
end

module Functions (F : Ctypes.FOREIGN) = struct
  module Part1 = Chunk1(F)
  include Part1
end
