"""LuaJIT generator, pump manifest, metadata and descriptor tests."""

import collections
import os
import re
import shutil
import subprocess
import sys
import tempfile
import unittest
from unittest import mock

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
sys.path.insert(0, HERE)

import callback_inventory  # noqa: E402
import bindgen_shared as shared  # noqa: E402
import cparse  # noqa: E402
import gen_luajit  # noqa: E402
import gen_luajit_classes as lua  # noqa: E402
import luajit_pumps  # noqa: E402


# Public API functions that can synchronously reach a modal loop, layout/paint,
# focus/hover event dispatch, callback handler or item/cell virtual callback.
# This list is audited from Raven/src; the source-derived completeness check
# below derives the same families from the C call sites.
AUDITED_PUMPS = {
    "Rpdf_print", "Rpdf_print_file", "Rpdf_document_print", "Rpdf_view_print",
    "Rwindow_capture", "Rpdf_document_draw_window", "Rmermaid_view_save_png",
    "Rwidget_get_rect", "Rwidget_get_desired_size", "Rwidget_hit_test",
    "Rwidget_pick", "Rwidget_focus", "Rwidget_scroll_into_view",
    "Rwidget_set_enabled", "Rwidget_set_focusable", "Rwidget_remove_child",
    "Rwidget_set_visibility", "Rwindow_clear_focus",
    "Rwindow_begin_move", "Rwindow_begin_resize",
    "Rwindow_set_picture_in_picture", "Rset_ui_scale",
    "Rlist_view_get_item_text", "Rlist_view_scroll_to_item",
    "Rtable_get_cell", "Rtable_is_cell_checked", "Rtable_get_column_width",
    "Rtable_scroll_to_row", "Rtable_remove_row", "Rtable_clear_rows",
    "Rtable_clear_columns", "Rtable_set_column_kind",
    "Rtext_editor_scroll_to_line", "Rtext_editor_add_next_occurrence",
    "Rtext_editor_select_all_occurrences", "Rtext_editor_show_completions",
    "Rtext_editor_show_find",
    "Rscroll_box_set_offset", "Rscroll_box_scroll_to_end",
    "Rviewport_get_pixel_size", "Rviewport_set_native",
    "Rcombo_box_set_open", "Rcombo_box_set_editable",
    "Rcombo_box_set_searchable", "Rnode_graph_frame_all", "Rnode_graph_get_node_size",
    "Rnode_graph_get_pin_position", "Rdock_area_save_layout",
    "Rhost_window_set_insets", "Rmenu_open", "Rtexture_wait",
    "Rlabel_set_selectable", "Rswitcher_set_index", "Rtab_view_set_active",
    "Rcarousel_next", "Rcarousel_prev", "Rcarousel_set_page",
    "Rtest_get_text", "Rtest_is_checked", "Rtest_is_shown",
    "Rdock_area_add_panel", "Rdock_area_show_panel",
    "Rxml_register_widgets", "Rxml_register_widgets_from_file",
    "Rxml_set_base_path",
    # Round-2 regressions: state restore/save, popup closers, sibling notify,
    # expander/island collapse, tree/table sort and platform-dispatch paths.
    "Rwindow_save_state", "Rwindow_restore_state", "Rwindow_set_remember",
    "Rwindow_set_picture_in_picture_layout",
    "Rexpander_set_expanded", "Risland_set_expanded", "Risland_expand_for",
    "Risland_set_notch", "Rdate_picker_set_open", "Rcombo_box_clear_items",
    "Rtable_sort", "Rtext_editor_find_next", "Rtext_editor_find_previous",
    "Rtext_editor_select_match", "Rtext_editor_set_language",
    "Rtext_editor_set_completion",
    "Rwindow_maximize", "Rwindow_minimize", "Rwindow_restore",
    "Rwindow_show", "Rwindow_hide", "Rwindow_focus",
}

# Explicit synchronous dispatch helpers audited from Raven/src. These are
# regression anchors for families whose callback dispatch is conditional or
# reached indirectly (modal loops, task pumps, layout/paint/measure).
SOURCE_DISPATCH_TRIGGERS = {
    "rvn_dialog_wait", "rvn_print_system", "Rwindow_capture",
    "rvn_test_capture", "rvn_window_paint", "rvn_window_layout",
    "rvn_widget_measure", "rvn_tasks_run", "rvn_window_close_popups",
    "rvn_window_close_popup", "rvn_widget_send", "rvn_widget_destroy",
    "rvn_window_destroy", "rvn_window_set_focus", "rvn_widget_focus",
    "rvn_ed_complete_update", "rvn_list_text", "rvn_table_cell",
    "rvn_ng_geometry", "rvn_scroll_box_sync", "rvn_dock_float_arrange",
    "rvn_host_target", "rvn_widget_reveal", "Rpdf_print",
}

# Direct callback/event dispatches in C: function-pointer fields whose names
# end in callback/handler, local callback variables, global core callbacks,
# widget class virtual hooks and popup "closed" callbacks.
CALLBACK_INVOCATION_PATTERN = re.compile(
    r"(?:(?:->|\.)\s*\w*(?:callback|handler)\w*\s*\("
    r"|\b(?:callback|cb)\s*\("
    r"|(?:\b|->)\s*default_action\s*\("
    r"|(?:->|\.)\s*(?:selection_changed|accepted|cancelled|finished|event_hook)\s*\("
    r"|->cls->(?:event|measure|paint|paint_overlay|popup_closed)\s*\("
    r"|(?:\.|->)\s*closed\s*\()")

# Platform methods whose null/host implementations synchronously deliver a
# platform event into rvn_window_on_platform_event (resize/state/focus/notch).
PLATFORM_EVENT_METHODS = {
    "window_set_size", "window_set_state", "window_focus", "window_show",
    "window_set_picture_in_picture", "overlay_place", "overlay_set_key",
}
PLATFORM_EVENT_PATTERN = re.compile(r"g_rvn\.platform->(\w+)\s*\(")
PLATFORM_HANDLER_PATTERN = re.compile(
    r"\bg_(?:null|host|win32|x11|wl|cocoa|android|uikit)\.handler\s*\("
    r"|\bg_handler\s*\(")

# Documented audit exclusions. The process-global error callback is raw-only
# and is not installed by the object model; individual API error paths are not
# classified as pumps on its behalf.
SOURCE_AUDIT_EXCLUSIONS = {
    "rvn_error": "process-global RErrorCallback is raw-only and not installed by the object model",
}

# Source-audited false positives of the conservative call-graph reachability.
# The audit ignores guards and argument values, so these public functions reach
# a callback-dispatch helper syntactically while the call site passes
# R_FALSE, is gated by notify, or only touches internal widgets without a
# reachable Lua callback. They are deliberately not JIT-disabled pumps.
SOURCE_AUDIT_FALSE_POSITIVES = {
    "Rbutton_create": "a new button has no existing child to destroy; rvn_button_set_text only adds its label",
    "Rcheckbox_set_checked": "rvn_checkbox_set is called with notify=R_FALSE, so neither the radio sibling loop nor rvn_checkbox_notify invokes a callback",
    "Rcolor_picker_set_alpha_enabled": "rvn_cp_changed is called with notify=R_FALSE; syncing field widgets does not invoke callbacks",
    "Rcolor_picker_set_color": "rvn_cp_changed is called with notify=R_FALSE; syncing field widgets does not invoke callbacks",
    "Rcolor_picker_set_hex": "rvn_cp_changed is called with notify=R_FALSE; syncing field widgets does not invoke callbacks",
    "Rcolor_picker_set_hsv": "rvn_cp_changed is called with notify=R_FALSE; syncing field widgets does not invoke callbacks",
    "Rcombo_box_set_selected": "rvn_combo_box_select is called with notify=R_FALSE, so the changed callback is not invoked",
    "Rcombo_box_set_text": "only updates the field text or calls rvn_combo_box_select with notify=R_FALSE; no callback is invoked",
    "Rdate_picker_set_date": "rvn_date_picker_set is called with notify=R_FALSE; the changed callback is not invoked",
    "Rdate_picker_set_instant": "rvn_date_picker_set is called with notify=R_FALSE; the changed callback is not invoked",
    "Rfile_browser_set_controls_visible": "rvn_fb_sync_fields assigns visibility fields and selects the places row with notify=R_FALSE; no callback is invoked",
    "Rfile_browser_set_file_name": "rvn_fb_set_field only sets the name input's Text attribute, which updates text without invoking a callback",
    "Rfile_browser_set_mode": "rvn_fb_set_mode updates the name placeholder, reloads entries and syncs fields with notify=R_FALSE; no callback is invoked",
    "Rfile_browser_set_places_visible": "rvn_fb_sync_fields assigns visibility fields and selects the places row with notify=R_FALSE; no callback is invoked",
    "Rlist_view_set_selected": "rvn_list_select is called with notify=R_FALSE, so the selection callback is not invoked",
    "Rmenu_add_header": "adds a new item to a multi-child menu; no existing child is destroyed and no callback runs",
    "Rmenu_add_item": "adds a new item to a multi-child menu; no existing child is destroyed and no callback runs",
    "Rmenu_add_menu": "adds a new submenu to a multi-child menu; no existing child is destroyed and no callback runs",
    "Rmenu_add_separator": "adds a new separator to a multi-child menu; no existing child is destroyed and no callback runs",
    "Rmenu_bar_add_divider": "adds a new divider to a multi-child menu bar; no existing child is destroyed and no callback runs",
    "Rnode_graph_set_read_only": "rvn_ng_end_drag is called with cancel=R_TRUE, whose branches return before invoking callbacks",
    "Rpagination_set_page": "rvn_pagination_go is called with notify=R_FALSE, so the page callback is not invoked",
    "Rplot_fit": "rvn_plot_reset_view is called with notify=R_FALSE, which refreshes paint without rvn_plot_view_changed or its callback",
    "Rrating_set_value": "rvn_rating_set is called with notify=R_FALSE, so the changed callback is not invoked",
    "Rslider_set_value": "rvn_slider_set is called with notify=R_FALSE, so the changed callback is not invoked",
    "Rspin_box_set_range": "rvn_spin_box_set is called with notify=R_FALSE, so the changed callback is not invoked",
    "Rspin_box_set_value": "rvn_spin_box_set is called with notify=R_FALSE, so the changed callback is not invoked",
    "Rtable_clear_selection": "rvn_table_select is called with notify=R_FALSE, so the selection callback is not invoked",
    "Rtable_select_all": "rvn_table_select_all is called with notify=R_FALSE, so the selection callback is not invoked",
    "Rtable_select_range": "routes to rvn_table_select / range bookkeeping with notify=R_FALSE; no selection callback is invoked",
    "Rtable_set_row_selected": "rvn_table_select is called with notify=R_FALSE, so the selection callback is not invoked",
    "Rtable_set_selected": "rvn_table_select is called with notify=R_FALSE, so the selection callback is not invoked",
    "Rtile_view_clear_selection": "rvn_tile_select_only is called with notify=R_FALSE, so the selection callback is not invoked",
    "Rtile_view_select_only": "rvn_tile_select_only is called with notify=R_FALSE, so the selection callback is not invoked",
    "Rtile_view_set_section_folded": "rvn_tile_toggle_section is called with notify=R_FALSE, so the section callback is not invoked",
    "Rtime_picker_set_instant": "rvn_time_picker_set is called with notify=R_FALSE, so the changed callback is not invoked",
    "Rtime_picker_set_time": "rvn_time_picker_set is called with notify=R_FALSE, so the changed callback is not invoked",
    "Rtimeline_set_time": "rvn_tl_set_time is called with notify=R_FALSE, so the time callback is not invoked",
    "Rtree_item_set_expanded": "rvn_tree_set_expanded is called with notify=R_FALSE, so rvn_tree_select_ex does not invoke selection callbacks",
    "Rtree_item_set_selected": "rvn_tree_select is called with notify=R_FALSE, so the selection callback is not invoked",
    "Rtree_view_set_selected_item": "rvn_tree_select is called with notify=R_FALSE, so the selection callback is not invoked",
}


def _strip_c_source(text):
    """Blank C comments, preprocessor lines and string/char literals."""
    text = re.sub(r"\\\r?\n", "", text)
    lines = ["" if line.lstrip().startswith("#") else line
             for line in text.split("\n")]
    text = "\n".join(lines)
    out, index, length = [], 0, len(text)
    while index < length:
        char = text[index]
        if char == "/" and index + 1 < length and text[index + 1] == "/":
            end = text.find("\n", index)
            end = length if end < 0 else end
            out.append(" " * (end - index))
            index = end
        elif char == "/" and index + 1 < length and text[index + 1] == "*":
            end = text.find("*/", index + 2)
            end = length if end < 0 else end + 2
            out.append("".join("\n" if c == "\n" else " "
                               for c in text[index:end]))
            index = end
        elif char in "\"'":
            quote, end = char, index + 1
            while end < length:
                if text[end] == "\\":
                    end += 2
                    continue
                if text[end] == quote:
                    end += 1
                    break
                end += 1
            out.append(quote * 2)
            index = end
        else:
            out.append(char)
            index += 1
    return "".join(out)


def _source_function_bodies(sources=None):
    """Map C function names to their bodies under Raven/src (comments removed)."""
    sources = sources or os.path.join(ROOT, "Raven", "src")
    bodies = {}
    call = re.compile(r"([A-Za-z_]\w*)\s*\(")
    for directory, _dirs, names in os.walk(sources):
        for name in names:
            if not name.endswith((".c", ".m")):
                continue
            with open(os.path.join(directory, name), encoding="utf-8",
                      errors="replace") as handle:
                code = _strip_c_source(handle.read())
            index, length, last_top = 0, len(code), 0
            while index < length:
                char = code[index]
                if char == "{":
                    header = code[last_top:index].strip()
                    end, depth = index + 1, 1
                    while end < length and depth:
                        if code[end] == "{":
                            depth += 1
                        elif code[end] == "}":
                            depth -= 1
                        end += 1
                    match = call.search(header)
                    if (match and ")" in header
                            and not re.match(r"\s*(typedef|struct|enum|union)\b", header)
                            and match.group(1) not in ("if", "for", "while", "switch")):
                        bodies.setdefault(match.group(1), []).append(code[index + 1:end - 1])
                    index = last_top = end
                elif char == ";":
                    last_top = index + 1
                    index += 1
                else:
                    index += 1
    return bodies


def _source_audit_candidates(public, bodies):
    """Return public API functions that transitively reach callback dispatch.

    The audit is a conservative call-graph reachability over the parsed C
    function bodies. Sinks are direct callback/field invocations, class
    virtual hooks, the explicit dispatch trigger list above, and platform
    event dispatch methods/implementations. Any guard such as ``notify`` is
    intentionally ignored: a public call may reach the dispatch with it true.
    """
    sinks = {}
    for name, function_bodies in bodies.items():
        reasons = set()
        if name in SOURCE_DISPATCH_TRIGGERS:
            reasons.add("explicit-trigger")
        for body in function_bodies:
            if CALLBACK_INVOCATION_PATTERN.search(body):
                reasons.add("callback-invocation")
            for match in PLATFORM_EVENT_PATTERN.finditer(body):
                if match.group(1) in PLATFORM_EVENT_METHODS:
                    reasons.add("platform-dispatch:" + match.group(1))
            if PLATFORM_HANDLER_PATTERN.search(body):
                reasons.add("platform-handler")
        if name in SOURCE_AUDIT_EXCLUSIONS:
            reasons.discard("callback-invocation")
        if reasons:
            sinks[name] = reasons

    call = re.compile(r"\b([A-Za-z_]\w*)\s*\(")
    edges = {}
    for name, function_bodies in bodies.items():
        callees = set()
        for body in function_bodies:
            for match in call.finditer(body):
                callees.add(match.group(1))
        edges[name] = callees

    candidates = {}
    for entry in public:
        if entry not in bodies:
            continue
        seen = set()
        queue = collections.deque([entry])
        hits = {}
        while queue:
            current = queue.popleft()
            if current in seen:
                continue
            seen.add(current)
            if current in sinks:
                hits[current] = sinks[current]
            for callee in edges.get(current, ()):
                if callee in bodies and callee not in seen:
                    queue.append(callee)
        if hits:
            candidates[entry] = hits
    return candidates

POPUP_CLOSE_SINKS = {"rvn_window_close_popup", "rvn_window_close_popups"}

# Calls along a popup-close path that are themselves guarded: action/callback
# dispatch only runs after a notify/callback check, and forget_widget only
# closes popups rooted in (or owned by) the forgotten subtree. A false positive
# may cross one of these but must not reach a popup-close sink or a pumped
# popup-closing entry point before crossing a guard.
POPUP_CLOSE_GUARDS = {
    "rvn_widget_fire_action": "action dispatch is gated by notify/callback checks",
    "rvn_window_forget_widget": "only closes popups rooted in the forgotten subtree",
}


def _source_callees(bodies):
    call = re.compile(r"\b([A-Za-z_]\w*)\s*\(")
    return {
        name: {match.group(1) for body in function_bodies
               for match in call.finditer(body)}
        for name, function_bodies in bodies.items()
    }


def _popup_close_reachable(bodies, callees):
    reverse = collections.defaultdict(set)
    for caller, names in callees.items():
        for callee in names:
            if callee in bodies:
                reverse[callee].add(caller)
    reachable = {name for name in POPUP_CLOSE_SINKS if name in bodies}
    pending = collections.deque(reachable)
    while pending:
        name = pending.popleft()
        for caller in reverse[name]:
            if caller not in reachable:
                reachable.add(caller)
                pending.append(caller)
    return reachable


def _unguarded_popup_close_paths(entry, bodies, pumped=()):
    """Return paths from entry to popup closure that cross no guard.

    Direct calls to a popup-close sink or to any pumped public entry point that
    itself reaches popup closure are violations. Guarded callback/action
    dispatch and subtree-owned forget_widget are boundaries: a path through
    one of them is accepted, matching the false-positive rationales.
    """
    callees = _source_callees(bodies)
    reachable = _popup_close_reachable(bodies, callees)
    pumped_closers = {name for name in pumped
                      if name != entry and name in reachable}
    targets = ({name for name in POPUP_CLOSE_SINKS if name in bodies}
               | pumped_closers)
    violations = []
    seen = set()
    queue = collections.deque([(entry, [entry])])
    while queue:
        current, path = queue.popleft()
        if current in seen and current != entry:
            continue
        seen.add(current)
        if current in POPUP_CLOSE_GUARDS:
            continue
        if current in targets and current != entry:
            violations.append(path)
            continue
        for callee in sorted(callees.get(current, ())):
            if callee in bodies:
                queue.append((callee, path + [callee]))
    return violations


def synthetic_api(functions=(), callbacks=(), enums=()):
    api = cparse.Api()
    api.version = "test"
    api.typedefs = {"Rid": "uint32_t", "Ruint": "uint32_t"}
    for callback in callbacks:
        api.callbacks.append(callback)
    for enum in enums:
        api.enums.append(enum)
    for function in functions:
        api.functions.append(function)
    return api


def demo_enum():
    return cparse.Enum("RWidgetType", [("R_WIDGET_DEMO", 0x0200, "")], "", "h")


class LuajitGeneratorTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.api = cparse.parse(os.path.join(ROOT, "Raven", "include"))

    def copy_api(self):
        return cparse.parse(os.path.join(ROOT, "Raven", "include"))

    def generated_text(self):
        return lua.generate(self.api)["luajit/raven/generated_classes.lua"]

    def generated_map(self):
        return lua._generated_spec_map(lua._collect_specs(self.api))

    def test_string_defines_are_escaped_for_lua(self):
        value = 'quote" slash\\ line\ncarriage\r tab\t ctrl\x01'
        expected = '"quote\\" slash\\\\ line\\ncarriage\\r tab\\t ctrl\\001"'
        self.assertEqual(gen_luajit.lua_string(value), expected)
        api = self.copy_api()
        api.defines = list(api.defines) + [("R_TEST_ESCAPED", "str", value)]
        text = gen_luajit.generate(api)["luajit/raven/raw.lua"]
        self.assertIn("R_TEST_ESCAPED = %s," % expected, text)
        self.assertNotIn('R_TEST_ESCAPED = "quote" slash', text)

    def test_duplicate_enum_values_fail_generation(self):
        enum = cparse.Enum(
            "R_DUPLICATE", [("R_DUPLICATE_A", 7, ""), ("R_DUPLICATE_B", 7, "")],
            "", "h")
        with self.assertRaisesRegex(ValueError, "R_DUPLICATE.*7.*R_DUPLICATE_B"):
            gen_luajit.enum_aliases(enum)
        api = self.copy_api()
        widget_enum = api.enum("RWidgetType")
        widget_enum.items.append(
            ("R_WIDGET_DUPLICATE", widget_enum.items[0][1], ""))
        with self.assertRaisesRegex(ValueError, "RWidgetType.*duplicate value"):
            gen_luajit.generate(api)

    def test_pump_manifest_covers_all_callbacks_and_indirect_invokers(self):
        gen_luajit.validate_pumps(self.api)
        callback_functions = set(callback_inventory.callback_taking_functions(self.api))
        self.assertEqual(len(callback_functions), 148)
        self.assertEqual(set(luajit_pumps.CALLBACK_PUMPS), callback_functions)
        self.assertEqual(callback_functions - set(gen_luajit.PUMPS), set())

        # Audited entries are checked independently of the manifest itself.
        self.assertEqual(
            AUDITED_PUMPS - set(luajit_pumps.INDIRECT_PUMPS), set())
        self.assertEqual(
            AUDITED_PUMPS & set(luajit_pumps.CALLBACK_PUMPS), set())

        # Completeness from Raven's C sources: every public API function that
        # transitively reaches a callback/field invocation, class hook,
        # platform event dispatch or explicit synchronous trigger must be
        # pumped or explicitly excluded with a rationale.
        bodies = _source_function_bodies()
        public = {f.name for f in self.api.functions}
        missing_bodies = sorted(public - set(bodies))
        self.assertEqual(
            missing_bodies, [],
            "source audit missed public function bodies: "
            + ", ".join(missing_bodies))
        for name, rationale in SOURCE_AUDIT_EXCLUSIONS.items():
            self.assertIn(name, bodies, "audit exclusion names missing function " + name)
            self.assertTrue(rationale.strip(), "audit exclusion needs a rationale: " + name)
            self.assertNotIn(name, luajit_pumps.INDIRECT_PUMPS)
        for name, rationale in SOURCE_AUDIT_FALSE_POSITIVES.items():
            self.assertIn(name, bodies, "audit false positive names missing function " + name)
            self.assertTrue(rationale.strip(), "audit false positive needs a rationale: " + name)
            self.assertNotIn(name, luajit_pumps.PUMPS)
        candidates = _source_audit_candidates(public, bodies)
        for name, rationale in SOURCE_AUDIT_FALSE_POSITIVES.items():
            self.assertIn(name, candidates,
                          "stale source audit false positive: " + name)
            violations = _unguarded_popup_close_paths(
                name, bodies, luajit_pumps.PUMPS)
            self.assertEqual(
                violations, [],
                "%s is listed as a callback false positive but reaches popup "
                "closure without a guard: %s" % (
                    name, " -> ".join(violations[0]) if violations else ""))
        for name in sorted(candidates):
            if name in SOURCE_AUDIT_FALSE_POSITIVES:
                continue
            self.assertIn(
                name, luajit_pumps.PUMPS,
                "%s can synchronously dispatch %s" % (
                    name, ", ".join(sorted(candidates[name]))))
        for name in sorted(AUDITED_PUMPS):
            self.assertIn(name, candidates, "audited pump has no source dispatch path: " + name)

        self.assertEqual(set(luajit_pumps.INDIRECT_PUMPS) & callback_functions, set())
        self.assertEqual(
            set(gen_luajit.PUMPS),
            callback_functions | set(luajit_pumps.INDIRECT_PUMPS))
        for manifest in (luajit_pumps.CALLBACK_PUMPS, luajit_pumps.INDIRECT_PUMPS):
            for name, rationale in manifest.items():
                self.assertTrue(
                    isinstance(rationale, str) and rationale.strip(), name)

        bad = dict(luajit_pumps.PUMPS)
        bad["Rfuture_pump_function"] = "fixture"
        with mock.patch.object(gen_luajit, "PUMPS", bad):
            with self.assertRaisesRegex(ValueError, "Rfuture_pump_function"):
                gen_luajit.validate_pumps(self.api)

        missing_callback = sorted(callback_functions)[0]
        bad = dict(luajit_pumps.PUMPS)
        del bad[missing_callback]
        with mock.patch.object(gen_luajit, "PUMPS", bad):
            with self.assertRaisesRegex(ValueError, "omits callback-taking.*" + missing_callback):
                gen_luajit.validate_pumps(self.api)

        bad = dict(luajit_pumps.PUMPS)
        del bad["Rhost_inject_close"]
        with mock.patch.object(gen_luajit, "PUMPS", bad):
            with self.assertRaisesRegex(ValueError, "omits explicit indirect invokers: Rhost_inject_close"):
                gen_luajit.validate_pumps(self.api)

        callback_name = "Rbutton_set_clicked_callback"
        overlap_indirect = dict(luajit_pumps.INDIRECT_PUMPS)
        overlap_indirect[callback_name] = "fixture"
        with mock.patch.object(gen_luajit, "PUMPS", luajit_pumps.PUMPS), \
                mock.patch.object(gen_luajit, "CALLBACK_PUMPS",
                                  luajit_pumps.CALLBACK_PUMPS), \
                mock.patch.object(gen_luajit, "INDIRECT_PUMPS",
                                  overlap_indirect):
            with self.assertRaisesRegex(
                    ValueError, "CALLBACK_PUMPS and INDIRECT_PUMPS overlap: " + callback_name):
                gen_luajit.validate_pumps(self.api)

        misclassified_callbacks = dict(luajit_pumps.CALLBACK_PUMPS)
        misclassified_callbacks["Rwait_events"] = "fixture"
        misclassified_indirect = dict(luajit_pumps.INDIRECT_PUMPS)
        del misclassified_indirect["Rwait_events"]
        with mock.patch.object(gen_luajit, "PUMPS", luajit_pumps.PUMPS), \
                mock.patch.object(gen_luajit, "CALLBACK_PUMPS",
                                  misclassified_callbacks), \
                mock.patch.object(gen_luajit, "INDIRECT_PUMPS",
                                  misclassified_indirect):
            with self.assertRaisesRegex(
                    ValueError, "CALLBACK_PUMPS lists non-callback API functions: Rwait_events"):
                gen_luajit.validate_pumps(self.api)

        missing_callback_manifest = dict(luajit_pumps.CALLBACK_PUMPS)
        del missing_callback_manifest[missing_callback]
        with mock.patch.object(gen_luajit, "PUMPS", luajit_pumps.PUMPS), \
                mock.patch.object(gen_luajit, "CALLBACK_PUMPS",
                                  missing_callback_manifest), \
                mock.patch.object(gen_luajit, "INDIRECT_PUMPS",
                                  luajit_pumps.INDIRECT_PUMPS):
            with self.assertRaisesRegex(
                    ValueError, "CALLBACK_PUMPS omits callback-taking API functions: " + missing_callback):
                gen_luajit.validate_pumps(self.api)

        missing_indirect_manifest = dict(luajit_pumps.INDIRECT_PUMPS)
        del missing_indirect_manifest["Rhost_inject_close"]
        with mock.patch.object(gen_luajit, "PUMPS", luajit_pumps.PUMPS), \
                mock.patch.object(gen_luajit, "CALLBACK_PUMPS",
                                  luajit_pumps.CALLBACK_PUMPS), \
                mock.patch.object(gen_luajit, "INDIRECT_PUMPS",
                                  missing_indirect_manifest):
            with self.assertRaisesRegex(
                    ValueError, "PUMPS entries must be listed in CALLBACK_PUMPS or INDIRECT_PUMPS: Rhost_inject_close"):
                gen_luajit.validate_pumps(self.api)

        text = gen_luajit.generate(self.api)["luajit/raven/raw.lua"]
        self.assertIn('"Rtest_run_script"', text)
        self.assertIn('"Rhost_inject_close"', text)
        self.assertIn('"Rwait_events"', text)
        self.assertIn("missing", text)
        self.assertIn("RAVEN_LIBRARY", text)
        self.assertIn("libraven.dylib", text)
        self.assertIn("raven.dll", text)
        self.assertIn("Rget_version", text)
        self.assertIn("ABI mismatch", text)

    def test_pump_manifest_synthetic_missing_callback_and_indirect_fail(self):
        callback = cparse.Callback(
            "RDemoCallback", "void",
            [cparse.Param("Rid", "sender"),
             cparse.Param("void*", "user_data")], "", "h")
        setter = cparse.Function(
            "Rdemo_set_cb", "void",
            [cparse.Param("Rid", "widget"),
             cparse.Param("RDemoCallback", "cb"),
             cparse.Param("void*", "user_data")], "", "h")
        indirect = cparse.Function("Rdemo_indirect", "void", [], "", "h")
        api = synthetic_api(functions=[setter, indirect], callbacks=[callback],
                            enums=[demo_enum()])
        with mock.patch.object(gen_luajit, "PUMPS", {}), \
                mock.patch.object(gen_luajit, "CALLBACK_PUMPS", {}), \
                mock.patch.object(gen_luajit, "INDIRECT_PUMPS", {}):
            with self.assertRaisesRegex(ValueError, "omits callback-taking.*Rdemo_set_cb"):
                gen_luajit.validate_pumps(api)

        with mock.patch.object(gen_luajit, "PUMPS",
                               {"Rdemo_set_cb": "fixture"}), \
                mock.patch.object(gen_luajit, "CALLBACK_PUMPS",
                                  {"Rdemo_set_cb": "fixture"}), \
                mock.patch.object(gen_luajit, "INDIRECT_PUMPS",
                                  {"Rdemo_indirect": "fixture"}):
            with self.assertRaisesRegex(ValueError, "omits explicit indirect invokers: Rdemo_indirect"):
                gen_luajit.validate_pumps(api)

    def test_source_audit_catches_transitive_platform_and_helper_dispatch(self):
        bodies = {
            "Rdemo_direct": ["widget->callback(widget->id);"],
            "rvn_demo_helper": ["if (notify) widget->changed_callback(widget->id);"],
            "rvn_demo_mid": ["rvn_demo_helper(widget);"],
            "Rdemo_transitive": ["rvn_demo_mid(widget);"],
            "Rdemo_notify_guard": ["if (notify) rvn_demo_mid(widget);"],
            "rvn_demo_platform": ["g_rvn.platform->window_set_state(window->platform, state);"],
            "Rdemo_platform": ["rvn_demo_platform(window);"],
            "Rdemo_platform_direct": ["g_rvn.platform->window_focus(window->platform);"],
            "rvn_demo_host": ["g_host.handler(&event);"],
            "Rdemo_host": ["rvn_demo_host(&event);"],
            "rvn_demo_popup": ["if (popup.closed) popup.closed(root->id, 0, popup.user);"],
            "Rdemo_popup": ["rvn_demo_popup(window);"],
            "rvn_demo_measure": ["widget->cls->measure(widget);"],
            "Rdemo_measure": ["rvn_demo_measure(widget);"],
            "rvn_demo_selection": ["if (item->selection_changed) item->selection_changed(widget->id);"],
            "Rdemo_selection": ["rvn_demo_selection(item);"],
            "rvn_demo_accepted": ["if (dialog->accepted) dialog->accepted(widget->id, 0);"],
            "Rdemo_accepted": ["rvn_demo_accepted(dialog);"],
            "rvn_demo_cancelled": ["if (dialog->cancelled) dialog->cancelled(widget->id);"],
            "Rdemo_cancelled": ["rvn_demo_cancelled(dialog);"],
            "rvn_demo_finished": ["if (image->finished) image->finished(widget->id);"],
            "Rdemo_finished": ["rvn_demo_finished(image);"],
            "rvn_demo_hook": ["if (window->event_hook) window->event_hook(window->id, event);"],
            "Rdemo_hook": ["rvn_demo_hook(window, event);"],
            "rvn_error": ["if (callback) callback(code, severity, text);"],
            "Rdemo_error": ["rvn_error(code, severity, text);"],
            "Rdemo_plain": ["return window->width;"],
        }
        candidates = _source_audit_candidates(set(bodies), bodies)
        for name in ("Rdemo_direct", "Rdemo_transitive", "Rdemo_notify_guard",
                     "Rdemo_platform", "Rdemo_platform_direct", "Rdemo_host",
                     "Rdemo_popup", "Rdemo_measure", "Rdemo_selection",
                     "Rdemo_accepted", "Rdemo_cancelled", "Rdemo_finished",
                     "Rdemo_hook"):
            self.assertIn(name, candidates, name)
        self.assertNotIn("Rdemo_error", candidates)
        self.assertNotIn("Rdemo_plain", candidates)

    def test_source_audit_false_positives_cannot_mask_popup_closure(self):
        bodies = _source_function_bodies()
        # Regressions: both were once listed as false positives while their
        # unguarded popup-close path still existed.
        for name in ("Rtext_editor_set_zoom", "Rfile_browser_set_filters"):
            violations = _unguarded_popup_close_paths(
                name, bodies, luajit_pumps.PUMPS)
            self.assertTrue(
                violations,
                name + " must be detected as an unguarded popup closer")
            self.assertTrue(
                any(path[-1] in POPUP_CLOSE_SINKS
                    or path[-1] in luajit_pumps.PUMPS
                    for path in violations),
                name + " violation path should end in a sink or pumped closer")

        synthetic = {
            "Rdemo_unguarded": ["rvn_demo_unguarded_helper(window);"],
            "rvn_demo_unguarded_helper": [
                "rvn_window_close_popup(window, root);"],
            "Rdemo_unguarded_pumped": ["rvn_demo_call_clear(window);"],
            "rvn_demo_call_clear": ["Rdemo_pumped_clear(window);"],
            "Rdemo_pumped_clear": ["rvn_window_close_popups(window);"],
            "Rdemo_notify_guarded": [
                "rvn_demo_notify_set(item, R_FALSE);"],
            "rvn_demo_notify_set": [
                "if (notify) rvn_widget_fire_action(widget);"],
            "rvn_widget_fire_action": [
                "rvn_demo_fire_action(widget);"],
            "rvn_demo_fire_action": [
                "Rwindow_set_picture_in_picture(window, 1);"],
            "Rwindow_set_picture_in_picture": [
                "rvn_window_close_popups(window);"],
            "rvn_window_close_popups": [
                "rvn_window_close_popup(window, root);"],
            "rvn_window_close_popup": ["popup.closed(root->id, 0, user);"],
            "Rdemo_forget_guarded": [
                "rvn_widget_add_child(parent, child);"],
            "rvn_widget_add_child": ["rvn_widget_detach(child);"],
            "rvn_widget_detach": [
                "rvn_window_forget_widget(window, child);"],
            "rvn_window_forget_widget": [
                "rvn_window_close_popup(window, popup->root);"],
        }
        pumped = {"Rdemo_pumped_clear"}
        self.assertTrue(_unguarded_popup_close_paths(
            "Rdemo_unguarded", synthetic, pumped))
        self.assertTrue(_unguarded_popup_close_paths(
            "Rdemo_unguarded_pumped", synthetic, pumped))
        self.assertEqual(_unguarded_popup_close_paths(
            "Rdemo_notify_guarded", synthetic, pumped), [])
        self.assertEqual(_unguarded_popup_close_paths(
            "Rdemo_forget_guarded", synthetic, pumped), [])

    def test_popup_snapshot_metadata_covers_object_model_popup_closers(self):
        runtime_path = os.path.join(
            ROOT, "bindings", "luajit", "raven", "runtime.lua")
        with open(runtime_path, encoding="utf-8") as handle:
            runtime_text = handle.read()
        match = re.search(
            r"local POPUP_SNAPSHOT_FUNCTIONS = \{(.*?)\n\}",
            runtime_text, re.S)
        self.assertIsNotNone(match, "runtime POPUP_SNAPSHOT_FUNCTIONS table")
        snapshots = set(re.findall(
            r"^\s*(R[a-zA-Z0-9_]+)\s*=\s*true,", match.group(1), re.M))
        functions = {f.name for f in self.api.functions}
        self.assertEqual(sorted(snapshots - functions), [],
                         "snapshot table names missing API functions")

        required = {
            "Rwidget_set_visibility", "Rexpander_set_expanded",
            "Risland_set_expanded", "Risland_expand_for",
            "Rtab_view_set_active", "Rtab_view_add_tab",
            "Rswitcher_set_index", "Rcarousel_set_page", "Rcarousel_next",
            "Rcarousel_prev", "Rdock_area_show_panel", "Rwindow_show",
            "Rwindow_hide", "Rwindow_focus", "Rwindow_maximize",
            "Rwindow_minimize", "Rwindow_restore", "Rdate_picker_set_open",
            "Rcombo_box_set_open", "Rwindow_close_popups", "Rmenu_open",
            "Rtext_editor_set_zoom",
        }
        self.assertEqual(sorted(required - snapshots), [])

        exposed = set()
        for _base, (props, methods, events) in lua._collect_specs(self.api):
            def fn_name(value):
                if isinstance(value, str):
                    return value
                if isinstance(value, dict):
                    return value.get("fn")
                return None
            for prop in props.values():
                for side in ("get", "set"):
                    name = fn_name(prop.get(side))
                    if name:
                        exposed.add(name)
            for method in methods.values():
                if method.get("fn"):
                    exposed.add(method["fn"])
            for event in events.values():
                if event.get("fn"):
                    exposed.add(event["fn"])
        classes_path = os.path.join(
            ROOT, "bindings", "luajit", "raven", "classes.lua")
        with open(classes_path, encoding="utf-8") as handle:
            exposed.update(re.findall(
                r'fn\s*=\s*"([A-Za-z_]\w*)"', handle.read()))

        special_match = re.search(
            r"M\.specials\.id = function(.*?)\nfunction M\.wrap",
            runtime_text, re.S)
        self.assertIsNotNone(special_match, "runtime special methods block")
        special_bodies = {}
        pieces = re.split(
            r"M\.specials\.([A-Za-z0-9_]+)\s*=\s*function",
            special_match.group(1))
        for index in range(1, len(pieces), 2):
            special_bodies[pieces[index]] = pieces[index + 1]
        self.assertIn("rect", special_bodies)
        special_raw = {}
        special_snapshot_fns = set()
        special_snapshots = {}
        for name, body in special_bodies.items():
            refs = set(re.findall(r"raw\.(R[a-zA-Z0-9_]+)", body))
            if refs:
                special_raw[name] = refs
            calls = set(re.findall(
                r'special_popup_call\(\s*self\s*,\s*"(R[a-zA-Z0-9_]+)"', body))
            if calls:
                special_snapshots[name] = calls
                special_snapshot_fns.update(calls)

        bodies = _source_function_bodies()
        reachable = _popup_close_reachable(bodies, _source_callees(bodies))
        dedicated = {
            # Dedicated subtree/content/destroy snapshots or raw-only paths.
            "Rwidget_destroy", "Rwindow_destroy", "Rwindow_close",
            "Rwindow_set_content", "Rtree_view_clear_items",
        }
        false_positives = set(SOURCE_AUDIT_FALSE_POSITIVES)
        expected = (exposed & reachable) - false_positives - dedicated
        self.assertEqual(sorted(expected - snapshots), [],
                         "object-model popup closers missing snapshot hooks")
        # Reject dead table entries: every popup-snapshot name must be
        # exercised by a fn= hook or by a special_popup_call hook.
        exercised = exposed | special_snapshot_fns
        self.assertEqual(sorted(snapshots - exercised), [],
                         "POPUP_SNAPSHOT_FUNCTIONS entries without an object hook")
        self.assertEqual(sorted(special_snapshot_fns - snapshots), [],
                         "special_popup_call names missing from snapshot table")
        # Special methods bypass fn= hooks, so audit their raw API references
        # and require the shared snapshot path (or the explicit dedicated set).
        for name, refs in sorted(special_raw.items()):
            closers = (refs & reachable) - false_positives - dedicated
            missing = closers - special_snapshots.get(name, set())
            self.assertEqual(sorted(missing), [],
                             "special %s calls popup closer without snapshot hook" % name)

    def test_source_stripper_handles_multiline_preprocessor_and_registers_functions(self):
        source = (
            "#define RVN_DEMO_WRAP(id) \\\n"
            "    do { rvn_widget_check(id, __func__); } while (0)\n"
            "static void rvn_demo_check(Rid id) { (void)id; }\n"
            "void Rdemo_after_macro(Rid id) {\n"
            "    (void)id;\n"
            "}\n"
        )
        stripped = _strip_c_source(source)
        self.assertNotIn("RVN_DEMO_WRAP", stripped)
        self.assertNotIn("rvn_widget_check", stripped)
        with tempfile.TemporaryDirectory() as directory:
            with open(os.path.join(directory, "demo.c"), "w", encoding="utf-8") as handle:
                handle.write(source)
            bodies = _source_function_bodies(directory)
        self.assertIn("Rdemo_after_macro", bodies)
        self.assertIn("rvn_demo_check", bodies)
        self.assertNotIn("RVN_DEMO_WRAP", bodies)
        self.assertNotIn("rvn_widget_check", bodies)

    def test_raw_load_reports_missing_symbol_with_library_hint(self):
        luajit = shutil.which("luajit")
        if luajit is None:
            self.skipTest("luajit not installed")
        script = (
            'local ffi = require("ffi"); '
            'ffi.load = function() return {} end; '
            'local ok, err = pcall(require, "raven.raw"); '
            'if ok then os.exit(2) end; '
            'local text = tostring(err); '
            'if not text:find("missing", 1, true) '
            'or not text:find("RAVEN_LIBRARY", 1, true) then '
            'io.stderr:write(text); os.exit(3) end'
        )
        result = subprocess.run(
            [luajit, "-e", script], cwd=os.path.join(ROOT, "bindings", "luajit"),
            capture_output=True, text=True)
        self.assertEqual(result.returncode, 0, result.stderr)

    def test_raw_load_rejects_abi_version_mismatch(self):
        luajit = shutil.which("luajit")
        if luajit is None:
            self.skipTest("luajit not installed")
        script = (
            'local ffi = require("ffi"); '
            'ffi.load = function() return { Rget_version = function() return "9.9.9" end } end; '
            'local ok, err = pcall(require, "raven.raw"); '
            'if ok then os.exit(2) end; '
            'local text = tostring(err); '
            'if not text:find("ABI mismatch", 1, true) '
            'or not text:find("RAVEN_LIBRARY", 1, true) then '
            'io.stderr:write(text); os.exit(3) end'
        )
        result = subprocess.run(
            [luajit, "-e", script], cwd=os.path.join(ROOT, "bindings", "luajit"),
            capture_output=True, text=True)
        self.assertEqual(result.returncode, 0, result.stderr)

    def test_raw_load_candidates_empty_environment_and_missing_version(self):
        luajit = shutil.which("luajit")
        if luajit is None:
            self.skipTest("luajit not installed")
        with open(os.path.join(
                ROOT, "bindings", "luajit", "raven", "raw.lua"),
                encoding="utf-8") as handle:
            raw_text = handle.read()
        match = re.search(
            r"RAVEN_VERSION_MAJOR = (\d+),\n\s*RAVEN_VERSION_MINOR = (\d+),"
            r"\n\s*RAVEN_VERSION_PATCH = (\d+),", raw_text)
        self.assertIsNotNone(match, "version constants missing from raw.lua")
        version = ".".join(match.groups())

        def run_lua(script, extra_env=None):
            env = os.environ.copy()
            env["RAVEN_LIBRARY"] = ""
            if extra_env:
                env.update(extra_env)
            return subprocess.run(
                [luajit, "-e", script],
                cwd=os.path.join(ROOT, "bindings", "luajit"),
                env=env, capture_output=True, text=True)

        failed_candidates = """
local ffi = require("ffi")
local called = {}
ffi.load = function(name)
    called[#called + 1] = name
    error("missing fake library")
end
local ok, err = pcall(require, "raven.raw")
if ok then os.exit(2) end
local text = tostring(err)
local expected = { "raven", "libraven.so", "libraven.so.0",
    "libraven.dylib", "raven.dll", "libraven.dll" }
if #called ~= #expected then
    io.stderr:write("candidates: " .. table.concat(called, ","))
    os.exit(3)
end
for index, name in ipairs(expected) do
    if called[index] ~= name or not text:find(name, 1, true) then
        io.stderr:write("wrong candidate at " .. index .. ": " .. tostring(called[index]))
        os.exit(4)
    end
end
if not text:find("RAVEN_LIBRARY", 1, true) then os.exit(5) end
"""
        result = run_lua(failed_candidates)
        self.assertEqual(result.returncode, 0, result.stderr)

        fallback_script = """
local ffi = require("ffi")
local called = {}
local version = %r
local function fake_library()
    return setmetatable({ Rget_version = function() return version end }, {
        __index = function() return function() end end,
    })
end
ffi.load = function(name)
    called[#called + 1] = name
    if name == "libraven.so" then return fake_library() end
    error("absent")
end
require("raven.raw")
if #called ~= 2 or called[1] ~= "raven" or called[2] ~= "libraven.so" then
    io.stderr:write("fallback order: " .. table.concat(called, ","))
    os.exit(3)
end
""" % version
        result = run_lua(fallback_script)
        self.assertEqual(result.returncode, 0, result.stderr)

        explicit_script = """
local ffi = require("ffi")
local called = {}
local version = %r
local function fake_library()
    return setmetatable({ Rget_version = function() return version end }, {
        __index = function() return function() end end,
    })
end
ffi.load = function(name)
    called[#called + 1] = name
    if name == "/custom/libraven.so" then return fake_library() end
    error("unexpected candidate")
end
require("raven.raw")
if #called ~= 1 or called[1] ~= "/custom/libraven.so" then
    io.stderr:write("explicit order: " .. table.concat(called, ","))
    os.exit(3)
end
""" % version
        result = run_lua(explicit_script, {"RAVEN_LIBRARY": "/custom/libraven.so"})
        self.assertEqual(result.returncode, 0, result.stderr)

        missing_version = """
local ffi = require("ffi")
ffi.load = function() return {} end
local ok, err = pcall(require, "raven.raw")
if ok then os.exit(2) end
local text = tostring(err)
if not text:find("missing or incompatible Rget_version", 1, true)
        or not text:find("RAVEN_LIBRARY", 1, true) then
    io.stderr:write(text)
    os.exit(3)
end
"""
        result = run_lua(missing_version)
        self.assertEqual(result.returncode, 0, result.stderr)

    def test_generated_raw_loads_real_library(self):
        luajit = shutil.which("luajit")
        if luajit is None:
            self.skipTest("luajit not installed")
        candidates = [
            os.environ.get("RAVEN_LIBRARY"),
            os.path.join(ROOT, ".ci", "raven-shared", "lib", "libraven.so"),
            os.path.join(ROOT, "Raven", "build-shared", "libraven.so"),
        ]
        library = next((path for path in candidates if path and os.path.exists(path)), None)
        if library is None:
            self.skipTest("libraven.so not built")
        env = os.environ.copy()
        env["RAVEN_LIBRARY"] = library
        result = subprocess.run(
            [luajit, "-e", 'require("raven.raw"); io.write("loaded")'],
            cwd=os.path.join(ROOT, "bindings", "luajit"), env=env,
            capture_output=True, text=True)
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertIn("loaded", result.stdout)

    def test_handwritten_names_match_classes_lua_and_reject_overlap(self):
        parsed = lua.parse_classes_lua()
        self.assertEqual(set(parsed), lua.HANDWRITTEN)
        self.assertIn("ListView", parsed)
        self.assertIn("TreeItem", parsed)
        self.assertEqual(parsed["ProgressBar"]["widget_type"], "R_WIDGET_PROGRESSBAR")
        self.assertNotIn("Progressbar", self.generated_map())
        self.assertEqual(
            [base for base, _spec in lua._collect_specs(self.api)
             if lua.key(lua.camel(base)) == lua.key("ProgressBar")], [])
        with mock.patch.object(lua, "HANDWRITTEN", set(lua.HANDWRITTEN) - {"Label"}):
            with self.assertRaisesRegex(ValueError, "Label"):
                lua.validate_handwritten_classes()
        specs = {"Label": {
            "base": "Widget", "properties": {}, "methods": {}, "events": {},
        }}
        with self.assertRaisesRegex(ValueError, "both hand-written and generated"):
            lua.validate_class_collisions(specs, handwritten=parsed)

    def test_class_collision_checks_and_documented_overrides(self):
        parsed = lua.parse_classes_lua()
        with self.assertRaisesRegex(ValueError, "property/method collision"):
            lua.validate_class_collisions({
                "Demo": {
                    "base": "Widget",
                    "properties": {"x": {}},
                    "methods": {"x": {}},
                    "events": {},
                }
            }, handwritten=parsed)
        with self.assertRaisesRegex(ValueError, "collides"):
            lua.validate_class_collisions({
                "Demo": {
                    "base": "Widget",
                    "properties": {},
                    "methods": {"x": {}},
                    "events": {"change": {"method": "x"}},
                }
            }, handwritten=parsed)
        with self.assertRaisesRegex(ValueError, "overrides an inherited member"):
            lua.validate_class_collisions({
                "Demo": {
                    "base": "Widget",
                    "properties": {},
                    "methods": {"focus": {}},
                    "events": {},
                }
            }, handwritten=parsed)
        with self.assertRaisesRegex(ValueError, "overrides an inherited member"):
            lua.validate_class_collisions({
                "Demo": {
                    "base": "Widget",
                    "properties": {"hovered": {}},
                    "methods": {},
                    "events": {},
                }
            }, handwritten=parsed)
        # Explicit identical Spacer.set_size override is allowed.
        lua.validate_class_collisions({
            "Spacer": {
                "base": "Widget",
                "properties": {},
                "methods": {"set_size": {
                    "fn": "Rspacer_set_size",
                    "args": ["number", "number"],
                }},
                "events": {},
            }
        }, handwritten=parsed)

        with self.assertRaisesRegex(ValueError, "both hand-written and generated"):
            lua.validate_class_collisions({
                "progressbar": {
                    "base": "Widget",
                    "widget_type": "R_WIDGET_OTHER",
                    "properties": {}, "methods": {}, "events": {},
                }
            }, handwritten=parsed)
        with self.assertRaisesRegex(ValueError, "duplicate widget_type R_WIDGET_LABEL"):
            lua.validate_class_collisions({
                "Demo": {
                    "base": "Widget",
                    "widget_type": "R_WIDGET_LABEL",
                    "properties": {}, "methods": {}, "events": {},
                }
            }, handwritten=parsed)

        api = synthetic_api(enums=[demo_enum()], functions=[
            cparse.Function("Rdemo_get_x", "int",
                            [cparse.Param("Rid", "widget")], "", "h"),
            cparse.Function("Rdemo_x", "void",
                            [cparse.Param("Rid", "widget")], "", "h"),
        ])
        with self.assertRaisesRegex(ValueError, "property/method name collision"):
            lua.extract(api.functions, "DEMO", api)

        api = synthetic_api(enums=[demo_enum()], functions=[
            cparse.Function("Rdemo_get_x", "int",
                            [cparse.Param("Rid", "widget")], "", "h"),
            cparse.Function("Rdemo_is_x", "int",
                            [cparse.Param("Rid", "widget")], "", "h"),
        ])
        with self.assertRaisesRegex(ValueError, "duplicate property x"):
            lua.extract(api.functions, "DEMO", api)

    def test_real_generated_specs_pass_collision_checks_and_rename_chart(self):
        text = self.generated_text()
        self.assertIn("return {", text)
        specs = self.generated_map()
        emitted = {name: spec for name, spec in specs.items()}
        lua.validate_class_collisions(emitted)
        chart = specs["Chart"]["properties"]
        self.assertNotIn("hovered", chart)
        self.assertNotIn("fill", chart)
        self.assertIn("hovered_index", chart)
        self.assertIn("fill_area", chart)

    def test_event_descriptors_and_removed_any_args(self):
        specs = self.generated_map()
        for class_name, spec in specs.items():
            for event_name, event in spec["events"].items():
                self.assertNotIn("any", event["args"],
                                 "%s.%s" % (class_name, event_name))
        self.assertEqual(specs["Custom"]["events"], {})
        self.assertNotIn("Rcustom_set_paint_callback",
                         lua.generated_event_functions(self.api))
        self.assertIn("Rcustom_set_paint_callback", lua.LUA_RAW_ONLY)
        self.assertIn("Rcustom_set_measure_callback", lua.LUA_RAW_ONLY)
        self.assertIn("Rlist_view_set_item_color_callback", lua.LUA_HANDWRITTEN_EVENTS)
        self.assertNotIn("Rlist_view_set_item_color_callback", lua.LUA_RAW_ONLY)
        self.assertEqual(specs["Table"]["events"]["cell_color"]["returns"], "color")
        self.assertEqual(specs["Table"]["events"]["cell_color"]["color_outputs"],
                         ["r", "g", "b", "a"])
        self.assertEqual(specs["Table"]["events"]["cell_color"]["args"],
                         ["index", "index"])
        self.assertEqual(specs["TextEditor"]["events"]["hover"]["args"],
                         ["index", "index"])
        self.assertEqual(specs["DiffView"]["events"]["line_clicked"]["args"],
                         ["enum:RDiffSide", "int", "bool"])
        self.assertEqual(specs["Table"]["events"]["sort"]["args"],
                         ["index", "bool"])
        self.assertEqual(specs["Chart"]["events"]["slice_clicked"]["args"],
                         ["index", "bool"])
        self.assertEqual(specs["Table"]["methods"]["set_cell"]["args"],
                         ["index", "index", "string"])
        self.assertEqual(specs["Table"]["methods"]["add_row"]["returns"], "index")
        self.assertEqual(specs["Chart"]["methods"]["add_slice"]["returns"], "index")
        self.assertEqual(specs["Chart"]["methods"]["get_cell"]["args"],
                         ["index", "index"])
        self.assertEqual(specs["Plot"]["methods"]["set_series_color"]["args"][0],
                         "index")
        self.assertEqual(specs["Timeline"]["methods"]["add_track"]["returns"], "index")
        self.assertTrue(specs["Timeline"]["methods"]["add_track"].get("id_return"))
        self.assertEqual(specs["Timeline"]["methods"]["set_track_name"]["id_args"], [1])
        self.assertEqual(specs["Timeline"]["methods"]["get_track"]["args"], ["index"])
        self.assertEqual(specs["TileView"]["methods"]["set_selected"]["args"],
                         ["index", "bool"])
        self.assertEqual(specs["Table"]["properties"]["selected"]["kind"], "index")
        self.assertEqual(specs["Chart"]["properties"]["hovered_index"]["kind"],
                         "index")
        self.assertEqual(specs["Table"]["events"]["cell_edited"]["returns"], "accept")
        self.assertEqual(specs["NodeGraph"]["events"]["connect"]["returns"], "accept")
        for class_name, event_name in (
                ("TabView", "close"), ("DockArea", "close")):
            self.assertEqual(specs[class_name]["events"][event_name]["returns"], "close")
        self.assertEqual(specs["TextEditor"]["events"]["hover"]["returns"], "string")
        self.assertEqual(specs["TileView"]["events"]["drag_data"]["returns"], "string")
        self.assertEqual(specs["SystemWebView"]["events"]["event"]["args"],
                         ["enum:RSystemWebViewEvent"])
        self.assertEqual(specs["DiffView"]["events"]["line_clicked"]["args"][0],
                         "enum:RDiffSide")
        self.assertEqual(specs["TreeView"]["events"]["selection_changed"]["args"],
                         ["widget"])
        self.assertEqual(specs["TabView"]["events"]["close"]["args"],
                         ["index", "widget"])
        self.assertEqual(specs["DockArea"]["events"]["close"]["args"], ["widget"])
        text = self.generated_text()
        self.assertNotIn("allow_close", text)

    def test_integer_returning_callback_without_descriptor_fails(self):
        callback = cparse.Callback(
            "RBadCallback", "int",
            [cparse.Param("Rid", "sender"), cparse.Param("void*", "user_data")],
            "", "h")
        setter = cparse.Function(
            "Rdemo_set_bad_callback", "void",
            [cparse.Param("Rid", "widget"),
             cparse.Param("RBadCallback", "callback"),
             cparse.Param("void*", "user_data")], "", "h")
        api = synthetic_api(functions=[setter], callbacks=[callback],
                            enums=[demo_enum()])
        with self.assertRaisesRegex(ValueError, "explicit return descriptor"):
            lua.extract([setter], "DEMO", api)

    def test_property_method_filtering_and_returns(self):
        specs = self.generated_map()
        for class_name, spec in specs.items():
            for prop_name, prop in spec["properties"].items():
                self.assertNotIn(prop.get("kind"), (None, "any"),
                                 "%s.%s" % (class_name, prop_name))
            for method_name, method in spec["methods"].items():
                self.assertNotIn("any", method.get("args", []),
                                 "%s.%s" % (class_name, method_name))
                self.assertNotEqual(method.get("returns"), "any",
                                    "%s.%s" % (class_name, method_name))
        self.assertNotIn("effect", specs["Border"]["properties"])
        self.assertNotIn("native_handle", specs["SystemWebView"]["properties"])
        self.assertEqual(specs["TreeView"]["properties"]["selected_item"], {
            "get": "Rtree_view_get_selected_item",
            "set": "Rtree_view_set_selected_item",
            "kind": "tree_item",
        })
        self.assertEqual(specs["TreeView"]["properties"]["item_count"]["kind"], "int")
        self.assertNotIn("get_node_user_data", specs["NodeGraph"]["methods"])
        self.assertEqual(specs["BlockEditor"]["methods"]["save"]["returns"], "string")
        self.assertEqual(specs["DockArea"]["methods"]["save_layout"]["returns"], "string")
        self.assertEqual(specs["BlockEditor"]["properties"]["view"]["kind"], "table")

    def test_media_player_and_tree_graph_id_metadata(self):
        parsed = lua.parse_classes_lua()
        self.assertIn("MediaPlayer", lua.HANDWRITTEN)
        player = parsed["MediaPlayer"]
        self.assertIsNone(player["base"])
        self.assertIsNone(player["widget_type"])
        self.assertIn("video_size", player["properties"])
        self.assertIn("state", player["properties"])
        self.assertIn("is_valid", player["methods"])
        self.assertIn("destroy", player["methods"])
        self.assertEqual(player["events"], {})
        self.assertIn("code_copy", parsed["Label"]["properties"])

        specs = self.generated_map()
        self.assertEqual(specs["VideoView"]["properties"]["player"], {
            "get": "Rvideo_view_get_player",
            "kind": "media_player",
        })
        self.assertEqual(
            lua.RID_RETURN_PROPERTIES["Rvideo_view_get_player"],
            "media_player")
        generated = self.generated_text()
        self.assertIn(
            '["player"] = { get = { fn = "Rvideo_view_get_player" }, '
            'kind = "media_player" }', generated)

        graph = specs["NodeGraph"]
        self.assertEqual(graph["methods"]["add_group"], {
            "fn": "Rnode_graph_add_group",
            "args": ["string", "number", "number", "number", "number"],
            "returns": "index",
            "id_return": True,
        })
        self.assertEqual(graph["methods"]["get_group"], {
            "fn": "Rnode_graph_get_group",
            "args": ["index"],
            "returns": "index",
            "id_return": True,
        })
        self.assertEqual(graph["methods"]["get_group_at"], {
            "fn": "Rnode_graph_get_group_at",
            "args": ["number", "number"],
            "returns": "index",
            "id_return": True,
        })
        for name in ("remove_group", "set_group_title", "get_group_title",
                     "set_group_rect", "set_group_color", "is_group_selected"):
            self.assertEqual(graph["methods"][name]["args"][0], "index", name)
            self.assertIn(1, graph["methods"][name]["id_args"], name)
        for name in ("group_changed", "group_removed"):
            self.assertEqual(graph["events"][name]["args"], ["index"], name)
            self.assertEqual(graph["events"][name]["id_args"], [1], name)

        tree = specs["TreeTable"]
        self.assertEqual(tree["properties"]["selected_node"], {
            "get": "Rtree_table_get_selected_node",
            "kind": "index",
            "id": True,
        })
        for name in ("add_node", "insert_node", "get_child", "get_parent",
                     "get_row_node"):
            method = tree["methods"][name]
            self.assertEqual(method["returns"], "index", name)
            self.assertTrue(method.get("id_return"), name)
        self.assertEqual(tree["methods"]["add_node"]["args"],
                         ["int", "string"])
        self.assertEqual(tree["methods"]["insert_node"]["args"],
                         ["int", "index", "string"])
        self.assertEqual(tree["methods"]["move_node"]["args"],
                         ["index", "int", "index"])
        self.assertEqual(tree["methods"]["move_node"]["id_args"], [1])
        self.assertEqual(tree["methods"]["get_child"]["args"],
                         ["int", "index"])
        self.assertEqual(tree["methods"]["get_row_node"]["args"], ["index"])
        self.assertEqual(tree["methods"]["get_node_row"], {
            "fn": "Rtree_table_get_node_row",
            "args": ["index"],
            "id_args": [1],
            "returns": "index",
        })
        self.assertNotIn("id_return", tree["methods"]["get_node_row"])
        self.assertEqual(tree["methods"]["set_node_cell"]["args"],
                         ["index", "index", "string"])
        self.assertEqual(tree["methods"]["set_node_cell"]["id_args"], [1])
        self.assertEqual(tree["methods"]["get_node_cell"]["args"],
                         ["index", "index"])
        self.assertEqual(tree["methods"]["get_node_cell"]["id_args"], [1])
        self.assertEqual(tree["methods"]["set_expanded"]["id_args"], [1])
        self.assertEqual(tree["events"]["expanded"]["args"],
                         ["index", "bool"])
        self.assertEqual(tree["events"]["expanded"]["id_args"], [1])
        # Root-node sentinels (0) remain plain int parameters.
        self.assertEqual(tree["methods"]["get_child_count"]["args"], ["int"])
        self.assertEqual(tree["methods"]["expand_all"]["args"], ["int"])
        self.assertEqual(tree["methods"]["collapse_all"]["args"], ["int"])
        self.assertEqual(tree["methods"]["select_node"]["args"], ["int"])
        self.assertEqual(tree["methods"]["refresh"]["args"], ["int"])

    def test_thirteen_rid_return_methods_are_explicit_widget_returns(self):
        specs = self.generated_map()
        expected = {
            ("DockArea", "float_panel"),
            ("DockArea", "get_panel_window"),
            ("Menu", "add_menu"),
            ("Menu", "add_item"),
            ("Menu", "add_separator"),
            ("Menu", "add_header"),
            ("MenuBar", "add_divider"),
            ("NodeGraph", "get_node_content"),
            ("TabView", "get_tab"),
            ("TreeView", "add_item"),
            ("TreeView", "get_item"),
            ("TreeView", "get_selection"),
            ("TreeView", "get_item_at"),
        }
        actual = {
            (class_name, method_name)
            for class_name, spec in specs.items()
            for method_name, method in spec["methods"].items()
            if method.get("returns") == "widget"
        }
        self.assertEqual(actual, expected)
        self.assertEqual(len(lua.RID_RETURN_METHODS), 13)

    def test_generated_classes_lua_contains_every_generated_class_and_smoke_registration(self):
        specs = self.generated_map()
        self.assertEqual(len(specs), 49)
        path = os.path.join(
            ROOT, "bindings", "luajit", "raven", "generated_classes.lua")
        with open(path, encoding="utf-8") as handle:
            text = handle.read()
        keys = set(re.findall(r"^\t([A-Za-z_]\w*) = \{", text, re.MULTILINE))
        self.assertEqual(keys, set(specs))
        smoke_path = os.path.join(
            ROOT, "bindings", "luajit", "tests", "generated_classes_test.lua")
        with open(smoke_path, encoding="utf-8") as handle:
            smoke = handle.read()
        for name in sorted(specs):
            self.assertIn('"%s"' % name, smoke, name)
        run_path = os.path.join(
            ROOT, "bindings", "luajit", "tests", "run.lua")
        with open(run_path, encoding="utf-8") as handle:
            self.assertIn("tests.generated_classes_test", handle.read())

    def test_out_metadata_and_empty_guards_are_explicit(self):
        specs = self.generated_map()
        for class_name, spec in specs.items():
            for prop_name, prop in spec["properties"].items():
                if "out" in prop:
                    scalars, _names, _fn, out_kinds = prop["out"]
                    self.assertEqual(len(out_kinds), len(scalars),
                                     "%s.%s" % (class_name, prop_name))
                    self.assertNotIn("any", out_kinds,
                                     "%s.%s" % (class_name, prop_name))
        editor = specs["TextEditor"]["properties"]
        self.assertEqual(editor["cursor"]["out"][3], ["index", "index"])
        self.assertEqual(editor["selection"]["out"][3],
                         ["index", "index", "index", "index"])
        self.assertEqual(editor["selection"]["out_result"], "selected")
        rich = specs["RichTextEditor"]
        self.assertEqual(rich["properties"]["selection"]["out"][3],
                         ["index", "index", "index", "index"])
        for name in ("get_paragraph_text", "get_paragraph_block",
                     "get_paragraph_indent"):
            self.assertEqual(rich["methods"][name]["args"], ["index"], name)
        self.assertEqual(rich["methods"]["get_style_at"]["args"],
                         ["index", "index"])
        self.assertEqual(rich["methods"]["set_selection"]["args"],
                         ["index", "index", "index", "index"])
        date_picker = specs["DatePicker"]["properties"]
        self.assertEqual(date_picker["selection"]["out_result"], "selected")
        self.assertEqual(date_picker["selection_instants"]["out_result"],
                         "selected")
        self.assertEqual(specs["DatePicker"]["properties"]["date"]["out"][3],
                         ["int", "int", "int"])
        self.assertEqual(specs["Chart"]["properties"]["range"]["out"][3],
                         ["number", "number"])
        self.assertEqual(specs["Image"]["properties"]["frame"]["empty_count_fn"],
                         "Rimage_get_frame_count")
        self.assertEqual(specs["TabView"]["properties"]["active"]["empty_count_fn"],
                         "Rtab_view_get_tab_count")
        self.assertEqual(specs["PdfView"]["properties"]["page"]["empty_count_fn"],
                         "Rpdf_view_get_page_count")
        self.assertEqual(specs["TreeView"]["methods"]["add_item"]["args"][0],
                         "tree_item")
        self.assertEqual(specs["TreeView"]["methods"]["scroll_to_item"]["args"],
                         ["tree_item"])
        self.assertEqual(specs["TreeView"]["methods"]["set_drop_highlight"]["args"][0],
                         "tree_item_or_zero")
        self.assertEqual(specs["Menu"]["methods"]["open"]["args"][0], "window")

    def test_unsupported_out_field_kinds_omit_property(self):
        api = synthetic_api(enums=[demo_enum()], functions=[
            cparse.Function(
                "Rdemo_get_big", "void",
                [cparse.Param("Rid", "widget"),
                 cparse.Param("uint64_t*", "count")], "", "h"),
            cparse.Function(
                "Rdemo_get_small", "void",
                [cparse.Param("Rid", "widget"),
                 cparse.Param("int*", "count")], "", "h"),
        ])
        props, _methods, _events = lua.extract(api.functions, "DEMO", api)
        self.assertNotIn("big", props)
        self.assertEqual(props["small"]["out"][3], ["int"])
        text = lua.generate(self.copy_api())["luajit/raven/generated_classes.lua"]
        self.assertNotIn("out_kinds = { \"any\"", text)

    def test_callback_bool_params_are_audited_in_generated_specs(self):
        self.assertEqual(lua.CALLBACK_BOOL_PARAMS, {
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
        })
        specs = self.generated_map()
        self.assertEqual(specs["Table"]["events"]["sort"]["args"], ["index", "bool"])
        self.assertEqual(specs["Chart"]["events"]["slice_clicked"]["args"],
                         ["index", "bool"])
        self.assertEqual(specs["DiffView"]["events"]["line_clicked"]["args"],
                         ["enum:RDiffSide", "int", "bool"])

    def test_generation_validates_handwritten_and_inventory(self):
        with mock.patch.object(lua, "HANDWRITTEN", set(lua.HANDWRITTEN) - {"Button"}):
            with self.assertRaisesRegex(ValueError, "Button"):
                lua.validate_callback_inventory(self.api)
        stale = set(lua.INDEX_RETURNS) | {"Rbad_index_return"}
        with mock.patch.object(lua, "INDEX_RETURNS", stale):
            with self.assertRaisesRegex(ValueError, "INDEX_RETURNS names missing function"):
                lua.validate_callback_inventory(self.api)
        bad_param = dict(lua.INDEX_PARAMS)
        bad_param["Rtable_get_column_header"] = {"not_a_parameter"}
        with mock.patch.object(lua, "INDEX_PARAMS", bad_param):
            with self.assertRaisesRegex(ValueError, "has no parameter not_a_parameter"):
                lua.validate_callback_inventory(self.api)
        stale_props = dict(lua.RID_RETURN_PROPERTIES)
        stale_props["Rmissing_getter"] = "tree_item"
        with mock.patch.object(lua, "RID_RETURN_PROPERTIES", stale_props):
            with self.assertRaisesRegex(ValueError, "RID_RETURN_PROPERTIES names missing function"):
                lua.validate_callback_inventory(self.api)
        bad_props = dict(lua.RID_RETURN_PROPERTIES)
        bad_props["Rvideo_view_get_player"] = "bogus"
        with mock.patch.object(lua, "RID_RETURN_PROPERTIES", bad_props):
            with self.assertRaisesRegex(
                    ValueError,
                    "RID_RETURN_PROPERTIES entry Rvideo_view_get_player "
                    "has unknown handle kind"):
                lua.validate_callback_inventory(self.api)
        stale_methods = dict(lua.RID_RETURN_METHODS)
        stale_methods["Rmissing_method"] = "widget"
        with mock.patch.object(lua, "RID_RETURN_METHODS", stale_methods):
            with self.assertRaisesRegex(ValueError, "RID_RETURN_METHODS names missing function"):
                lua.validate_callback_inventory(self.api)
        wrong_return_methods = dict(lua.RID_RETURN_METHODS)
        wrong_return_methods["Rmenu_set_title"] = "widget"
        with mock.patch.object(lua, "RID_RETURN_METHODS", wrong_return_methods):
            with self.assertRaisesRegex(ValueError, "RID_RETURN_METHODS entry Rmenu_set_title returns"):
                lua.validate_callback_inventory(self.api)
        unknown_kind_methods = dict(lua.RID_RETURN_METHODS)
        unknown_kind_methods["Rmenu_add_item"] = "bogus"
        with mock.patch.object(lua, "RID_RETURN_METHODS", unknown_kind_methods):
            with self.assertRaisesRegex(ValueError, "RID_RETURN_METHODS entry Rmenu_add_item has unknown handle kind"):
                lua.validate_callback_inventory(self.api)

    def test_documented_boolean_metadata_in_generated_specs(self):
        specs = self.generated_map()
        params = lua.boolean_params()
        returns = lua.boolean_returns()
        for entry in (
                ("Rspin_box_set_buttons", "buttons"),
                ("Rtab_view_set_documents", "documents"),
                ("Rheader_bar_set_title_notch", "notch"),
                ("Risland_set_attached", "attached"),
                ("Rplot_set_axis_grid", "grid")):
            self.assertIn(entry, params)
        self.assertIn("Rspin_box_get_buttons", returns)
        self.assertEqual(specs["SpinBox"]["properties"]["buttons"], {
            "get": "Rspin_box_get_buttons",
            "set": "Rspin_box_set_buttons",
            "kind": "bool",
        })
        self.assertEqual(specs["TabView"]["properties"]["documents"],
                         {"set": "Rtab_view_set_documents", "kind": "bool"})
        self.assertEqual(specs["HeaderBar"]["properties"]["title_notch"],
                         {"set": "Rheader_bar_set_title_notch", "kind": "bool"})
        self.assertEqual(specs["Island"]["properties"]["attached"],
                         {"set": "Risland_set_attached", "kind": "bool"})
        self.assertEqual(specs["Plot"]["methods"]["set_axis_grid"]["args"],
                         ["enum:RPlotAxis", "bool"])
        # Lua consumes the shared audited tables with no local extras.
        self.assertEqual(params, set(shared.BOOLEAN_PARAMS))
        self.assertEqual(returns, set(shared.BOOLEAN_RETURN_FUNCTIONS))
        self.assertFalse(hasattr(lua, "LUA_EXTRA_BOOLEAN_PARAMS"))
        self.assertFalse(hasattr(lua, "LUA_EXTRA_BOOLEAN_RETURNS"))
        with mock.patch.object(
                shared, "BOOLEAN_PARAMS",
                set(shared.BOOLEAN_PARAMS)
                | {("Rmissing_set", "enabled")}):
            with self.assertRaisesRegex(ValueError, "Rmissing_set"):
                lua.validate_boolean_metadata(self.api)
        with mock.patch.object(
                shared, "BOOLEAN_RETURN_FUNCTIONS",
                set(shared.BOOLEAN_RETURN_FUNCTIONS) | {"Rmissing_is"}):
            with self.assertRaisesRegex(ValueError, "Rmissing_is"):
                lua.validate_boolean_metadata(self.api)

    def test_integer_scalar_kinds_emit_int_not_number(self):
        functions = {f.name: f for f in self.api.functions}
        seen = set()
        for function in self.api.functions:
            for param in function.params:
                kind, detail = cparse.classify(param.ctype, self.api)
                if kind != "scalar":
                    continue
                expected = "number" if detail in ("float", "double") else (
                    "widget" if detail == "id" else "int")
                self.assertEqual(lua.arg_kind(param, self.api), expected,
                                 "%s(%s)" % (function.name, param.name))
                seen.add(detail)
        self.assertEqual(seen, {"double", "float", "id", "int", "size_t", "uint32"})
        for ctype in ("int", "size_t", "uint32_t", "uint8_t", "char"):
            self.assertEqual(
                lua.arg_kind(cparse.Param(ctype, "value"), self.api), "int",
                ctype)
        for ctype in ("uint64_t", "uintptr_t"):
            self.assertEqual(
                lua.arg_kind(cparse.Param(ctype, "value"), self.api), "any",
                ctype)
        for ctype in ("float", "double"):
            self.assertEqual(
                lua.arg_kind(cparse.Param(ctype, "value"), self.api), "number",
                ctype)

        specs = self.generated_map()
        for class_name, spec in specs.items():
            for method_name, method in spec["methods"].items():
                fn = functions[method["fn"]]
                params = fn.params[1:]
                self.assertEqual(len(method["args"]), len(params),
                                 "%s.%s" % (class_name, method_name))
                for position, (arg_kind, param) in enumerate(
                        zip(method["args"], params), 1):
                    kind, detail = cparse.classify(param.ctype, self.api)
                    if arg_kind == "number":
                        self.assertEqual(kind, "scalar",
                                         "%s.%s arg %d" % (class_name, method_name, position))
                        self.assertIn(detail, ("float", "double"),
                                      "%s.%s arg %d" % (class_name, method_name, position))
                    elif kind == "scalar" and detail not in ("float", "double", "id"):
                        self.assertIn(arg_kind, ("bool", "index", "int"),
                                      "%s.%s arg %d" % (class_name, method_name, position))
            for prop_name, prop in spec["properties"].items():
                if prop.get("kind") == "number":
                    if "get" in prop:
                        function = functions[prop["get"]]
                        kind, detail = cparse.classify(function.ret, self.api)
                        self.assertEqual(kind, "scalar", "%s.%s get" % (class_name, prop_name))
                        self.assertIn(detail, ("float", "double"),
                                      "%s.%s get" % (class_name, prop_name))
                    if "set" in prop:
                        function = functions[prop["set"]]
                        param = function.params[1]
                        kind, detail = cparse.classify(param.ctype, self.api)
                        self.assertEqual(kind, "scalar", "%s.%s set" % (class_name, prop_name))
                        self.assertIn(detail, ("float", "double"),
                                      "%s.%s set" % (class_name, prop_name))
            for event_name, event in spec["events"].items():
                cb = self.api.callback(event["ctype"])
                cargs = list(cb.params[1:])
                if cargs and cargs[-1].ctype == "void*":
                    cargs = cargs[:-1]
                outputs = event.get("color_outputs") or []
                if outputs:
                    cargs = cargs[:-len(outputs)]
                self.assertEqual(len(event["args"]), len(cargs),
                                 "%s.%s" % (class_name, event_name))
                for position, (arg_kind, param) in enumerate(
                        zip(event["args"], cargs), 1):
                    if arg_kind == "number":
                        kind, detail = cparse.classify(param.ctype, self.api)
                        self.assertEqual(kind, "scalar",
                                         "%s.%s arg %d" % (class_name, event_name, position))
                        self.assertIn(detail, ("float", "double"),
                                      "%s.%s arg %d" % (class_name, event_name, position))

        self.assertEqual(specs["DatePicker"]["methods"]["set_date"]["args"],
                         ["int", "int", "int"])
        self.assertEqual(specs["TimePicker"]["methods"]["set_time"]["args"],
                         ["int", "int", "int"])
        self.assertEqual(specs["UniformGrid"]["properties"]["columns"]["kind"], "int")

    def test_generate_validates_shared_metadata(self):
        import bindgen
        stale_boolean = set(shared.BOOLEAN_RETURN_FUNCTIONS) | {"Rmissing_boolean"}
        with mock.patch.object(shared, "BOOLEAN_RETURN_FUNCTIONS", stale_boolean):
            with self.assertRaisesRegex(ValueError, "Rmissing_boolean"):
                lua.generate(self.api)
            with self.assertRaisesRegex(ValueError, "Rmissing_boolean"):
                bindgen.run(["luajit_classes"], ROOT)
        stale_nullable = set(shared.NULLABLE_CSTR_RETURNS) | {"Rmissing_cstr"}
        with mock.patch.object(shared, "NULLABLE_CSTR_RETURNS", stale_nullable):
            with self.assertRaisesRegex(ValueError, "Rmissing_cstr"):
                lua.generate(self.api)
            with self.assertRaisesRegex(ValueError, "Rmissing_cstr"):
                bindgen.run(["luajit_classes"], ROOT)
        missing_nullable = set(shared.NULLABLE_CSTR_RETURNS) - {
            "Rwindow_get_text_input_text"}
        with mock.patch.object(shared, "NULLABLE_CSTR_RETURNS", missing_nullable):
            with self.assertRaisesRegex(ValueError, "Rwindow_get_text_input_text"):
                lua.generate(self.api)
        self.assertIn("return {", lua.generate(self.api)["luajit/raven/generated_classes.lua"])


if __name__ == "__main__":
    unittest.main()
