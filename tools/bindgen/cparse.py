"""
Reads the public headers of Raven into plain Python data.

The headers follow a few fixed shapes (typedef enum, typedef struct, typedef
of a function pointer, RAVEN_API function), which is all this parser knows:
it is not a C parser. It stops with a message when it meets something else,
so that a new shape in a header is noticed instead of silently left out.
"""

import bisect
import os
import re
from typing import NamedTuple, Optional, Tuple, Union

# Headers that are deliberately not bound, with the reason and the exact
# RAVEN_API functions / value defines expected when the header is present.
# The public entry point of Raven.h is the list in Raven.h itself; a header on
# disk must be either included there or listed here.
#
# The two included headers only make sense from C (sharing a Vulkan device or
# writing a rendering backend).  The two unbound headers are platform entry
# points Raven.h does not include.
SKIPPED_HEADERS = {
    "raven_vulkan.h": {
        "reason": "C-only: shares the application's Vulkan device and image views.",
        "functions": (
            "Rvulkan_get_required_instance_extensions",
            "Rvulkan_get_required_device_extensions",
            "Rvulkan_set_external_device",
            "Rvulkan_set_queue_lock_callbacks",
            "Rvulkan_get_instance",
            "Rvulkan_get_physical_device",
            "Rvulkan_get_device",
            "Rvulkan_get_graphics_queue",
            "Rvulkan_get_graphics_queue_family",
            "Rvulkan_simulate_device_lost",
            "Rvulkan_texture_create_from_image_view",
            "Rvulkan_texture_set_image_view",
            "Rvulkan_texture_create_shared",
            "Rvulkan_texture_get_shared_info",
        ),
        "defines": (),
    },
    "raven_backend.h": {
        "reason": "C-only: interface for writing a rendering backend.",
        "functions": (
            "Rbackend_register",
            "Rbackend_device_lost",
            "Rpixels_alloc",
        ),
        "defines": (
            "R_PRIM_RECT",
            "R_PRIM_GLYPH",
            "R_PRIM_SHADOW",
            "R_PRIM_LINE",
            "R_PRIM_TRIANGLE",
            "R_PRIM_GLASS",
            "R_PRIM_BLUR",
            "R_PRIM_CURVE",
            "R_PRIM_SHADER",
            "R_PRIM_MASK",
            "R_INSTANCE_TEXTURED",
            "R_INSTANCE_NO_POINTER",
        ),
    },
    "raven_emscripten.h": {
        "reason": "Emscripten platform entry points: not included by Raven.h.",
        "functions": (
            "Rweb_shader_create",
            "Rweb_start",
            "Rweb_start_ex",
            "Rweb_import_file",
            "Rweb_download_file",
            "Rweb_mount_persistent",
            "Rweb_sync_persistent",
            "Rweb_read_clipboard",
        ),
        "defines": (),
    },
    "raven_android.h": {
        "reason": "Android platform entry points: not included by Raven.h.",
        "functions": (
            "Randroid_set_app",
        ),
        "defines": (),
    },
}

# Legitimate macros that are not API constants.  Include guards are recognised
# automatically from the header name; these are the remaining non-bound macros.
IGNORED_MACROS = {
    "RAVEN_API": "export/visibility decoration on declarations",
    "R_ID_INDEX": "function-like macro extracting the index bits of a handle",
    "Rerror_check": "multi-line statement/logging macro, not a constant",
}

# Audited enums whose values are combined as a bitmask.  The numeric shape of
# an enum is not enough to decide this: RDragOperation uses powers of two for
# mutually exclusive results of a drag, not combinable flags, while
# RPdfPrintFlags is a bitmask even though it has a single item today.
FLAG_ENUMS = {
    "RWindowFlags": "window creation flags, combined in Rwindow_create",
    "RModifier": "keyboard modifiers, combined in REvent::modifiers",
    "RPenButton": "pen side buttons, combined in RPenEvent::buttons",
    "RPdfPaint": "fill/stroke selection, combined as a bitmask",
    "RPdfTextStyle": "text style bitmask",
    "RPdfPrintFlags": "bitmask of PDF print options",
    "RLanguageFlags": "language definition feature bitmask",
    "RSearchFlags": "search option bitmask",
    "RHeaderButtons": "header button bitmask",
    "RDiffFlags": "diff option bitmask",
    "RNotificationFeature": "notification feature bitmask",
    "RFileDialogFlags": "file dialog option bitmask",
    "RShaderFlags": "shader feature bitmask",
    "RRichTextStyle": "rich text style bitmask",
}

# Audited mapping for typedef aliases whose semantic scalar kind differs from
# the kind of their underlying C type.  Both Rid and Ruint are uint32_t in C;
# Rid is a handle identity in the bindings.  The parsed typedef in api.typedefs
# must agree with the base type recorded here.
TYPEDEF_SCALARS = {
    "Rid": ("uint32_t", "id"),
    "Ruint": ("uint32_t", "uint32"),
}

# Preprocessor macros that select platform/export branches in the headers.
# Value is whether the macro is defined when parsing in the C build.
KNOWN_CONDITIONALS = {
    "__cplusplus": False,
    "_WIN32": False,
    "_WIN64": False,
    "RAVEN_BUILD_DLL": False,
    "RAVEN_USE_DLL": False,
    "__GNUC__": True,
}


class Location(NamedTuple):
    """1-based source location of a declaration (the start of its line part)."""
    header: str
    line: int
    column: int


class TypeInfo(NamedTuple):
    """The kind of a C type and the detail that belongs to that kind.

    Behaves as the old (kind, detail) tuple for unpacking and equality.
    """
    kind: str
    detail: Optional[Union[str, Tuple[str, str]]] = None


class Param:
    def __init__(self, ctype, name):
        self.ctype = ctype      # normalized C type: "const char*", "Rid", "float*"
        self.name = name

    def __repr__(self):
        return "%s %s" % (self.ctype, self.name)


class Function:
    def __init__(self, name, ret, params, doc, header, location=None):
        self.name = name
        self.ret = ret
        self.params = params
        self.doc = doc
        self.header = header
        self.location = location


class Callback:
    def __init__(self, name, ret, params, doc, header=None, location=None):
        self.name = name
        self.ret = ret
        self.params = params
        self.doc = doc
        self.header = header
        self.location = location


class Enum:
    def __init__(self, name, items, doc, header=None, location=None):
        self.name = name
        self.items = items      # [(name, value, doc)]
        self.doc = doc
        self.header = header
        self.location = location
        # Audited metadata, never guessed from the numeric values.
        self.flags = name in FLAG_ENUMS


class Field:
    def __init__(self, ctype, name, array, doc, fnptr=None, header=None, location=None):
        self.ctype = ctype      # "fnptr" for a pointer to a function
        self.name = name
        self.array = array      # None, or the length of a fixed array
        self.doc = doc
        # For ctype == "fnptr": (return type, [Param]). The other generators
        # keep treating it as an untyped function pointer.
        self.fnptr = fnptr
        self.header = header
        self.location = location


class Struct:
    def __init__(self, name, fields, doc, header=None, location=None):
        self.name = name
        self.fields = fields
        self.doc = doc
        self.header = header
        self.location = location


class _NamedRegistry(list):
    """List with a name index that rejects duplicate declarations."""
    def __init__(self, kind):
        super().__init__()
        self.kind = kind
        self._by_name = {}

    def append(self, item):
        if item.name in self._by_name:
            header = getattr(item, "header", None) or "<unknown header>"
            raise ValueError("%s: duplicate %s '%s'" % (header, self.kind, item.name))
        self._by_name[item.name] = item
        super().append(item)

    def by_name(self, name):
        return self._by_name.get(name)


class Api:
    def __init__(self):
        self.enums = _NamedRegistry("enum type")
        self.structs = _NamedRegistry("struct")
        self.opaque = []        # struct names only declared: RPainter
        self.callbacks = _NamedRegistry("callback")
        self.functions = _NamedRegistry("function")
        self.defines = []       # [(name, kind, value)] kind: "int" | "str" | "id"
        self.typedefs = {}      # simple scalar typedef: name -> normalized base type
        self.enum_items = {}    # enumerator name -> enclosing enum name
        self.version = None     # required: set from RAVEN_API_VERSION by parse()

    def enum(self, name):
        return self.enums.by_name(name)

    def struct(self, name):
        return self.structs.by_name(name)

    def callback(self, name):
        return self.callbacks.by_name(name)

    def function(self, name):
        return self.functions.by_name(name)


def clean_doc(comment):
    """The text of a /** ... */ comment, as lines without the stars."""
    if not comment:
        return ""
    body = comment.strip()
    body = re.sub(r"^/\*+", "", body)
    body = re.sub(r"\*+/$", "", body)
    lines = []
    for line in body.split("\n"):
        line = re.sub(r"^\s*\*? ?", "", line.rstrip())
        lines.append(line)
    text = "\n".join(lines).strip()
    text = text.replace("@brief ", "")
    return text


def normalize_type(text):
    text = re.sub(r"\s+", " ", text.strip())
    text = re.sub(r"\s*\*\s*", "*", text)
    text = text.replace("* const", "*const")
    # "char const*" never appears; "const char*const*" does
    return text


_C_TYPE_WORDS = {
    "void", "char", "short", "int", "long", "float", "double", "signed",
    "unsigned", "const", "volatile", "struct", "union", "enum", "size_t",
    "uint8_t", "uint32_t", "uint64_t", "uintptr_t",
}
_TYPE_QUALIFIER_WORDS = {"const", "volatile"}


def _split_top_level(text, delimiter=","):
    """Split on delimiter outside (), [], {} and string/char literals."""
    parts = []
    start = 0
    depth = 0
    i = 0
    n = len(text)
    while i < n:
        ch = text[i]
        if ch in ('"', "'"):
            quote = ch
            i += 1
            while i < n:
                if text[i] == "\\":
                    i += 2
                elif text[i] == quote:
                    i += 1
                    break
                else:
                    i += 1
            continue
        if ch in "([{":
            depth += 1
        elif ch in ")]}":
            if depth > 0:
                depth -= 1
        elif ch == delimiter and depth == 0:
            parts.append(text[start:i])
            start = i + 1
        i += 1
    parts.append(text[start:])
    return parts


def _split_top_level_spans(text, delimiter=","):
    """Like _split_top_level, returning (start, end) spans."""
    spans = []
    start = 0
    depth = 0
    i = 0
    n = len(text)
    while i < n:
        ch = text[i]
        if ch in ('"', "'"):
            quote = ch
            i += 1
            while i < n:
                if text[i] == "\\":
                    i += 2
                elif text[i] == quote:
                    i += 1
                    break
                else:
                    i += 1
            continue
        if ch in "([{":
            depth += 1
        elif ch in ")]}":
            if depth > 0:
                depth -= 1
        elif ch == delimiter and depth == 0:
            spans.append((start, i))
            start = i + 1
        i += 1
    spans.append((start, n))
    return spans


_FNPTR_NAMED_RE = re.compile(
    r"^(.*?)\(\s*\*\s*([A-Za-z_]\w*)\s*\)\s*\((.*)\)\s*$", flags=re.S)
_FNPTR_UNNAMED_RE = re.compile(
    r"^(.*?)\(\s*\*\s*\)\s*\((.*)\)\s*$", flags=re.S)


def _parse_ordinary_param(part):
    """Return (normalized ctype, name or None) for a non-function-pointer part."""
    part = part.strip()
    match = re.match(r"^(.*?)([A-Za-z_]\w*)$", part, flags=re.S)
    if not match:
        # A type-only parameter like "int*" or "const char*".
        return normalize_type(part), None
    prefix_raw = match.group(1)
    name = match.group(2)
    prefix = prefix_raw.strip()
    prefix_tokens = normalize_type(prefix).split() if prefix else []
    is_type_only = (
        not prefix
        or name in _C_TYPE_WORDS
        or (prefix_tokens and all(tok in _TYPE_QUALIFIER_WORDS for tok in prefix_tokens))
        or prefix in ("struct", "union", "enum")
    )
    if is_type_only:
        return normalize_type(part), None
    return normalize_type(prefix_raw), name


def _parse_fnptr_param(part, allow_unnamed):
    part = part.strip()
    match = _FNPTR_NAMED_RE.match(part)
    name = None
    if match:
        ret = normalize_type(match.group(1))
        name = match.group(2)
        inner = match.group(3)
    else:
        match = _FNPTR_UNNAMED_RE.match(part)
        if not match:
            return None
        if not allow_unnamed:
            raise ValueError("unnamed parameter '%s'" % part)
        ret = normalize_type(match.group(1))
        inner = match.group(2)
    if not ret:
        raise ValueError("cannot read the parameter '%s'" % part)
    inner_params = _parse_param_list(inner, allow_unnamed=True)
    inner_types = ", ".join(ctype for ctype, _name in inner_params) or "void"
    return "%s (*)(%s)" % (ret, inner_types), name


def _parse_param_list(text, allow_unnamed):
    text = text.strip()
    if text in ("", "void"):
        return []
    result = []
    for raw in _split_top_level(text, ","):
        part = raw.strip()
        if not part:
            raise ValueError("cannot read an empty parameter in '%s'" % text)
        fnptr = _parse_fnptr_param(part, allow_unnamed)
        if fnptr is not None:
            ctype, name = fnptr
        else:
            ctype, name = _parse_ordinary_param(part)
        if name is None and not allow_unnamed:
            raise ValueError("unnamed parameter '%s'" % part)
        if not ctype:
            raise ValueError("cannot read the parameter '%s'" % part)
        result.append((ctype, name))
    return result


def split_params(text):
    """Parse a C parameter list at top-level commas.

    Parameter names are required except for the inner parameter types of a
    function pointer.  A function-pointer parameter is represented by the
    normalized abstract type of its pointee, for example
    "void (*cb)(int, int)" becomes Param("void (*)(int, int)", "cb").
    """
    return [Param(ctype, name)
            for ctype, name in _parse_param_list(text, allow_unnamed=False)]


def evaluate(expr, known):
    expr = expr.strip()
    macros = _macro_table(known)
    try:
        return _ConditionParser(
            expr, macros, "<source>", expr).parse().value
    except ValueError as error:
        unknown = re.search(r"\(unknown macro '([^']+)'\)", str(error))
        if unknown:
            raise ValueError("unknown name '%s' in '%s'"
                             % (unknown.group(1), expr)) from None
        raise


def _blank_range(chars, start, end):
    for i in range(start, end):
        if chars[i] not in ("\r", "\n"):
            chars[i] = " "


def _scan_comments(source, header=None):
    """Blank C comments while respecting string/char literals.

    Returns (code with comments blanked, [(start, end, comment_text)]).
    Source length and positions are preserved; newlines stay in place.
    """
    chars = list(source)
    comments = []
    n = len(source)
    i = 0
    while i < n:
        ch = source[i]
        if ch == "/" and i + 1 < n and source[i + 1] == "/":
            start = i
            i += 2
            while i < n:
                if source[i] == "\\" and i + 1 < n:
                    if source[i + 1] == "\n":
                        i += 2
                        continue
                    if source[i + 1] == "\r" and i + 2 < n and source[i + 2] == "\n":
                        i += 3
                        continue
                if source[i] == "\n":
                    break
                i += 1
            comments.append((start, i, source[start:i]))
            _blank_range(chars, start, i)
        elif ch == "/" and i + 1 < n and source[i + 1] == "*":
            start = i
            i += 2
            closed = False
            while i + 1 < n:
                if source[i] == "*" and source[i + 1] == "/":
                    i += 2
                    closed = True
                    break
                i += 1
            if not closed:
                raise ValueError("%s: unterminated block comment"
                                 % (header or "<source>"))
            comments.append((start, i, source[start:i]))
            _blank_range(chars, start, i)
        elif ch == '"' or ch == "'":
            quote = ch
            i += 1
            while i < n:
                if source[i] == "\\":
                    if (i + 2 < n and source[i + 1] == "\r"
                            and source[i + 2] == "\n"):
                        i += 3
                    elif i + 1 < n:
                        i += 2
                    else:
                        i += 1
                elif source[i] == quote:
                    i += 1
                    break
                else:
                    i += 1
        else:
            i += 1
    return "".join(chars), comments


def _fold_continuations(code):
    """Fold backslash-newline continuations to spaces, keeping length."""
    return re.sub(r"\\\r?\n", lambda match: " " * len(match.group(0)), code)


def _splice_source(source):
    """Apply C translation phase 2: remove backslash-newline continuations.

    Returns (spliced, offsets) where offsets[i] is the index in source of
    spliced[i].  Offsets has len(spliced) entries; the end of source is
    len(source).
    """
    parts = []
    offsets = []
    pos = 0
    for match in re.finditer(r"\\\r?\n", source):
        end = match.start()
        parts.append(source[pos:end])
        offsets.extend(range(pos, end))
        pos = match.end()
    parts.append(source[pos:])
    offsets.extend(range(pos, len(source)))
    return "".join(parts), offsets


def _strip_comments(source):
    """Remove C comments and fold backslash-newline continuations, keeping length."""
    spliced, offsets = _splice_source(source)
    blanked, _comments = _scan_comments(spliced)
    chars = [" "] * len(source)
    for new_index, original_index in enumerate(offsets):
        chars[original_index] = blanked[new_index]
    for index, ch in enumerate(source):
        if ch == "\r":
            chars[index] = " "
    return "".join(chars)


class _CInt:
    """A C integer value with signedness and bit width.

    Typed C expressions use the LP64 data model: int is 32-bit, long and
    long long are 64-bit, and short/char are 16/8-bit.  Unsuffixed literals
    are int (32-bit signed) when they fit and otherwise 64-bit; long / long
    long suffixes give 64-bit values, and U gives unsigned (32-bit for a bare
    U when it fits, otherwise 64-bit).  Arithmetic uses integer promotions,
    the usual arithmetic conversions and wraps to the chosen width.
    Preprocessor conditionals instead use 64-bit intmax_t/uintmax_t values.
    """
    __slots__ = ("value", "unsigned", "bits")

    def __init__(self, value, unsigned, bits):
        mask = (1 << bits) - 1
        value &= mask
        if not unsigned and value >= (1 << (bits - 1)):
            value -= 1 << bits
        self.value = value
        self.unsigned = unsigned
        self.bits = bits

    def __bool__(self):
        return self.value != 0

    def __index__(self):
        return self.value

    def __repr__(self):
        return "_CInt(%r, unsigned=%r, bits=%r)" % (
            self.value, self.unsigned, self.bits)


def _convert_cint(value, unsigned, bits):
    if isinstance(value, _CInt):
        return _CInt(value.value, unsigned, bits)
    return _CInt(value, unsigned, bits)


def _promote_cint(value):
    """C integer promotions: char/short (and unsigned variants) become int."""
    if value.bits < 32:
        return _CInt(value.value, False, 32)
    return value


def _common_cint(left, right):
    """Usual arithmetic conversions after integer promotions."""
    left = _promote_cint(left)
    right = _promote_cint(right)
    if left.bits == right.bits:
        bits = left.bits
        unsigned = left.unsigned or right.unsigned
    elif left.bits > right.bits:
        bits, unsigned = left.bits, left.unsigned
    else:
        bits, unsigned = right.bits, right.unsigned
    return (_convert_cint(left, unsigned, bits),
            _convert_cint(right, unsigned, bits), unsigned, bits)


def _c_divmod(left, right):
    a, b = left.value, right.value
    if b == 0:
        return None
    quotient = abs(a) // abs(b)
    if (a < 0) != (b < 0):
        quotient = -quotient
    remainder = a - quotient * b
    return quotient, remainder


_TOKEN_RE = re.compile(
    r"\s*(?:(&&|\|\||==|!=|<=|>=|<<|>>)"
    r"|([()!~+\-*/%&|^<>?:])"
    r"|(0[xX][0-9A-Fa-f]+|\d+)([uUlL]*)"
    r"|([A-Za-z_]\w*))")

_MAX_SIGNED_64 = (1 << 63) - 1
_MAX_UNSIGNED_64 = (1 << 64) - 1


def _parse_int_literal(text, suffix, header, directive, pp_mode=False):
    literal = text + suffix
    lower_suffix = suffix.lower()
    if lower_suffix not in ("", "u", "l", "ul", "lu", "ll", "ull", "llu"):
        raise ValueError(
            "%s: unsupported conditional '%s' (invalid integer literal '%s')"
            % (header or "<source>", directive, literal))
    try:
        if text[:2].lower() == "0x":
            value = int(text[2:], 16)
        elif len(text) > 1 and text.startswith("0"):
            value = int(text[1:], 8)
        else:
            value = int(text, 10)
    except ValueError:
        raise ValueError(
            "%s: unsupported conditional '%s' (invalid integer literal '%s')"
            % (header or "<source>", directive, literal)) from None
    has_u = "u" in lower_suffix
    has_l = "l" in lower_suffix
    is_hex = text[:2].lower() == "0x"
    is_octal = not is_hex and len(text) > 1 and text.startswith("0")
    is_decimal = not is_hex and not is_octal
    if pp_mode:
        # In #if expressions all signed integers act as intmax_t and all
        # unsigned integers as uintmax_t (both 64-bit here).
        if has_u:
            if value <= _MAX_UNSIGNED_64:
                unsigned, bits = True, 64
            else:
                unsigned = bits = None
        elif value <= _MAX_SIGNED_64:
            unsigned, bits = False, 64
        elif value <= _MAX_UNSIGNED_64:
            unsigned, bits = True, 64
        else:
            unsigned = bits = None
    else:
        # LP64 decimal and integer-constant candidate lists.  Hexadecimal
        # and octal constants consider unsigned int after int; decimal
        # constants do not.
        if has_u:
            candidates = ([(True, 64)] if has_l
                          else [(True, 32), (True, 64)])
        elif has_l:
            candidates = ([(False, 64)] if is_decimal
                          else [(False, 64), (True, 64)])
        elif is_decimal:
            candidates = [(False, 32), (False, 64)]
        else:
            candidates = [(False, 32), (True, 32),
                          (False, 64), (True, 64)]
        unsigned = bits = None
        for candidate_unsigned, candidate_bits in candidates:
            limit = ((1 << candidate_bits) - 1
                     if candidate_unsigned
                     else (1 << (candidate_bits - 1)) - 1)
            if value <= limit:
                unsigned, bits = candidate_unsigned, candidate_bits
                break
    if unsigned is None:
        raise ValueError(
            "%s: unsupported conditional '%s' (integer literal '%s' out of range)"
            % (header or "<source>", directive, literal))
    return _CInt(value, unsigned, bits)


def _tokenize_condition(expr, header, directive, pp_mode=False):
    tokens = []
    pos = 0
    n = len(expr)
    while pos < n:
        if expr[pos].isspace():
            pos += 1
            continue
        match = _TOKEN_RE.match(expr, pos)
        if not match:
            raise ValueError("%s: unsupported conditional '%s'"
                             % (header or "<source>", directive))
        if match.group(1):
            tokens.append(("op", match.group(1)))
        elif match.group(2):
            tokens.append(("op", match.group(2)))
        elif match.group(3):
            tokens.append(("num", _parse_int_literal(
                match.group(3), match.group(4) or "", header, directive,
                pp_mode)))
        else:
            tokens.append(("id", match.group(5)))
        pos = match.end()
    return tokens


def _is_guard_like(name, header):
    if header and _is_include_guard(header, name):
        return True
    return name.startswith("RAVEN_") and name.endswith("_H")


_CAST_WORDS = {
    "char", "short", "int", "long", "signed", "unsigned", "const",
    "volatile", "size_t", "ptrdiff_t",
    "int8_t", "int16_t", "int32_t", "int64_t",
    "uint8_t", "uint16_t", "uint32_t", "uint64_t", "uintptr_t",
    "Ruint", "Rid",
}

_CAST_TYPEDEFS = {
    "int8_t": (False, 8),
    "int16_t": (False, 16),
    "int32_t": (False, 32),
    "int64_t": (False, 64),
    "uint8_t": (True, 8),
    "uint16_t": (True, 16),
    "uint32_t": (True, 32),
    "uint64_t": (True, 64),
    "uintptr_t": (True, 64),
    "size_t": (True, 64),
    "ptrdiff_t": (False, 64),
    "Ruint": (True, 32),
    "Rid": (True, 32),
}

_UNSIGNED_CAST_WORDS = {
    "unsigned", "uint8_t", "uint16_t", "uint32_t", "uint64_t",
    "uintptr_t", "size_t", "Ruint", "Rid",
}


def _cast_type(words):
    core = [word for word in words if word not in ("const", "volatile")]
    for word in core:
        if word in _CAST_TYPEDEFS:
            return _CAST_TYPEDEFS[word]
    unsigned = "unsigned" in core
    if "char" in core:
        return unsigned, 8
    if "short" in core:
        return unsigned, 16
    if core.count("long") >= 1:
        # LP64: both long and long long are 64-bit.
        return unsigned, 64
    return unsigned, 32


def _macro_table(known):
    table = {}
    for name, value in known.items():
        if isinstance(value, _CInt):
            table[name] = (False, value)
        else:
            table[name] = (False, str(value))
    return table


class _ConditionParser:
    def __init__(self, expr, defined_macros, header, directive,
                 resolving=None, seen_macros=None, pp_mode=False):
        self.pp_mode = pp_mode
        self.tokens = _tokenize_condition(expr, header, directive, pp_mode)
        self.index = 0
        if not isinstance(defined_macros, dict):
            defined_macros = {
                name: (False, "1") for name in defined_macros}
        self.macros = defined_macros
        self.seen_macros = (seen_macros if seen_macros is not None
                            else set(defined_macros))
        self.resolving = frozenset() if resolving is None else resolving
        self.header = header or "<source>"
        self.directive = directive

    def error(self, detail=None):
        if detail:
            raise ValueError("%s: unsupported conditional '%s' (%s)"
                             % (self.header, self.directive, detail))
        raise ValueError("%s: unsupported conditional '%s'"
                         % (self.header, self.directive))

    def peek(self):
        return self.tokens[self.index] if self.index < len(self.tokens) else None

    def accept(self, value):
        token = self.peek()
        if token is not None and token[1] == value and token[0] == "op":
            self.index += 1
            return True
        return False

    def expect(self, value):
        if not self.accept(value):
            self.error()

    def is_defined(self, name):
        if name in KNOWN_CONDITIONALS:
            return KNOWN_CONDITIONALS[name]
        if name in self.macros:
            return True
        if name in self.seen_macros:
            return False
        if _is_guard_like(name, self.header):
            return False
        raise ValueError("%s: unsupported conditional '%s' (unknown macro '%s')"
                         % (self.header, self.directive, name))

    def _macro_parts(self, name):
        entry = self.macros[name]
        if isinstance(entry, tuple):
            function_like, raw = entry
        else:
            function_like, raw = False, entry
        if function_like:
            raise ValueError(
                "%s: unsupported conditional '%s' "
                "(function-like macro '%s' is not an integer constant)"
                % (self.header, self.directive, name))
        if isinstance(raw, _CInt):
            return raw
        if isinstance(raw, int):
            return _CInt(raw, False, 64)
        raw = str(raw).strip()
        if not raw:
            raise ValueError(
                "%s: unsupported conditional '%s' (macro '%s' has no value)"
                % (self.header, self.directive, name))
        if name in self.resolving:
            raise ValueError(
                "%s: unsupported conditional '%s' (cyclic macro '%s')"
                % (self.header, self.directive, name))
        return raw

    def _macro_reaches_string(self, name, visiting):
        raw = self._macro_parts(name)
        if isinstance(raw, _CInt):
            return False
        raw = str(raw).strip()
        if '"' in raw:
            return True
        for referenced in re.findall(r"[A-Za-z_]\w*", raw):
            if (referenced in self.macros
                    and referenced not in visiting
                    and self._macro_reaches_string(
                        referenced, visiting | {referenced})):
                return True
        return False

    def macro_value(self, name, evaluate_value=True):
        raw = self._macro_parts(name)
        if isinstance(raw, _CInt):
            return _CInt(raw.value, raw.unsigned, raw.bits)
        if not evaluate_value:
            if self._macro_reaches_string(name, {name}):
                raise ValueError(
                    "%s: unsupported conditional '%s' "
                    "(string macro '%s' is not an integer constant)"
                    % (self.header, self.directive, name))
            return _CInt(0, False, 64)
        try:
            nested = _ConditionParser(
                raw, self.macros, self.header, self.directive,
                resolving=self.resolving | {name},
                seen_macros=self.seen_macros, pp_mode=self.pp_mode)
            return nested.parse()
        except ValueError as error:
            raise ValueError(
                "%s: unsupported conditional '%s' "
                "(cannot evaluate macro '%s' = '%s': %s)"
                % (self.header, self.directive, name, raw, error)) from error

    def parse(self):
        if not self.tokens:
            self.error()
        value = self.parse_ternary(True)
        if self.index != len(self.tokens):
            self.error()
        return value

    def parse_ternary(self, enabled=True):
        cond = self.parse_or(enabled)
        if self.accept("?"):
            if enabled:
                yes = self.parse_ternary(bool(cond))
                self.expect(":")
                no = self.parse_ternary(not bool(cond))
                return yes if bool(cond) else no
            self.parse_ternary(False)
            self.expect(":")
            self.parse_ternary(False)
            return _CInt(0, False, 64)
        return cond

    def _bool_cint(self, value):
        return _CInt(1 if value else 0, False,
                     64 if self.pp_mode else 32)

    def parse_or(self, enabled=True):
        value = self.parse_and(enabled)
        while self.accept("||"):
            if enabled and bool(value):
                self.parse_and(False)
                value = self._bool_cint(True)
            else:
                right = self.parse_and(enabled)
                value = (self._bool_cint(bool(value) or bool(right))
                         if enabled else _CInt(0, False, 64))
        return value

    def parse_and(self, enabled=True):
        value = self.parse_bit_or(enabled)
        while self.accept("&&"):
            if enabled and not bool(value):
                self.parse_bit_or(False)
                value = self._bool_cint(False)
            else:
                right = self.parse_bit_or(enabled)
                value = (self._bool_cint(bool(value) and bool(right))
                         if enabled else _CInt(0, False, 64))
        return value

    def parse_bit_or(self, enabled=True):
        value = self.parse_bit_xor(enabled)
        while self.accept("|"):
            right = self.parse_bit_xor(enabled)
            if enabled:
                left, right, unsigned, bits = _common_cint(value, right)
                value = _CInt(left.value | right.value, unsigned, bits)
            else:
                value = _CInt(0, False, 64)
        return value

    def parse_bit_xor(self, enabled=True):
        value = self.parse_bit_and(enabled)
        while self.accept("^"):
            right = self.parse_bit_and(enabled)
            if enabled:
                left, right, unsigned, bits = _common_cint(value, right)
                value = _CInt(left.value ^ right.value, unsigned, bits)
            else:
                value = _CInt(0, False, 64)
        return value

    def parse_bit_and(self, enabled=True):
        value = self.parse_equality(enabled)
        while self.accept("&"):
            right = self.parse_equality(enabled)
            if enabled:
                left, right, unsigned, bits = _common_cint(value, right)
                value = _CInt(left.value & right.value, unsigned, bits)
            else:
                value = _CInt(0, False, 64)
        return value

    def _compare(self, value, right, operation):
        left, right, _unsigned, _bits = _common_cint(value, right)
        result = operation(left.value, right.value)
        return self._bool_cint(result)

    def parse_equality(self, enabled=True):
        value = self.parse_relational(enabled)
        while True:
            if self.accept("=="):
                right = self.parse_relational(enabled)
                value = (self._compare(value, right, lambda a, b: a == b)
                         if enabled else _CInt(0, False, 64))
            elif self.accept("!="):
                right = self.parse_relational(enabled)
                value = (self._compare(value, right, lambda a, b: a != b)
                         if enabled else _CInt(0, False, 64))
            else:
                return value

    def parse_relational(self, enabled=True):
        value = self.parse_shift(enabled)
        while True:
            if self.accept("<"):
                right = self.parse_shift(enabled)
                value = (self._compare(value, right, lambda a, b: a < b)
                         if enabled else _CInt(0, False, 64))
            elif self.accept("<="):
                right = self.parse_shift(enabled)
                value = (self._compare(value, right, lambda a, b: a <= b)
                         if enabled else _CInt(0, False, 64))
            elif self.accept(">"):
                right = self.parse_shift(enabled)
                value = (self._compare(value, right, lambda a, b: a > b)
                         if enabled else _CInt(0, False, 64))
            elif self.accept(">="):
                right = self.parse_shift(enabled)
                value = (self._compare(value, right, lambda a, b: a >= b)
                         if enabled else _CInt(0, False, 64))
            else:
                return value

    def parse_shift(self, enabled=True):
        value = self.parse_additive(enabled)
        while True:
            if self.accept("<<"):
                right = self.parse_additive(enabled)
                if enabled:
                    value = _promote_cint(value)
                    count = right.value
                    if count < 0 or count >= 64:
                        self.error("shift count %d out of range" % count)
                    if count >= value.bits:
                        self.error(
                            "shift count %d out of range for %d-bit type"
                            % (count, value.bits))
                    value = _CInt(value.value << count,
                                  value.unsigned, value.bits)
                else:
                    value = _CInt(0, False, 64)
            elif self.accept(">>"):
                right = self.parse_additive(enabled)
                if enabled:
                    value = _promote_cint(value)
                    count = right.value
                    if count < 0 or count >= 64:
                        self.error("shift count %d out of range" % count)
                    if count >= value.bits:
                        self.error(
                            "shift count %d out of range for %d-bit type"
                            % (count, value.bits))
                    if value.unsigned:
                        mask = (1 << value.bits) - 1
                        shifted = (value.value & mask) >> count
                    else:
                        shifted = value.value >> count
                    value = _CInt(shifted, value.unsigned, value.bits)
                else:
                    value = _CInt(0, False, 64)
            else:
                return value

    def parse_additive(self, enabled=True):
        value = self.parse_multiplicative(enabled)
        while True:
            if self.accept("+"):
                right = self.parse_multiplicative(enabled)
                if enabled:
                    left, right, unsigned, bits = _common_cint(value, right)
                    value = _CInt(left.value + right.value, unsigned, bits)
                else:
                    value = _CInt(0, False, 64)
            elif self.accept("-"):
                right = self.parse_multiplicative(enabled)
                if enabled:
                    left, right, unsigned, bits = _common_cint(value, right)
                    value = _CInt(left.value - right.value, unsigned, bits)
                else:
                    value = _CInt(0, False, 64)
            else:
                return value

    def parse_multiplicative(self, enabled=True):
        value = self.parse_unary(enabled)
        while True:
            if self.accept("*"):
                right = self.parse_unary(enabled)
                if enabled:
                    left, right, unsigned, bits = _common_cint(value, right)
                    value = _CInt(left.value * right.value, unsigned, bits)
                else:
                    value = _CInt(0, False, 64)
            elif self.accept("/"):
                right = self.parse_unary(enabled)
                if enabled:
                    left, right, unsigned, bits = _common_cint(value, right)
                    if right.value == 0:
                        self.error("division by zero")
                    quotient, _remainder = _c_divmod(left, right)
                    value = _CInt(quotient, unsigned, bits)
                else:
                    value = _CInt(0, False, 64)
            elif self.accept("%"):
                right = self.parse_unary(enabled)
                if enabled:
                    left, right, unsigned, bits = _common_cint(value, right)
                    if right.value == 0:
                        self.error("division by zero")
                    _quotient, remainder = _c_divmod(left, right)
                    value = _CInt(remainder, unsigned, bits)
                else:
                    value = _CInt(0, False, 64)
            else:
                return value

    def parse_unary(self, enabled=True):
        if self.accept("!"):
            operand = self.parse_unary(enabled)
            if enabled:
                return self._bool_cint(not bool(operand))
            return _CInt(0, False, 64)
        if self.accept("~"):
            operand = self.parse_unary(enabled)
            if enabled:
                operand = _promote_cint(operand)
                return _CInt(~operand.value, operand.unsigned, operand.bits)
            return _CInt(0, False, 64)
        if self.accept("+"):
            operand = self.parse_unary(enabled)
            if enabled:
                operand = _promote_cint(operand)
                return _CInt(operand.value, operand.unsigned, operand.bits)
            return _CInt(0, False, 64)
        if self.accept("-"):
            operand = self.parse_unary(enabled)
            if enabled:
                operand = _promote_cint(operand)
                return _CInt(-operand.value, operand.unsigned, operand.bits)
            return _CInt(0, False, 64)
        token = self.peek()
        if token is not None and token[0] == "id" and token[1] == "defined":
            self.index += 1
            if self.accept("("):
                name_token = self.peek()
                if name_token is None or name_token[0] != "id":
                    self.error()
                self.index += 1
                self.expect(")")
                name = name_token[1]
            else:
                name_token = self.peek()
                if name_token is None or name_token[0] != "id":
                    self.error()
                self.index += 1
                name = name_token[1]
            result = 1 if self.is_defined(name) else 0
            return (self._bool_cint(result) if enabled
                    else _CInt(0, False, 64))
        cast = self.try_cast()
        if cast is not None:
            operand = self.parse_unary(enabled)
            unsigned, bits = cast
            if self.pp_mode:
                bits = 64
            if enabled:
                return _convert_cint(operand, unsigned, bits)
            return _CInt(0, unsigned, bits)
        return self.parse_primary(enabled)

    def try_cast(self):
        if self.peek() != ("op", "("):
            return None
        index = self.index + 1
        words = []
        while index < len(self.tokens):
            token = self.tokens[index]
            if token == ("op", ")"):
                if not words or all(
                        word in ("const", "volatile") for word in words):
                    return None
                self.index = index + 1
                return _cast_type(words)
            if token[0] == "id" and token[1] in _CAST_WORDS:
                words.append(token[1])
                index += 1
                continue
            return None
        return None

    def parse_primary(self, enabled=True):
        token = self.peek()
        if token is None:
            self.error()
        self.index += 1
        if token[0] == "num":
            return token[1]
        if token[0] == "id":
            name = token[1]
            if name in KNOWN_CONDITIONALS:
                return self._bool_cint(bool(KNOWN_CONDITIONALS[name]))
            if name in self.macros:
                return self.macro_value(name, evaluate_value=enabled)
            if name in self.seen_macros:
                return _CInt(0, False, 64)
            if _is_guard_like(name, self.header):
                return _CInt(0, False, 64)
            raise ValueError("%s: unsupported conditional '%s' (unknown macro '%s')"
                             % (self.header, self.directive, name))
        if token[0] == "op" and token[1] == "(":
            value = self.parse_ternary(enabled)
            self.expect(")")
            return value
        self.error()


def _preprocess_source_full(source, header=None):
    """Splice continuations, comment-strip and preprocess conditionals.

    Translation phase 2 (backslash-newline removal) happens before comments
    and directives are recognised, as in C.  Returns
    (code, comments, line_starts, spliced_code, offsets): code has the same
    length and offsets as the spliced source; inactive conditional branches
    and control directives are blanked.  offsets maps each spliced offset back
    to its offset in the original source.  comments excludes comments in
    blanked regions.
    """
    spliced, offsets = _splice_source(source)
    blanked, comments = _scan_comments(spliced, header)
    blanked = blanked.replace("\r", " ")
    line_starts = [0]
    for index, ch in enumerate(source):
        if ch == "\n":
            line_starts.append(index + 1)

    lines = blanked.split("\n")
    output = []
    blanked_mask = bytearray(len(blanked))
    defined_macros = {}
    seen_macros = set()
    stack = []
    offset = 0

    def current_active():
        return stack[-1]["active"] if stack else True

    def blank_line(start, body, has_newline):
        end = start + len(body)
        for i in range(start, end):
            if blanked_mask[i] == 0:
                blanked_mask[i] = 1
        return " " * len(body) + ("\n" if has_newline else "")

    for line_index, body in enumerate(lines):
        has_newline = line_index < len(lines) - 1
        line_start = offset
        offset += len(body) + (1 if has_newline else 0)
        stripped = body.lstrip()
        if stripped.startswith("#"):
            match = re.match(r"^#\s*([A-Za-z]+)(.*)$", stripped)
            if not match:
                if current_active():
                    output.append(body + ("\n" if has_newline else ""))
                else:
                    output.append(blank_line(line_start, body, has_newline))
                continue
            directive = match.group(1)
            rest = match.group(2)
            directive_text = stripped.strip()
            if directive in ("if", "ifdef", "ifndef"):
                parent = current_active()
                if directive == "if":
                    expr = rest.strip()
                    if not expr:
                        raise ValueError("%s: malformed conditional '%s'"
                                         % (header or "<source>", directive_text))
                    value = bool(_ConditionParser(
                        expr, defined_macros, header, directive_text,
                        seen_macros=seen_macros, pp_mode=True).parse()) if parent else False
                else:
                    name = rest.strip().split()[0] if rest.strip() else ""
                    if not re.fullmatch(r"[A-Za-z_]\w*", name):
                        raise ValueError("%s: malformed conditional '%s'"
                                         % (header or "<source>", directive_text))
                    if parent:
                        defined = _ConditionParser(
                            "1", defined_macros, header, directive_text,
                            seen_macros=seen_macros).is_defined(name)
                        value = defined if directive == "ifdef" else not defined
                    else:
                        value = False
                active = parent and value
                stack.append({
                    "parent": parent,
                    "active": active,
                    "taken": active,
                    "else_seen": False,
                })
                output.append(blank_line(line_start, body, has_newline))
            elif directive in ("elif", "else", "endif"):
                if not stack:
                    raise ValueError("%s: unmatched #%s" % (header or "<source>", directive))
                frame = stack[-1]
                if directive == "elif":
                    if frame["else_seen"]:
                        raise ValueError("%s: #elif after #else" % (header or "<source>"))
                    if frame["parent"] and not frame["taken"]:
                        expr = rest.strip()
                        if not expr:
                            raise ValueError("%s: malformed conditional '%s'"
                                             % (header or "<source>", directive_text))
                        value = bool(_ConditionParser(
                            expr, defined_macros, header, directive_text,
                            seen_macros=seen_macros, pp_mode=True).parse())
                        frame["active"] = value
                        frame["taken"] = value
                    else:
                        frame["active"] = False
                elif directive == "else":
                    if frame["else_seen"]:
                        raise ValueError("%s: #else after #else" % (header or "<source>"))
                    frame["else_seen"] = True
                    frame["active"] = frame["parent"] and not frame["taken"]
                    frame["taken"] = frame["taken"] or frame["active"]
                else:
                    stack.pop()
                output.append(blank_line(line_start, body, has_newline))
            else:
                if not current_active():
                    output.append(blank_line(line_start, body, has_newline))
                else:
                    if directive == "define":
                        name_match = re.match(
                            r"^\s*([A-Za-z_]\w*)(?:\(([^)]*)\))?[ \t]*(.*)$",
                            rest)
                        if name_match:
                            name = name_match.group(1)
                            defined_macros[name] = (
                                name_match.group(2) is not None,
                                name_match.group(3).strip())
                            seen_macros.add(name)
                    elif directive == "undef":
                        name_match = re.match(r"^\s*([A-Za-z_]\w*)", rest)
                        if name_match:
                            name = name_match.group(1)
                            if name in defined_macros:
                                defined_macros.pop(name)
                                seen_macros.add(name)
                    output.append(body + ("\n" if has_newline else ""))
        else:
            if current_active():
                output.append(body + ("\n" if has_newline else ""))
            else:
                output.append(blank_line(line_start, body, has_newline))

    if stack:
        raise ValueError("%s: unterminated conditional" % (header or "<source>"))
    active_comments = [comment for comment in comments
                       if not blanked_mask[comment[0]]]
    result = "".join(output)
    return (result, active_comments, line_starts, result, offsets)


def _preprocess_source(source, header=None):
    """Splice continuations, comment-strip and preprocess conditionals.

    Returns (code, comments, line_starts).  code has the same length and
    offsets as the spliced source; inactive conditional branches and control
    directives are blanked.  comments excludes comments in blanked regions.
    """
    code, comments, line_starts, _spliced, _offsets = _preprocess_source_full(
        source, header)
    return code, comments, line_starts


_MACRO_RE = re.compile(
    r"^[ \t]*#[ \t]*define[ \t]+([A-Za-z_]\w*)(\([^)]*\))?[ \t]*(.*)$",
    flags=re.M)
_UNDEF_RE = re.compile(
    r"^[ \t]*#[ \t]*undef[ \t]+([A-Za-z_]\w*)",
    flags=re.M)
_RAVEN_API_FUNCTION_RE = re.compile(
    r"RAVEN_API\s+[\w\s\*]+?\b([A-Za-z_]\w*)\s*\(")


def _is_include_guard(header, name):
    stem = header[:-2] if header.endswith(".h") else header
    if stem.startswith("raven_"):
        stem = stem[len("raven_"):]
    return name == "RAVEN_%s_H" % stem.upper()


def _macro_timeline(macro_source):
    """Final active #define values after applying #undef/redefinition order.

    Order follows first source appearance of every macro still defined at the
    end of the header; each name appears at most once.
    """
    events = []
    for match in _MACRO_RE.finditer(macro_source):
        events.append((match.start(), "define", match.group(1),
                       bool(match.group(2)), match.group(3).strip()))
    for match in _UNDEF_RE.finditer(macro_source):
        events.append((match.start(), "undef", match.group(1), False, ""))
    events.sort(key=lambda event: event[0])
    order = []
    final = {}
    for _position, kind, name, function_like, value in events:
        if kind == "define":
            if name not in order:
                order.append(name)
            final[name] = (function_like, value)
        else:
            final.pop(name, None)
    return [(name, final[name][0], final[name][1])
            for name in order if name in final]


def _inventory_from_code(code, macro_code=None):
    macro_source = code if macro_code is None else macro_code
    macros = _macro_timeline(macro_source)
    without_directives = "\n".join(
        "" if line.lstrip().startswith("#") else line
        for line in code.split("\n"))
    functions = _RAVEN_API_FUNCTION_RE.findall(without_directives)
    return functions, macros


_SIMPLE_ESCAPES = {
    '"': '"',
    "\\": "\\",
    "'": "'",
    "?": "?",
    "a": "\a",
    "b": "\b",
    "f": "\f",
    "n": "\n",
    "r": "\r",
    "t": "\t",
    "v": "\v",
}


def _decode_string_macro(value, header, name):
    """Decode one or more adjacent C string literals into their value."""
    text = value.strip()
    parts = []
    pos = 0
    length = len(text)
    while pos < length:
        while pos < length and text[pos].isspace():
            pos += 1
        if pos >= length:
            break
        if text[pos] != '"':
            raise ValueError("%s: malformed string macro '%s' = %s"
                             % (header, name, value))
        pos += 1
        chars = []
        closed = False
        while pos < length:
            ch = text[pos]
            if ch == '"':
                pos += 1
                closed = True
                break
            if ch != "\\":
                chars.append(ch)
                pos += 1
                continue
            pos += 1
            if pos >= length:
                break
            escape = text[pos]
            if escape in _SIMPLE_ESCAPES:
                chars.append(_SIMPLE_ESCAPES[escape])
                pos += 1
            elif escape == "x":
                pos += 1
                start = pos
                while (pos < length
                       and text[pos] in "0123456789abcdefABCDEF"):
                    pos += 1
                if pos == start:
                    raise ValueError(
                        "%s: malformed hex escape in string macro '%s' = %s"
                        % (header, name, value))
                code = int(text[start:pos], 16)
                if code > 0x10FFFF or 0xD800 <= code <= 0xDFFF:
                    raise ValueError(
                        "%s: invalid hex escape in string macro '%s' = %s"
                        % (header, name, value))
                chars.append(chr(code))
            elif "0" <= escape <= "7":
                start = pos
                pos += 1
                while (pos < length and pos < start + 3
                       and "0" <= text[pos] <= "7"):
                    pos += 1
                chars.append(chr(int(text[start:pos], 8)))
            elif escape in "\r\n":
                raise ValueError("%s: malformed string macro '%s' = %s"
                                 % (header, name, value))
            else:
                raise ValueError(
                    "%s: unsupported escape '\\%s' in string macro '%s' = %s"
                    % (header, escape, name, value))
        if not closed:
            raise ValueError("%s: malformed string macro '%s' = %s"
                             % (header, name, value))
        parts.append("".join(chars))
    if not parts:
        raise ValueError("%s: malformed string macro '%s' = %s"
                         % (header, name, value))
    return "".join(parts)


def scan_header_inventory(source, header=None):
    """Raw RAVEN_API function names and #define macros in a header."""
    code, _comments, _line_starts, spliced, _offsets = _preprocess_source_full(
        source, header)
    return _inventory_from_code(code, spliced)


def parse_header(path, api, known):
    with open(path, encoding="utf-8", newline="") as handle:
        source = handle.read()
    header = os.path.basename(path)
    code, comments, line_starts, spliced, offsets = _preprocess_source_full(
        source, header)
    raw_functions, raw_macros = _inventory_from_code(code, spliced)

    def location_at(offset):
        if offset >= len(offsets):
            original_offset = len(source)
        else:
            original_offset = offsets[offset]
        line_index = bisect.bisect_right(line_starts, original_offset) - 1
        if line_index < 0:
            line_index = 0
        column = original_offset - line_starts[line_index] + 1
        return Location(header, line_index + 1, column)

    def doc_before(position):
        # the documentation comment that ends right before `position`
        for start, end, text in reversed(comments):
            if end <= position:
                between = code[end:position]
                if between.strip() == "" and text.startswith("/**"):
                    return clean_doc(text)
                return ""
        return ""

    consumed = [False] * len(code)

    def take(match):
        for i in range(match.start(), match.end()):
            consumed[i] = True

    # ---- enums
    for match in re.finditer(r"typedef\s+enum\s+(\w+)\s*\{(.*?)\}\s*(\w+)\s*;", code, flags=re.S):
        take(match)
        name = match.group(3)
        if api.enum(name):
            raise ValueError("%s: duplicate enum type name '%s'" % (header, name))
        body_start = match.start(2)
        items = []
        value = -1
        offset = 0
        for raw in match.group(2).split(","):
            entry = raw.strip()
            entry_start = body_start + offset + (len(raw) - len(raw.lstrip()))
            offset += len(raw) + 1
            if not entry:
                continue
            if "=" in entry:
                item, expr = entry.split("=", 1)
                value = evaluate(expr, known)
            else:
                item = entry
                value += 1
            item = item.strip()
            if item in api.enum_items:
                raise ValueError("%s: duplicate enum item '%s' (already in %s)"
                                 % (header, item, api.enum_items[item]))
            api.enum_items[item] = name
            known[item] = value
            if item.endswith("_"):
                continue        # R_WIDGET_LAST_: a mark, not a value
            items.append((item, value, doc_before(entry_start)))
        api.enums.append(Enum(name, items, doc_before(match.start()),
                              header, location_at(match.start())))

    # ---- plain scalar typedefs (Rid, Ruint and future simple aliases)
    for match in re.finditer(
            r"typedef\s+((?:(?:const|volatile)\s+)*(?:(?:unsigned|signed)\s+)?"
            r"[A-Za-z_]\w*(?:\s*\*)?)\s+([A-Za-z_]\w*)\s*;",
            code, flags=re.S):
        take(match)
        name = match.group(2)
        if name in api.typedefs:
            raise ValueError("%s: duplicate typedef '%s'" % (header, name))
        api.typedefs[name] = normalize_type(match.group(1))

    # ---- defines (after enums, so constants such as R_COLOR_COUNT can use them)
    # raw_macros already reflects the final #define/#undef timeline.  Macros
    # may refer to defines later in the header, so evaluate them against the
    # complete table of final raw definitions and resolve references lazily.
    # Evaluated results must not overwrite raw definitions in macro_table:
    # #define A 1 / #define B A / #define A 2 must expand B to 2.
    macro_table = _macro_table(known)
    for macro_name, macro_function_like, macro_value_text in raw_macros:
        macro_table[macro_name] = (macro_function_like, macro_value_text)
    for name, function_like, value in raw_macros:
        if name in IGNORED_MACROS:
            continue
        if not function_like and value == "" and _is_include_guard(header, name):
            continue
        if function_like:
            raise ValueError("%s: unaccounted function-like macro '%s'" % (header, name))
        if value == "":
            raise ValueError("%s: unaccounted macro '%s'" % (header, name))
        if value.startswith('"'):
            decoded = _decode_string_macro(value, header, name)
            api.defines.append((name, "str", decoded))
        elif name == "R_INVALID_ID":
            api.defines.append((name, "id", 0xFFFFFFFF))
            known[name] = _CInt(0xFFFFFFFF, True, 32)
        else:
            try:
                result = _ConditionParser(
                    value, macro_table, header,
                    "macro %s" % name).parse()
            except ValueError as error:
                raise ValueError("%s: cannot evaluate macro '%s' = '%s': %s"
                                 % (header, name, value, error)) from error
            number = result.value
            api.defines.append((name, "int", number))
            known[name] = result

    # ---- structs
    for match in re.finditer(r"typedef\s+struct\s+(\w+)\s*\{(.*?)\}\s*(\w+)\s*;", code, flags=re.S):
        take(match)
        name = match.group(3)
        if api.struct(name) or name in api.opaque:
            raise ValueError("%s: duplicate struct name '%s'" % (header, name))
        fields = []
        body = match.group(2)
        body_start = match.start(2)
        offset = 0
        for raw in body.split(";"):
            entry_start = body_start + offset + (len(raw) - len(raw.lstrip()))
            offset += len(raw) + 1
            entry = raw.strip()
            if not entry:
                continue
            doc = doc_before(entry_start)
            chunks = _split_top_level_spans(entry, ",")
            base_type = None
            for chunk_start, chunk_end in chunks:
                raw_chunk = entry[chunk_start:chunk_end]
                chunk = raw_chunk.strip()
                if not chunk:
                    raise ValueError("%s: cannot read the field '%s' of %s"
                                     % (header, entry, name))
                decl_offset = entry_start + chunk_start + (
                    len(raw_chunk) - len(raw_chunk.lstrip()))
                location = location_at(decl_offset)

                pointer = _FNPTR_NAMED_RE.match(chunk)
                if pointer:
                    prefix = normalize_type(pointer.group(1))
                    if prefix:
                        if base_type is not None and prefix != base_type:
                            raise ValueError("%s: cannot read the field '%s' of %s"
                                             % (header, entry, name))
                        base_type = prefix
                    if not base_type:
                        raise ValueError("%s: cannot read the field '%s' of %s"
                                         % (header, entry, name))
                    fnptr = (base_type if not prefix else prefix,
                             split_params(pointer.group(3)))
                    fields.append(Field("fnptr", pointer.group(2), None, doc,
                                        fnptr, header, location))
                    continue

                ordinary = re.match(
                    r"^(.*?)((?:\*\s*)*)([A-Za-z_]\w*)(\s*\[[^\]]*\])?\s*$",
                    chunk, flags=re.S)
                if not ordinary:
                    raise ValueError("%s: cannot read the field '%s' of %s"
                                     % (header, entry, name))
                prefix, stars, field_name, array_part = ordinary.groups()
                prefix = prefix.strip()
                if base_type is None:
                    if not prefix:
                        raise ValueError("%s: cannot read the field '%s' of %s"
                                         % (header, entry, name))
                    base_type = normalize_type(prefix)
                elif prefix:
                    raise ValueError("%s: cannot read the field '%s' of %s"
                                     % (header, entry, name))
                ctype = base_type + "*" * stars.count("*")
                array = None
                if array_part:
                    length_expr = array_part.strip()[1:-1].strip()
                    array = evaluate(length_expr, known)
                fields.append(Field(ctype, field_name, array, doc,
                                    None, header, location))
        api.structs.append(Struct(name, fields, doc_before(match.start()),
                                  header, location_at(match.start())))

    for match in re.finditer(r"typedef\s+struct\s+(\w+)\s+(\w+)\s*;", code):
        take(match)
        name = match.group(2)
        if name in api.opaque or api.struct(name):
            raise ValueError("%s: duplicate struct name '%s'" % (header, name))
        api.opaque.append(name)

    # ---- callbacks
    for match in re.finditer(r"typedef\s+([\w\s\*]+?)\(\s*\*\s*(\w+)\s*\)\s*\((.*?)\)\s*;", code, flags=re.S):
        take(match)
        api.callbacks.append(Callback(
            match.group(2), normalize_type(match.group(1)),
            split_params(match.group(3)), doc_before(match.start()),
            header, location_at(match.start())))

    # ---- functions
    first_function = len(api.functions)
    for match in re.finditer(r"RAVEN_API\s+([\w\s\*]+?)\b(R\w+)\s*\((.*?)\)\s*;", code, flags=re.S):
        take(match)
        api.functions.append(Function(
            match.group(2), normalize_type(match.group(1)),
            split_params(match.group(3)), doc_before(match.start()), header,
            location_at(match.start())))

    parsed_functions = {function.name for function in api.functions[first_function:]}
    unaccounted = sorted(set(raw_functions) - parsed_functions)
    if unaccounted:
        raise ValueError("%s: RAVEN_API function(s) not accounted for by the parser: %s"
                         % (header, ", ".join(unaccounted)))

    # ---- what is left must be nothing but the scaffolding of a header
    rest = "".join(c if not consumed[i] else " " for i, c in enumerate(code))
    rest = re.sub(r"^[ \t]*#.*$", "", rest, flags=re.M)
    rest = rest.replace('extern "C" {', "").replace("}", "")
    rest = re.sub(r"^\s*(__declspec|__attribute__).*$", "", rest, flags=re.M)
    if rest.strip():
        raise ValueError("%s: this part of the header was not understood:\n%s" % (header, rest.strip()[:400]))


# Kept as an alias for callers that import cparse.SCALARS; the canonical
# table lives in bindgen_core with the other language scalar maps.
from bindgen_core import C_SCALARS as SCALARS  # noqa: E402


def _scalar_detail(ctype, api, seen=None):
    if ctype in SCALARS:
        return SCALARS[ctype]
    if ctype not in api.typedefs:
        return None
    base = api.typedefs[ctype]
    if ctype in TYPEDEF_SCALARS:
        expected, detail = TYPEDEF_SCALARS[ctype]
        if base != expected:
            raise ValueError("typedef %s is %s, expected %s for scalar kind %s"
                             % (ctype, base, expected, detail))
        return detail
    seen = set() if seen is None else seen
    if ctype in seen:
        raise ValueError("cyclic typedef '%s'" % ctype)
    seen.add(ctype)
    if "*" in base or "const" in base.split():
        return None
    detail = _scalar_detail(base, api, seen)
    if detail is None:
        return None
    return detail


def classify(ctype, api) -> TypeInfo:
    """
    What a C type is, for the generators: a (kind, detail) pair. What the detail
    is depends on the kind, which a type cannot say, so it is left open.

      ("void", None)            ("scalar", "int" | "float" | "double" | "char" | "size_t" | "uint64" | "uintptr" | "uint32" | "uint8" | "id")
      ("enum", name)            ("callback", name)        ("fnptr", None)
      ("cstr", None)            const char*: text read by the library, or returned by it and still its own
      ("owned_str", None)       char*: a buffer the caller frees with Rmemory_free
      ("cstr_out", None)        const char**: receives a text
      ("cstr_array", None)      const char* const*: several texts
      ("ptr", None)             void*                     ("cptr", None)            const void*
      ("bytes", None)           uint8_t*                  ("cbytes", None)          const uint8_t*
      ("out", scalar | enum)    a pointer the function writes through: int*, float*, size_t*, RSeverity*
      ("carray", scalar)        a pointer to numbers the function reads: const double* (an array, its length given apart)
      ("struct", name)          a structure by value (fields only)
      ("struct_ptr", name)      a structure the function may write       ("cstruct_ptr", name)   one it only reads
      ("opaque_ptr", name)      RPainter*
    """
    if ctype == "void":
        return TypeInfo("void", None)
    if ctype == "fnptr":
        return TypeInfo("fnptr", None)
    scalar = _scalar_detail(ctype, api)
    if scalar is not None:
        return TypeInfo("scalar", scalar)
    if api.enum(ctype):
        return TypeInfo("enum", ctype)
    if api.callback(ctype):
        return TypeInfo("callback", ctype)
    if api.struct(ctype):
        return TypeInfo("struct", ctype)
    if ctype == "const char*":
        return TypeInfo("cstr", None)
    if ctype == "char*":
        return TypeInfo("owned_str", None)
    if ctype == "const char**":
        return TypeInfo("cstr_out", None)
    if ctype == "const char*const*":
        return TypeInfo("cstr_array", None)
    if ctype == "void*":
        return TypeInfo("ptr", None)
    if ctype == "const void*":
        return TypeInfo("cptr", None)
    if ctype == "uint8_t*":
        return TypeInfo("bytes", None)
    if ctype == "const uint8_t*":
        return TypeInfo("cbytes", None)
    if ctype.endswith("*"):
        const = ctype.startswith("const ")
        base = ctype[6:-1] if const else ctype[:-1]
        base_scalar = _scalar_detail(base, api)
        if base_scalar is not None and not const:
            return TypeInfo("out", ("scalar", base_scalar))
        if base_scalar is not None and const:
            return TypeInfo("carray", base_scalar)
        if api.enum(base) and not const:
            return TypeInfo("out", ("enum", base))
        if api.struct(base):
            return TypeInfo("cstruct_ptr" if const else "struct_ptr", base)
        if base in api.opaque:
            return TypeInfo("opaque_ptr", base)
    raise ValueError("no binding for the C type '%s'" % ctype)


def doc_lines(doc):
    """A documentation comment as lines, without the @param and @return marks."""
    if not doc:
        return []
    lines = []
    for line in doc.split("\n"):
        line = line.replace("@param ", "").replace("@return ", "Returns: ")
        lines.append(line.rstrip())
    while lines and not lines[-1]:
        lines.pop()
    return lines


def _validate_skipped_header(header, path, spec):
    with open(path, encoding="utf-8", newline="") as handle:
        source = handle.read()
    raw_functions, raw_macros = scan_header_inventory(source, header)
    expected_functions = set(spec["functions"])
    actual_functions = set(raw_functions)
    if actual_functions != expected_functions:
        extra = sorted(actual_functions - expected_functions)
        missing = sorted(expected_functions - actual_functions)
        raise ValueError("skipped header %s changed its RAVEN_API inventory (unexpected: %s; missing: %s)"
                         % (header, ", ".join(extra) or "none", ", ".join(missing) or "none"))
    actual_defines = []
    for name, function_like, value in raw_macros:
        if name in IGNORED_MACROS:
            continue
        if not function_like and value == "" and _is_include_guard(header, name):
            continue
        actual_defines.append(name)
    expected_defines = set(spec.get("defines", ()))
    actual_defines_set = set(actual_defines)
    if actual_defines_set != expected_defines:
        extra = sorted(actual_defines_set - expected_defines)
        missing = sorted(expected_defines - actual_defines_set)
        raise ValueError("skipped header %s changed its macro inventory (unexpected: %s; missing: %s)"
                         % (header, ", ".join(extra) or "none", ", ".join(missing) or "none"))


def parse(include_dir):
    if not os.path.isdir(include_dir):
        raise ValueError("Raven include directory not found: %s" % include_dir)
    raven_dir = os.path.join(include_dir, "raven")
    if not os.path.isdir(raven_dir):
        raise ValueError("Raven header directory not found: %s" % raven_dir)
    raven_header = os.path.join(include_dir, "Raven.h")
    if not os.path.isfile(raven_header):
        raise ValueError("Raven.h not found in %s" % include_dir)
    with open(raven_header, encoding="utf-8", newline="") as handle:
        raven_source = handle.read()
    # Blank comments and inactive conditionals first so a commented-out or
    # platform-guarded include never becomes part of the header list. Unsupported
    # conditionals fail here instead of including a header unconditionally.
    raven_code, _comments, _line_starts = _preprocess_source(raven_source, "Raven.h")
    order = []
    for match in re.finditer(r'^[ \t]*#[ \t]*include\b[^\n]*', raven_code, flags=re.M):
        line = match.group(0)
        parsed = re.fullmatch(
            r'[ \t]*#[ \t]*include[ \t]+"raven/([A-Za-z0-9_]+\.h)"[ \t]*',
            line)
        if not parsed:
            raise ValueError("Raven.h has a malformed or unsupported include: %s" % line.strip())
        if parsed.group(1) in order:
            raise ValueError("Raven.h includes raven/%s more than once" % parsed.group(1))
        order.append(parsed.group(1))
    if not order:
        raise ValueError("Raven.h includes no raven/ headers")

    for header in order:
        path = os.path.join(raven_dir, header)
        if not os.path.isfile(path):
            raise ValueError("Raven.h includes missing header 'raven/%s'" % header)

    included = set(order)
    on_disk = sorted(name for name in os.listdir(raven_dir)
                     if name.endswith(".h")
                     and os.path.isfile(os.path.join(raven_dir, name)))
    for header in on_disk:
        if header not in included and header not in SKIPPED_HEADERS:
            raise ValueError("raven/%s is neither included by Raven.h nor listed in SKIPPED_HEADERS"
                             % header)

    api = Api()
    known = {}
    for header in order:
        if header in SKIPPED_HEADERS:
            continue
        parse_header(os.path.join(raven_dir, header), api, known)

    for header, spec in SKIPPED_HEADERS.items():
        path = os.path.join(raven_dir, header)
        if os.path.isfile(path):
            _validate_skipped_header(header, path, spec)

    version = None
    for name, kind, value in api.defines:
        if name == "RAVEN_API_VERSION":
            version = value
    if version is None:
        raise ValueError("RAVEN_API_VERSION is missing from the headers")
    api.version = version
    return api

if __name__ == "__main__":
    import sys
    api = parse(sys.argv[1])
    print("%d enums, %d structs, %d opaque, %d callbacks, %d functions, %d defines" % (
        len(api.enums), len(api.structs), len(api.opaque), len(api.callbacks), len(api.functions), len(api.defines)))
    types = set()
    for f in api.functions:
        types.add(f.ret)
        for p in f.params:
            types.add(p.ctype)
    for c in api.callbacks:
        types.add(c.ret)
        for p in c.params:
            types.add(p.ctype)
    for s in api.structs:
        for f in s.fields:
            types.add(f.ctype)
    print(sorted(types))
    print([e.name for e in api.enums if e.flags])
    print(api.defines)
