(* Generated from the C headers by tools/bindgen (Raven 0.3): do not edit. *)
[@@@warning "-33"]

open Ctypes
open Raven_common.Types

(* The C calls, with the C shape: the public values below wrap them. *)
module Raw = struct
  let rscript_load = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rscript_load" (string @-> size_t @-> string_opt @-> returning (Raven_common.Helpers.bool_typ))
  let rscript_load_file = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rscript_load_file" (string @-> returning (Raven_common.Helpers.bool_typ))
  let rscript_check = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rscript_check" (string @-> size_t @-> string_opt @-> returning (int))
  let rscript_check_file = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rscript_check_file" (string @-> returning (int))
  let rscript_format = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rscript_format" (string @-> size_t @-> string_opt @-> returning (string_opt))
  let rscript_reset = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rscript_reset" (void @-> returning (void))
  let rscript_has_function = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rscript_has_function" (string @-> returning (Raven_common.Helpers.bool_typ))
  let rscript_set_enabled = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rscript_set_enabled" (Raven_common.Helpers.bool_typ @-> returning (void))
  let rscript_is_enabled = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rscript_is_enabled" (void @-> returning (Raven_common.Helpers.bool_typ))
  let rscript_set_limits = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rscript_set_limits" (uint32_t @-> int @-> size_t @-> returning (void))
  let rscript_set_log_callback = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rscript_set_log_callback" (r_script_log_callback @-> ptr void @-> returning (void))
  let rscript_set_diagnostic_callback = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rscript_set_diagnostic_callback" (r_script_diagnostic_callback @-> ptr void @-> returning (void))
end

include Raw

let rscript_load source name =
  Raw.rscript_load source (Unsigned.Size_t.of_int (String.length source)) name

let rscript_check source name =
  Raw.rscript_check source (Unsigned.Size_t.of_int (String.length source)) name

let rscript_format source indent =
  Raw.rscript_format source (Unsigned.Size_t.of_int (String.length source)) indent
