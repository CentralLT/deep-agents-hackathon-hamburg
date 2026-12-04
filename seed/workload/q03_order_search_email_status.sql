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
