(* Generated from the C headers by tools/bindgen (Raven 0.3): do not edit. *)
[@@@warning "-33"]

(** Gap inserted between neighbouring children. *)
val panel_set_spacing : Types.widget -> float -> unit

val panel_get_spacing : Types.widget -> float

(** Lets a column / row grow to take a share of the free space
    (Slate FillColumn / FillRow). 0 sizes it to its content (default).
*)
val grid_set_column_fill : Types.widget -> int -> float -> unit

val grid_set_row_fill : Types.widget -> int -> float -> unit

(** Places children automatically, left to right then top to bottom,
    in the given number of columns. 0 uses the grid cell of each slot (default).
*)
val uniform_grid_set_columns : Types.widget -> int -> unit

val uniform_grid_set_min_cell_size : Types.widget -> width:float -> height:float -> unit

(** Space between the outline and the child. *)
val border_set_padding : Types.widget -> left:float -> top:float -> right:float -> bottom:float -> unit

(** Background color (R_COLOR_PANEL of this widget). Alpha 0 draws no background. *)
val border_set_background : Types.widget -> r:float -> g:float -> b:float -> a:float -> unit

(** Outline width and color. Width 0 draws no outline (default). *)
val border_set_outline : Types.widget -> width:float -> r:float -> g:float -> b:float -> a:float -> unit

val border_set_corner_radius : Types.widget -> top_left:float -> top_right:float -> bottom_right:float -> bottom_left:float -> unit

(** Soft drop shadow behind the border. Blur 0 disables it (default). *)
val border_set_shadow : Types.widget -> blur:float -> offset_x:float -> offset_y:float -> unit

(** What the border is made of. R_MATERIAL_GLASS turns it into a
    panel of glass tinted by its background color (the alpha of the color
    is the strength of the tint): floating tool bars, side bars, cards.
*)
val border_set_material : Types.widget -> Types.Material.t -> unit

(** Keeps the child at a fixed width / height ratio, as large as fits.
    0 disables it (default). The fixed, minimum and maximum sizes are set
    with Rwidget_set_size, Rwidget_set_min_size and Rwidget_set_max_size.
*)
val size_box_set_aspect_ratio : Types.widget -> float -> unit

val spacer_set_size : Types.widget -> width:float -> height:float -> unit

(** Direction in which children are stacked and scrolled. Default: R_VERTICAL. *)
val scroll_box_set_orientation : Types.widget -> Types.Orientation.t -> unit

(** R_TRUE also scrolls across the stacking direction when the content is too large. *)
val scroll_box_set_scroll_both : Types.widget -> bool -> unit

val scroll_box_set_offset : Types.widget -> x:float -> y:float -> unit

val scroll_box_get_offset : Types.widget -> float * float

val scroll_box_scroll_to_end : Types.widget -> unit

(** Scrolls every ScrollBox above the widget so that the widget is
    visible. The library does it by itself for the focused widget when the
    focus comes from Tab or Rwidget_focus, and for a text field above the
    on-screen keyboard (Rwindow_get_keyboard_area).
*)
val widget_scroll_into_view : Types.widget -> unit

(** R_HORIZONTAL puts the panes side by side (default), R_VERTICAL stacks them. *)
val splitter_set_orientation : Types.widget -> Types.Orientation.t -> unit

val splitter_set_min_pane_size : Types.widget -> float -> unit

(** Creates a panel that shows what is behind it out of focus,
    with one child over it. In XML:

      <BackgroundBlur Style="Frosted" Radius="24" CornerRadius="18" Padding="16">
          <Label>Over a blurred view of the window</Label>
      </BackgroundBlur>

    It works in any theme and with any material: it is not the glass of
    the glass themes (which bends and reflects), but the looks of
    RBlurStyle. Unlike the opacity of a widget, it does not let what is
    behind show sharp.
*)
val background_blur_create : unit -> (Types.widget, Error.t) result

val background_blur_set_style : Types.widget -> Types.Blur_style.t -> unit

val background_blur_get_style : Types.widget -> Types.Blur_style.t

(** How far what is behind goes out of focus, in logical units:
    4 softens, 20 hides the details, 60 leaves only colors. A negative
    value (the default) uses R_METRIC_BLUR_RADIUS of the theme.
*)
val background_blur_set_radius : Types.widget -> float -> unit

val background_blur_get_radius : Types.widget -> float

(** Color laid over the blur; its alpha is how much of it. Without
    one, R_BLUR_PLAIN has none and the other styles take theirs from the
    theme (R_COLOR_PANEL).
*)
val background_blur_set_tint : Types.widget -> r:float -> g:float -> b:float -> a:float -> unit

(** Removes the tint given with Rbackground_blur_set_tint. *)
val background_blur_clear_tint : Types.widget -> unit

(** Saturation of what is seen through: 1 = as it is, 0 = gray, 1.5 = vivid. Negative = the one of the style. *)
val background_blur_set_saturation : Types.widget -> float -> unit

(** Fine grain over the blur, 0 = none .. 1. Negative = the one of the style. *)
val background_blur_set_grain : Types.widget -> float -> unit

val background_blur_set_corner_radius : Types.widget -> top_left:float -> top_right:float -> bottom_right:float -> bottom_left:float -> unit

(** Space between the edge and the child. *)
val background_blur_set_padding : Types.widget -> left:float -> top:float -> right:float -> bottom:float -> unit

(** Soft shadow under the panel; blur 0 = none (default). *)
val background_blur_set_shadow : Types.widget -> float -> unit

val switcher_set_index : Types.widget -> int -> unit

val switcher_get_index : Types.widget -> int

(** Adds a page. Same as Rwidget_add_child followed by Rslot_set_title.
    Returns: The index of the new tab, or -1.
*)
val tab_view_add_tab : Types.widget -> string -> Types.widget -> int

val tab_view_set_active : Types.widget -> int -> unit

val tab_view_get_active : Types.widget -> int

(** Documents mode: the major tabs of an application (the level,
    then one tab per open asset, as in Unreal): tabs on the left with an
    icon and a close button (a middle click closes too), shrinking when
    they do not fit, no slide between pages. XML: Documents="true".
*)
val tab_view_set_documents : Types.widget -> int -> unit

val tab_view_get_tab_count : Types.widget -> int

(** The page of a tab, R_INVALID_ID if none. *)
val tab_view_get_tab : Types.widget -> int -> Types.widget option

(** Index of the tab of a page, -1 if none. *)
val tab_view_find_tab : tab_view:Types.widget -> content:Types.widget -> int

val tab_view_set_tab_title : tab_view:Types.widget -> content:Types.widget -> string -> unit

(** Icon before the title (documents). R_INVALID_ID removes it; tint: a mask in the text color (always, for an SVG in currentColor). XML: Slot.Icon. *)
val tab_view_set_tab_icon : tab_view:Types.widget -> content:Types.widget -> texture:Types.resource option -> u0:float -> v0:float -> u1:float -> v1:float -> bool -> unit

(** R_FALSE: no close button (documents ; the level tab). Tabs can be closed by default. *)
val tab_view_set_tab_closable : tab_view:Types.widget -> content:Types.widget -> bool -> unit

(** Shows the tab of a page (the changed callback is called). *)
val tab_view_show_tab : tab_view:Types.widget -> content:Types.widget -> unit

val expander_set_title : Types.widget -> string -> unit

val expander_get_title : Types.widget -> string

val expander_set_expanded : Types.widget -> bool -> unit

val expander_is_expanded : Types.widget -> bool

(** Direction of every window: R_DIRECTION_AUTO (the default), _LTR or _RTL. *)
val set_layout_direction : Types.Direction.t -> unit

(** The direction the windows use now: R_DIRECTION_LTR or _RTL. *)
val get_layout_direction : unit -> Types.Direction.t

(** Direction of a part of a window: R_DIRECTION_INHERIT, _LTR or _RTL. *)
val widget_set_direction : Types.widget -> Types.Direction.t -> unit

(** The direction the widget is laid out in: R_DIRECTION_LTR or _RTL. *)
val widget_get_direction : Types.widget -> Types.Direction.t
