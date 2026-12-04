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
