"""Exercise Host rule references and on-demand nuke delivery in ACR and Tessl."""

import json
import os
import re
import subprocess
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
REFS = Path("skills/host-contracts/references")
RETIRED_RULE = "nuke-semantics.md"
COMPAT_NOTE = REFS / "rules" / RETIRED_RULE
LEGACY_RUN_LOG = REFS / "rules/task-run-log-reader.md"


def run(*args, env=None):
    subprocess.run(args, cwd=ROOT, env=env, check=True)


with tempfile.TemporaryDirectory() as directory:
    tmp = Path(directory)
    consumer = tmp / "consumer"
    consumer.mkdir()
    env = dict(os.environ, ACR_STATE_HOME=str(tmp / "acr-state"))
    run("acr", "install", str(ROOT), "--project", str(consumer),
        "--agent", "claude-code", "--non-interactive", env=env)
    run("acr", "realize", "--project", str(consumer), env=env)
    instructions = (consumer / "CLAUDE.md").read_text()
    acr_nuke = consumer / ".claude/skills/acr__jbaruch__nanoclaw-host__nuke/SKILL.md"
    nuke_text = acr_nuke.read_text()
    assert ".checkpoints/" in nuke_text and "skipReentry: true" in nuke_text, acr_nuke
    assert "nuke-semantics" not in instructions
    native = Path(".claude/skills/acr__jbaruch__nanoclaw-host__host-contracts/references")
    note_text = (ROOT / COMPAT_NOTE).read_text()
    nuke_pointer = "`skills/nuke/SKILL.md`"
    assert nuke_pointer in note_text, COMPAT_NOTE
    acr_note = consumer / native / COMPAT_NOTE.relative_to(REFS)
    acr_pointer = f"`{acr_nuke.relative_to(consumer).as_posix()}`"
    assert acr_note.read_text() == note_text.replace(nuke_pointer, acr_pointer), acr_note

    legacy = tmp / "legacy"
    legacy.mkdir()
    (legacy / "tessl.json").write_text('{"mode":"managed","dependencies":{}}\n')
    subprocess.run(
        ["tessl", "install", "--yes", "--accept-warnings", "--agent", "claude-code", str(ROOT)],
        cwd=legacy, check=True,
    )
    package = legacy / ".tessl/plugins/jbaruch/nanoclaw-host"
    manifest = json.loads((package / ".tessl-plugin/plugin.json").read_text())
    declared = set(manifest["rules"])
    authored_rules = {path.relative_to(ROOT).as_posix() for path in (ROOT / "rules").glob("*.md")}
    assert declared == authored_rules, (declared - authored_rules, authored_rules - declared)

    tessl_nuke = package / "skills/nuke/SKILL.md"
    assert "skills/nuke" in manifest["skills"], manifest["skills"]
    assert tessl_nuke.read_text() == (ROOT / "skills/nuke/SKILL.md").read_text(), tessl_nuke
    assert f"rules/{RETIRED_RULE}" not in declared
    assert not (package / "rules" / RETIRED_RULE).exists(), package
    assert (package / COMPAT_NOTE).read_text() == note_text

    assert "rules/task-run-log-reader.md" not in declared
    assert not (package / "rules/task-run-log-reader.md").exists()
    assert (package / LEGACY_RUN_LOG).read_bytes() == (ROOT / LEGACY_RUN_LOG).read_bytes()
    run_log_pointer = native / LEGACY_RUN_LOG.relative_to(REFS)
    assert f"`{run_log_pointer.as_posix()}`" in instructions
    for reader in (
        "skills/heartbeat/scripts/heartbeat-checks.py",
        "skills/check-calendar/scripts/check-calendar-precheck.py",
        "skills/check-calendar/scripts/remove-scheduled-reminder.py",
    ):
        assert reader in instructions, reader
        assert reader in (package / "rules/run-ledger-contract.md").read_text(), reader


    pending = [(path.relative_to(ROOT), instructions)
               for path in sorted((ROOT / "rules").glob("*.md"))]
    seen: dict[Path, str] = {}
    checked = 0
    while pending:
        authored, rendered = pending.pop()
        if authored in seen:
            continue
        seen[authored] = rendered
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
    # A missing pointer silently prunes the whole subtree from the walk.
    browser = Path("browser-profile-storage.md")
    boundary = REFS / "rules" / browser
    contract = REFS / browser
    assert "Anonymous fare search" in (package / "rules" / browser).read_text()
    assert f"`{native / 'rules' / browser}`" in instructions
    assert f"`{native / browser}` Anonymous fare search" in seen[boundary]
    assert "## Anonymous fare search" in seen[contract]
    assert checked, "No rule references were exercised"
    print(f"Verified {checked} Host rule references and on-demand nuke in both installed packages.")
