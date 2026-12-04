"""Your personal LangSmith sandbox: the one helper that graph.py, agent.py and the scripts share.

Building blocks
- Sandbox: a small Linux VM in LangSmith Cloud. Every command the agent runs (`execute`) runs
  there, never on your laptop. You get ONE sandbox, named after you, shared by Studio and the
  terminal script. It stops itself after IDLE_TTL_SECONDS without activity (files and installed
  packages are kept and it wakes up on the next message) and is deleted an hour after that.
- Backend: `LangSmithSandbox(sandbox)` (in graph.py / agent.py) turns the sandbox into the agent's
  file system and shell.
- Setup: done once per sandbox (pandas + matplotlib, the Complaint desk test files), remembered by a
  marker file, so later messages start straight away.
"""
from __future__ import annotations

import getpass
import os
import re
import time
from pathlib import Path, PurePosixPath

from langsmith.sandbox import ResourceNotFoundError, SandboxClient, SandboxClientError

HERE = Path(__file__).resolve().parent
PACK_TESTS = HERE.parent / "packs" / "d-complaint-desk" / "tests"
TESTS = ("normal", "missing-info", "messy", "large")

WORKSPACE = "/root/workspace"
INPUTS = f"{WORKSPACE}/inputs"        # inputs/normal, inputs/missing-info, inputs/messy, inputs/large
MY_INPUTS = f"{INPUTS}/mine"          # starter/my_inputs/<name>/ lands in inputs/mine/<name>/
OUTPUTS = f"{WORKSPACE}/outputs"      # outputs/<thread_id>/ : one folder per conversation
MARKER = f"{WORKSPACE}/.ready"        # exists once setup has run in this sandbox
# Downloads go to <repo>/outputs/, OUTSIDE starter/: `langgraph dev` restarts when a .py file in
# starter/ changes, and agents often save helper .py scripts with their outputs.
LOCAL_OUTPUTS = HERE.parent / "outputs"

LABELS = {"event": "hackathon-hamburg"}   # cleanup.py deletes every sandbox with this label
IDLE_TTL_SECONDS = 15 * 60                # stop after 15 idle minutes (multiple of 60)
DELETE_AFTER_STOP_SECONDS = 60 * 60       # delete one hour after it stopped
DEFAULT_MODEL = "anthropic:claude-sonnet-5"
MAX_FILES = 1000                          # download at most this many files per conversation


def load_env() -> None:
    """Read starter/.env. Variables already set in your shell win over the file."""
    path = HERE / ".env"
    if not path.exists():
        return
    for line in path.read_text(encoding="utf-8").splitlines():
        key, sep, value = line.strip().partition("=")
        key, value = key.strip().removeprefix("export ").strip(), value.strip()
        if value[:1] in ("'", '"'):
            value = value[1:].split(value[0], 1)[0]          # quoted: up to the closing quote
        else:
            value = value.split(" #", 1)[0].strip()           # unquoted: drop a trailing # comment
        if not sep or key.startswith("#") or not value:
            continue
        if key not in os.environ:
            os.environ[key] = value
        elif key == "ANTHROPIC_BASE_URL" and os.environ[key] != value:
            # This override sent a gateway key to the wrong URL and gave a 401 in the rehearsal.
            print("WARNING: your shell's ANTHROPIC_BASE_URL differs from the one in .env and wins. "
                  "If you get a 401, run `unset ANTHROPIC_BASE_URL` and try again.")


def model_name():
    raw = os.environ.get("DEEPAGENT_MODEL", DEFAULT_MODEL)
    # OpenAI-compatible gateways (e.g. Nebius Token Factory) have no Responses API:
    # force the classic chat-completions path when a custom base URL is set.
    if raw.startswith("openai:") and os.environ.get("OPENAI_BASE_URL"):
        from langchain_openai import ChatOpenAI
        return ChatOpenAI(model=raw.split(":", 1)[1], api_key=os.environ.get("OPENAI_API_KEY"),
                          base_url=os.environ["OPENAI_BASE_URL"], use_responses_api=False)
    return raw


def trace_location() -> str:
    """Where this process's traces land in LangSmith (see QUICKSTART)."""
    if os.environ.get("LANGSMITH_AGENT_ID"):
        return (f"LangSmith -> agent {os.environ['LANGSMITH_AGENT_ID']} -> Tracing, "
                f"environment {os.environ.get('LANGSMITH_AGENT_ENVIRONMENT', '?')}")
    return f"LangSmith -> Tracing -> project '{os.environ.get('LANGSMITH_PROJECT', 'default')}'"


def sandbox_name() -> str:
    """One name per person, e.g. hackathon-anna-schmidt: from SANDBOX_USER in .env, else your
    computer's user name. Set SANDBOX_USER if your login is generic (admin, user, a loaner laptop)."""
    raw = os.environ.get("SANDBOX_USER") or getpass.getuser()
    user = re.sub(r"[^a-z0-9]+", "-", raw.lower()).strip("-") or "user"
    return f"hackathon-{user}"[:48]


def get_or_create_sandbox(client: SandboxClient | None = None):
    """Return your sandbox, ready to use: find it by name, wake it if stopped, else create it."""
    client = client or SandboxClient()
    name = sandbox_name()
    for _ in range(60):
        try:
            sandbox = client.get_sandbox(name)
        except ResourceNotFoundError:
            try:
                return client.create_sandbox(name=name, labels=LABELS, idle_ttl_seconds=IDLE_TTL_SECONDS,
                                             delete_after_stop_seconds=DELETE_AFTER_STOP_SECONDS)
            except SandboxClientError as exc:   # created elsewhere at the same moment: look again
                if "already exists" not in str(exc):
                    raise
                continue
        if sandbox.status == "stopped":         # idle timeout: files and packages are still there
            return client.start_sandbox(name)
        if sandbox.status == "provisioning":
            return client.wait_for_sandbox(name)
        if sandbox.status == "failed":
            client.delete_sandbox(name)
        if sandbox.status in ("failed", "deleting"):   # the name is free again a few seconds later
            time.sleep(2)
            continue
        return sandbox
    raise RuntimeError(f"Sandbox {name} is not available yet; try again in a minute.")


def upload_inputs(backend) -> None:
    """Upload the Complaint desk tests, plus your own files from starter/my_inputs/ if you have any.
    Your files go to inputs/mine/ so they never mix with (or overwrite) the Complaint desk files."""
    files = [(f"{INPUTS}/{test}/{f.name}", f.read_bytes())
             for test in TESTS for f in sorted((PACK_TESTS / test).iterdir()) if f.is_file()]
    mine = HERE / "my_inputs"                 # own test or own idea: my_inputs/<name>/<file>
    files += [(f"{MY_INPUTS}/{f.relative_to(mine).as_posix()}", f.read_bytes())
              for f in sorted(mine.rglob("*")) if f.is_file() and not f.name.startswith(".")]
    backend.upload_files(files)
    print(f"Uploaded {len(files)} input files to {INPUTS}/")


def ensure_setup(backend) -> bool:
    """First use of a sandbox: install packages and upload the test files. Returns True if it ran."""
    if backend.execute(f"test -f {MARKER}").exit_code == 0:
        return False
    print(f"Setting up sandbox {sandbox_name()} (first time only, about a minute)...")
    install = backend.execute("pip install --break-system-packages -q pandas matplotlib", timeout=600)
    if install.exit_code != 0:
        print("WARNING: pandas/matplotlib install failed:", (install.output or "")[-300:])
    upload_inputs(backend)
    if install.exit_code == 0:              # no marker after a failed install: retry next time
        backend.execute(f"mkdir -p {OUTPUTS} && touch {MARKER}")
    return True


def download_outputs(backend, thread_id: str, local_dir: Path) -> list[Path]:
    """Copy outputs/<thread_id>/ from the sandbox to local_dir. Skips any path that leaves it."""
    remote = PurePosixPath(OUTPUTS) / thread_id
    listing = backend.execute(f"find {remote} -type f -size -20480k 2>/dev/null | head -{MAX_FILES}")
    paths = [p for p in (listing.output or "").splitlines() if p.startswith(f"{remote}/")]
    total = backend.execute(f"find {remote} -type f 2>/dev/null | wc -l").output or "0"
    if total.strip().isdigit() and int(total) > len(paths):
        print(f"NOTE: {int(total) - len(paths)} file(s) not downloaded (only the first {MAX_FILES} files "
              f"under 20 MB are). They are still in the sandbox under {remote}/.")
    saved = []
    items = [item for i in range(0, len(paths), 100) for item in backend.download_files(paths[i:i + 100])]
    for item in items:
        rel = PurePosixPath(item.path).relative_to(remote)
        if item.content is None or rel.is_absolute() or ".." in rel.parts:
            continue
        target = local_dir.resolve() / Path(*rel.parts)
        if local_dir.resolve() not in target.parents:
            continue
        target.parent.mkdir(parents=True, exist_ok=True)
        target.write_bytes(item.content)
        saved.append(target)
    return saved


if __name__ == "__main__":   # uv run python sandbox_setup.py : upload inputs again, e.g. after editing my_inputs/
    from deepagents.backends.langsmith import LangSmithSandbox
    load_env()
    sandbox_backend = LangSmithSandbox(sandbox=get_or_create_sandbox())
    if not ensure_setup(sandbox_backend):
        upload_inputs(sandbox_backend)
