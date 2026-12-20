(* Generated from the C headers by tools/bindgen (Raven 0.3): do not edit. *)


let load_csv path =
  Raw_locale.rlocale_load_csv (path)

let load_csv_from_memory csv =
  Raw_locale.rlocale_load_csv_from_memory (csv)

let clear () =
  Raw_locale.rlocale_clear ()

let set_text ~language ~key ~text =
  Raw_locale.rlocale_set_text ~language:(language) ~key:(key) ~text:(text)

let get_language_count () =
  Raw_locale.rlocale_get_language_count ()

let get_language_at index =
  Raw_locale.rlocale_get_language_at (index)

let set_language code =
  Raw_locale.rlocale_set_language (code)

let get_language () =
  Raw_locale.rlocale_get_language ()

let get_system_language () =
  Raw_locale.rlocale_get_system_language ()

let set_fallback_language code =
  Raw_locale.rlocale_set_fallback_language (code)

let is_rtl () =
  Raw_locale.rlocale_is_rtl ()

let tr key =
  Raw_locale.rtr (key)

let tr_exists key =
  Raw_locale.rtr_exists (key)

let tr_plural key count =
  Raw_locale.rtr_plural (key) (count)

let widget_set_text_key widget attribute key =
  if not ((Internal.is_valid_widget widget)) then ()
  else
    Raw_locale.rwidget_set_text_key (Internal.widget_raw_rid widget) (attribute) (key)

let format_number value decimals =
  Raw_locale.rlocale_format_number (value) (decimals)

let set_clock clock =
  Raw_locale.rlocale_set_clock (Types.Clock.to_int clock)

let get_clock () =
  let raw_value = Raw_locale.rlocale_get_clock () in
  Types.Clock.of_int raw_value

let uses_12_hour_clock () =
  Raw_locale.rlocale_uses_12_hour_clock ()

let get_day_period pm =
  Raw_locale.rlocale_get_day_period (pm)

let format_time ~hour ~minute ~second show_seconds =
  Raw_locale.rlocale_format_time ~hour:(hour) ~minute:(minute) ~second:(second) (show_seconds)

let timezone_get_system () =
  Raw_locale.rtimezone_get_system ()

let timezone_set_directory path =
  Raw_locale.rtimezone_set_directory (path)

let timezone_is_valid zone =
  Raw_locale.rtimezone_is_valid (zone)

let timezone_to_local zone utc =
  Raw_locale.rtimezone_to_local (zone) (utc)

let timezone_from_local zone ~year ~month ~day ~hour ~minute ~second =
  Raw_locale.rtimezone_from_local (zone) ~year:(year) ~month:(month) ~day:(day) ~hour:(hour) ~minute:(minute) ~second:(second)

let timezone_count_local zone ~year ~month ~day ~hour ~minute ~second =
  Raw_locale.rtimezone_count_local (zone) ~year:(year) ~month:(month) ~day:(day) ~hour:(hour) ~minute:(minute) ~second:(second)

let timezone_get_offset zone utc =
  Raw_locale.rtimezone_get_offset (zone) (utc)

let timezone_is_daylight_saving zone utc =
  Raw_locale.rtimezone_is_daylight_saving (zone) (utc)

let timezone_get_abbreviation zone utc =
  Raw_locale.rtimezone_get_abbreviation (zone) (utc)

let timezone_get_label zone utc =
  Raw_locale.rtimezone_get_label (zone) (utc)
