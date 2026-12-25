(* Generated from the C headers by tools/bindgen (Raven 0.3): do not edit. *)
[@@@warning "-33"]

open Ctypes
open Raven_common.Types

(** Gap inserted between neighbouring children. *)
val rpanel_set_spacing : rid -> float -> unit

val rpanel_get_spacing : rid -> float

(** Lets a column / row grow to take a share of the free space
    (Slate FillColumn / FillRow). 0 sizes it to its content (default).
*)
val rgrid_set_column_fill : rid -> int -> float -> unit

val rgrid_set_row_fill : rid -> int -> float -> unit

(** Places children automatically, left to right then top to bottom,
    in the given number of columns. 0 uses the grid cell of each slot (default).
*)
val runiform_grid_set_columns : rid -> int -> unit

val runiform_grid_set_min_cell_size : rid -> width:float -> height:float -> unit

(** Space between the outline and the child. *)
val rborder_set_padding : rid -> left:float -> top:float -> right:float -> bottom:float -> unit

(** Background color (R_COLOR_PANEL of this widget). Alpha 0 draws no background. *)
val rborder_set_background : rid -> r:float -> g:float -> b:float -> a:float -> unit

(** Outline width and color. Width 0 draws no outline (default). *)
val rborder_set_outline : rid -> width:float -> r:float -> g:float -> b:float -> a:float -> unit

val rborder_set_corner_radius : rid -> top_left:float -> top_right:float -> bottom_right:float -> bottom_left:float -> unit

(** Soft drop shadow behind the border. Blur 0 disables it (default). *)
val rborder_set_shadow : rid -> blur:float -> offset_x:float -> offset_y:float -> unit

(** What the border is made of. R_MATERIAL_GLASS turns it into a
    panel of glass tinted by its background color (the alpha of the color
    is the strength of the tint): floating tool bars, side bars, cards.
*)
val rborder_set_material : rid -> int -> unit

(** Keeps the child at a fixed width / height ratio, as large as fits.
    0 disables it (default). The fixed, minimum and maximum sizes are set
    with Rwidget_set_size, Rwidget_set_min_size and Rwidget_set_max_size.
*)
val rsize_box_set_aspect_ratio : rid -> float -> unit

val rspacer_set_size : rid -> width:float -> height:float -> unit

(** Direction in which children are stacked and scrolled. Default: R_VERTICAL. *)
val rscroll_box_set_orientation : rid -> int -> unit

(** R_TRUE also scrolls across the stacking direction when the content is too large. *)
val rscroll_box_set_scroll_both : rid -> bool -> unit

val rscroll_box_set_offset : rid -> x:float -> y:float -> unit

(** Returns (x, y). *)
val rscroll_box_get_offset : rid -> float * float

val rscroll_box_scroll_to_end : rid -> unit

(** Scrolls every ScrollBox above the widget so that the widget is
    visible. The library does it by itself for the focused widget when the
    focus comes from Tab or Rwidget_focus, and for a text field above the
    on-screen keyboard (Rwindow_get_keyboard_area).
*)
val rwidget_scroll_into_view : rid -> unit

(** R_HORIZONTAL puts the panes side by side (default), R_VERTICAL stacks them. *)
val rsplitter_set_orientation : rid -> int -> unit

val rsplitter_set_min_pane_size : rid -> float -> unit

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
val rbackground_blur_create : unit -> rid

val rbackground_blur_set_style : rid -> int -> unit

val rbackground_blur_get_style : rid -> int

(** How far what is behind goes out of focus, in logical units:
    4 softens, 20 hides the details, 60 leaves only colors. A negative
    value (the default) uses R_METRIC_BLUR_RADIUS of the theme.
*)
val rbackground_blur_set_radius : rid -> float -> unit

val rbackground_blur_get_radius : rid -> float

(** Color laid over the blur; its alpha is how much of it. Without
    one, R_BLUR_PLAIN has none and the other styles take theirs from the
    theme (R_COLOR_PANEL).
*)
val rbackground_blur_set_tint : rid -> r:float -> g:float -> b:float -> a:float -> unit

(** Removes the tint given with Rbackground_blur_set_tint. *)
val rbackground_blur_clear_tint : rid -> unit

(** Saturation of what is seen through: 1 = as it is, 0 = gray, 1.5 = vivid. Negative = the one of the style. *)
val rbackground_blur_set_saturation : rid -> float -> unit

(** Fine grain over the blur, 0 = none .. 1. Negative = the one of the style. *)
val rbackground_blur_set_grain : rid -> float -> unit

val rbackground_blur_set_corner_radius : rid -> top_left:float -> top_right:float -> bottom_right:float -> bottom_left:float -> unit

(** Space between the edge and the child. *)
val rbackground_blur_set_padding : rid -> left:float -> top:float -> right:float -> bottom:float -> unit

(** Soft shadow under the panel; blur 0 = none (default). *)
val rbackground_blur_set_shadow : rid -> float -> unit

val rswitcher_set_index : rid -> int -> unit

val rswitcher_get_index : rid -> int

(** Adds a page. Same as Rwidget_add_child followed by Rslot_set_title.
    Returns: The index of the new tab, or -1.
*)
val rtab_view_add_tab : rid -> string -> rid -> int

val rtab_view_set_active : rid -> int -> unit

val rtab_view_get_active : rid -> int

val rtab_view_set_changed_callback : rid -> r_tab_changed_callback option -> unit ptr -> unit

(** Documents mode: the major tabs of an application (the level,
    then one tab per open asset, as in Unreal): tabs on the left with an
    icon and a close button (a middle click closes too), shrinking when
    they do not fit, no slide between pages. XML: Documents="true".
*)
val rtab_view_set_documents : rid -> bool -> unit

val rtab_view_get_tab_count : rid -> int

(** The page of a tab, R_INVALID_ID if none. *)
val rtab_view_get_tab : rid -> int -> rid

(** Index of the tab of a page, -1 if none. *)
val rtab_view_find_tab : tab_view:rid -> content:rid -> int

val rtab_view_set_tab_title : tab_view:rid -> content:rid -> string -> unit

(** Icon before the title (documents). R_INVALID_ID removes it; tint: a mask in the text color (always, for an SVG in currentColor). XML: Slot.Icon. *)
val rtab_view_set_tab_icon : tab_view:rid -> content:rid -> texture:rid -> u0:float -> v0:float -> u1:float -> v1:float -> bool -> unit

(** R_FALSE: no close button (documents ; the level tab). Tabs can be closed by default. *)
val rtab_view_set_tab_closable : tab_view:rid -> content:rid -> bool -> unit

(** Shows the tab of a page (the changed callback is called). *)
val rtab_view_show_tab : tab_view:rid -> content:rid -> unit

val rtab_view_set_close_callback : rid -> r_tab_close_callback option -> unit ptr -> unit

val rexpander_set_title : rid -> string -> unit

val rexpander_get_title : rid -> string

val rexpander_set_expanded : rid -> bool -> unit

val rexpander_is_expanded : rid -> bool

val rexpander_set_changed_callback : rid -> r_expander_changed_callback option -> unit ptr -> unit

(** Direction of every window: R_DIRECTION_AUTO (the default), _LTR or _RTL. *)
val rset_layout_direction : int -> unit

(** The direction the windows use now: R_DIRECTION_LTR or _RTL. *)
val rget_layout_direction : unit -> int

(** Direction of a part of a window: R_DIRECTION_INHERIT, _LTR or _RTL. *)
val rwidget_set_direction : rid -> int -> unit

(** The direction the widget is laid out in: R_DIRECTION_LTR or _RTL. *)
val rwidget_get_direction : rid -> int
