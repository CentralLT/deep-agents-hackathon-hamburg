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
