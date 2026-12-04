-- One pass of the shop workload. The transaction rolls back, so the
-- 400-row insert does not stay. shop.workload.weight says how many times
-- a measurement run executes each statement; this file runs each once.

BEGIN;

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

SELECT /* shop workload: q_low_reviews */
    c.id
FROM shop.customers c
WHERE c.id NOT IN (
    SELECT r.customer_id
    FROM shop.reviews r
    WHERE r.stars <= 2
)
ORDER BY c.id;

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

SELECT /* shop workload: q_notes_by_kind */
    e.id
FROM shop.ticket_events e
WHERE e.kind = 'note'
ORDER BY e.id;

INSERT /* shop workload: q_log_notes */ INTO shop.ticket_events (id, ticket_id, kind, body)
SELECT 100000 + g,
       1 + ((g * 17) % 3000),
       'note',
       'follow-up'
FROM generate_series(1, 400) AS g;

ROLLBACK;
