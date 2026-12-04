SELECT /* pgopt workload: q06_fulfillment_sla_by_carrier */
    f.carrier,
    count(*) AS shipments,
    round((avg(extract(epoch FROM (f.delivered_at - f.shipped_at))) / 3600.0)::numeric, 2) AS avg_hours,
    round((percentile_cont(0.9::double precision) WITHIN GROUP (
        ORDER BY extract(epoch FROM (f.delivered_at - f.shipped_at))::double precision
    ))::numeric / 3600.0, 2) AS p90_hours,
    round((100.0 * count(*) FILTER (WHERE f.delivered_at - f.shipped_at > interval '72 hours')
        / count(*))::numeric, 2) AS pct_over_72h
FROM commerce.fulfillments f
JOIN commerce.orders o ON o.id = f.order_id
WHERE o.placed_at >= now() - interval '120 days'
  AND f.delivered_at IS NOT NULL
GROUP BY f.carrier
ORDER BY avg_hours DESC;
