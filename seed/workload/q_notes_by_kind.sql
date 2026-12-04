SELECT /* shop workload: q_notes_by_kind */
    e.id
FROM shop.ticket_events e
WHERE e.kind = 'note'
ORDER BY e.id;
