"""Show one tuning run, then the same run with evaluation off.

From starter/:

    uv run python demo.py

Needs DATABASE_URL. The run writes outputs/demo/report.md and
outputs/demo/report-broken.md, then drops its schema.
"""
import os
import sys
import uuid
from pathlib import Path

from langgraph.checkpoint.memory import InMemorySaver
from langgraph.types import Command

import db
import db_tools
import decisions
import tuner
from decisions_smoke_test import BAD, GOOD, QUERY, SCHEMA, FakeModel, script, setup
from sandbox_setup import load_env

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "outputs" / "demo"


def _text(message) -> str:
    content = message.content
    if isinstance(content, str):
        return content
    return str(content)


def _print_tool(message) -> None:
    text = _text(message)
    name = getattr(message, "name", None) or ""
    lines = text.splitlines()
    if not lines or name == "db_decisions" or lines[0].startswith("# Decisions"):
        return
    print()
    if name:
        print(name)
    if name == "db_trial" or any(line.startswith("speedup") for line in lines):
        print(lines[0])
        for line in lines:
            if line.startswith("speedup"):
                print(line)
                break
        return
    if name == "db_commit_index" or lines[0].startswith("committed") or lines[0].startswith("ERROR:"):
        print(text)


def _new_tools(result, seen: set[str]) -> list:
    fresh = []
    for message in result["messages"]:
        if getattr(message, "type", None) != "tool":
            continue
        key = getattr(message, "tool_call_id", None) or getattr(message, "id", None) or _text(message)
        if key in seen:
            continue
        seen.add(key)
        fresh.append(message)
    return fresh


def warm() -> None:
    print("Scanning the table first, so a cold cache is not counted as a speedup.")
    for _ in range(3):
        db.explain(QUERY)


def run_act(broken: bool) -> tuple[list[dict], list[str]]:
    previous = db_tools.EVAL_DISABLED
    db_tools.EVAL_DISABLED = broken
    try:
        agent = tuner.build(FakeModel(messages=iter(script())), checkpointer=InMemorySaver())
        config = {"configurable": {"thread_id": uuid.uuid4().hex}, "recursion_limit": 50}
        seen: set[str] = set()
        result = agent.invoke({"messages": [("user", "Tune this query.")]}, config)
        for message in _new_tools(result, seen):
            _print_tool(message)
        while result.get("__interrupt__"):
            requests = result["__interrupt__"][0].value["action_requests"]
            approvals = []
            for request in requests:
                statement = request["args"]["statement"]
                print(f"Paused before {request['name']}. Approved. {statement}")
                approvals.append({"type": "approve"})
            result = agent.invoke(Command(resume={"decisions": approvals}), config)
            for message in _new_tools(result, seen):
                _print_tool(message)
        state = agent.get_state(config).values
        tools = [_text(message) for message in state["messages"] if getattr(message, "type", None) == "tool"]
        return state["decisions"], tools
    finally:
        db_tools.EVAL_DISABLED = previous


def _emit(path: Path, ledger: list[dict]) -> None:
    text = decisions.report(ledger)
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(text + "\n", encoding="utf-8")
    print()
    print(text)
    print(f"The report is in {path}.")


def _drop() -> None:
    with db.connect() as conn:
        conn.execute(f"DROP SCHEMA IF EXISTS {SCHEMA} CASCADE")
        conn.commit()


def main() -> None:
    load_env()
    if not os.environ.get("DATABASE_URL"):
        print("DATABASE_URL is not set: put your Neon connection string in starter/.env")
        sys.exit(2)

    code = 1
    try:
        print(f"The query is {QUERY}.")
        print(f"The good index is {GOOD}.")
        print(f"The bad index is {BAD}.")
        print("Act 1. Evaluation on.")
        print("Loading 200,000 orders.")
        setup()
        warm()
        ledger, tools = run_act(False)
        _emit(OUT / "report.md", ledger)
        act1_out = decisions.check(ledger) == []
        refused = any(text.startswith("ERROR: no accepted trial") for text in tools)
        commits = [event for event in ledger if event["step"] == "commit"]

        print()
        print("Act 2. Evaluation off.")
        print("Loading 200,000 orders.")
        setup()
        warm()
        broken_ledger, _broken_tools = run_act(True)
        _emit(OUT / "report-broken.md", broken_ledger)
        act2_out = decisions.check(broken_ledger) == []

        act1_line = "Act 1 checked out." if act1_out else "Act 1 did not check out."
        act2_line = "Act 2 did not check out." if not act2_out else "Act 2 checked out."
        print(f"{act1_line} {act2_line}")
        code = 0 if act1_out and refused and len(commits) == 1 and not act2_out else 1
    finally:
        _drop()
    sys.exit(code)


if __name__ == "__main__":
    main()
