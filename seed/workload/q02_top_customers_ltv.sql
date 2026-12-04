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
