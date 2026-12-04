SELECT /* shop workload: q_low_reviews */
    c.id
FROM shop.customers c
WHERE c.id NOT IN (
    SELECT r.customer_id
    FROM shop.reviews r
    WHERE r.stars <= 2
)
ORDER BY c.id;
