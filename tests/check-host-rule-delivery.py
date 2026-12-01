"""Exercise required Host reads in local ACR and Tessl package installations."""

import os
from pathlib import Path
import re
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parents[1]
REFS = Path("skills/host-contracts/references")


def run(*args, env=None):
    subprocess.run(args, cwd=ROOT, env=env, check=True)


with tempfile.TemporaryDirectory() as directory:
    tmp = Path(directory)
    consumer = tmp / "consumer"
    consumer.mkdir()
    env = dict(os.environ, ACR_STATE_DIR=str(tmp / "acr-state"))
    run("acr", "install", str(ROOT), "--project", str(consumer),
        "--agent", "codex", "--agent", "antigravity", "--non-interactive", env=env)
    with (consumer / "agents.yaml").open("a") as config:
        config.write("\nsharedSkills: true\n")
    run("acr", "realize", "--project", str(consumer), env=env)
    instructions = (consumer / "AGENTS.md").read_text()

    legacy = tmp / "legacy"
    legacy.mkdir()
    (legacy / "tessl.json").write_text('{"mode":"managed","dependencies":{}}\n')
    subprocess.run(
        ["tessl", "install", "--yes", "--accept-warnings", "--agent", "claude-code", str(ROOT)],
        cwd=legacy, check=True,
    )
    package = legacy / ".tessl/plugins/jbaruch/nanoclaw-host"
    checked = 0
    for router in sorted((ROOT / "rules").glob("*.md")):
        text = router.read_text()
        for relative in sorted(set(re.findall(r"`(skills/host-contracts/references/[\w./-]+\.md)`", text))):
            tail = Path(relative).relative_to(REFS)
            installed = re.search(
                r"`((?:\.codex|\.agents)/skills/acr__jbaruch__nanoclaw-host__host-contracts/"
                rf"references/{re.escape(tail.as_posix())})`",
                instructions,
            )
            assert installed, (router, relative)
            path = consumer / installed[1]
            assert path.is_file() and not path.is_symlink() and path.read_text().strip(), path
            for authored in (Path(relative), router.relative_to(ROOT)):
                assert (package / authored).read_bytes() == (ROOT / authored).read_bytes(), authored
            checked += 1
    assert checked, "No rule references were exercised"
    print(f"Verified {checked} Host rule references in both installed packages.")
