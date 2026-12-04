SELECT /* shop workload: q_paid_lines */
    o.id,
    (
        SELECT count(*)
        FROM shop.order_items i
        WHERE i.order_id = o.id
    ) AS lines
FROM shop.orders o
WHERE lower(o.status) = 'paid'
ORDER BY o.id;
