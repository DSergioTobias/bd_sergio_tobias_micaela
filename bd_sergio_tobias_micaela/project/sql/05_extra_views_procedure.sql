USE bd_sergio_tobias_micaela;

CREATE OR REPLACE VIEW riwi_vw_product_stock AS
SELECT
    p.product_id,
    p.product_name,
    c.category_name,
    COALESCE(SUM(CASE WHEN m.movement_type = 'IN'  THEN m.quantity ELSE 0 END), 0)
        - COALESCE(SUM(CASE WHEN m.movement_type = 'OUT' THEN m.quantity ELSE 0 END), 0) AS available_stock
FROM riwi_product p
JOIN riwi_category c ON c.category_id = p.category_id
LEFT JOIN riwi_movement m ON m.product_id = p.product_id
GROUP BY p.product_id, p.product_name, c.category_name;

CREATE OR REPLACE VIEW riwi_vw_supplier_purchases AS
SELECT
    s.supplier_id,
    s.supplier_name,
    ci.city_name AS supplier_city,
    COUNT(DISTINCT pu.purchase_id) AS total_purchase_orders,
    SUM(pd.quantity)                 AS total_units_purchased,
    SUM(pd.quantity * pd.unit_price) AS total_purchased_value
FROM riwi_supplier s
JOIN riwi_city ci ON ci.city_id = s.city_id
LEFT JOIN riwi_purchase pu ON pu.supplier_id = s.supplier_id
LEFT JOIN riwi_purchase_detail pd ON pd.purchase_id = pu.purchase_id
GROUP BY s.supplier_id, s.supplier_name, ci.city_name;

SELECT * FROM riwi_vw_product_stock ORDER BY available_stock DESC;
SELECT * FROM riwi_vw_supplier_purchases ORDER BY total_purchased_value DESC;

DELIMITER $$

CREATE PROCEDURE riwi_sp_get_supplier (IN p_supplier_id INT)
BEGIN
    IF p_supplier_id IS NULL THEN
        SELECT s.supplier_id, s.supplier_name, ci.city_name AS supplier_city
        FROM riwi_supplier s
        JOIN riwi_city ci ON ci.city_id = s.city_id
        ORDER BY s.supplier_id;
    ELSE
        SELECT s.supplier_id, s.supplier_name, ci.city_name AS supplier_city
        FROM riwi_supplier s
        JOIN riwi_city ci ON ci.city_id = s.city_id
        WHERE s.supplier_id = p_supplier_id;
    END IF;
END $$

DELIMITER ;

CALL riwi_sp_get_supplier(1);
CALL riwi_sp_get_supplier(NULL);
