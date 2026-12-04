"""LangChain tools that give the agent its database: a thin text layer over db.py.

Building blocks
- Seven `@tool` functions: read the schema, read the workload, read sample rows, measure a query,
  try a change in a sandbox that always rolls back, keep one index, and list the decisions so far.
  Their docstrings are the agent's instructions.
- Every trial and commit is recorded in the agent's own state (`TuningState.decisions`, see
  decisions.py). Code triages each trial into a verdict; db_commit_index only commits an index that
  an `accept` trial covers, then re-measures the query.
- `EVAL_DISABLED=1` is the deliberately broken harness: every measured trial is accepted without
  triage and nothing is re-measured after a commit. verify_decisions.py catches it.
- Each tool returns compact text. A rejected or failed statement comes back as `ERROR: <message>`
  (not an exception), so the agent reads it and tries again.

Wire it into the agent (graph.py / agent.py):

    from db_tools import DB_TOOLS, TuningState
    create_deep_agent(..., tools=DB_TOOLS, state_schema=TuningState,
                      interrupt_on={"db_commit_index": True})   # a human approves every commit

Needs DATABASE_URL (starter/.env). The SQL safety checks live in db.py.
"""
from __future__ import annotations

import operator
import os
from functools import wraps
from typing import Annotated

import psycopg
from deepagents.graph import DeepAgentState
from langchain.tools import ToolRuntime, tool
from langchain_core.messages import ToolMessage
from langgraph.types import Command
from pglast.stream import RawStream

import db
import decisions
from decisions import Verdict, ms

EVAL_DISABLED = os.environ.get("EVAL_DISABLED") == "1"


class TuningState(DeepAgentState):
    decisions: Annotated[list[dict], operator.add]


def _canonical(sql: str) -> str:
    return RawStream()(db._guard(sql, "change"))


def _record(runtime: ToolRuntime, event: dict, text: str) -> Command:
    return Command(update={
        "decisions": [event],
        "messages": [ToolMessage(text, tool_call_id=runtime.tool_call_id)],
    })


def _text_or_error(fn):
    """Turn the failures the agent can fix into `ERROR: ...` text."""
    @wraps(fn)
    def wrapper(*args, **kwargs) -> str:
        try:
            return fn(*args, **kwargs)
        except (db.UnsafeSQL, db.TrialInconclusive, psycopg.Error) as exc:
            return f"ERROR: {str(exc).strip() or type(exc).__name__}"
    return wrapper


def _measurement(m: db.Measurement) -> str:
    return (
        f"median {ms(m.median_ms)} ms (min {ms(m.min_ms)}, max {ms(m.max_ms)}, {m.runs} runs), "
        f"cost {m.total_cost:.1f}, buffers hit {m.shared_hit} read {m.shared_read}\n{m.plan}"
    )


@tool
@_text_or_error
def db_schema() -> str:
    """List the database's tables with estimated row counts, columns and existing indexes.

    Call this first, and again after committing an index.
    """
    lines = []
    for t in db.schema():
        lines.append(f"{t.name} (~{t.rows} rows)")
        lines.append("  columns: " + ", ".join(t.columns))
        lines += [f"  index: {i}" for i in t.indexes] or ["  indexes: none"]
    return "\n".join(lines) or "no tables"


@tool
@_text_or_error
def db_slow_queries(limit: int = 10) -> str:
    """List the workload's most expensive statements from pg_stat_statements, by total time.

    The query text is normalized: literals appear as $1, $2. Replace them with concrete, realistic
    values (db_sample shows real ones) before passing a query to db_explain or db_trial.
    """
    lines = [
        f"{i}. total {q.total_ms:.1f} ms, {q.calls} calls, mean {ms(q.mean_ms)} ms, {q.rows} rows\n   {q.query}"
        for i, q in enumerate(db.slow_queries(limit), 1)
    ]
    return "\n".join(lines) or "no statements recorded yet"


@tool
@_text_or_error
def db_sample(query: str, limit: int = 20) -> str:
    """Show the first rows (default 20) of one plain SELECT, e.g. to find real values for $1 placeholders.

    Nothing is changed in the database.
    """
    columns, rows = db.sample(query, limit)
    lines = [" | ".join(columns)] + [" | ".join(str(v)[:80] for v in row) for row in rows]
    return "\n".join(lines) + f"\n({len(rows)} rows)"


@tool
@_text_or_error
def db_explain(query: str) -> str:
    """Measure one SELECT with EXPLAIN ANALYZE (1 warm-up run, then 5 measured) and show its plan.

    `query` must be a single plain SELECT with concrete values (no $1 placeholders). Nothing is
    changed in the database.
    """
    return _measurement(db.explain(query))


@tool
@_text_or_error
def db_trial(query: str, runtime: ToolRuntime, changes: list[str] = [], rewrite: str | None = None,
             others: list[str] | None = None) -> Command:
    """Try a change and compare it with the current state. Always rolls back: nothing sticks.

    Measures `query`, applies `changes` (non-unique `CREATE INDEX` statements), then measures
    `rewrite` if given, else `query` again. Pass every other workload SELECT, with concrete values,
    as `others`. Each is measured before the changes and again after them. The harness rejects a win
    that slows another query. With a rewrite it also checks that both return the same rows
    (same_results). `query`, `rewrite`, and each entry of `others` must be single plain SELECTs with
    concrete values (no $1 placeholders). The first line is the verdict, decided by the harness: only
    `accept` can be committed. Then both plans, then one line per other query. If the result says the
    trial is inconclusive, retry later. Use db_commit_index to keep an index that was accepted.
    """
    event = {"step": "trial", "call_id": runtime.tool_call_id, "kind": None, "query": query,
             "changes": list(changes), "rewrite": rewrite, "numbers": None}

    def invalid(why: str) -> Command:
        event.update(verdict=Verdict.INVALID.value, reason=why)
        return _record(runtime, event, f"{Verdict.INVALID.value}: {why}\nonly `accept` can be committed")

    k = decisions.kind(changes, rewrite)
    if k is None:
        return invalid("nothing to try: give changes or a rewrite")
    event["kind"] = k.value
    try:
        event["changes"] = [_canonical(c) for c in changes]
        t = db.trial(query, changes, rewrite, others=others or [])
    except (db.UnsafeSQL, db.TrialInconclusive, psycopg.Error) as exc:
        return invalid(str(exc).strip() or type(exc).__name__)
    n: decisions.Numbers = {
        "baseline_ms": t.baseline.median_ms, "baseline_min_ms": t.baseline.min_ms, "baseline_max_ms": t.baseline.max_ms,
        "candidate_ms": t.candidate.median_ms, "candidate_min_ms": t.candidate.min_ms,
        "candidate_max_ms": t.candidate.max_ms, "same_results": t.same_results, "result_rows": t.result_rows,
        "regressions": [{"query": o.query, "before_ms": o.before.median_ms, "before_min_ms": o.before.min_ms,
                         "before_max_ms": o.before.max_ms, "after_ms": o.after.median_ms,
                         "after_min_ms": o.after.min_ms, "after_max_ms": o.after.max_ms} for o in t.others],
    }
    verdict = Verdict.ACCEPT if EVAL_DISABLED else decisions.triage(n)
    why = "evaluation disabled" if EVAL_DISABLED else decisions.reason(verdict, n)
    event.update(numbers=n, verdict=verdict.value, reason=why)
    same = "n/a" if t.same_results is None else str(t.same_results).lower()
    head = f"{verdict.value}: {why}" + ("" if verdict == Verdict.ACCEPT else "\nonly `accept` can be committed")
    other_lines = "".join(
        f"\nother {ms(o.before.median_ms)} -> {ms(o.after.median_ms)} ms  {o.query}" for o in t.others)
    return _record(runtime, event, (
        f"{head}\n\nspeedup {t.speedup:.2f}x (baseline {ms(t.baseline.median_ms)} ms, candidate "
        f"{ms(t.candidate.median_ms)} ms, {t.baseline.runs} runs each), same_results: {same}\n\n"
        f"BASELINE {_measurement(t.baseline)}\n\nCANDIDATE {_measurement(t.candidate)}{other_lines}"))


@tool
@_text_or_error
def db_commit_index(statement: str, runtime: ToolRuntime) -> Command | str:
    """Apply one index to the real database. Permanent, and only allowed for an index that a db_trial accepted.

    `statement` must be one named, non-unique CREATE INDEX (no UNIQUE, no CONCURRENTLY), exactly as
    it was in the accepted trial, for example `CREATE INDEX orders_customer_idx ON public.orders
    (customer_id)`. The harness refuses anything else, then re-measures the query and reports
    whether the speedup held. Running it twice is safe.
    """
    canonical = _canonical(statement)
    trial = next((e for e in reversed(runtime.state.get("decisions", []))
                  if e["step"] == "trial" and e["verdict"] == Verdict.ACCEPT and canonical in e["changes"]), None)
    if trial is None:
        return ("ERROR: no accepted trial for this index. Run db_trial with this exact CREATE INDEX in "
                "`changes`; only a trial that ends in `accept` can be committed.")
    db.commit_index(statement)
    post_ms = None if EVAL_DISABLED else db.explain(trial["rewrite"] or trial["query"]).median_ms
    event = {"step": "commit", "call_id": runtime.tool_call_id, "trial": trial["call_id"],
             "statement": canonical, "post_ms": post_ms}
    if post_ms is None:
        return _record(runtime, event, f"committed: {canonical}\nnot re-measured after the commit")
    base = trial["numbers"]["baseline_ms"]
    held = base / max(post_ms, 1e-6) >= decisions.MIN_SPEEDUP
    return _record(runtime, event, (
        f"committed: {canonical}\npost-commit {ms(post_ms)} ms, {base / max(post_ms, 1e-6):.2f}x vs the trial "
        f"baseline {ms(base)} ms: {'held' if held else 'did not hold'}"))


@tool
def db_decisions(runtime: ToolRuntime) -> str:
    """List every trial and commit so far, sorted into categories, with the harness's verification.

    Read-only. Call it at the end and reply with its output verbatim.
    """
    return decisions.report(runtime.state.get("decisions", []))


DB_TOOLS = [db_schema, db_slow_queries, db_sample, db_explain, db_trial, db_commit_index, db_decisions]
