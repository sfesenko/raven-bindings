"""OCaml: one functional API with a dynamic and a static implementation."""

import os
import re

from cparse import classify, doc_lines
from bindgen_core import (
    IDIOMATIC_HANDLES, CREATABLE_HANDLES,
    WINDOW_RETURNS, WIDGET_RETURNS, RESOURCE_RETURNS,
    TARGET_PARAMS,
    HANDLE_PARAM_OVERRIDES, HANDLE_RETURN_OVERRIDES,
    is_resource_function, param_handle, return_handle,
)


SCALAR_TYPE = {
    "int": "int",
    "float": "float",
    "double": "float",
    "char": "char",
    "size_t": "Unsigned.size_t",
    "uint64": "Unsigned.uint64",
    "uintptr": "Ctypes.Uintptr.t",
    "uint32": "Unsigned.uint32",
    "uint8": "Unsigned.uint8",
    "id": "rid",
}

SCALAR_TYP = {
    "int": "int",
    "float": "float",
    "double": "double",
    "char": "char",
    "size_t": "size_t",
    "uint64": "uint64_t",
    "uintptr": "uintptr_t",
    "uint32": "uint32_t",
    "uint8": "uint8_t",
    "id": "rid",
}


# One public module per public header, in the order of include/Raven.h.
# (header, file name, OCaml module name)
MODULES = [
    ("raven_core.h", "core", "Core"),
    ("raven_window.h", "window", "Window"),
    ("raven_touch.h", "touch", "Touch"),
    ("raven_style.h", "style", "Style"),
    ("raven_resources.h", "resources", "Resources"),
    ("raven_widget.h", "widget", "Widget"),
    ("raven_layout.h", "layout", "Layout"),
    ("raven_controls.h", "controls", "Controls"),
    ("raven_text_editor.h", "text_editor", "Text_editor"),
    ("raven_shell.h", "shell", "Shell"),
    ("raven_tools.h", "tools", "Tools"),
    ("raven_dialogs.h", "dialogs", "Dialogs"),
    ("raven_device.h", "device", "Device"),
    ("raven_viewport.h", "viewport", "Viewport"),
    ("raven_draw.h", "draw", "Draw"),
    ("raven_shader.h", "shader", "Shader"),
    ("raven_xml.h", "xml", "Xml"),
    ("raven_script.h", "script", "Script"),
    ("raven_locale.h", "locale", "Locale"),
    ("raven_accessibility.h", "accessibility", "Accessibility"),
    ("raven_host.h", "host", "Host"),
    ("raven_testing.h", "testing", "Testing"),
]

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
}

NULLABLE_CSTR_CALLBACK_ARGS = {
    ("RNotificationCallback", "action"),
    ("RScriptDiagnosticCallback", "file"),
    ("RSystemWebViewResultCallback", "error"),
    ("RSystemWebViewResultCallback", "result"),
}

# Raven's booleans are ints documented with R_TRUE / R_FALSE (raven_core.h).
# An int parameter whose name says it is a two-state flag becomes an OCaml
# bool; the C ABI stays int (`Helpers.bool_typ`). The names are audited once
# here, not per call, and the exceptions below are ints that share a name but
# take three states (Rplot_set_axis_visible: -1 is automatic).
BOOLEAN_PARAM_NAMES = {
    "active", "add", "allow", "animated", "assertive", "auto_fit", "checkable",
    "checked", "clip", "closable", "commit", "compact", "copy", "critical",
    "crosshair", "dark", "deletable", "descending", "editable", "enabled",
    "eraser", "expanded", "fill", "filled", "flip", "focusable", "focused",
    "folded", "glow", "hidden", "hides", "hit_testable", "inside", "inverted",
    "lit", "locked", "loop", "movable", "multiple", "muted", "native", "open",
    "password", "playing", "pm", "popup", "pressed", "read_only", "realtime",
    "repeat", "replace", "searchable", "selectable", "selected", "show",
    "show_seconds", "shown", "sortable", "striped", "tearable", "tint",
    "topmost", "visible", "whole_tree", "wrap", "zoomable",
}

BOOLEAN_PARAM_EXCEPTIONS = {
    ("Rhost_set_system_dark", "dark"),              # -1: the platform does not tell
    ("Rplot_set_axis_visible", "visible"),          # -1: the default axes
    ("Rwidget_set_accessible_checked", "checked"),  # -1: the widget's own state
}

# An int return is a bool when its documentation says R_TRUE / R_FALSE (how
# Raven documents most boolean results), or when its name says it is one: a
# component is / has / can / wants / uses (Ris_running, Rwindow_is_valid,
# Rwindow_has_popup), or a getter of a property that is a flag (Rget_vsync,
# Rlabel_get_markdown). Rtheme_get_system_dark is the exception: -1 when the
# platform does not say. The extra names are the boolean results whose
# documentation is silent and whose name does not say it.
BOOLEAN_RETURN_EXCEPTIONS = {"Rtheme_get_system_dark"}
BOOLEAN_RETURN_EXTRA = {
    "Rinit_ex", "Rwait_frame", "Rpdf_view_load_memory", "Rtimer_is_valid",
    "Raction_bind_with_parameters",
    # Success flags that return R_TRUE / R_FALSE in src/ but whose header has
    # no @return line: a sibling of each returns bool, or its docs describe
    # the result in prose.
    "Rlanguage_register", "Rscript_load_file", "Rtext_editor_find_previous",
    "Rtimeline_set_item_style", "Rnode_graph_set_type_style",
    "Rnode_graph_set_pin_style", "Rblock_editor_set_kind_label",
    "Rmermaid_view_save_svg", "Rwindow_request_attention", "Rtaskbar_set_badge",
    "Rwindow_get_native_handle", "Rviewport_get_native_handle",
    "Rwindow_set_text_input_selection", "Rtest_save_tree", "Rtest_save_png",
    "Rfile_register_memory",
}
BOOLEAN_RETURN_MARKERS = {"is", "has", "can", "wants", "uses"}

# Getters of a boolean property: their name does not contain a marker, and
# their documentation does not repeat R_TRUE / R_FALSE.
BOOLEAN_RETURN_GETTERS = {
    "Rget_vsync",
    "Rget_animations_enabled",
    "Rlabel_get_markdown",
    "Rlabel_get_mermaid",
    "Rlabel_get_selectable",
    "Rtext_input_get_spell_check",
    "Rtext_editor_get_markdown",
    "Rtext_editor_get_spell_check",
    "Rtext_editor_get_folding",
    "Rwidget_get_touch_gestures",
    "Rwidget_get_pen_mouse",
    "Rxml_get_auto_load",
    "Rxml_get_live_reload",
    "Risland_get_notch",
    "Rcarousel_get_loop",
    "Rcarousel_get_indicators_visible",
    "Rcarousel_get_arrows_visible",
}


def boolean_return_name(name):
    """Whether a function name says its int result is a boolean."""
    prop = lower_first(name[1:]) if name.startswith("R") else name
    if any(part in BOOLEAN_RETURN_MARKERS for part in prop.split("_")):
        return True
    return name in BOOLEAN_RETURN_GETTERS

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
}

BITS_RETURNS = {
    "Rwindow_get_modifiers",
    "Rtext_editor_get_search_flags",
    "Rshader_get_flags",
    "Rdiff_view_get_flags",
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

NULL_WORD = re.compile(r"(?<![A-Za-z])NULL(?![A-Za-z])")


def is_nullable_text(owner, parameter, context):
    """Whether `owner`'s text (its return, or a parameter) may be NULL."""
    if context == "return":
        return owner in NULLABLE_CSTR_RETURNS
    if context == "callback_arg":
        return (owner, parameter) in NULLABLE_CSTR_CALLBACK_ARGS
    return (owner, parameter) in NULLABLE_CSTR_ARGS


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


def check_nullable_tables(api):
    """Fails when the tables and the headers disagree."""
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


def quote(text):
    return '"' + text.replace("\\", "\\\\").replace('"', '\\"') + '"'


def lower_first(name):
    return name[0].lower() + name[1:]


_BOOLEAN_RETURNS = None


def boolean_returns(api):
    """The functions whose int return is a boolean."""
    global _BOOLEAN_RETURNS
    if _BOOLEAN_RETURNS is None:
        found = set()
        for f in api.functions:
            if f.name in BOOLEAN_RETURN_EXCEPTIONS:
                continue
            if classify(f.ret, api) != ("scalar", "int"):
                continue
            if f.name in BOOLEAN_RETURN_EXTRA or boolean_return_name(f.name):
                found.add(f.name)
                continue
            description, blocks = doc_parts(f.doc)
            text = " ".join(description + blocks.get("return", []))
            if "R_TRUE" in text or "R_FALSE" in text:
                found.add(f.name)
        _BOOLEAN_RETURNS = found
    return _BOOLEAN_RETURNS


def is_boolean_param(owner, parameter):
    return parameter in BOOLEAN_PARAM_NAMES and (owner, parameter) not in BOOLEAN_PARAM_EXCEPTIONS


def is_output(api, f, p):
    """A pointer the function writes through, not a buffer or an array."""
    kind, _detail = classify(p.ctype, api)
    return kind in ("out", "cstr_out") or p.name in OUT_STRUCTS.get(f.name, ())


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
    """Fails when the tables name a parameter or a function that is not there."""
    ints = {(f.name, p.name) for f in api.functions for p in f.params
            if classify(p.ctype, api) == ("scalar", "int")}
    uint32s = {(f.name, p.name) for f in api.functions for p in f.params
               if classify(p.ctype, api) == ("scalar", "uint32")}
    for entry in sorted(BITS_PARAMS - uint32s):
        raise ValueError("%s: in BITS_PARAMS, but there is no such Ruint parameter" % (entry,))
    for entry in sorted(BOOLEAN_PARAM_EXCEPTIONS - ints):
        raise ValueError("%s: in BOOLEAN_PARAM_EXCEPTIONS, but there is no such int parameter"
                         % (entry,))
    for name in sorted(BOOLEAN_PARAM_NAMES - {p for _f, p in ints}):
        raise ValueError("%s: in BOOLEAN_PARAM_NAMES, but no int parameter has that name" % name)
    returns = {f.name: f for f in api.functions}
    for name in sorted(BITS_RETURNS):
        if classify(returns[name].ret, api) != ("scalar", "uint32"):
            raise ValueError("%s: in BITS_RETURNS, but it does not return Ruint" % name)
    for name in sorted(boolean_returns(api) | BOOLEAN_RETURN_EXCEPTIONS | BOOLEAN_RETURN_EXTRA
                       | BOOLEAN_RETURN_GETTERS):
        if name not in returns:
            raise ValueError("%s: in the boolean tables, but there is no such function" % name)
    for function, data in sorted(SIZE_PAIRS.items()):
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
    rid_returns = {f.name for f in api.functions if f.ret == "Rid"}
    rid_params = {(f.name, p.name) for f in api.functions for p in f.params if p.ctype == "Rid"}
    for function, parameter in sorted(OPTION_PARAMS):
        if (function, parameter) not in rid_params:
            raise ValueError("%s(%s): in OPTION_PARAMS, but it is not a Rid parameter"
                             % (function, parameter))
    for function, parameter in sorted(TARGET_PARAMS):
        if (function, parameter) not in rid_params:
            raise ValueError("%s(%s): in TARGET_PARAMS, but it is not a Rid parameter"
                             % (function, parameter))
    for (function, parameter), handle in sorted(HANDLE_PARAM_OVERRIDES.items()):
        if (function, parameter) not in rid_params:
            raise ValueError("%s(%s): in HANDLE_PARAM_OVERRIDES, but it is not a Rid parameter"
                             % (function, parameter))
        if handle not in IDIOMATIC_HANDLES:
            raise ValueError("%s(%s): in HANDLE_PARAM_OVERRIDES, but %s is not a handle"
                             % (function, parameter, handle))
    for function, handle in sorted(HANDLE_RETURN_OVERRIDES.items()):
        if function not in returns:
            raise ValueError("%s: in HANDLE_RETURN_OVERRIDES, but there is no such function"
                             % function)
        if function not in rid_returns:
            raise ValueError("%s: in HANDLE_RETURN_OVERRIDES, but it does not return Rid"
                             % function)
        if handle not in IDIOMATIC_HANDLES:
            raise ValueError("%s: in HANDLE_RETURN_OVERRIDES, but %s is not a handle"
                             % (function, handle))
    for name, table in (("OPTION_RETURNS", OPTION_RETURNS),
                        ("RESULT_RETURNS", RESULT_RETURNS),
                        ("WINDOW_RETURNS", WINDOW_RETURNS),
                        ("WIDGET_RETURNS", WIDGET_RETURNS),
                        ("RESOURCE_RETURNS", RESOURCE_RETURNS)):
        for function in sorted(table):
            if function not in returns:
                raise ValueError("%s: in %s, but there is no such function" % (function, name))
            if function not in rid_returns:
                raise ValueError("%s: in %s, but it does not return Rid" % (function, name))
    for left, right in (("WINDOW_RETURNS", "WIDGET_RETURNS"),
                        ("WINDOW_RETURNS", "RESOURCE_RETURNS"),
                        ("WIDGET_RETURNS", "RESOURCE_RETURNS")):
        both = globals()[left] & globals()[right]
        if both:
            raise ValueError("%s: in both %s and %s" % (", ".join(sorted(both)), left, right))



def snake(name):
    """RInitDesc -> r_init_desc, Rid -> rid, R_BACKEND_NULL -> r_backend_null."""
    if name.isupper() or "_" in name:
        return name.lower()
    parts = re.findall(r"[A-Z]+(?=[A-Z][a-z]|$)|[A-Z]?[a-z]+|[0-9]+", name)
    return "_".join(part.lower() for part in parts)


def field_name(struct, field):
    return "%s_%s" % (snake(struct), field.name)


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


def grouped_functions(api):
    by_header = {header: [] for header, _file, _module in MODULES}
    for f in api.functions:
        if f.header not in by_header:
            raise ValueError("function %s is in an unknown header %s" % (f.name, f.header))
        by_header[f.header].append(f)
    for header, file, module in MODULES:
        functions = by_header[header]
        if not functions:
            raise ValueError("no functions found for %s" % header)
        yield file, module, functions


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
            if f.array:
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
            w("let %s = %s" % (name.lower(), quote(value)))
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
        # render or worker callback, an error callback): release the OCaml
        # runtime lock so that they can take it.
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
        params = [(p, type_expr(api, p.ctype, "arg", f.name, p.name))
                  for p in f.params]
        text = direct_text_param(api, f)
        if text is None:
            args = [typ for _, typ in params] or ["unit"]
            w("external %s : %s" % (name, " -> ".join(args + [result])))
            w("  = %s" % quote(direct_c_symbol(file, f.name)))
            w("")
        else:
            raw_args = [
                "nativeint" if p is text else typ
                for p, typ in params
            ]
            w("external %s_copy : string -> nativeint" % name)
            w("  = %s" % quote("caml_raven_direct_%s__copy" % file))
            w("")
            w("external %s_set : %s" % (name, " -> ".join(raw_args + [result])))
            w("  = %s" % quote(direct_c_symbol(file, f.name)))
            w("")
            w("external %s_free : nativeint -> unit" % name)
            w("  = %s" % quote("caml_raven_direct_%s__free" % file))
            w("")
            arg_names = [local_name(p.name) for p in f.params]
            text_name = local_name(text.name)
            w("let %s %s =" % (name, " ".join(arg_names)))
            w("  let copy = %s_copy %s in" % (name, text_name))
            w("  Fun.protect")
            w("    ~finally:(fun () -> %s_free copy)" % name)
            call_args = " ".join(
                "copy" if p is text else local_name(p.name)
                for p in f.params)
            w("    (fun () -> %s_set %s)" % (name, call_args))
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
        return ("const char* %s = (const char*)(intnat)Nativeint_val(%s);"
                % (local, param), local)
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
        for p, param in zip(f.params, param_names):
            read, arg = direct_c_input(api, f, p, param)
            w("  " + read)
            args.append(arg)
        result_decl, result_lines = direct_c_result(api, f)
        if result_decl:
            w("  " + result_decl)
        w("  caml_enter_blocking_section();")
        call = "%s(%s)" % (f.name, ", ".join(args))
        if result_decl:
            w("  result = %s;" % call)
        else:
            w("  %s;" % call)
        w("  caml_leave_blocking_section();")
        for line in result_lines:
            w("  " + line)
        w("}")
        w("")
    if any(classify(p.ctype, api)[0] == "cstr"
           for f in functions for p in f.params):
        w("CAMLprim value caml_raven_direct_%s__copy(value text)" % file)
        w("{")
        w("  CAMLparam1(text);")
        w("  size_t length = caml_string_length(text);")
        w("  char *copy = caml_stat_alloc(length + 1);")
        w("  memcpy(copy, String_val(text), length);")
        w("  copy[length] = '\\0';")
        w("  CAMLreturn(caml_copy_nativeint((intnat)copy));")
        w("}")
        w("")
        w("CAMLprim value caml_raven_direct_%s__free(value copy)" % file)
        w("{")
        w("  CAMLparam1(copy);")
        w("  caml_stat_free((void*)(intnat)Nativeint_val(copy));")
        w("  CAMLreturn(Val_unit);")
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


def emit_stub_generator():
    out = []
    w = out.append
    w("(* Generated by tools/bindgen: do not edit. *)")
    w("")
    w("let groups : (string * (module Cstubs.BINDINGS)) list = [")
    for _header, file, _module in MODULES:
        w("  (%s, (module Raven_static_desc.Raven_static_%s_desc.Functions));" % (quote(file), file))
    w("]")
    w("")
    w("let write_one (name, (module Bindings : Cstubs.BINDINGS)) =")
    w("  let prefix = \"raven_static_\" ^ name ^ \"_\" in")
    w("  let c = open_out (prefix ^ \"stubs.c\") in")
    w("  let c_format = Format.formatter_of_out_channel c in")
    w("  Format.fprintf c_format \"#include <Raven.h>@\\n\";")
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
    ("Rdrag_begin_external", "operations"): "RDragOperation",
    ("Rdiff_unified", "flags"): "RDiffFlags",
    ("Rdiff_count_changes", "flags"): "RDiffFlags",
    ("Rdiff_view_set_flags", "flags"): "RDiffFlags",
    ("Rpdf_document_draw_rect", "paint"): "RPdfPaint",
    ("Rpdf_document_draw_ellipse", "paint"): "RPdfPaint",
    ("Rpdf_document_set_font", "style"): "RPdfTextStyle",
}

BITS_RETURN_DOMAINS = {
    "Rwindow_get_modifiers": "RModifier",
    "Rtext_editor_get_search_flags": "RSearchFlags",
    "Rshader_get_flags": "RShaderFlags",
    "Rdiff_view_get_flags": "RDiffFlags",
}


def bits_domain(function, parameter):
    return BITS_DOMAINS.get((function, parameter))


def bits_return_domain(function):
    return BITS_RETURN_DOMAINS.get(function)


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
    for handle in IDIOMATIC_HANDLES:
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
    "Rfont_destroy": ["Internal.destroy_font font"],
    "Rtexture_destroy": ["Internal.destroy_texture texture"],
    "Rshader_destroy": ["Internal.destroy_shader shader"],
    "Rtray_destroy": ["Internal.destroy_tray tray"],
    "Rpdf_document_delete": ["Internal.destroy_pdf_document document"],
    "Rxml_document_destroy": ["Internal.destroy_document document"],
    "Rwindow_set_owner": ["Internal.set_window_owner ~window ~owner"],
    "Rwindow_set_island": ["Internal.set_window_island ~window ~widget"],
    "Rwidget_add_child": [
        'Internal.require_ui_thread "Rwidget_add_child";',
        "let stale = Internal.collect_replaced_children (Internal.widget_raw_rid parent) (Internal.widget_raw_rid child) in",
        "let rid = Raw_widget.rwidget_add_child ~parent:(Internal.widget_raw_rid parent) ~child:(Internal.widget_raw_rid child) in",
        "Internal.prune_destroyed_widgets stale;",
        "if Internal.is_valid_rid rid then Ok (Internal.widget_of_rid rid)",
        'else Error (Error.last_or "Rwidget_add_child")',
    ],
    "Rwidget_insert_child": [
        'Internal.require_ui_thread "Rwidget_insert_child";',
        "let stale = Internal.collect_replaced_children (Internal.widget_raw_rid parent) (Internal.widget_raw_rid child) in",
        "let rid = Raw_widget.rwidget_insert_child ~parent:(Internal.widget_raw_rid parent) ~child:(Internal.widget_raw_rid child) (index) in",
        "Internal.prune_destroyed_widgets stale;",
        "if Internal.is_valid_rid rid then Ok (Internal.widget_of_rid rid)",
        'else Error (Error.last_or "Rwidget_insert_child")',
    ],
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


def enum_type_name(enum):
    return "Types.%s.t" % enum_module(enum.name)


def emit_idiomatic_types_mli(api):
    out = []
    w = out.append
    w("(* Handles and typed constants of the idiomatic API.")
    w("   Generated from the C headers by tools/bindgen (Raven %s). *)" % api.version)
    w("")
    w("(** A window handle. *)")
    w("type window")
    w("")
    w("(** A widget handle: every kind of widget Raven creates. *)")
    w("type widget")
    w("")
    w("(** A font handle. *)")
    w("type font")
    w("")
    w("(** A texture handle. *)")
    w("type texture")
    w("")
    w("(** An XML document handle. *)")
    w("type document")
    w("")
    w("(** An XML node handle. *)")
    w("type xml_node")
    w("")
    w("(** A shader handle. *)")
    w("type shader")
    w("")
    w("(** A resource that is none of the typed handles above: a tray or a")
    w("    PDF document. *)")
    w("type resource")
    w("")
    w("(** A timer handle. *)")
    w("type timer")
    w("")
    w("(** A window or a widget, for the APIs that accept either ([Widget.find],")
    w("    the test functions and an XML node that became a window). *)")
    w("type target =")
    w("  | Window_target of window")
    w("  | Widget_target of widget")
    for handle in IDIOMATIC_HANDLES:
        w("")
        w("val equal_%s : %s -> %s -> bool" % (handle, handle, handle))
        w("val hash_%s : %s -> int" % (handle, handle))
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
    out = []
    w = out.append
    w("(* Handles and typed constants of the idiomatic API.")
    w("   Generated from the C headers by tools/bindgen (Raven %s): do not edit. *)" % api.version)
    w("")
    w("type window")
    w("type widget")
    w("type font")
    w("type texture")
    w("type document")
    w("type xml_node")
    w("type shader")
    w("type resource")
    w("type timer")
    w("type target =")
    w("  | Window_target of window")
    w("  | Widget_target of widget")
    for handle in IDIOMATIC_HANDLES:
        w("")
        w("external %s_to_packed : %s -> int = \"%%identity\"" % (handle, handle))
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
    return None, None


def is_creator(f):
    return any(f.name.endswith(suffix) for suffix in CREATOR_SUFFIXES)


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
    if text in ("Types." + h for h in IDIOMATIC_HANDLES):
        handle = text[len("Types."):]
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
    params, call_args, guards = [], [], []
    for (parameter, raw_type, label) in call["params"]:
        itype, conversion = idiomatic_param(api, f, parameter, raw_type)
        if itype is None:
            return None
        params.append((parameter, itype, label))
        call_args.append((label, conversion))
        if raw_type == "rid":
            guards.append(ocaml_handle_guard(f, c_param(f, parameter), parameter))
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
        "raw_name": lower_first(f.name),
        "call_args": call_args,
        "result": result,
        "raw_result": raw_results[0][2] if raw_results else "unit",
        "conversions": conversions,
        "results": raw_results,
        "create": create,
        "optional": optional,
        "handle": return_handle(f),
        "body": WRAPPER_BODIES.get(f.name),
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
            body.append("    Ok (Internal.%s_of_rid rid)" % wrapper["handle"])
            body.append("  else Error (Error.last_or %s)"
                        % quote(f.name))
        elif wrapper["optional"]:
            body.append("  let rid = %s in" % call)
            body.append("  if Internal.is_valid_rid rid then")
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
    guards = wrapper["guards"]
    if not guards:
        return [head] + body
    condition = " && ".join("(%s)" % guard for guard in guards)
    fallback = ocaml_default_expr(wrapper["result"], f.name)
    return ([head,
             "  if not (%s) then %s" % (condition, fallback),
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


def generate(api):
    check_nullable_tables(api)
    check_api_tables(api)
    files = {
        "ocaml/src/common/types.ml": emit_types(api),
        "ocaml/src/api/types.ml": emit_idiomatic_types_ml(api),
        "ocaml/src/api/types.mli": emit_idiomatic_types_mli(api),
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
    files["ocaml/src/static/impl/stub_generator.ml"] = emit_stub_generator()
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
