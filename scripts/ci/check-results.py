#!/usr/bin/env python3
"""Check that ci-ok's job results match what change detection selected.

The workflow passes the whole `needs` context as JSON in NEEDS_JSON and the
selected runner OS labels as a JSON list in CI_OSES, and lists the workflow's
jobs through the GitHub Actions jobs API using the run id and repository (or
`CI_WORKFLOW_JOBS_JSON` for local/fixture runs). The workflow's job list is
compared against the jobs this gate knows, so a job that never made it into
ci-ok.needs fails the gate instead of being ignored. Reads stdin when
NEEDS_JSON is unset, which makes the check runnable locally against a captured
or hand-written fixture; CI_OSES must always be set.
"""

import json
import os
import sys
import urllib.error
import urllib.request

GATE_JOB = "ci-ok"
JOB_TRIGGERS = {
    "bindgen": ("bindgen",),
    "raven": ("build",),
    "fsharp": ("fsharp",),
    "fsharp-package": ("fsharp",),
    "ocaml": ("ocaml",),
    "luajit": ("luajit",),
    "c-nim": ("c_nim",),
}
EXPECTED_JOBS = {"changes", *JOB_TRIGGERS}
MATRIX_JOBS = {"bindgen", "raven", "fsharp", "ocaml", "luajit", "c-nim"}
# Bindgen is platform-independent Python tooling; the remaining matrix jobs
# run on the platforms selected in CI_OSES. fsharp-package is a single job.
MATRIX_OSES_BY_JOB = {"bindgen": ("ubuntu-24.04",)}
VALID_OSES = {"ubuntu-24.04", "windows-latest", "macos-latest"}


def selected_oses():
    raw = os.environ.get("CI_OSES")
    if not raw:
        fail("CI_OSES is not set")
    try:
        oses = json.loads(raw)
    except json.JSONDecodeError as exc:
        fail(f"invalid CI_OSES JSON: {exc}")
    if (not isinstance(oses, list) or not oses
            or not all(isinstance(name, str) and name for name in oses)):
        fail("CI_OSES must be a non-empty JSON list of OS names")
    if len(set(oses)) != len(oses):
        fail("CI_OSES must not contain duplicates")
    unknown = sorted(set(oses) - VALID_OSES)
    if unknown:
        fail(f"CI_OSES contains unknown OS names: {unknown}")
    return tuple(oses)


def fail(message):
    print(f"ci: {message}", file=sys.stderr)
    raise SystemExit(1)


def normalize_job_name(name):
    """Strip matrix suffixes such as 'fsharp (windows-latest)'."""
    if not isinstance(name, str):
        return ""
    name = name.strip()
    base = name.split(" (", 1)[0].strip()
    return base if base in MATRIX_JOBS else name


def load_needs():
    raw = os.environ.get("NEEDS_JSON")
    if raw is None:
        raw = sys.stdin.read()
    try:
        needs = json.loads(raw or "{}")
    except json.JSONDecodeError as exc:
        fail(f"invalid needs JSON: {exc}")
    if not isinstance(needs, dict):
        fail(f"needs JSON must be an object, got {type(needs).__name__}")
    return needs


def fetch_jobs_from_api():
    api = os.environ.get("GITHUB_API_URL", "https://api.github.com").rstrip("/")
    repository = os.environ.get("GITHUB_REPOSITORY")
    run_id = os.environ.get("GITHUB_RUN_ID")
    token = os.environ.get("GH_TOKEN") or os.environ.get("GITHUB_TOKEN")
    missing = [
        name for name, value in (
            ("GITHUB_REPOSITORY", repository),
            ("GITHUB_RUN_ID", run_id),
            ("GH_TOKEN", token),
        ) if not value
    ]
    if missing:
        fail("cannot list workflow jobs: missing " + ", ".join(missing)
             + " (or set CI_WORKFLOW_JOBS_JSON for a fixture)")
    names = []
    page = 1
    while True:
        url = (f"{api}/repos/{repository}/actions/runs/{run_id}/jobs"
               f"?per_page=100&page={page}")
        request = urllib.request.Request(url, headers={
            "Accept": "application/vnd.github+json",
            "Authorization": f"Bearer {token}",
            "User-Agent": "raven-ci-check-results",
            "X-GitHub-Api-Version": "2022-11-28",
        })
        try:
            with urllib.request.urlopen(request, timeout=30) as response:
                payload = json.load(response)
        except (urllib.error.URLError, OSError, json.JSONDecodeError) as exc:
            fail(f"cannot list workflow jobs: {exc}")
        jobs = payload.get("jobs", [])
        if not isinstance(jobs, list):
            fail("workflow jobs API returned no jobs list")
        names.extend(job.get("name", "") for job in jobs if isinstance(job, dict))
        total = payload.get("total_count", len(names))
        if len(names) >= total or not jobs:
            break
        page += 1
    return names


def workflow_job_names():
    raw = os.environ.get("CI_WORKFLOW_JOBS_JSON")
    if raw is not None:
        try:
            names = json.loads(raw)
        except json.JSONDecodeError as exc:
            fail(f"invalid CI_WORKFLOW_JOBS_JSON: {exc}")
        if not isinstance(names, list):
            fail("CI_WORKFLOW_JOBS_JSON must be a JSON list")
    else:
        names = fetch_jobs_from_api()
    jobs = {name.strip() for name in names
            if isinstance(name, str) and name.strip()}
    if not jobs:
        fail("workflow jobs list is empty")
    return jobs


def main():
    needs = load_needs()

    missing = EXPECTED_JOBS - needs.keys()
    extra = needs.keys() - EXPECTED_JOBS
    if missing or extra:
        fail(
            "ci-ok needs wiring is stale: "
            f"missing {sorted(missing)}, unexpected {sorted(extra)}"
        )

    raw_jobs = workflow_job_names()
    jobs = {normalize_job_name(name) for name in raw_jobs}
    uncovered = jobs - EXPECTED_JOBS - {GATE_JOB}
    if uncovered:
        fail(f"ci-ok does not cover workflow jobs: {sorted(uncovered)}")

    changes = needs["changes"]
    if changes.get("result") != "success":
        fail(f"change detection did not succeed: {changes.get('result')}")

    oses = selected_oses()
    matrix_legs = {
        job: {
            f"{job} ({os_name})"
            for os_name in MATRIX_OSES_BY_JOB.get(job, oses)
        }
        for job in MATRIX_JOBS
    }

    outputs = changes.get("outputs", {})
    for job, trigger_outputs in JOB_TRIGGERS.items():
        selected = []
        for output in trigger_outputs:
            expected = outputs.get(output)
            if expected not in ("true", "false"):
                fail(f"no expected result for {job}: {expected!r}")
            selected.append(expected == "true")
        expected_run = any(selected)
        if expected_run and job in MATRIX_JOBS:
            expected_legs = matrix_legs[job]
            missing_legs = expected_legs - raw_jobs
            extra_legs = {
                name for name in raw_jobs
                if name.startswith(job + " (") and name not in expected_legs
            }
            if missing_legs or extra_legs:
                fail(
                    f"{job} has wrong workflow legs: "
                    f"missing {sorted(missing_legs)}, extra {sorted(extra_legs)}"
                )
        if expected_run and job not in jobs:
            fail(f"{job} is missing from the workflow jobs")
        actual = needs[job].get("result")
        if expected_run and actual != "success":
            fail(f"{job} was expected to run but was {actual}")
        if not expected_run and actual != "skipped":
            fail(f"{job} was expected to skip but was {actual}")

    print("ci: all job results match change detection")


if __name__ == "__main__":
    main()
