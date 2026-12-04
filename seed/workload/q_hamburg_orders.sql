SELECT /* shop workload: q_hamburg_orders */
    c.id,
    (
        SELECT coalesce(sum(o.total_cents), 0)
        FROM shop.orders o
        WHERE o.customer_id = c.id
    ) AS spent_cents
FROM shop.customers c
WHERE c.city = 'Hamburg'
ORDER BY c.id;
