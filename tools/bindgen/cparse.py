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
    expr = re.sub(r"\(\s*(int|Ruint|Rid|unsigned)\s*\)", "", expr)
    expr = re.sub(r"\b(0x[0-9A-Fa-f]+|\d+)[uU]\b", r"\1", expr)
    names = re.findall(r"\b[A-Za-z_][A-Za-z0-9_]*\b", expr)
    scope = {}
    for name in names:
        if name not in known:
            raise ValueError("unknown name '%s' in '%s'" % (name, expr))
        scope[name] = known[name]
    return int(eval(expr, {"__builtins__": {}}, scope))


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


def _strip_comments(source):
    """Remove C comments and fold backslash-newline continuations, keeping length."""
    blanked, _comments = _scan_comments(source)
    return _fold_continuations(blanked).replace("\r", " ")


_TOKEN_RE = re.compile(
    r"\s*(?:(&&|\|\||==|!=|<=|>=|<<|>>)"
    r"|([()!~+\-*/%&|^<>?:])"
    r"|(0[xX][0-9A-Fa-f]+|\d+)[uUlL]*"
    r"|([A-Za-z_]\w*))")


def _tokenize_condition(expr, header, directive):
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
            tokens.append(("num", int(match.group(3), 0)))
        else:
            tokens.append(("id", match.group(4)))
        pos = match.end()
    return tokens


def _is_guard_like(name, header):
    if header and _is_include_guard(header, name):
        return True
    return name.startswith("RAVEN_") and name.endswith("_H")


class _ConditionParser:
    def __init__(self, expr, defined_macros, header, directive):
        self.tokens = _tokenize_condition(expr, header, directive)
        self.index = 0
        self.defined_macros = defined_macros
        self.header = header or "<source>"
        self.directive = directive

    def error(self):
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
        if name in self.defined_macros:
            return True
        if _is_guard_like(name, self.header):
            return False
        raise ValueError("%s: unsupported conditional '%s' (unknown macro '%s')"
                         % (self.header, self.directive, name))

    def parse(self):
        if not self.tokens:
            self.error()
        value = self.parse_ternary()
        if self.index != len(self.tokens):
            self.error()
        return value

    def parse_ternary(self):
        cond = self.parse_or()
        if self.accept("?"):
            yes = self.parse_ternary()
            self.expect(":")
            no = self.parse_ternary()
            return yes if cond else no
        return cond

    def parse_or(self):
        value = self.parse_and()
        while self.accept("||"):
            right = self.parse_and()
            value = 1 if (value or right) else 0
        return value

    def parse_and(self):
        value = self.parse_bit_or()
        while self.accept("&&"):
            right = self.parse_bit_or()
            value = 1 if (value and right) else 0
        return value

    def parse_bit_or(self):
        value = self.parse_bit_xor()
        while self.accept("|"):
            value |= self.parse_bit_xor()
        return value

    def parse_bit_xor(self):
        value = self.parse_bit_and()
        while self.accept("^"):
            value ^= self.parse_bit_and()
        return value

    def parse_bit_and(self):
        value = self.parse_equality()
        while self.accept("&"):
            value &= self.parse_equality()
        return value

    def parse_equality(self):
        value = self.parse_relational()
        while True:
            if self.accept("=="):
                value = 1 if value == self.parse_relational() else 0
            elif self.accept("!="):
                value = 1 if value != self.parse_relational() else 0
            else:
                return value

    def parse_relational(self):
        value = self.parse_shift()
        while True:
            if self.accept("<"):
                value = 1 if value < self.parse_shift() else 0
            elif self.accept("<="):
                value = 1 if value <= self.parse_shift() else 0
            elif self.accept(">"):
                value = 1 if value > self.parse_shift() else 0
            elif self.accept(">="):
                value = 1 if value >= self.parse_shift() else 0
            else:
                return value

    def parse_shift(self):
        value = self.parse_additive()
        while True:
            if self.accept("<<"):
                value <<= self.parse_additive()
            elif self.accept(">>"):
                value >>= self.parse_additive()
            else:
                return value

    def parse_additive(self):
        value = self.parse_multiplicative()
        while True:
            if self.accept("+"):
                value += self.parse_multiplicative()
            elif self.accept("-"):
                value -= self.parse_multiplicative()
            else:
                return value

    def parse_multiplicative(self):
        value = self.parse_unary()
        while True:
            if self.accept("*"):
                value *= self.parse_unary()
            elif self.accept("/"):
                right = self.parse_unary()
                if right == 0:
                    self.error()
                value = int(value / right)
            elif self.accept("%"):
                right = self.parse_unary()
                if right == 0:
                    self.error()
                value %= right
            else:
                return value

    def parse_unary(self):
        if self.accept("!"):
            return 0 if self.parse_unary() else 1
        if self.accept("~"):
            return ~self.parse_unary()
        if self.accept("+"):
            return self.parse_unary()
        if self.accept("-"):
            return -self.parse_unary()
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
            return 1 if self.is_defined(name) else 0
        return self.parse_primary()

    def parse_primary(self):
        token = self.peek()
        if token is None:
            self.error()
        self.index += 1
        if token[0] == "num":
            return token[1]
        if token[0] == "id":
            name = token[1]
            if name in KNOWN_CONDITIONALS:
                return 1 if KNOWN_CONDITIONALS[name] else 0
            if name in self.defined_macros:
                return 1
            if _is_guard_like(name, self.header):
                return 0
            raise ValueError("%s: unsupported conditional '%s' (unknown macro '%s')"
                             % (self.header, self.directive, name))
        if token[0] == "op" and token[1] == "(":
            value = self.parse_ternary()
            self.expect(")")
            return value
        self.error()


def _preprocess_source(source, header=None):
    """Comment-strip and preprocess conditionals into the active C branch.

    Returns (code, comments, line_starts).  code has the same length and
    offsets as source; inactive conditional branches and control directives
    are blanked.  comments excludes comments in blanked regions.
    """
    blanked, comments = _scan_comments(source, header)
    code = _fold_continuations(blanked).replace("\r", " ")
    line_starts = [0]
    for index, ch in enumerate(source):
        if ch == "\n":
            line_starts.append(index + 1)

    lines = code.split("\n")
    output = []
    blanked_mask = bytearray(len(code))
    defined_macros = set()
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
                        expr, defined_macros, header, directive_text).parse()) if parent else False
                else:
                    name = rest.strip().split()[0] if rest.strip() else ""
                    if not re.fullmatch(r"[A-Za-z_]\w*", name):
                        raise ValueError("%s: malformed conditional '%s'"
                                         % (header or "<source>", directive_text))
                    if parent:
                        defined = _ConditionParser(
                            "1", defined_macros, header, directive_text).is_defined(name)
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
                            expr, defined_macros, header, directive_text).parse())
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
                        name_match = re.match(r"\s*([A-Za-z_]\w*)", rest)
                        if name_match:
                            defined_macros.add(name_match.group(1))
                    elif directive == "undef":
                        name_match = re.match(r"\s*([A-Za-z_]\w*)", rest)
                        if name_match:
                            defined_macros.discard(name_match.group(1))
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
    return "".join(output), active_comments, line_starts


_MACRO_RE = re.compile(
    r"^[ \t]*#[ \t]*define[ \t]+([A-Za-z_]\w*)(\([^)]*\))?[ \t]*(.*)$",
    flags=re.M)
_RAVEN_API_FUNCTION_RE = re.compile(
    r"RAVEN_API\s+[\w\s\*]+?\b([A-Za-z_]\w*)\s*\(")


def _is_include_guard(header, name):
    stem = header[:-2] if header.endswith(".h") else header
    if stem.startswith("raven_"):
        stem = stem[len("raven_"):]
    return name == "RAVEN_%s_H" % stem.upper()


def _inventory_from_code(code):
    macros = [(m.group(1), bool(m.group(2)), m.group(3).strip())
              for m in _MACRO_RE.finditer(code)]
    without_directives = "\n".join(
        "" if line.lstrip().startswith("#") else line
        for line in code.split("\n"))
    functions = _RAVEN_API_FUNCTION_RE.findall(without_directives)
    return functions, macros


def scan_header_inventory(source, header=None):
    """Raw RAVEN_API function names and #define macros in a header."""
    code, _comments, _line_starts = _preprocess_source(source, header)
    return _inventory_from_code(code)


def parse_header(path, api, known):
    with open(path, encoding="utf-8", newline="") as handle:
        source = handle.read()
    header = os.path.basename(path)
    code, comments, line_starts = _preprocess_source(source, header)
    raw_functions, raw_macros = _inventory_from_code(code)

    def location_at(offset):
        line_index = bisect.bisect_right(line_starts, offset) - 1
        if line_index < 0:
            line_index = 0
        column = offset - line_starts[line_index] + 1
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
            if not value.endswith('"') or len(value) < 2:
                raise ValueError("%s: malformed string macro '%s' = %s" % (header, name, value))
            api.defines.append((name, "str", value[1:-1]))
        elif name == "R_INVALID_ID":
            api.defines.append((name, "id", 0xFFFFFFFF))
            known[name] = 0xFFFFFFFF
        else:
            try:
                number = evaluate(value, known)
            except ValueError as error:
                raise ValueError("%s: cannot evaluate macro '%s' = '%s': %s"
                                 % (header, name, value, error)) from error
            api.defines.append((name, "int", number))
            known[name] = number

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
