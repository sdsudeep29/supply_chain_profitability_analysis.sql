-- DATABASE SETUP

CREATE DATABASE IF NOT EXISTS supply_chain_analysis;
USE supply_chain_analysis;


-- TABLE CREATION

CREATE TABLE IF NOT EXISTS orders_and_shipments (
    order_id INT,
    order_item_id INT,

    order_yearmonth VARCHAR(10),
    order_year INT,
    order_month INT,
    order_day INT,
    order_time VARCHAR(20),

    order_quantity INT,

    product_department VARCHAR(100),
    product_category VARCHAR(100),
    product_name VARCHAR(255),

    customer_id INT,
    customer_market VARCHAR(50),
    customer_region VARCHAR(50),
    customer_country VARCHAR(50),

    warehouse_country VARCHAR(50),

    shipment_year INT,
    shipment_month INT,
    shipment_day INT,
    shipment_mode VARCHAR(50),

    shipment_days_scheduled VARCHAR(20),

    gross_sales VARCHAR(50),
    discount_pct VARCHAR(50),
    profit VARCHAR(50)
);


/* 
   INITIAL DATA EXPLORATION
   Goal: Understand how messy the financial columns are before
   applying any business logic. */
   

-- Checking discount values (often contains '-' or blanks)
SELECT DISTINCT discount_pct
FROM orders_and_shipments
LIMIT 20;

-- Identify non-numeric gross sales values
SELECT DISTINCT gross_sales
FROM orders_and_shipments
WHERE gross_sales NOT REGEXP '^[0-9]'
LIMIT 10;

-- Identify non-numeric or invalid profit values
SELECT DISTINCT profit
FROM orders_and_shipments
WHERE profit NOT REGEXP '^-?[0-9]'
LIMIT 10;


/* 
   CLEANED DATA LAYER (BASE CTE)
   This CTE is reused across all KPIs.
   Business principle:
   - Raw data stays untouched
   - Only valid numeric values are cast
   - Invalid values are treated as NULL
   */

WITH clean_orders AS (
    SELECT
        order_id,
        order_item_id,
        product_category,
        product_name,
        shipment_mode,

        /* Gross sales should always be numeric to count as revenue */
        CASE
            WHEN gross_sales REGEXP '^[0-9]+(\\.[0-9]+)?$'
            THEN CAST(gross_sales AS DECIMAL(12,2))
        END AS gross_sales_clean,

        /* Discount may or may not exist; NULL means unknown */
        CASE
            WHEN discount_pct REGEXP '^[0-9]+(\\.[0-9]+)?$'
            THEN CAST(discount_pct AS DECIMAL(12,2))
        END AS discount_pct_clean,

        /* Profit can be negative (loss-making orders) */
        CASE
            WHEN profit REGEXP '^-?[0-9]+(\\.[0-9]+)?$'
            THEN CAST(profit AS DECIMAL(12,2))
        END AS profit_clean,

        /* Shipment days must be whole numbers in MySQL */
        CASE
            WHEN shipment_days_scheduled REGEXP '^[0-9]+$'
            THEN CAST(shipment_days_scheduled AS SIGNED)
        END AS scheduled_days

    FROM orders_and_shipments
)


/* 
   KPI 1: OVERALL BUSINESS PERFORMANCE
   Question:
   - What is total revenue?
   - What is total profit?
   - What is overall profit margin?
   Business rule:
   - KPIs are calculated ONLY on valid revenue rows
    */

SELECT
    SUM(gross_sales_clean) AS total_revenue,
    SUM(COALESCE(profit_clean, 0)) AS total_profit,

    /* Profit margin = Profit / Revenue (defensive division) */
    (SUM(COALESCE(profit_clean, 0)) /
     NULLIF(SUM(gross_sales_clean), 0)) * 1.0 AS profit_margin

FROM clean_orders
WHERE gross_sales_clean IS NOT NULL;


/* 
   KPI 2: PRODUCT CATEGORY PERFORMANCE
   Question:
   - Which categories generate high revenue but low margins?
   This helps identify pricing or cost structure problems.
   */

SELECT
    product_category,
    COUNT(*) AS order_lines,
    SUM(gross_sales_clean) AS category_revenue,
    SUM(COALESCE(profit_clean, 0)) AS category_profit,

    (SUM(COALESCE(profit_clean, 0)) /
     NULLIF(SUM(gross_sales_clean), 0)) * 1.0 AS category_profit_margin

FROM clean_orders
WHERE gross_sales_clean IS NOT NULL
GROUP BY product_category
ORDER BY category_revenue DESC;


/* 
   KPI 3: IMPACT OF DISCOUNTS ON PROFITABILITY
   Question:
   - Are discounts actually improving performance?
   - Or are they hurting margins?
   */

SELECT
    product_category,
    SUM(gross_sales_clean) AS category_revenue,
    SUM(COALESCE(profit_clean, 0)) AS category_profit,

    /* Average discount only where discounts exist */
    AVG(discount_pct_clean) AS avg_discount_pct,

    /* How frequently discounts are used */
    COUNT(discount_pct_clean) AS discounted_order_lines,
    COUNT(*) AS total_order_lines,

    (COUNT(discount_pct_clean) * 1.0 /
     NULLIF(COUNT(*), 0)) AS discount_penetration_rate,

    (SUM(COALESCE(profit_clean, 0)) /
     NULLIF(SUM(gross_sales_clean), 0)) * 1.0 AS category_profit_margin

FROM clean_orders
WHERE gross_sales_clean IS NOT NULL
GROUP BY product_category
ORDER BY category_profit_margin ASC;


/* 
   KPI 4: SHIPMENT MODE VS PROFITABILITY
   Question:
   - Do faster or premium shipment modes hurt margins?
   - Are some modes operationally inefficient?
   */

SELECT
    shipment_mode,
    COUNT(*) AS order_lines,
    SUM(gross_sales_clean) AS mode_revenue,
    SUM(COALESCE(profit_clean, 0)) AS mode_profit,

    /* Helps understand order size differences */
    SUM(gross_sales_clean) / NULLIF(COUNT(*), 0) AS avg_revenue_per_order,

    (SUM(COALESCE(profit_clean, 0)) /
     NULLIF(SUM(gross_sales_clean), 0)) * 1.0 AS mode_profit_margin

FROM clean_orders
WHERE gross_sales_clean IS NOT NULL
GROUP BY shipment_mode
ORDER BY mode_profit_margin DESC;


/* 
   KPI 5: SHIPMENT DURATION VS PROFITABILITY
   Question:
   - Are faster deliveries more expensive?
   - Is there a profitable shipment-speed sweet spot?
   Note:
   We bucket shipment days to make interpretation easier.
   */

WITH shipment_speed_bucket AS (
    SELECT
        CASE
            WHEN scheduled_days <= 2 THEN '0-2 days'
            WHEN scheduled_days BETWEEN 3 AND 5 THEN '3-5 days'
            WHEN scheduled_days BETWEEN 6 AND 10 THEN '6-10 days'
            WHEN scheduled_days > 10 THEN '10+ days'
        END AS shipment_speed_bucket,

        gross_sales_clean,
        profit_clean

    FROM clean_orders
    WHERE gross_sales_clean IS NOT NULL
      AND scheduled_days IS NOT NULL
)

SELECT
    shipment_speed_bucket,
    COUNT(*) AS order_lines,
    SUM(gross_sales_clean) AS bucket_revenue,
    SUM(COALESCE(profit_clean, 0)) AS bucket_profit,

    (SUM(COALESCE(profit_clean, 0)) /
     NULLIF(SUM(gross_sales_clean), 0)) * 1.0 AS bucket_profit_margin

FROM shipment_speed_bucket
GROUP BY shipment_speed_bucket
ORDER BY bucket_revenue DESC;


/* 
   END OF ANALYSIS
   Key takeaway:
   This project demonstrates how SQL can be used not just
   for querying data, but for making structured, defensible
   business decisions using real-world messy datasets.
   */
