SELECT /* pgopt workload: q04_inventory_by_category */
    p.category,
    count(*) AS sku_locations,
    sum(i.quantity_on_hand) AS on_hand_units,
    sum(i.quantity_on_hand - i.reserved_quantity) AS available_units
FROM commerce.inventory i
JOIN commerce.products p ON p.id = i.product_id
JOIN commerce.warehouses w ON w.id = i.warehouse_id
WHERE w.code = 'WH-04-2'
  AND p.attributes->>'supplier' = 'acme'
GROUP BY p.category
HAVING sum(i.quantity_on_hand - i.reserved_quantity) > 0
ORDER BY available_units DESC;
