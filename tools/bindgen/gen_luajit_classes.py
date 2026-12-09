"""LuaJIT: declarative class specs for the widgets not hand-written in classes.lua.

The hand-written raven/classes.lua curates the common controls. This generator
emits a spec for every other widget that has a C API, so require("raven") covers
all RWidgetType values without per-widget glue. The runtime consumes these specs
exactly like the hand-written ones; unknown widgets still fall back to Widget.

Heuristics (a small overrides table would refine these):
  set_X(cb, ud)            -> event  X
  set_X(v)  [1 value]      -> property X (set)
  set_X(a, b, ...)         -> method   set_X
  get_X()   [0 args]       -> property X (get)
  get_X(out*, out*, ...)   -> property X (get, out-params)
  get_X(i, ...)            -> method   get_X
  is_X()                   -> property X (get, bool)
  X(...)                   -> method   X

Run:  python3 tools/bindgen/bindgen.py luajit_classes
"""

from cparse import classify


# Curated by hand in raven/classes.lua; not generated here.
HANDWRITTEN = {"LABEL", "BUTTON", "TEXT_INPUT", "CHECKBOX", "SLIDER",
               "PROGRESSBAR", "COMBO_BOX", "LIST_VIEW"}

# C bools are int; these parameter names are treated as booleans.
BOOL_NAMES = {
    "enabled", "expanded", "checked", "visible", "active", "password",
    "read_only", "readonly", "wrap", "selectable", "markdown", "closable",
    "resizable", "topmost", "documents", "multi_select", "multiselect",
    "word_wrap", "editable", "highlight", "focused", "hovered",
}

_FFI = {"uint32": "uint32_t", "uint8": "uint8_t", "uint64": "uint64_t",
        "uintptr": "uintptr_t"}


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


def arg_kind(param, api):
    kind, detail = classify(param.ctype, api)
    if kind == "cstr":
        return "string"
    if kind == "enum":
        return "enum:" + detail
    if kind == "scalar":
        if detail in ("float", "double"):
            return "number"
        if detail == "id":
            return "number"
        if param.name.lower() in BOOL_NAMES:
            return "bool"
        return "number"
    return "any"


def method_args(params, api):
    """Argument kinds for a method, or None when they cannot be marshalled.

    Raw pointers, struct pointers and arrays have no Lua conversion here; the
    object API omits those methods and leaves them to raven.raw.
    """
    kinds = [arg_kind(p, api) for p in params]
    return None if "any" in kinds else kinds


def prop_kind(param, api):
    kind, detail = classify(param.ctype, api)
    if kind == "cstr":
        return "string"
    if kind == "enum":
        return "enum:" + detail
    if kind == "scalar":
        if detail in ("float", "double"):
            return "number"
        if param.name.lower() in BOOL_NAMES:
            return "bool"
        return "number"
    return "any"


def ret_kind(ret, api):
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
        return "number"
    return None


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


def extract(funcs, base, api):
    props, methods, events = {}, {}, {}
    for f in funcs:
        rest = split_prefix(f.name, base)
        if rest is None:
            continue
        params = f.params[1:]  # drop the leading Rid self
        if rest.startswith("set_") and params and is_callback(params[0].ctype, api):
            name = rest[4:]
            if name.endswith("_callback"):
                name = name[:-len("_callback")]
            cb = api.callback(params[0].ctype)
            cargs = list(cb.params[1:])
            if cargs and cargs[-1].ctype == "void*":  # trailing user_data
                cargs = cargs[:-1]
            event = {
                "fn": f.name, "ctype": params[0].ctype,
                "args": [arg_kind(p, api) for p in cargs],
                "method": "on_" + name,
            }
            if cb.ret == "int":  # close-style: 1 = allow, 0 = cancel
                event["returns"] = "allow_close"
            events[name] = event
        elif rest.startswith("set_"):
            name = rest[4:]
            if len(params) == 1:
                entry = props.setdefault(name, {})
                entry["set"] = f.name
                entry.setdefault("kind", prop_kind(params[0], api))
            else:
                args = method_args(params, api)
                if args is not None:
                    methods[rest] = {"fn": f.name, "args": args}
        elif rest.startswith("get_"):
            name = rest[4:]
            if params and all(is_out(p.ctype, api) for p in params):
                props.setdefault(name, {})["out"] = (
                    [out_scalar(p.ctype, api) for p in params],
                    [p.name for p in params],
                    f.name,
                )
            elif len(params) == 0:
                entry = props.setdefault(name, {})
                entry["get"] = f.name
                entry.setdefault("kind", ret_kind(f.ret, api))
            else:
                args = method_args(params, api)
                if args is not None:
                    methods[rest] = {"fn": f.name, "args": args,
                                     "returns": ret_kind(f.ret, api)}
        elif rest.startswith("is_") and len(params) == 0:
            name = rest[3:]
            entry = props.setdefault(name, {})
            entry["get"] = f.name
            entry["kind"] = "bool"
        else:
            args = method_args(params, api)
            if args is not None:
                methods[rest] = {"fn": f.name, "args": args}
    return props, methods, events


def q(text):
    return '"%s"' % text


def lua_list(items):
    return "{ " + ", ".join(q(i) for i in items) + " }"


def render(spec):
    out = []
    w = out.append
    props, methods, events = spec
    for name, p in props.items():
        parts = []
        if "out" in p:
            scalars, names, fn = p["out"]
            parts.append("get = { fn = %s, out = %s, names = %s }"
                         % (q(fn), lua_list(scalars), lua_list(names)))
        else:
            if "get" in p:
                parts.append("get = { fn = %s }" % q(p["get"]))
            if "set" in p:
                parts.append("set = { fn = %s }" % q(p["set"]))
            if p.get("kind"):
                parts.append("kind = %s" % q(p["kind"]))
        w("\t\t\t[%s] = { %s }," % (q(name), ", ".join(parts)))
    return out, methods, events


def generate(api):
    widgets = widget_list(api)
    groups = {}
    for f in api.functions:
        if not f.params or f.params[0].ctype != "Rid":
            continue
        base = find_widget(f.name, widgets)
        if base:
            groups.setdefault(base, []).append(f)

    out = []
    w = out.append
    w("-- Generated by tools/bindgen/gen_luajit_classes.py (Raven %s): do not edit." % api.version)
    w("-- Class specs for the widgets not hand-written in raven/classes.lua. The")
    w("-- runtime builds these lazily, on first use, and unknown widgets fall back")
    w("-- to the base Widget class.")
    w("-- Methods that would need pointer or array marshalling are omitted; use")
    w("-- raven.raw for those C functions.")
    w("return {")
    for base, value in sorted(widgets):
        if base in HANDWRITTEN:
            continue
        funcs = groups.get(base)
        if not funcs:
            continue
        props, methods, events = extract(funcs, base, api)
        if not (props or methods or events):
            continue
        w("\t%s = {" % camel(base))
        w('\t\tbase = "Widget",')
        w('\t\twidget_type = "R_WIDGET_%s",' % base)
        w('\t\ttype_name = "%s",' % base.lower())
        if props:
            w("\t\tproperties = {")
            prop_lines, _, _ = render((props, methods, events))
            out.extend(prop_lines)
            w("\t\t},")
        if methods:
            w("\t\tmethods = {")
            for name, m in methods.items():
                parts = ["fn = %s" % q(m["fn"])]
                if m.get("args"):
                    parts.append("args = %s" % lua_list(m["args"]))
                if m.get("returns"):
                    parts.append("returns = %s" % q(m["returns"]))
                w("\t\t\t[%s] = { %s }," % (q(name), ", ".join(parts)))
            w("\t\t},")
        if events:
            w("\t\tevents = {")
            for name, e in events.items():
                parts = ["fn = %s" % q(e["fn"]), "ctype = %s" % q(e["ctype"]),
                         "args = %s" % lua_list(e["args"]), "method = %s" % q(e["method"])]
                if e.get("returns"):
                    parts.append("returns = %s" % q(e["returns"]))
                w("\t\t\t[%s] = { %s }," % (q(name), ", ".join(parts)))
            w("\t\t},")
        w("\t},")
    w("}")
    return {"luajit/raven/generated_classes.lua": "\n".join(out)}