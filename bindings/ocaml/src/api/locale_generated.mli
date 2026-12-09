(* Generated from the C headers by tools/bindgen (Raven 0.3): do not edit. *)
[@@@warning "-33"]

(** Loads a CSV table of translations from a file. Returns the number of keys read, -1 on an error. *)
val load_csv : string -> int

(** Same, from text in memory (UTF-8). *)
val load_csv_from_memory : string -> int

(** Forgets every table. *)
val clear : unit -> unit

(** Adds or replaces one text of one language. *)
val set_text : language:string -> key:string -> text:string -> unit

(** Number of languages in the tables, and their codes, in the order of the columns. *)
val get_language_count : unit -> int

val get_language_at : int -> string option

(** Chooses the language: an exact code ("pt-BR"), or its first part
    ("pt") when the tables have no such column. Every widget that shows a key
    is updated, and the layout of the windows follows its direction (an
    Arabic, Hebrew, Persian or Urdu language is laid out from right to left,
    see Rset_layout_direction). Returns R_FALSE when no column matches (the
    language is set all the same: the texts fall back).
*)
val set_language : string -> bool

val get_language : unit -> string

(** The language of the user, from the system ("fr-FR", "en-US"...). *)
val get_system_language : unit -> string

(** The language whose texts are shown when the current one has none (default: the first column). *)
val set_fallback_language : string -> unit

(** R_TRUE when the language is written from right to left. *)
val is_rtl : unit -> bool

(** The text of a key in the current language (see the fallbacks above). Never NULL. *)
val tr : string -> string

(** R_TRUE when the key has a text in the current language or the fallback one. *)
val tr_exists : string -> bool

(** The plural form of a key for a count: the key followed by the CLDR
    category of the count in the current language (".zero", ".one", ".two",
    ".few", ".many", ".other"), else ".other", else the key itself. {n} is
    replaced by the count, written in the conventions of the language.
*)
val tr_plural : string -> int -> string

(** Makes a widget show a key: an attribute ("Text", "Tooltip",
    "Title", "Placeholder"... any attribute that takes a text) is set to the
    translation now and every time the language changes. NULL or "" stops it.
    Same as Rwidget_set_attribute(widget, attribute, "@key").
*)
val widget_set_text_key : Types.widget -> string -> string option -> unit

(** A number written in the conventions of the language: decimal separator and digit grouping ("1 234,5" in French). *)
val format_number : float -> int -> string

(** Forces the clock of every time shown (a setting of the
    application): R_CLOCK_12_HOUR, R_CLOCK_24_HOUR, or R_CLOCK_AUTO (default)
    to follow the locale. A TimePicker can still choose its own (Clock="24").
*)
val set_clock : Types.Clock.t -> unit

val get_clock : unit -> Types.Clock.t

(** R_TRUE when times are shown on 12 hours with AM and PM. With
    Rlocale_set_clock, what it forces; else, when the application chose a
    language (Rlocale_set_language), the usage of that language (from CLDR:
    en-US, en-CA, en-AU, en-IN, hi, ar, ko, zh-TW, fil... use 12 hours, most
    others 24); else the setting of the user on the system (Windows, macOS,
    the LC_TIME of Linux), or the usage of the language of the system.
*)
val uses_12_hour_clock : unit -> bool

(** "AM" (pm = R_FALSE) or "PM" in the language: the keys Raven.AM / Raven.PM when the tables have them. Never NULL. *)
val get_day_period : bool -> string

(** A time of the day (hour 0 to 23) as the locale writes it: "3:05 PM", "15:05", "오후 3:05". *)
val format_time : hour:int -> minute:int -> second:int -> bool -> string

(** The zone of the system ("Europe/Paris"): the TZ variable, the
    link /etc/localtime, else what the system says; "UTC" when it says
    nothing. Valid until the next call.
*)
val timezone_get_system : unit -> string

(** The folder of the tz database (the files "Europe/Paris"...), or
    the packed tzdata file of Android, to read instead of the system's: for
    a database shipped with the application, or tests. It is then the only
    one read. NULL: the system's (or the TZDIR variable). Forgets the zones
    read so far.
*)
val timezone_set_directory : string option -> unit

(** R_TRUE when the zone is known. Every function takes a name of
    the tz database, "UTC", a POSIX TZ rule ("EST5EDT,M3.2.0,M11.1.0"), or
    NULL / "" for the zone of the system.
*)
val timezone_is_valid : string option -> bool

(** The date and time an instant shows in a zone (month 1 to 12). R_FALSE for an unknown zone. *)
val timezone_to_local : string option -> float -> bool * int * int * int * int * int * int

(** The instant a date and time of a zone is. When the clocks go
    forward, the times they skip do not exist: such a time is moved forward
    by the length of the gap (02:30 becomes 03:30). When they go back, the
    times of the hour repeated happen twice: the first is taken (still in
    summer time). Rtimezone_count_local tells these cases apart.
*)
val timezone_from_local : string option -> year:int -> month:int -> day:int -> hour:int -> minute:int -> second:int -> float

(** How many instants show this date and time in the zone: 1, 0 (skipped when the clocks went forward) or 2 (repeated when they went back). *)
val timezone_count_local : string option -> year:int -> month:int -> day:int -> hour:int -> minute:int -> second:int -> int

(** Seconds the zone is ahead of UTC at an instant (3600 in Paris in winter, -14400 in New York in summer). *)
val timezone_get_offset : string option -> float -> int

(** R_TRUE when the zone is on summer (daylight saving) time at the instant. *)
val timezone_is_daylight_saving : string option -> float -> bool

(** The abbreviation of the zone at an instant ("CET", "EDT"; "+03" where the database has no name). *)
val timezone_get_abbreviation : string option -> float -> string

(** The zone at an instant, to show: "CET, UTC+1", "EDT, UTC-4", "IST, UTC+5:30", "UTC+3" when it has no name. *)
val timezone_get_label : string option -> float -> string
