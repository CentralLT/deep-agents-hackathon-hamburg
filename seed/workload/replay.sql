-- pgopt - commerce demo workload replay (plain SQL, no meta-commands)
--
-- 199 read-only statements across 16 labelled queries. Each
-- statement carries a label comment directly after SELECT, inside the
-- statement text, so pg_stat_statements keeps it (PostgreSQL 18 strips
-- comments that precede the statement) and the workload can be filtered
-- from unrelated activity.
--
-- Call profile for one replay pass:
--   q01_daily_revenue_90d                   24
--   q02_top_customers_ltv                   10
--   q03_order_search_email_status           30
--   q04_inventory_by_category               24
--   q05_low_stock_reorder                   20
--   q06_fulfillment_sla_by_carrier           6
--   q07_stuck_fulfillments                  12
--   q08_payment_failure_rate_daily          10
--   q09_payment_retry_churn                  8
--   q10_refund_exposure_by_tenant            4
--   q11_lifecycle_funnel_30d                16
--   q12_campaign_attribution                 8
--   q13_cross_category_buyers                6
--   q14_inventory_movement_flow             10
--   q15_warehouse_backlog                    8
--   q16_repeat_customer_rate                 3
--   TOTAL                                  199
--
-- Usage (psql):
--   psql "$DATABASE_URL" -X -q -o /dev/null -v ON_ERROR_STOP=1 \
--        -f sql/workload/replay.sql
--
-- Usage (libpq / Neon HTTP): send this file as one multi-statement
-- simple-query batch. No meta-commands and no bind parameters, so a
-- plain PQexec / HTTP query call works; output rows can be discarded.
--
-- Generated from sql/workload/q*.sql: keep the per-query files canonical
-- and regenerate this file after editing them.

SELECT /* pgopt workload: q01_daily_revenue_90d */
    date_trunc('day', o.placed_at)::date AS revenue_day,
    count(*) AS order_count,
    sum(o.total_cents) AS gross_cents,
    sum(o.total_cents) FILTER (WHERE o.status = 'refunded') AS refunded_cents
FROM commerce.orders o
JOIN commerce.tenants t ON t.id = o.tenant_id
WHERE t.slug = 'kite-cove-04'
  AND o.placed_at >= now() - interval '90 days'
  AND o.status <> 'cancelled'
GROUP BY 1
ORDER BY 1 DESC
LIMIT 92;

SELECT /* pgopt workload: q01_daily_revenue_90d */
    date_trunc('day', o.placed_at)::date AS revenue_day,
    count(*) AS order_count,
    sum(o.total_cents) AS gross_cents,
    sum(o.total_cents) FILTER (WHERE o.status = 'refunded') AS refunded_cents
FROM commerce.orders o
JOIN commerce.tenants t ON t.id = o.tenant_id
WHERE t.slug = 'kite-cove-04'
  AND o.placed_at >= now() - interval '90 days'
  AND o.status <> 'cancelled'
GROUP BY 1
ORDER BY 1 DESC
LIMIT 92;

SELECT /* pgopt workload: q01_daily_revenue_90d */
    date_trunc('day', o.placed_at)::date AS revenue_day,
    count(*) AS order_count,
    sum(o.total_cents) AS gross_cents,
    sum(o.total_cents) FILTER (WHERE o.status = 'refunded') AS refunded_cents
FROM commerce.orders o
JOIN commerce.tenants t ON t.id = o.tenant_id
WHERE t.slug = 'kite-cove-04'
  AND o.placed_at >= now() - interval '90 days'
  AND o.status <> 'cancelled'
GROUP BY 1
ORDER BY 1 DESC
LIMIT 92;

SELECT /* pgopt workload: q01_daily_revenue_90d */
    date_trunc('day', o.placed_at)::date AS revenue_day,
    count(*) AS order_count,
    sum(o.total_cents) AS gross_cents,
    sum(o.total_cents) FILTER (WHERE o.status = 'refunded') AS refunded_cents
FROM commerce.orders o
JOIN commerce.tenants t ON t.id = o.tenant_id
WHERE t.slug = 'kite-cove-04'
  AND o.placed_at >= now() - interval '90 days'
  AND o.status <> 'cancelled'
GROUP BY 1
ORDER BY 1 DESC
LIMIT 92;

SELECT /* pgopt workload: q01_daily_revenue_90d */
    date_trunc('day', o.placed_at)::date AS revenue_day,
    count(*) AS order_count,
    sum(o.total_cents) AS gross_cents,
    sum(o.total_cents) FILTER (WHERE o.status = 'refunded') AS refunded_cents
FROM commerce.orders o
JOIN commerce.tenants t ON t.id = o.tenant_id
WHERE t.slug = 'kite-cove-04'
  AND o.placed_at >= now() - interval '90 days'
  AND o.status <> 'cancelled'
GROUP BY 1
ORDER BY 1 DESC
LIMIT 92;

SELECT /* pgopt workload: q01_daily_revenue_90d */
    date_trunc('day', o.placed_at)::date AS revenue_day,
    count(*) AS order_count,
    sum(o.total_cents) AS gross_cents,
    sum(o.total_cents) FILTER (WHERE o.status = 'refunded') AS refunded_cents
FROM commerce.orders o
JOIN commerce.tenants t ON t.id = o.tenant_id
WHERE t.slug = 'kite-cove-04'
  AND o.placed_at >= now() - interval '90 days'
  AND o.status <> 'cancelled'
GROUP BY 1
ORDER BY 1 DESC
LIMIT 92;

SELECT /* pgopt workload: q01_daily_revenue_90d */
    date_trunc('day', o.placed_at)::date AS revenue_day,
    count(*) AS order_count,
    sum(o.total_cents) AS gross_cents,
    sum(o.total_cents) FILTER (WHERE o.status = 'refunded') AS refunded_cents
FROM commerce.orders o
JOIN commerce.tenants t ON t.id = o.tenant_id
WHERE t.slug = 'kite-cove-04'
  AND o.placed_at >= now() - interval '90 days'
  AND o.status <> 'cancelled'
GROUP BY 1
ORDER BY 1 DESC
LIMIT 92;

SELECT /* pgopt workload: q01_daily_revenue_90d */
    date_trunc('day', o.placed_at)::date AS revenue_day,
    count(*) AS order_count,
    sum(o.total_cents) AS gross_cents,
    sum(o.total_cents) FILTER (WHERE o.status = 'refunded') AS refunded_cents
FROM commerce.orders o
JOIN commerce.tenants t ON t.id = o.tenant_id
WHERE t.slug = 'kite-cove-04'
  AND o.placed_at >= now() - interval '90 days'
  AND o.status <> 'cancelled'
GROUP BY 1
ORDER BY 1 DESC
LIMIT 92;

SELECT /* pgopt workload: q01_daily_revenue_90d */
    date_trunc('day', o.placed_at)::date AS revenue_day,
    count(*) AS order_count,
    sum(o.total_cents) AS gross_cents,
    sum(o.total_cents) FILTER (WHERE o.status = 'refunded') AS refunded_cents
FROM commerce.orders o
JOIN commerce.tenants t ON t.id = o.tenant_id
WHERE t.slug = 'kite-cove-04'
  AND o.placed_at >= now() - interval '90 days'
  AND o.status <> 'cancelled'
GROUP BY 1
ORDER BY 1 DESC
LIMIT 92;

SELECT /* pgopt workload: q01_daily_revenue_90d */
    date_trunc('day', o.placed_at)::date AS revenue_day,
    count(*) AS order_count,
    sum(o.total_cents) AS gross_cents,
    sum(o.total_cents) FILTER (WHERE o.status = 'refunded') AS refunded_cents
FROM commerce.orders o
JOIN commerce.tenants t ON t.id = o.tenant_id
WHERE t.slug = 'kite-cove-04'
  AND o.placed_at >= now() - interval '90 days'
  AND o.status <> 'cancelled'
GROUP BY 1
ORDER BY 1 DESC
LIMIT 92;

SELECT /* pgopt workload: q01_daily_revenue_90d */
    date_trunc('day', o.placed_at)::date AS revenue_day,
    count(*) AS order_count,
    sum(o.total_cents) AS gross_cents,
    sum(o.total_cents) FILTER (WHERE o.status = 'refunded') AS refunded_cents
FROM commerce.orders o
JOIN commerce.tenants t ON t.id = o.tenant_id
WHERE t.slug = 'kite-cove-04'
  AND o.placed_at >= now() - interval '90 days'
  AND o.status <> 'cancelled'
GROUP BY 1
ORDER BY 1 DESC
LIMIT 92;

SELECT /* pgopt workload: q01_daily_revenue_90d */
    date_trunc('day', o.placed_at)::date AS revenue_day,
    count(*) AS order_count,
    sum(o.total_cents) AS gross_cents,
    sum(o.total_cents) FILTER (WHERE o.status = 'refunded') AS refunded_cents
FROM commerce.orders o
JOIN commerce.tenants t ON t.id = o.tenant_id
WHERE t.slug = 'kite-cove-04'
  AND o.placed_at >= now() - interval '90 days'
  AND o.status <> 'cancelled'
GROUP BY 1
ORDER BY 1 DESC
LIMIT 92;

SELECT /* pgopt workload: q01_daily_revenue_90d */
    date_trunc('day', o.placed_at)::date AS revenue_day,
    count(*) AS order_count,
    sum(o.total_cents) AS gross_cents,
    sum(o.total_cents) FILTER (WHERE o.status = 'refunded') AS refunded_cents
FROM commerce.orders o
JOIN commerce.tenants t ON t.id = o.tenant_id
WHERE t.slug = 'kite-cove-04'
  AND o.placed_at >= now() - interval '90 days'
  AND o.status <> 'cancelled'
GROUP BY 1
ORDER BY 1 DESC
LIMIT 92;

SELECT /* pgopt workload: q01_daily_revenue_90d */
    date_trunc('day', o.placed_at)::date AS revenue_day,
    count(*) AS order_count,
    sum(o.total_cents) AS gross_cents,
    sum(o.total_cents) FILTER (WHERE o.status = 'refunded') AS refunded_cents
FROM commerce.orders o
JOIN commerce.tenants t ON t.id = o.tenant_id
WHERE t.slug = 'kite-cove-04'
  AND o.placed_at >= now() - interval '90 days'
  AND o.status <> 'cancelled'
GROUP BY 1
ORDER BY 1 DESC
LIMIT 92;

SELECT /* pgopt workload: q01_daily_revenue_90d */
    date_trunc('day', o.placed_at)::date AS revenue_day,
    count(*) AS order_count,
    sum(o.total_cents) AS gross_cents,
    sum(o.total_cents) FILTER (WHERE o.status = 'refunded') AS refunded_cents
FROM commerce.orders o
JOIN commerce.tenants t ON t.id = o.tenant_id
WHERE t.slug = 'kite-cove-04'
  AND o.placed_at >= now() - interval '90 days'
  AND o.status <> 'cancelled'
GROUP BY 1
ORDER BY 1 DESC
LIMIT 92;

SELECT /* pgopt workload: q01_daily_revenue_90d */
    date_trunc('day', o.placed_at)::date AS revenue_day,
    count(*) AS order_count,
    sum(o.total_cents) AS gross_cents,
    sum(o.total_cents) FILTER (WHERE o.status = 'refunded') AS refunded_cents
FROM commerce.orders o
JOIN commerce.tenants t ON t.id = o.tenant_id
WHERE t.slug = 'kite-cove-04'
  AND o.placed_at >= now() - interval '90 days'
  AND o.status <> 'cancelled'
GROUP BY 1
ORDER BY 1 DESC
LIMIT 92;

SELECT /* pgopt workload: q01_daily_revenue_90d */
    date_trunc('day', o.placed_at)::date AS revenue_day,
    count(*) AS order_count,
    sum(o.total_cents) AS gross_cents,
    sum(o.total_cents) FILTER (WHERE o.status = 'refunded') AS refunded_cents
FROM commerce.orders o
JOIN commerce.tenants t ON t.id = o.tenant_id
WHERE t.slug = 'kite-cove-04'
  AND o.placed_at >= now() - interval '90 days'
  AND o.status <> 'cancelled'
GROUP BY 1
ORDER BY 1 DESC
LIMIT 92;

SELECT /* pgopt workload: q01_daily_revenue_90d */
    date_trunc('day', o.placed_at)::date AS revenue_day,
    count(*) AS order_count,
    sum(o.total_cents) AS gross_cents,
    sum(o.total_cents) FILTER (WHERE o.status = 'refunded') AS refunded_cents
FROM commerce.orders o
JOIN commerce.tenants t ON t.id = o.tenant_id
WHERE t.slug = 'kite-cove-04'
  AND o.placed_at >= now() - interval '90 days'
  AND o.status <> 'cancelled'
GROUP BY 1
ORDER BY 1 DESC
LIMIT 92;

SELECT /* pgopt workload: q01_daily_revenue_90d */
    date_trunc('day', o.placed_at)::date AS revenue_day,
    count(*) AS order_count,
    sum(o.total_cents) AS gross_cents,
    sum(o.total_cents) FILTER (WHERE o.status = 'refunded') AS refunded_cents
FROM commerce.orders o
JOIN commerce.tenants t ON t.id = o.tenant_id
WHERE t.slug = 'kite-cove-04'
  AND o.placed_at >= now() - interval '90 days'
  AND o.status <> 'cancelled'
GROUP BY 1
ORDER BY 1 DESC
LIMIT 92;

SELECT /* pgopt workload: q01_daily_revenue_90d */
    date_trunc('day', o.placed_at)::date AS revenue_day,
    count(*) AS order_count,
    sum(o.total_cents) AS gross_cents,
    sum(o.total_cents) FILTER (WHERE o.status = 'refunded') AS refunded_cents
FROM commerce.orders o
JOIN commerce.tenants t ON t.id = o.tenant_id
WHERE t.slug = 'kite-cove-04'
  AND o.placed_at >= now() - interval '90 days'
  AND o.status <> 'cancelled'
GROUP BY 1
ORDER BY 1 DESC
LIMIT 92;

SELECT /* pgopt workload: q01_daily_revenue_90d */
    date_trunc('day', o.placed_at)::date AS revenue_day,
    count(*) AS order_count,
    sum(o.total_cents) AS gross_cents,
    sum(o.total_cents) FILTER (WHERE o.status = 'refunded') AS refunded_cents
FROM commerce.orders o
JOIN commerce.tenants t ON t.id = o.tenant_id
WHERE t.slug = 'kite-cove-04'
  AND o.placed_at >= now() - interval '90 days'
  AND o.status <> 'cancelled'
GROUP BY 1
ORDER BY 1 DESC
LIMIT 92;

SELECT /* pgopt workload: q01_daily_revenue_90d */
    date_trunc('day', o.placed_at)::date AS revenue_day,
    count(*) AS order_count,
    sum(o.total_cents) AS gross_cents,
    sum(o.total_cents) FILTER (WHERE o.status = 'refunded') AS refunded_cents
FROM commerce.orders o
JOIN commerce.tenants t ON t.id = o.tenant_id
WHERE t.slug = 'kite-cove-04'
  AND o.placed_at >= now() - interval '90 days'
  AND o.status <> 'cancelled'
GROUP BY 1
ORDER BY 1 DESC
LIMIT 92;

SELECT /* pgopt workload: q01_daily_revenue_90d */
    date_trunc('day', o.placed_at)::date AS revenue_day,
    count(*) AS order_count,
    sum(o.total_cents) AS gross_cents,
    sum(o.total_cents) FILTER (WHERE o.status = 'refunded') AS refunded_cents
FROM commerce.orders o
JOIN commerce.tenants t ON t.id = o.tenant_id
WHERE t.slug = 'kite-cove-04'
  AND o.placed_at >= now() - interval '90 days'
  AND o.status <> 'cancelled'
GROUP BY 1
ORDER BY 1 DESC
LIMIT 92;

SELECT /* pgopt workload: q01_daily_revenue_90d */
    date_trunc('day', o.placed_at)::date AS revenue_day,
    count(*) AS order_count,
    sum(o.total_cents) AS gross_cents,
    sum(o.total_cents) FILTER (WHERE o.status = 'refunded') AS refunded_cents
FROM commerce.orders o
JOIN commerce.tenants t ON t.id = o.tenant_id
WHERE t.slug = 'kite-cove-04'
  AND o.placed_at >= now() - interval '90 days'
  AND o.status <> 'cancelled'
GROUP BY 1
ORDER BY 1 DESC
LIMIT 92;

SELECT /* pgopt workload: q02_top_customers_ltv */
    c.id AS customer_id,
    c.email,
    c.country,
    count(*) AS order_count,
    sum(o.total_cents) AS lifetime_cents,
    round(avg(o.total_cents)) AS avg_order_cents,
    max(o.placed_at) AS last_order_at
FROM commerce.customers c
JOIN commerce.tenants t ON t.id = c.tenant_id
JOIN commerce.orders o ON o.customer_id = c.id
WHERE t.slug = 'lumen-home-01'
  AND o.status IN ('paid', 'processing', 'shipped', 'delivered', 'refunded')
GROUP BY c.id, c.email, c.country
ORDER BY lifetime_cents DESC
LIMIT 25;

SELECT /* pgopt workload: q02_top_customers_ltv */
    c.id AS customer_id,
    c.email,
    c.country,
    count(*) AS order_count,
    sum(o.total_cents) AS lifetime_cents,
    round(avg(o.total_cents)) AS avg_order_cents,
    max(o.placed_at) AS last_order_at
FROM commerce.customers c
JOIN commerce.tenants t ON t.id = c.tenant_id
JOIN commerce.orders o ON o.customer_id = c.id
WHERE t.slug = 'lumen-home-01'
  AND o.status IN ('paid', 'processing', 'shipped', 'delivered', 'refunded')
GROUP BY c.id, c.email, c.country
ORDER BY lifetime_cents DESC
LIMIT 25;

SELECT /* pgopt workload: q02_top_customers_ltv */
    c.id AS customer_id,
    c.email,
    c.country,
    count(*) AS order_count,
    sum(o.total_cents) AS lifetime_cents,
    round(avg(o.total_cents)) AS avg_order_cents,
    max(o.placed_at) AS last_order_at
FROM commerce.customers c
JOIN commerce.tenants t ON t.id = c.tenant_id
JOIN commerce.orders o ON o.customer_id = c.id
WHERE t.slug = 'lumen-home-01'
  AND o.status IN ('paid', 'processing', 'shipped', 'delivered', 'refunded')
GROUP BY c.id, c.email, c.country
ORDER BY lifetime_cents DESC
LIMIT 25;

SELECT /* pgopt workload: q02_top_customers_ltv */
    c.id AS customer_id,
    c.email,
    c.country,
    count(*) AS order_count,
    sum(o.total_cents) AS lifetime_cents,
    round(avg(o.total_cents)) AS avg_order_cents,
    max(o.placed_at) AS last_order_at
FROM commerce.customers c
JOIN commerce.tenants t ON t.id = c.tenant_id
JOIN commerce.orders o ON o.customer_id = c.id
WHERE t.slug = 'lumen-home-01'
  AND o.status IN ('paid', 'processing', 'shipped', 'delivered', 'refunded')
GROUP BY c.id, c.email, c.country
ORDER BY lifetime_cents DESC
LIMIT 25;

SELECT /* pgopt workload: q02_top_customers_ltv */
    c.id AS customer_id,
    c.email,
    c.country,
    count(*) AS order_count,
    sum(o.total_cents) AS lifetime_cents,
    round(avg(o.total_cents)) AS avg_order_cents,
    max(o.placed_at) AS last_order_at
FROM commerce.customers c
JOIN commerce.tenants t ON t.id = c.tenant_id
JOIN commerce.orders o ON o.customer_id = c.id
WHERE t.slug = 'lumen-home-01'
  AND o.status IN ('paid', 'processing', 'shipped', 'delivered', 'refunded')
GROUP BY c.id, c.email, c.country
ORDER BY lifetime_cents DESC
LIMIT 25;

SELECT /* pgopt workload: q02_top_customers_ltv */
    c.id AS customer_id,
    c.email,
    c.country,
    count(*) AS order_count,
    sum(o.total_cents) AS lifetime_cents,
    round(avg(o.total_cents)) AS avg_order_cents,
    max(o.placed_at) AS last_order_at
FROM commerce.customers c
JOIN commerce.tenants t ON t.id = c.tenant_id
JOIN commerce.orders o ON o.customer_id = c.id
WHERE t.slug = 'lumen-home-01'
  AND o.status IN ('paid', 'processing', 'shipped', 'delivered', 'refunded')
GROUP BY c.id, c.email, c.country
ORDER BY lifetime_cents DESC
LIMIT 25;

SELECT /* pgopt workload: q02_top_customers_ltv */
    c.id AS customer_id,
    c.email,
    c.country,
    count(*) AS order_count,
    sum(o.total_cents) AS lifetime_cents,
    round(avg(o.total_cents)) AS avg_order_cents,
    max(o.placed_at) AS last_order_at
FROM commerce.customers c
JOIN commerce.tenants t ON t.id = c.tenant_id
JOIN commerce.orders o ON o.customer_id = c.id
WHERE t.slug = 'lumen-home-01'
  AND o.status IN ('paid', 'processing', 'shipped', 'delivered', 'refunded')
GROUP BY c.id, c.email, c.country
ORDER BY lifetime_cents DESC
LIMIT 25;

SELECT /* pgopt workload: q02_top_customers_ltv */
    c.id AS customer_id,
    c.email,
    c.country,
    count(*) AS order_count,
    sum(o.total_cents) AS lifetime_cents,
    round(avg(o.total_cents)) AS avg_order_cents,
    max(o.placed_at) AS last_order_at
FROM commerce.customers c
JOIN commerce.tenants t ON t.id = c.tenant_id
JOIN commerce.orders o ON o.customer_id = c.id
WHERE t.slug = 'lumen-home-01'
  AND o.status IN ('paid', 'processing', 'shipped', 'delivered', 'refunded')
GROUP BY c.id, c.email, c.country
ORDER BY lifetime_cents DESC
LIMIT 25;

SELECT /* pgopt workload: q02_top_customers_ltv */
    c.id AS customer_id,
    c.email,
    c.country,
    count(*) AS order_count,
    sum(o.total_cents) AS lifetime_cents,
    round(avg(o.total_cents)) AS avg_order_cents,
    max(o.placed_at) AS last_order_at
FROM commerce.customers c
JOIN commerce.tenants t ON t.id = c.tenant_id
JOIN commerce.orders o ON o.customer_id = c.id
WHERE t.slug = 'lumen-home-01'
  AND o.status IN ('paid', 'processing', 'shipped', 'delivered', 'refunded')
GROUP BY c.id, c.email, c.country
ORDER BY lifetime_cents DESC
LIMIT 25;

SELECT /* pgopt workload: q02_top_customers_ltv */
    c.id AS customer_id,
    c.email,
    c.country,
    count(*) AS order_count,
    sum(o.total_cents) AS lifetime_cents,
    round(avg(o.total_cents)) AS avg_order_cents,
    max(o.placed_at) AS last_order_at
FROM commerce.customers c
JOIN commerce.tenants t ON t.id = c.tenant_id
JOIN commerce.orders o ON o.customer_id = c.id
WHERE t.slug = 'lumen-home-01'
  AND o.status IN ('paid', 'processing', 'shipped', 'delivered', 'refunded')
GROUP BY c.id, c.email, c.country
ORDER BY lifetime_cents DESC
LIMIT 25;

SELECT /* pgopt workload: q03_order_search_email_status */
    o.id,
    o.order_number,
    o.status,
    o.total_cents,
    o.placed_at,
    c.email
FROM commerce.orders o
JOIN commerce.customers c ON c.id = o.customer_id
WHERE lower(c.email) = 'customer00042@kite-cove-04.example.com'
  AND o.status IN ('paid', 'processing', 'delivered')
  AND o.placed_at > now() - interval '365 days'
ORDER BY o.placed_at DESC
LIMIT 100;

SELECT /* pgopt workload: q03_order_search_email_status */
    o.id,
    o.order_number,
    o.status,
    o.total_cents,
    o.placed_at,
    c.email
FROM commerce.orders o
JOIN commerce.customers c ON c.id = o.customer_id
WHERE lower(c.email) = 'customer00042@kite-cove-04.example.com'
  AND o.status IN ('paid', 'processing', 'delivered')
  AND o.placed_at > now() - interval '365 days'
ORDER BY o.placed_at DESC
LIMIT 100;

SELECT /* pgopt workload: q03_order_search_email_status */
    o.id,
    o.order_number,
    o.status,
    o.total_cents,
    o.placed_at,
    c.email
FROM commerce.orders o
JOIN commerce.customers c ON c.id = o.customer_id
WHERE lower(c.email) = 'customer00042@kite-cove-04.example.com'
  AND o.status IN ('paid', 'processing', 'delivered')
  AND o.placed_at > now() - interval '365 days'
ORDER BY o.placed_at DESC
LIMIT 100;

SELECT /* pgopt workload: q03_order_search_email_status */
    o.id,
    o.order_number,
    o.status,
    o.total_cents,
    o.placed_at,
    c.email
FROM commerce.orders o
JOIN commerce.customers c ON c.id = o.customer_id
WHERE lower(c.email) = 'customer00042@kite-cove-04.example.com'
  AND o.status IN ('paid', 'processing', 'delivered')
  AND o.placed_at > now() - interval '365 days'
ORDER BY o.placed_at DESC
LIMIT 100;

SELECT /* pgopt workload: q03_order_search_email_status */
    o.id,
    o.order_number,
    o.status,
    o.total_cents,
    o.placed_at,
    c.email
FROM commerce.orders o
JOIN commerce.customers c ON c.id = o.customer_id
WHERE lower(c.email) = 'customer00042@kite-cove-04.example.com'
  AND o.status IN ('paid', 'processing', 'delivered')
  AND o.placed_at > now() - interval '365 days'
ORDER BY o.placed_at DESC
LIMIT 100;

SELECT /* pgopt workload: q03_order_search_email_status */
    o.id,
    o.order_number,
    o.status,
    o.total_cents,
    o.placed_at,
    c.email
FROM commerce.orders o
JOIN commerce.customers c ON c.id = o.customer_id
WHERE lower(c.email) = 'customer00042@kite-cove-04.example.com'
  AND o.status IN ('paid', 'processing', 'delivered')
  AND o.placed_at > now() - interval '365 days'
ORDER BY o.placed_at DESC
LIMIT 100;

SELECT /* pgopt workload: q03_order_search_email_status */
    o.id,
    o.order_number,
    o.status,
    o.total_cents,
    o.placed_at,
    c.email
FROM commerce.orders o
JOIN commerce.customers c ON c.id = o.customer_id
WHERE lower(c.email) = 'customer00042@kite-cove-04.example.com'
  AND o.status IN ('paid', 'processing', 'delivered')
  AND o.placed_at > now() - interval '365 days'
ORDER BY o.placed_at DESC
LIMIT 100;

SELECT /* pgopt workload: q03_order_search_email_status */
    o.id,
    o.order_number,
    o.status,
    o.total_cents,
    o.placed_at,
    c.email
FROM commerce.orders o
JOIN commerce.customers c ON c.id = o.customer_id
WHERE lower(c.email) = 'customer00042@kite-cove-04.example.com'
  AND o.status IN ('paid', 'processing', 'delivered')
  AND o.placed_at > now() - interval '365 days'
ORDER BY o.placed_at DESC
LIMIT 100;

SELECT /* pgopt workload: q03_order_search_email_status */
    o.id,
    o.order_number,
    o.status,
    o.total_cents,
    o.placed_at,
    c.email
FROM commerce.orders o
JOIN commerce.customers c ON c.id = o.customer_id
WHERE lower(c.email) = 'customer00042@kite-cove-04.example.com'
  AND o.status IN ('paid', 'processing', 'delivered')
  AND o.placed_at > now() - interval '365 days'
ORDER BY o.placed_at DESC
LIMIT 100;

SELECT /* pgopt workload: q03_order_search_email_status */
    o.id,
    o.order_number,
    o.status,
    o.total_cents,
    o.placed_at,
    c.email
FROM commerce.orders o
JOIN commerce.customers c ON c.id = o.customer_id
WHERE lower(c.email) = 'customer00042@kite-cove-04.example.com'
  AND o.status IN ('paid', 'processing', 'delivered')
  AND o.placed_at > now() - interval '365 days'
ORDER BY o.placed_at DESC
LIMIT 100;

SELECT /* pgopt workload: q03_order_search_email_status */
    o.id,
    o.order_number,
    o.status,
    o.total_cents,
    o.placed_at,
    c.email
FROM commerce.orders o
JOIN commerce.customers c ON c.id = o.customer_id
WHERE lower(c.email) = 'customer00042@kite-cove-04.example.com'
  AND o.status IN ('paid', 'processing', 'delivered')
  AND o.placed_at > now() - interval '365 days'
ORDER BY o.placed_at DESC
LIMIT 100;

SELECT /* pgopt workload: q03_order_search_email_status */
    o.id,
    o.order_number,
    o.status,
    o.total_cents,
    o.placed_at,
    c.email
FROM commerce.orders o
JOIN commerce.customers c ON c.id = o.customer_id
WHERE lower(c.email) = 'customer00042@kite-cove-04.example.com'
  AND o.status IN ('paid', 'processing', 'delivered')
  AND o.placed_at > now() - interval '365 days'
ORDER BY o.placed_at DESC
LIMIT 100;

SELECT /* pgopt workload: q03_order_search_email_status */
    o.id,
    o.order_number,
    o.status,
    o.total_cents,
    o.placed_at,
    c.email
FROM commerce.orders o
JOIN commerce.customers c ON c.id = o.customer_id
WHERE lower(c.email) = 'customer00042@kite-cove-04.example.com'
  AND o.status IN ('paid', 'processing', 'delivered')
  AND o.placed_at > now() - interval '365 days'
ORDER BY o.placed_at DESC
LIMIT 100;

SELECT /* pgopt workload: q03_order_search_email_status */
    o.id,
    o.order_number,
    o.status,
    o.total_cents,
    o.placed_at,
    c.email
FROM commerce.orders o
JOIN commerce.customers c ON c.id = o.customer_id
WHERE lower(c.email) = 'customer00042@kite-cove-04.example.com'
  AND o.status IN ('paid', 'processing', 'delivered')
  AND o.placed_at > now() - interval '365 days'
ORDER BY o.placed_at DESC
LIMIT 100;

SELECT /* pgopt workload: q03_order_search_email_status */
    o.id,
    o.order_number,
    o.status,
    o.total_cents,
    o.placed_at,
    c.email
FROM commerce.orders o
JOIN commerce.customers c ON c.id = o.customer_id
WHERE lower(c.email) = 'customer00042@kite-cove-04.example.com'
  AND o.status IN ('paid', 'processing', 'delivered')
  AND o.placed_at > now() - interval '365 days'
ORDER BY o.placed_at DESC
LIMIT 100;

SELECT /* pgopt workload: q03_order_search_email_status */
    o.id,
    o.order_number,
    o.status,
    o.total_cents,
    o.placed_at,
    c.email
FROM commerce.orders o
JOIN commerce.customers c ON c.id = o.customer_id
WHERE lower(c.email) = 'customer00042@kite-cove-04.example.com'
  AND o.status IN ('paid', 'processing', 'delivered')
  AND o.placed_at > now() - interval '365 days'
ORDER BY o.placed_at DESC
LIMIT 100;

SELECT /* pgopt workload: q03_order_search_email_status */
    o.id,
    o.order_number,
    o.status,
    o.total_cents,
    o.placed_at,
    c.email
FROM commerce.orders o
JOIN commerce.customers c ON c.id = o.customer_id
WHERE lower(c.email) = 'customer00042@kite-cove-04.example.com'
  AND o.status IN ('paid', 'processing', 'delivered')
  AND o.placed_at > now() - interval '365 days'
ORDER BY o.placed_at DESC
LIMIT 100;

SELECT /* pgopt workload: q03_order_search_email_status */
    o.id,
    o.order_number,
    o.status,
    o.total_cents,
    o.placed_at,
    c.email
FROM commerce.orders o
JOIN commerce.customers c ON c.id = o.customer_id
WHERE lower(c.email) = 'customer00042@kite-cove-04.example.com'
  AND o.status IN ('paid', 'processing', 'delivered')
  AND o.placed_at > now() - interval '365 days'
ORDER BY o.placed_at DESC
LIMIT 100;

SELECT /* pgopt workload: q03_order_search_email_status */
    o.id,
    o.order_number,
    o.status,
    o.total_cents,
    o.placed_at,
    c.email
FROM commerce.orders o
JOIN commerce.customers c ON c.id = o.customer_id
WHERE lower(c.email) = 'customer00042@kite-cove-04.example.com'
  AND o.status IN ('paid', 'processing', 'delivered')
  AND o.placed_at > now() - interval '365 days'
ORDER BY o.placed_at DESC
LIMIT 100;

SELECT /* pgopt workload: q03_order_search_email_status */
    o.id,
    o.order_number,
    o.status,
    o.total_cents,
    o.placed_at,
    c.email
FROM commerce.orders o
JOIN commerce.customers c ON c.id = o.customer_id
WHERE lower(c.email) = 'customer00042@kite-cove-04.example.com'
  AND o.status IN ('paid', 'processing', 'delivered')
  AND o.placed_at > now() - interval '365 days'
ORDER BY o.placed_at DESC
LIMIT 100;

SELECT /* pgopt workload: q03_order_search_email_status */
    o.id,
    o.order_number,
    o.status,
    o.total_cents,
    o.placed_at,
    c.email
FROM commerce.orders o
JOIN commerce.customers c ON c.id = o.customer_id
WHERE lower(c.email) = 'customer00042@kite-cove-04.example.com'
  AND o.status IN ('paid', 'processing', 'delivered')
  AND o.placed_at > now() - interval '365 days'
ORDER BY o.placed_at DESC
LIMIT 100;

SELECT /* pgopt workload: q03_order_search_email_status */
    o.id,
    o.order_number,
    o.status,
    o.total_cents,
    o.placed_at,
    c.email
FROM commerce.orders o
JOIN commerce.customers c ON c.id = o.customer_id
WHERE lower(c.email) = 'customer00042@kite-cove-04.example.com'
  AND o.status IN ('paid', 'processing', 'delivered')
  AND o.placed_at > now() - interval '365 days'
ORDER BY o.placed_at DESC
LIMIT 100;

SELECT /* pgopt workload: q03_order_search_email_status */
    o.id,
    o.order_number,
    o.status,
    o.total_cents,
    o.placed_at,
    c.email
FROM commerce.orders o
JOIN commerce.customers c ON c.id = o.customer_id
WHERE lower(c.email) = 'customer00042@kite-cove-04.example.com'
  AND o.status IN ('paid', 'processing', 'delivered')
  AND o.placed_at > now() - interval '365 days'
ORDER BY o.placed_at DESC
LIMIT 100;

SELECT /* pgopt workload: q03_order_search_email_status */
    o.id,
    o.order_number,
    o.status,
    o.total_cents,
    o.placed_at,
    c.email
FROM commerce.orders o
JOIN commerce.customers c ON c.id = o.customer_id
WHERE lower(c.email) = 'customer00042@kite-cove-04.example.com'
  AND o.status IN ('paid', 'processing', 'delivered')
  AND o.placed_at > now() - interval '365 days'
ORDER BY o.placed_at DESC
LIMIT 100;

SELECT /* pgopt workload: q03_order_search_email_status */
    o.id,
    o.order_number,
    o.status,
    o.total_cents,
    o.placed_at,
    c.email
FROM commerce.orders o
JOIN commerce.customers c ON c.id = o.customer_id
WHERE lower(c.email) = 'customer00042@kite-cove-04.example.com'
  AND o.status IN ('paid', 'processing', 'delivered')
  AND o.placed_at > now() - interval '365 days'
ORDER BY o.placed_at DESC
LIMIT 100;

SELECT /* pgopt workload: q03_order_search_email_status */
    o.id,
    o.order_number,
    o.status,
    o.total_cents,
    o.placed_at,
    c.email
FROM commerce.orders o
JOIN commerce.customers c ON c.id = o.customer_id
WHERE lower(c.email) = 'customer00042@kite-cove-04.example.com'
  AND o.status IN ('paid', 'processing', 'delivered')
  AND o.placed_at > now() - interval '365 days'
ORDER BY o.placed_at DESC
LIMIT 100;

SELECT /* pgopt workload: q03_order_search_email_status */
    o.id,
    o.order_number,
    o.status,
    o.total_cents,
    o.placed_at,
    c.email
FROM commerce.orders o
JOIN commerce.customers c ON c.id = o.customer_id
WHERE lower(c.email) = 'customer00042@kite-cove-04.example.com'
  AND o.status IN ('paid', 'processing', 'delivered')
  AND o.placed_at > now() - interval '365 days'
ORDER BY o.placed_at DESC
LIMIT 100;

SELECT /* pgopt workload: q03_order_search_email_status */
    o.id,
    o.order_number,
    o.status,
    o.total_cents,
    o.placed_at,
    c.email
FROM commerce.orders o
JOIN commerce.customers c ON c.id = o.customer_id
WHERE lower(c.email) = 'customer00042@kite-cove-04.example.com'
  AND o.status IN ('paid', 'processing', 'delivered')
  AND o.placed_at > now() - interval '365 days'
ORDER BY o.placed_at DESC
LIMIT 100;

SELECT /* pgopt workload: q03_order_search_email_status */
    o.id,
    o.order_number,
    o.status,
    o.total_cents,
    o.placed_at,
    c.email
FROM commerce.orders o
JOIN commerce.customers c ON c.id = o.customer_id
WHERE lower(c.email) = 'customer00042@kite-cove-04.example.com'
  AND o.status IN ('paid', 'processing', 'delivered')
  AND o.placed_at > now() - interval '365 days'
ORDER BY o.placed_at DESC
LIMIT 100;

SELECT /* pgopt workload: q03_order_search_email_status */
    o.id,
    o.order_number,
    o.status,
    o.total_cents,
    o.placed_at,
    c.email
FROM commerce.orders o
JOIN commerce.customers c ON c.id = o.customer_id
WHERE lower(c.email) = 'customer00042@kite-cove-04.example.com'
  AND o.status IN ('paid', 'processing', 'delivered')
  AND o.placed_at > now() - interval '365 days'
ORDER BY o.placed_at DESC
LIMIT 100;

SELECT /* pgopt workload: q04_inventory_by_category */
    p.category,
    count(*) AS sku_locations,
    sum(i.quantity_on_hand) AS on_hand_units,
    sum(i.quantity_on_hand - i.reserved_quantity) AS available_units
FROM commerce.inventory i
JOIN commerce.products p ON p.id = i.product_id
JOIN commerce.warehouses w ON w.id = i.warehouse_id
WHERE w.code = 'WH-04-2'
  AND p.attributes->>'supplier' = 'acme'
GROUP BY p.category
HAVING sum(i.quantity_on_hand - i.reserved_quantity) > 0
ORDER BY available_units DESC;

SELECT /* pgopt workload: q04_inventory_by_category */
    p.category,
    count(*) AS sku_locations,
    sum(i.quantity_on_hand) AS on_hand_units,
    sum(i.quantity_on_hand - i.reserved_quantity) AS available_units
FROM commerce.inventory i
JOIN commerce.products p ON p.id = i.product_id
JOIN commerce.warehouses w ON w.id = i.warehouse_id
WHERE w.code = 'WH-04-2'
  AND p.attributes->>'supplier' = 'acme'
GROUP BY p.category
HAVING sum(i.quantity_on_hand - i.reserved_quantity) > 0
ORDER BY available_units DESC;

SELECT /* pgopt workload: q04_inventory_by_category */
    p.category,
    count(*) AS sku_locations,
    sum(i.quantity_on_hand) AS on_hand_units,
    sum(i.quantity_on_hand - i.reserved_quantity) AS available_units
FROM commerce.inventory i
JOIN commerce.products p ON p.id = i.product_id
JOIN commerce.warehouses w ON w.id = i.warehouse_id
WHERE w.code = 'WH-04-2'
  AND p.attributes->>'supplier' = 'acme'
GROUP BY p.category
HAVING sum(i.quantity_on_hand - i.reserved_quantity) > 0
ORDER BY available_units DESC;

SELECT /* pgopt workload: q04_inventory_by_category */
    p.category,
    count(*) AS sku_locations,
    sum(i.quantity_on_hand) AS on_hand_units,
    sum(i.quantity_on_hand - i.reserved_quantity) AS available_units
FROM commerce.inventory i
JOIN commerce.products p ON p.id = i.product_id
JOIN commerce.warehouses w ON w.id = i.warehouse_id
WHERE w.code = 'WH-04-2'
  AND p.attributes->>'supplier' = 'acme'
GROUP BY p.category
HAVING sum(i.quantity_on_hand - i.reserved_quantity) > 0
ORDER BY available_units DESC;

SELECT /* pgopt workload: q04_inventory_by_category */
    p.category,
    count(*) AS sku_locations,
    sum(i.quantity_on_hand) AS on_hand_units,
    sum(i.quantity_on_hand - i.reserved_quantity) AS available_units
FROM commerce.inventory i
JOIN commerce.products p ON p.id = i.product_id
JOIN commerce.warehouses w ON w.id = i.warehouse_id
WHERE w.code = 'WH-04-2'
  AND p.attributes->>'supplier' = 'acme'
GROUP BY p.category
HAVING sum(i.quantity_on_hand - i.reserved_quantity) > 0
ORDER BY available_units DESC;

SELECT /* pgopt workload: q04_inventory_by_category */
    p.category,
    count(*) AS sku_locations,
    sum(i.quantity_on_hand) AS on_hand_units,
    sum(i.quantity_on_hand - i.reserved_quantity) AS available_units
FROM commerce.inventory i
JOIN commerce.products p ON p.id = i.product_id
JOIN commerce.warehouses w ON w.id = i.warehouse_id
WHERE w.code = 'WH-04-2'
  AND p.attributes->>'supplier' = 'acme'
GROUP BY p.category
HAVING sum(i.quantity_on_hand - i.reserved_quantity) > 0
ORDER BY available_units DESC;

SELECT /* pgopt workload: q04_inventory_by_category */
    p.category,
    count(*) AS sku_locations,
    sum(i.quantity_on_hand) AS on_hand_units,
    sum(i.quantity_on_hand - i.reserved_quantity) AS available_units
FROM commerce.inventory i
JOIN commerce.products p ON p.id = i.product_id
JOIN commerce.warehouses w ON w.id = i.warehouse_id
WHERE w.code = 'WH-04-2'
  AND p.attributes->>'supplier' = 'acme'
GROUP BY p.category
HAVING sum(i.quantity_on_hand - i.reserved_quantity) > 0
ORDER BY available_units DESC;

SELECT /* pgopt workload: q04_inventory_by_category */
    p.category,
    count(*) AS sku_locations,
    sum(i.quantity_on_hand) AS on_hand_units,
    sum(i.quantity_on_hand - i.reserved_quantity) AS available_units
FROM commerce.inventory i
JOIN commerce.products p ON p.id = i.product_id
JOIN commerce.warehouses w ON w.id = i.warehouse_id
WHERE w.code = 'WH-04-2'
  AND p.attributes->>'supplier' = 'acme'
GROUP BY p.category
HAVING sum(i.quantity_on_hand - i.reserved_quantity) > 0
ORDER BY available_units DESC;

SELECT /* pgopt workload: q04_inventory_by_category */
    p.category,
    count(*) AS sku_locations,
    sum(i.quantity_on_hand) AS on_hand_units,
    sum(i.quantity_on_hand - i.reserved_quantity) AS available_units
FROM commerce.inventory i
JOIN commerce.products p ON p.id = i.product_id
JOIN commerce.warehouses w ON w.id = i.warehouse_id
WHERE w.code = 'WH-04-2'
  AND p.attributes->>'supplier' = 'acme'
GROUP BY p.category
HAVING sum(i.quantity_on_hand - i.reserved_quantity) > 0
ORDER BY available_units DESC;

SELECT /* pgopt workload: q04_inventory_by_category */
    p.category,
    count(*) AS sku_locations,
    sum(i.quantity_on_hand) AS on_hand_units,
    sum(i.quantity_on_hand - i.reserved_quantity) AS available_units
FROM commerce.inventory i
JOIN commerce.products p ON p.id = i.product_id
JOIN commerce.warehouses w ON w.id = i.warehouse_id
WHERE w.code = 'WH-04-2'
  AND p.attributes->>'supplier' = 'acme'
GROUP BY p.category
HAVING sum(i.quantity_on_hand - i.reserved_quantity) > 0
ORDER BY available_units DESC;

SELECT /* pgopt workload: q04_inventory_by_category */
    p.category,
    count(*) AS sku_locations,
    sum(i.quantity_on_hand) AS on_hand_units,
    sum(i.quantity_on_hand - i.reserved_quantity) AS available_units
FROM commerce.inventory i
JOIN commerce.products p ON p.id = i.product_id
JOIN commerce.warehouses w ON w.id = i.warehouse_id
WHERE w.code = 'WH-04-2'
  AND p.attributes->>'supplier' = 'acme'
GROUP BY p.category
HAVING sum(i.quantity_on_hand - i.reserved_quantity) > 0
ORDER BY available_units DESC;

SELECT /* pgopt workload: q04_inventory_by_category */
    p.category,
    count(*) AS sku_locations,
    sum(i.quantity_on_hand) AS on_hand_units,
    sum(i.quantity_on_hand - i.reserved_quantity) AS available_units
FROM commerce.inventory i
JOIN commerce.products p ON p.id = i.product_id
JOIN commerce.warehouses w ON w.id = i.warehouse_id
WHERE w.code = 'WH-04-2'
  AND p.attributes->>'supplier' = 'acme'
GROUP BY p.category
HAVING sum(i.quantity_on_hand - i.reserved_quantity) > 0
ORDER BY available_units DESC;

SELECT /* pgopt workload: q04_inventory_by_category */
    p.category,
    count(*) AS sku_locations,
    sum(i.quantity_on_hand) AS on_hand_units,
    sum(i.quantity_on_hand - i.reserved_quantity) AS available_units
FROM commerce.inventory i
JOIN commerce.products p ON p.id = i.product_id
JOIN commerce.warehouses w ON w.id = i.warehouse_id
WHERE w.code = 'WH-04-2'
  AND p.attributes->>'supplier' = 'acme'
GROUP BY p.category
HAVING sum(i.quantity_on_hand - i.reserved_quantity) > 0
ORDER BY available_units DESC;

SELECT /* pgopt workload: q04_inventory_by_category */
    p.category,
    count(*) AS sku_locations,
    sum(i.quantity_on_hand) AS on_hand_units,
    sum(i.quantity_on_hand - i.reserved_quantity) AS available_units
FROM commerce.inventory i
JOIN commerce.products p ON p.id = i.product_id
JOIN commerce.warehouses w ON w.id = i.warehouse_id
WHERE w.code = 'WH-04-2'
  AND p.attributes->>'supplier' = 'acme'
GROUP BY p.category
HAVING sum(i.quantity_on_hand - i.reserved_quantity) > 0
ORDER BY available_units DESC;

SELECT /* pgopt workload: q04_inventory_by_category */
    p.category,
    count(*) AS sku_locations,
    sum(i.quantity_on_hand) AS on_hand_units,
    sum(i.quantity_on_hand - i.reserved_quantity) AS available_units
FROM commerce.inventory i
JOIN commerce.products p ON p.id = i.product_id
JOIN commerce.warehouses w ON w.id = i.warehouse_id
WHERE w.code = 'WH-04-2'
  AND p.attributes->>'supplier' = 'acme'
GROUP BY p.category
HAVING sum(i.quantity_on_hand - i.reserved_quantity) > 0
ORDER BY available_units DESC;

SELECT /* pgopt workload: q04_inventory_by_category */
    p.category,
    count(*) AS sku_locations,
    sum(i.quantity_on_hand) AS on_hand_units,
    sum(i.quantity_on_hand - i.reserved_quantity) AS available_units
FROM commerce.inventory i
JOIN commerce.products p ON p.id = i.product_id
JOIN commerce.warehouses w ON w.id = i.warehouse_id
WHERE w.code = 'WH-04-2'
  AND p.attributes->>'supplier' = 'acme'
GROUP BY p.category
HAVING sum(i.quantity_on_hand - i.reserved_quantity) > 0
ORDER BY available_units DESC;

SELECT /* pgopt workload: q04_inventory_by_category */
    p.category,
    count(*) AS sku_locations,
    sum(i.quantity_on_hand) AS on_hand_units,
    sum(i.quantity_on_hand - i.reserved_quantity) AS available_units
FROM commerce.inventory i
JOIN commerce.products p ON p.id = i.product_id
JOIN commerce.warehouses w ON w.id = i.warehouse_id
WHERE w.code = 'WH-04-2'
  AND p.attributes->>'supplier' = 'acme'
GROUP BY p.category
HAVING sum(i.quantity_on_hand - i.reserved_quantity) > 0
ORDER BY available_units DESC;

SELECT /* pgopt workload: q04_inventory_by_category */
    p.category,
    count(*) AS sku_locations,
    sum(i.quantity_on_hand) AS on_hand_units,
    sum(i.quantity_on_hand - i.reserved_quantity) AS available_units
FROM commerce.inventory i
JOIN commerce.products p ON p.id = i.product_id
JOIN commerce.warehouses w ON w.id = i.warehouse_id
WHERE w.code = 'WH-04-2'
  AND p.attributes->>'supplier' = 'acme'
GROUP BY p.category
HAVING sum(i.quantity_on_hand - i.reserved_quantity) > 0
ORDER BY available_units DESC;

SELECT /* pgopt workload: q04_inventory_by_category */
    p.category,
    count(*) AS sku_locations,
    sum(i.quantity_on_hand) AS on_hand_units,
    sum(i.quantity_on_hand - i.reserved_quantity) AS available_units
FROM commerce.inventory i
JOIN commerce.products p ON p.id = i.product_id
JOIN commerce.warehouses w ON w.id = i.warehouse_id
WHERE w.code = 'WH-04-2'
  AND p.attributes->>'supplier' = 'acme'
GROUP BY p.category
HAVING sum(i.quantity_on_hand - i.reserved_quantity) > 0
ORDER BY available_units DESC;

SELECT /* pgopt workload: q04_inventory_by_category */
    p.category,
    count(*) AS sku_locations,
    sum(i.quantity_on_hand) AS on_hand_units,
    sum(i.quantity_on_hand - i.reserved_quantity) AS available_units
FROM commerce.inventory i
JOIN commerce.products p ON p.id = i.product_id
JOIN commerce.warehouses w ON w.id = i.warehouse_id
WHERE w.code = 'WH-04-2'
  AND p.attributes->>'supplier' = 'acme'
GROUP BY p.category
HAVING sum(i.quantity_on_hand - i.reserved_quantity) > 0
ORDER BY available_units DESC;

SELECT /* pgopt workload: q04_inventory_by_category */
    p.category,
    count(*) AS sku_locations,
    sum(i.quantity_on_hand) AS on_hand_units,
    sum(i.quantity_on_hand - i.reserved_quantity) AS available_units
FROM commerce.inventory i
JOIN commerce.products p ON p.id = i.product_id
JOIN commerce.warehouses w ON w.id = i.warehouse_id
WHERE w.code = 'WH-04-2'
  AND p.attributes->>'supplier' = 'acme'
GROUP BY p.category
HAVING sum(i.quantity_on_hand - i.reserved_quantity) > 0
ORDER BY available_units DESC;

SELECT /* pgopt workload: q04_inventory_by_category */
    p.category,
    count(*) AS sku_locations,
    sum(i.quantity_on_hand) AS on_hand_units,
    sum(i.quantity_on_hand - i.reserved_quantity) AS available_units
FROM commerce.inventory i
JOIN commerce.products p ON p.id = i.product_id
JOIN commerce.warehouses w ON w.id = i.warehouse_id
WHERE w.code = 'WH-04-2'
  AND p.attributes->>'supplier' = 'acme'
GROUP BY p.category
HAVING sum(i.quantity_on_hand - i.reserved_quantity) > 0
ORDER BY available_units DESC;

SELECT /* pgopt workload: q04_inventory_by_category */
    p.category,
    count(*) AS sku_locations,
    sum(i.quantity_on_hand) AS on_hand_units,
    sum(i.quantity_on_hand - i.reserved_quantity) AS available_units
FROM commerce.inventory i
JOIN commerce.products p ON p.id = i.product_id
JOIN commerce.warehouses w ON w.id = i.warehouse_id
WHERE w.code = 'WH-04-2'
  AND p.attributes->>'supplier' = 'acme'
GROUP BY p.category
HAVING sum(i.quantity_on_hand - i.reserved_quantity) > 0
ORDER BY available_units DESC;

SELECT /* pgopt workload: q04_inventory_by_category */
    p.category,
    count(*) AS sku_locations,
    sum(i.quantity_on_hand) AS on_hand_units,
    sum(i.quantity_on_hand - i.reserved_quantity) AS available_units
FROM commerce.inventory i
JOIN commerce.products p ON p.id = i.product_id
JOIN commerce.warehouses w ON w.id = i.warehouse_id
WHERE w.code = 'WH-04-2'
  AND p.attributes->>'supplier' = 'acme'
GROUP BY p.category
HAVING sum(i.quantity_on_hand - i.reserved_quantity) > 0
ORDER BY available_units DESC;

SELECT /* pgopt workload: q05_low_stock_reorder */
    i.product_id,
    p.sku,
    p.name,
    i.warehouse_id,
    i.quantity_on_hand,
    i.reserved_quantity,
    i.reorder_point,
    i.quantity_on_hand - i.reserved_quantity AS available_units
FROM commerce.inventory i
JOIN commerce.products p ON p.id = i.product_id
WHERE i.quantity_on_hand - i.reserved_quantity <= i.reorder_point
  AND p.category = 'home'
ORDER BY available_units ASC, i.product_id
LIMIT 100;

SELECT /* pgopt workload: q05_low_stock_reorder */
    i.product_id,
    p.sku,
    p.name,
    i.warehouse_id,
    i.quantity_on_hand,
    i.reserved_quantity,
    i.reorder_point,
    i.quantity_on_hand - i.reserved_quantity AS available_units
FROM commerce.inventory i
JOIN commerce.products p ON p.id = i.product_id
WHERE i.quantity_on_hand - i.reserved_quantity <= i.reorder_point
  AND p.category = 'home'
ORDER BY available_units ASC, i.product_id
LIMIT 100;

SELECT /* pgopt workload: q05_low_stock_reorder */
    i.product_id,
    p.sku,
    p.name,
    i.warehouse_id,
    i.quantity_on_hand,
    i.reserved_quantity,
    i.reorder_point,
    i.quantity_on_hand - i.reserved_quantity AS available_units
FROM commerce.inventory i
JOIN commerce.products p ON p.id = i.product_id
WHERE i.quantity_on_hand - i.reserved_quantity <= i.reorder_point
  AND p.category = 'home'
ORDER BY available_units ASC, i.product_id
LIMIT 100;

SELECT /* pgopt workload: q05_low_stock_reorder */
    i.product_id,
    p.sku,
    p.name,
    i.warehouse_id,
    i.quantity_on_hand,
    i.reserved_quantity,
    i.reorder_point,
    i.quantity_on_hand - i.reserved_quantity AS available_units
FROM commerce.inventory i
JOIN commerce.products p ON p.id = i.product_id
WHERE i.quantity_on_hand - i.reserved_quantity <= i.reorder_point
  AND p.category = 'home'
ORDER BY available_units ASC, i.product_id
LIMIT 100;

SELECT /* pgopt workload: q05_low_stock_reorder */
    i.product_id,
    p.sku,
    p.name,
    i.warehouse_id,
    i.quantity_on_hand,
    i.reserved_quantity,
    i.reorder_point,
    i.quantity_on_hand - i.reserved_quantity AS available_units
FROM commerce.inventory i
JOIN commerce.products p ON p.id = i.product_id
WHERE i.quantity_on_hand - i.reserved_quantity <= i.reorder_point
  AND p.category = 'home'
ORDER BY available_units ASC, i.product_id
LIMIT 100;

SELECT /* pgopt workload: q05_low_stock_reorder */
    i.product_id,
    p.sku,
    p.name,
    i.warehouse_id,
    i.quantity_on_hand,
    i.reserved_quantity,
    i.reorder_point,
    i.quantity_on_hand - i.reserved_quantity AS available_units
FROM commerce.inventory i
JOIN commerce.products p ON p.id = i.product_id
WHERE i.quantity_on_hand - i.reserved_quantity <= i.reorder_point
  AND p.category = 'home'
ORDER BY available_units ASC, i.product_id
LIMIT 100;

SELECT /* pgopt workload: q05_low_stock_reorder */
    i.product_id,
    p.sku,
    p.name,
    i.warehouse_id,
    i.quantity_on_hand,
    i.reserved_quantity,
    i.reorder_point,
    i.quantity_on_hand - i.reserved_quantity AS available_units
FROM commerce.inventory i
JOIN commerce.products p ON p.id = i.product_id
WHERE i.quantity_on_hand - i.reserved_quantity <= i.reorder_point
  AND p.category = 'home'
ORDER BY available_units ASC, i.product_id
LIMIT 100;

SELECT /* pgopt workload: q05_low_stock_reorder */
    i.product_id,
    p.sku,
    p.name,
    i.warehouse_id,
    i.quantity_on_hand,
    i.reserved_quantity,
    i.reorder_point,
    i.quantity_on_hand - i.reserved_quantity AS available_units
FROM commerce.inventory i
JOIN commerce.products p ON p.id = i.product_id
WHERE i.quantity_on_hand - i.reserved_quantity <= i.reorder_point
  AND p.category = 'home'
ORDER BY available_units ASC, i.product_id
LIMIT 100;

SELECT /* pgopt workload: q05_low_stock_reorder */
    i.product_id,
    p.sku,
    p.name,
    i.warehouse_id,
    i.quantity_on_hand,
    i.reserved_quantity,
    i.reorder_point,
    i.quantity_on_hand - i.reserved_quantity AS available_units
FROM commerce.inventory i
JOIN commerce.products p ON p.id = i.product_id
WHERE i.quantity_on_hand - i.reserved_quantity <= i.reorder_point
  AND p.category = 'home'
ORDER BY available_units ASC, i.product_id
LIMIT 100;

SELECT /* pgopt workload: q05_low_stock_reorder */
    i.product_id,
    p.sku,
    p.name,
    i.warehouse_id,
    i.quantity_on_hand,
    i.reserved_quantity,
    i.reorder_point,
    i.quantity_on_hand - i.reserved_quantity AS available_units
FROM commerce.inventory i
JOIN commerce.products p ON p.id = i.product_id
WHERE i.quantity_on_hand - i.reserved_quantity <= i.reorder_point
  AND p.category = 'home'
ORDER BY available_units ASC, i.product_id
LIMIT 100;

SELECT /* pgopt workload: q05_low_stock_reorder */
    i.product_id,
    p.sku,
    p.name,
    i.warehouse_id,
    i.quantity_on_hand,
    i.reserved_quantity,
    i.reorder_point,
    i.quantity_on_hand - i.reserved_quantity AS available_units
FROM commerce.inventory i
JOIN commerce.products p ON p.id = i.product_id
WHERE i.quantity_on_hand - i.reserved_quantity <= i.reorder_point
  AND p.category = 'home'
ORDER BY available_units ASC, i.product_id
LIMIT 100;

SELECT /* pgopt workload: q05_low_stock_reorder */
    i.product_id,
    p.sku,
    p.name,
    i.warehouse_id,
    i.quantity_on_hand,
    i.reserved_quantity,
    i.reorder_point,
    i.quantity_on_hand - i.reserved_quantity AS available_units
FROM commerce.inventory i
JOIN commerce.products p ON p.id = i.product_id
WHERE i.quantity_on_hand - i.reserved_quantity <= i.reorder_point
  AND p.category = 'home'
ORDER BY available_units ASC, i.product_id
LIMIT 100;

SELECT /* pgopt workload: q05_low_stock_reorder */
    i.product_id,
    p.sku,
    p.name,
    i.warehouse_id,
    i.quantity_on_hand,
    i.reserved_quantity,
    i.reorder_point,
    i.quantity_on_hand - i.reserved_quantity AS available_units
FROM commerce.inventory i
JOIN commerce.products p ON p.id = i.product_id
WHERE i.quantity_on_hand - i.reserved_quantity <= i.reorder_point
  AND p.category = 'home'
ORDER BY available_units ASC, i.product_id
LIMIT 100;

SELECT /* pgopt workload: q05_low_stock_reorder */
    i.product_id,
    p.sku,
    p.name,
    i.warehouse_id,
    i.quantity_on_hand,
    i.reserved_quantity,
    i.reorder_point,
    i.quantity_on_hand - i.reserved_quantity AS available_units
FROM commerce.inventory i
JOIN commerce.products p ON p.id = i.product_id
WHERE i.quantity_on_hand - i.reserved_quantity <= i.reorder_point
  AND p.category = 'home'
ORDER BY available_units ASC, i.product_id
LIMIT 100;

SELECT /* pgopt workload: q05_low_stock_reorder */
    i.product_id,
    p.sku,
    p.name,
    i.warehouse_id,
    i.quantity_on_hand,
    i.reserved_quantity,
    i.reorder_point,
    i.quantity_on_hand - i.reserved_quantity AS available_units
FROM commerce.inventory i
JOIN commerce.products p ON p.id = i.product_id
WHERE i.quantity_on_hand - i.reserved_quantity <= i.reorder_point
  AND p.category = 'home'
ORDER BY available_units ASC, i.product_id
LIMIT 100;

SELECT /* pgopt workload: q05_low_stock_reorder */
    i.product_id,
    p.sku,
    p.name,
    i.warehouse_id,
    i.quantity_on_hand,
    i.reserved_quantity,
    i.reorder_point,
    i.quantity_on_hand - i.reserved_quantity AS available_units
FROM commerce.inventory i
JOIN commerce.products p ON p.id = i.product_id
WHERE i.quantity_on_hand - i.reserved_quantity <= i.reorder_point
  AND p.category = 'home'
ORDER BY available_units ASC, i.product_id
LIMIT 100;

SELECT /* pgopt workload: q05_low_stock_reorder */
    i.product_id,
    p.sku,
    p.name,
    i.warehouse_id,
    i.quantity_on_hand,
    i.reserved_quantity,
    i.reorder_point,
    i.quantity_on_hand - i.reserved_quantity AS available_units
FROM commerce.inventory i
JOIN commerce.products p ON p.id = i.product_id
WHERE i.quantity_on_hand - i.reserved_quantity <= i.reorder_point
  AND p.category = 'home'
ORDER BY available_units ASC, i.product_id
LIMIT 100;

SELECT /* pgopt workload: q05_low_stock_reorder */
    i.product_id,
    p.sku,
    p.name,
    i.warehouse_id,
    i.quantity_on_hand,
    i.reserved_quantity,
    i.reorder_point,
    i.quantity_on_hand - i.reserved_quantity AS available_units
FROM commerce.inventory i
JOIN commerce.products p ON p.id = i.product_id
WHERE i.quantity_on_hand - i.reserved_quantity <= i.reorder_point
  AND p.category = 'home'
ORDER BY available_units ASC, i.product_id
LIMIT 100;

SELECT /* pgopt workload: q05_low_stock_reorder */
    i.product_id,
    p.sku,
    p.name,
    i.warehouse_id,
    i.quantity_on_hand,
    i.reserved_quantity,
    i.reorder_point,
    i.quantity_on_hand - i.reserved_quantity AS available_units
FROM commerce.inventory i
JOIN commerce.products p ON p.id = i.product_id
WHERE i.quantity_on_hand - i.reserved_quantity <= i.reorder_point
  AND p.category = 'home'
ORDER BY available_units ASC, i.product_id
LIMIT 100;

SELECT /* pgopt workload: q05_low_stock_reorder */
    i.product_id,
    p.sku,
    p.name,
    i.warehouse_id,
    i.quantity_on_hand,
    i.reserved_quantity,
    i.reorder_point,
    i.quantity_on_hand - i.reserved_quantity AS available_units
FROM commerce.inventory i
JOIN commerce.products p ON p.id = i.product_id
WHERE i.quantity_on_hand - i.reserved_quantity <= i.reorder_point
  AND p.category = 'home'
ORDER BY available_units ASC, i.product_id
LIMIT 100;

SELECT /* pgopt workload: q06_fulfillment_sla_by_carrier */
    f.carrier,
    count(*) AS shipments,
    round((avg(extract(epoch FROM (f.delivered_at - f.shipped_at))) / 3600.0)::numeric, 2) AS avg_hours,
    round((percentile_cont(0.9::double precision) WITHIN GROUP (
        ORDER BY extract(epoch FROM (f.delivered_at - f.shipped_at))::double precision
    ))::numeric / 3600.0, 2) AS p90_hours,
    round((100.0 * count(*) FILTER (WHERE f.delivered_at - f.shipped_at > interval '72 hours')
        / count(*))::numeric, 2) AS pct_over_72h
FROM commerce.fulfillments f
JOIN commerce.orders o ON o.id = f.order_id
WHERE o.placed_at >= now() - interval '120 days'
  AND f.delivered_at IS NOT NULL
GROUP BY f.carrier
ORDER BY avg_hours DESC;

SELECT /* pgopt workload: q06_fulfillment_sla_by_carrier */
    f.carrier,
    count(*) AS shipments,
    round((avg(extract(epoch FROM (f.delivered_at - f.shipped_at))) / 3600.0)::numeric, 2) AS avg_hours,
    round((percentile_cont(0.9::double precision) WITHIN GROUP (
        ORDER BY extract(epoch FROM (f.delivered_at - f.shipped_at))::double precision
    ))::numeric / 3600.0, 2) AS p90_hours,
    round((100.0 * count(*) FILTER (WHERE f.delivered_at - f.shipped_at > interval '72 hours')
        / count(*))::numeric, 2) AS pct_over_72h
FROM commerce.fulfillments f
JOIN commerce.orders o ON o.id = f.order_id
WHERE o.placed_at >= now() - interval '120 days'
  AND f.delivered_at IS NOT NULL
GROUP BY f.carrier
ORDER BY avg_hours DESC;

SELECT /* pgopt workload: q06_fulfillment_sla_by_carrier */
    f.carrier,
    count(*) AS shipments,
    round((avg(extract(epoch FROM (f.delivered_at - f.shipped_at))) / 3600.0)::numeric, 2) AS avg_hours,
    round((percentile_cont(0.9::double precision) WITHIN GROUP (
        ORDER BY extract(epoch FROM (f.delivered_at - f.shipped_at))::double precision
    ))::numeric / 3600.0, 2) AS p90_hours,
    round((100.0 * count(*) FILTER (WHERE f.delivered_at - f.shipped_at > interval '72 hours')
        / count(*))::numeric, 2) AS pct_over_72h
FROM commerce.fulfillments f
JOIN commerce.orders o ON o.id = f.order_id
WHERE o.placed_at >= now() - interval '120 days'
  AND f.delivered_at IS NOT NULL
GROUP BY f.carrier
ORDER BY avg_hours DESC;

SELECT /* pgopt workload: q06_fulfillment_sla_by_carrier */
    f.carrier,
    count(*) AS shipments,
    round((avg(extract(epoch FROM (f.delivered_at - f.shipped_at))) / 3600.0)::numeric, 2) AS avg_hours,
    round((percentile_cont(0.9::double precision) WITHIN GROUP (
        ORDER BY extract(epoch FROM (f.delivered_at - f.shipped_at))::double precision
    ))::numeric / 3600.0, 2) AS p90_hours,
    round((100.0 * count(*) FILTER (WHERE f.delivered_at - f.shipped_at > interval '72 hours')
        / count(*))::numeric, 2) AS pct_over_72h
FROM commerce.fulfillments f
JOIN commerce.orders o ON o.id = f.order_id
WHERE o.placed_at >= now() - interval '120 days'
  AND f.delivered_at IS NOT NULL
GROUP BY f.carrier
ORDER BY avg_hours DESC;

SELECT /* pgopt workload: q06_fulfillment_sla_by_carrier */
    f.carrier,
    count(*) AS shipments,
    round((avg(extract(epoch FROM (f.delivered_at - f.shipped_at))) / 3600.0)::numeric, 2) AS avg_hours,
    round((percentile_cont(0.9::double precision) WITHIN GROUP (
        ORDER BY extract(epoch FROM (f.delivered_at - f.shipped_at))::double precision
    ))::numeric / 3600.0, 2) AS p90_hours,
    round((100.0 * count(*) FILTER (WHERE f.delivered_at - f.shipped_at > interval '72 hours')
        / count(*))::numeric, 2) AS pct_over_72h
FROM commerce.fulfillments f
JOIN commerce.orders o ON o.id = f.order_id
WHERE o.placed_at >= now() - interval '120 days'
  AND f.delivered_at IS NOT NULL
GROUP BY f.carrier
ORDER BY avg_hours DESC;

SELECT /* pgopt workload: q06_fulfillment_sla_by_carrier */
    f.carrier,
    count(*) AS shipments,
    round((avg(extract(epoch FROM (f.delivered_at - f.shipped_at))) / 3600.0)::numeric, 2) AS avg_hours,
    round((percentile_cont(0.9::double precision) WITHIN GROUP (
        ORDER BY extract(epoch FROM (f.delivered_at - f.shipped_at))::double precision
    ))::numeric / 3600.0, 2) AS p90_hours,
    round((100.0 * count(*) FILTER (WHERE f.delivered_at - f.shipped_at > interval '72 hours')
        / count(*))::numeric, 2) AS pct_over_72h
FROM commerce.fulfillments f
JOIN commerce.orders o ON o.id = f.order_id
WHERE o.placed_at >= now() - interval '120 days'
  AND f.delivered_at IS NOT NULL
GROUP BY f.carrier
ORDER BY avg_hours DESC;

SELECT /* pgopt workload: q07_stuck_fulfillments */
    f.id,
    f.order_id,
    o.order_number,
    f.warehouse_id,
    f.status,
    f.created_at,
    now() - f.created_at AS age,
    (SELECT count(*)
       FROM commerce.order_events e
      WHERE e.order_id = f.order_id
        AND e.event_type = 'delivery_exception') AS exception_events
FROM commerce.fulfillments f
JOIN commerce.orders o ON o.id = f.order_id
WHERE f.status IN ('pending', 'packed')
  AND f.created_at < now() - interval '3 days'
  AND NOT EXISTS (
        SELECT 1
          FROM commerce.order_events e2
         WHERE e2.order_id = f.order_id
           AND e2.event_type = 'delivery_exception'
           AND e2.occurred_at > f.created_at)
ORDER BY f.created_at
LIMIT 200;

SELECT /* pgopt workload: q07_stuck_fulfillments */
    f.id,
    f.order_id,
    o.order_number,
    f.warehouse_id,
    f.status,
    f.created_at,
    now() - f.created_at AS age,
    (SELECT count(*)
       FROM commerce.order_events e
      WHERE e.order_id = f.order_id
        AND e.event_type = 'delivery_exception') AS exception_events
FROM commerce.fulfillments f
JOIN commerce.orders o ON o.id = f.order_id
WHERE f.status IN ('pending', 'packed')
  AND f.created_at < now() - interval '3 days'
  AND NOT EXISTS (
        SELECT 1
          FROM commerce.order_events e2
         WHERE e2.order_id = f.order_id
           AND e2.event_type = 'delivery_exception'
           AND e2.occurred_at > f.created_at)
ORDER BY f.created_at
LIMIT 200;

SELECT /* pgopt workload: q07_stuck_fulfillments */
    f.id,
    f.order_id,
    o.order_number,
    f.warehouse_id,
    f.status,
    f.created_at,
    now() - f.created_at AS age,
    (SELECT count(*)
       FROM commerce.order_events e
      WHERE e.order_id = f.order_id
        AND e.event_type = 'delivery_exception') AS exception_events
FROM commerce.fulfillments f
JOIN commerce.orders o ON o.id = f.order_id
WHERE f.status IN ('pending', 'packed')
  AND f.created_at < now() - interval '3 days'
  AND NOT EXISTS (
        SELECT 1
          FROM commerce.order_events e2
         WHERE e2.order_id = f.order_id
           AND e2.event_type = 'delivery_exception'
           AND e2.occurred_at > f.created_at)
ORDER BY f.created_at
LIMIT 200;

SELECT /* pgopt workload: q07_stuck_fulfillments */
    f.id,
    f.order_id,
    o.order_number,
    f.warehouse_id,
    f.status,
    f.created_at,
    now() - f.created_at AS age,
    (SELECT count(*)
       FROM commerce.order_events e
      WHERE e.order_id = f.order_id
        AND e.event_type = 'delivery_exception') AS exception_events
FROM commerce.fulfillments f
JOIN commerce.orders o ON o.id = f.order_id
WHERE f.status IN ('pending', 'packed')
  AND f.created_at < now() - interval '3 days'
  AND NOT EXISTS (
        SELECT 1
          FROM commerce.order_events e2
         WHERE e2.order_id = f.order_id
           AND e2.event_type = 'delivery_exception'
           AND e2.occurred_at > f.created_at)
ORDER BY f.created_at
LIMIT 200;

SELECT /* pgopt workload: q07_stuck_fulfillments */
    f.id,
    f.order_id,
    o.order_number,
    f.warehouse_id,
    f.status,
    f.created_at,
    now() - f.created_at AS age,
    (SELECT count(*)
       FROM commerce.order_events e
      WHERE e.order_id = f.order_id
        AND e.event_type = 'delivery_exception') AS exception_events
FROM commerce.fulfillments f
JOIN commerce.orders o ON o.id = f.order_id
WHERE f.status IN ('pending', 'packed')
  AND f.created_at < now() - interval '3 days'
  AND NOT EXISTS (
        SELECT 1
          FROM commerce.order_events e2
         WHERE e2.order_id = f.order_id
           AND e2.event_type = 'delivery_exception'
           AND e2.occurred_at > f.created_at)
ORDER BY f.created_at
LIMIT 200;

SELECT /* pgopt workload: q07_stuck_fulfillments */
    f.id,
    f.order_id,
    o.order_number,
    f.warehouse_id,
    f.status,
    f.created_at,
    now() - f.created_at AS age,
    (SELECT count(*)
       FROM commerce.order_events e
      WHERE e.order_id = f.order_id
        AND e.event_type = 'delivery_exception') AS exception_events
FROM commerce.fulfillments f
JOIN commerce.orders o ON o.id = f.order_id
WHERE f.status IN ('pending', 'packed')
  AND f.created_at < now() - interval '3 days'
  AND NOT EXISTS (
        SELECT 1
          FROM commerce.order_events e2
         WHERE e2.order_id = f.order_id
           AND e2.event_type = 'delivery_exception'
           AND e2.occurred_at > f.created_at)
ORDER BY f.created_at
LIMIT 200;

SELECT /* pgopt workload: q07_stuck_fulfillments */
    f.id,
    f.order_id,
    o.order_number,
    f.warehouse_id,
    f.status,
    f.created_at,
    now() - f.created_at AS age,
    (SELECT count(*)
       FROM commerce.order_events e
      WHERE e.order_id = f.order_id
        AND e.event_type = 'delivery_exception') AS exception_events
FROM commerce.fulfillments f
JOIN commerce.orders o ON o.id = f.order_id
WHERE f.status IN ('pending', 'packed')
  AND f.created_at < now() - interval '3 days'
  AND NOT EXISTS (
        SELECT 1
          FROM commerce.order_events e2
         WHERE e2.order_id = f.order_id
           AND e2.event_type = 'delivery_exception'
           AND e2.occurred_at > f.created_at)
ORDER BY f.created_at
LIMIT 200;

SELECT /* pgopt workload: q07_stuck_fulfillments */
    f.id,
    f.order_id,
    o.order_number,
    f.warehouse_id,
    f.status,
    f.created_at,
    now() - f.created_at AS age,
    (SELECT count(*)
       FROM commerce.order_events e
      WHERE e.order_id = f.order_id
        AND e.event_type = 'delivery_exception') AS exception_events
FROM commerce.fulfillments f
JOIN commerce.orders o ON o.id = f.order_id
WHERE f.status IN ('pending', 'packed')
  AND f.created_at < now() - interval '3 days'
  AND NOT EXISTS (
        SELECT 1
          FROM commerce.order_events e2
         WHERE e2.order_id = f.order_id
           AND e2.event_type = 'delivery_exception'
           AND e2.occurred_at > f.created_at)
ORDER BY f.created_at
LIMIT 200;

SELECT /* pgopt workload: q07_stuck_fulfillments */
    f.id,
    f.order_id,
    o.order_number,
    f.warehouse_id,
    f.status,
    f.created_at,
    now() - f.created_at AS age,
    (SELECT count(*)
       FROM commerce.order_events e
      WHERE e.order_id = f.order_id
        AND e.event_type = 'delivery_exception') AS exception_events
FROM commerce.fulfillments f
JOIN commerce.orders o ON o.id = f.order_id
WHERE f.status IN ('pending', 'packed')
  AND f.created_at < now() - interval '3 days'
  AND NOT EXISTS (
        SELECT 1
          FROM commerce.order_events e2
         WHERE e2.order_id = f.order_id
           AND e2.event_type = 'delivery_exception'
           AND e2.occurred_at > f.created_at)
ORDER BY f.created_at
LIMIT 200;

SELECT /* pgopt workload: q07_stuck_fulfillments */
    f.id,
    f.order_id,
    o.order_number,
    f.warehouse_id,
    f.status,
    f.created_at,
    now() - f.created_at AS age,
    (SELECT count(*)
       FROM commerce.order_events e
      WHERE e.order_id = f.order_id
        AND e.event_type = 'delivery_exception') AS exception_events
FROM commerce.fulfillments f
JOIN commerce.orders o ON o.id = f.order_id
WHERE f.status IN ('pending', 'packed')
  AND f.created_at < now() - interval '3 days'
  AND NOT EXISTS (
        SELECT 1
          FROM commerce.order_events e2
         WHERE e2.order_id = f.order_id
           AND e2.event_type = 'delivery_exception'
           AND e2.occurred_at > f.created_at)
ORDER BY f.created_at
LIMIT 200;

SELECT /* pgopt workload: q07_stuck_fulfillments */
    f.id,
    f.order_id,
    o.order_number,
    f.warehouse_id,
    f.status,
    f.created_at,
    now() - f.created_at AS age,
    (SELECT count(*)
       FROM commerce.order_events e
      WHERE e.order_id = f.order_id
        AND e.event_type = 'delivery_exception') AS exception_events
FROM commerce.fulfillments f
JOIN commerce.orders o ON o.id = f.order_id
WHERE f.status IN ('pending', 'packed')
  AND f.created_at < now() - interval '3 days'
  AND NOT EXISTS (
        SELECT 1
          FROM commerce.order_events e2
         WHERE e2.order_id = f.order_id
           AND e2.event_type = 'delivery_exception'
           AND e2.occurred_at > f.created_at)
ORDER BY f.created_at
LIMIT 200;

SELECT /* pgopt workload: q07_stuck_fulfillments */
    f.id,
    f.order_id,
    o.order_number,
    f.warehouse_id,
    f.status,
    f.created_at,
    now() - f.created_at AS age,
    (SELECT count(*)
       FROM commerce.order_events e
      WHERE e.order_id = f.order_id
        AND e.event_type = 'delivery_exception') AS exception_events
FROM commerce.fulfillments f
JOIN commerce.orders o ON o.id = f.order_id
WHERE f.status IN ('pending', 'packed')
  AND f.created_at < now() - interval '3 days'
  AND NOT EXISTS (
        SELECT 1
          FROM commerce.order_events e2
         WHERE e2.order_id = f.order_id
           AND e2.event_type = 'delivery_exception'
           AND e2.occurred_at > f.created_at)
ORDER BY f.created_at
LIMIT 200;

SELECT /* pgopt workload: q08_payment_failure_rate_daily */
    date_trunc('day', p.created_at)::date AS day,
    p.provider,
    count(*) AS attempts,
    count(*) FILTER (WHERE p.status = 'failed') AS failures,
    round((100.0 * count(*) FILTER (WHERE p.status = 'failed') / count(*))::numeric, 2) AS failure_pct,
    sum(p.amount_cents) FILTER (WHERE p.status = 'succeeded') AS captured_cents
FROM commerce.payments p
JOIN commerce.orders o ON o.id = p.order_id
WHERE p.created_at >= now() - interval '45 days'
  AND o.channel IN ('web', 'ios', 'android')
GROUP BY 1, 2
ORDER BY 1 DESC, attempts DESC;

SELECT /* pgopt workload: q08_payment_failure_rate_daily */
    date_trunc('day', p.created_at)::date AS day,
    p.provider,
    count(*) AS attempts,
    count(*) FILTER (WHERE p.status = 'failed') AS failures,
    round((100.0 * count(*) FILTER (WHERE p.status = 'failed') / count(*))::numeric, 2) AS failure_pct,
    sum(p.amount_cents) FILTER (WHERE p.status = 'succeeded') AS captured_cents
FROM commerce.payments p
JOIN commerce.orders o ON o.id = p.order_id
WHERE p.created_at >= now() - interval '45 days'
  AND o.channel IN ('web', 'ios', 'android')
GROUP BY 1, 2
ORDER BY 1 DESC, attempts DESC;

SELECT /* pgopt workload: q08_payment_failure_rate_daily */
    date_trunc('day', p.created_at)::date AS day,
    p.provider,
    count(*) AS attempts,
    count(*) FILTER (WHERE p.status = 'failed') AS failures,
    round((100.0 * count(*) FILTER (WHERE p.status = 'failed') / count(*))::numeric, 2) AS failure_pct,
    sum(p.amount_cents) FILTER (WHERE p.status = 'succeeded') AS captured_cents
FROM commerce.payments p
JOIN commerce.orders o ON o.id = p.order_id
WHERE p.created_at >= now() - interval '45 days'
  AND o.channel IN ('web', 'ios', 'android')
GROUP BY 1, 2
ORDER BY 1 DESC, attempts DESC;

SELECT /* pgopt workload: q08_payment_failure_rate_daily */
    date_trunc('day', p.created_at)::date AS day,
    p.provider,
    count(*) AS attempts,
    count(*) FILTER (WHERE p.status = 'failed') AS failures,
    round((100.0 * count(*) FILTER (WHERE p.status = 'failed') / count(*))::numeric, 2) AS failure_pct,
    sum(p.amount_cents) FILTER (WHERE p.status = 'succeeded') AS captured_cents
FROM commerce.payments p
JOIN commerce.orders o ON o.id = p.order_id
WHERE p.created_at >= now() - interval '45 days'
  AND o.channel IN ('web', 'ios', 'android')
GROUP BY 1, 2
ORDER BY 1 DESC, attempts DESC;

SELECT /* pgopt workload: q08_payment_failure_rate_daily */
    date_trunc('day', p.created_at)::date AS day,
    p.provider,
    count(*) AS attempts,
    count(*) FILTER (WHERE p.status = 'failed') AS failures,
    round((100.0 * count(*) FILTER (WHERE p.status = 'failed') / count(*))::numeric, 2) AS failure_pct,
    sum(p.amount_cents) FILTER (WHERE p.status = 'succeeded') AS captured_cents
FROM commerce.payments p
JOIN commerce.orders o ON o.id = p.order_id
WHERE p.created_at >= now() - interval '45 days'
  AND o.channel IN ('web', 'ios', 'android')
GROUP BY 1, 2
ORDER BY 1 DESC, attempts DESC;

SELECT /* pgopt workload: q08_payment_failure_rate_daily */
    date_trunc('day', p.created_at)::date AS day,
    p.provider,
    count(*) AS attempts,
    count(*) FILTER (WHERE p.status = 'failed') AS failures,
    round((100.0 * count(*) FILTER (WHERE p.status = 'failed') / count(*))::numeric, 2) AS failure_pct,
    sum(p.amount_cents) FILTER (WHERE p.status = 'succeeded') AS captured_cents
FROM commerce.payments p
JOIN commerce.orders o ON o.id = p.order_id
WHERE p.created_at >= now() - interval '45 days'
  AND o.channel IN ('web', 'ios', 'android')
GROUP BY 1, 2
ORDER BY 1 DESC, attempts DESC;

SELECT /* pgopt workload: q08_payment_failure_rate_daily */
    date_trunc('day', p.created_at)::date AS day,
    p.provider,
    count(*) AS attempts,
    count(*) FILTER (WHERE p.status = 'failed') AS failures,
    round((100.0 * count(*) FILTER (WHERE p.status = 'failed') / count(*))::numeric, 2) AS failure_pct,
    sum(p.amount_cents) FILTER (WHERE p.status = 'succeeded') AS captured_cents
FROM commerce.payments p
JOIN commerce.orders o ON o.id = p.order_id
WHERE p.created_at >= now() - interval '45 days'
  AND o.channel IN ('web', 'ios', 'android')
GROUP BY 1, 2
ORDER BY 1 DESC, attempts DESC;

SELECT /* pgopt workload: q08_payment_failure_rate_daily */
    date_trunc('day', p.created_at)::date AS day,
    p.provider,
    count(*) AS attempts,
    count(*) FILTER (WHERE p.status = 'failed') AS failures,
    round((100.0 * count(*) FILTER (WHERE p.status = 'failed') / count(*))::numeric, 2) AS failure_pct,
    sum(p.amount_cents) FILTER (WHERE p.status = 'succeeded') AS captured_cents
FROM commerce.payments p
JOIN commerce.orders o ON o.id = p.order_id
WHERE p.created_at >= now() - interval '45 days'
  AND o.channel IN ('web', 'ios', 'android')
GROUP BY 1, 2
ORDER BY 1 DESC, attempts DESC;

SELECT /* pgopt workload: q08_payment_failure_rate_daily */
    date_trunc('day', p.created_at)::date AS day,
    p.provider,
    count(*) AS attempts,
    count(*) FILTER (WHERE p.status = 'failed') AS failures,
    round((100.0 * count(*) FILTER (WHERE p.status = 'failed') / count(*))::numeric, 2) AS failure_pct,
    sum(p.amount_cents) FILTER (WHERE p.status = 'succeeded') AS captured_cents
FROM commerce.payments p
JOIN commerce.orders o ON o.id = p.order_id
WHERE p.created_at >= now() - interval '45 days'
  AND o.channel IN ('web', 'ios', 'android')
GROUP BY 1, 2
ORDER BY 1 DESC, attempts DESC;

SELECT /* pgopt workload: q08_payment_failure_rate_daily */
    date_trunc('day', p.created_at)::date AS day,
    p.provider,
    count(*) AS attempts,
    count(*) FILTER (WHERE p.status = 'failed') AS failures,
    round((100.0 * count(*) FILTER (WHERE p.status = 'failed') / count(*))::numeric, 2) AS failure_pct,
    sum(p.amount_cents) FILTER (WHERE p.status = 'succeeded') AS captured_cents
FROM commerce.payments p
JOIN commerce.orders o ON o.id = p.order_id
WHERE p.created_at >= now() - interval '45 days'
  AND o.channel IN ('web', 'ios', 'android')
GROUP BY 1, 2
ORDER BY 1 DESC, attempts DESC;

SELECT /* pgopt workload: q09_payment_retry_churn */
    count(*) AS retried_orders,
    count(*) FILTER (WHERE p2.status = 'succeeded') AS recovered_orders,
    count(*) FILTER (WHERE p2.status = 'failed') AS abandoned_orders,
    round(avg(p2.amount_cents)) AS avg_amount_cents
FROM commerce.payments p1
JOIN commerce.orders o ON o.id = p1.order_id
JOIN commerce.payments p2 ON p2.order_id = p1.order_id AND p2.attempt_no = 2
WHERE p1.attempt_no = 1
  AND p1.status = 'failed'
  AND o.placed_at >= now() - interval '180 days';

SELECT /* pgopt workload: q09_payment_retry_churn */
    count(*) AS retried_orders,
    count(*) FILTER (WHERE p2.status = 'succeeded') AS recovered_orders,
    count(*) FILTER (WHERE p2.status = 'failed') AS abandoned_orders,
    round(avg(p2.amount_cents)) AS avg_amount_cents
FROM commerce.payments p1
JOIN commerce.orders o ON o.id = p1.order_id
JOIN commerce.payments p2 ON p2.order_id = p1.order_id AND p2.attempt_no = 2
WHERE p1.attempt_no = 1
  AND p1.status = 'failed'
  AND o.placed_at >= now() - interval '180 days';

SELECT /* pgopt workload: q09_payment_retry_churn */
    count(*) AS retried_orders,
    count(*) FILTER (WHERE p2.status = 'succeeded') AS recovered_orders,
    count(*) FILTER (WHERE p2.status = 'failed') AS abandoned_orders,
    round(avg(p2.amount_cents)) AS avg_amount_cents
FROM commerce.payments p1
JOIN commerce.orders o ON o.id = p1.order_id
JOIN commerce.payments p2 ON p2.order_id = p1.order_id AND p2.attempt_no = 2
WHERE p1.attempt_no = 1
  AND p1.status = 'failed'
  AND o.placed_at >= now() - interval '180 days';

SELECT /* pgopt workload: q09_payment_retry_churn */
    count(*) AS retried_orders,
    count(*) FILTER (WHERE p2.status = 'succeeded') AS recovered_orders,
    count(*) FILTER (WHERE p2.status = 'failed') AS abandoned_orders,
    round(avg(p2.amount_cents)) AS avg_amount_cents
FROM commerce.payments p1
JOIN commerce.orders o ON o.id = p1.order_id
JOIN commerce.payments p2 ON p2.order_id = p1.order_id AND p2.attempt_no = 2
WHERE p1.attempt_no = 1
  AND p1.status = 'failed'
  AND o.placed_at >= now() - interval '180 days';

SELECT /* pgopt workload: q09_payment_retry_churn */
    count(*) AS retried_orders,
    count(*) FILTER (WHERE p2.status = 'succeeded') AS recovered_orders,
    count(*) FILTER (WHERE p2.status = 'failed') AS abandoned_orders,
    round(avg(p2.amount_cents)) AS avg_amount_cents
FROM commerce.payments p1
JOIN commerce.orders o ON o.id = p1.order_id
JOIN commerce.payments p2 ON p2.order_id = p1.order_id AND p2.attempt_no = 2
WHERE p1.attempt_no = 1
  AND p1.status = 'failed'
  AND o.placed_at >= now() - interval '180 days';

SELECT /* pgopt workload: q09_payment_retry_churn */
    count(*) AS retried_orders,
    count(*) FILTER (WHERE p2.status = 'succeeded') AS recovered_orders,
    count(*) FILTER (WHERE p2.status = 'failed') AS abandoned_orders,
    round(avg(p2.amount_cents)) AS avg_amount_cents
FROM commerce.payments p1
JOIN commerce.orders o ON o.id = p1.order_id
JOIN commerce.payments p2 ON p2.order_id = p1.order_id AND p2.attempt_no = 2
WHERE p1.attempt_no = 1
  AND p1.status = 'failed'
  AND o.placed_at >= now() - interval '180 days';

SELECT /* pgopt workload: q09_payment_retry_churn */
    count(*) AS retried_orders,
    count(*) FILTER (WHERE p2.status = 'succeeded') AS recovered_orders,
    count(*) FILTER (WHERE p2.status = 'failed') AS abandoned_orders,
    round(avg(p2.amount_cents)) AS avg_amount_cents
FROM commerce.payments p1
JOIN commerce.orders o ON o.id = p1.order_id
JOIN commerce.payments p2 ON p2.order_id = p1.order_id AND p2.attempt_no = 2
WHERE p1.attempt_no = 1
  AND p1.status = 'failed'
  AND o.placed_at >= now() - interval '180 days';

SELECT /* pgopt workload: q09_payment_retry_churn */
    count(*) AS retried_orders,
    count(*) FILTER (WHERE p2.status = 'succeeded') AS recovered_orders,
    count(*) FILTER (WHERE p2.status = 'failed') AS abandoned_orders,
    round(avg(p2.amount_cents)) AS avg_amount_cents
FROM commerce.payments p1
JOIN commerce.orders o ON o.id = p1.order_id
JOIN commerce.payments p2 ON p2.order_id = p1.order_id AND p2.attempt_no = 2
WHERE p1.attempt_no = 1
  AND p1.status = 'failed'
  AND o.placed_at >= now() - interval '180 days';

SELECT /* pgopt workload: q10_refund_exposure_by_tenant */
    t.slug,
    t.plan,
    sum(r.refund_count) AS refund_count,
    sum(r.refunded_cents) AS refunded_cents,
    sum(o.total_cents) AS gross_cents,
    round((100.0 * sum(r.refunded_cents) / nullif(sum(o.total_cents), 0))::numeric, 2) AS refund_pct,
    (SELECT sum(r2.amount_cents)
       FROM commerce.refunds r2
       JOIN commerce.orders o2 ON o2.id = r2.order_id
      WHERE o2.tenant_id = t.id
        AND r2.created_at >= date_trunc('month', now())) AS refunded_this_month_cents
FROM (
    SELECT order_id, count(*) AS refund_count, sum(amount_cents) AS refunded_cents
    FROM commerce.refunds
    WHERE created_at >= now() - interval '180 days'
    GROUP BY order_id
) r
JOIN commerce.orders o ON o.id = r.order_id
JOIN commerce.tenants t ON t.id = o.tenant_id
GROUP BY t.id, t.slug, t.plan
ORDER BY refunded_cents DESC
LIMIT 40;

SELECT /* pgopt workload: q10_refund_exposure_by_tenant */
    t.slug,
    t.plan,
    sum(r.refund_count) AS refund_count,
    sum(r.refunded_cents) AS refunded_cents,
    sum(o.total_cents) AS gross_cents,
    round((100.0 * sum(r.refunded_cents) / nullif(sum(o.total_cents), 0))::numeric, 2) AS refund_pct,
    (SELECT sum(r2.amount_cents)
       FROM commerce.refunds r2
       JOIN commerce.orders o2 ON o2.id = r2.order_id
      WHERE o2.tenant_id = t.id
        AND r2.created_at >= date_trunc('month', now())) AS refunded_this_month_cents
FROM (
    SELECT order_id, count(*) AS refund_count, sum(amount_cents) AS refunded_cents
    FROM commerce.refunds
    WHERE created_at >= now() - interval '180 days'
    GROUP BY order_id
) r
JOIN commerce.orders o ON o.id = r.order_id
JOIN commerce.tenants t ON t.id = o.tenant_id
GROUP BY t.id, t.slug, t.plan
ORDER BY refunded_cents DESC
LIMIT 40;

SELECT /* pgopt workload: q10_refund_exposure_by_tenant */
    t.slug,
    t.plan,
    sum(r.refund_count) AS refund_count,
    sum(r.refunded_cents) AS refunded_cents,
    sum(o.total_cents) AS gross_cents,
    round((100.0 * sum(r.refunded_cents) / nullif(sum(o.total_cents), 0))::numeric, 2) AS refund_pct,
    (SELECT sum(r2.amount_cents)
       FROM commerce.refunds r2
       JOIN commerce.orders o2 ON o2.id = r2.order_id
      WHERE o2.tenant_id = t.id
        AND r2.created_at >= date_trunc('month', now())) AS refunded_this_month_cents
FROM (
    SELECT order_id, count(*) AS refund_count, sum(amount_cents) AS refunded_cents
    FROM commerce.refunds
    WHERE created_at >= now() - interval '180 days'
    GROUP BY order_id
) r
JOIN commerce.orders o ON o.id = r.order_id
JOIN commerce.tenants t ON t.id = o.tenant_id
GROUP BY t.id, t.slug, t.plan
ORDER BY refunded_cents DESC
LIMIT 40;

SELECT /* pgopt workload: q10_refund_exposure_by_tenant */
    t.slug,
    t.plan,
    sum(r.refund_count) AS refund_count,
    sum(r.refunded_cents) AS refunded_cents,
    sum(o.total_cents) AS gross_cents,
    round((100.0 * sum(r.refunded_cents) / nullif(sum(o.total_cents), 0))::numeric, 2) AS refund_pct,
    (SELECT sum(r2.amount_cents)
       FROM commerce.refunds r2
       JOIN commerce.orders o2 ON o2.id = r2.order_id
      WHERE o2.tenant_id = t.id
        AND r2.created_at >= date_trunc('month', now())) AS refunded_this_month_cents
FROM (
    SELECT order_id, count(*) AS refund_count, sum(amount_cents) AS refunded_cents
    FROM commerce.refunds
    WHERE created_at >= now() - interval '180 days'
    GROUP BY order_id
) r
JOIN commerce.orders o ON o.id = r.order_id
JOIN commerce.tenants t ON t.id = o.tenant_id
GROUP BY t.id, t.slug, t.plan
ORDER BY refunded_cents DESC
LIMIT 40;

SELECT /* pgopt workload: q11_lifecycle_funnel_30d */
    e.payload->>'source' AS source,
    count(DISTINCT e.payload->>'session_id') AS sessions,
    count(*) FILTER (WHERE e.event_type = 'order_created') AS orders_created,
    count(*) FILTER (WHERE e.event_type = 'payment_authorized') AS payments_authorized,
    count(*) FILTER (WHERE e.event_type = 'delivered') AS orders_delivered,
    count(*) FILTER (WHERE e.event_type = 'delivery_exception') AS delivery_exceptions
FROM commerce.order_events e
WHERE e.occurred_at >= now() - interval '30 days'
  AND e.payload @> '{"is_bot": false}'
  AND e.payload->'utm'->>'campaign' IN ('spring-sale', 'black-friday')
GROUP BY 1
ORDER BY orders_created DESC;

SELECT /* pgopt workload: q11_lifecycle_funnel_30d */
    e.payload->>'source' AS source,
    count(DISTINCT e.payload->>'session_id') AS sessions,
    count(*) FILTER (WHERE e.event_type = 'order_created') AS orders_created,
    count(*) FILTER (WHERE e.event_type = 'payment_authorized') AS payments_authorized,
    count(*) FILTER (WHERE e.event_type = 'delivered') AS orders_delivered,
    count(*) FILTER (WHERE e.event_type = 'delivery_exception') AS delivery_exceptions
FROM commerce.order_events e
WHERE e.occurred_at >= now() - interval '30 days'
  AND e.payload @> '{"is_bot": false}'
  AND e.payload->'utm'->>'campaign' IN ('spring-sale', 'black-friday')
GROUP BY 1
ORDER BY orders_created DESC;

SELECT /* pgopt workload: q11_lifecycle_funnel_30d */
    e.payload->>'source' AS source,
    count(DISTINCT e.payload->>'session_id') AS sessions,
    count(*) FILTER (WHERE e.event_type = 'order_created') AS orders_created,
    count(*) FILTER (WHERE e.event_type = 'payment_authorized') AS payments_authorized,
    count(*) FILTER (WHERE e.event_type = 'delivered') AS orders_delivered,
    count(*) FILTER (WHERE e.event_type = 'delivery_exception') AS delivery_exceptions
FROM commerce.order_events e
WHERE e.occurred_at >= now() - interval '30 days'
  AND e.payload @> '{"is_bot": false}'
  AND e.payload->'utm'->>'campaign' IN ('spring-sale', 'black-friday')
GROUP BY 1
ORDER BY orders_created DESC;

SELECT /* pgopt workload: q11_lifecycle_funnel_30d */
    e.payload->>'source' AS source,
    count(DISTINCT e.payload->>'session_id') AS sessions,
    count(*) FILTER (WHERE e.event_type = 'order_created') AS orders_created,
    count(*) FILTER (WHERE e.event_type = 'payment_authorized') AS payments_authorized,
    count(*) FILTER (WHERE e.event_type = 'delivered') AS orders_delivered,
    count(*) FILTER (WHERE e.event_type = 'delivery_exception') AS delivery_exceptions
FROM commerce.order_events e
WHERE e.occurred_at >= now() - interval '30 days'
  AND e.payload @> '{"is_bot": false}'
  AND e.payload->'utm'->>'campaign' IN ('spring-sale', 'black-friday')
GROUP BY 1
ORDER BY orders_created DESC;

SELECT /* pgopt workload: q11_lifecycle_funnel_30d */
    e.payload->>'source' AS source,
    count(DISTINCT e.payload->>'session_id') AS sessions,
    count(*) FILTER (WHERE e.event_type = 'order_created') AS orders_created,
    count(*) FILTER (WHERE e.event_type = 'payment_authorized') AS payments_authorized,
    count(*) FILTER (WHERE e.event_type = 'delivered') AS orders_delivered,
    count(*) FILTER (WHERE e.event_type = 'delivery_exception') AS delivery_exceptions
FROM commerce.order_events e
WHERE e.occurred_at >= now() - interval '30 days'
  AND e.payload @> '{"is_bot": false}'
  AND e.payload->'utm'->>'campaign' IN ('spring-sale', 'black-friday')
GROUP BY 1
ORDER BY orders_created DESC;

SELECT /* pgopt workload: q11_lifecycle_funnel_30d */
    e.payload->>'source' AS source,
    count(DISTINCT e.payload->>'session_id') AS sessions,
    count(*) FILTER (WHERE e.event_type = 'order_created') AS orders_created,
    count(*) FILTER (WHERE e.event_type = 'payment_authorized') AS payments_authorized,
    count(*) FILTER (WHERE e.event_type = 'delivered') AS orders_delivered,
    count(*) FILTER (WHERE e.event_type = 'delivery_exception') AS delivery_exceptions
FROM commerce.order_events e
WHERE e.occurred_at >= now() - interval '30 days'
  AND e.payload @> '{"is_bot": false}'
  AND e.payload->'utm'->>'campaign' IN ('spring-sale', 'black-friday')
GROUP BY 1
ORDER BY orders_created DESC;

SELECT /* pgopt workload: q11_lifecycle_funnel_30d */
    e.payload->>'source' AS source,
    count(DISTINCT e.payload->>'session_id') AS sessions,
    count(*) FILTER (WHERE e.event_type = 'order_created') AS orders_created,
    count(*) FILTER (WHERE e.event_type = 'payment_authorized') AS payments_authorized,
    count(*) FILTER (WHERE e.event_type = 'delivered') AS orders_delivered,
    count(*) FILTER (WHERE e.event_type = 'delivery_exception') AS delivery_exceptions
FROM commerce.order_events e
WHERE e.occurred_at >= now() - interval '30 days'
  AND e.payload @> '{"is_bot": false}'
  AND e.payload->'utm'->>'campaign' IN ('spring-sale', 'black-friday')
GROUP BY 1
ORDER BY orders_created DESC;

SELECT /* pgopt workload: q11_lifecycle_funnel_30d */
    e.payload->>'source' AS source,
    count(DISTINCT e.payload->>'session_id') AS sessions,
    count(*) FILTER (WHERE e.event_type = 'order_created') AS orders_created,
    count(*) FILTER (WHERE e.event_type = 'payment_authorized') AS payments_authorized,
    count(*) FILTER (WHERE e.event_type = 'delivered') AS orders_delivered,
    count(*) FILTER (WHERE e.event_type = 'delivery_exception') AS delivery_exceptions
FROM commerce.order_events e
WHERE e.occurred_at >= now() - interval '30 days'
  AND e.payload @> '{"is_bot": false}'
  AND e.payload->'utm'->>'campaign' IN ('spring-sale', 'black-friday')
GROUP BY 1
ORDER BY orders_created DESC;

SELECT /* pgopt workload: q11_lifecycle_funnel_30d */
    e.payload->>'source' AS source,
    count(DISTINCT e.payload->>'session_id') AS sessions,
    count(*) FILTER (WHERE e.event_type = 'order_created') AS orders_created,
    count(*) FILTER (WHERE e.event_type = 'payment_authorized') AS payments_authorized,
    count(*) FILTER (WHERE e.event_type = 'delivered') AS orders_delivered,
    count(*) FILTER (WHERE e.event_type = 'delivery_exception') AS delivery_exceptions
FROM commerce.order_events e
WHERE e.occurred_at >= now() - interval '30 days'
  AND e.payload @> '{"is_bot": false}'
  AND e.payload->'utm'->>'campaign' IN ('spring-sale', 'black-friday')
GROUP BY 1
ORDER BY orders_created DESC;

SELECT /* pgopt workload: q11_lifecycle_funnel_30d */
    e.payload->>'source' AS source,
    count(DISTINCT e.payload->>'session_id') AS sessions,
    count(*) FILTER (WHERE e.event_type = 'order_created') AS orders_created,
    count(*) FILTER (WHERE e.event_type = 'payment_authorized') AS payments_authorized,
    count(*) FILTER (WHERE e.event_type = 'delivered') AS orders_delivered,
    count(*) FILTER (WHERE e.event_type = 'delivery_exception') AS delivery_exceptions
FROM commerce.order_events e
WHERE e.occurred_at >= now() - interval '30 days'
  AND e.payload @> '{"is_bot": false}'
  AND e.payload->'utm'->>'campaign' IN ('spring-sale', 'black-friday')
GROUP BY 1
ORDER BY orders_created DESC;

SELECT /* pgopt workload: q11_lifecycle_funnel_30d */
    e.payload->>'source' AS source,
    count(DISTINCT e.payload->>'session_id') AS sessions,
    count(*) FILTER (WHERE e.event_type = 'order_created') AS orders_created,
    count(*) FILTER (WHERE e.event_type = 'payment_authorized') AS payments_authorized,
    count(*) FILTER (WHERE e.event_type = 'delivered') AS orders_delivered,
    count(*) FILTER (WHERE e.event_type = 'delivery_exception') AS delivery_exceptions
FROM commerce.order_events e
WHERE e.occurred_at >= now() - interval '30 days'
  AND e.payload @> '{"is_bot": false}'
  AND e.payload->'utm'->>'campaign' IN ('spring-sale', 'black-friday')
GROUP BY 1
ORDER BY orders_created DESC;

SELECT /* pgopt workload: q11_lifecycle_funnel_30d */
    e.payload->>'source' AS source,
    count(DISTINCT e.payload->>'session_id') AS sessions,
    count(*) FILTER (WHERE e.event_type = 'order_created') AS orders_created,
    count(*) FILTER (WHERE e.event_type = 'payment_authorized') AS payments_authorized,
    count(*) FILTER (WHERE e.event_type = 'delivered') AS orders_delivered,
    count(*) FILTER (WHERE e.event_type = 'delivery_exception') AS delivery_exceptions
FROM commerce.order_events e
WHERE e.occurred_at >= now() - interval '30 days'
  AND e.payload @> '{"is_bot": false}'
  AND e.payload->'utm'->>'campaign' IN ('spring-sale', 'black-friday')
GROUP BY 1
ORDER BY orders_created DESC;

SELECT /* pgopt workload: q11_lifecycle_funnel_30d */
    e.payload->>'source' AS source,
    count(DISTINCT e.payload->>'session_id') AS sessions,
    count(*) FILTER (WHERE e.event_type = 'order_created') AS orders_created,
    count(*) FILTER (WHERE e.event_type = 'payment_authorized') AS payments_authorized,
    count(*) FILTER (WHERE e.event_type = 'delivered') AS orders_delivered,
    count(*) FILTER (WHERE e.event_type = 'delivery_exception') AS delivery_exceptions
FROM commerce.order_events e
WHERE e.occurred_at >= now() - interval '30 days'
  AND e.payload @> '{"is_bot": false}'
  AND e.payload->'utm'->>'campaign' IN ('spring-sale', 'black-friday')
GROUP BY 1
ORDER BY orders_created DESC;

SELECT /* pgopt workload: q11_lifecycle_funnel_30d */
    e.payload->>'source' AS source,
    count(DISTINCT e.payload->>'session_id') AS sessions,
    count(*) FILTER (WHERE e.event_type = 'order_created') AS orders_created,
    count(*) FILTER (WHERE e.event_type = 'payment_authorized') AS payments_authorized,
    count(*) FILTER (WHERE e.event_type = 'delivered') AS orders_delivered,
    count(*) FILTER (WHERE e.event_type = 'delivery_exception') AS delivery_exceptions
FROM commerce.order_events e
WHERE e.occurred_at >= now() - interval '30 days'
  AND e.payload @> '{"is_bot": false}'
  AND e.payload->'utm'->>'campaign' IN ('spring-sale', 'black-friday')
GROUP BY 1
ORDER BY orders_created DESC;

SELECT /* pgopt workload: q11_lifecycle_funnel_30d */
    e.payload->>'source' AS source,
    count(DISTINCT e.payload->>'session_id') AS sessions,
    count(*) FILTER (WHERE e.event_type = 'order_created') AS orders_created,
    count(*) FILTER (WHERE e.event_type = 'payment_authorized') AS payments_authorized,
    count(*) FILTER (WHERE e.event_type = 'delivered') AS orders_delivered,
    count(*) FILTER (WHERE e.event_type = 'delivery_exception') AS delivery_exceptions
FROM commerce.order_events e
WHERE e.occurred_at >= now() - interval '30 days'
  AND e.payload @> '{"is_bot": false}'
  AND e.payload->'utm'->>'campaign' IN ('spring-sale', 'black-friday')
GROUP BY 1
ORDER BY orders_created DESC;

SELECT /* pgopt workload: q11_lifecycle_funnel_30d */
    e.payload->>'source' AS source,
    count(DISTINCT e.payload->>'session_id') AS sessions,
    count(*) FILTER (WHERE e.event_type = 'order_created') AS orders_created,
    count(*) FILTER (WHERE e.event_type = 'payment_authorized') AS payments_authorized,
    count(*) FILTER (WHERE e.event_type = 'delivered') AS orders_delivered,
    count(*) FILTER (WHERE e.event_type = 'delivery_exception') AS delivery_exceptions
FROM commerce.order_events e
WHERE e.occurred_at >= now() - interval '30 days'
  AND e.payload @> '{"is_bot": false}'
  AND e.payload->'utm'->>'campaign' IN ('spring-sale', 'black-friday')
GROUP BY 1
ORDER BY orders_created DESC;

SELECT /* pgopt workload: q12_campaign_attribution */
    e.payload->'utm'->>'campaign' AS campaign,
    e.payload->'utm'->>'medium' AS medium,
    count(*) AS events,
    count(DISTINCT e.order_id) AS orders,
    min(e.occurred_at) AS first_seen,
    max(e.occurred_at) AS last_seen
FROM commerce.order_events e
WHERE e.occurred_at >= now() - interval '90 days'
  AND e.event_type = 'order_created'
  AND jsonb_exists(e.payload, 'utm')
  AND e.payload->>'device' <> 'tablet'
GROUP BY 1, 2
ORDER BY orders DESC
LIMIT 50;

SELECT /* pgopt workload: q12_campaign_attribution */
    e.payload->'utm'->>'campaign' AS campaign,
    e.payload->'utm'->>'medium' AS medium,
    count(*) AS events,
    count(DISTINCT e.order_id) AS orders,
    min(e.occurred_at) AS first_seen,
    max(e.occurred_at) AS last_seen
FROM commerce.order_events e
WHERE e.occurred_at >= now() - interval '90 days'
  AND e.event_type = 'order_created'
  AND jsonb_exists(e.payload, 'utm')
  AND e.payload->>'device' <> 'tablet'
GROUP BY 1, 2
ORDER BY orders DESC
LIMIT 50;

SELECT /* pgopt workload: q12_campaign_attribution */
    e.payload->'utm'->>'campaign' AS campaign,
    e.payload->'utm'->>'medium' AS medium,
    count(*) AS events,
    count(DISTINCT e.order_id) AS orders,
    min(e.occurred_at) AS first_seen,
    max(e.occurred_at) AS last_seen
FROM commerce.order_events e
WHERE e.occurred_at >= now() - interval '90 days'
  AND e.event_type = 'order_created'
  AND jsonb_exists(e.payload, 'utm')
  AND e.payload->>'device' <> 'tablet'
GROUP BY 1, 2
ORDER BY orders DESC
LIMIT 50;

SELECT /* pgopt workload: q12_campaign_attribution */
    e.payload->'utm'->>'campaign' AS campaign,
    e.payload->'utm'->>'medium' AS medium,
    count(*) AS events,
    count(DISTINCT e.order_id) AS orders,
    min(e.occurred_at) AS first_seen,
    max(e.occurred_at) AS last_seen
FROM commerce.order_events e
WHERE e.occurred_at >= now() - interval '90 days'
  AND e.event_type = 'order_created'
  AND jsonb_exists(e.payload, 'utm')
  AND e.payload->>'device' <> 'tablet'
GROUP BY 1, 2
ORDER BY orders DESC
LIMIT 50;

SELECT /* pgopt workload: q12_campaign_attribution */
    e.payload->'utm'->>'campaign' AS campaign,
    e.payload->'utm'->>'medium' AS medium,
    count(*) AS events,
    count(DISTINCT e.order_id) AS orders,
    min(e.occurred_at) AS first_seen,
    max(e.occurred_at) AS last_seen
FROM commerce.order_events e
WHERE e.occurred_at >= now() - interval '90 days'
  AND e.event_type = 'order_created'
  AND jsonb_exists(e.payload, 'utm')
  AND e.payload->>'device' <> 'tablet'
GROUP BY 1, 2
ORDER BY orders DESC
LIMIT 50;

SELECT /* pgopt workload: q12_campaign_attribution */
    e.payload->'utm'->>'campaign' AS campaign,
    e.payload->'utm'->>'medium' AS medium,
    count(*) AS events,
    count(DISTINCT e.order_id) AS orders,
    min(e.occurred_at) AS first_seen,
    max(e.occurred_at) AS last_seen
FROM commerce.order_events e
WHERE e.occurred_at >= now() - interval '90 days'
  AND e.event_type = 'order_created'
  AND jsonb_exists(e.payload, 'utm')
  AND e.payload->>'device' <> 'tablet'
GROUP BY 1, 2
ORDER BY orders DESC
LIMIT 50;

SELECT /* pgopt workload: q12_campaign_attribution */
    e.payload->'utm'->>'campaign' AS campaign,
    e.payload->'utm'->>'medium' AS medium,
    count(*) AS events,
    count(DISTINCT e.order_id) AS orders,
    min(e.occurred_at) AS first_seen,
    max(e.occurred_at) AS last_seen
FROM commerce.order_events e
WHERE e.occurred_at >= now() - interval '90 days'
  AND e.event_type = 'order_created'
  AND jsonb_exists(e.payload, 'utm')
  AND e.payload->>'device' <> 'tablet'
GROUP BY 1, 2
ORDER BY orders DESC
LIMIT 50;

SELECT /* pgopt workload: q12_campaign_attribution */
    e.payload->'utm'->>'campaign' AS campaign,
    e.payload->'utm'->>'medium' AS medium,
    count(*) AS events,
    count(DISTINCT e.order_id) AS orders,
    min(e.occurred_at) AS first_seen,
    max(e.occurred_at) AS last_seen
FROM commerce.order_events e
WHERE e.occurred_at >= now() - interval '90 days'
  AND e.event_type = 'order_created'
  AND jsonb_exists(e.payload, 'utm')
  AND e.payload->>'device' <> 'tablet'
GROUP BY 1, 2
ORDER BY orders DESC
LIMIT 50;

SELECT /* pgopt workload: q13_cross_category_buyers */
    o.id,
    o.order_number,
    o.total_cents,
    o.placed_at
FROM commerce.orders o
JOIN commerce.tenants t ON t.id = o.tenant_id
WHERE t.slug = 'orbit-electronics-10'
  AND o.placed_at >= now() - interval '120 days'
  AND EXISTS (
        SELECT 1
          FROM commerce.order_items oi
          JOIN commerce.products p ON p.id = oi.product_id
         WHERE oi.order_id = o.id
           AND p.category = 'electronics')
  AND EXISTS (
        SELECT 1
          FROM commerce.order_items oi2
          JOIN commerce.products p2 ON p2.id = oi2.product_id
         WHERE oi2.order_id = o.id
           AND p2.category = 'apparel')
ORDER BY o.placed_at DESC
LIMIT 200;

SELECT /* pgopt workload: q13_cross_category_buyers */
    o.id,
    o.order_number,
    o.total_cents,
    o.placed_at
FROM commerce.orders o
JOIN commerce.tenants t ON t.id = o.tenant_id
WHERE t.slug = 'orbit-electronics-10'
  AND o.placed_at >= now() - interval '120 days'
  AND EXISTS (
        SELECT 1
          FROM commerce.order_items oi
          JOIN commerce.products p ON p.id = oi.product_id
         WHERE oi.order_id = o.id
           AND p.category = 'electronics')
  AND EXISTS (
        SELECT 1
          FROM commerce.order_items oi2
          JOIN commerce.products p2 ON p2.id = oi2.product_id
         WHERE oi2.order_id = o.id
           AND p2.category = 'apparel')
ORDER BY o.placed_at DESC
LIMIT 200;

SELECT /* pgopt workload: q13_cross_category_buyers */
    o.id,
    o.order_number,
    o.total_cents,
    o.placed_at
FROM commerce.orders o
JOIN commerce.tenants t ON t.id = o.tenant_id
WHERE t.slug = 'orbit-electronics-10'
  AND o.placed_at >= now() - interval '120 days'
  AND EXISTS (
        SELECT 1
          FROM commerce.order_items oi
          JOIN commerce.products p ON p.id = oi.product_id
         WHERE oi.order_id = o.id
           AND p.category = 'electronics')
  AND EXISTS (
        SELECT 1
          FROM commerce.order_items oi2
          JOIN commerce.products p2 ON p2.id = oi2.product_id
         WHERE oi2.order_id = o.id
           AND p2.category = 'apparel')
ORDER BY o.placed_at DESC
LIMIT 200;

SELECT /* pgopt workload: q13_cross_category_buyers */
    o.id,
    o.order_number,
    o.total_cents,
    o.placed_at
FROM commerce.orders o
JOIN commerce.tenants t ON t.id = o.tenant_id
WHERE t.slug = 'orbit-electronics-10'
  AND o.placed_at >= now() - interval '120 days'
  AND EXISTS (
        SELECT 1
          FROM commerce.order_items oi
          JOIN commerce.products p ON p.id = oi.product_id
         WHERE oi.order_id = o.id
           AND p.category = 'electronics')
  AND EXISTS (
        SELECT 1
          FROM commerce.order_items oi2
          JOIN commerce.products p2 ON p2.id = oi2.product_id
         WHERE oi2.order_id = o.id
           AND p2.category = 'apparel')
ORDER BY o.placed_at DESC
LIMIT 200;

SELECT /* pgopt workload: q13_cross_category_buyers */
    o.id,
    o.order_number,
    o.total_cents,
    o.placed_at
FROM commerce.orders o
JOIN commerce.tenants t ON t.id = o.tenant_id
WHERE t.slug = 'orbit-electronics-10'
  AND o.placed_at >= now() - interval '120 days'
  AND EXISTS (
        SELECT 1
          FROM commerce.order_items oi
          JOIN commerce.products p ON p.id = oi.product_id
         WHERE oi.order_id = o.id
           AND p.category = 'electronics')
  AND EXISTS (
        SELECT 1
          FROM commerce.order_items oi2
          JOIN commerce.products p2 ON p2.id = oi2.product_id
         WHERE oi2.order_id = o.id
           AND p2.category = 'apparel')
ORDER BY o.placed_at DESC
LIMIT 200;

SELECT /* pgopt workload: q13_cross_category_buyers */
    o.id,
    o.order_number,
    o.total_cents,
    o.placed_at
FROM commerce.orders o
JOIN commerce.tenants t ON t.id = o.tenant_id
WHERE t.slug = 'orbit-electronics-10'
  AND o.placed_at >= now() - interval '120 days'
  AND EXISTS (
        SELECT 1
          FROM commerce.order_items oi
          JOIN commerce.products p ON p.id = oi.product_id
         WHERE oi.order_id = o.id
           AND p.category = 'electronics')
  AND EXISTS (
        SELECT 1
          FROM commerce.order_items oi2
          JOIN commerce.products p2 ON p2.id = oi2.product_id
         WHERE oi2.order_id = o.id
           AND p2.category = 'apparel')
ORDER BY o.placed_at DESC
LIMIT 200;

SELECT /* pgopt workload: q14_inventory_movement_flow */
    m.movement_type,
    count(*) AS movements,
    sum(m.quantity_delta) AS net_units,
    count(DISTINCT m.product_id) AS products,
    min(m.occurred_at) AS first_at,
    max(m.occurred_at) AS last_at
FROM commerce.inventory_movements m
JOIN commerce.warehouses w ON w.id = m.warehouse_id
WHERE w.tenant_id = (SELECT id FROM commerce.tenants WHERE slug = 'foundry-supply-05')
  AND m.occurred_at >= now() - interval '60 days'
GROUP BY 1
ORDER BY movements DESC;

SELECT /* pgopt workload: q14_inventory_movement_flow */
    m.movement_type,
    count(*) AS movements,
    sum(m.quantity_delta) AS net_units,
    count(DISTINCT m.product_id) AS products,
    min(m.occurred_at) AS first_at,
    max(m.occurred_at) AS last_at
FROM commerce.inventory_movements m
JOIN commerce.warehouses w ON w.id = m.warehouse_id
WHERE w.tenant_id = (SELECT id FROM commerce.tenants WHERE slug = 'foundry-supply-05')
  AND m.occurred_at >= now() - interval '60 days'
GROUP BY 1
ORDER BY movements DESC;

SELECT /* pgopt workload: q14_inventory_movement_flow */
    m.movement_type,
    count(*) AS movements,
    sum(m.quantity_delta) AS net_units,
    count(DISTINCT m.product_id) AS products,
    min(m.occurred_at) AS first_at,
    max(m.occurred_at) AS last_at
FROM commerce.inventory_movements m
JOIN commerce.warehouses w ON w.id = m.warehouse_id
WHERE w.tenant_id = (SELECT id FROM commerce.tenants WHERE slug = 'foundry-supply-05')
  AND m.occurred_at >= now() - interval '60 days'
GROUP BY 1
ORDER BY movements DESC;

SELECT /* pgopt workload: q14_inventory_movement_flow */
    m.movement_type,
    count(*) AS movements,
    sum(m.quantity_delta) AS net_units,
    count(DISTINCT m.product_id) AS products,
    min(m.occurred_at) AS first_at,
    max(m.occurred_at) AS last_at
FROM commerce.inventory_movements m
JOIN commerce.warehouses w ON w.id = m.warehouse_id
WHERE w.tenant_id = (SELECT id FROM commerce.tenants WHERE slug = 'foundry-supply-05')
  AND m.occurred_at >= now() - interval '60 days'
GROUP BY 1
ORDER BY movements DESC;

SELECT /* pgopt workload: q14_inventory_movement_flow */
    m.movement_type,
    count(*) AS movements,
    sum(m.quantity_delta) AS net_units,
    count(DISTINCT m.product_id) AS products,
    min(m.occurred_at) AS first_at,
    max(m.occurred_at) AS last_at
FROM commerce.inventory_movements m
JOIN commerce.warehouses w ON w.id = m.warehouse_id
WHERE w.tenant_id = (SELECT id FROM commerce.tenants WHERE slug = 'foundry-supply-05')
  AND m.occurred_at >= now() - interval '60 days'
GROUP BY 1
ORDER BY movements DESC;

SELECT /* pgopt workload: q14_inventory_movement_flow */
    m.movement_type,
    count(*) AS movements,
    sum(m.quantity_delta) AS net_units,
    count(DISTINCT m.product_id) AS products,
    min(m.occurred_at) AS first_at,
    max(m.occurred_at) AS last_at
FROM commerce.inventory_movements m
JOIN commerce.warehouses w ON w.id = m.warehouse_id
WHERE w.tenant_id = (SELECT id FROM commerce.tenants WHERE slug = 'foundry-supply-05')
  AND m.occurred_at >= now() - interval '60 days'
GROUP BY 1
ORDER BY movements DESC;

SELECT /* pgopt workload: q14_inventory_movement_flow */
    m.movement_type,
    count(*) AS movements,
    sum(m.quantity_delta) AS net_units,
    count(DISTINCT m.product_id) AS products,
    min(m.occurred_at) AS first_at,
    max(m.occurred_at) AS last_at
FROM commerce.inventory_movements m
JOIN commerce.warehouses w ON w.id = m.warehouse_id
WHERE w.tenant_id = (SELECT id FROM commerce.tenants WHERE slug = 'foundry-supply-05')
  AND m.occurred_at >= now() - interval '60 days'
GROUP BY 1
ORDER BY movements DESC;

SELECT /* pgopt workload: q14_inventory_movement_flow */
    m.movement_type,
    count(*) AS movements,
    sum(m.quantity_delta) AS net_units,
    count(DISTINCT m.product_id) AS products,
    min(m.occurred_at) AS first_at,
    max(m.occurred_at) AS last_at
FROM commerce.inventory_movements m
JOIN commerce.warehouses w ON w.id = m.warehouse_id
WHERE w.tenant_id = (SELECT id FROM commerce.tenants WHERE slug = 'foundry-supply-05')
  AND m.occurred_at >= now() - interval '60 days'
GROUP BY 1
ORDER BY movements DESC;

SELECT /* pgopt workload: q14_inventory_movement_flow */
    m.movement_type,
    count(*) AS movements,
    sum(m.quantity_delta) AS net_units,
    count(DISTINCT m.product_id) AS products,
    min(m.occurred_at) AS first_at,
    max(m.occurred_at) AS last_at
FROM commerce.inventory_movements m
JOIN commerce.warehouses w ON w.id = m.warehouse_id
WHERE w.tenant_id = (SELECT id FROM commerce.tenants WHERE slug = 'foundry-supply-05')
  AND m.occurred_at >= now() - interval '60 days'
GROUP BY 1
ORDER BY movements DESC;

SELECT /* pgopt workload: q14_inventory_movement_flow */
    m.movement_type,
    count(*) AS movements,
    sum(m.quantity_delta) AS net_units,
    count(DISTINCT m.product_id) AS products,
    min(m.occurred_at) AS first_at,
    max(m.occurred_at) AS last_at
FROM commerce.inventory_movements m
JOIN commerce.warehouses w ON w.id = m.warehouse_id
WHERE w.tenant_id = (SELECT id FROM commerce.tenants WHERE slug = 'foundry-supply-05')
  AND m.occurred_at >= now() - interval '60 days'
GROUP BY 1
ORDER BY movements DESC;

SELECT /* pgopt workload: q15_warehouse_backlog */
    w.id,
    w.code,
    w.region,
    count(f.id) AS open_fulfillments,
    round((avg(extract(epoch FROM (now() - f.created_at)) / 3600.0))::numeric, 2) AS avg_age_hours,
    (SELECT count(*)
       FROM commerce.fulfillments f2
      WHERE f2.warehouse_id = w.id
        AND f2.status = 'delivered'
        AND f2.delivered_at >= now() - interval '7 days') AS delivered_7d
FROM commerce.warehouses w
LEFT JOIN commerce.fulfillments f
       ON f.warehouse_id = w.id
      AND f.status IN ('pending', 'packed')
WHERE w.tenant_id = (SELECT id FROM commerce.tenants WHERE slug = 'peak-outfitters-02')
GROUP BY w.id, w.code, w.region
ORDER BY open_fulfillments DESC, w.id
LIMIT 50;

SELECT /* pgopt workload: q15_warehouse_backlog */
    w.id,
    w.code,
    w.region,
    count(f.id) AS open_fulfillments,
    round((avg(extract(epoch FROM (now() - f.created_at)) / 3600.0))::numeric, 2) AS avg_age_hours,
    (SELECT count(*)
       FROM commerce.fulfillments f2
      WHERE f2.warehouse_id = w.id
        AND f2.status = 'delivered'
        AND f2.delivered_at >= now() - interval '7 days') AS delivered_7d
FROM commerce.warehouses w
LEFT JOIN commerce.fulfillments f
       ON f.warehouse_id = w.id
      AND f.status IN ('pending', 'packed')
WHERE w.tenant_id = (SELECT id FROM commerce.tenants WHERE slug = 'peak-outfitters-02')
GROUP BY w.id, w.code, w.region
ORDER BY open_fulfillments DESC, w.id
LIMIT 50;

SELECT /* pgopt workload: q15_warehouse_backlog */
    w.id,
    w.code,
    w.region,
    count(f.id) AS open_fulfillments,
    round((avg(extract(epoch FROM (now() - f.created_at)) / 3600.0))::numeric, 2) AS avg_age_hours,
    (SELECT count(*)
       FROM commerce.fulfillments f2
      WHERE f2.warehouse_id = w.id
        AND f2.status = 'delivered'
        AND f2.delivered_at >= now() - interval '7 days') AS delivered_7d
FROM commerce.warehouses w
LEFT JOIN commerce.fulfillments f
       ON f.warehouse_id = w.id
      AND f.status IN ('pending', 'packed')
WHERE w.tenant_id = (SELECT id FROM commerce.tenants WHERE slug = 'peak-outfitters-02')
GROUP BY w.id, w.code, w.region
ORDER BY open_fulfillments DESC, w.id
LIMIT 50;

SELECT /* pgopt workload: q15_warehouse_backlog */
    w.id,
    w.code,
    w.region,
    count(f.id) AS open_fulfillments,
    round((avg(extract(epoch FROM (now() - f.created_at)) / 3600.0))::numeric, 2) AS avg_age_hours,
    (SELECT count(*)
       FROM commerce.fulfillments f2
      WHERE f2.warehouse_id = w.id
        AND f2.status = 'delivered'
        AND f2.delivered_at >= now() - interval '7 days') AS delivered_7d
FROM commerce.warehouses w
LEFT JOIN commerce.fulfillments f
       ON f.warehouse_id = w.id
      AND f.status IN ('pending', 'packed')
WHERE w.tenant_id = (SELECT id FROM commerce.tenants WHERE slug = 'peak-outfitters-02')
GROUP BY w.id, w.code, w.region
ORDER BY open_fulfillments DESC, w.id
LIMIT 50;

SELECT /* pgopt workload: q15_warehouse_backlog */
    w.id,
    w.code,
    w.region,
    count(f.id) AS open_fulfillments,
    round((avg(extract(epoch FROM (now() - f.created_at)) / 3600.0))::numeric, 2) AS avg_age_hours,
    (SELECT count(*)
       FROM commerce.fulfillments f2
      WHERE f2.warehouse_id = w.id
        AND f2.status = 'delivered'
        AND f2.delivered_at >= now() - interval '7 days') AS delivered_7d
FROM commerce.warehouses w
LEFT JOIN commerce.fulfillments f
       ON f.warehouse_id = w.id
      AND f.status IN ('pending', 'packed')
WHERE w.tenant_id = (SELECT id FROM commerce.tenants WHERE slug = 'peak-outfitters-02')
GROUP BY w.id, w.code, w.region
ORDER BY open_fulfillments DESC, w.id
LIMIT 50;

SELECT /* pgopt workload: q15_warehouse_backlog */
    w.id,
    w.code,
    w.region,
    count(f.id) AS open_fulfillments,
    round((avg(extract(epoch FROM (now() - f.created_at)) / 3600.0))::numeric, 2) AS avg_age_hours,
    (SELECT count(*)
       FROM commerce.fulfillments f2
      WHERE f2.warehouse_id = w.id
        AND f2.status = 'delivered'
        AND f2.delivered_at >= now() - interval '7 days') AS delivered_7d
FROM commerce.warehouses w
LEFT JOIN commerce.fulfillments f
       ON f.warehouse_id = w.id
      AND f.status IN ('pending', 'packed')
WHERE w.tenant_id = (SELECT id FROM commerce.tenants WHERE slug = 'peak-outfitters-02')
GROUP BY w.id, w.code, w.region
ORDER BY open_fulfillments DESC, w.id
LIMIT 50;

SELECT /* pgopt workload: q15_warehouse_backlog */
    w.id,
    w.code,
    w.region,
    count(f.id) AS open_fulfillments,
    round((avg(extract(epoch FROM (now() - f.created_at)) / 3600.0))::numeric, 2) AS avg_age_hours,
    (SELECT count(*)
       FROM commerce.fulfillments f2
      WHERE f2.warehouse_id = w.id
        AND f2.status = 'delivered'
        AND f2.delivered_at >= now() - interval '7 days') AS delivered_7d
FROM commerce.warehouses w
LEFT JOIN commerce.fulfillments f
       ON f.warehouse_id = w.id
      AND f.status IN ('pending', 'packed')
WHERE w.tenant_id = (SELECT id FROM commerce.tenants WHERE slug = 'peak-outfitters-02')
GROUP BY w.id, w.code, w.region
ORDER BY open_fulfillments DESC, w.id
LIMIT 50;

SELECT /* pgopt workload: q15_warehouse_backlog */
    w.id,
    w.code,
    w.region,
    count(f.id) AS open_fulfillments,
    round((avg(extract(epoch FROM (now() - f.created_at)) / 3600.0))::numeric, 2) AS avg_age_hours,
    (SELECT count(*)
       FROM commerce.fulfillments f2
      WHERE f2.warehouse_id = w.id
        AND f2.status = 'delivered'
        AND f2.delivered_at >= now() - interval '7 days') AS delivered_7d
FROM commerce.warehouses w
LEFT JOIN commerce.fulfillments f
       ON f.warehouse_id = w.id
      AND f.status IN ('pending', 'packed')
WHERE w.tenant_id = (SELECT id FROM commerce.tenants WHERE slug = 'peak-outfitters-02')
GROUP BY w.id, w.code, w.region
ORDER BY open_fulfillments DESC, w.id
LIMIT 50;

SELECT /* pgopt workload: q16_repeat_customer_rate */
    c.country,
    count(*) AS customers,
    count(*) FILTER (WHERE o.order_count >= 2) AS repeat_customers,
    round((100.0 * count(*) FILTER (WHERE o.order_count >= 2) / count(*))::numeric, 2) AS repeat_pct,
    round(avg(o.lifetime_cents)) AS avg_lifetime_cents
FROM commerce.customers c
JOIN commerce.tenants t ON t.id = c.tenant_id
JOIN (
    SELECT customer_id, count(*) AS order_count, sum(total_cents) AS lifetime_cents
    FROM commerce.orders
    WHERE placed_at >= now() - interval '365 days'
      AND status <> 'cancelled'
    GROUP BY customer_id
) o ON o.customer_id = c.id
WHERE t.slug = 'nimbus-sports-07'
GROUP BY c.country
ORDER BY customers DESC;

SELECT /* pgopt workload: q16_repeat_customer_rate */
    c.country,
    count(*) AS customers,
    count(*) FILTER (WHERE o.order_count >= 2) AS repeat_customers,
    round((100.0 * count(*) FILTER (WHERE o.order_count >= 2) / count(*))::numeric, 2) AS repeat_pct,
    round(avg(o.lifetime_cents)) AS avg_lifetime_cents
FROM commerce.customers c
JOIN commerce.tenants t ON t.id = c.tenant_id
JOIN (
    SELECT customer_id, count(*) AS order_count, sum(total_cents) AS lifetime_cents
    FROM commerce.orders
    WHERE placed_at >= now() - interval '365 days'
      AND status <> 'cancelled'
    GROUP BY customer_id
) o ON o.customer_id = c.id
WHERE t.slug = 'nimbus-sports-07'
GROUP BY c.country
ORDER BY customers DESC;

SELECT /* pgopt workload: q16_repeat_customer_rate */
    c.country,
    count(*) AS customers,
    count(*) FILTER (WHERE o.order_count >= 2) AS repeat_customers,
    round((100.0 * count(*) FILTER (WHERE o.order_count >= 2) / count(*))::numeric, 2) AS repeat_pct,
    round(avg(o.lifetime_cents)) AS avg_lifetime_cents
FROM commerce.customers c
JOIN commerce.tenants t ON t.id = c.tenant_id
JOIN (
    SELECT customer_id, count(*) AS order_count, sum(total_cents) AS lifetime_cents
    FROM commerce.orders
    WHERE placed_at >= now() - interval '365 days'
      AND status <> 'cancelled'
    GROUP BY customer_id
) o ON o.customer_id = c.id
WHERE t.slug = 'nimbus-sports-07'
GROUP BY c.country
ORDER BY customers DESC;

