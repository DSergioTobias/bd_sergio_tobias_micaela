USE bd_sergio_tobias_micaela;

SELECT
    p.product_id,
    p.product_name,
    c.category_name,
    COALESCE(SUM(CASE WHEN m.movement_type = 'IN'  THEN m.quantity ELSE 0 END), 0)
        - COALESCE(SUM(CASE WHEN m.movement_type = 'OUT' THEN m.quantity ELSE 0 END), 0) AS available_stock
FROM riwi_product p
JOIN riwi_category c ON c.category_id = p.category_id
LEFT JOIN riwi_movement m ON m.product_id = p.product_id
GROUP BY p.product_id, p.product_name, c.category_name
ORDER BY available_stock DESC;

SELECT
    m.movement_id,
    m.movement_date,
    m.movement_type,
    p.product_name,
    w.warehouse_name,
    ci.city_name AS warehouse_city,
    m.quantity,
    m.unit_price,
    (m.quantity * m.unit_price) AS total_value
FROM riwi_movement m
JOIN riwi_product p   ON p.product_id = m.product_id
JOIN riwi_warehouse w ON w.warehouse_id = m.warehouse_id
JOIN riwi_city ci     ON ci.city_id = w.city_id
ORDER BY m.movement_date;

SELECT
    s.supplier_id,
    s.supplier_name,
    ci.city_name AS supplier_city,
    COUNT(DISTINCT pu.purchase_id) AS total_purchase_orders,
    SUM(pd.quantity)                 AS total_units_purchased,
    SUM(pd.quantity * pd.unit_price) AS total_purchased_value
FROM riwi_supplier s
JOIN riwi_city ci        ON ci.city_id = s.city_id
JOIN riwi_purchase pu     ON pu.supplier_id = s.supplier_id
JOIN riwi_purchase_detail pd ON pd.purchase_id = pu.purchase_id
GROUP BY s.supplier_id, s.supplier_name, ci.city_name
ORDER BY total_purchased_value DESC;

SELECT
    w.warehouse_id,
    w.warehouse_name,
    ci.city_name AS warehouse_city,
    COUNT(m.movement_id) AS total_movements
FROM riwi_warehouse w
JOIN riwi_city ci ON ci.city_id = w.city_id
LEFT JOIN riwi_movement m ON m.warehouse_id = w.warehouse_id
GROUP BY w.warehouse_id, w.warehouse_name, ci.city_name
ORDER BY total_movements DESC;

SELECT
    p.product_id,
    p.product_name,
    SUM(pd.quantity) AS total_units_purchased
FROM riwi_product p
JOIN riwi_purchase_detail pd ON pd.product_id = p.product_id
GROUP BY p.product_id, p.product_name
ORDER BY total_units_purchased DESC
LIMIT 1;

SELECT
    w.warehouse_id,
    w.warehouse_name,
    ci.city_name AS warehouse_city,
    SUM(
        (CASE WHEN m.movement_type = 'IN' THEN m.quantity ELSE -m.quantity END) * m.unit_price
    ) AS estimated_inventory_value
FROM riwi_warehouse w
JOIN riwi_city ci ON ci.city_id = w.city_id
JOIN riwi_movement m ON m.warehouse_id = w.warehouse_id
GROUP BY w.warehouse_id, w.warehouse_name, ci.city_name
ORDER BY estimated_inventory_value DESC;
