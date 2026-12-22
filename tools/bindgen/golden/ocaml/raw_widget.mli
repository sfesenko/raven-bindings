(* Generated from the C headers by tools/bindgen (Raven 0.3): do not edit. *)
[@@@warning "-33"]

open Ctypes
open Raven_common.Types

(** Creates a widget. It is not shown until it is added to a parent
    that belongs to a window (Rwidget_add_child, Rwindow_set_content).
*)
val rwidget_create : int -> rid

(** Deletes a widget and all its descendants. *)
val rwidget_destroy : rid -> unit

val rwidget_is_valid : rid -> bool

val rwidget_get_type : rid -> int

(** Appends a child to a panel. The parent takes ownership.
    A widget that already has a parent is moved.
    Returns: `child`, so calls can be nested:
            Rid ok = Rwidget_add_child(row, Rbutton_create("OK"));
            R_INVALID_ID when the child replaced in a single-child container
            had a destroy callback that destroyed the container or `child`;
            `child`, when it is still there, is then not added.
*)
val rwidget_add_child : parent:rid -> child:rid -> rid

val rwidget_insert_child : parent:rid -> child:rid -> int -> rid

(** Detaches a child without deleting it. The caller owns it again. *)
val rwidget_remove_child : parent:rid -> child:rid -> unit

(** Deletes every child of a panel. *)
val rwidget_clear_children : rid -> unit

val rwidget_get_parent : rid -> rid

val rwidget_get_child_count : rid -> int

val rwidget_get_child : rid -> int -> rid

(** Returns: The window showing the widget, or R_INVALID_ID. *)
val rwidget_get_window : rid -> rid

val rwidget_set_name : rid -> string -> unit

val rwidget_get_name : rid -> string

(** Finds a widget by name.
    scope A window or a widget; the search covers its whole subtree.
    Returns: R_INVALID_ID when no widget has that name.
*)
val rwidget_find : rid -> string -> rid

(** Space kept around the child, inside its slot. All panels. *)
val rslot_set_padding : rid -> left:float -> top:float -> right:float -> bottom:float -> unit

(** Alignment of the child inside its slot. Default: fill. All panels. *)
val rslot_set_halign : rid -> int -> unit

val rslot_set_valign : rid -> int -> unit

(** The slot takes the desired size of the child along the panel
    direction (Slate AutoWidth / AutoHeight). This is the default.
    VBox, HBox.
*)
val rslot_set_auto : rid -> unit

(** The slot shares the space left by the auto slots, in proportion
    to `coefficient` (Slate FillWidth / FillHeight). VBox, HBox.
    In a Splitter, the coefficient is the relative size of the pane.
*)
val rslot_set_fill : rid -> float -> unit

(** Upper bound of the slot along the panel direction. 0 = none. VBox, HBox. *)
val rslot_set_max_size : rid -> float -> unit

(** Cell of the child. Grid, UniformGrid. *)
val rslot_set_grid : rid -> column:int -> row:int -> unit

val rslot_set_grid_span : rid -> column_span:int -> row_span:int -> unit

(** Canvas placement. Anchors are fractions of the canvas size (0..1).
      - anchors equal on an axis: the child is at anchor + position, with
        the slot size (or its desired size when the slot size is <= 0);
      - anchors different on an axis: the child stretches between them,
        position and size are then the near and far margins.
    Alignment is the pivot of the child (0,0 = top-left, 0.5,0.5 = center).
*)
val rslot_set_anchors : rid -> min_x:float -> min_y:float -> max_x:float -> max_y:float -> unit

val rslot_set_position : rid -> x:float -> y:float -> unit

val rslot_set_size : rid -> width:float -> height:float -> unit

val rslot_set_alignment : rid -> x:float -> y:float -> unit

(** Title of the tab showing the child. TabView. *)
val rslot_set_title : rid -> string -> unit

val rwidget_set_visibility : rid -> int -> unit

val rwidget_get_visibility : rid -> int

(** A disabled widget ignores input and is drawn dimmed, with its descendants. *)
val rwidget_set_enabled : rid -> bool -> unit

val rwidget_is_enabled : rid -> bool

(** R_FALSE lets mouse events pass through the widget (not its children). *)
val rwidget_set_hit_testable : rid -> bool -> unit

(** Opacity multiplier applied to the widget and its descendants (0..1). *)
val rwidget_set_opacity : rid -> float -> unit

(** Gives the widget a transition that plays each time it appears:
    when its window is first drawn, when it is added to a window that is
    shown, and when it becomes visible again (Rwidget_set_visibility, a
    tab or a switcher showing it). In XML: Appear="FlyUp" AppearDelay="0.1".
    delay_seconds Time before it starts. Give growing delays to the
    items of a group to make them arrive one after the other.
*)
val rwidget_set_transition : rid -> int -> float -> unit

(** Plays a transition once, now, whatever the widget was given with Rwidget_set_transition. *)
val rwidget_play_transition : rid -> int -> float -> unit

(** R_TRUE clips the descendants to the bounds of the widget. *)
val rwidget_set_clipping : rid -> bool -> unit

(** Text shown when the cursor rests on the widget. NULL removes it. A label, which otherwise
     lets the mouse through, takes the hover while it has a tooltip (events it does not use still bubble).
*)
val rwidget_set_tooltip : rid -> string option -> unit

(** Returns: The tooltip text of the widget, "" when it has none. *)
val rwidget_get_tooltip : rid -> string

val rwidget_set_cursor : rid -> int -> unit

(** Size constraints, in logical units. They apply to the desired size the
    widget reports to its parent. A negative value removes the constraint
    on that axis.
*)
val rwidget_set_size : rid -> width:float -> height:float -> unit

val rwidget_set_min_size : rid -> width:float -> height:float -> unit

val rwidget_set_max_size : rid -> width:float -> height:float -> unit

(** Bounds of the widget in its window, in logical units, after the last layout.

    Returns (x, y, width, height).
*)
val rwidget_get_rect : rid -> float * float * float * float

(** Returns (width, height). *)
val rwidget_get_desired_size : rid -> float * float

val rwidget_is_hovered : rid -> bool

val rwidget_set_focusable : rid -> bool -> unit

(** Gives the keyboard focus to the widget, and scrolls it into view (Rwidget_scroll_into_view). *)
val rwidget_focus : rid -> unit

val rwidget_is_focused : rid -> bool

val rwidget_set_user_handle : rid -> unit ptr -> unit

val rwidget_get_user_handle : rid -> unit ptr

val rwidget_set_destroy_callback : rid -> r_widget_destroy_callback option -> unit ptr -> unit

val rwidget_set_event_callback : rid -> r_widget_event_callback option -> unit ptr -> unit

(** Name of the action fired by the main event of the widget: button
    click, value change, text commit, item activation (see Raction_bind).
*)
val rwidget_set_action : rid -> string -> unit

val rwidget_get_action : rid -> string

(** Makes the widget a target for what is dragged from other
    applications: files from the file manager, text. It is highlighted
    while a drop on it would be accepted. NULL removes the callback.
*)
val rwidget_set_drop_callback : rid -> r_drop_callback option -> unit ptr -> unit

(** In a window created with R_WINDOW_CUSTOM_HEADER: dragging the
    widget moves the window and a double click maximizes it, as a title bar
    does. The buttons, fields and other controls inside it keep working.
    In XML: WindowDrag="true".
*)
val rwidget_set_window_drag : rid -> bool -> unit

(** Deepest widget of a subtree under a point of its window, or R_INVALID_ID. *)
val rwidget_hit_test : rid -> x:float -> y:float -> rid

(** Deepest visible widget of a subtree under a point of its window,
    whether it reacts to the pointer or not: a label, a panel, a disabled
    button. What a design tool selects with a click.
*)
val rwidget_pick : rid -> x:float -> y:float -> rid

(** Menu opened by a right click on the widget. The widget does not own it.

    Pass [R_INVALID_ID] to remove the context menu.
*)
val rwidget_set_context_menu : widget:rid -> menu:rid -> unit

(** Asks for the widget to be laid out and painted again. *)
val rwidget_invalidate : rid -> unit

(** Overrides a theme color for one widget. R_COLOR_TEXT is also
    inherited by its descendants.
*)
val rwidget_set_color : rid -> int -> r:float -> g:float -> b:float -> a:float -> unit

val rwidget_clear_color : rid -> int -> unit

(** The color the widget is drawn with for a role: its own, else
    the one of the styles of its theme that apply to it, else the one of
    its theme. What a custom widget should draw itself with.

    Returns (r, g, b, a).
*)
val rwidget_get_color : rid -> int -> float * float * float * float

(** Gives one widget a material of its own, whatever the theme:
    a solid button in a glass window, a panel of clear glass in a flat one.
    A widget that draws no surface (a box, a label) gets one of this
    material behind it: any widget can become a panel of glass.
    In XML: Material="Glass | FrostedGlass | TintedGlass | Solid".
    material R_MATERIAL_DEFAULT follows the theme again.
*)
val rwidget_set_material : rid -> int -> unit

(** Returns: The material the widget is drawn with: its own, or the one of the theme. *)
val rwidget_get_material : rid -> int

(** Overrides a theme metric for one widget. *)
val rwidget_set_metric : rid -> int -> float -> unit

val rwidget_clear_metric : rid -> int -> unit

(** Returns: The metric the widget uses: its own, else the one of a style,
    else the one of its theme; grown for larger text
    (Raccessibility_set_text_scale) and for a finger (RTouchSettings::min_touch_size).
*)
val rwidget_get_metric : rid -> int -> float

(** Classes of the widget, separated by spaces ("danger large"):
    the styles of the theme made for these classes apply to it
    (Rtheme_set_style_color, <Style Class="danger" .../> in a theme file).
    In XML: Class="...". NULL or "" removes them.
*)
val rwidget_set_class : rid -> string option -> unit

(** Returns: The classes, "" when it has none. Valid until they change. *)
val rwidget_get_class : rid -> string

val rwidget_add_class : rid -> string -> unit

val rwidget_remove_class : rid -> string -> unit

val rwidget_has_class : rid -> string -> bool

(** Gives the widget and everything inside it a theme of their own,
    by name ("Dark", "GlassLight", or a theme of Rtheme_load): a dark side
    bar in a light window, a preview of another theme. Menus and lists
    opened from inside follow. In XML: Theme="...".
    name NULL or "" follows the parent (the application theme) again.
    Returns: R_FALSE, after reporting an error, when no theme has that name.
*)
val rwidget_set_theme : rid -> string option -> bool

(** Returns: Name of the theme the widget is drawn with. *)
val rwidget_get_theme : rid -> string

(** Gives the widget and everything inside it a font, for the texts
    that have none of their own (a label given Rlabel_set_font keeps its
    own): a tool whose panels wear one font while the interface it shows
    keeps the font of the application. Menus and lists opened from inside
    follow.
    font R_INVALID_ID: the font of the parent (in the end, the one of the theme, Rtheme_set_font) again.
*)
val rwidget_set_font : widget:rid -> font:rid -> unit

(** Returns: The font given to the widget itself, or R_INVALID_ID. *)
val rwidget_get_font : rid -> rid
