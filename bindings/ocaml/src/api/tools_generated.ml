(* Generated from the C headers by tools/bindgen (Raven 0.3): do not edit. *)


let color_picker_create () =
  let rid = Raw_tools.rcolor_picker_create () in
  if Internal.is_valid_rid rid then
    Ok (Internal.widget_of_rid rid)
  else Error (Error.last_or "Rcolor_picker_create")

let color_picker_set_color picker ~r ~g ~b ~a =
  if not ((Internal.is_valid_widget picker)) then ()
  else
    Raw_tools.rcolor_picker_set_color (Internal.widget_raw_rid picker) ~r:(r) ~g:(g) ~b:(b) ~a:(a)

let color_picker_get_color picker =
  if not ((Internal.is_valid_widget picker)) then (0.0, 0.0, 0.0, 0.0)
  else
    Raw_tools.rcolor_picker_get_color (Internal.widget_raw_rid picker)

let color_picker_set_hsv picker ~hue ~saturation ~value =
  if not ((Internal.is_valid_widget picker)) then ()
  else
    Raw_tools.rcolor_picker_set_hsv (Internal.widget_raw_rid picker) ~hue:(hue) ~saturation:(saturation) ~value:(value)

let color_picker_get_hsv picker =
  if not ((Internal.is_valid_widget picker)) then (0.0, 0.0, 0.0)
  else
    Raw_tools.rcolor_picker_get_hsv (Internal.widget_raw_rid picker)

let color_picker_set_hex picker text =
  if not ((Internal.is_valid_widget picker)) then false
  else
    Raw_tools.rcolor_picker_set_hex (Internal.widget_raw_rid picker) (text)

let color_picker_get_hex picker =
  if not ((Internal.is_valid_widget picker)) then ""
  else
    Raw_tools.rcolor_picker_get_hex (Internal.widget_raw_rid picker)

let color_picker_set_alpha_enabled picker enabled =
  if not ((Internal.is_valid_widget picker)) then ()
  else
    Raw_tools.rcolor_picker_set_alpha_enabled (Internal.widget_raw_rid picker) (enabled)

let color_picker_set_previous_color picker ~r ~g ~b ~a =
  if not ((Internal.is_valid_widget picker)) then ()
  else
    Raw_tools.rcolor_picker_set_previous_color (Internal.widget_raw_rid picker) ~r:(r) ~g:(g) ~b:(b) ~a:(a)

let color_picker_add_swatch picker ~r ~g ~b ~a =
  if not ((Internal.is_valid_widget picker)) then ()
  else
    Raw_tools.rcolor_picker_add_swatch (Internal.widget_raw_rid picker) ~r:(r) ~g:(g) ~b:(b) ~a:(a)

let color_picker_clear_swatches picker =
  if not ((Internal.is_valid_widget picker)) then ()
  else
    Raw_tools.rcolor_picker_clear_swatches (Internal.widget_raw_rid picker)

let color_picker_get_swatch_count picker =
  if not ((Internal.is_valid_widget picker)) then 0
  else
    Raw_tools.rcolor_picker_get_swatch_count (Internal.widget_raw_rid picker)

let color_picker_set_popup picker popup =
  if not ((Internal.is_valid_widget picker)) then ()
  else
    Raw_tools.rcolor_picker_set_popup (Internal.widget_raw_rid picker) (popup)

let color_picker_set_compact picker compact =
  if not ((Internal.is_valid_widget picker)) then ()
  else
    Raw_tools.rcolor_picker_set_compact (Internal.widget_raw_rid picker) (compact)

let color_rgb_to_hsv ~r ~g ~b =
  Raw_tools.rcolor_rgb_to_hsv ~r:(r) ~g:(g) ~b:(b)

let color_hsv_to_rgb ~hue ~saturation ~value =
  Raw_tools.rcolor_hsv_to_rgb ~hue:(hue) ~saturation:(saturation) ~value:(value)

let timeline_create () =
  let rid = Raw_tools.rtimeline_create () in
  if Internal.is_valid_rid rid then
    Ok (Internal.widget_of_rid rid)
  else Error (Error.last_or "Rtimeline_create")

let timeline_set_duration timeline seconds =
  if not ((Internal.is_valid_widget timeline)) then ()
  else
    Raw_tools.rtimeline_set_duration (Internal.widget_raw_rid timeline) (seconds)

let timeline_get_duration timeline =
  if not ((Internal.is_valid_widget timeline)) then 0.0
  else
    Raw_tools.rtimeline_get_duration (Internal.widget_raw_rid timeline)

let timeline_set_time timeline seconds =
  if not ((Internal.is_valid_widget timeline)) then ()
  else
    Raw_tools.rtimeline_set_time (Internal.widget_raw_rid timeline) (seconds)

let timeline_get_time timeline =
  if not ((Internal.is_valid_widget timeline)) then 0.0
  else
    Raw_tools.rtimeline_get_time (Internal.widget_raw_rid timeline)

let timeline_set_frame_rate timeline frames_per_second =
  if not ((Internal.is_valid_widget timeline)) then ()
  else
    Raw_tools.rtimeline_set_frame_rate (Internal.widget_raw_rid timeline) (frames_per_second)

let timeline_get_frame_rate timeline =
  if not ((Internal.is_valid_widget timeline)) then 0.0
  else
    Raw_tools.rtimeline_get_frame_rate (Internal.widget_raw_rid timeline)

let timeline_set_snapping timeline enabled =
  if not ((Internal.is_valid_widget timeline)) then ()
  else
    Raw_tools.rtimeline_set_snapping (Internal.widget_raw_rid timeline) (enabled)

let timeline_set_view timeline ~start ~end_ =
  if not ((Internal.is_valid_widget timeline)) then ()
  else
    Raw_tools.rtimeline_set_view (Internal.widget_raw_rid timeline) ~start:(start) ~end_:(end_)

let timeline_get_view timeline =
  if not ((Internal.is_valid_widget timeline)) then (0.0, 0.0)
  else
    Raw_tools.rtimeline_get_view (Internal.widget_raw_rid timeline)

let timeline_set_playing timeline playing =
  if not ((Internal.is_valid_widget timeline)) then ()
  else
    Raw_tools.rtimeline_set_playing (Internal.widget_raw_rid timeline) (playing)

let timeline_is_playing timeline =
  if not ((Internal.is_valid_widget timeline)) then false
  else
    Raw_tools.rtimeline_is_playing (Internal.widget_raw_rid timeline)

let timeline_set_loop timeline loop =
  if not ((Internal.is_valid_widget timeline)) then ()
  else
    Raw_tools.rtimeline_set_loop (Internal.widget_raw_rid timeline) (loop)

let timeline_set_header_width timeline width =
  if not ((Internal.is_valid_widget timeline)) then ()
  else
    Raw_tools.rtimeline_set_header_width (Internal.widget_raw_rid timeline) (width)

let timeline_get_header_width timeline =
  if not ((Internal.is_valid_widget timeline)) then 0.0
  else
    Raw_tools.rtimeline_get_header_width (Internal.widget_raw_rid timeline)

let timeline_set_ruler_height timeline height =
  if not ((Internal.is_valid_widget timeline)) then ()
  else
    Raw_tools.rtimeline_set_ruler_height (Internal.widget_raw_rid timeline) (height)

let timeline_get_ruler_height timeline =
  if not ((Internal.is_valid_widget timeline)) then 0.0
  else
    Raw_tools.rtimeline_get_ruler_height (Internal.widget_raw_rid timeline)

let timeline_set_default_track_height timeline height =
  if not ((Internal.is_valid_widget timeline)) then ()
  else
    Raw_tools.rtimeline_set_default_track_height (Internal.widget_raw_rid timeline) (height)

let timeline_get_default_track_height timeline =
  if not ((Internal.is_valid_widget timeline)) then 0.0
  else
    Raw_tools.rtimeline_get_default_track_height (Internal.widget_raw_rid timeline)

let timeline_add_track timeline name =
  if not ((Internal.is_valid_widget timeline)) then 0
  else
    Raw_tools.rtimeline_add_track (Internal.widget_raw_rid timeline) (name)

let timeline_remove_track timeline track =
  if not ((Internal.is_valid_widget timeline)) then ()
  else
    Raw_tools.rtimeline_remove_track (Internal.widget_raw_rid timeline) (track)

let timeline_get_track_count timeline =
  if not ((Internal.is_valid_widget timeline)) then 0
  else
    Raw_tools.rtimeline_get_track_count (Internal.widget_raw_rid timeline)

let timeline_get_track timeline index =
  if not ((Internal.is_valid_widget timeline)) then 0
  else
    Raw_tools.rtimeline_get_track (Internal.widget_raw_rid timeline) (index)

let timeline_set_track_name timeline track name =
  if not ((Internal.is_valid_widget timeline)) then ()
  else
    Raw_tools.rtimeline_set_track_name (Internal.widget_raw_rid timeline) (track) (name)

let timeline_get_track_name timeline track =
  if not ((Internal.is_valid_widget timeline)) then ""
  else
    Raw_tools.rtimeline_get_track_name (Internal.widget_raw_rid timeline) (track)

let timeline_set_track_color timeline track ~r ~g ~b =
  if not ((Internal.is_valid_widget timeline)) then ()
  else
    Raw_tools.rtimeline_set_track_color (Internal.widget_raw_rid timeline) (track) ~r:(r) ~g:(g) ~b:(b)

let timeline_set_track_height timeline track height =
  if not ((Internal.is_valid_widget timeline)) then ()
  else
    Raw_tools.rtimeline_set_track_height (Internal.widget_raw_rid timeline) (track) (height)

let timeline_set_track_locked timeline track locked =
  if not ((Internal.is_valid_widget timeline)) then ()
  else
    Raw_tools.rtimeline_set_track_locked (Internal.widget_raw_rid timeline) (track) (locked)

let timeline_set_track_muted timeline track muted =
  if not ((Internal.is_valid_widget timeline)) then ()
  else
    Raw_tools.rtimeline_set_track_muted (Internal.widget_raw_rid timeline) (track) (muted)

let timeline_set_track_style timeline track ~property ~value =
  if not ((Internal.is_valid_widget timeline)) then false
  else
    Raw_tools.rtimeline_set_track_style (Internal.widget_raw_rid timeline) (track) ~property:(property) ~value:(value)

let timeline_is_track_muted timeline track =
  if not ((Internal.is_valid_widget timeline)) then false
  else
    Raw_tools.rtimeline_is_track_muted (Internal.widget_raw_rid timeline) (track)

let timeline_add_clip timeline track ~start ~length label =
  if not ((Internal.is_valid_widget timeline)) then 0
  else
    Raw_tools.rtimeline_add_clip (Internal.widget_raw_rid timeline) (track) ~start:(start) ~length:(length) (label)

let timeline_add_key timeline track time =
  if not ((Internal.is_valid_widget timeline)) then 0
  else
    Raw_tools.rtimeline_add_key (Internal.widget_raw_rid timeline) (track) (time)

let timeline_add_marker timeline time label =
  if not ((Internal.is_valid_widget timeline)) then 0
  else
    Raw_tools.rtimeline_add_marker (Internal.widget_raw_rid timeline) (time) (label)

let timeline_remove_item timeline item =
  if not ((Internal.is_valid_widget timeline)) then ()
  else
    Raw_tools.rtimeline_remove_item (Internal.widget_raw_rid timeline) (item)

let timeline_clear timeline =
  if not ((Internal.is_valid_widget timeline)) then ()
  else
    Raw_tools.rtimeline_clear (Internal.widget_raw_rid timeline)

let timeline_get_item_type timeline item =
  if not ((Internal.is_valid_widget timeline)) then Types.Timeline_item.of_int 0
  else
    let raw_value = Raw_tools.rtimeline_get_item_type (Internal.widget_raw_rid timeline) (item) in
    Types.Timeline_item.of_int raw_value

let timeline_get_item_track timeline item =
  if not ((Internal.is_valid_widget timeline)) then 0
  else
    Raw_tools.rtimeline_get_item_track (Internal.widget_raw_rid timeline) (item)

let timeline_get_item_start timeline item =
  if not ((Internal.is_valid_widget timeline)) then 0.0
  else
    Raw_tools.rtimeline_get_item_start (Internal.widget_raw_rid timeline) (item)

let timeline_get_item_length timeline item =
  if not ((Internal.is_valid_widget timeline)) then 0.0
  else
    Raw_tools.rtimeline_get_item_length (Internal.widget_raw_rid timeline) (item)

let timeline_set_item timeline ~item ~track ~start ~length =
  if not ((Internal.is_valid_widget timeline)) then ()
  else
    Raw_tools.rtimeline_set_item (Internal.widget_raw_rid timeline) ~item:(item) ~track:(track) ~start:(start) ~length:(length)

let timeline_set_item_label timeline item label =
  if not ((Internal.is_valid_widget timeline)) then ()
  else
    Raw_tools.rtimeline_set_item_label (Internal.widget_raw_rid timeline) (item) (label)

let timeline_get_item_label timeline item =
  if not ((Internal.is_valid_widget timeline)) then ""
  else
    Raw_tools.rtimeline_get_item_label (Internal.widget_raw_rid timeline) (item)

let timeline_set_item_color timeline item ~r ~g ~b =
  if not ((Internal.is_valid_widget timeline)) then ()
  else
    Raw_tools.rtimeline_set_item_color (Internal.widget_raw_rid timeline) (item) ~r:(r) ~g:(g) ~b:(b)

let timeline_set_item_style timeline item ~property ~value =
  if not ((Internal.is_valid_widget timeline)) then false
  else
    Raw_tools.rtimeline_set_item_style (Internal.widget_raw_rid timeline) (item) ~property:(property) ~value:(value)

let timeline_set_preset timeline preset =
  if not ((Internal.is_valid_widget timeline)) then ()
  else
    Raw_tools.rtimeline_set_preset (Internal.widget_raw_rid timeline) (Types.Visual_preset.to_int preset)

let timeline_get_preset timeline =
  if not ((Internal.is_valid_widget timeline)) then Types.Visual_preset.of_int 0
  else
    let raw_value = Raw_tools.rtimeline_get_preset (Internal.widget_raw_rid timeline) in
    Types.Visual_preset.of_int raw_value

let timeline_get_item_count timeline =
  if not ((Internal.is_valid_widget timeline)) then 0
  else
    Raw_tools.rtimeline_get_item_count (Internal.widget_raw_rid timeline)

let timeline_get_item timeline index =
  if not ((Internal.is_valid_widget timeline)) then 0
  else
    Raw_tools.rtimeline_get_item (Internal.widget_raw_rid timeline) (index)

let timeline_select timeline item add =
  if not ((Internal.is_valid_widget timeline)) then ()
  else
    Raw_tools.rtimeline_select (Internal.widget_raw_rid timeline) (item) (add)

let timeline_clear_selection timeline =
  if not ((Internal.is_valid_widget timeline)) then ()
  else
    Raw_tools.rtimeline_clear_selection (Internal.widget_raw_rid timeline)

let timeline_is_selected timeline item =
  if not ((Internal.is_valid_widget timeline)) then false
  else
    Raw_tools.rtimeline_is_selected (Internal.widget_raw_rid timeline) (item)

let timeline_get_selection_count timeline =
  if not ((Internal.is_valid_widget timeline)) then 0
  else
    Raw_tools.rtimeline_get_selection_count (Internal.widget_raw_rid timeline)

let timeline_get_selected timeline index =
  if not ((Internal.is_valid_widget timeline)) then 0
  else
    Raw_tools.rtimeline_get_selected (Internal.widget_raw_rid timeline) (index)

let node_graph_create () =
  let rid = Raw_tools.rnode_graph_create () in
  if Internal.is_valid_rid rid then
    Ok (Internal.widget_of_rid rid)
  else Error (Error.last_or "Rnode_graph_create")

let node_graph_add_node graph title ~x ~y =
  if not ((Internal.is_valid_widget graph)) then 0
  else
    Raw_tools.rnode_graph_add_node (Internal.widget_raw_rid graph) (title) ~x:(x) ~y:(y)

let node_graph_remove_node graph node =
  if not ((Internal.is_valid_widget graph)) then ()
  else
    Raw_tools.rnode_graph_remove_node (Internal.widget_raw_rid graph) (node)

let node_graph_clear graph =
  if not ((Internal.is_valid_widget graph)) then ()
  else
    Raw_tools.rnode_graph_clear (Internal.widget_raw_rid graph)

let node_graph_get_node_count graph =
  if not ((Internal.is_valid_widget graph)) then 0
  else
    Raw_tools.rnode_graph_get_node_count (Internal.widget_raw_rid graph)

let node_graph_get_node graph index =
  if not ((Internal.is_valid_widget graph)) then 0
  else
    Raw_tools.rnode_graph_get_node (Internal.widget_raw_rid graph) (index)

let node_graph_set_node_title graph node title =
  if not ((Internal.is_valid_widget graph)) then ()
  else
    Raw_tools.rnode_graph_set_node_title (Internal.widget_raw_rid graph) (node) (title)

let node_graph_get_node_title graph node =
  if not ((Internal.is_valid_widget graph)) then ""
  else
    Raw_tools.rnode_graph_get_node_title (Internal.widget_raw_rid graph) (node)

let node_graph_set_node_position graph node ~x ~y =
  if not ((Internal.is_valid_widget graph)) then ()
  else
    Raw_tools.rnode_graph_set_node_position (Internal.widget_raw_rid graph) (node) ~x:(x) ~y:(y)

let node_graph_get_node_position graph node =
  if not ((Internal.is_valid_widget graph)) then (0.0, 0.0)
  else
    Raw_tools.rnode_graph_get_node_position (Internal.widget_raw_rid graph) (node)

let node_graph_get_node_size graph node =
  if not ((Internal.is_valid_widget graph)) then (0.0, 0.0)
  else
    Raw_tools.rnode_graph_get_node_size (Internal.widget_raw_rid graph) (node)

let node_graph_set_node_color graph node ~r ~g ~b =
  if not ((Internal.is_valid_widget graph)) then ()
  else
    Raw_tools.rnode_graph_set_node_color (Internal.widget_raw_rid graph) (node) ~r:(r) ~g:(g) ~b:(b)

let node_graph_set_node_style graph node ~property ~value =
  if not ((Internal.is_valid_widget graph)) then false
  else
    Raw_tools.rnode_graph_set_node_style (Internal.widget_raw_rid graph) (node) ~property:(property) ~value:(value)

let node_graph_set_node_content graph node widget =
  if not ((Internal.is_valid_widget graph) && ((match widget with None -> true | Some value -> Internal.is_valid_widget value))) then ()
  else
    Raw_tools.rnode_graph_set_node_content (Internal.widget_raw_rid graph) (node) ((match widget with None -> Raven_common.Types.r_invalid_id | Some value -> Internal.widget_raw_rid value))

let node_graph_get_node_content graph node =
  if not ((Internal.is_valid_widget graph)) then None
  else
    let rid = Raw_tools.rnode_graph_get_node_content (Internal.widget_raw_rid graph) (node) in
    if Internal.is_valid_rid rid then
      Some (Internal.widget_of_rid rid)
    else None

let node_graph_set_node_name graph node name =
  if not ((Internal.is_valid_widget graph)) then ()
  else
    Raw_tools.rnode_graph_set_node_name (Internal.widget_raw_rid graph) (node) (name)

let node_graph_get_node_name graph node =
  if not ((Internal.is_valid_widget graph)) then ""
  else
    Raw_tools.rnode_graph_get_node_name (Internal.widget_raw_rid graph) (node)

let node_graph_find_node graph name =
  if not ((Internal.is_valid_widget graph)) then 0
  else
    Raw_tools.rnode_graph_find_node (Internal.widget_raw_rid graph) (name)

let node_graph_add_input graph node label type_ =
  if not ((Internal.is_valid_widget graph)) then 0
  else
    Raw_tools.rnode_graph_add_input (Internal.widget_raw_rid graph) (node) (label) (type_)

let node_graph_add_output graph node label type_ =
  if not ((Internal.is_valid_widget graph)) then 0
  else
    Raw_tools.rnode_graph_add_output (Internal.widget_raw_rid graph) (node) (label) (type_)

let node_graph_remove_pin graph pin =
  if not ((Internal.is_valid_widget graph)) then ()
  else
    Raw_tools.rnode_graph_remove_pin (Internal.widget_raw_rid graph) (pin)

let node_graph_get_pin_node graph pin =
  if not ((Internal.is_valid_widget graph)) then 0
  else
    Raw_tools.rnode_graph_get_pin_node (Internal.widget_raw_rid graph) (pin)

let node_graph_is_pin_output graph pin =
  if not ((Internal.is_valid_widget graph)) then false
  else
    Raw_tools.rnode_graph_is_pin_output (Internal.widget_raw_rid graph) (pin)

let node_graph_get_pin_label graph pin =
  if not ((Internal.is_valid_widget graph)) then ""
  else
    Raw_tools.rnode_graph_get_pin_label (Internal.widget_raw_rid graph) (pin)

let node_graph_get_pin_type graph pin =
  if not ((Internal.is_valid_widget graph)) then ""
  else
    Raw_tools.rnode_graph_get_pin_type (Internal.widget_raw_rid graph) (pin)

let node_graph_set_pin_name graph pin name =
  if not ((Internal.is_valid_widget graph)) then ()
  else
    Raw_tools.rnode_graph_set_pin_name (Internal.widget_raw_rid graph) (pin) (name)

let node_graph_find_pin graph node name =
  if not ((Internal.is_valid_widget graph)) then 0
  else
    Raw_tools.rnode_graph_find_pin (Internal.widget_raw_rid graph) (node) (name)

let node_graph_get_pin_position graph pin =
  if not ((Internal.is_valid_widget graph)) then (0.0, 0.0)
  else
    Raw_tools.rnode_graph_get_pin_position (Internal.widget_raw_rid graph) (pin)

let node_graph_get_input graph ~node ~index =
  if not ((Internal.is_valid_widget graph)) then 0
  else
    Raw_tools.rnode_graph_get_input (Internal.widget_raw_rid graph) ~node:(node) ~index:(index)

let node_graph_get_output graph ~node ~index =
  if not ((Internal.is_valid_widget graph)) then 0
  else
    Raw_tools.rnode_graph_get_output (Internal.widget_raw_rid graph) ~node:(node) ~index:(index)

let node_graph_set_type_color graph type_ ~r ~g ~b =
  if not ((Internal.is_valid_widget graph)) then ()
  else
    Raw_tools.rnode_graph_set_type_color (Internal.widget_raw_rid graph) (type_) ~r:(r) ~g:(g) ~b:(b)

let node_graph_set_type_style graph ~type_ ~property ~value =
  if not ((Internal.is_valid_widget graph)) then false
  else
    Raw_tools.rnode_graph_set_type_style (Internal.widget_raw_rid graph) ~type_:(type_) ~property:(property) ~value:(value)

let node_graph_set_pin_style graph pin ~property ~value =
  if not ((Internal.is_valid_widget graph)) then false
  else
    Raw_tools.rnode_graph_set_pin_style (Internal.widget_raw_rid graph) (pin) ~property:(property) ~value:(value)

let node_graph_connect graph ~output_pin ~input_pin =
  if not ((Internal.is_valid_widget graph)) then 0
  else
    Raw_tools.rnode_graph_connect (Internal.widget_raw_rid graph) ~output_pin:(output_pin) ~input_pin:(input_pin)

let node_graph_disconnect graph link =
  if not ((Internal.is_valid_widget graph)) then ()
  else
    Raw_tools.rnode_graph_disconnect (Internal.widget_raw_rid graph) (link)

let node_graph_get_link_count graph =
  if not ((Internal.is_valid_widget graph)) then 0
  else
    Raw_tools.rnode_graph_get_link_count (Internal.widget_raw_rid graph)

let node_graph_get_link graph index =
  if not ((Internal.is_valid_widget graph)) then 0
  else
    Raw_tools.rnode_graph_get_link (Internal.widget_raw_rid graph) (index)

let node_graph_get_link_output graph link =
  if not ((Internal.is_valid_widget graph)) then 0
  else
    Raw_tools.rnode_graph_get_link_output (Internal.widget_raw_rid graph) (link)

let node_graph_get_link_input graph link =
  if not ((Internal.is_valid_widget graph)) then 0
  else
    Raw_tools.rnode_graph_get_link_input (Internal.widget_raw_rid graph) (link)

let node_graph_get_input_link graph input_pin =
  if not ((Internal.is_valid_widget graph)) then 0
  else
    Raw_tools.rnode_graph_get_input_link (Internal.widget_raw_rid graph) (input_pin)

let node_graph_add_group graph title ~x ~y ~width ~height =
  if not ((Internal.is_valid_widget graph)) then 0
  else
    Raw_tools.rnode_graph_add_group (Internal.widget_raw_rid graph) (title) ~x:(x) ~y:(y) ~width:(width) ~height:(height)

let node_graph_remove_group graph group =
  if not ((Internal.is_valid_widget graph)) then ()
  else
    Raw_tools.rnode_graph_remove_group (Internal.widget_raw_rid graph) (group)

let node_graph_get_group_count graph =
  if not ((Internal.is_valid_widget graph)) then 0
  else
    Raw_tools.rnode_graph_get_group_count (Internal.widget_raw_rid graph)

let node_graph_get_group graph index =
  if not ((Internal.is_valid_widget graph)) then 0
  else
    Raw_tools.rnode_graph_get_group (Internal.widget_raw_rid graph) (index)

let node_graph_set_group_title graph group title =
  if not ((Internal.is_valid_widget graph)) then ()
  else
    Raw_tools.rnode_graph_set_group_title (Internal.widget_raw_rid graph) (group) (title)

let node_graph_get_group_title graph group =
  if not ((Internal.is_valid_widget graph)) then ""
  else
    Raw_tools.rnode_graph_get_group_title (Internal.widget_raw_rid graph) (group)

let node_graph_set_group_rect graph group ~x ~y ~width ~height =
  if not ((Internal.is_valid_widget graph)) then ()
  else
    Raw_tools.rnode_graph_set_group_rect (Internal.widget_raw_rid graph) (group) ~x:(x) ~y:(y) ~width:(width) ~height:(height)

let node_graph_get_group_rect graph group =
  if not ((Internal.is_valid_widget graph)) then (0.0, 0.0, 0.0, 0.0)
  else
    Raw_tools.rnode_graph_get_group_rect (Internal.widget_raw_rid graph) (group)

let node_graph_set_group_color graph group ~r ~g ~b =
  if not ((Internal.is_valid_widget graph)) then ()
  else
    Raw_tools.rnode_graph_set_group_color (Internal.widget_raw_rid graph) (group) ~r:(r) ~g:(g) ~b:(b)

let node_graph_is_group_selected graph group =
  if not ((Internal.is_valid_widget graph)) then false
  else
    Raw_tools.rnode_graph_is_group_selected (Internal.widget_raw_rid graph) (group)

let node_graph_get_group_at graph ~x ~y =
  if not ((Internal.is_valid_widget graph)) then 0
  else
    Raw_tools.rnode_graph_get_group_at (Internal.widget_raw_rid graph) ~x:(x) ~y:(y)

let node_graph_set_view graph ~center_x ~center_y ~zoom =
  if not ((Internal.is_valid_widget graph)) then ()
  else
    Raw_tools.rnode_graph_set_view (Internal.widget_raw_rid graph) ~center_x:(center_x) ~center_y:(center_y) ~zoom:(zoom)

let node_graph_get_view graph =
  if not ((Internal.is_valid_widget graph)) then (0.0, 0.0, 0.0)
  else
    Raw_tools.rnode_graph_get_view (Internal.widget_raw_rid graph)

let node_graph_to_canvas graph ~x ~y =
  if not ((Internal.is_valid_widget graph)) then (0.0, 0.0)
  else
    Raw_tools.rnode_graph_to_canvas (Internal.widget_raw_rid graph) ~x:(x) ~y:(y)

let node_graph_from_canvas graph ~canvas_x ~canvas_y =
  if not ((Internal.is_valid_widget graph)) then (0.0, 0.0)
  else
    Raw_tools.rnode_graph_from_canvas (Internal.widget_raw_rid graph) ~canvas_x:(canvas_x) ~canvas_y:(canvas_y)

let node_graph_frame_all graph =
  if not ((Internal.is_valid_widget graph)) then ()
  else
    Raw_tools.rnode_graph_frame_all (Internal.widget_raw_rid graph)

let node_graph_set_grid_visible graph visible =
  if not ((Internal.is_valid_widget graph)) then ()
  else
    Raw_tools.rnode_graph_set_grid_visible (Internal.widget_raw_rid graph) (visible)

let node_graph_set_minimap graph visible =
  if not ((Internal.is_valid_widget graph)) then ()
  else
    Raw_tools.rnode_graph_set_minimap (Internal.widget_raw_rid graph) (visible)

let node_graph_get_minimap graph =
  if not ((Internal.is_valid_widget graph)) then false
  else
    Raw_tools.rnode_graph_get_minimap (Internal.widget_raw_rid graph)

let node_graph_set_flow_visible graph visible =
  if not ((Internal.is_valid_widget graph)) then ()
  else
    Raw_tools.rnode_graph_set_flow_visible (Internal.widget_raw_rid graph) (visible)

let node_graph_set_read_only graph read_only =
  if not ((Internal.is_valid_widget graph)) then ()
  else
    Raw_tools.rnode_graph_set_read_only (Internal.widget_raw_rid graph) (read_only)

let node_graph_set_preset graph preset =
  if not ((Internal.is_valid_widget graph)) then ()
  else
    Raw_tools.rnode_graph_set_preset (Internal.widget_raw_rid graph) (Types.Visual_preset.to_int preset)

let node_graph_get_preset graph =
  if not ((Internal.is_valid_widget graph)) then Types.Visual_preset.of_int 0
  else
    let raw_value = Raw_tools.rnode_graph_get_preset (Internal.widget_raw_rid graph) in
    Types.Visual_preset.of_int raw_value

let node_graph_select_node graph node add =
  if not ((Internal.is_valid_widget graph)) then ()
  else
    Raw_tools.rnode_graph_select_node (Internal.widget_raw_rid graph) (node) (add)

let node_graph_clear_selection graph =
  if not ((Internal.is_valid_widget graph)) then ()
  else
    Raw_tools.rnode_graph_clear_selection (Internal.widget_raw_rid graph)

let node_graph_is_node_selected graph node =
  if not ((Internal.is_valid_widget graph)) then false
  else
    Raw_tools.rnode_graph_is_node_selected (Internal.widget_raw_rid graph) (node)

let node_graph_get_selection_count graph =
  if not ((Internal.is_valid_widget graph)) then 0
  else
    Raw_tools.rnode_graph_get_selection_count (Internal.widget_raw_rid graph)

let node_graph_get_selected_node graph index =
  if not ((Internal.is_valid_widget graph)) then 0
  else
    Raw_tools.rnode_graph_get_selected_node (Internal.widget_raw_rid graph) (index)

let node_graph_get_node_at graph ~x ~y =
  if not ((Internal.is_valid_widget graph)) then 0
  else
    Raw_tools.rnode_graph_get_node_at (Internal.widget_raw_rid graph) ~x:(x) ~y:(y)

let node_graph_get_pin_at graph ~x ~y =
  if not ((Internal.is_valid_widget graph)) then 0
  else
    Raw_tools.rnode_graph_get_pin_at (Internal.widget_raw_rid graph) ~x:(x) ~y:(y)

let node_graph_get_link_at graph ~x ~y =
  if not ((Internal.is_valid_widget graph)) then 0
  else
    Raw_tools.rnode_graph_get_link_at (Internal.widget_raw_rid graph) ~x:(x) ~y:(y)

let node_graph_set_pin_multiple graph pin multiple =
  if not ((Internal.is_valid_widget graph)) then ()
  else
    Raw_tools.rnode_graph_set_pin_multiple (Internal.widget_raw_rid graph) (pin) (multiple)

let node_graph_set_node_active graph node active =
  if not ((Internal.is_valid_widget graph)) then ()
  else
    Raw_tools.rnode_graph_set_node_active (Internal.widget_raw_rid graph) (node) (active)

let node_graph_set_node_active_color graph node ~r ~g ~b =
  if not ((Internal.is_valid_widget graph)) then ()
  else
    Raw_tools.rnode_graph_set_node_active_color (Internal.widget_raw_rid graph) (node) ~r:(r) ~g:(g) ~b:(b)

let node_graph_set_node_deletable graph node deletable =
  if not ((Internal.is_valid_widget graph)) then ()
  else
    Raw_tools.rnode_graph_set_node_deletable (Internal.widget_raw_rid graph) (node) (deletable)

let node_graph_set_node_shown graph node =
  if not ((Internal.is_valid_widget graph)) then ()
  else
    Raw_tools.rnode_graph_set_node_shown (Internal.widget_raw_rid graph) (node)

let node_graph_set_link_shown graph link =
  if not ((Internal.is_valid_widget graph)) then ()
  else
    Raw_tools.rnode_graph_set_link_shown (Internal.widget_raw_rid graph) (link)

let node_graph_set_node_icon graph node texture =
  if not ((Internal.is_valid_widget graph) && ((match texture with None -> true | Some value -> Internal.is_valid_texture value))) then ()
  else
    Raw_tools.rnode_graph_set_node_icon (Internal.widget_raw_rid graph) (node) ((match texture with None -> Raven_common.Types.r_invalid_id | Some value -> Internal.texture_raw_rid value))

let node_graph_set_node_badge graph node text =
  if not ((Internal.is_valid_widget graph)) then ()
  else
    Raw_tools.rnode_graph_set_node_badge (Internal.widget_raw_rid graph) (node) (text)

let node_graph_set_pin_tag graph pin text =
  if not ((Internal.is_valid_widget graph)) then ()
  else
    Raw_tools.rnode_graph_set_pin_tag (Internal.widget_raw_rid graph) (pin) (text)

let node_graph_set_link_hidden graph link hidden =
  if not ((Internal.is_valid_widget graph)) then ()
  else
    Raw_tools.rnode_graph_set_link_hidden (Internal.widget_raw_rid graph) (link) (hidden)

let node_graph_set_pin_emphasis graph ~pin ~emphasis =
  if not ((Internal.is_valid_widget graph)) then ()
  else
    Raw_tools.rnode_graph_set_pin_emphasis (Internal.widget_raw_rid graph) ~pin:(pin) ~emphasis:(emphasis)

let node_graph_get_tag_at graph ~x ~y =
  if not ((Internal.is_valid_widget graph)) then 0
  else
    Raw_tools.rnode_graph_get_tag_at (Internal.widget_raw_rid graph) ~x:(x) ~y:(y)

let node_graph_set_pin_tag_lit graph pin lit =
  if not ((Internal.is_valid_widget graph)) then ()
  else
    Raw_tools.rnode_graph_set_pin_tag_lit (Internal.widget_raw_rid graph) (pin) (lit)

let node_graph_set_pin_label_width graph width =
  if not ((Internal.is_valid_widget graph)) then ()
  else
    Raw_tools.rnode_graph_set_pin_label_width (Internal.widget_raw_rid graph) (width)

let node_graph_get_pin_label_width graph =
  if not ((Internal.is_valid_widget graph)) then 0.0
  else
    Raw_tools.rnode_graph_get_pin_label_width (Internal.widget_raw_rid graph)

let node_graph_set_node_badge_color graph node ~r ~g ~b =
  if not ((Internal.is_valid_widget graph)) then ()
  else
    Raw_tools.rnode_graph_set_node_badge_color (Internal.widget_raw_rid graph) (node) ~r:(r) ~g:(g) ~b:(b)

let block_editor_create () =
  let rid = Raw_tools.rblock_editor_create () in
  if Internal.is_valid_rid rid then
    Ok (Internal.widget_of_rid rid)
  else Error (Error.last_or "Rblock_editor_create")

let block_editor_add_kind editor ~name ~label shape category =
  if not ((Internal.is_valid_widget editor)) then 0
  else
    Raw_tools.rblock_editor_add_kind (Internal.widget_raw_rid editor) ~name:(name) ~label:(label) (Types.Block_shape.to_int shape) (category)

let block_editor_set_category_color editor category ~r ~g ~b =
  if not ((Internal.is_valid_widget editor)) then ()
  else
    Raw_tools.rblock_editor_set_category_color (Internal.widget_raw_rid editor) (category) ~r:(r) ~g:(g) ~b:(b)

let block_editor_set_palette_visible editor visible =
  if not ((Internal.is_valid_widget editor)) then ()
  else
    Raw_tools.rblock_editor_set_palette_visible (Internal.widget_raw_rid editor) (visible)

let block_editor_add_block editor kind ~x ~y =
  if not ((Internal.is_valid_widget editor)) then 0
  else
    Raw_tools.rblock_editor_add_block (Internal.widget_raw_rid editor) (kind) ~x:(x) ~y:(y)

let block_editor_remove_block editor block =
  if not ((Internal.is_valid_widget editor)) then ()
  else
    Raw_tools.rblock_editor_remove_block (Internal.widget_raw_rid editor) (block)

let block_editor_clear editor =
  if not ((Internal.is_valid_widget editor)) then ()
  else
    Raw_tools.rblock_editor_clear (Internal.widget_raw_rid editor)

let block_editor_attach editor ~block ~target ~place ~index =
  if not ((Internal.is_valid_widget editor)) then false
  else
    Raw_tools.rblock_editor_attach (Internal.widget_raw_rid editor) ~block:(block) ~target:(target) ~place:(Types.Block_place.to_int place) ~index:(index)

let block_editor_detach editor block ~x ~y =
  if not ((Internal.is_valid_widget editor)) then ()
  else
    Raw_tools.rblock_editor_detach (Internal.widget_raw_rid editor) (block) ~x:(x) ~y:(y)

let block_editor_get_script_count editor =
  if not ((Internal.is_valid_widget editor)) then 0
  else
    Raw_tools.rblock_editor_get_script_count (Internal.widget_raw_rid editor)

let block_editor_get_script editor index =
  if not ((Internal.is_valid_widget editor)) then 0
  else
    Raw_tools.rblock_editor_get_script (Internal.widget_raw_rid editor) (index)

let block_editor_get_kind editor block =
  if not ((Internal.is_valid_widget editor)) then None
  else
    Raw_tools.rblock_editor_get_kind (Internal.widget_raw_rid editor) (block)

let block_editor_get_next editor block =
  if not ((Internal.is_valid_widget editor)) then 0
  else
    Raw_tools.rblock_editor_get_next (Internal.widget_raw_rid editor) (block)

let block_editor_get_mouth_count editor block =
  if not ((Internal.is_valid_widget editor)) then 0
  else
    Raw_tools.rblock_editor_get_mouth_count (Internal.widget_raw_rid editor) (block)

let block_editor_get_body editor ~block ~mouth =
  if not ((Internal.is_valid_widget editor)) then 0
  else
    Raw_tools.rblock_editor_get_body (Internal.widget_raw_rid editor) ~block:(block) ~mouth:(mouth)

let block_editor_get_slot_count editor block =
  if not ((Internal.is_valid_widget editor)) then 0
  else
    Raw_tools.rblock_editor_get_slot_count (Internal.widget_raw_rid editor) (block)

let block_editor_get_input editor ~block ~slot =
  if not ((Internal.is_valid_widget editor)) then 0
  else
    Raw_tools.rblock_editor_get_input (Internal.widget_raw_rid editor) ~block:(block) ~slot:(slot)

let block_editor_get_value editor ~block ~slot =
  if not ((Internal.is_valid_widget editor)) then None
  else
    Raw_tools.rblock_editor_get_value (Internal.widget_raw_rid editor) ~block:(block) ~slot:(slot)

let block_editor_set_value editor ~block ~slot value =
  if not ((Internal.is_valid_widget editor)) then ()
  else
    Raw_tools.rblock_editor_set_value (Internal.widget_raw_rid editor) ~block:(block) ~slot:(slot) (value)

let block_editor_get_parent editor block =
  if not ((Internal.is_valid_widget editor)) then (0, 0, 0)
  else
    Raw_tools.rblock_editor_get_parent (Internal.widget_raw_rid editor) (block)

let block_editor_get_position editor block =
  if not ((Internal.is_valid_widget editor)) then (0.0, 0.0)
  else
    Raw_tools.rblock_editor_get_position (Internal.widget_raw_rid editor) (block)

let block_editor_set_block_glow editor block glow =
  if not ((Internal.is_valid_widget editor)) then ()
  else
    Raw_tools.rblock_editor_set_block_glow (Internal.widget_raw_rid editor) (block) (glow)

let block_editor_save editor =
  if not ((Internal.is_valid_widget editor)) then ""
  else
    Raw_tools.rblock_editor_save (Internal.widget_raw_rid editor)

let block_editor_load editor text =
  if not ((Internal.is_valid_widget editor)) then 0
  else
    Raw_tools.rblock_editor_load (Internal.widget_raw_rid editor) (text)

let block_editor_set_slot_options editor kind slot options =
  if not ((Internal.is_valid_widget editor)) then ()
  else
    Raw_tools.rblock_editor_set_slot_options (Internal.widget_raw_rid editor) (kind) (slot) (options)

let block_editor_set_kind_visible editor kind visible =
  if not ((Internal.is_valid_widget editor)) then ()
  else
    Raw_tools.rblock_editor_set_kind_visible (Internal.widget_raw_rid editor) (kind) (visible)

let block_editor_set_kind_label editor ~kind ~label =
  if not ((Internal.is_valid_widget editor)) then false
  else
    Raw_tools.rblock_editor_set_kind_label (Internal.widget_raw_rid editor) ~kind:(kind) ~label:(label)

let block_editor_set_block_deletable editor block deletable =
  if not ((Internal.is_valid_widget editor)) then ()
  else
    Raw_tools.rblock_editor_set_block_deletable (Internal.widget_raw_rid editor) (block) (deletable)

let block_editor_get_selection_count editor =
  if not ((Internal.is_valid_widget editor)) then 0
  else
    Raw_tools.rblock_editor_get_selection_count (Internal.widget_raw_rid editor)

let block_editor_get_selected editor index =
  if not ((Internal.is_valid_widget editor)) then 0
  else
    Raw_tools.rblock_editor_get_selected (Internal.widget_raw_rid editor) (index)

let block_editor_select editor block add =
  if not ((Internal.is_valid_widget editor)) then ()
  else
    Raw_tools.rblock_editor_select (Internal.widget_raw_rid editor) (block) (add)

let block_editor_get_view editor =
  if not ((Internal.is_valid_widget editor)) then (0.0, 0.0, 0.0)
  else
    Raw_tools.rblock_editor_get_view (Internal.widget_raw_rid editor)

let block_editor_set_view editor ~x ~y ~zoom =
  if not ((Internal.is_valid_widget editor)) then ()
  else
    Raw_tools.rblock_editor_set_view (Internal.widget_raw_rid editor) ~x:(x) ~y:(y) ~zoom:(zoom)

let diff_count_changes ~left ~right flags =
  Raw_tools.rdiff_count_changes ~left:(left) ~right:(right) (Types.Diff_flags.to_int flags)

let diff_view_create () =
  let rid = Raw_tools.rdiff_view_create () in
  if Internal.is_valid_rid rid then
    Ok (Internal.widget_of_rid rid)
  else Error (Error.last_or "Rdiff_view_create")

let diff_view_set_texts diff_view ~left ~right =
  if not ((Internal.is_valid_widget diff_view)) then ()
  else
    Raw_tools.rdiff_view_set_texts (Internal.widget_raw_rid diff_view) ~left:(left) ~right:(right)

let diff_view_set_names diff_view ~left_name ~right_name =
  if not ((Internal.is_valid_widget diff_view)) then ()
  else
    Raw_tools.rdiff_view_set_names (Internal.widget_raw_rid diff_view) ~left_name:(left_name) ~right_name:(right_name)

let diff_view_load_files diff_view ~left_path ~right_path =
  if not ((Internal.is_valid_widget diff_view)) then false
  else
    Raw_tools.rdiff_view_load_files (Internal.widget_raw_rid diff_view) ~left_path:(left_path) ~right_path:(right_path)

let diff_view_set_patch diff_view patch =
  if not ((Internal.is_valid_widget diff_view)) then false
  else
    Raw_tools.rdiff_view_set_patch (Internal.widget_raw_rid diff_view) (patch)

let diff_view_set_mode diff_view mode =
  if not ((Internal.is_valid_widget diff_view)) then ()
  else
    Raw_tools.rdiff_view_set_mode (Internal.widget_raw_rid diff_view) (Types.Diff_view_mode.to_int mode)

let diff_view_get_mode diff_view =
  if not ((Internal.is_valid_widget diff_view)) then Types.Diff_view_mode.of_int 0
  else
    let raw_value = Raw_tools.rdiff_view_get_mode (Internal.widget_raw_rid diff_view) in
    Types.Diff_view_mode.of_int raw_value

let diff_view_set_context diff_view lines =
  if not ((Internal.is_valid_widget diff_view)) then ()
  else
    Raw_tools.rdiff_view_set_context (Internal.widget_raw_rid diff_view) (lines)

let diff_view_get_context diff_view =
  if not ((Internal.is_valid_widget diff_view)) then 0
  else
    Raw_tools.rdiff_view_get_context (Internal.widget_raw_rid diff_view)

let diff_view_set_flags diff_view flags =
  if not ((Internal.is_valid_widget diff_view)) then ()
  else
    Raw_tools.rdiff_view_set_flags (Internal.widget_raw_rid diff_view) (Types.Diff_flags.to_int flags)

let diff_view_get_flags diff_view =
  if not ((Internal.is_valid_widget diff_view)) then Types.Diff_flags.of_int 0
  else
    let raw_value = Raw_tools.rdiff_view_get_flags (Internal.widget_raw_rid diff_view) in
    Types.Diff_flags.of_int raw_value

let diff_view_set_word_diff diff_view enabled =
  if not ((Internal.is_valid_widget diff_view)) then ()
  else
    Raw_tools.rdiff_view_set_word_diff (Internal.widget_raw_rid diff_view) (enabled)

let diff_view_set_line_numbers diff_view visible =
  if not ((Internal.is_valid_widget diff_view)) then ()
  else
    Raw_tools.rdiff_view_set_line_numbers (Internal.widget_raw_rid diff_view) (visible)

let diff_view_set_language diff_view language =
  if not ((Internal.is_valid_widget diff_view)) then ()
  else
    Raw_tools.rdiff_view_set_language (Internal.widget_raw_rid diff_view) (language)

let diff_view_get_change_count diff_view =
  if not ((Internal.is_valid_widget diff_view)) then 0
  else
    Raw_tools.rdiff_view_get_change_count (Internal.widget_raw_rid diff_view)

let diff_view_get_change diff_view change =
  if not ((Internal.is_valid_widget diff_view)) then (false, 0, 0, 0, 0)
  else
    Raw_tools.rdiff_view_get_change (Internal.widget_raw_rid diff_view) (change)

let diff_view_go_to_change diff_view change =
  if not ((Internal.is_valid_widget diff_view)) then ()
  else
    Raw_tools.rdiff_view_go_to_change (Internal.widget_raw_rid diff_view) (change)

let diff_view_get_current_change diff_view =
  if not ((Internal.is_valid_widget diff_view)) then 0
  else
    Raw_tools.rdiff_view_get_current_change (Internal.widget_raw_rid diff_view)

let diff_view_next_change diff_view =
  if not ((Internal.is_valid_widget diff_view)) then 0
  else
    Raw_tools.rdiff_view_next_change (Internal.widget_raw_rid diff_view)

let diff_view_prev_change diff_view =
  if not ((Internal.is_valid_widget diff_view)) then 0
  else
    Raw_tools.rdiff_view_prev_change (Internal.widget_raw_rid diff_view)

let diff_view_get_row_count diff_view =
  if not ((Internal.is_valid_widget diff_view)) then 0
  else
    Raw_tools.rdiff_view_get_row_count (Internal.widget_raw_rid diff_view)

let diff_view_get_row diff_view row =
  if not ((Internal.is_valid_widget diff_view)) then (Types.Diff_row_kind.of_int 0, 0, 0)
  else
    let (value_0, value_1, value_2) = Raw_tools.rdiff_view_get_row (Internal.widget_raw_rid diff_view) (row) in
    ((Types.Diff_row_kind.of_int value_0), (value_1), (value_2))

let diff_view_get_row_text diff_view ~row ~side =
  if not ((Internal.is_valid_widget diff_view)) then ""
  else
    Raw_tools.rdiff_view_get_row_text (Internal.widget_raw_rid diff_view) ~row:(row) ~side:(Types.Diff_side.to_int side)

let diff_view_expand diff_view row =
  if not ((Internal.is_valid_widget diff_view)) then false
  else
    Raw_tools.rdiff_view_expand (Internal.widget_raw_rid diff_view) (row)

let diff_view_get_first_visible_row diff_view =
  if not ((Internal.is_valid_widget diff_view)) then 0
  else
    Raw_tools.rdiff_view_get_first_visible_row (Internal.widget_raw_rid diff_view)

let diff_view_scroll_to_row diff_view row =
  if not ((Internal.is_valid_widget diff_view)) then ()
  else
    Raw_tools.rdiff_view_scroll_to_row (Internal.widget_raw_rid diff_view) (row)

let diff_view_add_annotation diff_view ~side ~line text =
  if not ((Internal.is_valid_widget diff_view)) then ()
  else
    Raw_tools.rdiff_view_add_annotation (Internal.widget_raw_rid diff_view) ~side:(Types.Diff_side.to_int side) ~line:(line) (text)

let diff_view_clear_annotations diff_view =
  if not ((Internal.is_valid_widget diff_view)) then ()
  else
    Raw_tools.rdiff_view_clear_annotations (Internal.widget_raw_rid diff_view)

let diff_view_get_selected_text diff_view =
  if not ((Internal.is_valid_widget diff_view)) then ""
  else
    Raw_tools.rdiff_view_get_selected_text (Internal.widget_raw_rid diff_view)

let mermaid_view_create source =
  let rid = Raw_tools.rmermaid_view_create (source) in
  if Internal.is_valid_rid rid then
    Ok (Internal.widget_of_rid rid)
  else Error (Error.last_or "Rmermaid_view_create")

let mermaid_view_set_source view source =
  if not ((Internal.is_valid_widget view)) then ()
  else
    Raw_tools.rmermaid_view_set_source (Internal.widget_raw_rid view) (source)

let mermaid_view_get_source view =
  if not ((Internal.is_valid_widget view)) then ""
  else
    Raw_tools.rmermaid_view_get_source (Internal.widget_raw_rid view)

let mermaid_view_load_file view path =
  if not ((Internal.is_valid_widget view)) then false
  else
    Raw_tools.rmermaid_view_load_file (Internal.widget_raw_rid view) (path)

let mermaid_view_get_kind view =
  if not ((Internal.is_valid_widget view)) then Types.Mermaid_kind.of_int 0
  else
    let raw_value = Raw_tools.rmermaid_view_get_kind (Internal.widget_raw_rid view) in
    Types.Mermaid_kind.of_int raw_value

let mermaid_view_get_error_line view =
  if not ((Internal.is_valid_widget view)) then 0
  else
    Raw_tools.rmermaid_view_get_error_line (Internal.widget_raw_rid view)

let mermaid_view_get_error view =
  if not ((Internal.is_valid_widget view)) then ""
  else
    Raw_tools.rmermaid_view_get_error (Internal.widget_raw_rid view)

let mermaid_view_get_summary view =
  if not ((Internal.is_valid_widget view)) then ""
  else
    Raw_tools.rmermaid_view_get_summary (Internal.widget_raw_rid view)

let mermaid_view_get_node_count view =
  if not ((Internal.is_valid_widget view)) then 0
  else
    Raw_tools.rmermaid_view_get_node_count (Internal.widget_raw_rid view)

let mermaid_view_get_node view index =
  if not ((Internal.is_valid_widget view)) then (false, None, None, 0.0, 0.0, 0.0, 0.0)
  else
    Raw_tools.rmermaid_view_get_node (Internal.widget_raw_rid view) (index)

let mermaid_view_get_edge_count view =
  if not ((Internal.is_valid_widget view)) then 0
  else
    Raw_tools.rmermaid_view_get_edge_count (Internal.widget_raw_rid view)

let mermaid_view_get_edge view index =
  if not ((Internal.is_valid_widget view)) then (0, 0, 0, None)
  else
    Raw_tools.rmermaid_view_get_edge (Internal.widget_raw_rid view) (index)

let mermaid_view_get_diagram_size view =
  if not ((Internal.is_valid_widget view)) then (0.0, 0.0)
  else
    Raw_tools.rmermaid_view_get_diagram_size (Internal.widget_raw_rid view)

let mermaid_view_set_fit view fit =
  if not ((Internal.is_valid_widget view)) then ()
  else
    Raw_tools.rmermaid_view_set_fit (Internal.widget_raw_rid view) (Types.Mermaid_fit.to_int fit)

let mermaid_view_get_fit view =
  if not ((Internal.is_valid_widget view)) then Types.Mermaid_fit.of_int 0
  else
    let raw_value = Raw_tools.rmermaid_view_get_fit (Internal.widget_raw_rid view) in
    Types.Mermaid_fit.of_int raw_value

let mermaid_view_set_zoom view zoom =
  if not ((Internal.is_valid_widget view)) then ()
  else
    Raw_tools.rmermaid_view_set_zoom (Internal.widget_raw_rid view) (zoom)

let mermaid_view_get_zoom view =
  if not ((Internal.is_valid_widget view)) then 0.0
  else
    Raw_tools.rmermaid_view_get_zoom (Internal.widget_raw_rid view)

let mermaid_view_get_scale view =
  if not ((Internal.is_valid_widget view)) then 0.0
  else
    Raw_tools.rmermaid_view_get_scale (Internal.widget_raw_rid view)

let mermaid_view_save_png view path =
  if not ((Internal.is_valid_widget view)) then false
  else
    Raw_tools.rmermaid_view_save_png (Internal.widget_raw_rid view) (path)

let mermaid_view_save_svg view path =
  if not ((Internal.is_valid_widget view)) then false
  else
    Raw_tools.rmermaid_view_save_svg (Internal.widget_raw_rid view) (path)

let mermaid_check source =
  let (value_0, value_1) = Raw_tools.rmermaid_check (source) in
  ((Types.Mermaid_kind.of_int value_0), (value_1))
