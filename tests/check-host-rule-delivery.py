"""Exercise required Host reads in local ACR and Tessl package installations."""

import os
from pathlib import Path
import re
import subprocess
import tarfile
import tempfile

ROOT = Path(__file__).resolve().parents[1]
REFS = Path("skills/host-contracts/references/rules")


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

    archive = tmp / "host.tgz"
    run("tessl", "plugin", "pack", "--output", str(archive))
    with tarfile.open(archive, "r:gz") as package:
        for reference in sorted((ROOT / REFS).glob("*.md")):
            relative = reference.relative_to(ROOT)
            router = Path("rules") / reference.name
            assert str(relative) in (ROOT / router).read_text(), router
            installed = re.search(
                r"`((?:\.codex|\.agents)/skills/acr__jbaruch__nanoclaw-host__host-contracts/"
                rf"references/rules/{re.escape(reference.name)})`",
                instructions,
            )
            assert installed, relative
            path = consumer / installed[1]
            assert path.is_file() and not path.is_symlink(), path
            # ACR rebases supported skill paths in Markdown.
            assert path.read_text().strip(), path
            for authored in (relative, router):
                member = package.getmember(str(authored))
                assert member.isfile(), authored
                with package.extractfile(member) as stream:
                    assert stream.read() == (ROOT / authored).read_bytes(), authored
    print(f"Verified {len(list((ROOT / REFS).glob('*.md')))} Host contract reads in both packages.")
