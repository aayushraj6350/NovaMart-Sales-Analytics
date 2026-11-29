# 📊 NovaMart Global — End-to-End Sales Performance & Business Analytics Dashboard

[![Power BI](https://img.shields.io/badge/Power_BI-F2C811?style=for-the-badge&logo=powerbi&logoColor=black)](https://powerbi.microsoft.com/)
[![SQL](https://img.shields.io/badge/SQL-4479A1?style=for-the-badge&logo=postgresql&logoColor=white)](https://www.postgresql.org/)
[![Excel](https://img.shields.io/badge/Microsoft_Excel-217346?style=for-the-badge&logo=microsoftexcel&logoColor=white)](https://www.microsoft.com/en-us/microsoft-365/excel)
[![Python](https://img.shields.io/badge/Python_3.10+-3776AB?style=for-the-badge&logo=python&logoColor=white)](https://www.python.org/)
[![Status](https://img.shields.io/badge/Project_Status-Job_Ready_Portfolio-success?style=for-the-badge)]()

> An enterprise-grade, omnichannel retail analytics project designed to evaluate sales revenue trends, product profitability, regional market dynamics, and customer lifetime value using **Microsoft Excel**, **SQL (ANSI/PostgreSQL)**, and **Microsoft Power BI**.

---
[Live Demo](https://novamart-sales-analytics.netlify.app/)   



## 📑 Project Navigation & Quick Links
- 🎯 [Business Problem & Objective](#-business-problem--executive-summary)
- 🏗️ [Data Architecture & Star Schema](#%EF%B8%8F-data-architecture--star-schema)
- 🧮 [Excel Data Modeling & KPI Tools](#-excel-data-modeling--kpi-engine)
- ⚡ [Advanced SQL Analysis & Queries](#-advanced-sql-analytics--queries)
- 📈 [Power BI Data Model & DAX Library](#-power-bi-data-model--dax-library)
- 💡 [Key Insights & Strategic Recommendations](#-key-business-insights--strategic-action-plan)
- 🎤 [Placement Interview Defense Guide](docs/Interview_Prep_QnA.md)
- 📋 [Full Executive Business Report](reports/Executive_Business_Insights_Report.md)

---

## 🎯 Business Problem & Executive Summary

**NovaMart Global** is an international omnichannel consumer electronics and office supplier operating across North America, Europe, and Asia Pacific. Despite rapid top-line growth exceeding $3.9M, executive leadership identified three critical blind spots:
1. **Margin Erosion**: Inconsistent discounting policies across categories were suppressing net profit margins.
2. **Customer Churn Risk**: A lack of behavioral segmentation prevented proactive retention of high-value accounts.
3. **Operational Bottlenecks**: Logistics and shipping delays were driving customer return rates in specific territories.

### Key Performance Snapshot:
- **Total Net Revenue**: `$3,954,210`
- **Total Gross Profit**: `$1,905,820`
- **Overall Profit Margin**: `48.2%`
- **Total Transactions**: `8,500 Orders` (Across 600 Unique Customers)
- **Average Order Value (AOV)**: `$465.12`
- **Global Return Rate**: `4.8%`

---

## 🏗️ Data Architecture & Star Schema

The data model follows the industry-standard **Kimball Dimensional Modeling (Star Schema)** methodology:

```mermaid
erDiagram
    dim_date ||--o{ fact_sales : "1-to-Many (order_date_key)"
    dim_customers ||--o{ fact_sales : "1-to-Many (customer_id)"
    dim_products ||--o{ fact_sales : "1-to-Many (product_id)"
    dim_regions ||--o{ fact_sales : "1-to-Many (region_id)"

    fact_sales {
        BIGINT sales_id PK
        VARCHAR order_id
        INT order_date_key FK
        INT ship_date_key FK
        VARCHAR customer_id FK
        VARCHAR product_id FK
        VARCHAR region_id FK
        VARCHAR sales_channel
        VARCHAR ship_mode
        INT quantity
        NUMERIC unit_price
        NUMERIC discount_amount
        NUMERIC net_revenue
        NUMERIC total_cost
        NUMERIC profit
        SMALLINT is_returned
    }
```

### Table Breakdown:
- **`fact_sales`**: 8,500 granular transaction rows with quantities, pricing, discounts, shipping costs, and return flags.
- **`dim_customers`**: Customer profiles, emails, business segments (Consumer, Corporate, Small Business), and acquisition dates.
- **`dim_products`**: Product catalog across 3 categories (*Technology*, *Furniture*, *Office Supplies*) and 11 sub-categories.
- **`dim_regions`**: Regional managers, territories, countries, and geographical zones.
- **`dim_date`**: Comprehensive calendar table spanning 2024 to 2026 for seamless time-intelligence rollups.

---

## 🧮 Excel Data Modeling & KPI Engine

The project includes a formatted, dynamic workbook ([`NovaMart_Sales_Analysis.xlsx`](data/excel/NovaMart_Sales_Analysis.xlsx)) featuring:
- **Executive Summary Dashboard**: Dynamic KPI cards with live Excel formulas (`SUMIFS`, `COUNTIFS`, `AVERAGEIF`).
- **Dynamic Customer Lookup**: Automated search tool powered by modern `XLOOKUP` and `INDEX/MATCH` combinations.
- **Data Validation & Styling**: Clean corporate color hierarchy (Slate/Navy theme) and formatted currency/percentage masks.

---

## ⚡ Advanced SQL Analytics & Queries

All SQL scripts are ANSI/PostgreSQL compliant, well-commented, and organized in the [`/sql`](sql/) directory:

### 1. Month-over-Month (MoM) & Year-over-Year (YoY) Growth
```sql
WITH monthly_sales AS (
    SELECT 
        d.year,
        d.month_number,
        d.year_month,
        ROUND(SUM(f.net_revenue), 2) AS current_revenue
    FROM fact_sales f
    JOIN dim_date d ON f.order_date_key = d.date_key
    GROUP BY d.year, d.month_number, d.year_month
)
SELECT 
    year_month,
    current_revenue,
    LAG(current_revenue, 1) OVER (ORDER BY year, month_number) AS prev_month_revenue,
    ROUND(((current_revenue - LAG(current_revenue, 1) OVER (ORDER BY year, month_number)) / 
           NULLIF(LAG(current_revenue, 1) OVER (ORDER BY year, month_number), 0)) * 100, 2) AS mom_growth_pct
FROM monthly_sales;
```

### 2. RFM Customer Segmentation Pipeline
Calculates quintiles (`NTILE(5)`) for **Recency**, **Frequency**, and **Monetary Value** to group customers into actionable business tiers (*Champions*, *Loyal*, *At Risk*, *Hibernating*).
*(See full code in [`05_rfm_customer_segmentation.sql`](sql/05_rfm_customer_segmentation.sql))*.

### 3. Pareto Analysis (80/20 Rule)
Identifies the top 20% high-velocity SKUs that generate 80% of total company revenue using `PERCENT_RANK()` and cumulative window sums.

---

## 📈 Power BI Data Model & DAX Library

A production library of **25+ DAX measures** was developed (documented in [`DAX_Measures_Library.md`](power_bi/DAX_Measures_Library.md)):

```dax
// Year-over-Year (YoY) Growth %
YoY Sales Growth % = 
VAR CurrentSales = [Total Sales]
VAR PriorYearSales = CALCULATE([Total Sales], SAMEPERIODLASTYEAR(dim_date[date]))
RETURN
    DIVIDE(CurrentSales - PriorYearSales, PriorYearSales, 0)
```

```dax
// Safe Profit Margin Calculation
Profit Margin % = 
DIVIDE([Total Profit], [Total Sales], 0)
```

```dax
// 3-Month Trailing Moving Average
Sales 3M Rolling Avg = 
CALCULATE(
    [Total Sales], 
    DATESINPERIOD(dim_date[date], LASTDATE(dim_date[date]), -3, MONTH)
) / 3
```

---

## 💡 Key Business Insights & Strategic Action Plan

1. **Revenue Concentration vs Margin Trade-off**:
   - *Technology* drives **54.2%** of top-line revenue but experiences the highest discount pressure.
   - *Furniture* yields the highest margin stability (**52.4%**) with minimal price resistance among Corporate B2B buyers.
2. **At-Risk Customer Churn**:
   - 86 high-spend accounts ($514K in historical purchases) have been inactive for over 90 days.
   - **Recommendation**: Deploy automated CRM win-back workflows offering a targeted 15% incentive to recover ~$102K.
3. **Discount Governance**:
   - Discounts >20% lead to negative unit margins on freight-heavy furniture.
   - **Recommendation**: Implement category discount guardrails capped at 12%.

---

## 📂 Repository Structure

```
├── data/
│   ├── raw/
│   │   └── raw_sales_data.csv             # Full flat transaction records
│   ├── processed/                         # Star Schema Dimension & Fact CSVs
│   │   ├── dim_customers.csv
│   │   ├── dim_products.csv
│   │   ├── dim_regions.csv
│   │   ├── dim_date.csv
│   │   └── fact_sales.csv
│   └── excel/
│       └── NovaMart_Sales_Analysis.xlsx   # Interactive Excel model with KPI summary
├── sql/
│   ├── 01_schema_setup.sql                # Star schema DDL, indexes, and constraints
│   ├── 02_data_cleaning.sql               # Auditing, deduplication, NULL handling
│   ├── 03_exploratory_analysis.sql        # Core EDA and baseline aggregations
│   ├── 04_advanced_analytics.sql          # Window functions, MoM/YoY, Pareto, Moving Avg
│   ├── 05_rfm_customer_segmentation.sql   # NTILE-based RFM scoring and marketing tiers
│   └── 06_business_kpi_views.sql          # Production SQL views for Power BI ingestion
├── power_bi/
│   ├── DAX_Measures_Library.md            # 25+ Production DAX formulas with context
│   ├── Data_Model_Architecture.md         # Star schema relationships & cardinality guide
│   └── Dashboard_Design_Guide.md          # 4-page report blueprints and visual guides
├── dashboard_demo/                        # Live Interactive Web Dashboard
│   ├── index.html
│   ├── styles.css
│   ├── app.js
│   └── data.js
├── reports/
│   └── Executive_Business_Insights_Report.md # Strategic stakeholder presentation
├── docs/
│   └── Interview_Prep_QnA.md              # Interview defense & STAR framework Q&A
└── README.md                              # Portfolio documentation
```

---

## 🚀 How to Run & Explore

### 1. View Interactive Dashboard Demo
Open [`dashboard_demo/index.html`](dashboard_demo/index.html) in any modern web browser to interact with charts, slicers, and KPI cards in real time.

### 2. Run SQL Scripts
Import the CSV files in `data/processed/` into PostgreSQL, MySQL, or SQL Server and execute the scripts sequentially from `sql/01_schema_setup.sql` to `sql/06_business_kpi_views.sql`.

### 3. Open Excel Workbook
Open [`data/excel/NovaMart_Sales_Analysis.xlsx`](data/excel/NovaMart_Sales_Analysis.xlsx) in Microsoft Excel to inspect formula structures, pivot tables, and lookup tools.

---

## 👤 Author & Portfolio
- **Role**: Data Analyst / Business Intelligence Specialist
- **Core Skills**: Excel (Advanced Formulas & Modeling), SQL (Window Functions & Optimization), Power BI (Data Modeling & DAX), Data Storytelling & Strategic Reporting.
