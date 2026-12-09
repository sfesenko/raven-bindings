(* Generated from the C headers by tools/bindgen (Raven 0.3): do not edit. *)
[@@@warning "-33"]

open Ctypes
open Raven_common.Types

module Chunk1 (F : Ctypes.FOREIGN) = struct
  open F
  let rlocale_load_csv = foreign "Rlocale_load_csv" (string @-> returning (int))
  let rlocale_load_csv_from_memory = foreign "Rlocale_load_csv_from_memory" (string @-> size_t @-> returning (int))
  let rlocale_clear = foreign "Rlocale_clear" (void @-> returning (void))
  let rlocale_set_text = foreign "Rlocale_set_text" (string @-> string @-> string @-> returning (void))
  let rlocale_get_language_count = foreign "Rlocale_get_language_count" (void @-> returning (int))
  let rlocale_get_language_at = foreign "Rlocale_get_language_at" (int @-> returning (string_opt))
  let rlocale_set_language = foreign "Rlocale_set_language" (string @-> returning (Raven_common.Helpers.bool_typ))
  let rlocale_get_language = foreign "Rlocale_get_language" (void @-> returning (Raven_common.Helpers.text_typ))
  let rlocale_get_system_language = foreign "Rlocale_get_system_language" (void @-> returning (Raven_common.Helpers.text_typ))
  let rlocale_set_fallback_language = foreign "Rlocale_set_fallback_language" (string @-> returning (void))
  let rlocale_is_rtl = foreign "Rlocale_is_rtl" (void @-> returning (Raven_common.Helpers.bool_typ))
  let rlocale_set_changed_callback = foreign "Rlocale_set_changed_callback" (r_locale_changed_callback @-> ptr void @-> returning (void))
  let rtr = foreign "Rtr" (string @-> returning (Raven_common.Helpers.text_typ))
  let rtr_exists = foreign "Rtr_exists" (string @-> returning (Raven_common.Helpers.bool_typ))
  let rtr_format = foreign "Rtr_format" (string @-> ptr (ptr char) @-> int @-> returning (Raven_common.Helpers.text_typ))
  let rtr_plural = foreign "Rtr_plural" (string @-> int @-> returning (Raven_common.Helpers.text_typ))
end

module Chunk2 (F : Ctypes.FOREIGN) = struct
  open F
  let rwidget_set_text_key = foreign "Rwidget_set_text_key" (rid @-> string @-> string_opt @-> returning (void))
  let rlocale_format_number = foreign "Rlocale_format_number" (double @-> int @-> returning (Raven_common.Helpers.text_typ))
  let rlocale_set_clock = foreign "Rlocale_set_clock" (int @-> returning (void))
  let rlocale_get_clock = foreign "Rlocale_get_clock" (void @-> returning (int))
  let rlocale_uses_12_hour_clock = foreign "Rlocale_uses_12_hour_clock" (void @-> returning (Raven_common.Helpers.bool_typ))
  let rlocale_get_day_period = foreign "Rlocale_get_day_period" (Raven_common.Helpers.bool_typ @-> returning (Raven_common.Helpers.text_typ))
  let rlocale_format_time = foreign "Rlocale_format_time" (int @-> int @-> int @-> Raven_common.Helpers.bool_typ @-> returning (Raven_common.Helpers.text_typ))
  let rtimezone_get_system = foreign "Rtimezone_get_system" (void @-> returning (Raven_common.Helpers.text_typ))
  let rtimezone_set_directory = foreign "Rtimezone_set_directory" (string_opt @-> returning (void))
  let rtimezone_is_valid = foreign "Rtimezone_is_valid" (string_opt @-> returning (Raven_common.Helpers.bool_typ))
  let rtimezone_to_local = foreign "Rtimezone_to_local" (string_opt @-> double @-> ptr int @-> ptr int @-> ptr int @-> ptr int @-> ptr int @-> ptr int @-> returning (Raven_common.Helpers.bool_typ))
  let rtimezone_from_local = foreign "Rtimezone_from_local" (string_opt @-> int @-> int @-> int @-> int @-> int @-> int @-> returning (double))
  let rtimezone_count_local = foreign "Rtimezone_count_local" (string_opt @-> int @-> int @-> int @-> int @-> int @-> int @-> returning (int))
  let rtimezone_get_offset = foreign "Rtimezone_get_offset" (string_opt @-> double @-> returning (int))
  let rtimezone_is_daylight_saving = foreign "Rtimezone_is_daylight_saving" (string_opt @-> double @-> returning (Raven_common.Helpers.bool_typ))
  let rtimezone_get_abbreviation = foreign "Rtimezone_get_abbreviation" (string_opt @-> double @-> returning (Raven_common.Helpers.text_typ))
end

module Chunk3 (F : Ctypes.FOREIGN) = struct
  open F
  let rtimezone_get_label = foreign "Rtimezone_get_label" (string_opt @-> double @-> returning (Raven_common.Helpers.text_typ))
end

module Functions (F : Ctypes.FOREIGN) = struct
  module Part1 = Chunk1(F)
  include Part1
  module Part2 = Chunk2(F)
  include Part2
  module Part3 = Chunk3(F)
  include Part3
end
