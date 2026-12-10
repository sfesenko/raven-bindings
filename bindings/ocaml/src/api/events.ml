(** Typed subscriptions for the common widget and lifecycle callbacks. *)

let widget_key widget event =
  Event_registry.Widget (Internal.widget_to_rid widget, event)

let window_key window event =
  Event_registry.Window (Internal.window_to_rid window, event)

let global_key event =
  Event_registry.Global event

module Button = struct
  let on_clicked button handler =
    Event_registry.rebind
      (widget_key button "clicked")
      ~make_callback:(fun slot ->
        Obj.repr (fun _button _user ->
            match Atomic.get slot with
            | None -> ()
            | Some handler ->
                Raven_common.Helpers.protect "button clicked" (fun () ->
                    (Obj.obj handler : unit -> unit) ())))
      ~install:(fun callback ->
        Raw_controls.rbutton_set_clicked_callback
          (Internal.widget_to_rid button)
          (Some (Obj.obj callback)) Ctypes.null)
      (Obj.repr handler)
end

module Checkbox = struct
  let on_changed checkbox handler =
    Event_registry.rebind
      (widget_key checkbox "changed")
      ~make_callback:(fun slot ->
        Obj.repr (fun _checkbox checked _user ->
            match Atomic.get slot with
            | None -> ()
            | Some handler ->
                Raven_common.Helpers.protect "checkbox changed" (fun () ->
                    (Obj.obj handler : bool -> unit) (checked <> 0))))
      ~install:(fun callback ->
        Raw_controls.rcheckbox_set_changed_callback
          (Internal.widget_to_rid checkbox)
          (Some (Obj.obj callback)) Ctypes.null)
      (Obj.repr handler)
end

module Slider = struct
  let on_changed slider handler =
    Event_registry.rebind
      (widget_key slider "changed")
      ~make_callback:(fun slot ->
        Obj.repr (fun _slider value _user ->
            match Atomic.get slot with
            | None -> ()
            | Some handler ->
                Raven_common.Helpers.protect "slider changed" (fun () ->
                    (Obj.obj handler : float -> unit) value)))
      ~install:(fun callback ->
        Raw_controls.rslider_set_changed_callback
          (Internal.widget_to_rid slider)
          (Some (Obj.obj callback)) Ctypes.null)
      (Obj.repr handler)
end

module Text_input = struct
  let subscribe widget event what setter handler =
    Event_registry.rebind
      (widget_key widget event)
      ~make_callback:(fun slot ->
        Obj.repr (fun _widget text _user ->
            match Atomic.get slot with
            | None -> ()
            | Some handler ->
                Raven_common.Helpers.protect what (fun () ->
                    (Obj.obj handler : string -> unit) text)))
      ~install:(fun callback ->
        setter (Internal.widget_to_rid widget) (Some (Obj.obj callback)) Ctypes.null)
      (Obj.repr handler)

  let on_changed input handler =
    subscribe input "changed" "text input changed"
      Raw_controls.rtext_input_set_changed_callback handler

  let on_committed input handler =
    subscribe input "committed" "text input committed"
      Raw_controls.rtext_input_set_committed_callback handler
end

module Tab_view = struct
  let on_changed tabs handler =
    Event_registry.rebind
      (widget_key tabs "changed")
      ~make_callback:(fun slot ->
        Obj.repr (fun _tabs index _user ->
            match Atomic.get slot with
            | None -> ()
            | Some handler ->
                Raven_common.Helpers.protect "tab view changed" (fun () ->
                    (Obj.obj handler : int -> unit) index)))
      ~install:(fun callback ->
        Raw_layout.rtab_view_set_changed_callback
          (Internal.widget_to_rid tabs)
          (Some (Obj.obj callback)) Ctypes.null)
      (Obj.repr handler)
end

module List_view = struct
  let on_selection_changed list_view handler =
    Event_registry.rebind
      (widget_key list_view "selection_changed")
      ~make_callback:(fun slot ->
        Obj.repr (fun _list_view index _user ->
            match Atomic.get slot with
            | None -> ()
            | Some handler ->
                Raven_common.Helpers.protect "list view selection" (fun () ->
                    (Obj.obj handler : int -> unit) index)))
      ~install:(fun callback ->
        Raw_controls.rlist_view_set_selection_changed_callback
          (Internal.widget_to_rid list_view)
          (Some (Obj.obj callback)) Ctypes.null)
      (Obj.repr handler)
end

module Window = struct
  let on_close window handler =
    Event_registry.rebind
      (window_key window "close")
      ~make_callback:(fun slot ->
        Obj.repr (fun _window _user ->
            match Atomic.get slot with
            | None -> 1
            | Some handler ->
                Raven_common.Helpers.protect_ret "window close" (fun () ->
                    if (Obj.obj handler : unit -> bool) () then 1 else 0) 1))
      ~install:(fun callback ->
        Raw_window.rwindow_set_close_callback
          (Internal.window_to_rid window)
          (Some (Obj.obj callback)) Ctypes.null)
      (Obj.repr handler)

  let on_resize window handler =
    Event_registry.rebind
      (window_key window "resize")
      ~make_callback:(fun slot ->
        Obj.repr (fun _window width height _user ->
            match Atomic.get slot with
            | None -> ()
            | Some handler ->
                Raven_common.Helpers.protect "window resize" (fun () ->
                    (Obj.obj handler : int -> int -> unit) width height)))
      ~install:(fun callback ->
        Raw_window.rwindow_set_resize_callback
          (Internal.window_to_rid window)
          (Some (Obj.obj callback)) Ctypes.null)
      (Obj.repr handler)
end

module Xml = struct
  let on_reload handler =
    Event_registry.rebind
      (global_key "reload")
      ~make_callback:(fun slot ->
        Obj.repr (fun path ok _user ->
            match Atomic.get slot with
            | None -> ()
            | Some handler ->
                Raven_common.Helpers.protect "xml reload" (fun () ->
                    (Obj.obj handler : string -> bool -> unit) path (ok <> 0))))
      ~install:(fun callback ->
        Raw_xml.rxml_set_reload_callback
          (Some (Obj.obj callback)) Ctypes.null)
      (Obj.repr handler)
end

module Core = struct
  let on_frame handler =
    Event_registry.rebind
      (global_key "frame")
      ~make_callback:(fun slot ->
        Obj.repr (fun delta_seconds _user ->
            match Atomic.get slot with
            | None -> ()
            | Some handler ->
                Raven_common.Helpers.protect "frame" (fun () ->
                    (Obj.obj handler : float -> unit) delta_seconds)))
      ~install:(fun callback ->
        Raw_core.rset_frame_callback
          (Some (Obj.obj callback)) Ctypes.null)
      (Obj.repr handler)

  let on_device_reset handler =
    Event_registry.rebind
      (global_key "device_reset")
      ~make_callback:(fun slot ->
        Obj.repr (fun _user ->
            match Atomic.get slot with
            | None -> ()
            | Some handler ->
                Raven_common.Helpers.protect "device reset" (fun () ->
                    (Obj.obj handler : unit -> unit) ())))
      ~install:(fun callback ->
        Raw_core.rset_device_reset_callback
          (Some (Obj.obj callback)) Ctypes.null)
      (Obj.repr handler)
end

(** Test hooks for callbacks the null backend cannot produce. *)
module Test = struct
  let widget widget event = Event_registry.callback (widget_key widget event)
  let window window event = Event_registry.callback (window_key window event)
  let global event = Event_registry.callback (global_key event)
  let count () = Event_registry.count ()
end
