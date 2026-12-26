"""Semantic decisions shared by the language generators.

The C parser produces the API; this module decides which handles a Rid means,
which scalar representations each language uses, how public headers map to
generated modules, and validates the shared tables. Keeping it here makes F#
and OCaml agree on fonts, textures, documents, nodes, shaders and handles.
"""

# The typed handle encoding shared by every binding:
#   handle = (epoch << HANDLE_EPOCH_SHIFT) | raw Rid
# epoch 0 means "no session" and is the default value of every handle. OCaml
# keeps the packed handle in an unboxed int, so its epoch uses 30 bits and the
# full packed value stays positive on 64-bit platforms.
HANDLE_EPOCH_SHIFT = 32
HANDLE_RID_MASK = 0xFFFFFFFF
HANDLE_EPOCH_MASK = 0x3FFFFFFF

# One table for the typed handles of the OCaml idiomatic API: the handle kind
# (used by the handle mapping tables and generated helper names), its
# documentation and the OCaml type it is exposed as. The OCaml generator emits
# type declarations, equality/hash and the internal handle module from this
# table; F# uses its own hard-coded type names for the same handle kinds.
HANDLE_METADATA = {
    "window": {
        "doc": "A window handle.",
        "ocaml_type": "window",
    },
    "widget": {
        "doc": "A widget handle: every kind of widget Raven creates.",
        "ocaml_type": "widget",
    },
    "font": {
        "doc": "A font handle.",
        "ocaml_type": "font",
    },
    "texture": {
        "doc": "A texture handle.",
        "ocaml_type": "texture",
    },
    "document": {
        "doc": "An XML document handle.",
        "ocaml_type": "document",
    },
    "xml_node": {
        "doc": "An XML node handle.",
        "ocaml_type": "xml_node",
    },
    "shader": {
        "doc": "A shader handle.",
        "ocaml_type": "shader",
    },
    "resource": {
        "doc": "A resource that is none of the typed handles above: a tray or a\nPDF document.",
        "ocaml_type": "resource",
    },
    "timer": {
        "doc": "A timer handle.",
        "ocaml_type": "timer",
    },
    "media_player": {
        "doc": "A media player handle.",
        "ocaml_type": "media_player",
    },
}

IDIOMATIC_HANDLES = tuple(HANDLE_METADATA)

# The handles an idiomatic creator can return. Timers have a hand-written
# `Core.timer_start` because their handler is kept alive by the binding.
CREATABLE_HANDLES = tuple(
    handle for handle in IDIOMATIC_HANDLES if handle != "timer")


def validate_handle_metadata():
    """Check that the shared handle metadata table is well formed."""
    if not HANDLE_METADATA:
        raise ValueError("HANDLE_METADATA: no idiomatic handles")
    seen_types = set()
    for handle, data in HANDLE_METADATA.items():
        if not isinstance(handle, str) or not handle.isidentifier():
            raise ValueError("HANDLE_METADATA: invalid handle kind %r" % (handle,))
        if not isinstance(data, dict):
            raise ValueError("%s: handle metadata must be a mapping" % handle)
        for field in ("doc", "ocaml_type"):
            if field not in data:
                raise ValueError("%s: handle metadata has no %s" % (handle, field))
        if not isinstance(data["doc"], str) or not data["doc"].strip():
            raise ValueError("%s: empty handle documentation" % handle)
        ocaml_type = data["ocaml_type"]
        if not isinstance(ocaml_type, str) or not ocaml_type.isidentifier():
            raise ValueError("%s: invalid OCaml handle type %r" % (handle, ocaml_type))
        if ocaml_type in seen_types:
            raise ValueError("%s: duplicate OCaml handle type %s"
                             % (handle, ocaml_type))
        seen_types.add(ocaml_type)

WINDOW_RETURNS = {
    "Rwindow_create", "Rwindow_create_from_xml", "Rwindow_create_from_xml_file",
    "Rwindow_get_owner", "Rwindow_get_inspector", "Rdock_area_get_panel_window",
    "Rdock_area_float_panel",
    "Rwindow_get_at",
    "Rwidget_get_window", "Rxml_document_create_window",
}

# Every function whose Rid return is a widget is listed explicitly. The old
# catch-all returned widget for any unlisted Rid return; validation now
# rejects an unlisted one instead of guessing.
WIDGET_RETURNS = {
    "Rwindow_get_content", "Rwindow_get_focused_widget",
    "Rwindow_get_hovered_widget", "Rwindow_get_popup", "Rwindow_get_island",
    "Rxml_document_create_widget",
    'Raction_get_sender',
    'Rbackground_blur_create',
    'Rblock_editor_create',
    'Rbutton_create',
    'Rcarousel_create',
    'Rchart_create',
    'Rcheckbox_create',
    'Rcolor_picker_create',
    'Rdiff_view_create',
    'Rdock_area_create',
    'Rfile_browser_create',
    'Rheader_bar_create',
    'Risland_create',
    'Rlabel_create',
    'Rlottie_view_create',
    'Rmap_view_create',
    'Rmenu_add_header',
    'Rmenu_add_item',
    'Rmenu_add_menu',
    'Rmenu_add_separator',
    'Rmenu_bar_add_divider',
    'Rmermaid_view_create',
    'Rnode_graph_create',
    'Rnode_graph_get_node_content',
    'Rsystem_web_view_create',
    'Rtab_view_get_tab',
    'Rtest_find',
    'Rtext_editor_create',
    'Rtimeline_create',
    'Rtree_item_get_child',
    'Rtree_item_get_parent',
    'Rtree_view_add_item',
    'Rtree_view_get_item',
    'Rtree_view_get_item_at',
    'Rtree_view_get_selected_item',
    'Rtree_view_get_selection',
    'Rrich_text_editor_create',
    'Rvideo_view_create',
    'Rwidget_add_child',
    'Rwidget_create',
    'Rwidget_create_from_xml',
    'Rwidget_create_from_xml_file',
    'Rwidget_find',
    'Rwidget_get_child',
    'Rwidget_get_parent',
    'Rwidget_hit_test',
    'Rwidget_insert_child',
    'Rwidget_pick',
}

# Functions whose Rid return is a resource even though the function name does
# not use one of the resource prefixes below.
RESOURCE_RETURNS = {
    "Rtray_create",
    # PDF documents are resources: their parameters are named `document`,
    # which RESOURCE_PARAM_NAMES already maps to `resource`.
    "Rpdf_document_create",
}

RESOURCE_PREFIXES = (
    "Rfont_", "Rtexture_", "Ricon_", "Rshader_",
    "Rxml_document_", "Rxml_node_", "Rtheme_get_font",
    "Rtheme_get_wallpaper",
)

RESOURCE_PARAM_NAMES = {
    "font", "fallback", "texture", "icon", "document", "node", "shader",
    "effect", "wallpaper", "tray",
}

# The functions whose Rid parameter is a window or a widget: the idiomatic
# layer takes a tagged either, so that both work.
TARGET_PARAMS = {
    ("Rwidget_find", "scope"),
    ("Rtest_find", "scope"),
    ("Rtest_click_at", "target"),
    ("Rtest_hover_at", "target"),
    ("Rtest_key", "target"),
    ("Rtest_type_text", "target"),
    ("Rtest_expect_golden", "target"),
    ("Rtest_dump_tree", "target"),
    ("Rtest_save_tree", "target"),
    ("Rtest_save_png", "target"),
}

# Parameters whose handle kind cannot be read from their name.
HANDLE_PARAM_OVERRIDES = {
    ("Rwindow_set_owner", "owner"): "window",
    ("Rfont_set_fallback", "fallback"): "font",
    ("Rfont_set_variant", "variant"): "font",
    ("Rtheme_set_font", "font"): "font",
    ("Rwidget_set_font", "font"): "font",
    ("Rlabel_set_font", "font"): "font",
    ("Rrich_text_editor_set_font", "font"): "font",
    ("Rtext_editor_set_font", "font"): "font",
    ("Rwindow_set_background", "texture"): "texture",
    ("Rtheme_set_wallpaper", "texture"): "texture",
    ("Rtab_view_set_tab_icon", "texture"): "texture",
    ("Rimage_set_texture", "texture"): "texture",
    ("Rtree_item_set_icon", "texture"): "texture",
    ("Rmenu_item_set_icon", "texture"): "texture",
    ("Rdock_area_set_panel_icon", "texture"): "texture",
    ("Rnode_graph_set_node_icon", "texture"): "texture",
    ("Rtree_table_set_node_icon", "texture"): "texture",
    ("Rviewport_set_texture", "texture"): "texture",
    ("Rdraw_image", "texture"): "texture",
    ("Rdraw_text", "font"): "font",
    ("Rdraw_shader", "shader"): "shader",
    ("Rborder_set_effect", "shader"): "shader",
    ("Rborder_get_effect", "border"): "widget",
}

HANDLE_RETURN_OVERRIDES = {
    "Reffect_get": "shader",
    "Reffect_find": "shader",
    "Rborder_get_effect": "shader",
    "Rxml_document_get_root": "xml_node",
    "Rxml_document_create_widget": "widget",
    "Rxml_document_create_window": "window",
    "Rxml_node_get_document": "document",
    "Rwidget_get_font": "font",
    "Rwidget_get_xml_node": "xml_node",
    "Rtheme_get_font": "font",
    "Rtheme_get_wallpaper": "texture",
    "Rmedia_player_create": "media_player",
    "Rsound_play": "media_player",
    "Rvideo_view_get_player": "media_player",
    "Rmedia_player_get_texture": "texture",
    "Rtree_table_get_node_icon": "texture",
}

# Rxml_node_get_widget returns a window or a widget (the tagged Target type),
# not an XML node, even though its C name starts with Rxml_node_. The idiomatic
# wrappers hand-write it (it is listed in IDIOMATIC_SKIP so the generators do
# not emit a plain handle wrapper). This explicit waiver lets the shared
# validation accept the function while return_handle still refuses to guess a
# plain handle type if a generator ever tries to wrap it.
HANDLE_RETURN_TARGETS = {
    "Rxml_node_get_widget":
        "returns a window or a widget (Target); wrapped by hand in both bindings",
}

# Two-part function prefixes ("Rlabel_set", "Rtable_get", ...) of the audited
# widget API. A Rid parameter that reaches the widget rule must belong to one
# of these prefixes and use one of WIDGET_PARAM_NAMES below; anything else is a
# generator error rather than silently becoming a widget.
WIDGET_FUNCTION_PREFIXES = (
    'Raction_fire', 'Rbackground_blur', 'Rblock_editor', 'Rborder_set',
    'Rbreadcrumb_add', 'Rbreadcrumb_get', 'Rbreadcrumb_set', 'Rbreadcrumb_truncate',
    'Rbutton_set', 'Rcarousel_get', 'Rcarousel_next', 'Rcarousel_prev',
    'Rcarousel_set', 'Rchart_add', 'Rchart_clear', 'Rchart_get',
    'Rchart_push', 'Rchart_remove', 'Rchart_set', 'Rcheckbox_get',
    'Rcheckbox_is', 'Rcheckbox_set', 'Rcolor_picker', 'Rcombo_box',
    'Rdate_picker', 'Rdialog_open', 'Rdialog_run', 'Rdiff_view',
    'Rdock_area', 'Rdrag_begin', 'Rexpander_get', 'Rexpander_is',
    'Rexpander_set', 'Rfile_browser', 'Rgrid_set', 'Rheader_bar',
    'Rimage_get', 'Rimage_is', 'Rimage_pause', 'Rimage_play',
    'Rimage_set', 'Rimage_stop', 'Risland_expand', 'Risland_get',
    'Risland_is', 'Risland_set', 'Rlabel_clear', 'Rlabel_get',
    'Rlabel_select', 'Rlabel_set', 'Rlist_view', 'Rlottie_view',
    'Rmap_view',
    'Rmenu_add', 'Rmenu_bar', 'Rmenu_item', 'Rmenu_open',
    'Rmenu_set', 'Rmermaid_view', 'Rnode_graph', 'Rnotification_set',
    'Rpagination_get', 'Rpagination_set', 'Rpanel_get', 'Rpanel_set',
    'Rpdf_view', 'Rplot_add', 'Rplot_append', 'Rplot_clear',
    'Rplot_data', 'Rplot_fit', 'Rplot_get', 'Rplot_is',
    'Rplot_point', 'Rplot_remove', 'Rplot_set', 'Rpopup_is',
    'Rpopup_open', 'Rprogress_bar', 'Rrating_get', 'Rrating_set',
    'Rscroll_box', 'Rseparator_set', 'Rsize_box', 'Rslider_get',
    'Rslider_set', 'Rslot_set', 'Rspacer_set', 'Rspin_box',
    'Rsplitter_set', 'Rswitcher_get', 'Rswitcher_set', 'Rsystem_web',
    'Rtab_view', 'Rtable_add', 'Rtable_clear', 'Rtable_edit',
    'Rtable_end', 'Rtable_get', 'Rtable_is', 'Rtable_remove',
    'Rtable_scroll', 'Rtable_select', 'Rtable_set', 'Rtable_sort',
    'Rtaskbar_set', 'Rtest_drag', 'Rtext_editor', 'Rtext_input',
    'Rtile_view', 'Rtime_picker', 'Rtimeline_add', 'Rtimeline_clear',
    'Rtimeline_get', 'Rtimeline_is', 'Rtimeline_remove', 'Rtimeline_select',
    'Rtimeline_set', 'Rtoast_clear', 'Rtoast_get', 'Rtoast_hide',
    'Rtoast_is', 'Rtoast_set', 'Rtoast_show', 'Rtray_set',
    'Rtree_item', 'Rtree_table', 'Rtree_view', 'Runiform_grid', 'Rviewport_get',
    'Rviewport_set', 'Rvideo_view', 'Rrich_text',
    'Rwidget_add', 'Rwidget_clear', 'Rwidget_hit',
    'Rwidget_insert', 'Rwidget_pick', 'Rwidget_remove', 'Rwidget_set',
)

# Parameter names that occur on a widget Rid parameter in the audited API.
WIDGET_PARAM_NAMES = {
    'area', 'bar', 'blur', 'border', 'breadcrumb', 'browser',
    'button', 'carousel', 'chart', 'checkbox', 'child', 'combo_box',
    'content', 'date_picker', 'diff_view', 'editor', 'expander', 'from',
    'graph', 'grid', 'image', 'island', 'item', 'label',
    'list_view', 'map', 'menu', 'menu_bar', 'menu_bar_or_menu', 'pagination',
    'panel', 'parent', 'parent_item', 'picker', 'plot', 'progress_bar',
    'rating', 'relative', 'root', 'scroll_box', 'sender', 'separator',
    'size_box', 'slider', 'source', 'spacer', 'spin_box', 'splitter',
    'switcher', 'tab_view', 'table', 'text_input', 'tile_view', 'time_picker',
    'timeline', 'to', 'toast', 'tree_table', 'tree_view', 'view', 'viewport',
}

# ---- scalar metadata ------------------------------------------------------
#
# One canonical table per language (and for the C parser), shared by the
# generators instead of duplicating the mappings.

# C scalar type name -> classify() detail. Also exposed as cparse.SCALARS.
C_SCALARS = {
    "int": "int", "float": "float", "double": "double", "char": "char",
    "size_t": "size_t", "uint64_t": "uint64", "uintptr_t": "uintptr",
    "uint32_t": "uint32", "uint8_t": "uint8",
}

# classify() detail -> F# type in the raw layer. Also exposed as
# gen_fsharp.SCALAR.
FS_SCALAR_TYPES = {
    "int": "int",
    "float": "float32",
    "double": "float",
    "char": "byte",
    "size_t": "unativeint",
    "uint64": "uint64",
    "uintptr": "unativeint",
    "uint32": "uint32",
    "uint8": "byte",
    "id": "uint32",
}

# classify() detail -> OCaml idiomatic type. Also exposed as
# gen_ocaml.SCALAR_TYPE.
OCAML_SCALAR_TYPES = {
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

# classify() detail -> Ctypes type. Also exposed as gen_ocaml.SCALAR_TYP.
OCAML_SCALAR_CTYPES = {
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

# ---- shared module grouping ----------------------------------------------
#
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


def grouped_functions(api):
    """Yield (file, module, functions) for each module in header order."""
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


def _widget_prefix(name):
    return "_".join(name.split("_")[:2])


def is_resource_function(f):
    return f.name.startswith(RESOURCE_PREFIXES)


def param_handle(f, p):
    override = HANDLE_PARAM_OVERRIDES.get((f.name, p.name))
    if override is not None:
        return override
    if (f.name, p.name) in TARGET_PARAMS:
        return "target"
    # A parameter named `widget` is a widget even in an XML function: the
    # prefix rules below describe the other parameters of the function.
    if p.name == "widget":
        return "widget"
    if p.name == "window" or p.name.endswith("_window"):
        return "window"
    if p.name == "timer":
        return "timer"
    if p.name == "player":
        return "media_player"
    if f.name.startswith("Rfont_") and (
            p.name == "font" or p.name.endswith("_font")):
        return "font"
    if f.name.startswith(("Rtexture_", "Ricon_")) and (
            p.name in ("texture", "icon")
            or p.name.endswith("_texture") or p.name.endswith("_icon")):
        return "texture"
    if f.name.startswith("Rxml_document_"):
        return "document"
    if f.name.startswith("Rxml_node_"):
        return "xml_node"
    if f.name.startswith("Rshader_") and p.name == "shader":
        return "shader"
    if p.name in RESOURCE_PARAM_NAMES or p.name.endswith("_font") \
            or p.name.endswith("_texture") or p.name.endswith("_icon"):
        return "resource"
    # An XML function works on nodes even when the parameter is called
    # `parent` or `child`; the widget tree functions do not.
    if is_resource_function(f) and p.name != "widget":
        return "resource"
    if (_widget_prefix(f.name) in WIDGET_FUNCTION_PREFIXES
            and p.name in WIDGET_PARAM_NAMES):
        return "widget"
    raise ValueError("%s(%s): unknown Rid parameter handle; add an explicit rule"
                     % (f.name, p.name))


def return_handle(f):
    if f.name in HANDLE_RETURN_TARGETS:
        raise ValueError(
            "%s: %s, so it has no plain handle return type; keep it hand-written "
            "and out of the generated wrappers (HANDLE_RETURN_TARGETS)"
            % (f.name, HANDLE_RETURN_TARGETS[f.name].rstrip(".")))
    override = HANDLE_RETURN_OVERRIDES.get(f.name)
    if override is not None:
        return override
    if f.name in WINDOW_RETURNS:
        return "window"
    if f.name in WIDGET_RETURNS:
        return "widget"
    if f.name.startswith("Rfont_"):
        return "font"
    if f.name.startswith(("Rtexture_", "Ricon_")):
        return "texture"
    if f.name.startswith("Rshader_"):
        return "shader"
    if f.name.startswith("Rxml_document_"):
        return "document"
    if f.name.startswith("Rxml_node_"):
        return "xml_node"
    if f.name in RESOURCE_RETURNS:
        return "resource"
    if f.name == "Rtimer_create":
        return "timer"
    if is_resource_function(f):
        return "resource"
    raise ValueError("%s: unknown Rid return handle; add it to WIDGET_RETURNS "
                     "or a more specific handle table" % f.name)


def validate_handle_tables(api):
    """Validate every shared handle table against the parsed API.

    Runs independently of the OCaml generator (and of F#) so each generator
    can fail before emitting anything.
    """
    validate_handle_metadata()
    functions = {f.name: f for f in api.functions}
    rid_returns = {f.name for f in api.functions if f.ret == "Rid"}
    rid_params = {(f.name, p.name) for f in api.functions
                  for p in f.params if p.ctype == "Rid"}
    for function, parameter in sorted(TARGET_PARAMS):
        if (function, parameter) not in rid_params:
            raise ValueError("%s(%s): in TARGET_PARAMS, but it is not a Rid parameter"
                             % (function, parameter))
    for (function, parameter), handle in sorted(HANDLE_PARAM_OVERRIDES.items()):
        if (function, parameter) not in rid_params:
            raise ValueError("%s(%s): in HANDLE_PARAM_OVERRIDES, but it is not a Rid parameter"
                             % (function, parameter))
        if handle not in HANDLE_METADATA:
            raise ValueError("%s(%s): in HANDLE_PARAM_OVERRIDES, but %s is not a handle"
                             % (function, parameter, handle))
    for function, reason in sorted(HANDLE_RETURN_TARGETS.items()):
        if function not in functions:
            raise ValueError("%s: in HANDLE_RETURN_TARGETS, but there is no such function"
                             % function)
        if function not in rid_returns:
            raise ValueError("%s: in HANDLE_RETURN_TARGETS, but it does not return Rid"
                             % function)
        if not reason.strip():
            raise ValueError("%s: in HANDLE_RETURN_TARGETS with an empty reason"
                             % function)
        if function in HANDLE_RETURN_OVERRIDES:
            raise ValueError("%s: in both HANDLE_RETURN_TARGETS and HANDLE_RETURN_OVERRIDES"
                             % function)
    for function, handle in sorted(HANDLE_RETURN_OVERRIDES.items()):
        if function not in functions:
            raise ValueError("%s: in HANDLE_RETURN_OVERRIDES, but there is no such function"
                             % function)
        if function not in rid_returns:
            raise ValueError("%s: in HANDLE_RETURN_OVERRIDES, but it does not return Rid"
                             % function)
        if handle not in HANDLE_METADATA:
            raise ValueError("%s: in HANDLE_RETURN_OVERRIDES, but %s is not a handle"
                             % (function, handle))
    for name, table in (("WINDOW_RETURNS", WINDOW_RETURNS),
                        ("WIDGET_RETURNS", WIDGET_RETURNS),
                        ("RESOURCE_RETURNS", RESOURCE_RETURNS)):
        for function in sorted(table):
            if function not in functions:
                raise ValueError("%s: in %s, but there is no such function" % (function, name))
            if function not in rid_returns:
                raise ValueError("%s: in %s, but it does not return Rid" % (function, name))
    for left, right in (("WINDOW_RETURNS", "WIDGET_RETURNS"),
                        ("WINDOW_RETURNS", "RESOURCE_RETURNS"),
                        ("WIDGET_RETURNS", "RESOURCE_RETURNS")):
        both = globals()[left] & globals()[right]
        if both:
            raise ValueError("%s: in both %s and %s" % (", ".join(sorted(both)), left, right))
    used_prefixes = {_widget_prefix(f.name) for f in api.functions
                     if any(p.ctype == "Rid" for p in f.params)}
    for prefix in sorted(set(WIDGET_FUNCTION_PREFIXES) - used_prefixes):
        raise ValueError("%s: in WIDGET_FUNCTION_PREFIXES, but no function with a "
                         "Rid parameter uses that prefix" % prefix)
    rid_param_names = {p.name for f in api.functions for p in f.params
                       if p.ctype == "Rid"}
    for name in sorted(set(WIDGET_PARAM_NAMES) - rid_param_names):
        raise ValueError("%s: in WIDGET_PARAM_NAMES, but no Rid parameter has that name"
                         % name)
    # Every Rid return and parameter must resolve through the explicit tables
    # above; no unknown function/parameter may fall back to a default handle.
    for f in api.functions:
        if f.ret == "Rid":
            if f.name in HANDLE_RETURN_TARGETS:
                # Explicitly waived: the hand-written wrapper returns a Target.
                continue
            handle = return_handle(f)
            if handle not in HANDLE_METADATA:
                raise ValueError("%s: Rid return resolved to unknown handle kind %s"
                                 % (f.name, handle))
        for p in f.params:
            if p.ctype != "Rid":
                continue
            handle = param_handle(f, p)
            if handle != "target" and handle not in HANDLE_METADATA:
                raise ValueError("%s(%s): Rid parameter resolved to unknown handle kind %s"
                                 % (f.name, p.name, handle))
