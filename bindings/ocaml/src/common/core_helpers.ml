(* Core helpers shared by the dynamic and static implementations. *)

open Ctypes
open Types

module Make (C : sig
  val raction_bind : string -> r_action_callback option -> unit ptr -> unit
  val raction_unbind : string -> unit
  val raction_set_default_handler : r_action_callback option -> unit ptr -> unit
  val raction_bind_with_parameters :
    string -> string -> r_action_parameters_callback option -> unit ptr -> bool
  val rtimer_create : float -> bool -> r_timer_callback option -> unit ptr -> rid
  val rtimer_is_valid : rid -> bool
  val rtimer_destroy : rid -> unit
  val rerror_set_callback : r_error_callback option -> unit
end) = struct
  let actions : (string, rid -> string -> unit) Hashtbl.t = Hashtbl.create 16

  (* Ctypes closures are ordinary OCaml values: keep the one passed to C alive
     until the action is unbound, or the GC may collect it while C still calls it. *)
  let callbacks : (string, r_action_callback) Hashtbl.t = Hashtbl.create 16
  let parameter_callbacks : (string, r_action_parameters_callback) Hashtbl.t =
    Hashtbl.create 8

  let action_bind name handler =
    let callback sender action _ =
      Helpers.protect ("action " ^ name) (fun () -> handler sender action)
    in
    Hashtbl.replace actions name handler;
    Hashtbl.replace callbacks name callback;
    C.raction_bind name (Some callback) null

  let action_bind_with_parameters name signature handler =
    let callback context _user =
      Helpers.protect ("action " ^ name) (fun () -> handler context)
    in
    (* false: Raven refused the signature and reported the error. It then
       keeps the binding it had, so the table must keep that one too: only a
       binding Raven accepted replaces it. *)
    if C.raction_bind_with_parameters name signature (Some callback) null then
      Hashtbl.replace parameter_callbacks name callback
    else
      invalid_arg ("action_bind_with_parameters: " ^ name)

  let action_unbind name =
    C.raction_unbind name;
    Hashtbl.remove actions name;
    Hashtbl.remove callbacks name;
    Hashtbl.remove parameter_callbacks name

  (* The Ctypes closure currently given to Raven, for the same reason. *)
  let default_handler : r_action_callback option ref = ref None

  let action_set_default_handler handler =
    let callback =
      Option.map
        (fun function_ sender action _user ->
           Helpers.protect "default action" (fun () -> function_ sender action))
        handler
    in
    C.raction_set_default_handler callback null;
    default_handler := callback

  type timer = {
    timer_handler : unit -> unit;
    (* The Ctypes closure given to Raven: a closure collected while Raven may
       still call it is a CallToExpiredClosure (or worse). *)
    timer_callback : r_timer_callback;
    repeating : bool;
  }

  let timers : (rid, timer) Hashtbl.t = Hashtbl.create 16

  (* Raven destroys a one-shot timer before it calls its callback, so the
     entry of a timer that fired is only retaining its closure. It is dropped
     here, never from inside the callback, where freeing the closure under its
     own feet while it runs would be unsafe. *)
  let prune_timers () =
    Hashtbl.filter_map_inplace
      (fun id timer ->
         if timer.repeating || C.rtimer_is_valid id then Some timer else None)
      timers

  let timer_start seconds ~repeating handler =
    if seconds < 0.0 then invalid_arg "timer_start: negative interval";
    prune_timers ();
    let callback _id _user =
      Helpers.protect "timer" handler
    in
    let id = C.rtimer_create seconds repeating (Some callback) null in
    if Unsigned.UInt32.compare id r_invalid_id = 0 then
      invalid_arg "timer_start: Raven could not create the timer";
    Hashtbl.replace timers id
      { timer_handler = handler; timer_callback = callback; repeating };
    id

  let timer_stop id =
    if C.rtimer_is_valid id then C.rtimer_destroy id;
    Hashtbl.remove timers id

  (* The Ctypes closure currently given to Raven, for the same reason. *)
  let error_callback : r_error_callback option ref = ref None

  let error_set_callback handler =
    let callback =
      Option.map
        (fun function_ code severity detail ->
           Helpers.protect "error callback" (fun () -> function_ code severity detail))
        handler
    in
    C.rerror_set_callback callback;
    error_callback := callback

  (* Raven is going away: release every closure the binding retained, so a
     later init starts clean instead of keeping the old handlers alive. *)
  let clear_callbacks () =
    Hashtbl.reset actions;
    Hashtbl.reset callbacks;
    Hashtbl.reset parameter_callbacks;
    Hashtbl.reset timers;
    default_handler := None;
    error_callback := None
end
