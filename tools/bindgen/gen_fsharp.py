"""F#: a raw P/Invoke layer and the typed types of the idiomatic layer."""

import os
import re

from cparse import classify, doc_lines
import bindgen_core as core
import bindgen_shared as shared
import callback_inventory as callbacks

SCALAR = core.FS_SCALAR_TYPES

KEYWORDS = set("""abstract and as assert base begin class default delegate do done downcast
downto elif else end exception extern false finally fixed for fun function global if in
inherit inline interface internal lazy let match member module mutable namespace new not
null of open or override private public rec return sig static struct then to true try type
upcast use val void when while with yield params checked""".split())
_ESCAPES = {"&": "&amp;", "<": "&lt;", ">": "&gt;"}


def safe(name):
    safe_name = re.sub(r"[^A-Za-z0-9_']", "_", name)
    if not safe_name or safe_name[0].isdigit():
        safe_name = "value_" + safe_name
    if safe_name in KEYWORDS or not re.match(r"^[A-Za-z_][A-Za-z0-9_']*$", safe_name):
        return "``%s``" % safe_name
    return safe_name


def doc(out, text, indent=""):
    for line in doc_lines(text):
        line = "".join(_ESCAPES.get(character, character) for character in line)
        out.append(("%s/// %s" % (indent, line)).rstrip())


def enum_name(name):
    value = name[1:] if name.startswith("R") else name
    return value


def enum_member(enum, item):
    base = item[2:] if item.startswith("R_") else item
    stripped = [name[2:] if name.startswith("R_") else name for name, _v, _d in enum.items]
    prefix = os.path.commonprefix(stripped)
    cut = prefix.rfind("_")
    if cut >= 0:
        prefix = prefix[:cut + 1]
        if base.startswith(prefix):
            base = base[len(prefix):]
    parts = [part for part in base.split("_") if part]
    name = "".join(part[:1].upper() + part[1:].lower() for part in parts)
    if not name:
        name = "Value"
    if name[0].isdigit():
        name = "Value" + name
    return name


def emit_enum(out, enum):
    """Emit one enum declaration; shared by Raw.fs and Api.fs."""
    doc(out, enum.doc)
    if enum.flags:
        out.append("[<Flags>]")
    out.append("type %s =" % enum_name(enum.name))
    for item, value, item_doc in enum.items:
        doc(out, item_doc, "    ")
        out.append("    | %s = %d" % (enum_member(enum, item), value))
    out.append("")


# Types in the hand-written ValueTypes.fs (namespace Raven.Types). Generated
# enums are emitted into Raven.Types by Api.fs, so a matching name is an F#
# duplicate type rather than an overload.
VALUE_TYPES_PATH = os.path.join(
    os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))),
    "bindings", "fsharp", "src", "ValueTypes.fs")


def handwritten_value_type_names():
    names = set()
    with open(VALUE_TYPES_PATH, encoding="utf-8") as handle:
        text = handle.read()
    for match in re.finditer(r"^\s*type\s+([A-Za-z_][A-Za-z0-9_]*)", text, flags=re.M):
        names.add(match.group(1))
    return names


# Other types emitted directly into Raven.Types by Api.fs (handles, Target and
# the typed records), plus the ErrorCode/ErrorSeverity aliases.
API_HANDLE_TYPES = {
    "Window", "Widget", "Font", "Texture", "Document", "XmlNode", "Shader",
    "Resource", "Timer", "MediaPlayer",
}
API_FIXED_TYPES = API_HANDLE_TYPES | {
    "Target", "FileFilter", "FileDialogDesc", "PickedFile",
    "ScriptDiagnostic", "TouchEvent", "PenEvent", "GestureEvent",
    "DropEvent", "InputEvent", "ErrorCode", "ErrorSeverity",
}


def _duplicate_names(names, context):
    seen = set()
    duplicates = set()
    for name in names:
        if name in seen:
            duplicates.add(name)
        seen.add(name)
    if duplicates:
        raise ValueError("%s: duplicate generated type names: %s"
                         % (context, ", ".join(sorted(duplicates))))


def validate_raw_type_names(api):
    enum_names = [enum_name(e.name) for e in api.enums]
    struct_names = [enum_name(s.name) for s in api.structs]
    callback_names = [callback_type(api, c.name) for c in api.callbacks]
    _duplicate_names(enum_names, "Raw.fs enums")
    _duplicate_names(struct_names, "Raw.fs structures")
    _duplicate_names(callback_names, "Raw.fs callbacks")
    enum_set, struct_set, callback_set = (
        set(enum_names), set(struct_names), set(callback_names))
    for left_name, left, right_name, right in (
            ("enum", enum_set, "structure", struct_set),
            ("enum", enum_set, "callback", callback_set),
            ("structure", struct_set, "callback", callback_set)):
        both = sorted(left & right)
        if both:
            raise ValueError("Raw.fs: %s and %s share type name: %s"
                             % (left_name, right_name, ", ".join(both)))


def validate_api_type_names(api):
    enum_names = [enum_name(e.name) for e in api.enums]
    _duplicate_names(enum_names, "Api.fs enums")
    fixed = set(API_FIXED_TYPES)
    if not any(e.name == "RError" for e in api.enums):
        fixed.discard("ErrorCode")
    if not any(e.name == "RSeverity" for e in api.enums):
        fixed.discard("ErrorSeverity")
    collisions = sorted(set(enum_names) & (handwritten_value_type_names() | fixed))
    if collisions:
        raise ValueError("Api.fs: generated enum collides with hand-written "
                         "Raven.Types type: %s" % ", ".join(collisions))


# Raw type mappings are explicit per context. Pointer-like fields and
# parameters use the raw nativeint ABI (see the header of Raw.fs); a kind that
# has no raw representation fails generation instead of silently becoming
# nativeint.
FIELD_POINTER_KINDS = frozenset({
    "fnptr", "cstr", "ptr", "cptr", "cstr_array", "cstruct_ptr",
    "struct_ptr", "opaque_ptr",
})
PARAM_POINTER_KINDS = frozenset({
    "owned_str", "cstr_array", "cstr_out", "ptr", "cptr", "bytes", "cbytes",
    "out", "carray", "struct_ptr", "cstruct_ptr", "opaque_ptr", "fnptr",
})
RETURN_POINTER_KINDS = frozenset({
    "cstr", "owned_str", "ptr", "cptr", "bytes", "cbytes", "carray", "out",
    "cstr_out", "cstr_array", "struct_ptr", "cstruct_ptr", "opaque_ptr",
    "fnptr",
})
CALLBACK_POINTER_KINDS = frozenset({
    "cstr", "owned_str", "ptr", "cptr", "bytes", "cbytes", "carray", "out",
    "cstr_out", "cstr_array", "struct_ptr", "cstruct_ptr", "opaque_ptr",
    "fnptr",
})


def scalar_type(detail, context):
    if detail not in SCALAR:
        raise ValueError("unsupported scalar kind %s in %s" % (detail, context))
    return SCALAR[detail]


def field_type(api, field):
    kind, detail = classify(field.ctype, api)
    if kind == "scalar":
        return scalar_type(detail, "structure field")
    if kind == "enum":
        return enum_name(detail)
    if kind == "struct":
        return enum_name(detail)
    if kind in FIELD_POINTER_KINDS:
        return "nativeint"
    raise ValueError("unsupported C type for structure field: kind %s (%s)"
                     % (kind, field.ctype))


def callback_type(api, name):
    return enum_name(name)


def callback_param_type(api, parameter):
    kind, detail = classify(parameter.ctype, api)
    if kind == "scalar":
        return scalar_type(detail, "callback parameter")
    if kind == "enum":
        return enum_name(detail)
    if kind in CALLBACK_POINTER_KINDS:
        return "nativeint"
    raise ValueError("unsupported C type for callback parameter: kind %s (%s)"
                     % (kind, parameter.ctype))


def callback_return_type(api, ctype):
    kind, detail = classify(ctype, api)
    if kind == "void":
        return "unit"
    if kind == "scalar":
        return scalar_type(detail, "callback return")
    if kind == "enum":
        return enum_name(detail)
    if kind in CALLBACK_POINTER_KINDS:
        return "nativeint"
    raise ValueError("unsupported C type for callback return: kind %s (%s)"
                     % (kind, ctype))


def parameter_type(api, function, index):
    p = function.params[index]
    kind, detail = classify(p.ctype, api)
    if kind == "scalar":
        return scalar_type(detail, "function parameter")
    if kind == "enum":
        return enum_name(detail)
    if kind == "callback":
        return callback_type(api, detail)
    if kind == "struct":
        return enum_name(detail)
    if kind == "cstr":
        following = function.params[index + 1] if index + 1 < len(function.params) else None
        if following is not None and following.ctype == "size_t":
            return "nativeint"
        return "string"
    if kind in PARAM_POINTER_KINDS:
        return "nativeint"
    raise ValueError("unsupported C type for function parameter: kind %s (%s)"
                     % (kind, p.ctype))


def return_type(api, ctype):
    kind, detail = classify(ctype, api)
    if kind == "void":
        return "unit"
    if kind == "scalar":
        return scalar_type(detail, "function return")
    if kind == "enum":
        return enum_name(detail)
    if kind == "struct":
        return enum_name(detail)
    if kind in RETURN_POINTER_KINDS:
        return "nativeint"
    raise ValueError("unsupported C type for function return: kind %s (%s)"
                     % (kind, ctype))


def emit_raw(api):
    validate_raw_type_names(api)
    out = []
    w = out.append
    w("// The raw C API of Raven, in F#.")
    w("//")
    w("// Generated from the C headers by tools/bindgen (Raven %s): do not edit." % api.version)
    w("//")
    w("// This is the C shape: handles are uint32, buffers and pointers are")
    w("// nativeint, and null-terminated texts are string. Structures are the")
    w("// generated structures. The idiomatic API (Raven.Types, Raven.Window,")
    w("// Raven.Widget...) is the default one.")
    w("//")
    w("// Callbacks are delegates passed to Raven, which does not retain them.")
    w("// Keep each delegate reachable while Raven may call it, and wrap its")
    w("// body in Raven.Raw.protect so an exception does not unwind through C.")
    w("")
    w("module Raven.Raw")
    w("")
    w("open System")
    w("open System.Runtime.InteropServices")
    w("")
    w("module internal Library =")
    w("    let mutable private installed = false")
    w("")
    w("    let install () =")
    w("        if not installed then begin")
    w("            installed <- true")
    w("            Runtime.installResolver ()")
    w("        end")
    w("")
    for e in api.enums:
        emit_enum(out, e)
    for s in api.structs:
        doc(out, s.doc)
        w("[<Struct; StructLayout(LayoutKind.Sequential)>]")
        w("type %s =" % enum_name(s.name))
        for f in s.fields:
            doc(out, f.doc, "    ")
            t = field_type(api, f)
            if f.array is not None:
                w("    [<MarshalAs(UnmanagedType.ByValArray, SizeConst = %d)>]" % f.array)
                w("    val mutable %s : %s[]" % (safe(f.name), t))
            else:
                w("    val mutable %s : %s" % (safe(f.name), t))
        w("")
    for c in api.callbacks:
        doc(out, c.doc)
        w("[<UnmanagedFunctionPointer(CallingConvention.Cdecl)>]")
        params = []
        for p in c.params:
            t = callback_param_type(api, p)
            params.append("%s: %s" % (safe(p.name), t))
        w("type %s = delegate of %s -> %s" % (
            callback_type(api, c.name),
            " * ".join(params) if params else "unit",
            callback_return_type(api, c.ret)))
        w("")
    for name, kind, value in api.defines:
        if kind == "str":
            w("[<Literal>]")
            w("let %s = %s" % (safe(name), shared.quote_fsharp_string(value)))
        elif kind == "id":
            w("[<Literal>]")
            w("let %s = 0x%08Xu" % (safe(name), value))
        else:
            w("[<Literal>]")
            w("let %s = %d" % (safe(name), value))
    w("")
    for f in api.functions:
        doc(out, f.doc)
        w('[<DllImport("raven", CallingConvention = CallingConvention.Cdecl, EntryPoint = "%s", ExactSpelling = true)>]'
          % f.name)
        params = []
        for index, p in enumerate(f.params):
            t = parameter_type(api, f, index)
            if t == "string":
                params.append("[<MarshalAs(UnmanagedType.LPUTF8Str)>] string %s" % safe(p.name))
            else:
                params.append("%s %s" % (t, safe(p.name)))
        w("extern %s %s(%s)" % (return_type(api, f.ret), safe(f.name), ", ".join(params)))
        w("")
    w("/// Runs [body]; an exception is reported instead of unwinding into")
    w("/// Raven's C frames. Wrap unit-returning raw callback handlers in it;")
    w("/// use protectRet for delegates that return a value (close, drop,")
    w("/// widget-event...) so an exception returns a fallback instead of")
    w("/// unwinding through C.")
    w("let protect (what: string) (body: unit -> unit) = Runtime.protect what body")
    w("")
    w("/// Runs a value-returning raw callback body; on exception reports it")
    w("/// and returns [fallback].")
    w("let protectRet (fallback: 'T) (what: string) (body: unit -> 'T) : 'T = Runtime.protectRet fallback what body")
    w("")
    w("do Library.install ()")
    return "\n".join(out).rstrip() + "\n"


def emit_types(api):
    validate_api_type_names(api)
    out = []
    w = out.append
    w("// The typed types of the idiomatic F# API.")
    w("//")
    w("// Generated from the C headers by tools/bindgen (Raven %s): do not edit." % api.version)
    w("")
    w("namespace Raven.Types")
    w("")
    w("open System")
    w("")
    ownership = {
        "Window": "An owned window. Window.create* returns an owned window; call Dispose (or Window.destroy) once. Handles returned by Window.getOwner are borrowed.",
        "Widget": "A widget or TreeView item handle. Dispose destroys the widget/item and its descendants; use it only for a root widget returned by a creator, not for a borrowed child.",
        "Font": "A font resource. Dispose destroys a font created by Resources.fontCreate*; the default and borrowed fonts must not be disposed.",
        "Texture": "A texture resource. Dispose destroys a texture created by Resources.textureCreate*; borrowed textures must not be disposed.",
        "Document": "An XML document. Dispose destroys a document returned by Xml.documentCreate; nodes and widgets obtained from it are borrowed.",
        "XmlNode": "A borrowed XML node owned by its document; it is not disposed directly.",
        "Shader": "A shader resource. Dispose destroys a shader created by Shader.create*.",
        "Resource": "An opaque resource handle (tray or PDF document). Dispose destroys resources created by Shell.trayCreate and Pdf.pdfDocumentCreate; handles from elsewhere are borrowed.",
        "Timer": "An owned timer. Dispose stops and destroys it, like Core.timerStop.",
        "MediaPlayer": "A media player handle (Controls.mediaPlayerCreate or soundPlay). Dispose destroys players not owned by a VideoView.",
    }
    owning = {"Window", "Widget", "Font", "Texture", "Document",
              "Shader", "Resource", "Timer", "MediaPlayer"}
    for name in ("Window", "Widget", "Font", "Texture", "Document",
                 "XmlNode", "Shader", "Resource", "Timer", "MediaPlayer"):
        w("/// %s" % ownership[name])
        w('[<System.Diagnostics.DebuggerDisplay("{ToString()}")>]')
        w("[<Struct>]")
        w("type %s =" % name)
        if name in owning:
            w("    val mutable private value : uint64")
        else:
            w("    val private value : uint64")
        w("    internal new(value: uint64) = { value = value }")
        w("    member this.Value = uint32 this.value")
        w("    member internal this.Packed = this.value")
        w("    member internal this.IsCurrent =")
        w("        let epoch = uint32 (this.value >>> %d)" % core.HANDLE_EPOCH_SHIFT)
        w("        let rid = uint32 this.value")
        w("        epoch <> 0u")
        w("        && epoch = Raven.Runtime.currentSessionEpoch()")
        w("        && rid <> 0u && rid <> 0x%08Xu" % core.HANDLE_RID_MASK)
        w("        && not (Raven.Runtime.isHandleDestroyed this.value)")
        w("    /// The typed handle for a raw id returned by Raven.Raw. The")
        w("    /// handle belongs to the current session; an uninitialized")
        w("    /// session or an invalid id gives an invalid handle.")
        w("    static member FromRaw(value: uint32) =")
        w("        let epoch = uint64 (Raven.Runtime.currentSessionEpoch())")
        w("        new %s ((epoch <<< %d) ||| uint64 value)"
          % (name, core.HANDLE_EPOCH_SHIFT))
        if name in owning:
            w("    /// Destroys the owned native object once and invalidates this")
            w("    /// handle locally after Raven confirms it is gone; repeated")
            w("    /// disposal is safe and makes later calls on this handle inert.")
            w("    member this.Dispose() =")
            w("        let packed = this.value")
            w("        if packed <> 0UL then")
            w("            let current = this.IsCurrent")
            w("            if current && Raven.Runtime.destroyHandle Raven.Runtime.HandleKind.%s packed (uint32 packed) then" % name)
            w("                this.value <- 0UL")
            w("    interface IDisposable with")
            w("        member this.Dispose() = this.Dispose()")
        w("    override this.ToString() =")
        w('        "%s(0x" + this.Value.ToString("X8") + ")"' % name)
        w("")
    w("/// A window or a widget, for the APIs that accept either.")
    w('[<System.Diagnostics.DebuggerDisplay("{ToString()}")>]')
    w("type Target =")
    w("    | WindowTarget of Window")
    w("    | WidgetTarget of Widget")
    w("    override this.ToString() =")
    w("        match this with")
    w('        | WindowTarget window -> "WindowTarget(" + window.ToString() + ")"')
    w('        | WidgetTarget widget -> "WidgetTarget(" + widget.ToString() + ")"')
    w("")
    for e in api.enums:
        emit_enum(out, e)
    for source, target in (("RError", "ErrorCode"), ("RSeverity", "ErrorSeverity")):
        enum = next((e for e in api.enums if e.name == source), None)
        if enum is None:
            continue
        known = enum_name(source)
        w("/// %s, including values newer headers may add." % target)
        w('[<System.Diagnostics.DebuggerDisplay("{ToString()}")>]')
        w("type %s =" % target)
        w("    | Known of %s" % known)
        w("    | Unknown of int")
        w("    override this.ToString() =")
        w("        match this with")
        w('        | Known value -> "Known(" + value.ToString() + ")"')
        w('        | Unknown value -> "Unknown(" + value.ToString() + ")"')
        w("")
        w("[<CompilationRepresentation(CompilationRepresentationFlags.ModuleSuffix)>]")
        w("module %s =" % target)
        w("    let ofInt (value: int) : %s =" % target)
        w("        match value with")
        for item, value, _item_doc in enum.items:
            w("        | %d -> Known %s.%s" % (value, known, enum_member(enum, item)))
        w("        | value -> Unknown value")
        w("")
        w("    let toInt (value: %s) : int =" % target)
        w("        match value with")
        w("        | Known known -> int known")
        w("        | Unknown value -> value")
        w("")
    w("/// A kind of file in a file dialog (Raven.Raw.FileFilter keeps the")
    w("/// native structure).")
    w('[<System.Diagnostics.DebuggerDisplay("{ToString()}")>]')
    w("type FileFilter =")
    w("    { Name: string")
    w("      Patterns: string }")
    w('    override this.ToString() =')
    w('        Raven.Runtime.formatRecord "FileFilter"')
    w('            [ "Name", Raven.Runtime.formatText this.Name;')
    w('              "Patterns", Raven.Runtime.formatText this.Patterns ]')
    w("")
    w("/// What a file dialog asks for. Every option left to None keeps the")
    w("/// default of Raven (Raven.Raw.FileDialogDesc keeps the native structure).")
    w('[<System.Diagnostics.DebuggerDisplay("{ToString()}")>]')
    w("type FileDialogDesc =")
    w("    { Parent: Window option")
    w("      Title: string option")
    w("      Directory: string option")
    w("      FileName: string option")
    w("      Filters: FileFilter list")
    w("      DefaultExtension: string option")
    w("      Flags: FileDialogFlags }")
    w('    override this.ToString() =')
    w('        Raven.Runtime.formatRecord "FileDialogDesc"')
    w('            [ "Parent", Raven.Runtime.formatOption (fun value -> value.ToString()) this.Parent;')
    w('              "Title", Raven.Runtime.formatOption Raven.Runtime.formatText this.Title;')
    w('              "Directory", Raven.Runtime.formatOption Raven.Runtime.formatText this.Directory;')
    w('              "FileName", Raven.Runtime.formatOption Raven.Runtime.formatText this.FileName;')
    w('              "Filters", Raven.Runtime.formatList (fun value -> value.ToString()) this.Filters;')
    w('              "DefaultExtension", Raven.Runtime.formatOption Raven.Runtime.formatText this.DefaultExtension;')
    w('              "Flags", this.Flags.ToString() ]')
    w("")
    w("/// A file a service of the device returned (Raven.Raw.PickedFile keeps")
    w("/// the native structure). Path is None when the platform did not give")
    w("/// one (Rfile_save_async on iOS and Android).")
    w('[<System.Diagnostics.DebuggerDisplay("{ToString()}")>]')
    w("type PickedFile =")
    w("    { Path: string option")
    w("      Name: string")
    w("      MimeType: string option")
    w("      Size: uint64")
    w("      Width: int")
    w("      Height: int }")
    w('    override this.ToString() =')
    w('        Raven.Runtime.formatRecord "PickedFile"')
    w('            [ "Path", Raven.Runtime.formatOption Raven.Runtime.formatText this.Path;')
    w('              "Name", Raven.Runtime.formatText this.Name;')
    w('              "MimeType", Raven.Runtime.formatOption Raven.Runtime.formatText this.MimeType;')
    w('              "Size", this.Size.ToString();')
    w('              "Width", this.Width.ToString();')
    w('              "Height", this.Height.ToString() ]')
    w("")
    w("/// A diagnostic of Raven Script (Rscript_set_diagnostic_callback).")
    w("/// File is None when the diagnostic has no place; Line and Column start")
    w("/// at 1 and are 0 without a place.")
    w('[<System.Diagnostics.DebuggerDisplay("{ToString()}")>]')
    w("type ScriptDiagnostic =")
    w("    { Severity: Severity")
    w("      Code: string")
    w("      File: string option")
    w("      Line: int")
    w("      Column: int")
    w("      Text: string }")
    w('    override this.ToString() =')
    w('        Raven.Runtime.formatRecord "ScriptDiagnostic"')
    w('            [ "Severity", this.Severity.ToString();')
    w('              "Code", Raven.Runtime.formatText this.Code;')
    w('              "File", Raven.Runtime.formatOption Raven.Runtime.formatText this.File;')
    w('              "Line", this.Line.ToString();')
    w('              "Column", this.Column.ToString();')
    w('              "Text", Raven.Runtime.formatText this.Text ]')
    w("")
    w("/// A touch on a widget (RTouchEvent). Raven.Raw.TouchEvent keeps the")
    w("/// raw struct for code that needs the native pointer.")
    w('[<System.Diagnostics.DebuggerDisplay("{ToString()}")>]')
    w("type TouchEvent =")
    w("    { Phase: TouchPhase")
    w("      Window: Window")
    w("      Target: Widget")
    w("      Id: int")
    w("      X: float32")
    w("      Y: float32")
    w("      LocalX: float32")
    w("      LocalY: float32")
    w("      Pressure: float32")
    w("      Width: float32")
    w("      Height: float32")
    w("      Count: int")
    w("      Modifiers: Modifier }")
    w('    override this.ToString() =')
    w('        Raven.Runtime.formatRecord "TouchEvent"')
    w('            [ "Phase", this.Phase.ToString();')
    w('              "Window", this.Window.ToString();')
    w('              "Target", this.Target.ToString();')
    w('              "Id", this.Id.ToString();')
    w('              "X", this.X.ToString();')
    w('              "Y", this.Y.ToString();')
    w('              "LocalX", this.LocalX.ToString();')
    w('              "LocalY", this.LocalY.ToString();')
    w('              "Pressure", this.Pressure.ToString();')
    w('              "Width", this.Width.ToString();')
    w('              "Height", this.Height.ToString();')
    w('              "Count", this.Count.ToString();')
    w('              "Modifiers", this.Modifiers.ToString() ]')
    w("")
    w("/// A pen on a widget (RPenEvent). Raven.Raw.PenEvent keeps the raw struct.")
    w('[<System.Diagnostics.DebuggerDisplay("{ToString()}")>]')
    w("type PenEvent =")
    w("    { Phase: PenPhase")
    w("      Window: Window")
    w("      Target: Widget")
    w("      X: float32")
    w("      Y: float32")
    w("      LocalX: float32")
    w("      LocalY: float32")
    w("      Pressure: float32")
    w("      RawPressure: float32")
    w("      TiltX: float32")
    w("      TiltY: float32")
    w("      Rotation: float32")
    w("      Eraser: bool")
    w("      Buttons: PenButton")
    w("      Modifiers: Modifier }")
    w('    override this.ToString() =')
    w('        Raven.Runtime.formatRecord "PenEvent"')
    w('            [ "Phase", this.Phase.ToString();')
    w('              "Window", this.Window.ToString();')
    w('              "Target", this.Target.ToString();')
    w('              "X", this.X.ToString();')
    w('              "Y", this.Y.ToString();')
    w('              "LocalX", this.LocalX.ToString();')
    w('              "LocalY", this.LocalY.ToString();')
    w('              "Pressure", this.Pressure.ToString();')
    w('              "RawPressure", this.RawPressure.ToString();')
    w('              "TiltX", this.TiltX.ToString();')
    w('              "TiltY", this.TiltY.ToString();')
    w('              "Rotation", this.Rotation.ToString();')
    w('              "Eraser", Raven.Runtime.formatBool this.Eraser;')
    w('              "Buttons", this.Buttons.ToString();')
    w('              "Modifiers", this.Modifiers.ToString() ]')
    w("")
    w("/// A pinch, a turn or a swipe (RGestureEvent). Raven.Raw.GestureEvent")
    w("/// keeps the raw struct.")
    w('[<System.Diagnostics.DebuggerDisplay("{ToString()}")>]')
    w("type GestureEvent =")
    w("    { Phase: GesturePhase")
    w("      Window: Window")
    w("      Target: Widget")
    w("      X: float32")
    w("      Y: float32")
    w("      LocalX: float32")
    w("      LocalY: float32")
    w("      Scale: float32")
    w("      ScaleDelta: float32")
    w("      PanX: float32")
    w("      PanY: float32")
    w("      Rotation: float32")
    w("      Kind: GestureKind")
    w("      Device: GestureDevice")
    w("      Fingers: int")
    w("      TotalX: float32")
    w("      TotalY: float32")
    w("      RotationDelta: float32")
    w("      Cancelled: bool }")
    w('    override this.ToString() =')
    w('        Raven.Runtime.formatRecord "GestureEvent"')
    w('            [ "Phase", this.Phase.ToString();')
    w('              "Window", this.Window.ToString();')
    w('              "Target", this.Target.ToString();')
    w('              "X", this.X.ToString();')
    w('              "Y", this.Y.ToString();')
    w('              "LocalX", this.LocalX.ToString();')
    w('              "LocalY", this.LocalY.ToString();')
    w('              "Scale", this.Scale.ToString();')
    w('              "ScaleDelta", this.ScaleDelta.ToString();')
    w('              "PanX", this.PanX.ToString();')
    w('              "PanY", this.PanY.ToString();')
    w('              "Rotation", this.Rotation.ToString();')
    w('              "Kind", this.Kind.ToString();')
    w('              "Device", this.Device.ToString();')
    w('              "Fingers", this.Fingers.ToString();')
    w('              "TotalX", this.TotalX.ToString();')
    w('              "TotalY", this.TotalY.ToString();')
    w('              "RotationDelta", this.RotationDelta.ToString();')
    w('              "Cancelled", Raven.Runtime.formatBool this.Cancelled ]')
    w("")
    w("/// A drag over a target (RDropEvent). The paths, text and drag type are")
    w("/// copied during the callback: the raw pointers are valid only then.")
    w('[<System.Diagnostics.DebuggerDisplay("{ToString()}")>]')
    w("type DropEvent =")
    w("    { Phase: DropPhase")
    w("      Window: Window")
    w("      X: float32")
    w("      Y: float32")
    w("      LocalX: float32")
    w("      LocalY: float32")
    w("      Paths: string list")
    w("      Text: string option")
    w("      DragType: string option")
    w("      DragSource: Widget option }")
    w('    override this.ToString() =')
    w('        Raven.Runtime.formatRecord "DropEvent"')
    w('            [ "Phase", this.Phase.ToString();')
    w('              "Window", this.Window.ToString();')
    w('              "X", this.X.ToString();')
    w('              "Y", this.Y.ToString();')
    w('              "LocalX", this.LocalX.ToString();')
    w('              "LocalY", this.LocalY.ToString();')
    w('              "Paths", Raven.Runtime.formatList Raven.Runtime.formatText this.Paths;')
    w('              "Text", Raven.Runtime.formatOption Raven.Runtime.formatText this.Text;')
    w('              "DragType", Raven.Runtime.formatOption Raven.Runtime.formatText this.DragType;')
    w('              "DragSource", Raven.Runtime.formatOption (fun value -> value.ToString()) this.DragSource ]')
    w("")
    w("/// An input event as a widget receives it (the flat REvent), not a")
    w("/// union. Raven.Raw.Event keeps the raw struct.")
    w('[<System.Diagnostics.DebuggerDisplay("{ToString()}")>]')
    w("type InputEvent =")
    w("    { Type: EventType")
    w("      Window: Window")
    w("      Target: Widget")
    w("      X: float32")
    w("      Y: float32")
    w("      LocalX: float32")
    w("      LocalY: float32")
    w("      DeltaX: float32")
    w("      DeltaY: float32")
    w("      WheelX: float32")
    w("      WheelY: float32")
    w("      Button: MouseButton")
    w("      Clicks: int")
    w("      Key: Key")
    w("      Modifiers: Modifier")
    w("      Repeat: bool")
    w("      Codepoint: uint32")
    w("      WheelPrecise: bool }")
    w('    override this.ToString() =')
    w('        Raven.Runtime.formatRecord "InputEvent"')
    w('            [ "Type", this.Type.ToString();')
    w('              "Window", this.Window.ToString();')
    w('              "Target", this.Target.ToString();')
    w('              "X", this.X.ToString();')
    w('              "Y", this.Y.ToString();')
    w('              "LocalX", this.LocalX.ToString();')
    w('              "LocalY", this.LocalY.ToString();')
    w('              "DeltaX", this.DeltaX.ToString();')
    w('              "DeltaY", this.DeltaY.ToString();')
    w('              "WheelX", this.WheelX.ToString();')
    w('              "WheelY", this.WheelY.ToString();')
    w('              "Button", this.Button.ToString();')
    w('              "Clicks", this.Clicks.ToString();')
    w('              "Key", this.Key.ToString();')
    w('              "Modifiers", this.Modifiers.ToString();')
    w('              "Repeat", Raven.Runtime.formatBool this.Repeat;')
    w('              "Codepoint", this.Codepoint.ToString();')
    w('              "WheelPrecise", Raven.Runtime.formatBool this.WheelPrecise ]')
    w("")
    return "\n".join(out).rstrip() + "\n"


# ---------------------------------------------------------------------------
# The idiomatic layer
# ---------------------------------------------------------------------------

# Functions whose C contract uses R_INVALID_ID as "nothing", "the default" or
# "remove it". The generated F# wrappers turn those into voption/Result/option
# instead of leaking an invalid handle into the typed API. The tables live in
# bindgen_shared.py, so both languages agree.
VOPTION_RETURNS = shared.OPTION_RETURNS
RESULT_RETURNS = shared.RESULT_RETURNS
OPTION_PARAMS = shared.OPTION_PARAMS

# The typed wrappers that copy a native buffer must not repeat the C
# ownership instruction ("release with Rpixels_free"); the binding already
# copied and freed it.
FS_DOC_OVERRIDES = {
    "Rimage_decode":
        "Decodes an image into tightly packed RGBA8 pixels. The binding copies "
        "the native buffer and frees it; the returned Pixels owns only managed memory.",
    "Rimage_decode_frame":
        "Decodes one frame of an animated image into tightly packed RGBA8 pixels. "
        "The binding copies the native buffer and frees it; the returned Pixels "
        "owns only managed memory.",
    "Rimage_encode_png":
        "Encodes tightly packed RGBA8 pixels as PNG bytes. The binding copies the "
        "native buffer and frees it.",
    "Rfile_read":
        "Reads a whole file. The binding copies the native buffer and frees it; "
        "an existing empty file is an empty array.",
    "Rwindow_capture":
        "Captures what the window shows as RGBA8 pixels. The binding copies the "
        "native buffer and frees it; the returned Pixels owns only managed memory.",
}


# OCaml strings carry bytes, but an F# string would be encoded, so binary
# buffers are byte[] on this side.
FS_TEXT_SIZE_PAIRS = {
    "Rtheme_load_from_memory",
    "Rtexture_create_from_svg",
    "Rwindow_create_from_xml",
    "Rwidget_create_from_xml",
    "Rxml_register_widgets",
    "Rxml_document_parse",
    "Rxml_node_add_xml",
    "Rscript_load",
    "Rscript_check",
    "Rscript_format",
    "Rlocale_load_csv_from_memory",
}

# The current hand-written F# API is kept as the implementation of these
# modules. The generated module of the same public name forwards to it and
# adds the wrappers that are not hand-written.
FS_OVERRIDES = {
    "core": {
        "defaultInitDesc", "init", "shutdown", "memoryStats",
        "timerStart", "timerStop", "drawFrame", "waitFrame",
    },
    "window": {
        "create", "createFromXml", "createFromXmlFile", "destroy", "getSize",
        "getSizeTuple", "size", "setTitle", "getTitle", "setContent",
        "setContinuousRedraw", "show", "hide", "focus", "close", "frameStats",
        "stateSetPath", "stateSetString", "stateGetString", "setOwner",
    },
    "widget": {
        "find", "exists", "equal", "isValid", "create", "destroy", "getType",
        "parent", "setEnabled", "isEnabled", "setVisibility", "setColor",
        "setColorFloats", "setTooltip", "addChild", "insertChild",
        "clearChildren",
    },
    "layout": {
        "tabViewGetActive", "tabViewSetActive", "tabViewGetTab",
        "tabViewGetTabCount",
    },
    "controls": {
        "labelCreate", "labelGetText", "labelSetText", "buttonSetText",
        "treeViewClearItems", "treeItemDestroy", "windowClosePopups",
        "buttonSetStyle", "checkboxGetText", "checkboxIsChecked",
        "sliderGetValue", "sliderSetValue", "spinBoxGetValue",
        "comboBoxGetText", "comboBoxGetSelected", "textInputGetText",
        "progressBarSetValue", "tableGetCell", "tableGetRowCount",
        "tableGetSelected", "tableAddRow", "treeViewGetSelectedItem",
        "treeItemGetText", "datePickerGetText", "colorPickerGetHex",
        "colorPickerGetColor", "toastShow", "toastClear",
    },
    "text_editor": {
        "getText", "setText", "insertText", "getLength", "getLineCount",
    },
    "style": {
        "setDark", "setMetric",
    },
    "resources": {
        "fontCreateFromFile", "fontDestroy", "textureDestroy", "iconGetName",
    },
    "dialogs": {
        "messageBox", "dialogClose", "popupClose",
    },
    "xml": {
        "windowFromXml", "windowFromXmlFile", "widgetFromXml", "nodeGetWidget",
        "documentCreateWindow", "documentDestroy",
    },
    "shell": {
        "windowSetIsland", "dockAreaClosePanel", "dockAreaDockPanel",
        "dockAreaMovePanel", "dockAreaFloatPanel",
    },
}

# Hand-written public aliases kept for compatibility in a module that does not
# own the implementation (for example Shell.windowClosePopups forwarding to
# ControlsImpl.windowClosePopups). At most a plain alias, never a wrapper.
FS_MODULE_ALIASES = {
    "shell": [("windowClosePopups", "ControlsImpl.windowClosePopups")],
}

# Generated module aliases that forward to a deprecated hand-written binding.
# The alias stays (the hand-written API keeps its names) and carries the
# deprecation to callers, but the obsolete reference inside the generated file
# must not fail a warnings-as-errors build, so warning 44 is suppressed only
# around that one line.
FS_OBSOLETE_OVERRIDES = {
    ("window", "getSizeTuple"): "Use Window.getSize, which returns Size.",
    ("widget", "setColorFloats"): "Use Widget.setColor, which takes a Color.",
}

TYPE_ALIASES = {
    "core": [("InitDesc", "Raven.Types"), ("MemoryStats", "Raven.Types")],
    "window": [("FrameStats", "Raven.Types")],
}

# Hand-written modules whose C functions take structures the generic wrapper
# cannot express. The generated module forwards to the implementation in
# Api.fs, which pins the structures and keeps callbacks alive.
FS_EXTRA_MODULES = [
    ("FileDialogs", "FileDialogsImpl",
     ["openFile", "tryOpenFile", "saveFile", "selectFolder"],
     "The file dialogs that wait for the user: desktops only. Phones use DeviceFiles."),
    ("DeviceFiles", "DeviceFilesImpl",
     ["openFileAsync", "saveFileAsync", "exportFileAsync", "selectFolderAsync"],
     "The asynchronous file APIs of the device: the only ones on iOS and Android."),
]

# Functions whose C shape the generic wrapper cannot express: they return a
# native buffer to copy and free (pixels, PNG bytes, file contents) or take an
# RGBA buffer with a width and a height instead of a C pointer. The module is
# the public one, which is not always the header's module (Rfile_read lives in
# dialogs in C, but files belong to Resources in the typed API). The body is
# emitted verbatim after the generated signature: every table entry is checked
# against the raw functions, and the generic emitter skips them.
FS_BUFFER_WRAPPERS = {
    "resources": [
        {
            "raw": "Rimage_decode",
            "name": "imageDecode",
            "signature": "(data: byte[]) : Raven.Types.Pixels voption",
            "body": [
                "        let data_bytes = data",
                "        Runtime.withPinned data_bytes (fun data_ptr data_len ->",
                "            let mutable out_width = 0",
                "            let mutable out_height = 0",
                "            let raw_value = R.Rimage_decode(data_ptr, data_len, NativePtr.toNativeInt &&out_width, NativePtr.toNativeInt &&out_height)",
                "            Buffers.pixels raw_value out_width out_height",
                "        )",
            ],
        },
        {
            "raw": "Rimage_decode_frame",
            "name": "imageDecodeFrame",
            "signature": "(data: byte[]) (frame: int) : (Raven.Types.Pixels * float) voption",
            "body": [
                "        let data_bytes = data",
                "        Runtime.withPinned data_bytes (fun data_ptr data_len ->",
                "            let mutable out_width = 0",
                "            let mutable out_height = 0",
                "            let mutable out_delay = 0.0",
                "            let raw_value = R.Rimage_decode_frame(data_ptr, data_len, frame, NativePtr.toNativeInt &&out_width, NativePtr.toNativeInt &&out_height, NativePtr.toNativeInt &&out_delay)",
                "            match Buffers.pixels raw_value out_width out_height with",
                "            | ValueSome pixels -> ValueSome (pixels, out_delay)",
                "            | ValueNone -> ValueNone",
                "        )",
            ],
        },
        {
            "raw": "Rimage_encode_png",
            "name": "imageEncodePng",
            "signature": "(pixels: Raven.Types.Pixels) : byte[] voption",
            "body": [
                "        Raven.Types.Pixels.validate pixels",
                "        let data_bytes = pixels.Data",
                "        Runtime.withPinned data_bytes (fun data_ptr _data_len ->",
                "            let mutable out_size = 0un",
                "            let raw_value = R.Rimage_encode_png(data_ptr, pixels.Width, pixels.Height, NativePtr.toNativeInt &&out_size)",
                "            Buffers.pngBytes raw_value out_size",
                "        )",
            ],
        },
        {
            "raw": "Rimage_save_png",
            "name": "imageSavePng",
            "signature": "(path: string) (pixels: Raven.Types.Pixels) : bool",
            "body": [
                "        Raven.Types.Pixels.validate pixels",
                "        let data_bytes = pixels.Data",
                "        Runtime.withPinned data_bytes (fun data_ptr _data_len ->",
                "            let raw_value = R.Rimage_save_png(path, data_ptr, pixels.Width, pixels.Height)",
                "            (raw_value <> 0)",
                "        )",
            ],
        },
        {
            "raw": "Rtexture_create_from_pixels",
            "name": "textureCreateFromPixels",
            "signature": "(pixels: Raven.Types.Pixels) : Result<Raven.Types.Texture, RavenError>",
            "body": [
                "        Raven.Types.Pixels.validate pixels",
                "        let data_bytes = pixels.Data",
                "        Runtime.withPinned data_bytes (fun data_ptr _data_len ->",
                "            let raw_value = R.Rtexture_create_from_pixels(data_ptr, pixels.Width, pixels.Height)",
                "            if raw_value = R.R_INVALID_ID then",
                "                Error (Raven.Error.lastOr \"Rtexture_create_from_pixels\")",
                "            else Ok (Raven.Types.Texture.FromRaw raw_value)",
                "        )",
            ],
        },
        {
            "raw": "Rtexture_update",
            "name": "textureUpdate",
            "signature": "(texture: Raven.Types.Texture) (pixels: Raven.Types.Pixels) : unit",
            "body": [
                "        if not texture.IsCurrent then ()",
                "        else",
                "            Raven.Types.Pixels.validate pixels",
                "            let data_bytes = pixels.Data",
                "            Runtime.withPinned data_bytes (fun data_ptr _data_len ->",
                "                R.Rtexture_update(texture.Value, data_ptr, pixels.Width, pixels.Height)",
                "            )",
            ],
        },
        {
            "raw": "Rfile_read",
            "name": "fileRead",
            "signature": "(path: string) : byte[] voption",
            "body": [
                "        let mutable out_size = 0un",
                "        let raw_value = R.Rfile_read(path, NativePtr.toNativeInt &&out_size)",
                "        Buffers.fileBytes raw_value out_size",
            ],
        },
    ],
    "window": [
        {
            "raw": "Rwindow_capture",
            "name": "capture",
            "signature": "(window: Raven.Types.Window) : Raven.Types.Pixels voption",
            "body": [
                "        if not window.IsCurrent then ValueNone",
                "        else",
                "            let mutable out_width = 0",
                "            let mutable out_height = 0",
                "            let raw_value = R.Rwindow_capture(window.Value, NativePtr.toNativeInt &&out_width, NativePtr.toNativeInt &&out_height)",
                "            Buffers.pixels raw_value out_width out_height",
            ],
        },
    ],
}

FS_BUFFER_FUNCTIONS = {
    entry["raw"]
    for entries in FS_BUFFER_WRAPPERS.values()
    for entry in entries
}

# Additive ReadOnlySpan<byte> entry points for the image/font paths. F# module
# values cannot be overloaded (unlike C# methods), so these use distinct Span
# names while keeping the byte[] API source and binary compatible.
FS_SPAN_WRAPPERS = {
    "resources": [
        {
            "raw": "Rfont_create",
            "name": "fontCreateSpan",
            "signature": "(data: ReadOnlySpan<byte>) : Result<Raven.Types.Font, RavenError>",
            "body": [
                "        Runtime.withReadOnlySpan data (fun data_ptr data_len ->",
                "            let raw_value = R.Rfont_create(data_ptr, data_len)",
                "            if raw_value = R.R_INVALID_ID then",
                "                Error (Raven.Error.lastOr \"Rfont_create\")",
                "            else Ok (Raven.Types.Font.FromRaw raw_value)",
                "        )",
            ],
        },
        {
            "raw": "Rtexture_create",
            "name": "textureCreateSpan",
            "signature": "(data: ReadOnlySpan<byte>) : Result<Raven.Types.Texture, RavenError>",
            "body": [
                "        Runtime.withReadOnlySpan data (fun data_ptr data_len ->",
                "            let raw_value = R.Rtexture_create(data_ptr, data_len)",
                "            if raw_value = R.R_INVALID_ID then",
                "                Error (Raven.Error.lastOr \"Rtexture_create\")",
                "            else Ok (Raven.Types.Texture.FromRaw raw_value)",
                "        )",
            ],
        },
        {
            "raw": "Rtexture_create_async",
            "name": "textureCreateAsyncSpan",
            "signature": "(data: ReadOnlySpan<byte>) : Result<Raven.Types.Texture, RavenError>",
            "body": [
                "        Runtime.withReadOnlySpan data (fun data_ptr data_len ->",
                "            let raw_value = R.Rtexture_create_async(data_ptr, data_len)",
                "            if raw_value = R.R_INVALID_ID then",
                "                Error (Raven.Error.lastOr \"Rtexture_create_async\")",
                "            else Ok (Raven.Types.Texture.FromRaw raw_value)",
                "        )",
            ],
        },
        {
            "raw": "Rimage_decode_info",
            "name": "imageDecodeInfoSpan",
            "signature": "(data: ReadOnlySpan<byte>) : bool * int * int * int * int",
            "body": [
                "        Runtime.withReadOnlySpan data (fun data_ptr data_len ->",
                "            let mutable out_width = 0",
                "            let mutable out_height = 0",
                "            let mutable out_frame_count = 0",
                "            let mutable out_loop_count = 0",
                "            let raw_value = R.Rimage_decode_info(data_ptr, data_len, NativePtr.toNativeInt &&out_width, NativePtr.toNativeInt &&out_height, NativePtr.toNativeInt &&out_frame_count, NativePtr.toNativeInt &&out_loop_count)",
                "            (raw_value <> 0), out_width, out_height, out_frame_count, out_loop_count",
                "        )",
            ],
        },
        {
            "raw": "Rimage_decode",
            "name": "imageDecodeSpan",
            "signature": "(data: ReadOnlySpan<byte>) : Raven.Types.Pixels voption",
            "body": [
                "        Runtime.withReadOnlySpan data (fun data_ptr data_len ->",
                "            let mutable out_width = 0",
                "            let mutable out_height = 0",
                "            let raw_value = R.Rimage_decode(data_ptr, data_len, NativePtr.toNativeInt &&out_width, NativePtr.toNativeInt &&out_height)",
                "            Buffers.pixels raw_value out_width out_height",
                "        )",
            ],
        },
        {
            "raw": "Rimage_decode_frame",
            "name": "imageDecodeFrameSpan",
            "signature": "(data: ReadOnlySpan<byte>) (frame: int) : (Raven.Types.Pixels * float) voption",
            "body": [
                "        Runtime.withReadOnlySpan data (fun data_ptr data_len ->",
                "            let mutable out_width = 0",
                "            let mutable out_height = 0",
                "            let mutable out_delay = 0.0",
                "            let raw_value = R.Rimage_decode_frame(data_ptr, data_len, frame, NativePtr.toNativeInt &&out_width, NativePtr.toNativeInt &&out_height, NativePtr.toNativeInt &&out_delay)",
                "            match Buffers.pixels raw_value out_width out_height with",
                "            | ValueSome pixels -> ValueSome (pixels, out_delay)",
                "            | ValueNone -> ValueNone",
                "        )",
            ],
        },
    ],
}

# The typed event subscriptions of the idiomatic layer. Every entry pins the
# raw setter, the F# module/function, the raw delegate, the exact handler type
# (arguments and return), the sender parameter that is not given to the
# handler, the conversion of each handler argument, the return protocol and
# the (widget id, event) key used to keep a stale subscription from clearing a
# newer delegate. Tasks that add events append entries here; the emitter below
# generates the wrapper for each one.
FS_EVENTS = [
    {
        "setter": "Rbutton_set_clicked_callback",
        "module": "Button",
        "name": "onClicked",
        "param": "button",
        "delegate": "ButtonClickedCallback",
        "handler": "unit -> unit",
        "sender": "button",
        # (raw parameter index, conversion) for the handler arguments.
        "args": [],
        "return": "void",
        "key": "clicked",
        "doc": "Called when the button is clicked.",
    },
    {
        "setter": "Rcheckbox_set_changed_callback",
        "module": "Checkbox",
        "name": "onChanged",
        "param": "checkbox",
        "delegate": "CheckboxChangedCallback",
        "handler": "bool -> unit",
        "sender": "checkbox",
        "args": [(1, "int->bool")],
        "return": "void",
        "key": "changed",
        "doc": "Called when the checked state changes.",
    },
    {
        "setter": "Rslider_set_changed_callback",
        "module": "Slider",
        "name": "onChanged",
        "param": "slider",
        "delegate": "SliderChangedCallback",
        "handler": "float32 -> unit",
        "sender": "slider",
        "args": [(1, "float32")],
        "return": "void",
        "key": "changed",
        "doc": "Called when the value changes.",
    },
    {
        "setter": "Rtext_input_set_changed_callback",
        "module": "TextInput",
        "name": "onChanged",
        "param": "textInput",
        "delegate": "TextChangedCallback",
        "handler": "string -> unit",
        "sender": "text_input",
        "args": [(1, "nativeint->string")],
        "return": "void",
        "key": "changed",
        "doc": "Called on every edit.",
    },
    {
        "setter": "Rtab_view_set_changed_callback",
        "module": "TabView",
        "name": "onChanged",
        "param": "tabView",
        "delegate": "TabChangedCallback",
        "handler": "int -> unit",
        "sender": "tab_view",
        "args": [(1, "int")],
        "return": "void",
        "key": "changed",
        "doc": "Called when the active tab changes.",
    },
    {
        "setter": "Rspin_box_set_changed_callback",
        "module": "SpinBox",
        "name": "onChanged",
        "param": "spinBox",
        "delegate": "SpinBoxChangedCallback",
        "handler": "float -> unit",
        "sender": "spin_box",
        "args": [(1, "float")],
        "return": "void",
        "key": "changed",
        "doc": "Called when the value changes.",
    },
    {
        "setter": "Rcombo_box_set_changed_callback",
        "module": "ComboBox",
        "name": "onChanged",
        "param": "comboBox",
        "delegate": "ComboBoxChangedCallback",
        "handler": "int -> unit",
        "sender": "combo_box",
        "args": [(1, "int")],
        "return": "void",
        "key": "changed",
        "doc": "Called when the selected item changes.",
    },
    {
        "setter": "Rcombo_box_set_text_changed_callback",
        "module": "ComboBox",
        "name": "onTextChanged",
        "param": "comboBox",
        "delegate": "ComboBoxTextCallback",
        "handler": "string -> unit",
        "sender": "combo_box",
        "args": [(1, "nativeint->string")],
        "return": "void",
        "key": "textChanged",
        "doc": "Called each time the user changes the text of an editable or searchable combo box.",
    },
    {
        "setter": "Rdate_picker_set_changed_callback",
        "module": "DatePicker",
        "name": "onChanged",
        "param": "datePicker",
        "delegate": "DateChangedCallback",
        "handler": "int -> int -> int -> unit",
        "sender": "date_picker",
        "args": [(1, "int"), (2, "int"), (3, "int")],
        "return": "void",
        "key": "changed",
        "doc": "Called when the user chooses a date.",
    },
    {
        "setter": "Rtime_picker_set_changed_callback",
        "module": "TimePicker",
        "name": "onChanged",
        "param": "timePicker",
        "delegate": "TimeChangedCallback",
        "handler": "int -> int -> int -> unit",
        "sender": "time_picker",
        "args": [(1, "int"), (2, "int"), (3, "int")],
        "return": "void",
        "key": "changed",
        "doc": "Called when the user changes the time.",
    },
    {
        "setter": "Rrating_set_changed_callback",
        "module": "Rating",
        "name": "onChanged",
        "param": "rating",
        "delegate": "RatingChangedCallback",
        "handler": "float32 -> unit",
        "sender": "rating",
        "args": [(1, "float32")],
        "return": "void",
        "key": "changed",
        "doc": "Called when the user changes the score.",
    },
    {
        "setter": "Rpagination_set_changed_callback",
        "module": "Pagination",
        "name": "onChanged",
        "param": "pagination",
        "delegate": "PageChangedCallback",
        "handler": "int -> unit",
        "sender": "pagination",
        "args": [(1, "int")],
        "return": "void",
        "key": "changed",
        "doc": "Called when the user goes to another page.",
    },
    {
        "setter": "Rbreadcrumb_set_clicked_callback",
        "module": "Breadcrumb",
        "name": "onClicked",
        "param": "breadcrumb",
        "delegate": "BreadcrumbCallback",
        "handler": "int -> unit",
        "sender": "breadcrumb",
        "args": [(1, "int")],
        "return": "void",
        "key": "clicked",
        "doc": "Called when the user clicks an item.",
    },
    {
        "setter": "Rcolor_picker_set_changed_callback",
        "module": "ColorPicker",
        "name": "onChanged",
        "param": "colorPicker",
        "delegate": "ColorChangedCallback",
        "handler": "float32 -> float32 -> float32 -> float32 -> unit",
        "sender": "picker",
        "args": [(1, "float32"), (2, "float32"), (3, "float32"), (4, "float32")],
        "return": "void",
        "key": "changed",
        "doc": "Called each time the user changes the color.",
    },
    {
        "setter": "Rlabel_set_link_callback",
        "module": "Label",
        "name": "onLink",
        "param": "label",
        "delegate": "LabelLinkCallback",
        "handler": "string -> unit",
        "sender": "label",
        "args": [(1, "nativeint->string")],
        "return": "void",
        "key": "link",
        "doc": "Called when the user clicks a link of a Markdown label.",
    },
    {
        "setter": "Rexpander_set_changed_callback",
        "module": "Expander",
        "name": "onChanged",
        "param": "expander",
        "delegate": "ExpanderChangedCallback",
        "handler": "bool -> unit",
        "sender": "expander",
        "args": [(1, "int->bool")],
        "return": "void",
        "key": "changed",
        "doc": "Called when the expander unfolds or folds.",
    },
    {
        "setter": "Rtext_input_set_committed_callback",
        "module": "TextInput",
        "name": "onCommitted",
        "param": "textInput",
        "delegate": "TextChangedCallback",
        "handler": "string -> unit",
        "sender": "text_input",
        "args": [(1, "nativeint->string")],
        "return": "void",
        "key": "committed",
        "doc": "Called when Enter is pressed.",
    },
    {
        "setter": "Rimage_set_finished_callback",
        "module": "Image",
        "name": "onFinished",
        "param": "image",
        "delegate": "ImageFinishedCallback",
        "handler": "unit -> unit",
        "sender": "image",
        "args": [],
        "return": "void",
        "key": "finished",
        "doc": "Called when the animation stops after its last play.",
    },
    {
        "setter": "Rtoast_set_action_callback",
        "module": "Toast",
        "name": "onAction",
        "param": "toast",
        "delegate": "ToastCallback",
        "handler": "unit -> unit",
        "sender": "toast",
        "args": [],
        "return": "void",
        "key": "action",
        "doc": "Called by the button of a message, which then hides.",
    },
    {
        "setter": "Rlist_view_set_selection_changed_callback",
        "module": "ListView",
        "name": "onSelectionChanged",
        "param": "listView",
        "delegate": "ListEventCallback",
        "handler": "int -> unit",
        "sender": "list_view",
        "args": [(1, "int")],
        "return": "void",
        "key": "selectionChanged",
        "doc": "Called when the selected row changes.",
    },
    {
        "setter": "Rlist_view_set_activated_callback",
        "module": "ListView",
        "name": "onActivated",
        "param": "listView",
        "delegate": "ListEventCallback",
        "handler": "int -> unit",
        "sender": "list_view",
        "args": [(1, "int")],
        "return": "void",
        "key": "activated",
        "doc": "Called when the user activates a row.",
    },
    {
        "setter": "Rlist_view_set_item_color_callback",
        "module": "ListView",
        "name": "onItemColor",
        "param": "listView",
        "delegate": "ListItemColorCallback",
        "handler": "int -> Raven.Types.Color voption",
        "sender": "list_view",
        "args": [(1, "int")],
        "special": "color",
        "outputs": ["r", "g", "b", "a"],
        "return": "int",
        "fallback": 0,
        "key": "itemColor",
        "doc": "Called for each row the list draws to choose the color of its text; ValueSome sets it and ValueNone keeps the theme's.",
    },
    {
        "setter": "Rtree_view_set_selection_changed_callback",
        "module": "TreeView",
        "name": "onSelectionChanged",
        "param": "treeView",
        "delegate": "TreeEventCallback",
        "handler": "Raven.Types.Widget -> unit",
        "sender": "tree_view",
        "args": [(1, "uint32->Widget")],
        "return": "void",
        "key": "selectionChanged",
        "doc": "Called when the selected item changes.",
    },
    {
        "setter": "Rtree_view_set_context_callback",
        "module": "TreeView",
        "name": "onContext",
        "param": "treeView",
        "delegate": "TreeContextCallback",
        "handler": "Raven.Types.Widget -> float32 -> float32 -> unit",
        "sender": "tree_view",
        "args": [(1, "uint32->Widget"), (2, "float32"), (3, "float32")],
        "return": "void",
        "key": "context",
        "doc": "Called when the user asks for the context menu of an item.",
    },
    {
        "setter": "Rtable_set_selection_changed_callback",
        "module": "Table",
        "name": "onSelectionChanged",
        "param": "table",
        "delegate": "TableEventCallback",
        "handler": "int -> unit",
        "sender": "table",
        "args": [(1, "int")],
        "return": "void",
        "key": "selectionChanged",
        "doc": "Called when the selected row changes.",
    },
    {
        "setter": "Rtable_set_sort_callback",
        "module": "Table",
        "name": "onSort",
        "param": "table",
        "delegate": "TableSortCallback",
        "handler": "int -> bool -> unit",
        "sender": "table",
        "args": [(1, "int"), (2, "int->bool")],
        "return": "void",
        "key": "sort",
        "doc": "Called when the user sorts a column.",
    },
    {
        "setter": "Rtable_set_cell_edited_callback",
        "module": "Table",
        "name": "onCellEdited",
        "param": "table",
        "delegate": "TableCellEditedCallback",
        "handler": "int -> int -> string -> bool",
        "sender": "table",
        "args": [(1, "int"), (2, "int"), (3, "nativeint->string")],
        # The raw delegate returns int: the typed handler returns bool and
        # the wrapper keeps the edit (1) or rejects it (0).
        "return": "int",
        "boolReturn": True,
        "fallback": 0,
        "key": "cellEdited",
        "doc": "Called when an edit of a cell ends; returns whether the value is accepted.",
    },
    {
        "setter": "Rtable_set_cell_color_callback",
        "module": "Table",
        "name": "onCellColor",
        "param": "table",
        "delegate": "TableCellColorCallback",
        "handler": "int -> int -> Raven.Types.Color voption",
        "sender": "table",
        "args": [(1, "int"), (2, "int")],
        "special": "color",
        "outputs": ["r", "g", "b", "a"],
        "return": "int",
        "fallback": 0,
        "key": "cellColor",
        "doc": "Called for each cell the table draws to choose the color of its text; ValueSome sets it and ValueNone keeps the theme's.",
    },
    {
        "setter": "Rmenu_item_set_clicked_callback",
        "module": "MenuItem",
        "name": "onClicked",
        "param": "item",
        "delegate": "MenuItemClickedCallback",
        "handler": "unit -> unit",
        "sender": "item",
        "args": [],
        "return": "void",
        "key": "clicked",
        "doc": "Called when the item is chosen.",
    },
    {
        "setter": "Rtile_view_set_selection_changed_callback",
        "module": "TileView",
        "name": "onSelectionChanged",
        "param": "tileView",
        "delegate": "TileEventCallback",
        "handler": "int -> unit",
        "sender": "tile_view",
        "args": [(1, "int")],
        "return": "void",
        "key": "selectionChanged",
        "doc": "Called when the selected tile changes.",
    },
    {
        "setter": "Rplot_set_view_changed_callback",
        "module": "PlotView",
        "name": "onViewChanged",
        "param": "plotView",
        "delegate": "PlotViewCallback",
        "handler": "unit -> unit",
        "sender": "plot",
        "args": [],
        "return": "void",
        "key": "viewChanged",
        "doc": "Called when the visible range of the plot changes.",
    },
    {
        "setter": "Rplot_set_drag_line_callback",
        "module": "PlotView",
        "name": "onDragLine",
        "param": "plotView",
        "delegate": "PlotDragLineCallback",
        "handler": "int -> float -> unit",
        "sender": "plot",
        "args": [(1, "int"), (2, "float")],
        "return": "void",
        "key": "dragLine",
        "doc": "Called when the user drags a line of the plot.",
    },
    {
        "setter": "Rplot_set_series_toggled_callback",
        "module": "PlotView",
        "name": "onSeriesToggled",
        "param": "plotView",
        "delegate": "PlotSeriesCallback",
        "handler": "int -> bool -> unit",
        "sender": "plot",
        "args": [(1, "int"), (2, "int->bool")],
        "return": "void",
        "key": "seriesToggled",
        "doc": "Called when the user shows or hides a series in the legend.",
    },
    {
        "setter": "Rchart_set_slice_clicked_callback",
        "module": "Chart",
        "name": "onSliceClicked",
        "param": "chart",
        "delegate": "ChartSliceCallback",
        "handler": "int -> bool -> unit",
        "sender": "chart",
        "args": [(1, "int"), (2, "int->bool")],
        "return": "void",
        "key": "sliceClicked",
        "doc": "Called when the user clicks a slice.",
    },
    {
        "setter": "Rchart_set_cell_clicked_callback",
        "module": "Chart",
        "name": "onCellClicked",
        "param": "chart",
        "delegate": "ChartCellCallback",
        "handler": "int -> int -> float32 -> unit",
        "sender": "chart",
        "args": [(1, "int"), (2, "int"), (3, "float32")],
        "return": "void",
        "key": "cellClicked",
        "doc": "Called when the user clicks a cell of a heatmap.",
    },
    {
        "setter": "Rpdf_view_set_page_changed_callback",
        "module": "PdfView",
        "name": "onPageChanged",
        "param": "pdfView",
        "delegate": "PdfPageChangedCallback",
        "handler": "int -> unit",
        "sender": "view",
        "args": [(1, "int")],
        "return": "void",
        "key": "pageChanged",
        "doc": "Called when the shown page changes.",
    },
    {
        "setter": "Rcarousel_set_page_changed_callback",
        "module": "Carousel",
        "name": "onPageChanged",
        "param": "carousel",
        "delegate": "CarouselPageChangedCallback",
        "handler": "int -> unit",
        "sender": "carousel",
        "args": [(1, "int")],
        "return": "void",
        "key": "pageChanged",
        "doc": "Called when the shown page changes.",
    },
    {
        "setter": "Rmap_view_set_marker_clicked_callback",
        "module": "MapView",
        "name": "onMarkerClicked",
        "param": "mapView",
        "delegate": "MapMarkerCallback",
        "handler": "int -> unit",
        "sender": "map",
        "args": [(1, "int")],
        "return": "void",
        "key": "markerClicked",
        "doc": "Called when the user clicks a marker.",
    },
    {
        "setter": "Rmap_view_set_tile_callback",
        "module": "MapView",
        "name": "onTile",
        "param": "mapView",
        "delegate": "MapTileCallback",
        "handler": "int -> int -> int -> unit",
        "sender": "map",
        "args": [(1, "int"), (2, "int"), (3, "int")],
        "return": "void",
        "key": "tile",
        "doc": "Called for a tile the view needs, with its zoom, x and y.",
    },
    {
        "setter": "Rmap_view_set_tile_cancel_callback",
        "module": "MapView",
        "name": "onTileCancel",
        "param": "mapView",
        "delegate": "MapTileCallback",
        "handler": "int -> int -> int -> unit",
        "sender": "map",
        "args": [(1, "int"), (2, "int"), (3, "int")],
        "return": "void",
        "key": "tileCancel",
        "doc": "Called when a tile asked for and not answered yet is no longer wanted.",
    },
    {
        "setter": "Rmap_view_set_view_changed_callback",
        "module": "MapView",
        "name": "onViewChanged",
        "param": "mapView",
        "delegate": "MapViewCallback",
        "handler": "float -> float -> float -> unit",
        "sender": "map",
        "args": [(1, "float"), (2, "float"), (3, "float")],
        "return": "void",
        "key": "viewChanged",
        "doc": "Called when the user moves the map, with the latitude, longitude and zoom shown.",
    },
    {
        "setter": "Rsystem_web_view_set_message_callback",
        "module": "SystemWebView",
        "name": "onMessage",
        "param": "webView",
        "delegate": "SystemWebViewMessageCallback",
        "handler": "string -> unit",
        "sender": "view",
        "args": [(1, "nativeint->string")],
        "return": "void",
        "key": "message",
        "doc": "Called with a message posted by the page.",
    },
    {
        "setter": "Rsystem_web_view_set_event_callback",
        "module": "SystemWebView",
        "name": "onEvent",
        "param": "webView",
        "delegate": "SystemWebViewEventCallback",
        "handler": "Raven.Types.SystemWebViewEvent -> unit",
        "sender": "view",
        "args": [(1, "enum:SystemWebViewEvent")],
        "return": "void",
        "key": "event",
        "doc": "Called when the state of the page changes.",
    },
    {
        "setter": "Rtimeline_set_time_callback",
        "module": "Timeline",
        "name": "onTime",
        "param": "timeline",
        "delegate": "TimelineTimeCallback",
        "handler": "float -> unit",
        "sender": "timeline",
        "args": [(1, "float")],
        "return": "void",
        "key": "time",
        "doc": "Called when the playhead moves.",
    },
    {
        "setter": "Rblock_editor_set_changed_callback",
        "module": "BlockEditor",
        "name": "onChanged",
        "param": "blockEditor",
        "delegate": "BlockEditorCallback",
        "handler": "int -> unit",
        "sender": "editor",
        "args": [(1, "int")],
        "return": "void",
        "key": "changed",
        "doc": "Called when the selected block changes.",
    },
    {
        "setter": "Rblock_editor_set_clicked_callback",
        "module": "BlockEditor",
        "name": "onClicked",
        "param": "blockEditor",
        "delegate": "BlockEditorCallback",
        "handler": "int -> unit",
        "sender": "editor",
        "args": [(1, "int")],
        "return": "void",
        "key": "clicked",
        "doc": "Called when the user clicks a block.",
    },
    {
        "setter": "Rblock_editor_set_context_callback",
        "module": "BlockEditor",
        "name": "onContext",
        "param": "blockEditor",
        "delegate": "BlockEditorContextCallback",
        "handler": "int -> float32 -> float32 -> unit",
        "sender": "editor",
        "args": [(1, "int"), (2, "float32"), (3, "float32")],
        "return": "void",
        "key": "context",
        "doc": "Called when the user asks for the context menu of a block.",
    },
    {
        "setter": "Rdiff_view_set_line_clicked_callback",
        "module": "DiffView",
        "name": "onLineClicked",
        "param": "diffView",
        "delegate": "DiffViewLineCallback",
        "handler": "Raven.Types.DiffSide -> int -> bool -> unit",
        "sender": "diff_view",
        "args": [(1, "enum:DiffSide"), (2, "int"), (3, "int->bool")],
        "return": "void",
        "key": "lineClicked",
        "doc": "Called when the user clicks a line.",
    },
    {
        "setter": "Rnode_graph_set_moved_callback",
        "module": "NodeGraph",
        "name": "onMoved",
        "param": "nodeGraph",
        "delegate": "NodeGraphItemCallback",
        "handler": "int -> unit",
        "sender": "graph",
        "args": [(1, "int")],
        "return": "void",
        "key": "moved",
        "doc": "Called when the user moves a node.",
    },
    {
        "setter": "Rnode_graph_set_activated_callback",
        "module": "NodeGraph",
        "name": "onActivated",
        "param": "nodeGraph",
        "delegate": "NodeGraphItemCallback",
        "handler": "int -> unit",
        "sender": "graph",
        "args": [(1, "int")],
        "return": "void",
        "key": "activated",
        "doc": "Called when the user double-clicks a node.",
    },
    {
        "setter": "Rnode_graph_set_canvas_activated_callback",
        "module": "NodeGraph",
        "name": "onCanvasActivated",
        "param": "nodeGraph",
        "delegate": "NodeGraphPointCallback",
        "handler": "int -> float32 -> float32 -> unit",
        "sender": "graph",
        "args": [(1, "int"), (2, "float32"), (3, "float32")],
        "return": "void",
        "key": "canvasActivated",
        "doc": "Called when the user double-clicks the empty canvas.",
    },
    {
        "setter": "Rnode_graph_set_connect_callback",
        "module": "NodeGraph",
        "name": "onConnect",
        "param": "nodeGraph",
        "delegate": "NodeGraphConnectCallback",
        "handler": "int -> int -> bool",
        "sender": "graph",
        "args": [(1, "int"), (2, "int")],
        "return": "int",
        "boolReturn": True,
        "fallback": "0",
        "key": "connect",
        "doc": "Called before the user links an output pin to an input pin; return true to accept.",
    },
    {
        "setter": "Rnode_graph_set_context_callback",
        "module": "NodeGraph",
        "name": "onContext",
        "param": "nodeGraph",
        "delegate": "NodeGraphContextCallback",
        "handler": "int -> float32 -> float32 -> unit",
        "sender": "graph",
        "args": [(1, "int"), (2, "float32"), (3, "float32")],
        "return": "void",
        "key": "context",
        "doc": "Called when the user asks for the context menu of a node or of the canvas.",
    },
    {
        "setter": "Rnode_graph_set_linked_callback",
        "module": "NodeGraph",
        "name": "onLinked",
        "param": "nodeGraph",
        "delegate": "NodeGraphItemCallback",
        "handler": "int -> unit",
        "sender": "graph",
        "args": [(1, "int")],
        "return": "void",
        "key": "linked",
        "doc": "Called after the user made a link.",
    },
    {
        "setter": "Rnode_graph_set_pin_clicked_callback",
        "module": "NodeGraph",
        "name": "onPinClicked",
        "param": "nodeGraph",
        "delegate": "NodeGraphPointCallback",
        "handler": "int -> float32 -> float32 -> unit",
        "sender": "graph",
        "args": [(1, "int"), (2, "float32"), (3, "float32")],
        "return": "void",
        "key": "pinClicked",
        "doc": "Called when the user clicks a pin without pulling a wire.",
    },
    {
        "setter": "Rnode_graph_set_removed_callback",
        "module": "NodeGraph",
        "name": "onRemoved",
        "param": "nodeGraph",
        "delegate": "NodeGraphItemCallback",
        "handler": "int -> unit",
        "sender": "graph",
        "args": [(1, "int")],
        "return": "void",
        "key": "removed",
        "doc": "Called when the user deletes a node, before it is removed.",
    },
    {
        "setter": "Rnode_graph_set_selection_callback",
        "module": "NodeGraph",
        "name": "onSelectionChanged",
        "param": "nodeGraph",
        "delegate": "NodeGraphItemCallback",
        "handler": "int -> unit",
        "sender": "graph",
        "args": [(1, "int")],
        "return": "void",
        "key": "selectionChanged",
        "doc": "Called when the selection changed; the item is the node just clicked, or 0.",
    },
    {
        "setter": "Rnode_graph_set_unlinked_callback",
        "module": "NodeGraph",
        "name": "onUnlinked",
        "param": "nodeGraph",
        "delegate": "NodeGraphItemCallback",
        "handler": "int -> unit",
        "sender": "graph",
        "args": [(1, "int")],
        "return": "void",
        "key": "unlinked",
        "doc": "Called before a link the user removed goes; its pins can still be read.",
    },
    {
        "setter": "Rnode_graph_set_wire_dropped_callback",
        "module": "NodeGraph",
        "name": "onWireDropped",
        "param": "nodeGraph",
        "delegate": "NodeGraphPointCallback",
        "handler": "int -> float32 -> float32 -> unit",
        "sender": "graph",
        "args": [(1, "int"), (2, "float32"), (3, "float32")],
        "return": "void",
        "key": "wireDropped",
        "doc": "Called when the user lets go of a wire on nothing.",
    },
    {
        "setter": "Rtext_editor_set_changed_callback",
        "module": "TextEditorEvents",
        "name": "onChanged",
        "param": "editor",
        "delegate": "TextEditorChangedCallback",
        "handler": "unit -> unit",
        "sender": "editor",
        "args": [],
        "return": "void",
        "key": "changed",
        "doc": "Called after each change made by the user or by TextEditor.insertText.",
    },
    {
        "setter": "Rtext_editor_set_completion_callback",
        "module": "TextEditorEvents",
        "name": "onCompletion",
        "param": "editor",
        "delegate": "CompletionCallback",
        "handler": "string -> unit",
        "sender": "editor",
        "args": [(1, "nativeint->string")],
        "return": "void",
        "key": "completion",
        "doc": "Called each time the editor gathers its proposals, with the start of the word being typed.",
    },
    {
        "setter": "Rtext_editor_set_zoom_callback",
        "module": "TextEditorEvents",
        "name": "onZoom",
        "param": "editor",
        "delegate": "TextEditorZoomCallback",
        "handler": "float32 -> unit",
        "sender": "editor",
        "args": [(1, "float32")],
        "return": "void",
        "key": "zoom",
        "doc": "Called when the user zoomed.",
    },
    {
        "setter": "Rtext_editor_set_hover_callback",
        "module": "TextEditorEvents",
        "name": "onHover",
        "param": "editor",
        "delegate": "TextEditorHoverCallback",
        "handler": "int -> int -> string option",
        "sender": "editor",
        "args": [(1, "int"), (2, "int")],
        "special": "utf8Return",
        "return": "nativeint",
        "key": "hover",
        "doc": "Called while the pointer moves over text without a marker; the returned text is shown as a tooltip.",
    },
    {
        "setter": "Rtable_set_activated_callback",
        "module": "Table",
        "name": "onActivated",
        "param": "table",
        "delegate": "TableEventCallback",
        "handler": "int -> unit",
        "sender": "table",
        "args": [(1, "int")],
        "return": "void",
        "key": "activated",
        "doc": "Called on double click or Enter; this also fires the action of the widget.",
    },
    {
        "setter": "Rtab_view_set_close_callback",
        "module": "TabView",
        "name": "onClose",
        "param": "tabView",
        "delegate": "TabCloseCallback",
        "handler": "int -> Raven.Types.Widget -> bool",
        "sender": "tab_view",
        "args": [(1, "int"), (2, "uint32->Widget")],
        "return": "int",
        "boolReturn": True,
        "fallback": 0,
        "key": "close",
        "doc": "Called when the user closes a tab; return true to delete its page now.",
    },
    {
        "setter": "Rtree_view_set_activated_callback",
        "module": "TreeView",
        "name": "onActivated",
        "param": "treeView",
        "delegate": "TreeEventCallback",
        "handler": "Raven.Types.Widget -> unit",
        "sender": "tree_view",
        "args": [(1, "uint32->Widget")],
        "return": "void",
        "key": "activated",
        "doc": "Called on double click or Enter; this also fires the action of the widget.",
    },
    {
        "setter": "Rtimeline_set_activated_callback",
        "module": "Timeline",
        "name": "onActivated",
        "param": "timeline",
        "delegate": "TimelineItemCallback",
        "handler": "int -> unit",
        "sender": "timeline",
        "args": [(1, "int")],
        "return": "void",
        "key": "activated",
        "doc": "Called when an item is double-clicked.",
    },
    {
        "setter": "Rtimeline_set_changed_callback",
        "module": "Timeline",
        "name": "onChanged",
        "param": "timeline",
        "delegate": "TimelineItemCallback",
        "handler": "int -> unit",
        "sender": "timeline",
        "args": [(1, "int")],
        "return": "void",
        "key": "changed",
        "doc": "Called for each item the user moved, stretched or retimed, as it happens.",
    },
    {
        "setter": "Rtimeline_set_removed_callback",
        "module": "Timeline",
        "name": "onRemoved",
        "param": "timeline",
        "delegate": "TimelineItemCallback",
        "handler": "int -> unit",
        "sender": "timeline",
        "args": [(1, "int")],
        "return": "void",
        "key": "removed",
        "doc": "Called when the user deletes an item, before it is removed.",
    },
    {
        "setter": "Rtimeline_set_selection_callback",
        "module": "Timeline",
        "name": "onSelectionChanged",
        "param": "timeline",
        "delegate": "TimelineItemCallback",
        "handler": "int -> unit",
        "sender": "timeline",
        "args": [(1, "int")],
        "return": "void",
        "key": "selectionChanged",
        "doc": "Called when the selection changed; the index is the item just clicked, or 0.",
    },
    {
        "setter": "Rtile_view_set_activated_callback",
        "module": "TileView",
        "name": "onActivated",
        "param": "tileView",
        "delegate": "TileEventCallback",
        "handler": "int -> unit",
        "sender": "tile_view",
        "args": [(1, "int")],
        "return": "void",
        "key": "activated",
        "doc": "Called on double click or Enter; this also fires the action of the widget.",
    },
    {
        "setter": "Rtile_view_set_context_callback",
        "module": "TileView",
        "name": "onContext",
        "param": "tileView",
        "delegate": "TileContextCallback",
        "handler": "int -> float32 -> float32 -> unit",
        "sender": "tile_view",
        "args": [(1, "int"), (2, "float32"), (3, "float32")],
        "return": "void",
        "key": "context",
        "doc": "Called when the user asks for the context menu of a tile.",
    },
    {
        "setter": "Rtile_view_set_drag_out_callback",
        "module": "TileView",
        "name": "onDragOut",
        "param": "tileView",
        "delegate": "TileEventCallback",
        "handler": "int -> unit",
        "sender": "tile_view",
        "args": [(1, "int")],
        "return": "void",
        "key": "dragOut",
        "doc": "Called when the user starts dragging the selected tiles out of the window.",
    },
    {
        "setter": "Rtile_view_set_section_toggled_callback",
        "module": "TileView",
        "name": "onSectionToggled",
        "param": "tileView",
        "delegate": "TileEventCallback",
        "handler": "int -> unit",
        "sender": "tile_view",
        "args": [(1, "int")],
        "return": "void",
        "key": "sectionToggled",
        "doc": "Called when the user folds or unfolds a section; the index is the section.",
    },
    {
        "setter": "Rtile_view_set_drag_data_callback",
        "module": "TileView",
        "name": "onDragData",
        "param": "tileView",
        "delegate": "TileDragDataCallback",
        "handler": "unit -> string option",
        "sender": "tile_view",
        "args": [],
        "special": "utf8Return",
        "return": "nativeint",
        "key": "dragData",
        "doc": "Called to give the data of a drag of the selected tiles instead of their indices; the returned text is copied by Raven.",
    },
    {
        "setter": "Rdock_area_set_changed_callback",
        "module": "DockArea",
        "name": "onChanged",
        "param": "dockArea",
        "delegate": "DockChangedCallback",
        "handler": "unit -> unit",
        "sender": "area",
        "args": [],
        "return": "void",
        "key": "changed",
        "doc": "Called when a panel was moved, resized, shown or hidden.",
    },
    {
        "setter": "Rdock_area_set_close_callback",
        "module": "DockArea",
        "name": "onClose",
        "param": "dockArea",
        "delegate": "DockCloseCallback",
        "handler": "Raven.Types.Widget -> bool",
        "sender": "area",
        "args": [(1, "uint32->Widget")],
        "return": "int",
        "boolReturn": True,
        "fallback": "0",
        "key": "close",
        "doc": "Called when the user closes a panel; return true to close it.",
    },
    {
        "setter": "Rfile_browser_set_accepted_callback",
        "module": "FileBrowser",
        "name": "onAccepted",
        "param": "fileBrowser",
        "delegate": "FileBrowserCallback",
        "handler": "string -> unit",
        "sender": "browser",
        "args": [(1, "nativeint->string")],
        "return": "void",
        "key": "accepted",
        "doc": "Called with the chosen path when the user accepts.",
    },
    {
        "setter": "Rfile_browser_set_cancelled_callback",
        "module": "FileBrowser",
        "name": "onCancelled",
        "param": "fileBrowser",
        "delegate": "FileBrowserCallback",
        "handler": "string -> unit",
        "sender": "browser",
        "args": [(1, "nativeint->string")],
        "return": "void",
        "key": "cancelled",
        "doc": "Called with the current path when the user cancels.",
    },
    {
        "setter": "Rfile_browser_set_selection_changed_callback",
        "module": "FileBrowser",
        "name": "onSelectionChanged",
        "param": "fileBrowser",
        "delegate": "FileBrowserCallback",
        "handler": "string -> unit",
        "sender": "browser",
        "args": [(1, "nativeint->string")],
        "return": "void",
        "key": "selectionChanged",
        "doc": "Called when the selection changes, with the entry under the cursor.",
    },
    {
        "setter": "Risland_set_changed_callback",
        "module": "Island",
        "name": "onChanged",
        "param": "island",
        "delegate": "IslandChangedCallback",
        "handler": "bool -> unit",
        "sender": "island",
        "args": [(1, "int->bool")],
        "return": "void",
        "key": "changed",
        "doc": "Called when the island is expanded or collapsed.",
    },
    {
        "setter": "Rviewport_set_resize_callback",
        "module": "ViewportEvents",
        "name": "onResize",
        "param": "viewport",
        "delegate": "ViewportResizeCallback",
        "handler": "int -> int -> unit",
        "sender": "viewport",
        "args": [(1, "int"), (2, "int")],
        "return": "void",
        "key": "resize",
        "doc": "Called when the size of the viewport changed, in pixels.",
    },
    # The global, window, widget and resource event shapes. "scope" selects
    # the shape: "core" has no sender, "window" is keyed by a window,
    # "widget" by a widget and "resource" by a resource (a tray).
    {
        "setter": "Rset_frame_callback",
        "module": "CoreEvents",
        "name": "onFrame",
        "scope": "core",
        "delegate": "FrameCallback",
        "handler": "float -> unit",
        "args": [(0, "float")],
        "return": "void",
        "key": "frame",
        "doc": "Called once per frame with the seconds since the previous one.",
    },
    {
        "setter": "Rset_app_event_callback",
        "module": "CoreEvents",
        "name": "onAppEvent",
        "scope": "core",
        "delegate": "AppEventCallback",
        "handler": "Raven.Types.AppEvent -> unit",
        "args": [(0, "enum:AppEvent")],
        "return": "void",
        "key": "appEvent",
        "doc": "Called when the system changes the state of the application.",
    },
    {
        "setter": "Rset_device_reset_callback",
        "module": "CoreEvents",
        "name": "onDeviceReset",
        "scope": "core",
        "delegate": "DeviceResetCallback",
        "handler": "unit -> unit",
        "args": [],
        "return": "void",
        "key": "deviceReset",
        "doc": "Called after the GPU device was lost and Raven rebuilt its resources; recreate large pixel-backed textures here.",
    },
    {
        "setter": "Rlocale_set_changed_callback",
        "module": "LocaleEvents",
        "name": "onChanged",
        "scope": "core",
        "delegate": "LocaleChangedCallback",
        "handler": "string -> unit",
        "args": [(0, "nativeint->string")],
        "return": "void",
        "key": "changed",
        "doc": "Called after the language or the tables changed (the widgets are already updated).",
    },
    {
        "setter": "Rnotification_set_callback",
        "module": "NotificationEvents",
        "name": "onEvent",
        "scope": "core",
        "delegate": "NotificationCallback",
        "handler": "string -> Raven.Types.NotificationEvent -> string option -> unit",
        "args": [(0, "nativeint->string"),
                 (1, "enum:NotificationEvent"),
                 (2, "nativeint->string option")],
        "return": "void",
        "key": "notificationEvent",
        "doc": "Called on the UI thread when the user clicks a notification or one of its buttons, or dismisses it.",
    },
    {
        "setter": "Rnotification_set_clicked_callback",
        "module": "NotificationEvents",
        "name": "onClicked",
        "scope": "core",
        "delegate": "NotificationClickedCallback",
        "handler": "unit -> unit",
        "args": [],
        "return": "void",
        "key": "notificationClicked",
        "doc": "Called when the user clicks a notification shown by Notification.show (onEvent also tells which one).",
    },
    {
        "setter": "Rscript_set_log_callback",
        "module": "ScriptEvents",
        "name": "onLog",
        "scope": "core",
        "delegate": "ScriptLogCallback",
        "handler": "string -> unit",
        "args": [(0, "nativeint->string")],
        "return": "void",
        "key": "log",
        "doc": "Called with each message app.log writes, instead of the standard output.",
    },
    {
        "setter": "Rscript_set_diagnostic_callback",
        "module": "ScriptEvents",
        "name": "onDiagnostic",
        "scope": "core",
        "delegate": "ScriptDiagnosticCallback",
        "handler": "Raven.Types.ScriptDiagnostic -> unit",
        # The six raw arguments become one record, so the generic argument
        # conversions cannot build the call.
        "special": "scriptDiagnostic",
        "args": [],
        "return": "void",
        "key": "diagnostic",
        "doc": "Receives the diagnostics of the scripts instead of the error callback.",
    },
    {
        "setter": "Rxml_set_reload_callback",
        "module": "XmlEvents",
        "name": "onReload",
        "scope": "core",
        "delegate": "XmlReloadCallback",
        "handler": "string -> bool -> unit",
        "args": [(0, "nativeint->string"), (1, "int->bool")],
        "return": "void",
        "key": "reload",
        "doc": "Called after Raven reloaded the interface from its file; ok is false when the file could not be used (the interface is unchanged).",
    },
    {
        "setter": "Rtray_set_clicked_callback",
        "module": "TrayEvents",
        "name": "onClicked",
        "scope": "resource",
        "param": "tray",
        "delegate": "TrayClickedCallback",
        "handler": "Raven.Types.MouseButton -> unit",
        "sender": "tray",
        "args": [(1, "enum:MouseButton")],
        "return": "void",
        "key": "clicked",
        "doc": "Called when the tray icon is clicked.",
    },
    {
        "setter": "Rwindow_set_close_callback",
        "module": "WindowEvents",
        "name": "onClose",
        "scope": "window",
        "param": "window",
        "delegate": "WindowCloseCallback",
        "handler": "unit -> bool",
        "sender": "window",
        "args": [],
        "return": "int",
        "boolReturn": True,
        "fallback": 1,
        "key": "close",
        "doc": "Called when the user asks to close the window; return true to let it close.",
    },
    {
        "setter": "Rwindow_set_resize_callback",
        "module": "WindowEvents",
        "name": "onResize",
        "scope": "window",
        "param": "window",
        "delegate": "WindowResizeCallback",
        "handler": "int -> int -> unit",
        "sender": "window",
        "args": [(1, "int"), (2, "int")],
        "return": "void",
        "key": "resize",
        "doc": "Called after the window was resized, with its logical size.",
    },
    {
        "setter": "Rwindow_set_keyboard_callback",
        "module": "WindowEvents",
        "name": "onKeyboard",
        "scope": "window",
        "param": "window",
        "delegate": "KeyboardCallback",
        "handler": "bool -> float32 -> unit",
        "sender": "window",
        "args": [(1, "int->bool"), (2, "float32")],
        "return": "void",
        "key": "keyboard",
        "doc": "Called when the on-screen keyboard appears, changes height or goes away.",
    },
    {
        "setter": "Rwindow_set_event_hook",
        "module": "WindowEvents",
        "name": "onEventHook",
        "scope": "window",
        "param": "window",
        "delegate": "WindowEventHook",
        "handler": "Raven.Types.InputEvent -> bool",
        "sender": "window",
        "args": [(1, "nativeint->InputEvent")],
        "return": "int",
        "boolReturn": True,
        "fallback": "0",
        "key": "eventHook",
        "doc": "Called for every window event before any widget; return true when the hook handled it.",
    },
    {
        "setter": "Rwindow_set_back_callback",
        "module": "WindowEvents",
        "name": "onBack",
        "scope": "window",
        "param": "window",
        "delegate": "BackCallback",
        "handler": "unit -> bool",
        "sender": "window",
        "args": [],
        "return": "int",
        "boolReturn": True,
        "fallback": 0,
        "key": "back",
        "doc": "Called when the system asks to go back; return true when the application handled it.",
    },
    {
        "setter": "Rwindow_set_drop_callback",
        "module": "WindowEvents",
        "name": "onDrop",
        "scope": "window",
        "param": "window",
        "delegate": "DropCallback",
        "handler": "Raven.Types.DropEvent -> bool",
        "sender": "target",
        "args": [(1, "nativeint->DropEvent")],
        "return": "int",
        "boolReturn": True,
        "fallback": 0,
        "key": "drop",
        "doc": "Called when files or text are dragged over the window; return true to accept.",
    },
    {
        "setter": "Rwidget_set_touch_callback",
        "module": "WidgetEvents",
        "name": "onTouch",
        "scope": "widget",
        "param": "widget",
        "delegate": "TouchCallback",
        "handler": "Raven.Types.TouchEvent -> bool",
        "sender": "widget",
        "args": [(1, "nativeint->TouchEvent")],
        "return": "int",
        "boolReturn": True,
        "fallback": 0,
        "key": "touch",
        "doc": "Called for each touch on the widget; return true to take the finger.",
    },
    {
        "setter": "Rwidget_set_pen_callback",
        "module": "WidgetEvents",
        "name": "onPen",
        "scope": "widget",
        "param": "widget",
        "delegate": "PenCallback",
        "handler": "Raven.Types.PenEvent -> bool",
        "sender": "widget",
        "args": [(1, "nativeint->PenEvent")],
        "return": "int",
        "boolReturn": True,
        "fallback": 0,
        "key": "pen",
        "doc": "Called for each pen event on the widget; return true to take the stroke.",
    },
    {
        "setter": "Rwidget_set_gesture_callback",
        "module": "WidgetEvents",
        "name": "onGesture",
        "scope": "widget",
        "param": "widget",
        "delegate": "GestureCallback",
        "handler": "Raven.Types.GestureEvent -> bool",
        "sender": "widget",
        "args": [(1, "nativeint->GestureEvent")],
        "return": "int",
        "boolReturn": True,
        "fallback": 0,
        "key": "gesture",
        "doc": "Called for each gesture on the widget; return true to take it.",
    },
    {
        "setter": "Rwidget_set_drop_callback",
        "module": "WidgetEvents",
        "name": "onDrop",
        "scope": "widget",
        "param": "widget",
        "delegate": "DropCallback",
        "handler": "Raven.Types.DropEvent -> bool",
        "sender": "target",
        "args": [(1, "nativeint->DropEvent")],
        "return": "int",
        "boolReturn": True,
        "fallback": 0,
        "key": "drop",
        "doc": "Called when files or text are dragged over the widget; return true to accept.",
    },
    {
        "setter": "Rwidget_set_event_callback",
        "module": "WidgetEvents",
        "name": "onEvent",
        "scope": "widget",
        "param": "widget",
        "delegate": "WidgetEventCallback",
        "handler": "Raven.Types.InputEvent -> bool",
        "sender": "widget",
        "args": [(1, "nativeint->InputEvent")],
        "return": "int",
        "boolReturn": True,
        "fallback": 0,
        "key": "event",
        "doc": "Called before the widget handles an input event; return true to consume it.",
    },
    {
        "setter": "Rwidget_set_destroy_callback",
        "module": "WidgetEvents",
        "name": "onDestroy",
        "scope": "widget",
        "param": "widget",
        "delegate": "WidgetDestroyCallback",
        "handler": "unit -> unit",
        "sender": "widget",
        "args": [],
        "return": "void",
        "key": "destroy",
        "doc": "Called when the widget is destroyed.",
    },
    {
        "setter": "Rdate_picker_set_selection_callback",
        "module": "DatePicker",
        "name": "onSelectionChanged",
        "param": "datePicker",
        "delegate": "DateSelectionCallback",
        "handler": "int -> int -> int -> int -> int -> int -> unit",
        "sender": "date_picker",
        "args": [(1, "int"), (2, "int"), (3, "int"), (4, "int"), (5, "int"), (6, "int")],
        "return": "void",
        "key": "selectionChanged",
        "doc": "Called once per range the user chooses in the calendar or with a preset.",
    },
    {
        "setter": "Rlottie_view_set_callback",
        "module": "LottieView",
        "name": "onEvent",
        "param": "view",
        "delegate": "LottieCallback",
        "handler": "Raven.Types.LottieEvent -> unit",
        "sender": "view",
        "args": [(1, "enum:LottieEvent")],
        "return": "void",
        "key": "event",
        "doc": "Called when the animation completes its segment or loops.",
    },
    {
        "setter": "Rnode_graph_set_group_changed_callback",
        "module": "NodeGraph",
        "name": "onGroupChanged",
        "param": "graph",
        "delegate": "NodeGraphItemCallback",
        "handler": "int -> unit",
        "sender": "graph",
        "args": [(1, "int")],
        "return": "void",
        "key": "groupChanged",
        "doc": "Called for each group the user moved or resized.",
    },
    {
        "setter": "Rnode_graph_set_group_removed_callback",
        "module": "NodeGraph",
        "name": "onGroupRemoved",
        "param": "graph",
        "delegate": "NodeGraphItemCallback",
        "handler": "int -> unit",
        "sender": "graph",
        "args": [(1, "int")],
        "return": "void",
        "key": "groupRemoved",
        "doc": "Called when the user deletes a selected group, before it is removed.",
    },
    {
        "setter": "Rrich_text_editor_set_changed_callback",
        "module": "RichTextEditor",
        "name": "onChanged",
        "param": "editor",
        "delegate": "RichTextChangedCallback",
        "handler": "unit -> unit",
        "sender": "editor",
        "args": [],
        "return": "void",
        "key": "changed",
        "doc": "Called after each change of the document.",
    },
    {
        "setter": "Rrich_text_editor_set_selection_callback",
        "module": "RichTextEditor",
        "name": "onSelectionChanged",
        "param": "editor",
        "delegate": "RichTextChangedCallback",
        "handler": "unit -> unit",
        "sender": "editor",
        "args": [],
        "return": "void",
        "key": "selectionChanged",
        "doc": "Called when the selection or caret moves.",
    },
    {
        "setter": "Rrich_text_editor_set_link_callback",
        "module": "RichTextEditor",
        "name": "onLink",
        "param": "editor",
        "delegate": "RichTextLinkCallback",
        "handler": "string -> unit",
        "sender": "editor",
        "args": [(1, "nativeint->string")],
        "return": "void",
        "key": "link",
        "doc": "Called when a link is followed.",
    },
    {
        "setter": "Rtree_table_set_expanded_callback",
        "module": "TreeTable",
        "name": "onExpanded",
        "param": "treeTable",
        "delegate": "TreeTableExpandCallback",
        "handler": "int -> bool -> unit",
        "sender": "tree_table",
        "args": [(1, "int"), (2, "int->bool")],
        "return": "void",
        "key": "expanded",
        "doc": "Called when a node opens or closes.",
    },
    {
        "setter": "Rvideo_view_set_fullscreen_callback",
        "module": "VideoView",
        "name": "onFullscreenRequested",
        "param": "view",
        "delegate": "VideoViewFullscreenCallback",
        "handler": "bool -> unit",
        "sender": "view",
        "args": [(1, "int->bool")],
        "return": "void",
        "key": "fullscreenRequested",
        "doc": "Called when the controls ask to enter or leave full screen.",
    },
]

# Every callback-taking function in the C API is accounted for below: typed by
# the generated event table (FS_EVENTS), typed by a handwritten/internal wrapper
# (FS_TYPED_ELSEWHERE), or raw-only with an explicit rationale (FS_RAW_ONLY).
# FS_CALLBACK_FIELDS accounts for every callback/raw function-pointer field of
# a C structure.
FS_RAW_ONLY = {
    "Rviewport_set_draw_callback":
        "raw RViewportDrawInfo*; render-thread typed viewport drawing is out of scope",
    "Rpermission_request":
        "permission request one-shot callback; no typed permission request helper with result handling, so use Raven.Raw directly",
    "Rcamera_take_photo":
        "device camera one-shot callback; result and picked-file data are not wrapped by the typed F# API, so use Raven.Raw directly",
    "Rphoto_pick":
        "device photo picker one-shot callback; result and picked-file data are not wrapped by the typed F# API, so use Raven.Raw directly",
    "Rshare_show":
        "device share sheet one-shot callback; the completion result is not wrapped by the typed F# API, so use Raven.Raw directly",
    "Rlist_view_set_virtual_items":
        "virtual list data model callback; the delegate is called on demand for rows, so use Raven.Raw directly",
    "Rtable_set_virtual_rows":
        "virtual table data model callback; the delegate is called on demand for rows, so use Raven.Raw directly",
    "Rtile_view_set_items":
        "virtual tile item data model callback; the delegate is called on demand, so use Raven.Raw directly",
    "Rtile_view_set_sections":
        "virtual tile section data model callback; the delegate is called on demand, so use Raven.Raw directly",
    "Rnotification_set_fallback":
        "notification fallback callback; NotificationEvents covers installed callbacks only, so use Raven.Raw directly",
    "Rsystem_web_view_run_javascript":
        "async JavaScript result callback; result and error strings are not wrapped by a typed evaluation helper, so use Raven.Raw directly",
    "Rdock_area_set_float_window":
        "float-window callback; the typed DockArea API has no callback form, so use Raven.Raw directly",
    "Rwidget_set_accessible_action":
        "accessibility press callback; configure accessible actions through Raven.Raw directly",
    "Rdialog_open":
        "dialog closed callback; Dialogs typed API is synchronous, so use Raven.Raw directly",
    "Rpopup_open":
        "popup closed callback; only exercised through Raven.Raw in tests",
    "Rtask_run_async":
        "async task callback; runs on a worker thread and Subscription posts through Rtask_post only, so run tasks through Raven.Raw directly",
    "Rparallel_for":
        "parallel range callback; runs on worker threads and the calling thread, so use Raven.Raw directly",
    "Rxml_register_tag":
        "custom XML tag create/attribute callbacks; register tags through Raven.Raw directly",
    "Rdrag_begin_external":
        "external drag lifecycle callback; not wrapped by typed events, so use Raven.Raw directly",
    "Rdevice_set_restored_callback":
        "answers after an application restart carry RPickedFile* arrays and are not wrapped by the typed device API, so use Raven.Raw directly",
    "Rmedia_player_set_event_callback":
        "media player events have no typed Raven.Types event scope, so use Raven.Raw directly",
    "Rtree_table_set_icon_callback":
        "virtual tree icon callback returns a texture Rid; use Raven.Raw directly",
    "Rtree_table_set_virtual":
        "virtual tree data model callbacks supply node counts, children and text on demand, so use Raven.Raw directly",
}

FS_TYPED_ELSEWHERE = {
    "Raction_bind": "Action.bind in src/Api.fs",
    "Raction_bind_with_parameters": "Action.bindWithParameters in src/Api.fs",
    "Raction_set_default_handler": "Action.setDefaultHandler in src/Api.fs",
    "Rerror_set_callback": "Error.setCallback in src/Api.fs",
    "Rtimer_create": "CoreImpl.timerStart in src/Api.fs",
    "Rtask_post": "UiDispatcher.post in src/Subscription.fs (internal helper)",
    "Rfile_open_async": "DeviceFiles.openFileAsync in src/Api.fs",
    "Rfile_save_async": "DeviceFiles.saveFileAsync in src/Api.fs",
    "Rfile_export_async": "DeviceFiles.exportFileAsync in src/Api.fs",
    "Rfile_select_folder_async": "DeviceFiles.selectFolderAsync in src/Api.fs",
    "Rcustom_set_paint_callback": "Custom.onPaint in src/Painter.fs",
    "Rcustom_set_measure_callback": "Custom.onMeasure in src/Painter.fs",
}

FS_CALLBACK_FIELDS = {
    ("RAllocator", "alloc"):
        "raw unmanaged allocator function pointer; supplied by host C code",
    ("RAllocator", "realloc"):
        "raw unmanaged reallocator function pointer; supplied by host C code",
    ("RAllocator", "free"):
        "raw unmanaged deallocator function pointer; supplied by host C code",
    ("RHostPlatformDesc", "set_cursor"):
        "raw unmanaged host set_cursor pointer; supplied by platform host C code",
    ("RHostPlatformDesc", "clipboard_set"):
        "raw unmanaged host clipboard_set pointer; supplied by platform host C code",
    ("RHostPlatformDesc", "clipboard_get"):
        "raw unmanaged host clipboard_get pointer; supplied by platform host C code",
    ("RHostPlatformDesc", "wake"):
        "raw unmanaged host wake pointer; supplied by platform host C code",
    ("RHostPlatformDesc", "permission_status"):
        "raw unmanaged host permission_status pointer; supplied by platform host C code",
    ("RHostPlatformDesc", "permission_request"):
        "raw unmanaged host permission_request pointer; supplied by platform host C code",
    ("RHostPlatformDesc", "service_request"):
        "raw unmanaged host service_request pointer; supplied by platform host C code",
    ("RHostPlatformDesc", "open_url"):
        "raw unmanaged host open_url pointer; supplied by platform host C code",
    ("RHostPlatformDesc", "haptic"):
        "raw unmanaged host haptic pointer; supplied by platform host C code",
    ("RHostPlatformDesc", "download"):
        "raw unmanaged host download pointer; supplied by platform host C code",
}

IMPL_MODULE = {
    "core": "CoreImpl",
    "window": "WindowImpl",
    "widget": "WidgetImpl",
    "layout": "LayoutImpl",
    "controls": "ControlsImpl",
    "text_editor": "TextEditorImpl",
    "style": "StyleImpl",
    "resources": "ResourcesImpl",
    "dialogs": "DialogsImpl",
    "xml": "XmlImpl",
    "shell": "ShellImpl",
}


def module_name(module):
    """Text_editor -> TextEditor."""
    return "".join(part[:1].upper() + part[1:] for part in module.split("_"))


def function_name(name):
    """font_set_variant -> fontSetVariant."""
    parts = name.split("_")
    return safe(parts[0] + "".join(p[:1].upper() + p[1:] for p in parts[1:]))


FS_HANDLE_TYPE_NAMES = {"xml_node": "XmlNode", "document": "Document",
                        "media_player": "MediaPlayer"}

# Raw destroy functions that the typed layer routes through Runtime.destroyHandle
# so the managed token/subscription registries are pruned at the same time.
FS_DESTROY_KINDS = {
    "Rwindow_destroy": "Window",
    "Rwidget_destroy": "Widget",
    "Rfont_destroy": "Font",
    "Rtexture_destroy": "Texture",
    "Rshader_destroy": "Shader",
    "Rxml_document_destroy": "Document",
    "Rtimer_destroy": "Timer",
    "Rtray_destroy": "Resource",
    "Rpdf_document_delete": "Resource",
    "Rmedia_player_destroy": "MediaPlayer",
}

# Resource creators whose native type needs its matching destroy function
# registered with the returned handle. Resource covers trays and PDF documents.
# Tray handles can be read back with Rtray_is_valid; PDF documents have no
# Rpdf_document_is_valid query, so their destroyer reports success after the
# native guarded delete call.
FS_RESOURCE_DESTROYERS = {
    "Rtray_create": ("Rtray_destroy", "Rtray_is_valid"),
    "Rpdf_document_create": ("Rpdf_document_delete", None),
}


def handle_type(handle):
    return "Raven.Types." + FS_HANDLE_TYPE_NAMES.get(
        handle, handle[:1].upper() + handle[1:])


fs_param_handle = core.param_handle
fs_return_handle = core.return_handle


def fs_enum(detail):
    return "Raven.Types." + enum_name(detail)


def raw_enum(detail):
    return "R." + enum_name(detail)


def c_base(ctype):
    return ctype.replace("const ", "").replace("*", "").strip()


def float_type(ctype):
    return "float" if c_base(ctype) == "double" else "float32"


def result_is_creator(f, handle):
    return (f.name in RESULT_RETURNS
            or (shared.is_creator(f)
                and handle in core.CREATABLE_HANDLES))


def find_param(f, name):
    """A C parameter by its header name, then by its local name."""
    for p in f.params:
        if p.name == name:
            return p
    return shared.c_param(f, name)


def fs_param_type(api, f, local, raw_type):
    p = find_param(f, local)
    if f.name in shared.SIZE_PAIRS and p is not None and p.name == shared.SIZE_PAIRS[f.name]:
        return "string" if f.name in FS_TEXT_SIZE_PAIRS else "byte[]"
    if raw_type == "rid":
        handle = handle_type(fs_param_handle(f, p) if p is not None else "widget")
        if p is not None and (f.name, p.name) in OPTION_PARAMS:
            return handle + " option"
        return handle
    if raw_type == "int":
        if p is None:
            return "int"
        domain = shared.bits_domain(f.name, p.name)
        if domain is not None:
            return fs_enum(domain)
        kind, detail = classify(p.ctype, api)
        if kind == "enum":
            return fs_enum(detail)
        return "int"
    if raw_type == "bool":
        return "bool"
    if raw_type == "float":
        return float_type(p.ctype if p is not None else "float")
    if raw_type in ("string", "string option"):
        return raw_type
    if raw_type == "Unsigned.uint32":
        return "int"
    return None


def fs_result_type(api, f, name, raw_type):
    p = find_param(f, name) if name != "result" else None
    if raw_type == "rid":
        handle = fs_return_handle(f) if name == "result" else \
            (fs_param_handle(f, p) if p is not None else "widget")
        result = handle_type(handle)
        if name == "result":
            if f.name in VOPTION_RETURNS:
                return result + " voption"
            if result_is_creator(f, handle):
                return "Result<%s, RavenError>" % result
        return result
    if raw_type == "int":
        if name == "result":
            domain = shared.bits_return_domain(f.name)
            if domain is not None:
                return fs_enum(domain)
            kind, detail = classify(f.ret, api)
            if kind == "enum":
                return fs_enum(detail)
            return "int"
        if p is None:
            return "int"
        kind, detail = classify(p.ctype, api)
        if kind == "out" and isinstance(detail, tuple) and detail[0] == "scalar":
            scalar = detail[1]
            if scalar == "uint32":
                return "int"
            return SCALAR.get(scalar, scalar)
        return "int"
    if raw_type == "bool":
        return "bool"
    if raw_type == "float":
        return float_type(p.ctype if p is not None else f.ret)
    if raw_type in ("string", "string option"):
        return raw_type
    if raw_type == "Unsigned.uint32":
        return "int"
    return None


def fs_param_expr(api, f, local, raw_type):
    p = find_param(f, local)
    if raw_type == "rid":
        handle = fs_param_handle(f, p) if p is not None else "widget"
        if handle == "target":
            if p is not None and (f.name, p.name) in OPTION_PARAMS:
                return ("(match %s with"
                        " | Some (Raven.Types.WindowTarget window) -> window.Value"
                        " | Some (Raven.Types.WidgetTarget widget) -> widget.Value"
                        " | None -> R.R_INVALID_ID)" % local)
            return ("(match %s with"
                    " | Raven.Types.WindowTarget window -> window.Value"
                    " | Raven.Types.WidgetTarget widget -> widget.Value)" % local)
        if p is not None and (f.name, p.name) in OPTION_PARAMS:
            return ("(match %s with Some value -> value.Value" % local
                    + " | None -> R.R_INVALID_ID)")
        return local + ".Value"
    if raw_type == "int":
        if p is not None:
            domain = shared.bits_domain(f.name, p.name)
            if domain is not None:
                return "uint32 (int %s)" % local
            kind, detail = classify(p.ctype, api)
            if kind == "enum":
                return "enum<%s> (int %s)" % (raw_enum(detail), local)
        return local
    if raw_type == "bool":
        return "(if %s then 1 else 0)" % local
    if raw_type in ("string", "float"):
        return local
    if raw_type == "string option":
        return "Option.toObj %s" % local
    if raw_type == "Unsigned.uint32":
        return "uint32 %s" % local
    return None


def fs_result_expr(api, f, name, raw_type, expr):
    if raw_type == "rid":
        handle = fs_return_handle(f) if name == "result" else \
            (fs_param_handle(f, find_param(f, name)) if name != "result" else "widget")
        return "%s.FromRaw %s" % (handle_type(handle), expr)
    if raw_type == "int":
        if name == "result":
            domain = shared.bits_return_domain(f.name)
            if domain is not None:
                return "enum<%s> (int %s)" % (fs_enum(domain), expr)
            kind, detail = classify(f.ret, api)
            if kind == "enum":
                return "enum<%s> (int %s)" % (fs_enum(detail), expr)
            return expr
        return expr
    if raw_type == "bool":
        return "(%s <> 0)" % expr
    if raw_type == "float":
        return expr
    if raw_type == "string":
        return "Runtime.text %s" % expr
    if raw_type == "string option":
        return "Runtime.textOption %s" % expr
    if raw_type == "Unsigned.uint32":
        return "int %s" % expr
    return None


def fs_zero(ctype):
    base = c_base(ctype)
    return {
        "int": "0", "float": "0.0f", "double": "0.0",
        "uint32": "0u", "uint64": "0UL", "size_t": "0un", "uintptr": "0un",
        "uint8": "0uy", "char": "0uy",
    }.get(base, "0")


def fs_default_expr(type_name, what, api):
    """The value a read returns when a handle argument is stale."""
    text = type_name.strip()
    if " * " in text:
        return "(" + ", ".join(
            fs_default_expr(part, what, api) for part in text.split(" * ")) + ")"
    if text == "unit":
        return "()"
    if text == "bool":
        return "false"
    if text == "int":
        return "0"
    if text == "float32":
        return "0.0f"
    if text == "float":
        return "0.0"
    if text == "string":
        return '""'
    if text.endswith(" voption"):
        return "ValueNone"
    if text.endswith(" option"):
        return "None"
    if text.startswith("Result<"):
        return "Error (Raven.Error.invalidHandle %s)" % shared.quote_fsharp_string(what)
    if text == "byte[]":
        return "[||]"
    if text in ("Raven.Types.ErrorCode", "Raven.Types.ErrorSeverity"):
        return "%s.ofInt 0" % text
    if text.startswith("Raven.Types."):
        suffix = text[len("Raven.Types."):]
        for enum in api.enums:
            if enum_name(enum.name) == suffix:
                # Match OCaml's of_int 0: zero is the empty flag set and the
                # default stale value even for enums that do not name 0.
                return "enum<%s> 0" % text
    raise ValueError("cannot express stale-handle default for %s of %s"
                     % (text, what))


def is_tree_item_param(f, p):
    if p is None:
        return False
    if f.name.startswith("Rtree_item_"):
        return True
    return f.name.startswith("Rtree_view_") and p.name in ("item", "parent_item")


def fs_handle_guard(f, p, local):
    handle = fs_param_handle(f, p) if p is not None else "widget"
    optional = p is not None and (f.name, p.name) in OPTION_PARAMS
    if handle == "widget" and is_tree_item_param(f, p):
        if optional:
            return ("(match %s with None -> true | Some value ->"
                    " value.IsCurrent && Raven.Runtime.isTreeItemRaw value.Value)" % local)
        return "(%s.IsCurrent && Raven.Runtime.isTreeItemRaw %s.Value)" % (local, local)
    if handle == "target":
        pattern = (
            "| Some (Raven.Types.WindowTarget window) -> window.IsCurrent"
            " | Some (Raven.Types.WidgetTarget widget) -> widget.IsCurrent"
            " | None -> true" if optional else
            "| Raven.Types.WindowTarget window -> window.IsCurrent"
            " | Raven.Types.WidgetTarget widget -> widget.IsCurrent")
        return "(match %s with %s)" % (local, pattern)
    if optional:
        return "(match %s with None -> true | Some value -> value.IsCurrent)" % local
    return "%s.IsCurrent" % local


def fs_wrapper(api, file, f):
    if f.name in shared.IDIOMATIC_SKIP:
        return None
    if f.name in FS_BUFFER_FUNCTIONS:
        return None
    name = function_name(shared.idiomatic_name(file, f))
    if not name or name in FS_OVERRIDES.get(file, set()):
        return None
    try:
        call = shared.public_call(api, f)
    except ValueError:
        return None
    params = []
    param_raw = {}
    param_for = {}
    guards = []
    for local, raw_type, _label in call["params"]:
        p = find_param(f, local)
        if p is None:
            return None
        itype = fs_param_type(api, f, local, raw_type)
        if itype is None:
            return None
        params.append((local, itype))
        param_raw[p.name] = raw_type
        param_for[p.name] = local
        if raw_type == "rid":
            guards.append(fs_handle_guard(f, p, local))
    result_types = []
    result_raw = {}
    for rname, _read, raw_type in call["results"]:
        itype = fs_result_type(api, f, rname, raw_type)
        if itype is None:
            return None
        result_types.append(itype)
        result_raw[rname] = raw_type
    outputs = [p for p in f.params if shared.is_output(api, f, p)]
    out_zero = {}
    for p in outputs:
        kind, detail = classify(p.ctype, api)
        if kind not in ("out", "cstr_out"):
            return None
        out_zero[p.name] = "0n" if kind == "cstr_out" else fs_zero(p.ctype)
        if p.name not in result_raw:
            return None
        if kind == "out" and isinstance(detail, tuple) and detail[0] != "scalar":
            return None
    has_return = classify(f.ret, api)[0] != "void"
    if len(call["results"]) != (1 if has_return else 0) + len(outputs):
        return None
    if len(call["results"]) > 1 and (f.name in VOPTION_RETURNS or f.name in RESULT_RETURNS):
        return None
    handle = fs_return_handle(f) if f.ret == "Rid" else None
    create = (len(call["results"]) == 1 and call["results"][0][2] == "rid"
              and result_is_creator(f, handle))
    voption = (len(call["results"]) == 1 and f.name in VOPTION_RETURNS)
    if create:
        result = "Result<%s, RavenError>" % handle_type(handle)
    elif voption:
        result = handle_type(handle) + " voption"
    elif not result_types:
        result = "unit"
    elif len(result_types) == 1:
        result = result_types[0]
    else:
        result = " * ".join(result_types)
    out_locals = {}
    for p in outputs:
        out_locals[p.name] = safe("out_" + shared.local_name(p.name).rstrip("_"))
    size_pair = None
    data_name = shared.SIZE_PAIRS.get(f.name)
    if data_name is not None:
        names = [p.name for p in f.params]
        position = names.index(data_name)
        if position + 1 >= len(f.params) or f.params[position + 1].ctype != "size_t":
            return None
        size_pair = {
            "data": data_name,
            "size": f.params[position + 1].name,
            "type": "string" if f.name in FS_TEXT_SIZE_PAIRS else "byte[]",
        }
    return {
        "name": name,
        "function": f,
        "params": params,
        "guards": guards,
        "param_raw": param_raw,
        "param_for": param_for,
        "results": call["results"],
        "result_types": result_types,
        "result_raw": result_raw,
        "result": result,
        "outputs": outputs,
        "out_locals": out_locals,
        "out_zero": out_zero,
        "raw_name": f.name,
        "has_return": has_return,
        "create": create,
        "voption": voption,
        "handle": handle,
        "size_pair": size_pair,
        "doc": f.doc,
    }


FS_SAFE_POINT_PREFIXES = (
    "Rhost_inject_", "Rwindow_inject_", "Rtest_",
)
FS_SAFE_POINT_FUNCTIONS = {
    "Rpoll_events", "Rwait_events", "Rinject_app_event",
}


def fs_wraps_safe_point(raw_name):
    """Public wrappers that pump/deliver events or synthetic input and thus
    can close windows synchronously: they run inside a native-dispatch scope
    and flush deferred close pruning in a finally block."""
    return (raw_name in FS_SAFE_POINT_FUNCTIONS
            or raw_name.startswith(FS_SAFE_POINT_PREFIXES))


def emit_wrapper(out, api, f, wrapper):
    doc(out, FS_DOC_OVERRIDES.get(f.name, f.doc), "    ")
    params = wrapper["params"]
    arguments = " ".join("(%s: %s)" % (safe(local), t) for local, t in params) or "()"
    out.append("    let %s %s : %s =" % (wrapper["name"], arguments, wrapper["result"]))
    prefix = "        "
    body = []

    def line(text):
        body.append(prefix + text)

    for p in wrapper["outputs"]:
        local = wrapper["out_locals"][p.name]
        line("let mutable %s = %s" % (local, wrapper["out_zero"][p.name]))
    size_pair = wrapper["size_pair"]
    raw_args = []
    for p in f.params:
        if p.name in wrapper["out_locals"]:
            raw_args.append("NativePtr.toNativeInt &&%s" % wrapper["out_locals"][p.name])
            continue
        if size_pair is not None and p.name == size_pair["size"]:
            raw_args.append("data_len")
            continue
        if size_pair is not None and p.name == size_pair["data"]:
            raw_args.append("data_ptr")
            continue
        if p.name not in wrapper["param_for"]:
            return False
        raw = wrapper["param_raw"][p.name]
        expression = fs_param_expr(api, f, wrapper["param_for"][p.name], raw)
        if expression is None:
            return False
        raw_args.append(expression)
    call = "R.%s(%s)" % (wrapper["raw_name"], ", ".join(raw_args))
    results = wrapper["results"]
    if wrapper["create"]:
        line("let raw_value = %s" % call)
        line("if raw_value = R.R_INVALID_ID then")
        line("    Error (Raven.Error.lastOr %s)" % shared.quote_fsharp_string(wrapper["raw_name"]))
        if (wrapper["handle"] == "resource"
                and wrapper["raw_name"] in FS_RESOURCE_DESTROYERS):
            destroy, validity = FS_RESOURCE_DESTROYERS[wrapper["raw_name"]]
            line("else")
            line("    let handle = %s.FromRaw raw_value" % handle_type(wrapper["handle"]))
            if validity is not None:
                line("    Runtime.registerResourceDestroy handle.Packed (fun () ->")
                line("        if R.%s raw_value = 0 then true" % validity)
                line("        else")
                line("            R.%s raw_value" % destroy)
                line("            R.%s raw_value = 0)" % validity)
            else:
                line("    Runtime.registerResourceDestroy handle.Packed (fun () -> R.%s raw_value; true)"
                     % destroy)
            line("    Ok handle")
        else:
            line("else Ok (%s.FromRaw raw_value)" % handle_type(wrapper["handle"]))
    elif wrapper["voption"]:
        line("let raw_value = %s" % call)
        line("if raw_value = R.R_INVALID_ID then ValueNone")
        line("else ValueSome (%s.FromRaw raw_value)" % handle_type(wrapper["handle"]))
    elif not results:
        if wrapper["raw_name"] in FS_DESTROY_KINDS:
            rid_params = []
            for local, _ in wrapper["params"]:
                p = find_param(f, local)
                if p is not None and wrapper["param_raw"].get(p.name) == "rid":
                    rid_params.append(local)
            if len(rid_params) != 1:
                return False
            local = safe(rid_params[0])
            line("Runtime.destroyHandle Runtime.HandleKind.%s %s.Packed %s.Value |> ignore"
                 % (FS_DESTROY_KINDS[wrapper["raw_name"]], local, local))
        else:
            line(call)
    else:
        if wrapper["has_return"]:
            line("let raw_value = %s" % call)
        else:
            line(call)
        values = []
        if wrapper["has_return"]:
            rname, _read, raw_type = results[0]
            expression = fs_result_expr(api, f, rname, raw_type, "raw_value")
            if expression is None:
                return False
            values.append(expression)
        for p in wrapper["outputs"]:
            raw_type = wrapper["result_raw"][p.name]
            expression = fs_result_expr(api, f, p.name, raw_type, wrapper["out_locals"][p.name])
            if expression is None:
                return False
            values.append(expression)
        line(", ".join(values) if len(values) > 1 else values[0])
    lines = []
    if size_pair is not None:
        local = wrapper["param_for"].get(size_pair["data"])
        if local is None:
            return False
        if size_pair["type"] == "string":
            lines.append("%slet data_bytes = System.Text.Encoding.UTF8.GetBytes(%s)" % (prefix, safe(local)))
        else:
            lines.append("%slet data_bytes = %s" % (prefix, safe(local)))
        lines.append("%sRuntime.withPinned data_bytes (fun data_ptr data_len ->" % prefix)
        lines.extend("    " + text for text in body)
        lines.append(prefix + ")")
    else:
        lines.extend(body)
    if fs_wraps_safe_point(wrapper["raw_name"]) and lines:
        wrapped = [
            prefix + "try",
            prefix + "    Runtime.withNativeDispatch (fun () ->",
        ]
        for index, text in enumerate(lines):
            suffix = ")" if index == len(lines) - 1 else ""
            wrapped.append("        " + text + suffix)
        wrapped.append(prefix + "finally")
        wrapped.append(prefix + "    if Runtime.isUiThread() then")
        wrapped.append(prefix + "        Raven.DestroyImpl.flushPendingPrunes()")
        lines = wrapped
    guards = wrapper["guards"]
    if guards:
        condition = " && ".join("(%s)" % guard for guard in guards)
        out.append("        if not (%s) then" % condition)
        out.append("            %s" % fs_default_expr(wrapper["result"], wrapper["raw_name"], api))
        out.append("        else")
        out.extend("    " + text for text in lines)
    else:
        out.extend(lines)
    return True


def emit_idiomatic(api):
    out = []
    w = out.append
    w("// The public typed F# API.")
    w("//")
    w("// Generated from the C headers by tools/bindgen (Raven %s): do not edit." % api.version)
    w("// The application-facing modules are generated; the hand-written")
    w("// implementations live in CoreImpl, WindowImpl and the other *Impl modules.")
    w("")
    w("#nowarn \"9\" \"46\" \"51\"")
    w("")
    w("namespace Raven")
    w("")
    w("open System")
    w("open FSharp.NativeInterop")
    w("")
    w("module R = Raven.Raw")
    w("")
    raw_by_name = {candidate.name: candidate for candidate in api.functions}
    for file, module, functions in shared.grouped_functions(api):
        wrappers = []
        for f in functions:
            wrapper = fs_wrapper(api, file, f)
            if wrapper is not None:
                wrappers.append(wrapper)
        for wrapper in wrappers:
            if wrapper["raw_name"] == "Rtree_item_destroy":
                raise ValueError("Rtree_item_destroy must be a hand override (treeItemDestroy)")
        overrides = FS_OVERRIDES.get(file, set())
        buffers = FS_BUFFER_WRAPPERS.get(file, []) + FS_SPAN_WRAPPERS.get(file, [])
        aliases = FS_MODULE_ALIASES.get(file, [])
        if not wrappers and not overrides and not buffers and not aliases:
            continue
        fs_module = module_name(module)
        w("module %s =" % fs_module)
        for type_name, impl in TYPE_ALIASES.get(file, []):
            w("    type %s = %s.%s" % (type_name, impl, type_name))
        if TYPE_ALIASES.get(file):
            w("")
        for name in sorted(overrides):
            obsolete = FS_OBSOLETE_OVERRIDES.get((file, name))
            if obsolete is not None:
                w('    #nowarn "44"')
                w("    [<System.Obsolete(%s)>]" % shared.quote_fsharp_string(obsolete))
            w("    let %s = %s.%s" % (safe(name), IMPL_MODULE[file], safe(name)))
            if obsolete is not None:
                w('    #warnon "44"')
        for alias_name, target in aliases:
            w("    let %s = %s" % (safe(alias_name), target))
        if overrides or aliases:
            w("")
        seen = set(overrides)
        for alias_name, _target in aliases:
            seen.add(alias_name)
        for wrapper in wrappers:
            if wrapper["name"] in seen:
                raise ValueError("%s: duplicate F# name %s" % (file, wrapper["name"]))
            seen.add(wrapper["name"])
            if not emit_wrapper(out, api, wrapper["function"], wrapper):
                raise ValueError("%s: cannot emit %s" % (file, wrapper["raw_name"]))
            w("")
        for entry in buffers:
            f = raw_by_name.get(entry["raw"])
            if f is None:
                raise ValueError("%s: no raw function %s" % (file, entry["raw"]))
            if entry["name"] in seen:
                raise ValueError("%s: duplicate F# name %s" % (file, entry["name"]))
            seen.add(entry["name"])
            doc(out, FS_DOC_OVERRIDES.get(f.name, f.doc), "    ")
            w("    let %s %s =" % (entry["name"], entry["signature"]))
            out.extend(entry["body"])
            w("")
        w("")
    while out and out[-1] == "":
        out.pop()
    for public, impl, names, summary in FS_EXTRA_MODULES:
        if out and out[-1] != "":
            w("")
        w("/// %s" % summary)
        w("module %s =" % public)
        for name in names:
            w("    let %s = %s.%s" % (name, impl, name))
        w("")
    return "\n".join(out).rstrip() + "\n"


def fs_event_slot(entry):
    """The generated key of one native callback slot.

    The raw setter identifies the C callback field: two modules may subscribe
    to different callbacks of the same object under the same logical event
    name (SystemWebView.onEvent and WidgetEvents.onEvent both use "event").
    Keeping the setter in the key ensures a stale subscription only releases
    its own native slot.
    """
    return entry["key"] + "|" + entry["setter"]


def fs_event_argument(conversion, expression):
    """The F# expression of one handler argument, converted from the raw one."""
    if conversion == "int->bool":
        return "(%s <> 0)" % expression
    if conversion == "nativeint->string":
        return "Runtime.text %s" % expression
    if conversion == "nativeint->string option":
        return "Runtime.textOption %s" % expression
    if conversion == "uint32->Widget":
        return "Raven.Types.Widget.FromRaw %s" % expression
    if conversion.startswith("enum:"):
        return "enum<Raven.Types.%s> (int %s)" % (conversion[len("enum:"):], expression)
    if conversion.startswith("struct:"):
        return "Raven.Types.%s %s" % (conversion[len("struct:"):], expression)
    if conversion == "nativeint->TouchEvent":
        return "EventMarshal.touch %s" % expression
    if conversion == "nativeint->PenEvent":
        return "EventMarshal.pen %s" % expression
    if conversion == "nativeint->GestureEvent":
        return "EventMarshal.gesture %s" % expression
    if conversion == "nativeint->DropEvent":
        return "EventMarshal.drop %s" % expression
    if conversion == "nativeint->InputEvent":
        return "EventMarshal.input %s" % expression
    if conversion in ("int", "float32", "float", "uint32", "uint64",
                      "byte", "nativeint", "uintptr"):
        return expression
    raise ValueError("unknown F# event argument conversion %s" % conversion)


def fs_event_param(api, entry):
    """The raw delegate of an FS_EVENTS entry."""
    callback = None
    for candidate in api.callbacks:
        if callback_type(api, candidate.name) == entry["delegate"]:
            callback = candidate
            break
    if callback is None:
        raise ValueError("%s: no raw callback %s" % (entry["setter"], entry["delegate"]))
    return callback


def event_setters(api):
    """Every raw callback setter the typed layer must account for."""
    return sorted(
        f.name
        for f in api.functions
        if f.name.endswith("_callback")
        or f.name in ("Raction_set_default_handler", "Rwindow_set_event_hook")
    )


def _strip_fsharp_comments(text):
    """Blank out F# comments and string/char literals, keeping newlines.

    Handles nested ``(* ... *)`` block comments, ``//`` line comments, normal
    and verbatim/triple-quoted strings and char literals. The result has the
    same line layout but no code hidden in comments or strings can satisfy the
    validator regexes.
    """
    out = []
    i = 0
    n = len(text)
    depth = 0

    def space(count):
        out.extend(" " * count)

    def blank_char(ch):
        out.append("\n" if ch == "\n" else " ")

    def char_literal_end(start):
        j = start
        if j >= n:
            return None
        if text[j] == "\\":
            k = j + 1
            if k >= n:
                return None
            if text[k] in "uUxX":
                k += 1
                while k < n and text[k] not in "'\n" and k < start + 12:
                    k += 1
            else:
                k += 1
            if k < n and text[k] == "'":
                return k + 1
            return None
        if text[j] not in "'\n" and j + 1 < n and text[j + 1] == "'":
            return j + 2
        return None

    while i < n:
        if depth > 0:
            if text.startswith("(*", i):
                depth += 1
                space(2)
                i += 2
            elif text.startswith("*)", i):
                depth -= 1
                space(2)
                i += 2
            else:
                blank_char(text[i])
                i += 1
            continue
        if text.startswith("(*", i):
            depth = 1
            space(2)
            i += 2
        elif text.startswith("//", i):
            while i < n and text[i] != "\n":
                space(1)
                i += 1
        elif text.startswith('"""', i):
            space(3)
            i += 3
            while i < n:
                if text.startswith('"""', i):
                    space(3)
                    i += 3
                    break
                blank_char(text[i])
                i += 1
        elif text.startswith('@"', i):
            space(2)
            i += 2
            while i < n:
                if text[i] == '"':
                    if i + 1 < n and text[i + 1] == '"':
                        space(2)
                        i += 2
                    else:
                        space(1)
                        i += 1
                        break
                else:
                    blank_char(text[i])
                    i += 1
        elif text[i] == '"':
            space(1)
            i += 1
            while i < n:
                ch = text[i]
                if ch == "\\":
                    space(1)
                    i += 1
                    if i < n:
                        blank_char(text[i])
                        i += 1
                elif ch == '"':
                    space(1)
                    i += 1
                    break
                elif ch == "\n":
                    out.append("\n")
                    i += 1
                    break
                else:
                    blank_char(ch)
                    i += 1
        elif text[i] == "'":
            previous = text[i - 1] if i > 0 else ""
            if not (previous.isalnum() or previous in "_'"):
                finish = char_literal_end(i + 1)
                if finish is not None:
                    for k in range(i, finish):
                        blank_char(text[k])
                    i = finish
                    continue
            out.append(text[i])
            i += 1
        else:
            out.append(text[i])
            i += 1
    return "".join(out)


_FS_LET_RE = re.compile(
    r"^(\s*)let\s+(?:(?:internal|private|inline|rec|mutable|static)\s+)*"
    r"([A-Za-z_][A-Za-z0-9_']*)\b")
_FS_MODULE_RE = re.compile(
    r"^(\s*)module\s+(?:(?:internal|private|rec)\s+)*"
    r"([A-Za-z_][A-Za-z0-9_']*(?:\.[A-Za-z_][A-Za-z0-9_']*)*)\s*=")
_FS_FILE_MODULE_RE = re.compile(
    r"^(\s*)module\s+(?:(?:internal|private)\s+)*"
    r"([A-Za-z_][A-Za-z0-9_']*(?:\.[A-Za-z_][A-Za-z0-9_']*)*)\s*$")


def _fsharp_definitions(text):
    """Parse F# function definitions with their module path and body.

    The text must already have comments and literals blanked. A definition's
    body is every following line more indented than its ``let`` line.
    """
    lines = text.splitlines()
    definitions = []
    modules = []
    index = 0
    while index < len(lines):
        line = lines[index]
        stripped = line.strip()
        if not stripped:
            index += 1
            continue
        indent = len(line) - len(line.lstrip(" \t"))
        module = _FS_MODULE_RE.match(line)
        if module:
            while modules and (modules[-1][0] < 0
                               or indent <= modules[-1][0]):
                modules.pop()
            for part in module.group(2).split("."):
                modules.append((indent, part))
            index += 1
            continue
        file_module = _FS_FILE_MODULE_RE.match(line)
        if file_module:
            while modules and (modules[-1][0] < 0
                               or indent <= modules[-1][0]):
                modules.pop()
            # File-level `module Foo` has no `=` and contains unindented code.
            for part in file_module.group(2).split("."):
                modules.append((-1, part))
            index += 1
            continue
        while modules and indent <= modules[-1][0]:
            modules.pop()
        let = _FS_LET_RE.match(line)
        if let:
            decl_indent = len(let.group(1))
            end = index + 1
            while end < len(lines):
                following = lines[end]
                if not following.strip():
                    end += 1
                    continue
                following_indent = len(following) - len(following.lstrip(" \t"))
                if following_indent <= decl_indent:
                    break
                end += 1
            body = "\n".join(lines[index:end])
            definitions.append({
                "name": let.group(2),
                "module_path": tuple(name for _indent, name in modules),
                "indent": decl_indent,
                "body": body,
            })
            index = end
            continue
        index += 1
    return definitions


def _raw_call_pattern(name):
    return re.compile(r"\b(?:Raven\.)?(?:Raw|R)\." + re.escape(name) + r"\b")


def _fsharp_shadowed_names(body):
    """Basic parameter/local bindings that shadow same-module helpers.

    The scanner only follows top-level helpers. Parameters, local ``let``
    bindings and lambda parameters shadow those helpers inside a definition;
    ignoring the shadowed names prevents a wrapper that merely accepts a
    function parameter named like a helper from being considered to reach
    the helper's raw call.
    """
    shadowed = set()
    # Parameters on the definition header (up to the first top-level '=').
    header = []
    for line in body.splitlines():
        if "=" in line:
            header.append(line.split("=", 1)[0])
            break
        header.append(line)
    header_text = "\n".join(header)
    # Drop the leading `let` and the definition's own name.
    header_text = re.sub(
        r"^\s*let\s+(?:(?:internal|private|inline|rec|mutable|static)\s+)*"
        r"[A-Za-z_][A-Za-z0-9_']*", "", header_text, count=1)
    for identifier in re.findall(
            r"\b([a-z_][A-Za-z0-9_']*)\b", header_text):
        shadowed.add(identifier)
    # Local let bindings anywhere in the body (including the declaration).
    for identifier in re.findall(
            r"(?:^|\n)\s*let\s+(?:(?:mutable|rec|inline|private)\s+)*"
            r"([a-z_][A-Za-z0-9_']*)\b", body):
        shadowed.add(identifier)
    # Lambda parameters: `fun x y -> ...`.
    for params in re.findall(r"\bfun\s+([^->\n]+)->", body):
        for identifier in re.findall(
                r"\b([a-z_][A-Za-z0-9_']*)\b", params):
            shadowed.add(identifier)
    return shadowed


def _definitions_reach_raw(definitions, definition, raw_pattern, visited=None):
    if visited is None:
        visited = set()
    key = id(definition)
    if key in visited:
        return False
    visited.add(key)
    body = definition["body"]
    if raw_pattern.search(body):
        return True
    shadowed = _fsharp_shadowed_names(body)
    # Follow helpers declared in the same file/module (for example
    # Action.bindWithParameters -> bindParameters), excluding identifiers
    # shadowed by a parameter or local binding.
    for identifier in set(re.findall(r"\b([A-Za-z_][A-Za-z0-9_']*)\b", body)):
        if identifier in shadowed:
            continue
        for candidate in definitions:
            if (candidate is not definition
                    and candidate["name"] == identifier
                    and candidate["module_path"] == definition["module_path"]):
                if _definitions_reach_raw(
                        definitions, candidate, raw_pattern, visited):
                    return True
    return False


def validate_typed_elsewhere(source_root=None):
    """Check that each typed-elsewhere entry names a hand-written F# wrapper.

    The location string is documentation for the callback inventory. The
    referenced `.fs` source must exist, declare the named wrapper function in
    the named module and actually reach the raw C function call (directly or
    through a helper it calls). Comments and string literals are ignored so
    commented-out or quoted code cannot satisfy the check. Preprocessor
    directives (`#if`/`#else`) are not evaluated: every branch is scanned.
    """
    if source_root is None:
        source_root = os.path.join(
            os.path.dirname(os.path.dirname(os.path.dirname(
                os.path.abspath(__file__)))),
            "bindings", "fsharp")
    roots = [source_root]
    if os.path.basename(os.path.normpath(source_root)) == "fsharp":
        roots.append(os.path.join(os.path.dirname(os.path.normpath(source_root)),
                                  "fsharp-elmish"))
    extra_aliases = {}
    for public, impl, _names, _summary in FS_EXTRA_MODULES:
        extra_aliases[public] = impl
    for name, location in sorted(FS_TYPED_ELSEWHERE.items()):
        if not isinstance(location, str) or not location.strip():
            raise ValueError(
                "F#: typed-elsewhere entry %s has no handwritten wrapper "
                "location" % name)
        refs = re.findall(r"[A-Za-z0-9_./]+\.fs\b", location)
        if not refs:
            raise ValueError(
                "F#: typed-elsewhere entry %s must name a handwritten .fs "
                "wrapper" % name)
        named = location.split(" in ", 1)[0].strip()
        if "." in named:
            module_name, wrapper = named.rsplit(".", 1)
        else:
            module_name, wrapper = "", named
        if not wrapper:
            raise ValueError(
                "F#: typed-elsewhere entry %s names no wrapper function" % name)
        module_parts = tuple(part for part in module_name.split(".") if part)
        allowed_paths = set()
        if module_parts:
            allowed_paths.add(module_parts)
            if len(module_parts) == 1 and module_parts[0] in extra_aliases:
                allowed_paths.add((extra_aliases[module_parts[0]],))
        raw_pattern = _raw_call_pattern(name)
        found_wrapper = False
        found_raw = False
        parsed_files = []
        for ref in refs:
            candidates = []
            for root in roots:
                if "/" in ref:
                    candidates.append(os.path.join(root, ref))
                else:
                    candidates.extend([
                        os.path.join(root, "src", ref),
                        os.path.join(root, ref),
                    ])
            path = next((candidate for candidate in candidates
                         if os.path.isfile(candidate)), None)
            if path is None:
                raise ValueError(
                    "F#: typed-elsewhere entry %s references missing "
                    "handwritten source %s" % (name, ref))
            with open(path, encoding="utf-8") as handle:
                text = _strip_fsharp_comments(handle.read())
            parsed_files.append(_fsharp_definitions(text))
        for definitions in parsed_files:
            for definition in definitions:
                if definition["name"] != wrapper:
                    continue
                if allowed_paths and definition["module_path"] not in allowed_paths:
                    continue
                found_wrapper = True
                if _definitions_reach_raw(definitions, definition, raw_pattern):
                    found_raw = True
        if not found_wrapper:
            where = (" in module %s" % module_name) if module_name else ""
            raise ValueError(
                "F#: typed-elsewhere entry %s names missing handwritten "
                "wrapper %s%s in %s"
                % (name, wrapper, where, ", ".join(refs)))
        if not found_raw:
            raise ValueError(
                "F#: typed-elsewhere entry %s does not call raw %s in %s"
                % (name, name, ", ".join(refs)))


def validate_event_inventory(api):
    """Fail when a raw callback setter has no typed story or is misdeclared."""
    validate_typed_elsewhere()
    setters = set(event_setters(api))
    events = [entry["setter"] for entry in FS_EVENTS]
    accounted = set(events) | set(FS_RAW_ONLY) | set(FS_TYPED_ELSEWHERE)
    unaccounted = sorted(setters - accounted)
    if unaccounted:
        raise ValueError("unaccounted raw callback setters: " + ", ".join(unaccounted))
    known = {f.name for f in api.functions}
    manual = set(FS_RAW_ONLY) | set(FS_TYPED_ELSEWHERE)
    unknown = sorted(name for name in manual if name not in known)
    if unknown:
        raise ValueError("unknown raw callback setters: " + ", ".join(unknown))
    missing = sorted(name for name in events if name not in known)
    if missing:
        raise ValueError("FS_EVENTS setters missing from the API: " + ", ".join(missing))
    pairs = [(entry["module"], entry["name"]) for entry in FS_EVENTS]
    duplicates = sorted(pair for pair in set(pairs) if pairs.count(pair) > 1)
    if duplicates:
        raise ValueError("duplicate F# event subscriptions: "
                         + ", ".join("%s.%s" % pair for pair in duplicates))
    duplicate_setters = sorted(name for name in set(events) if events.count(name) > 1)
    if duplicate_setters:
        raise ValueError("duplicate FS_EVENTS setters: " + ", ".join(duplicate_setters))
    overlap = sorted(set(events) & (set(FS_RAW_ONLY) | set(FS_TYPED_ELSEWHERE)))
    if overlap:
        raise ValueError("F# callback setter overlaps FS_EVENTS and manual tables: "
                         + ", ".join(overlap))
    for entry in FS_EVENTS:
        callback = fs_event_param(api, entry)
        has_sender = "sender" in entry
        callbacks.validate_event_shape(
            api, entry["setter"],
            callback_type_name=callback.name,
            require_sender=has_sender)
        if has_sender:
            callbacks.validate_sender_param(
                api, callback, entry["sender"])
    typed = {
        entry["setter"]: "Events.fs %s.%s" % (entry["module"], entry["name"])
        for entry in FS_EVENTS
    }
    typed.update(FS_TYPED_ELSEWHERE)
    callbacks.validate_callback_inventory(
        api, "F#", typed, FS_RAW_ONLY, FS_CALLBACK_FIELDS)


def emit_events(api):
    validate_event_inventory(api)
    out = []
    w = out.append
    w("// The typed event subscriptions of the idiomatic F# API.")
    w("//")
    w("// Generated from the C headers by tools/bindgen (Raven %s): do not edit." % api.version)
    w("")
    if any(entry.get("special") == "color" for entry in FS_EVENTS):
        w('#nowarn "9"')
        w("")
    w("namespace Raven")
    w("")
    w("open System")
    w("open System.Collections.Generic")
    w("open System.Runtime.InteropServices")
    if any(entry.get("special") == "color" for entry in FS_EVENTS):
        w("open FSharp.NativeInterop")
    w("")
    def emit_token_module(name, handle_param, handle_type, scope_key, comment,
                          cleanup_key, has_find=True):
        w("/// " + comment)
        w("module private %s =" % name)
        w("    let private tokens = Dictionary<struct (uint64 * string), obj>()")
        w("    let private subscriptions = Dictionary<struct (uint64 * string), IDisposable>()")
        w("    let private handleKeys = Dictionary<uint64, ResizeArray<string>>()")
        w("    let private gate = obj()")
        w("")
        w("    let private release (subscription: IDisposable) =")
        w("        try subscription.Dispose()")
        w("        with error ->")
        w("            Console.Error.WriteLine($\"raven: event subscription release: {error.Message}\")")
        w("")
        w("    let private remember (packed: uint64) (event: string) =")
        w("        match handleKeys.TryGetValue packed with")
        w("        | true, keys ->")
        w("            if not (keys.Contains event) then keys.Add event")
        w("        | _ ->")
        w("            let keys = ResizeArray<string>()")
        w("            keys.Add event")
        w("            handleKeys[packed] <- keys")
        w("")
        w("    let private forget (packed: uint64) (event: string) =")
        w("        match handleKeys.TryGetValue packed with")
        w("        | true, keys ->")
        w("            keys.Remove event |> ignore")
        w("            if keys.Count = 0 then handleKeys.Remove packed |> ignore")
        w("        | _ -> ()")
        w("")
        w("    let isCurrent (%s: Raven.Types.%s) (event: string) (token: obj) ="
          % (handle_param, handle_type))
        w("        lock gate (fun () ->")
        w("            let key = struct (%s.Packed, event)" % handle_param)
        w("            match tokens.TryGetValue key with")
        w("            | true, current -> obj.ReferenceEquals(current, token)")
        w("            | _ -> false)")
        w("")
        w("    let rebind (%s: Raven.Types.%s) (event: string) (token: obj) ="
          % (handle_param, handle_type))
        w("        let previous =")
        w("            lock gate (fun () ->")
        w("                let key = struct (%s.Packed, event)" % handle_param)
        w("                let previous =")
        w("                    match subscriptions.TryGetValue key with")
        w("                    | true, old ->")
        w("                        subscriptions.Remove key |> ignore")
        w("                        Some old")
        w("                    | _ -> None")
        w("                tokens[key] <- token")
        w("                remember %s.Packed event" % handle_param)
        w("                previous)")
        w("        match previous with")
        w("        | Some old -> release old")
        w("        | None -> ()")
        w("")
        w("    let attach (%s: Raven.Types.%s) (event: string) (token: obj) (subscription: IDisposable) ="
          % (handle_param, handle_type))
        w("        let stale = ResizeArray<IDisposable>()")
        w("        lock gate (fun () ->")
        w("            let key = struct (%s.Packed, event)" % handle_param)
        w("            match tokens.TryGetValue key with")
        w("            | true, current when obj.ReferenceEquals(current, token) ->")
        w("                match subscriptions.TryGetValue key with")
        w("                | true, old when not (obj.ReferenceEquals(box old, box subscription)) ->")
        w("                    subscriptions.Remove key |> ignore")
        w("                    stale.Add old")
        w("                | _ -> ()")
        w("                subscriptions[key] <- subscription")
        w("            | _ -> stale.Add subscription)")
        w("        for old in stale do release old")
        w("")
        w("    let remove (%s: Raven.Types.%s) (event: string) (token: obj) ="
          % (handle_param, handle_type))
        w("        lock gate (fun () ->")
        w("            let key = struct (%s.Packed, event)" % handle_param)
        w("            match tokens.TryGetValue key with")
        w("            | true, current when obj.ReferenceEquals(current, token) ->")
        w("                tokens.Remove key |> ignore")
        w("                subscriptions.Remove key |> ignore")
        w("                forget %s.Packed event" % handle_param)
        w("                true")
        w("            | _ -> false)")
        w("")
        if has_find:
            w("    let find (%s: Raven.Types.%s) (slot: string) : obj option ="
              % (handle_param, handle_type))
            w("        lock gate (fun () ->")
            w("            match tokens.TryGetValue(struct (%s.Packed, slot)) with" % handle_param)
            w("            | true, token -> Some token")
            w("            | _ -> None)")
            w("")
            w("    let findEvent (%s: Raven.Types.%s) (event: string) : obj option ="
              % (handle_param, handle_type))
            w("        lock gate (fun () ->")
            w("            let prefix = event + \"|\"")
            w("            let mutable found = None")
            w("            for entry in tokens do")
            w("                let struct (packed, slot) = entry.Key")
            w("                if found.IsNone && packed = %s.Packed" % handle_param)
            w("                   && slot.StartsWith(prefix, StringComparison.Ordinal) then")
            w("                    found <- Some entry.Value")
            w("            found)")
            w("")
            w("    let findSetter (%s: Raven.Types.%s) (setter: string) : obj option ="
              % (handle_param, handle_type))
            w("        lock gate (fun () ->")
            w("            let suffix = \"|\" + setter")
            w("            let mutable found = None")
            w("            for entry in tokens do")
            w("                let struct (packed, slot) = entry.Key")
            w("                if found.IsNone && packed = %s.Packed" % handle_param)
            w("                   && slot.EndsWith(suffix, StringComparison.Ordinal) then")
            w("                    found <- Some entry.Value")
            w("            found)")
            w("")
        w("    let prune (packed: uint64) =")
        w("        let stale = ResizeArray<IDisposable>()")
        w("        lock gate (fun () ->")
        w("            let events =")
        w("                match handleKeys.TryGetValue packed with")
        w("                | true, keys ->")
        w("                    handleKeys.Remove packed |> ignore")
        w("                    keys.ToArray()")
        w("                | _ -> [||]")
        w("            for event in events do")
        w("                let key = struct (packed, event)")
        w("                tokens.Remove key |> ignore")
        w("                match subscriptions.TryGetValue key with")
        w("                | true, subscription ->")
        w("                    subscriptions.Remove key |> ignore")
        w("                    stale.Add subscription")
        w("                | _ -> ())")
        w("        for subscription in stale do release subscription")
        w("")
        w("    let count () = lock gate (fun () -> tokens.Count)")
        w("")
        w("    do Raven.Runtime.addHandleDestroyListener (fun packed -> prune packed)")
        w("    do Raven.Runtime.addCleanupOnce %s (fun () -> lock gate (fun () -> tokens.Clear(); subscriptions.Clear(); handleKeys.Clear()))"
          % shared.quote_fsharp_string(cleanup_key))
        w("")

    emit_token_module("EventTokens", "widget", "Widget", "widget",
                      "The delegate currently installed for each (widget, event). A stale\n/// subscription must not clear the delegate of a newer one.",
                      "event-tokens")
    emit_token_module("WindowEventTokens", "window", "Window", "window",
                      "The delegate currently installed for each (window, event).",
                      "window-event-tokens")
    w("/// The delegate currently installed for each global event.")
    w("module private CoreEventTokens =")
    w("    let private tokens = Dictionary<string, obj>()")
    w("    let private subscriptions = Dictionary<string, IDisposable>()")
    w("    let private gate = obj()")
    w("")
    w("    let private release (subscription: IDisposable) =")
    w("        try subscription.Dispose()")
    w("        with error ->")
    w("            Console.Error.WriteLine($\"raven: event subscription release: {error.Message}\")")
    w("")
    w("    let isCurrent (event: string) (token: obj) =")
    w("        lock gate (fun () ->")
    w("            match tokens.TryGetValue event with")
    w("            | true, current -> obj.ReferenceEquals(current, token)")
    w("            | _ -> false)")
    w("")
    w("    let rebind (event: string) (token: obj) =")
    w("        let previous =")
    w("            lock gate (fun () ->")
    w("                let previous =")
    w("                    match subscriptions.TryGetValue event with")
    w("                    | true, old ->")
    w("                        subscriptions.Remove event |> ignore")
    w("                        Some old")
    w("                    | _ -> None")
    w("                tokens[event] <- token")
    w("                previous)")
    w("        match previous with")
    w("        | Some old -> release old")
    w("        | None -> ()")
    w("")
    w("    let attach (event: string) (token: obj) (subscription: IDisposable) =")
    w("        let stale = ResizeArray<IDisposable>()")
    w("        lock gate (fun () ->")
    w("            match tokens.TryGetValue event with")
    w("            | true, current when obj.ReferenceEquals(current, token) ->")
    w("                match subscriptions.TryGetValue event with")
    w("                | true, old when not (obj.ReferenceEquals(box old, box subscription)) ->")
    w("                    subscriptions.Remove event |> ignore")
    w("                    stale.Add old")
    w("                | _ -> ()")
    w("                subscriptions[event] <- subscription")
    w("            | _ -> stale.Add subscription)")
    w("        for old in stale do release old")
    w("")
    w("    let remove (event: string) (token: obj) =")
    w("        lock gate (fun () ->")
    w("            match tokens.TryGetValue event with")
    w("            | true, current when obj.ReferenceEquals(current, token) ->")
    w("                tokens.Remove event |> ignore")
    w("                subscriptions.Remove event |> ignore")
    w("                true")
    w("            | _ -> false)")
    w("")
    w("    let find (slot: string) : obj option =")
    w("        lock gate (fun () ->")
    w("            match tokens.TryGetValue slot with")
    w("            | true, token -> Some token")
    w("            | _ -> None)")
    w("")
    w("    let findEvent (event: string) : obj option =")
    w("        lock gate (fun () ->")
    w("            let prefix = event + \"|\"")
    w("            let mutable found = None")
    w("            for entry in tokens do")
    w("                if found.IsNone && entry.Key.StartsWith(prefix, StringComparison.Ordinal) then")
    w("                    found <- Some entry.Value")
    w("            found)")
    w("")
    w("    let findSetter (setter: string) : obj option =")
    w("        lock gate (fun () ->")
    w("            let suffix = \"|\" + setter")
    w("            let mutable found = None")
    w("            for entry in tokens do")
    w("                if found.IsNone && entry.Key.EndsWith(suffix, StringComparison.Ordinal) then")
    w("                    found <- Some entry.Value")
    w("            found)")
    w("")
    w("    let count () = lock gate (fun () -> tokens.Count)")
    w("")
    w("    do Raven.Runtime.addCleanupOnce \"core-event-tokens\" (fun () -> lock gate (fun () -> tokens.Clear(); subscriptions.Clear()))")
    w("")
    emit_token_module("ResourceEventTokens", "resource", "Resource", "resource",
                      "The delegate currently installed for each (resource, event). A stale\n/// subscription must not clear the delegate of a newer one.",
                      "resource-event-tokens")
    w("/// Tests only: the delegate currently installed for an event, for events")
    w("/// the null backend cannot produce (device loss, a tray click, a")
    w("/// notification). Cast it to the raw delegate and invoke it.")
    w("module internal EventTestHooks =")
    w("    let core (event: string) : obj option = CoreEventTokens.findEvent event")
    w("")
    w("    let coreSetter (setter: string) : obj option =")
    w("        CoreEventTokens.findSetter setter")
    w("")
    w("    let resource (resource: Raven.Types.Resource) (event: string) : obj option =")
    w("        ResourceEventTokens.findEvent resource event")
    w("")
    w("    let resourceSetter (resource: Raven.Types.Resource) (setter: string) : obj option =")
    w("        ResourceEventTokens.findSetter resource setter")
    w("")
    w("    let widget (widget: Raven.Types.Widget) (event: string) : obj option =")
    w("        EventTokens.findEvent widget event")
    w("")
    w("    let widgetSetter (widget: Raven.Types.Widget) (setter: string) : obj option =")
    w("        EventTokens.findSetter widget setter")
    w("")
    w("    let window (window: Raven.Types.Window) (event: string) : obj option =")
    w("        WindowEventTokens.findEvent window event")
    w("")
    w("    let windowSetter (window: Raven.Types.Window) (setter: string) : obj option =")
    w("        WindowEventTokens.findSetter window setter")
    w("")
    w("    let coreCount () = CoreEventTokens.count ()")
    w("    let resourceCount () = ResourceEventTokens.count ()")
    w("    let widgetCount () = EventTokens.count ()")
    w("    let windowCount () = WindowEventTokens.count ()")
    w("")
    w("/// Copies the raw event structs into the typed event records. Raven owns")
    w("/// the pointers: their strings and path arrays are copied here, during")
    w("/// the callback.")
    w("module internal EventMarshal =")
    w("    let touch (pointer: nativeint) : Raven.Types.TouchEvent =")
    w("        let raw = Marshal.PtrToStructure<Raven.Raw.TouchEvent> pointer")
    w("        { Phase = enum<Raven.Types.TouchPhase> (int raw.phase)")
    w("          Window = Raven.Types.Window.FromRaw raw.window")
    w("          Target = Raven.Types.Widget.FromRaw raw.target")
    w("          Id = raw.id")
    w("          X = raw.x")
    w("          Y = raw.y")
    w("          LocalX = raw.local_x")
    w("          LocalY = raw.local_y")
    w("          Pressure = raw.pressure")
    w("          Width = raw.width")
    w("          Height = raw.height")
    w("          Count = raw.count")
    w("          Modifiers = enum<Raven.Types.Modifier> (int raw.modifiers) }")
    w("")
    w("    let pen (pointer: nativeint) : Raven.Types.PenEvent =")
    w("        let raw = Marshal.PtrToStructure<Raven.Raw.PenEvent> pointer")
    w("        { Phase = enum<Raven.Types.PenPhase> (int raw.phase)")
    w("          Window = Raven.Types.Window.FromRaw raw.window")
    w("          Target = Raven.Types.Widget.FromRaw raw.target")
    w("          X = raw.x")
    w("          Y = raw.y")
    w("          LocalX = raw.local_x")
    w("          LocalY = raw.local_y")
    w("          Pressure = raw.pressure")
    w("          RawPressure = raw.raw_pressure")
    w("          TiltX = raw.tilt_x")
    w("          TiltY = raw.tilt_y")
    w("          Rotation = raw.rotation")
    w("          Eraser = (raw.eraser <> 0)")
    w("          Buttons = enum<Raven.Types.PenButton> (int raw.buttons)")
    w("          Modifiers = enum<Raven.Types.Modifier> (int raw.modifiers) }")
    w("")
    w("    let gesture (pointer: nativeint) : Raven.Types.GestureEvent =")
    w("        let raw = Marshal.PtrToStructure<Raven.Raw.GestureEvent> pointer")
    w("        { Phase = enum<Raven.Types.GesturePhase> (int raw.phase)")
    w("          Window = Raven.Types.Window.FromRaw raw.window")
    w("          Target = Raven.Types.Widget.FromRaw raw.target")
    w("          X = raw.x")
    w("          Y = raw.y")
    w("          LocalX = raw.local_x")
    w("          LocalY = raw.local_y")
    w("          Scale = raw.scale")
    w("          ScaleDelta = raw.scale_delta")
    w("          PanX = raw.pan_x")
    w("          PanY = raw.pan_y")
    w("          Rotation = raw.rotation")
    w("          Kind = enum<Raven.Types.GestureKind> (int raw.kind)")
    w("          Device = enum<Raven.Types.GestureDevice> (int raw.device)")
    w("          Fingers = raw.fingers")
    w("          TotalX = raw.total_x")
    w("          TotalY = raw.total_y")
    w("          RotationDelta = raw.rotation_delta")
    w("          Cancelled = (raw.cancelled <> 0) }")
    w("")
    w("    let drop (pointer: nativeint) : Raven.Types.DropEvent =")
    w("        let raw = Marshal.PtrToStructure<Raven.Raw.DropEvent> pointer")
    w("        let paths =")
    w("            if raw.paths = 0n then []")
    w("            else")
    w("                [ for i in 0 .. raw.path_count - 1 ->")
    w("                      Runtime.text (Marshal.ReadIntPtr(raw.paths, i * IntPtr.Size)) ]")
    w("        { Phase = enum<Raven.Types.DropPhase> (int raw.phase)")
    w("          Window = Raven.Types.Window.FromRaw raw.window")
    w("          X = raw.x")
    w("          Y = raw.y")
    w("          LocalX = raw.local_x")
    w("          LocalY = raw.local_y")
    w("          Paths = paths")
    w("          Text = Runtime.textOption raw.text")
    w("          DragType = Runtime.textOption raw.drag_type")
    w("          DragSource =")
    w("            if raw.drag_source = UInt32.MaxValue then None")
    w("            else Some (Raven.Types.Widget.FromRaw raw.drag_source) }")
    w("")
    w("    let input (pointer: nativeint) : Raven.Types.InputEvent =")
    w("        let raw = Marshal.PtrToStructure<Raven.Raw.Event> pointer")
    w("        { Type = enum<Raven.Types.EventType> (int raw.``type``)")
    w("          Window = Raven.Types.Window.FromRaw raw.window")
    w("          Target = Raven.Types.Widget.FromRaw raw.target")
    w("          X = raw.x")
    w("          Y = raw.y")
    w("          LocalX = raw.local_x")
    w("          LocalY = raw.local_y")
    w("          DeltaX = raw.delta_x")
    w("          DeltaY = raw.delta_y")
    w("          WheelX = raw.wheel_x")
    w("          WheelY = raw.wheel_y")
    w("          Button = enum<Raven.Types.MouseButton> (int raw.button)")
    w("          Clicks = raw.clicks")
    w("          Key = enum<Raven.Types.Key> (int raw.key)")
    w("          Modifiers = enum<Raven.Types.Modifier> (int raw.modifiers)")
    w("          Repeat = (raw.repeat <> 0)")
    w("          Codepoint = raw.codepoint")
    w("          WheelPrecise = (raw.wheel_precise <> 0) }")
    w("")
    wrappers = []

    def add_wrapper(entry, names, body, setup=(), dispose=()):
        wrappers.append({
            "entry": entry,
            "names": names,
            "body": list(body),
            "setup": list(setup),
            "dispose": list(dispose),
        })

    def handler_call(arguments):
        if len(arguments) == 1:
            return "handler (%s)" % arguments[0]
        if len(arguments) > 1:
            return "handler " + " ".join("(%s)" % argument for argument in arguments)
        return "handler ()"

    def handler_arguments(entry, names):
        arguments = []
        for index, conversion in entry["args"]:
            if index >= len(names):
                raise ValueError("%s: no raw argument %d" % (entry["setter"], index))
            arguments.append(fs_event_argument(conversion, names[index]))
        return arguments

    for entry in FS_EVENTS:
        scope = entry.get("scope", "widget")
        callback = fs_event_param(api, entry)
        what = "%s %s" % (entry["module"].lower(), entry["key"])
        special = entry.get("special")
        if special == "scriptDiagnostic":
            if scope != "core":
                raise ValueError("%s: the script diagnostic is global"
                                 % entry["setter"])
            if [p.name for p in callback.params] != [
                    "severity", "code", "file", "line", "column", "text",
                    "user_data"]:
                raise ValueError("%s: unexpected raw delegate" % entry["setter"])
            names = [safe(p.name) for p in callback.params[:6]]
            names.append("_" + safe(callback.params[6].name))
            # The six raw arguments become one record.
            values = [
                "Severity = enum<Raven.Types.Severity> (int %s)" % names[0],
                "Code = Runtime.text %s" % names[1],
                "File = Runtime.textOption %s" % names[2],
                "Line = %s" % names[3],
                "Column = %s" % names[4],
                "Text = Runtime.text %s" % names[5],
            ]
            body = ("Runtime.protect %s (fun () -> handler ({ %s }))"
                    % (shared.quote_fsharp_string(what), "; ".join(values)))
            add_wrapper(entry, names, [body])
            continue
        if special == "color":
            if callback.ret != "int":
                raise ValueError("%s: the color delegate must return int"
                                 % entry["setter"])
            if scope != "widget":
                raise ValueError("%s: color callbacks are widget-scoped"
                                 % entry["setter"])
            outputs = entry.get("outputs", ["r", "g", "b", "a"])
            if outputs != ["r", "g", "b", "a"]:
                raise ValueError("%s: unexpected color outputs" % entry["setter"])
            out_start = len(callback.params) - 1 - len(outputs)
            if out_start <= 0:
                raise ValueError("%s: missing color out-parameters"
                                 % entry["setter"])
            if [p.name for p in callback.params[out_start:-1]] != outputs:
                raise ValueError("%s: unexpected color out-parameters"
                                 % entry["setter"])
            if any(p.ctype != "float*" for p in callback.params[out_start:-1]):
                raise ValueError("%s: color out-parameters must be float*"
                                 % entry["setter"])
            if callback.params[-1].name != "user_data":
                raise ValueError("%s: the last parameter must be user_data"
                                 % entry["setter"])
            used = {index for index, _conversion in entry["args"]}
            names = [
                safe(p.name) if index in used or out_start <= index < len(callback.params) - 1
                else "_" + safe(p.name.strip("`"))
                for index, p in enumerate(callback.params)
            ]
            if names[0] != safe("_" + entry["sender"]):
                raise ValueError("%s: sender %s does not match the raw delegate"
                                 % (entry["setter"], entry["sender"]))
            call = handler_call(handler_arguments(entry, names))
            body = [
                "Runtime.protectRet %s %s (fun () ->" % (
                    entry.get("fallback", 0), shared.quote_fsharp_string(what)),
                "    match %s with" % call,
                "    | ValueSome color ->",
            ]
            for offset, component in enumerate("RGBA"):
                body.append(
                    "        NativePtr.write (NativePtr.ofNativeInt<float32> %s) color.%s"
                    % (names[out_start + offset], component))
            body.extend([
                "        1",
                "    | ValueNone -> 0)",
            ])
            add_wrapper(entry, names, body)
            continue
        if special == "utf8Return":
            if callback.ret != "const char*":
                raise ValueError("%s: the delegate must return a string"
                                 % entry["setter"])
            if not callback.params or callback.params[-1].name != "user_data":
                raise ValueError("%s: the last parameter must be user_data"
                                 % entry["setter"])
            used = {index for index, _conversion in entry["args"]}
            names = [
                safe(p.name) if index in used else "_" + safe(p.name.strip("`"))
                for index, p in enumerate(callback.params)
            ]
            if scope != "core" and names[0] != safe("_" + entry["sender"]):
                raise ValueError("%s: sender %s does not match the raw delegate"
                                 % (entry["setter"], entry["sender"]))
            call = handler_call(handler_arguments(entry, names))
            body = [
                "Runtime.protectRet 0n %s (fun () ->" % shared.quote_fsharp_string(what),
                "    let previous = buffer",
                "    buffer <- 0n",
                "    try",
                "        match %s with" % call,
                "        | Some text ->",
                "            buffer <- Marshal.StringToCoTaskMemUTF8 text",
                "            buffer",
                "        | None -> 0n",
                "    finally",
                "        if previous <> 0n then",
                "            Marshal.FreeCoTaskMem previous)",
            ]
            add_wrapper(
                entry, names, body,
                setup=["let mutable buffer = 0n"],
                dispose=[
                    "if buffer <> 0n then",
                    "    Marshal.FreeCoTaskMem buffer",
                    "    buffer <- 0n",
                ])
            continue
        used = {index: conversion for index, conversion in entry["args"]}
        if scope != "core" and 0 in used:
            raise ValueError("%s: the sender is not an argument" % entry["setter"])
        names = []
        for index, p in enumerate(callback.params):
            name = p.name if index in used else "_" + p.name.strip("`")
            names.append(safe(name))
        if scope != "core" and names[0] != safe("_" + entry["sender"]):
            raise ValueError("%s: sender %s does not match the raw delegate"
                             % (entry["setter"], entry["sender"]))
        call = handler_call(handler_arguments(entry, names))
        if entry["setter"] == "Rwindow_set_close_callback":
            add_wrapper(entry, names, [
                "Runtime.protectRet 0 %s (fun () ->" % shared.quote_fsharp_string(what),
                "    let before = Raven.DestroyImpl.collectWindowCloseSnapshot window.Value",
                "    let mutable allowed = false",
                "    try",
                "        allowed <- handler ()",
                "    finally",
                "        let after = Raven.DestroyImpl.collectWindowCloseSnapshot window.Value",
                "        Raven.DestroyImpl.deferCloseSnapshots [ before; after ]",
                "    if allowed then 1 else 0)",
            ])
            continue
        if entry["setter"] == "Rtab_view_set_close_callback":
            add_wrapper(entry, names, [
                "Runtime.protectRet 0 %s (fun () ->" % shared.quote_fsharp_string(what),
                "    let before = Raven.DestroyImpl.collectWidgetCloseSnapshot content",
                "    let mutable allowed = false",
                "    try",
                "        allowed <- %s" % call,
                "    finally",
                "        let after = Raven.DestroyImpl.collectWidgetCloseSnapshot content",
                "        Raven.DestroyImpl.deferCloseSnapshots [ before; after ]",
                "    if allowed then 1 else 0)",
            ])
            continue
        if entry["setter"] == "Rdock_area_set_close_callback":
            param = entry["param"]
            add_wrapper(entry, names, [
                "Runtime.protectRet 0 %s (fun () ->" % shared.quote_fsharp_string(what),
                "    let before = Raven.DestroyImpl.collectDockPanelCloseHandles %s.Value panel" % param,
                "    let mutable allowed = false",
                "    try",
                "        allowed <- %s" % call,
                "    finally",
                "        let after = Raven.DestroyImpl.collectDockPanelCloseHandles %s.Value panel" % param,
                "        Raven.DestroyImpl.deferDockPanelCloseSnapshots [ before; after ]",
                "    if allowed then 1 else 0)",
            ])
            continue
        if entry["return"] == "void":
            body = "Runtime.protect %s (fun () -> %s)" % (shared.quote_fsharp_string(what), call)
        elif entry["return"] == "int":
            if entry.get("boolReturn"):
                body = "Runtime.protectRet %s %s (fun () -> if %s then 1 else 0)" % (
                    entry["fallback"], shared.quote_fsharp_string(what), call)
            else:
                body = "Runtime.protectRet %s %s (fun () -> %s)" % (
                    entry["fallback"], shared.quote_fsharp_string(what), call)
        else:
            raise ValueError("%s: unknown return %s" % (entry["setter"], entry["return"]))
        add_wrapper(entry, names, [body])
    # One module per widget, in the order the widget first appears in the
    # table: F# does not allow a module to be defined twice in a namespace.
    modules = []
    grouped = {}
    for wrapper in wrappers:
        entry = wrapper["entry"]
        if entry["module"] not in grouped:
            grouped[entry["module"]] = []
            modules.append(entry["module"])
        grouped[entry["module"]].append(wrapper)

    def end_subscription(wrapper, setter_call):
        # The UTF-8 buffer belongs to this subscription, so a stale Dispose
        # frees it without touching the newer subscription.
        if wrapper["dispose"]:
            w("                %s" % setter_call)
            for index, line in enumerate(wrapper["dispose"]):
                suffix = (") :> IDisposable"
                          if index == len(wrapper["dispose"]) - 1 else "")
                w("            %s%s" % (line, suffix))
        else:
            w("                %s) :> IDisposable" % setter_call)

    for module in modules:
        scope = grouped[module][0]["entry"].get("scope", "widget")
        w("")
        w("module %s =" % module)

        for wrapper in grouped[module]:
            entry = wrapper["entry"]
            names = wrapper["names"]
            body = wrapper["body"]
            if entry.get("scope", "widget") != scope:
                raise ValueError("%s: mixed event scopes in module %s"
                                 % (entry["setter"], module))
            w("")
            doc(out, entry["doc"], "    ")
            if scope == "core":
                w("    let %s (handler: %s) : IDisposable ="
                  % (entry["name"], entry["handler"]))
            elif scope == "window":
                w("    let %s (%s: Raven.Types.Window) (handler: %s) : IDisposable ="
                  % (entry["name"], entry["param"], entry["handler"]))
            elif scope == "resource":
                w("    let %s (%s: Raven.Types.Resource) (handler: %s) : IDisposable ="
                  % (entry["name"], entry["param"], entry["handler"]))
            else:
                w("    let %s (%s: Raven.Types.Widget) (handler: %s) : IDisposable ="
                  % (entry["name"], entry["param"], entry["handler"]))
            w("        Raven.Runtime.assertUiThread %s"
              % shared.quote_fsharp_string(entry["module"] + "." + entry["name"]))
            lines = []
            for line in wrapper["setup"]:
                lines.append("        %s" % line)
            dock_close = (scope == "widget"
                          and entry["setter"] == "Rdock_area_set_close_callback")
            slot = fs_event_slot(entry)
            if dock_close:
                lines.append("        let token = Raven.DockCloseImpl.register %s handler"
                             % entry["param"])
            else:
                lines.append("        let callback =")
                lines.append("            Raven.Raw.%s(fun %s ->"
                             % (entry["delegate"], " ".join(names)))
                for line in body[:-1]:
                    lines.append("                %s" % line)
                lines.append("                %s)" % body[-1])
                lines.append("        let token = callback :> obj")
            if scope == "core":
                lines.append("        Raven.Raw.%s(callback, 0n)" % entry["setter"])
                lines.append("        CoreEventTokens.rebind %s token"
                             % shared.quote_fsharp_string(slot))
            elif scope == "window":
                lines.append("        Raven.Raw.%s(%s.Value, callback, 0n)"
                             % (entry["setter"], entry["param"]))
                lines.append("        WindowEventTokens.rebind %s %s token"
                             % (entry["param"], shared.quote_fsharp_string(slot)))
            elif scope == "resource":
                lines.append("        Raven.Raw.%s(%s.Value, callback, 0n)"
                             % (entry["setter"], entry["param"]))
                lines.append("        ResourceEventTokens.rebind %s %s token"
                             % (entry["param"], shared.quote_fsharp_string(slot)))
            else:
                if not dock_close:
                    lines.append("        Raven.Raw.%s(%s.Value, callback, 0n)"
                                 % (entry["setter"], entry["param"]))
                lines.append("        EventTokens.rebind %s %s token"
                             % (entry["param"], shared.quote_fsharp_string(slot)))
            if scope == "core":
                lines.append("        let subscription = Subscription.Create(token, fun () ->")
                tokens = "CoreEventTokens"
                unbind_key = shared.quote_fsharp_string(slot)
                setter = "Raven.Raw.%s(null, 0n)" % entry["setter"]
            elif scope == "window":
                lines.append("        let subscription = Subscription.CreateForHandle(%s.Packed, token, fun () ->" % entry["param"])
                tokens = "WindowEventTokens"
                unbind_key = "%s %s" % (entry["param"], shared.quote_fsharp_string(slot))
                setter = "Raven.Raw.%s(%s.Value, null, 0n)" % (
                    entry["setter"], entry["param"])
            elif scope == "resource":
                lines.append("        let subscription = Subscription.CreateForHandle(%s.Packed, token, fun () ->" % entry["param"])
                tokens = "ResourceEventTokens"
                unbind_key = "%s %s" % (entry["param"], shared.quote_fsharp_string(slot))
                setter = "Raven.Raw.%s(%s.Value, null, 0n)" % (
                    entry["setter"], entry["param"])
            else:
                lines.append("        let subscription = Subscription.CreateForHandle(%s.Packed, token, fun () ->" % entry["param"])
                tokens = "EventTokens"
                unbind_key = "%s %s" % (entry["param"], shared.quote_fsharp_string(slot))
                setter = "Raven.Raw.%s(%s.Value, null, 0n)" % (
                    entry["setter"], entry["param"])
            lines.append("            if %s.isCurrent %s token then" % (tokens, unbind_key))
            if scope == "core":
                lines.append("                if Raven.Runtime.isSessionActive () then")
                lines.append("                    %s" % setter)
                lines.append("                CoreEventTokens.remove %s token |> ignore" % unbind_key)
            elif scope == "window" and entry["setter"] == "Rwindow_set_close_callback":
                lines.append("                if %s.IsCurrent then" % entry["param"])
                lines.append("                    Raven.DestroyImpl.restoreWindowCloseCallback %s" % entry["param"])
                lines.append("                %s.remove %s token |> ignore" % (tokens, unbind_key))
            elif dock_close:
                lines.append("                Raven.DockCloseImpl.uninstall %s token" % entry["param"])
                lines.append("                %s.remove %s token |> ignore" % (tokens, unbind_key))
            else:
                lines.append("                if %s.IsCurrent then" % entry["param"])
                lines.append("                    %s" % setter)
                lines.append("                %s.remove %s token |> ignore" % (tokens, unbind_key))
            if wrapper["dispose"]:
                for index, line in enumerate(wrapper["dispose"]):
                    suffix = ")" if index == len(wrapper["dispose"]) - 1 else ""
                    lines.append("            %s%s" % (line, suffix))
            else:
                lines[-1] += ")"
            if scope == "core":
                lines.append("        CoreEventTokens.attach %s token subscription" % shared.quote_fsharp_string(slot))
            else:
                lines.append("        %s.attach %s %s token subscription"
                             % (tokens, entry["param"], shared.quote_fsharp_string(slot)))
            lines.append("        subscription :> IDisposable")
            if scope != "core":
                w("        if not %s.IsCurrent then" % entry["param"])
                w("            Subscription.Create(null, fun () -> ()) :> IDisposable")
                w("        else")
                for line in lines:
                    w("    " + line)
            else:
                for line in lines:
                    w(line)
    return "\n".join(out).rstrip() + "\n"


def check_api_tables(api):
    """Fail when shared metadata tables name a missing function or parameter."""
    functions = {f.name: f for f in api.functions}
    uint32s = {(f.name, p.name) for f in api.functions for p in f.params
               if classify(p.ctype, api) == ("scalar", "uint32")}
    for entry in sorted(shared.BITS_PARAMS - uint32s):
        raise ValueError(
            "%s: in BITS_PARAMS, but there is no such Ruint parameter" % (entry,))
    returns = {f.name: f for f in api.functions}
    for name in sorted(shared.BITS_RETURNS):
        if name not in returns:
            raise ValueError(
                "%s: in BITS_RETURNS, but there is no such function" % name)
        if classify(returns[name].ret, api) != ("scalar", "uint32"):
            raise ValueError(
                "%s: in BITS_RETURNS, but it does not return Ruint" % name)
    for function, data in sorted(shared.SIZE_PAIRS.items()):
        if function not in returns:
            raise ValueError(
                "%s: in SIZE_PAIRS, but there is no such function" % function)
        params = returns[function].params
        names = [p.name for p in params]
        if data not in names:
            raise ValueError(
                "%s: in SIZE_PAIRS, but it has no %s parameter"
                % (function, data))
        position = names.index(data)
        if position + 1 >= len(params) or params[position + 1].ctype != "size_t":
            raise ValueError(
                "%s(%s): in SIZE_PAIRS, but no size_t follows it"
                % (function, data))
        if params[position].ctype not in ("const char*", "const void*"):
            raise ValueError(
                "%s(%s): in SIZE_PAIRS, but it is not a text or a buffer"
                % (function, data))
    for function, names in sorted(shared.OUT_STRUCTS.items()):
        if function not in returns:
            raise ValueError(
                "%s: in OUT_STRUCTS, but there is no such function" % function)
        for name in sorted(names):
            matches = [p for p in returns[function].params if p.name == name]
            if not matches or classify(matches[0].ctype, api)[0] != "struct_ptr":
                raise ValueError(
                    "%s(%s): in OUT_STRUCTS, but it is not a structure pointer"
                    % (function, name))
    enums = {e.name: e for e in api.enums}
    for (function, parameter), enum in sorted(shared.BITS_DOMAINS.items()):
        if function not in returns:
            raise ValueError(
                "%s: in BITS_DOMAINS, but there is no such function" % function)
        if parameter not in [p.name for p in returns[function].params]:
            raise ValueError(
                "%s(%s): in BITS_DOMAINS, but there is no such parameter"
                % (function, parameter))
        if enum not in enums or not enums[enum].flags:
            raise ValueError(
                "%s: in BITS_DOMAINS, but it is not a flags enum" % enum)
    for function, enum in sorted(shared.BITS_RETURN_DOMAINS.items()):
        if function not in returns:
            raise ValueError(
                "%s: in BITS_RETURN_DOMAINS, but there is no such function"
                % function)
        if enum not in enums or not enums[enum].flags:
            raise ValueError(
                "%s: in BITS_RETURN_DOMAINS, but it is not a flags enum" % enum)
    rid_params = {(f.name, p.name) for f in api.functions for p in f.params
                  if p.ctype == "Rid"}
    for function, parameter in sorted(shared.OPTION_PARAMS):
        if (function, parameter) not in rid_params:
            raise ValueError(
                "%s(%s): in OPTION_PARAMS, but it is not a Rid parameter"
                % (function, parameter))
    rid_returns = {f.name for f in api.functions if f.ret == "Rid"}
    for name, table in (("OPTION_RETURNS", shared.OPTION_RETURNS),
                        ("RESULT_RETURNS", shared.RESULT_RETURNS)):
        for function in sorted(table):
            if function not in returns:
                raise ValueError(
                    "%s: in %s, but there is no such function"
                    % (function, name))
            if function not in rid_returns:
                raise ValueError(
                    "%s: in %s, but it does not return Rid" % (function, name))


def generate(api):
    core.validate_handle_tables(api)
    shared.validate_boolean_metadata(api)
    shared.check_nullable_tables(api)
    check_api_tables(api)
    return {
        "fsharp/src/Generated/Raw.fs": emit_raw(api),
        "fsharp/src/Generated/Api.fs": emit_types(api),
        "fsharp/src/Generated/PublicApi.fs": emit_idiomatic(api),
        "fsharp/src/Generated/Events.fs": emit_events(api),
    }
