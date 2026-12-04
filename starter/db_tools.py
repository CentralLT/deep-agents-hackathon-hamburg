"""LangChain tools that give the agent its database: a thin text layer over db.py.

Building blocks
- Six `@tool` functions: read the schema, read the workload, read sample rows, measure a query,
  try a change in a sandbox that always rolls back, and keep one index. Their docstrings are the
  agent's instructions.
- Each tool returns compact text. A rejected or failed statement comes back as `ERROR: <message>`
  (not an exception), so the agent reads it and tries again.

Wire it into the agent (graph.py / agent.py). `interrupt_on` makes a human approve every commit:

    from db_tools import DB_TOOLS
    create_deep_agent(..., tools=DB_TOOLS, interrupt_on={"db_commit_index": True})

Needs DATABASE_URL (starter/.env). The SQL safety checks live in db.py.
"""
from __future__ import annotations

from functools import wraps

import psycopg
from langchain_core.tools import tool

import db


def _text_or_error(fn):
    """Turn the failures the agent can fix into `ERROR: ...` text."""
    @wraps(fn)
    def wrapper(*args, **kwargs) -> str:
        try:
            return fn(*args, **kwargs)
        except (db.UnsafeSQL, db.TrialInconclusive, psycopg.Error) as exc:
            return f"ERROR: {str(exc).strip() or type(exc).__name__}"
    return wrapper


def _ms(x: float) -> str:
    """Milliseconds with enough digits: an index lookup takes 0.006 ms, which .1f shows as 0.0."""
    return f"{x:.3f}" if x < 10 else f"{x:.1f}"


def _measurement(m: db.Measurement) -> str:
    return (
        f"median {_ms(m.median_ms)} ms (min {_ms(m.min_ms)}, max {_ms(m.max_ms)}, {m.runs} runs), "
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
        f"{i}. total {q.total_ms:.1f} ms, {q.calls} calls, mean {q.mean_ms:.2f} ms, {q.rows} rows\n   {q.query}"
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
def db_trial(query: str, changes: list[str] = [], rewrite: str | None = None) -> str:
    """Try a change and compare it with the current state. Always rolls back: nothing sticks.

    Measures `query`, applies `changes` (non-unique `CREATE INDEX` statements), then measures
    `rewrite` if given, else `query` again. With a rewrite it also checks that both return the same
    rows (same_results). `query` and `rewrite` must be single plain SELECTs with concrete values (no
    $1 placeholders). The first line is the verdict, then both plans. If the result says the trial
    is inconclusive, retry later. Use db_commit_index to keep an index that won.
    """
    t = db.trial(query, changes, rewrite)
    same = "n/a" if t.same_results is None else str(t.same_results).lower()
    if t.result_rows == 0:
        same += " (but both returned 0 rows, which proves nothing: use values that return rows)"
    return (
        f"speedup {t.speedup:.1f}x (baseline {_ms(t.baseline.median_ms)} ms, candidate "
        f"{_ms(t.candidate.median_ms)} ms, {t.baseline.runs} runs each), same_results: {same}\n\n"
        f"BASELINE {_measurement(t.baseline)}\n\nCANDIDATE {_measurement(t.candidate)}"
    )


@tool
@_text_or_error
def db_commit_index(statement: str) -> str:
    """Apply one index to the real database. Permanent, so only use it for an index that db_trial showed helps.

    `statement` must be one named, non-unique CREATE INDEX (no UNIQUE, no CONCURRENTLY), for
    example `CREATE INDEX orders_customer_idx ON public.orders (customer_id)`. Running it twice is
    safe. Nothing else can be committed.
    """
    return f"committed: {db.commit_index(statement)}"


DB_TOOLS = [db_schema, db_slow_queries, db_sample, db_explain, db_trial, db_commit_index]
