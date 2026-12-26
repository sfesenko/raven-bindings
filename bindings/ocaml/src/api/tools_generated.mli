(* Generated from the C headers by tools/bindgen (Raven 0.3): do not edit. *)
[@@@warning "-33"]

val color_picker_create : unit -> (Types.widget, Error.t) result

(** Sets the color (0..1 each). The callback is not called. *)
val color_picker_set_color : Types.widget -> r:float -> g:float -> b:float -> a:float -> unit

val color_picker_get_color : Types.widget -> float * float * float * float

(** The same color as hue (0..360), saturation and value (0..1).
    The picker remembers the hue of a gray and the saturation of black,
    which red, green and blue cannot tell.
*)
val color_picker_set_hsv : Types.widget -> hue:float -> saturation:float -> value:float -> unit

val color_picker_get_hsv : Types.widget -> float * float * float

(** Sets the color from text: "#RGB", "#RRGGBB", "#RRGGBBAA" (the
    '#' may be left out) or one of the color names of the XML attributes.
    A code without opacity leaves the opacity as it is.
    Returns: R_FALSE when the text is not a color (the color is unchanged).
*)
val color_picker_set_hex : Types.widget -> string -> bool

(** Returns: "#RRGGBB", or "#RRGGBBAA" when the opacity is shown and not full. Valid until the color changes. *)
val color_picker_get_hex : Types.widget -> string

(** R_TRUE (default) shows the opacity strip and the fourth number. R_FALSE: colors are opaque. *)
val color_picker_set_alpha_enabled : Types.widget -> bool -> unit

(** The color shown next to the current one, to compare with what
    was there before: clicking it comes back to it. Rcolor_picker_set_color
    does not change it; a popup picker takes it when it opens.
*)
val color_picker_set_previous_color : Types.widget -> r:float -> g:float -> b:float -> a:float -> unit

(** Adds a color to the row of swatches: one click takes it. *)
val color_picker_add_swatch : Types.widget -> r:float -> g:float -> b:float -> a:float -> unit

val color_picker_clear_swatches : Types.widget -> unit

val color_picker_get_swatch_count : Types.widget -> int

(** R_TRUE turns the widget into a swatch that opens the picker in a popup. *)
val color_picker_set_popup : Types.widget -> bool -> unit

(** R_TRUE hides the code and the numbers: only the square, the strips and the swatches. *)
val color_picker_set_compact : Types.widget -> bool -> unit

(** Red, green, blue (0..1) to hue (0..360), saturation, value (0..1). *)
val color_rgb_to_hsv : r:float -> g:float -> b:float -> float * float * float

val color_hsv_to_rgb : hue:float -> saturation:float -> value:float -> float * float * float

val timeline_create : unit -> (Types.widget, Error.t) result

(** Length of the sequence. The view and the playhead stay within 0 .. duration. *)
val timeline_set_duration : Types.widget -> float -> unit

val timeline_get_duration : Types.widget -> float

(** Moves the playhead. The time callback is not called. *)
val timeline_set_time : Types.widget -> float -> unit

val timeline_get_time : Types.widget -> float

(** Frames per second. With a frame rate the ruler counts in
    frames ("2:12" is second 2, frame 12) and everything snaps to frames;
    0 (default) counts in seconds and snaps to the marks of the ruler.
*)
val timeline_set_frame_rate : Types.widget -> float -> unit

val timeline_get_frame_rate : Types.widget -> float

(** R_FALSE lets items be placed anywhere (holding Alt while dragging does it for one move). *)
val timeline_set_snapping : Types.widget -> bool -> unit

(** The part of the sequence that is shown. Zooming is showing less. *)
val timeline_set_view : Types.widget -> start:float -> end_:float -> unit

val timeline_get_view : Types.widget -> float * float

(** Makes the playhead run by itself, at the speed of the clock,
    calling the time callback at each frame; at the end it stops, or
    starts again with Rtimeline_set_loop.
*)
val timeline_set_playing : Types.widget -> bool -> unit

val timeline_is_playing : Types.widget -> bool

val timeline_set_loop : Types.widget -> bool -> unit

(** Width of the column of the names of the tracks. 0 (default): fits the longest name. *)
val timeline_set_header_width : Types.widget -> float -> unit

(** Returns: The width of the column of the names, as laid out now. *)
val timeline_get_header_width : Types.widget -> float

(** Height of the ruler of time (and of the markers' flags band). 0 (default): automatic. *)
val timeline_set_ruler_height : Types.widget -> float -> unit

val timeline_get_ruler_height : Types.widget -> float

(** Height of the tracks that have none of their own (Rtimeline_set_track_height). 0 (default): automatic. *)
val timeline_set_default_track_height : Types.widget -> float -> unit

val timeline_get_default_track_height : Types.widget -> float

(** Returns: The track, or 0. Tracks are shown in the order they were added. *)
val timeline_add_track : Types.widget -> string -> int

(** Removes a track and everything on it. *)
val timeline_remove_track : Types.widget -> int -> unit

val timeline_get_track_count : Types.widget -> int

(** Returns: The index-th track from the top, or 0. *)
val timeline_get_track : Types.widget -> int -> int

val timeline_set_track_name : Types.widget -> int -> string -> unit

val timeline_get_track_name : Types.widget -> int -> string

(** Color of the clips and keys of the track that have none of their own. *)
val timeline_set_track_color : Types.widget -> int -> r:float -> g:float -> b:float -> unit

(** Height of the track in logical units; 0 = the default. *)
val timeline_set_track_height : Types.widget -> int -> float -> unit

(** A locked track shows its items but does not let the user change them. *)
val timeline_set_track_locked : Types.widget -> int -> bool -> unit

(** A muted track is drawn dimmed; what muting means is up to the application. *)
val timeline_set_track_muted : Types.widget -> int -> bool -> unit

(** A property of the look of a track: "ClipStyle" (Solid,
    Gradient, Tint, Outline), "KeyShape" (Diamond, Circle, Square...),
    "KeySize", "ClipRadius", "Background" (its lane), or a part and a
    property ("Clip.Glow", "Key.BorderColor"). "" or "Default" gives back
    the one of the timeline.
    Returns: R_FALSE when the name or the value is not one.
*)
val timeline_set_track_style : Types.widget -> int -> property:string -> value:string -> bool

val timeline_is_track_muted : Types.widget -> int -> bool

(** Returns: The clip, or 0 when the track does not exist. *)
val timeline_add_clip : Types.widget -> int -> start:float -> length:float -> string -> int

(** Returns: The key, or 0. *)
val timeline_add_key : Types.widget -> int -> float -> int

(** A named moment of the whole sequence, shown on the ruler and across the tracks. *)
val timeline_add_marker : Types.widget -> float -> string -> int

val timeline_remove_item : Types.widget -> int -> unit

(** Removes every track, clip, key and marker. *)
val timeline_clear : Types.widget -> unit

val timeline_get_item_type : Types.widget -> int -> Types.Timeline_item.t

(** Returns: The track of a clip or of a key; 0 for a marker. *)
val timeline_get_item_track : Types.widget -> int -> int

val timeline_get_item_start : Types.widget -> int -> float

(** Returns: The length of a clip; 0 for a key or a marker. *)
val timeline_get_item_length : Types.widget -> int -> float

(** Moves an item: to another track (0 = keep), another start, another length (clips; negative = keep). *)
val timeline_set_item : Types.widget -> item:int -> track:int -> start:float -> length:float -> unit

val timeline_set_item_label : Types.widget -> int -> string -> unit

val timeline_get_item_label : Types.widget -> int -> string

val timeline_set_item_color : Types.widget -> int -> r:float -> g:float -> b:float -> unit

(** A property of the look of one clip, key or marker: "Style"
    (Solid, Gradient, Tint, Outline: clips), "Shape" (keys), or any
    property of its part ("Background", "BorderColor", "Glow",
    "CornerRadius", "Foreground" for its label...).
*)
val timeline_set_item_style : Types.widget -> int -> property:string -> value:string -> bool

(** The look the timeline starts from (R_PRESET_AUTO by default; Preset="..." in XML). *)
val timeline_set_preset : Types.widget -> Types.Visual_preset.t -> unit

val timeline_get_preset : Types.widget -> Types.Visual_preset.t

val timeline_get_item_count : Types.widget -> int

(** Returns: The index-th item, in the order they were added, or 0. *)
val timeline_get_item : Types.widget -> int -> int

(** Selects an item, alone or (add) with the ones already selected. *)
val timeline_select : Types.widget -> int -> bool -> unit

val timeline_clear_selection : Types.widget -> unit

val timeline_is_selected : Types.widget -> int -> bool

val timeline_get_selection_count : Types.widget -> int

val timeline_get_selected : Types.widget -> int -> int

val node_graph_create : unit -> (Types.widget, Error.t) result

(** x,y Top-left corner of the node, in the units of the canvas. *)
val node_graph_add_node : Types.widget -> string -> x:float -> y:float -> int

(** Removes a node, its pins, their links, and the widget it holds. *)
val node_graph_remove_node : Types.widget -> int -> unit

val node_graph_clear : Types.widget -> unit

val node_graph_get_node_count : Types.widget -> int

val node_graph_get_node : Types.widget -> int -> int

val node_graph_set_node_title : Types.widget -> int -> string -> unit

val node_graph_get_node_title : Types.widget -> int -> string

val node_graph_set_node_position : Types.widget -> int -> x:float -> y:float -> unit

val node_graph_get_node_position : Types.widget -> int -> float * float

(** Size of a node on the canvas: Raven works it out from its title, its pins and its content. *)
val node_graph_get_node_size : Types.widget -> int -> float * float

(** Color of the header of the node; without one it takes the accent color of the theme. *)
val node_graph_set_node_color : Types.widget -> int -> r:float -> g:float -> b:float -> unit

(** A property of the look of one node: "HeaderStyle" (Solid,
    Gradient, Stripe, Tint, None), "HeaderColor", "TitleColor",
    "Background", "BorderColor", "BorderWidth", "CornerRadius", "Glow",
    "Icon" (an image file shown before its title), or a part and a property
    ("Header.Gradient", "Node.ShadowSize"). "" or "Default" gives back the
    one of the graph.
    Returns: R_FALSE when the name or the value is not one.
*)
val node_graph_set_node_style : Types.widget -> int -> property:string -> value:string -> bool

(** Puts a widget inside the node, under its pins: the graph owns
    it from now on. R_INVALID_ID removes (and deletes) the one it had.
*)
val node_graph_set_node_content : Types.widget -> int -> Types.widget option -> unit

val node_graph_get_node_content : Types.widget -> int -> Types.widget option

(** Name of the node, the `Name` of its XML element: what
    <Link From="name.pin"> and Rnode_graph_find_node look for. Not shown.
*)
val node_graph_set_node_name : Types.widget -> int -> string -> unit

val node_graph_get_node_name : Types.widget -> int -> string

(** Returns: The node of that name, or 0. *)
val node_graph_find_node : Types.widget -> string -> int

(** type Free text, or NULL for a pin that links to any type. Returns: The pin, or 0. *)
val node_graph_add_input : Types.widget -> int -> string -> string option -> int

(** An output pin whose type is [None] links to any type. *)
val node_graph_add_output : Types.widget -> int -> string -> string option -> int

val node_graph_remove_pin : Types.widget -> int -> unit

val node_graph_get_pin_node : Types.widget -> int -> int

val node_graph_is_pin_output : Types.widget -> int -> bool

val node_graph_get_pin_label : Types.widget -> int -> string

val node_graph_get_pin_type : Types.widget -> int -> string

(** Name of the pin for Rnode_graph_find_pin and for the links of XML; a pin without one answers to its label. *)
val node_graph_set_pin_name : Types.widget -> int -> string -> unit

(** Returns: The pin of a node with that name (or label), or 0. *)
val node_graph_find_pin : Types.widget -> int -> string -> int

(** Where a pin is on the canvas (the middle of its dot). *)
val node_graph_get_pin_position : Types.widget -> int -> float * float

(** Returns: The index-th input (or output) of a node, or 0. *)
val node_graph_get_input : Types.widget -> node:int -> index:int -> int

val node_graph_get_output : Types.widget -> node:int -> index:int -> int

(** Color of the pins of a type and of the links between them. *)
val node_graph_set_type_color : Types.widget -> string -> r:float -> g:float -> b:float -> unit

(** A property of the pins of a type and of their links: "Shape"
    (Circle, Ring, Square, Diamond, Triangle, Arrow), "Size", "Glow",
    "LinkShape" (Bezier, Straight, Step, Angled), "LinkWidth", "LinkGlow".
*)
val node_graph_set_type_style : Types.widget -> type_:string -> property:string -> value:string -> bool

(** The same for one pin ("Shape", "Size", "Glow", "Color"). *)
val node_graph_set_pin_style : Types.widget -> int -> property:string -> value:string -> bool

(** Links an output to an input, as the user does by dragging.
    The connect callback is not asked.
    Returns: The link; 0 when the pins cannot be linked (two inputs, the
    same node, different types).
*)
val node_graph_connect : Types.widget -> output_pin:int -> input_pin:int -> int

val node_graph_disconnect : Types.widget -> int -> unit

val node_graph_get_link_count : Types.widget -> int

val node_graph_get_link : Types.widget -> int -> int

val node_graph_get_link_output : Types.widget -> int -> int

val node_graph_get_link_input : Types.widget -> int -> int

(** Returns: The link that arrives at an input pin, or 0. *)
val node_graph_get_input_link : Types.widget -> int -> int

(** Adds a group: a titled frame behind the nodes, to say what a part
    of the graph is for. Dragged by its title, it takes along the nodes and
    the groups that are whole inside it; its corner resizes it. x, y: its
    top-left corner on the canvas. Returns its number (never that of a
    node), or 0.
*)
val node_graph_add_group : Types.widget -> string -> x:float -> y:float -> width:float -> height:float -> int

(** Removes a group; what it holds stays. *)
val node_graph_remove_group : Types.widget -> int -> unit

val node_graph_get_group_count : Types.widget -> int

val node_graph_get_group : Types.widget -> int -> int

val node_graph_set_group_title : Types.widget -> int -> string -> unit

val node_graph_get_group_title : Types.widget -> int -> string

(** Moves or resizes a group alone: the nodes stay where they are. *)
val node_graph_set_group_rect : Types.widget -> int -> x:float -> y:float -> width:float -> height:float -> unit

val node_graph_get_group_rect : Types.widget -> int -> float * float * float * float

(** Color of the frame and of its title; a negative component restores the color of the look. *)
val node_graph_set_group_color : Types.widget -> int -> r:float -> g:float -> b:float -> unit

val node_graph_is_group_selected : Types.widget -> int -> bool

(** The group under a point of the widget (x, y as in the events), the smallest of several, or 0 (a menu for a group). *)
val node_graph_get_group_at : Types.widget -> x:float -> y:float -> int

(** What the middle of the widget shows: a point of the canvas, and how large (1 = one unit per logical unit). *)
val node_graph_set_view : Types.widget -> center_x:float -> center_y:float -> zoom:float -> unit

val node_graph_get_view : Types.widget -> float * float * float

(** Converts a point of the widget (from its corner, as in the events) to the canvas, and back, with the view as it is shown now. *)
val node_graph_to_canvas : Types.widget -> x:float -> y:float -> float * float

val node_graph_from_canvas : Types.widget -> canvas_x:float -> canvas_y:float -> float * float

(** Moves and zooms so that every node shows. *)
val node_graph_frame_all : Types.widget -> unit

(** R_FALSE hides the grid of dots (shown by default). *)
val node_graph_set_grid_visible : Types.widget -> bool -> unit

(** R_TRUE shows the whole graph, small, in the bottom right corner
    (Minimap="true" in XML; hidden by default): its nodes in their colors,
    and a frame around what the widget shows. A press there brings the
    view, a drag moves it. A graph too small for it does not show it.
*)
val node_graph_set_minimap : Types.widget -> bool -> unit

val node_graph_get_minimap : Types.widget -> bool

(** The pulses of light that run along the links, from output to
    input. By default they run while the pointer is over the graph, and
    the window rests the rest of the time. R_TRUE makes them run all the
    time (the window then draws without pause); R_FALSE stops them.
*)
val node_graph_set_flow_visible : Types.widget -> bool -> unit

(** R_TRUE: the user can look but not move, link or delete. *)
val node_graph_set_read_only : Types.widget -> bool -> unit

(** The look the graph starts from (R_PRESET_AUTO by default; Preset="..." in XML). *)
val node_graph_set_preset : Types.widget -> Types.Visual_preset.t -> unit

val node_graph_get_preset : Types.widget -> Types.Visual_preset.t

val node_graph_select_node : Types.widget -> int -> bool -> unit

val node_graph_clear_selection : Types.widget -> unit

val node_graph_is_node_selected : Types.widget -> int -> bool

val node_graph_get_selection_count : Types.widget -> int

val node_graph_get_selected_node : Types.widget -> int -> int

(** The node under a point of the widget (x, y as in the events: Rnode_graph_to_canvas), or 0. *)
val node_graph_get_node_at : Types.widget -> x:float -> y:float -> int

(** The pin near a point of the widget (or whose tag is under it: Rnode_graph_set_pin_tag), or 0 (a menu for a pin). *)
val node_graph_get_pin_at : Types.widget -> x:float -> y:float -> int

(** The link under a point of the widget, or 0 (hidden links are never under it). *)
val node_graph_get_link_at : Types.widget -> x:float -> y:float -> int

(** R_TRUE: this input keeps every link made to it (a state that several
    transitions enter) instead of one. Pulling a wire from it starts a new one.
*)
val node_graph_set_pin_multiple : Types.widget -> int -> bool -> unit

(** R_TRUE: the node is running (live debug) : a soft ring breathes around it. *)
val node_graph_set_node_active : Types.widget -> int -> bool -> unit

(** Color of that ring (the success color of the theme by default). *)
val node_graph_set_node_active_color : Types.widget -> int -> r:float -> g:float -> b:float -> unit

(** R_FALSE: the Delete key does not remove this node (the root of a tree, the output of a graph). *)
val node_graph_set_node_deletable : Types.widget -> int -> bool -> unit

(** Shows a node at once, without the animation a node added to a shown graph pops in with (an application that rebuilds its graph). *)
val node_graph_set_node_shown : Types.widget -> int -> unit

(** The same for a link made with Rnode_graph_connect: drawn whole at once instead of growing from its output. *)
val node_graph_set_link_shown : Types.widget -> int -> unit

(** An icon before the title: a texture of the application, shared by many nodes and not deleted with them (the "Icon" style loads one per node from a file). R_INVALID_ID removes it. *)
val node_graph_set_node_icon : Types.widget -> int -> Types.texture option -> unit

(** A short text in a pill on the top right corner of the node ("1", "!"...); NULL or "" removes it. *)
val node_graph_set_node_badge : Types.widget -> int -> string option -> unit

(** A short text in a chip of the pin's color outside the node, beside the pin
    (left of an input, right of an output): the name of what goes out or comes in
    there, as a net label of a schematic. NULL or "" removes it.
*)
val node_graph_set_pin_tag : Types.widget -> int -> string option -> unit

(** R_TRUE: the link stays (its pins are linked, the application keeps
    it) but is not drawn and not picked: its two ends are shown otherwise (pin
    tags naming it, as the labels of a schematic stand for a wire).
*)
val node_graph_set_link_hidden : Types.widget -> int -> bool -> unit

(** How much a pin stands out, as while a wire is pulled: 1 shows it as a pin
    to go to, -1 steps it back, 0 as usual (an application that links in two clicks).
*)
val node_graph_set_pin_emphasis : Types.widget -> pin:int -> emphasis:int -> unit

(** The pin whose tag (Rnode_graph_set_pin_tag) is under a point of the widget, or 0: the chip only, not the pin. *)
val node_graph_get_tag_at : Types.widget -> x:float -> y:float -> int

(** R_TRUE: the pin's tag is drawn as under the pointer (a stronger fill, a
    thicker edge) — every tag of one net lit while the pointer is on one of them.
*)
val node_graph_set_pin_tag_lit : Types.widget -> int -> bool -> unit

(** Pin labels wider than `width` (logical units) are cut short with an
    ellipsis and the nodes are laid out with them so (compact ports); 0, the
    default, shows every label whole.
*)
val node_graph_set_pin_label_width : Types.widget -> float -> unit

val node_graph_get_pin_label_width : Types.widget -> float

(** Color of the badge pill of one node (Rnode_graph_set_node_badge); its text turns dark or light to suit it. A negative component restores the look's color. *)
val node_graph_set_node_badge_color : Types.widget -> int -> r:float -> g:float -> b:float -> unit

val block_editor_create : unit -> (Types.widget, Error.t) result

(** A kind of block, and its block in the palette. Returns its index, -1 on an error. *)
val block_editor_add_kind : Types.widget -> name:string -> label:string -> Types.Block_shape.t -> string -> int

(** Color of the blocks of a category (Raven picks one from its name otherwise). *)
val block_editor_set_category_color : Types.widget -> string -> r:float -> g:float -> b:float -> unit

val block_editor_set_palette_visible : Types.widget -> bool -> unit

(** A new block, the top of a script of its own at x, y (canvas units). Returns it, 0 on an error. *)
val block_editor_add_block : Types.widget -> string -> x:float -> y:float -> int

(** Removes a block and everything that hangs under it. *)
val block_editor_remove_block : Types.widget -> int -> unit

val block_editor_clear : Types.widget -> unit

(** Puts a block (with what is under it) at a place of another one. R_FALSE when it does not fit there. *)
val block_editor_attach : Types.widget -> block:int -> target:int -> place:Types.Block_place.t -> index:int -> bool

(** Takes a block (with what is under it) out: a script of its own at x, y. *)
val block_editor_detach : Types.widget -> int -> x:float -> y:float -> unit

val block_editor_get_script_count : Types.widget -> int

(** The top block of a script. *)
val block_editor_get_script : Types.widget -> int -> int

val block_editor_get_kind : Types.widget -> int -> string option

(** The block under it, 0 if none. *)
val block_editor_get_next : Types.widget -> int -> int

val block_editor_get_mouth_count : Types.widget -> int -> int

(** The first block in a mouth of a C block, 0 if empty. *)
val block_editor_get_body : Types.widget -> block:int -> mouth:int -> int

val block_editor_get_slot_count : Types.widget -> int -> int

(** The value block in a slot, 0 if the slot holds a typed value. *)
val block_editor_get_input : Types.widget -> block:int -> slot:int -> int

(** The typed value of a slot. *)
val block_editor_get_value : Types.widget -> block:int -> slot:int -> string option

val block_editor_set_value : Types.widget -> block:int -> slot:int -> string -> unit

(** Where a block hangs: the block it hangs from (0: the top of a script). *)
val block_editor_get_parent : Types.widget -> int -> int * int * int

val block_editor_get_position : Types.widget -> int -> float * float

(** R_TRUE: the block is running: a halo breathes around it. *)
val block_editor_set_block_glow : Types.widget -> int -> bool -> unit

(** Every script as text (valid until the next call). *)
val block_editor_save : Types.widget -> string

(** Replaces the scripts with those of a text from Rblock_editor_save. *)
val block_editor_load : Types.widget -> string -> int

(** The choices of a %m slot of a kind, separated by '\n' ("" : the slot is typed in). *)
val block_editor_set_slot_options : Types.widget -> string -> int -> string -> unit

(** R_FALSE: the kind is not in the palette (its blocks stay where they are). *)
val block_editor_set_kind_visible : Types.widget -> string -> bool -> unit

(** A new label for a kind (a function that takes one more input...).
    The blocks of that kind keep the values of the slots that are still there.
*)
val block_editor_set_kind_label : Types.widget -> kind:string -> label:string -> bool

(** R_FALSE: the user cannot delete the block (the entry of a function). Not saved. *)
val block_editor_set_block_deletable : Types.widget -> int -> bool -> unit

val block_editor_get_selection_count : Types.widget -> int

val block_editor_get_selected : Types.widget -> int -> int

(** Selects a block (add: R_FALSE clears the selection first ; block 0 : only clears). *)
val block_editor_select : Types.widget -> int -> bool -> unit

(** Pan (canvas units at the top left) and zoom. *)
val block_editor_get_view : Types.widget -> float * float * float

val block_editor_set_view : Types.widget -> x:float -> y:float -> zoom:float -> unit

(** The number of changes (runs of lines removed and / or added) between two texts. Any thread. *)
val diff_count_changes : left:string -> right:string -> Types.Diff_flags.t -> int

val diff_view_create : unit -> (Types.widget, Error.t) result

(** The two texts to compare (NULL: empty). Lines end with "\n" or "\r\n". *)
val diff_view_set_texts : Types.widget -> left:string option -> right:string option -> unit

(** Names shown over the two sides (file names, "Before" / "After"); NULL: none. Their extension chooses the colors of the code. *)
val diff_view_set_names : Types.widget -> left_name:string option -> right_name:string option -> unit

(** Compares two files. Their paths become the names unless names
    were given. Returns: R_FALSE when a file cannot be read (it is compared
    as empty).
*)
val diff_view_load_files : Types.widget -> left_path:string -> right_path:string -> bool

(** Shows a patch (unified diff: the output of `git diff`, `diff -u`)
    instead of two texts: each file with its name, each hunk with its header.
    Returns: R_FALSE when the text holds no hunk (nothing is shown).
*)
val diff_view_set_patch : Types.widget -> string -> bool

val diff_view_set_mode : Types.widget -> Types.Diff_view_mode.t -> unit

val diff_view_get_mode : Types.widget -> Types.Diff_view_mode.t

(** Unchanged lines shown around each change (3 by default); the
    others are folded. A negative number shows every line.
*)
val diff_view_set_context : Types.widget -> int -> unit

val diff_view_get_context : Types.widget -> int

(** How lines are compared: RDiffFlags (0 by default). Not used by a patch. *)
val diff_view_set_flags : Types.widget -> Types.Diff_flags.t -> unit

val diff_view_get_flags : Types.widget -> Types.Diff_flags.t

(** Marks the words that changed inside a changed line (default R_TRUE). *)
val diff_view_set_word_diff : Types.widget -> bool -> unit

(** Shows the numbers of the lines (default R_TRUE). *)
val diff_view_set_line_numbers : Types.widget -> bool -> unit

(** Colors the code as the text editor does: a language name of
    Rlanguage_register ("C", "Python", "JSON"...), "None" for plain text,
    NULL (default) to guess it from the extension of the names.
*)
val diff_view_set_language : Types.widget -> string option -> unit

(** The number of changes: runs of lines removed and / or added. *)
val diff_view_get_change_count : Types.widget -> int

(** Where a change is: its first line and its number of lines on
    each side (a count of 0: nothing on that side; the line is then the one
    after which the other side's lines go). Returns: R_FALSE when there is
    no such change.
*)
val diff_view_get_change : Types.widget -> int -> bool * int * int * int * int

(** Scrolls to a change (from 0) and marks it as the current one. *)
val diff_view_go_to_change : Types.widget -> int -> unit

(** The current change, -1 before the first one is gone to. *)
val diff_view_get_current_change : Types.widget -> int

(** Goes to the next / previous change. Returns: Its index, -1 when there is none. *)
val diff_view_next_change : Types.widget -> int

val diff_view_prev_change : Types.widget -> int

(** The rows shown, folds, hunk headers and notes included. *)
val diff_view_get_row_count : Types.widget -> int

(** What a row shows, and the numbers of its lines (0 for a side it
    has no line of). A fold gives the first line it hides on each side.
*)
val diff_view_get_row : Types.widget -> int -> Types.Diff_row_kind.t * int * int

(** The text of a row on one side (in unified mode the side does not
    matter for a line); a fold, a hunk, a file or a note give their label.
    Valid until the next call. "" when there is none.
*)
val diff_view_get_row_text : Types.widget -> row:int -> side:Types.Diff_side.t -> string

(** Shows the lines of a fold. Returns: R_FALSE when the row is not a fold. *)
val diff_view_expand : Types.widget -> int -> bool

(** The first row at the top of the view; Rdiff_view_scroll_to_row brings one there. *)
val diff_view_get_first_visible_row : Types.widget -> int

val diff_view_scroll_to_row : Types.widget -> int -> unit

(** Attaches a short note to a line (a review comment, an error): a
    mark in the gutter and the text in a row under the line, which is never
    folded away. Several notes may go to one line.
*)
val diff_view_add_annotation : Types.widget -> side:Types.Diff_side.t -> line:int -> string -> unit

val diff_view_clear_annotations : Types.widget -> unit

(** The text selected by the user ("" when none), one line after another. *)
val diff_view_get_selected_text : Types.widget -> string

val mermaid_view_create : string -> (Types.widget, Error.t) result

(** The text of the diagram (NULL: none). It is read and laid out again. *)
val mermaid_view_set_source : Types.widget -> string option -> unit

val mermaid_view_get_source : Types.widget -> string

(** Reads the text of a file (a .mmd) as the diagram. Returns: R_FALSE when it cannot be read. *)
val mermaid_view_load_file : Types.widget -> string -> bool

(** The kind of diagram read; R_MERMAID_NONE for an empty text or an error. *)
val mermaid_view_get_kind : Types.widget -> Types.Mermaid_kind.t

(** The line (from 1) of the first error of the text; 0 when it was read. *)
val mermaid_view_get_error_line : Types.widget -> int

(** What the error is ("unknown statement \"foo\""); "" when none. *)
val mermaid_view_get_error : Types.widget -> string

(** "flowchart with 12 nodes and 11 links": the accessible name of the view. *)
val mermaid_view_get_summary : Types.widget -> string

(** The nodes of a flowchart or a state diagram (states, the start
    and end points), the participants of a sequence diagram, the slices of
    a pie.
*)
val mermaid_view_get_node_count : Types.widget -> int

(** A node: its name in the text, its label, and its rectangle in the
    units of the diagram (Rmermaid_view_get_scale gives the size on screen).
    Any pointer may be NULL. The texts are valid until the source changes.
    Returns: R_FALSE when `index` is out of range.
*)
val mermaid_view_get_node : Types.widget -> int -> bool * string option * string option * float * float * float * float

(** Links of a graph, transitions of a state diagram, messages of a sequence diagram. *)
val mermaid_view_get_edge_count : Types.widget -> int

(** The nodes a link goes from and to (indices of Rmermaid_view_get_node), and its label. *)
val mermaid_view_get_edge : Types.widget -> int -> int * int * int * string option

(** The size of the diagram in its own units (at the font size of the widget). *)
val mermaid_view_get_diagram_size : Types.widget -> float * float

val mermaid_view_set_fit : Types.widget -> Types.Mermaid_fit.t -> unit

val mermaid_view_get_fit : Types.widget -> Types.Mermaid_fit.t

(** A factor applied to the size of the diagram (1 by default; 0.25 to 8). *)
val mermaid_view_set_zoom : Types.widget -> float -> unit

val mermaid_view_get_zoom : Types.widget -> float

(** The scale the diagram is drawn at: the zoom, and what the fit made of it. *)
val mermaid_view_get_scale : Types.widget -> float

(** Writes the view as shown as a PNG file (the window is captured,
    Rwindow_capture). Returns: R_FALSE when the view is not in a shown
    window, the backend cannot capture, or the file cannot be written.
*)
val mermaid_view_save_png : Types.widget -> string -> bool

(** Writes the diagram as an SVG file, in the colors of the theme. *)
val mermaid_view_save_svg : Types.widget -> string -> bool

(** Reads a text without drawing it: what an editor checks as the
    user types. Callable from any thread.
    error_line Receives the line of the first error (from 1), 0 when none; may be NULL.
    Returns: The kind of diagram; R_MERMAID_NONE when the text is empty or has an error.
*)
val mermaid_check : string -> Types.Mermaid_kind.t * int
