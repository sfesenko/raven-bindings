"""Ops scripts: release version metadata and CI result checks."""

import contextlib
import importlib.util
import io
import json
import os
import shutil
import subprocess
import sys
import tempfile
import unittest
import urllib.error
import zipfile
from pathlib import Path
from unittest import mock

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))


def load_script(name):
    path = os.path.join(ROOT, "scripts", name)
    spec = importlib.util.spec_from_file_location(
        os.path.basename(name).replace("-", "_").replace(".py", ""), path)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


class BumpRavenTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.bump = load_script("bump_raven.py")

    def make_repo(self):
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        root = Path(temp.name)
        files = {
            "README.md": "# Raven GUI bindings\n\nBindings version: 0.3.1.\n",
            "bindings/ocaml/dune-project":
                "(lang dune 3.20)\n(name raven_ocaml)\n(version 0.3.1)\n"
                "(generate_opam_files false)\n",
            "bindings/ocaml/raven-gui.opam":
                'opam-version: "2.0"\nname: "raven-gui"\nversion: "0.3.1"\n',
            "bindings/ocaml/raven-gui-static.opam":
                'opam-version: "2.0"\nname: "raven-gui-static"\nversion: "0.3.1"\n',
            "bindings/ocaml/raven-gui.opam.locked":
                'opam-version: "2.0"\nname: "raven-gui"\nversion: "0.3.1"\n'
                'depends: [\n  "ocaml" {= "5.2.1"}\n]\n',
            "bindings/ocaml/raven-gui-static.opam.locked":
                'opam-version: "2.0"\nname: "raven-gui-static"\nversion: "0.3.1"\n'
                'depends: [\n  "raven-gui" {= "0.3.1"}\n]\n',
            "bindings/fsharp/Raven.FSharp.fsproj":
                "<Project>\n  <PropertyGroup>\n    <Version>0.3.1</Version>\n"
                "  </PropertyGroup>\n</Project>\n",
            "bindings/fsharp-elmish/Raven.FSharp.Elmish.fsproj":
                "<Project>\n  <PropertyGroup>\n    <Version>0.3.1</Version>\n"
                "  </PropertyGroup>\n</Project>\n",
            "bindings/luajit/raven-gui-0.3.1-1.rockspec":
                "-- LuaRocks package of Raven for LuaJIT.\n--\n"
                "--   luarocks upload bindings/luajit/raven-gui-0.3.1-1.rockspec --api-key=<key>\n"
                'rockspec_format = "3.0"\npackage = "raven-gui"\n'
                'version = "0.3.1-1"\n\nsource = {\n'
                '   url = "git+https://github.com/oscar-soirey/Raven.git",\n'
                '   tag = "v0.3.1",\n}\n\ndependencies = {\n'
                '   "luajit >= 2.1",\n}\n',
            "Raven/CMakeLists.txt":
                'project(raven VERSION 0.4.0 DESCRIPTION "Raven" LANGUAGES C)\n',
        }
        for rel, text in files.items():
            path = root / rel
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_text(text, encoding="utf-8")
        return root

    def test_parse_cmake_version(self):
        self.assertEqual(
            self.bump.parse_cmake_version(
                'project(raven VERSION 0.4.0 DESCRIPTION "Raven" LANGUAGES C)\n'),
            "0.4.0")
        with self.assertRaises(self.bump.BumpError):
            self.bump.parse_cmake_version("project(raven LANGUAGES C)\n")
        with self.assertRaises(self.bump.BumpError):
            self.bump.parse_cmake_version("project(raven VERSION 0.4 C)\n")

    def test_command_argv_runs_shell_scripts_through_bash_on_windows(self):
        with mock.patch.object(self.bump.os, "name", "nt"):
            self.assertEqual(
                self.bump.command_argv([r"D:\a\repo\tools\run.sh", "--full"]),
                ["bash", "/d/a/repo/tools/run.sh", "--full"])
            self.assertEqual(
                self.bump.command_argv(["/tmp/tool.sh", "--x"]),
                ["bash", "/tmp/tool.sh", "--x"])
            self.assertEqual(
                self.bump.command_argv(["git", "status"]),
                ["git", "status"])
        with mock.patch.object(self.bump.os, "name", "posix"):
            self.assertEqual(
                self.bump.command_argv(["/tmp/tool.sh", "--x"]),
                ["/tmp/tool.sh", "--x"])

    def test_rewrite_versions_updates_every_metadata_location(self):
        root = self.make_repo()
        changed = self.bump.rewrite_versions(root, "0.4.0")
        expected = {
            "README.md",
            "bindings/ocaml/dune-project",
            "bindings/ocaml/raven-gui.opam",
            "bindings/ocaml/raven-gui-static.opam",
            "bindings/ocaml/raven-gui.opam.locked",
            "bindings/ocaml/raven-gui-static.opam.locked",
            "bindings/fsharp/Raven.FSharp.fsproj",
            "bindings/fsharp-elmish/Raven.FSharp.Elmish.fsproj",
            "bindings/luajit/raven-gui-0.3.1-1.rockspec",
            "bindings/luajit/raven-gui-0.4.0-1.rockspec",
        }
        self.assertEqual(set(changed), expected)
        read = lambda rel: (root / rel).read_text(encoding="utf-8")
        self.assertIn("Bindings version: 0.4.0.", read("README.md"))
        self.assertIn("(version 0.4.0)", read("bindings/ocaml/dune-project"))
        self.assertIn('version: "0.4.0"', read("bindings/ocaml/raven-gui.opam"))
        self.assertIn('version: "0.4.0"',
                      read("bindings/ocaml/raven-gui-static.opam"))
        self.assertIn('version: "0.4.0"',
                      read("bindings/ocaml/raven-gui.opam.locked"))
        static_lock = read("bindings/ocaml/raven-gui-static.opam.locked")
        self.assertIn('version: "0.4.0"', static_lock)
        self.assertIn('"raven-gui" {= "0.4.0"}', static_lock)
        self.assertIn("<Version>0.4.0</Version>",
                      read("bindings/fsharp/Raven.FSharp.fsproj"))
        self.assertIn("<Version>0.4.0</Version>",
                      read("bindings/fsharp-elmish/Raven.FSharp.Elmish.fsproj"))
        rockspec = read("bindings/luajit/raven-gui-0.4.0-1.rockspec")
        self.assertIn("raven-gui-0.4.0-1.rockspec", rockspec)
        self.assertIn('version = "0.4.0-1"', rockspec)
        self.assertIn('tag = "v0.4.0"', rockspec)
        self.assertIn('"luajit >= 2.1"', rockspec)
        self.assertFalse(
            (root / "bindings/luajit/raven-gui-0.3.1-1.rockspec").exists())
        self.assertIn("VERSION 0.4.0", read("Raven/CMakeLists.txt"))

    def test_rewrite_versions_is_repeatable(self):
        root = self.make_repo()
        self.bump.rewrite_versions(root, "0.4.0")
        self.bump.rewrite_versions(root, "0.4.0")
        self.assertIn(
            'version = "0.4.0-1"',
            (root / "bindings/luajit/raven-gui-0.4.0-1.rockspec").read_text(
                encoding="utf-8"))

    def test_missing_metadata_fails_before_writing(self):
        root = self.make_repo()
        (root / "bindings/ocaml/raven-gui.opam").unlink()
        before = (root / "README.md").read_text(encoding="utf-8")
        with self.assertRaisesRegex(self.bump.BumpError, "raven-gui.opam"):
            self.bump.rewrite_versions(root, "0.4.0")
        self.assertEqual((root / "README.md").read_text(encoding="utf-8"), before)
        self.assertTrue(
            (root / "bindings/luajit/raven-gui-0.3.1-1.rockspec").exists())

    def test_ambiguous_rockspecs_fail_before_writing(self):
        root = self.make_repo()
        (root / "bindings/luajit/raven-gui-0.2.0-1.rockspec").write_text(
            'version = "0.2.0-1"\n', encoding="utf-8")
        with self.assertRaisesRegex(self.bump.BumpError, "rockspec"):
            self.bump.rewrite_versions(root, "0.4.0")
        self.assertIn(
            "Bindings version: 0.3.1.",
            (root / "README.md").read_text(encoding="utf-8"))

    def test_commit_message_names_ref_and_version(self):
        self.assertEqual(
            self.bump.commit_message("origin/main", "0.4.0"),
            "build: bump Raven to origin/main\n\nBindings version 0.4.0.")

    def test_dry_run_verifies_in_temp_worktree_without_committing(self):
        root = Path(tempfile.mkdtemp(prefix="bump-dry-run-test-"))
        self.addCleanup(lambda: shutil.rmtree(root, ignore_errors=True))
        worktree = root / "temp-worktree"
        temp_raven = worktree / "Raven"
        calls = []

        def fake_git(repo, *args, **kwargs):
            calls.append((repo, args))
            if args[:2] == ("rev-parse", "HEAD"):
                return mock.Mock(stdout="base123\n")
            if args[:2] == ("status", "--short"):
                return mock.Mock(stdout=" M Raven\n M README.md\n")
            return mock.Mock(stdout="")

        with mock.patch.dict(os.environ, {"RAVEN_DIR": "/main/Raven"},
                             clear=False), \
                mock.patch.object(self.bump, "ensure_main_clean"), \
                mock.patch.object(self.bump, "git", side_effect=fake_git), \
                mock.patch.object(self.bump.tempfile, "mkdtemp",
                                  return_value=str(worktree.parent)), \
                mock.patch.object(self.bump, "_prepare_worktree",
                                  return_value=(worktree, temp_raven)), \
                mock.patch.object(self.bump, "read_raven_version",
                                  return_value="0.4.0"), \
                mock.patch.object(self.bump, "rewrite_versions",
                                  return_value=["README.md"]), \
                mock.patch.object(self.bump, "run") as run_mock, \
                mock.patch.object(self.bump, "_check_temp_status") as status, \
                mock.patch.object(self.bump, "_apply_commit") as apply_mock, \
                mock.patch.object(self.bump, "_cleanup") as cleanup:
            with contextlib.redirect_stdout(io.StringIO()):
                result = self.bump.bump("origin/main", dry_run=True, root=root)
        self.assertIsNone(result)
        status.assert_called_once_with(worktree, temp_raven)
        self.assertFalse(apply_mock.called)
        self.assertTrue(cleanup.called)
        git_commands = [args for _repo, args in calls]
        self.assertNotIn(("commit", "-m",
                          "build: bump Raven to origin/main\n\n"
                          "Bindings version 0.4.0."), git_commands)
        self.assertNotIn(("merge", "--ff-only", "base123"), git_commands)
        self.assertTrue(any(args[:2] == ("status", "--short")
                            for _repo, args in calls))
        test_calls = [
            call for call in run_mock.call_args_list
            if "test-all.sh" in str(call.args[0])]
        self.assertEqual(len(test_calls), 1)
        env = test_calls[0].kwargs["env"]
        self.assertNotIn("RAVEN_DIR", env)
        self.assertEqual(env.get("PYTHONDONTWRITEBYTECODE"), "1")

    def test_check_temp_status_allows_only_reviewed_paths(self):
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        base = Path(temp.name)
        worktree = base / "worktree"
        temp_raven = base / "raven"
        for repo in (worktree, temp_raven):
            repo.mkdir()
            subprocess.run(["git", "-C", str(repo), "init", "-q"], check=True)
        (temp_raven / "README").write_text("raven\n", encoding="utf-8")
        subprocess.run(["git", "-C", str(temp_raven), "add", "README"],
                       check=True)
        subprocess.run(
            ["git", "-C", str(temp_raven), "-c", "user.name=Test",
             "-c", "user.email=test@example.com", "commit", "-q", "-m", "init"],
            check=True)
        (worktree / "README.md").write_text("changed\n", encoding="utf-8")
        (worktree / "bindings" / "ocaml").mkdir(parents=True)
        (worktree / "bindings" / "ocaml" / "raven-gui.opam").write_text(
            "version: \"0.4.0\"\n", encoding="utf-8")
        self.bump._check_temp_status(worktree, temp_raven)
        (worktree / "scripts" / "__pycache__").mkdir(parents=True)
        (worktree / "scripts" / "__pycache__" / "tool.pyc").write_bytes(b"x")
        with self.assertRaisesRegex(self.bump.BumpError,
                                    "unexpected changes"):
            self.bump._check_temp_status(worktree, temp_raven)

    def test_real_dry_run_and_bump_leave_temp_and_main_worktrees_clean(self):
        temp = tempfile.TemporaryDirectory(prefix="bump-integration-")
        self.addCleanup(temp.cleanup)
        base = Path(temp.name)
        origin = base / "origin"
        root = base / "root"
        origin.mkdir()

        def git(repo, *args):
            subprocess.run(["git", "-C", str(repo), *args], check=True,
                           stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)

        git(origin, "init", "-q", "-b", "main")
        git(origin, "config", "user.name", "Test")
        git(origin, "config", "user.email", "test@example.com")
        (origin / "CMakeLists.txt").write_text(
            'project(raven VERSION 0.3.1 DESCRIPTION "Raven" LANGUAGES C)\n',
            encoding="utf-8")
        git(origin, "add", "CMakeLists.txt")
        git(origin, "commit", "-q", "-m", "old")
        old_sha = subprocess.run(
            ["git", "-C", str(origin), "rev-parse", "HEAD"],
            check=True, text=True, capture_output=True).stdout.strip()
        (origin / "CMakeLists.txt").write_text(
            'project(raven VERSION 0.4.0 DESCRIPTION "Raven" LANGUAGES C)\n',
            encoding="utf-8")
        git(origin, "add", "CMakeLists.txt")
        git(origin, "commit", "-q", "-m", "new")
        new_sha = subprocess.run(
            ["git", "-C", str(origin), "rev-parse", "HEAD"],
            check=True, text=True, capture_output=True).stdout.strip()

        root.mkdir()
        fixture = self.make_repo()
        shutil.rmtree(fixture / "Raven")
        shutil.copytree(fixture, root, dirs_exist_ok=True)
        (root / "tools" / "bindgen").mkdir(parents=True)
        (root / "tools" / "bindgen" / "bindgen.py").write_text(
            "import sys\nsys.exit(0)\n", encoding="utf-8")
        (root / "scripts").mkdir()
        test_script = root / "scripts" / "test-all.sh"
        test_script.write_text("#!/usr/bin/env bash\nexit 0\n", encoding="utf-8")
        test_script.chmod(0o755)
        git(root, "init", "-q")
        git(root, "config", "user.name", "Test")
        git(root, "config", "user.email", "test@example.com")
        git(root, "-c", "protocol.file.allow=always", "submodule", "add",
            "-q", str(origin), "Raven")
        git(root, "add", "-A")
        git(root, "commit", "-q", "-m", "initial")
        git(root / "Raven", "checkout", "-q", "--detach", old_sha)
        git(root, "add", "Raven")
        git(root, "commit", "-q", "-m", "pin old")
        head_before = subprocess.run(
            ["git", "-C", str(root), "rev-parse", "HEAD"],
            check=True, text=True, capture_output=True).stdout.strip()

        with contextlib.redirect_stdout(io.StringIO()):
            result = self.bump.bump("origin/main", dry_run=True, root=root)
        self.assertIsNone(result)
        self.assertEqual(
            subprocess.run(["git", "-C", str(root), "rev-parse", "HEAD"],
                           check=True, text=True, capture_output=True).stdout.strip(),
            head_before)
        self.assertEqual(
            subprocess.run(["git", "-C", str(root / "Raven"), "rev-parse", "HEAD"],
                           check=True, text=True, capture_output=True).stdout.strip(),
            old_sha)
        self.assertEqual(
            subprocess.run(["git", "-C", str(root), "status", "--porcelain",
                            "--untracked-files=no"],
                           check=True, text=True, capture_output=True).stdout,
            "")
        self.assertTrue(
            (root / "bindings/luajit/raven-gui-0.3.1-1.rockspec").exists())

        with contextlib.redirect_stdout(io.StringIO()):
            commit = self.bump.bump("origin/main", dry_run=False, root=root)
        self.assertIsNotNone(commit)
        self.assertEqual(
            subprocess.run(["git", "-C", str(root), "log", "-1", "--format=%s"],
                           check=True, text=True, capture_output=True).stdout.strip(),
            "build: bump Raven to origin/main")
        self.assertEqual(
            subprocess.run(["git", "-C", str(root / "Raven"), "rev-parse", "HEAD"],
                           check=True, text=True, capture_output=True).stdout.strip(),
            new_sha)
        self.assertIn("Bindings version: 0.4.0.",
                      (root / "README.md").read_text(encoding="utf-8"))
        self.assertTrue(
            (root / "bindings/luajit/raven-gui-0.4.0-1.rockspec").exists())
        self.assertFalse(
            (root / "bindings/luajit/raven-gui-0.3.1-1.rockspec").exists())
        self.assertEqual(
            subprocess.run(["git", "-C", str(root), "status", "--porcelain",
                            "--untracked-files=no"],
                           check=True, text=True, capture_output=True).stdout,
            "")

    def test_apply_commit_rolls_back_when_submodule_checkout_fails(self):
        root = Path(tempfile.mkdtemp(prefix="bump-rollback-test-"))
        self.addCleanup(lambda: shutil.rmtree(root, ignore_errors=True))
        (root / "Raven").mkdir()
        (root / "Raven" / "CMakeLists.txt").write_text(
            "project(raven VERSION 0.4.0)\n", encoding="utf-8")
        worktree = root / "worktree"
        main_raven = root / "Raven"
        calls = []

        def fake_git(repo, *args, **kwargs):
            calls.append((Path(repo), args))
            if args == ("rev-parse", "HEAD") and Path(repo) == root:
                return mock.Mock(stdout="base123\n")
            if args == ("rev-parse", "HEAD") and Path(repo) == main_raven:
                return mock.Mock(stdout="oldraven\n")
            if (Path(repo) == main_raven and args[:2] == ("checkout", "--detach")
                    and args[2] == "newraven"):
                raise self.bump.BumpError("checkout blocked")
            return mock.Mock(stdout="")

        with mock.patch.object(self.bump, "ensure_main_clean"), \
                mock.patch.object(self.bump, "git", side_effect=fake_git), \
                mock.patch.object(self.bump, "run") as run_mock:
            with self.assertRaisesRegex(self.bump.BumpError,
                                        "checkout blocked"):
                self.bump._apply_commit(
                    root, "base123", worktree, "commit123", "newraven")
        self.assertTrue(run_mock.called)
        self.assertIn((root, ("merge", "--ff-only", "commit123")), calls)
        self.assertIn((root, ("reset", "--hard", "base123")), calls)
        self.assertIn(
            (main_raven, ("checkout", "--detach", "oldraven")), calls)


class CheckResultsTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.check = load_script("ci/check-results.py")

    OSES = ("ubuntu-24.04", "windows-latest", "macos-latest")

    def needs(self, outputs, overrides=None):
        names = [
            "changes", "bindgen", "raven", "fsharp", "fsharp-package",
            "ocaml", "luajit", "c-nim",
        ]
        needs = {name: {"result": "skipped", "outputs": {}}
                 for name in names}
        needs["changes"] = {"result": "success", "outputs": outputs}
        for name, result in (overrides or {}).items():
            needs[name]["result"] = result
        return needs

    def all_outputs(self, value):
        return {
            "bindgen": value, "build": value, "fsharp": value,
            "ocaml": value, "luajit": value, "c_nim": value,
        }

    def matrix_legs(self, *names, oses=None):
        oses = self.OSES if oses is None else oses
        return [
            f"{name} ({os_name})"
            for name in names
            for os_name in (
                ("ubuntu-24.04",) if name == "bindgen" else oses
            )
        ]

    def run_check(self, needs, jobs, oses=None):
        oses = self.OSES if oses is None else oses
        env = {
            "NEEDS_JSON": json.dumps(needs),
            "CI_WORKFLOW_JOBS_JSON": json.dumps(jobs),
            "CI_OSES": json.dumps(list(oses)),
        }
        with mock.patch.dict(os.environ, env, clear=False):
            with contextlib.redirect_stdout(io.StringIO()), \
                    contextlib.redirect_stderr(io.StringIO()):
                self.check.main()

    def test_all_selected_requires_every_job(self):
        outputs = self.all_outputs("true")
        names = ("bindgen", "raven", "fsharp", "ocaml", "luajit", "c-nim")
        overrides = {name: "success" for name in names}
        overrides["fsharp-package"] = "success"
        jobs = (
            ["changes"]
            + self.matrix_legs(*names)
            + ["fsharp-package", "ci-ok"]
        )
        self.run_check(self.needs(outputs, overrides), jobs)

    def test_selected_suite_runs_with_raven_on_every_os(self):
        outputs = {key: "false" for key in self.all_outputs("false")}
        outputs["fsharp"] = "true"
        outputs["build"] = "true"
        overrides = {
            "raven": "success", "fsharp": "success",
            "fsharp-package": "success",
        }
        jobs = (
            ["changes"]
            + self.matrix_legs("raven", "fsharp")
            + ["fsharp-package", "ci-ok"]
        )
        self.run_check(self.needs(outputs, overrides), jobs)

    def test_selected_oses_limit_expected_matrix_legs(self):
        outputs = {key: "false" for key in self.all_outputs("false")}
        outputs["fsharp"] = "true"
        outputs["build"] = "true"
        overrides = {
            "raven": "success", "fsharp": "success",
            "fsharp-package": "success",
        }
        jobs = (
            ["changes"]
            + self.matrix_legs("raven", "fsharp",
                               oses=("ubuntu-24.04",))
            + ["fsharp-package", "ci-ok"]
        )
        self.run_check(self.needs(outputs, overrides), jobs,
                       oses=("ubuntu-24.04",))

    def test_non_linux_selection_uses_selected_legs(self):
        outputs = self.all_outputs("true")
        names = ("bindgen", "raven", "fsharp", "ocaml", "luajit", "c-nim")
        overrides = {name: "success" for name in names}
        overrides["fsharp-package"] = "success"
        oses = ("windows-latest",)
        jobs = (
            ["changes"]
            + self.matrix_legs(*names, oses=oses)
            + ["fsharp-package", "ci-ok"]
        )
        self.run_check(self.needs(outputs, overrides), jobs, oses=oses)

    def test_unselected_os_leg_fails(self):
        outputs = {key: "false" for key in self.all_outputs("false")}
        outputs["fsharp"] = "true"
        outputs["build"] = "true"
        overrides = {
            "raven": "success", "fsharp": "success",
            "fsharp-package": "success",
        }
        jobs = (
            ["changes"]
            + self.matrix_legs("raven", "fsharp")
            + ["fsharp-package", "ci-ok"]
        )
        with self.assertRaises(SystemExit):
            self.run_check(self.needs(outputs, overrides), jobs,
                           oses=("ubuntu-24.04",))

    def test_missing_fsharp_package_when_selected_fails(self):
        outputs = {key: "false" for key in self.all_outputs("false")}
        outputs["fsharp"] = "true"
        outputs["build"] = "true"
        overrides = {"raven": "success", "fsharp": "success"}
        jobs = (
            ["changes"]
            + self.matrix_legs("raven", "fsharp",
                               oses=("ubuntu-24.04",))
            + ["ci-ok"]
        )
        with self.assertRaises(SystemExit):
            self.run_check(self.needs(outputs, overrides), jobs,
                           oses=("ubuntu-24.04",))

    def test_skipped_fsharp_package_when_selected_fails(self):
        outputs = {key: "false" for key in self.all_outputs("false")}
        outputs["fsharp"] = "true"
        outputs["build"] = "true"
        overrides = {"raven": "success", "fsharp": "success"}
        oses = ("ubuntu-24.04",)
        jobs = (
            ["changes"]
            + self.matrix_legs("raven", "fsharp", oses=oses)
            + ["fsharp-package", "ci-ok"]
        )
        with self.assertRaises(SystemExit):
            self.run_check(self.needs(outputs, overrides), jobs, oses=oses)

    def test_failed_fsharp_package_fails(self):
        outputs = {key: "false" for key in self.all_outputs("false")}
        outputs["fsharp"] = "true"
        outputs["build"] = "true"
        overrides = {
            "raven": "success", "fsharp": "success",
            "fsharp-package": "failure",
        }
        oses = ("ubuntu-24.04",)
        jobs = (
            ["changes"]
            + self.matrix_legs("raven", "fsharp", oses=oses)
            + ["fsharp-package", "ci-ok"]
        )
        with self.assertRaises(SystemExit):
            self.run_check(self.needs(outputs, overrides), jobs, oses=oses)

    def test_unexpected_fsharp_package_matrix_leg_fails(self):
        outputs = {key: "false" for key in self.all_outputs("false")}
        outputs["fsharp"] = "true"
        outputs["build"] = "true"
        overrides = {
            "raven": "success", "fsharp": "success",
            "fsharp-package": "success",
        }
        oses = ("ubuntu-24.04",)
        jobs = (
            ["changes"]
            + self.matrix_legs("raven", "fsharp", oses=oses)
            + ["fsharp-package", "fsharp-package (ubuntu-24.04)", "ci-ok"]
        )
        with self.assertRaises(SystemExit):
            self.run_check(self.needs(outputs, overrides), jobs, oses=oses)

    def test_bad_ci_oses_fails(self):
        outputs = self.all_outputs("false")
        jobs = ["changes", "ci-ok"]
        for raw in ("not-json", '"ubuntu-24.04"', "[]", '[""]'):
            with self.subTest(raw=raw):
                with mock.patch.dict(os.environ, {"CI_OSES": raw}), \
                        contextlib.redirect_stderr(io.StringIO()):
                    with self.assertRaises(SystemExit):
                        self.check.selected_oses()
        for oses in ([], ("ubuntu-24.04", "ubuntu-24.04"),
                     ("ubuntu-22.04",)):
            with self.subTest(oses=oses):
                with self.assertRaises(SystemExit):
                    self.run_check(self.needs(outputs), jobs, oses=oses)

    def test_bindgen_only_runs_bindgen_on_linux(self):
        outputs = {key: "false" for key in self.all_outputs("false")}
        outputs["bindgen"] = "true"
        overrides = {"bindgen": "success"}
        jobs = (
            ["changes"]
            + self.matrix_legs("bindgen")
            + ["ci-ok"]
        )
        self.run_check(self.needs(outputs, overrides), jobs)

    def test_unexpected_bindgen_leg_fails_when_selected(self):
        outputs = {key: "false" for key in self.all_outputs("false")}
        outputs["bindgen"] = "true"
        overrides = {"bindgen": "success"}
        jobs = (
            ["changes", "bindgen (ubuntu-24.04)", "bindgen (windows-latest)",
             "ci-ok"]
        )
        with self.assertRaises(SystemExit):
            self.run_check(self.needs(outputs, overrides), jobs)

    def test_missing_suite_when_selected_fails(self):
        outputs = self.all_outputs("false")
        outputs["luajit"] = "true"
        outputs["build"] = "true"
        overrides = {"raven": "success", "luajit": "skipped"}
        jobs = (
            ["changes"]
            + self.matrix_legs("raven", "luajit")
            + ["ci-ok"]
        )
        with self.assertRaises(SystemExit):
            self.run_check(self.needs(outputs, overrides), jobs)

    def test_missing_suite_matrix_leg_fails_when_selected(self):
        outputs = self.all_outputs("false")
        outputs["c_nim"] = "true"
        outputs["build"] = "true"
        overrides = {"raven": "success", "c-nim": "success"}
        c_nim_legs = self.matrix_legs("c-nim")
        jobs = (
            ["changes"]
            + self.matrix_legs("raven")
            + c_nim_legs[:-1]
            + ["ci-ok"]
        )
        with self.assertRaises(SystemExit):
            self.run_check(self.needs(outputs, overrides), jobs)

    def test_missing_raven_matrix_leg_fails_when_selected(self):
        outputs = self.all_outputs("false")
        outputs["luajit"] = "true"
        outputs["build"] = "true"
        overrides = {"raven": "success", "luajit": "success"}
        raven_legs = self.matrix_legs("raven")
        jobs = (
            ["changes"]
            + raven_legs[:-1]
            + self.matrix_legs("luajit")
            + ["ci-ok"]
        )
        with self.assertRaises(SystemExit):
            self.run_check(self.needs(outputs, overrides), jobs)

    def test_unexpected_matrix_leg_fails_when_selected(self):
        outputs = self.all_outputs("false")
        outputs["luajit"] = "true"
        outputs["build"] = "true"
        overrides = {"raven": "success", "luajit": "success"}
        jobs = (
            ["changes"]
            + self.matrix_legs("raven", "luajit")
            + ["luajit (ubuntu-22.04)", "ci-ok"]
        )
        with self.assertRaises(SystemExit):
            self.run_check(self.needs(outputs, overrides), jobs)

    def test_uncovered_workflow_job_is_rejected(self):
        outputs = self.all_outputs("false")
        jobs = ["changes", "ci-ok", "mystery"]
        with self.assertRaises(SystemExit):
            self.run_check(self.needs(outputs), jobs)

    def test_workflow_job_list_can_be_empty_fixture(self):
        outputs = self.all_outputs("false")
        with self.assertRaises(SystemExit):
            self.run_check(self.needs(outputs), [])

    def test_fetch_jobs_from_api_paginates_and_authenticates(self):
        pages = [
            {"total_count": 3, "jobs": [{"name": "changes"},
                                        {"name": "fsharp"}]},
            {"total_count": 3, "jobs": [{"name": "ci-ok"}]},
        ]
        requests = []

        class Response:
            def __init__(self, payload):
                self.payload = payload

            def __enter__(self):
                return io.BytesIO(json.dumps(self.payload).encode("utf-8"))

            def __exit__(self, *args):
                return False

        def fake_urlopen(request, timeout=30):
            requests.append(request)
            return Response(pages.pop(0))

        env = {
            "GITHUB_API_URL": "https://api.example.test",
            "GITHUB_REPOSITORY": "owner/repo",
            "GITHUB_RUN_ID": "42",
            "GH_TOKEN": "secret-token",
        }
        with mock.patch.dict(os.environ, env, clear=True), \
                mock.patch.object(self.check.urllib.request, "urlopen",
                                  side_effect=fake_urlopen):
            names = self.check.fetch_jobs_from_api()
        self.assertEqual(names, ["changes", "fsharp", "ci-ok"])
        self.assertEqual(len(requests), 2)
        self.assertIn("page=2", requests[1].full_url)
        self.assertEqual(requests[0].get_header("Authorization"),
                         "Bearer secret-token")
        self.assertEqual(requests[0].get_header("User-agent"),
                         "raven-ci-check-results")

    def test_fetch_jobs_from_api_reports_http_errors(self):
        env = {
            "GITHUB_REPOSITORY": "owner/repo",
            "GITHUB_RUN_ID": "42",
            "GH_TOKEN": "secret-token",
        }
        with mock.patch.dict(os.environ, env, clear=True), \
                mock.patch.object(
                    self.check.urllib.request, "urlopen",
                    side_effect=urllib.error.URLError("offline")), \
                contextlib.redirect_stderr(io.StringIO()):
            with self.assertRaises(SystemExit):
                self.check.fetch_jobs_from_api()


class SelectPlatformsTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.select = load_script("ci/select-platforms.py")

    def test_non_dispatch_defaults_to_linux(self):
        self.assertEqual(self.select.select_oses("push", {}), ["ubuntu-24.04"])
        self.assertEqual(
            self.select.select_oses("pull_request", {"linux": "false"}),
            ["ubuntu-24.04"])

    def test_dispatch_selects_checked_platforms_in_order(self):
        inputs = {"linux": "false", "windows": "true", "macos": "true"}
        self.assertEqual(
            self.select.select_oses("workflow_dispatch", inputs),
            ["windows-latest", "macos-latest"])

    def test_dispatch_requires_at_least_one_platform(self):
        inputs = {"linux": "false", "windows": "false", "macos": "false"}
        with contextlib.redirect_stderr(io.StringIO()):
            with self.assertRaises(SystemExit):
                self.select.select_oses("workflow_dispatch", inputs)

    def test_dispatch_rejects_invalid_boolean(self):
        inputs = {"linux": "yes", "windows": "false", "macos": "false"}
        with contextlib.redirect_stderr(io.StringIO()):
            with self.assertRaises(SystemExit):
                self.select.select_oses("workflow_dispatch", inputs)

    def test_dispatch_missing_inputs_fails(self):
        with contextlib.redirect_stderr(io.StringIO()):
            with self.assertRaises(SystemExit):
                self.select.select_oses("workflow_dispatch", {})

    def test_ocaml_matrix_includes_opam_roots(self):
        self.assertEqual(
            self.select.ocaml_matrix(
                ["ubuntu-24.04", "windows-latest", "macos-latest"]),
            {"include": [
                {"os": "ubuntu-24.04", "opam_root": "~/.opam"},
                {"os": "windows-latest", "opam_root": "C:/.opam"},
                {"os": "macos-latest", "opam_root": "~/.opam"},
            ]})

    def test_main_writes_github_outputs(self):
        with tempfile.TemporaryDirectory() as temp:
            output = Path(temp) / "output"
            env = {
                "EVENT_NAME": "workflow_dispatch",
                "INPUT_LINUX": "true",
                "INPUT_WINDOWS": "false",
                "INPUT_MACOS": "true",
                "GITHUB_OUTPUT": str(output),
            }
            with mock.patch.dict(os.environ, env, clear=True):
                self.select.main()
            lines = dict(line.split("=", 1)
                         for line in output.read_text().splitlines())
        self.assertEqual(json.loads(lines["ci_oses"]),
                         ["ubuntu-24.04", "macos-latest"])
        self.assertEqual(json.loads(lines["ocaml_matrix"]), {
            "include": [
                {"os": "ubuntu-24.04", "opam_root": "~/.opam"},
                {"os": "macos-latest", "opam_root": "~/.opam"},
            ]})


class PackFSharpTest(unittest.TestCase):
    LAYOUTS = {
        "linux-x64": (
            "raven-shared/lib/libraven.so",
            "raven-static/lib/libraven.a",
        ),
        "osx-arm64": (
            "raven-shared/lib/libraven.dylib",
            "raven-static/lib/libraven.a",
        ),
        "win-x64": (
            "raven-shared/bin/raven.dll",
            "raven-static/msvc/lib/raven.lib",
        ),
    }
    FAKE_DOTNET = """#!/usr/bin/env python3
import pathlib
import sys
import zipfile

args = sys.argv[1:]
if not args or args[0] != "pack":
    raise SystemExit(f"unexpected dotnet args: {args}")
project = pathlib.Path(args[1]).resolve().parent
output = pathlib.Path(args[args.index("--output") + 1])
text = (project / "Raven.FSharp.fsproj").read_text(encoding="utf-8")
version = text.split("<Version>")[1].split("</Version>")[0]
package = output / f"Raven.FSharp.{version}.nupkg"
output.mkdir(parents=True, exist_ok=True)
with zipfile.ZipFile(package, "w") as archive:
    archive.writestr("buildTransitive/Raven.FSharp.targets", "")
    archive.writestr("Raven.FSharp.Static.targets", "")
    for folder in ("shared", "static"):
        base = project / folder
        if not base.exists():
            continue
        for path in sorted(base.rglob("*")):
            if path.is_symlink():
                raise SystemExit(f"staged file is a symlink: {path}")
            if path.is_file():
                rel = path.relative_to(base).as_posix()
                archive.write(path, f"{folder}/{rel}")
"""

    def make_fixture(self):
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        root = Path(temp.name)
        scripts = root / "scripts"
        scripts.mkdir(parents=True)
        script = scripts / "pack-fsharp.sh"
        shutil.copyfile(Path(ROOT) / "scripts" / "pack-fsharp.sh", script)
        script.chmod(0o755)
        fsproj_dir = root / "bindings" / "fsharp"
        fsproj_dir.mkdir(parents=True)
        (fsproj_dir / "Raven.FSharp.fsproj").write_text(
            "<Project>\n  <PropertyGroup>\n    <Version>1.2.3</Version>\n"
            "  </PropertyGroup>\n</Project>\n",
            encoding="utf-8")
        bin_dir = root / "bin"
        bin_dir.mkdir()
        dotnet = bin_dir / "dotnet"
        dotnet.write_text(self.FAKE_DOTNET, encoding="utf-8")
        dotnet.chmod(0o755)
        prefixes = root / "prefixes"
        prefixes.mkdir()
        output = root / "out"
        return root, script, bin_dir, prefixes, output

    def add_lib(self, prefixes, rid, kind, content=None):
        shared_rel, static_rel = self.LAYOUTS[rid]
        rel = shared_rel if kind == "shared" else static_rel
        path = prefixes / rid / rel
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_bytes(
            content if content is not None else f"{rid}-{kind}".encode())
        return path

    def run_pack(self, root, script, bin_dir, prefixes, output):
        env = os.environ.copy()
        env["PATH"] = os.pathsep.join(
            [str(bin_dir), env.get("PATH", "")])
        return subprocess.run(
            [str(script), "--prefixes", str(prefixes),
             "--output", str(output)],
            cwd=root, env=env, text=True, capture_output=True)

    def test_single_rid_package_dereferences_shared_symlink(self):
        root, script, bin_dir, prefixes, output = self.make_fixture()
        lib_dir = prefixes / "linux-x64" / "raven-shared" / "lib"
        lib_dir.mkdir(parents=True)
        target = lib_dir / "libraven.so.0.3.1"
        target.write_bytes(b"linux-shared")
        (lib_dir / "libraven.so").symlink_to(target.name)
        self.add_lib(prefixes, "linux-x64", "static", b"linux-static")
        result = self.run_pack(root, script, bin_dir, prefixes, output)
        self.assertEqual(result.returncode, 0, result.stderr)
        with zipfile.ZipFile(output / "Raven.FSharp.1.2.3.nupkg") as package:
            self.assertEqual(
                package.read("shared/linux-x64/libraven.so"),
                b"linux-shared")
            self.assertEqual(
                package.read("static/linux-x64/libraven.a"),
                b"linux-static")
            names = set(package.namelist())
        self.assertEqual(names, {
            "buildTransitive/Raven.FSharp.targets",
            "Raven.FSharp.Static.targets",
            "shared/linux-x64/libraven.so",
            "static/linux-x64/libraven.a",
        })

    def test_subset_package_contains_only_built_rids(self):
        root, script, bin_dir, prefixes, output = self.make_fixture()
        for rid in ("osx-arm64", "win-x64"):
            self.add_lib(prefixes, rid, "shared")
            self.add_lib(prefixes, rid, "static")
        result = self.run_pack(root, script, bin_dir, prefixes, output)
        self.assertEqual(result.returncode, 0, result.stderr)
        with zipfile.ZipFile(output / "Raven.FSharp.1.2.3.nupkg") as package:
            names = set(package.namelist())
        self.assertEqual(names, {
            "buildTransitive/Raven.FSharp.targets",
            "Raven.FSharp.Static.targets",
            "shared/osx-arm64/libraven.dylib",
            "static/osx-arm64/libraven.a",
            "shared/win-x64/raven.dll",
            "static/win-x64/raven.lib",
        })


class CheckOpamLocksTest(unittest.TestCase):
    """Fixture tests for scripts/ci/check-opam-locks.sh's lock restore trap."""

    def make_fixture(self, opam_body):
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        root = Path(temp.name)
        ocaml = root / "bindings" / "ocaml"
        ocaml.mkdir(parents=True)
        script_dir = root / "scripts" / "ci"
        script_dir.mkdir(parents=True)
        target = script_dir / "check-opam-locks.sh"
        shutil.copyfile(
            Path(ROOT, "scripts", "ci", "check-opam-locks.sh"), target)
        target.chmod(0o755)
        for name in ("raven-gui", "raven-gui-static"):
            opam = (
                'opam-version: "2.0"\n'
                f'name: "{name}"\n'
                'version: "0.3.1"\n')
            (ocaml / f"{name}.opam").write_text(opam, encoding="utf-8")
            (ocaml / f"{name}.opam.locked").write_text(
                opam + 'depends: [\n  "ocaml" {= "5.2.1"}\n]\n',
                encoding="utf-8")
        (root / ".gitignore").write_text("/bin/\n", encoding="utf-8")
        subprocess.run(["git", "init", "-q"], cwd=root, check=True)
        subprocess.run(["git", "add", "."], cwd=root, check=True)
        subprocess.run(
            ["git", "-c", "user.name=Test", "-c",
             "user.email=test@example.invalid", "commit", "-q", "-m", "fixture"],
            cwd=root, check=True)
        bin_dir = root / "bin"
        bin_dir.mkdir()
        opam = bin_dir / "opam"
        opam.write_text("#!/usr/bin/env bash\n" + opam_body, encoding="utf-8")
        opam.chmod(0o755)
        return root

    def locks(self, root):
        return {
            path.name: path.read_text(encoding="utf-8")
            for path in (root / "bindings" / "ocaml").glob("*.opam.locked")
        }

    def run_check(self, root):
        env = dict(
            os.environ,
            PATH=f"{root / 'bin'}{os.pathsep}{os.environ.get('PATH', '')}")
        return subprocess.run(
            [str(root / "scripts" / "ci" / "check-opam-locks.sh")],
            cwd=root, env=env, text=True, capture_output=True)

    def test_opam_failure_restores_lock_files(self):
        root = self.make_fixture(
            'echo "simulated lock failure" >&2\nexit 1\n')
        expected = self.locks(root)
        result = self.run_check(root)
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("simulated lock failure", result.stderr)
        self.assertEqual(self.locks(root), expected)

    def test_stale_locks_fail_and_restore_originals(self):
        root = self.make_fixture("exit 0\n")
        expected = self.locks(root)
        result = self.run_check(root)
        self.assertEqual(result.returncode, 1)
        self.assertIn("checked-in opam lock files are stale", result.stderr)
        self.assertEqual(self.locks(root), expected)

    def test_matching_locks_pass_and_leave_worktree_clean(self):
        root = self.make_fixture(
            'for f in ./*.opam; do\n'
            '  git show "HEAD:bindings/ocaml/${f#./}.locked" > "${f}.locked"\n'
            'done\n'
            'exit 0\n')
        expected = self.locks(root)
        result = self.run_check(root)
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual(self.locks(root), expected)
        status = subprocess.run(
            ["git", "status", "--porcelain"], cwd=root,
            text=True, capture_output=True, check=True)
        self.assertEqual(status.stdout, "")

    def test_unexpected_new_lock_file_fails_and_is_removed(self):
        root = self.make_fixture(
            'for f in ./*.opam; do\n'
            '  git show "HEAD:bindings/ocaml/${f#./}.locked" > "${f}.locked"\n'
            'done\n'
            'cp raven-gui.opam.locked raven-extra.opam.locked\n'
            'exit 0\n')
        expected = self.locks(root)
        result = self.run_check(root)
        self.assertEqual(result.returncode, 1)
        self.assertIn("checked-in opam lock files are stale", result.stderr)
        self.assertEqual(self.locks(root), expected)


class PackagingDocsTest(unittest.TestCase):
    def test_checkout_line_endings_are_pinned_to_lf(self):
        attributes = Path(ROOT, ".gitattributes").read_text(encoding="utf-8")
        self.assertIn("* text=auto eol=lf", attributes)
        ignore = Path(ROOT, ".gitignore").read_text(encoding="utf-8")
        self.assertIn("__pycache__/", ignore)
        self.assertIn("*.pyc", ignore)
        for sample in ("c", "nim"):
            ignore = Path(
                ROOT, "samples", sample, "widget_factory", ".gitignore"
            ).read_text(encoding="utf-8")
            self.assertIn("/widget_factory.exe", ignore)
            self.assertIn("/raven.dll", ignore)
    def test_luajit_rockspec_requires_luajit_not_puc_lua(self):
        rockspecs = sorted(
            Path(ROOT, "bindings", "luajit").glob("raven-gui-*.rockspec"))
        self.assertEqual(len(rockspecs), 1)
        text = rockspecs[0].read_text(encoding="utf-8")
        self.assertIn('"luajit >= 2.1"', text)
        self.assertNotIn('"lua == 5.1"', text)

    def test_elmish_readme_links_to_fsharp_limitations(self):
        text = Path(
            ROOT, "bindings", "fsharp-elmish", "README.md").read_text(
                encoding="utf-8")
        self.assertIn("../fsharp/README.md#elmish", text)
        self.assertNotIn("Known limitations", text)


if __name__ == "__main__":
    unittest.main()
