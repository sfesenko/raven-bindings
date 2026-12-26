"""LuaJIT: declarative class specs for the widgets not hand-written in classes.lua.

The hand-written raven/classes.lua curates the common controls. This generator
emits a spec for every other widget that has a C API, so require("raven") covers
all RWidgetType values without per-widget glue. The runtime consumes these specs
exactly like the hand-written ones; unknown widgets still fall back to Widget.

Heuristics (a small overrides table refines them):
  set_X(cb, ud)            -> event  X
  set_X(v)  [1 value]      -> property X (set)
  set_X(a, b, ...)         -> method   set_X
  get_X()   [0 args]       -> property X (get)
  get_X(out*, out*, ...)   -> property X (get, out-params)
  get_X(i, ...)            -> method   get_X
  is_X()                   -> property X (get, bool)
  X(...)                   -> method   X

The generator refuses to emit unmarshalable properties/methods/events, requires
explicit return descriptors for callbacks that return values, checks the
callback inventory and verifies generated specs do not collide with each other
or inherits without an explicit documented override.

Run:  python3 tools/bindgen/bindgen.py luajit_classes
"""

import os
import re

from cparse import classify
import bindgen_shared as shared
from bindgen_core import validate_handle_tables
import callback_inventory as callbacks


_HERE = os.path.dirname(os.path.abspath(__file__))
DEFAULT_CLASSES_PATH = os.path.normpath(
    os.path.join(_HERE, "..", "..", "bindings", "luajit", "raven", "classes.lua"))

# Curated by hand in raven/classes.lua; not generated here.  This must match
# the classes actually declared in classes.lua (validate_handwritten_classes).
HANDWRITTEN = {
    "Widget", "Window", "TreeItem", "MediaPlayer",
    "Label", "Button", "TextInput", "Checkbox", "Slider",
    "ProgressBar", "ComboBox", "ListView",
}

# Callback parameters that are booleans in the raw ABI. These are audited
# explicitly; they are not deduced from parameter names.
CALLBACK_BOOL_PARAMS = {
    ("RKeyboardCallback", "visible"),
    ("RExpanderChangedCallback", "expanded"),
    ("RCheckboxChangedCallback", "checked"),
    ("RPlotSeriesCallback", "visible"),
    ("RIslandChangedCallback", "expanded"),
    ("RTableSortCallback", "descending"),
    ("RChartSliceCallback", "selected"),
    ("RDiffViewLineCallback", "in_gutter"),
    ("RXmlReloadCallback", "ok"),
    ("RTreeTableExpandCallback", "expanded"),
    ("RVideoViewFullscreenCallback", "fullscreen"),
}

# Explicit per-callback return descriptors for the generated object model.
# There is no blanket rule for int-returning callbacks.
#   close  : explicit true returns 1 (allow/delete), everything else 0
#   accept : explicit true returns 1 (accept/keep), everything else 0
#   color  : handler returns { r, g, b, a }; write float* outputs, return 1
#   string : handler returns a string or nil; stable buffer until next call
#   widget : handler returns a widget wrapper or nil; convert to Rid
EVENT_RETURN_DESCRIPTORS = {
    "Rwindow_set_close_callback": "close",
    "Rtab_view_set_close_callback": "close",
    "Rdock_area_set_close_callback": "close",
    "Rnode_graph_set_connect_callback": "accept",
    "Rtable_set_cell_edited_callback": "accept",
    "Rtable_set_cell_color_callback": "color",
    "Rlist_view_set_item_color_callback": "color",
    "Rtext_editor_set_hover_callback": "string",
    "Rtile_view_set_drag_data_callback": "string",
}

# Explicit metadata for methods returning an opaque handle. Their runtime
# return is wrapped through App:wrap (invalid ids become nil).
RID_RETURN_METHODS = {
    "Rdock_area_float_panel": "widget",
    "Rdock_area_get_panel_window": "widget",
    "Rmenu_add_menu": "widget",
    "Rmenu_add_item": "widget",
    "Rmenu_add_separator": "widget",
    "Rmenu_add_header": "widget",
    "Rmenu_bar_add_divider": "widget",
    "Rnode_graph_get_node_content": "widget",
    "Rtab_view_get_tab": "widget",
    "Rtree_view_add_item": "widget",
    "Rtree_view_get_item": "widget",
    "Rtree_view_get_selection": "widget",
    "Rtree_view_get_item_at": "widget",
}

# Properties whose getter returns an opaque handle.  The getter wraps a live
# TreeItem and returns nil when the raw id is R_INVALID_ID.  The matching
# setter is listed in TREE_ITEM_PARAMS above.
RID_RETURN_PROPERTIES = {
    "Rtree_view_get_selected_item": "tree_item",
    "Rvideo_view_get_player": "media_player",
}

def boolean_params():
    return set(shared.BOOLEAN_PARAMS)


def boolean_returns():
    return set(shared.BOOLEAN_RETURN_FUNCTIONS)


def validate_boolean_metadata(api):
    """Validate the shared audited boolean tables against the parsed API."""
    shared.validate_boolean_metadata(api)

# Audited index metadata for the object API.  The object layer uses 1-based
# dense indices (the C API uses 0-based indices); the runtime converts on the
# boundary.  Entries are explicit per C function and parameter/return: there is
# no blanket name heuristic.  Counts, sizes, flags, coordinates, dates/times,
# and tile-map z/x/y coordinates are deliberately not listed.
#
# Index functions whose C return is -1 for "none" (or an error) expose nil:
# Rchart_add_slice, Rdiff_view_next_change, Rtable_add_column/row, etc.
#
# Timeline, NodeGraph, BlockEditor and MapView use opaque integer IDs that the
# C API starts at 1 and documents as 0 = none (or -1 = error for MapView
# markers).  They are emitted with the same "index" kind in generated specs so
# the public spec vocabulary stays small, plus explicit id markers
# (id_args = { positions }, id_return = true, or id = true on a property) that
# tell the runtime to pass positive 1-based IDs through unchanged and turn
# non-positive returns into nil.  Dense list lookups in those widgets
# (get_track/get_item/get_selected, get_node, get_link, get_script, ...) have
# no id marker and convert 0-based -> 1-based.
# DiffView lines are documented by the C header as counted from 1 already, so
# line arguments/results of DiffView (including on_line_clicked) are left as
# plain numbers and are not converted twice.

INDEX_PARAMS = {
    "Rblock_editor_attach": {"index"},
    "Rblock_editor_get_script": {"index"},
    "Rblock_editor_get_body": {"mouth"},
    "Rblock_editor_get_input": {"slot"},
    "Rblock_editor_get_value": {"slot"},
    "Rblock_editor_set_value": {"slot"},
    "Rblock_editor_set_slot_options": {"slot"},
    "Rblock_editor_get_selected": {"index"},
    "Rbreadcrumb_get_item_text": {"index"},
    "Rcarousel_set_page": {"page"},
    "Rchart_remove_slice": {"slice"},
    "Rchart_set_slice_value": {"slice"},
    "Rchart_get_slice_value": {"slice"},
    "Rchart_set_slice_label": {"slice"},
    "Rchart_get_slice_label": {"slice"},
    "Rchart_set_slice_color": {"slice"},
    "Rchart_set_selected": {"slice"},
    "Rchart_set_cell": {"row", "column"},
    "Rchart_get_cell": {"row", "column"},
    "Rchart_get_row_label": {"row"},
    "Rchart_get_column_label": {"column"},
    "Rchart_get_value_at": {"index"},
    "Rdiff_view_go_to_change": {"change"},
    "Rdiff_view_get_row_text": {"row"},
    "Rdiff_view_expand": {"row"},
    "Rdiff_view_scroll_to_row": {"row"},
    "Rfile_browser_get_selection": {"index"},
    "Rgrid_set_column_fill": {"column"},
    "Rgrid_set_row_fill": {"row"},
    "Rimage_get_frame_delay": {"frame"},
    "Rimage_set_frame": {"frame"},
    "Rnode_graph_get_node": {"index"},
    "Rnode_graph_get_input": {"index"},
    "Rnode_graph_get_output": {"index"},
    "Rnode_graph_get_link": {"index"},
    "Rnode_graph_get_selected_node": {"index"},
    "Rpagination_set_page": {"page"},
    "Rpdf_view_set_page": {"page"},
    "Rpdf_view_get_page_text": {"page"},
    "Rplot_remove_series": {"series"},
    "Rplot_set_series_name": {"series"},
    "Rplot_get_series_name": {"series"},
    "Rplot_add_point": {"series"},
    "Rplot_clear_series_data": {"series"},
    "Rplot_get_point_count": {"series"},
    "Rplot_set_series_max_points": {"series"},
    "Rplot_set_series_color": {"series"},
    "Rplot_set_series_line": {"series"},
    "Rplot_set_series_marker": {"series"},
    "Rplot_set_series_marker_filled": {"series"},
    "Rplot_set_series_step": {"series"},
    "Rplot_set_series_fill": {"series"},
    "Rplot_set_series_axes": {"series"},
    "Rplot_set_series_visible": {"series"},
    "Rplot_is_series_visible": {"series"},
    "Rplot_remove_drag_line": {"line"},
    "Rplot_set_drag_line_value": {"line"},
    "Rplot_get_drag_line_value": {"line"},
    "Rplot_set_drag_line_color": {"line"},
    "Rswitcher_set_index": {"index"},
    "Rtable_set_column_header": {"column"},
    "Rtable_get_column_header": {"column"},
    "Rtable_set_column_width": {"column"},
    "Rtable_get_column_width": {"column"},
    "Rtable_set_column_fill": {"column"},
    "Rtable_set_column_sortable": {"column"},
    "Rtable_set_column_align": {"column"},
    "Rtable_set_cell": {"row", "column"},
    "Rtable_get_cell": {"row", "column"},
    "Rtable_remove_row": {"row"},
    "Rtable_set_cell_text_color": {"row", "column"},
    "Rtable_set_row_selected": {"row"},
    "Rtable_is_row_selected": {"row"},
    "Rtable_select_range": {"first", "last"},
    "Rtable_get_selection": {"index"},
    "Rtable_set_selected": {"row"},
    "Rtable_scroll_to_row": {"row"},
    "Rtable_sort": {"column"},
    "Rtable_set_column_editable": {"column"},
    "Rtable_is_column_editable": {"column"},
    "Rtable_edit_cell": {"row", "column"},
    "Rtable_set_column_kind": {"column"},
    "Rtable_get_column_kind": {"column"},
    "Rtable_is_cell_checked": {"row", "column"},
    "Rtable_set_cell_checked": {"row", "column"},
    "Rtab_view_set_active": {"index"},
    "Rtab_view_get_tab": {"index"},
    "Rtext_editor_get_line": {"line"},
    "Rtext_editor_set_cursor": {"line", "column"},
    "Rtext_editor_select": {"from_line", "from_column", "to_line", "to_column"},
    "Rtext_editor_scroll_to_line": {"line"},
    "Rtext_editor_add_cursor": {"line", "column"},
    "Rtext_editor_add_selection": {"from_line", "from_column", "to_line", "to_column"},
    "Rtext_editor_fold": {"line"},
    "Rtext_editor_unfold": {"line"},
    "Rtext_editor_is_folded": {"line"},
    "Rtext_editor_is_line_hidden": {"line"},
    "Rtext_editor_get_fold_end": {"line"},
    "Rtext_editor_get_token": {"line", "column"},
    "Rtext_editor_add_marker": {"line", "from_column", "to_column"},
    "Rrich_text_editor_get_paragraph_text": {"paragraph"},
    "Rrich_text_editor_get_paragraph_block": {"paragraph"},
    "Rrich_text_editor_get_paragraph_indent": {"paragraph"},
    "Rrich_text_editor_get_style_at": {"paragraph", "offset"},
    "Rrich_text_editor_set_selection": {
        "anchor_paragraph", "anchor_offset", "caret_paragraph", "caret_offset",
    },
    "Rtext_editor_select_match": {"index"},
    "Rtile_view_get_section_of": {"index"},
    "Rtile_view_set_section_folded": {"section"},
    "Rtile_view_is_section_folded": {"section"},
    "Rtile_view_set_selected": {"index"},
    "Rtile_view_is_selected": {"index"},
    "Rtile_view_select_only": {"index"},
    "Rtile_view_get_selection": {"nth"},
    "Rtile_view_scroll_to": {"index"},
    "Rtile_view_set_drop_highlight": {"index"},
    "Rtree_view_get_item": {"index"},
    "Rtree_view_get_selection": {"index"},
    "Rtimeline_get_track": {"index"},
    "Rtimeline_get_item": {"index"},
    "Rtimeline_get_selected": {"index"},
    "Rnode_graph_get_group": {"index"},
    "Rtree_table_get_child": {"index"},
    "Rtree_table_get_node_cell": {"column"},
    "Rtree_table_get_row_node": {"row"},
    "Rtree_table_insert_node": {"index"},
    "Rtree_table_move_node": {"index"},
    "Rtree_table_set_node_cell": {"column"},
}

INDEX_RETURNS = {
    "Rblock_editor_add_kind",
    "Rbreadcrumb_add_item",
    "Rcarousel_get_page",
    "Rchart_get_hovered",
    "Rchart_add_slice",
    "Rchart_get_selected",
    "Rchart_add_band",
    "Rdiff_view_get_current_change",
    "Rdiff_view_next_change",
    "Rdiff_view_prev_change",
    "Rdiff_view_get_first_visible_row",
    "Rimage_get_frame",
    "Rpagination_get_page",
    "Rpdf_view_get_page",
    "Rplot_add_series",
    "Rplot_add_drag_line",
    "Rswitcher_get_index",
    "Rtable_add_column",
    "Rtable_add_row",
    "Rtable_get_selected",
    "Rtable_get_current_row",
    "Rtable_get_sort_column",
    "Rtable_get_selection",
    "Rtab_view_add_tab",
    "Rtab_view_get_active",
    "Rtab_view_find_tab",
    "Rtext_editor_get_main_cursor",
    "Rtext_editor_get_match_index",
    "Rtext_editor_get_fold_end",
    "Rtile_view_get_current",
    "Rtile_view_get_section_of",
    "Rtile_view_get_section_at",
    "Rtile_view_get_selection",
    "Rtile_view_get_item_at",
    "Rtree_table_get_node_row",
}

ID_PARAMS = {
    "Rblock_editor_remove_block": {"block"},
    "Rblock_editor_attach": {"block", "target"},
    "Rblock_editor_detach": {"block"},
    "Rblock_editor_get_kind": {"block"},
    "Rblock_editor_get_next": {"block"},
    "Rblock_editor_get_mouth_count": {"block"},
    "Rblock_editor_get_body": {"block"},
    "Rblock_editor_get_slot_count": {"block"},
    "Rblock_editor_get_input": {"block"},
    "Rblock_editor_get_value": {"block"},
    "Rblock_editor_set_value": {"block"},
    "Rblock_editor_set_block_glow": {"block"},
    "Rblock_editor_set_block_deletable": {"block"},
    "Rblock_editor_select": {"block"},
    "Rmap_view_remove_marker": {"marker"},
    "Rmap_view_set_marker_position": {"marker"},
    "Rmap_view_set_marker_label": {"marker"},
    "Rmap_view_set_marker_color": {"marker"},
    "Rnode_graph_remove_node": {"node"},
    "Rnode_graph_set_node_title": {"node"},
    "Rnode_graph_get_node_title": {"node"},
    "Rnode_graph_set_node_position": {"node"},
    "Rnode_graph_set_node_color": {"node"},
    "Rnode_graph_set_node_style": {"node"},
    "Rnode_graph_set_node_content": {"node"},
    "Rnode_graph_get_node_content": {"node"},
    "Rnode_graph_set_node_name": {"node"},
    "Rnode_graph_get_node_name": {"node"},
    "Rnode_graph_add_input": {"node"},
    "Rnode_graph_add_output": {"node"},
    "Rnode_graph_remove_pin": {"pin"},
    "Rnode_graph_get_pin_node": {"pin"},
    "Rnode_graph_is_pin_output": {"pin"},
    "Rnode_graph_get_pin_label": {"pin"},
    "Rnode_graph_get_pin_type": {"pin"},
    "Rnode_graph_set_pin_name": {"pin"},
    "Rnode_graph_find_pin": {"node"},
    "Rnode_graph_get_input": {"node"},
    "Rnode_graph_get_output": {"node"},
    "Rnode_graph_set_pin_style": {"pin"},
    "Rnode_graph_connect": {"output_pin", "input_pin"},
    "Rnode_graph_disconnect": {"link"},
    "Rnode_graph_get_link_output": {"link"},
    "Rnode_graph_get_link_input": {"link"},
    "Rnode_graph_get_input_link": {"input_pin"},
    "Rnode_graph_select_node": {"node"},
    "Rnode_graph_is_node_selected": {"node"},
    "Rnode_graph_set_pin_multiple": {"pin"},
    "Rnode_graph_set_node_active": {"node"},
    "Rnode_graph_set_node_active_color": {"node"},
    "Rnode_graph_set_node_deletable": {"node"},
    "Rnode_graph_set_node_shown": {"node"},
    "Rnode_graph_set_link_shown": {"link"},
    "Rnode_graph_set_node_icon": {"node"},
    "Rnode_graph_set_node_badge": {"node"},
    "Rnode_graph_set_pin_tag": {"pin"},
    "Rnode_graph_set_link_hidden": {"link"},
    "Rnode_graph_set_pin_emphasis": {"pin"},
    "Rnode_graph_set_pin_tag_lit": {"pin"},
    "Rnode_graph_set_node_badge_color": {"node"},
    "Rtimeline_remove_track": {"track"},
    "Rtimeline_set_track_name": {"track"},
    "Rtimeline_get_track_name": {"track"},
    "Rtimeline_set_track_color": {"track"},
    "Rtimeline_set_track_height": {"track"},
    "Rtimeline_set_track_locked": {"track"},
    "Rtimeline_set_track_muted": {"track"},
    "Rtimeline_set_track_style": {"track"},
    "Rtimeline_is_track_muted": {"track"},
    "Rtimeline_add_clip": {"track"},
    "Rtimeline_add_key": {"track"},
    "Rtimeline_remove_item": {"item"},
    "Rtimeline_get_item_type": {"item"},
    "Rtimeline_get_item_track": {"item"},
    "Rtimeline_get_item_start": {"item"},
    "Rtimeline_get_item_length": {"item"},
    "Rtimeline_set_item": {"item", "track"},
    "Rtimeline_set_item_label": {"item"},
    "Rtimeline_get_item_label": {"item"},
    "Rtimeline_set_item_color": {"item"},
    "Rtimeline_set_item_style": {"item"},
    "Rtimeline_select": {"item"},
    "Rtimeline_is_selected": {"item"},
    "Rnode_graph_is_group_selected": {"group"},
    "Rnode_graph_get_group_rect": {"group"},
    "Rnode_graph_get_group_title": {"group"},
    "Rnode_graph_remove_group": {"group"},
    "Rnode_graph_set_group_color": {"group"},
    "Rnode_graph_set_group_rect": {"group"},
    "Rnode_graph_set_group_title": {"group"},
    "Rtree_table_get_node_cell": {"node"},
    "Rtree_table_get_node_row": {"node"},
    "Rtree_table_move_node": {"node"},
    "Rtree_table_remove_node": {"node"},
    "Rtree_table_reveal_node": {"node"},
    "Rtree_table_set_expanded": {"node"},
    "Rtree_table_set_node_cell": {"node"},
    "Rtree_table_set_node_has_children": {"node"},
    "Rtree_table_set_node_icon": {"node"},
}

ID_RETURNS = {
    "Rblock_editor_add_block",
    "Rblock_editor_get_script",
    "Rblock_editor_get_next",
    "Rblock_editor_get_body",
    "Rblock_editor_get_input",
    "Rblock_editor_get_selected",
    "Rmap_view_add_marker",
    "Rnode_graph_add_node",
    "Rnode_graph_get_node",
    "Rnode_graph_find_node",
    "Rnode_graph_add_input",
    "Rnode_graph_add_output",
    "Rnode_graph_find_pin",
    "Rnode_graph_get_input",
    "Rnode_graph_get_output",
    "Rnode_graph_get_pin_node",
    "Rnode_graph_connect",
    "Rnode_graph_get_link",
    "Rnode_graph_get_link_output",
    "Rnode_graph_get_link_input",
    "Rnode_graph_get_input_link",
    "Rnode_graph_get_selected_node",
    "Rnode_graph_get_node_at",
    "Rnode_graph_get_pin_at",
    "Rnode_graph_get_link_at",
    "Rnode_graph_get_tag_at",
    "Rtimeline_add_track",
    "Rtimeline_get_track",
    "Rtimeline_add_clip",
    "Rtimeline_add_key",
    "Rtimeline_add_marker",
    "Rtimeline_get_item_track",
    "Rtimeline_get_item",
    "Rtimeline_get_selected",
    "Rnode_graph_add_group",
    "Rnode_graph_get_group",
    "Rnode_graph_get_group_at",
    "Rtree_table_add_node",
    "Rtree_table_get_child",
    "Rtree_table_get_parent",
    "Rtree_table_get_row_node",
    "Rtree_table_get_selected_node",
    "Rtree_table_insert_node",
}

EVENT_INDEX_ARGS = {
    "Rbreadcrumb_set_clicked_callback": {"index"},
    "Rcarousel_set_page_changed_callback": {"page"},
    "Rchart_set_slice_clicked_callback": {"slice"},
    "Rchart_set_cell_clicked_callback": {"row", "column"},
    "Rpagination_set_changed_callback": {"page"},
    "Rpdf_view_set_page_changed_callback": {"page"},
    "Rplot_set_drag_line_callback": {"line"},
    "Rplot_set_series_toggled_callback": {"series"},
    "Rtable_set_cell_color_callback": {"row", "column"},
    "Rtable_set_selection_changed_callback": {"row"},
    "Rtable_set_activated_callback": {"row"},
    "Rtable_set_sort_callback": {"column"},
    "Rtable_set_cell_edited_callback": {"row", "column"},
    "Rtab_view_set_changed_callback": {"index"},
    "Rtab_view_set_close_callback": {"index"},
    "Rtext_editor_set_hover_callback": {"line", "column"},
    "Rtile_view_set_section_toggled_callback": {"index"},
    "Rtile_view_set_drag_out_callback": {"index"},
    "Rtile_view_set_selection_changed_callback": {"index"},
    "Rtile_view_set_activated_callback": {"index"},
    "Rtile_view_set_context_callback": {"index"},
}

# Audited callback/handle parameter kinds that are not plain Widget handles.
# TreeView item parameters accept TreeItem wrappers (or raw tree-item ids);
# Rmenu_open takes the owning Window.
TREE_ITEM_PARAMS = {
    "Rtree_view_add_item": {"parent_item"},
    "Rtree_view_scroll_to_item": {"item"},
    "Rtree_view_set_drop_highlight": {"item"},
    "Rtree_view_set_selected_item": {"item"},
}

# Tree-item parameters with a documented zero sentinel in addition to
# R_INVALID_ID. Only Rtree_view_set_drop_highlight documents "R_INVALID_ID, 0
# removes it"; selected_item/scroll_to_item deliberately keep rejecting 0.
TREE_ITEM_ZERO_PARAMS = {
    "Rtree_view_set_drop_highlight": {"item"},
}

WINDOW_PARAMS = {
    "Rmenu_open": {"window"},
}

# Out-parameters whose values are 1-based user indices/positions, not raw
# 0-based C offsets. All other out fields take their kind from the scalar C
# type (int -> int, float/double -> number).
OUT_INDEX_FIELDS = {
    "Rtext_editor_get_cursor": {"line", "column"},
    "Rtext_editor_get_selection": {
        "from_line", "from_column", "to_line", "to_column",
    },
    "Rrich_text_editor_get_selection": {
        "anchor_paragraph", "anchor_offset", "caret_paragraph", "caret_offset",
    },
}

# Out-getter functions that also return a C boolean; the property table gets an
# extra boolean field with this name reflecting the return value (e.g. whether
# the editor actually has a selection or the date picker a range).
OUT_RESULT_FLAGS = {
    "Rtext_editor_get_selection": "selected",
    "Rdate_picker_get_selection": "selected",
    "Rdate_picker_get_selection_instants": "selected",
}

# Index getters whose C value is meaningless when the related count is zero
# (freshly created/empty widgets): return nil instead of indexing an empty list.
INDEX_EMPTY_COUNTS = {
    "Rimage_get_frame": "Rimage_get_frame_count",
    "Rtab_view_get_active": "Rtab_view_get_tab_count",
    "Rpdf_view_get_page": "Rpdf_view_get_page_count",
}

EVENT_ID_ARGS = {
    "Rblock_editor_set_changed_callback": {"block"},
    "Rblock_editor_set_clicked_callback": {"block"},
    "Rblock_editor_set_context_callback": {"block"},
    "Rmap_view_set_marker_clicked_callback": {"marker"},
    "Rnode_graph_set_connect_callback": {"output_pin", "input_pin"},
    "Rnode_graph_set_linked_callback": {"item"},
    "Rnode_graph_set_unlinked_callback": {"item"},
    "Rnode_graph_set_moved_callback": {"item"},
    "Rnode_graph_set_selection_callback": {"item"},
    "Rnode_graph_set_removed_callback": {"item"},
    "Rnode_graph_set_activated_callback": {"item"},
    "Rnode_graph_set_context_callback": {"node"},
    "Rnode_graph_set_canvas_activated_callback": {"item"},
    "Rnode_graph_set_wire_dropped_callback": {"item"},
    "Rnode_graph_set_pin_clicked_callback": {"item"},
    "Rnode_graph_set_group_changed_callback": {"item"},
    "Rnode_graph_set_group_removed_callback": {"item"},
    "Rtree_table_set_expanded_callback": {"node"},
    "Rtimeline_set_changed_callback": {"item"},
    "Rtimeline_set_selection_callback": {"item"},
    "Rtimeline_set_activated_callback": {"item"},
    "Rtimeline_set_removed_callback": {"item"},
}

# Properties whose C name collides with an inherited Widget property but have
# different semantics. They get unambiguous generated names.
PROPERTY_RENAMES = {
    ("CHART", "hovered"): "hovered_index",
    ("CHART", "fill"): "fill_area",
    ("LOTTIE_VIEW", "name"): "animation_name",
}

# Event names whose C setter has a generic callback suffix.
EVENT_RENAMES = {
    ("LOTTIE_VIEW", "callback"): "event",
}

# Intentional overrides of inherited class members. Everything else fails
# generation. Window deliberately redefines Widget slot/window members with
# window-specific functions or unsupported markers.
INTENTIONAL_INHERITED_OVERRIDES = {
    ("Window", "*", "*"):
        "Window redefines inherited Widget members with window-specific APIs or explicit unsupported markers",
    ("Spacer", "methods", "set_size"):
        "Rspacer_set_size has the same (width, height) signature as Widget.set_size; explicit identical override",
}

# Callback inventory for the LuaJIT object layer. Generated class events are
# collected from the actual extraction below; the handwritten events of
# classes.lua and every remaining callback-taking function are listed
# explicitly. Raw structure function-pointer fields are raw-only in raw.lua.
LUA_HANDWRITTEN_EVENTS = {
    'Rbutton_set_clicked_callback': 'classes.lua Button.events.click (on_click)',
    'Rcheckbox_set_changed_callback': 'classes.lua Checkbox.events.change (on_change)',
    'Rcombo_box_set_changed_callback': 'classes.lua ComboBox.events.change (on_change)',
    'Rlist_view_set_activated_callback': 'classes.lua ListView.events.activate (on_activate)',
    'Rlist_view_set_item_color_callback': 'classes.lua ListView.events.item_color (on_item_color)',
    'Rlist_view_set_selection_changed_callback': 'classes.lua ListView.events.change (on_change)',
    'Rslider_set_changed_callback': 'classes.lua Slider.events.change (on_change)',
    'Rtext_input_set_changed_callback': 'classes.lua TextInput.events.change (on_change)',
    'Rtext_input_set_committed_callback': 'classes.lua TextInput.events.submit (on_submit)',
    'Rwindow_set_close_callback': 'classes.lua Window.events.close (on_close)',
    'Rwindow_set_resize_callback': 'classes.lua Window.events.resize (on_resize)',
}

LUA_RAW_ONLY = {
    'Raction_bind': 'global action callback; handled directly through raven.raw/App action binder, not a class event',
    'Raction_bind_with_parameters': 'global action callback; handled directly through raven.raw/App action binder, not a class event',
    'Raction_set_default_handler': 'global action callback; handled directly through raven.raw/App action binder, not a class event',
    'Rcamera_take_photo': 'device async/one-shot callback; raw-only outside the class event model',
    'Rcombo_box_set_text_changed_callback': 'widget/tray event not in the handwritten class (raw-only)',
    'Rcustom_set_measure_callback': 'custom measure callback writes float* outputs; raw-only (use raven.raw)',
    'Rcustom_set_paint_callback': 'custom paint callback receives an RPainter* pointer; raw-only (use raven.raw)',
    'Rdialog_open': 'dialog/popup closed callback; raw-only outside the class event model',
    'Rdock_area_set_float_window': 'float-window callback; raw-only outside the class event model',
    'Rdrag_begin_external': 'external drag finished callback; raw-only outside the class event model',
    'Rerror_set_callback': 'global lifecycle/error callback; outside the class event model (raw-only)',
    'Rfile_export_async': 'device async/one-shot callback; raw-only outside the class event model',
    'Rfile_open_async': 'device async/one-shot callback; raw-only outside the class event model',
    'Rfile_save_async': 'device async/one-shot callback; raw-only outside the class event model',
    'Rfile_select_folder_async': 'device async/one-shot callback; raw-only outside the class event model',
    'Rlabel_set_link_callback': 'widget/tray event not in the handwritten class (raw-only)',
    'Rlist_view_set_virtual_items': 'virtual item text callback; raw-only by design (use raven.raw)',
    'Rlocale_set_changed_callback': 'global locale/script callback; outside the class event model (raw-only)',
    'Rnotification_set_callback': 'global notification callback; outside the class event model (raw-only)',
    'Rnotification_set_clicked_callback': 'global notification callback; outside the class event model (raw-only)',
    'Rnotification_set_fallback': 'global notification callback; outside the class event model (raw-only)',
    'Rparallel_for': 'task/worker-range callback may run off the UI thread; raw-only',
    'Rpermission_request': 'device async/one-shot callback; raw-only outside the class event model',
    'Rphoto_pick': 'device async/one-shot callback; raw-only outside the class event model',
    'Rpopup_open': 'dialog/popup closed callback; raw-only outside the class event model',
    'Rscript_set_diagnostic_callback': 'global locale/script callback; outside the class event model (raw-only)',
    'Rscript_set_log_callback': 'global locale/script callback; outside the class event model (raw-only)',
    'Rset_app_event_callback': 'global lifecycle/error callback; outside the class event model (raw-only)',
    'Rset_device_reset_callback': 'global lifecycle/error callback; outside the class event model (raw-only)',
    'Rset_frame_callback': 'global lifecycle/error callback; outside the class event model (raw-only)',
    'Rshare_show': 'device async/one-shot callback; raw-only outside the class event model',
    'Rsystem_web_view_run_javascript': 'run-javascript result callback; raw-only outside the class event model',
    'Rtable_set_virtual_rows': 'virtual row data callback; raw-only by design (use raven.raw)',
    'Rtask_post': 'task/worker-range callback may run off the UI thread; raw-only',
    'Rtask_run_async': 'timer/async-task callback; raw-only outside the class event model',
    'Rtile_view_set_items': 'virtual item data callback; raw-only by design (use raven.raw)',
    'Rtile_view_set_sections': 'virtual item data callback; raw-only by design (use raven.raw)',
    'Rtimer_create': 'timer/async-task callback; raw-only outside the class event model',
    'Rtray_set_clicked_callback': 'widget/tray event not in the handwritten class (raw-only)',
    'Rviewport_set_draw_callback': 'render-thread viewport draw callback; raw-only by design and rejected from the object model',
    'Rwidget_set_accessible_action': 'accessibility press callback; raw-only outside the class event model',
    'Rwidget_set_destroy_callback': 'widget-level input/destroy callback; not a generated class event (raw-only)',
    'Rwidget_set_drop_callback': 'widget-level input/destroy callback; not a generated class event (raw-only)',
    'Rwidget_set_event_callback': 'widget-level input/destroy callback; not a generated class event (raw-only)',
    'Rwidget_set_gesture_callback': 'widget-level input/destroy callback; not a generated class event (raw-only)',
    'Rwidget_set_pen_callback': 'widget-level input/destroy callback; not a generated class event (raw-only)',
    'Rwidget_set_touch_callback': 'widget-level input/destroy callback; not a generated class event (raw-only)',
    'Rwindow_set_back_callback': 'window navigation/input callback; handwritten Window class does not expose it (raw-only)',
    'Rwindow_set_drop_callback': 'window navigation/input callback; handwritten Window class does not expose it (raw-only)',
    'Rdevice_set_restored_callback': 'global device restart callback; outside the class event model (raw-only)',
    'Rmedia_player_set_event_callback': 'media player event callback; outside the widget class event model (raw-only)',
    'Rtree_table_set_icon_callback': 'virtual tree table icon callback returns a texture Rid; raw-only outside the class event model',
    'Rtree_table_set_virtual': 'virtual tree table data model callbacks supply children and text on demand; raw-only by design (use raven.raw)',
    'Rwindow_set_event_hook': 'window navigation/input callback; handwritten Window class does not expose it (raw-only)',
    'Rwindow_set_keyboard_callback': 'window navigation/input callback; handwritten Window class does not expose it (raw-only)',
    'Rxml_register_tag': 'custom XML tag callbacks; raw-only outside the class event model',
    'Rxml_set_reload_callback': 'XML reload callback; raw-only outside the class event model',
}

LUA_CALLBACK_FIELDS = {
    ("RAllocator", "alloc"):
        "raw structure function pointer; raw.lua emits void* and the object layer stays raw-only",
    ("RAllocator", "realloc"):
        "raw structure function pointer; raw.lua emits void* and the object layer stays raw-only",
    ("RAllocator", "free"):
        "raw structure function pointer; raw.lua emits void* and the object layer stays raw-only",
    ("RHostPlatformDesc", "set_cursor"):
        "raw structure host callback pointer; raw.lua emits void* and the object layer stays raw-only",
    ("RHostPlatformDesc", "clipboard_set"):
        "raw structure host callback pointer; raw.lua emits void* and the object layer stays raw-only",
    ("RHostPlatformDesc", "clipboard_get"):
        "raw structure host callback pointer; raw.lua emits void* and the object layer stays raw-only",
    ("RHostPlatformDesc", "wake"):
        "raw structure host callback pointer; raw.lua emits void* and the object layer stays raw-only",
    ("RHostPlatformDesc", "permission_status"):
        "raw structure host callback pointer; raw.lua emits void* and the object layer stays raw-only",
    ("RHostPlatformDesc", "permission_request"):
        "raw structure host callback pointer; raw.lua emits void* and the object layer stays raw-only",
    ("RHostPlatformDesc", "service_request"):
        "raw structure host callback pointer; raw.lua emits void* and the object layer stays raw-only",
    ("RHostPlatformDesc", "open_url"):
        "raw structure host callback pointer; raw.lua emits void* and the object layer stays raw-only",
    ("RHostPlatformDesc", "haptic"):
        "raw structure host callback pointer; raw.lua emits void* and the object layer stays raw-only",
    ("RHostPlatformDesc", "download"):
        "raw structure host callback pointer; raw.lua emits void* and the object layer stays raw-only",
}


_FFI = {"uint32": "uint32_t", "uint8": "uint8_t", "uint64": "uint64_t",
        "uintptr": "uintptr_t"}

# Scalar integer types the Lua runtime can marshal exactly as Lua numbers.
# uint64/uintptr values above 2^53 would lose precision and numeric cdata
# arguments are rejected by convert_to; leave those unmapped ("any") so the
# generator omits such members instead of silently truncating or misrouting.
LUA_INTEGER_DETAILS = {"int", "size_t", "uint32", "uint8", "char"}


def key(text):
    return text.lower().replace("_", "")


def camel(base):
    return "".join(p[:1].upper() + p[1:] for p in base.lower().split("_"))


def ffi_type(name):
    return _FFI.get(name, name)


def is_callback(ctype, api):
    return classify(ctype, api)[0] == "callback"


def is_out(ctype, api):
    return classify(ctype, api)[0] == "out"


def out_scalar(ctype, api):
    kind, detail = classify(ctype, api)
    return ffi_type(detail[1]) if kind == "out" else None


def arg_kind(param, api, owner=None):
    kind, detail = classify(param.ctype, api)
    if kind == "cstr":
        return "string"
    if kind == "enum":
        return "enum:" + detail
    if kind == "scalar":
        if detail in ("float", "double"):
            return "number"
        if detail == "id":
            return "widget"
        if owner is not None:
            if (owner, param.name) in boolean_params():
                return "bool"
            if (owner, param.name) in CALLBACK_BOOL_PARAMS:
                return "bool"
        if detail in LUA_INTEGER_DETAILS:
            return "int"
    return "any"


def event_arg_kind(param, api, owner=None):
    """Argument kind for a callback parameter in an event."""
    kind, detail = classify(param.ctype, api)
    if kind == "cstr":
        return "string"
    if kind == "enum":
        return "enum:" + detail
    if kind == "scalar":
        if detail == "id":
            return "widget"
        if detail in ("float", "double"):
            return "number"
        if owner is not None:
            if (owner, param.name) in boolean_params():
                return "bool"
            if (owner, param.name) in CALLBACK_BOOL_PARAMS:
                return "bool"
        if detail in LUA_INTEGER_DETAILS:
            return "int"
    return "any"


def _tree_item_kind(owner, name):
    if name not in TREE_ITEM_PARAMS.get(owner, ()):
        return None
    if name in TREE_ITEM_ZERO_PARAMS.get(owner, ()):
        return "tree_item_or_zero"
    return "tree_item"


def method_args(params, api, owner=None):
    """Argument kinds for a method, or None when they cannot be marshalled.

    Raw pointers, struct pointers and arrays have no Lua conversion here; the
    object API omits those methods and leaves them to raven.raw.
    """
    kinds = []
    for p in params:
        kind = arg_kind(p, api, owner)
        if owner is not None:
            if p.name in INDEX_PARAMS.get(owner, ()):
                kind = "index"
            elif p.name in ID_PARAMS.get(owner, ()):
                kind = "index"
            elif _tree_item_kind(owner, p.name):
                kind = _tree_item_kind(owner, p.name)
            elif p.name in WINDOW_PARAMS.get(owner, ()):
                kind = "window"
        kinds.append(kind)
    return None if "any" in kinds else kinds


def prop_kind(param, api, owner=None):
    kind, detail = classify(param.ctype, api)
    if kind == "cstr":
        return "string"
    if kind == "enum":
        return "enum:" + detail
    if kind == "scalar":
        if detail in ("float", "double"):
            return "number"
        if detail == "id":
            return "widget"
        if owner is not None and (owner, param.name) in boolean_params():
            return "bool"
        if detail in LUA_INTEGER_DETAILS:
            return "int"
    return "any"


def ret_kind(ret, api, owner=None):
    if ret == "void":
        return None
    kind, detail = classify(ret, api)
    if kind == "cstr":
        return "string"
    if kind == "enum":
        return "enum:" + detail
    if kind == "scalar":
        if detail in ("float", "double"):
            return "number"
        if detail == "id":
            return None
        if owner is not None and owner in boolean_returns():
            return "bool"
        if detail in LUA_INTEGER_DETAILS:
            return "int"
    return None


def method_return_kind(f, api):
    """Return kind for a generated method, or None when it must be omitted."""
    if f.ret == "void":
        return None
    if f.name in RID_RETURN_METHODS:
        kind, detail = classify(f.ret, api)
        if not (kind == "scalar" and detail == "id"):
            raise ValueError(
                "Lua: method %s is listed in RID_RETURN_METHODS but returns %s"
                % (f.name, f.ret))
        return RID_RETURN_METHODS[f.name]
    if f.name in INDEX_RETURNS or f.name in ID_RETURNS:
        return "index"
    kind, detail = classify(f.ret, api)
    if kind == "scalar" and detail == "id":
        return None
    if kind not in ("scalar", "enum", "cstr"):
        return None
    return ret_kind(f.ret, api, f.name)


def setter_prop_kind(fn, param, api):
    kind = prop_kind(param, api, fn)
    if param.name in INDEX_PARAMS.get(fn, ()) or param.name in ID_PARAMS.get(fn, ()):
        return "index"
    if param.name in TREE_ITEM_PARAMS.get(fn, ()):
        return _tree_item_kind(fn, param.name)
    if param.name in WINDOW_PARAMS.get(fn, ()):
        return "window"
    return kind


def getter_prop_kind(f, api):
    if f.name in RID_RETURN_PROPERTIES:
        return RID_RETURN_PROPERTIES[f.name]
    if f.name in INDEX_RETURNS or f.name in ID_RETURNS:
        return "index"
    return ret_kind(f.ret, api, f.name)


def out_field_kinds(fn, params, api):
    """Explicit conversion kinds for an out-parameter property getter."""
    index_fields = OUT_INDEX_FIELDS.get(fn, set())
    kinds = []
    for p in params:
        if p.name in index_fields:
            kinds.append("index")
            continue
        scalar = out_scalar(p.ctype, api)
        if scalar in ("float", "double"):
            kinds.append("number")
        elif scalar in LUA_INTEGER_DETAILS:
            kinds.append("int")
        else:
            kinds.append("any")
    return kinds


def event_arg_kind_for(fn, param, api, owner):
    if param.name in EVENT_INDEX_ARGS.get(fn, ()):
        return "index"
    if param.name in EVENT_ID_ARGS.get(fn, ()):
        return "index"
    return event_arg_kind(param, api, owner)


def widget_list(api):
    enum = api.enum("RWidgetType")
    out = []
    for name, value, doc in enum.items:
        if not name.startswith("R_WIDGET_"):
            continue
        base = name[len("R_WIDGET_"):]
        out.append((base, value))
    out.sort(key=lambda w: -len(key(w[0])))
    return out


def find_widget(fn, widgets):
    rkey = key(fn[1:])
    for base, value in widgets:
        if rkey.startswith(key(base)):
            return base
    return None


def split_prefix(fn, base):
    rest = fn[1:]
    want = key(base)
    for i, ch in enumerate(rest):
        if ch == "_" and key(rest[:i]) == want:
            return rest[i + 1:]
    return None


def _event_descriptor(fn, cb, api, cargs):
    descriptor = EVENT_RETURN_DESCRIPTORS.get(fn)
    if cb.ret == "void":
        if descriptor is not None:
            raise ValueError(
                "Lua: event %s has a return descriptor %s but its callback returns void"
                % (fn, descriptor))
        return None, None
    if descriptor is None:
        raise ValueError(
            "Lua: event %s returns %s but has no explicit return descriptor "
            "in EVENT_RETURN_DESCRIPTORS" % (fn, cb.ret))
    if descriptor in ("close", "accept"):
        if cb.ret != "int":
            raise ValueError(
                "Lua: event %s uses return descriptor %s but returns %s"
                % (fn, descriptor, cb.ret))
        return descriptor, None
    if descriptor == "string":
        if cb.ret != "const char*":
            raise ValueError(
                "Lua: event %s uses return descriptor string but returns %s"
                % (fn, cb.ret))
        return descriptor, None
    if descriptor == "widget":
        kind, detail = classify(cb.ret, api)
        if not (kind == "scalar" and detail == "id"):
            raise ValueError(
                "Lua: event %s uses return descriptor widget but returns %s"
                % (fn, cb.ret))
        return descriptor, None
    if descriptor == "color":
        if cb.ret != "int":
            raise ValueError(
                "Lua: event %s uses return descriptor color but returns %s"
                % (fn, cb.ret))
        outputs = []
        while cargs and classify(cargs[-1].ctype, api)[0] == "out":
            parameter = cargs.pop()
            scalar = out_scalar(parameter.ctype, api)
            if scalar not in ("float", "double"):
                raise ValueError(
                    "Lua: event %s color output %s is %s, expected float*"
                    % (fn, parameter.name, parameter.ctype))
            outputs.insert(0, parameter.name)
        if outputs != ["r", "g", "b", "a"]:
            raise ValueError(
                "Lua: event %s color outputs are %s, expected r, g, b, a"
                % (fn, ", ".join(outputs) or "none"))
        return descriptor, outputs
    raise ValueError(
        "Lua: event %s has unknown return descriptor %s" % (fn, descriptor))


def _record_prop(props, name, field, fn, kind, where):
    entry = props.setdefault(name, {})
    if field == "out":
        if "get" in entry or "set" in entry or "out" in entry:
            raise ValueError(
                "Lua: duplicate property %s in %s (%s)" % (name, where, fn))
        entry["out"] = kind
        return entry
    if field in entry or (field == "get" and entry.get("_get_seen")):
        raise ValueError(
            "Lua: duplicate property %s in %s (%s)" % (name, where, fn))
    entry[field] = fn
    if field == "get":
        entry["_get_seen"] = True
        entry["_get_kind"] = kind
    else:
        entry["_set_kind"] = kind
    return entry


def _add_method(methods, name, f, params, api, base):
    if name in methods:
        raise ValueError(
            "Lua: duplicate method %s in %s (%s and %s)"
            % (name, base, methods[name]["fn"], f.name))
    args = method_args(params, api, f.name)
    if args is None:
        return
    returns = method_return_kind(f, api)
    if f.ret != "void" and returns is None:
        return
    spec = {"fn": f.name, "args": args}
    id_args = [
        index for index, param in enumerate(params, 1)
        if param.name in ID_PARAMS.get(f.name, ())
    ]
    if id_args:
        spec["id_args"] = id_args
    if returns is not None:
        spec["returns"] = returns
    if f.name in ID_RETURNS:
        spec["id_return"] = True
    methods[name] = spec


def extract(funcs, base, api):
    props, methods, events = {}, {}, {}
    funcs_by_name = {func.name: func for func in api.functions}
    for f in funcs:
        rest = split_prefix(f.name, base)
        if rest is None:
            continue
        params = f.params[1:]  # drop the leading Rid self
        if rest.startswith("set_") and params and is_callback(params[0].ctype, api):
            if f.name in LUA_RAW_ONLY:
                continue
            callbacks.validate_event_shape(api, f.name)
            name = rest[4:]
            if name.endswith("_callback"):
                name = name[:-len("_callback")]
            name = EVENT_RENAMES.get((base, name), name)
            if name in events:
                raise ValueError(
                    "Lua: duplicate event %s in %s (%s and %s)"
                    % (name, base, events[name]["fn"], f.name))
            cb = api.callback(params[0].ctype)
            cargs = list(cb.params[1:])
            if cargs and cargs[-1].ctype == "void*":  # trailing user_data
                cargs = cargs[:-1]
            returns, color_outputs = _event_descriptor(f.name, cb, api, cargs)
            kinds = [event_arg_kind_for(f.name, p, api, cb.name) for p in cargs]
            if "any" in kinds:
                raise ValueError(
                    "Lua: generated event %s exposes an unmarshalled 'any' "
                    "callback argument" % f.name)
            event = {
                "fn": f.name, "ctype": params[0].ctype,
                "args": kinds,
                "method": "on_" + name,
            }
            id_args = [
                index for index, param in enumerate(cargs, 1)
                if param.name in EVENT_ID_ARGS.get(f.name, ())
            ]
            if id_args:
                event["id_args"] = id_args
            if returns is not None:
                event["returns"] = returns
            if color_outputs is not None:
                event["color_outputs"] = color_outputs
            events[name] = event
        elif rest.startswith("set_"):
            name = rest[4:]
            name = PROPERTY_RENAMES.get((base, name), name)
            if len(params) == 1:
                kind = setter_prop_kind(f.name, params[0], api)
                _record_prop(props, name, "set", f.name, kind, base)
            else:
                _add_method(methods, rest, f, params, api, base)
        elif rest.startswith("get_"):
            name = rest[4:]
            name = PROPERTY_RENAMES.get((base, name), name)
            if params and all(is_out(p.ctype, api) for p in params):
                spec = (
                    [out_scalar(p.ctype, api) for p in params],
                    [p.name for p in params],
                    f.name,
                    out_field_kinds(f.name, params, api),
                )
                _record_prop(props, name, "out", f.name, spec, base)
            elif len(params) == 0:
                kind = getter_prop_kind(f, api)
                _record_prop(props, name, "get", f.name, kind, base)
            else:
                _add_method(methods, rest, f, params, api, base)
        elif rest.startswith("is_") and len(params) == 0:
            name = rest[3:]
            name = PROPERTY_RENAMES.get((base, name), name)
            _record_prop(props, name, "get", f.name, "bool", base)
        else:
            _add_method(methods, rest, f, params, api, base)

    clean_props = {}
    for name, entry in props.items():
        if "out" in entry:
            scalars, names, fn, out_kinds = entry["out"]
            if any(scalar is None for scalar in scalars):
                continue
            if any(out_kind == "any" for out_kind in out_kinds):
                continue
            clean_props[name] = {
                "out": (scalars, names, fn, out_kinds),
                "kind": "table",
            }
            if fn in OUT_RESULT_FLAGS:
                clean_props[name]["out_result"] = OUT_RESULT_FLAGS[fn]
            continue
        has_get = "get" in entry
        has_set = "set" in entry
        get_kind = entry.get("_get_kind")
        set_kind = entry.get("_set_kind")
        if has_get and get_kind in (None, "any"):
            continue
        if has_set and set_kind in (None, "any"):
            continue
        if has_get and has_set and get_kind != set_kind:
            raise ValueError(
                "Lua: property %s.%s getter kind %s and setter kind %s disagree"
                % (base, name, get_kind, set_kind))
        kind = get_kind if has_get else set_kind
        if kind in (None, "any"):
            continue
        prop = {}
        if has_get:
            prop["get"] = entry["get"]
        if has_set:
            prop["set"] = entry["set"]
        prop["kind"] = kind
        is_id = False
        if has_get and entry["get"] in ID_RETURNS:
            is_id = True
        if has_set and entry["set"] in ID_PARAMS:
            set_fn = funcs_by_name.get(entry["set"])
            # The setter's single value parameter name is recovered from the
            # same audited table; a setter with any ID parameter is an ID prop.
            if set_fn is not None and ID_PARAMS.get(entry["set"]):
                param_name = set_fn.params[1].name if len(set_fn.params) > 1 else None
                if param_name in ID_PARAMS[entry["set"]]:
                    is_id = True
        if is_id:
            prop["id"] = True
        if has_get and entry["get"] in INDEX_EMPTY_COUNTS:
            prop["empty_count_fn"] = INDEX_EMPTY_COUNTS[entry["get"]]
        clean_props[name] = prop

    validate_generated_members(base, clean_props, methods, events)
    return clean_props, methods, events


def validate_generated_members(base, props, methods, events):
    """Catch property/method/event-method lookup collisions within a class."""
    class_name = camel(base) if base.isupper() else base
    prop_names = set(props)
    method_names = set(methods)
    both = sorted(prop_names & method_names)
    if both:
        raise ValueError(
            "Lua: generated class %s has property/method name collision: %s"
            % (class_name, ", ".join(both)))
    event_methods = {}
    method_owner = {}
    for method_name in method_names:
        method_owner[method_name] = "method"
    for event_name, event in events.items():
        method = event.get("method") or ("on_" + event_name)
        if method in prop_names or method in method_names or method in method_owner:
            raise ValueError(
                "Lua: generated class %s event %s method %s collides with "
                "another property, method or event"
                % (class_name, event_name, method))
        event_methods[event_name] = method
        method_owner[method] = "event " + event_name


def parse_classes_lua(path=None):
    """Parse class and member names from the hand-written classes.lua.

    This is intentionally limited to the declarative shape of classes.lua;
    the generated generator validates names, bases and collision surface, not
    arbitrary Lua code.
    """
    path = path or DEFAULT_CLASSES_PATH
    with open(path, encoding="utf-8") as handle:
        text = handle.read()
    classes = {}
    current = None
    section = None
    member = None
    for line in text.splitlines():
        match = re.match(r"^\t([A-Za-z_]\w*)\s*=\s*\{", line)
        if match:
            current = match.group(1)
            section = None
            member = None
            classes[current] = {
                "base": None, "widget_type": None, "properties": set(),
                "methods": set(), "events": {},
            }
            continue
        if current is None:
            continue
        match = re.match(r"^\t\tbase\s*=\s*\"([^\"]+)\"", line)
        if match:
            classes[current]["base"] = match.group(1)
            continue
        match = re.match(r"^\t\twidget_type\s*=\s*\"([^\"]+)\"", line)
        if match:
            classes[current]["widget_type"] = match.group(1)
            continue
        match = re.match(r"^\t\t(properties|methods|events)\s*=\s*\{", line)
        if match:
            section = match.group(1)
            member = None
            continue
        match = re.match(r"^\t\t\t([A-Za-z_]\w*)\s*=\s*\{", line)
        if match and section:
            member = match.group(1)
            if section == "events":
                classes[current]["events"][member] = None
            else:
                classes[current][section].add(member)
            continue
        match = re.match(r"^\t\t\t\tmethod\s*=\s*\"([^\"]+)\"", line)
        if match and current and section == "events" and member:
            classes[current]["events"][member] = match.group(1)
    return classes


def validate_handwritten_classes(classes_path=None):
    parsed = parse_classes_lua(classes_path)
    actual = set(parsed)
    if actual != HANDWRITTEN:
        missing = sorted(actual - HANDWRITTEN)
        extra = sorted(HANDWRITTEN - actual)
        details = []
        if missing:
            details.append("classes.lua has unlisted classes: " + ", ".join(missing))
        if extra:
            details.append("HANDWRITTEN lists missing classes: " + ", ".join(extra))
        raise ValueError("Lua: HANDWRITTEN mismatch: " + "; ".join(details))
    return parsed


def _spec_members(spec):
    props = set((spec.get("properties") or {}).keys())
    methods = set((spec.get("methods") or {}).keys())
    events = set()
    event_methods = {}
    for name, event in (spec.get("events") or {}).items():
        if isinstance(event, dict):
            method = event.get("method") or ("on_" + name)
        elif isinstance(event, str) and event:
            method = event
        else:
            method = "on_" + name
        events.add(name)
        event_methods[name] = method
    return props, methods, events, event_methods


def _override_allowed(class_name, kind, name):
    for (pattern_class, pattern_kind, pattern_name), _reason in INTENTIONAL_INHERITED_OVERRIDES.items():
        if pattern_class not in ("*", class_name):
            continue
        if pattern_kind not in ("*", kind):
            continue
        if pattern_name not in ("*", name):
            continue
        return True
    return False


def validate_class_collisions(generated_specs, handwritten=None):
    """Validate generated and hand-written class names and inherited overrides.

    `generated_specs` maps class names to {"base": ..., "properties": {...},
    "methods": {...}, "events": {...}}. `handwritten` is the parsed classes.lua
    mapping (or None to parse it).
    """
    parsed = parse_classes_lua() if handwritten is None else handwritten
    combined = {}
    handwritten_by_key = {}
    for class_name, info in parsed.items():
        norm = key(class_name)
        if norm in handwritten_by_key:
            raise ValueError(
                "Lua: duplicate hand-written class name %s (conflicts with %s)"
                % (class_name, handwritten_by_key[norm]))
        handwritten_by_key[norm] = class_name
        combined[class_name] = {
            "base": info.get("base"),
            "widget_type": info.get("widget_type"),
            "properties": {name: {} for name in info.get("properties", ())},
            "methods": {name: {} for name in info.get("methods", ())},
            "events": {
                name: {"method": method}
                for name, method in info.get("events", {}).items()
            },
        }
    generated_by_key = {}
    for class_name, spec in generated_specs.items():
        norm = key(class_name)
        if norm in handwritten_by_key:
            raise ValueError(
                "Lua: class %s is declared both hand-written and generated "
                "(conflicts with %s)"
                % (class_name, handwritten_by_key[norm]))
        if norm in generated_by_key:
            raise ValueError(
                "Lua: duplicate generated class name %s (conflicts with %s)"
                % (class_name, generated_by_key[norm]))
        if class_name in combined:
            raise ValueError("Lua: duplicate generated class name %s" % class_name)
        generated_by_key[norm] = class_name
        combined[class_name] = spec

    seen_types = {}
    for class_name in sorted(combined):
        widget_type = combined[class_name].get("widget_type")
        if widget_type is None:
            continue
        if widget_type in seen_types:
            raise ValueError(
                "Lua: duplicate widget_type %s for classes %s and %s"
                % (widget_type, seen_types[widget_type], class_name))
        seen_types[widget_type] = class_name

    # Duplicate names inside one class's lookup surface.
    for class_name, spec in combined.items():
        props, methods, events, event_methods = _spec_members(spec)
        both = sorted(props & methods)
        if both:
            raise ValueError(
                "Lua: class %s has property/method collision: %s"
                % (class_name, ", ".join(both)))
        for event_name, method in event_methods.items():
            if method in props or method in methods:
                raise ValueError(
                    "Lua: class %s event %s method %s collides with a property or method"
                    % (class_name, event_name, method))
        seen_methods = {}
        for method in methods:
            seen_methods[method] = "method"
        for event_name, method in event_methods.items():
            if method in seen_methods:
                raise ValueError(
                    "Lua: class %s event %s methods collide (%s)"
                    % (class_name, event_name, method))
            seen_methods[method] = "event " + event_name

    def inherited_members(class_name):
        props, methods, events, event_methods = set(), set(), set(), set()
        seen = {class_name}
        base = combined[class_name].get("base")
        while base:
            if base in seen:
                raise ValueError("Lua: class inheritance cycle at %s" % class_name)
            seen.add(base)
            if base not in combined:
                raise ValueError(
                    "Lua: class %s inherits unknown base %s" % (class_name, base))
            bprops, bmethods, bevents, bevent_methods = _spec_members(combined[base])
            props |= bprops
            methods |= bmethods
            events |= bevents
            event_methods |= set(bevent_methods.values())
            base = combined[base].get("base")
        return props, methods, events, event_methods

    for class_name in sorted(combined):
        spec = combined[class_name]
        if not spec.get("base"):
            continue
        base_props, base_methods, base_events, base_event_methods = inherited_members(class_name)
        props, methods, events, event_methods = _spec_members(spec)
        for kind, names, inherited_same, inherited_cross in (
            ("properties", props, base_props, base_methods | base_event_methods),
            ("methods", methods, base_methods | base_event_methods, base_props),
        ):
            for name in sorted(names):
                if name in inherited_cross:
                    raise ValueError(
                        "Lua: class %s %s %s overrides an inherited member of a different kind"
                        % (class_name, kind[:-1], name))
                if name in inherited_same and not _override_allowed(class_name, kind, name):
                    raise ValueError(
                        "Lua: class %s %s %s overrides an inherited member without an explicit allow rule"
                        % (class_name, kind[:-1], name))
        for event_name in sorted(events):
            if event_name in base_events and not _override_allowed(class_name, "events", event_name):
                raise ValueError(
                    "Lua: class %s event %s overrides an inherited event without an explicit allow rule"
                    % (class_name, event_name))
        for event_name in sorted(event_methods):
            method = event_methods[event_name]
            if method in base_props or method in base_methods or method in base_event_methods:
                if not _override_allowed(class_name, "methods", method):
                    raise ValueError(
                        "Lua: class %s event %s method %s overrides an inherited member without an explicit allow rule"
                        % (class_name, event_name, method))
    return combined


def _collect_specs(api):
    """Return ordered [(base, props, methods, events)] for generated classes."""
    widgets = widget_list(api)
    groups = {}
    for f in api.functions:
        if not f.params or f.params[0].ctype != "Rid":
            continue
        base = find_widget(f.name, widgets)
        if base:
            groups.setdefault(base, []).append(f)
    handwritten_keys = {key(name) for name in HANDWRITTEN}
    specs = []
    for base, _value in sorted(widgets):
        if key(camel(base)) in handwritten_keys:
            continue
        funcs = groups.get(base)
        if not funcs:
            continue
        specs.append((base, extract(funcs, base, api)))
    return specs


def _generated_spec_map(specs):
    generated = {}
    for base, spec in specs:
        props, methods, events = spec
        class_name = camel(base)
        if class_name in generated:
            raise ValueError("Lua: duplicate generated class name %s" % class_name)
        generated[class_name] = {
            "base": "Widget",
            "widget_type": "R_WIDGET_%s" % base,
            "properties": props,
            "methods": methods,
            "events": events,
        }
    return generated


def generated_event_functions(api):
    """Generated event functions with their class/location descriptions."""
    generated = {}
    for base, (props, methods, events) in _collect_specs(api):
        for name, event in events.items():
            fn = event["fn"]
            if fn in generated:
                raise ValueError(
                    "Lua: duplicate generated event function %s" % fn)
            if "any" in event["args"]:
                raise ValueError(
                    "Lua: generated event %s exposes an unmarshalled 'any' "
                    "callback argument" % fn)
            generated[fn] = "generated_classes.lua %s.events.%s (%s)" % (
                camel(base), name, event["method"])
    return generated


def _validate_index_metadata(api):
    """Fail generation if audited index/ID metadata is stale or ill-typed."""
    funcs = {f.name: f for f in api.functions}
    for category, table in (
        ("INDEX_PARAMS", INDEX_PARAMS),
        ("ID_PARAMS", ID_PARAMS),
        ("EVENT_INDEX_ARGS", EVENT_INDEX_ARGS),
        ("EVENT_ID_ARGS", EVENT_ID_ARGS),
    ):
        for fn, names in table.items():
            if fn not in funcs:
                raise ValueError("Lua: %s names missing function %s" % (category, fn))
            f = funcs[fn]
            is_event = category.startswith("EVENT_")
            if is_event:
                args = f.params[1:]
                if not args or not is_callback(args[0].ctype, api):
                    raise ValueError(
                        "Lua: %s names %s, which takes no callback" % (category, fn))
                cb = api.callback(args[0].ctype)
                params = list(cb.params[1:])
                if params and params[-1].ctype == "void*":
                    params = params[:-1]
            else:
                params = f.params[1:]
            by_name = {p.name: p for p in params}
            for name in names:
                if name not in by_name:
                    raise ValueError(
                        "Lua: %s entry %s has no parameter %s" % (category, fn, name))
                kind, detail = classify(by_name[name].ctype, api)
                if kind != "scalar" or detail in ("float", "double", "id"):
                    raise ValueError(
                        "Lua: %s entry %s.%s is %s, not an integer index"
                        % (category, fn, name, by_name[name].ctype))
    for name in INDEX_RETURNS:
        if name not in funcs:
            raise ValueError("Lua: INDEX_RETURNS names missing function %s" % name)
    for name in ID_RETURNS:
        if name not in funcs:
            raise ValueError("Lua: ID_RETURNS names missing function %s" % name)
    for category, table in (
        ("RID_RETURN_PROPERTIES", RID_RETURN_PROPERTIES),
        ("RID_RETURN_METHODS", RID_RETURN_METHODS),
    ):
        for name, kind in table.items():
            if name not in funcs:
                raise ValueError("Lua: %s names missing function %s" % (category, name))
            result_kind, detail = classify(funcs[name].ret, api)
            if result_kind != "scalar" or detail != "id":
                raise ValueError(
                    "Lua: %s entry %s returns %s, not a Rid"
                    % (category, name, funcs[name].ret))
            if kind not in ("widget", "tree_item", "window", "media_player"):
                raise ValueError(
                    "Lua: %s entry %s has unknown handle kind %s"
                    % (category, name, kind))
    overlap = INDEX_RETURNS & ID_RETURNS
    if overlap:
        raise ValueError(
            "Lua: functions both INDEX_RETURNS and ID_RETURNS: "
            + ", ".join(sorted(overlap)))
    for name in sorted(INDEX_RETURNS | ID_RETURNS):
        f = funcs[name]
        kind, detail = classify(f.ret, api)
        if kind != "scalar" or detail in ("float", "double", "id"):
            raise ValueError(
                "Lua: index return metadata for %s has return type %s"
                % (name, f.ret))
    for fn in set(INDEX_PARAMS) | set(ID_PARAMS):
        overlap = INDEX_PARAMS.get(fn, set()) & ID_PARAMS.get(fn, set())
        if overlap:
            raise ValueError(
                "Lua: %s parameters both index and id: %s"
                % (fn, ", ".join(sorted(overlap))))
    for fn in set(EVENT_INDEX_ARGS) | set(EVENT_ID_ARGS):
        overlap = EVENT_INDEX_ARGS.get(fn, set()) & EVENT_ID_ARGS.get(fn, set())
        if overlap:
            raise ValueError(
                "Lua: %s callback parameters both index and id: %s"
                % (fn, ", ".join(sorted(overlap))))

    for fn, names in TREE_ITEM_ZERO_PARAMS.items():
        extra = names - TREE_ITEM_PARAMS.get(fn, set())
        if extra:
            raise ValueError(
                "Lua: TREE_ITEM_ZERO_PARAMS entry %s.%s is not in TREE_ITEM_PARAMS"
                % (fn, ", ".join(sorted(extra))))

    for category, table in (
        ("TREE_ITEM_PARAMS", TREE_ITEM_PARAMS),
        ("TREE_ITEM_ZERO_PARAMS", TREE_ITEM_ZERO_PARAMS),
        ("WINDOW_PARAMS", WINDOW_PARAMS),
    ):
        for fn, names in table.items():
            if fn not in funcs:
                raise ValueError("Lua: %s names missing function %s" % (category, fn))
            f = funcs[fn]
            by_name = {p.name: p for p in f.params[1:]}
            for name in names:
                if name not in by_name:
                    raise ValueError(
                        "Lua: %s entry %s has no parameter %s" % (category, fn, name))
                kind, detail = classify(by_name[name].ctype, api)
                if kind != "scalar" or detail != "id":
                    raise ValueError(
                        "Lua: %s entry %s.%s is %s, not a Rid handle"
                        % (category, fn, name, by_name[name].ctype))

    for fn, names in OUT_INDEX_FIELDS.items():
        if fn not in funcs:
            raise ValueError(
                "Lua: OUT_INDEX_FIELDS names missing function %s" % fn)
        f = funcs[fn]
        by_name = {p.name: p for p in f.params[1:]}
        for name in names:
            if name not in by_name:
                raise ValueError(
                    "Lua: OUT_INDEX_FIELDS entry %s has no parameter %s" % (fn, name))
            kind, detail = classify(by_name[name].ctype, api)
            if kind != "out" or detail[1] in ("float", "double", "id"):
                raise ValueError(
                    "Lua: OUT_INDEX_FIELDS entry %s.%s is %s, not an integer index out-parameter"
                    % (fn, name, by_name[name].ctype))
    for fn, flag in OUT_RESULT_FLAGS.items():
        if fn not in funcs:
            raise ValueError(
                "Lua: OUT_RESULT_FLAGS names missing function %s" % fn)
        f = funcs[fn]
        kind, detail = classify(f.ret, api)
        if kind != "scalar" or detail in ("float", "double", "id"):
            raise ValueError(
                "Lua: OUT_RESULT_FLAGS entry %s returns %s, not an integer flag"
                % (fn, f.ret))
        if not isinstance(flag, str) or not flag:
            raise ValueError(
                "Lua: OUT_RESULT_FLAGS entry %s needs a field name" % fn)
    for fn, count_fn in INDEX_EMPTY_COUNTS.items():
        if fn not in funcs:
            raise ValueError(
                "Lua: INDEX_EMPTY_COUNTS names missing function %s" % fn)
        if fn not in INDEX_RETURNS:
            raise ValueError(
                "Lua: INDEX_EMPTY_COUNTS function %s is not in INDEX_RETURNS" % fn)
        if count_fn not in funcs:
            raise ValueError(
                "Lua: INDEX_EMPTY_COUNTS count function %s is missing" % count_fn)
        count_f = funcs[count_fn]
        kind, detail = classify(count_f.ret, api)
        if (kind != "scalar" or detail in ("float", "double", "id")
                or not count_f.params
                or count_f.params[0].ctype != "Rid"):
            raise ValueError(
                "Lua: INDEX_EMPTY_COUNTS count function %s must take Rid and return an integer"
                % count_fn)
    for callback_name, param_name in CALLBACK_BOOL_PARAMS:
        callback = api.callback(callback_name)
        if callback is None:
            raise ValueError(
                "Lua: CALLBACK_BOOL_PARAMS names missing callback %s"
                % callback_name)
        by_name = {p.name: p for p in callback.params}
        if param_name not in by_name:
            raise ValueError(
                "Lua: CALLBACK_BOOL_PARAMS entry %s.%s has no such parameter"
                % (callback_name, param_name))
        kind, detail = classify(by_name[param_name].ctype, api)
        if kind != "scalar" or detail in ("float", "double", "id"):
            raise ValueError(
                "Lua: CALLBACK_BOOL_PARAMS entry %s.%s is %s, not an integer flag"
                % (callback_name, param_name, by_name[param_name].ctype))


def validate_shared_metadata(api):
    """Validate the shared handle, boolean and nullable-text metadata."""
    validate_handle_tables(api)
    validate_boolean_metadata(api)
    shared.check_nullable_tables(api)


def validate_callback_inventory(api):
    """Check callbacks, event shapes, collisions, classes and struct fields."""
    validate_handwritten_classes()
    _validate_index_metadata(api)
    specs = _collect_specs(api)
    validate_class_collisions(_generated_spec_map(specs))
    generated = generated_event_functions(api)
    overlap = sorted(set(generated) & set(LUA_HANDWRITTEN_EVENTS))
    if overlap:
        raise ValueError(
            "Lua: callback function in both handwritten and generated events: "
            + ", ".join(overlap))
    for fn in sorted(LUA_HANDWRITTEN_EVENTS):
        callbacks.validate_event_shape(api, fn)
    for fn in sorted(generated):
        callbacks.validate_event_shape(api, fn)
    typed = dict(LUA_HANDWRITTEN_EVENTS)
    typed.update(generated)
    callbacks.validate_callback_inventory(
        api, "Lua", typed, LUA_RAW_ONLY, LUA_CALLBACK_FIELDS)


def q(text):
    return '"%s"' % text


def lua_list(items):
    return "{ " + ", ".join(q(i) for i in items) + " }"


def lua_int_list(items):
    return "{ " + ", ".join(str(i) for i in items) + " }"


def render_properties(props):
    out = []
    for name, p in props.items():
        parts = []
        if "out" in p:
            scalars, names, fn, out_kinds = p["out"]
            accessor = "fn = %s, out = %s, names = %s, out_kinds = %s" % (
                q(fn), lua_list(scalars), lua_list(names), lua_list(out_kinds))
            if p.get("out_result"):
                accessor += ", out_result = %s" % q(p["out_result"])
            parts.append("get = { %s }" % accessor)
        else:
            if "get" in p:
                get_parts = ["fn = %s" % q(p["get"])]
                if p.get("empty_count_fn"):
                    get_parts.append("empty_count_fn = %s"
                                     % q(p["empty_count_fn"]))
                parts.append("get = { %s }" % ", ".join(get_parts))
            if "set" in p:
                parts.append("set = { fn = %s }" % q(p["set"]))
        if p.get("kind"):
            parts.append("kind = %s" % q(p["kind"]))
        if p.get("id"):
            parts.append("id = true")
        out.append("\t\t\t[%s] = { %s }," % (q(name), ", ".join(parts)))
    return out


def generate(api):
    validate_shared_metadata(api)
    validate_callback_inventory(api)
    specs = _collect_specs(api)

    out = []
    w = out.append
    w("-- Generated by tools/bindgen/gen_luajit_classes.py (Raven %s): do not edit." % api.version)
    w("-- Class specs for the widgets not hand-written in raven/classes.lua. The")
    w("-- runtime builds these lazily, on first use, and unknown widgets fall back")
    w("-- to the base Widget class.")
    w("-- Methods/properties/events that would need pointer or array marshalling")
    w("-- are omitted; use raven.raw for those C functions.")
    w("return {")
    for base, (props, methods, events) in specs:
        w("\t%s = {" % camel(base))
        w('\t\tbase = "Widget",')
        w('\t\twidget_type = "R_WIDGET_%s",' % base)
        w('\t\ttype_name = "%s",' % base.lower())
        if props:
            w("\t\tproperties = {")
            out.extend(render_properties(props))
            w("\t\t},")
        if methods:
            w("\t\tmethods = {")
            for name, m in methods.items():
                parts = ["fn = %s" % q(m["fn"])]
                if m.get("args"):
                    parts.append("args = %s" % lua_list(m["args"]))
                if m.get("id_args"):
                    parts.append("id_args = %s" % lua_int_list(m["id_args"]))
                if m.get("returns"):
                    parts.append("returns = %s" % q(m["returns"]))
                if m.get("id_return"):
                    parts.append("id_return = true")
                w("\t\t\t[%s] = { %s }," % (q(name), ", ".join(parts)))
            w("\t\t},")
        if events:
            w("\t\tevents = {")
            for name, e in events.items():
                parts = ["fn = %s" % q(e["fn"]), "ctype = %s" % q(e["ctype"]),
                         "args = %s" % lua_list(e["args"]), "method = %s" % q(e["method"])]
                if e.get("id_args"):
                    parts.append("id_args = %s" % lua_int_list(e["id_args"]))
                if e.get("returns"):
                    parts.append("returns = %s" % q(e["returns"]))
                if e.get("color_outputs"):
                    parts.append("color_outputs = %s" % lua_list(e["color_outputs"]))
                w("\t\t\t[%s] = { %s }," % (q(name), ", ".join(parts)))
            w("\t\t},")
        w("\t},")
    w("}")
    return {"luajit/raven/generated_classes.lua": "\n".join(out)}
