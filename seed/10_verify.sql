-- pgopt - read-only verification for the bootstrap dataset
--
-- Usage:
--   psql "$DATABASE_URL" -X -v ON_ERROR_STOP=1 -f sql/10_verify.sql
--
-- Every query is a bounded SELECT. The consistency block should return all
-- zeroes; anything else means the seed is not safe to benchmark.

-- 1. Extension and tracking state (required for the replay to be measured).
--    NULL track/version means the extension or its preload is missing.
SELECT (SELECT extversion FROM pg_extension WHERE extname = 'pg_stat_statements')
           AS pg_stat_statements_version,
       (SELECT setting FROM pg_settings WHERE name = 'pg_stat_statements.track')
           AS track,
       (SELECT setting FROM pg_settings WHERE name = 'shared_preload_libraries')
           AS shared_preload_libraries,
       (SELECT setting FROM pg_settings WHERE name = 'compute_query_id')
           AS compute_query_id;

-- 2. Table volumes (these are the numbers the parent should record).
SELECT 'tenants' AS table_name, count(*) AS row_count FROM commerce.tenants
UNION ALL SELECT 'customers', count(*) FROM commerce.customers
UNION ALL SELECT 'products', count(*) FROM commerce.products
UNION ALL SELECT 'warehouses', count(*) FROM commerce.warehouses
UNION ALL SELECT 'inventory', count(*) FROM commerce.inventory
UNION ALL SELECT 'orders', count(*) FROM commerce.orders
UNION ALL SELECT 'order_items', count(*) FROM commerce.order_items
UNION ALL SELECT 'payments', count(*) FROM commerce.payments
UNION ALL SELECT 'fulfillments', count(*) FROM commerce.fulfillments
UNION ALL SELECT 'refunds', count(*) FROM commerce.refunds
UNION ALL SELECT 'order_events', count(*) FROM commerce.order_events
UNION ALL SELECT 'inventory_movements', count(*) FROM commerce.inventory_movements
ORDER BY table_name;

-- 3. Footprint (data + indexes + TOAST).
SELECT pg_size_pretty(sum(pg_total_relation_size(c.oid))) AS commerce_total,
       pg_size_pretty(sum(pg_relation_size(c.oid))) AS commerce_heap,
       pg_size_pretty(sum(pg_indexes_size(c.oid))) AS commerce_indexes,
       current_database() AS database
FROM pg_class c
JOIN pg_namespace n ON n.oid = c.relnamespace
WHERE n.nspname = 'commerce'
  AND c.relkind = 'r';

SELECT c.relname,
       pg_size_pretty(pg_total_relation_size(c.oid)) AS total_size
FROM pg_class c
JOIN pg_namespace n ON n.oid = c.relnamespace
WHERE n.nspname = 'commerce'
  AND c.relkind = 'r'
ORDER BY pg_total_relation_size(c.oid) DESC;

-- 4. Temporal shape: volume by month and recency. Expect a recent-heavy
--    distribution with three campaign spike days.
SELECT date_trunc('month', placed_at)::date AS month,
       count(*) AS orders,
       sum(total_cents) AS gross_cents
FROM commerce.orders
GROUP BY 1
ORDER BY 1 DESC;

SELECT count(*) FILTER (WHERE placed_at >= now() - interval '30 days') AS orders_last_30d,
       count(*) FILTER (WHERE placed_at >= now() - interval '90 days'
                          AND placed_at < now() - interval '30 days') AS orders_30_to_90d,
       count(*) FILTER (WHERE placed_at < now() - interval '90 days') AS orders_older
FROM commerce.orders;

-- 5. Status distributions used by the workload filters.
SELECT status, count(*) AS orders
FROM commerce.orders
GROUP BY 1
ORDER BY 2 DESC;

SELECT status, count(*) AS payments
FROM commerce.payments
GROUP BY 1
ORDER BY 2 DESC;

SELECT status, count(*) AS fulfillments
FROM commerce.fulfillments
GROUP BY 1
ORDER BY 2 DESC;

SELECT event_type, count(*) AS events
FROM commerce.order_events
GROUP BY 1
ORDER BY 2 DESC;

SELECT movement_type, count(*) AS movements, sum(quantity_delta) AS net_units
FROM commerce.inventory_movements
GROUP BY 1
ORDER BY 2 DESC;

SELECT payload->'utm'->>'campaign' AS campaign, count(*) AS order_created_events
FROM commerce.order_events
WHERE event_type = 'order_created'
GROUP BY 1
ORDER BY 2 DESC;

-- 6. Tenant concentration: the largest tenants should carry a
--    disproportionate share of orders.
SELECT t.slug,
       t.plan,
       count(*) AS orders,
       round((100.0 * count(*) / sum(count(*)) OVER ())::numeric, 1) AS pct_of_orders
FROM commerce.orders o
JOIN commerce.tenants t ON t.id = o.tenant_id
GROUP BY t.id, t.slug, t.plan
ORDER BY orders DESC
LIMIT 10;

-- 7. Consistency: every counter must be 0.
SELECT
    (SELECT count(*)
       FROM commerce.order_items oi
       JOIN commerce.orders o ON o.id = oi.order_id
       JOIN commerce.products p ON p.id = oi.product_id
      WHERE o.tenant_id <> p.tenant_id) AS cross_tenant_items,
    (SELECT count(*)
       FROM commerce.fulfillments f
       JOIN commerce.orders o ON o.id = f.order_id
       JOIN commerce.warehouses w ON w.id = f.warehouse_id
      WHERE o.tenant_id <> w.tenant_id) AS cross_tenant_fulfillments,
    (SELECT count(*)
       FROM commerce.inventory i
       JOIN commerce.products p ON p.id = i.product_id
      WHERE i.tenant_id <> p.tenant_id) AS cross_tenant_inventory,
    (SELECT count(*)
       FROM commerce.order_events e
       JOIN commerce.orders o ON o.id = e.order_id
      WHERE e.tenant_id <> o.tenant_id) AS cross_tenant_events,
    (SELECT count(*)
       FROM commerce.orders
      WHERE total_cents <> subtotal_cents + shipping_cents + tax_cents) AS bad_order_totals,
    (SELECT count(*)
       FROM commerce.order_items
      WHERE line_total_cents <> unit_price_cents * quantity - discount_cents) AS bad_line_totals,
    (SELECT count(*)
       FROM commerce.orders
      WHERE updated_at < placed_at) AS bad_updated_at,
    (SELECT count(*)
       FROM commerce.fulfillments
      WHERE delivered_at < shipped_at
         OR shipped_at < created_at) AS bad_fulfillment_times,
    (SELECT count(*)
       FROM commerce.refunds r
       JOIN commerce.payments p ON p.id = r.payment_id
      WHERE r.order_id <> p.order_id
         OR r.amount_cents > p.amount_cents) AS bad_refunds;

-- 8. Lifecycle consistency: paid-or-later orders must have a captured
--    payment; shipped/delivered orders must have matching fulfillments.
SELECT
    (SELECT count(*)
       FROM commerce.orders o
      WHERE o.status IN ('paid', 'processing', 'shipped', 'delivered', 'refunded')
        AND NOT EXISTS (
            SELECT 1 FROM commerce.payments p
             WHERE p.order_id = o.id AND p.status = 'succeeded')) AS payable_without_capture,
    (SELECT count(*)
       FROM commerce.orders o
      WHERE o.status IN ('shipped', 'delivered', 'refunded')
        AND NOT EXISTS (
            SELECT 1 FROM commerce.fulfillments f
             WHERE f.order_id = o.id)) AS fulfilled_without_row,
    (SELECT count(*)
       FROM commerce.orders o
       JOIN commerce.fulfillments f ON f.order_id = o.id
      WHERE o.status = 'delivered' AND f.status <> 'delivered') AS delivered_order_wrong_fulfillment,
    (SELECT count(*)
       FROM commerce.orders o
       JOIN commerce.fulfillments f ON f.order_id = o.id
      WHERE o.status = 'shipped' AND f.status <> 'shipped') AS shipped_order_wrong_fulfillment,
    (SELECT count(*)
       FROM commerce.orders o
      WHERE o.status = 'refunded'
        AND NOT EXISTS (SELECT 1 FROM commerce.refunds r WHERE r.order_id = o.id)) AS refunded_without_refund;
