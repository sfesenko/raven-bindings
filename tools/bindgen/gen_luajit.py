"""LuaJIT: the declarations for its FFI, which reads C."""

import callback_inventory
import gen_luajit_classes
from luajit_pumps import CALLBACK_PUMPS, INDIRECT_PUMPS, PUMPS


def validate_pumps(api):
    """Validate the pump manifest against the parsed public API."""
    functions = {f.name for f in api.functions}
    manifest_symbols = (set(PUMPS) | set(CALLBACK_PUMPS)
                        | set(INDIRECT_PUMPS))
    missing = sorted(name for name in manifest_symbols if name not in functions)
    if missing:
        raise ValueError(
            "Lua: pump manifest names missing from the API: "
            + ", ".join(missing))

    callback_functions = set(callback_inventory.callback_taking_functions(api))
    missing_callbacks = sorted(callback_functions - set(CALLBACK_PUMPS))
    if missing_callbacks:
        raise ValueError(
            "Lua: CALLBACK_PUMPS omits callback-taking API functions: "
            + ", ".join(missing_callbacks))
    extra_callbacks = sorted(set(CALLBACK_PUMPS) - callback_functions)
    if extra_callbacks:
        raise ValueError(
            "Lua: CALLBACK_PUMPS lists non-callback API functions: "
            + ", ".join(extra_callbacks))
    overlap = sorted(set(CALLBACK_PUMPS) & set(INDIRECT_PUMPS))
    if overlap:
        raise ValueError(
            "Lua: CALLBACK_PUMPS and INDIRECT_PUMPS overlap: "
            + ", ".join(overlap))

    missing_pumped_callbacks = sorted(set(CALLBACK_PUMPS) - set(PUMPS))
    if missing_pumped_callbacks:
        raise ValueError(
            "Lua: PUMPS omits callback-taking API functions: "
            + ", ".join(missing_pumped_callbacks))
    missing_indirect = sorted(set(INDIRECT_PUMPS) - set(PUMPS))
    if missing_indirect:
        raise ValueError(
            "Lua: PUMPS omits explicit indirect invokers: "
            + ", ".join(missing_indirect))
    expected = set(CALLBACK_PUMPS) | set(INDIRECT_PUMPS)
    unclassified = sorted(name for name in PUMPS if name not in expected)
    if unclassified:
        raise ValueError(
            "Lua: PUMPS entries must be listed in CALLBACK_PUMPS or "
            "INDIRECT_PUMPS: " + ", ".join(unclassified))
    for name, manifest in (("callback", CALLBACK_PUMPS),
                           ("indirect", INDIRECT_PUMPS)):
        for symbol, rationale in manifest.items():
            if not isinstance(rationale, str) or not rationale.strip():
                raise ValueError(
                    "Lua: pump manifest %s entry %s needs a rationale"
                    % (name, symbol))
            if PUMPS.get(symbol) != rationale:
                raise ValueError(
                    "Lua: pump manifest %s entry %s is not in PUMPS"
                    % (name, symbol))


def lua_string(text):
    """Quote a Python string as a safe Lua string literal."""
    out = []
    for ch in str(text):
        code = ord(ch)
        if ch == "\\":
            out.append("\\\\")
        elif ch == '"':
            out.append('\\"')
        elif ch == "\n":
            out.append("\\n")
        elif ch == "\r":
            out.append("\\r")
        elif ch == "\t":
            out.append("\\t")
        elif code < 32 or code == 127:
            out.append("\\%03d" % code)
        else:
            out.append(ch)
    return '"' + "".join(out) + '"'


def enum_aliases(enum):
    """The short names of an enumeration: R_BUTTON_PRIMARY -> primary."""
    seen_values = {}
    for name, value, doc in enum.items:
        if value in seen_values:
            raise ValueError(
                "Lua: enum %s has duplicate value %d (%s and %s)"
                % (enum.name, value, seen_values[value], name))
        seen_values[value] = name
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
    validate_pumps(api)
    gen_luajit_classes.validate_shared_metadata(api)
    gen_luajit_classes.validate_callback_inventory(api)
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
    w("-- called (\"PANIC: bad callback\"). The functions that can invoke Lua")
    w("-- callbacks (the frame loop, dialogs, input injection, script/test helpers")
    w("-- and callback setters) are called here through Lua functions the compiler")
    w("-- leaves alone: the loop that calls them runs in the interpreter, the")
    w("-- callbacks are compiled as usual.")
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
    w("-- The library is loaded from RAVEN_LIBRARY when it is non-empty, then")
    w("-- from the usual names on Linux, macOS and Windows. A load-time check")
    w("-- refuses a libraven whose Rget_version() does not match these headers.")
    w("")
    w("local ffi = require(\"ffi\")")
    w("")
    w("ffi.cdef[[")
    for typedef_name, typedef_base in api.typedefs.items():
        w("typedef %s %s;" % (typedef_base, typedef_name))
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
            elif f.array is not None:
                w("\t%s %s[%d];" % (f.ctype, f.name, f.array))
            else:
                w("\t%s;" % c_decl(f.ctype, f.name))
        w("};")
    for f in api.functions:
        w("%s %s(%s);" % (f.ret, f.name, ", ".join(c_decl(p.ctype, p.name) for p in f.params) or "void"))
    w("]]")
    w("")
    w("local function load_library()")
    w("\tlocal candidates = {}")
    w("\tlocal explicit = os.getenv(\"RAVEN_LIBRARY\")")
    w("\tif explicit and explicit ~= \"\" then candidates[#candidates + 1] = explicit end")
    w("\tfor _, name in ipairs({ \"raven\", \"libraven.so\", \"libraven.so.0\",")
    w("\t\t\"libraven.dylib\", \"raven.dll\", \"libraven.dll\" }) do")
    w("\t\tcandidates[#candidates + 1] = name")
    w("\tend")
    w("\tlocal tried = {}")
    w("\tfor _, name in ipairs(candidates) do")
    w("\t\tlocal ok, library = pcall(ffi.load, name)")
    w("\t\tif ok then return library end")
    w("\t\ttried[#tried + 1] = name .. \" (\" .. tostring(library) .. \")\"")
    w("\tend")
    w("\terror(\"Raven library not found (set RAVEN_LIBRARY to a matching libraven); tried:\\n  \"")
    w("\t\t.. table.concat(tried, \"\\n  \") , 2)")
    w("end")
    w("")
    w("local library = load_library()")
    w("")
    w("-- the constants of the headers that are not enumerations")
    w("local constants = {")
    for name, kind, value in api.defines:
        if kind == "str":
            w("\t%s = %s," % (name, lua_string(value)))
        elif kind == "id":
            w("\t%s = 0x%08X," % (name, value))
        else:
            w("\t%s = %d," % (name, value))
    w("}")
    w("")
    w("-- Check the ABI before any wrapper can call a mismatched symbol.")
    w("local ok_version, actual_version = pcall(function()")
    w("\treturn ffi.string(library.Rget_version())")
    w("end)")
    w("local expected_version = table.concat({")
    w("\ttostring(constants.RAVEN_VERSION_MAJOR),")
    w("\ttostring(constants.RAVEN_VERSION_MINOR),")
    w("\ttostring(constants.RAVEN_VERSION_PATCH),")
    w("}, \".\")")
    w("if not ok_version or actual_version == nil then")
    w("\terror(\"Raven: missing or incompatible Rget_version() in the loaded libraven; set RAVEN_LIBRARY to a matching build\", 2)")
    w("end")
    w("if actual_version ~= expected_version then")
    w("\terror((\"Raven library ABI mismatch: loaded Rget_version() = '%s', headers expect '%s' (RAVEN_API_VERSION %s); set RAVEN_LIBRARY to a matching libraven build\"):format(")
    w("\t\ttostring(actual_version), expected_version, tostring(constants.RAVEN_API_VERSION)), 2)")
    w("end")
    w("")
    w("-- the enumerations, with their short names (the object API uses those)")
    w("local enums = {")
    for e in api.enums:
        aliases = enum_aliases(e)
        w("\t%s = {" % e.name)
        w("\t\tvalues = {")
        for name, value, doc in e.items:
            w("\t\t\t%s = %d," % (name, value))
        w("\t\t},")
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
    expected_symbols = sorted(set(PUMPS)
                              | set(CALLBACK_PUMPS) | set(INDIRECT_PUMPS))
    w("for _, name in ipairs({ %s }) do" % ", ".join(
        lua_string(n) for n in expected_symbols))
    w("\tlocal ok, fn = pcall(function() return library[name] end)")
    w("\tif not ok or fn == nil then")
    w("\t\terror(\"Raven: the loaded libraven is missing or older: \" .. name")
    w("\t\t\t.. \"; use a newer libraven or set RAVEN_LIBRARY to a matching build\", 2)")
    w("\tend")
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
