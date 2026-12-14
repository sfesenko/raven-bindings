(* Generated from the C headers by tools/bindgen (Raven 0.3): do not edit. *)
[@@@warning "-33"]

open Ctypes
open Raven_common.Types

(* The C calls, with the C shape: the public values below wrap them. *)
module Raw = struct
  let rwidget_create = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwidget_create" (int @-> returning (rid))
  let rwidget_destroy = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwidget_destroy" (rid @-> returning (void))
  let rwidget_is_valid = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwidget_is_valid" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rwidget_get_type = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwidget_get_type" (rid @-> returning (int))
  let rwidget_add_child = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwidget_add_child" (rid @-> rid @-> returning (rid))
  let rwidget_insert_child = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwidget_insert_child" (rid @-> rid @-> int @-> returning (rid))
  let rwidget_remove_child = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwidget_remove_child" (rid @-> rid @-> returning (void))
  let rwidget_clear_children = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwidget_clear_children" (rid @-> returning (void))
  let rwidget_get_parent = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwidget_get_parent" (rid @-> returning (rid))
  let rwidget_get_child_count = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwidget_get_child_count" (rid @-> returning (int))
  let rwidget_get_child = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwidget_get_child" (rid @-> int @-> returning (rid))
  let rwidget_get_window = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwidget_get_window" (rid @-> returning (rid))
  let rwidget_set_name = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwidget_set_name" (rid @-> string @-> returning (void))
  let rwidget_get_name = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwidget_get_name" (rid @-> returning (string_opt))
  let rwidget_find = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwidget_find" (rid @-> string @-> returning (rid))
  let rslot_set_padding = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rslot_set_padding" (rid @-> float @-> float @-> float @-> float @-> returning (void))
  let rslot_set_halign = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rslot_set_halign" (rid @-> int @-> returning (void))
  let rslot_set_valign = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rslot_set_valign" (rid @-> int @-> returning (void))
  let rslot_set_auto = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rslot_set_auto" (rid @-> returning (void))
  let rslot_set_fill = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rslot_set_fill" (rid @-> float @-> returning (void))
  let rslot_set_max_size = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rslot_set_max_size" (rid @-> float @-> returning (void))
  let rslot_set_grid = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rslot_set_grid" (rid @-> int @-> int @-> returning (void))
  let rslot_set_grid_span = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rslot_set_grid_span" (rid @-> int @-> int @-> returning (void))
  let rslot_set_anchors = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rslot_set_anchors" (rid @-> float @-> float @-> float @-> float @-> returning (void))
  let rslot_set_position = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rslot_set_position" (rid @-> float @-> float @-> returning (void))
  let rslot_set_size = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rslot_set_size" (rid @-> float @-> float @-> returning (void))
  let rslot_set_alignment = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rslot_set_alignment" (rid @-> float @-> float @-> returning (void))
  let rslot_set_title = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rslot_set_title" (rid @-> string @-> returning (void))
  let rwidget_set_visibility = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwidget_set_visibility" (rid @-> int @-> returning (void))
  let rwidget_get_visibility = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwidget_get_visibility" (rid @-> returning (int))
  let rwidget_set_enabled = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwidget_set_enabled" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rwidget_is_enabled = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwidget_is_enabled" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rwidget_set_hit_testable = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwidget_set_hit_testable" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rwidget_set_opacity = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwidget_set_opacity" (rid @-> float @-> returning (void))
  let rwidget_set_transition = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwidget_set_transition" (rid @-> int @-> float @-> returning (void))
  let rwidget_play_transition = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwidget_play_transition" (rid @-> int @-> float @-> returning (void))
  let rwidget_set_clipping = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwidget_set_clipping" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rwidget_set_tooltip = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwidget_set_tooltip" (rid @-> string_opt @-> returning (void))
  let rwidget_get_tooltip = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwidget_get_tooltip" (rid @-> returning (string_opt))
  let rwidget_set_cursor = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwidget_set_cursor" (rid @-> int @-> returning (void))
  let rwidget_set_size = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwidget_set_size" (rid @-> float @-> float @-> returning (void))
  let rwidget_set_min_size = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwidget_set_min_size" (rid @-> float @-> float @-> returning (void))
  let rwidget_set_max_size = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwidget_set_max_size" (rid @-> float @-> float @-> returning (void))
  let rwidget_get_rect = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwidget_get_rect" (rid @-> ptr float @-> ptr float @-> ptr float @-> ptr float @-> returning (void))
  let rwidget_get_desired_size = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwidget_get_desired_size" (rid @-> ptr float @-> ptr float @-> returning (void))
  let rwidget_is_hovered = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwidget_is_hovered" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rwidget_set_focusable = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwidget_set_focusable" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rwidget_focus = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwidget_focus" (rid @-> returning (void))
  let rwidget_is_focused = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwidget_is_focused" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rwidget_set_user_handle = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwidget_set_user_handle" (rid @-> ptr void @-> returning (void))
  let rwidget_get_user_handle = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwidget_get_user_handle" (rid @-> returning (ptr void))
  let rwidget_set_destroy_callback = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwidget_set_destroy_callback" (rid @-> r_widget_destroy_callback @-> ptr void @-> returning (void))
  let rwidget_set_event_callback = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwidget_set_event_callback" (rid @-> r_widget_event_callback @-> ptr void @-> returning (void))
  let rwidget_set_action = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwidget_set_action" (rid @-> string @-> returning (void))
  let rwidget_get_action = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwidget_get_action" (rid @-> returning (string_opt))
  let rwidget_set_drop_callback = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwidget_set_drop_callback" (rid @-> r_drop_callback @-> ptr void @-> returning (void))
  let rwidget_set_window_drag = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwidget_set_window_drag" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rwidget_hit_test = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwidget_hit_test" (rid @-> float @-> float @-> returning (rid))
  let rwidget_pick = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwidget_pick" (rid @-> float @-> float @-> returning (rid))
  let rwidget_set_context_menu = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwidget_set_context_menu" (rid @-> rid @-> returning (void))
  let rwidget_invalidate = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwidget_invalidate" (rid @-> returning (void))
  let rwidget_set_color = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwidget_set_color" (rid @-> int @-> float @-> float @-> float @-> float @-> returning (void))
  let rwidget_clear_color = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwidget_clear_color" (rid @-> int @-> returning (void))
  let rwidget_get_color = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwidget_get_color" (rid @-> int @-> ptr float @-> ptr float @-> ptr float @-> ptr float @-> returning (void))
  let rwidget_set_material = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwidget_set_material" (rid @-> int @-> returning (void))
  let rwidget_get_material = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwidget_get_material" (rid @-> returning (int))
  let rwidget_set_metric = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwidget_set_metric" (rid @-> int @-> float @-> returning (void))
  let rwidget_clear_metric = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwidget_clear_metric" (rid @-> int @-> returning (void))
  let rwidget_get_metric = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwidget_get_metric" (rid @-> int @-> returning (float))
  let rwidget_set_class = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwidget_set_class" (rid @-> string_opt @-> returning (void))
  let rwidget_get_class = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwidget_get_class" (rid @-> returning (string_opt))
  let rwidget_add_class = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwidget_add_class" (rid @-> string @-> returning (void))
  let rwidget_remove_class = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwidget_remove_class" (rid @-> string @-> returning (void))
  let rwidget_has_class = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwidget_has_class" (rid @-> string @-> returning (Raven_common.Helpers.bool_typ))
  let rwidget_set_theme = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwidget_set_theme" (rid @-> string_opt @-> returning (Raven_common.Helpers.bool_typ))
  let rwidget_get_theme = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwidget_get_theme" (rid @-> returning (string_opt))
  let rwidget_set_font = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwidget_set_font" (rid @-> rid @-> returning (void))
  let rwidget_get_font = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rwidget_get_font" (rid @-> returning (rid))
end

include Raw

let rwidget_add_child ~parent ~child =
  Raw.rwidget_add_child parent child

let rwidget_insert_child ~parent ~child index =
  Raw.rwidget_insert_child parent child index

let rwidget_remove_child ~parent ~child =
  Raw.rwidget_remove_child parent child

let rwidget_get_name widget =
  let result = Raw.rwidget_get_name widget in
  Raven_common.Helpers.text_of_opt result

let rslot_set_padding child ~left ~top ~right ~bottom =
  Raw.rslot_set_padding child left top right bottom

let rslot_set_grid child ~column ~row =
  Raw.rslot_set_grid child column row

let rslot_set_grid_span child ~column_span ~row_span =
  Raw.rslot_set_grid_span child column_span row_span

let rslot_set_anchors child ~min_x ~min_y ~max_x ~max_y =
  Raw.rslot_set_anchors child min_x min_y max_x max_y

let rslot_set_position child ~x ~y =
  Raw.rslot_set_position child x y

let rslot_set_size child ~width ~height =
  Raw.rslot_set_size child width height

let rslot_set_alignment child ~x ~y =
  Raw.rslot_set_alignment child x y

let rwidget_get_tooltip widget =
  let result = Raw.rwidget_get_tooltip widget in
  Raven_common.Helpers.text_of_opt result

let rwidget_set_size widget ~width ~height =
  Raw.rwidget_set_size widget width height

let rwidget_set_min_size widget ~width ~height =
  Raw.rwidget_set_min_size widget width height

let rwidget_set_max_size widget ~width ~height =
  Raw.rwidget_set_max_size widget width height

let rwidget_get_rect widget =
  let x_out = allocate float (0.0) in
  let y_out = allocate float (0.0) in
  let width_out = allocate float (0.0) in
  let height_out = allocate float (0.0) in
  Raw.rwidget_get_rect widget x_out y_out width_out height_out;
  (!@x_out, !@y_out, !@width_out, !@height_out)

let rwidget_get_desired_size widget =
  let width_out = allocate float (0.0) in
  let height_out = allocate float (0.0) in
  Raw.rwidget_get_desired_size widget width_out height_out;
  (!@width_out, !@height_out)

let rwidget_get_action widget =
  let result = Raw.rwidget_get_action widget in
  Raven_common.Helpers.text_of_opt result

let rwidget_hit_test root ~x ~y =
  Raw.rwidget_hit_test root x y

let rwidget_pick root ~x ~y =
  Raw.rwidget_pick root x y

let rwidget_set_context_menu ~widget ~menu =
  Raw.rwidget_set_context_menu widget menu

let rwidget_set_color widget role ~r ~g ~b ~a =
  Raw.rwidget_set_color widget role r g b a

let rwidget_get_color widget role =
  let r_out = allocate float (0.0) in
  let g_out = allocate float (0.0) in
  let b_out = allocate float (0.0) in
  let a_out = allocate float (0.0) in
  Raw.rwidget_get_color widget role r_out g_out b_out a_out;
  (!@r_out, !@g_out, !@b_out, !@a_out)

let rwidget_get_class widget =
  let result = Raw.rwidget_get_class widget in
  Raven_common.Helpers.text_of_opt result

let rwidget_get_theme widget =
  let result = Raw.rwidget_get_theme widget in
  Raven_common.Helpers.text_of_opt result

let rwidget_set_font ~widget ~font =
  Raw.rwidget_set_font widget font
