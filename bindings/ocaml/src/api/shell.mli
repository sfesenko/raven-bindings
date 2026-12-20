(* The idiomatic Shell module: the generated wrappers. *)
include module type of Shell_generated

(** [tray_dispose tray] is [tray_destroy tray]. *)
val tray_dispose : Types.resource -> unit
