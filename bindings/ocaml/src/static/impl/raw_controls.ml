(* Generated from the C headers by tools/bindgen: do not edit. *)

open Ctypes

module Raw = struct
  module Impl = Raven_static_desc.Raven_static_controls_desc.Functions (Raven_static_controls_bindings)

  module Implementation = struct
    include Impl
    include Raven_static_controls_direct
  end
  include Implementation
end

include Raw

let rlabel_set_font ~label ~font =
  Raw.rlabel_set_font label font

let rlabel_set_color label ~r ~g ~b ~a =
  Raw.rlabel_set_color label r g b a

let rlabel_get_plain_text label =
  let result = Raw.rlabel_get_plain_text label in
  Raven_common.Helpers.text_of_opt result

let rlabel_get_selected_text label =
  let result = Raw.rlabel_get_selected_text label in
  Raven_common.Helpers.text_of_opt result

let rcheckbox_get_text checkbox =
  let result = Raw.rcheckbox_get_text checkbox in
  Raven_common.Helpers.text_of_opt result

let rslider_set_range slider ~minimum ~maximum =
  Raw.rslider_set_range slider minimum maximum

let rslider_get_range slider =
  let minimum_out = allocate float (0.0) in
  let maximum_out = allocate float (0.0) in
  let step_out = allocate float (0.0) in
  Raw.rslider_get_range slider minimum_out maximum_out step_out;
  (!@minimum_out, !@maximum_out, !@step_out)

let rimage_set_texture ~image ~texture =
  Raw.rimage_set_texture image texture

let rimage_set_tint_color image ~r ~g ~b ~a =
  Raw.rimage_set_tint_color image r g b a

let rimage_set_region image ~min_u ~min_v ~max_u ~max_v =
  Raw.rimage_set_region image min_u min_v max_u max_v

let rlottie_view_get_error view =
  let result = Raw.rlottie_view_get_error view in
  Raven_common.Helpers.text_of_opt result

let rlottie_view_get_name view =
  let result = Raw.rlottie_view_get_name view in
  Raven_common.Helpers.text_of_opt result

let rlottie_view_set_segment view ~from_frame ~to_frame =
  Raw.rlottie_view_set_segment view from_frame to_frame

let rlottie_view_get_segment view =
  let from_frame_out = allocate double (0.0) in
  let to_frame_out = allocate double (0.0) in
  Raw.rlottie_view_get_segment view from_frame_out to_frame_out;
  (!@from_frame_out, !@to_frame_out)

let rlottie_view_get_size view =
  let width_out = allocate float (0.0) in
  let height_out = allocate float (0.0) in
  Raw.rlottie_view_get_size view width_out height_out;
  (!@width_out, !@height_out)

let rlottie_view_render view frame ~width ~height =
  Raw.rlottie_view_render view frame width height

let rlottie_render data size frame ~width ~height =
  Raw.rlottie_render data size frame width height

let rlottie_get_info data size =
  let width_out = allocate float (0.0) in
  let height_out = allocate float (0.0) in
  let frame_rate_out = allocate float (0.0) in
  let frame_count_out = allocate double (0.0) in
  let result = Raw.rlottie_get_info data size width_out height_out frame_rate_out frame_count_out in
  (result, !@width_out, !@height_out, !@frame_rate_out, !@frame_count_out)

let rtext_input_get_text text_input =
  let result = Raw.rtext_input_get_text text_input in
  Raven_common.Helpers.text_of_opt result

let rspell_get_language () =
  let result = Raw.rspell_get_language () in
  Raven_common.Helpers.text_of_opt result

let rspell_get_misspelling index =
  let start_out = allocate int (0) in
  let end__out = allocate int (0) in
  let result = Raw.rspell_get_misspelling index start_out end__out in
  (result, !@start_out, !@end__out)

let rspell_suggest ~word ~language =
  Raw.rspell_suggest word language

let rspell_learn ~word ~language =
  Raw.rspell_learn word language

let rspin_box_set_range spin_box ~minimum ~maximum =
  Raw.rspin_box_set_range spin_box minimum maximum

let rspin_box_get_range spin_box =
  let minimum_out = allocate double (0.0) in
  let maximum_out = allocate double (0.0) in
  let step_out = allocate double (0.0) in
  Raw.rspin_box_get_range spin_box minimum_out maximum_out step_out;
  (!@minimum_out, !@maximum_out, !@step_out)

let rcombo_box_get_item_text combo_box index =
  let result = Raw.rcombo_box_get_item_text combo_box index in
  Raven_common.Helpers.text_of_opt result

let rcombo_box_get_text combo_box =
  let result = Raw.rcombo_box_get_text combo_box in
  Raven_common.Helpers.text_of_opt result

let rlist_view_get_item_text list_view index =
  let result = Raw.rlist_view_get_item_text list_view index in
  Raven_common.Helpers.text_of_opt result

let rtree_view_add_item ~tree_view ~parent_item text =
  Raw.rtree_view_add_item tree_view parent_item text

let rtree_item_get_text item =
  let result = Raw.rtree_item_get_text item in
  Raven_common.Helpers.text_of_opt result

let rtree_view_set_selected_item ~tree_view ~item =
  Raw.rtree_view_set_selected_item tree_view item

let rtree_item_set_icon ~item ~texture ~u0 ~v0 ~u1 ~v1 =
  Raw.rtree_item_set_icon item texture u0 v0 u1 v1

let rtree_item_set_text_color item ~r ~g ~b ~a =
  Raw.rtree_item_set_text_color item r g b a

let rtree_view_scroll_to_item ~tree_view ~item =
  Raw.rtree_view_scroll_to_item tree_view item

let rtree_view_get_item_at tree_view ~local_x ~local_y =
  Raw.rtree_view_get_item_at tree_view local_x local_y

let rtree_view_set_drop_highlight ~tree_view ~item whole_tree =
  Raw.rtree_view_set_drop_highlight tree_view item whole_tree

let rmenu_set_title_color menu ~r ~g ~b ~a =
  Raw.rmenu_set_title_color menu r g b a

let rmenu_item_get_text item =
  let result = Raw.rmenu_item_get_text item in
  Raven_common.Helpers.text_of_opt result

let rmenu_item_set_shortcut item ~key ~modifiers =
  Raw.rmenu_item_set_shortcut item key modifiers

let rmenu_item_set_icon ~item ~texture ~u0 ~v0 ~u1 ~v1 tint =
  Raw.rmenu_item_set_icon item texture u0 v0 u1 v1 tint

let rmenu_open ~menu ~window ~x ~y =
  Raw.rmenu_open menu window x y

let rtile_view_set_tile_size tile_view ~width ~height ~icon_size =
  Raw.rtile_view_set_tile_size tile_view width height icon_size

let rtile_view_get_section_at tile_view ~local_x ~local_y =
  Raw.rtile_view_get_section_at tile_view local_x local_y

let rtile_view_get_item_at tile_view ~local_x ~local_y =
  Raw.rtile_view_get_item_at tile_view local_x local_y

let rtable_get_column_header table column =
  let result = Raw.rtable_get_column_header table column in
  Raven_common.Helpers.text_of_opt result

let rtable_set_cell table ~row ~column text =
  Raw.rtable_set_cell table row column text

let rtable_get_cell table ~row ~column =
  let result = Raw.rtable_get_cell table row column in
  Raven_common.Helpers.text_of_opt result

let rtable_set_cell_text_color table ~row ~column ~r ~g ~b ~a =
  Raw.rtable_set_cell_text_color table row column r g b a

let rtable_select_range table ~first ~last selected =
  Raw.rtable_select_range table first last selected

let rtable_get_selection_range table index =
  let first_out = allocate int (0) in
  let last_out = allocate int (0) in
  let result = Raw.rtable_get_selection_range table index first_out last_out in
  (result, !@first_out, !@last_out)

let rtable_edit_cell table ~row ~column =
  Raw.rtable_edit_cell table row column

let rtable_set_column_kind table ~column ~kind =
  Raw.rtable_set_column_kind table column kind

let rtable_is_cell_checked table ~row ~column =
  Raw.rtable_is_cell_checked table row column

let rtable_set_cell_checked table ~row ~column checked =
  Raw.rtable_set_cell_checked table row column checked

let rtree_table_insert_node tree_table ~parent ~index cells =
  Raw.rtree_table_insert_node tree_table parent index cells

let rtree_table_move_node tree_table ~node ~parent ~index =
  Raw.rtree_table_move_node tree_table node parent index

let rtree_table_get_child tree_table ~node ~index =
  Raw.rtree_table_get_child tree_table node index

let rtree_table_set_node_cell tree_table ~node ~column text =
  Raw.rtree_table_set_node_cell tree_table node column text

let rtree_table_get_node_cell tree_table ~node ~column =
  let result = Raw.rtree_table_get_node_cell tree_table node column in
  Raven_common.Helpers.text_of_opt result

let rdate_picker_set_date date_picker ~year ~month ~day =
  Raw.rdate_picker_set_date date_picker year month day

let rdate_picker_get_date date_picker =
  let year_out = allocate int (0) in
  let month_out = allocate int (0) in
  let day_out = allocate int (0) in
  Raw.rdate_picker_get_date date_picker year_out month_out day_out;
  (!@year_out, !@month_out, !@day_out)

let rdate_picker_set_range date_picker ~min_year ~min_month ~min_day ~max_year ~max_month ~max_day =
  Raw.rdate_picker_set_range date_picker min_year min_month min_day max_year max_month max_day

let rdate_picker_get_text date_picker =
  let result = Raw.rdate_picker_get_text date_picker in
  Raven_common.Helpers.text_of_opt result

let rdate_picker_get_time_zone date_picker =
  let result = Raw.rdate_picker_get_time_zone date_picker in
  Raven_common.Helpers.text_of_opt result

let rdate_picker_set_selection date_picker ~start_year ~start_month ~start_day ~end_year ~end_month ~end_day =
  Raw.rdate_picker_set_selection date_picker start_year start_month start_day end_year end_month end_day

let rdate_picker_get_selection date_picker =
  let start_year_out = allocate int (0) in
  let start_month_out = allocate int (0) in
  let start_day_out = allocate int (0) in
  let end_year_out = allocate int (0) in
  let end_month_out = allocate int (0) in
  let end_day_out = allocate int (0) in
  let result = Raw.rdate_picker_get_selection date_picker start_year_out start_month_out start_day_out end_year_out end_month_out end_day_out in
  (result, !@start_year_out, !@start_month_out, !@start_day_out, !@end_year_out, !@end_month_out, !@end_day_out)

let rdate_picker_get_selection_instants date_picker =
  let start_utc_out = allocate double (0.0) in
  let end_utc_out = allocate double (0.0) in
  let result = Raw.rdate_picker_get_selection_instants date_picker start_utc_out end_utc_out in
  (result, !@start_utc_out, !@end_utc_out)

let rdate_picker_set_selection_limits date_picker ~min_days ~max_days =
  Raw.rdate_picker_set_selection_limits date_picker min_days max_days

let rdate_picker_add_preset date_picker label ~start_year ~start_month ~start_day ~end_year ~end_month ~end_day =
  Raw.rdate_picker_add_preset date_picker label start_year start_month start_day end_year end_month end_day

let rtime_picker_set_time time_picker ~hour ~minute ~second =
  Raw.rtime_picker_set_time time_picker hour minute second

let rtime_picker_get_time time_picker =
  let hour_out = allocate int (0) in
  let minute_out = allocate int (0) in
  let second_out = allocate int (0) in
  Raw.rtime_picker_get_time time_picker hour_out minute_out second_out;
  (!@hour_out, !@minute_out, !@second_out)

let rtime_picker_get_text time_picker =
  let result = Raw.rtime_picker_get_text time_picker in
  Raven_common.Helpers.text_of_opt result

let rtime_picker_get_time_zone time_picker =
  let result = Raw.rtime_picker_get_time_zone time_picker in
  Raven_common.Helpers.text_of_opt result

let rtime_picker_set_date time_picker ~year ~month ~day =
  Raw.rtime_picker_set_date time_picker year month day

let rtime_picker_get_date time_picker =
  let year_out = allocate int (0) in
  let month_out = allocate int (0) in
  let day_out = allocate int (0) in
  Raw.rtime_picker_get_date time_picker year_out month_out day_out;
  (!@year_out, !@month_out, !@day_out)

let rtoast_get_text toast =
  let result = Raw.rtoast_get_text toast in
  Raven_common.Helpers.text_of_opt result

let rbreadcrumb_get_item_text breadcrumb index =
  let result = Raw.rbreadcrumb_get_item_text breadcrumb index in
  Raven_common.Helpers.text_of_opt result

let rplot_get_title plot =
  let result = Raw.rplot_get_title plot in
  Raven_common.Helpers.text_of_opt result

let rplot_get_series_name plot series =
  let result = Raw.rplot_get_series_name plot series in
  Raven_common.Helpers.text_of_opt result

let rplot_set_series_data plot series ~x ~y count =
  Raw.rplot_set_series_data plot series x y count

let rplot_append_series_data plot series ~x ~y count =
  Raw.rplot_append_series_data plot series x y count

let rplot_add_point plot series ~x ~y =
  Raw.rplot_add_point plot series x y

let rplot_get_point plot ~series ~index =
  let x_out = allocate double (0.0) in
  let y_out = allocate double (0.0) in
  let result = Raw.rplot_get_point plot series index x_out y_out in
  (result, !@x_out, !@y_out)

let rplot_set_series_max_points plot ~series ~max =
  Raw.rplot_set_series_max_points plot series max

let rplot_set_series_color plot series ~r ~g ~b ~a =
  Raw.rplot_set_series_color plot series r g b a

let rplot_set_series_line plot ~series ~line width =
  Raw.rplot_set_series_line plot series line width

let rplot_set_series_marker plot ~series ~marker size =
  Raw.rplot_set_series_marker plot series marker size

let rplot_set_series_step plot ~series ~step =
  Raw.rplot_set_series_step plot series step

let rplot_set_series_axes plot ~series ~x_axis ~y_axis =
  Raw.rplot_set_series_axes plot series x_axis y_axis

let rplot_get_axis_label plot axis =
  let result = Raw.rplot_get_axis_label plot axis in
  Raven_common.Helpers.text_of_opt result

let rplot_set_axis_scale plot ~axis ~scale =
  Raw.rplot_set_axis_scale plot axis scale

let rplot_set_axis_range plot axis ~min ~max =
  Raw.rplot_set_axis_range plot axis min max

let rplot_get_axis_range plot axis =
  let min_out = allocate double (0.0) in
  let max_out = allocate double (0.0) in
  Raw.rplot_get_axis_range plot axis min_out max_out;
  (!@min_out, !@max_out)

let rplot_set_axis_visible plot ~axis ~visible =
  Raw.rplot_set_axis_visible plot axis visible

let rplot_get_mouse_position plot =
  let x_out = allocate double (0.0) in
  let y_out = allocate double (0.0) in
  let result = Raw.rplot_get_mouse_position plot x_out y_out in
  (result, !@x_out, !@y_out)

let rplot_data_to_point plot ~x ~y =
  let point_x_out = allocate float (0.0) in
  let point_y_out = allocate float (0.0) in
  Raw.rplot_data_to_point plot x y point_x_out point_y_out;
  (!@point_x_out, !@point_y_out)

let rplot_point_to_data plot ~point_x ~point_y =
  let x_out = allocate double (0.0) in
  let y_out = allocate double (0.0) in
  Raw.rplot_point_to_data plot point_x point_y x_out y_out;
  (!@x_out, !@y_out)

let rplot_set_drag_line_color plot line ~r ~g ~b ~a =
  Raw.rplot_set_drag_line_color plot line r g b a

let rchart_get_title chart =
  let result = Raw.rchart_get_title chart in
  Raven_common.Helpers.text_of_opt result

let rchart_set_color chart ~r ~g ~b ~a =
  Raw.rchart_set_color chart r g b a

let rchart_get_slice_label chart slice =
  let result = Raw.rchart_get_slice_label chart slice in
  Raven_common.Helpers.text_of_opt result

let rchart_set_slice_color chart slice ~r ~g ~b ~a =
  Raw.rchart_set_slice_color chart slice r g b a

let rchart_set_center_text chart ~text ~caption =
  Raw.rchart_set_center_text chart text caption

let rchart_set_range chart ~min ~max =
  Raw.rchart_set_range chart min max

let rchart_get_range chart =
  let min_out = allocate double (0.0) in
  let max_out = allocate double (0.0) in
  Raw.rchart_get_range chart min_out max_out;
  (!@min_out, !@max_out)

let rchart_add_band chart ~from ~to_ ~r ~g ~b ~a =
  Raw.rchart_add_band chart from to_ r g b a

let rchart_set_grid chart ~rows ~columns values =
  Raw.rchart_set_grid chart rows columns values

let rchart_set_cell chart ~row ~column value =
  Raw.rchart_set_cell chart row column value

let rchart_get_cell chart ~row ~column =
  Raw.rchart_get_cell chart row column

let rchart_get_row_label chart row =
  let result = Raw.rchart_get_row_label chart row in
  Raven_common.Helpers.text_of_opt result

let rchart_get_column_label chart column =
  let result = Raw.rchart_get_column_label chart column in
  Raven_common.Helpers.text_of_opt result

let rchart_set_color_scale chart ~low_r ~low_g ~low_b ~low_a ~high_r ~high_g ~high_b ~high_a =
  Raw.rchart_set_color_scale chart low_r low_g low_b low_a high_r high_g high_b high_a

let rpdf_view_load_memory view data password =
  Raw.rpdf_view_load_memory view data (Unsigned.Size_t.of_int (String.length data)) password

let rpdf_view_get_page_size view page =
  let width_out = allocate float (0.0) in
  let height_out = allocate float (0.0) in
  Raw.rpdf_view_get_page_size view page width_out height_out;
  (!@width_out, !@height_out)

let rpdf_view_get_title view =
  let result = Raw.rpdf_view_get_title view in
  Raven_common.Helpers.text_of_opt result

let rpdf_view_get_page_text view page =
  let result = Raw.rpdf_view_get_page_text view page in
  Raven_common.Helpers.text_of_opt result

let rmap_view_set_center map ~latitude ~longitude =
  Raw.rmap_view_set_center map latitude longitude

let rmap_view_get_center map =
  let latitude_out = allocate double (0.0) in
  let longitude_out = allocate double (0.0) in
  Raw.rmap_view_get_center map latitude_out longitude_out;
  (!@latitude_out, !@longitude_out)

let rmap_view_set_zoom_range map ~min_zoom ~max_zoom =
  Raw.rmap_view_set_zoom_range map min_zoom max_zoom

let rmap_view_get_zoom_range map =
  let min_zoom_out = allocate double (0.0) in
  let max_zoom_out = allocate double (0.0) in
  Raw.rmap_view_get_zoom_range map min_zoom_out max_zoom_out;
  (!@min_zoom_out, !@max_zoom_out)

let rmap_view_animate_to map ~latitude ~longitude ~zoom =
  Raw.rmap_view_animate_to map latitude longitude zoom

let rmap_view_screen_to_latlon map ~x ~y =
  let latitude_out = allocate double (0.0) in
  let longitude_out = allocate double (0.0) in
  Raw.rmap_view_screen_to_latlon map x y latitude_out longitude_out;
  (!@latitude_out, !@longitude_out)

let rmap_view_latlon_to_screen map ~latitude ~longitude =
  let x_out = allocate float (0.0) in
  let y_out = allocate float (0.0) in
  Raw.rmap_view_latlon_to_screen map latitude longitude x_out y_out;
  (!@x_out, !@y_out)

let rmap_view_set_tile map ~z ~x ~y rgba ~width ~height =
  Raw.rmap_view_set_tile map z x y rgba width height

let rmap_view_set_tile_data map ~z ~x ~y data =
  Raw.rmap_view_set_tile_data map z x y data (Unsigned.Size_t.of_int (String.length data))

let rmap_view_set_tile_failed map ~z ~x ~y =
  Raw.rmap_view_set_tile_failed map z x y

let rmap_view_get_tile_path map =
  let result = Raw.rmap_view_get_tile_path map in
  Raven_common.Helpers.text_of_opt result

let rmap_view_get_tile_state map ~z ~x ~y =
  Raw.rmap_view_get_tile_state map z x y

let rmap_view_add_marker map ~latitude ~longitude label =
  Raw.rmap_view_add_marker map latitude longitude label

let rmap_view_set_marker_position map marker ~latitude ~longitude =
  Raw.rmap_view_set_marker_position map marker latitude longitude

let rmap_view_set_marker_color map marker ~r ~g ~b ~a =
  Raw.rmap_view_set_marker_color map marker r g b a

let rmap_view_get_attribution map =
  let result = Raw.rmap_view_get_attribution map in
  Raven_common.Helpers.text_of_opt result

let rsystem_web_view_get_url view =
  let result = Raw.rsystem_web_view_get_url view in
  Raven_common.Helpers.text_of_opt result

let rsystem_web_view_get_title view =
  let result = Raw.rsystem_web_view_get_title view in
  Raven_common.Helpers.text_of_opt result

let rsystem_web_view_get_error view =
  let result = Raw.rsystem_web_view_get_error view in
  Raven_common.Helpers.text_of_opt result

let rmedia_get_backend_name () =
  let result = Raw.rmedia_get_backend_name () in
  Raven_common.Helpers.text_of_opt result

let rmedia_player_get_source player =
  let result = Raw.rmedia_player_get_source player in
  Raven_common.Helpers.text_of_opt result

let rmedia_player_get_video_size player =
  let width_out = allocate int (0) in
  let height_out = allocate int (0) in
  let result = Raw.rmedia_player_get_video_size player width_out height_out in
  (result, !@width_out, !@height_out)

let rmedia_player_get_error player =
  let result = Raw.rmedia_player_get_error player in
  Raven_common.Helpers.text_of_opt result

let rpdf_document_add_page document ~width ~height =
  Raw.rpdf_document_add_page document width height

let rpdf_document_set_fill_color document ~r ~g ~b ~a =
  Raw.rpdf_document_set_fill_color document r g b a

let rpdf_document_set_stroke_color document ~r ~g ~b ~a =
  Raw.rpdf_document_set_stroke_color document r g b a

let rpdf_document_draw_rect document ~x ~y ~width ~height ~radius paint =
  Raw.rpdf_document_draw_rect document x y width height radius paint

let rpdf_document_draw_ellipse document ~x ~y ~width ~height paint =
  Raw.rpdf_document_draw_ellipse document x y width height paint

let rpdf_document_draw_line document ~x1 ~y1 ~x2 ~y2 =
  Raw.rpdf_document_draw_line document x1 y1 x2 y2

let rpdf_document_add_font document data =
  Raw.rpdf_document_add_font document data (Unsigned.Size_t.of_int (String.length data))

let rpdf_document_draw_text document ~x ~y text =
  Raw.rpdf_document_draw_text document x y text

let rpdf_document_draw_paragraph document ~x ~y ~width text align =
  Raw.rpdf_document_draw_paragraph document x y width text align

let rpdf_document_draw_image document ~x ~y ~width ~height rgba ~pixels_width ~pixels_height =
  Raw.rpdf_document_draw_image document x y width height rgba pixels_width pixels_height

let rpdf_document_draw_window ~document ~window ~x ~y ~width ~height =
  Raw.rpdf_document_draw_window document window x y width height

let rpdf_document_save_memory document =
  let size_out = allocate size_t (Unsigned.Size_t.of_int 0) in
  let result = Raw.rpdf_document_save_memory document size_out in
  (result, !@size_out)

let rpdf_print desc data =
  Raw.rpdf_print desc data (Unsigned.Size_t.of_int (String.length data))
