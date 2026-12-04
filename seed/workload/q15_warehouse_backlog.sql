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
