(* Generated from the C headers by tools/bindgen (Raven 0.3): do not edit. *)
[@@@warning "-33"]

open Ctypes
open Raven_common.Types

(* The C calls, with the C shape: the public values below wrap them. *)
module Raw = struct
  let rcolor_picker_create = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rcolor_picker_create" (void @-> returning (rid))
  let rcolor_picker_set_color = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rcolor_picker_set_color" (rid @-> float @-> float @-> float @-> float @-> returning (void))
  let rcolor_picker_get_color = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rcolor_picker_get_color" (rid @-> ptr float @-> ptr float @-> ptr float @-> ptr float @-> returning (void))
  let rcolor_picker_set_hsv = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rcolor_picker_set_hsv" (rid @-> float @-> float @-> float @-> returning (void))
  let rcolor_picker_get_hsv = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rcolor_picker_get_hsv" (rid @-> ptr float @-> ptr float @-> ptr float @-> returning (void))
  let rcolor_picker_set_hex = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rcolor_picker_set_hex" (rid @-> string @-> returning (Raven_common.Helpers.bool_typ))
  let rcolor_picker_get_hex = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rcolor_picker_get_hex" (rid @-> returning (string_opt))
  let rcolor_picker_set_alpha_enabled = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rcolor_picker_set_alpha_enabled" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rcolor_picker_set_previous_color = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rcolor_picker_set_previous_color" (rid @-> float @-> float @-> float @-> float @-> returning (void))
  let rcolor_picker_add_swatch = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rcolor_picker_add_swatch" (rid @-> float @-> float @-> float @-> float @-> returning (void))
  let rcolor_picker_clear_swatches = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rcolor_picker_clear_swatches" (rid @-> returning (void))
  let rcolor_picker_get_swatch_count = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rcolor_picker_get_swatch_count" (rid @-> returning (int))
  let rcolor_picker_set_popup = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rcolor_picker_set_popup" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rcolor_picker_set_compact = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rcolor_picker_set_compact" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rcolor_picker_set_changed_callback = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rcolor_picker_set_changed_callback" (rid @-> r_color_changed_callback @-> ptr void @-> returning (void))
  let rcolor_rgb_to_hsv = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rcolor_rgb_to_hsv" (float @-> float @-> float @-> ptr float @-> ptr float @-> ptr float @-> returning (void))
  let rcolor_hsv_to_rgb = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rcolor_hsv_to_rgb" (float @-> float @-> float @-> ptr float @-> ptr float @-> ptr float @-> returning (void))
  let rtimeline_create = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtimeline_create" (void @-> returning (rid))
  let rtimeline_set_duration = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtimeline_set_duration" (rid @-> double @-> returning (void))
  let rtimeline_get_duration = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtimeline_get_duration" (rid @-> returning (double))
  let rtimeline_set_time = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtimeline_set_time" (rid @-> double @-> returning (void))
  let rtimeline_get_time = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtimeline_get_time" (rid @-> returning (double))
  let rtimeline_set_frame_rate = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtimeline_set_frame_rate" (rid @-> double @-> returning (void))
  let rtimeline_get_frame_rate = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtimeline_get_frame_rate" (rid @-> returning (double))
  let rtimeline_set_snapping = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtimeline_set_snapping" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rtimeline_set_view = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtimeline_set_view" (rid @-> double @-> double @-> returning (void))
  let rtimeline_get_view = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtimeline_get_view" (rid @-> ptr double @-> ptr double @-> returning (void))
  let rtimeline_set_playing = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtimeline_set_playing" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rtimeline_is_playing = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtimeline_is_playing" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rtimeline_set_loop = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtimeline_set_loop" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rtimeline_set_header_width = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtimeline_set_header_width" (rid @-> float @-> returning (void))
  let rtimeline_get_header_width = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtimeline_get_header_width" (rid @-> returning (float))
  let rtimeline_set_ruler_height = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtimeline_set_ruler_height" (rid @-> float @-> returning (void))
  let rtimeline_get_ruler_height = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtimeline_get_ruler_height" (rid @-> returning (float))
  let rtimeline_set_default_track_height = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtimeline_set_default_track_height" (rid @-> float @-> returning (void))
  let rtimeline_get_default_track_height = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtimeline_get_default_track_height" (rid @-> returning (float))
  let rtimeline_add_track = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtimeline_add_track" (rid @-> string @-> returning (int))
  let rtimeline_remove_track = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtimeline_remove_track" (rid @-> int @-> returning (void))
  let rtimeline_get_track_count = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtimeline_get_track_count" (rid @-> returning (int))
  let rtimeline_get_track = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtimeline_get_track" (rid @-> int @-> returning (int))
  let rtimeline_set_track_name = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtimeline_set_track_name" (rid @-> int @-> string @-> returning (void))
  let rtimeline_get_track_name = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtimeline_get_track_name" (rid @-> int @-> returning (string_opt))
  let rtimeline_set_track_color = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtimeline_set_track_color" (rid @-> int @-> float @-> float @-> float @-> returning (void))
  let rtimeline_set_track_height = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtimeline_set_track_height" (rid @-> int @-> float @-> returning (void))
  let rtimeline_set_track_locked = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtimeline_set_track_locked" (rid @-> int @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rtimeline_set_track_muted = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtimeline_set_track_muted" (rid @-> int @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rtimeline_set_track_style = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtimeline_set_track_style" (rid @-> int @-> string @-> string @-> returning (Raven_common.Helpers.bool_typ))
  let rtimeline_is_track_muted = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtimeline_is_track_muted" (rid @-> int @-> returning (Raven_common.Helpers.bool_typ))
  let rtimeline_add_clip = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtimeline_add_clip" (rid @-> int @-> double @-> double @-> string @-> returning (int))
  let rtimeline_add_key = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtimeline_add_key" (rid @-> int @-> double @-> returning (int))
  let rtimeline_add_marker = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtimeline_add_marker" (rid @-> double @-> string @-> returning (int))
  let rtimeline_remove_item = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtimeline_remove_item" (rid @-> int @-> returning (void))
  let rtimeline_clear = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtimeline_clear" (rid @-> returning (void))
  let rtimeline_get_item_type = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtimeline_get_item_type" (rid @-> int @-> returning (int))
  let rtimeline_get_item_track = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtimeline_get_item_track" (rid @-> int @-> returning (int))
  let rtimeline_get_item_start = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtimeline_get_item_start" (rid @-> int @-> returning (double))
  let rtimeline_get_item_length = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtimeline_get_item_length" (rid @-> int @-> returning (double))
  let rtimeline_set_item = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtimeline_set_item" (rid @-> int @-> int @-> double @-> double @-> returning (void))
  let rtimeline_set_item_label = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtimeline_set_item_label" (rid @-> int @-> string @-> returning (void))
  let rtimeline_get_item_label = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtimeline_get_item_label" (rid @-> int @-> returning (string_opt))
  let rtimeline_set_item_color = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtimeline_set_item_color" (rid @-> int @-> float @-> float @-> float @-> returning (void))
  let rtimeline_set_item_style = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtimeline_set_item_style" (rid @-> int @-> string @-> string @-> returning (Raven_common.Helpers.bool_typ))
  let rtimeline_set_preset = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtimeline_set_preset" (rid @-> int @-> returning (void))
  let rtimeline_get_preset = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtimeline_get_preset" (rid @-> returning (int))
  let rtimeline_get_item_count = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtimeline_get_item_count" (rid @-> returning (int))
  let rtimeline_get_item = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtimeline_get_item" (rid @-> int @-> returning (int))
  let rtimeline_select = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtimeline_select" (rid @-> int @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rtimeline_clear_selection = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtimeline_clear_selection" (rid @-> returning (void))
  let rtimeline_is_selected = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtimeline_is_selected" (rid @-> int @-> returning (Raven_common.Helpers.bool_typ))
  let rtimeline_get_selection_count = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtimeline_get_selection_count" (rid @-> returning (int))
  let rtimeline_get_selected = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtimeline_get_selected" (rid @-> int @-> returning (int))
  let rtimeline_set_time_callback = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtimeline_set_time_callback" (rid @-> r_timeline_time_callback @-> ptr void @-> returning (void))
  let rtimeline_set_changed_callback = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtimeline_set_changed_callback" (rid @-> r_timeline_item_callback @-> ptr void @-> returning (void))
  let rtimeline_set_selection_callback = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtimeline_set_selection_callback" (rid @-> r_timeline_item_callback @-> ptr void @-> returning (void))
  let rtimeline_set_activated_callback = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtimeline_set_activated_callback" (rid @-> r_timeline_item_callback @-> ptr void @-> returning (void))
  let rtimeline_set_removed_callback = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rtimeline_set_removed_callback" (rid @-> r_timeline_item_callback @-> ptr void @-> returning (void))
  let rnode_graph_create = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rnode_graph_create" (void @-> returning (rid))
  let rnode_graph_add_node = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rnode_graph_add_node" (rid @-> string @-> float @-> float @-> returning (int))
  let rnode_graph_remove_node = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rnode_graph_remove_node" (rid @-> int @-> returning (void))
  let rnode_graph_clear = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rnode_graph_clear" (rid @-> returning (void))
  let rnode_graph_get_node_count = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rnode_graph_get_node_count" (rid @-> returning (int))
  let rnode_graph_get_node = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rnode_graph_get_node" (rid @-> int @-> returning (int))
  let rnode_graph_set_node_title = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rnode_graph_set_node_title" (rid @-> int @-> string @-> returning (void))
  let rnode_graph_get_node_title = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rnode_graph_get_node_title" (rid @-> int @-> returning (string_opt))
  let rnode_graph_set_node_position = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rnode_graph_set_node_position" (rid @-> int @-> float @-> float @-> returning (void))
  let rnode_graph_get_node_position = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rnode_graph_get_node_position" (rid @-> int @-> ptr float @-> ptr float @-> returning (void))
  let rnode_graph_get_node_size = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rnode_graph_get_node_size" (rid @-> int @-> ptr float @-> ptr float @-> returning (void))
  let rnode_graph_set_node_color = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rnode_graph_set_node_color" (rid @-> int @-> float @-> float @-> float @-> returning (void))
  let rnode_graph_set_node_style = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rnode_graph_set_node_style" (rid @-> int @-> string @-> string @-> returning (Raven_common.Helpers.bool_typ))
  let rnode_graph_set_node_content = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rnode_graph_set_node_content" (rid @-> int @-> rid @-> returning (void))
  let rnode_graph_get_node_content = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rnode_graph_get_node_content" (rid @-> int @-> returning (rid))
  let rnode_graph_set_node_name = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rnode_graph_set_node_name" (rid @-> int @-> string @-> returning (void))
  let rnode_graph_get_node_name = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rnode_graph_get_node_name" (rid @-> int @-> returning (string_opt))
  let rnode_graph_find_node = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rnode_graph_find_node" (rid @-> string @-> returning (int))
  let rnode_graph_set_node_user_data = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rnode_graph_set_node_user_data" (rid @-> int @-> ptr void @-> returning (void))
  let rnode_graph_get_node_user_data = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rnode_graph_get_node_user_data" (rid @-> int @-> returning (ptr void))
  let rnode_graph_add_input = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rnode_graph_add_input" (rid @-> int @-> string @-> string_opt @-> returning (int))
  let rnode_graph_add_output = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rnode_graph_add_output" (rid @-> int @-> string @-> string_opt @-> returning (int))
  let rnode_graph_remove_pin = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rnode_graph_remove_pin" (rid @-> int @-> returning (void))
  let rnode_graph_get_pin_node = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rnode_graph_get_pin_node" (rid @-> int @-> returning (int))
  let rnode_graph_is_pin_output = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rnode_graph_is_pin_output" (rid @-> int @-> returning (Raven_common.Helpers.bool_typ))
  let rnode_graph_get_pin_label = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rnode_graph_get_pin_label" (rid @-> int @-> returning (string_opt))
  let rnode_graph_get_pin_type = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rnode_graph_get_pin_type" (rid @-> int @-> returning (string_opt))
  let rnode_graph_set_pin_name = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rnode_graph_set_pin_name" (rid @-> int @-> string @-> returning (void))
  let rnode_graph_find_pin = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rnode_graph_find_pin" (rid @-> int @-> string @-> returning (int))
  let rnode_graph_get_pin_position = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rnode_graph_get_pin_position" (rid @-> int @-> ptr float @-> ptr float @-> returning (void))
  let rnode_graph_get_input = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rnode_graph_get_input" (rid @-> int @-> int @-> returning (int))
  let rnode_graph_get_output = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rnode_graph_get_output" (rid @-> int @-> int @-> returning (int))
  let rnode_graph_set_type_color = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rnode_graph_set_type_color" (rid @-> string @-> float @-> float @-> float @-> returning (void))
  let rnode_graph_set_type_style = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rnode_graph_set_type_style" (rid @-> string @-> string @-> string @-> returning (Raven_common.Helpers.bool_typ))
  let rnode_graph_set_pin_style = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rnode_graph_set_pin_style" (rid @-> int @-> string @-> string @-> returning (Raven_common.Helpers.bool_typ))
  let rnode_graph_connect = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rnode_graph_connect" (rid @-> int @-> int @-> returning (int))
  let rnode_graph_disconnect = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rnode_graph_disconnect" (rid @-> int @-> returning (void))
  let rnode_graph_get_link_count = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rnode_graph_get_link_count" (rid @-> returning (int))
  let rnode_graph_get_link = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rnode_graph_get_link" (rid @-> int @-> returning (int))
  let rnode_graph_get_link_output = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rnode_graph_get_link_output" (rid @-> int @-> returning (int))
  let rnode_graph_get_link_input = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rnode_graph_get_link_input" (rid @-> int @-> returning (int))
  let rnode_graph_get_input_link = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rnode_graph_get_input_link" (rid @-> int @-> returning (int))
  let rnode_graph_add_group = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rnode_graph_add_group" (rid @-> string @-> float @-> float @-> float @-> float @-> returning (int))
  let rnode_graph_remove_group = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rnode_graph_remove_group" (rid @-> int @-> returning (void))
  let rnode_graph_get_group_count = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rnode_graph_get_group_count" (rid @-> returning (int))
  let rnode_graph_get_group = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rnode_graph_get_group" (rid @-> int @-> returning (int))
  let rnode_graph_set_group_title = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rnode_graph_set_group_title" (rid @-> int @-> string @-> returning (void))
  let rnode_graph_get_group_title = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rnode_graph_get_group_title" (rid @-> int @-> returning (string_opt))
  let rnode_graph_set_group_rect = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rnode_graph_set_group_rect" (rid @-> int @-> float @-> float @-> float @-> float @-> returning (void))
  let rnode_graph_get_group_rect = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rnode_graph_get_group_rect" (rid @-> int @-> ptr float @-> ptr float @-> ptr float @-> ptr float @-> returning (void))
  let rnode_graph_set_group_color = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rnode_graph_set_group_color" (rid @-> int @-> float @-> float @-> float @-> returning (void))
  let rnode_graph_is_group_selected = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rnode_graph_is_group_selected" (rid @-> int @-> returning (Raven_common.Helpers.bool_typ))
  let rnode_graph_get_group_at = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rnode_graph_get_group_at" (rid @-> float @-> float @-> returning (int))
  let rnode_graph_set_view = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rnode_graph_set_view" (rid @-> float @-> float @-> float @-> returning (void))
  let rnode_graph_get_view = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rnode_graph_get_view" (rid @-> ptr float @-> ptr float @-> ptr float @-> returning (void))
  let rnode_graph_to_canvas = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rnode_graph_to_canvas" (rid @-> float @-> float @-> ptr float @-> ptr float @-> returning (void))
  let rnode_graph_from_canvas = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rnode_graph_from_canvas" (rid @-> float @-> float @-> ptr float @-> ptr float @-> returning (void))
  let rnode_graph_frame_all = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rnode_graph_frame_all" (rid @-> returning (void))
  let rnode_graph_set_grid_visible = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rnode_graph_set_grid_visible" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rnode_graph_set_minimap = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rnode_graph_set_minimap" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rnode_graph_get_minimap = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rnode_graph_get_minimap" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rnode_graph_set_flow_visible = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rnode_graph_set_flow_visible" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rnode_graph_set_read_only = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rnode_graph_set_read_only" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rnode_graph_set_preset = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rnode_graph_set_preset" (rid @-> int @-> returning (void))
  let rnode_graph_get_preset = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rnode_graph_get_preset" (rid @-> returning (int))
  let rnode_graph_select_node = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rnode_graph_select_node" (rid @-> int @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rnode_graph_clear_selection = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rnode_graph_clear_selection" (rid @-> returning (void))
  let rnode_graph_is_node_selected = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rnode_graph_is_node_selected" (rid @-> int @-> returning (Raven_common.Helpers.bool_typ))
  let rnode_graph_get_selection_count = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rnode_graph_get_selection_count" (rid @-> returning (int))
  let rnode_graph_get_selected_node = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rnode_graph_get_selected_node" (rid @-> int @-> returning (int))
  let rnode_graph_set_connect_callback = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rnode_graph_set_connect_callback" (rid @-> r_node_graph_connect_callback @-> ptr void @-> returning (void))
  let rnode_graph_set_linked_callback = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rnode_graph_set_linked_callback" (rid @-> r_node_graph_item_callback @-> ptr void @-> returning (void))
  let rnode_graph_set_unlinked_callback = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rnode_graph_set_unlinked_callback" (rid @-> r_node_graph_item_callback @-> ptr void @-> returning (void))
  let rnode_graph_set_moved_callback = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rnode_graph_set_moved_callback" (rid @-> r_node_graph_item_callback @-> ptr void @-> returning (void))
  let rnode_graph_set_selection_callback = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rnode_graph_set_selection_callback" (rid @-> r_node_graph_item_callback @-> ptr void @-> returning (void))
  let rnode_graph_set_removed_callback = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rnode_graph_set_removed_callback" (rid @-> r_node_graph_item_callback @-> ptr void @-> returning (void))
  let rnode_graph_set_group_changed_callback = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rnode_graph_set_group_changed_callback" (rid @-> r_node_graph_item_callback @-> ptr void @-> returning (void))
  let rnode_graph_set_group_removed_callback = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rnode_graph_set_group_removed_callback" (rid @-> r_node_graph_item_callback @-> ptr void @-> returning (void))
  let rnode_graph_set_activated_callback = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rnode_graph_set_activated_callback" (rid @-> r_node_graph_item_callback @-> ptr void @-> returning (void))
  let rnode_graph_set_context_callback = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rnode_graph_set_context_callback" (rid @-> r_node_graph_context_callback @-> ptr void @-> returning (void))
  let rnode_graph_set_canvas_activated_callback = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rnode_graph_set_canvas_activated_callback" (rid @-> r_node_graph_point_callback @-> ptr void @-> returning (void))
  let rnode_graph_set_wire_dropped_callback = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rnode_graph_set_wire_dropped_callback" (rid @-> r_node_graph_point_callback @-> ptr void @-> returning (void))
  let rnode_graph_set_pin_clicked_callback = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rnode_graph_set_pin_clicked_callback" (rid @-> r_node_graph_point_callback @-> ptr void @-> returning (void))
  let rnode_graph_get_node_at = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rnode_graph_get_node_at" (rid @-> float @-> float @-> returning (int))
  let rnode_graph_get_pin_at = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rnode_graph_get_pin_at" (rid @-> float @-> float @-> returning (int))
  let rnode_graph_get_link_at = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rnode_graph_get_link_at" (rid @-> float @-> float @-> returning (int))
  let rnode_graph_set_pin_multiple = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rnode_graph_set_pin_multiple" (rid @-> int @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rnode_graph_set_node_active = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rnode_graph_set_node_active" (rid @-> int @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rnode_graph_set_node_active_color = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rnode_graph_set_node_active_color" (rid @-> int @-> float @-> float @-> float @-> returning (void))
  let rnode_graph_set_node_deletable = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rnode_graph_set_node_deletable" (rid @-> int @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rnode_graph_set_node_shown = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rnode_graph_set_node_shown" (rid @-> int @-> returning (void))
  let rnode_graph_set_link_shown = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rnode_graph_set_link_shown" (rid @-> int @-> returning (void))
  let rnode_graph_set_node_icon = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rnode_graph_set_node_icon" (rid @-> int @-> rid @-> returning (void))
  let rnode_graph_set_node_badge = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rnode_graph_set_node_badge" (rid @-> int @-> string_opt @-> returning (void))
  let rnode_graph_set_pin_tag = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rnode_graph_set_pin_tag" (rid @-> int @-> string_opt @-> returning (void))
  let rnode_graph_set_link_hidden = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rnode_graph_set_link_hidden" (rid @-> int @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rnode_graph_set_pin_emphasis = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rnode_graph_set_pin_emphasis" (rid @-> int @-> int @-> returning (void))
  let rnode_graph_get_tag_at = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rnode_graph_get_tag_at" (rid @-> float @-> float @-> returning (int))
  let rnode_graph_set_pin_tag_lit = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rnode_graph_set_pin_tag_lit" (rid @-> int @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rnode_graph_set_pin_label_width = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rnode_graph_set_pin_label_width" (rid @-> float @-> returning (void))
  let rnode_graph_get_pin_label_width = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rnode_graph_get_pin_label_width" (rid @-> returning (float))
  let rnode_graph_set_node_badge_color = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rnode_graph_set_node_badge_color" (rid @-> int @-> float @-> float @-> float @-> returning (void))
  let rblock_editor_create = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rblock_editor_create" (void @-> returning (rid))
  let rblock_editor_add_kind = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rblock_editor_add_kind" (rid @-> string @-> string @-> int @-> string @-> returning (int))
  let rblock_editor_set_category_color = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rblock_editor_set_category_color" (rid @-> string @-> float @-> float @-> float @-> returning (void))
  let rblock_editor_set_palette_visible = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rblock_editor_set_palette_visible" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rblock_editor_add_block = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rblock_editor_add_block" (rid @-> string @-> float @-> float @-> returning (int))
  let rblock_editor_remove_block = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rblock_editor_remove_block" (rid @-> int @-> returning (void))
  let rblock_editor_clear = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rblock_editor_clear" (rid @-> returning (void))
  let rblock_editor_attach = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rblock_editor_attach" (rid @-> int @-> int @-> int @-> int @-> returning (Raven_common.Helpers.bool_typ))
  let rblock_editor_detach = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rblock_editor_detach" (rid @-> int @-> float @-> float @-> returning (void))
  let rblock_editor_get_script_count = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rblock_editor_get_script_count" (rid @-> returning (int))
  let rblock_editor_get_script = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rblock_editor_get_script" (rid @-> int @-> returning (int))
  let rblock_editor_get_kind = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rblock_editor_get_kind" (rid @-> int @-> returning (string_opt))
  let rblock_editor_get_next = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rblock_editor_get_next" (rid @-> int @-> returning (int))
  let rblock_editor_get_mouth_count = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rblock_editor_get_mouth_count" (rid @-> int @-> returning (int))
  let rblock_editor_get_body = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rblock_editor_get_body" (rid @-> int @-> int @-> returning (int))
  let rblock_editor_get_slot_count = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rblock_editor_get_slot_count" (rid @-> int @-> returning (int))
  let rblock_editor_get_input = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rblock_editor_get_input" (rid @-> int @-> int @-> returning (int))
  let rblock_editor_get_value = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rblock_editor_get_value" (rid @-> int @-> int @-> returning (string_opt))
  let rblock_editor_set_value = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rblock_editor_set_value" (rid @-> int @-> int @-> string @-> returning (void))
  let rblock_editor_get_parent = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rblock_editor_get_parent" (rid @-> int @-> ptr int @-> ptr int @-> returning (int))
  let rblock_editor_get_position = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rblock_editor_get_position" (rid @-> int @-> ptr float @-> ptr float @-> returning (void))
  let rblock_editor_set_block_glow = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rblock_editor_set_block_glow" (rid @-> int @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rblock_editor_save = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rblock_editor_save" (rid @-> returning (string_opt))
  let rblock_editor_load = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rblock_editor_load" (rid @-> string @-> returning (int))
  let rblock_editor_set_changed_callback = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rblock_editor_set_changed_callback" (rid @-> r_block_editor_callback @-> ptr void @-> returning (void))
  let rblock_editor_set_clicked_callback = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rblock_editor_set_clicked_callback" (rid @-> r_block_editor_callback @-> ptr void @-> returning (void))
  let rblock_editor_set_context_callback = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rblock_editor_set_context_callback" (rid @-> r_block_editor_context_callback @-> ptr void @-> returning (void))
  let rblock_editor_set_slot_options = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rblock_editor_set_slot_options" (rid @-> string @-> int @-> string @-> returning (void))
  let rblock_editor_set_kind_visible = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rblock_editor_set_kind_visible" (rid @-> string @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rblock_editor_set_kind_label = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rblock_editor_set_kind_label" (rid @-> string @-> string @-> returning (Raven_common.Helpers.bool_typ))
  let rblock_editor_set_block_deletable = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rblock_editor_set_block_deletable" (rid @-> int @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rblock_editor_get_selection_count = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rblock_editor_get_selection_count" (rid @-> returning (int))
  let rblock_editor_get_selected = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rblock_editor_get_selected" (rid @-> int @-> returning (int))
  let rblock_editor_select = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rblock_editor_select" (rid @-> int @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rblock_editor_get_view = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rblock_editor_get_view" (rid @-> ptr float @-> ptr float @-> ptr float @-> returning (void))
  let rblock_editor_set_view = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rblock_editor_set_view" (rid @-> float @-> float @-> float @-> returning (void))
  let rdiff_unified = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rdiff_unified" (string_opt @-> string_opt @-> string_opt @-> string_opt @-> int @-> Raven_common.Helpers.bits_typ @-> ptr size_t @-> returning (ptr char))
  let rdiff_count_changes = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rdiff_count_changes" (string @-> string @-> Raven_common.Helpers.bits_typ @-> returning (int))
  let rdiff_view_create = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rdiff_view_create" (void @-> returning (rid))
  let rdiff_view_set_texts = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rdiff_view_set_texts" (rid @-> string_opt @-> string_opt @-> returning (void))
  let rdiff_view_set_names = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rdiff_view_set_names" (rid @-> string_opt @-> string_opt @-> returning (void))
  let rdiff_view_load_files = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rdiff_view_load_files" (rid @-> string @-> string @-> returning (Raven_common.Helpers.bool_typ))
  let rdiff_view_set_patch = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rdiff_view_set_patch" (rid @-> string @-> returning (Raven_common.Helpers.bool_typ))
  let rdiff_view_set_mode = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rdiff_view_set_mode" (rid @-> int @-> returning (void))
  let rdiff_view_get_mode = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rdiff_view_get_mode" (rid @-> returning (int))
  let rdiff_view_set_context = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rdiff_view_set_context" (rid @-> int @-> returning (void))
  let rdiff_view_get_context = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rdiff_view_get_context" (rid @-> returning (int))
  let rdiff_view_set_flags = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rdiff_view_set_flags" (rid @-> Raven_common.Helpers.bits_typ @-> returning (void))
  let rdiff_view_get_flags = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rdiff_view_get_flags" (rid @-> returning (Raven_common.Helpers.bits_typ))
  let rdiff_view_set_word_diff = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rdiff_view_set_word_diff" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rdiff_view_set_line_numbers = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rdiff_view_set_line_numbers" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rdiff_view_set_language = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rdiff_view_set_language" (rid @-> string_opt @-> returning (void))
  let rdiff_view_get_change_count = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rdiff_view_get_change_count" (rid @-> returning (int))
  let rdiff_view_get_change = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rdiff_view_get_change" (rid @-> int @-> ptr int @-> ptr int @-> ptr int @-> ptr int @-> returning (Raven_common.Helpers.bool_typ))
  let rdiff_view_go_to_change = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rdiff_view_go_to_change" (rid @-> int @-> returning (void))
  let rdiff_view_get_current_change = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rdiff_view_get_current_change" (rid @-> returning (int))
  let rdiff_view_next_change = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rdiff_view_next_change" (rid @-> returning (int))
  let rdiff_view_prev_change = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rdiff_view_prev_change" (rid @-> returning (int))
  let rdiff_view_get_row_count = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rdiff_view_get_row_count" (rid @-> returning (int))
  let rdiff_view_get_row = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rdiff_view_get_row" (rid @-> int @-> ptr int @-> ptr int @-> returning (int))
  let rdiff_view_get_row_text = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rdiff_view_get_row_text" (rid @-> int @-> int @-> returning (string_opt))
  let rdiff_view_expand = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rdiff_view_expand" (rid @-> int @-> returning (Raven_common.Helpers.bool_typ))
  let rdiff_view_get_first_visible_row = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rdiff_view_get_first_visible_row" (rid @-> returning (int))
  let rdiff_view_scroll_to_row = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rdiff_view_scroll_to_row" (rid @-> int @-> returning (void))
  let rdiff_view_add_annotation = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rdiff_view_add_annotation" (rid @-> int @-> int @-> string @-> returning (void))
  let rdiff_view_clear_annotations = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rdiff_view_clear_annotations" (rid @-> returning (void))
  let rdiff_view_get_selected_text = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rdiff_view_get_selected_text" (rid @-> returning (string_opt))
  let rdiff_view_set_line_clicked_callback = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rdiff_view_set_line_clicked_callback" (rid @-> r_diff_view_line_callback @-> ptr void @-> returning (void))
  let rmermaid_view_create = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rmermaid_view_create" (string @-> returning (rid))
  let rmermaid_view_set_source = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rmermaid_view_set_source" (rid @-> string_opt @-> returning (void))
  let rmermaid_view_get_source = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rmermaid_view_get_source" (rid @-> returning (string_opt))
  let rmermaid_view_load_file = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rmermaid_view_load_file" (rid @-> string @-> returning (Raven_common.Helpers.bool_typ))
  let rmermaid_view_get_kind = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rmermaid_view_get_kind" (rid @-> returning (int))
  let rmermaid_view_get_error_line = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rmermaid_view_get_error_line" (rid @-> returning (int))
  let rmermaid_view_get_error = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rmermaid_view_get_error" (rid @-> returning (string_opt))
  let rmermaid_view_get_summary = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rmermaid_view_get_summary" (rid @-> returning (string_opt))
  let rmermaid_view_get_node_count = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rmermaid_view_get_node_count" (rid @-> returning (int))
  let rmermaid_view_get_node = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rmermaid_view_get_node" (rid @-> int @-> ptr (ptr char) @-> ptr (ptr char) @-> ptr float @-> ptr float @-> ptr float @-> ptr float @-> returning (Raven_common.Helpers.bool_typ))
  let rmermaid_view_get_edge_count = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rmermaid_view_get_edge_count" (rid @-> returning (int))
  let rmermaid_view_get_edge = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rmermaid_view_get_edge" (rid @-> int @-> ptr int @-> ptr int @-> ptr (ptr char) @-> returning (int))
  let rmermaid_view_get_diagram_size = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rmermaid_view_get_diagram_size" (rid @-> ptr float @-> ptr float @-> returning (void))
  let rmermaid_view_set_fit = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rmermaid_view_set_fit" (rid @-> int @-> returning (void))
  let rmermaid_view_get_fit = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rmermaid_view_get_fit" (rid @-> returning (int))
  let rmermaid_view_set_zoom = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rmermaid_view_set_zoom" (rid @-> float @-> returning (void))
  let rmermaid_view_get_zoom = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rmermaid_view_get_zoom" (rid @-> returning (float))
  let rmermaid_view_get_scale = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rmermaid_view_get_scale" (rid @-> returning (float))
  let rmermaid_view_save_png = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rmermaid_view_save_png" (rid @-> string @-> returning (Raven_common.Helpers.bool_typ))
  let rmermaid_view_save_svg = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rmermaid_view_save_svg" (rid @-> string @-> returning (Raven_common.Helpers.bool_typ))
  let rmermaid_view_to_svg = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rmermaid_view_to_svg" (rid @-> ptr size_t @-> returning (ptr char))
  let rmermaid_check = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rmermaid_check" (string @-> ptr int @-> returning (int))
  let rmermaid_check_message = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true "Rmermaid_check_message" (string @-> ptr size_t @-> returning (ptr char))
end

include Raw

let rcolor_picker_set_color picker ~r ~g ~b ~a =
  Raw.rcolor_picker_set_color picker r g b a

let rcolor_picker_get_color picker =
  let r_out = allocate float (0.0) in
  let g_out = allocate float (0.0) in
  let b_out = allocate float (0.0) in
  let a_out = allocate float (0.0) in
  Raw.rcolor_picker_get_color picker r_out g_out b_out a_out;
  (!@r_out, !@g_out, !@b_out, !@a_out)

let rcolor_picker_set_hsv picker ~hue ~saturation ~value =
  Raw.rcolor_picker_set_hsv picker hue saturation value

let rcolor_picker_get_hsv picker =
  let hue_out = allocate float (0.0) in
  let saturation_out = allocate float (0.0) in
  let value_out = allocate float (0.0) in
  Raw.rcolor_picker_get_hsv picker hue_out saturation_out value_out;
  (!@hue_out, !@saturation_out, !@value_out)

let rcolor_picker_get_hex picker =
  let result = Raw.rcolor_picker_get_hex picker in
  Raven_common.Helpers.text_of_opt result

let rcolor_picker_set_previous_color picker ~r ~g ~b ~a =
  Raw.rcolor_picker_set_previous_color picker r g b a

let rcolor_picker_add_swatch picker ~r ~g ~b ~a =
  Raw.rcolor_picker_add_swatch picker r g b a

let rcolor_rgb_to_hsv ~r ~g ~b =
  let hue_out = allocate float (0.0) in
  let saturation_out = allocate float (0.0) in
  let value_out = allocate float (0.0) in
  Raw.rcolor_rgb_to_hsv r g b hue_out saturation_out value_out;
  (!@hue_out, !@saturation_out, !@value_out)

let rcolor_hsv_to_rgb ~hue ~saturation ~value =
  let r_out = allocate float (0.0) in
  let g_out = allocate float (0.0) in
  let b_out = allocate float (0.0) in
  Raw.rcolor_hsv_to_rgb hue saturation value r_out g_out b_out;
  (!@r_out, !@g_out, !@b_out)

let rtimeline_set_view timeline ~start ~end_ =
  Raw.rtimeline_set_view timeline start end_

let rtimeline_get_view timeline =
  let start_out = allocate double (0.0) in
  let end__out = allocate double (0.0) in
  Raw.rtimeline_get_view timeline start_out end__out;
  (!@start_out, !@end__out)

let rtimeline_get_track_name timeline track =
  let result = Raw.rtimeline_get_track_name timeline track in
  Raven_common.Helpers.text_of_opt result

let rtimeline_set_track_color timeline track ~r ~g ~b =
  Raw.rtimeline_set_track_color timeline track r g b

let rtimeline_set_track_style timeline track ~property ~value =
  Raw.rtimeline_set_track_style timeline track property value

let rtimeline_add_clip timeline track ~start ~length label =
  Raw.rtimeline_add_clip timeline track start length label

let rtimeline_set_item timeline ~item ~track ~start ~length =
  Raw.rtimeline_set_item timeline item track start length

let rtimeline_get_item_label timeline item =
  let result = Raw.rtimeline_get_item_label timeline item in
  Raven_common.Helpers.text_of_opt result

let rtimeline_set_item_color timeline item ~r ~g ~b =
  Raw.rtimeline_set_item_color timeline item r g b

let rtimeline_set_item_style timeline item ~property ~value =
  Raw.rtimeline_set_item_style timeline item property value

let rnode_graph_add_node graph title ~x ~y =
  Raw.rnode_graph_add_node graph title x y

let rnode_graph_get_node_title graph node =
  let result = Raw.rnode_graph_get_node_title graph node in
  Raven_common.Helpers.text_of_opt result

let rnode_graph_set_node_position graph node ~x ~y =
  Raw.rnode_graph_set_node_position graph node x y

let rnode_graph_get_node_position graph node =
  let x_out = allocate float (0.0) in
  let y_out = allocate float (0.0) in
  Raw.rnode_graph_get_node_position graph node x_out y_out;
  (!@x_out, !@y_out)

let rnode_graph_get_node_size graph node =
  let width_out = allocate float (0.0) in
  let height_out = allocate float (0.0) in
  Raw.rnode_graph_get_node_size graph node width_out height_out;
  (!@width_out, !@height_out)

let rnode_graph_set_node_color graph node ~r ~g ~b =
  Raw.rnode_graph_set_node_color graph node r g b

let rnode_graph_set_node_style graph node ~property ~value =
  Raw.rnode_graph_set_node_style graph node property value

let rnode_graph_get_node_name graph node =
  let result = Raw.rnode_graph_get_node_name graph node in
  Raven_common.Helpers.text_of_opt result

let rnode_graph_get_pin_label graph pin =
  let result = Raw.rnode_graph_get_pin_label graph pin in
  Raven_common.Helpers.text_of_opt result

let rnode_graph_get_pin_type graph pin =
  let result = Raw.rnode_graph_get_pin_type graph pin in
  Raven_common.Helpers.text_of_opt result

let rnode_graph_get_pin_position graph pin =
  let x_out = allocate float (0.0) in
  let y_out = allocate float (0.0) in
  Raw.rnode_graph_get_pin_position graph pin x_out y_out;
  (!@x_out, !@y_out)

let rnode_graph_get_input graph ~node ~index =
  Raw.rnode_graph_get_input graph node index

let rnode_graph_get_output graph ~node ~index =
  Raw.rnode_graph_get_output graph node index

let rnode_graph_set_type_color graph type_ ~r ~g ~b =
  Raw.rnode_graph_set_type_color graph type_ r g b

let rnode_graph_set_type_style graph ~type_ ~property ~value =
  Raw.rnode_graph_set_type_style graph type_ property value

let rnode_graph_set_pin_style graph pin ~property ~value =
  Raw.rnode_graph_set_pin_style graph pin property value

let rnode_graph_connect graph ~output_pin ~input_pin =
  Raw.rnode_graph_connect graph output_pin input_pin

let rnode_graph_add_group graph title ~x ~y ~width ~height =
  Raw.rnode_graph_add_group graph title x y width height

let rnode_graph_get_group_title graph group =
  let result = Raw.rnode_graph_get_group_title graph group in
  Raven_common.Helpers.text_of_opt result

let rnode_graph_set_group_rect graph group ~x ~y ~width ~height =
  Raw.rnode_graph_set_group_rect graph group x y width height

let rnode_graph_get_group_rect graph group =
  let x_out = allocate float (0.0) in
  let y_out = allocate float (0.0) in
  let width_out = allocate float (0.0) in
  let height_out = allocate float (0.0) in
  Raw.rnode_graph_get_group_rect graph group x_out y_out width_out height_out;
  (!@x_out, !@y_out, !@width_out, !@height_out)

let rnode_graph_set_group_color graph group ~r ~g ~b =
  Raw.rnode_graph_set_group_color graph group r g b

let rnode_graph_get_group_at graph ~x ~y =
  Raw.rnode_graph_get_group_at graph x y

let rnode_graph_set_view graph ~center_x ~center_y ~zoom =
  Raw.rnode_graph_set_view graph center_x center_y zoom

let rnode_graph_get_view graph =
  let center_x_out = allocate float (0.0) in
  let center_y_out = allocate float (0.0) in
  let zoom_out = allocate float (0.0) in
  Raw.rnode_graph_get_view graph center_x_out center_y_out zoom_out;
  (!@center_x_out, !@center_y_out, !@zoom_out)

let rnode_graph_to_canvas graph ~x ~y =
  let canvas_x_out = allocate float (0.0) in
  let canvas_y_out = allocate float (0.0) in
  Raw.rnode_graph_to_canvas graph x y canvas_x_out canvas_y_out;
  (!@canvas_x_out, !@canvas_y_out)

let rnode_graph_from_canvas graph ~canvas_x ~canvas_y =
  let x_out = allocate float (0.0) in
  let y_out = allocate float (0.0) in
  Raw.rnode_graph_from_canvas graph canvas_x canvas_y x_out y_out;
  (!@x_out, !@y_out)

let rnode_graph_get_node_at graph ~x ~y =
  Raw.rnode_graph_get_node_at graph x y

let rnode_graph_get_pin_at graph ~x ~y =
  Raw.rnode_graph_get_pin_at graph x y

let rnode_graph_get_link_at graph ~x ~y =
  Raw.rnode_graph_get_link_at graph x y

let rnode_graph_set_node_active_color graph node ~r ~g ~b =
  Raw.rnode_graph_set_node_active_color graph node r g b

let rnode_graph_set_pin_emphasis graph ~pin ~emphasis =
  Raw.rnode_graph_set_pin_emphasis graph pin emphasis

let rnode_graph_get_tag_at graph ~x ~y =
  Raw.rnode_graph_get_tag_at graph x y

let rnode_graph_set_node_badge_color graph node ~r ~g ~b =
  Raw.rnode_graph_set_node_badge_color graph node r g b

let rblock_editor_add_kind editor ~name ~label shape category =
  Raw.rblock_editor_add_kind editor name label shape category

let rblock_editor_set_category_color editor category ~r ~g ~b =
  Raw.rblock_editor_set_category_color editor category r g b

let rblock_editor_add_block editor kind ~x ~y =
  Raw.rblock_editor_add_block editor kind x y

let rblock_editor_attach editor ~block ~target ~place ~index =
  Raw.rblock_editor_attach editor block target place index

let rblock_editor_detach editor block ~x ~y =
  Raw.rblock_editor_detach editor block x y

let rblock_editor_get_body editor ~block ~mouth =
  Raw.rblock_editor_get_body editor block mouth

let rblock_editor_get_input editor ~block ~slot =
  Raw.rblock_editor_get_input editor block slot

let rblock_editor_get_value editor ~block ~slot =
  Raw.rblock_editor_get_value editor block slot

let rblock_editor_set_value editor ~block ~slot value =
  Raw.rblock_editor_set_value editor block slot value

let rblock_editor_get_parent editor block =
  let place_out = allocate int (0) in
  let index_out = allocate int (0) in
  let result = Raw.rblock_editor_get_parent editor block place_out index_out in
  (result, !@place_out, !@index_out)

let rblock_editor_get_position editor block =
  let x_out = allocate float (0.0) in
  let y_out = allocate float (0.0) in
  Raw.rblock_editor_get_position editor block x_out y_out;
  (!@x_out, !@y_out)

let rblock_editor_save editor =
  let result = Raw.rblock_editor_save editor in
  Raven_common.Helpers.text_of_opt result

let rblock_editor_set_kind_label editor ~kind ~label =
  Raw.rblock_editor_set_kind_label editor kind label

let rblock_editor_get_view editor =
  let x_out = allocate float (0.0) in
  let y_out = allocate float (0.0) in
  let zoom_out = allocate float (0.0) in
  Raw.rblock_editor_get_view editor x_out y_out zoom_out;
  (!@x_out, !@y_out, !@zoom_out)

let rblock_editor_set_view editor ~x ~y ~zoom =
  Raw.rblock_editor_set_view editor x y zoom

let rdiff_unified ~left ~right ~left_name ~right_name ~context ~flags =
  let size_out = allocate size_t (Unsigned.Size_t.of_int 0) in
  let result = Raw.rdiff_unified left right left_name right_name context flags size_out in
  (result, !@size_out)

let rdiff_count_changes ~left ~right flags =
  Raw.rdiff_count_changes left right flags

let rdiff_view_set_texts diff_view ~left ~right =
  Raw.rdiff_view_set_texts diff_view left right

let rdiff_view_set_names diff_view ~left_name ~right_name =
  Raw.rdiff_view_set_names diff_view left_name right_name

let rdiff_view_load_files diff_view ~left_path ~right_path =
  Raw.rdiff_view_load_files diff_view left_path right_path

let rdiff_view_get_change diff_view change =
  let left_line_out = allocate int (0) in
  let left_count_out = allocate int (0) in
  let right_line_out = allocate int (0) in
  let right_count_out = allocate int (0) in
  let result = Raw.rdiff_view_get_change diff_view change left_line_out left_count_out right_line_out right_count_out in
  (result, !@left_line_out, !@left_count_out, !@right_line_out, !@right_count_out)

let rdiff_view_get_row diff_view row =
  let left_line_out = allocate int (0) in
  let right_line_out = allocate int (0) in
  let result = Raw.rdiff_view_get_row diff_view row left_line_out right_line_out in
  (result, !@left_line_out, !@right_line_out)

let rdiff_view_get_row_text diff_view ~row ~side =
  let result = Raw.rdiff_view_get_row_text diff_view row side in
  Raven_common.Helpers.text_of_opt result

let rdiff_view_add_annotation diff_view ~side ~line text =
  Raw.rdiff_view_add_annotation diff_view side line text

let rdiff_view_get_selected_text diff_view =
  let result = Raw.rdiff_view_get_selected_text diff_view in
  Raven_common.Helpers.text_of_opt result

let rmermaid_view_get_source view =
  let result = Raw.rmermaid_view_get_source view in
  Raven_common.Helpers.text_of_opt result

let rmermaid_view_get_error view =
  let result = Raw.rmermaid_view_get_error view in
  Raven_common.Helpers.text_of_opt result

let rmermaid_view_get_summary view =
  let result = Raw.rmermaid_view_get_summary view in
  Raven_common.Helpers.text_of_opt result

let rmermaid_view_get_node view index =
  let id_out = allocate (ptr char) (from_voidp char null) in
  let label_out = allocate (ptr char) (from_voidp char null) in
  let x_out = allocate float (0.0) in
  let y_out = allocate float (0.0) in
  let width_out = allocate float (0.0) in
  let height_out = allocate float (0.0) in
  let result = Raw.rmermaid_view_get_node view index id_out label_out x_out y_out width_out height_out in
  (result, (match !@id_out with pointer when is_null pointer -> None | pointer -> Some (Raven_common.Helpers.text pointer)), (match !@label_out with pointer when is_null pointer -> None | pointer -> Some (Raven_common.Helpers.text pointer)), !@x_out, !@y_out, !@width_out, !@height_out)

let rmermaid_view_get_edge view index =
  let from_out = allocate int (0) in
  let to__out = allocate int (0) in
  let label_out = allocate (ptr char) (from_voidp char null) in
  let result = Raw.rmermaid_view_get_edge view index from_out to__out label_out in
  (result, !@from_out, !@to__out, (match !@label_out with pointer when is_null pointer -> None | pointer -> Some (Raven_common.Helpers.text pointer)))

let rmermaid_view_get_diagram_size view =
  let width_out = allocate float (0.0) in
  let height_out = allocate float (0.0) in
  Raw.rmermaid_view_get_diagram_size view width_out height_out;
  (!@width_out, !@height_out)

let rmermaid_view_to_svg view =
  let size_out = allocate size_t (Unsigned.Size_t.of_int 0) in
  let result = Raw.rmermaid_view_to_svg view size_out in
  (result, !@size_out)

let rmermaid_check source =
  let error_line_out = allocate int (0) in
  let result = Raw.rmermaid_check source error_line_out in
  (result, !@error_line_out)

let rmermaid_check_message source =
  let size_out = allocate size_t (Unsigned.Size_t.of_int 0) in
  let result = Raw.rmermaid_check_message source size_out in
  (result, !@size_out)
