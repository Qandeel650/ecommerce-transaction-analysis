-- ============================================
-- FILE: 04_view.sql
-- Project: E-Commerce Transaction Analysis
-- Author: Qandeel Fatima
-- ============================================

-- Create clean view for Power BI
-- Includes calculated columns:
-- month, quarter, revenue

CREATE VIEW v_transactions AS
SELECT
    transaction_no,
    order_date,
    TRIM(TO_CHAR(order_date, 'Month')) AS month,
    'Q' || EXTRACT(QUARTER FROM order_date) AS quarter,
    product_name,
    quantity,
    ROUND((price * quantity)::NUMERIC, 2) AS revenue,
    customer_no,
    country,
    return_flag
FROM transactions;

-- Verify view
SELECT * FROM v_transactions LIMIT 5;
SELECT COUNT(*) FROM v_transactions;
-- Result: 427,554
