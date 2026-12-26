"""OCaml: one functional API with a dynamic and a static implementation."""

import os
import re

from cparse import classify, doc_lines
import callback_inventory as callbacks
from bindgen_core import (
    HANDLE_METADATA, IDIOMATIC_HANDLES, CREATABLE_HANDLES,
    HANDLE_EPOCH_SHIFT, HANDLE_RID_MASK, HANDLE_EPOCH_MASK,
    validate_handle_metadata,
    WINDOW_RETURNS, WIDGET_RETURNS, RESOURCE_RETURNS,
    TARGET_PARAMS,
    HANDLE_PARAM_OVERRIDES, HANDLE_RETURN_OVERRIDES,
    is_resource_function, param_handle, return_handle,
    MODULES, grouped_functions, validate_handle_tables,
    OCAML_SCALAR_TYPES as SCALAR_TYPE,
    OCAML_SCALAR_CTYPES as SCALAR_TYP,
)
from bindgen_shared import (
    NULLABLE_CSTR_RETURNS, NULLABLE_CSTR_ARGS,
    validate_boolean_metadata,
    BITS_PARAMS, BITS_RETURNS, SIZE_PAIRS, OUT_STRUCTS,
    OPTION_RETURNS, RESULT_RETURNS, OPTION_PARAMS,
    IDIOMATIC_SKIP,
    BITS_DOMAINS, BITS_RETURN_DOMAINS, bits_domain, bits_return_domain,
    check_nullable_tables,
    quote, quote_ocaml_string, lower_first, local_name, snake, field_name,
    idiomatic_name, c_param, is_creator,
    is_output, type_expr, typ_expr, inline_fnptr, ctypes_function,
    callable_type, public_call,
)


# Static fast path. A function is generated as a direct C stub only when it is
# named here. The type checks below make a mismatch a generator failure rather
# than a C ABI accident.
DIRECT_GROUPS = {
    "core": ["Rget_version", "Raction_unbind", "Raction_fire"],
    "controls": [
        "Rlabel_get_text",
        "Rlabel_set_text",
        "Rslider_set_value",
        "Rslider_get_value",
    ],
    "window": ["Rwindow_get_title", "Rwindow_set_title"],
    "widget": ["Rwidget_create", "Rwidget_destroy", "Rwidget_find"],
}





# Notes added to the generated interface, for OCaml-specific contracts the C
# header does not state.
EXTRA_DOCS = {
    "Rfile_register_memory": [
        "From OCaml, pass [true]: Raven then copies the [unit ptr] buffer,",
        "where [false] keeps the pointer and reads it later, so the buffer",
        "would have to be static and is not guaranteed to outlive the call.",
    ],
    "Rmemory_free": [
        "The [char ptr] results ([rfile_read], [rclipboard_get_data],",
        "[rpdf_document_save_memory], [rdiff_unified], [rmermaid_view_to_svg]...)",
        "reach it through [Ctypes.to_voidp]. A text that may be NULL is a",
        "[string option] instead, and needs no free.",
    ],
    "Rxml_document_parse": [
        "In OCaml the error is always returned, so a text that cannot be parsed",
        "does not reach [Core.error_set_callback]: read the second component.",
    ],
    "Rwindow_create": [
        "`flags` combines the [Types.r_window_*] constants with [lor].",
    ],
    "Rwindow_get_modifiers": [
        "Compare with [land] and the [Types.r_mod_*] constants.",
    ],
    "Rtext_editor_get_search_flags": [
        "Compare with [land] and the [Types.r_search_*] constants.",
    ],
    "Rdiff_view_get_flags": [
        "Compare with [land] and the [Types.r_diff_*] constants.",
    ],
    "Rshader_get_flags": [
        "Compare with [land] and the [Types.r_shader_*] constants.",
    ],
    "Raction_bind": [
        "Not retained: the closure must stay reachable while the action is",
        "bound. [action_bind] keeps it for you.",
    ],
    "Raction_set_default_handler": [
        "Not retained: [action_set_default_handler] keeps it for you.",
    ],
    "Raction_bind_with_parameters": [
        "Not retained: [action_bind_with_parameters] keeps it for you.",
    ],
    "Rtimer_create": [
        "Not retained: use [timer_start], which keeps the closure for you.",
    ],
    "Rerror_set_callback": [
        "Not retained: use [error_set_callback], which keeps the closure for you.",
    ],
    "Rset_frame_callback": [
        "Not retained: keep the closure reachable, and wrap it in",
        "[Raven.Raw.Helpers.protect] so that an exception does not unwind into C.",
    ],
    "Rset_app_event_callback": [
        "Not retained: keep the closure reachable, and wrap it in",
        "[Raven.Raw.Helpers.protect] so that an exception does not unwind into C.",
    ],
    "Rset_device_reset_callback": [
        "Not retained: keep the closure reachable, and wrap it in",
        "[Raven.Raw.Helpers.protect] so that an exception does not unwind into C.",
    ],
    "Rwidget_set_context_menu": [
        "Pass [R_INVALID_ID] to remove the context menu.",
    ],
    "Rfont_set_fallback": [
        "Pass [R_INVALID_ID] to clear the fallback font.",
    ],
    "Rnode_graph_add_output": [
        "An output pin whose type is [None] links to any type.",
    ],
    "Rtree_view_set_drag_type": [
        "[None] disables dragging.",
    ],
}

# Notes for the idiomatic layer: its signatures use options where the raw layer
# takes a sentinel id.
IDIOMATIC_DOCS = {
    "Rwidget_set_context_menu": [
        "Pass [None] to remove the context menu.",
    ],
    "Rfont_set_fallback": [
        "Pass [None] to clear the fallback font.",
    ],
    "Rnode_graph_add_output": [
        "An output pin whose type is [None] links to any type.",
    ],
    "Rtree_view_set_drag_type": [
        "[None] disables dragging.",
    ],
}









# Callback inventory for the idiomatic OCaml layer. Every callback-taking C
# function is either typed by a handwritten/internal wrapper here, or
# explicitly raw-only with a rationale. Every callback/function-pointer field
# of a C structure is listed as raw-only.
OCAML_TYPED_ELSEWHERE = {
    'Raction_bind': 'Action.ml / common/core_helpers.ml action_bind',
    'Raction_bind_with_parameters': 'Action.ml / common/core_helpers.ml action_bind_with_parameters',
    'Raction_set_default_handler': 'Action.ml / common/core_helpers.ml set_default_handler',
    'Rbutton_set_clicked_callback': 'Events.ml Button.on_clicked',
    'Rcheckbox_set_changed_callback': 'Events.ml Checkbox.on_changed',
    'Rcustom_set_measure_callback': 'Painter.ml Custom.on_measure',
    'Rcustom_set_paint_callback': 'Painter.ml Custom.on_paint',
    'Rerror_set_callback': 'Error.ml / common/core_helpers.ml set_callback',
    'Rlist_view_set_selection_changed_callback': 'Events.ml List_view.on_selection_changed',
    'Rset_device_reset_callback': 'Events.ml Core.on_device_reset',
    'Rset_frame_callback': 'Events.ml Core.on_frame',
    'Rslider_set_changed_callback': 'Events.ml Slider.on_changed',
    'Rtab_view_set_changed_callback': 'Events.ml Tab_view.on_changed',
    'Rtask_post': 'Action.ml internal post_task (UiDispatcher equivalent)',
    'Rtext_input_set_changed_callback': 'Events.ml Text_input.on_changed',
    'Rtext_input_set_committed_callback': 'Events.ml Text_input.on_committed',
    'Rtimer_create': 'Core.ml / common/core_helpers.ml timer_start',
    'Rwindow_set_close_callback': 'Events.ml Window.on_close / Internal.ml default window close hook',
    'Rwindow_set_resize_callback': 'Events.ml Window.on_resize',
    'Rxml_set_reload_callback': 'Events.ml Xml.on_reload',
}

OCAML_RAW_ONLY = {
    'Rblock_editor_set_changed_callback': 'block editor callback; raw-only: no typed OCaml wrapper',
    'Rblock_editor_set_clicked_callback': 'block editor callback; raw-only: no typed OCaml wrapper',
    'Rblock_editor_set_context_callback': 'block editor callback; raw-only: no typed OCaml wrapper',
    'Rbreadcrumb_set_clicked_callback': 'widget/control event callback; raw-only: no typed OCaml wrapper',
    'Rcamera_take_photo': 'device async/one-shot callback; raw-only: no typed OCaml wrapper',
    'Rcarousel_set_page_changed_callback': 'widget/control event callback; raw-only: no typed OCaml wrapper',
    'Rchart_set_cell_clicked_callback': 'plot/chart callback; raw-only: no typed OCaml wrapper',
    'Rchart_set_slice_clicked_callback': 'plot/chart callback; raw-only: no typed OCaml wrapper',
    'Rcolor_picker_set_changed_callback': 'widget/control event callback; raw-only: no typed OCaml wrapper',
    'Rcombo_box_set_changed_callback': 'widget/control event callback; raw-only: no typed OCaml wrapper',
    'Rcombo_box_set_text_changed_callback': 'widget/control event callback; raw-only: no typed OCaml wrapper',
    'Rdate_picker_set_changed_callback': 'widget/control event callback; raw-only: no typed OCaml wrapper',
    'Rdialog_open': 'dialog/popup closed callback; raw-only: no typed OCaml wrapper',
    'Rdiff_view_set_line_clicked_callback': 'widget/control event callback; raw-only: no typed OCaml wrapper',
    'Rdock_area_set_changed_callback': 'dock area callback; raw-only: no typed OCaml wrapper',
    'Rdock_area_set_close_callback': 'dock area callback; raw-only: no typed OCaml wrapper',
    'Rdock_area_set_float_window': 'dock area callback; raw-only: no typed OCaml wrapper',
    'Rdrag_begin_external': 'external drag finished callback; raw-only: no typed OCaml wrapper',
    'Rexpander_set_changed_callback': 'widget/control event callback; raw-only: no typed OCaml wrapper',
    'Rfile_browser_set_accepted_callback': 'file browser callback; raw-only: no typed OCaml wrapper',
    'Rfile_browser_set_cancelled_callback': 'file browser callback; raw-only: no typed OCaml wrapper',
    'Rfile_browser_set_selection_changed_callback': 'file browser callback; raw-only: no typed OCaml wrapper',
    'Rfile_export_async': 'device async/one-shot callback; raw-only: no typed OCaml wrapper',
    'Rfile_open_async': 'device async/one-shot callback; raw-only: no typed OCaml wrapper',
    'Rfile_save_async': 'device async/one-shot callback; raw-only: no typed OCaml wrapper',
    'Rfile_select_folder_async': 'device async/one-shot callback; raw-only: no typed OCaml wrapper',
    'Rimage_set_finished_callback': 'widget/control event callback; raw-only: no typed OCaml wrapper',
    'Risland_set_changed_callback': 'widget/control event callback; raw-only: no typed OCaml wrapper',
    'Rlabel_set_link_callback': 'widget/control event callback; raw-only: no typed OCaml wrapper',
    'Rlist_view_set_activated_callback': 'list view callback; raw-only: no typed OCaml wrapper',
    'Rlist_view_set_item_color_callback': 'color output callback; raw-only: no typed OCaml wrapper',
    'Rlist_view_set_virtual_items': 'virtual data callback; raw-only: no typed OCaml wrapper',
    'Rlocale_set_changed_callback': 'global script/locale/XML callback; raw-only: no typed OCaml wrapper',
    'Rmap_view_set_marker_clicked_callback': 'map view callback; raw-only: no typed OCaml wrapper',
    'Rmap_view_set_tile_callback': 'map view callback; raw-only: no typed OCaml wrapper',
    'Rmap_view_set_tile_cancel_callback': 'map view callback; raw-only: no typed OCaml wrapper',
    'Rmap_view_set_view_changed_callback': 'map view callback; raw-only: no typed OCaml wrapper',
    'Rmenu_item_set_clicked_callback': 'widget/control event callback; raw-only: no typed OCaml wrapper',
    'Rnode_graph_set_activated_callback': 'node graph callback; raw-only: no typed OCaml wrapper',
    'Rnode_graph_set_canvas_activated_callback': 'node graph callback; raw-only: no typed OCaml wrapper',
    'Rnode_graph_set_connect_callback': 'node graph callback; raw-only: no typed OCaml wrapper',
    'Rnode_graph_set_context_callback': 'node graph callback; raw-only: no typed OCaml wrapper',
    'Rnode_graph_set_linked_callback': 'node graph callback; raw-only: no typed OCaml wrapper',
    'Rnode_graph_set_moved_callback': 'node graph callback; raw-only: no typed OCaml wrapper',
    'Rnode_graph_set_pin_clicked_callback': 'node graph callback; raw-only: no typed OCaml wrapper',
    'Rnode_graph_set_removed_callback': 'node graph callback; raw-only: no typed OCaml wrapper',
    'Rnode_graph_set_selection_callback': 'node graph callback; raw-only: no typed OCaml wrapper',
    'Rnode_graph_set_unlinked_callback': 'node graph callback; raw-only: no typed OCaml wrapper',
    'Rnode_graph_set_wire_dropped_callback': 'node graph callback; raw-only: no typed OCaml wrapper',
    'Rnotification_set_callback': 'notification callback; raw-only: no typed OCaml wrapper',
    'Rnotification_set_clicked_callback': 'notification callback; raw-only: no typed OCaml wrapper',
    'Rnotification_set_fallback': 'notification callback; raw-only: no typed OCaml wrapper',
    'Rpagination_set_changed_callback': 'widget/control event callback; raw-only: no typed OCaml wrapper',
    'Rparallel_for': 'global task/event callback; raw-only: no typed OCaml helper',
    'Rpdf_view_set_page_changed_callback': 'widget/control event callback; raw-only: no typed OCaml wrapper',
    'Rpermission_request': 'device async/one-shot callback; raw-only: no typed OCaml wrapper',
    'Rphoto_pick': 'device async/one-shot callback; raw-only: no typed OCaml wrapper',
    'Rplot_set_drag_line_callback': 'plot/chart callback; raw-only: no typed OCaml wrapper',
    'Rplot_set_series_toggled_callback': 'plot/chart callback; raw-only: no typed OCaml wrapper',
    'Rplot_set_view_changed_callback': 'plot/chart callback; raw-only: no typed OCaml wrapper',
    'Rpopup_open': 'dialog/popup closed callback; raw-only: no typed OCaml wrapper',
    'Rrating_set_changed_callback': 'widget/control event callback; raw-only: no typed OCaml wrapper',
    'Rscript_set_diagnostic_callback': 'global script/locale/XML callback; raw-only: no typed OCaml wrapper',
    'Rscript_set_log_callback': 'global script/locale/XML callback; raw-only: no typed OCaml wrapper',
    'Rset_app_event_callback': 'global task/event callback; raw-only: no typed OCaml helper',
    'Rshare_show': 'device async/one-shot callback; raw-only: no typed OCaml wrapper',
    'Rspin_box_set_changed_callback': 'widget/control event callback; raw-only: no typed OCaml wrapper',
    'Rsystem_web_view_run_javascript': 'run-javascript result callback; raw-only: no typed OCaml wrapper',
    'Rsystem_web_view_set_event_callback': 'web view message/event callback; raw-only: no typed OCaml wrapper',
    'Rsystem_web_view_set_message_callback': 'web view message/event callback; raw-only: no typed OCaml wrapper',
    'Rtab_view_set_close_callback': 'tab view callback; raw-only: no typed OCaml wrapper',
    'Rtable_set_activated_callback': 'table callback; raw-only: no typed OCaml wrapper',
    'Rtable_set_cell_color_callback': 'color output callback; raw-only: no typed OCaml wrapper',
    'Rtable_set_cell_edited_callback': 'table callback; raw-only: no typed OCaml wrapper',
    'Rtable_set_selection_changed_callback': 'table callback; raw-only: no typed OCaml wrapper',
    'Rtable_set_sort_callback': 'table callback; raw-only: no typed OCaml wrapper',
    'Rtable_set_virtual_rows': 'virtual data callback; raw-only: no typed OCaml wrapper',
    'Rtask_run_async': 'global task/event callback; raw-only: no typed OCaml helper',
    'Rtext_editor_set_changed_callback': 'text editor callback; raw-only: no typed OCaml wrapper',
    'Rtext_editor_set_completion_callback': 'text editor callback; raw-only: no typed OCaml wrapper',
    'Rtext_editor_set_hover_callback': 'text editor callback; raw-only: no typed OCaml wrapper',
    'Rtext_editor_set_zoom_callback': 'text editor callback; raw-only: no typed OCaml wrapper',
    'Rtile_view_set_activated_callback': 'tile view callback; raw-only: no typed OCaml wrapper',
    'Rtile_view_set_context_callback': 'tile view callback; raw-only: no typed OCaml wrapper',
    'Rtile_view_set_drag_data_callback': 'tile view callback; raw-only: no typed OCaml wrapper',
    'Rtile_view_set_drag_out_callback': 'tile view callback; raw-only: no typed OCaml wrapper',
    'Rtile_view_set_items': 'virtual data callback; raw-only: no typed OCaml wrapper',
    'Rtile_view_set_section_toggled_callback': 'tile view callback; raw-only: no typed OCaml wrapper',
    'Rtile_view_set_sections': 'virtual data callback; raw-only: no typed OCaml wrapper',
    'Rtile_view_set_selection_changed_callback': 'tile view callback; raw-only: no typed OCaml wrapper',
    'Rtime_picker_set_changed_callback': 'widget/control event callback; raw-only: no typed OCaml wrapper',
    'Rtimeline_set_activated_callback': 'timeline callback; raw-only: no typed OCaml wrapper',
    'Rtimeline_set_changed_callback': 'timeline callback; raw-only: no typed OCaml wrapper',
    'Rtimeline_set_removed_callback': 'timeline callback; raw-only: no typed OCaml wrapper',
    'Rtimeline_set_selection_callback': 'timeline callback; raw-only: no typed OCaml wrapper',
    'Rtimeline_set_time_callback': 'timeline callback; raw-only: no typed OCaml wrapper',
    'Rtoast_set_action_callback': 'widget/control event callback; raw-only: no typed OCaml wrapper',
    'Rtray_set_clicked_callback': 'widget/control event callback; raw-only: no typed OCaml wrapper',
    'Rtree_view_set_activated_callback': 'tree view callback; raw-only: no typed OCaml wrapper',
    'Rtree_view_set_context_callback': 'tree view callback; raw-only: no typed OCaml wrapper',
    'Rtree_view_set_selection_changed_callback': 'tree view callback; raw-only: no typed OCaml wrapper',
    'Rviewport_set_draw_callback': 'render-thread viewport draw callback; raw-only by design',
    'Rviewport_set_resize_callback': 'viewport resize callback; raw-only: no typed OCaml wrapper',
    'Rwidget_set_accessible_action': 'accessibility press callback; raw-only: no typed OCaml wrapper',
    'Rwidget_set_destroy_callback': 'widget-level event callback; raw-only: no typed OCaml wrapper',
    'Rwidget_set_drop_callback': 'widget-level event callback; raw-only: no typed OCaml wrapper',
    'Rwidget_set_event_callback': 'widget-level event callback; raw-only: no typed OCaml wrapper',
    'Rwidget_set_gesture_callback': 'widget-level event callback; raw-only: no typed OCaml wrapper',
    'Rwidget_set_pen_callback': 'widget-level event callback; raw-only: no typed OCaml wrapper',
    'Rwidget_set_touch_callback': 'widget-level event callback; raw-only: no typed OCaml wrapper',
    'Rwindow_set_back_callback': 'window navigation/input callback; raw-only: no typed OCaml wrapper',
    'Rwindow_set_drop_callback': 'window navigation/input callback; raw-only: no typed OCaml wrapper',
    'Rwindow_set_event_hook': 'window navigation/input callback; raw-only: no typed OCaml wrapper',
    'Rwindow_set_keyboard_callback': 'window navigation/input callback; raw-only: no typed OCaml wrapper',
    'Rxml_register_tag': 'global script/locale/XML callback; raw-only: no typed OCaml wrapper',
    'Rdate_picker_set_selection_callback': 'widget/control event callback; raw-only: no typed OCaml wrapper',
    'Rdevice_set_restored_callback': 'device restart callback; raw-only: no typed OCaml wrapper',
    'Rlottie_view_set_callback': 'widget/control event callback; raw-only: no typed OCaml wrapper',
    'Rmedia_player_set_event_callback': 'media player event callback; raw-only: no typed OCaml wrapper',
    'Rnode_graph_set_group_changed_callback': 'node graph callback; raw-only: no typed OCaml wrapper',
    'Rnode_graph_set_group_removed_callback': 'node graph callback; raw-only: no typed OCaml wrapper',
    'Rrich_text_editor_set_changed_callback': 'rich text editor callback; raw-only: no typed OCaml wrapper',
    'Rrich_text_editor_set_link_callback': 'rich text editor callback; raw-only: no typed OCaml wrapper',
    'Rrich_text_editor_set_selection_callback': 'rich text editor callback; raw-only: no typed OCaml wrapper',
    'Rtree_table_set_expanded_callback': 'tree table callback; raw-only: no typed OCaml wrapper',
    'Rtree_table_set_icon_callback': 'virtual tree table callback; raw-only: no typed OCaml wrapper',
    'Rtree_table_set_virtual': 'virtual tree table callbacks; raw-only: no typed OCaml wrapper',
    'Rvideo_view_set_fullscreen_callback': 'video view callback; raw-only: no typed OCaml wrapper',
}

OCAML_CALLBACK_FIELDS = {
    ("RAllocator", "alloc"):
        "raw unmanaged allocator function pointer in a raw structure; not exposed as a typed OCaml value",
    ("RAllocator", "realloc"):
        "raw unmanaged reallocator function pointer in a raw structure; not exposed as a typed OCaml value",
    ("RAllocator", "free"):
        "raw unmanaged deallocator function pointer in a raw structure; not exposed as a typed OCaml value",
    ("RHostPlatformDesc", "set_cursor"):
        "raw unmanaged host callback pointer in a raw structure; supplied by platform C code",
    ("RHostPlatformDesc", "clipboard_set"):
        "raw unmanaged host callback pointer in a raw structure; supplied by platform C code",
    ("RHostPlatformDesc", "clipboard_get"):
        "raw unmanaged host callback pointer in a raw structure; supplied by platform C code",
    ("RHostPlatformDesc", "wake"):
        "raw unmanaged host callback pointer in a raw structure; supplied by platform C code",
    ("RHostPlatformDesc", "permission_status"):
        "raw unmanaged host callback pointer in a raw structure; supplied by platform C code",
    ("RHostPlatformDesc", "permission_request"):
        "raw unmanaged host callback pointer in a raw structure; supplied by platform C code",
    ("RHostPlatformDesc", "service_request"):
        "raw unmanaged host callback pointer in a raw structure; supplied by platform C code",
    ("RHostPlatformDesc", "open_url"):
        "raw unmanaged host callback pointer in a raw structure; supplied by platform C code",
    ("RHostPlatformDesc", "haptic"):
        "raw unmanaged host callback pointer in a raw structure; supplied by platform C code",
    ("RHostPlatformDesc", "download"):
        "raw unmanaged host callback pointer in a raw structure; supplied by platform C code",
}


def wrapper_lines(api, f, raw, raw_text_option=False):
    """The OCaml wrapper that turns the raw binding into the public value."""
    call = public_call(api, f, raw_text_option)
    definition = " ".join(("~" + p[2]) if p[2] else p[0] for p in call["params"])
    if not call["params"]:
        definition = "()"
    head = "let " + lower_first(f.name) + ((" " + definition) if definition else "") + " ="
    lines = [head]
    for line in call["pre"]:
        lines.append("  " + line)
    arguments = " ".join(call["call"]) if f.params else "()"
    raw_call = "%s %s" % (raw, arguments)
    if not call["pre"] and not call["post"]:
        lines.append("  " + raw_call)
        return lines
    if classify(f.ret, api)[0] != "void":
        lines.append("  let result = %s in" % raw_call)
    else:
        lines.append("  %s;" % raw_call)
    values = [r[1] for r in call["results"]]
    lines.append("  " + ("(%s)" % ", ".join(values) if len(values) > 1 else values[0]))
    return lines


def doc_notes(api, f, call):
    """What the generated interface says about the OCaml shape of f."""
    lines = []
    if len(call["results"]) > 1:
        lines.append("Returns (%s)." % ", ".join(r[0] for r in call["results"]))
    if f.name in SIZE_PAIRS:
        lines.append("The length of [%s] is used." % SIZE_PAIRS[f.name])
    lines.extend(EXTRA_DOCS.get(f.name, []))
    return lines


def check_api_tables(api):
    """Fails when the OCaml tables name a parameter or a function that is not there."""
    validate_handle_tables(api)
    validate_boolean_metadata(api)
    uint32s = {(f.name, p.name) for f in api.functions for p in f.params
               if classify(p.ctype, api) == ("scalar", "uint32")}
    for entry in sorted(BITS_PARAMS - uint32s):
        raise ValueError("%s: in BITS_PARAMS, but there is no such Ruint parameter" % (entry,))
    returns = {f.name: f for f in api.functions}
    for name in sorted(BITS_RETURNS):
        if name not in returns:
            raise ValueError("%s: in BITS_RETURNS, but there is no such function" % name)
        if classify(returns[name].ret, api) != ("scalar", "uint32"):
            raise ValueError("%s: in BITS_RETURNS, but it does not return Ruint" % name)
    for function, data in sorted(SIZE_PAIRS.items()):
        if function not in returns:
            raise ValueError("%s: in SIZE_PAIRS, but there is no such function" % function)
        params = returns[function].params
        names = [p.name for p in params]
        if data not in names:
            raise ValueError("%s: in SIZE_PAIRS, but it has no %s parameter" % (function, data))
        position = names.index(data)
        if position + 1 >= len(params) or params[position + 1].ctype != "size_t":
            raise ValueError("%s(%s): in SIZE_PAIRS, but no size_t follows it"
                             % (function, data))
        if params[position].ctype not in ("const char*", "const void*"):
            raise ValueError("%s(%s): in SIZE_PAIRS, but it is not a text or a buffer"
                             % (function, data))
    for function, names in sorted(OUT_STRUCTS.items()):
        if function not in returns:
            raise ValueError("%s: in OUT_STRUCTS, but there is no such function" % function)
        for name in sorted(names):
            matches = [p for p in returns[function].params if p.name == name]
            if not matches or classify(matches[0].ctype, api)[0] != "struct_ptr":
                raise ValueError("%s(%s): in OUT_STRUCTS, but it is not a structure pointer"
                                 % (function, name))
    for name in sorted(EXTRA_DOCS):
        if name not in returns:
            raise ValueError("%s: in EXTRA_DOCS, but there is no such function" % name)
    for name in sorted(IDIOMATIC_DOCS):
        if name not in returns:
            raise ValueError("%s: in IDIOMATIC_DOCS, but there is no such function" % name)
    enums = {e.name: e for e in api.enums}
    for (function, parameter), enum in sorted(BITS_DOMAINS.items()):
        if function not in returns:
            raise ValueError("%s: in BITS_DOMAINS, but there is no such function" % function)
        if parameter not in [p.name for p in returns[function].params]:
            raise ValueError("%s(%s): in BITS_DOMAINS, but there is no such parameter"
                             % (function, parameter))
        if enum not in enums or not enums[enum].flags:
            raise ValueError("%s: in BITS_DOMAINS, but it is not a flags enum" % enum)
    for function, enum in sorted(BITS_RETURN_DOMAINS.items()):
        if function not in returns:
            raise ValueError("%s: in BITS_RETURN_DOMAINS, but there is no such function" % function)
        if enum not in enums or not enums[enum].flags:
            raise ValueError("%s: in BITS_RETURN_DOMAINS, but it is not a flags enum" % enum)
    rid_params = {(f.name, p.name) for f in api.functions for p in f.params if p.ctype == "Rid"}
    for function, parameter in sorted(OPTION_PARAMS):
        if (function, parameter) not in rid_params:
            raise ValueError("%s(%s): in OPTION_PARAMS, but it is not a Rid parameter"
                             % (function, parameter))
    rid_returns = {f.name for f in api.functions if f.ret == "Rid"}
    for name, table in (("OPTION_RETURNS", OPTION_RETURNS),
                        ("RESULT_RETURNS", RESULT_RETURNS)):
        for function in sorted(table):
            if function not in returns:
                raise ValueError("%s: in %s, but there is no such function" % (function, name))
            if function not in rid_returns:
                raise ValueError("%s: in %s, but it does not return Rid" % (function, name))





def ocaml_doc(out, doc, indent="", extra=None):
    lines = doc_lines(doc)
    if extra:
        lines = lines + [""] + list(extra) if lines else list(extra)
    if not lines:
        return
    lines = [line.replace("*)", "* )") for line in lines]
    if len(lines) == 1:
        out.append((indent + "(** " + lines[0] + " *)").rstrip())
        return
    out.append((indent + "(** " + lines[0]).rstrip())
    for line in lines[1:]:
        out.append((indent + "    " + line).rstrip())
    out.append(indent + "*)")






def emit_types(api):
    out = []
    w = out.append
    w("(* Generated from the C headers by tools/bindgen (Raven %s): do not edit. *)" % api.version)
    w("[@@@warning \"-32-50\"]")
    w("")
    w("open Ctypes")
    w("")
    w("type rid = Unsigned.uint32")
    w("and ruint = Unsigned.uint32")
    for e in api.enums:
        w("and %s = int" % snake(e.name))
    for name in api.opaque:
        w("and %s" % snake(name))
    for s in api.structs:
        w("and %s" % snake(s.name))
    w("")
    w("(* Raven calls callbacks from the thread that drives it, from its render")
    w("   thread and from worker threads: each callback type below takes the")
    w("   OCaml runtime lock and registers its thread, so an OCaml closure may")
    w("   be called from any of them. The binding retains the closures given to")
    w("   Core.action_bind, Core.action_bind_with_parameters,")
    w("   Core.action_set_default_handler, Core.timer_start and")
    w("   Core.error_set_callback; the value given to any other callback setter")
    w("   must be kept reachable by the caller while Raven may call it. An")
    w("   exception that escapes a raw callback unwinds into Raven's C frames:")
    w("   wrap its handler in Raven.Raw.Helpers.protect. *)")
    for c in api.callbacks:
        w("and %s = %s" % (snake(c.name), callable_type(api, c.ret, c.params, c.name)))
    w("")
    w("let rid : rid typ = uint32_t")
    w("let ruint : ruint typ = uint32_t")
    for e in api.enums:
        w("")
        w("let %s : %s typ = int" % (snake(e.name), snake(e.name)))
        for item, value, _doc in e.items:
            w("let %s : %s = %d" % (item.lower(), snake(e.name), value))
    for name in api.opaque:
        w("")
        w("let %s : %s structure typ = structure %s" % (snake(name), snake(name), quote(name)))
    for s in api.structs:
        w("")
        w("let %s : %s structure typ = structure %s" % (snake(s.name), snake(s.name), quote(s.name)))
        for f in s.fields:
            if f.ctype == "fnptr":
                t = inline_fnptr(api, f, qualify=False)
            else:
                t = typ_expr(api, f.ctype, "field")
            if f.array is not None:
                t = "array %d (%s)" % (f.array, t)
            w("let %s = field %s %s (%s)" % (field_name(s.name, f), snake(s.name), quote(f.name), t))
        w("let () = seal %s" % snake(s.name))
    for c in api.callbacks:
        w("")
        w("let %s : %s option typ =" % (snake(c.name), snake(c.name)))
        # Raven calls callbacks from the UI, the render and the worker threads:
        # each one takes the OCaml runtime lock and registers its thread.
        w("  Foreign.funptr_opt ~runtime_lock:true ~thread_registration:true (%s)"
          % ctypes_function(api, c.ret, c.params, "callback", c.name, qualify=False))
    for name, kind, value in api.defines:
        if kind == "str":
            w("")
            w("let %s = %s" % (name.lower(), quote_ocaml_string(value)))
        elif name == "R_INVALID_ID":
            w("")
            w("let r_invalid_id : rid = Unsigned.UInt32.max_int")
        else:
            w("")
            w("let %s = %d" % (name.lower(), value))
    return "\n".join(out)


HELPER_INTERFACES = {
    "Core": [
        "",
        "(** Binds a named action to an OCaml handler, kept alive until",
        "    [action_unbind] of that name. Raises [Invalid_argument] when the",
        "    name is empty or whitespace-only. UI thread. *)",
        "val action_bind : string -> (rid -> string -> unit) -> unit",
        "",
        "(** Removes an action previously bound with [action_bind]. UI thread. *)",
        "val action_unbind : string -> unit",
        "",
        "(** Installs the handler of the actions that have no bound function,",
        "    kept alive until it is replaced or cleared with [None]. UI thread. *)",
        "val action_set_default_handler : (rid -> string -> unit) option -> unit",
        "",
        "(** Binds an action with a parameter signature ([action_bind], for the",
        "    actions of scripts that take arguments). The handler is kept alive",
        "    until [action_unbind]. Raises [Invalid_argument] when the name is",
        "    empty or whitespace-only, or when Raven refuses the signature. UI",
        "    thread. *)",
        "val action_bind_with_parameters : string -> string -> (r_action_context structure ptr -> unit) -> unit",
        "",
        "(** Creates a timer whose handler is kept alive by the binding while",
        "    the timer may fire. A one-shot handler is released on the next",
        "    [timer_start], on [timer_stop] of that timer while it is not",
        "    running, or at shutdown. A running callback is never freed under",
        "    itself: if it stops or reschedules its timer, releasing its entry",
        "    is deferred to the next [timer_start] or shutdown, not done",
        "    immediately by a self [timer_stop]. Raises [Invalid_argument] when",
        "    [seconds] is negative or [NaN], or when Raven cannot create the",
        "    timer. UI thread. *)",
        "val timer_start : float -> repeating:bool -> (unit -> unit) -> rid",
        "",
        "(** Stops and removes a timer created with [timer_start]. UI thread. *)",
        "val timer_stop : rid -> unit",
        "",
        "(** Installs an error callback, kept alive by the binding until it is",
        "    replaced or cleared with [None]. The callback receives the code, the",
        "    severity and the detail of the error. *)",
        "val error_set_callback : (int -> int -> string -> unit) option -> unit",
        "",
        "(** Releases every closure the binding keeps for Raven (actions, timers,",
        "    the error callback). [Core.shutdown] calls it; call it yourself only",
        "    after Raven has stopped. *)",
        "val clear_callbacks : unit -> unit",
    ],
    "Xml": [
        "",
        "(** Creates a window from an XML string. *)",
        "val window_from_xml : string -> rid",
        "",
        "(** Creates a widget from an XML string. *)",
        "val widget_from_xml : string -> rid",
    ],
}


def emit_interface(api, module, functions):
    out = []
    w = out.append
    w("(* Generated from the C headers by tools/bindgen (Raven %s): do not edit. *)" % api.version)
    w("[@@@warning \"-33\"]")
    w("")
    w("open Ctypes")
    w("open Raven_common.Types")
    w("")
    for f in functions:
        call = public_call(api, f)
        ocaml_doc(out, f.doc, extra=doc_notes(api, f, call))
        params = [("%s:%s" % (p[2], p[1])) if p[2] else p[1] for p in call["params"]] or ["unit"]
        w("val %s : %s" % (lower_first(f.name), " -> ".join(params + [call["result"]])))
        w("")
    out.extend(HELPER_INTERFACES.get(module, []))
    return "\n".join(out).rstrip() + "\n"


def emit_dynamic_raw(api, file, functions):
    out = []
    w = out.append
    w("(* Generated from the C headers by tools/bindgen (Raven %s): do not edit. *)" % api.version)
    w("[@@@warning \"-33\"]")
    w("")
    w("open Ctypes")
    w("open Raven_common.Types")
    w("")
    w("(* The C calls, with the C shape: the public values below wrap them. *)")
    w("module Raw = struct")
    for f in functions:
        # Raven calls callbacks from other threads while this call runs (a
        # render or worker callback, an error callback, dialog frames): release
        # the OCaml runtime lock so that they can take it. Ctypes copies
        # string arguments under the lock before releasing it and copies the
        # returned borrowed text under the lock after reacquiring it; never
        # hold the lock across the C call itself.
        w("  let %s = Foreign.foreign ~from:Loader.library ~release_runtime_lock:true %s (%s)"
          % (lower_first(f.name), quote(f.name), ctypes_function(api, f.ret, f.params, "arg", f.name)))
    w("end")
    w("")
    w("include Raw")
    for f in functions:
        call = public_call(api, f, raw_text_option=True)
        if call["wrapper"]:
            w("")
            for line in wrapper_lines(
                    api, f, "Raw.%s" % lower_first(f.name), raw_text_option=True):
                w(line)
    return "\n".join(out)


def emit_dynamic_impl(file, module):
    out = []
    w = out.append
    w("(* Generated from the C headers by tools/bindgen: do not edit. *)")
    w("")
    w("include Raven_dynamic_raw_%s" % file)
    if module in HELPER_INTERFACES:
        w("include Raven_common.%s_helpers.Make (Raven_dynamic_raw_%s.Raw)" % (module, file))
    return "\n".join(out)


STATIC_CHUNK = 16


def emit_static_desc(api, file, functions):
    out = []
    w = out.append
    w("(* Generated from the C headers by tools/bindgen (Raven %s): do not edit. *)" % api.version)
    w("[@@@warning \"-33\"]")
    w("")
    w("open Ctypes")
    w("open Raven_common.Types")
    w("")
    # One functor containing all functions of a header makes the OCaml compiler
    # emit a multi-megabyte frame table for the huge live-variable set.
    # Chunking keeps each frame small. Sixteen was the measured minimum on
    # OCaml 5.4/x86-64: one function per functor adds enough module overhead to
    # make the executable larger again.
    chunks = [functions[i:i + STATIC_CHUNK]
              for i in range(0, len(functions), STATIC_CHUNK)]
    for number, chunk in enumerate(chunks, 1):
        w("module Chunk%d (F : Ctypes.FOREIGN) = struct" % number)
        w("  open F")
        for f in chunk:
            w("  let %s = foreign %s (%s)"
              % (lower_first(f.name), quote(f.name), ctypes_function(api, f.ret, f.params, "arg", f.name)))
        w("end")
        w("")
    w("module Functions (F : Ctypes.FOREIGN) = struct")
    for number in range(1, len(chunks) + 1):
        w("  module Part%d = Chunk%d(F)" % (number, number))
        w("  include Part%d" % number)
    w("end")
    return "\n".join(out)


def is_direct(file, name):
    """Whether a function uses the direct static C stub path."""
    return file in DIRECT_GROUPS and name in DIRECT_GROUPS[file]


def direct_functions(api, file):
    names = DIRECT_GROUPS[file]
    by_name = {f.name: f for f in api.functions}
    functions = [by_name[name] for name in names]
    for f in functions:
        # The direct stubs copy texts with caml_copy_string and read them as
        # NUL-terminated C strings: a text that may be NULL needs the Ctypes
        # path, which turns NULL into an option.
        if f.name in NULLABLE_CSTR_RETURNS:
            raise ValueError("%s: in DIRECT_GROUPS, but its text may be NULL" % f.name)
        for p in f.params:
            if (f.name, p.name) in NULLABLE_CSTR_ARGS:
                raise ValueError("%s(%s): in DIRECT_GROUPS, but its text may be NULL" % (f.name, p.name))
        # The direct stubs are hand-written C with the exact C signature: a
        # label, an output cell or a computed length needs the Ctypes wrapper.
        if public_call(api, f)["wrapper"]:
            raise ValueError("%s: in DIRECT_GROUPS, but its public signature needs a wrapper" % f.name)
        ret_kind, ret_detail = classify(f.ret, api)
        if not (ret_kind in ("void", "cstr", "enum")
                or (ret_kind == "scalar"
                    and ret_detail in ("id", "int", "float"))):
            raise ValueError("%s: in DIRECT_GROUPS, but unsupported return type %s"
                             % (f.name, f.ret))
        text_params = 0
        for p in f.params:
            kind, detail = classify(p.ctype, api)
            if kind == "cstr":
                text_params += 1
                if text_params > 1:
                    raise ValueError("%s: in DIRECT_GROUPS, but has more than one text parameter"
                                     % f.name)
            elif kind == "enum" or (kind == "scalar" and detail in ("id", "int", "float")):
                pass
            elif kind == "callback":
                raise ValueError("%s(%s): in DIRECT_GROUPS, but callbacks are not supported"
                                 % (f.name, p.name))
            elif is_output(api, f, p):
                raise ValueError("%s(%s): in DIRECT_GROUPS, but output parameters are not supported"
                                 % (f.name, p.name))
            else:
                raise ValueError("%s(%s): in DIRECT_GROUPS, but unsupported C type %s"
                                 % (f.name, p.name, p.ctype))
    return functions


def direct_text_param(api, f):
    """The function's single non-null text parameter, if it has one."""
    texts = [p for p in f.params if classify(p.ctype, api)[0] == "cstr"]
    if len(texts) > 1:
        raise ValueError("%s: direct stub has more than one text parameter" % f.name)
    return texts[0] if texts else None


def direct_c_symbol(file, name):
    return "caml_raven_direct_%s__%s" % (file, lower_first(name))


def caml_param(names):
    if not names:
        return "CAMLparam1(unit)"
    return "CAMLparam%d(%s)" % (len(names), ", ".join(names))


def emit_direct_ml(api, file, functions):
    out = []
    w = out.append
    w("(* Generated by tools/bindgen: do not edit. *)")
    w("")
    if any(classify(f.ret, api) == ("scalar", "id")
           or any(classify(p.ctype, api) == ("scalar", "id") for p in f.params)
           for f in functions):
        w("open Raven_common.Types")
        w("")
    for f in functions:
        name = lower_first(f.name)
        result = type_expr(api, f.ret, "return", f.name)
        params = [type_expr(api, p.ctype, "arg", f.name, p.name)
                  for p in f.params]
        args = params or ["unit"]
        w("external %s : %s" % (name, " -> ".join(args + [result])))
        w("  = %s" % quote(direct_c_symbol(file, f.name)))
        w("")
    return "\n".join(out).rstrip() + "\n"


C_KEYWORDS = set("""auto break case char const continue default do double else
enum extern float for goto if inline int long register restrict return short
signed sizeof static struct switch typedef union unsigned void volatile while
_Bool _Complex _Imaginary""".split())


def direct_c_param_names(f):
    """Parameter names for a direct C stub: local_name, avoiding C keywords
    and the C identifiers and locals the stub itself declares."""
    forbidden = C_KEYWORDS | {"value", "result"}
    used = set()
    names = []
    for p in f.params:
        name = local_name(p.name)
        # The stub declares <name>_value for every parameter, so a parameter
        # name may not itself end with _value; value/result are fixed names.
        while name in forbidden or name in used or name.endswith("_value"):
            name += "_"
        used.add(name)
        names.append(name)
    return names


def direct_c_input(api, f, p, param):
    """The C read line and C call argument for one direct parameter."""
    kind, detail = classify(p.ctype, api)
    local = param + "_value"
    if kind == "cstr":
        # Copy the OCaml string while the runtime lock is held, before the
        # stub releases it for the C call; one call site replaces the old
        # copy/set/free trio of crossings.
        return ("size_t %s_length = caml_string_length(%s);\n"
                "char *%s = caml_stat_alloc(%s_length + 1);\n"
                "memcpy(%s, String_val(%s), %s_length);\n"
                "%s[%s_length] = '\\0';"
                % (local, param, local, local, local, param, local, local, local),
                local)
    if kind == "scalar":
        if detail == "id":
            return "uint32_t %s = Uint32_val(%s);" % (local, param), local
        if detail == "int":
            if type_expr(api, p.ctype, "arg", f.name, p.name) == "bool":
                return "int %s = Bool_val(%s);" % (local, param), local
            return "int %s = Long_val(%s);" % (local, param), local
        if detail == "float":
            return ("double %s = Double_val(%s);" % (local, param),
                    "(float)%s" % local)
    if kind == "enum":
        return ("int %s = Long_val(%s);" % (local, param),
                "(%s)%s" % (detail, local))
    raise ValueError("%s(%s): no direct C input conversion" % (f.name, p.name))


def direct_c_result(api, f):
    """The C result declaration (or None) and OCaml return lines."""
    kind, detail = classify(f.ret, api)
    if kind == "void":
        return None, ["CAMLreturn(Val_unit);"]
    if kind == "cstr":
        return ("const char* result;",
                ['if (!result) result = "";',
                 "CAMLreturn(caml_copy_string(result));"])
    if kind == "scalar":
        if detail == "id":
            return ("uint32_t result;",
                    ["CAMLreturn(integers_copy_uint32(result));"])
        if detail == "int":
            if type_expr(api, f.ret, "return", f.name) == "bool":
                return "int result;", ["CAMLreturn(Val_bool(result != 0));"]
            return "int result;", ["CAMLreturn(Val_long(result));"]
        if detail == "float":
            return ("float result;",
                    ["CAMLreturn(caml_copy_double(result));"])
    if kind == "enum":
        return "%s result;" % detail, ["CAMLreturn(Val_long(result));"]
    raise ValueError("%s: no direct C return conversion" % f.name)


def emit_direct_c(api, file, functions):
    out = []
    w = out.append
    w("/* Generated by tools/bindgen: do not edit. */")
    w("#include <Raven.h>")
    w("#include <caml/mlvalues.h>")
    w("#include <caml/memory.h>")
    w("#include <caml/alloc.h>")
    w("#include <caml/threads.h>")
    w("#include <stdint.h>")
    w("#include <string.h>")
    w("#include \"ocaml_integers.h\"")
    w("")
    # Raven reports some errors by calling the error callback, and calls
    # callbacks of its own: the runtime lock is released around the C call, so
    # that the callback can take it without a deadlock. Every OCaml value is
    # read before the blocking section, and no OCaml value is made in it. A
    # string that Raven may keep is copied with caml_stat_alloc first.
    for f in functions:
        symbol = direct_c_symbol(file, f.name)
        param_names = direct_c_param_names(f)
        if param_names:
            w("CAMLprim value %s(%s)"
              % (symbol, ", ".join("value " + n for n in param_names)))
        else:
            w("CAMLprim value %s(value unit)" % symbol)
        w("{")
        w("  %s;" % caml_param(param_names))
        args = []
        text_locals = []
        for p, param in zip(f.params, param_names):
            read, arg = direct_c_input(api, f, p, param)
            for read_line in read.split("\n"):
                w("  " + read_line)
            args.append(arg)
            if classify(p.ctype, api)[0] == "cstr":
                text_locals.append(arg)
        result_decl, result_lines = direct_c_result(api, f)
        if result_decl:
            w("  " + result_decl)
        call = "%s(%s)" % (f.name, ", ".join(args))
        # Release the OCaml runtime lock across the C call so error, frame and
        # other callbacks can acquire it. Input texts were copied above while
        # the lock was held; the borrowed result is copied by result_lines
        # after the lock is reacquired.
        w("  caml_enter_blocking_section();")
        if result_decl:
            w("  result = %s;" % call)
        else:
            w("  %s;" % call)
        w("  caml_leave_blocking_section();")
        for local in text_locals:
            w("  caml_stat_free(%s);" % local)
        for line in result_lines:
            w("  " + line)
        w("}")
        w("")
    return "\n".join(out).rstrip() + "\n"


def emit_static_impl(api, file, module, functions):
    out = []
    w = out.append
    w("(* Generated from the C headers by tools/bindgen: do not edit. *)")
    w("")
    if any(public_call(api, f)["pre"] for f in functions):
        w("open Ctypes")
        w("")
    w("module Raw = struct")
    w("  module Impl = Raven_static_desc.Raven_static_%s_desc.Functions (Raven_static_%s_bindings)" % (file, file))
    if file in DIRECT_GROUPS:
        w("")
        w("  module Implementation = struct")
        w("    include Impl")
        w("    include Raven_static_%s_direct" % file)
        w("  end")
        w("  include Implementation")
    else:
        w("  include Impl")
    w("end")
    w("")
    w("include Raw")
    if module in HELPER_INTERFACES:
        w("include Raven_common.%s_helpers.Make (Raw)" % module)
    for f in functions:
        text_option = not is_direct(file, f.name)
        call = public_call(api, f, raw_text_option=text_option)
        if call["wrapper"]:
            w("")
            for line in wrapper_lines(
                    api, f, "Raw.%s" % lower_first(f.name),
                    raw_text_option=text_option):
                w(line)
    return "\n".join(out)


def static_cast_macros(api):
    """C macros casting generated Cstubs args to the header's pointer types.

    Cstubs describes callbacks and C strings with its own generic function
    pointer and char pointer types, so a direct call from generated C into a
    function taking e.g. RDeviceCallback or const char** would otherwise be
    compiled with -Wno-incompatible-pointer-types. These macros cast the
    pointer-like arguments at the call site instead; the layout assertions in
    layout_check.ml verify the structure views separately.
    """
    lines = ["/* Cast generic Cstubs pointer arguments to the header types. */"]
    for f in api.functions:
        if not f.params:
            continue
        casts = []
        has_cast = False
        for p in f.params:
            kind, _ = classify(p.ctype, api)
            if "*" in p.ctype or kind == "callback":
                casts.append(p.ctype)
                has_cast = True
            else:
                casts.append(None)
        if not has_cast:
            continue
        args = ", ".join("a%d" % i for i in range(len(f.params)))
        call_args = ", ".join(
            "(%s)(a%d)" % (casts[i], i) if casts[i] is not None else "a%d" % i
            for i in range(len(f.params)))
        lines.append("#define %s(%s) (%s)(%s)" % (f.name, args, f.name, call_args))
    return "\n".join(lines) + "\n"


def emit_stub_generator(api):
    out = []
    w = out.append
    w("(* Generated by tools/bindgen: do not edit. *)")
    w("")
    w("let cast_macros = %s" % quote(static_cast_macros(api)))
    w("")
    w("let groups : (string * (module Cstubs.BINDINGS)) list = [")
    for _header, file, _module in MODULES:
        w("  (%s, (module Raven_static_desc.Raven_static_%s_desc.Functions));" % (quote(file), file))
    w("]")
    w("")
    w("let write_one (name, (module Bindings : Cstubs.BINDINGS)) =")
    w("  let prefix = \"raven_static_\" ^ name ^ \"_\" in")
    w("  let c = open_out (prefix ^ \"stubs.c\") in")
    w("  let header_format = Format.formatter_of_out_channel c in")
    w("  Format.fprintf header_format \"#include <Raven.h>@\\n\";")
    w("  Format.pp_print_flush header_format ();")
    w("  output_string c cast_macros;")
    w("  let c_format = Format.formatter_of_out_channel c in")
    # Raven calls callbacks from its render and worker threads: the stubs
    # release the OCaml runtime lock around every call.
    w("  Cstubs.write_c c_format ~prefix ~concurrency:Cstubs.unlocked (module Bindings);")
    w("  Format.pp_print_flush c_format ();")
    w("  close_out c;")
    w("  let ml = open_out (prefix ^ \"bindings.ml\") in")
    w("  let ml_format = Format.formatter_of_out_channel ml in")
    w("  Cstubs.write_ml ml_format ~prefix ~concurrency:Cstubs.unlocked (module Bindings);")
    w("  Format.pp_print_flush ml_format ();")
    w("  close_out ml")
    w("")
    w("let () = List.iter write_one groups")
    return "\n".join(out)

# Modules whose idiomatic surface has hand-written values in
# src/api/<module>.ml, beyond the generated wrappers.
HANDWRITTEN_MODULES = {
    "core", "window", "widget", "xml", "testing",
    "resources", "shader", "shell", "controls",
}


def capitalized(file):
    return file[0].upper() + file[1:]


# The C type of a bitmask parameter is Ruint, so the C header alone does not
# say which flag set it belongs to. These are the documented ones: the
# idiomatic wrapper takes the typed bitmask module of Types.

def emit_raw_module(api):
    out = []
    w = out.append
    w("(* The raw C API: every public C function under its C name. *)")
    w("(* Generated from the C headers by tools/bindgen (Raven %s): do not edit. *)" % api.version)
    w("")
    for _header, file, module in MODULES:
        w("module %s = Raw_%s" % (module, file))
    w("")
    w("(* The typed handles of the idiomatic API and the raw ids: these are")
    w("   the way from one world to the other. [*_of_rid] stamps the current")
    w("   session epoch; [*_to_rid] decodes a current handle and gives")
    w("   [r_invalid_id] for a stale one instead of resurrecting it. *)")
    w("module Handle = struct")
    for handle, _data in handle_items():
        w("  let %s_to_rid = Internal.%s_to_rid" % (handle, handle))
        w("  let %s_of_rid = Internal.%s_of_rid" % (handle, handle))
    w("")
    w("  let target_to_rid = function")
    w("    | Types.Window_target window -> window_to_rid window")
    w("    | Types.Widget_target widget -> widget_to_rid widget")
    w("end")
    w("")
    w("(* Ctypes helpers: texts, function pointers, structure allocation. *)")
    w("module Helpers = Raven_common.Helpers")
    w("")
    w("(* The Ctypes types, constants and structure descriptions of the C API. *)")
    w("module Types = Raven_common.Types")
    return "\n".join(out)


# ---------------------------------------------------------------------------
# The idiomatic layer: handles, typed enums and the application surface.
# ---------------------------------------------------------------------------

# Generated wrappers whose body is hand-specified because the operation is
# transactional: destroy/clear/content/owner/add-child mutate native state and
# only invalidate the handles the native call actually removed. Internal owns
# the UI-thread guard, snapshot, success check and pruning so every target
# wrapper follows one lifecycle contract. Each entry is a list of OCaml body
# lines (rendered after the generated handle-validity guards).
WRAPPER_BODIES = {
    "Rwidget_destroy": ["Internal.destroy_widget widget"],
    "Rtree_item_destroy": ["Internal.destroy_tree_item item"],
    "Rwindow_destroy": ["Internal.destroy_window window"],
    "Rwindow_close": ["Internal.close_window window"],
    "Rwidget_clear_children": ["Internal.clear_widget_children parent"],
    "Rwindow_set_content": ["Internal.set_window_content ~window ~widget"],
    "Rtree_view_clear_items": ["Internal.clear_tree_view_items tree_view"],
    "Rdialog_close": ["Internal.dialog_close widget result"],
    "Rpopup_close": ["Internal.popup_close widget result"],
    "Rwindow_close_popups": ["Internal.close_window_popups window"],
    "Rdock_area_close_panel": [
        "Internal.dock_area_close_panel ~area ~panel",
    ],
    "Rfont_destroy": ["Internal.destroy_font font"],
    "Rtexture_destroy": ["Internal.destroy_texture texture"],
    "Rshader_destroy": ["Internal.destroy_shader shader"],
    "Rtray_destroy": ["Internal.destroy_tray tray"],
    "Rpdf_document_delete": ["Internal.destroy_pdf_document document"],
    "Rmedia_player_destroy": ["Internal.destroy_media_player player"],
    "Rxml_document_destroy": ["Internal.destroy_document document"],
    "Rwindow_set_owner": ["Internal.set_window_owner ~window ~owner"],
    "Rwindow_set_island": ["Internal.set_window_island ~window ~widget"],
    "Rwidget_add_child": [
        'Internal.require_ui_thread "Rwidget_add_child";',
        "let stale = Internal.collect_replaced_children (Internal.widget_raw_rid parent) (Internal.widget_raw_rid child) in",
        "let popups = Internal.snapshot_popups_of_widget parent @ Internal.snapshot_popups_of_widget child in",
        "Internal.clear_last_error ();",
        "let rid = Raw_widget.rwidget_add_child ~parent:(Internal.widget_raw_rid parent) ~child:(Internal.widget_raw_rid child) in",
        'let result = Internal.add_child_result "Rwidget_add_child" rid in',
        "Internal.prune_destroyed_widgets stale;",
        "Internal.finish_popup_snapshots popups;",
        "result",
    ],
    "Rwidget_insert_child": [
        'Internal.require_ui_thread "Rwidget_insert_child";',
        "let stale = Internal.collect_replaced_children (Internal.widget_raw_rid parent) (Internal.widget_raw_rid child) in",
        "let popups = Internal.snapshot_popups_of_widget parent @ Internal.snapshot_popups_of_widget child in",
        "Internal.clear_last_error ();",
        "let rid = Raw_widget.rwidget_insert_child ~parent:(Internal.widget_raw_rid parent) ~child:(Internal.widget_raw_rid child) (index) in",
        'let result = Internal.add_child_result "Rwidget_insert_child" rid in',
        "Internal.prune_destroyed_widgets stale;",
        "Internal.finish_popup_snapshots popups;",
        "result",
    ],
}

# Typed wrappers whose native callee can close popups (directly or through
# callbacks/event dispatch) without going through the handwritten lifecycle
# wrappers. Each value is an OCaml expression evaluated after the handle
# guards and before the native call to snapshot the affected popup roots;
# [render_idiomatic] wraps the call and finishes the snapshot afterwards.
POPUP_SNAPSHOT_CALLS = {
    # Global calls that may close popups in every known window.
    "Rset_ui_scale": "Internal.snapshot_known_popups ()",
    "Rinject_app_event": "Internal.snapshot_known_popups ()",
    # Dialogs that pump frames or close existing popups before opening.
    "Rdialog_run": "Internal.snapshot_known_popups_with_window window",
    "Rmessage_box": "Internal.snapshot_known_popups_with_window_opt window",
    # Menus, combo boxes, date pickers and editors that close internal popups.
    "Rmenu_open": "Internal.snapshot_popups_of_window window",
    "Rmenu_bar_set_native": "Internal.snapshot_popups_of_widget menu_bar",
    "Rcombo_box_clear_items": "Internal.snapshot_popups_of_widget combo_box",
    "Rcombo_box_set_open": "Internal.snapshot_popups_of_widget combo_box",
    "Rcombo_box_set_editable": "Internal.snapshot_popups_of_widget combo_box",
    "Rcombo_box_set_searchable": "Internal.snapshot_popups_of_widget combo_box",
    "Rdate_picker_set_open": "Internal.snapshot_popups_of_widget date_picker",
    "Rtext_editor_set_text": "Internal.snapshot_popups_of_widget editor",
    "Rtext_editor_insert_text": "Internal.snapshot_popups_of_widget editor",
    "Rtext_editor_set_cursor": "Internal.snapshot_popups_of_widget editor",
    "Rtext_editor_select": "Internal.snapshot_popups_of_widget editor",
    "Rtext_editor_select_all": "Internal.snapshot_popups_of_widget editor",
    "Rtext_editor_add_cursor": "Internal.snapshot_popups_of_widget editor",
    "Rtext_editor_add_selection": "Internal.snapshot_popups_of_widget editor",
    "Rtext_editor_clear_cursors": "Internal.snapshot_popups_of_widget editor",
    "Rtext_editor_add_next_occurrence":
        "Internal.snapshot_popups_of_widget editor",
    "Rtext_editor_select_all_occurrences":
        "Internal.snapshot_popups_of_widget editor",
    "Rtext_editor_fold": "Internal.snapshot_popups_of_widget editor",
    "Rtext_editor_unfold": "Internal.snapshot_popups_of_widget editor",
    "Rtext_editor_fold_all": "Internal.snapshot_popups_of_widget editor",
    "Rtext_editor_unfold_all": "Internal.snapshot_popups_of_widget editor",
    "Rtext_editor_undo": "Internal.snapshot_popups_of_widget editor",
    "Rtext_editor_redo": "Internal.snapshot_popups_of_widget editor",
    "Rtext_editor_set_language": "Internal.snapshot_popups_of_widget editor",
    "Rtext_editor_set_syntax": "Internal.snapshot_popups_of_widget editor",
    "Rtext_editor_set_zoom": "Internal.snapshot_popups_of_widget editor",
    "Rtext_editor_set_markdown": "Internal.snapshot_popups_of_widget editor",
    "Rtext_editor_set_completion": "Internal.snapshot_popups_of_widget editor",
    "Rtext_editor_show_completions":
        "Internal.snapshot_popups_of_widget editor",
    "Rtext_editor_add_completion": "Internal.snapshot_popups_of_widget editor",
    "Rtext_editor_add_completion_insert":
        "Internal.snapshot_popups_of_widget editor",
    "Rtext_editor_set_completion_words":
        "Internal.snapshot_popups_of_widget editor",
    "Rtext_editor_set_search": "Internal.snapshot_popups_of_widget editor",
    "Rtext_editor_find_next": "Internal.snapshot_popups_of_widget editor",
    "Rtext_editor_find_previous": "Internal.snapshot_popups_of_widget editor",
    "Rtext_editor_select_match": "Internal.snapshot_popups_of_widget editor",
    "Rtext_editor_replace": "Internal.snapshot_popups_of_widget editor",
    "Rtext_editor_replace_all": "Internal.snapshot_popups_of_widget editor",
    "Rtext_editor_show_find": "Internal.snapshot_popups_of_widget editor",
    "Rtext_editor_hide_find": "Internal.snapshot_popups_of_widget editor",
    # Window-level calls that close popups directly.
    "Rwindow_set_picture_in_picture":
        "Internal.snapshot_popups_of_window window",
    "Rwindow_set_size": "Internal.snapshot_popups_of_window window",
    # Event injection wrappers dispatch callbacks synchronously in C.
    "Rwindow_inject_mouse_move": "Internal.snapshot_popups_of_window window",
    "Rwindow_inject_mouse_button": "Internal.snapshot_popups_of_window window",
    "Rwindow_inject_mouse_wheel": "Internal.snapshot_popups_of_window window",
    "Rwindow_inject_key": "Internal.snapshot_popups_of_window window",
    "Rwindow_inject_text": "Internal.snapshot_popups_of_window window",
    "Rwindow_inject_composition": "Internal.snapshot_popups_of_window window",
    "Rwindow_inject_drag": "Internal.snapshot_popups_of_window window",
    "Rwindow_inject_drag_end": "Internal.snapshot_popups_of_window window",
    "Rwindow_inject_back": "Internal.snapshot_popups_of_window window",
    "Rhost_inject_mouse_move": "Internal.snapshot_popups_of_window window",
    "Rhost_inject_mouse_button": "Internal.snapshot_popups_of_window window",
    "Rhost_inject_mouse_wheel": "Internal.snapshot_popups_of_window window",
    "Rhost_inject_mouse_leave": "Internal.snapshot_popups_of_window window",
    "Rhost_inject_key": "Internal.snapshot_popups_of_window window",
    "Rhost_inject_text": "Internal.snapshot_popups_of_window window",
    "Rhost_inject_composition": "Internal.snapshot_popups_of_window window",
    "Rhost_inject_focus": "Internal.snapshot_popups_of_window window",
    "Rhost_inject_close": "Internal.snapshot_popups_of_window window",
    "Rwindow_inject_touch": "Internal.snapshot_popups_of_window window",
    "Rwindow_inject_pen": "Internal.snapshot_popups_of_window window",
    "Rwindow_inject_trackpad_gesture":
        "Internal.snapshot_popups_of_window window",
    "Rwindow_inject_trackpad_scroll":
        "Internal.snapshot_popups_of_window window",
    "Rwindow_inject_trackpad_scroll_end":
        "Internal.snapshot_popups_of_window window",
    # Typed test helpers that dispatch clicks, keys, drags or pump frames.
    "Rtest_click": "Internal.snapshot_popups_of_widget widget",
    "Rtest_double_click": "Internal.snapshot_popups_of_widget widget",
    "Rtest_right_click": "Internal.snapshot_popups_of_widget widget",
    "Rtest_click_at": "Internal.snapshot_popups_of_target target",
    "Rtest_hover": "Internal.snapshot_popups_of_widget widget",
    "Rtest_hover_at": "Internal.snapshot_popups_of_target target",
    "Rtest_drag": "Internal.snapshot_popups_of_widget widget",
    "Rtest_drag_to":
        "Internal.snapshot_popups_of_widget from @ Internal.snapshot_popups_of_widget to_",
    "Rtest_scroll": "Internal.snapshot_popups_of_widget widget",
    "Rtest_key": "Internal.snapshot_popups_of_target target",
    "Rtest_type_text": "Internal.snapshot_popups_of_target target",
    "Rtest_tap": "Internal.snapshot_popups_of_widget widget",
    "Rtest_swipe": "Internal.snapshot_popups_of_widget widget",
    "Rtest_pump": "Internal.snapshot_known_popups ()",
    "Rtest_settle": "Internal.snapshot_known_popups ()",
    "Rtest_run_script": "Internal.snapshot_known_popups ()",
}






def enum_module(name):
    """RWidgetType -> Widget_type, RHAlign -> H_align."""
    value = snake(name)
    if value.startswith("r_"):
        value = value[2:]
    return value[0].upper() + value[1:]


def enum_items(enum):
    """[(item name, value)] with the names a variant table uses."""
    names = []
    for item, value, _doc in enum.items:
        names.append((item, value))
    return names


def enum_common_prefix(enum):
    stripped = [item[2:] if item.startswith("R_") else item for item, _ in enum_items(enum)]
    if len(stripped) < 2:
        return ""
    prefix = os.path.commonprefix(stripped)
    cut = prefix.rfind("_")
    return prefix[:cut + 1] if cut >= 0 else ""


def enum_variant(enum, item):
    base = item[2:] if item.startswith("R_") else item
    prefix = enum_common_prefix(enum)
    if prefix and base.startswith(prefix):
        base = base[len(prefix):]
    base = base.lower()
    if not base:
        base = "value"
    if base[0].isdigit():
        base = "value_" + base
    name = base[0].upper() + base[1:]
    if name == "Unknown":
        name = "Unknown_"
    return name


def validate_enum_mappings(api):
    """Reject C enums that the idiomatic OCaml mapping cannot represent.

    [of_int] pattern-matches enum values and [to_int] matches variant names,
    so two items sharing a value or a generated variant make the mapping
    ambiguous (and the compiler rejects the duplicate cases). Fail generation
    instead of emitting code that cannot round-trip.
    """
    for enum in api.enums:
        seen_values = {}
        seen_variants = {}
        for item, value, _doc in enum.items:
            if value in seen_values:
                raise ValueError(
                    "%s: duplicate enum value %d (%s, %s)"
                    % (enum.name, value, seen_values[value], item))
            seen_values[value] = item
            variant = enum_variant(enum, item)
            if variant in seen_variants:
                raise ValueError(
                    "%s: duplicate enum variant '%s' (%s, %s)"
                    % (enum.name, variant, seen_variants[variant], item))
            seen_variants[variant] = item


def enum_type_name(enum):
    return "Types.%s.t" % enum_module(enum.name)


def handle_items():
    """The shared handle table as ordered (kind, metadata) pairs."""
    validate_handle_metadata()
    return list(HANDLE_METADATA.items())


def emit_handle_doc_mli(w, doc):
    """Emit an OCaml doc comment, preserving multi-line handle docs."""
    lines = doc.splitlines() or [""]
    if len(lines) == 1:
        w("(** %s *)" % lines[0])
        return
    w("(** " + lines[0])
    for line in lines[1:-1]:
        w("    " + line)
    w("    " + lines[-1] + " *)")


def emit_idiomatic_types_mli(api):
    validate_enum_mappings(api)
    out = []
    w = out.append
    handles = handle_items()
    w("(* Handles and typed constants of the idiomatic API.")
    w("   Generated from the C headers by tools/bindgen (Raven %s). *)" % api.version)
    w("")
    for _handle, data in handles:
        emit_handle_doc_mli(w, data["doc"])
        w("type %s" % data["ocaml_type"])
        w("")
    window_type = HANDLE_METADATA["window"]["ocaml_type"]
    widget_type = HANDLE_METADATA["widget"]["ocaml_type"]
    w("(** A window or a widget, for the APIs that accept either ([Widget.find],")
    w("    the test functions and an XML node that became a window). *)")
    w("type target =")
    w("  | Window_target of %s" % window_type)
    w("  | Widget_target of %s" % widget_type)
    for handle, data in handles:
        t = data["ocaml_type"]
        w("")
        w("val equal_%s : %s -> %s -> bool" % (handle, t, t))
        w("val hash_%s : %s -> int" % (handle, t))
    for e in api.enums:
        module = enum_module(e.name)
        w("")
        if e.flags:
            w("(** %s: a bitmask. Combine two values with [( + )]. *)"
              % (e.name,))
            w("module %s : sig" % module)
            w("  type t")
            for item, _value, _doc in e.items:
                w("  val %s : t" % enum_variant(e, item).lower())
            w("  val ( + ) : t -> t -> t")
            w("  val of_int : int -> t")
            w("  val to_int : t -> int")
            w("end")
        else:
            w("module %s : sig" % module)
            w("  type t =")
            for item, _value, _doc in e.items:
                w("    | %s" % enum_variant(e, item))
            w("    | Unknown of int")
            w("  val of_int : int -> t")
            w("  val to_int : t -> int")
            w("end")
    return "\n".join(out) + "\n"


def emit_idiomatic_types_ml(api):
    validate_enum_mappings(api)
    out = []
    w = out.append
    handles = handle_items()
    w("(* Handles and typed constants of the idiomatic API.")
    w("   Generated from the C headers by tools/bindgen (Raven %s): do not edit. *)" % api.version)
    w("")
    for _handle, data in handles:
        w("type %s" % data["ocaml_type"])
    window_type = HANDLE_METADATA["window"]["ocaml_type"]
    widget_type = HANDLE_METADATA["widget"]["ocaml_type"]
    w("type target =")
    w("  | Window_target of %s" % window_type)
    w("  | Widget_target of %s" % widget_type)
    for handle, data in handles:
        t = data["ocaml_type"]
        w("")
        w("external %s_to_packed : %s -> int = \"%%identity\"" % (handle, t))
        w("let equal_%s left right = %s_to_packed left = %s_to_packed right"
          % (handle, handle, handle))
        w("let hash_%s value = Hashtbl.hash (%s_to_packed value)" % (handle, handle))
    for e in api.enums:
        module = enum_module(e.name)
        w("")
        if e.flags:
            w("module %s = struct" % module)
            w("  type t = int")
            for item, value, _doc in e.items:
                w("  let %s = %d" % (enum_variant(e, item).lower(), value))
            w("  let ( + ) = ( lor )")
            w("  let of_int value = value")
            w("  let to_int value = value")
            w("end")
        else:
            w("module %s = struct" % module)
            w("  type t =")
            for item, _value, _doc in e.items:
                w("    | %s" % enum_variant(e, item))
            w("    | Unknown of int")
            w("")
            w("  let of_int = function")
            for item, value, _doc in e.items:
                w("    | %d -> %s" % (value, enum_variant(e, item)))
            w("    | value -> Unknown value")
            w("")
            w("  let to_int = function")
            for item, value, _doc in e.items:
                w("    | %s -> %d" % (enum_variant(e, item), value))
            w("    | Unknown value -> value")
            w("end")
    return "\n".join(out) + "\n"


INTERNAL_HANDLES_SESSION = """(* Window ownership tracked from typed [Window.set_owner] calls: only after
   the native read-back confirms what Raven actually stores. Guarded by a
   mutex because set_owner and destroy are typed UI-thread entry points but
   session clearing can run from shutdown. *)
let ownership_mutex = Mutex.create ()

let with_ownership_lock function_ =
  Mutex.lock ownership_mutex;
  Fun.protect ~finally:(fun () -> Mutex.unlock ownership_mutex) function_

let window_owners : (int, int) Hashtbl.t = Hashtbl.create 16
let owned_windows : (int, int list) Hashtbl.t = Hashtbl.create 16

let clear_window_ownership () =
  with_ownership_lock (fun () ->
      Hashtbl.reset window_owners;
      Hashtbl.reset owned_windows)

(* Per-window default close hooks. Each native install converts an OCaml
   function to a fresh Ctypes trampoline, so one callback value is created and
   installed once per window. When the window is known destroyed the entry is
   moved to a pending list instead of being dropped immediately: a close
   callback may still be running, or may itself have triggered the prune. The
   pending callbacks are released at the next safe lifecycle barrier, outside
   any close callback. *)
let window_close_mutex = Mutex.create ()

let with_window_close_lock function_ =
  Mutex.lock window_close_mutex;
  Fun.protect
    ~finally:(fun () -> Mutex.unlock window_close_mutex)
    function_

let window_close_callbacks :
    (int, Raven_common.Types.r_window_close_callback) Hashtbl.t =
  Hashtbl.create 16

let pending_window_close_releases :
    (int * Raven_common.Types.r_window_close_callback) list ref = ref []

let window_close_depth = ref 0

let flush_window_close_hooks () =
  with_window_close_lock (fun () ->
      if !window_close_depth = 0 then
        pending_window_close_releases := [])

let release_window_close_hook raw =
  let key = Unsigned.UInt32.to_int raw in
  with_window_close_lock (fun () ->
      match Hashtbl.find_opt window_close_callbacks key with
      | None -> ()
      | Some callback ->
          Hashtbl.remove window_close_callbacks key;
          pending_window_close_releases :=
            (key, callback) :: !pending_window_close_releases)

(* Called when another callback replaces the default close hook. Outside a
   close callback the default hook is no longer referenced and can be dropped
   immediately; inside one it is still executing, so defer its release to the
   next safe barrier. *)
let detach_default_window_close_hook raw =
  let key = Unsigned.UInt32.to_int raw in
  with_window_close_lock (fun () ->
      match Hashtbl.find_opt window_close_callbacks key with
      | None -> ()
      | Some callback ->
          Hashtbl.remove window_close_callbacks key;
          if !window_close_depth > 0 then
            pending_window_close_releases :=
              (key, callback) :: !pending_window_close_releases)

let window_close_hook_callback_raw raw =
  let key = Unsigned.UInt32.to_int raw in
  with_window_close_lock (fun () ->
      Hashtbl.find_opt window_close_callbacks key)

let window_close_hook_count () =
  with_window_close_lock (fun () ->
      Hashtbl.length window_close_callbacks
      + List.length !pending_window_close_releases)

let detach_window_from_owner_locked packed =
  match Hashtbl.find_opt window_owners packed with
  | Some owner ->
      Hashtbl.remove window_owners packed;
      (match Hashtbl.find_opt owned_windows owner with
       | Some children ->
           let remaining = List.filter (fun child -> child <> packed) children in
           if remaining = [] then Hashtbl.remove owned_windows owner
           else Hashtbl.replace owned_windows owner remaining
       | None -> ())
  | None -> ()

(* Forget a window that has actually been destroyed: detach it from its
   current owner, then recursively drop its own owned children (which the
   native destroy also removes). Reparenting/detaching uses only
   [detach_window_from_owner_locked] so a window keeps its own children. *)
let rec forget_window_ownership_locked packed =
  detach_window_from_owner_locked packed;
  match Hashtbl.find_opt owned_windows packed with
  | Some children ->
      Hashtbl.remove owned_windows packed;
      List.iter
        (fun child ->
           if Hashtbl.find_opt window_owners child = Some packed then
             Hashtbl.remove window_owners child;
           forget_window_ownership_locked child)
        children
  | None -> ()

let forget_window_ownership packed =
  with_ownership_lock (fun () -> forget_window_ownership_locked packed)

let owned_windows_of packed =
  with_ownership_lock (fun () ->
      Option.value ~default:[] (Hashtbl.find_opt owned_windows packed))

let clear_destroyed () =
  List.iter (fun cell -> Atomic.set cell Packed_set.empty) destroyed_sets;
  with_window_close_lock (fun () ->
      Hashtbl.reset window_close_callbacks;
      pending_window_close_releases := [])

let mark_destroyed set packed =
  if packed <> 0 then
    let rec add () =
      let current = Atomic.get set in
      if Packed_set.mem packed current then ()
      else if not (Atomic.compare_and_set set current
                    (Packed_set.add packed current)) then add ()
    in
    add ()

let was_destroyed set packed = Packed_set.mem packed (Atomic.get set)

let begin_session () =
  if !next_epoch = epoch_mask then next_epoch := 1
  else incr next_epoch;
  current_epoch := !next_epoch;
  clear_destroyed ();
  clear_window_ownership ()

let end_session () =
  current_epoch := 0;
  clear_destroyed ();
  clear_window_ownership ()

let current_session_epoch () = !current_epoch"""

INTERNAL_HANDLES_SESSION_LOOKUP = """let handle_of_rid rid =
  let raw = Unsigned.UInt32.to_int rid in
  if raw = 0 || raw = rid_mask then 0
  else (!current_epoch lsl epoch_shift) lor raw

let is_valid_handle packed =
  let epoch = !current_epoch in
  packed <> 0
  && epoch <> 0
  && ((packed lsr epoch_shift) land epoch_mask) = epoch
  && (let raw = packed land rid_mask in raw <> 0 && raw <> rid_mask)"""

INTERNAL_HANDLES_RID_HELPERS = """let raw_rid_of_packed packed =
  Unsigned.UInt32.of_int (packed land rid_mask)

let rid_of_packed_with destroyed packed =
  if is_valid_handle packed && not (was_destroyed destroyed packed) then
    raw_rid_of_packed packed
  else Raven_common.Types.r_invalid_id"""

INTERNAL_HANDLES_VALID_WITH = """let is_valid_with destroyed packed =
  is_valid_handle packed && not (was_destroyed destroyed packed)"""

INTERNAL_HANDLES_TARGETS = """let is_valid_target = function
  | Types.Window_target window -> is_valid_window window
  | Types.Widget_target widget -> is_valid_widget widget

let target_to_rid = function
  | Types.Window_target window -> window_to_rid window
  | Types.Widget_target widget -> widget_to_rid widget

let target_raw_rid = function
  | Types.Window_target window -> window_raw_rid window
  | Types.Widget_target widget -> widget_raw_rid widget

let invalid_widget = widget_of_packed 0

let is_valid_rid rid =
  rid <> Raven_common.Types.r_invalid_id && rid <> Unsigned.UInt32.zero"""


def emit_internal_handles(api):
    """The generated handle half of Internal: typing, epoch and validity.

    Everything that varies by handle comes from HANDLE_METADATA; the session,
    ownership and window-close machinery is a fixed template.
    """
    out = []
    w = out.append

    def block(text):
        for line in text.splitlines():
            w(line)

    handles = handle_items()

    w("(* Generated from the C headers by tools/bindgen (Raven %s): do not edit. *)" % api.version)
    w("")
    w("(* Conversions between raw handles and the session-tagged handles of the")
    w("   idiomatic API. A typed handle is one unboxed int:")
    w("     (session_epoch << 32) | rid")
    w("   The %identity conversions below keep typed <-> packed free. Crossing to C")
    w("   still decodes the low Rid and therefore creates the Ctypes value at the")
    w("   call boundary; every generated wrapper checks the epoch first. *)")
    w("")
    for handle, data in handles:
        t = "Types.%s" % data["ocaml_type"]
        w("external %s_to_packed : %s -> int = \"%%identity\"" % (handle, t))
        w("external %s_of_packed : int -> %s = \"%%identity\"" % (handle, t))
    w("")
    w("let epoch_shift = %d" % HANDLE_EPOCH_SHIFT)
    w("let rid_mask = 0x%x" % HANDLE_RID_MASK)
    w("let epoch_mask = 0x%x" % HANDLE_EPOCH_MASK)
    w("")
    w("let next_epoch = ref 0")
    w("let current_epoch = ref 0")
    w("")
    w("(* Destroyed handles are remembered per handle kind as immutable sets in")
    w("   atomic cells: writes are rare (destroy is low frequency), reads are")
    w("   lock-free persistent-set lookups, and shutdown/init clears all sets so")
    w("   they never grow across sessions. *)")
    w("module Packed_set = Set.Make (struct")
    w("  type t = int")
    w("  let compare = compare")
    w("end)")
    w("")
    for handle, _data in handles:
        w("let destroyed_%ss = Atomic.make Packed_set.empty" % handle)
    w("")
    destroyed_names = ["destroyed_%ss" % handle for handle, _data in handles]
    w("let destroyed_sets = [")
    for index in range(0, len(destroyed_names), 3):
        w("  " + " ".join(name + ";" for name in destroyed_names[index:index + 3]))
    w("]")
    w("")
    block(INTERNAL_HANDLES_SESSION)
    w("")
    block(INTERNAL_HANDLES_SESSION_LOOKUP)
    w("")
    for handle, _data in handles:
        w("let %s_of_rid rid = %s_of_packed (handle_of_rid rid)" % (handle, handle))
    w("")
    block(INTERNAL_HANDLES_RID_HELPERS)
    w("")
    for handle, _data in handles:
        w("let %s_to_rid handle =" % handle)
        w("  rid_of_packed_with destroyed_%ss (%s_to_packed handle)" % (handle, handle))
    w("")
    for handle, _data in handles:
        w("let %s_raw_rid handle = raw_rid_of_packed (%s_to_packed handle)"
          % (handle, handle))
    w("")
    block(INTERNAL_HANDLES_VALID_WITH)
    w("")
    for handle, _data in handles:
        w("let is_valid_%s handle =" % handle)
        w("  is_valid_with destroyed_%ss (%s_to_packed handle)" % (handle, handle))
    w("")
    for handle, _data in handles:
        w("let mark_%s_destroyed handle =" % handle)
        w("  mark_destroyed destroyed_%ss (%s_to_packed handle)" % (handle, handle))
    w("")
    block(INTERNAL_HANDLES_TARGETS)
    return "\n".join(out) + "\n"


def idiomatic_param(api, f, name, raw_type):
    """(OCaml type, conversion expression) for one public raw parameter."""
    p = c_param(f, name)
    if raw_type == "rid":
        handle = param_handle(f, p) if p is not None else "widget"
        if p is not None and (f.name, p.name) in OPTION_PARAMS:
            return ("Types.%s option" % handle,
                    "(match %s with None -> Raven_common.Types.r_invalid_id"
                    " | Some value -> Internal.%s_raw_rid value)" % (name, handle))
        return "Types.%s" % handle, "Internal.%s_raw_rid %s" % (handle, name)
    if raw_type == "int":
        domain = bits_domain(f.name, name)
        if domain is not None:
            module = enum_module(domain)
            return "Types.%s.t" % module, "Types.%s.to_int %s" % (module, name)
        if p is not None:
            kind, detail = classify(p.ctype, api)
            if kind == "enum":
                module = enum_module(detail)
                return "Types.%s.t" % module, "Types.%s.to_int %s" % (module, name)
        return "int", name
    if raw_type == "bool":
        return "bool", name
    if raw_type == "float":
        return "float", name
    if raw_type in ("string", "string option"):
        return raw_type, name
    if raw_type == "Unsigned.uint32":
        return "int", "Unsigned.UInt32.of_int %s" % name
    if raw_type == "Unsigned.size_t":
        return "int", ("Internal.size_t_of_int ~what:%s %s"
                       % (quote(f.name), name))
    if raw_type == "Unsigned.uint64":
        return "int", ("Internal.uint64_of_int ~what:%s %s"
                       % (quote(f.name), name))
    return None, None


def idiomatic_result(api, f, name, raw_type):
    """(OCaml type, conversion expression from the raw result)."""
    if raw_type == "rid":
        handle = return_handle(f) if name == "result" else "widget"
        return "Types.%s" % handle, "Internal.%s_of_rid %s" % (handle, name)
    if raw_type == "int":
        if name == "result":
            domain = bits_return_domain(f.name)
            if domain is not None:
                module = enum_module(domain)
                return "Types.%s.t" % module, "Types.%s.of_int %s" % (module, name)
        ctype = f.ret if name == "result" else \
            (c_param(f, name).ctype if c_param(f, name) is not None else "int")
        kind, detail = classify(ctype, api)
        if kind == "enum":
            module = enum_module(detail)
            return "Types.%s.t" % module, "Types.%s.of_int %s" % (module, name)
        return "int", name
    if raw_type == "bool":
        return "bool", name
    if raw_type == "float":
        return "float", name
    if raw_type in ("string", "string option"):
        return raw_type, name
    if raw_type == "Unsigned.uint32":
        return "int", "Unsigned.UInt32.to_int %s" % name
    if raw_type == "Unsigned.size_t":
        return "int", ("Internal.int_of_size_t ~what:%s %s"
                       % (quote(f.name), name))
    if raw_type == "Unsigned.uint64":
        return "int", ("Internal.int_of_uint64 ~what:%s %s"
                       % (quote(f.name), name))
    return None, None




def ocaml_default_expr(type_name, what, full_type=None):
    """The value a read returns when a typed handle argument is stale.

    Generation fails on a result type without an explicit default instead of
    silently emitting an unsafe [Obj.magic 0]."""
    text = type_name.strip()
    context = text if full_type is None else full_type
    if " * " in text:
        return "(" + ", ".join(
            ocaml_default_expr(part, what, context)
            for part in text.split(" * ")) + ")"
    if text == "unit":
        return "()"
    if text == "bool":
        return "false"
    if text == "int":
        return "0"
    if text == "float":
        return "0.0"
    if text == "string":
        return '""'
    if text.endswith(" option"):
        return "None"
    if text.endswith(" result"):
        return "Error (Error.invalid_handle %s)" % quote(what)
    if text.startswith("Types.") and text.endswith(".t"):
        return "%s.of_int 0" % text[:-len(".t")]
    for handle, data in handle_items():
        if text == "Types." + data["ocaml_type"]:
            return "Internal.%s_of_rid Raven_common.Types.r_invalid_id" % handle
    if text.startswith("Raven_common.Types.") and text.endswith(" structure"):
        return "Raven_common.Helpers.make_zeroed %s" % text[:-len(" structure")]
    raise ValueError(
        "%s: no OCaml default for unsupported result type %s"
        % (what, context))


def ocaml_handle_guard(f, p, local):
    handle = param_handle(f, p) if p is not None else "widget"
    optional = p is not None and (f.name, p.name) in OPTION_PARAMS
    if handle == "target":
        check = "Internal.is_valid_target"
    else:
        check = "Internal.is_valid_%s" % handle
    if optional:
        return "(match %s with None -> true | Some value -> %s value)" % (
            local, check)
    return "%s %s" % (check, local)


def idiomatic_function(api, file, f):
    """The idiomatic wrapper of f, or None when it stays raw-only."""
    if f.name in IDIOMATIC_SKIP:
        return None
    name = idiomatic_name(file, f)
    if not name:
        return None
    call = public_call(api, f)
    params, call_args, guards, pre = [], [], [], []
    for (parameter, raw_type, label) in call["params"]:
        itype, conversion = idiomatic_param(api, f, parameter, raw_type)
        if itype is None:
            return None
        params.append((parameter, itype, label))
        if raw_type in ("Unsigned.size_t", "Unsigned.uint64"):
            # Range-check and convert before the handle guards and native call.
            pre.append("let %s = %s in" % (parameter, conversion))
            call_args.append((label, parameter))
        else:
            call_args.append((label, conversion))
        if raw_type == "rid":
            guards.append(ocaml_handle_guard(f, c_param(f, parameter), parameter))
    # Label a run of the same idiomatic type too: conversions can make two
    # different C types (an Ruint and a size_t, say) both OCaml int.
    index = 0
    while index < len(params):
        end = index
        while end + 1 < len(params) and params[end + 1][1] == params[index][1]:
            end += 1
        if end > index:
            for position in range(index, end + 1):
                parameter, itype = params[position][0], params[position][1]
                params[position] = (parameter, itype, parameter)
                # The raw module keeps the labels its own signature has;
                # a label added only for the idiomatic type stays positional.
                call_args[position] = (call_args[position][0],
                                       call_args[position][1])
        index = end + 1
    result = None
    raw_results = call["results"]
    conversions = []
    for index, (rname, _read, rtype) in enumerate(raw_results):
        itype, conversion = idiomatic_result(api, f, rname, rtype)
        if itype is None:
            return None
        conversions.append(conversion)
    result = call["result"]
    for index, (rname, _read, rtype) in enumerate(raw_results):
        if conversions[index] != rname:
            result = " * ".join(
                idiomatic_result(api, f, n, t)[0] for n, _r, t in raw_results)
            break
    # A creator or a function that can refuse its handle reports a result; a
    # lookup whose C contract uses R_INVALID_ID reports an option.
    create = (len(raw_results) == 1 and raw_results[0][2] == "rid"
              and (is_creator(f) or f.name in RESULT_RETURNS)
              and return_handle(f) in CREATABLE_HANDLES)
    optional = (len(raw_results) == 1 and raw_results[0][2] == "rid"
                and f.name in OPTION_RETURNS)
    if create:
        result = "(Types.%s, Error.t) result" % return_handle(f)
    elif optional:
        result = "Types.%s option" % return_handle(f)
    return {
        "name": name,
        "file": file,
        "params": params,
        "guards": guards,
        "pre": pre,
        "raw_name": lower_first(f.name),
        "call_args": call_args,
        "result": result,
        "raw_result": raw_results[0][2] if raw_results else "unit",
        "conversions": conversions,
        "results": raw_results,
        "create": create,
        "optional": optional,
        "handle": return_handle(f) if f.ret == "Rid" else None,
        "body": WRAPPER_BODIES.get(f.name),
        "popup_snapshot": POPUP_SNAPSHOT_CALLS.get(f.name),
        "doc": f.doc,
    }


def render_idiomatic(api, f, wrapper):
    name = wrapper["name"]
    params = wrapper["params"]
    definition = " ".join(("~" + p[2]) if p[2] else p[0] for p in params)
    head = "let " + name + ((" " + definition) if definition else " ()") + " ="
    call = "Raw_%s.%s" % (wrapper["file"], wrapper["raw_name"])
    if wrapper["call_args"]:
        arguments = []
        for label, value in wrapper["call_args"]:
            arguments.append(("~%s:(%s)" % (label, value)) if label else ("(%s)" % value))
        call += " " + " ".join(arguments)
    else:
        call += " ()"
    body = []
    results = wrapper["results"]
    custom_body = wrapper.get("body")
    track_window = wrapper["handle"] == "window"
    if custom_body is not None:
        if len(custom_body) == 1:
            body.append("  " + custom_body[0])
        else:
            body.append("  begin")
            body.extend("    " + line for line in custom_body)
            body.append("  end")
    elif not results:
        body.append("  " + call)
    else:
        conversions = wrapper["conversions"]
        if wrapper["create"]:
            body.append("  let rid = %s in" % call)
            body.append("  if Internal.is_valid_rid rid then")
            if track_window:
                body.append("    Ok (Internal.window_of_rid (Internal.track_window_rid rid))")
            else:
                body.append("    Ok (Internal.%s_of_rid rid)" % wrapper["handle"])
            body.append("  else Error (Error.last_or %s)"
                        % quote(f.name))
        elif wrapper["optional"]:
            body.append("  let rid = %s in" % call)
            body.append("  if Internal.is_valid_rid rid then")
            if track_window:
                body.append("    Some (Internal.window_of_rid (Internal.track_window_rid rid))")
            else:
                body.append("    Some (Internal.%s_of_rid rid)" % wrapper["handle"])
            body.append("  else None")
        elif all(conversions[i] == results[i][0] for i in range(len(results))):
            body.append("  " + call)
        elif len(results) == 1:
            body.append("  let raw_value = %s in" % call)
            conversion = re.sub(r"\b%s\b" % re.escape(results[0][0]),
                                "raw_value", conversions[0])
            body.append("  " + conversion)
        else:
            names = ["value_%d" % i for i in range(len(results))]
            body.append("  let (%s) = %s in" % (", ".join(names), call))
            converted = []
            for i in range(len(results)):
                conversion = re.sub(r"\b%s\b" % re.escape(results[i][0]),
                                    names[i], conversions[i])
                converted.append("(%s)" % conversion)
            body.append("  " + ("(%s)" % ", ".join(converted)))
    snapshot = wrapper.get("popup_snapshot")
    if snapshot is not None:
        indented = ["    " + line for line in body]
        body = [
            "  let __popup_snapshots = %s in" % snapshot,
            "  Fun.protect",
            "    ~finally:(fun () -> Internal.finish_popup_snapshots __popup_snapshots)",
            "    (fun () ->",
        ] + indented + ["  )"]
    notes = []
    for parameter, itype, label in params:
        local = label or parameter
        if itype == "Types.window":
            notes.append(
                "  let () = Internal.note_window_raw "
                "(Internal.window_raw_rid %s) in" % local)
        elif itype == "Types.window option":
            notes.append(
                "  let () = match %s with None -> () | Some value -> "
                "Internal.note_window_raw (Internal.window_raw_rid value) in"
                % local)
    if notes:
        body = notes + body
    pre = ["  " + line for line in wrapper.get("pre", [])]
    guards = wrapper["guards"]
    if not guards:
        return [head] + pre + body
    condition = " && ".join("(%s)" % guard for guard in guards)
    fallback = ocaml_default_expr(wrapper["result"], f.name)
    return ([head] + pre +
            ["  if not (%s) then %s" % (condition, fallback),
             "  else"]
            + ["  " + line for line in body])


def emit_idiomatic_ml(api, file, module, functions):
    out = []
    w = out.append
    w("(* Generated from the C headers by tools/bindgen (Raven %s): do not edit. *)" % api.version)
    w("")
    for f in functions:
        wrapper = idiomatic_function(api, file, f)
        if wrapper is None:
            continue
        lines = render_idiomatic(api, f, wrapper)
        w("")
        for line in lines:
            w(line)
    return "\n".join(out).rstrip() + "\n"


def emit_idiomatic_mli(api, file, module, functions):
    out = []
    w = out.append
    w("(* Generated from the C headers by tools/bindgen (Raven %s): do not edit. *)" % api.version)
    w("[@@@warning \"-33\"]")
    w("")
    for f in functions:
        wrapper = idiomatic_function(api, file, f)
        if wrapper is None:
            continue
        ocaml_doc(out, f.doc, extra=IDIOMATIC_DOCS.get(f.name))
        params = [("%s:%s" % (p[2], p[1])) if p[2] else p[1]
                  for p in wrapper["params"]] or ["unit"]
        w("val %s : %s" % (wrapper["name"], " -> ".join(params + [wrapper["result"]])))
        w("")
    return "\n".join(out).rstrip() + "\n"


def validate_typed_elsewhere():
    """Check that each typed-elsewhere entry names a handwritten wrapper.

    The location strings are documentation for the callback inventory; they
    must point at existing `.ml` sources under `bindings/ocaml/src` that
    actually call the raw C function (or its helper counterpart).
    """
    source_root = os.path.join(
        os.path.dirname(os.path.dirname(os.path.dirname(
            os.path.abspath(__file__)))),
        "bindings", "ocaml", "src")
    api_dir = os.path.join(source_root, "api")
    common_dir = os.path.join(source_root, "common")
    for name, location in sorted(OCAML_TYPED_ELSEWHERE.items()):
        if not isinstance(location, str) or not location.strip():
            raise ValueError(
                "OCaml: typed-elsewhere entry %s has no handwritten wrapper "
                "location" % name)
        refs = re.findall(r"[A-Za-z0-9_./]+\.ml\b", location)
        if not refs:
            raise ValueError(
                "OCaml: typed-elsewhere entry %s must name a handwritten .ml "
                "wrapper" % name)
        raw_name = name[0].lower() + name[1:]
        found_raw = False
        for ref in refs:
            if "/" in ref:
                candidates = [os.path.join(source_root, ref.lower())]
            else:
                candidates = [
                    os.path.join(api_dir, ref.lower()),
                    os.path.join(common_dir, ref.lower()),
                ]
            path = next(
                (candidate for candidate in candidates
                 if os.path.isfile(candidate)), None)
            if path is None:
                raise ValueError(
                    "OCaml: typed-elsewhere entry %s references missing "
                    "handwritten source %s" % (name, ref))
            with open(path, encoding="utf-8") as handle:
                if raw_name in handle.read():
                    found_raw = True
        if not found_raw:
            raise ValueError(
                "OCaml: typed-elsewhere entry %s does not reference %s in %s"
                % (name, raw_name, ", ".join(refs)))


def validate_callback_inventory(api):
    """Check the callback manifest and that no generated wrapper handles callbacks."""
    callbacks.validate_callback_inventory(
        api, "OCaml", OCAML_TYPED_ELSEWHERE, OCAML_RAW_ONLY,
        OCAML_CALLBACK_FIELDS)
    validate_typed_elsewhere()
    callback_functions = set(callbacks.callback_taking_functions(api))
    for file, _module, functions in grouped_functions(api):
        for f in functions:
            if f.name not in callback_functions:
                continue
            if idiomatic_function(api, file, f) is not None:
                kind = ("typed-elsewhere"
                        if f.name in OCAML_TYPED_ELSEWHERE else "raw-only")
                raise ValueError(
                    "OCaml: generated idiomatic wrapper for %s callback "
                    "function %s" % (kind, f.name))


def emit_layout_check(api):
    out = []
    w = out.append
    w("(* Generated from the C headers by tools/bindgen: do not edit. *)")
    w("let checks : (string * string * int) list = [")
    for s in api.structs:
        struct_name = snake(s.name)
        w('  ("sizeof(%s)", "%s", Ctypes.sizeof Raven_common.Types.%s);'
          % (s.name, s.name, struct_name))
        for f in s.fields:
            w('  ("offsetof(%s, %s)", "%s.%s", Ctypes.offsetof Raven_common.Types.%s);'
              % (s.name, f.name, s.name, f.name, field_name(s.name, f)))
    w("]")
    w("")
    w("let () =")
    w('  print_endline "#include <Raven.h>";')
    w('  print_endline "#include <stddef.h>";')
    w("  List.iter (fun (expression, label, expected) ->")
    w("    Printf.printf")
    w('      "_Static_assert((%s) == %d, \\"Ctypes layout mismatch: %s\\");\\n"')
    w("      expression expected label) checks")
    return "\n".join(out) + "\n"


def generate(api):
    validate_handle_tables(api)
    validate_enum_mappings(api)
    validate_boolean_metadata(api)
    check_nullable_tables(api)
    check_api_tables(api)
    validate_callback_inventory(api)
    files = {
        "ocaml/src/common/types.ml": emit_types(api),
        "ocaml/src/api/types.ml": emit_idiomatic_types_ml(api),
        "ocaml/src/api/types.mli": emit_idiomatic_types_mli(api),
        "ocaml/src/api/internal_handles.ml": emit_internal_handles(api),
        "ocaml/src/api/raw.ml": emit_raw_module(api),
    }
    for file, module, functions in grouped_functions(api):
        files["ocaml/src/api/raw_%s.mli" % file] = emit_interface(api, module, functions)
        files["ocaml/src/dynamic/raven_dynamic_raw_%s.ml" % file] = emit_dynamic_raw(api, file, functions)
        files["ocaml/src/dynamic/raw_%s.ml" % file] = emit_dynamic_impl(file, module)
        files["ocaml/src/static/desc/raven_static_%s_desc.ml" % file] = emit_static_desc(api, file, functions)
        files["ocaml/src/static/impl/raw_%s.ml" % file] = emit_static_impl(api, file, module, functions)
        if file in DIRECT_GROUPS:
            direct = direct_functions(api, file)
            files["ocaml/src/static/impl/raven_static_%s_direct.ml" % file] = emit_direct_ml(api, file, direct)
            files["ocaml/src/static/impl/raven_direct_%s_stubs.c" % file] = emit_direct_c(api, file, direct)
    files["ocaml/src/static/impl/stub_generator.ml"] = emit_stub_generator(api)
    files["ocaml/src/static/impl/layout_check.ml"] = emit_layout_check(api)
    for file, module, functions in grouped_functions(api):
        files["ocaml/src/api/%s_generated.ml" % file] = emit_idiomatic_ml(api, file, module, functions)
        files["ocaml/src/api/%s_generated.mli" % file] = emit_idiomatic_mli(api, file, module, functions)
        if file in HANDWRITTEN_MODULES:
            continue
        if not any(idiomatic_function(api, file, f) is not None for f in functions):
            continue
        files["ocaml/src/api/%s.ml" % file] = (
            "(* The idiomatic %s module: the generated wrappers. *)\n"
            "include %s_generated\n" % (module, capitalized(file)))
        files["ocaml/src/api/%s.mli" % file] = (
            "(* The idiomatic %s module: the generated wrappers. *)\n"
            "include module type of %s_generated\n" % (module, capitalized(file)))
    return files
