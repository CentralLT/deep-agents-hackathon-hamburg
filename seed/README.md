# pgopt demo seed

Deterministic PostgreSQL commerce dataset for query-optimisation demos: 12
tables, ~1.4M rows (100k orders), 16 labelled read-only queries and
`pg_stat_statements`-based measurement.

## Contents

| Path | Purpose |
|------|---------|
| `00_bootstrap.sql` | `pg_stat_statements`, `commerce` schema, 12 tables, 100k-order seed, indexes, `ANALYZE`. One transaction, additive only. |
| `10_verify.sql` | Read-only row counts, footprint, distributions and consistency checks. |
| `workload/q*.sql` | 16 individual workload queries, each runnable on its own. |
| `workload/replay.sql` | The same queries concatenated into one 199-statement replay. |
| `stats/workload_stats.sql` | Per-query calls and timings, sorted by cumulative execution time. |
| `stats/workload_totals.sql` | One-line workload totals for baseline comparisons. |

## Requirements

- PostgreSQL 15 or newer with `pg_stat_statements` available; the bootstrap
  creates the extension if it is missing.
- No other dependencies: plain SQL, no psql meta-commands, no bind parameters.

## Run

From the repository root, against an empty database:

```bash
psql "$DATABASE_URL" -X -v ON_ERROR_STOP=1 -f seed/00_bootstrap.sql
psql "$DATABASE_URL" -X -v ON_ERROR_STOP=1 -f seed/10_verify.sql
psql "$DATABASE_URL" -X -q -o /dev/null -v ON_ERROR_STOP=1 -f seed/workload/replay.sql
psql "$DATABASE_URL" -X -v ON_ERROR_STOP=1 -f seed/stats/workload_stats.sql
psql "$DATABASE_URL" -X -v ON_ERROR_STOP=1 -f seed/stats/workload_totals.sql
```

The SQL files are byte-for-byte copies from the pgopt source, so their header
comments still reference the original `sql/...` paths.

## Expected results

- Bootstrap succeeds on an empty database (~2-5 minutes, ~250-400 MB including
  indexes); re-running it on the same database fails with
  `commerce schema already exists; refusing to re-seed`.
- `10_verify.sql` reports 12 tables, `orders = 100000`, ~12k customers, ~4k
  products, ~221k order items, ~111k payment attempts, ~85k fulfillments, ~5.2k
  refunds, ~460k order events and ~390k inventory movements. The consistency
  block must be all zeroes.
- After the replay, `workload_stats.sql` returns 16 rows (one per query) with
  199 total calls; `workload_totals.sql` returns one row with 199 calls.
