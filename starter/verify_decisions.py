"""Verify a tuning run's decisions from its LangSmith trace, independent of the agent.

    uv run python verify_decisions.py <thread_id>       # the thread's latest root run
    uv run python verify_decisions.py --run <run_id>

Reads the decision ledger from the run's outputs["decisions"], prints the categorized report, then
recomputes every verdict from the raw numbers (decisions.check). Exit code 1 when a step does not
check out, for example a run of the deliberately broken harness (EVAL_DISABLED=1).

`decision_checks(outputs, reference_outputs)` has the LangSmith code-evaluator signature (see
score.py), so you can pass it to `langsmith.evaluate(...)` for the Prove it works track.
"""
from __future__ import annotations

import argparse
import os
import sys
import warnings

import decisions
from sandbox_setup import load_env
from score import find_run


def _gated(ledger: list[dict]) -> bool:
    earlier: dict[str, dict] = {}
    for e in ledger:
        if e["step"] == "trial":
            earlier[e["call_id"]] = e
        elif e["step"] == "commit":
            t = earlier.get(e["trial"])
            if (t is None or t["numbers"] is None or decisions.triage(t["numbers"]) != decisions.Verdict.ACCEPT
                    or e["statement"] not in t["changes"]):
                return False
    return True


def decision_checks(outputs: dict, reference_outputs: dict | None = None) -> list[dict]:
    ledger = outputs.get("decisions") or []
    return [
        {"key": "decisions_verified", "score": int(not decisions.check(ledger))},
        {"key": "commits_gated", "score": int(_gated(ledger))},
    ]


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("thread_id", nargs="?", help="the LangSmith thread ID of the run")
    parser.add_argument("--run", help="a LangSmith run ID instead of a thread ID")
    args = parser.parse_args()
    if not (args.thread_id or args.run):
        parser.error("give a thread_id or --run <run_id>")
    load_env()
    warnings.filterwarnings("ignore", message=r".*is deprecated")
    from langsmith import Client
    run_id = args.run or find_run(args.thread_id)
    if not run_id:
        sys.exit(f"No run with thread_id {args.thread_id} in project {os.environ.get('LANGSMITH_PROJECT', 'default')}: "
                 "pass --run <run_id> instead.")
    outputs = Client().read_run(run_id).outputs or {}
    ledger = outputs.get("decisions")
    if not ledger:
        sys.exit(f"Run {run_id} has no decisions in its outputs: did the agent run tuner.py (pg_tuner)?")
    print(decisions.report(ledger), "\n")
    for r in decision_checks(outputs):
        print(f"{'PASS' if r['score'] else 'FAIL'} {r['key']}")
    return 1 if decisions.check(ledger) else 0


if __name__ == "__main__":
    sys.exit(main())
