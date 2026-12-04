SELECT /* pgopt workload: q05_low_stock_reorder */
    i.product_id,
    p.sku,
    p.name,
    i.warehouse_id,
    i.quantity_on_hand,
    i.reserved_quantity,
    i.reorder_point,
    i.quantity_on_hand - i.reserved_quantity AS available_units
FROM commerce.inventory i
JOIN commerce.products p ON p.id = i.product_id
WHERE i.quantity_on_hand - i.reserved_quantity <= i.reorder_point
  AND p.category = 'home'
ORDER BY available_units ASC, i.product_id
LIMIT 100;
