-- ==============================================================================
-- PROJECT: NovaMart Global - Sales Performance & Business Analytics
-- SCRIPT:  06_business_kpi_views.sql
-- PURPOSE: Production Database Views for Executive & Power BI Ingestion
-- DIALECT: ANSI SQL / PostgreSQL / MySQL / SQL Server
-- ==============================================================================

-- -----------------------------------------------------------------------------
-- VIEW 1: MONTHLY SALES & REVENUE KPI VIEW
-- Feeds time-series charts, monthly performance trackers, and financial audits
-- -----------------------------------------------------------------------------
CREATE OR REPLACE VIEW vw_monthly_sales_kpi AS
SELECT 
    d.year,
    d.quarter,
    d.year_quarter,
    d.month_number,
    d.month_name,
    d.year_month,
    COUNT(DISTINCT f.order_id) AS total_orders,
    COUNT(DISTINCT f.customer_id) AS unique_customers,
    SUM(f.quantity) AS total_units_sold,
    ROUND(SUM(f.gross_revenue), 2) AS gross_sales,
    ROUND(SUM(f.discount_amount), 2) AS total_discounts,
    ROUND(SUM(f.net_revenue), 2) AS net_revenue,
    ROUND(SUM(f.total_cost), 2) AS cogs_cost,
    ROUND(SUM(f.profit), 2) AS gross_profit,
    ROUND((SUM(f.profit) / NULLIF(SUM(f.net_revenue), 0)) * 100, 2) AS profit_margin_pct,
    ROUND(SUM(f.net_revenue) / NULLIF(COUNT(DISTINCT f.order_id), 0), 2) AS average_order_value_aov,
    ROUND((SUM(CASE WHEN f.is_returned = 1 THEN 1 ELSE 0 END)::NUMERIC / COUNT(*)) * 100, 2) AS return_rate_pct
FROM fact_sales f
JOIN dim_date d ON f.order_date_key = d.date_key
GROUP BY d.year, d.quarter, d.year_quarter, d.month_number, d.month_name, d.year_month;

-- -----------------------------------------------------------------------------
-- VIEW 2: PRODUCT CATEGORY & SUB-CATEGORY PERFORMANCE VIEW
-- Feeds category comparison matrices, margin analysis, and inventory optimization
-- -----------------------------------------------------------------------------
CREATE OR REPLACE VIEW vw_product_performance AS
SELECT 
    p.category,
    p.sub_category,
    p.product_id,
    p.product_name,
    COUNT(DISTINCT f.order_id) AS order_count,
    SUM(f.quantity) AS units_sold,
    ROUND(SUM(f.net_revenue), 2) AS total_net_revenue,
    ROUND(SUM(f.profit), 2) AS total_profit,
    ROUND((SUM(f.profit) / NULLIF(SUM(f.net_revenue), 0)) * 100, 2) AS profit_margin_pct,
    ROUND(AVG(f.discount_percent) * 100, 2) AS avg_discount_pct,
    ROUND((SUM(CASE WHEN f.is_returned = 1 THEN 1 ELSE 0 END)::NUMERIC / COUNT(*)) * 100, 2) AS return_rate_pct
FROM fact_sales f
JOIN dim_products p ON f.product_id = p.product_id
GROUP BY p.category, p.sub_category, p.product_id, p.product_name;

-- -----------------------------------------------------------------------------
-- VIEW 3: REGIONAL & TERRITORY PROFITABILITY VIEW
-- Feeds geographical map visuals and territory manager scorecards
-- -----------------------------------------------------------------------------
CREATE OR REPLACE VIEW vw_regional_profitability AS
SELECT 
    r.region_name,
    r.country,
    r.zone,
    r.regional_manager,
    COUNT(DISTINCT f.order_id) AS total_orders,
    COUNT(DISTINCT f.customer_id) AS total_customers,
    ROUND(SUM(f.net_revenue), 2) AS total_revenue,
    ROUND(SUM(f.profit), 2) AS total_profit,
    ROUND((SUM(f.profit) / NULLIF(SUM(f.net_revenue), 0)) * 100, 2) AS profit_margin_pct,
    ROUND(SUM(f.shipping_cost), 2) AS total_shipping_cost,
    ROUND(SUM(f.net_revenue) / NULLIF(COUNT(DISTINCT f.customer_id), 0), 2) AS revenue_per_customer
FROM fact_sales f
JOIN dim_regions r ON f.region_id = r.region_id
GROUP BY r.region_name, r.country, r.zone, r.regional_manager;

-- -----------------------------------------------------------------------------
-- VIEW 4: CUSTOMER RFM & LIFETIME VALUE VIEW
-- Ready-made view for marketing segmentation dashboards
-- -----------------------------------------------------------------------------
CREATE OR REPLACE VIEW vw_customer_rfm_summary AS
WITH rfm_calc AS (
    SELECT 
        c.customer_id,
        c.customer_name,
        c.segment,
        r.region_name,
        r.country,
        c.acquisition_date,
        MAX(d.date) AS last_order_date,
        COUNT(DISTINCT f.order_id) AS total_orders,
        SUM(f.quantity) AS total_items_purchased,
        ROUND(SUM(f.net_revenue), 2) AS lifetime_net_spend,
        ROUND(SUM(f.profit), 2) AS lifetime_profit_contributed,
        ROUND(AVG(f.net_revenue), 2) AS avg_order_value
    FROM fact_sales f
    JOIN dim_customers c ON f.customer_id = c.customer_id
    JOIN dim_regions r ON c.region_id = r.region_id
    JOIN dim_date d ON f.order_date_key = d.date_key
    GROUP BY c.customer_id, c.customer_name, c.segment, r.region_name, r.country, c.acquisition_date
)
SELECT 
    *,
    CURRENT_DATE - last_order_date AS days_since_last_purchase,
    CASE 
        WHEN lifetime_net_spend >= 10000 THEN 'Platinum Tier'
        WHEN lifetime_net_spend >= 5000 THEN 'Gold Tier'
        WHEN lifetime_net_spend >= 2000 THEN 'Silver Tier'
        ELSE 'Bronze Tier'
    END AS customer_value_tier
FROM rfm_calc;
