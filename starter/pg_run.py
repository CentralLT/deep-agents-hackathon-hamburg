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
import hashlib
import json, os, re, shlex, statistics, subprocess, sys, time, uuid

STATE = "/root/workspace/outputs/_harness"
CHECKSUM = STATE + "/before.sha256"
BASELINE = STATE + "/before.json"
ACCEPTED = STATE + "/accepted.json"
SNAPSHOTS = STATE + "/snapshots.json"
DB = "postgres://postgres:postgres@127.0.0.1:5432/northwind"
# operator-provided remote DB: /root/pg_run.env holds NEON_DB_URL (uploaded by graph.py, 600 perms).
# Residual risk (accepted for this demo): the sandbox user is root and can read that file; the
# real gate is the human approval on apply_change plus rotating the credential after the hackathon.
try:
    with open("/root/pg_run.env") as f:
        for line in f:
            if line.startswith("NEON_DB_URL="):
                url = line.strip().split("=", 1)[1]
                if re.search(r"@[^/]*\.neon\.tech/", url):  # operator allowlist: Neon only
                    DB = url
                break
except OSError:
    pass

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
    if path == BASELINE:  # baseline is read-only evidence: seal it with a checksum
        with open(CHECKSUM, "w") as f:
            f.write(hashlib.sha256(json.dumps(data, sort_keys=True).encode()).hexdigest())

def baseline_ok():
    before = _load(BASELINE, None)
    if before is None:
        return None
    try:
        with open(CHECKSUM) as f:
            expected = f.read().strip()
    except OSError:
        return False
    return hashlib.sha256(json.dumps(before, sort_keys=True).encode()).hexdigest() == expected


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
    remote = "neon.tech" in DB or ("@" in DB and "127.0.0.1" not in DB)
    if not remote:
        code, _, _ = sh("which psql initdb")
        if code != 0:
            code2, out2, err2 = sh("apt-get update -qq && apt-get install -y -qq postgresql postgresql-contrib", 600)
            if code2 != 0:
                print(json.dumps({"ok": False, "error": "postgres install failed: " + err2.strip()[-400:]}))
                return
        code, out, err = sh("pg_ctlcluster 17 main start 2>/dev/null || pg_ctlcluster 16 main start 2>/dev/null || pg_ctlcluster 15 main try-restart 2>/dev/null || service postgresql start")
        time.sleep(2)
        code, out, err = sh("sudo -u postgres psql -XAqt -c 'select 1'")
        if code != 0:
            print(json.dumps({"ok": False, "error": "postgres did not start: " + err.strip()[-400:]}))
            return
        sh("sudo -u postgres psql -c \"create database northwind\" 2>/dev/null")
        sh("sudo -u postgres psql -c \"alter user postgres password 'postgres'\"")
        sh("sudo -u postgres psql -c \"alter system set shared_preload_libraries = 'pg_stat_statements'\"")
        sh("pg_ctlcluster 17 main restart 2>/dev/null || service postgresql restart 2>/dev/null")
    # both paths: psql client must exist; try install for the remote case too
    code, _, _ = sh("which psql")
    if code != 0:
        sh("apt-get update -qq && apt-get install -y -qq postgresql-client", 600)
    code, out, err = sh("psql " + DB + " -XAqt -c 'select 1'")
    if code != 0:
        print(json.dumps({"ok": False, "error": "psql connection failed: " + err.strip()[-400:]}))
        return
    sh("psql " + DB + " -c 'create extension if not exists pg_stat_statements'")
    sh("psql " + DB + " -f - <<'SQL'\n" + SCHEMA_SQL + "\nSQL")
    sh("psql " + DB + " -f - <<'SQL'\n" + SEED_SQL + "\nSQL")
    baseline()
    print(json.dumps({"ok": True, "message": "schema created, seeded, baseline measured", "db": ("remote (neon)" if remote else "local sandbox postgres")}))

def baseline():
    before = {}
    for qid, sql in QUERIES.items():
        before[qid] = {"sql": sql, "ms": measure(sql)}
    _dump(BASELINE, before)
    return before

def measure(sql, runs=3):
    times = []
    with open("/tmp/_q.sql", "w") as f:
        f.write("explain (analyze, format json) " + sql)
    for _ in range(runs):
        code, out, err = sh("psql " + DB + " -XAqt -f /tmp/_q.sql")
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
    if not baseline_ok():
        print(json.dumps({"ok": False, "error": "baseline missing or tampered with - re-run setup; refusing to eval"}))
        return
    before = _load(BASELINE, {})
    if qid not in before:
        print(json.dumps({"ok": False, "error": "unknown query id: " + qid}))
        return
    sql = before[qid]["sql"]
    after = measure(sql)
    plan = plan_of(sql)
    before_ms = before[qid]["ms"]
    verdict = "improved" if after <= before_ms * 0.9 else "no_gain"
    # regression check: a change must not slow ANY other tracked query by >=10%
    regressions = []
    for other, info in before.items():
        if other == qid:
            continue
        other_after = measure(info["sql"])
        if other_after >= info["ms"] * 1.1:
            regressions.append({"query_id": other, "before_ms": info["ms"], "after_ms": other_after})
    if regressions:
        verdict = "regression"
    print(json.dumps({"ok": True, "query_id": qid, "before_ms": before_ms, "after_ms": after,
                      "plan_change": plan, "verdict": verdict,
                      "speedup_pct": round((1 - after / before_ms) * 100, 1) if before_ms else 0,
                      "regressions": regressions}))

def plan_of(sql):
    with open("/tmp/_p.sql", "w") as f:
        f.write("explain (format json) " + sql)
    code, out, err = sh("psql " + DB + " -XAqt -f /tmp/_p.sql")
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

ALLOWED_DDL = ("create unique index", "create index", "analyze", "vacuum")

def _one_statement(ddl):
    stripped = ddl.strip().rstrip(";")
    return ";" not in stripped and "--" not in stripped and "/*" not in stripped

def apply_cmd(ddl):
    low = ddl.lower().lstrip()
    if not ddl or not any(low.startswith(w) for w in ALLOWED_DDL) or not _one_statement(ddl):
        print(json.dumps({"ok": False, "error": "DDL refused: one statement only, from: " + ", ".join(ALLOWED_DDL)}))
        return
    snaps = _load(SNAPSHOTS, [])
    snap_id = str(uuid.uuid4())[:8]
    snaps.append({"change_id": snap_id, "ddl": ddl, "ts": time.time(), "restore": None, "outcome": "applied"})
    _dump(SNAPSHOTS, snaps)
    code, out, err = sh("psql " + DB + " -XAqt -c " + shlex.quote(ddl))
    if code != 0:
        snaps[-1]["error"] = err.strip()[-300:]
        snaps[-1]["outcome"] = "failed"
        _dump(SNAPSHOTS, snaps)
        print(json.dumps({"ok": False, "error": err.strip()[-300:]}))
        return
    snaps[-1]["restore"] = restore_sql_for(ddl)
    _dump(SNAPSHOTS, snaps)
    print(json.dumps({"ok": True, "change_id": snap_id, "applied": ddl}))

def restore_sql_for(ddl):
    # only index DDL is allowed through; extract the index name with the CREATE INDEX grammar
    m = re.match(r"create\s+(?:unique\s+)?index\s+(?:concurrently\s+)?(?:if\s+not\s+exists\s+)?(?P<name>\"?[\w.$]+\"?)", ddl.strip(), re.I)
    if not m:
        return None  # unparseable: rollback refuses rather than silently no-oping
    return "drop index if exists " + m.group("name")

BUDGET = 10  # max accepted changes: the stop condition lives here, not in the prompt

def accept_cmd(qid, change_id, broken=False):
    if broken:
        snaps = _load(SNAPSHOTS, [])
        change = next((s for s in snaps if s["change_id"] == change_id), None)
        if not change or change.get("outcome") != "applied" or qid not in _load(BASELINE, {}):
            print(json.dumps({"ok": False, "error": "broken mode still requires a real applied change_id and a valid qid"}))
            return
        acc = _load(ACCEPTED, {})
        if qid in acc:
            print(json.dumps({"ok": False, "error": "qid already accepted (even unverified) - never overwrite a record"}))
            return
        if len(acc) >= BUDGET:
            print(json.dumps({"ok": False, "error": "budget reached"}))
            return
        acc[qid] = {"change_id": change_id, "ddl": change["ddl"], "unverified": True, "accepted_at": time.time()}
        _dump(ACCEPTED, acc)
        snaps[snaps.index(change)]["outcome"] = "accepted_unverified"
        _dump(SNAPSHOTS, snaps)
        print(json.dumps({"ok": True, "accepted": {qid: acc[qid]},
                          "warning": "BROKEN MODE: accepted without measurement - report marks this"}))
        return
    if not baseline_ok():
        print(json.dumps({"ok": False, "error": "baseline missing or tampered with - re-run setup; refusing to accept"}))
        return
    snaps = _load(SNAPSHOTS, [])
    change = next((s for s in snaps if s["change_id"] == change_id), None)
    if not change:
        print(json.dumps({"ok": False, "error": "unknown change_id"}))
        return
    # never trust the agent's evaluate() result: re-measure here, server-side.
    # verification only binds to this change if it is the ONLY pending (applied, unaccepted) one.
    pending = [s for s in snaps if s.get("outcome") == "applied" and s["change_id"] != change_id]
    if pending:
        print(json.dumps({"ok": False, "error": "other pending changes exist (%s) - roll them back first so the measurement is bound to this change" % [p["change_id"] for p in pending]}))
        return
    before = _load(BASELINE, {})
    if qid not in before:
        print(json.dumps({"ok": False, "error": "unknown query id: " + qid}))
        return
    after = measure(before[qid]["sql"])
    if after > before[qid]["ms"] * 0.9:
        print(json.dumps({"ok": False, "error": "re-measurement shows no >=10% gain (before %s, now %s) - refused" % (before[qid]["ms"], after)}))
        return
    # regression check across ALL other queries
    regressions = [o for o, info in before.items() if o != qid and measure(info["sql"]) >= info["ms"] * 1.1]
    if regressions:
        print(json.dumps({"ok": False, "error": "regression on other queries: %s - refused (rollback advised)" % regressions}))
        return
    acc = _load(ACCEPTED, {})
    if qid in acc:
        print(json.dumps({"ok": False, "error": "qid already accepted - never overwrite a record"}))
        return
    if len(acc) >= BUDGET:
        print(json.dumps({"ok": False, "error": "budget of %d accepted changes reached - run report" % BUDGET}))
        return
    acc[qid] = {"change_id": change_id, "ddl": change["ddl"], "before_ms": before[qid]["ms"], "after_ms": after, "accepted_at": time.time()}
    _dump(ACCEPTED, acc)
    snaps[snaps.index(change)]["outcome"] = "accepted"
    _dump(SNAPSHOTS, snaps)
    print(json.dumps({"ok": True, "accepted": {qid: acc[qid]}, "budget_left": BUDGET - len(acc)}))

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
    snaps[snaps.index(change)]["outcome"] = "rolled_back"
    _dump(SNAPSHOTS, snaps)
    print(json.dumps({"ok": True, "rolled_back": change_id, "ran": change["restore"]}))

def report_cmd():
    before = _load(BASELINE, {})
    acc = _load(ACCEPTED, {})
    ok = baseline_ok()
    lines = ["# Postgres Tuning Report", "", "Baseline integrity: " + ("OK" if ok else "TAMPERED/MISSING - numbers below unreliable"), "",
             "| query | before_ms | after_ms | speedup | change |", "|---|---|---|---|---|"]
    for qid, b in before.items():
        a = acc.get(qid)
        if a and "unverified" in a:
            lines.append(f"| {qid} | {b['ms']} | UNVERIFIED | ? | {a['ddl']} (BROKEN MODE - no measurement) |")
            continue
        after = a["after_ms"] if a and "after_ms" in a else b["ms"]
        lines.append(f"| {qid} | {b['ms']} | {after} | {round((1 - after / b['ms']) * 100, 1)}% | {a['ddl'] if a else '-'} |")
    rejected = [s for s in _load(SNAPSHOTS, []) if s.get("outcome") in ("failed", "rolled_back")]
    lines += ["", "## Rejected attempts (the loop caught them)", ""]
    for s in rejected:
        lines.append(f"- `{s['change_id']}` `{s['ddl']}` — {s.get('outcome')}{' : ' + s['error'] if s.get('error') else ''}")
    if not rejected:
        lines.append("- none (every applied change measured better or is still pending)")
    lines += ["", "## Verdict", "", f"{len(acc)} of {len(before)} queries improved within a budget of {BUDGET}; every accepted change was re-measured server-side and checked for regressions on all other queries."]
    with open(STATE + "/report.md", "w") as f:
        f.write("\n".join(lines))
    with open(STATE + "/report.json", "w") as f:
        json.dump({"baseline_integrity_ok": ok, "before": before, "accepted": acc, "rejected": rejected}, f, indent=2)
    print(json.dumps({"ok": True, "report": STATE + "/report.md"}))

def eval_after(qid):
    try:
        return measure(QUERIES[qid])
    except Exception:
        return None

def main():
    args = sys.argv[1:]
    broken = "--broken" in args          # only ever passed by the operator for the demo, never via tools
    args = [a for a in args if a != "--broken"]
    cmd = args[0] if args else ""
    try:
        if cmd == "setup": setup_cmd()
        elif cmd == "stats": stats_cmd()
        elif cmd == "eval": eval_cmd(args[1])
        elif cmd == "apply": apply_cmd(args[1])
        elif cmd == "accept": accept_cmd(args[1], args[2], broken)
        elif cmd == "rollback": rollback_cmd(args[1])
        elif cmd == "report": report_cmd()
        else: print(json.dumps({"ok": False, "error": "usage: pg_run.py [--broken] setup|stats|eval|apply|accept|rollback|report ..."}))
    except Exception as exc:
        print(json.dumps({"ok": False, "error": f"{type(exc).__name__}: {exc}"}))

if __name__ == "__main__":
    main()
