# Power BI Dashboard Design Guide & Report Wireframes
**Project**: NovaMart Global Sales Performance Dashboard  
**Color Palette**: Corporate Navy (`#1E293B`), Slate Grey (`#64748B`), Vibrant Teal (`#0D9488`), Amber Warning (`#F59E0B`), Coral Alert (`#EF4444`)  
**Canvas Resolution**: 16:9 Standard (1920 x 1080 px or 1280 x 720 px)

---

## 4-Page Dashboard Structure

### Page 1: Executive Overview (C-Suite & VP Level)
- **Top Banner**: Company Logo, Dynamic Report Title (`[Dynamic Page Title]`), Last Refresh Date stamp, Reset Filters button.
- **Top Filter Slicers Bar**: Year (`dim_date[year]`), Quarter (`dim_date[quarter]`), Region (`dim_regions[region_name]`), Channel (`fact_sales[sales_channel]`).
- **KPI Card Row (Top Row)**:
  1. *Total Sales* (`$#,##0`) with YoY Growth Indicator (`+14.2%`)
  2. *Total Profit* (`$#,##0`) with Profit Margin Indicator (`48.3%`)
  3. *Total Orders* (`#,##0`)
  4. *Average Order Value (AOV)* (`$#,##0.00`)
  5. *Return Rate %* (`4.8%`) with color-coded status badge
- **Visual 1 (Main Left, 60% Width)**: *Monthly Sales & Profit Trend (Line & Clustered Column Chart)*
  - X-Axis: `dim_date[year_month]`
  - Column Y-Axis: `[Total Sales]`
  - Line Y-Axis: `[Profit Margin %]`
- **Visual 2 (Top Right, 40% Width)**: *Revenue by Product Category (Donut Chart)*
  - Legend: `dim_products[category]`
  - Values: `[Total Sales]`
- **Visual 3 (Bottom Right, 40% Width)**: *Regional Performance vs Target (Clustered Bar Chart)*
  - Y-Axis: `dim_regions[region_name]`
  - X-Axis: `[Total Sales]`, `[Sales Target]`

---

### Page 2: Product & Category Deep-Dive (Merchandising & Sales Leads)
- **Visual 1 (Top Left)**: *Sales & Margin Matrix by Sub-Category (Scatter / Bubble Plot)*
  - X-Axis: `[Avg Discount Rate %]`
  - Y-Axis: `[Profit Margin %]`
  - Size: `[Total Sales]`
  - Details: `dim_products[sub_category]`
  - *Insight*: Pinpoints sub-categories where high discounts are eroding profitability.
- **Visual 2 (Top Right)**: *Top 10 Products by Net Revenue (Horizontal Bar Chart with Data Labels)*
  - Y-Axis: `dim_products[product_name]`
  - X-Axis: `[Total Sales]`
  - Tooltip: `[Total Profit]`, `[Units Sold]`, `[Return Rate %]`
- **Visual 3 (Bottom Full Width)**: *Granular Product Performance Table (Matrix Visual)*
  - Rows: `Category` > `Sub-Category` > `Product Name`
  - Values: `[Units Sold]`, `[Total Sales]`, `[Total Profit]`, `[Profit Margin %]`, `[Return Rate %]`, `[KPI Status Icon]`
  - Conditional Formatting: Background heat map on Profit Margin %.

---

### Page 3: Customer & Regional Analytics (Marketing & Regional Managers)
- **Visual 1 (Top Left)**: *Geographical Sales Map (Filled Map / Azure Map)*
  - Location: `dim_regions[country]`
  - Bubble Size / Color: `[Total Sales]`
- **Visual 2 (Top Right)**: *Sales by Customer Segment (100% Stacked Bar Chart across Regions)*
  - Y-Axis: `dim_regions[region_name]`
  - X-Axis: `[Total Sales]`
  - Legend: `dim_customers[segment]` (Consumer, Corporate, Small Business)
- **Visual 3 (Bottom Left)**: *RFM Customer Segment Distribution (Treemap Visual)*
  - Group: `Customer Tier (Champions, Loyal, At-Risk, etc.)`
  - Values: `[Total Sales]`
- **Visual 4 (Bottom Right)**: *Sales Channel Split & Order Delivery Mode (Ribbon Chart)*
  - Axis: `dim_date[year_quarter]`
  - Values: `[Total Sales]`
  - Breakdown: `fact_sales[sales_channel]`

---

### Page 4: Root-Cause & Decomposition Tree (Operations & Quality Control)
- **Visual 1 (Main Visual - 70% Width)**: *Decomposition Tree AI Visual*
  - Analyze: `[Total Sales]` or `[Total Profit]`
  - Explain By: `Category` -> `Region` -> `Customer Segment` -> `Sales Channel` -> `Ship Mode`
  - *Interactive Feature*: Allows stakeholders to drill into exact margin leakage paths.
- **Visual 2 (Right Visual - 30% Width)**: *Return Reasons Breakdown (Funnel or Horizontal Bar Chart)*
  - Category: `fact_sales[return_reason]`
  - Value: `Count of Returns` & `Refunded Revenue`

---

## Step-by-Step Power BI Creation Workflow for Candidate
1. **Connect to Data**: In Power BI Desktop, click **Get Data > Text/CSV** or **Folder** and import the 5 CSVs (`dim_date`, `dim_regions`, `dim_products`, `dim_customers`, `fact_sales`).
2. **Transform Data in Power Query**: Ensure all data types (Dates as Date, IDs as Text, Revenues as Decimal Number) are correct.
3. **Establish Star Schema Model**: Navigate to **Model View** and verify 1-to-Many relationships match `Data_Model_Architecture.md`.
4. **Create Measures Table**: Click **Enter Data**, name the table `_Measures`, and paste the DAX formulas from `DAX_Measures_Library.md`.
5. **Build Visuals**: Follow the layout guide above, applying consistent fonts (`Segoe UI` or `Inter`) and corporate colors.
6. **Publish & Share**: Publish to Power BI Service, configure scheduled refresh, and generate a live shareable public link or portfolio report embedding.
