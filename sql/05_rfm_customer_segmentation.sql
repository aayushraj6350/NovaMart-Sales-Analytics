-- ==============================================================================
-- PROJECT: NovaMart Global - Sales Performance & Business Analytics
-- SCRIPT:  05_rfm_customer_segmentation.sql
-- PURPOSE: RFM (Recency, Frequency, Monetary) Customer Segmentation Pipeline
-- DIALECT: ANSI SQL / PostgreSQL / MySQL / SQL Server
-- ==============================================================================

-- -----------------------------------------------------------------------------
-- WHAT IS RFM SEGMENTATION?
-- Recency (R): How recently did the customer make a purchase? (Lower days = Better)
-- Frequency (F): How often do they buy? (Higher orders = Better)
-- Monetary (M): How much total revenue have they generated? (Higher spend = Better)
-- -----------------------------------------------------------------------------

WITH reference_date AS (
    -- Set reference date as the maximum date in our transaction dataset
    SELECT MAX(d.date) AS max_date
    FROM fact_sales f
    JOIN dim_date d ON f.order_date_key = d.date_key
),
rfm_base AS (
    -- 1. Calculate raw Recency, Frequency, and Monetary values per customer
    SELECT 
        c.customer_id,
        c.customer_name,
        c.segment,
        r.region_name,
        (ref.max_date - MAX(d.date)) AS recency_days,
        COUNT(DISTINCT f.order_id) AS frequency_orders,
        ROUND(SUM(f.net_revenue), 2) AS monetary_total_spend,
        ROUND(AVG(f.net_revenue), 2) AS avg_order_value
    FROM fact_sales f
    JOIN dim_customers c ON f.customer_id = c.customer_id
    JOIN dim_regions r ON c.region_id = r.region_id
    JOIN dim_date d ON f.order_date_key = d.date_key
    CROSS JOIN reference_date ref
    GROUP BY c.customer_id, c.customer_name, c.segment, r.region_name, ref.max_date
),
rfm_scores AS (
    -- 2. Assign quintile scores (1 to 5) using NTILE() window function
    -- Recency: 5 is best (most recent, smallest days) -> ORDER BY recency_days DESC
    -- Frequency: 5 is best (most orders) -> ORDER BY frequency_orders ASC
    -- Monetary: 5 is best (highest spend) -> ORDER BY monetary_total_spend ASC
    SELECT 
        customer_id,
        customer_name,
        segment,
        region_name,
        recency_days,
        frequency_orders,
        monetary_total_spend,
        avg_order_value,
        NTILE(5) OVER (ORDER BY recency_days DESC) AS r_score,
        NTILE(5) OVER (ORDER BY frequency_orders ASC) AS f_score,
        NTILE(5) OVER (ORDER BY monetary_total_spend ASC) AS m_score
    FROM rfm_base
),
rfm_segmented AS (
    -- 3. Combine scores into an RFM string and classify into Business Segments
    SELECT 
        customer_id,
        customer_name,
        segment,
        region_name,
        recency_days,
        frequency_orders,
        monetary_total_spend,
        avg_order_value,
        r_score,
        f_score,
        m_score,
        CONCAT(r_score, f_score, m_score) AS rfm_combined_score,
        ROUND((r_score + f_score + m_score) / 3.0, 2) AS rfm_avg_score,
        CASE 
            WHEN r_score >= 4 AND f_score >= 4 AND m_score >= 4 THEN 'Champions'
            WHEN r_score >= 3 AND f_score >= 3 AND m_score >= 3 THEN 'Loyal Customers'
            WHEN r_score >= 4 AND f_score <= 2 THEN 'Recent / Promising'
            WHEN r_score >= 3 AND f_score >= 1 AND m_score >= 3 THEN 'Potential Loyalists'
            WHEN r_score <= 2 AND f_score >= 3 AND m_score >= 3 THEN 'At Risk (High Value)'
            WHEN r_score <= 2 AND f_score >= 4 AND m_score >= 4 THEN 'Cant Lose Them'
            WHEN r_score <= 2 AND f_score <= 2 AND m_score >= 3 THEN 'About to Sleep'
            WHEN r_score <= 2 AND f_score <= 2 AND m_score <= 2 THEN 'Hibernating / Lost'
            ELSE 'General Active Customers'
        END AS customer_tier
    FROM rfm_scores
)
-- 4. Segment Summary & Actionable Marketing Strategy View
SELECT 
    customer_tier,
    COUNT(*) AS total_customers,
    ROUND((COUNT(*)::NUMERIC / (SELECT COUNT(*) FROM rfm_segmented)) * 100, 1) AS customer_share_pct,
    ROUND(AVG(recency_days), 0) AS avg_recency_days,
    ROUND(AVG(frequency_orders), 1) AS avg_orders_placed,
    ROUND(AVG(monetary_total_spend), 2) AS avg_customer_spend,
    ROUND(SUM(monetary_total_spend), 2) AS total_segment_revenue,
    ROUND((SUM(monetary_total_spend) / (SELECT SUM(monetary_total_spend) FROM rfm_segmented)) * 100, 1) AS revenue_contribution_pct,
    CASE 
        WHEN customer_tier = 'Champions' THEN 'Reward VIP loyalty, early product access, exclusive events'
        WHEN customer_tier = 'Loyal Customers' THEN 'Upsell premium bundles, personalized thank-you perks'
        WHEN customer_tier = 'Recent / Promising' THEN 'Onboarding email sequences, discount on 2nd purchase'
        WHEN customer_tier = 'Potential Loyalists' THEN 'Recommend complementary items, loyalty program membership'
        WHEN customer_tier = 'At Risk (High Value)' THEN 'Urgent win-back campaigns, dedicated account manager reachout'
        WHEN customer_tier = 'Cant Lose Them' THEN 'Special heavy discount incentives, surveys to resolve friction'
        WHEN customer_tier = 'About to Sleep' THEN 'Re-engagement campaigns with limited-time offers'
        ELSE 'Low-cost automated re-activation or standard newsletters'
    END AS strategic_recommendation
FROM rfm_segmented
GROUP BY customer_tier
ORDER BY total_segment_revenue DESC;
