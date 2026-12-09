"""LuaJIT: the declarations for its FFI, which reads C."""

from cparse import classify


# They can call back into Lua, and so must be called from interpreted code.
PUMPS = ("Rdraw_frame", "Rwait_frame", "Rpoll_events", "Rdialog_run", "Rmessage_box",
         "Rfile_dialog_open", "Rfile_dialog_save", "Rfile_dialog_select_folder",
         "Rwindow_close", "Rwindow_set_size",
         "Rwindow_inject_mouse_move", "Rwindow_inject_mouse_button",
         "Rwindow_inject_mouse_wheel", "Rwindow_inject_key", "Rwindow_inject_text",
         "Rwindow_inject_drag", "Rwindow_inject_drop",
         "Raction_fire", "Rwidget_destroy", "Rwidget_set_attribute", "Rshutdown")


USED_ENUMS = ("RVisibility", "RHAlign", "RVAlign", "RTextAlign", "RButtonStyle",
              "RCheckboxStyle", "ROrientation", "RBackdrop", "RWidgetType")


def enum_aliases(enum):
    """The short names of an enumeration: R_BUTTON_PRIMARY -> primary."""
    parts = []
    for name, value, doc in enum.items:
        text = name[2:] if name.startswith("R_") else name
        parts.append(text.split("_"))
    common = 0
    if parts:
        for column in range(min(len(p) for p in parts)):
            word = parts[0][column]
            if any(p[column] != word for p in parts[1:]):
                break
            common = column + 1
    aliases = {}
    used = set()
    for (name, value, doc), words in zip(enum.items, parts):
        short = "_".join(words[common:]) or "_".join(words)
        short = short.lower()
        if short in used:
            short = (name[2:] if name.startswith("R_") else name).lower()
        used.add(short)
        aliases[short] = value
    return aliases


def c_decl(ctype, name):
    return "%s %s" % (ctype.replace("*const*", "* const*"), name)


def generate(api):
    out = []
    w = out.append
    w("-- Raven for LuaJIT.")
    w("--")
    w("-- Generated from the C headers by tools/bindgen (Raven %s): do not edit." % api.version)
    w("--")
    w("-- The FFI of LuaJIT reads C: these are the declarations of the public")
    w("-- headers, and the module is the library itself. Enumerations are numbers,")
    w("-- found both in the module (raven.R_WIDGET_BUTTON) and as strings where a")
    w("-- parameter has the type of the enumeration. A Lua function passes where")
    w("-- a callback is expected; keep it referenced while the library may call it.")
    w("--")
    w("-- This is the raw layer: require(\"raven\") is the object API built on it.")
    w("--")
    w("-- LuaJIT may not run a Lua callback from a C function that compiled code")
    w("-- called (\"PANIC: bad callback\"). The functions that run the events, and so")
    w("-- the callbacks (Rdraw_frame, Rwait_frame, Rpoll_events, the dialogs), are")
    w("-- called here through Lua functions the compiler leaves alone: the loop that")
    w("-- calls them runs in the interpreter, the callbacks are compiled as usual.")
    w("--")
    w("--   local r = require(\"raven.raw\")")
    w("--   r.Rinit(r.R_BACKEND_VULKAN)")
    w("--   local xml = [[<Window Title=\"Hi\"><Button Text=\"Quit\" OnClicked=\"quit\"/></Window>]]")
    w("--   r.Rwindow_create_from_xml(xml, #xml)")
    w("--   local quit = require(\"ffi\").cast(\"RActionCallback\", function() r.Rquit(0) end)")
    w("--   r.Raction_bind(\"quit\", quit, nil)")
    w("--   while r.Rwait_frame(-1.0) ~= 0 do end")
    w("--   r.Rshutdown()")
    w("--")
    w("-- The library is looked for in the RAVEN_LIBRARY environment variable, then")
    w("-- where the system looks (raven.dll, libraven.so).")
    w("")
    w("local ffi = require(\"ffi\")")
    w("")
    w("ffi.cdef[[")
    w("typedef uint32_t Rid;")
    w("typedef uint32_t Ruint;")
    for name in api.opaque:
        w("typedef struct %s %s;" % (name, name))
    for e in api.enums:
        w("typedef enum %s {" % e.name)
        for item, value, doc in e.items:
            w("\t%s = %d," % (item, value))
        w("} %s;" % e.name)
    # structures first: callbacks take pointers to them, and they hold no callback
    for s in api.structs:
        w("typedef struct %s %s;" % (s.name, s.name))
    for c in api.callbacks:
        w("typedef %s (*%s)(%s);" % (c.ret, c.name, ", ".join(c_decl(p.ctype, p.name) for p in c.params) or "void"))
    for s in api.structs:
        w("struct %s {" % s.name)
        for f in s.fields:
            if f.ctype == "fnptr":
                w("\tvoid* %s;" % f.name)
            elif f.array:
                w("\t%s %s[%d];" % (f.ctype, f.name, f.array))
            else:
                w("\t%s;" % c_decl(f.ctype, f.name))
        w("};")
    for f in api.functions:
        w("%s %s(%s);" % (f.ret, f.name, ", ".join(c_decl(p.ctype, p.name) for p in f.params) or "void"))
    w("]]")
    w("")
    w("local library = ffi.load(os.getenv(\"RAVEN_LIBRARY\") or \"raven\")")
    w("")
    w("-- the constants of the headers that are not enumerations")
    w("local constants = {")
    for name, kind, value in api.defines:
        if kind == "str":
            w('\t%s = "%s",' % (name, value))
        elif kind == "id":
            w("\t%s = 0x%08X," % (name, value))
        else:
            w("\t%s = %d," % (name, value))
    w("}")
    w("")
    w("-- the enumerations, with their short names (the object API uses those)")
    w("local enums = {")
    for e in api.enums:
        if e.name not in USED_ENUMS:
            continue
        w("\t%s = {" % e.name)
        w("\t\tvalues = {")
        for name, value, doc in e.items:
            w("\t\t\t%s = %d," % (name, value))
        w("\t\t},")
        aliases = enum_aliases(e)
        w("\t\taliases = {")
        for alias, value in aliases.items():
            w('\t\t\t["%s"] = %d,' % (alias, value))
        w("\t\t},")
        w("\t\tnames = {")
        for alias, value in aliases.items():
            w('\t\t\t[%d] = "%s",' % (value, alias))
        w("\t\t},")
        w("\t},")
    w("}")
    w("")
    w("-- the functions that may call back into Lua: never compiled (see above)")
    w("local pumps = {}")
    w("for _, name in ipairs({ %s }) do" % ", ".join('"%s"' % n for n in PUMPS))
    w("\tlocal fn = library[name]")
    w("\tlocal pump = function(...) return fn(...) end")
    w("\tif jit then jit.off(pump) end")
    w("\tpumps[name] = pump")
    w("end")
    w("")
    w("return setmetatable({ ffi = ffi, C = library, enums = enums }, {")
    w("\t__index = function(_, name)")
    w("\t\tlocal constant = constants[name]")
    w("\t\tif constant ~= nil then return constant end")
    w("\t\tlocal pump = pumps[name]")
    w("\t\tif pump ~= nil then return pump end")
    w("\t\treturn library[name]")
    w("\tend")
    w("})")
    return {"luajit/raven/raw.lua": "\n".join(out)}
