# 🛒 E-Commerce Transaction Analysis

![Power BI](https://img.shields.io/badge/Power%20BI-F2C811?style=for-the-badge&logo=powerbi&logoColor=black)
![PostgreSQL](https://img.shields.io/badge/PostgreSQL-316192?style=for-the-badge&logo=postgresql&logoColor=white)
![SQL](https://img.shields.io/badge/SQL-4479A1?style=for-the-badge&logo=mysql&logoColor=white)

## 📌 Project Overview

A full end-to-end data analytics project on a real e-commerce transaction dataset covering **427,554 transactions across 36 countries**. The project covers raw data import, cleaning, feature engineering, exploratory analysis in PostgreSQL, and an interactive two-page Power BI dashboard with a complete business insights report.

---

## 📊 Dashboard Preview

### Page 1 — Overview
![Dashboard Page 1](dashboard/ecom_dash1.png)

### Page 2 — Deep Dive
![Dashboard Page 2](dashboard/ecom_dash2.png)

---

## 🗂️ Dataset

| Property | Details |
|---|---|
| Source | Kaggle — E-Commerce Transactions Dataset |
| Raw Rows | 431,709 |
| Clean Rows | 427,554 |
| Columns | 8 |
| Period | March – December 2019 |
| Countries | 36 |

---

## 🛠️ Tools Used

| Tool | Purpose |
|---|---|
| PostgreSQL | Data storage, cleaning, EDA, views |
| SQL | Aggregations, CTEs, CASE WHEN, DATE functions |
| Power BI | Interactive dashboard and visualization |
| DAX | Calculated measures (Net Revenue, Return Rate, Avg Order Value) |
| Excel | Initial data preview |

---

## 🧹 Data Cleaning Steps

```sql
-- Step 1: Check total rows
SELECT COUNT(*) FROM transactions;
-- Result: 431,709

-- Step 2: Check nulls per column
SELECT
    COUNT(*) AS total_rows,
    COUNT(transaction_no) AS has_transaction,
    COUNT(order_date) AS has_date,
    COUNT(product_name) AS has_product,
    COUNT(price) AS has_price,
    COUNT(quantity) AS has_quantity,
    COUNT(customer_no) AS has_customer,
    COUNT(country) AS has_country
FROM transactions;

-- Step 3: Find null rows
SELECT * FROM transactions
WHERE transaction_no IS NULL
OR order_date IS NULL
OR product_name IS NULL
LIMIT 5;

-- Step 4: Delete null rows
DELETE FROM transactions
WHERE transaction_no IS NULL
OR order_date IS NULL
OR product_name IS NULL;

-- Step 5: Find duplicates (full row check)
SELECT transaction_no, product_number,
       customer_no, order_date, price, quantity, COUNT(*)
FROM transactions
GROUP BY transaction_no, product_number,
         customer_no, order_date, price, quantity
HAVING COUNT(*) > 1;

-- Step 6: Delete duplicates using ctid
DELETE FROM transactions
WHERE ctid NOT IN (
    SELECT MIN(ctid)
    FROM transactions
    GROUP BY transaction_no, product_number,
             customer_no, order_date, price, quantity
);
-- Deleted: 4,154 duplicate rows

-- Step 7: Final verification
SELECT COUNT(*) FROM transactions;
-- Result: 427,554
```

**Cleaning Results:**
```
Original rows      → 431,709
Null rows removed  → 1
Duplicates removed → 4,154
Final clean rows   → 427,554
```

---

## ⚙️ Feature Engineering

```sql
-- Add return flag column
ALTER TABLE transactions ADD COLUMN return_flag VARCHAR(10);

UPDATE transactions
SET return_flag = CASE
    WHEN quantity < 0 THEN 'Return'
    ELSE 'Purchase'
END;

-- Verify
SELECT return_flag, COUNT(*)
FROM transactions
GROUP BY return_flag;
-- Purchase: 420,759
-- Return:   6,795
```

---

## 👁️ View for Power BI

```sql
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
```

---

## 🔍 Exploratory Analysis (EDA)

### 1. Net Revenue (Purchases Only)
```sql
SELECT ROUND(SUM(revenue)::NUMERIC, 2) AS net_revenue
FROM v_transactions
WHERE return_flag = 'Purchase';
-- Result: $50,491,628
```

### 2. Top 10 Products by Revenue
```sql
SELECT product_name,
       ROUND(SUM(revenue)::NUMERIC, 2) AS net_revenue
FROM v_transactions
GROUP BY product_name
ORDER BY net_revenue DESC
LIMIT 10;
```

**Result:**
| Product | Revenue |
|---|---|
| Popcorn Holder | $502,861 |
| Paper Craft Little Birdie | $501,359 |
| World War 2 Gliders | $449,101 |
| Assorted Colour Bird Ornament | $350,517 |
| Rabbit Night Light | $327,294 |

### 3. Lowest Selling Products (Negative Revenue)
```sql
SELECT product_name,
       ROUND(SUM(revenue)::NUMERIC, 2) AS net_revenue
FROM v_transactions
GROUP BY product_name
ORDER BY net_revenue ASC
LIMIT 10;
-- 9 products have negative revenue (returns > sales)
```

### 4. Repeat Customers
```sql
SELECT customer_no,
       COUNT(transaction_no) AS total_orders
FROM v_transactions
GROUP BY customer_no
HAVING COUNT(transaction_no) > 1
ORDER BY total_orders DESC
LIMIT 10;
```

**Result:**
| Customer ID | Orders |
|---|---|
| 17841 | 7,056 |
| 14911 | 5,261 |
| 14096 | 5,093 |

### 5. Revenue by Country
```sql
SELECT country,
       ROUND(SUM(revenue)::NUMERIC, 2) AS net_revenue
FROM v_transactions
GROUP BY country
ORDER BY net_revenue DESC;
```

**Result:**
| Country | Revenue | Share |
|---|---|---|
| United Kingdom | $40,743,210 | 80.7% |
| Netherlands | $1,656,574 | 3.3% |
| EIRE | $1,424,283 | 2.8% |
| Germany | $1,072,649 | 2.1% |

### 6. Revenue by Quarter
```sql
SELECT quarter,
       ROUND(SUM(revenue)::NUMERIC, 2) AS net_revenue
FROM v_transactions
GROUP BY quarter
ORDER BY quarter;
```

**Result:**
| Quarter | Revenue |
|---|---|
| Q4 | $16,669,209 |
| Q3 | $15,630,946 |
| Q2 | $12,329,716 |
| Q1 | $4,323,421 |

### 7. Monthly Revenue Trend
```sql
SELECT month,
       ROUND(SUM(revenue)::NUMERIC, 2) AS net_revenue
FROM v_transactions
GROUP BY month
ORDER BY net_revenue DESC;
-- November is peak month: $7,712,836
```

---

## 📈 Power BI Dashboard

### Page 1 — Overview
- 4 KPI Cards: Net Revenue, Total Orders, Total Returns, Avg Order Value
- Line Chart: Monthly Revenue Trend
- Bar Chart: Revenue by Quarter
- Donut Chart: Purchase vs Return
- Slicer: Quarter filter

### Page 2 — Deep Dive
- Bar Chart: Revenue by Country
- Bar Chart: Top 10 Products
- KPI Card: Avg Order Value
- Slicer: Country filter

### DAX Measures
```
Net Revenue =
CALCULATE(
    SUM(v_transactions[revenue]),
    v_transactions[return_flag] = "Purchase"
)

Total Orders = COUNTROWS(v_transactions)

Total Returns =
CALCULATE(
    COUNTROWS(v_transactions),
    v_transactions[return_flag] = "Return"
)

Avg Order Value =
DIVIDE([Net Revenue], [Total Orders])
```

---

## 💡 Key Findings

| # | Finding |
|---|---|
| 1 | Net revenue = $50.49M from 427,554 transactions |
| 2 | UK drives 80.7% of total revenue — heavy geographic concentration |
| 3 | November is peak month at $7.71M — Black Friday effect |
| 4 | Q4 is strongest quarter at $16.67M |
| 5 | Return rate = 1.59% — well below 5-10% industry average |
| 6 | 9 products have negative revenue — returns exceed sales |
| 7 | Customer 17841 placed 7,056 orders — top VIP customer |
| 8 | USA & Canada combined under $50K — massive untapped opportunity |

---

## 📁 Repository Structure

```
ecommerce-transaction-analysis/
├── README.md
├── sql/
│   ├── 01_create_table.sql
│   ├── 02_cleaning.sql
│   ├── 03_feature_engineering.sql
│   ├── 04_view.sql
│   └── 05_analysis.sql
└── dashboard/
    ├── ecom_dash1.png
    └── ecom_dash2.png
```

---

## 👩‍💻 Author

**Qandeel Fatima**
Data Analyst | PostgreSQL | Power BI | SQL

[![LinkedIn](https://img.shields.io/badge/LinkedIn-0077B5?style=for-the-badge&logo=linkedin&logoColor=white)](https://linkedin.com/in/qandeel-fatima-69879a272)

---

*This project is part of my data analytics portfolio. Feel free to explore the SQL queries and dashboard!*
