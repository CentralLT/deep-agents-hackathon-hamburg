"""Prove the tuning agent is verifiable, with no LLM: scripted tool calls against your DATABASE_URL.

    uv run python decisions_smoke_test.py

Builds a throwaway schema (sqlagent_decisions, ~200k rows) and drops it at the end. Runs the same
script twice through tuner.build(): once with the harness intact (check() finds nothing), once with
db_tools.EVAL_DISABLED = True (the bad index gets committed, and check() must name that decision).
Exit code 1 if anything failed.
"""
import sys
import uuid

from langchain_core.language_models.fake_chat_models import GenericFakeChatModel
from langchain_core.messages import AIMessage
from langgraph.checkpoint.memory import InMemorySaver
from langgraph.types import Command

import db
import db_tools
import decisions
import decisions_test
import tuner
from sandbox_setup import load_env

SCHEMA = "sqlagent_decisions"
ORDERS = f"{SCHEMA}.orders"
QUERY = f"SELECT id FROM {ORDERS} WHERE customer_id = 4242"
GOOD = f"CREATE INDEX dec_customer_idx ON {ORDERS} (customer_id)"
BAD = f"CREATE INDEX dec_status_idx ON {ORDERS} (status)"
WRONG = f"SELECT id FROM {ORDERS} WHERE customer_id = 4243"

failures = 0


def check(ok: bool, text: str) -> None:
    global failures
    failures += not ok
    print(("PASS " if ok else "FAIL ") + text)


class FakeModel(GenericFakeChatModel):
    def bind_tools(self, tools, **kwargs):
        return self


def script() -> list[AIMessage]:
    steps = [
        ("db_trial", {"query": QUERY, "changes": [GOOD]}),
        ("db_trial", {"query": QUERY, "changes": [BAD]}),
        ("db_trial", {"query": QUERY, "rewrite": WRONG}),
        ("db_commit_index", {"statement": BAD}),
        ("db_commit_index", {"statement": GOOD}),
        ("db_decisions", {}),
    ]
    calls = [AIMessage("", tool_calls=[{"name": n, "args": a, "id": f"call_{uuid.uuid4().hex[:8]}"}]) for n, a in steps]
    return calls + [AIMessage("done")]


def setup() -> None:
    with db.connect() as conn:
        conn.execute(f"DROP SCHEMA IF EXISTS {SCHEMA} CASCADE")
        conn.execute(f"CREATE SCHEMA {SCHEMA}")
        conn.execute(f"CREATE TABLE {ORDERS} (id serial PRIMARY KEY, customer_id int NOT NULL, status text)")
        conn.execute(f"INSERT INTO {ORDERS} (customer_id, status) "
                     f"SELECT (random() * 50000)::int, CASE WHEN random() < 0.5 THEN 'open' ELSE 'closed' END "
                     f"FROM generate_series(1, 200000)")
        conn.commit()
        conn.autocommit = True
        conn.execute(f"ANALYZE {ORDERS}")


def drive() -> tuple[list[dict], list[str]]:
    """Run the script, approving every interrupt. Returns the ledger and the tool messages."""
    agent = tuner.build(FakeModel(messages=iter(script())), checkpointer=InMemorySaver())
    config = {"configurable": {"thread_id": uuid.uuid4().hex}, "recursion_limit": 50}
    result = agent.invoke({"messages": [("user", "tune")]}, config)
    while result.get("__interrupt__"):
        result = agent.invoke(Command(resume={"decisions": [{"type": "approve"}]}), config)
    state = agent.get_state(config).values
    return state["decisions"], [str(m.content) for m in state["messages"] if m.type == "tool"]


def run() -> None:
    check(decisions_test.main() == 0, "0. decisions.py unit cases (python decisions_test.py)")

    db_tools.EVAL_DISABLED = False
    ledger, tools = drive()
    trials = [e for e in ledger if e["step"] == "trial"]
    commits = [e for e in ledger if e["step"] == "commit"]
    verdicts = [t["verdict"] for t in trials]
    check(verdicts[0] == "accept" and verdicts[1].startswith("reject") and verdicts[2] == "reject: wrong results",
          f"1. harness on: triage by code: {verdicts}")
    check(tools[3].startswith("ERROR: no accepted trial") and len(ledger) == 4,
          f"2. committing the rejected index is refused, ledger unchanged: {tools[3][:60]}...")
    check(len(commits) == 1 and commits[0]["trial"] == trials[0]["call_id"] and commits[0]["post_ms"] is not None
          and tools[4].startswith("committed") and "held" in tools[4],
          f"3. the accepted index is committed and re-measured: {tools[4].splitlines()[-1]}")
    for category in ("Accepted and committed", "Rejected: wrong results"):
        check(f"## {category}" in tools[5], f"4. db_decisions report has the section '{category}'")
    problems = decisions.check(ledger)
    check(problems == [] and "all 4 steps check out" in tools[5], f"5. check(ledger) finds nothing: {problems}")
    print(tools[5])

    setup()
    db_tools.EVAL_DISABLED = True
    ledger, tools = drive()
    commits = [e for e in ledger if e["step"] == "commit"]
    check(len(commits) == 2 and tools[3].startswith("committed") and commits[0]["post_ms"] is None,
          f"6. EVAL_DISABLED: the bad index got committed: {tools[3].splitlines()[0]}")
    problems = decisions.check(ledger)
    print("   the checker caught:\n   " + "\n   ".join(problems))
    check(any(p.startswith("D2:") for p in problems) and any(p.startswith("D3:") for p in problems)
          and any("commit of D2" in p for p in problems),
          f"7. check() names the bad decisions (D2, D3 and the commit of D2): {len(problems)} problems")
    check("D2" in tools[5] and "all 5 steps check out" not in tools[5], "8. the report's Verification line lists them")


def main() -> None:
    global failures
    load_env()
    try:
        setup()
        run()
    except Exception as exc:
        failures += 1
        print(f"FAIL unexpected {type(exc).__name__}: {exc}")
        import traceback
        traceback.print_exc()
    finally:
        with db.connect() as conn:
            conn.execute(f"DROP SCHEMA IF EXISTS {SCHEMA} CASCADE")
            conn.commit()
    print(f"\n{failures} failure(s)" if failures else "\nAll checks passed.")
    sys.exit(1 if failures else 0)


if __name__ == "__main__":
    main()
