(* Generated from the C headers by tools/bindgen (Raven 0.3): do not edit. *)
[@@@warning "-33"]

open Ctypes
open Raven_common.Types

val rcolor_picker_create : unit -> rid

(** Sets the color (0..1 each). The callback is not called. *)
val rcolor_picker_set_color : rid -> r:float -> g:float -> b:float -> a:float -> unit

(** Returns (r, g, b, a). *)
val rcolor_picker_get_color : rid -> float * float * float * float

(** The same color as hue (0..360), saturation and value (0..1).
    The picker remembers the hue of a gray and the saturation of black,
    which red, green and blue cannot tell.
*)
val rcolor_picker_set_hsv : rid -> hue:float -> saturation:float -> value:float -> unit

(** Returns (hue, saturation, value). *)
val rcolor_picker_get_hsv : rid -> float * float * float

(** Sets the color from text: "#RGB", "#RRGGBB", "#RRGGBBAA" (the
    '#' may be left out) or one of the color names of the XML attributes.
    A code without opacity leaves the opacity as it is.
    Returns: R_FALSE when the text is not a color (the color is unchanged).
*)
val rcolor_picker_set_hex : rid -> string -> bool

(** Returns: "#RRGGBB", or "#RRGGBBAA" when the opacity is shown and not full. Valid until the color changes. *)
val rcolor_picker_get_hex : rid -> string

(** R_TRUE (default) shows the opacity strip and the fourth number. R_FALSE: colors are opaque. *)
val rcolor_picker_set_alpha_enabled : rid -> bool -> unit

(** The color shown next to the current one, to compare with what
    was there before: clicking it comes back to it. Rcolor_picker_set_color
    does not change it; a popup picker takes it when it opens.
*)
val rcolor_picker_set_previous_color : rid -> r:float -> g:float -> b:float -> a:float -> unit

(** Adds a color to the row of swatches: one click takes it. *)
val rcolor_picker_add_swatch : rid -> r:float -> g:float -> b:float -> a:float -> unit

val rcolor_picker_clear_swatches : rid -> unit

val rcolor_picker_get_swatch_count : rid -> int

(** R_TRUE turns the widget into a swatch that opens the picker in a popup. *)
val rcolor_picker_set_popup : rid -> bool -> unit

(** R_TRUE hides the code and the numbers: only the square, the strips and the swatches. *)
val rcolor_picker_set_compact : rid -> bool -> unit

val rcolor_picker_set_changed_callback : rid -> r_color_changed_callback option -> unit ptr -> unit

(** Red, green, blue (0..1) to hue (0..360), saturation, value (0..1).

    Returns (hue, saturation, value).
*)
val rcolor_rgb_to_hsv : r:float -> g:float -> b:float -> float * float * float

(** Returns (r, g, b). *)
val rcolor_hsv_to_rgb : hue:float -> saturation:float -> value:float -> float * float * float

val rtimeline_create : unit -> rid

(** Length of the sequence. The view and the playhead stay within 0 .. duration. *)
val rtimeline_set_duration : rid -> float -> unit

val rtimeline_get_duration : rid -> float

(** Moves the playhead. The time callback is not called. *)
val rtimeline_set_time : rid -> float -> unit

val rtimeline_get_time : rid -> float

(** Frames per second. With a frame rate the ruler counts in
    frames ("2:12" is second 2, frame 12) and everything snaps to frames;
    0 (default) counts in seconds and snaps to the marks of the ruler.
*)
val rtimeline_set_frame_rate : rid -> float -> unit

val rtimeline_get_frame_rate : rid -> float

(** R_FALSE lets items be placed anywhere (holding Alt while dragging does it for one move). *)
val rtimeline_set_snapping : rid -> bool -> unit

(** The part of the sequence that is shown. Zooming is showing less. *)
val rtimeline_set_view : rid -> start:float -> end_:float -> unit

(** Returns (start, end). *)
val rtimeline_get_view : rid -> float * float

(** Makes the playhead run by itself, at the speed of the clock,
    calling the time callback at each frame; at the end it stops, or
    starts again with Rtimeline_set_loop.
*)
val rtimeline_set_playing : rid -> bool -> unit

val rtimeline_is_playing : rid -> bool

val rtimeline_set_loop : rid -> bool -> unit

(** Width of the column of the names of the tracks. 0 (default): fits the longest name. *)
val rtimeline_set_header_width : rid -> float -> unit

(** Returns: The width of the column of the names, as laid out now. *)
val rtimeline_get_header_width : rid -> float

(** Height of the ruler of time (and of the markers' flags band). 0 (default): automatic. *)
val rtimeline_set_ruler_height : rid -> float -> unit

val rtimeline_get_ruler_height : rid -> float

(** Height of the tracks that have none of their own (Rtimeline_set_track_height). 0 (default): automatic. *)
val rtimeline_set_default_track_height : rid -> float -> unit

val rtimeline_get_default_track_height : rid -> float

(** Returns: The track, or 0. Tracks are shown in the order they were added. *)
val rtimeline_add_track : rid -> string -> int

(** Removes a track and everything on it. *)
val rtimeline_remove_track : rid -> int -> unit

val rtimeline_get_track_count : rid -> int

(** Returns: The index-th track from the top, or 0. *)
val rtimeline_get_track : rid -> int -> int

val rtimeline_set_track_name : rid -> int -> string -> unit

val rtimeline_get_track_name : rid -> int -> string

(** Color of the clips and keys of the track that have none of their own. *)
val rtimeline_set_track_color : rid -> int -> r:float -> g:float -> b:float -> unit

(** Height of the track in logical units; 0 = the default. *)
val rtimeline_set_track_height : rid -> int -> float -> unit

(** A locked track shows its items but does not let the user change them. *)
val rtimeline_set_track_locked : rid -> int -> bool -> unit

(** A muted track is drawn dimmed; what muting means is up to the application. *)
val rtimeline_set_track_muted : rid -> int -> bool -> unit

(** A property of the look of a track: "ClipStyle" (Solid,
    Gradient, Tint, Outline), "KeyShape" (Diamond, Circle, Square...),
    "KeySize", "ClipRadius", "Background" (its lane), or a part and a
    property ("Clip.Glow", "Key.BorderColor"). "" or "Default" gives back
    the one of the timeline.
    Returns: R_FALSE when the name or the value is not one.
*)
val rtimeline_set_track_style : rid -> int -> property:string -> value:string -> bool

val rtimeline_is_track_muted : rid -> int -> bool

(** Returns: The clip, or 0 when the track does not exist. *)
val rtimeline_add_clip : rid -> int -> start:float -> length:float -> string -> int

(** Returns: The key, or 0. *)
val rtimeline_add_key : rid -> int -> float -> int

(** A named moment of the whole sequence, shown on the ruler and across the tracks. *)
val rtimeline_add_marker : rid -> float -> string -> int

val rtimeline_remove_item : rid -> int -> unit

(** Removes every track, clip, key and marker. *)
val rtimeline_clear : rid -> unit

val rtimeline_get_item_type : rid -> int -> int

(** Returns: The track of a clip or of a key; 0 for a marker. *)
val rtimeline_get_item_track : rid -> int -> int

val rtimeline_get_item_start : rid -> int -> float

(** Returns: The length of a clip; 0 for a key or a marker. *)
val rtimeline_get_item_length : rid -> int -> float

(** Moves an item: to another track (0 = keep), another start, another length (clips; negative = keep). *)
val rtimeline_set_item : rid -> item:int -> track:int -> start:float -> length:float -> unit

val rtimeline_set_item_label : rid -> int -> string -> unit

val rtimeline_get_item_label : rid -> int -> string

val rtimeline_set_item_color : rid -> int -> r:float -> g:float -> b:float -> unit

(** A property of the look of one clip, key or marker: "Style"
    (Solid, Gradient, Tint, Outline: clips), "Shape" (keys), or any
    property of its part ("Background", "BorderColor", "Glow",
    "CornerRadius", "Foreground" for its label...).
*)
val rtimeline_set_item_style : rid -> int -> property:string -> value:string -> bool

(** The look the timeline starts from (R_PRESET_AUTO by default; Preset="..." in XML). *)
val rtimeline_set_preset : rid -> int -> unit

val rtimeline_get_preset : rid -> int

val rtimeline_get_item_count : rid -> int

(** Returns: The index-th item, in the order they were added, or 0. *)
val rtimeline_get_item : rid -> int -> int

(** Selects an item, alone or (add) with the ones already selected. *)
val rtimeline_select : rid -> int -> bool -> unit

val rtimeline_clear_selection : rid -> unit

val rtimeline_is_selected : rid -> int -> bool

val rtimeline_get_selection_count : rid -> int

val rtimeline_get_selected : rid -> int -> int

val rtimeline_set_time_callback : rid -> r_timeline_time_callback option -> unit ptr -> unit

(** Called for each item the user moved, stretched or retimed, as
    it happens. The action of the widget (OnChanged in XML) fires once
    per gesture, when the button is released.
*)
val rtimeline_set_changed_callback : rid -> r_timeline_item_callback option -> unit ptr -> unit

(** Called when the selection changed; `item` is the item just clicked, or 0. *)
val rtimeline_set_selection_callback : rid -> r_timeline_item_callback option -> unit ptr -> unit

(** Called when an item is double-clicked. *)
val rtimeline_set_activated_callback : rid -> r_timeline_item_callback option -> unit ptr -> unit

(** Called when the user deletes an item (the Delete key), before
    it is removed: its values can still be read. Without this callback the
    Delete key does nothing: the application decides what can be deleted.
*)
val rtimeline_set_removed_callback : rid -> r_timeline_item_callback option -> unit ptr -> unit

val rnode_graph_create : unit -> rid

(** x,y Top-left corner of the node, in the units of the canvas. *)
val rnode_graph_add_node : rid -> string -> x:float -> y:float -> int

(** Removes a node, its pins, their links, and the widget it holds. *)
val rnode_graph_remove_node : rid -> int -> unit

val rnode_graph_clear : rid -> unit

val rnode_graph_get_node_count : rid -> int

val rnode_graph_get_node : rid -> int -> int

val rnode_graph_set_node_title : rid -> int -> string -> unit

val rnode_graph_get_node_title : rid -> int -> string

val rnode_graph_set_node_position : rid -> int -> x:float -> y:float -> unit

(** Returns (x, y). *)
val rnode_graph_get_node_position : rid -> int -> float * float

(** Size of a node on the canvas: Raven works it out from its title, its pins and its content.

    Returns (width, height).
*)
val rnode_graph_get_node_size : rid -> int -> float * float

(** Color of the header of the node; without one it takes the accent color of the theme. *)
val rnode_graph_set_node_color : rid -> int -> r:float -> g:float -> b:float -> unit

(** A property of the look of one node: "HeaderStyle" (Solid,
    Gradient, Stripe, Tint, None), "HeaderColor", "TitleColor",
    "Background", "BorderColor", "BorderWidth", "CornerRadius", "Glow",
    "Icon" (an image file shown before its title), or a part and a property
    ("Header.Gradient", "Node.ShadowSize"). "" or "Default" gives back the
    one of the graph.
    Returns: R_FALSE when the name or the value is not one.
*)
val rnode_graph_set_node_style : rid -> int -> property:string -> value:string -> bool

(** Puts a widget inside the node, under its pins: the graph owns
    it from now on. R_INVALID_ID removes (and deletes) the one it had.
*)
val rnode_graph_set_node_content : rid -> int -> rid -> unit

val rnode_graph_get_node_content : rid -> int -> rid

(** Name of the node, the `Name` of its XML element: what
    <Link From="name.pin"> and Rnode_graph_find_node look for. Not shown.
*)
val rnode_graph_set_node_name : rid -> int -> string -> unit

val rnode_graph_get_node_name : rid -> int -> string

(** Returns: The node of that name, or 0. *)
val rnode_graph_find_node : rid -> string -> int

(** Value the application attaches to a node. *)
val rnode_graph_set_node_user_data : rid -> int -> unit ptr -> unit

val rnode_graph_get_node_user_data : rid -> int -> unit ptr

(** type Free text, or NULL for a pin that links to any type. Returns: The pin, or 0. *)
val rnode_graph_add_input : rid -> int -> string -> string option -> int

(** An output pin whose type is [None] links to any type. *)
val rnode_graph_add_output : rid -> int -> string -> string option -> int

val rnode_graph_remove_pin : rid -> int -> unit

val rnode_graph_get_pin_node : rid -> int -> int

val rnode_graph_is_pin_output : rid -> int -> bool

val rnode_graph_get_pin_label : rid -> int -> string

val rnode_graph_get_pin_type : rid -> int -> string

(** Name of the pin for Rnode_graph_find_pin and for the links of XML; a pin without one answers to its label. *)
val rnode_graph_set_pin_name : rid -> int -> string -> unit

(** Returns: The pin of a node with that name (or label), or 0. *)
val rnode_graph_find_pin : rid -> int -> string -> int

(** Where a pin is on the canvas (the middle of its dot).

    Returns (x, y).
*)
val rnode_graph_get_pin_position : rid -> int -> float * float

(** Returns: The index-th input (or output) of a node, or 0. *)
val rnode_graph_get_input : rid -> node:int -> index:int -> int

val rnode_graph_get_output : rid -> node:int -> index:int -> int

(** Color of the pins of a type and of the links between them. *)
val rnode_graph_set_type_color : rid -> string -> r:float -> g:float -> b:float -> unit

(** A property of the pins of a type and of their links: "Shape"
    (Circle, Ring, Square, Diamond, Triangle, Arrow), "Size", "Glow",
    "LinkShape" (Bezier, Straight, Step, Angled), "LinkWidth", "LinkGlow".
*)
val rnode_graph_set_type_style : rid -> type_:string -> property:string -> value:string -> bool

(** The same for one pin ("Shape", "Size", "Glow", "Color"). *)
val rnode_graph_set_pin_style : rid -> int -> property:string -> value:string -> bool

(** Links an output to an input, as the user does by dragging.
    The connect callback is not asked.
    Returns: The link; 0 when the pins cannot be linked (two inputs, the
    same node, different types).
*)
val rnode_graph_connect : rid -> output_pin:int -> input_pin:int -> int

val rnode_graph_disconnect : rid -> int -> unit

val rnode_graph_get_link_count : rid -> int

val rnode_graph_get_link : rid -> int -> int

val rnode_graph_get_link_output : rid -> int -> int

val rnode_graph_get_link_input : rid -> int -> int

(** Returns: The link that arrives at an input pin, or 0. *)
val rnode_graph_get_input_link : rid -> int -> int

(** Adds a group: a titled frame behind the nodes, to say what a part
    of the graph is for. Dragged by its title, it takes along the nodes and
    the groups that are whole inside it; its corner resizes it. x, y: its
    top-left corner on the canvas. Returns its number (never that of a
    node), or 0.
*)
val rnode_graph_add_group : rid -> string -> x:float -> y:float -> width:float -> height:float -> int

(** Removes a group; what it holds stays. *)
val rnode_graph_remove_group : rid -> int -> unit

val rnode_graph_get_group_count : rid -> int

val rnode_graph_get_group : rid -> int -> int

val rnode_graph_set_group_title : rid -> int -> string -> unit

val rnode_graph_get_group_title : rid -> int -> string

(** Moves or resizes a group alone: the nodes stay where they are. *)
val rnode_graph_set_group_rect : rid -> int -> x:float -> y:float -> width:float -> height:float -> unit

(** Returns (x, y, width, height). *)
val rnode_graph_get_group_rect : rid -> int -> float * float * float * float

(** Color of the frame and of its title; a negative component restores the color of the look. *)
val rnode_graph_set_group_color : rid -> int -> r:float -> g:float -> b:float -> unit

val rnode_graph_is_group_selected : rid -> int -> bool

(** The group under a point of the widget (x, y as in the events), the smallest of several, or 0 (a menu for a group). *)
val rnode_graph_get_group_at : rid -> x:float -> y:float -> int

(** What the middle of the widget shows: a point of the canvas, and how large (1 = one unit per logical unit). *)
val rnode_graph_set_view : rid -> center_x:float -> center_y:float -> zoom:float -> unit

(** Returns (center_x, center_y, zoom). *)
val rnode_graph_get_view : rid -> float * float * float

(** Converts a point of the widget (from its corner, as in the events) to the canvas, and back, with the view as it is shown now.

    Returns (canvas_x, canvas_y).
*)
val rnode_graph_to_canvas : rid -> x:float -> y:float -> float * float

(** Returns (x, y). *)
val rnode_graph_from_canvas : rid -> canvas_x:float -> canvas_y:float -> float * float

(** Moves and zooms so that every node shows. *)
val rnode_graph_frame_all : rid -> unit

(** R_FALSE hides the grid of dots (shown by default). *)
val rnode_graph_set_grid_visible : rid -> bool -> unit

(** R_TRUE shows the whole graph, small, in the bottom right corner
    (Minimap="true" in XML; hidden by default): its nodes in their colors,
    and a frame around what the widget shows. A press there brings the
    view, a drag moves it. A graph too small for it does not show it.
*)
val rnode_graph_set_minimap : rid -> bool -> unit

val rnode_graph_get_minimap : rid -> bool

(** The pulses of light that run along the links, from output to
    input. By default they run while the pointer is over the graph, and
    the window rests the rest of the time. R_TRUE makes them run all the
    time (the window then draws without pause); R_FALSE stops them.
*)
val rnode_graph_set_flow_visible : rid -> bool -> unit

(** R_TRUE: the user can look but not move, link or delete. *)
val rnode_graph_set_read_only : rid -> bool -> unit

(** The look the graph starts from (R_PRESET_AUTO by default; Preset="..." in XML). *)
val rnode_graph_set_preset : rid -> int -> unit

val rnode_graph_get_preset : rid -> int

val rnode_graph_select_node : rid -> int -> bool -> unit

val rnode_graph_clear_selection : rid -> unit

val rnode_graph_is_node_selected : rid -> int -> bool

val rnode_graph_get_selection_count : rid -> int

val rnode_graph_get_selected_node : rid -> int -> int

val rnode_graph_set_connect_callback : rid -> r_node_graph_connect_callback option -> unit ptr -> unit

(** Called after the user made a link, and before a link the user removed goes (its pins can still be read). *)
val rnode_graph_set_linked_callback : rid -> r_node_graph_item_callback option -> unit ptr -> unit

val rnode_graph_set_unlinked_callback : rid -> r_node_graph_item_callback option -> unit ptr -> unit

(** Called for each node the user moved, when the button is released. *)
val rnode_graph_set_moved_callback : rid -> r_node_graph_item_callback option -> unit ptr -> unit

(** Called when the selection changed; `item` is the node just clicked, or 0. *)
val rnode_graph_set_selection_callback : rid -> r_node_graph_item_callback option -> unit ptr -> unit

(** Called when the user deletes a node (the Delete key), before
    it is removed. Without this callback the Delete key only removes
    links: the application decides whether nodes can be deleted.
*)
val rnode_graph_set_removed_callback : rid -> r_node_graph_item_callback option -> unit ptr -> unit

(** Called for each group the user moved or resized, when the button is released; the nodes that moved with it are told as usual. *)
val rnode_graph_set_group_changed_callback : rid -> r_node_graph_item_callback option -> unit ptr -> unit

(** Called when the user deletes a selected group (the Delete key),
    before it is removed. Without this callback the Delete key leaves the
    groups.
*)
val rnode_graph_set_group_removed_callback : rid -> r_node_graph_item_callback option -> unit ptr -> unit

(** Called when the user double-clicks a node (to open what it stands for). *)
val rnode_graph_set_activated_callback : rid -> r_node_graph_item_callback option -> unit ptr -> unit

val rnode_graph_set_context_callback : rid -> r_node_graph_context_callback option -> unit ptr -> unit

(** Double click on the empty canvas (`item` 0): the application acts
    there (a search to add a node...). Without this callback it frames all nodes.
*)
val rnode_graph_set_canvas_activated_callback : rid -> r_node_graph_point_callback option -> unit ptr -> unit

(** A wire the user pulled from a pin was released on nothing: `item` is
    that pin, x, y where it was dropped (to offer a node to connect it to). The
    wire draws back as usual.
*)
val rnode_graph_set_wire_dropped_callback : rid -> r_node_graph_point_callback option -> unit ptr -> unit

(** A pin was clicked, not dragged (`item` is the pin, x, y on the canvas):
    the application may link in two clicks (Rnode_graph_set_pin_emphasis shows where
    the second may go). With this callback such a click neither detaches the wire
    of an input nor counts as a wire dropped on nothing.
*)
val rnode_graph_set_pin_clicked_callback : rid -> r_node_graph_point_callback option -> unit ptr -> unit

(** The node under a point of the widget (x, y as in the events: Rnode_graph_to_canvas), or 0. *)
val rnode_graph_get_node_at : rid -> x:float -> y:float -> int

(** The pin near a point of the widget (or whose tag is under it: Rnode_graph_set_pin_tag), or 0 (a menu for a pin). *)
val rnode_graph_get_pin_at : rid -> x:float -> y:float -> int

(** The link under a point of the widget, or 0 (hidden links are never under it). *)
val rnode_graph_get_link_at : rid -> x:float -> y:float -> int

(** R_TRUE: this input keeps every link made to it (a state that several
    transitions enter) instead of one. Pulling a wire from it starts a new one.
*)
val rnode_graph_set_pin_multiple : rid -> int -> bool -> unit

(** R_TRUE: the node is running (live debug) : a soft ring breathes around it. *)
val rnode_graph_set_node_active : rid -> int -> bool -> unit

(** Color of that ring (the success color of the theme by default). *)
val rnode_graph_set_node_active_color : rid -> int -> r:float -> g:float -> b:float -> unit

(** R_FALSE: the Delete key does not remove this node (the root of a tree, the output of a graph). *)
val rnode_graph_set_node_deletable : rid -> int -> bool -> unit

(** Shows a node at once, without the animation a node added to a shown graph pops in with (an application that rebuilds its graph). *)
val rnode_graph_set_node_shown : rid -> int -> unit

(** The same for a link made with Rnode_graph_connect: drawn whole at once instead of growing from its output. *)
val rnode_graph_set_link_shown : rid -> int -> unit

(** An icon before the title: a texture of the application, shared by many nodes and not deleted with them (the "Icon" style loads one per node from a file). R_INVALID_ID removes it. *)
val rnode_graph_set_node_icon : rid -> int -> rid -> unit

(** A short text in a pill on the top right corner of the node ("1", "!"...); NULL or "" removes it. *)
val rnode_graph_set_node_badge : rid -> int -> string option -> unit

(** A short text in a chip of the pin's color outside the node, beside the pin
    (left of an input, right of an output): the name of what goes out or comes in
    there, as a net label of a schematic. NULL or "" removes it.
*)
val rnode_graph_set_pin_tag : rid -> int -> string option -> unit

(** R_TRUE: the link stays (its pins are linked, the application keeps
    it) but is not drawn and not picked: its two ends are shown otherwise (pin
    tags naming it, as the labels of a schematic stand for a wire).
*)
val rnode_graph_set_link_hidden : rid -> int -> bool -> unit

(** How much a pin stands out, as while a wire is pulled: 1 shows it as a pin
    to go to, -1 steps it back, 0 as usual (an application that links in two clicks).
*)
val rnode_graph_set_pin_emphasis : rid -> pin:int -> emphasis:int -> unit

(** The pin whose tag (Rnode_graph_set_pin_tag) is under a point of the widget, or 0: the chip only, not the pin. *)
val rnode_graph_get_tag_at : rid -> x:float -> y:float -> int

(** R_TRUE: the pin's tag is drawn as under the pointer (a stronger fill, a
    thicker edge) — every tag of one net lit while the pointer is on one of them.
*)
val rnode_graph_set_pin_tag_lit : rid -> int -> bool -> unit

(** Pin labels wider than `width` (logical units) are cut short with an
    ellipsis and the nodes are laid out with them so (compact ports); 0, the
    default, shows every label whole.
*)
val rnode_graph_set_pin_label_width : rid -> float -> unit

val rnode_graph_get_pin_label_width : rid -> float

(** Color of the badge pill of one node (Rnode_graph_set_node_badge); its text turns dark or light to suit it. A negative component restores the look's color. *)
val rnode_graph_set_node_badge_color : rid -> int -> r:float -> g:float -> b:float -> unit

val rblock_editor_create : unit -> rid

(** A kind of block, and its block in the palette. Returns its index, -1 on an error. *)
val rblock_editor_add_kind : rid -> name:string -> label:string -> int -> string -> int

(** Color of the blocks of a category (Raven picks one from its name otherwise). *)
val rblock_editor_set_category_color : rid -> string -> r:float -> g:float -> b:float -> unit

val rblock_editor_set_palette_visible : rid -> bool -> unit

(** A new block, the top of a script of its own at x, y (canvas units). Returns it, 0 on an error. *)
val rblock_editor_add_block : rid -> string -> x:float -> y:float -> int

(** Removes a block and everything that hangs under it. *)
val rblock_editor_remove_block : rid -> int -> unit

val rblock_editor_clear : rid -> unit

(** Puts a block (with what is under it) at a place of another one. R_FALSE when it does not fit there. *)
val rblock_editor_attach : rid -> block:int -> target:int -> place:int -> index:int -> bool

(** Takes a block (with what is under it) out: a script of its own at x, y. *)
val rblock_editor_detach : rid -> int -> x:float -> y:float -> unit

val rblock_editor_get_script_count : rid -> int

(** The top block of a script. *)
val rblock_editor_get_script : rid -> int -> int

val rblock_editor_get_kind : rid -> int -> string option

(** The block under it, 0 if none. *)
val rblock_editor_get_next : rid -> int -> int

val rblock_editor_get_mouth_count : rid -> int -> int

(** The first block in a mouth of a C block, 0 if empty. *)
val rblock_editor_get_body : rid -> block:int -> mouth:int -> int

val rblock_editor_get_slot_count : rid -> int -> int

(** The value block in a slot, 0 if the slot holds a typed value. *)
val rblock_editor_get_input : rid -> block:int -> slot:int -> int

(** The typed value of a slot. *)
val rblock_editor_get_value : rid -> block:int -> slot:int -> string option

val rblock_editor_set_value : rid -> block:int -> slot:int -> string -> unit

(** Where a block hangs: the block it hangs from (0: the top of a script).

    Returns (result, place, index).
*)
val rblock_editor_get_parent : rid -> int -> int * int * int

(** Returns (x, y). *)
val rblock_editor_get_position : rid -> int -> float * float

(** R_TRUE: the block is running: a halo breathes around it. *)
val rblock_editor_set_block_glow : rid -> int -> bool -> unit

(** Every script as text (valid until the next call). *)
val rblock_editor_save : rid -> string

(** Replaces the scripts with those of a text from Rblock_editor_save. *)
val rblock_editor_load : rid -> string -> int

val rblock_editor_set_changed_callback : rid -> r_block_editor_callback option -> unit ptr -> unit

val rblock_editor_set_clicked_callback : rid -> r_block_editor_callback option -> unit ptr -> unit

val rblock_editor_set_context_callback : rid -> r_block_editor_context_callback option -> unit ptr -> unit

(** The choices of a %m slot of a kind, separated by '\n' ("" : the slot is typed in). *)
val rblock_editor_set_slot_options : rid -> string -> int -> string -> unit

(** R_FALSE: the kind is not in the palette (its blocks stay where they are). *)
val rblock_editor_set_kind_visible : rid -> string -> bool -> unit

(** A new label for a kind (a function that takes one more input...).
    The blocks of that kind keep the values of the slots that are still there.
*)
val rblock_editor_set_kind_label : rid -> kind:string -> label:string -> bool

(** R_FALSE: the user cannot delete the block (the entry of a function). Not saved. *)
val rblock_editor_set_block_deletable : rid -> int -> bool -> unit

val rblock_editor_get_selection_count : rid -> int

val rblock_editor_get_selected : rid -> int -> int

(** Selects a block (add: R_FALSE clears the selection first ; block 0 : only clears). *)
val rblock_editor_select : rid -> int -> bool -> unit

(** Pan (canvas units at the top left) and zoom.

    Returns (x, y, zoom).
*)
val rblock_editor_get_view : rid -> float * float * float

val rblock_editor_set_view : rid -> x:float -> y:float -> zoom:float -> unit

(** The differences between two texts as a unified diff (the format
    of `diff -u` and `git diff`), with `context` unchanged lines around each
    change (3 is usual). `left_name` and `right_name` follow `---` and `+++`
    (NULL: "a" and "b"). `flags`: RDiffFlags. It touches nothing else of
    the library: it may be called from any thread.
    Returns: The patch followed by a '\0' (an empty text when the texts are
    the same), to release with Rmemory_free; NULL when a text is NULL.
    `size` receives its length in bytes, and may be NULL.

    Returns (result, size).
*)
val rdiff_unified : left:string option -> right:string option -> left_name:string option -> right_name:string option -> context:int -> flags:int -> char ptr * Unsigned.size_t

(** The number of changes (runs of lines removed and / or added) between two texts. Any thread. *)
val rdiff_count_changes : left:string -> right:string -> int -> int

val rdiff_view_create : unit -> rid

(** The two texts to compare (NULL: empty). Lines end with "\n" or "\r\n". *)
val rdiff_view_set_texts : rid -> left:string option -> right:string option -> unit

(** Names shown over the two sides (file names, "Before" / "After"); NULL: none. Their extension chooses the colors of the code. *)
val rdiff_view_set_names : rid -> left_name:string option -> right_name:string option -> unit

(** Compares two files. Their paths become the names unless names
    were given. Returns: R_FALSE when a file cannot be read (it is compared
    as empty).
*)
val rdiff_view_load_files : rid -> left_path:string -> right_path:string -> bool

(** Shows a patch (unified diff: the output of `git diff`, `diff -u`)
    instead of two texts: each file with its name, each hunk with its header.
    Returns: R_FALSE when the text holds no hunk (nothing is shown).
*)
val rdiff_view_set_patch : rid -> string -> bool

val rdiff_view_set_mode : rid -> int -> unit

val rdiff_view_get_mode : rid -> int

(** Unchanged lines shown around each change (3 by default); the
    others are folded. A negative number shows every line.
*)
val rdiff_view_set_context : rid -> int -> unit

val rdiff_view_get_context : rid -> int

(** How lines are compared: RDiffFlags (0 by default). Not used by a patch. *)
val rdiff_view_set_flags : rid -> int -> unit

(** Compare with [land] and the [Types.r_diff_*] constants. *)
val rdiff_view_get_flags : rid -> int

(** Marks the words that changed inside a changed line (default R_TRUE). *)
val rdiff_view_set_word_diff : rid -> bool -> unit

(** Shows the numbers of the lines (default R_TRUE). *)
val rdiff_view_set_line_numbers : rid -> bool -> unit

(** Colors the code as the text editor does: a language name of
    Rlanguage_register ("C", "Python", "JSON"...), "None" for plain text,
    NULL (default) to guess it from the extension of the names.
*)
val rdiff_view_set_language : rid -> string option -> unit

(** The number of changes: runs of lines removed and / or added. *)
val rdiff_view_get_change_count : rid -> int

(** Where a change is: its first line and its number of lines on
    each side (a count of 0: nothing on that side; the line is then the one
    after which the other side's lines go). Returns: R_FALSE when there is
    no such change.

    Returns (result, left_line, left_count, right_line, right_count).
*)
val rdiff_view_get_change : rid -> int -> bool * int * int * int * int

(** Scrolls to a change (from 0) and marks it as the current one. *)
val rdiff_view_go_to_change : rid -> int -> unit

(** The current change, -1 before the first one is gone to. *)
val rdiff_view_get_current_change : rid -> int

(** Goes to the next / previous change. Returns: Its index, -1 when there is none. *)
val rdiff_view_next_change : rid -> int

val rdiff_view_prev_change : rid -> int

(** The rows shown, folds, hunk headers and notes included. *)
val rdiff_view_get_row_count : rid -> int

(** What a row shows, and the numbers of its lines (0 for a side it
    has no line of). A fold gives the first line it hides on each side.

    Returns (result, left_line, right_line).
*)
val rdiff_view_get_row : rid -> int -> int * int * int

(** The text of a row on one side (in unified mode the side does not
    matter for a line); a fold, a hunk, a file or a note give their label.
    Valid until the next call. "" when there is none.
*)
val rdiff_view_get_row_text : rid -> row:int -> side:int -> string

(** Shows the lines of a fold. Returns: R_FALSE when the row is not a fold. *)
val rdiff_view_expand : rid -> int -> bool

(** The first row at the top of the view; Rdiff_view_scroll_to_row brings one there. *)
val rdiff_view_get_first_visible_row : rid -> int

val rdiff_view_scroll_to_row : rid -> int -> unit

(** Attaches a short note to a line (a review comment, an error): a
    mark in the gutter and the text in a row under the line, which is never
    folded away. Several notes may go to one line.
*)
val rdiff_view_add_annotation : rid -> side:int -> line:int -> string -> unit

val rdiff_view_clear_annotations : rid -> unit

(** The text selected by the user ("" when none), one line after another. *)
val rdiff_view_get_selected_text : rid -> string

(** Called when a line or its number is clicked (the action of the widget is fired too). *)
val rdiff_view_set_line_clicked_callback : rid -> r_diff_view_line_callback option -> unit ptr -> unit

val rmermaid_view_create : string -> rid

(** The text of the diagram (NULL: none). It is read and laid out again. *)
val rmermaid_view_set_source : rid -> string option -> unit

val rmermaid_view_get_source : rid -> string

(** Reads the text of a file (a .mmd) as the diagram. Returns: R_FALSE when it cannot be read. *)
val rmermaid_view_load_file : rid -> string -> bool

(** The kind of diagram read; R_MERMAID_NONE for an empty text or an error. *)
val rmermaid_view_get_kind : rid -> int

(** The line (from 1) of the first error of the text; 0 when it was read. *)
val rmermaid_view_get_error_line : rid -> int

(** What the error is ("unknown statement \"foo\""); "" when none. *)
val rmermaid_view_get_error : rid -> string

(** "flowchart with 12 nodes and 11 links": the accessible name of the view. *)
val rmermaid_view_get_summary : rid -> string

(** The nodes of a flowchart or a state diagram (states, the start
    and end points), the participants of a sequence diagram, the slices of
    a pie.
*)
val rmermaid_view_get_node_count : rid -> int

(** A node: its name in the text, its label, and its rectangle in the
    units of the diagram (Rmermaid_view_get_scale gives the size on screen).
    Any pointer may be NULL. The texts are valid until the source changes.
    Returns: R_FALSE when `index` is out of range.

    Returns (result, id, label, x, y, width, height).
*)
val rmermaid_view_get_node : rid -> int -> bool * string option * string option * float * float * float * float

(** Links of a graph, transitions of a state diagram, messages of a sequence diagram. *)
val rmermaid_view_get_edge_count : rid -> int

(** The nodes a link goes from and to (indices of Rmermaid_view_get_node), and its label.

    Returns (result, from, to, label).
*)
val rmermaid_view_get_edge : rid -> int -> int * int * int * string option

(** The size of the diagram in its own units (at the font size of the widget).

    Returns (width, height).
*)
val rmermaid_view_get_diagram_size : rid -> float * float

val rmermaid_view_set_fit : rid -> int -> unit

val rmermaid_view_get_fit : rid -> int

(** A factor applied to the size of the diagram (1 by default; 0.25 to 8). *)
val rmermaid_view_set_zoom : rid -> float -> unit

val rmermaid_view_get_zoom : rid -> float

(** The scale the diagram is drawn at: the zoom, and what the fit made of it. *)
val rmermaid_view_get_scale : rid -> float

(** Writes the view as shown as a PNG file (the window is captured,
    Rwindow_capture). Returns: R_FALSE when the view is not in a shown
    window, the backend cannot capture, or the file cannot be written.
*)
val rmermaid_view_save_png : rid -> string -> bool

(** Writes the diagram as an SVG file, in the colors of the theme. *)
val rmermaid_view_save_svg : rid -> string -> bool

(** The diagram as an SVG document, to release with Rmemory_free.
    `size` receives its length in bytes, and may be NULL.

    Returns (result, size).
*)
val rmermaid_view_to_svg : rid -> char ptr * Unsigned.size_t

(** Reads a text without drawing it: what an editor checks as the
    user types. Callable from any thread.
    error_line Receives the line of the first error (from 1), 0 when none; may be NULL.
    Returns: The kind of diagram; R_MERMAID_NONE when the text is empty or has an error.

    Returns (result, error_line).
*)
val rmermaid_check : string -> int * int

(** What the first error of a text is ("unknown statement \"foo\""),
    to release with Rmemory_free; NULL when the text has none. `size`
    receives its length in bytes, and may be NULL. Callable from any thread.

    Returns (result, size).
*)
val rmermaid_check_message : string -> char ptr * Unsigned.size_t
