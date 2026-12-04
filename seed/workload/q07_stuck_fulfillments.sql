SELECT /* pgopt workload: q07_stuck_fulfillments */
    f.id,
    f.order_id,
    o.order_number,
    f.warehouse_id,
    f.status,
    f.created_at,
    now() - f.created_at AS age,
    (SELECT count(*)
       FROM commerce.order_events e
      WHERE e.order_id = f.order_id
        AND e.event_type = 'delivery_exception') AS exception_events
FROM commerce.fulfillments f
JOIN commerce.orders o ON o.id = f.order_id
WHERE f.status IN ('pending', 'packed')
  AND f.created_at < now() - interval '3 days'
  AND NOT EXISTS (
        SELECT 1
          FROM commerce.order_events e2
         WHERE e2.order_id = f.order_id
           AND e2.event_type = 'delivery_exception'
           AND e2.occurred_at > f.created_at)
ORDER BY f.created_at
LIMIT 200;
