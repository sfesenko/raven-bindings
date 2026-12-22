(* Generated from the C headers by tools/bindgen (Raven 0.3): do not edit. *)
[@@@warning "-33"]

(** Creates a widget. It is not shown until it is added to a parent
    that belongs to a window (Rwidget_add_child, Rwindow_set_content).
*)
val create : Types.Widget_type.t -> (Types.widget, Error.t) result

(** Deletes a widget and all its descendants. *)
val destroy : Types.widget -> unit

val is_valid : Types.widget -> bool

val get_type : Types.widget -> Types.Widget_type.t

(** Appends a child to a panel. The parent takes ownership.
    A widget that already has a parent is moved.
    Returns: `child`, so calls can be nested:
            Rid ok = Rwidget_add_child(row, Rbutton_create("OK"));
            R_INVALID_ID when the child replaced in a single-child container
            had a destroy callback that destroyed the container or `child`;
            `child`, when it is still there, is then not added.
*)
val add_child : parent:Types.widget -> child:Types.widget -> (Types.widget, Error.t) result

val insert_child : parent:Types.widget -> child:Types.widget -> int -> (Types.widget, Error.t) result

(** Detaches a child without deleting it. The caller owns it again. *)
val remove_child : parent:Types.widget -> child:Types.widget -> unit

(** Deletes every child of a panel. *)
val clear_children : Types.widget -> unit

val get_parent : Types.widget -> Types.widget option

val get_child_count : Types.widget -> int

val get_child : Types.widget -> int -> Types.widget option

(** Returns: The window showing the widget, or R_INVALID_ID. *)
val get_window : Types.widget -> Types.window option

val set_name : Types.widget -> string -> unit

val get_name : Types.widget -> string

(** Finds a widget by name.
    scope A window or a widget; the search covers its whole subtree.
    Returns: R_INVALID_ID when no widget has that name.
*)
val find : Types.target -> string -> Types.widget option

(** Space kept around the child, inside its slot. All panels. *)
val slot_set_padding : Types.widget -> left:float -> top:float -> right:float -> bottom:float -> unit

(** Alignment of the child inside its slot. Default: fill. All panels. *)
val slot_set_halign : Types.widget -> Types.Rh_align.t -> unit

val slot_set_valign : Types.widget -> Types.Rv_align.t -> unit

(** The slot takes the desired size of the child along the panel
    direction (Slate AutoWidth / AutoHeight). This is the default.
    VBox, HBox.
*)
val slot_set_auto : Types.widget -> unit

(** The slot shares the space left by the auto slots, in proportion
    to `coefficient` (Slate FillWidth / FillHeight). VBox, HBox.
    In a Splitter, the coefficient is the relative size of the pane.
*)
val slot_set_fill : Types.widget -> float -> unit

(** Upper bound of the slot along the panel direction. 0 = none. VBox, HBox. *)
val slot_set_max_size : Types.widget -> float -> unit

(** Cell of the child. Grid, UniformGrid. *)
val slot_set_grid : Types.widget -> column:int -> row:int -> unit

val slot_set_grid_span : Types.widget -> column_span:int -> row_span:int -> unit

(** Canvas placement. Anchors are fractions of the canvas size (0..1).
      - anchors equal on an axis: the child is at anchor + position, with
        the slot size (or its desired size when the slot size is <= 0);
      - anchors different on an axis: the child stretches between them,
        position and size are then the near and far margins.
    Alignment is the pivot of the child (0,0 = top-left, 0.5,0.5 = center).
*)
val slot_set_anchors : Types.widget -> min_x:float -> min_y:float -> max_x:float -> max_y:float -> unit

val slot_set_position : Types.widget -> x:float -> y:float -> unit

val slot_set_size : Types.widget -> width:float -> height:float -> unit

val slot_set_alignment : Types.widget -> x:float -> y:float -> unit

(** Title of the tab showing the child. TabView. *)
val slot_set_title : Types.widget -> string -> unit

val set_visibility : Types.widget -> Types.Visibility.t -> unit

val get_visibility : Types.widget -> Types.Visibility.t

(** A disabled widget ignores input and is drawn dimmed, with its descendants. *)
val set_enabled : Types.widget -> bool -> unit

val is_enabled : Types.widget -> bool

(** R_FALSE lets mouse events pass through the widget (not its children). *)
val set_hit_testable : Types.widget -> bool -> unit

(** Opacity multiplier applied to the widget and its descendants (0..1). *)
val set_opacity : Types.widget -> float -> unit

(** Gives the widget a transition that plays each time it appears:
    when its window is first drawn, when it is added to a window that is
    shown, and when it becomes visible again (Rwidget_set_visibility, a
    tab or a switcher showing it). In XML: Appear="FlyUp" AppearDelay="0.1".
    delay_seconds Time before it starts. Give growing delays to the
    items of a group to make them arrive one after the other.
*)
val set_transition : Types.widget -> Types.Transition.t -> float -> unit

(** Plays a transition once, now, whatever the widget was given with Rwidget_set_transition. *)
val play_transition : Types.widget -> Types.Transition.t -> float -> unit

(** R_TRUE clips the descendants to the bounds of the widget. *)
val set_clipping : Types.widget -> bool -> unit

(** Text shown when the cursor rests on the widget. NULL removes it. A label, which otherwise
     lets the mouse through, takes the hover while it has a tooltip (events it does not use still bubble).
*)
val set_tooltip : Types.widget -> string option -> unit

(** Returns: The tooltip text of the widget, "" when it has none. *)
val get_tooltip : Types.widget -> string

val set_cursor : Types.widget -> Types.Cursor.t -> unit

(** Size constraints, in logical units. They apply to the desired size the
    widget reports to its parent. A negative value removes the constraint
    on that axis.
*)
val set_size : Types.widget -> width:float -> height:float -> unit

val set_min_size : Types.widget -> width:float -> height:float -> unit

val set_max_size : Types.widget -> width:float -> height:float -> unit

(** Bounds of the widget in its window, in logical units, after the last layout. *)
val get_rect : Types.widget -> float * float * float * float

val get_desired_size : Types.widget -> float * float

val is_hovered : Types.widget -> bool

val set_focusable : Types.widget -> bool -> unit

(** Gives the keyboard focus to the widget, and scrolls it into view (Rwidget_scroll_into_view). *)
val focus : Types.widget -> unit

val is_focused : Types.widget -> bool

(** Name of the action fired by the main event of the widget: button
    click, value change, text commit, item activation (see Raction_bind).
*)
val set_action : Types.widget -> string -> unit

val get_action : Types.widget -> string

(** In a window created with R_WINDOW_CUSTOM_HEADER: dragging the
    widget moves the window and a double click maximizes it, as a title bar
    does. The buttons, fields and other controls inside it keep working.
    In XML: WindowDrag="true".
*)
val set_window_drag : Types.widget -> bool -> unit

(** Deepest widget of a subtree under a point of its window, or R_INVALID_ID. *)
val hit_test : Types.widget -> x:float -> y:float -> Types.widget option

(** Deepest visible widget of a subtree under a point of its window,
    whether it reacts to the pointer or not: a label, a panel, a disabled
    button. What a design tool selects with a click.
*)
val pick : Types.widget -> x:float -> y:float -> Types.widget option

(** Menu opened by a right click on the widget. The widget does not own it.

    Pass [None] to remove the context menu.
*)
val set_context_menu : widget:Types.widget -> menu:Types.widget option -> unit

(** Asks for the widget to be laid out and painted again. *)
val invalidate : Types.widget -> unit

(** Overrides a theme color for one widget. R_COLOR_TEXT is also
    inherited by its descendants.
*)
val set_color : Types.widget -> Types.Color_role.t -> r:float -> g:float -> b:float -> a:float -> unit

val clear_color : Types.widget -> Types.Color_role.t -> unit

(** The color the widget is drawn with for a role: its own, else
    the one of the styles of its theme that apply to it, else the one of
    its theme. What a custom widget should draw itself with.
*)
val get_color : Types.widget -> Types.Color_role.t -> float * float * float * float

(** Gives one widget a material of its own, whatever the theme:
    a solid button in a glass window, a panel of clear glass in a flat one.
    A widget that draws no surface (a box, a label) gets one of this
    material behind it: any widget can become a panel of glass.
    In XML: Material="Glass | FrostedGlass | TintedGlass | Solid".
    material R_MATERIAL_DEFAULT follows the theme again.
*)
val set_material : Types.widget -> Types.Material.t -> unit

(** Returns: The material the widget is drawn with: its own, or the one of the theme. *)
val get_material : Types.widget -> Types.Material.t

(** Overrides a theme metric for one widget. *)
val set_metric : Types.widget -> Types.Metric.t -> float -> unit

val clear_metric : Types.widget -> Types.Metric.t -> unit

(** Returns: The metric the widget uses: its own, else the one of a style,
    else the one of its theme; grown for larger text
    (Raccessibility_set_text_scale) and for a finger (RTouchSettings::min_touch_size).
*)
val get_metric : Types.widget -> Types.Metric.t -> float

(** Classes of the widget, separated by spaces ("danger large"):
    the styles of the theme made for these classes apply to it
    (Rtheme_set_style_color, <Style Class="danger" .../> in a theme file).
    In XML: Class="...". NULL or "" removes them.
*)
val set_class : Types.widget -> string option -> unit

(** Returns: The classes, "" when it has none. Valid until they change. *)
val get_class : Types.widget -> string

val add_class : Types.widget -> string -> unit

val remove_class : Types.widget -> string -> unit

val has_class : Types.widget -> string -> bool

(** Gives the widget and everything inside it a theme of their own,
    by name ("Dark", "GlassLight", or a theme of Rtheme_load): a dark side
    bar in a light window, a preview of another theme. Menus and lists
    opened from inside follow. In XML: Theme="...".
    name NULL or "" follows the parent (the application theme) again.
    Returns: R_FALSE, after reporting an error, when no theme has that name.
*)
val set_theme : Types.widget -> string option -> bool

(** Returns: Name of the theme the widget is drawn with. *)
val get_theme : Types.widget -> string

(** Gives the widget and everything inside it a font, for the texts
    that have none of their own (a label given Rlabel_set_font keeps its
    own): a tool whose panels wear one font while the interface it shows
    keeps the font of the application. Menus and lists opened from inside
    follow.
    font R_INVALID_ID: the font of the parent (in the end, the one of the theme, Rtheme_set_font) again.
*)
val set_font : widget:Types.widget -> font:Types.font option -> unit

(** Returns: The font given to the widget itself, or R_INVALID_ID. *)
val get_font : Types.widget -> Types.font option
