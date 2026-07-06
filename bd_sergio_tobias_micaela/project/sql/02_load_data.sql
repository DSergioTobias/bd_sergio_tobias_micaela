USE bd_sergio_tobias_micaela;

INSERT INTO riwi_city (city_id, city_name) VALUES
  (1, 'Barranquilla'),
  (2, 'Cartagena'),
  (3, 'Santa Marta');

INSERT INTO riwi_category (category_id, category_name) VALUES
  (1, 'Consumibles'),
  (2, 'Elementos de Proteccion Personal (EPP)'),
  (3, 'Herramientas');

INSERT INTO riwi_supplier (supplier_id, supplier_name, city_id) VALUES
  (1, 'Aceros del Norte S.A.S', 2),
  (2, 'Industriales S.A.S', 1),
  (3, 'Suministros Global S.A.S', 3);

INSERT INTO riwi_product (product_id, product_name, category_id) VALUES
  (1, 'Disco de Corte 4.5', 3),
  (2, 'Electrodo E6013', 1),
  (3, 'Guantes de Nitrilo', 2),
  (4, 'Casco Industrial', 2);

INSERT INTO riwi_warehouse (warehouse_id, warehouse_name, city_id) VALUES
  (1, 'Bodega Costa', 3),
  (2, 'Centro Logistico Norte', 2),
  (3, 'Bodega Central', 1);

INSERT INTO riwi_purchase (purchase_id, purchase_order_code, supplier_id, purchase_date) VALUES
  (1, 'PO-1041', 1, '2026-02-14'),
  (2, 'PO-1022', 2, '2026-01-01'),
  (3, 'PO-1075', 1, '2026-02-16'),
  (4, 'PO-1032', 3, '2026-04-17'),
  (5, 'PO-1040', 1, '2026-05-23'),
  (6, 'PO-1094', 2, '2026-03-12'),
  (7, 'PO-1034', 2, '2026-04-26');

INSERT INTO riwi_purchase_detail (purchase_detail_id, purchase_id, product_id, quantity, unit_price) VALUES
  (1, 1, 2, 27, 35506),
  (2, 2, 3, 70, 14290),
  (3, 3, 3, 160, 117524),
  (4, 4, 3, 185, 123653),
  (5, 5, 3, 175, 39944),
  (6, 6, 1, 124, 52910),
  (7, 7, 1, 61, 136736);

INSERT INTO riwi_movement (movement_id, movement_date, movement_type, product_id, warehouse_id, quantity, unit_price, purchase_detail_id) VALUES
  (1, '2026-04-01', 'OUT', 1, 1, 148, 115388, NULL),
  (2, '2026-02-14', 'IN', 2, 1, 27, 35506, 1),
  (3, '2026-01-01', 'IN', 3, 1, 70, 14290, 2),
  (4, '2026-02-16', 'IN', 3, 2, 160, 117524, 3),
  (5, '2026-02-28', 'OUT', 2, 3, 40, 139836, NULL),
  (6, '2026-03-06', 'OUT', 1, 3, 130, 88512, NULL),
  (7, '2026-01-20', 'OUT', 2, 3, 33, 43746, NULL),
  (8, '2026-04-13', 'OUT', 3, 1, 119, 23022, NULL),
  (9, '2026-04-17', 'IN', 3, 3, 185, 123653, 4),
  (10, '2026-02-02', 'OUT', 2, 3, 87, 123108, NULL),
  (11, '2026-05-23', 'IN', 3, 1, 175, 39944, 5),
  (12, '2026-03-19', 'OUT', 1, 3, 199, 118291, NULL),
  (13, '2026-01-25', 'OUT', 3, 2, 131, 71980, NULL),
  (14, '2026-03-15', 'OUT', 1, 1, 134, 89964, NULL),
  (15, '2026-03-12', 'IN', 1, 3, 124, 52910, 6),
  (16, '2026-04-26', 'IN', 1, 3, 61, 136736, 7),
  (17, '2026-03-03', 'OUT', 1, 2, 169, 18022, NULL),
  (18, '2026-03-21', 'OUT', 4, 1, 192, 108802, NULL),
  (19, '2026-03-11', 'OUT', 2, 2, 78, 37943, NULL);
