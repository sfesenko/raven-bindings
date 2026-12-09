#!/usr/bin/env python3
import csv
import json
import math
import statistics
from pathlib import Path

base = Path(__file__).parent
rows = list(csv.DictReader(open(base / "results.csv")))
groups = {}
for r in rows:
    groups.setdefault(r["variant"], []).append(r)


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
    if kind == "f1":
        return f"{value:,.1f}"
    if kind == "f3":
        return f"{value:,.3f}"
    if kind == "f6":
        return f"{value:.6f}"
    raise ValueError(kind)


def metric_values(js, key):
    return [number(j.get(key)) for j in js]


def add_table(lines, title, metrics, note=None):
    lines.extend(["", f"## {title}", ""])
    if note:
        lines.extend([note, ""])
    header = ["Variant"] + [label for _, label, _ in metrics]
    lines.append("| " + " | ".join(header) + " |")
    lines.append("| " + " | ".join(["---"] * len(header)) + " |")
    for variant, rs in groups.items():
        js = [json.loads(r["json"]) for r in rs if r["json"]]
        vals = [variant]
        for key, _, kind in metrics:
            xs = metric_values(js, key)
            vals.append(fmt(med(xs), kind) if xs else "n/a")
        lines.append("| " + " | ".join(vals) + " |")


summary_metrics = [
    ("elapsed_s", "Elapsed (s)", "f3"),
    ("peak_rss_kb", "Peak RSS (MB)", "mb_kb"),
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

lines = ["# Widget-factory benchmark results", ""]

env_path = base / "environment.txt"
if env_path.exists():
    lines.extend(["## Environment", "", "```text", env_path.read_text().rstrip(), "```"])

lines.extend(["", "## Summary", ""])
header = ["Variant", "Iters"] + [label for _, label, _ in summary_metrics]
lines.append("| " + " | ".join(header) + " |")
lines.append("| " + " | ".join(["---"] * len(header)) + " |")
for variant, rs in groups.items():
    vals = [variant, str(len(rs))]
    for key, _, kind in summary_metrics:
        xs = [number(r.get(key)) for r in rs]
        vals.append(fmt(med(xs), kind))
    lines.append("| " + " | ".join(vals) + " |")

lines.extend(["", "`c-direct` is the direct Raven C API baseline: the no-binding floor.", ""])

add_table(
    lines,
    "Init and strings",
    init_metrics,
    "Medians over the runs. Large text cycles 16 different 4 KiB payloads so the copy is not skipped.",
)
add_table(
    lines,
    "Frame rendering",
    frame_metrics,
    "Frame timings are from the null/headless backend; render p95 is expected to be 0.",
)
add_table(
    lines,
    "End-to-end latency",
    e2e_metrics,
    "Label update and editor append each complete with Rdraw_frame; this is API-to-frame, not input-to-photon.",
)
add_table(
    lines,
    "Tables, widgets, callbacks, memory",
    other_metrics,
    "Managed/owned delta is runtime-specific and diagnostic, not a ranking metric.",
)

lines.extend(["", "## Checksums", "", "Expected values are shown in the header. Every variant must match.", ""])
header = ["Variant"] + [f"{label} ({expected})" for _, label, expected in checksums]
lines.append("| " + " | ".join(header) + " |")
lines.append("| " + " | ".join(["---"] * len(header)) + " |")
for variant, rs in groups.items():
    js = [json.loads(r["json"]) for r in rs if r["json"]]
    vals = [variant]
    for key, _, _ in checksums:
        xs = metric_values(js, key)
        vals.append(fmt(med(xs), "d") if xs else "n/a")
    lines.append("| " + " | ".join(vals) + " |")

(base / "results.md").write_text("\n".join(lines) + "\n")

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
for variant, rs in groups.items():
    js = [json.loads(r["json"]) for r in rs if r["json"]]
    for key, label, kind in spread_metrics:
        xs = metric_values(js, key)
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

(base / "results_spread.md").write_text("\n".join(spread) + "\n")
print("\n".join(lines))
