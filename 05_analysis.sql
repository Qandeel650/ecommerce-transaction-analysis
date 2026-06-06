-- ============================================
-- FILE: 05_analysis.sql
-- Project: E-Commerce Transaction Analysis
-- Author: Qandeel Fatima
-- ============================================

-- ============================================
-- ANALYSIS 1: Net Revenue (Purchases Only)
-- ============================================
SELECT ROUND(SUM(revenue)::NUMERIC, 2) AS net_revenue
FROM v_transactions
WHERE return_flag = 'Purchase';
-- Result: $50,491,628

-- ============================================
-- ANALYSIS 2: Top 10 Products by Revenue
-- ============================================
SELECT
    product_name,
    ROUND(SUM(revenue)::NUMERIC, 2) AS net_revenue
FROM v_transactions
GROUP BY product_name
ORDER BY net_revenue DESC
LIMIT 10;

-- Result:
-- Popcorn Holder              $502,861
-- Paper Craft Little Birdie   $501,359
-- World War 2 Gliders         $449,101

-- ============================================
-- ANALYSIS 3: Lowest Products (Negative Revenue)
-- Returns exceeding sales
-- ============================================
SELECT
    product_name,
    ROUND(SUM(revenue)::NUMERIC, 2) AS net_revenue
FROM v_transactions
GROUP BY product_name
ORDER BY net_revenue ASC
LIMIT 10;

-- Result: 9 products with negative revenue
-- Travel Card Wallet  -$2,050  <- biggest problem

-- ============================================
-- ANALYSIS 4: Repeat Customers
-- ============================================
SELECT
    customer_no,
    COUNT(transaction_no) AS total_orders
FROM v_transactions
GROUP BY customer_no
HAVING COUNT(transaction_no) > 1
ORDER BY total_orders DESC
LIMIT 10;

-- Result:
-- Customer 17841  7,056 orders  <- VIP
-- Customer 14911  5,261 orders
-- Customer 14096  5,093 orders

-- ============================================
-- ANALYSIS 5: Revenue by Country
-- ============================================
SELECT
    country,
    ROUND(SUM(revenue)::NUMERIC, 2) AS net_revenue
FROM v_transactions
GROUP BY country
ORDER BY net_revenue DESC;

-- Result:
-- United Kingdom  $40,743,210  80.7% of total
-- Netherlands      $1,656,574
-- EIRE             $1,424,283
-- Saudi Arabia         -$66   <- Negative!

-- ============================================
-- ANALYSIS 6: Revenue by Quarter
-- ============================================
SELECT
    quarter,
    ROUND(SUM(revenue)::NUMERIC, 2) AS net_revenue
FROM v_transactions
GROUP BY quarter
ORDER BY quarter;

-- Result:
-- Q4  $16,669,209  <- Best quarter
-- Q3  $15,630,946
-- Q2  $12,329,716
-- Q1   $4,323,421  <- Only March data

-- ============================================
-- ANALYSIS 7: Monthly Revenue Trend
-- ============================================
SELECT
    month,
    ROUND(SUM(revenue)::NUMERIC, 2) AS net_revenue
FROM v_transactions
GROUP BY month
ORDER BY net_revenue DESC;

-- Result:
-- November  $7,712,836  <- Peak month
-- October   $6,964,999
-- September $6,529,256
-- December  $1,991,373  <- Incomplete data
