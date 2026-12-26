"""Idiomatic metadata and helpers shared by the OCaml and F# generators.

Everything here is audited explicitly or derived from the parsed C API; the
language generators import from this module instead of depending on each other.
"""

import os
import re

from cparse import classify, doc_lines
from bindgen_core import (
    IDIOMATIC_HANDLES, CREATABLE_HANDLES,
    WINDOW_RETURNS, WIDGET_RETURNS, RESOURCE_RETURNS,
    TARGET_PARAMS, HANDLE_PARAM_OVERRIDES, HANDLE_RETURN_OVERRIDES,
    is_resource_function, param_handle, return_handle,
    OCAML_SCALAR_TYPES as SCALAR_TYPE, OCAML_SCALAR_CTYPES as SCALAR_TYP,
    FS_SCALAR_TYPES as SCALAR,
    MODULES, grouped_functions, validate_handle_tables,
)

# C texts that may be NULL: Raven documents them as NULL, or returns NULL when
# there is nothing. The OCaml API makes them `string option` and Ctypes
# `string_opt`, so that a NULL never reaches `string_from_ptr`, which would
# read the null address. Every nullable text of the headers belongs here: the
# checks below fail the generator when a documented NULL is missing, and when
# an entry names a function, parameter or callback that does not exist.
NULLABLE_CSTR_RETURNS = {
    "Rdrag_get_data",
    "Rdrag_get_type",
    "Rblock_editor_get_kind",
    "Rblock_editor_get_value",
    "Rfile_browser_get_selection",
    "Rfile_dialog_get_result",
    "Rfile_dialog_open",
    "Rfile_dialog_save",
    "Rfile_dialog_select_folder",
    "Ricon_get_name",
    "Rlanguage_for_file",
    "Rlanguage_get_name",
    "Rlocale_get_language_at",
    "Rscript_format",
    "Rspell_get_language_at",
    "Rspell_get_suggestion",
    "Rstate_get_string",
    "Rtext_editor_get_line",
    "Rtheme_get_name_at",
    "Rtheme_load",
    "Rtheme_load_from_memory",
    "Rwindow_get_remember",
    "Rwindow_get_text_composition",
    "Rwindow_get_text_input_text",
    "Rxml_document_to_string",
    "Rxml_get_registered_widget_name",
    "Rxml_get_tag_name",
    "Rxml_node_get_attribute",
    "Rxml_node_get_attribute_name",
    "Rxml_node_get_attribute_value",
    "Rrich_text_editor_get_link",
}

NULLABLE_CSTR_ARGS = {
    ("Rchart_set_center_text", "caption"),
    ("Rchart_set_center_text", "text"),
    ("Rchart_set_format", "format"),
    ("Rclipboard_set_html", "html"),
    ("Rdate_picker_set_time_zone", "zone"),
    ("Rdiff_unified", "left"),
    ("Rdiff_unified", "left_name"),
    ("Rdiff_unified", "right"),
    ("Rdiff_unified", "right_name"),
    ("Rdiff_view_set_language", "language"),
    ("Rdiff_view_set_names", "left_name"),
    ("Rdiff_view_set_names", "right_name"),
    ("Rdiff_view_set_texts", "left"),
    ("Rdiff_view_set_texts", "right"),
    ("Rheader_bar_create", "title"),
    ("Rheader_bar_set_title", "title"),
    ("Rhost_inject_composition", "text"),
    ("Rmap_view_add_marker", "label"),
    ("Rmap_view_set_attribution", "text"),
    ("Rmap_view_set_tile_path", "path_template"),
    ("Rmenu_item_set_shortcut_text", "text"),
    ("Rmermaid_view_set_source", "source"),
    ("Rmessage_box", "title"),
    ("Rnode_graph_add_input", "type"),
    ("Rnode_graph_add_output", "type"),
    ("Rnode_graph_set_node_badge", "text"),
    ("Rnode_graph_set_pin_tag", "text"),
    ("Rpdf_view_load_file", "password"),
    ("Rpdf_view_load_memory", "password"),
    ("Rplot_add_drag_line", "label"),
    ("Rplot_add_series", "name"),
    ("Rplot_set_axis_format", "format"),
    ("Rscript_check", "name"),
    ("Rscript_format", "indent"),
    ("Rscript_load", "name"),
    ("Rspell_check", "language"),
    ("Rspell_set_language", "language"),
    ("Rstate_get_string", "fallback"),
    ("Rstate_set_path", "path"),
    ("Rstate_set_string", "value"),
    ("Rsystem_web_view_load_html", "base_url"),
    ("Rtable_add_row", "cells"),
    ("Rtaskbar_set_badge", "text"),
    ("Rtest_run_script", "source_name"),
    ("Rtext_editor_add_completion", "detail"),
    ("Rtext_editor_add_completion_insert", "detail"),
    ("Rtext_editor_add_completion_insert", "insert"),
    ("Rtext_editor_create", "text"),
    ("Rtext_editor_set_language", "name"),
    ("Rtext_editor_set_search", "query"),
    ("Rtext_editor_set_spell_language", "language"),
    ("Rtext_input_set_spell_language", "language"),
    ("Rtheme_save", "name"),
    ("Rtheme_set_style_color", "style_class"),
    ("Rtheme_set_style_color", "widget"),
    ("Rtime_picker_set_time_zone", "zone"),
    ("Rtimezone_is_valid", "zone"),
    ("Rtimezone_set_directory", "path"),
    # raven_locale.h documents NULL / "" as the system zone once, for the
    # whole family; rvn_tz_get maps both to the system zone.
    ("Rtimezone_to_local", "zone"),
    ("Rtimezone_from_local", "zone"),
    ("Rtimezone_count_local", "zone"),
    ("Rtimezone_get_offset", "zone"),
    ("Rtimezone_is_daylight_saving", "zone"),
    ("Rtimezone_get_abbreviation", "zone"),
    ("Rtimezone_get_label", "zone"),
    ("Rtoast_set_action_text", "text"),
    ("Rtree_view_set_drag_type", "type"),
    ("Rtray_set_title", "text"),
    ("Rwidget_set_accessible_name", "name"),
    ("Rwidget_set_class", "classes"),
    ("Rwidget_set_text_key", "key"),
    ("Rwidget_set_theme", "name"),
    ("Rwidget_set_tooltip", "text"),
    ("Rwindow_inject_composition", "text"),
    ("Rwindow_set_remember", "key"),
    ("Rwindow_set_theme", "name"),
    ("Rxml_node_set_attribute", "value"),
    ("Rxml_set_base_path", "path"),
    ("Rdate_picker_set_placeholder", "text"),
    ("Rtree_table_add_node", "cells"),
    ("Rtree_table_insert_node", "cells"),
    ("Rrich_text_editor_set_link", "url"),
}

NULLABLE_CSTR_CALLBACK_ARGS = {
    ("RNotificationCallback", "action"),
    ("RScriptDiagnosticCallback", "file"),
    ("RSystemWebViewResultCallback", "error"),
    ("RSystemWebViewResultCallback", "result"),
}

# ---- explicit boolean metadata -------------------------------------------
#
# Raven's booleans are ints. The audited lists below are the single source of
# truth for every language generator: no function-name or documentation scan
# decides whether an int is a boolean.

# Functions whose int return is a boolean (232 audited from the API plus the
# three Accessibility getters that pair with existing boolean setters).
BOOLEAN_RETURN_FUNCTIONS = {
    'Raccessibility_get_focus_always_visible',
    'Raccessibility_get_high_contrast',
    'Raccessibility_get_reduce_motion',
    'Raccessibility_is_screen_reader_active',
    'Raction_bind_with_parameters',
    'Raction_is_builtin',
    'Rblock_editor_attach',
    'Rblock_editor_set_kind_label',
    'Rcamera_is_available',
    'Rcarousel_get_arrows_visible',
    'Rcarousel_get_indicators_visible',
    'Rcarousel_get_loop',
    'Rcheckbox_is_checked',
    'Rclipboard_has_data',
    'Rclipboard_has_image',
    'Rclipboard_has_text',
    'Rclipboard_set_data',
    'Rclipboard_set_image',
    'Rcolor_picker_set_hex',
    'Rcombo_box_is_editable',
    'Rcombo_box_is_open',
    'Rcombo_box_is_searchable',
    'Rdate_picker_is_open',
    'Rdiff_view_expand',
    'Rdiff_view_get_change',
    'Rdiff_view_load_files',
    'Rdiff_view_set_patch',
    'Rdock_area_is_panel_open',
    'Rdock_area_is_panel_shown',
    'Rdock_area_is_tearable',
    'Rdock_area_load_layout',
    'Rdrag_begin',
    'Rdrag_begin_external',
    'Rdrag_external_is_active',
    'Rdrag_external_supported',
    'Rdrag_is_active',
    'Rdraw_frame',
    'Rexpander_is_expanded',
    'Rfile_browser_set_directory',
    'Rfile_is_memory',
    'Rfile_register_memory',
    'Rfont_is_valid',
    'Rget_animations_enabled',
    'Rget_vsync',
    'Rhaptic_is_supported',
    'Rhaptic_play',
    'Rhost_platform_is_active',
    'Rimage_decode_info',
    'Rimage_is_animated',
    'Rimage_is_playing',
    'Rimage_save_png',
    'Rinit',
    'Rinit_ex',
    'Ris_app_paused',
    'Ris_initialized',
    'Ris_running',
    'Ris_ui_thread',
    'Risland_get_notch',
    'Risland_is_expanded',
    'Risland_is_in_notch',
    'Rlabel_get_markdown',
    'Rlabel_get_mermaid',
    'Rlabel_get_selectable',
    'Rlanguage_get',
    'Rlanguage_register',
    'Rlocale_is_rtl',
    'Rlocale_set_language',
    'Rlocale_uses_12_hour_clock',
    'Rmemory_check',
    'Rmenu_bar_is_native',
    'Rmenu_item_is_checked',
    'Rmermaid_view_get_node',
    'Rmermaid_view_load_file',
    'Rmermaid_view_save_png',
    'Rmermaid_view_save_svg',
    'Rnode_graph_is_node_selected',
    'Rnode_graph_is_pin_output',
    'Rnode_graph_set_node_style',
    'Rnode_graph_set_pin_style',
    'Rnode_graph_set_type_style',
    'Rnotification_is_supported',
    'Rnotification_show',
    'Rnotification_show_desc',
    'Rnotification_supports',
    'Ropen_url',
    'Rpdf_document_draw_window',
    'Rpdf_document_save',
    'Rpdf_is_available',
    'Rpdf_print',
    'Rpdf_view_load_file',
    'Rpdf_view_load_memory',
    'Rpermission_open_settings',
    'Rplot_get_mouse_position',
    'Rplot_get_point',
    'Rplot_is_axis_auto_fit',
    'Rplot_is_series_visible',
    'Rpopup_is_open',
    'Rscript_has_function',
    'Rscript_is_enabled',
    'Rscript_load',
    'Rscript_load_file',
    'Rshader_is_valid',
    'Rspell_is_supported',
    'Rspell_set_language',
    'Rspin_box_get_buttons',
    'Rstate_save',
    'Rsystem_web_view_can_go_back',
    'Rsystem_web_view_can_go_forward',
    'Rsystem_web_view_is_loading',
    'Rsystem_web_view_is_supported',
    'Rtable_edit_cell',
    'Rtable_end_edit',
    'Rtable_get_selection_range',
    'Rtable_is_cell_checked',
    'Rtable_is_column_editable',
    'Rtable_is_editing',
    'Rtable_is_row_selected',
    'Rtable_is_sort_descending',
    'Rtaskbar_set_badge',
    'Rtaskbar_set_jump_list',
    'Rtaskbar_set_menu',
    'Rtest_expect_golden',
    'Rtest_is_checked',
    'Rtest_is_deterministic',
    'Rtest_is_idle',
    'Rtest_is_shown',
    'Rtest_pump',
    'Rtest_run_script',
    'Rtest_save_png',
    'Rtest_save_tree',
    'Rtest_settle',
    'Rtext_editor_add_next_occurrence',
    'Rtext_editor_can_redo',
    'Rtext_editor_can_undo',
    'Rtext_editor_find_next',
    'Rtext_editor_find_previous',
    'Rtext_editor_fold',
    'Rtext_editor_get_cursor_at',
    'Rtext_editor_get_folding',
    'Rtext_editor_get_markdown',
    'Rtext_editor_get_match',
    'Rtext_editor_get_selection',
    'Rtext_editor_get_spell_check',
    'Rtext_editor_is_completing',
    'Rtext_editor_is_find_shown',
    'Rtext_editor_is_folded',
    'Rtext_editor_is_line_hidden',
    'Rtext_editor_replace',
    'Rtext_editor_select_match',
    'Rtext_editor_unfold',
    'Rtext_input_get_spell_check',
    'Rtext_input_is_password',
    'Rtext_input_is_read_only',
    'Rtexture_is_ready',
    'Rtexture_is_valid',
    'Rtexture_uses_current_color',
    'Rtheme_is_dark',
    'Rtheme_use',
    'Rtile_view_is_section_folded',
    'Rtile_view_is_selected',
    'Rtimeline_is_playing',
    'Rtimeline_is_selected',
    'Rtimeline_is_track_muted',
    'Rtimeline_set_item_style',
    'Rtimeline_set_track_style',
    'Rtimer_is_valid',
    'Rtimezone_is_daylight_saving',
    'Rtimezone_is_valid',
    'Rtimezone_to_local',
    'Rtoast_is_shown',
    'Rtr_exists',
    'Rtray_get_rect',
    'Rtray_is_supported',
    'Rtray_is_valid',
    'Rtree_item_is_expanded',
    'Rtree_item_is_selected',
    'Rtree_item_is_valid',
    'Rviewport_get_native_handle',
    'Rviewport_set_native',
    'Rwait_frame',
    'Rwidget_get_pen_mouse',
    'Rwidget_get_touch_gestures',
    'Rwidget_has_class',
    'Rwidget_is_enabled',
    'Rwidget_is_focused',
    'Rwidget_is_hovered',
    'Rwidget_is_valid',
    'Rwidget_set_attribute',
    'Rwidget_set_theme',
    'Rwindow_get_native_handle',
    'Rwindow_get_text_input_info',
    'Rwindow_get_text_input_rect',
    'Rwindow_get_text_input_selection',
    'Rwindow_has_dialog',
    'Rwindow_has_own_theme',
    'Rwindow_has_popup',
    'Rwindow_inject_back',
    'Rwindow_inject_drag',
    'Rwindow_inject_drag_end',
    'Rwindow_inject_drop',
    'Rwindow_is_active',
    'Rwindow_is_inspector_shown',
    'Rwindow_is_key_down',
    'Rwindow_is_maximized',
    'Rwindow_is_minimized',
    'Rwindow_is_mouse_button_down',
    'Rwindow_is_mouse_inside',
    'Rwindow_is_pen_in_range',
    'Rwindow_is_picture_in_picture',
    'Rwindow_is_splash_screen',
    'Rwindow_is_touch_active',
    'Rwindow_is_valid',
    'Rwindow_replace_text_input',
    'Rwindow_request_attention',
    'Rwindow_restore_state',
    'Rwindow_save_state',
    'Rwindow_set_backdrop',
    'Rwindow_set_opacity',
    'Rwindow_set_owner',
    'Rwindow_set_picture_in_picture',
    'Rwindow_set_taskbar_progress',
    'Rwindow_set_text_input_selection',
    'Rwindow_set_theme',
    'Rwindow_set_topmost',
    'Rwindow_wants_back',
    'Rwindow_wants_text_input',
    'Rxml_document_is_valid',
    'Rxml_get_auto_load',
    'Rxml_get_live_reload',
    'Rxml_is_tag_registered',
    'Rxml_is_widget_registered',
    'Rxml_node_is_comment',
    'Rxml_node_is_valid',
    'Rxml_node_move',
    'Rxml_register_tag',
    'Rdate_picker_get_selection',
    'Rdate_picker_get_selection_instants',
    'Rlabel_get_code_copy',
    'Rlottie_get_info',
    'Rlottie_view_get_loop',
    'Rlottie_view_is_loaded',
    'Rlottie_view_is_playing',
    'Rlottie_view_load_data',
    'Rlottie_view_load_file',
    'Rmedia_is_supported',
    'Rmedia_player_get_loop',
    'Rmedia_player_get_video_size',
    'Rmedia_player_has_audio',
    'Rmedia_player_is_muted',
    'Rmedia_player_is_valid',
    'Rmedia_player_load_file',
    'Rmedia_player_load_url',
    'Rnode_graph_get_minimap',
    'Rnode_graph_is_group_selected',
    'Rrich_text_editor_can_redo',
    'Rrich_text_editor_can_undo',
    'Rrich_text_editor_get_toolbar',
    'Rrich_text_editor_is_read_only',
    'Rrich_text_editor_redo',
    'Rrich_text_editor_undo',
    'Rtree_table_get_guide_lines',
    'Rtree_table_is_expanded',
    'Rtree_table_is_node_valid',
    'Rtree_table_move_node',
    'Rvideo_view_are_controls_visible',
    'Rvideo_view_get_autoplay',
    'Rvideo_view_get_controls',
    'Rvideo_view_is_fullscreen',
    'Rvideo_view_load_file',
    'Rvideo_view_load_url',
}

# Every (function, parameter) pair whose int parameter is a boolean. This is
# derived from the audited parameter list, with three-state flags (for example
# Rplot_set_axis_visible, where -1 means automatic) excluded.
BOOLEAN_PARAMS = {
    ('Raccessibility_announce', 'assertive'),
    ('Raccessibility_set_focus_always_visible', 'enabled'),
    ('Raccessibility_set_high_contrast', 'enabled'),
    ('Raccessibility_set_reduce_motion', 'enabled'),
    ('Raction_set_builtins', 'enabled'),
    ('Rblock_editor_select', 'add'),
    ('Rblock_editor_set_block_deletable', 'deletable'),
    ('Rblock_editor_set_block_glow', 'glow'),
    ('Rblock_editor_set_kind_visible', 'visible'),
    ('Rblock_editor_set_palette_visible', 'visible'),
    ('Rcarousel_set_arrows_visible', 'visible'),
    ('Rcarousel_set_indicators_visible', 'visible'),
    ('Rcarousel_set_loop', 'loop'),
    ('Rcarousel_set_page', 'animated'),
    ('Rchart_set_fill', 'fill'),
    ('Rchart_set_legend', 'shown'),
    ('Rchart_set_marker', 'shown'),
    ('Rcheckbox_set_checked', 'checked'),
    ('Rcolor_picker_set_alpha_enabled', 'enabled'),
    ('Rcolor_picker_set_compact', 'compact'),
    ('Rcolor_picker_set_popup', 'popup'),
    ('Rcombo_box_set_editable', 'editable'),
    ('Rcombo_box_set_open', 'open'),
    ('Rcombo_box_set_searchable', 'searchable'),
    ('Rdate_picker_set_open', 'open'),
    ('Rdiff_view_set_line_numbers', 'visible'),
    ('Rdiff_view_set_word_diff', 'enabled'),
    ('Rdock_area_set_close_hides', 'hides'),
    ('Rdock_area_set_movable', 'movable'),
    ('Rdock_area_set_panel_closable', 'closable'),
    ('Rdock_area_set_panel_icon', 'tint'),
    ('Rdock_area_set_tearable', 'tearable'),
    ('Rexpander_set_expanded', 'expanded'),
    ('Rfile_browser_set_controls_visible', 'visible'),
    ('Rfile_browser_set_multiple', 'multiple'),
    ('Rfile_browser_set_places_visible', 'visible'),
    ('Rfile_browser_set_show_hidden', 'show'),
    ('Rfile_register_memory', 'copy'),
    ('Rheader_bar_set_background', 'enabled'),
    ('Rheader_bar_set_title_notch', 'notch'),
    ('Rhost_inject_focus', 'focused'),
    ('Rhost_inject_key', 'pressed'),
    ('Rhost_inject_key', 'repeat'),
    ('Rhost_inject_mouse_button', 'pressed'),
    ('Rimage_set_tint_text', 'enabled'),
    ('Risland_set_attached', 'attached'),
    ('Risland_set_expand_on_click', 'enabled'),
    ('Risland_set_expand_on_hover', 'enabled'),
    ('Risland_set_expanded', 'expanded'),
    ('Risland_set_notch', 'enabled'),
    ('Rlabel_set_markdown', 'enabled'),
    ('Rlabel_set_mermaid', 'enabled'),
    ('Rlabel_set_selectable', 'selectable'),
    ('Rlabel_set_wrap', 'wrap'),
    ('Rlocale_format_time', 'show_seconds'),
    ('Rlocale_get_day_period', 'pm'),
    ('Rmenu_bar_set_native', 'native'),
    ('Rmenu_item_set_checkable', 'checkable'),
    ('Rmenu_item_set_checked', 'checked'),
    ('Rmenu_item_set_icon', 'tint'),
    ('Rnode_graph_select_node', 'add'),
    ('Rnode_graph_set_flow_visible', 'visible'),
    ('Rnode_graph_set_grid_visible', 'visible'),
    ('Rnode_graph_set_link_hidden', 'hidden'),
    ('Rnode_graph_set_node_active', 'active'),
    ('Rnode_graph_set_node_deletable', 'deletable'),
    ('Rnode_graph_set_pin_multiple', 'multiple'),
    ('Rnode_graph_set_pin_tag_lit', 'lit'),
    ('Rnode_graph_set_read_only', 'read_only'),
    ('Rnotification_set_bring_to_front', 'enabled'),
    ('Rplot_set_axis_auto_fit', 'auto_fit'),
    ('Rplot_set_axis_grid', 'grid'),
    ('Rplot_set_axis_inverted', 'inverted'),
    ('Rplot_set_axis_locked', 'locked'),
    ('Rplot_set_crosshair', 'crosshair'),
    ('Rplot_set_mouse_text', 'shown'),
    ('Rplot_set_series_marker_filled', 'filled'),
    ('Rplot_set_series_visible', 'visible'),
    ('Rplot_set_tooltips', 'shown'),
    ('Rrating_set_allow_half', 'allow'),
    ('Rrating_set_read_only', 'read_only'),
    ('Rscript_set_enabled', 'enabled'),
    ('Rscroll_box_set_scroll_both', 'enabled'),
    ('Rset_animations_enabled', 'enabled'),
    ('Rset_vsync', 'enabled'),
    ('Rspin_box_set_buttons', 'buttons'),
    ('Rtab_view_set_documents', 'documents'),
    ('Rtab_view_set_tab_closable', 'closable'),
    ('Rtab_view_set_tab_icon', 'tint'),
    ('Rtable_end_edit', 'commit'),
    ('Rtable_select_range', 'selected'),
    ('Rtable_set_cell_checked', 'checked'),
    ('Rtable_set_column_editable', 'editable'),
    ('Rtable_set_column_sortable', 'sortable'),
    ('Rtable_set_grid_lines', 'visible'),
    ('Rtable_set_header_visible', 'visible'),
    ('Rtable_set_multi_select', 'enabled'),
    ('Rtable_set_row_selected', 'selected'),
    ('Rtable_set_striped', 'striped'),
    ('Rtable_sort', 'descending'),
    ('Rtest_set_deterministic', 'enabled'),
    ('Rtext_editor_set_auto_pairs', 'enabled'),
    ('Rtext_editor_set_completion', 'enabled'),
    ('Rtext_editor_set_completion_words', 'enabled'),
    ('Rtext_editor_set_find_bar', 'enabled'),
    ('Rtext_editor_set_folding', 'enabled'),
    ('Rtext_editor_set_line_numbers', 'enabled'),
    ('Rtext_editor_set_markdown', 'enabled'),
    ('Rtext_editor_set_read_only', 'read_only'),
    ('Rtext_editor_set_spell_check', 'enabled'),
    ('Rtext_editor_set_tab_inserts_spaces', 'enabled'),
    ('Rtext_editor_set_word_wrap', 'enabled'),
    ('Rtext_editor_set_zoomable', 'zoomable'),
    ('Rtext_editor_show_find', 'replace'),
    ('Rtext_input_set_password', 'password'),
    ('Rtext_input_set_read_only', 'read_only'),
    ('Rtext_input_set_spell_check', 'enabled'),
    ('Rtheme_follow_system', 'enabled'),
    ('Rtheme_set_dark', 'dark'),
    ('Rtile_view_set_section_folded', 'folded'),
    ('Rtile_view_set_selected', 'selected'),
    ('Rtime_picker_set_seconds_visible', 'visible'),
    ('Rtime_picker_set_time_zone_visible', 'visible'),
    ('Rtimeline_select', 'add'),
    ('Rtimeline_set_loop', 'loop'),
    ('Rtimeline_set_playing', 'playing'),
    ('Rtimeline_set_snapping', 'enabled'),
    ('Rtimeline_set_track_locked', 'locked'),
    ('Rtimeline_set_track_muted', 'muted'),
    ('Rtimer_create', 'repeat'),
    ('Rtree_item_set_expanded', 'expanded'),
    ('Rtree_item_set_selected', 'selected'),
    ('Rtree_view_set_drop_highlight', 'whole_tree'),
    ('Rtree_view_set_multi_select', 'enabled'),
    ('Rviewport_set_flip_y', 'flip'),
    ('Rviewport_set_native', 'enabled'),
    ('Rviewport_set_realtime', 'realtime'),
    ('Rwidget_set_accessible_hidden', 'hidden'),
    ('Rwidget_set_clipping', 'clip'),
    ('Rwidget_set_enabled', 'enabled'),
    ('Rwidget_set_focusable', 'focusable'),
    ('Rwidget_set_hit_testable', 'hit_testable'),
    ('Rwidget_set_pen_mouse', 'enabled'),
    ('Rwidget_set_touch_gestures', 'enabled'),
    ('Rwidget_set_window_drag', 'enabled'),
    ('Rwindow_inject_drag', 'inside'),
    ('Rwindow_inject_key', 'pressed'),
    ('Rwindow_inject_mouse_button', 'pressed'),
    ('Rwindow_inject_pen', 'eraser'),
    ('Rwindow_request_attention', 'critical'),
    ('Rwindow_set_back_enabled', 'enabled'),
    ('Rwindow_set_continuous_redraw', 'enabled'),
    ('Rwindow_set_inspector', 'shown'),
    ('Rwindow_set_picture_in_picture', 'enabled'),
    ('Rwindow_set_tab_navigation', 'enabled'),
    ('Rwindow_set_topmost', 'topmost'),
    ('Rxml_set_auto_load', 'enabled'),
    ('Rxml_set_live_reload', 'enabled'),
    ('Rlabel_set_code_copy', 'enabled'),
    ('Rlottie_view_set_autoplay', 'autoplay'),
    ('Rlottie_view_set_loop', 'loop'),
    ('Rmedia_player_set_loop', 'loop'),
    ('Rmedia_player_set_muted', 'muted'),
    ('Rnode_graph_set_minimap', 'visible'),
    ('Rrich_text_editor_set_markdown_shortcuts', 'enabled'),
    ('Rrich_text_editor_set_read_only', 'read_only'),
    ('Rrich_text_editor_set_spell_check', 'enabled'),
    ('Rrich_text_editor_set_style', 'enabled'),
    ('Rrich_text_editor_set_toolbar', 'visible'),
    ('Rtree_table_set_expanded', 'expanded'),
    ('Rtree_table_set_guide_lines', 'visible'),
    ('Rtree_table_set_node_has_children', 'has_children'),
    ('Rtree_table_set_type_search', 'enabled'),
    ('Rvideo_view_set_autoplay', 'autoplay'),
    ('Rvideo_view_set_controls', 'shown'),
    ('Rvideo_view_set_fullscreen', 'fullscreen'),
}

# Audited setter/param/getter pairs of boolean properties. Every getter returns
# bool (is in BOOLEAN_RETURN_FUNCTIONS) and every setter parameter is a boolean
# (in BOOLEAN_PARAMS). Accidental setter/getter name matches that are not
# properties (Rwindow_set_inspector/Rwindow_get_inspector and
# Rcarousel_set_page/Rcarousel_get_page) are deliberately not listed.
BOOLEAN_PROPERTIES = {
    ('Raccessibility_set_focus_always_visible', 'enabled', 'Raccessibility_get_focus_always_visible'),
    ('Raccessibility_set_high_contrast', 'enabled', 'Raccessibility_get_high_contrast'),
    ('Raccessibility_set_reduce_motion', 'enabled', 'Raccessibility_get_reduce_motion'),
    ('Rcarousel_set_arrows_visible', 'visible', 'Rcarousel_get_arrows_visible'),
    ('Rcarousel_set_indicators_visible', 'visible', 'Rcarousel_get_indicators_visible'),
    ('Rcarousel_set_loop', 'loop', 'Rcarousel_get_loop'),
    ('Rcheckbox_set_checked', 'checked', 'Rcheckbox_is_checked'),
    ('Rcombo_box_set_editable', 'editable', 'Rcombo_box_is_editable'),
    ('Rcombo_box_set_open', 'open', 'Rcombo_box_is_open'),
    ('Rcombo_box_set_searchable', 'searchable', 'Rcombo_box_is_searchable'),
    ('Rdate_picker_set_open', 'open', 'Rdate_picker_is_open'),
    ('Rdock_area_set_tearable', 'tearable', 'Rdock_area_is_tearable'),
    ('Rexpander_set_expanded', 'expanded', 'Rexpander_is_expanded'),
    ('Risland_set_expanded', 'expanded', 'Risland_is_expanded'),
    ('Risland_set_notch', 'enabled', 'Risland_get_notch'),
    ('Rlabel_set_markdown', 'enabled', 'Rlabel_get_markdown'),
    ('Rlabel_set_mermaid', 'enabled', 'Rlabel_get_mermaid'),
    ('Rlabel_set_selectable', 'selectable', 'Rlabel_get_selectable'),
    ('Rmenu_bar_set_native', 'native', 'Rmenu_bar_is_native'),
    ('Rmenu_item_set_checked', 'checked', 'Rmenu_item_is_checked'),
    ('Rplot_set_axis_auto_fit', 'auto_fit', 'Rplot_is_axis_auto_fit'),
    ('Rplot_set_series_visible', 'visible', 'Rplot_is_series_visible'),
    ('Rscript_set_enabled', 'enabled', 'Rscript_is_enabled'),
    ('Rspin_box_set_buttons', 'buttons', 'Rspin_box_get_buttons'),
    ('Rtable_set_cell_checked', 'checked', 'Rtable_is_cell_checked'),
    ('Rtable_set_column_editable', 'editable', 'Rtable_is_column_editable'),
    ('Rtable_set_row_selected', 'selected', 'Rtable_is_row_selected'),
    ('Rtest_set_deterministic', 'enabled', 'Rtest_is_deterministic'),
    ('Rtext_editor_set_folding', 'enabled', 'Rtext_editor_get_folding'),
    ('Rtext_editor_set_markdown', 'enabled', 'Rtext_editor_get_markdown'),
    ('Rtext_editor_set_spell_check', 'enabled', 'Rtext_editor_get_spell_check'),
    ('Rtext_input_set_password', 'password', 'Rtext_input_is_password'),
    ('Rtext_input_set_read_only', 'read_only', 'Rtext_input_is_read_only'),
    ('Rtext_input_set_spell_check', 'enabled', 'Rtext_input_get_spell_check'),
    ('Rtheme_set_dark', 'dark', 'Rtheme_is_dark'),
    ('Rtile_view_set_section_folded', 'folded', 'Rtile_view_is_section_folded'),
    ('Rtile_view_set_selected', 'selected', 'Rtile_view_is_selected'),
    ('Rtimeline_set_playing', 'playing', 'Rtimeline_is_playing'),
    ('Rtimeline_set_track_muted', 'muted', 'Rtimeline_is_track_muted'),
    ('Rtree_item_set_expanded', 'expanded', 'Rtree_item_is_expanded'),
    ('Rtree_item_set_selected', 'selected', 'Rtree_item_is_selected'),
    ('Rwidget_set_enabled', 'enabled', 'Rwidget_is_enabled'),
    ('Rwidget_set_pen_mouse', 'enabled', 'Rwidget_get_pen_mouse'),
    ('Rwidget_set_touch_gestures', 'enabled', 'Rwidget_get_touch_gestures'),
    ('Rwindow_set_picture_in_picture', 'enabled', 'Rwindow_is_picture_in_picture'),
    ('Rxml_set_auto_load', 'enabled', 'Rxml_get_auto_load'),
    ('Rxml_set_live_reload', 'enabled', 'Rxml_get_live_reload'),
    ('Rlabel_set_code_copy', 'enabled', 'Rlabel_get_code_copy'),
    ('Rlottie_view_set_loop', 'loop', 'Rlottie_view_get_loop'),
    ('Rmedia_player_set_loop', 'loop', 'Rmedia_player_get_loop'),
    ('Rmedia_player_set_muted', 'muted', 'Rmedia_player_is_muted'),
    ('Rnode_graph_set_minimap', 'visible', 'Rnode_graph_get_minimap'),
    ('Rrich_text_editor_set_read_only', 'read_only', 'Rrich_text_editor_is_read_only'),
    ('Rrich_text_editor_set_toolbar', 'visible', 'Rrich_text_editor_get_toolbar'),
    ('Rtree_table_set_expanded', 'expanded', 'Rtree_table_is_expanded'),
    ('Rtree_table_set_guide_lines', 'visible', 'Rtree_table_get_guide_lines'),
    ('Rvideo_view_set_autoplay', 'autoplay', 'Rvideo_view_get_autoplay'),
    ('Rvideo_view_set_controls', 'shown', 'Rvideo_view_get_controls'),
    ('Rvideo_view_set_fullscreen', 'fullscreen', 'Rvideo_view_is_fullscreen'),
}


def boolean_returns(api):
    """The functions of `api` whose int return is a boolean."""
    present = {f.name for f in api.functions}
    return {name for name in BOOLEAN_RETURN_FUNCTIONS if name in present}


def is_boolean_param(owner, parameter):
    return (owner, parameter) in BOOLEAN_PARAMS


def validate_boolean_metadata(api):
    """Fail when the explicit boolean metadata contradicts the parsed API."""
    functions = {f.name: f for f in api.functions}
    for name in sorted(BOOLEAN_RETURN_FUNCTIONS):
        if name not in functions:
            raise ValueError("%s: in BOOLEAN_RETURN_FUNCTIONS, but there is no "
                             "such function" % name)
        if classify(functions[name].ret, api) != ("scalar", "int"):
            raise ValueError("%s: in BOOLEAN_RETURN_FUNCTIONS, but it does not "
                             "return int" % name)
    for function, parameter in sorted(BOOLEAN_PARAMS):
        if function not in functions:
            raise ValueError("%s: in BOOLEAN_PARAMS, but there is no such "
                             "function" % function)
        matches = [p for p in functions[function].params if p.name == parameter]
        if not matches:
            raise ValueError("%s(%s): in BOOLEAN_PARAMS, but there is no such "
                             "parameter" % (function, parameter))
        if classify(matches[0].ctype, api) != ("scalar", "int"):
            raise ValueError("%s(%s): in BOOLEAN_PARAMS, but it is not an int "
                             "parameter" % (function, parameter))
    for setter, parameter, getter in sorted(BOOLEAN_PROPERTIES):
        if setter not in functions:
            raise ValueError("%s: in BOOLEAN_PROPERTIES, but there is no such "
                             "setter" % setter)
        if (setter, parameter) not in BOOLEAN_PARAMS:
            raise ValueError("%s(%s): in BOOLEAN_PROPERTIES, but the parameter "
                             "is not in BOOLEAN_PARAMS" % (setter, parameter))
        if getter not in functions:
            raise ValueError("%s: in BOOLEAN_PROPERTIES, but there is no such "
                             "getter" % getter)
        if getter not in BOOLEAN_RETURN_FUNCTIONS:
            raise ValueError("%s: in BOOLEAN_PROPERTIES, but the getter does not "
                             "return boolean" % getter)


# Bitmasks of the C API are Ruint / uint32_t values documented as a
# combination of R_* constants (RWindowFlags, RModifier, RSearchFlags...).
# In OCaml they are plain ints (`Helpers.bits_typ`), so that the r_* constants
# of Types combine with lor / land.
BITS_PARAMS = {
    ("Rwindow_create", "flags"),
    ("Rwindow_inject_key", "modifiers"),
    ("Rwindow_register_shortcut", "modifiers"),
    ("Rwindow_unregister_shortcut", "modifiers"),
    ("Rwindow_inject_pen", "buttons"),
    ("Rmenu_item_set_shortcut", "modifiers"),
    ("Rpdf_document_draw_rect", "paint"),
    ("Rpdf_document_draw_ellipse", "paint"),
    ("Rpdf_document_set_font", "style"),
    ("Rtext_editor_set_search", "flags"),
    ("Rheader_bar_set_buttons", "buttons"),
    ("Rdock_area_set_float_window", "flags"),
    ("Rshader_create", "flags"),
    ("Rshader_create_from_file", "flags"),
    ("Rhost_inject_mouse_move", "modifiers"),
    ("Rhost_inject_mouse_button", "modifiers"),
    ("Rhost_inject_mouse_wheel", "modifiers"),
    ("Rhost_inject_key", "modifiers"),
    ("Rtest_click_at", "modifiers"),
    ("Rtest_key", "modifiers"),
    ("Rdrag_begin_external", "operations"),
    ("Rdiff_unified", "flags"),
    ("Rdiff_count_changes", "flags"),
    ("Rdiff_view_set_flags", "flags"),
    ("Rrich_text_editor_set_style", "style"),
    ("Rrich_text_editor_toggle_style", "style"),
}

BITS_RETURNS = {
    "Rwindow_get_modifiers",
    "Rtext_editor_get_search_flags",
    "Rshader_get_flags",
    "Rdiff_view_get_flags",
    "Rrich_text_editor_get_style",
    "Rrich_text_editor_get_style_at",
}

# (text parameter, length parameter): the length is the OCaml string length, so
# the public signature leaves it out and the wrapper computes it. A const void*
# becomes a string (Ctypes copies it for the call) instead of a unit ptr.
# Rfile_register_memory keeps its explicit pointer: copy = 0 keeps it.
SIZE_PAIRS = {
    "Rtheme_load_from_memory": "xml",
    "Rfont_create": "data",
    "Rtexture_create": "data",
    "Rtexture_create_async": "data",
    "Rtexture_create_from_svg": "svg",
    "Rimage_decode": "data",
    "Rimage_decode_info": "data",
    "Rimage_decode_frame": "data",
    "Rpdf_view_load_memory": "data",
    "Rmap_view_set_tile_data": "data",
    "Rpdf_document_add_font": "data",
    "Rpdf_print": "data",
    "Rfile_write": "data",
    "Rfile_save_async": "data",
    "Rshader_create": "spirv",
    "Rwindow_create_from_xml": "xml",
    "Rwidget_create_from_xml": "xml",
    "Rxml_register_widgets": "xml",
    "Rxml_document_parse": "xml",
    "Rxml_node_add_xml": "xml",
    "Rscript_load": "source",
    "Rscript_check": "source",
    "Rscript_format": "source",
    "Rlocale_load_csv_from_memory": "csv",
}

# Structure pointers the function only fills: the public function returns the
# structure value instead of taking its address. Rdraw_spring, Rspring_* and
# Rshader_look_init read and write their structure, so they keep the pointer.
OUT_STRUCTS = {
    "Rmemory_get_stats": {"stats"},
    "Rwindow_get_frame_stats": {"stats"},
    "Rwindow_get_safe_area": {"insets"},
    "Rwindow_get_keyboard_area": {"insets"},
    "Rwindow_get_native_handle": {"native"},
    "Rwindow_get_text_input_info": {"info"},
    "Rtouch_get_settings": {"settings"},
    "Rtouch_get_default_settings": {"settings"},
    "Rwindow_get_touch_settings": {"settings"},
    "Rlanguage_get": {"desc"},
    "Rviewport_get_native_handle": {"native"},
    "Reffect_get_defaults": {"look"},
    "Rxml_document_parse": {"error"},
    "Rxml_get_attribute_info": {"info"},
    "Raccessibility_get_system_settings": {"settings"},
    "Rtest_expect_golden": {"result"},
}

# The functions whose Rid return uses R_INVALID_ID for absence, and the
# functions whose return is a resource that can be refused.
OPTION_RETURNS = {
    "Rwidget_get_parent", "Rwidget_get_child", "Rwidget_get_window",
    "Rwidget_get_font",
    "Rwindow_get_content", "Rwindow_get_owner", "Rwindow_get_inspector",
    "Rwindow_get_focused_widget", "Rwindow_get_hovered_widget",
    "Rwindow_get_popup", "Rwindow_get_island",
    "Rdock_area_get_panel_window",
    "Rtab_view_get_tab",
    "Rtree_item_get_parent", "Rtree_item_get_child",
    "Rtree_view_get_item", "Rtree_view_get_selected_item",
    "Rtree_view_get_item_at", "Rtree_view_get_selection",
    "Rfont_get_variant", "Reffect_get", "Rborder_get_effect",
    "Rtheme_get_wallpaper", "Rtest_find",
    "Rwindow_get_at",
    "Rtree_table_get_node_icon",
    "Rmedia_player_get_texture",
    "Rvideo_view_get_player",
}
RESULT_RETURNS = {
    "Rfont_create", "Rfont_create_from_file",
    "Rtexture_create", "Rtexture_create_async",
    "Rtexture_create_from_file", "Rtexture_create_from_file_async",
    "Rtexture_create_from_svg", "Rtexture_create_from_url_async",
    "Ricon_get", "Rshader_create", "Rshader_create_from_file", "Rtray_create",
    "Rxml_document_create", "Rxml_document_load", "Rxml_document_parse",
    "Rxml_document_create_widget", "Rxml_document_create_window",
    "Rxml_node_add_child", "Rxml_node_add_comment", "Rxml_node_add_xml",
    "Rxml_node_duplicate",
    "Rtree_view_add_item", "Rmenu_add_menu", "Rmenu_add_item",
    "Rmenu_add_separator", "Rmenu_add_header", "Rmenu_bar_add_divider",
    "Rwidget_add_child", "Rwidget_insert_child",
    "Rdock_area_float_panel",
    "Rsound_play",
}
OPTION_PARAMS = {
    ("Rfont_set_variant", "variant"),
    ("Rfont_set_fallback", "fallback"),
    ("Rfont_measure_text", "font"),
    ("Rlabel_set_font", "font"),
    ("Rtext_editor_set_font", "font"),
    ("Rwidget_set_font", "font"),
    ("Rimage_set_texture", "texture"),
    ("Rmenu_item_set_icon", "texture"),
    ("Rtree_item_set_icon", "texture"),
    ("Rtree_view_add_item", "parent_item"),
    ("Rtree_view_set_selected_item", "item"),
    ("Rtree_view_set_drop_highlight", "item"),
    ("Rdock_area_add_panel", "relative"),
    ("Rdock_area_move_panel", "relative"),
    ("Rdock_area_set_panel_icon", "texture"),
    ("Rviewport_set_texture", "texture"),
    ("Rwindow_set_owner", "owner"),
    ("Rwindow_set_background", "texture"),
    ("Rwindow_set_island", "widget"),
    ("Rtab_view_set_tab_icon", "texture"),
    ("Rnode_graph_set_node_content", "widget"),
    ("Rnode_graph_set_node_icon", "texture"),
    ("Rtheme_set_wallpaper", "texture"),
    ("Rtaskbar_set_menu", "menu"),
    ("Rtray_set_menu", "menu"),
    ("Rnotification_set_fallback_toast", "toast"),
    ("Rmessage_box", "window"),
    ("Rwidget_set_context_menu", "menu"),
    ("Rtest_dump_tree", "target"),
    ("Rtest_save_tree", "target"),
    ("Rtree_table_set_node_icon", "texture"),
    ("Rrich_text_editor_set_font", "font"),
}
OPTION_RETURNS.update({
    "Rwidget_find", "Rwidget_hit_test", "Rwidget_pick", "Rwidget_get_xml_node",
    "Rnode_graph_get_node_content",
    "Reffect_find",
    "Rxml_document_get_root", "Rxml_node_get_document",
    "Rxml_node_get_parent", "Rxml_node_get_child",
})

# The functions that create a window or a widget: the idiomatic wrapper
# returns a result, and an invalid handle becomes an error.
CREATOR_SUFFIXES = (
    "_create", "_create_async", "_create_ex", "_create_from_file",
    "_create_from_file_async", "_create_from_memory", "_create_from_pixels",
    "_create_from_svg", "_create_from_url_async", "_create_from_xml",
    "_create_from_xml_file",
)

# The C API under its own names is complete; the idiomatic wrapper of a
# function whose OCaml shape needs hand-written code is left out here and
# written in src/api/<module>.ml.
IDIOMATIC_SKIP = {
    "Rinit", "Rinit_ex", "Rshutdown",
    "Rwindow_create", "Rwindow_create_from_xml", "Rwindow_create_from_xml_file",
    "Rwindow_get_frame_stats",
    "Raction_bind", "Raction_unbind", "Raction_set_default_handler",
    "Raction_fire", "Raction_is_builtin", "Raction_set_builtins",
    "Rtimer_create", "Rtimer_destroy", "Rtimer_is_valid",
    "Rerror_get_last", "Rerror_set_callback",
    "Rmemory_get_stats",
    # A node became either a window or a widget: hand-written in xml.ml so it
    # can return the tagged Types.target.
    "Rxml_node_get_widget",
}

# The C type of a bitmask parameter is Ruint, so the C header alone does not
# say which flag set it belongs to. These are the documented ones: the
# idiomatic wrapper takes the typed bitmask module of Types.
BITS_DOMAINS = {
    ("Rwindow_create", "flags"): "RWindowFlags",
    ("Rwindow_inject_key", "modifiers"): "RModifier",
    ("Rwindow_register_shortcut", "modifiers"): "RModifier",
    ("Rwindow_unregister_shortcut", "modifiers"): "RModifier",
    ("Rwindow_inject_pen", "buttons"): "RPenButton",
    ("Rmenu_item_set_shortcut", "modifiers"): "RModifier",
    ("Rtext_editor_set_search", "flags"): "RSearchFlags",
    ("Rheader_bar_set_buttons", "buttons"): "RHeaderButtons",
    ("Rdock_area_set_float_window", "flags"): "RWindowFlags",
    ("Rshader_create", "flags"): "RShaderFlags",
    ("Rshader_create_from_file", "flags"): "RShaderFlags",
    ("Rhost_inject_key", "modifiers"): "RModifier",
    ("Rhost_inject_mouse_move", "modifiers"): "RModifier",
    ("Rhost_inject_mouse_button", "modifiers"): "RModifier",
    ("Rhost_inject_mouse_wheel", "modifiers"): "RModifier",
    ("Rtest_click_at", "modifiers"): "RModifier",
    ("Rtest_key", "modifiers"): "RModifier",
    ("Rdiff_unified", "flags"): "RDiffFlags",
    ("Rdiff_count_changes", "flags"): "RDiffFlags",
    ("Rdiff_view_set_flags", "flags"): "RDiffFlags",
    ("Rpdf_document_draw_rect", "paint"): "RPdfPaint",
    ("Rpdf_document_draw_ellipse", "paint"): "RPdfPaint",
    ("Rpdf_document_set_font", "style"): "RPdfTextStyle",
    ("Rrich_text_editor_set_style", "style"): "RRichTextStyle",
    ("Rrich_text_editor_toggle_style", "style"): "RRichTextStyle",
}

BITS_RETURN_DOMAINS = {
    "Rwindow_get_modifiers": "RModifier",
    "Rtext_editor_get_search_flags": "RSearchFlags",
    "Rshader_get_flags": "RShaderFlags",
    "Rdiff_view_get_flags": "RDiffFlags",
    "Rrich_text_editor_get_style": "RRichTextStyle",
    "Rrich_text_editor_get_style_at": "RRichTextStyle",
}


def bits_domain(function, parameter):
    return BITS_DOMAINS.get((function, parameter))


def bits_return_domain(function):
    return BITS_RETURN_DOMAINS.get(function)


NULL_WORD = re.compile(r"(?<![A-Za-z])NULL(?![A-Za-z])")


def doc_parts(doc):
    """The description lines of a documentation comment, and its @param blocks."""
    description = []
    blocks = {}
    current = None
    for line in (doc or "").split("\n"):
        stripped = line.strip()
        match = re.match(r"@param\s+(\w+)", stripped)
        if match:
            current = match.group(1)
            blocks.setdefault(current, []).append(stripped)
        elif stripped.startswith("@"):
            current = None
            description.append(stripped)
        elif not stripped:
            current = None
        elif current:
            blocks[current].append(stripped)
        else:
            description.append(stripped)
    return description, blocks


def says_null(lines, name=None):
    """Whether one of `lines` documents NULL as a value (not as a refusal).

    With `name`, the line must put the name next to the NULL ("`html` is
    NULL", "NULL: `left_name`"), so that a sentence that mentions another
    parameter and a NULL is not taken for this one."""
    for line in lines:
        if not NULL_WORD.search(line):
            continue
        if re.search(r"(?i)\b(never|not)\s+NULL\b", line):
            continue
        if name is None:
            return True
        word = r"\b" + re.escape(name) + r"\b"
        if re.search(word + r"[^\n]{0,10}" + NULL_WORD.pattern, line):
            return True
        if re.search(NULL_WORD.pattern + r"[^\n]{0,10}" + word, line):
            return True
    return False


def is_nullable_text(owner, parameter, context):
    """Whether `owner`'s text (its return, or a parameter) may be NULL."""
    if context == "return":
        return owner in NULLABLE_CSTR_RETURNS
    if context == "callback_arg":
        return (owner, parameter) in NULLABLE_CSTR_CALLBACK_ARGS
    return (owner, parameter) in NULLABLE_CSTR_ARGS


def check_nullable_tables(api):
    """Fails when the nullable-text tables and the headers disagree."""
    returns = {f.name for f in api.functions if classify(f.ret, api)[0] == "cstr"}
    for name in sorted(NULLABLE_CSTR_RETURNS - returns):
        raise ValueError("%s: in NULLABLE_CSTR_RETURNS, but it is not a function returning const char*" % name)
    strings = {(f.name, p.name) for f in api.functions for p in f.params if p.ctype == "const char*"}
    for function, parameter in sorted(NULLABLE_CSTR_ARGS - strings):
        raise ValueError("%s(%s): in NULLABLE_CSTR_ARGS, but there is no such const char* parameter"
                         % (function, parameter))
    callback_strings = {(c.name, p.name) for c in api.callbacks for p in c.params if p.ctype == "const char*"}
    for callback, parameter in sorted(NULLABLE_CSTR_CALLBACK_ARGS - callback_strings):
        raise ValueError("%s(%s): in NULLABLE_CSTR_CALLBACK_ARGS, but there is no such const char* parameter"
                         % (callback, parameter))
    for f in api.functions:
        description, blocks = doc_parts(f.doc)
        if f.ret == "const char*" and f.name not in NULLABLE_CSTR_RETURNS and says_null(description):
            raise ValueError("%s: its documentation says NULL; add it to NULLABLE_CSTR_RETURNS" % f.name)
        for p in f.params:
            if p.ctype != "const char*" or (f.name, p.name) in NULLABLE_CSTR_ARGS:
                continue
            if says_null(blocks.get(p.name, [])) or says_null(description, p.name):
                raise ValueError("%s(%s): its documentation says NULL; add it to NULLABLE_CSTR_ARGS"
                                 % (f.name, p.name))
        strings = [p for p in f.params if p.ctype == "const char*"]
        callbacks = [p for p in f.params
                     if classify(p.ctype, api)[0] == "callback"]
        if (f.ret == "void" and len(strings) == 1 and not callbacks
                and (f.name, strings[0].name) not in NULLABLE_CSTR_ARGS
                and says_null(description)):
            raise ValueError("%s(%s): its documentation says NULL; add it to NULLABLE_CSTR_ARGS"
                             % (f.name, strings[0].name))
    for c in api.callbacks:
        description, blocks = doc_parts(c.doc)
        for p in c.params:
            if p.ctype != "const char*" or (c.name, p.name) in NULLABLE_CSTR_CALLBACK_ARGS:
                continue
            if says_null(blocks.get(p.name, [])) or says_null(description, p.name):
                raise ValueError("%s(%s): its documentation says NULL; add it to NULLABLE_CSTR_CALLBACK_ARGS"
                                 % (c.name, p.name))


_OCAML_STRING_ESCAPES = {
    "\\": "\\\\",
    '"': '\\"',
    "\b": "\\b",
    "\n": "\\n",
    "\r": "\\r",
    "\t": "\\t",
}

_FSHARP_STRING_ESCAPES = {
    "\\": "\\\\",
    '"': '\\"',
    "\a": "\\a",
    "\b": "\\b",
    "\f": "\\f",
    "\n": "\\n",
    "\r": "\\r",
    "\t": "\\t",
    "\v": "\\v",
}


def _is_control(code):
    return code < 0x20 or 0x7F <= code <= 0x9F


def quote_ocaml_string(text):
    """An OCaml string literal.

    Header-derived text is UTF-8 on the wire, and OCaml strings are raw byte
    sequences.  Encode to UTF-8 and escape every non-ASCII/control byte as a
    three-digit decimal escape (OCaml has no \\uXXXX escape), so the runtime
    string bytes match F# and Lua.  Lone surrogates have no UTF-8 encoding and
    raise UnicodeEncodeError; the header parser rejects surrogate escapes.
    """
    out = ['"']
    for byte in text.encode("utf-8"):
        ch = chr(byte)
        if ch in _OCAML_STRING_ESCAPES:
            out.append(_OCAML_STRING_ESCAPES[ch])
        elif byte < 0x20 or byte >= 0x7F:
            out.append("\\%03d" % byte)
        else:
            out.append(ch)
    out.append('"')
    return "".join(out)


def quote_fsharp_string(text):
    """An F# string literal. Control characters use standard escapes or
    \\uXXXX, which F# decodes to the same character; lone surrogates are
    escaped so the generated source stays valid UTF-8."""
    out = ['"']
    for ch in text:
        code = ord(ch)
        if ch in _FSHARP_STRING_ESCAPES:
            out.append(_FSHARP_STRING_ESCAPES[ch])
        elif _is_control(code) or 0xD800 <= code <= 0xDFFF:
            out.append("\\u%04X" % code)
        else:
            out.append(ch)
    out.append('"')
    return "".join(out)


def quote(text):
    """Minimal OCaml quoting for identifiers and generator-built templates.

    Header-derived string define values use quote_ocaml_string instead, which
    also escapes control characters.
    """
    return '"' + text.replace("\\", "\\\\").replace('"', '\\"') + '"'


def lower_first(name):
    return name[0].lower() + name[1:]


def is_creator(f):
    return any(f.name.endswith(suffix) for suffix in CREATOR_SUFFIXES)


RESERVED = set("""and as assert asr begin class constraint do done downto else end
exception external false for fun function functor if in include inherit
initializer land lazy let lor lsl lsr lxor match method mod module mutable new
nonrec object of open or private rec sig struct then to true try type val
virtual when while with effect""".split())


def local_name(name):
    """A C parameter name as an OCaml variable or label, avoiding keywords."""
    safe = re.sub(r"[^A-Za-z0-9_']", "_", name)
    if not safe or safe[0].isdigit():
        safe = "value_" + safe
    if safe in RESERVED or safe.startswith("_"):
        safe = safe + "_"
    return safe


def snake(name):
    """RInitDesc -> r_init_desc, Rid -> rid, R_BACKEND_NULL -> r_backend_null."""
    if name.isupper() or "_" in name:
        return name.lower()
    parts = re.findall(r"[A-Z]+(?=[A-Z][a-z]|$)|[A-Z]?[a-z]+|[0-9]+", name)
    return "_".join(part.lower() for part in parts)


def field_name(struct, field):
    return "%s_%s" % (snake(struct), field.name)


def idiomatic_name(file, f):
    prefix = "R" + file + "_"
    if f.name.startswith(prefix):
        name = f.name[len(prefix):]
    elif f.name.startswith("R"):
        name = f.name[1:]
    else:
        name = f.name
    return local_name(name)


def c_param(f, name):
    for p in f.params:
        if local_name(p.name) == name:
            return p
    return None


def is_output(api, f, p):
    """A pointer the function writes through, not a buffer or an array."""
    kind, _detail = classify(p.ctype, api)
    return kind in ("out", "cstr_out") or p.name in OUT_STRUCTS.get(f.name, ())


def type_expr(api, ctype, context="arg", owner=None, parameter=None):
    """The OCaml type. `owner` is the function or callback the type is in, so
    that a text that may be NULL becomes `string option`, a boolean `bool`, a
    bitmask `int`, and the length of a text leaves the signature."""
    kind, detail = classify(ctype, api)
    if kind == "void":
        return "unit"
    if kind == "scalar":
        if detail == "int":
            if context == "return" and owner in boolean_returns(api):
                return "bool"
            if context == "arg" and parameter is not None and is_boolean_param(owner, parameter):
                return "bool"
        if detail == "uint32":
            if context == "return" and owner in BITS_RETURNS:
                return "int"
            if context == "arg" and (owner, parameter) in BITS_PARAMS:
                return "int"
        return SCALAR_TYPE[detail]
    if kind == "enum":
        return "int"
    if kind == "callback":
        return "%s option" % snake(detail)
    if kind == "fnptr":
        return "unit static_funptr"
    if kind in ("cstr", "owned_str"):
        if kind == "cstr" and context in ("arg", "return", "callback_arg"):
            if is_nullable_text(owner, parameter, context):
                return "string option"
            return "string"
        return "char ptr"
    if kind in ("cstr_out", "cstr_array"):
        return "char ptr ptr"
    if kind in ("ptr", "cptr"):
        if kind == "cptr" and context == "arg" and SIZE_PAIRS.get(owner) == parameter:
            return "string"
        return "unit ptr"
    if kind in ("bytes", "cbytes"):
        return "Unsigned.uint8 ptr"
    if kind == "out":
        if detail[0] == "scalar":
            return "%s ptr" % SCALAR_TYPE[detail[1]]
        return "int ptr"
    if kind == "carray":
        return "%s ptr" % SCALAR_TYPE[detail]
    if kind == "struct":
        return "%s structure" % snake(detail)
    if kind in ("struct_ptr", "cstruct_ptr"):
        return "%s structure ptr" % snake(detail)
    if kind == "opaque_ptr":
        return "%s structure ptr" % snake(detail)
    raise ValueError("no OCaml type for %s" % ctype)


def typ_expr(api, ctype, context="arg", owner=None, parameter=None, qualify=True):
    """The Ctypes type. `qualify` is false inside the common library, where
    Helpers is a sibling module and Raven_common.Helpers would be a cycle."""
    helpers = "Raven_common.Helpers." if qualify else "Helpers."
    kind, detail = classify(ctype, api)
    if kind == "void":
        return "void"
    if kind == "scalar":
        if detail == "int" and (
                (context == "return" and owner in boolean_returns(api))
                or (context == "arg" and parameter is not None and is_boolean_param(owner, parameter))):
            return helpers + "bool_typ"
        if detail == "uint32" and (
                (context == "return" and owner in BITS_RETURNS)
                or (context == "arg" and (owner, parameter) in BITS_PARAMS)):
            return helpers + "bits_typ"
        return SCALAR_TYP[detail]
    if kind == "enum":
        return "int"
    if kind == "callback":
        return snake(detail)
    if kind == "fnptr":
        return "static_funptr (void @-> returning void)"
    if kind in ("cstr", "owned_str"):
        if kind != "cstr" or context not in ("arg", "return", "callback_arg"):
            # Keep the current spelling: changing it to "char ptr" would
            # regenerate every struct text field for no semantic change.
            return "ptr char"
        if is_nullable_text(owner, parameter, context):
            return "string_opt"
        # A text Raven returns is read with the built-in string_opt view: it
        # copies in C and turns an undocumented NULL into None. The raw wrapper
        # maps None to "". Callback arguments keep the defensive view until the
        # callback types are migrated.
        if context == "return":
            return "string_opt"
        if context == "callback_arg":
            return helpers + "text_typ"
        return "string"
    if kind in ("cstr_out", "cstr_array"):
        return "ptr (ptr char)"
    if kind in ("ptr", "cptr"):
        if kind == "cptr" and context == "arg" and SIZE_PAIRS.get(owner) == parameter:
            return "string"
        return "ptr void"
    if kind in ("bytes", "cbytes"):
        return "ptr uint8_t"
    if kind == "out":
        return "ptr %s" % (SCALAR_TYP[detail[1]] if detail[0] == "scalar" else "int")
    if kind == "carray":
        return "ptr %s" % SCALAR_TYP[detail]
    if kind == "struct":
        return snake(detail)
    if kind in ("struct_ptr", "cstruct_ptr", "opaque_ptr"):
        return "ptr %s" % snake(detail)
    raise ValueError("no Ctypes representation for %s" % ctype)


def inline_fnptr(api, f, qualify=True):
    ret, params = f.fnptr
    return "static_funptr (%s)" % ctypes_function(api, ret, params, "callback", qualify=qualify)


def ctypes_function(api, ret, params, context, owner=None, qualify=True):
    arg_context = "callback_arg" if context == "callback" else "arg"
    args = [typ_expr(api, p.ctype, arg_context, owner, p.name, qualify) for p in params]
    if not args:
        args = ["void"]
    args.append("returning (%s)" % typ_expr(
        api, ret, "callback_return" if context == "callback" else "return", owner, qualify=qualify))
    return " @-> ".join(args)


def callable_type(api, ret, params, owner):
    args = [type_expr(api, p.ctype, "callback_arg", owner, p.name) for p in params] or ["unit"]
    return " -> ".join(args + [type_expr(api, ret, "callback_return", owner)])


def public_call(api, f, raw_text_option=False):
    """The public signature of f, and what its wrapper does.

    params   (name, OCaml type, label or None) in public order
    result   the OCaml result type (possibly a tuple)
    results  (name, read expression, type), the C return value first
    pre      lines that allocate the output cells
    call     the raw arguments, in C order
    wrapper  whether the public value needs a wrapper at all
    """
    data = SIZE_PAIRS.get(f.name)
    params, pre, call, results = [], [], [], []
    taken = set()
    text_option = (
        raw_text_option
        and classify(f.ret, api)[0] == "cstr"
        and not is_nullable_text(f.name, None, "return"))
    if classify(f.ret, api)[0] != "void":
        read = ("Raven_common.Helpers.text_of_opt result"
                if text_option else "result")
        results.append(("result", read, type_expr(api, f.ret, "return", f.name)))
    previous = None
    data_local = None
    for p in f.params:
        local = local_name(p.name)
        while local in taken:
            local += "_"
        taken.add(local)
        if data and previous == data and p.ctype == "size_t":
            if is_nullable_text(f.name, data, "arg"):
                call.append("(match %s with None -> 0 | Some text -> String.length text)" % data_local)
            else:
                call.append("(Unsigned.Size_t.of_int (String.length %s))" % data_local)
            previous = p.name
            continue
        if is_output(api, f, p):
            kind, detail = classify(p.ctype, api)
            cell = local + "_out"
            while cell in taken:
                cell += "_"
            taken.add(cell)
            if kind == "out":
                if detail[0] == "scalar":
                    typ = SCALAR_TYP[detail[1]]
                    init = {
                        "int": "0", "double": "0.0", "float": "0.0", "char": "'\\000'",
                        "uint32_t": "Unsigned.UInt32.of_int 0",
                        "uint64_t": "Unsigned.UInt64.of_int 0",
                        "size_t": "Unsigned.Size_t.of_int 0",
                        "uint8_t": "Unsigned.UInt8.of_int 0",
                    }[typ]
                    public = SCALAR_TYPE[detail[1]]
                else:
                    typ, init, public = "int", "0", "int"
                pre.append("let %s = allocate %s (%s) in" % (cell, typ, init))
                call.append(cell)
                results.append((p.name, "!@%s" % cell, public))
            elif kind == "cstr_out":
                pre.append("let %s = allocate (ptr char) (from_voidp char null) in" % cell)
                call.append(cell)
                read = ("(match !@%s with pointer when is_null pointer -> None"
                        " | pointer -> Some (Raven_common.Helpers.text pointer))" % cell)
                results.append((p.name, read, "string option"))
            else:
                typ = snake(detail)
                pre.append("let %s = Raven_common.Helpers.make_zeroed Raven_common.Types.%s in" % (cell, typ))
                call.append("(addr %s)" % cell)
                results.append((p.name, cell, "%s structure" % typ))
            previous = p.name
            continue
        params.append([local, type_expr(api, p.ctype, "arg", f.name, p.name), None])
        call.append(local)
        previous = p.name
        if data and p.name == data:
            data_local = local
    # Swapping two parameters of the same OCaml type is silent: every member of
    # such a run is labelled, so that the call says which is which.
    types = [p[1] for p in params]
    labels = {}
    index = 0
    while index < len(types):
        end = index
        while end + 1 < len(types) and types[end + 1] == types[index]:
            end += 1
        if end > index:
            for position in range(index, end + 1):
                labels[position] = params[position][0]
        index = end + 1
    for position, name in labels.items():
        params[position][2] = params[position][0]
    if not results:
        result = "unit"
    elif len(results) == 1:
        result = results[0][2]
    else:
        result = " * ".join(r[2] for r in results)
    return {
        "params": params,
        "result": result,
        "results": results,
        "pre": pre,
        "post": text_option,
        "call": call,
        "wrapper": bool(pre) or data is not None or bool(labels) or text_option,
    }
