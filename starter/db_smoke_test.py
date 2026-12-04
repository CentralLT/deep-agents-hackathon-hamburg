"""Check the database layer against your real DATABASE_URL.

    uv run python db_smoke_test.py

Builds a throwaway schema (sqlagent_smoke, ~200k rows), runs the checks, and drops it at the end
even when a check fails. Exit code 1 if anything failed.
"""
import os
import sys

import psycopg

import db
import db_tools
import decisions
from sandbox_setup import load_env

SCHEMA = "sqlagent_smoke"
ORDERS = f"{SCHEMA}.orders"
HELD = f"{SCHEMA}.held"
EVENTS = f"{SCHEMA}.events"
QUERY = f"SELECT id, status FROM {ORDERS} WHERE customer_id = 4242"
INDEX = f"CREATE INDEX smoke_customer_idx ON {ORDERS} (customer_id)"
TARGET = f"SELECT id FROM {EVENTS} WHERE created > now() - interval '1 hour'"
OTHER = f"SELECT id FROM {EVENTS} WHERE category = 'rare' ORDER BY created DESC LIMIT 5"
EVENTS_INDEX = f"CREATE INDEX smoke_events_created_idx ON {EVENTS} (created)"

failures = 0


def check(ok: bool, text: str) -> None:
    global failures
    failures += not ok
    print(("PASS " if ok else "FAIL ") + text)


def raises(exc: type, fn, *args, **kwargs) -> bool:
    try:
        fn(*args, **kwargs)
    except exc:
        return True
    except Exception as other:
        print(f"     unexpected {type(other).__name__}: {other}")
    return False


def index_names(table: str = "orders") -> list[str]:
    with db.connect() as conn:
        return [r[0] for r in conn.execute(
            "SELECT indexname FROM pg_indexes WHERE schemaname = %s AND tablename = %s", (SCHEMA, table))]


def trial_numbers(tr: db.Trial) -> decisions.Numbers:
    return {
        "baseline_ms": tr.baseline.median_ms, "baseline_min_ms": tr.baseline.min_ms, "baseline_max_ms": tr.baseline.max_ms,
        "candidate_ms": tr.candidate.median_ms, "candidate_min_ms": tr.candidate.min_ms,
        "candidate_max_ms": tr.candidate.max_ms, "same_results": tr.same_results, "result_rows": tr.result_rows,
        "regressions": [{"query": o.query, "before_ms": o.before.median_ms, "before_min_ms": o.before.min_ms,
                         "before_max_ms": o.before.max_ms, "after_ms": o.after.median_ms,
                         "after_min_ms": o.after.min_ms, "after_max_ms": o.after.max_ms} for o in tr.others],
    }


def table_exists() -> bool:
    with db.connect() as conn:
        return conn.execute("SELECT to_regclass(%s)", (ORDERS,)).fetchone()[0] is not None


def setup() -> None:
    with db.connect() as conn:
        conn.execute(f"DROP SCHEMA IF EXISTS {SCHEMA} CASCADE")
        conn.execute(f"CREATE SCHEMA {SCHEMA}")
        conn.execute(f"CREATE TABLE {ORDERS} (id serial PRIMARY KEY, customer_id int NOT NULL, status text, note text)")
        conn.execute(f"INSERT INTO {ORDERS} (customer_id, status) "
                     f"SELECT (random() * 50000)::int, 'open' FROM generate_series(1, 200000)")
        conn.execute(f"CREATE TABLE {HELD} (id int PRIMARY KEY, k int, pad text) WITH (fillfactor = 50)")
        conn.execute(f"INSERT INTO {HELD} SELECT g, g, 'x' FROM generate_series(1, 30000) g")
        conn.execute(f"CREATE TABLE {EVENTS} (id serial primary key, category text not null, "
                     f"created timestamptz not null, pad text)")
        conn.execute(f"INSERT INTO {EVENTS} (category, created, pad) "
                     f"SELECT 'common', now() - interval '1 second' * g, repeat('x', 40) FROM generate_series(1, 300000) g")
        conn.execute(f"INSERT INTO {EVENTS} (category, created, pad) "
                     f"SELECT 'rare', now() - interval '1 day' * g, repeat('x', 40) FROM generate_series(1, 3000) g")
        conn.commit()
        conn.autocommit = True
        conn.execute(f"ANALYZE {ORDERS}")
        conn.execute(f"ANALYZE {HELD}")
        conn.execute(f"ANALYZE {EVENTS}")


def run() -> None:
    t = next((t for t in db.schema() if t.name == ORDERS), None)
    check(t is not None and t.columns[:2] == ["id integer not null", "customer_id integer not null"]
          and 100_000 < t.rows < 300_000, f"1. schema() lists {ORDERS}: {t and t.columns}, ~{t and t.rows} rows")

    with db.connect() as conn:
        for _ in range(3):
            conn.execute(QUERY).fetchall()
    stats = db.slow_queries(50)
    hit = [s for s in stats if ORDERS in s.query and "customer_id = $1" in s.query]
    check(bool(hit) and hit[0].calls >= 3 and "$1" in hit[0].query,
          f"2. slow_queries() has the workload query: {hit[0].query if hit else None}")
    check(not any("EXPLAIN" in s.query.upper()[:10] or "pg_stat_statements" in s.query for s in stats),
          "2. slow_queries() hides EXPLAIN and pg_stat_statements noise")

    tr = db.trial(QUERY, changes=[INDEX])
    check("smoke_customer_idx" in tr.candidate.plan and f"on {ORDERS}" in tr.candidate.plan
          and tr.speedup > 1 and "Seq Scan" in tr.baseline.plan,
          f"3. trial uses the index, speedup {tr.speedup:.1f}x (baseline {tr.baseline.median_ms:.3f} ms, "
          f"candidate {tr.candidate.median_ms:.3f} ms)")
    check(index_names() == [f"orders_pkey"], f"3. index rolled back: {index_names()}")

    reg = db.trial(TARGET, changes=[EVENTS_INDEX], others=[OTHER])
    watched = reg.others[0]
    verdict = decisions.triage(trial_numbers(reg))
    check("smoke_events_created_idx" in reg.candidate.plan and reg.speedup > 1
          and watched.after.median_ms >= watched.before.median_ms * decisions.MIN_SPEEDUP
          and watched.after.min_ms > watched.before.max_ms
          and verdict == decisions.Verdict.REGRESSION,
          f"3. events index speeds the target {reg.speedup:.1f}x and slows the other "
          f"{watched.before.median_ms:.2f} ({watched.before.min_ms:.2f}-{watched.before.max_ms:.2f}) -> "
          f"{watched.after.median_ms:.2f} ({watched.after.min_ms:.2f}-{watched.after.max_ms:.2f}) ms, "
          f"verdict {verdict}")
    check(index_names("events") == ["events_pkey"], f"3. events index rolled back: {index_names('events')}")

    plain = db.trial(TARGET, changes=[EVENTS_INDEX])
    plain_verdict = decisions.triage(trial_numbers(plain))
    check(plain.speedup > 1 and "smoke_events_created_idx" in plain.candidate.plan
          and plain.others == () and plain_verdict != decisions.Verdict.REGRESSION,
          f"3. events trial with no others is not a regression: {plain.speedup:.1f}x, {plain_verdict}")
    check(index_names("events") == ["events_pkey"], f"3. events index rolled back again: {index_names('events')}")

    same = db.trial(QUERY, rewrite=f"SELECT id, status FROM {ORDERS} WHERE 4242 = customer_id")
    diff = db.trial(QUERY, rewrite=f"SELECT id, status FROM {ORDERS} WHERE customer_id = 4243")
    check(same.same_results is True and diff.same_results is False and tr.same_results is None,
          f"4. same_results: equivalent={same.same_results}, different={diff.same_results}, none={tr.same_results}")
    empty = db.trial(f"SELECT id FROM {ORDERS} WHERE customer_id = -1",
                     rewrite=f"SELECT id FROM {ORDERS} WHERE customer_id = -2")
    check(same.result_rows > 0 and empty.same_results is True and empty.result_rows == 0,
          f"4. result_rows: {same.result_rows} for a real match, {empty.result_rows} for two empty queries")

    bad = {
        "multi-statement": lambda: db.explain(f"SELECT 1; COMMIT; DROP TABLE {ORDERS}"),
        "unique index": lambda: db.trial(QUERY, changes=[f"CREATE UNIQUE INDEX u ON {ORDERS} (id)"]),
        "concurrent index": lambda: db.commit_index(f"CREATE INDEX CONCURRENTLY c ON {ORDERS} (id)"),
        "unnamed index": lambda: db.commit_index(f"CREATE INDEX ON {ORDERS} (customer_id)"),
        "non-select": lambda: db.trial(f"DROP TABLE {ORDERS}"),
        "non-select other": lambda: db.trial(TARGET, others=[f"DROP TABLE {EVENTS}"]),
        "select into": lambda: db.explain(f"SELECT * INTO {SCHEMA}.copy FROM {ORDERS}"),
        "non-index change": lambda: db.trial(QUERY, changes=[f"DROP TABLE {ORDERS}"]),
    }
    for name, fn in bad.items():
        check(raises(db.UnsafeSQL, fn), f"5. guard rejects {name}")
    check(table_exists(), "5. fixture table still exists")

    first, second = db.commit_index("CREATE INDEX smoke_commit_idx ON " + ORDERS + " (status)"), \
        db.commit_index("CREATE INDEX smoke_commit_idx ON " + ORDERS + " (status)")
    names = [n for n in index_names() if n == "smoke_commit_idx"]
    check(first == second and len(names) == 1, f"6. commit_index twice, one index: {first}")

    check(db.explain(QUERY).runs == 5, "explain() measures 5 runs")

    out = {
        "db_schema": db_tools.db_schema.invoke({}),
        "db_slow_queries": db_tools.db_slow_queries.invoke({"limit": 3}),
        "db_explain": db_tools.db_explain.invoke({"query": QUERY}),
        "db_sample": db_tools.db_sample.invoke({"query": f"SELECT customer_id, status FROM {ORDERS} "
                                                         "WHERE status LIKE '%pe%'", "limit": 3}),
    }
    check(all(isinstance(v, str) and v and not v.startswith("ERROR") for v in out.values()),
          "7. each read tool returns text (db_trial and db_commit_index need agent state: decisions_smoke_test.py)")
    check(out["db_sample"].startswith("customer_id | status") and out["db_sample"].endswith("(3 rows)"),
          f"7. db_sample shows rows (LIKE '%...%' works): {out['db_sample'].splitlines()[1]}")
    errors = [
        db_tools.db_explain.invoke({"query": "SELEC nonsense"}),
        db_tools.db_explain.invoke({"query": f"SELECT * FROM {SCHEMA}.missing"}),
    ]
    check(all(e.startswith("ERROR:") for e in errors), f"7. failures come back as ERROR text: {errors[0]!r}")
    check(len(db_tools.DB_TOOLS) == 7, "7. DB_TOOLS lists 7 tools")

    held_query = f"SELECT id FROM {HELD} WHERE k = 123"
    holder = psycopg.connect(os.environ["DATABASE_URL"])
    try:
        holder.execute("BEGIN ISOLATION LEVEL REPEATABLE READ")
        holder.execute(f"SELECT count(*) FROM {HELD}").fetchone()
        with db.connect() as conn:
            conn.execute(f"UPDATE {HELD} SET pad = 'y' WHERE id % 3 = 0")
            conn.commit()
        check(raises(db.TrialInconclusive, db.trial, held_query, changes=[f"CREATE INDEX held_k_idx ON {HELD} (k)"]),
              "8. trial raises TrialInconclusive when an old transaction hides the new index")
    finally:
        holder.close()


def main() -> None:
    global failures
    load_env()
    try:
        setup()
        run()
    except Exception as exc:
        failures += 1
        print(f"FAIL unexpected {type(exc).__name__}: {exc}")
    finally:
        with db.connect() as conn:
            conn.execute(f"DROP SCHEMA IF EXISTS {SCHEMA} CASCADE")
            conn.commit()
    print(f"\n{failures} failure(s)" if failures else "\nAll checks passed.")
    sys.exit(1 if failures else 0)


if __name__ == "__main__":
    main()
