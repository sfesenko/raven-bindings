"""Shared callback inventory validation for the binding generators.

Every C API function that takes a callback parameter, and every callback or
raw function-pointer field in a structure, must be accounted for explicitly in
each target. An entry is either typed (with a tested wrapper or generated
event) or raw-only with a non-empty rationale. Missing, unknown, overlapping
or empty entries fail generation instead of silently falling back to a raw
`nativeint`, `void*` or `any` parameter.
"""

from collections.abc import Mapping

from cparse import classify


def callback_taking_functions(api):
    """Sorted names of API functions with at least one callback parameter."""
    names = []
    for function in api.functions:
        has_callback = False
        for parameter in function.params:
            kind, detail = classify(parameter.ctype, api)
            if kind == "callback":
                if api.callback(detail) is None:
                    raise ValueError(
                        "%s(%s): callback type %s does not resolve"
                        % (function.name, parameter.name, detail))
                has_callback = True
        if has_callback:
            names.append(function.name)
    return sorted(names)


def callback_fields(api):
    """Sorted (structure, field) pairs typed as callback or raw function pointer."""
    pairs = []
    for structure in api.structs:
        for field in structure.fields:
            kind, detail = classify(field.ctype, api)
            if kind == "callback":
                if api.callback(detail) is None:
                    raise ValueError(
                        "%s.%s: callback type %s does not resolve"
                        % (structure.name, field.name, detail))
                pairs.append((structure.name, field.name))
            elif kind == "fnptr" or field.ctype == "fnptr":
                pairs.append((structure.name, field.name))
    return sorted(pairs)


def _entry_text(value, language, entry, what):
    if isinstance(value, str):
        text = value.strip()
        if text:
            return text
        raise ValueError(
            "%s: empty %s for %s" % (language, what, entry))
    if isinstance(value, Mapping):
        for key in ("rationale", "note", "typed", "wrapper", "description",
                    "location"):
            if key not in value:
                continue
            item = value[key]
            if isinstance(item, (str, Mapping)):
                return _entry_text(item, language, entry, what)
        for item in value.values():
            if isinstance(item, str) and item.strip():
                return item.strip()
    raise ValueError(
        "%s: missing %s for %s" % (language, what, entry))


def _format_field(pair):
    return "%s.%s" % pair


def validate_callback_inventory(api, language, typed, raw_only, fields):
    """Check that a target accounts for every callback function and field.

    `typed` and `raw_only` map function names to a non-empty description or
    rationale. `fields` maps `(structure, field)` pairs to a non-empty
    typed note or raw-only rationale. A structured entry (mapping with a
    `rationale`/`note`/`typed`/`wrapper`/`description`/`location` key) is also
    accepted.
    """
    for name, manifest in (("typed", typed), ("raw_only", raw_only),
                           ("fields", fields)):
        if not isinstance(manifest, Mapping):
            raise ValueError("%s: callback %s inventory must be a mapping"
                             % (language, name))

    functions = callback_taking_functions(api)
    function_set = set(functions)
    known_functions = {function.name for function in api.functions}
    field_pairs = callback_fields(api)
    field_set = set(field_pairs)

    typed_keys = set(typed)
    raw_keys = set(raw_only)

    unknown_functions = sorted(
        name for name in typed_keys | raw_keys
        if name not in function_set)
    if unknown_functions:
        details = []
        for name in unknown_functions:
            if name in known_functions:
                details.append("%s (not a callback-taking function)" % name)
            else:
                details.append("%s (missing from the API)" % name)
        raise ValueError(
            "%s: unknown callback function manifest entries: %s"
            % (language, ", ".join(details)))

    overlaps = sorted(typed_keys & raw_keys)
    if overlaps:
        raise ValueError(
            "%s: callback functions listed as both typed and raw-only: %s"
            % (language, ", ".join(overlaps)))

    for name in sorted(typed_keys):
        _entry_text(typed[name], language, name, "typed callback description")
    for name in sorted(raw_keys):
        _entry_text(raw_only[name], language, name, "raw-only callback rationale")

    missing_functions = sorted(function_set - typed_keys - raw_keys)
    if missing_functions:
        raise ValueError(
            "%s: unaccounted callback-taking functions: %s"
            % (language, ", ".join(missing_functions)))

    field_keys = set()
    for key in fields:
        if (not isinstance(key, tuple) or len(key) != 2
                or not all(isinstance(part, str) for part in key)):
            raise ValueError(
                "%s: callback field key must be a (structure, field) pair: %r"
                % (language, key))
        field_keys.add(key)

    unknown_fields = sorted(field_keys - field_set)
    if unknown_fields:
        raise ValueError(
            "%s: unknown callback struct fields: %s"
            % (language, ", ".join(_format_field(pair) for pair in unknown_fields)))

    for pair in sorted(field_keys):
        _entry_text(fields[pair], language, _format_field(pair),
                    "callback field rationale")

    missing_fields = sorted(field_set - field_keys)
    if missing_fields:
        raise ValueError(
            "%s: unaccounted callback struct fields: %s"
            % (language, ", ".join(_format_field(pair) for pair in missing_fields)))


def validate_event_shape(api, function_name, *, callback_type_name=None,
                         sender_ctype="Rid", require_sender=True,
                         require_setter_shape=True):
    """Validate an event setter and its callback signature.

    The callback must be a known callback typedef and, when
    `callback_type_name` is given, the exact expected typedef name. When
    `require_sender` is true its first parameter is the sender `Rid` and the
    setter has the C shape `(Rid, callback, void*)`; for global/core events
    (`require_sender=False`) the setter has the C shape `(callback, void*)`
    without a sender parameter.
    """
    functions = {function.name: function for function in api.functions}
    function = functions.get(function_name)
    if function is None:
        raise ValueError("%s: event setter is missing from the API"
                         % function_name)

    callbacks = []
    for position, parameter in enumerate(function.params):
        kind, detail = classify(parameter.ctype, api)
        if kind == "callback":
            if callback_type_name is not None and parameter.ctype != callback_type_name:
                continue
            callbacks.append((position, parameter, detail))
    if not callbacks:
        raise ValueError(
            "%s: event setter has no callback parameter%s"
            % (function_name,
               (" of type %s" % callback_type_name)
               if callback_type_name is not None else ""))
    if callback_type_name is None and len(callbacks) != 1:
        raise ValueError(
            "%s: event setter must have exactly one callback parameter"
            % function_name)
    position, parameter, detail = callbacks[0]
    callback = api.callback(detail)
    if callback is None:
        raise ValueError(
            "%s: callback parameter %s does not resolve to a known callback typedef"
            % (function_name, parameter.ctype))
    if callback_type_name is not None and callback.name != callback_type_name:
        raise ValueError(
            "%s: expected callback typedef %s, got %s"
            % (function_name, callback_type_name, callback.name))

    if require_sender:
        if not callback.params:
            raise ValueError(
                "%s: callback %s has no first parameter for sender %s"
                % (function_name, callback.name, sender_ctype))
        first = callback.params[0]
        if first.ctype != sender_ctype:
            raise ValueError(
                "%s: callback %s first parameter must be sender %s, got %s"
                % (function_name, callback.name, sender_ctype, first.ctype))

    if require_setter_shape:
        actual = "(%s)" % ", ".join(p.ctype for p in function.params)
        if require_sender:
            shape = "(%s, %s, void*)" % (sender_ctype, detail)
            shape_ok = (len(function.params) == 3
                        and function.params[0].ctype == sender_ctype
                        and position == 1
                        and function.params[1].ctype == detail
                        and function.params[2].ctype == "void*")
        else:
            shape = "(%s, void*)" % detail
            shape_ok = (len(function.params) == 2
                        and position == 0
                        and function.params[0].ctype == detail
                        and function.params[1].ctype == "void*")
        if not shape_ok:
            raise ValueError(
                "%s: event setter must have shape %s, got %s"
                % (function_name, shape, actual))
    return callback


def validate_sender_param(api, callback, sender_name=None,
                          sender_ctype="Rid"):
    """Optional hook for events whose callback first parameter is the sender."""
    if not callback.params:
        raise ValueError(
            "callback %s has no first parameter for sender %s"
            % (callback.name, sender_ctype))
    first = callback.params[0]
    if first.ctype != sender_ctype:
        raise ValueError(
            "callback %s first parameter must be sender %s, got %s"
            % (callback.name, sender_ctype, first.ctype))
    if sender_name is not None and first.name != sender_name:
        raise ValueError(
            "callback %s first parameter name must be %s, got %s"
            % (callback.name, sender_name, first.name))
    return first
