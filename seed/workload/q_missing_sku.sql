SELECT /* shop workload: q_missing_sku */
    o.id
FROM shop.orders o
WHERE o.status = 'paid'
  AND (
        SELECT count(*)
        FROM shop.order_items i
        WHERE i.order_id = o.id
          AND i.sku = 'SKU-0042'
      ) = 0
ORDER BY o.id;
