SELECT /* pgopt workload: q12_campaign_attribution */
    e.payload->'utm'->>'campaign' AS campaign,
    e.payload->'utm'->>'medium' AS medium,
    count(*) AS events,
    count(DISTINCT e.order_id) AS orders,
    min(e.occurred_at) AS first_seen,
    max(e.occurred_at) AS last_seen
FROM commerce.order_events e
WHERE e.occurred_at >= now() - interval '90 days'
  AND e.event_type = 'order_created'
  AND jsonb_exists(e.payload, 'utm')
  AND e.payload->>'device' <> 'tablet'
GROUP BY 1, 2
ORDER BY orders DESC
LIMIT 50;
