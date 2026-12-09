(* Generated from the C headers by tools/bindgen (Raven 0.3): do not edit. *)
[@@@warning "-33"]

(** Returns: R_TRUE while the running library uses the host platform. *)
val platform_is_active : unit -> bool

(** Size of a host window in pixels, and pixels per logical unit. *)
val window_set_size : Types.window -> width:int -> height:int -> float -> unit

(** The application's system is in dark (R_TRUE) or light (R_FALSE)
    mode, -1 when it does not tell (the default): Rtheme_get_system_dark,
    and Rtheme_follow_system follows it.
*)
val set_system_dark : int -> unit

val inject_mouse_move : Types.window -> x:int -> y:int -> modifiers:Types.Modifier.t -> unit

val inject_mouse_button : Types.window -> x:int -> y:int -> button:Types.Mouse_button.t -> bool -> Types.Modifier.t -> unit

val inject_mouse_wheel : Types.window -> wheel_x:float -> wheel_y:float -> Types.Modifier.t -> unit

(** The pointer left the window: hover states end. *)
val inject_mouse_leave : Types.window -> unit

(** repeat R_TRUE for a key held down (auto-repeat). *)
val inject_key : Types.window -> Types.Key.t -> bool -> Types.Modifier.t -> bool -> unit

(** One typed Unicode code point. *)
val inject_text : Types.window -> int -> unit

(** The input method of the application's system composes `text`
    (preedit), with its selection in bytes (see Rwindow_inject_composition).
    NULL or "" cancels it; the committed text then comes through
    Rhost_inject_text. Rwindow_get_text_input_rect tells where to put the
    candidate window.
*)
val inject_composition : Types.window -> string option -> selection_start:int -> selection_end:int -> unit

(** The window gained or lost the keyboard. Losing it closes popups and drops captures. *)
val inject_focus : Types.window -> bool -> unit

(** The user asked to close the window (its close callback decides). *)
val inject_close : Types.window -> unit

(** The user answered a permission_request (or the status changed
    by itself). The waiting Rpermission_request callbacks get it at the
    next frame. Any thread.
*)
val permission_answer : permission:Types.Permission.t -> status:Types.Permission_status.t -> unit
