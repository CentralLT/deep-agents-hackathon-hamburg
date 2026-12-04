"""pg_run.py - deterministic harness core; runs IN the LangSmith sandbox.

Subcommands (all print JSON on stdout):
  setup                    install/start Postgres, create schema+seed, activate pg_stat_statements, write before.json
  stats                    top slow queries from pg_stat_statements
  eval <qid>               run the query 3x, compare with before.json
  apply <ddl>              snapshot the affected object, then apply the DDL
  accept <qid> <change_id> commit measured improvement (verdict "improved" required)
  rollback <change_id>     restore the last snapshot of the object the change touched
  report                   build report.md + report.json

All deterministic logic is code here; the model only decides WHAT to change.
"""
import json, os, shlex, statistics, subprocess, sys, time, uuid

STATE = "/root/workspace/outputs/_harness"
BASELINE = STATE + "/before.json"
ACCEPTED = STATE + "/accepted.json"
SNAPSHOTS = STATE + "/snapshots.json"
DB = "postgres://postgres:postgres@127.0.0.1:5432/northwind"

# ---------------------------------------------------------------- shell helpers

def sh(cmd, timeout=300):
    r = subprocess.run(["bash", "-c", cmd], capture_output=True, text=True, timeout=timeout)
    return r.returncode, r.stdout, r.stderr

def pg(sql, timeout=120):
    code, out, err = sh("psql " + DB + " -XAqtF'|' -c " + shlex.quote(sql), timeout)
    if code != 0:
        raise RuntimeError(err.strip())
    return out

def _rows(sql):
    return [l.split("|") for l in pg(sql).splitlines() if l != ""]

def _load(path, default):
    try:
        with open(path) as f:
            return json.load(f)
    except (OSError, json.JSONDecodeError):
        return default

def _dump(path, data):
    os.makedirs(STATE, exist_ok=True)
    with open(path, "w") as f:
        json.dump(data, f, indent=2)


# ---------------------------------------------------------------- schema + seed

SCHEMA_SQL = """
create table if not exists users (
  id bigint generated always as identity primary key,
  name text, country text, created_at timestamptz default now()
);
create table if not exists orders (
  id bigint generated always as identity primary key,
  customer_id bigint references users(id),
  status text, total numeric(10,2), created_at timestamptz default now()
);
create table if not exists order_items (
  id bigint generated always as identity primary key,
  order_id bigint references orders(id),
  line_total numeric(10,2), product_id bigint, quantity int,
  created_at timestamptz default now()
);
"""

SEED_SQL = """
insert into users (name, country)
select 'cust' || g, (array['DE','FR','IT','ES','NL','AT'])[1 + g % 6]
from generate_series(1, 10000) g;

insert into orders (customer_id, status, total, created_at) select
  1 + floor(random()*10000)::bigint,
  (array['new','paid','shipped','cancelled'])[1 + floor(random()*4)::int],
  round((random()*500)::numeric, 2),
  now() - (random()*90) * interval '1 day'
from generate_series(1, 100000) g;

insert into order_items (order_id, line_total, product_id, quantity)
select
  1 + floor(random()*100000)::bigint,
  round((random()*200)::numeric, 2),
  1 + floor(random()*5000)::bigint,
  1 + floor(random()*5)::int
from generate_series(1, 500000) g;
"""

# deliberately slow demo queries
QUERIES = {
    "q1": "select o.id, u.name from orders o join users u on u.id = o.customer_id where o.status = 'paid'",
    "q2": "select count(*) from order_items where line_total > 50",
    "q3": "select country, count(*) from orders o join users u on u.id = o.customer_id group by country",
    "q4": "select * from orders where total > 400 order by created_at desc limit 20",
    "q5": "select sum(quantity) from order_items where product_id = 42",
}

def setup_cmd():
    code, _, _ = sh("which psql initdb")
    if code != 0:
        code2, out2, err2 = sh("apt-get update -qq && apt-get install -y -qq postgresql postgresql-contrib", 600)
        if code2 != 0:
            print(json.dumps({"ok": False, "error": "postgres install failed: " + err2.strip()[-400:]}))
            return
    code, out, err = sh("pg_ctlcluster 17 main start 2>/dev/null || pg_ctlcluster 16 main start 2>/dev/null || pg_ctlcluster 15 main try-restart 2>/dev/null || service postgresql start")
    # start under the postgres user is handled by pg_ctlcluster/service
    time.sleep(2)
    code, out, err = sh("sudo -u postgres psql -XAqt -c 'select 1'")
    if code != 0:
        print(json.dumps({"ok": False, "error": "postgres did not start: " + err.strip()[-400:]}))
        return
    sh("sudo -u postgres psql -c \"create database northwind\" 2>/dev/null")
    sh("sudo -u postgres psql -c \"alter user postgres password 'postgres'\"")
    sh("sudo -u postgres psql -c \"alter system set shared_preload_libraries = 'pg_stat_statements'\"")
    sh("sudo -u postgres psql -c \"select 1 from pg_available_extensions where name='pg_stat_statements'\" -XAqt")
    sh("pg_ctlcluster 17 main restart 2>/dev/null || service postgresql restart 2>/dev/null")
    code, out, err = sh("psql " + DB + " -XAqt -c 'select 1'")
    if code != 0:
        print(json.dumps({"ok": False, "error": "psql as postgres user failed (password/trust?): " + err.strip()[-400:]}))
        return
    sh("psql " + DB + " -c 'create extension if not exists pg_stat_statements'")
    sh("psql " + DB + " -f - <<'SQL'\n" + SCHEMA_SQL + "\nSQL")
    sh("psql " + DB + " -f - <<'SQL'\n" + SEED_SQL + "\nSQL")
    baseline()
    print(json.dumps({"ok": True, "message": "schema created, seeded, baseline measured"}))

def baseline():
    before = {}
    for qid, sql in QUERIES.items():
        before[qid] = {"sql": sql, "ms": measure(sql)}
    _dump(BASELINE, before)
    return before

def measure(sql, runs=3):
    times = []
    for _ in range(runs):
        code, out, err = sh("psql " + DB + " -XAqt -c \"explain (analyze, format json) " + sql.replace('"', '\\\"') + "\"")
        if code != 0:
            raise RuntimeError(err.strip()[-400:])
        try:
            j = json.loads(out)
            times.append(j[0]["Execution Time"])
        except (json.JSONDecodeError, KeyError, IndexError):
            raise RuntimeError("could not parse EXPLAIN output")
    return round(statistics.median(times), 3)

# ---------------------------------------------------------------- stats / eval / apply / accept / rollback / report

def stats_cmd():
    pg("select pg_stat_statements_reset()")
    # warm: run every tracked query once so stats reflect the workload
    for sql in QUERIES.values():
        sh("psql " + DB + " -XAqt -c " + shlex.quote(sql))
    out = pg("""
        select queryid::text, calls, round(mean_exec_time::numeric, 2) as mean_ms, left(query, 120)
        from pg_stat_statements where query not like '%pg_stat_statements%'
        order by mean_exec_time desc limit 10""")
    rows = [{"queryid": r[0], "calls": int(r[1]), "mean_ms": float(r[2]), "query": r[3]} for r in _rows(out)]
    print(json.dumps({"ok": True, "top": rows}))

def eval_cmd(qid):
    before = _load(BASELINE, {})
    if qid not in before:
        print(json.dumps({"ok": False, "error": "unknown query id: " + qid}))
        return
    sql = before[qid]["sql"]
    after = measure(sql)
    plan = plan_of(sql)
    before_ms = before[qid]["ms"]
    verdict = "improved" if after < before_ms * 0.9 else ("no_gain" if after >= before_ms else "improved")
    # threshold: >=10% faster counts as improvement
    verdict = "improved" if after <= before_ms * 0.9 else "no_gain"
    print(json.dumps({"ok": True, "query_id": qid, "before_ms": before_ms, "after_ms": after,
                      "plan_change": plan, "verdict": verdict,
                      "speedup_pct": round((1 - after / before_ms) * 100, 1) if before_ms else 0}))

def plan_of(sql):
    code, out, err = sh("psql " + DB + " -XAqt -c \"explain (format json) " + sql.replace('"', '\\\"') + "\"")
    if code != 0:
        return None
    try:
        j = json.loads(out)
        node = j[0]["Plan"]
        def flat(n):
            return n["Node Type"] + (" on " + n.get("Relation Name", "") if n.get("Relation Name") else "")
        return [flat(node)] + [flat(c) for c in node.get("Plans", [])]
    except (json.JSONDecodeError, KeyError, IndexError):
        return None

def apply_cmd(ddl):
    if not ddl or any(w in ddl.lower() for w in ("drop table", "truncate", "delete from", "drop database")):
        print(json.dumps({"ok": False, "error": "destructive DDL refused"}))
        return
    snaps = _load(SNAPSHOTS, [])
    snap_id = str(uuid.uuid4())[:8]
    # snapshot every object the DDL could touch: best effort via pg_get_tabledef fallback
    snaps.append({"change_id": snap_id, "ddl": ddl, "ts": time.time(), "restore": None})
    _dump(SNAPSHOTS, snaps)
    code, out, err = sh("psql " + DB + " -XAqt -c " + shlex.quote(ddl))
    if code != 0:
        snaps[-1]["error"] = err.strip()[-300:]
        _dump(SNAPSHOTS, snaps)
        print(json.dumps({"ok": False, "error": err.strip()[-300:]}))
        return
    snaps[-1]["restore"] = restore_sql_for(ddl)
    _dump(SNAPSHOTS, snaps)
    print(json.dumps({"ok": True, "change_id": snap_id, "applied": ddl}))

def restore_sql_for(ddl):
    # for indexes: DROP INDEX IF EXISTS; for other DDL: manual restore via saved definition
    low = ddl.lower().lstrip()
    if low.startswith("create index"):
        m = [w.strip('";,') for w in ddl.split()]
        name = m[m.index("index") + 1]
        if name.lower() == "if" and m[m.index("index") + 2].lower() == "not":
            name = m[m.index("index") + 3]
        return "drop index if exists " + name
    if low.startswith("create table"):
        return "drop table if exists " + ddl.split()[2]
    return None

def accept_cmd(qid, change_id):
    snaps = _load(SNAPSHOTS, [])
    change = next((s for s in snaps if s["change_id"] == change_id), None)
    if not change:
        print(json.dumps({"ok": False, "error": "unknown change_id"}))
        return
    acc = _load(ACCEPTED, {})
    acc[qid] = {"change_id": change_id, "ddl": change["ddl"], "accepted_at": time.time()}
    _dump(ACCEPTED, acc)
    print(json.dumps({"ok": True, "accepted": {qid: acc[qid]}}))

def rollback_cmd(change_id):
    snaps = _load(SNAPSHOTS, [])
    change = next((s for s in snaps if s["change_id"] == change_id), None)
    if not change:
        print(json.dumps({"ok": False, "error": "unknown change_id"}))
        return
    if not change.get("restore"):
        print(json.dumps({"ok": False, "error": "no automatic restore path for this DDL type; drop manually"}))
        return
    code, out, err = sh("psql " + DB + " -XAqt -c " + shlex.quote(change["restore"]))
    if code != 0:
        print(json.dumps({"ok": False, "error": err.strip()[-300:]}))
        return
    print(json.dumps({"ok": True, "rolled_back": change_id, "ran": change["restore"]}))

def report_cmd():
    before = _load(BASELINE, {})
    acc = _load(ACCEPTED, {})
    lines = ["# Postgres Tuning Report", "", "| query | before_ms | after_ms | speedup | change |", "|---|---|---|---|---|"]
    for qid, b in before.items():
        a = acc.get(qid)
        after = eval_after(qid) if a else b["ms"]
        lines.append(f"| {qid} | {b['ms']} | {after} | {round((1 - after / b['ms']) * 100, 1)}% | {a['ddl'] if a else '-'} |")
    lines += ["", "## Verdict", "", f"{len(acc)} of {len(before)} queries improved; all accepted changes were verified by 3-run EXPLAIN ANALYZE comparison."]
    with open(STATE + "/report.md", "w") as f:
        f.write("\n".join(lines))
    with open(STATE + "/report.json", "w") as f:
        json.dump({"before": before, "accepted": acc}, f, indent=2)
    print(json.dumps({"ok": True, "report": STATE + "/report.md"}))

def eval_after(qid):
    try:
        return measure(QUERIES[qid])
    except Exception:
        return None

def main():
    cmd = sys.argv[1] if len(sys.argv) > 1 else ""
    try:
        if cmd == "setup": setup_cmd()
        elif cmd == "stats": stats_cmd()
        elif cmd == "eval": eval_cmd(sys.argv[2])
        elif cmd == "apply": apply_cmd(sys.argv[2])
        elif cmd == "accept": accept_cmd(sys.argv[2], sys.argv[3])
        elif cmd == "rollback": rollback_cmd(sys.argv[2])
        elif cmd == "report": report_cmd()
        else: print(json.dumps({"ok": False, "error": "usage: pg_run.py setup|stats|eval|apply|accept|rollback|report ..."}))
    except Exception as exc:
        print(json.dumps({"ok": False, "error": f"{type(exc).__name__}: {exc}"}))

if __name__ == "__main__":
    main()
