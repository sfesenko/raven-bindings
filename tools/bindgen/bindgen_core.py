"""Semantic decisions shared by the language generators.

The C parser produces the API; this module decides which handles a Rid means.
Keeping it here makes F# and OCaml agree on fonts, textures, documents, nodes
and shaders.
"""

# The typed handle encoding shared by every binding:
#   handle = (epoch << HANDLE_EPOCH_SHIFT) | raw Rid
# epoch 0 means "no session" and is the default value of every handle. OCaml
# keeps the packed handle in an unboxed int, so its epoch uses 30 bits and the
# full packed value stays positive on 64-bit platforms.
HANDLE_EPOCH_SHIFT = 32
HANDLE_RID_MASK = 0xFFFFFFFF
HANDLE_EPOCH_MASK = 0x3FFFFFFF

IDIOMATIC_HANDLES = (
    "window", "widget", "font", "texture", "document", "xml_node",
    "shader", "resource", "timer",
)

# The handles an idiomatic creator can return. Timers have a hand-written
# `Core.timer_start` because their handler is kept alive by the binding.
CREATABLE_HANDLES = tuple(
    handle for handle in IDIOMATIC_HANDLES if handle != "timer")

WINDOW_RETURNS = {
    "Rwindow_create", "Rwindow_create_from_xml", "Rwindow_create_from_xml_file",
    "Rwindow_get_owner", "Rwindow_get_inspector", "Rdock_area_get_panel_window",
    "Rdock_area_float_panel",
    "Rwidget_get_window", "Rxml_document_create_window",
}

WIDGET_RETURNS = {
    "Rwindow_get_content", "Rwindow_get_focused_widget",
    "Rwindow_get_hovered_widget", "Rwindow_get_popup", "Rwindow_get_island",
    "Rxml_document_create_widget",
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
    ("Rtext_editor_set_font", "font"): "font",
    ("Rwindow_set_background", "texture"): "texture",
    ("Rtheme_set_wallpaper", "texture"): "texture",
    ("Rtab_view_set_tab_icon", "texture"): "texture",
    ("Rimage_set_texture", "texture"): "texture",
    ("Rtree_item_set_icon", "texture"): "texture",
    ("Rmenu_item_set_icon", "texture"): "texture",
    ("Rdock_area_set_panel_icon", "texture"): "texture",
    ("Rnode_graph_set_node_icon", "texture"): "texture",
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
}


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
    return "widget"


def return_handle(f):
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
    return "widget"
