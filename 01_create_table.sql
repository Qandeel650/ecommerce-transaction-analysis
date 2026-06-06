-- ============================================
-- FILE: 01_create_table.sql
-- Project: E-Commerce Transaction Analysis
-- Author: Qandeel Fatima
-- ============================================

CREATE TABLE transactions (
    transaction_no    VARCHAR(50),
    order_date        DATE,
    product_number    VARCHAR(50),
    product_name      VARCHAR(100),
    price             NUMERIC(10,2),
    quantity          INTEGER,
    customer_no       VARCHAR(50),
    country           VARCHAR(50)
);
