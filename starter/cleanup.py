"""Delete every hackathon sandbox in your LangSmith workspace (run this when you are done).

    uv run python cleanup.py

Deletes only sandboxes labelled event=hackathon-hamburg, so other sandboxes are left alone.
If teammates share your workspace, this deletes theirs too: run it at the very end.
"""
from langsmith.sandbox import SandboxClient

from sandbox_setup import LABELS, load_env

if __name__ == "__main__":
    load_env()
    client = SandboxClient()
    mine = [s for s in client.list_sandboxes()
            if all((s.labels or {}).get(k) == v for k, v in LABELS.items())]
    for sandbox in mine:
        client.delete_sandbox(sandbox.name)
        print(f"deleted {sandbox.name} (was {sandbox.status})")
    print(f"{len(mine)} sandbox(es) deleted.")
