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

let rlocale_format_time ~hour ~minute ~second show_seconds =
  Raw.rlocale_format_time hour minute second show_seconds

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
