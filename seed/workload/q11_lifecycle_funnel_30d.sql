SELECT /* pgopt workload: q11_lifecycle_funnel_30d */
    e.payload->>'source' AS source,
    count(DISTINCT e.payload->>'session_id') AS sessions,
    count(*) FILTER (WHERE e.event_type = 'order_created') AS orders_created,
    count(*) FILTER (WHERE e.event_type = 'payment_authorized') AS payments_authorized,
    count(*) FILTER (WHERE e.event_type = 'delivered') AS orders_delivered,
    count(*) FILTER (WHERE e.event_type = 'delivery_exception') AS delivery_exceptions
FROM commerce.order_events e
WHERE e.occurred_at >= now() - interval '30 days'
  AND e.payload @> '{"is_bot": false}'
  AND e.payload->'utm'->>'campaign' IN ('spring-sale', 'black-friday')
GROUP BY 1
ORDER BY orders_created DESC;
