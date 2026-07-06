DROP DATABASE IF EXISTS bd_sergio_tobias_micaela;
CREATE DATABASE bd_sergio_tobias_micaela
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE bd_sergio_tobias_micaela;

CREATE TABLE riwi_city (
    city_id     INT AUTO_INCREMENT PRIMARY KEY,
    city_name   VARCHAR(100) NOT NULL,
    CONSTRAINT uq_riwi_city_name UNIQUE (city_name)
) ENGINE=InnoDB;

CREATE TABLE riwi_category (
    category_id     INT AUTO_INCREMENT PRIMARY KEY,
    category_name   VARCHAR(100) NOT NULL,
    CONSTRAINT uq_riwi_category_name UNIQUE (category_name)
) ENGINE=InnoDB;

CREATE TABLE riwi_supplier (
    supplier_id     INT AUTO_INCREMENT PRIMARY KEY,
    supplier_name   VARCHAR(150) NOT NULL,
    city_id         INT NOT NULL,
    CONSTRAINT uq_riwi_supplier_name UNIQUE (supplier_name),
    CONSTRAINT fk_riwi_supplier_city
        FOREIGN KEY (city_id) REFERENCES riwi_city(city_id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE riwi_product (
    product_id      INT AUTO_INCREMENT PRIMARY KEY,
    product_name    VARCHAR(150) NOT NULL,
    category_id     INT NOT NULL,
    CONSTRAINT uq_riwi_product_name UNIQUE (product_name),
    CONSTRAINT fk_riwi_product_category
        FOREIGN KEY (category_id) REFERENCES riwi_category(category_id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE riwi_warehouse (
    warehouse_id    INT AUTO_INCREMENT PRIMARY KEY,
    warehouse_name  VARCHAR(150) NOT NULL,
    city_id         INT NOT NULL,
    CONSTRAINT uq_riwi_warehouse_name UNIQUE (warehouse_name),
    CONSTRAINT fk_riwi_warehouse_city
        FOREIGN KEY (city_id) REFERENCES riwi_city(city_id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE riwi_purchase (
    purchase_id         INT AUTO_INCREMENT PRIMARY KEY,
    purchase_order_code VARCHAR(20) NOT NULL,
    supplier_id         INT NOT NULL,
    purchase_date       DATE NOT NULL,
    CONSTRAINT fk_riwi_purchase_supplier
        FOREIGN KEY (supplier_id) REFERENCES riwi_supplier(supplier_id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE riwi_purchase_detail (
    purchase_detail_id INT AUTO_INCREMENT PRIMARY KEY,
    purchase_id         INT NOT NULL,
    product_id           INT NOT NULL,
    quantity             INT NOT NULL,
    unit_price           DECIMAL(12,2) NOT NULL,
    CONSTRAINT uq_riwi_purchase_detail UNIQUE (purchase_id, product_id),
    CONSTRAINT chk_riwi_purchase_detail_qty CHECK (quantity > 0),
    CONSTRAINT chk_riwi_purchase_detail_price CHECK (unit_price >= 0),
    CONSTRAINT fk_riwi_purchase_detail_purchase
        FOREIGN KEY (purchase_id) REFERENCES riwi_purchase(purchase_id)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_riwi_purchase_detail_product
        FOREIGN KEY (product_id) REFERENCES riwi_product(product_id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE riwi_movement (
    movement_id         INT AUTO_INCREMENT PRIMARY KEY,
    movement_date        DATE NOT NULL,
    movement_type         ENUM('IN','OUT') NOT NULL,
    product_id            INT NOT NULL,
    warehouse_id           INT NOT NULL,
    quantity               INT NOT NULL,
    unit_price             DECIMAL(12,2) NOT NULL,
    purchase_detail_id     INT NULL,
    CONSTRAINT chk_riwi_movement_qty CHECK (quantity > 0),
    CONSTRAINT chk_riwi_movement_price CHECK (unit_price >= 0),
    CONSTRAINT fk_riwi_movement_product
        FOREIGN KEY (product_id) REFERENCES riwi_product(product_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_riwi_movement_warehouse
        FOREIGN KEY (warehouse_id) REFERENCES riwi_warehouse(warehouse_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_riwi_movement_purchase_detail
        FOREIGN KEY (purchase_detail_id) REFERENCES riwi_purchase_detail(purchase_detail_id)
        ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE=InnoDB;

CREATE INDEX idx_riwi_movement_product ON riwi_movement(product_id);
CREATE INDEX idx_riwi_movement_warehouse ON riwi_movement(warehouse_id);
CREATE INDEX idx_riwi_purchase_supplier ON riwi_purchase(supplier_id);
