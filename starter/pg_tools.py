"""pg_tools.py - the agent's custom tools; thin wrappers over pg_run.py run via the sandbox backend."""
import json
import shlex

from langchain_core.tools import tool

HARNESS = "python3 /root/workspace/pg_run.py"


def _run(backend, argv):
    r = backend.execute(f"{HARNESS} {argv}")
    text = getattr(r, "output", None) or str(r)
    try:
        return json.loads(text.strip() or "{}")
    except json.JSONDecodeError:
        return {"ok": False, "error": "harness output was not JSON", "raw": text[-500:]}


def make_pg_tools(backend):
    """Return the tool list, closed over this backend (so every call runs in the sandbox)."""

    @tool
    def get_stats() -> dict:
        """Top slow queries from pg_stat_statements (with the workload replayed once). Use this first."""
        return _run(backend, "stats")

    @tool
    def evaluate(query_id: str) -> dict:
        """Re-run query <query_id> 3x and compare with the baseline: before_ms, after_ms, plan_change, verdict."""
        return _run(backend, f"eval {query_id}")

    @tool
    def apply_change(ddl: str) -> dict:
        """Apply ONE tuning change (CREATE INDEX, ALTER ...). Snapshots first; returns a change_id for rollback."""
        return _run(backend, "apply " + shlex.quote(ddl))

    @tool
    def rollback(change_id: str) -> dict:
        """Undo an applied change by change_id (restores the snapshotted object)."""
        return _run(backend, "rollback " + json.dumps(change_id))

    @tool
    def accept_change(query_id: str, change_id: str) -> dict:
        """Commit a change whose evaluate() verdict was "improved". Refuses otherwise."""
        return _run(backend, f"accept {query_id} {change_id}")

    return [get_stats, evaluate, apply_change, rollback, accept_change]
