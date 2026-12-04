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
