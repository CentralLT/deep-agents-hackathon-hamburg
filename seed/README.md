# Shop demo

A small shop database for the tuning agents. Six tables, a few thousand
rows, and six named statements in `shop.workload`. Each statement carries
a `shop workload: <name>` comment so `pg_stat_statements` can tell it from
other activity.

`shop.workload.weight` is how many times a measurement run executes that
statement. The log statement inserts 400 rows with fixed ids. A measurement
run rolls that insert back, so the next run sees the same rows.

## Contents

| Path | Purpose |
|------|---------|
| `00_bootstrap.sql` | `pg_stat_statements`, `shop` schema, tables, seed, `ANALYZE`. |
| `10_verify.sql` | Read-only counts and consistency checks. |
| `workload/q_*.sql` | One file per workload statement. |
| `workload/replay.sql` | Every statement once, then a rollback. |
| `stats/workload_stats.sql` | Per-statement calls and timings. |
| `stats/workload_totals.sql` | One-line totals. |

## Requirements

- PostgreSQL 15 or newer with `pg_stat_statements` available. The bootstrap
  creates the extension when it is missing.
- Plain SQL. No psql meta-commands and no bind parameters.

## Run

```bash
psql "$DATABASE_URL" -X -v ON_ERROR_STOP=1 -f seed/00_bootstrap.sql
psql "$DATABASE_URL" -X -v ON_ERROR_STOP=1 -f seed/10_verify.sql
psql "$DATABASE_URL" -X -q -o /dev/null -v ON_ERROR_STOP=1 -f seed/workload/replay.sql
psql "$DATABASE_URL" -X -v ON_ERROR_STOP=1 -f seed/stats/workload_stats.sql
```

## Expected results

- Bootstrap succeeds on a database that has no `shop` schema. Running it
  again fails with `shop schema already exists; refusing to re-seed`.
- `10_verify.sql` reports `commerce_schemas = 0`, `shop_schemas = 1`,
  `customers = 2000`, `orders = 5000`, `order_items = 8000`,
  `reviews = 2500`, `tickets = 3000`, `ticket_events = 2000`,
  `workload = 6`. The consistency line is all zeroes.
- After the replay, `ticket_events` is still 2000, because the replay
  rolls back. `workload_stats.sql` lists the six labels.
