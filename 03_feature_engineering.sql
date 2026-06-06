-- ============================================
-- FILE: 03_feature_engineering.sql
-- Project: E-Commerce Transaction Analysis
-- Author: Qandeel Fatima
-- ============================================

-- Add return_flag column
-- Negative quantity = product was returned
ALTER TABLE transactions ADD COLUMN return_flag VARCHAR(10);

UPDATE transactions
SET return_flag = CASE
    WHEN quantity < 0 THEN 'Return'
    ELSE 'Purchase'
END;

-- Verify return flag distribution
SELECT return_flag, COUNT(*) AS total
FROM transactions
GROUP BY return_flag;
-- Purchase: 420,759
-- Return:   6,795
-- Return Rate: 1.59%
