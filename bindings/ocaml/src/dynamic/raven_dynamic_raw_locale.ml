(* Generated from the C headers by tools/bindgen (Raven 0.3): do not edit. *)
[@@@warning "-33"]

open Ctypes
open Raven_common.Types

(* The C calls, with the C shape: the public values below wrap them. *)
module Raw = struct
  let rlocale_load_csv = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rlocale_load_csv" (string @-> returning (int))
  let rlocale_load_csv_from_memory = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rlocale_load_csv_from_memory" (string @-> size_t @-> returning (int))
  let rlocale_clear = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rlocale_clear" (void @-> returning (void))
  let rlocale_set_text = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rlocale_set_text" (string @-> string @-> string @-> returning (void))
  let rlocale_get_language_count = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rlocale_get_language_count" (void @-> returning (int))
  let rlocale_get_language_at = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rlocale_get_language_at" (int @-> returning (string_opt))
  let rlocale_set_language = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rlocale_set_language" (string @-> returning (Raven_common.Helpers.bool_typ))
  let rlocale_get_language = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rlocale_get_language" (void @-> returning (string_opt))
  let rlocale_get_system_language = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rlocale_get_system_language" (void @-> returning (string_opt))
  let rlocale_set_fallback_language = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rlocale_set_fallback_language" (string @-> returning (void))
  let rlocale_is_rtl = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rlocale_is_rtl" (void @-> returning (Raven_common.Helpers.bool_typ))
  let rlocale_set_changed_callback = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rlocale_set_changed_callback" (r_locale_changed_callback @-> ptr void @-> returning (void))
  let rtr = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtr" (string @-> returning (string_opt))
  let rtr_exists = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtr_exists" (string @-> returning (Raven_common.Helpers.bool_typ))
  let rtr_format = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtr_format" (string @-> ptr (ptr char) @-> int @-> returning (string_opt))
  let rtr_plural = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtr_plural" (string @-> int @-> returning (string_opt))
  let rwidget_set_text_key = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwidget_set_text_key" (rid @-> string @-> string_opt @-> returning (void))
  let rlocale_format_number = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rlocale_format_number" (double @-> int @-> returning (string_opt))
  let rlocale_set_clock = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rlocale_set_clock" (int @-> returning (void))
  let rlocale_get_clock = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rlocale_get_clock" (void @-> returning (int))
  let rlocale_uses_12_hour_clock = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rlocale_uses_12_hour_clock" (void @-> returning (Raven_common.Helpers.bool_typ))
  let rlocale_get_day_period = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rlocale_get_day_period" (Raven_common.Helpers.bool_typ @-> returning (string_opt))
  let rlocale_format_time = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rlocale_format_time" (int @-> int @-> int @-> Raven_common.Helpers.bool_typ @-> returning (string_opt))
  let rtimezone_get_system = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtimezone_get_system" (void @-> returning (string_opt))
  let rtimezone_set_directory = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtimezone_set_directory" (string_opt @-> returning (void))
  let rtimezone_is_valid = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtimezone_is_valid" (string_opt @-> returning (Raven_common.Helpers.bool_typ))
  let rtimezone_to_local = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtimezone_to_local" (string_opt @-> double @-> ptr int @-> ptr int @-> ptr int @-> ptr int @-> ptr int @-> ptr int @-> returning (Raven_common.Helpers.bool_typ))
  let rtimezone_from_local = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtimezone_from_local" (string_opt @-> int @-> int @-> int @-> int @-> int @-> int @-> returning (double))
  let rtimezone_count_local = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtimezone_count_local" (string_opt @-> int @-> int @-> int @-> int @-> int @-> int @-> returning (int))
  let rtimezone_get_offset = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtimezone_get_offset" (string_opt @-> double @-> returning (int))
  let rtimezone_is_daylight_saving = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtimezone_is_daylight_saving" (string_opt @-> double @-> returning (Raven_common.Helpers.bool_typ))
  let rtimezone_get_abbreviation = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtimezone_get_abbreviation" (string_opt @-> double @-> returning (string_opt))
  let rtimezone_get_label = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtimezone_get_label" (string_opt @-> double @-> returning (string_opt))
end

include Raw

let rlocale_load_csv_from_memory csv =
  Raw.rlocale_load_csv_from_memory csv (Unsigned.Size_t.of_int (String.length csv))

let rlocale_set_text ~language ~key ~text =
  Raw.rlocale_set_text language key text

let rlocale_get_language () =
  let result = Raw.rlocale_get_language () in
  Raven_common.Helpers.text_of_opt result

let rlocale_get_system_language () =
  let result = Raw.rlocale_get_system_language () in
  Raven_common.Helpers.text_of_opt result

let rtr key =
  let result = Raw.rtr key in
  Raven_common.Helpers.text_of_opt result

let rtr_format key args arg_count =
  let result = Raw.rtr_format key args arg_count in
  Raven_common.Helpers.text_of_opt result

let rtr_plural key count =
  let result = Raw.rtr_plural key count in
  Raven_common.Helpers.text_of_opt result

let rlocale_format_number value decimals =
  let result = Raw.rlocale_format_number value decimals in
  Raven_common.Helpers.text_of_opt result

let rlocale_get_day_period pm =
  let result = Raw.rlocale_get_day_period pm in
  Raven_common.Helpers.text_of_opt result

let rlocale_format_time ~hour ~minute ~second show_seconds =
  let result = Raw.rlocale_format_time hour minute second show_seconds in
  Raven_common.Helpers.text_of_opt result

let rtimezone_get_system () =
  let result = Raw.rtimezone_get_system () in
  Raven_common.Helpers.text_of_opt result

let rtimezone_to_local zone utc =
  let year_out = allocate int (0) in
  let month_out = allocate int (0) in
  let day_out = allocate int (0) in
  let hour_out = allocate int (0) in
  let minute_out = allocate int (0) in
  let second_out = allocate int (0) in
  let result = Raw.rtimezone_to_local zone utc year_out month_out day_out hour_out minute_out second_out in
  (result, !@year_out, !@month_out, !@day_out, !@hour_out, !@minute_out, !@second_out)

let rtimezone_from_local zone ~year ~month ~day ~hour ~minute ~second =
  Raw.rtimezone_from_local zone year month day hour minute second

let rtimezone_count_local zone ~year ~month ~day ~hour ~minute ~second =
  Raw.rtimezone_count_local zone year month day hour minute second

let rtimezone_get_abbreviation zone utc =
  let result = Raw.rtimezone_get_abbreviation zone utc in
  Raven_common.Helpers.text_of_opt result

let rtimezone_get_label zone utc =
  let result = Raw.rtimezone_get_label zone utc in
  Raven_common.Helpers.text_of_opt result
