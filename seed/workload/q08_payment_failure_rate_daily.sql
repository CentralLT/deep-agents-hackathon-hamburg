SELECT /* pgopt workload: q08_payment_failure_rate_daily */
    date_trunc('day', p.created_at)::date AS day,
    p.provider,
    count(*) AS attempts,
    count(*) FILTER (WHERE p.status = 'failed') AS failures,
    round((100.0 * count(*) FILTER (WHERE p.status = 'failed') / count(*))::numeric, 2) AS failure_pct,
    sum(p.amount_cents) FILTER (WHERE p.status = 'succeeded') AS captured_cents
FROM commerce.payments p
JOIN commerce.orders o ON o.id = p.order_id
WHERE p.created_at >= now() - interval '45 days'
  AND o.channel IN ('web', 'ios', 'android')
GROUP BY 1, 2
ORDER BY 1 DESC, attempts DESC;
