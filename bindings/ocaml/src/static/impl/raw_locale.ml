(* Generated from the C headers by tools/bindgen: do not edit. *)

open Ctypes

module Raw = struct
  module Impl = Raven_static_desc.Raven_static_locale_desc.Functions (Raven_static_locale_bindings)
  include Impl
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
