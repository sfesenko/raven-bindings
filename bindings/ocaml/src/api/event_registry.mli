(** Typed callback registry shared by the event modules.

    Every subscription key carries a typed event descriptor: a handler shape
    and a raw callback shape. The registry stores handlers and callbacks in
    extensible variant boxes, so callers never need an unsafe type cast. *)

type handler = ..

type callback = ..

(** A descriptor for one event: how to box its handler and raw callback, and
    how to recover the typed value again. Each descriptor gets a unique
    identity so reusing a raw key with a different descriptor is rejected. *)
type ('h, 'c) event = private {
  id : int;
  name : string;
  pack_handler : 'h -> handler;
  unpack_handler : handler -> 'h option;
  pack_callback : 'c -> callback;
  unpack_callback : callback -> 'c option;
}

val event :
  name:string ->
  pack_handler:('h -> handler) ->
  unpack_handler:(handler -> 'h option) ->
  pack_callback:('c -> callback) ->
  unpack_callback:(callback -> 'c option) ->
  ('h, 'c) event

(** The typed key of one object and event. The handler and callback types are
    part of the key, so a subscription can only install a handler accepted by
    the matching event descriptor. *)
type ('h, 'c) key

val widget_key :
  Raven_common.Types.rid -> ('h, 'c) event -> ('h, 'c) key

val window_key :
  Raven_common.Types.rid -> ('h, 'c) event -> ('h, 'c) key

val global_key : ('h, 'c) event -> ('h, 'c) key

type entry

type 'h slot

(** The handler currently installed in [slot], if any. *)
val get : 'h slot -> 'h option

(** Runs [function_] as an active callback of [slot]. While active, the
    registry never drops the native callback wrapper, even if the subscription
    is disposed or the registry is cleared or pruned from inside the handler. *)
val with_active : 'h slot -> (unit -> 'a) -> 'a

(** Installs [handler] for [key]. The event descriptor in the key must identify
    the same event as any existing entry for that object; reusing a key with a
    different descriptor raises [Invalid_argument], even when the object is
    already gone and its retained entry is waiting for pruning. Binding the
    same key again replaces its handler and reuses the stable callback value
    without calling the raw setter again. A key whose widget or window is
    already gone returns an inert subscription when no mismatching entry is
    retained. When [widget_type] is given, a live widget of another type raises
    [Invalid_argument] instead of installing a callback Raven would refuse.

    Typed event and custom-widget subscriptions must be created on the UI
    thread after {!Core.init}; otherwise this raises [Invalid_argument].
    {!Subscription.dispose} remains callable from any thread. *)
val rebind :
  ?widget_type:Types.Widget_type.t ->
  ('h, 'c) key ->
  make_callback:('h slot -> 'c) ->
  install:('c -> unit) ->
  'h ->
  Subscription.t

(** Drops the cached callback for every widget or window that Raven no longer
    knows. Global callbacks stay until [clear]. Runs on the UI thread with the
    rest of the widget tree, so the validity checks cannot race a destroy. *)
val prune : unit -> unit

(** Drops the entries of one widget that was just destroyed, without scanning
    or natively validating unrelated entries. Active callbacks are retired, not
    freed under themselves. *)
val forget_widget : Raven_common.Types.rid -> unit

(** [forget_window rid] is {!forget_widget} for a window's keys. *)
val forget_window : Raven_common.Types.rid -> unit

(** Forgets every callback. Call after [Rshutdown]. *)
val clear : unit -> unit

(** The number of retained callback entries; for tests. *)
val count : unit -> int

(** The typed native callback installed for [key]; for tests. *)
val callback : ('h, 'c) key -> 'c option

(** The shared descriptors for the built-in events. [Events] and [Testing]
    use these same values so descriptor identity validation lets tests invoke
    the callback installed by a subscription. *)

val button_clicked_event :
  ((unit -> unit), Raven_common.Types.r_button_clicked_callback) event

val checkbox_changed_event :
  ((bool -> unit), Raven_common.Types.r_checkbox_changed_callback) event

val slider_changed_event :
  ((float -> unit), Raven_common.Types.r_slider_changed_callback) event

val text_input_changed_event :
  ((string -> unit), Raven_common.Types.r_text_changed_callback) event

val text_input_committed_event :
  ((string -> unit), Raven_common.Types.r_text_changed_callback) event

val tab_view_changed_event :
  ((int -> unit), Raven_common.Types.r_tab_changed_callback) event

val list_view_selection_changed_event :
  ((int -> unit), Raven_common.Types.r_list_event_callback) event

val window_close_event :
  ((unit -> bool), Raven_common.Types.r_window_close_callback) event

val window_resize_event :
  ((int -> int -> unit), Raven_common.Types.r_window_resize_callback) event

val xml_reload_event :
  ((string -> bool -> unit), Raven_common.Types.r_xml_reload_callback) event

val core_frame_event :
  ((float -> unit), Raven_common.Types.r_frame_callback) event

val core_device_reset_event :
  ((unit -> unit), Raven_common.Types.r_device_reset_callback) event
