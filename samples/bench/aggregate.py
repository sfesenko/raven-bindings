#!/usr/bin/env python3
"""Aggregate benchmark runs into Markdown reports.

The CSV is written by run_all.sh; validation here makes the report fail loudly
instead of publishing a partial or inconsistent run. `--check` validates without
rewriting the reports, which is what the local and CI wrappers use first.
"""

import argparse
import csv
import json
import math
import statistics
import sys
from pathlib import Path

BASE = Path(__file__).parent

EXPECTED_VARIANTS = [
    "c-direct",
    "nim-shared",
    "nim-static",
    "luajit",
    "ocaml-dynamic",
    "ocaml-static",
    "fsharp-jit",
    "fsharp-aot-shared",
    "fsharp-aot-static",
]

summary_metrics = [
    ("elapsed_s", "Elapsed (s)", "f3"),
    ("peak_rss_kb", "Peak RSS (MB)", "mb_kb"),
    ("binary_bytes", "Binary (MB)", "mb2"),
    ("binary_stripped_bytes", "Binary stripped (MB)", "mb2"),
]

init_metrics = [
    ("startup_ms", "startup (ms)", "f3"),
    ("xml_load_ms", "xml load (ms)", "f3"),
    ("text_set_ms", "text set (ms)", "f3"),
    ("text_get_ms", "text get (ms)", "f3"),
    ("text_roundtrip_ms", "set+get (ms)", "f3"),
    ("text_large_set_ms", "4 KiB set (ms)", "f3"),
    ("text_large_get_ms", "4 KiB get (ms)", "f3"),
    ("slider_roundtrip_ms", "slider set+get (ms)", "f3"),
]

frame_metrics = [
    ("frame_render_ms", "500 frames (ms)", "f3"),
    ("frame_p50_ms", "p50 (ms)", "f6"),
    ("frame_p95_ms", "p95 (ms)", "f6"),
    ("frame_p99_ms", "p99 (ms)", "f6"),
    ("frame_max_ms", "max (ms)", "f6"),
    ("frame_layout_p95_ms", "layout p95 (ms)", "f6"),
    ("frame_paint_p95_ms", "paint p95 (ms)", "f6"),
    ("frame_render_p95_ms", "render p95 (ms)", "f6"),
    ("frame_draw_calls", "draw calls", "d"),
    ("frame_widgets", "widgets", "d"),
]

e2e_metrics = [
    ("label_frame_p50_ms", "label p50 (ms)", "f6"),
    ("label_frame_p95_ms", "label p95 (ms)", "f6"),
    ("label_frame_p99_ms", "label p99 (ms)", "f6"),
    ("editor_append_ms", "append 10k (ms)", "f1"),
    ("editor_append_len", "append bytes", "d"),
    ("editor_frame_p50_ms", "append+frame p50 (ms)", "f6"),
    ("editor_frame_p95_ms", "append+frame p95 (ms)", "f6"),
    ("editor_frame_p99_ms", "append+frame p99 (ms)", "f6"),
    ("editor_frame_len", "append+frame bytes", "d"),
    ("editor_append_50k_ms", "append 10k after 50 KiB (ms)", "f1"),
    ("editor_append_50k_len", "50 KiB append bytes", "d"),
    ("editor_frame_50k_p50_ms", "50 KiB append+frame p50 (ms)", "f6"),
    ("editor_frame_50k_p95_ms", "50 KiB append+frame p95 (ms)", "f6"),
    ("editor_frame_50k_p99_ms", "50 KiB append+frame p99 (ms)", "f6"),
    ("editor_frame_50k_len", "50 KiB append+frame bytes", "d"),
]

other_metrics = [
    ("widget_find_ms", "find (ms)", "f3"),
    ("table_read_ms", "table read (ms)", "f3"),
    ("table_populate_ms", "table add row (ms)", "f3"),
    ("widget_lifecycle_ms", "10k create/destroy (ms)", "f3"),
    ("callback_action_ms", "callback action (ms)", "f3"),
    ("callback_storm_ms", "progress storm (ms)", "f3"),
    ("native_used_bytes", "native used (MB)", "mb_bytes"),
    ("native_peak_bytes", "native peak (MB)", "mb_bytes"),
    ("native_total_allocations", "native allocations", "d"),
    ("gc_alloc_bytes", "runtime alloc/owned delta (MB)", "mb_bytes"),
]

checksums = [
    ("text_len", "text_len", 2188890),
    ("large_len", "large_len", 40960000),
    ("table_len", "table_len", 125000),
    ("find_ok", "find_ok", 100000),
    ("action_len", "action_len", 60000),
    ("editor_append_len", "editor_append_len", 60000),
    ("editor_frame_len", "editor_frame_len", 1200),
    ("editor_append_50k_len", "editor_append_50k_len", 111200),
    ("editor_frame_50k_len", "editor_frame_50k_len", 52400),
    ("widget_lifecycle_count", "widget_lifecycle_count", 10000),
]

baseline_metrics = [
    ("startup_ms", "startup", "f3"),
    ("text_roundtrip_ms", "text set+get", "f3"),
    ("text_large_get_ms", "4 KiB get", "f3"),
    ("frame_p95_ms", "frame p95", "f6"),
    ("label_frame_p95_ms", "label p95", "f6"),
    ("editor_frame_p95_ms", "append+frame p95", "f6"),
    ("widget_find_ms", "find", "f3"),
    ("callback_action_ms", "callback action", "f3"),
]

REQUIRED_KEYS = {
    "impl",
    "variant",
    *{key for key, _, _ in init_metrics},
    *{key for key, _, _ in frame_metrics},
    *{key for key, _, _ in e2e_metrics},
    *{key for key, _, _ in other_metrics},
    *{key for key, _, _ in checksums},
}


def fail(message):
    print(f"bench: {message}", file=sys.stderr)
    raise SystemExit(1)


def med(xs):
    return statistics.median(sorted(xs))


def pctl(xs, p):
    """Nearest-rank percentile."""
    if not xs:
        return 0.0
    values = sorted(xs)
    index = math.ceil(p / 100.0 * len(values)) - 1
    return values[max(0, min(len(values) - 1, index))]


def number(value, default=0.0):
    try:
        return float(value)
    except (TypeError, ValueError):
        return default


def fmt(value, kind):
    if kind == "d":
        return str(int(round(value)))
    if kind == "bytes":
        return f"{int(round(value)):,}"
    if kind == "mb_kb":
        return f"{value / 1024.0:,.1f}"
    if kind == "mb_bytes":
        return f"{value / (1024.0 * 1024.0):,.1f}"
    if kind == "mb2":
        return f"{value / (1024.0 * 1024.0):,.2f}"
    if kind == "f1":
        return f"{value:,.1f}"
    if kind == "f3":
        return f"{value:,.3f}"
    if kind == "f6":
        return f"{value:.6f}"
    raise ValueError(kind)


def metric_values(js, key):
    return [number(j.get(key)) for j in js]


def load_and_validate():
    path = BASE / "results.csv"
    try:
        with path.open(newline="", encoding="utf-8") as handle:
            rows = list(csv.DictReader(handle))
    except OSError as exc:
        fail(f"cannot read {path}: {exc}")
    if not rows:
        fail(f"{path} has no rows")

    groups = {}
    for row in rows:
        variant = row.get("variant") or ""
        groups.setdefault(variant, []).append(row)

    missing = set(EXPECTED_VARIANTS) - set(groups)
    unexpected = set(groups) - set(EXPECTED_VARIANTS)
    if missing or unexpected:
        fail(
            "unexpected variant set: "
            f"missing {sorted(missing)}, unexpected {sorted(unexpected)}"
        )

    parsed = {}
    for variant in EXPECTED_VARIANTS:
        js = []
        for index, row in enumerate(groups[variant], 1):
            raw = (row.get("json") or "").strip()
            if not raw:
                fail(f"{variant} iteration {index} has no benchmark JSON")
            try:
                data = json.loads(raw)
            except json.JSONDecodeError as exc:
                fail(f"{variant} iteration {index} has invalid JSON: {exc}")
            if not isinstance(data, dict):
                fail(f"{variant} iteration {index} JSON is not an object")
            absent = REQUIRED_KEYS - set(data)
            if absent:
                fail(f"{variant} iteration {index} is missing {sorted(absent)}")
            for field in (
                "elapsed_s",
                "peak_rss_kb",
                "binary_bytes",
                "binary_stripped_bytes",
            ):
                value = number(row.get(field), default=float("nan"))
                if math.isnan(value):
                    fail(f"{variant} iteration {index} has invalid {field}")
                if field.startswith("binary_") and value <= 0:
                    fail(f"{variant} iteration {index} has non-positive {field}")
            if number(row.get("binary_stripped_bytes")) > number(row.get("binary_bytes")):
                fail(f"{variant} iteration {index} binary_stripped_bytes exceeds binary_bytes")
            js.append(data)

        for index, data in enumerate(js, 1):
            for key, _, expected in checksums:
                actual = number(data.get(key), default=float("nan"))
                if not math.isclose(actual, expected, abs_tol=0.5):
                    fail(
                        f"{variant} iteration {index}: {key}={actual:g}, "
                        f"expected {expected}"
                    )
        for field in ("binary_bytes", "binary_stripped_bytes"):
            sizes = {number(row.get(field)) for row in groups[variant]}
            if len(sizes) != 1:
                fail(f"{variant} {field} varies across iterations: {sorted(sizes)}")
        parsed[variant] = js

    counts = {variant: len(rows) for variant, rows in groups.items()}
    if len(set(counts.values())) != 1:
        fail(f"variants have different iteration counts: {counts}")
    if next(iter(counts.values())) < 1:
        fail("benchmark ran zero iterations")

    return groups, parsed


def add_table(lines, parsed, title, metrics, note=None):
    lines.extend(["", f"## {title}", ""])
    if note:
        lines.extend([note, ""])
    header = ["Variant"] + [label for _, label, _ in metrics]
    lines.append("| " + " | ".join(header) + " |")
    lines.append("| " + " | ".join(["---"] * len(header)) + " |")
    for variant in EXPECTED_VARIANTS:
        vals = [variant]
        for key, _, kind in metrics:
            xs = metric_values(parsed[variant], key)
            vals.append(fmt(med(xs), kind) if xs else "n/a")
        lines.append("| " + " | ".join(vals) + " |")


def add_baseline_table(lines, parsed):
    baseline = {
        key: med(metric_values(parsed["c-direct"], key)) for key, _, _ in baseline_metrics
    }
    lines.extend(
        [
            "## Binding cost relative to C",
            "",
            "Median runtime divided by the `c-direct` median for the same metric. "
            "1.00x is the direct C floor; higher is binding or runtime overhead. "
            "`n/a` means the C baseline or the variant result was zero or missing.",
            "",
        ]
    )
    header = ["Variant"] + [label for _, label, _ in baseline_metrics]
    lines.append("| " + " | ".join(header) + " |")
    lines.append("| " + " | ".join(["---"] * len(header)) + " |")
    for variant in EXPECTED_VARIANTS:
        vals = [variant]
        for key, _, _ in baseline_metrics:
            value = med(metric_values(parsed[variant], key))
            base = baseline[key]
            vals.append(f"{value / base:.2f}x" if base > 0 and value > 0 else "n/a")
        lines.append("| " + " | ".join(vals) + " |")

    lines.extend(
        [
            "",
            "How to read the ratios:",
            "",
            "- Startup includes runtime and binding initialization, so managed runtimes "
            "pay their loader cost here.",
            "- `text set+get` and `4 KiB get` isolate string marshalling; a large ratio "
            "means the binding copies the payload one or more extra times.",
            "- Frame, label, and append+frame metrics are dominated by Raven itself, so "
            "ratios near 1.00x mean the binding adds little per-frame overhead.",
            "- The null/headless backend is used throughout: these are API-to-frame "
            "timings, not input-to-photon or GPU timings.",
            "- Compare variants within one run and use `results_spread.md` to judge "
            "run-to-run noise; do not compare absolute times across machines.",
            "- Absolute timings, especially startup and p95, also drift between runs on "
            "the same machine; compare consecutive reports only when the `c-direct` "
            "control row is stable.",
        ]
    )


def write_reports(groups, parsed):
    lines = ["# Widget-factory benchmark results", ""]

    env_path = BASE / "environment.txt"
    if env_path.exists():
        lines.extend(["## Environment", "", "```text", env_path.read_text().rstrip(), "```"])

    lines.extend(["", "## Summary", ""])
    header = ["Variant", "Iters"] + [label for _, label, _ in summary_metrics]
    lines.append("| " + " | ".join(header) + " |")
    lines.append("| " + " | ".join(["---"] * len(header)) + " |")
    for variant in EXPECTED_VARIANTS:
        rows = groups[variant]
        vals = [variant, str(len(rows))]
        for key, _, kind in summary_metrics:
            xs = [number(r.get(key)) for r in rows]
            vals.append(fmt(med(xs), kind))
        lines.append("| " + " | ".join(vals) + " |")

    lines.extend(
        [
            "",
            "`c-direct` is the direct Raven C API baseline: the no-binding floor.",
            "",
            "`Binary (MB)` is the size of the artifact the benchmark runs: the "
            "executable for native rows, the sample plus binding Lua sources for "
            "LuaJIT (not the interpreter), and the self-contained output directory "
            "for F# JIT (excluding PDB/XML files and `libraven.so`). Shared variants "
            "exclude the shared `libraven` library; the static F# binary includes it. "
            "`Binary stripped (MB)` measures native executables after "
            "`strip --strip-all` on a temporary copy; rows without a native "
            "executable (LuaJIT) or already stripped (F# AOT/JIT) match `Binary (MB)`.",
            "",
        ]
    )

    add_baseline_table(lines, parsed)
    add_table(
        lines,
        parsed,
        "Init and strings",
        init_metrics,
        "Medians over the runs. Large text cycles 16 different 4 KiB payloads so the copy is not skipped.",
    )
    add_table(
        lines,
        parsed,
        "Frame rendering",
        frame_metrics,
        "Frame timings are from the null/headless backend; render p95 is expected to be 0.",
    )
    add_table(
        lines,
        parsed,
        "End-to-end latency",
        e2e_metrics,
        "Label update and editor append each complete with Rdraw_frame; this is API-to-frame, not input-to-photon.",
    )
    add_table(
        lines,
        parsed,
        "Tables, widgets, callbacks, memory",
        other_metrics,
        "Managed/owned delta is runtime-specific and diagnostic, not a ranking metric.",
    )

    lines.extend(["", "## Checksums", "", "Expected values are shown in the header. Every variant must match.", ""])
    header = ["Variant"] + [f"{label} ({expected})" for _, label, expected in checksums]
    lines.append("| " + " | ".join(header) + " |")
    lines.append("| " + " | ".join(["---"] * len(header)) + " |")
    for variant in EXPECTED_VARIANTS:
        vals = [variant]
        for key, _, _ in checksums:
            xs = metric_values(parsed[variant], key)
            vals.append(fmt(med(xs), "d") if xs else "n/a")
        lines.append("| " + " | ".join(vals) + " |")

    (BASE / "results.md").write_text("\n".join(lines) + "\n")

    spread_metrics = [
        ("startup_ms", "startup (ms)", "f3"),
        ("text_roundtrip_ms", "text set+get (ms)", "f3"),
        ("frame_p95_ms", "frame p95 (ms)", "f6"),
        ("label_frame_p95_ms", "label p95 (ms)", "f6"),
        ("editor_frame_p95_ms", "append+frame p95 (ms)", "f6"),
        ("editor_frame_50k_p95_ms", "50 KiB append+frame p95 (ms)", "f6"),
        ("callback_action_ms", "callback action (ms)", "f3"),
        ("callback_storm_ms", "progress storm (ms)", "f3"),
    ]

    spread = [
        "# Run-to-run spread",
        "",
        "CV is the population standard deviation divided by the mean, in percent.",
        "",
        "| Variant | Metric | Min | Median | P95 | Max | CV % |",
        "| --- | --- | ---: | ---: | ---: | ---: | ---: |",
    ]
    for variant in EXPECTED_VARIANTS:
        for key, label, kind in spread_metrics:
            xs = metric_values(parsed[variant], key)
            if not xs:
                continue
            mean = statistics.fmean(xs)
            cv = statistics.pstdev(xs) / mean * 100.0 if mean else 0.0
            spread.append(
                "| "
                + " | ".join(
                    [
                        variant,
                        label,
                        fmt(min(xs), kind),
                        fmt(med(xs), kind),
                        fmt(pctl(xs, 95.0), kind),
                        fmt(max(xs), kind),
                        f"{cv:.2f}",
                    ]
                )
                + " |"
            )

    (BASE / "results_spread.md").write_text("\n".join(spread) + "\n")
    print("\n".join(lines))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--check",
        action="store_true",
        help="validate results.csv without rewriting the Markdown reports",
    )
    args = parser.parse_args()

    groups, parsed = load_and_validate()
    if args.check:
        print("bench: results are complete and checksums match")
        return
    write_reports(groups, parsed)


if __name__ == "__main__":
    main()
