-- ==============================================================================
-- PROJECT: NovaMart Global - Sales Performance & Business Analytics
-- SCRIPT:  02_data_cleaning.sql
-- PURPOSE: Data Quality Auditing, Deduplication, NULL Handling & Normalization
-- DIALECT: ANSI SQL / PostgreSQL / MySQL / SQL Server
-- ==============================================================================

-- -----------------------------------------------------------------------------
-- 1. IDENTIFY & AUDIT DUPLICATE RECORDS
-- Scenario: Ensuring each transaction line item is unique by checking order_id & product_id
-- -----------------------------------------------------------------------------
WITH duplicate_check AS (
    SELECT 
        order_id,
        product_id,
        COUNT(*) AS occurrence_count
    FROM fact_sales
    GROUP BY order_id, product_id
    HAVING COUNT(*) > 1
)
SELECT 
    COUNT(*) AS total_duplicate_pairs,
    COALESCE(SUM(occurrence_count), 0) AS total_affected_rows
FROM duplicate_check;

-- Remove duplicates keeping the lowest sales_id (Demonstration query)
/*
DELETE FROM fact_sales
WHERE sales_id NOT IN (
    SELECT MIN(sales_id)
    FROM fact_sales
    GROUP BY order_id, product_id
);
*/

-- -----------------------------------------------------------------------------
-- 2. NULL VALUE & DATA COMPLETENESS AUDIT
-- Checking critical fields across fact and dimension tables
-- -----------------------------------------------------------------------------
SELECT 
    'fact_sales' AS table_name,
    COUNT(*) AS total_records,
    SUM(CASE WHEN order_id IS NULL THEN 1 ELSE 0 END) AS missing_order_ids,
    SUM(CASE WHEN customer_id IS NULL THEN 1 ELSE 0 END) AS missing_customers,
    SUM(CASE WHEN product_id IS NULL THEN 1 ELSE 0 END) AS missing_products,
    SUM(CASE WHEN net_revenue IS NULL OR net_revenue <= 0 THEN 1 ELSE 0 END) AS invalid_revenues,
    SUM(CASE WHEN profit IS NULL THEN 1 ELSE 0 END) AS missing_profits
FROM fact_sales;

-- -----------------------------------------------------------------------------
-- 3. STANDARDIZE TEXT FIELDS (Email Normalization & Name Trimming)
-- -----------------------------------------------------------------------------
-- Ensure all customer emails are lowercase and free of trailing whitespaces
UPDATE dim_customers
SET 
    email = LOWER(TRIM(email)),
    customer_name = TRIM(customer_name);

-- -----------------------------------------------------------------------------
-- 4. OUTLIER & ANOMALY DETECTION IN REVENUE & DISCOUNTS
-- Flag transactions where discount exceeded 50% or profit margin was abnormally negative
-- -----------------------------------------------------------------------------
SELECT 
    sales_id,
    order_id,
    customer_id,
    product_id,
    gross_revenue,
    discount_percent,
    net_revenue,
    profit,
    profit_margin_pct,
    CASE 
        WHEN discount_percent > 0.40 THEN 'High Discount Alert (>40%)'
        WHEN profit < -200 THEN 'Severe Negative Margin'
        WHEN quantity > 50 THEN 'Bulk Outlier Order'
        ELSE 'Normal'
    END AS anomaly_flag
FROM fact_sales
WHERE discount_percent > 0.40 
   OR profit < -200
   OR quantity > 50
ORDER BY profit ASC;

-- -----------------------------------------------------------------------------
-- 5. RECONCILE REVENUE CALCULATIONS
-- Verify: Net Revenue = Gross Revenue - Discount Amount
-- -----------------------------------------------------------------------------
SELECT 
    sales_id,
    order_id,
    gross_revenue,
    discount_amount,
    net_revenue,
    (gross_revenue - discount_amount) AS calculated_net_revenue,
    ABS(net_revenue - (gross_revenue - discount_amount)) AS variance
FROM fact_sales
WHERE ABS(net_revenue - (gross_revenue - discount_amount)) > 0.01;

-- -----------------------------------------------------------------------------
-- 6. DATE CONSISTENCY & SHIPPING LAG VALIDATION
-- Ensure ship_date is always greater than or equal to order_date
-- -----------------------------------------------------------------------------
SELECT 
    f.sales_id,
    f.order_id,
    d_order.date AS order_date,
    d_ship.date AS ship_date,
    (d_ship.date - d_order.date) AS shipping_lag_days
FROM fact_sales f
JOIN dim_date d_order ON f.order_date_key = d_order.date_key
JOIN dim_date d_ship  ON f.ship_date_key = d_ship.date_key
WHERE d_ship.date < d_order.date;
