# Power BI DAX Measures Library (Production Grade)
**Project**: NovaMart Global Sales Performance Dashboard  
**Author**: Data Analyst Portfolio  
**Target Platform**: Microsoft Power BI Desktop / Power BI Service  

---

## Table of Contents
1. [Core Financial & Transaction KPIs](#1-core-financial--transaction-kpis)
2. [Time Intelligence Measures](#2-time-intelligence-measures)
3. [Customer & Behavioral Intelligence](#3-customer--behavioral-intelligence)
4. [Target Variance & Dynamic Visual Measures](#4-target-variance--dynamic-visual-measures)

---

## 1. Core Financial & Transaction KPIs

### 1.1 Total Sales (Net Revenue)
```dax
Total Sales = 
SUM(fact_sales[net_revenue])
```
*Description*: Calculates the total net revenue realized after applying discounts.  
*Format*: Currency (`$#,##0`)

---

### 1.2 Total Gross Sales
```dax
Total Gross Sales = 
SUM(fact_sales[gross_revenue])
```
*Description*: Baseline revenue prior to applying discounts.  
*Format*: Currency (`$#,##0`)

---

### 1.3 Total Cost of Goods Sold (COGS)
```dax
Total Cost = 
SUM(fact_sales[total_cost])
```
*Description*: Aggregate production and inventory cost across all units sold.  
*Format*: Currency (`$#,##0`)

---

### 1.4 Total Profit
```dax
Total Profit = 
[Total Sales] - [Total Cost]
```
*Description*: Net gross profit generated from sales.  
*Format*: Currency (`$#,##0`)

---

### 1.5 Profit Margin %
```dax
Profit Margin % = 
DIVIDE(
    [Total Profit], 
    [Total Sales], 
    0
)
```
*Description*: Profit margin percentage. Uses safe division `DIVIDE()` to prevent divide-by-zero errors.  
*Format*: Percentage (`0.0%`)

---

### 1.6 Total Orders Placed
```dax
Total Orders = 
DISTINCTCOUNT(fact_sales[order_id])
```
*Description*: Count of distinct order transactions.  
*Format*: Whole Number (`#,##0`)

---

### 1.7 Average Order Value (AOV)
```dax
Average Order Value = 
DIVIDE(
    [Total Sales], 
    [Total Orders], 
    0
)
```
*Description*: Average spend per customer purchase.  
*Format*: Currency (`$#,##0.00`)

---

### 1.8 Total Units Sold
```dax
Total Quantity Sold = 
SUM(fact_sales[quantity])
```
*Description*: Physical units moved across all categories.  
*Format*: Whole Number (`#,##0`)

---

### 1.9 Total Discounts Given
```dax
Total Discount Amount = 
SUM(fact_sales[discount_amount])
```
*Description*: Total dollar discount volume offered to customers.  
*Format*: Currency (`$#,##0`)

---

### 1.10 Average Discount Rate %
```dax
Avg Discount Rate % = 
AVERAGE(fact_sales[discount_percent])
```
*Description*: Mean discount percentage applied across line items.  
*Format*: Percentage (`0.0%`)

---

### 1.11 Return Rate %
```dax
Return Rate % = 
VAR TotalReturnedItems = 
    CALCULATE(
        COUNTROWS(fact_sales), 
        fact_sales[is_returned] = 1
    )
VAR TotalTransactions = 
    COUNTROWS(fact_sales)
RETURN
    DIVIDE(TotalReturnedItems, TotalTransactions, 0)
```
*Description*: Percentage of items returned due to defect, late delivery, or buyer change-of-mind.  
*Format*: Percentage (`0.0%`)

---

## 2. Time Intelligence Measures

### 2.1 Sales Year-to-Date (YTD)
```dax
Sales YTD = 
TOTALYTD(
    [Total Sales], 
    dim_date[date]
)
```
*Description*: Cumulative revenue from the beginning of the current calendar year up to the selected date.  
*Format*: Currency (`$#,##0`)

---

### 2.2 Prior Year (PY) Sales
```dax
Sales PY = 
CALCULATE(
    [Total Sales], 
    SAMEPERIODLASTYEAR(dim_date[date])
)
```
*Description*: Sales performance for the equivalent period in the previous year.  
*Format*: Currency (`$#,##0`)

---

### 2.3 Year-over-Year (YoY) Sales Growth ($)
```dax
YoY Sales Growth $ = 
[Total Sales] - [Sales PY]
```
*Description*: Absolute dollar variance between current year sales and prior year sales.  
*Format*: Currency (`$#,##0`)

---

### 2.4 Year-over-Year (YoY) Sales Growth (%)
```dax
YoY Sales Growth % = 
DIVIDE(
    [YoY Sales Growth $], 
    [Sales PY], 
    0
)
```
*Description*: Percentage growth compared to prior year.  
*Format*: Percentage (`+0.0%;-0.0%;0.0%`)

---

### 2.5 Prior Month (PM) Sales
```dax
Sales PM = 
CALCULATE(
    [Total Sales], 
    DATEADD(dim_date[date], -1, MONTH)
)
```
*Description*: Net revenue realized in the preceding calendar month.  
*Format*: Currency (`$#,##0`)

---

### 2.6 Month-over-Month (MoM) Sales Growth (%)
```dax
MoM Sales Growth % = 
VAR CurrentSales = [Total Sales]
VAR PreviousMonthSales = [Sales PM]
RETURN
    DIVIDE(
        CurrentSales - PreviousMonthSales, 
        PreviousMonthSales, 
        0
    )
```
*Description*: Month-over-month percentage growth indicator.  
*Format*: Percentage (`+0.0%;-0.0%;0.0%`)

---

### 2.7 3-Month Rolling Average Sales
```dax
Sales 3M Rolling Avg = 
CALCULATE(
    [Total Sales], 
    DATESINPERIOD(
        dim_date[date], 
        LASTDATE(dim_date[date]), 
        -3, 
        MONTH
    )
) / 3
```
*Description*: Smoothed 3-month trailing moving average to eliminate seasonal noise.  
*Format*: Currency (`$#,##0`)

---

## 3. Customer & Behavioral Intelligence

### 3.1 Total Unique Customers
```dax
Total Unique Customers = 
DISTINCTCOUNT(fact_sales[customer_id])
```
*Description*: Count of individual paying customers in the selected scope.  
*Format*: Whole Number (`#,##0`)

---

### 3.2 Average Revenue Per User (ARPU)
```dax
ARPU = 
DIVIDE(
    [Total Sales], 
    [Total Unique Customers], 
    0
)
```
*Description*: Average lifetime spend per unique customer.  
*Format*: Currency (`$#,##0.00`)

---

### 3.3 Repeat Customer Rate %
```dax
Repeat Customer Rate % = 
VAR CustomersWithOrders = 
    ADDCOLUMNS(
        VALUES(fact_sales[customer_id]),
        "@OrderCount", CALCULATE(DISTINCTCOUNT(fact_sales[order_id]))
    )
VAR RepeatCustomerCount = 
    COUNTROWS(FILTER(CustomersWithOrders, [@OrderCount] > 1))
VAR TotalCustomerCount = 
    COUNTROWS(CustomersWithOrders)
RETURN
    DIVIDE(RepeatCustomerCount, TotalCustomerCount, 0)
```
*Description*: Percentage of customers who have made more than 1 purchase.  
*Format*: Percentage (`0.0%`)

---

## 4. Target Variance & Dynamic Visual Measures

### 4.1 Sales Target (Simulated +10% over Prior Year)
```dax
Sales Target = 
[Sales PY] * 1.10
```
*Description*: Dynamic sales target set at 10% above prior year performance.  
*Format*: Currency (`$#,##0`)

---

### 4.2 Target Achievement %
```dax
Target Achievement % = 
DIVIDE(
    [Total Sales], 
    [Sales Target], 
    0
)
```
*Description*: Percentage of target achieved.  
*Format*: Percentage (`0.0%`)

---

### 4.3 KPI Status Icon (Conditional Formatting Helper)
```dax
KPI Status Icon = 
SWITCH(
    TRUE(),
    [Profit Margin %] >= 0.40, "🟢 Excellent (≥40%)",
    [Profit Margin %] >= 0.25, "🟡 On Track (25-39%)",
    "🔴 Attention Required (<25%)"
)
```
*Description*: Dynamic badge indicator used for conditional formatting in table cards.  
*Format*: Text

---

### 4.4 Dynamic Page Title
```dax
Dynamic Page Title = 
VAR SelectedYear = SELECTEDVALUE(dim_date[year], "All Years")
VAR SelectedRegion = SELECTEDVALUE(dim_regions[region_name], "All Regions")
RETURN
    "NovaMart Executive Sales Performance - " & SelectedRegion & " (" & SelectedYear & ")"
```
*Description*: Dynamically updates dashboard headers according to slicer selections.  
*Format*: Text
