#!/usr/bin/env python3
"""Tests for scripts/ci/changed_suites.py base selection."""

import os
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

SCRIPT = Path(__file__).with_name("changed_suites.py")
ZERO = "0" * 40
ALL_FALSE = {
    "bindgen": "false",
    "build": "false",
    "fsharp": "false",
    "ocaml": "false",
    "luajit": "false",
    "c_nim": "false",
}
ALL_TRUE = {key: "true" for key in ALL_FALSE}
CLEARED_ENV = {
    "BASE_SHA",
    "PR_BASE_SHA",
    "PUSH_BEFORE_SHA",
    "EVENT_NAME",
    "REF_NAME",
    "DEFAULT_BRANCH",
    "GITHUB_OUTPUT",
    "GITHUB_EVENT_NAME",
    "GITHUB_REF_NAME",
    "GITHUB_BASE_REF",
    "GITHUB_REF",
    "GITHUB_SHA",
    "GITHUB_HEAD_REF",
}


def git(cwd, *args):
    return subprocess.run(
        ["git", "-c", "commit.gpgsign=false", *args],
        cwd=cwd,
        check=True,
        text=True,
        stdout=subprocess.PIPE,
        stderr=subprocess.PIPE,
    ).stdout.strip()


class ChangedSuitesTest(unittest.TestCase):
    def repo(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        cwd = tmp.name
        git(cwd, "init", "-q", "-b", "master")
        git(cwd, "config", "user.email", "test@example.com")
        git(cwd, "config", "user.name", "test")
        self.write(cwd, "README.md", "# base\n")
        self.write(cwd, "scripts/build.sh", "echo ok\n")
        self.write(cwd, "bindings/ocaml/main.ml", "let () = ()\n")
        git(cwd, "add", "-A")
        git(cwd, "commit", "-qm", "base")
        base = git(cwd, "rev-parse", "HEAD")
        git(cwd, "update-ref", "refs/remotes/origin/master", "HEAD")
        return cwd, base

    @staticmethod
    def write(cwd, name, content):
        path = Path(cwd, name)
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(content, encoding="utf-8")

    @staticmethod
    def commit(cwd, message):
        git(cwd, "commit", "-qam", message)
        return git(cwd, "rev-parse", "HEAD")

    @staticmethod
    def env(**overrides):
        env = {key: value for key, value in os.environ.items() if key not in CLEARED_ENV}
        env.update(overrides)
        return env

    def invoke(self, cwd, **overrides):
        return subprocess.run(
            [sys.executable, str(SCRIPT)],
            cwd=cwd,
            env=self.env(**overrides),
            text=True,
            stdout=subprocess.PIPE,
            stderr=subprocess.PIPE,
        )

    def select(self, cwd, **overrides):
        result = self.invoke(cwd, **overrides)
        self.assertEqual(result.returncode, 0, result.stderr)
        options = {}
        for line in result.stdout.splitlines():
            key, value = line.split("=", 1)
            options[key] = value
        return options

    def push(self, cwd, ref, before, default="master"):
        return self.select(
            cwd,
            EVENT_NAME="push",
            REF_NAME=ref,
            DEFAULT_BRANCH=default,
            PUSH_BEFORE_SHA=before,
        )

    def test_new_branch_identical_to_master_is_noop(self):
        cwd, _ = self.repo()
        git(cwd, "checkout", "-q", "-b", "feature-same")
        self.assertEqual(self.push(cwd, "feature-same", ZERO), ALL_FALSE)

    def test_docs_only_new_branch_is_noop(self):
        cwd, _ = self.repo()
        git(cwd, "checkout", "-q", "-b", "feature-same")
        self.write(cwd, "README.md", "# note\n")
        self.commit(cwd, "docs")
        self.assertEqual(self.push(cwd, "feature-same", ZERO), ALL_FALSE)

    def test_changed_content_new_branch_runs_all(self):
        cwd, _ = self.repo()
        git(cwd, "checkout", "-q", "-b", "feature-same")
        self.write(cwd, "scripts/build.sh", "echo changed\n")
        self.commit(cwd, "change")
        self.assertEqual(self.push(cwd, "feature-same", ZERO), ALL_TRUE)

    def feature_with_alt_base(self):
        cwd, _ = self.repo()
        git(cwd, "checkout", "-q", "-b", "feature-same")
        self.write(cwd, "README.md", "# note\n")
        self.commit(cwd, "docs")
        self.write(cwd, "scripts/build.sh", "echo changed\n")
        self.commit(cwd, "change")
        git(cwd, "checkout", "-q", "-b", "elsewhere")
        self.write(cwd, "README.md", "# other\n")
        alt = self.commit(cwd, "docs-elsewhere")
        git(cwd, "checkout", "-q", "feature-same")
        return cwd, alt

    def test_explicit_base_takes_precedence(self):
        cwd, alt = self.feature_with_alt_base()
        self.assertEqual(self.select(cwd, BASE_SHA=alt), ALL_FALSE)

    def test_valid_push_before_sha_takes_precedence(self):
        cwd, alt = self.feature_with_alt_base()
        self.assertEqual(self.push(cwd, "feature-same", alt), ALL_FALSE)

    def test_pull_request_uses_pr_base_sha(self):
        cwd, alt = self.feature_with_alt_base()
        options = self.select(
            cwd,
            PR_BASE_SHA=alt,
            EVENT_NAME="pull_request",
            REF_NAME="123/merge",
        )
        self.assertEqual(options, ALL_FALSE)

    def test_divergent_history_uses_content_diff(self):
        cwd, base = self.repo()
        git(cwd, "checkout", "-q", "-b", "divergent-base", base)
        self.write(cwd, "scripts/build.sh", "echo b-change\n")
        divergent_base = self.commit(cwd, "b-change")
        git(cwd, "checkout", "-q", "-b", "divergent-head", base)
        self.write(cwd, "README.md", "# divergent note\n")
        self.commit(cwd, "divergent-head")
        self.assertEqual(self.push(cwd, "divergent-head", divergent_base), ALL_TRUE)

    def master_with_change(self):
        cwd, _ = self.repo()
        self.write(cwd, "scripts/build.sh", "echo on-master\n")
        change = self.commit(cwd, "master-change")
        git(cwd, "update-ref", "refs/remotes/origin/master", "HEAD")
        return cwd, change

    def test_workflow_dispatch_runs_all_on_master_and_feature(self):
        cwd, _ = self.master_with_change()
        for ref in ("master", "feature-same"):
            options = self.select(
                cwd,
                EVENT_NAME="workflow_dispatch",
                REF_NAME=ref,
                DEFAULT_BRANCH="master",
            )
            self.assertEqual(options, ALL_TRUE, ref)

    def test_zero_before_push_to_master_runs_all(self):
        cwd, _ = self.master_with_change()
        self.assertEqual(self.push(cwd, "master", ZERO), ALL_TRUE)

    def test_unknown_before_push_to_master_runs_all(self):
        cwd, _ = self.master_with_change()
        self.assertEqual(self.push(cwd, "master", "deadbeef" * 5), ALL_TRUE)

    def test_valid_push_to_master_filters(self):
        cwd, change = self.master_with_change()
        self.write(cwd, "README.md", "# master docs\n")
        docs = self.commit(cwd, "master-docs")
        git(cwd, "update-ref", "refs/remotes/origin/master", "HEAD")
        self.assertEqual(self.push(cwd, "master", change), ALL_FALSE)
        self.write(cwd, "scripts/build.sh", "echo updated\n")
        self.commit(cwd, "master-source")
        git(cwd, "update-ref", "refs/remotes/origin/master", "HEAD")
        self.assertEqual(self.push(cwd, "master", docs), ALL_TRUE)

    def test_renamed_default_branch(self):
        cwd, base = self.repo()
        git(cwd, "update-ref", "refs/remotes/origin/main", base)
        self.write(cwd, "scripts/build.sh", "echo moved\n")
        self.commit(cwd, "master-change")
        git(cwd, "update-ref", "refs/remotes/origin/master", "HEAD")
        git(cwd, "checkout", "-q", "-b", "feature-main-same", base)
        self.assertEqual(self.push(cwd, "feature-main-same", ZERO, "main"), ALL_FALSE)
        self.assertEqual(self.push(cwd, "feature-main-same", ZERO, "master"), ALL_TRUE)

    def test_missing_origin_default_branch_runs_all(self):
        cwd, base = self.repo()
        git(cwd, "update-ref", "refs/remotes/origin/main", base)
        git(cwd, "checkout", "-q", "-b", "feature-main-same", base)
        git(cwd, "update-ref", "-d", "refs/remotes/origin/master")
        git(cwd, "update-ref", "-d", "refs/remotes/origin/main")
        self.assertEqual(self.push(cwd, "feature-main-same", ZERO, "main"), ALL_TRUE)

    def test_writes_github_output(self):
        cwd, _ = self.repo()
        git(cwd, "checkout", "-q", "-b", "feature-same")
        output = Path(cwd, "github-output")
        result = self.invoke(
            cwd,
            GITHUB_OUTPUT=str(output),
            EVENT_NAME="push",
            REF_NAME="feature-same",
            DEFAULT_BRANCH="master",
            PUSH_BEFORE_SHA=ZERO,
        )
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual(result.stdout, "")
        self.assertEqual(
            output.read_text(encoding="utf-8").splitlines(),
            [f"{key}={value}" for key, value in ALL_FALSE.items()],
        )


if __name__ == "__main__":
    unittest.main()
