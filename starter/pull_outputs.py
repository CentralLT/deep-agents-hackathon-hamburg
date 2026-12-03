"""Download one conversation's files from your sandbox, e.g. after a Studio thread.

    uv run python pull_outputs.py <thread_id>      # thread ID: from the path in the agent's last message

Copies /root/workspace/outputs/<thread_id>/ to outputs/<thread_id>/ in the repo root (outside starter/,
so it never restarts `langgraph dev`).
"""
import sys
from pathlib import Path

from deepagents.backends.langsmith import LangSmithSandbox
from langsmith.sandbox import ResourceNotFoundError, SandboxClient

from sandbox_setup import LOCAL_OUTPUTS, download_outputs, load_env, sandbox_name

HERE = Path(__file__).resolve().parent

if __name__ == "__main__":
    if len(sys.argv) != 2:
        sys.exit(__doc__)
    thread_id = sys.argv[1].strip()
    load_env()
    try:   # a stopped sandbox wakes up on the first command; a deleted one has no files left
        sandbox = SandboxClient().get_sandbox(sandbox_name())
    except ResourceNotFoundError:
        sys.exit(f"No sandbox named {sandbox_name()}: it was deleted, so its files are gone.")
    saved = download_outputs(LangSmithSandbox(sandbox=sandbox), thread_id, LOCAL_OUTPUTS / thread_id)
    for path in saved:
        print("saved", path.relative_to(HERE.parent))
    if not saved:
        print(f"No files in /root/workspace/outputs/{thread_id}/ (check the thread ID).")
