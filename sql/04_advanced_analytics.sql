-- ==============================================================================
-- PROJECT: NovaMart Global - Sales Performance & Business Analytics
-- SCRIPT:  04_advanced_analytics.sql
-- PURPOSE: Advanced SQL Analytics, Window Functions, Time Intelligence & Rankings
-- DIALECT: ANSI SQL / PostgreSQL / MySQL / SQL Server
-- ==============================================================================

-- -----------------------------------------------------------------------------
-- 1. MONTH-OVER-MONTH (MoM) & YEAR-OVER-YEAR (YoY) SALES GROWTH
-- Demonstrates: LAG() Window Function, CTEs, and Growth Rate % Calculations
-- -----------------------------------------------------------------------------
WITH monthly_sales AS (
    SELECT 
        d.year,
        d.month_number,
        d.year_month,
        ROUND(SUM(f.net_revenue), 2) AS current_month_revenue,
        ROUND(SUM(f.profit), 2) AS current_month_profit,
        COUNT(DISTINCT f.order_id) AS total_orders
    FROM fact_sales f
    JOIN dim_date d ON f.order_date_key = d.date_key
    GROUP BY d.year, d.month_number, d.year_month
),
growth_calculations AS (
    SELECT 
        year,
        month_number,
        year_month,
        current_month_revenue,
        current_month_profit,
        total_orders,
        -- Previous Month Revenue (MoM)
        LAG(current_month_revenue, 1) OVER (ORDER BY year, month_number) AS prev_month_revenue,
        -- Same Month Previous Year Revenue (YoY)
        LAG(current_month_revenue, 12) OVER (ORDER BY year, month_number) AS prev_year_revenue
    FROM monthly_sales
)
SELECT 
    year_month,
    current_month_revenue,
    prev_month_revenue,
    ROUND(
        ((current_month_revenue - prev_month_revenue) / NULLIF(prev_month_revenue, 0)) * 100, 
        2
    ) AS mom_growth_pct,
    prev_year_revenue,
    ROUND(
        ((current_month_revenue - prev_year_revenue) / NULLIF(prev_year_revenue, 0)) * 100, 
        2
    ) AS yoy_growth_pct
FROM growth_calculations
ORDER BY year_month;

-- -----------------------------------------------------------------------------
-- 2. RUNNING TOTAL REVENUE & 3-MONTH MOVING AVERAGE
-- Demonstrates: SUM() OVER (ROWS BETWEEN ...), AVG() OVER (ROWS BETWEEN ...)
-- -----------------------------------------------------------------------------
WITH monthly_revenue AS (
    SELECT 
        d.year,
        d.month_number,
        d.year_month,
        SUM(f.net_revenue) AS monthly_sales
    FROM fact_sales f
    JOIN dim_date d ON f.order_date_key = d.date_key
    GROUP BY d.year, d.month_number, d.year_month
)
SELECT 
    year_month,
    ROUND(monthly_sales, 2) AS monthly_sales,
    -- Running Cumulative Total across each Year
    ROUND(SUM(monthly_sales) OVER (PARTITION BY year ORDER BY month_number), 2) AS ytd_running_sales,
    -- Lifetime Running Total
    ROUND(SUM(monthly_sales) OVER (ORDER BY year, month_number), 2) AS cumulative_lifetime_sales,
    -- 3-Month Trailing Moving Average (Smooths out short-term fluctuations)
    ROUND(AVG(monthly_sales) OVER (
        ORDER BY year, month_number 
        ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
    ), 2) AS three_month_moving_avg
FROM monthly_revenue
ORDER BY year_month;

-- -----------------------------------------------------------------------------
-- 3. TOP 3 BEST-SELLING PRODUCTS IN EACH CATEGORY (RANKING WINDOW FUNCTION)
-- Demonstrates: DENSE_RANK() OVER (PARTITION BY ... ORDER BY ...)
-- -----------------------------------------------------------------------------
WITH product_ranks AS (
    SELECT 
        p.category,
        p.product_id,
        p.product_name,
        SUM(f.quantity) AS total_units_sold,
        ROUND(SUM(f.net_revenue), 2) AS total_revenue,
        ROUND(SUM(f.profit), 2) AS total_profit,
        DENSE_RANK() OVER (
            PARTITION BY p.category 
            ORDER BY SUM(f.net_revenue) DESC
        ) AS rank_in_category
    FROM fact_sales f
    JOIN dim_products p ON f.product_id = p.product_id
    GROUP BY p.category, p.product_id, p.product_name
)
SELECT 
    category,
    rank_in_category,
    product_name,
    total_units_sold,
    total_revenue,
    total_profit
FROM product_ranks
WHERE rank_in_category <= 3
ORDER BY category, rank_in_category;

-- -----------------------------------------------------------------------------
-- 4. PARETO ANALYSIS (80/20 RULE) ON PRODUCT REVENUE
-- Demonstrates: Cumulative % distribution to identify top 20% products generating 80% sales
-- -----------------------------------------------------------------------------
WITH product_contributions AS (
    SELECT 
        p.product_id,
        p.product_name,
        p.category,
        SUM(f.net_revenue) AS product_revenue,
        SUM(SUM(f.net_revenue)) OVER () AS total_company_revenue
    FROM fact_sales f
    JOIN dim_products p ON f.product_id = p.product_id
    GROUP BY p.product_id, p.product_name, p.category
),
cumulative_pcts AS (
    SELECT 
        product_id,
        product_name,
        category,
        ROUND(product_revenue, 2) AS product_revenue,
        ROUND(
            (SUM(product_revenue) OVER (ORDER BY product_revenue DESC) / total_company_revenue) * 100, 
            2
        ) AS cumulative_revenue_pct,
        PERCENT_RANK() OVER (ORDER BY product_revenue DESC) AS percentile_rank
    FROM product_contributions
)
SELECT 
    product_id,
    product_name,
    category,
    product_revenue,
    cumulative_revenue_pct,
    CASE 
        WHEN cumulative_revenue_pct <= 80.0 THEN 'Class A (Top 80% Revenue)'
        WHEN cumulative_revenue_pct <= 95.0 THEN 'Class B (Next 15% Revenue)'
        ELSE 'Class C (Bottom 5% Long-Tail)'
    END AS pareto_classification
FROM cumulative_pcts
ORDER BY product_revenue DESC;

-- -----------------------------------------------------------------------------
-- 5. CUSTOMER COHORT RETENTION ANALYSIS (BY ACQUISITION QUARTER)
-- Demonstrates: Multi-period cohort tracking to evaluate customer retention over time
-- -----------------------------------------------------------------------------
WITH customer_first_order AS (
    SELECT 
        c.customer_id,
        MIN(d.year_quarter) AS cohort_quarter
    FROM fact_sales f
    JOIN dim_customers c ON f.customer_id = c.customer_id
    JOIN dim_date d ON f.order_date_key = d.date_key
    GROUP BY c.customer_id
),
cohort_activity AS (
    SELECT 
        cfo.cohort_quarter,
        d.year_quarter AS activity_quarter,
        COUNT(DISTINCT f.customer_id) AS active_customers,
        ROUND(SUM(f.net_revenue), 2) AS cohort_revenue
    FROM fact_sales f
    JOIN customer_first_order cfo ON f.customer_id = cfo.customer_id
    JOIN dim_date d ON f.order_date_key = d.date_key
    GROUP BY cfo.cohort_quarter, d.year_quarter
)
SELECT 
    cohort_quarter,
    activity_quarter,
    active_customers,
    cohort_revenue
FROM cohort_activity
ORDER BY cohort_quarter, activity_quarter;
