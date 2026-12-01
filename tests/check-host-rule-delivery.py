"""Exercise required Host reads in local ACR and Tessl package installations."""

import json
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
        "--agent", "claude-code", "--non-interactive", env=env)
    run("acr", "realize", "--project", str(consumer), env=env)
    instructions = (consumer / "CLAUDE.md").read_text()

    legacy = tmp / "legacy"
    legacy.mkdir()
    (legacy / "tessl.json").write_text('{"mode":"managed","dependencies":{}}\n')
    subprocess.run(
        ["tessl", "install", "--yes", "--accept-warnings", "--agent", "claude-code", str(ROOT)],
        cwd=legacy, check=True,
    )
    package = legacy / ".tessl/plugins/jbaruch/nanoclaw-host"
    declared = set(json.loads((package / ".tessl-plugin/plugin.json").read_text())["rules"])
    authored_rules = {path.relative_to(ROOT).as_posix() for path in (ROOT / "rules").glob("*.md")}
    assert declared == authored_rules, (declared - authored_rules, authored_rules - declared)
    native = Path(".claude/skills/acr__jbaruch__nanoclaw-host__host-contracts/references")
    pending = [(path.relative_to(ROOT), instructions)
               for path in sorted((ROOT / "rules").glob("*.md"))]
    seen = set()
    checked = 0
    while pending:
        authored, rendered = pending.pop()
        if authored in seen:
            continue
        seen.add(authored)
        text = (ROOT / authored).read_text()
        assert (package / authored).read_text() == text, authored
        for pointer in sorted(set(re.findall(r"`(skills/host-contracts/references/[\w./-]+\.md)`", text))):
            relative = Path(pointer)
            target = native / relative.relative_to(REFS)
            assert f"`{target.as_posix()}`" in rendered, (authored, target)
            path = consumer / target
            assert path.is_file() and not path.is_symlink(), path
            pending.append((relative, path.read_text()))
            checked += 1
    assert checked, "No rule references were exercised"
    print(f"Verified {checked} Host rule references in both installed packages.")
