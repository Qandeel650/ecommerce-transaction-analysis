-- ============================================
-- FILE: 02_cleaning.sql
-- Project: E-Commerce Transaction Analysis
-- Author: Qandeel Fatima
-- ============================================

-- STEP 1: Total rows after import
SELECT COUNT(*) AS total_rows FROM transactions;
-- Result: 431,709

-- STEP 2: Check nulls per column
SELECT
    COUNT(*) AS total_rows,
    COUNT(transaction_no) AS has_transaction,
    COUNT(order_date) AS has_date,
    COUNT(product_number) AS has_product_no,
    COUNT(product_name) AS has_product_name,
    COUNT(price) AS has_price,
    COUNT(quantity) AS has_quantity,
    COUNT(customer_no) AS has_customer,
    COUNT(country) AS has_country
FROM transactions;

-- STEP 3: Find null rows
SELECT * FROM transactions
WHERE transaction_no IS NULL
OR order_date IS NULL
OR product_name IS NULL;

-- STEP 4: Delete null rows
DELETE FROM transactions
WHERE order_date IS NULL
OR product_name IS NULL
OR country IS NULL;
-- Deleted: 1 row

-- STEP 5: Check duplicates (full row)
SELECT transaction_no, product_number,
       customer_no, order_date, price, quantity,
       COUNT(*)
FROM transactions
GROUP BY transaction_no, product_number,
         customer_no, order_date, price, quantity
HAVING COUNT(*) > 1;

-- STEP 6: Delete duplicates using ctid
-- ctid = PostgreSQL built-in row identifier
-- MIN(ctid) keeps the first occurrence
DELETE FROM transactions
WHERE ctid NOT IN (
    SELECT MIN(ctid)
    FROM transactions
    GROUP BY transaction_no, product_number,
             customer_no, order_date, price, quantity
);
-- Deleted: 4,154 duplicate rows

-- STEP 7: Final verification
SELECT COUNT(*) AS final_rows FROM transactions;
-- Result: 427,554

-- ============================================
-- CLEANING SUMMARY:
-- Original rows      : 431,709
-- Null rows removed  : 1
-- Duplicates removed : 4,154
-- Final clean rows   : 427,554
-- ============================================
