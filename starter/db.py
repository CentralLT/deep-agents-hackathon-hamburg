"""The connection layer between the SQL agent and your Postgres (Neon) database.

Building blocks (plain functions, no state: every call opens its own connection)
- Read: `schema()` lists tables, columns and indexes. `slow_queries()` reads pg_stat_statements.
  `sample(query)` returns a few rows, e.g. to find real values for a query's $1 placeholders.
- Measure: `explain(query)` runs EXPLAIN ANALYZE (1 warm-up + N runs) and always rolls back.
- Try: `trial(query, changes, rewrite, others)` measures the target and each other query before
  and after a change, in ONE transaction that always rolls back, so nothing the agent tries ever sticks.
- Keep: `commit_index(statement)` applies one CREATE INDEX for real. The only write there is.
- Guard: every statement from the agent goes through `_guard` first. It parses the SQL with
  pglast and allows exactly one statement of an allowed kind (see ALLOWED). Without it,
  "SELECT 1; COMMIT; DROP TABLE x" would end the sandbox transaction and run the DROP for real.

Needs DATABASE_URL (set it in starter/.env). LangChain tools that wrap this: db_tools.py.
"""
from __future__ import annotations

import os
import statistics
from contextlib import contextmanager
from dataclasses import dataclass
from typing import Iterator

import pglast
import psycopg
from pglast import ast
from pglast.stream import RawStream

STATEMENT_TIMEOUT = "30s"   # applied with SET LOCAL to every measured run


class UnsafeSQL(ValueError):
    """The statement is not allowed. The message says what to send instead."""


class TrialInconclusive(RuntimeError):
    """The trial's measurement would be wrong, so no number is returned."""


class MissingExtension(psycopg.Error):
    """pg_stat_statements is not available in this database."""


# role -> the only statement kinds the agent may send in that role
ALLOWED: dict[str, tuple[type, ...]] = {
    "query": (ast.SelectStmt,),     # `query` and `rewrite`
    "change": (ast.IndexStmt,),     # `changes` and `commit_index`
}


@dataclass(frozen=True)
class Table:
    name: str            # schema-qualified, e.g. "public.orders"
    rows: int            # pg_class.reltuples estimate (clamp -1 to 0)
    columns: list[str]   # "name type" plus " not null" when applicable
    indexes: list[str]   # pg_indexes.indexdef


@dataclass(frozen=True)
class QueryStat:
    query: str           # pg_stat_statements text, normalized with $1 placeholders
    calls: int
    mean_ms: float
    total_ms: float
    rows: int


@dataclass(frozen=True)
class Measurement:
    median_ms: float     # median "Execution Time" over `runs` measured runs, after 1 unmeasured warm-up run
    min_ms: float
    max_ms: float
    runs: int
    total_cost: float    # planner "Total Cost" of the top plan node (median run)
    shared_hit: int      # buffers of the median run
    shared_read: int
    plan: str            # median run's plan as an indented text tree


@dataclass(frozen=True)
class Other:
    query: str           # another workload SELECT, measured on both sides of the change
    before: Measurement
    after: Measurement


@dataclass(frozen=True)
class Trial:
    baseline: Measurement
    candidate: Measurement
    same_results: bool | None   # None when there is no rewrite
    result_rows: int | None     # rows `query` returned in the same_results check; 0 proves nothing
    others: tuple[Other, ...] = ()

    @property
    def speedup(self) -> float:
        return self.baseline.median_ms / max(self.candidate.median_ms, 1e-6)


# ---- guard ----------------------------------------------------------------------------------

def _guard(sql: str, role: str) -> ast.Node:
    """Return the parsed statement, or raise UnsafeSQL telling the agent what is allowed."""
    try:
        stmts = pglast.parse_sql(sql)
    except pglast.parser.ParseError as exc:
        raise UnsafeSQL(f"not valid SQL: {exc}") from exc
    if len(stmts) != 1:
        raise UnsafeSQL(f"send exactly one statement, got {len(stmts)}")
    node = stmts[0].stmt
    allowed = ALLOWED[role]
    if not isinstance(node, allowed):
        names = " or ".join(t.__name__.removesuffix("Stmt").upper() for t in allowed)
        raise UnsafeSQL(f"only a plain {names} statement is allowed here, got {type(node).__name__}")
    if isinstance(node, ast.SelectStmt):
        if node.intoClause:
            raise UnsafeSQL("SELECT ... INTO creates a table; send a plain SELECT")
        for cte in (node.withClause.ctes if node.withClause else ()):
            if not isinstance(cte.ctequery, ast.SelectStmt):
                raise UnsafeSQL("data-modifying WITH is not allowed; send a plain SELECT")
    if isinstance(node, ast.IndexStmt):
        if node.unique:
            raise UnsafeSQL("UNIQUE indexes change semantics; send a non-unique CREATE INDEX")
        if node.concurrent:
            raise UnsafeSQL("CONCURRENTLY cannot run in a transaction; drop that keyword")
    return node


def _text(sql: str) -> str:
    """The guarded statement without its trailing semicolon, safe to embed in EXPLAIN or a subquery."""
    return sql.strip().rstrip(";")


# ---- connection -----------------------------------------------------------------------------

@contextmanager
def connect() -> Iterator[psycopg.Connection]:
    """A fresh connection per call. No pool: Neon's pooler is PgBouncer, and nothing is shared."""
    url = os.environ.get("DATABASE_URL")
    if not url:
        raise RuntimeError("DATABASE_URL is not set: put your Neon connection string in starter/.env")
    with psycopg.connect(url, prepare_threshold=None, application_name="sql-agent") as conn:
        yield conn


# ---- read -----------------------------------------------------------------------------------

def schema() -> list[Table]:
    """User tables (ordinary and partitioned) with columns and indexes."""
    tables_sql = r"""
        SELECT n.nspname, c.relname, greatest(c.reltuples, 0)::bigint,
               array_agg(a.attname || ' ' || format_type(a.atttypid, a.atttypmod)
                         || CASE WHEN a.attnotnull THEN ' not null' ELSE '' END ORDER BY a.attnum)
        FROM pg_class c
        JOIN pg_namespace n ON n.oid = c.relnamespace
        JOIN pg_attribute a ON a.attrelid = c.oid AND a.attnum > 0 AND NOT a.attisdropped
        WHERE c.relkind IN ('r', 'p')
          AND n.nspname NOT IN ('pg_catalog', 'information_schema')
          AND n.nspname NOT LIKE 'pg\_toast%' AND n.nspname NOT LIKE 'pg\_temp%'
        GROUP BY n.nspname, c.relname, c.reltuples
        ORDER BY n.nspname, c.relname"""
    indexes_sql = "SELECT schemaname, tablename, indexdef FROM pg_indexes ORDER BY indexname"
    with connect() as conn:
        tables = conn.execute(tables_sql).fetchall()
        indexes: dict[tuple[str, str], list[str]] = {}
        for sch, tab, definition in conn.execute(indexes_sql):
            indexes.setdefault((sch, tab), []).append(definition)
    return [Table(f"{sch}.{tab}", rows, cols, indexes.get((sch, tab), [])) for sch, tab, rows, cols in tables]


def slow_queries(limit: int = 10) -> list[QueryStat]:
    """The workload's heaviest statements by total execution time, minus our own noise.

    Only SELECT / WITH / INSERT / UPDATE / DELETE / MERGE statements count, so EXPLAIN,
    BEGIN/COMMIT/ROLLBACK, SET, DDL and catalog lookups (schema(), this query) never show up.
    """
    sql = r"""
        SELECT query, calls, mean_exec_time, total_exec_time, rows
        FROM pg_stat_statements
        WHERE dbid = (SELECT oid FROM pg_database WHERE datname = current_database())
          AND query ~* '^\s*(select|with|insert|update|delete|merge)\M'
          AND query !~* '\m(pg_catalog|information_schema|pg_stat_\w+|pg_class|pg_indexes|pg_namespace|pg_attribute|pg_database)\M'
        ORDER BY total_exec_time DESC
        LIMIT %s"""
    with connect() as conn:
        try:
            rows = conn.execute(sql, (limit,)).fetchall()
        except (psycopg.errors.UndefinedTable, psycopg.errors.ObjectNotInPrerequisiteState) as exc:
            raise MissingExtension(
                "pg_stat_statements is not available: run `CREATE EXTENSION pg_stat_statements` "
                "(it must also be in shared_preload_libraries; Neon has it by default)"
            ) from exc
    return [QueryStat(q, calls, mean, total, n) for q, calls, mean, total, n in rows]


# ---- measure --------------------------------------------------------------------------------

def _render(node: dict, depth: int = 0) -> list[str]:
    head = node["Node Type"]
    if "Index Name" in node:
        head += f" using {node['Index Name']}"
    if "Relation Name" in node:
        head += f" on {node['Schema']}.{node['Relation Name']}"
    head += f"  (actual rows={node.get('Actual Rows', 0)} x loops={node.get('Actual Loops', 1)}, time={node.get('Actual Total Time', 0)} ms)"
    pad = "  " * depth
    lines = [pad + head]
    for key in ("Index Cond", "Filter"):
        if key in node:
            lines.append(f"{pad}    {key}: {node[key]}")
    for child in node.get("Plans", []):
        lines += _render(child, depth + 1)
    return lines


def _measure(conn: psycopg.Connection, query: str, runs: int) -> Measurement:
    """1 warm-up + `runs` EXPLAIN ANALYZE runs inside the caller's transaction."""
    sql = f"EXPLAIN (ANALYZE, BUFFERS, VERBOSE, FORMAT JSON)\n{_text(query)}"  # VERBOSE: real schema names

    def one() -> dict:
        return conn.execute(sql).fetchone()[0][0]

    one()
    results = sorted((one() for _ in range(runs)), key=lambda r: r["Execution Time"])
    median = results[len(results) // 2]
    plan = median["Plan"]
    return Measurement(
        median_ms=statistics.median(r["Execution Time"] for r in results),
        min_ms=results[0]["Execution Time"],
        max_ms=results[-1]["Execution Time"],
        runs=runs,
        total_cost=plan["Total Cost"],
        shared_hit=plan.get("Shared Hit Blocks", 0),
        shared_read=plan.get("Shared Read Blocks", 0),
        plan="\n".join(_render(plan)),
    )


def _sandbox(conn: psycopg.Connection) -> None:
    conn.execute(f"SET LOCAL statement_timeout = '{STATEMENT_TIMEOUT}'")


def explain(query: str, runs: int = 5) -> Measurement:
    """Measure one SELECT. Always rolls back."""
    _guard(query, "query")
    with connect() as conn:
        try:
            _sandbox(conn)
            return _measure(conn, query, runs)
        finally:
            conn.rollback()


def sample(query: str, limit: int = 20) -> tuple[list[str], list[tuple]]:
    """Column names and the first `limit` rows of one SELECT. Always rolls back."""
    _guard(query, "query")
    with connect() as conn:
        try:
            _sandbox(conn)
            cur = conn.execute(f"SELECT * FROM (\n{_text(query)}\n) t LIMIT {int(limit)}")
            return [c.name for c in cur.description], cur.fetchall()
        finally:
            conn.rollback()


def _fingerprint(conn: psycopg.Connection, query: str) -> tuple:
    """Row count and an order-independent hash of the result set, computed server-side."""
    return conn.execute(
        f"SELECT count(*), md5(string_agg(md5(t::text), '' ORDER BY md5(t::text))) FROM (\n{_text(query)}\n) t"
    ).fetchone()


def _check_indexes_usable(conn: psycopg.Connection) -> None:
    """An index built in this transaction can be hidden from the planner (indcheckxmin)."""
    sql = """SELECT c.relname FROM pg_index i JOIN pg_class c ON c.oid = i.indexrelid
             WHERE i.indcheckxmin AND i.xmin = pg_current_xact_id()::xid"""
    names = [r[0] for r in conn.execute(sql)]
    if names:
        raise TrialInconclusive(
            f"index {', '.join(names)} cannot be used inside the trial transaction because rows changed "
            "while an older transaction was open, so the measurement would be wrong. "
            "Retry later, when no long-running transaction is open."
        )


def trial(query: str, changes: tuple[str, ...] | list[str] = (), rewrite: str | None = None, runs: int = 5,
          others: tuple[str, ...] | list[str] = ()) -> Trial:
    """Measure `query`, apply `changes` (CREATE INDEX statements), measure `rewrite or query`.

    One transaction that always rolls back. With a rewrite, also checks it returns the same rows.
    Each query in `others` is measured once before the changes and once after them.
    """
    _guard(query, "query")
    if rewrite is not None:
        _guard(rewrite, "query")
    for change in changes:
        _guard(change, "change")
    for other in others:
        _guard(other, "query")
    with connect() as conn:
        try:
            _sandbox(conn)
            baseline = _measure(conn, query, runs)
            befores = [_measure(conn, other, runs) for other in others]
            for change in changes:
                conn.execute(_text(change))
            if changes:
                _check_indexes_usable(conn)
            candidate = _measure(conn, rewrite or query, runs)
            afters = [_measure(conn, other, runs) for other in others]
            compared = tuple(Other(sql, before, after) for sql, before, after in zip(others, befores, afters, strict=True))
            if rewrite is None:
                return Trial(baseline, candidate, None, None, compared)
            original = _fingerprint(conn, query)
            return Trial(baseline, candidate, original == _fingerprint(conn, rewrite), original[0], compared)
        finally:
            conn.rollback()


# ---- keep -----------------------------------------------------------------------------------

def commit_index(statement: str) -> str:
    """Create one named, non-unique index for real (IF NOT EXISTS, so running it twice is fine).

    Returns the SQL that ran.
    """
    node = _guard(statement, "change")
    if not node.idxname:
        raise UnsafeSQL("give the index a name: CREATE INDEX <name> ON <table> (<columns>)")
    node.if_not_exists = True
    sql = RawStream()(node)
    with connect() as conn:
        conn.execute(sql)
        conn.commit()
    return sql
