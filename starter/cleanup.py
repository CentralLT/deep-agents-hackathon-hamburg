"""Delete your hackathon sandbox (run this when you are done).

    uv run python cleanup.py          # deletes only your own sandbox, hackathon-<your user name>
    uv run python cleanup.py --all    # facilitators: every sandbox labelled event=hackathon-hamburg
                                      # in this workspace, including your teammates'

Pull the files you want to keep first (pull_outputs.py): a deleted sandbox's files are gone.
Sandboxes without the hackathon label are never touched.
"""
import argparse

from langsmith.sandbox import SandboxClient

from sandbox_setup import LABELS, load_env, sandbox_name

if __name__ == "__main__":
    load_env()
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--all", action="store_true", help="every labelled sandbox in the workspace")
    everyone = parser.parse_args().all
    client = SandboxClient()
    targets = [s for s in client.list_sandboxes()
               if all((s.labels or {}).get(k) == v for k, v in LABELS.items())
               and (everyone or s.name == sandbox_name())]
    for sandbox in targets:
        client.delete_sandbox(sandbox.name)
        print(f"deleted {sandbox.name} (was {sandbox.status})")
    print(f"{len(targets)} sandbox(es) deleted.")
    if not everyone and not targets:
        print(f"No sandbox named {sandbox_name()} (already deleted?).")
