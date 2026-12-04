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
