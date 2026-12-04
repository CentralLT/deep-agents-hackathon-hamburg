-- Read-only checks for the shop demo. The consistency block is all zeroes.

SELECT (SELECT extversion FROM pg_extension WHERE extname = 'pg_stat_statements')
           AS pg_stat_statements_version,
       (SELECT count(*) FROM pg_namespace WHERE nspname = 'commerce')
           AS commerce_schemas,
       (SELECT count(*) FROM pg_namespace WHERE nspname = 'shop')
           AS shop_schemas;

SELECT 'customers' AS table_name, count(*) AS row_count FROM shop.customers
UNION ALL SELECT 'orders', count(*) FROM shop.orders
UNION ALL SELECT 'order_items', count(*) FROM shop.order_items
UNION ALL SELECT 'reviews', count(*) FROM shop.reviews
UNION ALL SELECT 'tickets', count(*) FROM shop.tickets
UNION ALL SELECT 'ticket_events', count(*) FROM shop.ticket_events
UNION ALL SELECT 'workload', count(*) FROM shop.workload
ORDER BY table_name;

SELECT pg_size_pretty(sum(pg_total_relation_size(c.oid))) AS shop_total
FROM pg_class c
JOIN pg_namespace n ON n.oid = c.relnamespace
WHERE n.nspname = 'shop'
  AND c.relkind = 'r';

SELECT name, weight
FROM shop.workload
ORDER BY name;

SELECT
    (SELECT count(*) FROM shop.orders o
      WHERE NOT EXISTS (SELECT 1 FROM shop.customers c WHERE c.id = o.customer_id))
        AS orders_missing_customer,
    (SELECT count(*) FROM shop.order_items i
      WHERE NOT EXISTS (SELECT 1 FROM shop.orders o WHERE o.id = i.order_id))
        AS items_missing_order,
    (SELECT count(*) FROM shop.reviews r
      WHERE r.customer_id IS NOT NULL
        AND NOT EXISTS (SELECT 1 FROM shop.customers c WHERE c.id = r.customer_id))
        AS reviews_missing_customer,
    (SELECT count(*) FROM shop.ticket_events e
      WHERE NOT EXISTS (SELECT 1 FROM shop.tickets t WHERE t.id = e.ticket_id))
        AS events_missing_ticket,
    (SELECT CASE WHEN count(*) > 0 THEN 0 ELSE 1 END
       FROM shop.reviews WHERE customer_id IS NULL)
        AS reviews_nulls_missing,
    (SELECT count(*) FROM pg_proc p
      JOIN pg_namespace n ON n.oid = p.pronamespace
      WHERE n.nspname = 'shop')
        AS shop_functions;
