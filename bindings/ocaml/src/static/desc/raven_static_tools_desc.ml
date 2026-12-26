(* Generated from the C headers by tools/bindgen (Raven 0.3): do not edit. *)
[@@@warning "-33"]

open Ctypes
open Raven_common.Types

module Chunk1 (F : Ctypes.FOREIGN) = struct
  open F
  let rcolor_picker_create = foreign "Rcolor_picker_create" (void @-> returning (rid))
  let rcolor_picker_set_color = foreign "Rcolor_picker_set_color" (rid @-> float @-> float @-> float @-> float @-> returning (void))
  let rcolor_picker_get_color = foreign "Rcolor_picker_get_color" (rid @-> ptr float @-> ptr float @-> ptr float @-> ptr float @-> returning (void))
  let rcolor_picker_set_hsv = foreign "Rcolor_picker_set_hsv" (rid @-> float @-> float @-> float @-> returning (void))
  let rcolor_picker_get_hsv = foreign "Rcolor_picker_get_hsv" (rid @-> ptr float @-> ptr float @-> ptr float @-> returning (void))
  let rcolor_picker_set_hex = foreign "Rcolor_picker_set_hex" (rid @-> string @-> returning (Raven_common.Helpers.bool_typ))
  let rcolor_picker_get_hex = foreign "Rcolor_picker_get_hex" (rid @-> returning (string_opt))
  let rcolor_picker_set_alpha_enabled = foreign "Rcolor_picker_set_alpha_enabled" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rcolor_picker_set_previous_color = foreign "Rcolor_picker_set_previous_color" (rid @-> float @-> float @-> float @-> float @-> returning (void))
  let rcolor_picker_add_swatch = foreign "Rcolor_picker_add_swatch" (rid @-> float @-> float @-> float @-> float @-> returning (void))
  let rcolor_picker_clear_swatches = foreign "Rcolor_picker_clear_swatches" (rid @-> returning (void))
  let rcolor_picker_get_swatch_count = foreign "Rcolor_picker_get_swatch_count" (rid @-> returning (int))
  let rcolor_picker_set_popup = foreign "Rcolor_picker_set_popup" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rcolor_picker_set_compact = foreign "Rcolor_picker_set_compact" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rcolor_picker_set_changed_callback = foreign "Rcolor_picker_set_changed_callback" (rid @-> r_color_changed_callback @-> ptr void @-> returning (void))
  let rcolor_rgb_to_hsv = foreign "Rcolor_rgb_to_hsv" (float @-> float @-> float @-> ptr float @-> ptr float @-> ptr float @-> returning (void))
end

module Chunk2 (F : Ctypes.FOREIGN) = struct
  open F
  let rcolor_hsv_to_rgb = foreign "Rcolor_hsv_to_rgb" (float @-> float @-> float @-> ptr float @-> ptr float @-> ptr float @-> returning (void))
  let rtimeline_create = foreign "Rtimeline_create" (void @-> returning (rid))
  let rtimeline_set_duration = foreign "Rtimeline_set_duration" (rid @-> double @-> returning (void))
  let rtimeline_get_duration = foreign "Rtimeline_get_duration" (rid @-> returning (double))
  let rtimeline_set_time = foreign "Rtimeline_set_time" (rid @-> double @-> returning (void))
  let rtimeline_get_time = foreign "Rtimeline_get_time" (rid @-> returning (double))
  let rtimeline_set_frame_rate = foreign "Rtimeline_set_frame_rate" (rid @-> double @-> returning (void))
  let rtimeline_get_frame_rate = foreign "Rtimeline_get_frame_rate" (rid @-> returning (double))
  let rtimeline_set_snapping = foreign "Rtimeline_set_snapping" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rtimeline_set_view = foreign "Rtimeline_set_view" (rid @-> double @-> double @-> returning (void))
  let rtimeline_get_view = foreign "Rtimeline_get_view" (rid @-> ptr double @-> ptr double @-> returning (void))
  let rtimeline_set_playing = foreign "Rtimeline_set_playing" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rtimeline_is_playing = foreign "Rtimeline_is_playing" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rtimeline_set_loop = foreign "Rtimeline_set_loop" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rtimeline_set_header_width = foreign "Rtimeline_set_header_width" (rid @-> float @-> returning (void))
  let rtimeline_get_header_width = foreign "Rtimeline_get_header_width" (rid @-> returning (float))
end

module Chunk3 (F : Ctypes.FOREIGN) = struct
  open F
  let rtimeline_set_ruler_height = foreign "Rtimeline_set_ruler_height" (rid @-> float @-> returning (void))
  let rtimeline_get_ruler_height = foreign "Rtimeline_get_ruler_height" (rid @-> returning (float))
  let rtimeline_set_default_track_height = foreign "Rtimeline_set_default_track_height" (rid @-> float @-> returning (void))
  let rtimeline_get_default_track_height = foreign "Rtimeline_get_default_track_height" (rid @-> returning (float))
  let rtimeline_add_track = foreign "Rtimeline_add_track" (rid @-> string @-> returning (int))
  let rtimeline_remove_track = foreign "Rtimeline_remove_track" (rid @-> int @-> returning (void))
  let rtimeline_get_track_count = foreign "Rtimeline_get_track_count" (rid @-> returning (int))
  let rtimeline_get_track = foreign "Rtimeline_get_track" (rid @-> int @-> returning (int))
  let rtimeline_set_track_name = foreign "Rtimeline_set_track_name" (rid @-> int @-> string @-> returning (void))
  let rtimeline_get_track_name = foreign "Rtimeline_get_track_name" (rid @-> int @-> returning (string_opt))
  let rtimeline_set_track_color = foreign "Rtimeline_set_track_color" (rid @-> int @-> float @-> float @-> float @-> returning (void))
  let rtimeline_set_track_height = foreign "Rtimeline_set_track_height" (rid @-> int @-> float @-> returning (void))
  let rtimeline_set_track_locked = foreign "Rtimeline_set_track_locked" (rid @-> int @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rtimeline_set_track_muted = foreign "Rtimeline_set_track_muted" (rid @-> int @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rtimeline_set_track_style = foreign "Rtimeline_set_track_style" (rid @-> int @-> string @-> string @-> returning (Raven_common.Helpers.bool_typ))
  let rtimeline_is_track_muted = foreign "Rtimeline_is_track_muted" (rid @-> int @-> returning (Raven_common.Helpers.bool_typ))
end

module Chunk4 (F : Ctypes.FOREIGN) = struct
  open F
  let rtimeline_add_clip = foreign "Rtimeline_add_clip" (rid @-> int @-> double @-> double @-> string @-> returning (int))
  let rtimeline_add_key = foreign "Rtimeline_add_key" (rid @-> int @-> double @-> returning (int))
  let rtimeline_add_marker = foreign "Rtimeline_add_marker" (rid @-> double @-> string @-> returning (int))
  let rtimeline_remove_item = foreign "Rtimeline_remove_item" (rid @-> int @-> returning (void))
  let rtimeline_clear = foreign "Rtimeline_clear" (rid @-> returning (void))
  let rtimeline_get_item_type = foreign "Rtimeline_get_item_type" (rid @-> int @-> returning (int))
  let rtimeline_get_item_track = foreign "Rtimeline_get_item_track" (rid @-> int @-> returning (int))
  let rtimeline_get_item_start = foreign "Rtimeline_get_item_start" (rid @-> int @-> returning (double))
  let rtimeline_get_item_length = foreign "Rtimeline_get_item_length" (rid @-> int @-> returning (double))
  let rtimeline_set_item = foreign "Rtimeline_set_item" (rid @-> int @-> int @-> double @-> double @-> returning (void))
  let rtimeline_set_item_label = foreign "Rtimeline_set_item_label" (rid @-> int @-> string @-> returning (void))
  let rtimeline_get_item_label = foreign "Rtimeline_get_item_label" (rid @-> int @-> returning (string_opt))
  let rtimeline_set_item_color = foreign "Rtimeline_set_item_color" (rid @-> int @-> float @-> float @-> float @-> returning (void))
  let rtimeline_set_item_style = foreign "Rtimeline_set_item_style" (rid @-> int @-> string @-> string @-> returning (Raven_common.Helpers.bool_typ))
  let rtimeline_set_preset = foreign "Rtimeline_set_preset" (rid @-> int @-> returning (void))
  let rtimeline_get_preset = foreign "Rtimeline_get_preset" (rid @-> returning (int))
end

module Chunk5 (F : Ctypes.FOREIGN) = struct
  open F
  let rtimeline_get_item_count = foreign "Rtimeline_get_item_count" (rid @-> returning (int))
  let rtimeline_get_item = foreign "Rtimeline_get_item" (rid @-> int @-> returning (int))
  let rtimeline_select = foreign "Rtimeline_select" (rid @-> int @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rtimeline_clear_selection = foreign "Rtimeline_clear_selection" (rid @-> returning (void))
  let rtimeline_is_selected = foreign "Rtimeline_is_selected" (rid @-> int @-> returning (Raven_common.Helpers.bool_typ))
  let rtimeline_get_selection_count = foreign "Rtimeline_get_selection_count" (rid @-> returning (int))
  let rtimeline_get_selected = foreign "Rtimeline_get_selected" (rid @-> int @-> returning (int))
  let rtimeline_set_time_callback = foreign "Rtimeline_set_time_callback" (rid @-> r_timeline_time_callback @-> ptr void @-> returning (void))
  let rtimeline_set_changed_callback = foreign "Rtimeline_set_changed_callback" (rid @-> r_timeline_item_callback @-> ptr void @-> returning (void))
  let rtimeline_set_selection_callback = foreign "Rtimeline_set_selection_callback" (rid @-> r_timeline_item_callback @-> ptr void @-> returning (void))
  let rtimeline_set_activated_callback = foreign "Rtimeline_set_activated_callback" (rid @-> r_timeline_item_callback @-> ptr void @-> returning (void))
  let rtimeline_set_removed_callback = foreign "Rtimeline_set_removed_callback" (rid @-> r_timeline_item_callback @-> ptr void @-> returning (void))
  let rnode_graph_create = foreign "Rnode_graph_create" (void @-> returning (rid))
  let rnode_graph_add_node = foreign "Rnode_graph_add_node" (rid @-> string @-> float @-> float @-> returning (int))
  let rnode_graph_remove_node = foreign "Rnode_graph_remove_node" (rid @-> int @-> returning (void))
  let rnode_graph_clear = foreign "Rnode_graph_clear" (rid @-> returning (void))
end

module Chunk6 (F : Ctypes.FOREIGN) = struct
  open F
  let rnode_graph_get_node_count = foreign "Rnode_graph_get_node_count" (rid @-> returning (int))
  let rnode_graph_get_node = foreign "Rnode_graph_get_node" (rid @-> int @-> returning (int))
  let rnode_graph_set_node_title = foreign "Rnode_graph_set_node_title" (rid @-> int @-> string @-> returning (void))
  let rnode_graph_get_node_title = foreign "Rnode_graph_get_node_title" (rid @-> int @-> returning (string_opt))
  let rnode_graph_set_node_position = foreign "Rnode_graph_set_node_position" (rid @-> int @-> float @-> float @-> returning (void))
  let rnode_graph_get_node_position = foreign "Rnode_graph_get_node_position" (rid @-> int @-> ptr float @-> ptr float @-> returning (void))
  let rnode_graph_get_node_size = foreign "Rnode_graph_get_node_size" (rid @-> int @-> ptr float @-> ptr float @-> returning (void))
  let rnode_graph_set_node_color = foreign "Rnode_graph_set_node_color" (rid @-> int @-> float @-> float @-> float @-> returning (void))
  let rnode_graph_set_node_style = foreign "Rnode_graph_set_node_style" (rid @-> int @-> string @-> string @-> returning (Raven_common.Helpers.bool_typ))
  let rnode_graph_set_node_content = foreign "Rnode_graph_set_node_content" (rid @-> int @-> rid @-> returning (void))
  let rnode_graph_get_node_content = foreign "Rnode_graph_get_node_content" (rid @-> int @-> returning (rid))
  let rnode_graph_set_node_name = foreign "Rnode_graph_set_node_name" (rid @-> int @-> string @-> returning (void))
  let rnode_graph_get_node_name = foreign "Rnode_graph_get_node_name" (rid @-> int @-> returning (string_opt))
  let rnode_graph_find_node = foreign "Rnode_graph_find_node" (rid @-> string @-> returning (int))
  let rnode_graph_set_node_user_data = foreign "Rnode_graph_set_node_user_data" (rid @-> int @-> ptr void @-> returning (void))
  let rnode_graph_get_node_user_data = foreign "Rnode_graph_get_node_user_data" (rid @-> int @-> returning (ptr void))
end

module Chunk7 (F : Ctypes.FOREIGN) = struct
  open F
  let rnode_graph_add_input = foreign "Rnode_graph_add_input" (rid @-> int @-> string @-> string_opt @-> returning (int))
  let rnode_graph_add_output = foreign "Rnode_graph_add_output" (rid @-> int @-> string @-> string_opt @-> returning (int))
  let rnode_graph_remove_pin = foreign "Rnode_graph_remove_pin" (rid @-> int @-> returning (void))
  let rnode_graph_get_pin_node = foreign "Rnode_graph_get_pin_node" (rid @-> int @-> returning (int))
  let rnode_graph_is_pin_output = foreign "Rnode_graph_is_pin_output" (rid @-> int @-> returning (Raven_common.Helpers.bool_typ))
  let rnode_graph_get_pin_label = foreign "Rnode_graph_get_pin_label" (rid @-> int @-> returning (string_opt))
  let rnode_graph_get_pin_type = foreign "Rnode_graph_get_pin_type" (rid @-> int @-> returning (string_opt))
  let rnode_graph_set_pin_name = foreign "Rnode_graph_set_pin_name" (rid @-> int @-> string @-> returning (void))
  let rnode_graph_find_pin = foreign "Rnode_graph_find_pin" (rid @-> int @-> string @-> returning (int))
  let rnode_graph_get_pin_position = foreign "Rnode_graph_get_pin_position" (rid @-> int @-> ptr float @-> ptr float @-> returning (void))
  let rnode_graph_get_input = foreign "Rnode_graph_get_input" (rid @-> int @-> int @-> returning (int))
  let rnode_graph_get_output = foreign "Rnode_graph_get_output" (rid @-> int @-> int @-> returning (int))
  let rnode_graph_set_type_color = foreign "Rnode_graph_set_type_color" (rid @-> string @-> float @-> float @-> float @-> returning (void))
  let rnode_graph_set_type_style = foreign "Rnode_graph_set_type_style" (rid @-> string @-> string @-> string @-> returning (Raven_common.Helpers.bool_typ))
  let rnode_graph_set_pin_style = foreign "Rnode_graph_set_pin_style" (rid @-> int @-> string @-> string @-> returning (Raven_common.Helpers.bool_typ))
  let rnode_graph_connect = foreign "Rnode_graph_connect" (rid @-> int @-> int @-> returning (int))
end

module Chunk8 (F : Ctypes.FOREIGN) = struct
  open F
  let rnode_graph_disconnect = foreign "Rnode_graph_disconnect" (rid @-> int @-> returning (void))
  let rnode_graph_get_link_count = foreign "Rnode_graph_get_link_count" (rid @-> returning (int))
  let rnode_graph_get_link = foreign "Rnode_graph_get_link" (rid @-> int @-> returning (int))
  let rnode_graph_get_link_output = foreign "Rnode_graph_get_link_output" (rid @-> int @-> returning (int))
  let rnode_graph_get_link_input = foreign "Rnode_graph_get_link_input" (rid @-> int @-> returning (int))
  let rnode_graph_get_input_link = foreign "Rnode_graph_get_input_link" (rid @-> int @-> returning (int))
  let rnode_graph_add_group = foreign "Rnode_graph_add_group" (rid @-> string @-> float @-> float @-> float @-> float @-> returning (int))
  let rnode_graph_remove_group = foreign "Rnode_graph_remove_group" (rid @-> int @-> returning (void))
  let rnode_graph_get_group_count = foreign "Rnode_graph_get_group_count" (rid @-> returning (int))
  let rnode_graph_get_group = foreign "Rnode_graph_get_group" (rid @-> int @-> returning (int))
  let rnode_graph_set_group_title = foreign "Rnode_graph_set_group_title" (rid @-> int @-> string @-> returning (void))
  let rnode_graph_get_group_title = foreign "Rnode_graph_get_group_title" (rid @-> int @-> returning (string_opt))
  let rnode_graph_set_group_rect = foreign "Rnode_graph_set_group_rect" (rid @-> int @-> float @-> float @-> float @-> float @-> returning (void))
  let rnode_graph_get_group_rect = foreign "Rnode_graph_get_group_rect" (rid @-> int @-> ptr float @-> ptr float @-> ptr float @-> ptr float @-> returning (void))
  let rnode_graph_set_group_color = foreign "Rnode_graph_set_group_color" (rid @-> int @-> float @-> float @-> float @-> returning (void))
  let rnode_graph_is_group_selected = foreign "Rnode_graph_is_group_selected" (rid @-> int @-> returning (Raven_common.Helpers.bool_typ))
end

module Chunk9 (F : Ctypes.FOREIGN) = struct
  open F
  let rnode_graph_get_group_at = foreign "Rnode_graph_get_group_at" (rid @-> float @-> float @-> returning (int))
  let rnode_graph_set_view = foreign "Rnode_graph_set_view" (rid @-> float @-> float @-> float @-> returning (void))
  let rnode_graph_get_view = foreign "Rnode_graph_get_view" (rid @-> ptr float @-> ptr float @-> ptr float @-> returning (void))
  let rnode_graph_to_canvas = foreign "Rnode_graph_to_canvas" (rid @-> float @-> float @-> ptr float @-> ptr float @-> returning (void))
  let rnode_graph_from_canvas = foreign "Rnode_graph_from_canvas" (rid @-> float @-> float @-> ptr float @-> ptr float @-> returning (void))
  let rnode_graph_frame_all = foreign "Rnode_graph_frame_all" (rid @-> returning (void))
  let rnode_graph_set_grid_visible = foreign "Rnode_graph_set_grid_visible" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rnode_graph_set_minimap = foreign "Rnode_graph_set_minimap" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rnode_graph_get_minimap = foreign "Rnode_graph_get_minimap" (rid @-> returning (Raven_common.Helpers.bool_typ))
  let rnode_graph_set_flow_visible = foreign "Rnode_graph_set_flow_visible" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rnode_graph_set_read_only = foreign "Rnode_graph_set_read_only" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rnode_graph_set_preset = foreign "Rnode_graph_set_preset" (rid @-> int @-> returning (void))
  let rnode_graph_get_preset = foreign "Rnode_graph_get_preset" (rid @-> returning (int))
  let rnode_graph_select_node = foreign "Rnode_graph_select_node" (rid @-> int @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rnode_graph_clear_selection = foreign "Rnode_graph_clear_selection" (rid @-> returning (void))
  let rnode_graph_is_node_selected = foreign "Rnode_graph_is_node_selected" (rid @-> int @-> returning (Raven_common.Helpers.bool_typ))
end

module Chunk10 (F : Ctypes.FOREIGN) = struct
  open F
  let rnode_graph_get_selection_count = foreign "Rnode_graph_get_selection_count" (rid @-> returning (int))
  let rnode_graph_get_selected_node = foreign "Rnode_graph_get_selected_node" (rid @-> int @-> returning (int))
  let rnode_graph_set_connect_callback = foreign "Rnode_graph_set_connect_callback" (rid @-> r_node_graph_connect_callback @-> ptr void @-> returning (void))
  let rnode_graph_set_linked_callback = foreign "Rnode_graph_set_linked_callback" (rid @-> r_node_graph_item_callback @-> ptr void @-> returning (void))
  let rnode_graph_set_unlinked_callback = foreign "Rnode_graph_set_unlinked_callback" (rid @-> r_node_graph_item_callback @-> ptr void @-> returning (void))
  let rnode_graph_set_moved_callback = foreign "Rnode_graph_set_moved_callback" (rid @-> r_node_graph_item_callback @-> ptr void @-> returning (void))
  let rnode_graph_set_selection_callback = foreign "Rnode_graph_set_selection_callback" (rid @-> r_node_graph_item_callback @-> ptr void @-> returning (void))
  let rnode_graph_set_removed_callback = foreign "Rnode_graph_set_removed_callback" (rid @-> r_node_graph_item_callback @-> ptr void @-> returning (void))
  let rnode_graph_set_group_changed_callback = foreign "Rnode_graph_set_group_changed_callback" (rid @-> r_node_graph_item_callback @-> ptr void @-> returning (void))
  let rnode_graph_set_group_removed_callback = foreign "Rnode_graph_set_group_removed_callback" (rid @-> r_node_graph_item_callback @-> ptr void @-> returning (void))
  let rnode_graph_set_activated_callback = foreign "Rnode_graph_set_activated_callback" (rid @-> r_node_graph_item_callback @-> ptr void @-> returning (void))
  let rnode_graph_set_context_callback = foreign "Rnode_graph_set_context_callback" (rid @-> r_node_graph_context_callback @-> ptr void @-> returning (void))
  let rnode_graph_set_canvas_activated_callback = foreign "Rnode_graph_set_canvas_activated_callback" (rid @-> r_node_graph_point_callback @-> ptr void @-> returning (void))
  let rnode_graph_set_wire_dropped_callback = foreign "Rnode_graph_set_wire_dropped_callback" (rid @-> r_node_graph_point_callback @-> ptr void @-> returning (void))
  let rnode_graph_set_pin_clicked_callback = foreign "Rnode_graph_set_pin_clicked_callback" (rid @-> r_node_graph_point_callback @-> ptr void @-> returning (void))
  let rnode_graph_get_node_at = foreign "Rnode_graph_get_node_at" (rid @-> float @-> float @-> returning (int))
end

module Chunk11 (F : Ctypes.FOREIGN) = struct
  open F
  let rnode_graph_get_pin_at = foreign "Rnode_graph_get_pin_at" (rid @-> float @-> float @-> returning (int))
  let rnode_graph_get_link_at = foreign "Rnode_graph_get_link_at" (rid @-> float @-> float @-> returning (int))
  let rnode_graph_set_pin_multiple = foreign "Rnode_graph_set_pin_multiple" (rid @-> int @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rnode_graph_set_node_active = foreign "Rnode_graph_set_node_active" (rid @-> int @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rnode_graph_set_node_active_color = foreign "Rnode_graph_set_node_active_color" (rid @-> int @-> float @-> float @-> float @-> returning (void))
  let rnode_graph_set_node_deletable = foreign "Rnode_graph_set_node_deletable" (rid @-> int @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rnode_graph_set_node_shown = foreign "Rnode_graph_set_node_shown" (rid @-> int @-> returning (void))
  let rnode_graph_set_link_shown = foreign "Rnode_graph_set_link_shown" (rid @-> int @-> returning (void))
  let rnode_graph_set_node_icon = foreign "Rnode_graph_set_node_icon" (rid @-> int @-> rid @-> returning (void))
  let rnode_graph_set_node_badge = foreign "Rnode_graph_set_node_badge" (rid @-> int @-> string_opt @-> returning (void))
  let rnode_graph_set_pin_tag = foreign "Rnode_graph_set_pin_tag" (rid @-> int @-> string_opt @-> returning (void))
  let rnode_graph_set_link_hidden = foreign "Rnode_graph_set_link_hidden" (rid @-> int @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rnode_graph_set_pin_emphasis = foreign "Rnode_graph_set_pin_emphasis" (rid @-> int @-> int @-> returning (void))
  let rnode_graph_get_tag_at = foreign "Rnode_graph_get_tag_at" (rid @-> float @-> float @-> returning (int))
  let rnode_graph_set_pin_tag_lit = foreign "Rnode_graph_set_pin_tag_lit" (rid @-> int @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rnode_graph_set_pin_label_width = foreign "Rnode_graph_set_pin_label_width" (rid @-> float @-> returning (void))
end

module Chunk12 (F : Ctypes.FOREIGN) = struct
  open F
  let rnode_graph_get_pin_label_width = foreign "Rnode_graph_get_pin_label_width" (rid @-> returning (float))
  let rnode_graph_set_node_badge_color = foreign "Rnode_graph_set_node_badge_color" (rid @-> int @-> float @-> float @-> float @-> returning (void))
  let rblock_editor_create = foreign "Rblock_editor_create" (void @-> returning (rid))
  let rblock_editor_add_kind = foreign "Rblock_editor_add_kind" (rid @-> string @-> string @-> int @-> string @-> returning (int))
  let rblock_editor_set_category_color = foreign "Rblock_editor_set_category_color" (rid @-> string @-> float @-> float @-> float @-> returning (void))
  let rblock_editor_set_palette_visible = foreign "Rblock_editor_set_palette_visible" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rblock_editor_add_block = foreign "Rblock_editor_add_block" (rid @-> string @-> float @-> float @-> returning (int))
  let rblock_editor_remove_block = foreign "Rblock_editor_remove_block" (rid @-> int @-> returning (void))
  let rblock_editor_clear = foreign "Rblock_editor_clear" (rid @-> returning (void))
  let rblock_editor_attach = foreign "Rblock_editor_attach" (rid @-> int @-> int @-> int @-> int @-> returning (Raven_common.Helpers.bool_typ))
  let rblock_editor_detach = foreign "Rblock_editor_detach" (rid @-> int @-> float @-> float @-> returning (void))
  let rblock_editor_get_script_count = foreign "Rblock_editor_get_script_count" (rid @-> returning (int))
  let rblock_editor_get_script = foreign "Rblock_editor_get_script" (rid @-> int @-> returning (int))
  let rblock_editor_get_kind = foreign "Rblock_editor_get_kind" (rid @-> int @-> returning (string_opt))
  let rblock_editor_get_next = foreign "Rblock_editor_get_next" (rid @-> int @-> returning (int))
  let rblock_editor_get_mouth_count = foreign "Rblock_editor_get_mouth_count" (rid @-> int @-> returning (int))
end

module Chunk13 (F : Ctypes.FOREIGN) = struct
  open F
  let rblock_editor_get_body = foreign "Rblock_editor_get_body" (rid @-> int @-> int @-> returning (int))
  let rblock_editor_get_slot_count = foreign "Rblock_editor_get_slot_count" (rid @-> int @-> returning (int))
  let rblock_editor_get_input = foreign "Rblock_editor_get_input" (rid @-> int @-> int @-> returning (int))
  let rblock_editor_get_value = foreign "Rblock_editor_get_value" (rid @-> int @-> int @-> returning (string_opt))
  let rblock_editor_set_value = foreign "Rblock_editor_set_value" (rid @-> int @-> int @-> string @-> returning (void))
  let rblock_editor_get_parent = foreign "Rblock_editor_get_parent" (rid @-> int @-> ptr int @-> ptr int @-> returning (int))
  let rblock_editor_get_position = foreign "Rblock_editor_get_position" (rid @-> int @-> ptr float @-> ptr float @-> returning (void))
  let rblock_editor_set_block_glow = foreign "Rblock_editor_set_block_glow" (rid @-> int @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rblock_editor_save = foreign "Rblock_editor_save" (rid @-> returning (string_opt))
  let rblock_editor_load = foreign "Rblock_editor_load" (rid @-> string @-> returning (int))
  let rblock_editor_set_changed_callback = foreign "Rblock_editor_set_changed_callback" (rid @-> r_block_editor_callback @-> ptr void @-> returning (void))
  let rblock_editor_set_clicked_callback = foreign "Rblock_editor_set_clicked_callback" (rid @-> r_block_editor_callback @-> ptr void @-> returning (void))
  let rblock_editor_set_context_callback = foreign "Rblock_editor_set_context_callback" (rid @-> r_block_editor_context_callback @-> ptr void @-> returning (void))
  let rblock_editor_set_slot_options = foreign "Rblock_editor_set_slot_options" (rid @-> string @-> int @-> string @-> returning (void))
  let rblock_editor_set_kind_visible = foreign "Rblock_editor_set_kind_visible" (rid @-> string @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rblock_editor_set_kind_label = foreign "Rblock_editor_set_kind_label" (rid @-> string @-> string @-> returning (Raven_common.Helpers.bool_typ))
end

module Chunk14 (F : Ctypes.FOREIGN) = struct
  open F
  let rblock_editor_set_block_deletable = foreign "Rblock_editor_set_block_deletable" (rid @-> int @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rblock_editor_get_selection_count = foreign "Rblock_editor_get_selection_count" (rid @-> returning (int))
  let rblock_editor_get_selected = foreign "Rblock_editor_get_selected" (rid @-> int @-> returning (int))
  let rblock_editor_select = foreign "Rblock_editor_select" (rid @-> int @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rblock_editor_get_view = foreign "Rblock_editor_get_view" (rid @-> ptr float @-> ptr float @-> ptr float @-> returning (void))
  let rblock_editor_set_view = foreign "Rblock_editor_set_view" (rid @-> float @-> float @-> float @-> returning (void))
  let rdiff_unified = foreign "Rdiff_unified" (string_opt @-> string_opt @-> string_opt @-> string_opt @-> int @-> Raven_common.Helpers.bits_typ @-> ptr size_t @-> returning (ptr char))
  let rdiff_count_changes = foreign "Rdiff_count_changes" (string @-> string @-> Raven_common.Helpers.bits_typ @-> returning (int))
  let rdiff_view_create = foreign "Rdiff_view_create" (void @-> returning (rid))
  let rdiff_view_set_texts = foreign "Rdiff_view_set_texts" (rid @-> string_opt @-> string_opt @-> returning (void))
  let rdiff_view_set_names = foreign "Rdiff_view_set_names" (rid @-> string_opt @-> string_opt @-> returning (void))
  let rdiff_view_load_files = foreign "Rdiff_view_load_files" (rid @-> string @-> string @-> returning (Raven_common.Helpers.bool_typ))
  let rdiff_view_set_patch = foreign "Rdiff_view_set_patch" (rid @-> string @-> returning (Raven_common.Helpers.bool_typ))
  let rdiff_view_set_mode = foreign "Rdiff_view_set_mode" (rid @-> int @-> returning (void))
  let rdiff_view_get_mode = foreign "Rdiff_view_get_mode" (rid @-> returning (int))
  let rdiff_view_set_context = foreign "Rdiff_view_set_context" (rid @-> int @-> returning (void))
end

module Chunk15 (F : Ctypes.FOREIGN) = struct
  open F
  let rdiff_view_get_context = foreign "Rdiff_view_get_context" (rid @-> returning (int))
  let rdiff_view_set_flags = foreign "Rdiff_view_set_flags" (rid @-> Raven_common.Helpers.bits_typ @-> returning (void))
  let rdiff_view_get_flags = foreign "Rdiff_view_get_flags" (rid @-> returning (Raven_common.Helpers.bits_typ))
  let rdiff_view_set_word_diff = foreign "Rdiff_view_set_word_diff" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rdiff_view_set_line_numbers = foreign "Rdiff_view_set_line_numbers" (rid @-> Raven_common.Helpers.bool_typ @-> returning (void))
  let rdiff_view_set_language = foreign "Rdiff_view_set_language" (rid @-> string_opt @-> returning (void))
  let rdiff_view_get_change_count = foreign "Rdiff_view_get_change_count" (rid @-> returning (int))
  let rdiff_view_get_change = foreign "Rdiff_view_get_change" (rid @-> int @-> ptr int @-> ptr int @-> ptr int @-> ptr int @-> returning (Raven_common.Helpers.bool_typ))
  let rdiff_view_go_to_change = foreign "Rdiff_view_go_to_change" (rid @-> int @-> returning (void))
  let rdiff_view_get_current_change = foreign "Rdiff_view_get_current_change" (rid @-> returning (int))
  let rdiff_view_next_change = foreign "Rdiff_view_next_change" (rid @-> returning (int))
  let rdiff_view_prev_change = foreign "Rdiff_view_prev_change" (rid @-> returning (int))
  let rdiff_view_get_row_count = foreign "Rdiff_view_get_row_count" (rid @-> returning (int))
  let rdiff_view_get_row = foreign "Rdiff_view_get_row" (rid @-> int @-> ptr int @-> ptr int @-> returning (int))
  let rdiff_view_get_row_text = foreign "Rdiff_view_get_row_text" (rid @-> int @-> int @-> returning (string_opt))
  let rdiff_view_expand = foreign "Rdiff_view_expand" (rid @-> int @-> returning (Raven_common.Helpers.bool_typ))
end

module Chunk16 (F : Ctypes.FOREIGN) = struct
  open F
  let rdiff_view_get_first_visible_row = foreign "Rdiff_view_get_first_visible_row" (rid @-> returning (int))
  let rdiff_view_scroll_to_row = foreign "Rdiff_view_scroll_to_row" (rid @-> int @-> returning (void))
  let rdiff_view_add_annotation = foreign "Rdiff_view_add_annotation" (rid @-> int @-> int @-> string @-> returning (void))
  let rdiff_view_clear_annotations = foreign "Rdiff_view_clear_annotations" (rid @-> returning (void))
  let rdiff_view_get_selected_text = foreign "Rdiff_view_get_selected_text" (rid @-> returning (string_opt))
  let rdiff_view_set_line_clicked_callback = foreign "Rdiff_view_set_line_clicked_callback" (rid @-> r_diff_view_line_callback @-> ptr void @-> returning (void))
  let rmermaid_view_create = foreign "Rmermaid_view_create" (string @-> returning (rid))
  let rmermaid_view_set_source = foreign "Rmermaid_view_set_source" (rid @-> string_opt @-> returning (void))
  let rmermaid_view_get_source = foreign "Rmermaid_view_get_source" (rid @-> returning (string_opt))
  let rmermaid_view_load_file = foreign "Rmermaid_view_load_file" (rid @-> string @-> returning (Raven_common.Helpers.bool_typ))
  let rmermaid_view_get_kind = foreign "Rmermaid_view_get_kind" (rid @-> returning (int))
  let rmermaid_view_get_error_line = foreign "Rmermaid_view_get_error_line" (rid @-> returning (int))
  let rmermaid_view_get_error = foreign "Rmermaid_view_get_error" (rid @-> returning (string_opt))
  let rmermaid_view_get_summary = foreign "Rmermaid_view_get_summary" (rid @-> returning (string_opt))
  let rmermaid_view_get_node_count = foreign "Rmermaid_view_get_node_count" (rid @-> returning (int))
  let rmermaid_view_get_node = foreign "Rmermaid_view_get_node" (rid @-> int @-> ptr (ptr char) @-> ptr (ptr char) @-> ptr float @-> ptr float @-> ptr float @-> ptr float @-> returning (Raven_common.Helpers.bool_typ))
end

module Chunk17 (F : Ctypes.FOREIGN) = struct
  open F
  let rmermaid_view_get_edge_count = foreign "Rmermaid_view_get_edge_count" (rid @-> returning (int))
  let rmermaid_view_get_edge = foreign "Rmermaid_view_get_edge" (rid @-> int @-> ptr int @-> ptr int @-> ptr (ptr char) @-> returning (int))
  let rmermaid_view_get_diagram_size = foreign "Rmermaid_view_get_diagram_size" (rid @-> ptr float @-> ptr float @-> returning (void))
  let rmermaid_view_set_fit = foreign "Rmermaid_view_set_fit" (rid @-> int @-> returning (void))
  let rmermaid_view_get_fit = foreign "Rmermaid_view_get_fit" (rid @-> returning (int))
  let rmermaid_view_set_zoom = foreign "Rmermaid_view_set_zoom" (rid @-> float @-> returning (void))
  let rmermaid_view_get_zoom = foreign "Rmermaid_view_get_zoom" (rid @-> returning (float))
  let rmermaid_view_get_scale = foreign "Rmermaid_view_get_scale" (rid @-> returning (float))
  let rmermaid_view_save_png = foreign "Rmermaid_view_save_png" (rid @-> string @-> returning (Raven_common.Helpers.bool_typ))
  let rmermaid_view_save_svg = foreign "Rmermaid_view_save_svg" (rid @-> string @-> returning (Raven_common.Helpers.bool_typ))
  let rmermaid_view_to_svg = foreign "Rmermaid_view_to_svg" (rid @-> ptr size_t @-> returning (ptr char))
  let rmermaid_check = foreign "Rmermaid_check" (string @-> ptr int @-> returning (int))
  let rmermaid_check_message = foreign "Rmermaid_check_message" (string @-> ptr size_t @-> returning (ptr char))
end

module Functions (F : Ctypes.FOREIGN) = struct
  module Part1 = Chunk1(F)
  include Part1
  module Part2 = Chunk2(F)
  include Part2
  module Part3 = Chunk3(F)
  include Part3
  module Part4 = Chunk4(F)
  include Part4
  module Part5 = Chunk5(F)
  include Part5
  module Part6 = Chunk6(F)
  include Part6
  module Part7 = Chunk7(F)
  include Part7
  module Part8 = Chunk8(F)
  include Part8
  module Part9 = Chunk9(F)
  include Part9
  module Part10 = Chunk10(F)
  include Part10
  module Part11 = Chunk11(F)
  include Part11
  module Part12 = Chunk12(F)
  include Part12
  module Part13 = Chunk13(F)
  include Part13
  module Part14 = Chunk14(F)
  include Part14
  module Part15 = Chunk15(F)
  include Part15
  module Part16 = Chunk16(F)
  include Part16
  module Part17 = Chunk17(F)
  include Part17
end
