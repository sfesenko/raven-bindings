(* The idiomatic Shell module: the generated wrappers. *)
include Shell_generated

(** Alias of [tray_destroy], returning [unit]. *)
let tray_dispose tray = tray_destroy tray
