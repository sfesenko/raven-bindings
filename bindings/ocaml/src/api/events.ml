(** Typed subscriptions for the common widget and lifecycle callbacks. *)

(* Event names are namespaced by module: the registry keys are (rid, name),
   and the handlers there are type-erased. Two modules must never share a
   name, or the second rebind would reuse a callback of the wrong shape. *)
let widget_key widget event =
  Event_registry.Widget (Internal.widget_to_rid widget, event)

let window_key window event =
  Event_registry.Window (Internal.window_to_rid window, event)

let global_key event =
  Event_registry.Global event

let dispatch slot what run =
  Event_registry.with_active slot (fun () ->
      match Event_registry.get slot with
      | None -> ()
      | Some handler ->
          Raven_common.Helpers.protect what (fun () -> run (Obj.obj handler)))

let dispatch_ret slot what ~absent ~failed run =
  Event_registry.with_active slot (fun () ->
      match Event_registry.get slot with
      | None -> absent
      | Some handler ->
          Raven_common.Helpers.protect_ret what
            (fun () -> run (Obj.obj handler)) failed)

let require_ui_thread () =
  if not (Raw_core.ris_ui_thread ()) then
    invalid_arg "Events: subscribe on the UI thread after Core.init"

let subscribe_widget ?widget_type widget event ~make_callback ~install handler =
  require_ui_thread ();
  if not (Internal.is_valid_widget widget) then
    Subscription.create (fun () -> ())
  else
    Event_registry.rebind ?widget_type (widget_key widget event)
      ~make_callback
      ~install:(fun callback ->
        install (Internal.widget_to_rid widget) (Some (Obj.obj callback)) Ctypes.null)
      (Obj.repr handler)

let subscribe_window window event ~make_callback ~install handler =
  require_ui_thread ();
  if not (Internal.is_valid_window window) then
    Subscription.create (fun () -> ())
  else
    Event_registry.rebind (window_key window event)
      ~make_callback
      ~install:(fun callback ->
        install (Internal.window_to_rid window) (Some (Obj.obj callback)) Ctypes.null)
      (Obj.repr handler)

let subscribe_global event ~make_callback ~install handler =
  Event_registry.rebind (global_key event)
    ~make_callback
    ~install:(fun callback -> install (Some (Obj.obj callback)) Ctypes.null)
    (Obj.repr handler)

module Button = struct
  let on_clicked button handler =
    subscribe_widget ~widget_type:Types.Widget_type.Button button "button.clicked"
      ~make_callback:(fun slot ->
        Obj.repr (fun _button _user ->
            dispatch slot "button clicked" (fun handler ->
                (handler : unit -> unit) ())))
      ~install:Raw_controls.rbutton_set_clicked_callback
      handler
end

module Checkbox = struct
  let on_changed checkbox handler =
    subscribe_widget ~widget_type:Types.Widget_type.Checkbox checkbox "checkbox.changed"
      ~make_callback:(fun slot ->
        Obj.repr (fun _checkbox checked _user ->
            dispatch slot "checkbox changed" (fun handler ->
                (handler : bool -> unit) (checked <> 0))))
      ~install:Raw_controls.rcheckbox_set_changed_callback
      handler
end

module Slider = struct
  let on_changed slider handler =
    subscribe_widget ~widget_type:Types.Widget_type.Slider slider "slider.changed"
      ~make_callback:(fun slot ->
        Obj.repr (fun _slider value _user ->
            dispatch slot "slider changed" (fun handler ->
                (handler : float -> unit) value)))
      ~install:Raw_controls.rslider_set_changed_callback
      handler
end

module Text_input = struct
  let subscribe widget event what setter handler =
    subscribe_widget ~widget_type:Types.Widget_type.Text_input widget event
      ~make_callback:(fun slot ->
        Obj.repr (fun _widget text _user ->
            dispatch slot what (fun handler ->
                (handler : string -> unit) text)))
      ~install:setter
      handler

  let on_changed input handler =
    subscribe input "text_input.changed" "text input changed"
      Raw_controls.rtext_input_set_changed_callback handler

  let on_committed input handler =
    subscribe input "text_input.committed" "text input committed"
      Raw_controls.rtext_input_set_committed_callback handler
end

module Tab_view = struct
  let on_changed tabs handler =
    subscribe_widget ~widget_type:Types.Widget_type.Tab_view tabs "tab_view.changed"
      ~make_callback:(fun slot ->
        Obj.repr (fun _tabs index _user ->
            dispatch slot "tab view changed" (fun handler ->
                (handler : int -> unit) index)))
      ~install:Raw_layout.rtab_view_set_changed_callback
      handler
end

module List_view = struct
  let on_selection_changed list_view handler =
    subscribe_widget ~widget_type:Types.Widget_type.List_view list_view "list_view.selection_changed"
      ~make_callback:(fun slot ->
        Obj.repr (fun _list_view index _user ->
            dispatch slot "list view selection" (fun handler ->
                (handler : int -> unit) index)))
      ~install:Raw_controls.rlist_view_set_selection_changed_callback
      handler
end

module Window = struct
  let on_close window handler =
    subscribe_window window Internal.event_window_close
      ~make_callback:(fun slot ->
        Obj.repr (fun _window _user ->
            (* An exception keeps the window open: closing on a failed save
               would lose data. No handler means Raven's default: allow it. *)
            dispatch_ret slot "window close" ~absent:1 ~failed:0 (fun handler ->
                if (handler : unit -> bool) () then 1 else 0)))
      ~install:Raw_window.rwindow_set_close_callback
      handler

  let on_resize window handler =
    subscribe_window window "window.resize"
      ~make_callback:(fun slot ->
        Obj.repr (fun _window width height _user ->
            dispatch slot "window resize" (fun handler ->
                (handler : int -> int -> unit) width height)))
      ~install:Raw_window.rwindow_set_resize_callback
      handler
end

module Xml = struct
  let on_reload handler =
    subscribe_global Internal.event_xml_reload
      ~make_callback:(fun slot ->
        Obj.repr (fun path ok _user ->
            dispatch slot "xml reload" (fun handler ->
                (handler : string -> bool -> unit) path (ok <> 0))))
      ~install:Raw_xml.rxml_set_reload_callback
      handler
end

module Core = struct
  let on_frame handler =
    subscribe_global "core.frame"
      ~make_callback:(fun slot ->
        Obj.repr (fun delta_seconds _user ->
            dispatch slot "frame" (fun handler ->
                (handler : float -> unit) delta_seconds)))
      ~install:Raw_core.rset_frame_callback
      handler

  let on_device_reset handler =
    subscribe_global Internal.event_core_device_reset
      ~make_callback:(fun slot ->
        Obj.repr (fun _user ->
            dispatch slot "device reset" (fun handler ->
                (handler : unit -> unit) ())))
      ~install:Raw_core.rset_device_reset_callback
      handler
end
