# Data Analyst Placement Interview Preparation Guide (Project Defense)
**Project**: NovaMart Global - Sales Performance & Business Analytics Dashboard  
**Tools Tested**: Excel, SQL, Power BI, Business Acumen  

---

## 1. Project Elevator Pitch (STAR Framework)

**Interviewer Question**: *"Can you walk me through your Sales Performance Dashboard project?"*

> **Situation**: "NovaMart Global, an omnichannel retail company operating across North America, Europe, and Asia Pacific, was experiencing rapid sales growth but lacked visibility into regional profitability, product margin leakage due to heavy discounting, and customer churn."
>
> **Task**: "My objective was to build an end-to-end analytical pipeline—from raw data ingestion, cleaning, and Star-Schema modeling in SQL, to an interactive Power BI business intelligence suite—enabling leadership to track key metrics and optimize commercial decisions."
>
> **Action**: 
> 1. **Data Cleaning & Engineering**: Ingested and cleaned 8,500+ transaction line-items. In SQL and Excel, audited null values, standardized customer data, and verified financial reconciliation formulas.
> 2. **Advanced SQL Analysis**: Wrote complex SQL queries utilizing Window Functions (`LAG()`, `DENSE_RANK()`, `SUM() OVER ()`) to evaluate Month-over-Month and Year-over-Year growth, Pareto 80/20 product distribution, and an end-to-end **RFM Customer Segmentation model** using `NTILE(5)`.
> 3. **Power BI Data Modeling & DAX**: Designed a Kimball Star Schema with 4 Dimension tables and 1 Fact table (1:Many relationships, single-direction filtering). Formulated 25+ DAX measures including Time-Intelligence (`TOTALYTD`, `SAMEPERIODLASTYEAR`, rolling averages) and dynamic KPI status badges.
> 4. **Executive Dashboard**: Created a 4-page responsive reporting interface covering Executive KPIs, Category & SKU Deep-Dive, Regional/Channel performance, and an AI Decomposition Tree for root-cause return analysis.
>
> **Result**: "The dashboard uncovered that 86 high-value accounts ($514K revenue) were at risk of churning, and identified that discounts above 20% on bulky furniture were severely hurting unit margins. My recommendations provided an actionable roadmap to recover ~$102K in at-risk revenue and improve category margins by +3.4%."

---

## 2. Technical SQL Questions & Answers

### Q1: How did you compute Month-over-Month (MoM) and Year-over-Year (YoY) growth in SQL?
**Answer**:
"I used Common Table Expressions (CTEs) combined with the `LAG()` window function. First, I aggregated net revenue by `year_month`. Then in the outer query, I used `LAG(current_revenue, 1) OVER (ORDER BY year, month)` to grab the previous month's revenue, and `LAG(current_revenue, 12)` for the prior year's same month. Finally, I applied the percentage growth formula `((Current - Prev) / NULLIF(Prev, 0)) * 100` to safeguard against division-by-zero errors."

### Q2: How does your RFM Segmentation SQL script work?
**Answer**:
"The script has 4 stages:
1. **Base Metrics**: Groups by customer and calculates Recency (`reference_date - MAX(order_date)`), Frequency (`COUNT(DISTINCT order_id)`), and Monetary (`SUM(net_revenue)`).
2. **NTILE Scoring**: Uses `NTILE(5) OVER (ORDER BY ...)` to divide customers into 5 equal quintiles (1 to 5) for R, F, and M. For Recency, the order is descending so recent buyers receive 5; for Frequency and Monetary, ascending order is used.
3. **Segmentation Matrix**: A `CASE` statement groups scores into strategic buckets such as *Champions* (5-5-5), *Loyal Customers*, *At-Risk High Value* (low R, high F/M), and *Hibernating*.
4. **Business Aggregation**: Calculates the total revenue and headcount per segment with tailored marketing recommendations."

### Q3: What is the difference between `RANK()`, `DENSE_RANK()`, and `ROW_NUMBER()`?
**Answer**:
- `ROW_NUMBER()`: Always gives a unique sequential integer (1, 2, 3, 4) regardless of ties.
- `RANK()`: Assigns the same rank to identical values but skips subsequent numbers (e.g., 1, 2, 2, 4).
- `DENSE_RANK()`: Assigns the same rank to ties without skipping numbers (e.g., 1, 2, 2, 3).  
*"In this project, I used `DENSE_RANK()` partitioned by product category to reliably extract the Top 3 best-selling products per category without skipping positions."*

---

## 3. Power BI & DAX Technical Questions

### Q1: Why did you model your data as a Star Schema rather than keeping a single flat table?
**Answer**:
"While flat tables seem convenient, a Star Schema (Kimball methodology) is the industry standard for Power BI because:
1. **Performance & Compression**: Power BI’s VertiPaq engine compresses columnar dimension tables with low cardinality far more efficiently, drastically reducing RAM usage.
2. **DAX Simplicity**: Writing Time-Intelligence and Filter Context measures (`TOTALYTD`, `CALCULATE`) is much cleaner and less error-prone.
3. **Maintainability**: Dimension attributes (like Customer Email or Regional Manager) live in one place, preventing update anomalies and eliminating Cartesian products."

### Q2: Why did you use `DIVIDE()` instead of the standard `/` operator in DAX?
**Answer**:
"The `DIVIDE()` function inherently performs safe division. If the denominator is zero or blank, `DIVIDE()` returns a blank or a designated alternative result (like 0) instead of throwing an `Infinity` or `#ERROR` on dashboard visual cards."

### Q3: How do you handle role-playing dimensions (e.g., Order Date vs Ship Date)?
**Answer**:
"In my star schema, `fact_sales` has two date keys: `order_date_key` and `ship_date_key`. I established an **Active** relationship between `order_date_key` and `dim_date[date_key]`, and an **Inactive** relationship for `ship_date_key`. When calculating shipping-specific metrics, I activate the inactive relationship on demand using DAX:
`CALCULATE([Total Sales], USERELATIONSHIP(fact_sales[ship_date_key], dim_date[date_key]))`."

---

## 4. Excel Analytical Questions

### Q1: What formulas did you use in Excel and why?
**Answer**:
- `XLOOKUP`: For dynamic, two-way lookups that don't break if columns are inserted or moved, with built-in `[if_not_found]` fallbacks.
- `INDEX/MATCH`: As a robust alternative for matrix coordinate lookups.
- `SUMIFS` & `COUNTIFS`: For multi-condition summary cards (e.g., summing Net Revenue where Region = 'North America' and Status = 'Delivered').
- `AVERAGEIF`: For computing category-level average discount rates.

---

## 5. Behavioral & Business Acumen Questions

### Q1: What was the biggest challenge you encountered in this project, and how did you resolve it?
**Answer**:
"A key challenge was analyzing return rate impact without distorting gross sales totals. If returns were simply deleted or hardcoded as negative rows, historical sales trends and order volumes became misleading. I resolved this by keeping transaction rows intact with explicit `is_returned` flags and return reason tags. I then created separate DAX measures for Gross Sales, Refunded Amount, and Net Realized Sales, ensuring accurate audit trails."

### Q2: If leadership asked you to cut costs tomorrow based on this data, what would you propose?
**Answer**:
"I would propose three immediate steps:
1. **Cap furniture discounts at 12%**: High discounts on bulky items eat up entire unit profits due to heavy freight costs.
2. **Prioritize the 86 At-Risk VIP accounts**: Retaining existing high-spend accounts costs 5x less than acquiring new cold leads.
3. **Address transit damage in Standard Shipping**: 44% of returns were due to carrier damage or delay. Enforcing packaging quality standards will directly reduce refund write-offs."
