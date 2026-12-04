-- pgopt - per-query totals for the demo workload
--
-- Usage:
--   psql "$DATABASE_URL" -X -v ON_ERROR_STOP=1 -f sql/stats/workload_stats.sql
--
-- Filter is the label comment carried by every workload query, so unrelated
-- activity (psql, migrations, monitoring) is excluded. One row per query per
-- database/user; sorted by cumulative execution time.

SELECT
    substring(s.query FROM 'pgopt workload: ([a-z0-9_]+)') AS label,
    s.queryid,
    s.calls,
    round(s.total_exec_time::numeric, 2) AS total_exec_ms,
    round(s.mean_exec_time::numeric, 3) AS mean_exec_ms,
    round(s.max_exec_time::numeric, 2) AS max_exec_ms,
    s.rows AS rows_returned,
    round(s.rows::numeric / nullif(s.calls, 0), 1) AS rows_per_call,
    s.shared_blks_hit + s.shared_blks_read AS shared_blocks,
    round((100.0 * s.total_exec_time / sum(s.total_exec_time) OVER ())::numeric, 1) AS pct_of_workload,
    left(regexp_replace(s.query, '\s+', ' ', 'g'), 120) AS query_preview
FROM pg_stat_statements s
WHERE s.query LIKE '%pgopt workload:%'
ORDER BY s.total_exec_time DESC;
