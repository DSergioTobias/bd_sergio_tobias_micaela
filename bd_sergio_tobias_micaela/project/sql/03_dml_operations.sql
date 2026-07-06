USE bd_sergio_tobias_micaela;

INSERT INTO riwi_supplier (supplier_name, city_id)
SELECT 'Ferreteria del Caribe S.A.S', city_id
FROM riwi_city WHERE city_name = 'Santa Marta';

INSERT INTO riwi_product (product_name, category_id)
SELECT 'Careta de Soldar', category_id
FROM riwi_category WHERE category_name = 'Elementos de Proteccion Personal (EPP)';

SELECT * FROM riwi_supplier WHERE supplier_name = 'Ferreteria del Caribe S.A.S';
SELECT * FROM riwi_product WHERE product_name = 'Careta de Soldar';

UPDATE riwi_supplier
SET city_id = (SELECT city_id FROM riwi_city WHERE city_name = 'Barranquilla')
WHERE supplier_name = 'Suministros Global S.A.S';

SELECT s.supplier_id, s.supplier_name, c.city_name
FROM riwi_supplier s
JOIN riwi_city c ON c.city_id = s.city_id
WHERE s.supplier_name = 'Suministros Global S.A.S';

DELETE FROM riwi_product WHERE product_name = 'Careta de Soldar';

SELECT * FROM riwi_product WHERE product_name = 'Careta de Soldar';
