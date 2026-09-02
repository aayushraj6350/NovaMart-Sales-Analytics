-- ==============================================================================
-- PROJECT: NovaMart Global - Sales Performance & Business Analytics
-- SCRIPT:  03_exploratory_analysis.sql
-- PURPOSE: Baseline Exploratory Data Analysis (EDA) & Core Business Metrics
-- DIALECT: ANSI SQL / PostgreSQL / MySQL / SQL Server
-- ==============================================================================

-- -----------------------------------------------------------------------------
-- 1. EXECUTIVE KPI SUMMARY
-- High-level snapshot of overall business health
-- -----------------------------------------------------------------------------
SELECT 
    COUNT(DISTINCT order_id) AS total_orders,
    COUNT(DISTINCT customer_id) AS total_unique_customers,
    SUM(quantity) AS total_units_sold,
    ROUND(SUM(gross_revenue), 2) AS total_gross_sales,
    ROUND(SUM(discount_amount), 2) AS total_discount_given,
    ROUND(SUM(net_revenue), 2) AS total_net_revenue,
    ROUND(SUM(profit), 2) AS total_net_profit,
    ROUND((SUM(profit) / SUM(net_revenue)) * 100, 2) AS overall_profit_margin_pct,
    ROUND(SUM(net_revenue) / COUNT(DISTINCT order_id), 2) AS average_order_value_aov,
    ROUND((SUM(CASE WHEN is_returned = 1 THEN 1 ELSE 0 END)::NUMERIC / COUNT(*)) * 100, 2) AS return_rate_pct
FROM fact_sales;

-- -----------------------------------------------------------------------------
-- 2. SALES PERFORMANCE BY PRODUCT CATEGORY & SUB-CATEGORY
-- Identifying high-revenue drivers vs margin laggards
-- -----------------------------------------------------------------------------
SELECT 
    p.category,
    p.sub_category,
    COUNT(DISTINCT f.order_id) AS order_volume,
    SUM(f.quantity) AS units_sold,
    ROUND(SUM(f.net_revenue), 2) AS net_revenue,
    ROUND(SUM(f.profit), 2) AS gross_profit,
    ROUND((SUM(f.profit) / SUM(f.net_revenue)) * 100, 2) AS profit_margin_pct,
    ROUND(AVG(f.discount_percent) * 100, 2) AS avg_discount_applied_pct
FROM fact_sales f
JOIN dim_products p ON f.product_id = p.product_id
GROUP BY p.category, p.sub_category
ORDER BY net_revenue DESC;

-- -----------------------------------------------------------------------------
-- 3. REGIONAL & GEOGRAPHIC PROFITABILITY
-- Evaluating revenue, profitability, and return rates by market
-- -----------------------------------------------------------------------------
SELECT 
    r.region_name,
    r.country,
    r.regional_manager,
    COUNT(DISTINCT f.order_id) AS total_orders,
    ROUND(SUM(f.net_revenue), 2) AS net_revenue,
    ROUND(SUM(f.profit), 2) AS net_profit,
    ROUND((SUM(f.profit) / SUM(f.net_revenue)) * 100, 2) AS profit_margin_pct,
    ROUND((SUM(CASE WHEN f.is_returned = 1 THEN 1 ELSE 0 END)::NUMERIC / COUNT(*)) * 100, 2) AS return_rate_pct
FROM fact_sales f
JOIN dim_regions r ON f.region_id = r.region_id
GROUP BY r.region_name, r.country, r.regional_manager
ORDER BY net_revenue DESC;

-- -----------------------------------------------------------------------------
-- 4. SALES CHANNEL & SHIP MODE PERFORMANCE
-- Omnichannel split: Direct Online vs Partner Marketplace vs Corporate Portal
-- -----------------------------------------------------------------------------
SELECT 
    f.sales_channel,
    f.ship_mode,
    COUNT(DISTINCT f.order_id) AS total_orders,
    ROUND(SUM(f.net_revenue), 2) AS total_revenue,
    ROUND(AVG(f.net_revenue), 2) AS avg_ticket_size,
    ROUND(SUM(f.shipping_cost), 2) AS total_logistics_cost
FROM fact_sales f
GROUP BY f.sales_channel, f.ship_mode
ORDER BY total_revenue DESC;

-- -----------------------------------------------------------------------------
-- 5. TOP 10 BEST-SELLING PRODUCTS BY NET REVENUE
-- -----------------------------------------------------------------------------
SELECT 
    p.product_id,
    p.product_name,
    p.category,
    SUM(f.quantity) AS total_units_sold,
    ROUND(SUM(f.net_revenue), 2) AS total_revenue,
    ROUND(SUM(f.profit), 2) AS total_profit,
    ROUND((SUM(f.profit) / SUM(f.net_revenue)) * 100, 2) AS profit_margin_pct
FROM fact_sales f
JOIN dim_products p ON f.product_id = p.product_id
GROUP BY p.product_id, p.product_name, p.category
ORDER BY total_revenue DESC
LIMIT 10;

-- -----------------------------------------------------------------------------
-- 6. RETURN REASON DEEP-DIVE
-- Analysis of defect rates and reasons for returns
-- -----------------------------------------------------------------------------
SELECT 
    f.return_reason,
    COUNT(*) AS total_returns,
    ROUND(SUM(f.net_revenue), 2) AS refunded_revenue,
    ROUND((COUNT(*)::NUMERIC / (SELECT COUNT(*) FROM fact_sales WHERE is_returned = 1)) * 100, 2) AS share_of_all_returns_pct
FROM fact_sales f
WHERE f.is_returned = 1
GROUP BY f.return_reason
ORDER BY total_returns DESC;
