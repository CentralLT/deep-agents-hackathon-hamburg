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
