-- pgopt - one-line totals for the demo workload (baseline vs. after a change)
--
-- Usage:
--   psql "$DATABASE_URL" -X -v ON_ERROR_STOP=1 -f sql/stats/workload_totals.sql

SELECT
    count(*) AS distinct_statements,
    sum(s.calls) AS calls,
    round(sum(s.total_exec_time)::numeric, 2) AS total_exec_ms,
    round(avg(s.mean_exec_time)::numeric, 3) AS avg_mean_exec_ms,
    sum(s.rows) AS rows_returned,
    sum(s.shared_blks_hit + s.shared_blks_read) AS shared_blocks
FROM pg_stat_statements s
WHERE s.query LIKE '%pgopt workload:%';
