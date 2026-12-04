BEGIN;

INSERT /* shop workload: q_log_notes */ INTO shop.ticket_events (id, ticket_id, kind, body)
SELECT 100000 + g,
       1 + ((g * 17) % 3000),
       'note',
       'follow-up'
FROM generate_series(1, 400) AS g;

ROLLBACK;
