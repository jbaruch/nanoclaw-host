"""Exercise Host release intent against exact Git revisions, without a remote."""

import os
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest


SCRIPT = Path(__file__).resolve().parents[1] / ".github/scripts/acr-release-intent.py"


class ReleaseIntentTest(unittest.TestCase):
    def test_push_ranges(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            env = {**os.environ, "GIT_CONFIG_GLOBAL": os.devnull, "GIT_CONFIG_NOSYSTEM": "1"}

            def git(*args):
                return subprocess.check_output(["git", *args], cwd=root, env=env, text=True).strip()

            def commit(manifest):
                (root / "agent-plugin.yaml").write_text(manifest)
                git("add", "agent-plugin.yaml", ".tessl-plugin/plugin.json")
                git("commit", "-qm", "fixture", "--allow-empty")
                return git("rev-parse", "HEAD")

            git("init", "-q")
            git("config", "user.name", "Fixture")
            git("config", "user.email", "fixture@example.test")
            tessl = root / ".tessl-plugin/plugin.json"
            tessl.parent.mkdir()
            tessl.write_text('{"version":"0.6.74"}')
            before = commit("version: 0.6.74\n")
            tessl.write_text('{"version":"0.6.75"}')
            bookkeeping = commit("version: 0.6.74\n")
            cases = [
                (bookkeeping, "requested=false\n", None),
                (commit('"version": \'0.6.75\' # explicit\n'), "requested=true\n", None),
                (commit("version: 0.6.100\n"), "requested=true\n", None),
                (commit("version: 0.6.73\n"), None, "must increase"),
                (commit("version: latest\n"), None, "one top-level numeric version"),
                (commit('version: 0.6.75\n"version": 0.6.76\n'), None, "one top-level numeric version"),
                (commit("name: host\n"), None, "one top-level numeric version"),
                ("0" * 40, None, "fatal:"),
            ]
            for index, (source, expected, error) in enumerate(cases):
                with self.subTest(index=index):
                    output = root / f"output-{index}"
                    result = subprocess.run(
                        [sys.executable, str(SCRIPT)],
                        cwd=root,
                        env={**env, "BEFORE": before, "SOURCE_COMMIT": source, "GITHUB_OUTPUT": str(output)},
                        capture_output=True,
                        text=True,
                    )
                    if error:
                        self.assertNotEqual(result.returncode, 0)
                        self.assertIn(error, result.stderr)
                        self.assertFalse(output.exists())
                    else:
                        self.assertEqual(result.returncode, 0, result.stderr)
                        self.assertEqual(output.read_text(), expected)


if __name__ == "__main__":
    unittest.main()
