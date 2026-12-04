SELECT /* pgopt workload: q09_payment_retry_churn */
    count(*) AS retried_orders,
    count(*) FILTER (WHERE p2.status = 'succeeded') AS recovered_orders,
    count(*) FILTER (WHERE p2.status = 'failed') AS abandoned_orders,
    round(avg(p2.amount_cents)) AS avg_amount_cents
FROM commerce.payments p1
JOIN commerce.orders o ON o.id = p1.order_id
JOIN commerce.payments p2 ON p2.order_id = p1.order_id AND p2.attempt_no = 2
WHERE p1.attempt_no = 1
  AND p1.status = 'failed'
  AND o.placed_at >= now() - interval '180 days';
