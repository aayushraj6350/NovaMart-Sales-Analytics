# Power BI Data Model Architecture & Schema Design
**Project**: NovaMart Global Sales Performance Dashboard  
**Architecture Type**: Star Schema (Kimball Methodology)  

---

## 1. Architecture Diagram (Mermaid)

```mermaid
erDiagram
    dim_date ||--o{ fact_sales : "1-to-Many (order_date_key -> date_key)"
    dim_customers ||--o{ fact_sales : "1-to-Many (customer_id -> customer_id)"
    dim_products ||--o{ fact_sales : "1-to-Many (product_id -> product_id)"
    dim_regions ||--o{ fact_sales : "1-to-Many (region_id -> region_id)"
    dim_regions ||--o{ dim_customers : "1-to-Many (region_id -> region_id)"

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
        VARCHAR payment_method
        INT quantity
        NUMERIC unit_price
        NUMERIC unit_cost
        NUMERIC discount_percent
        NUMERIC gross_revenue
        NUMERIC discount_amount
        NUMERIC net_revenue
        NUMERIC total_cost
        NUMERIC profit
        NUMERIC profit_margin_pct
        NUMERIC shipping_cost
        SMALLINT is_returned
        VARCHAR return_reason
        VARCHAR order_status
    }

    dim_date {
        INT date_key PK
        DATE date
        INT year
        VARCHAR quarter
        VARCHAR year_quarter
        INT month_number
        VARCHAR month_name
        VARCHAR month_short
        VARCHAR year_month
        INT day_of_month
        VARCHAR day_name
        INT day_of_week
        SMALLINT is_weekend
        SMALLINT is_month_end
    }

    dim_customers {
        VARCHAR customer_id PK
        VARCHAR customer_name
        VARCHAR email
        VARCHAR segment
        VARCHAR region_id FK
        DATE acquisition_date
    }

    dim_products {
        VARCHAR product_id PK
        VARCHAR product_name
        VARCHAR category
        VARCHAR sub_category
        NUMERIC unit_cost
        NUMERIC unit_price
    }

    dim_regions {
        VARCHAR region_id PK
        VARCHAR region_name
        VARCHAR country
        VARCHAR zone
        VARCHAR regional_manager
    }
```

---

## 2. Table Cardinality & Relationship Configuration

| From Table (Dimension) | To Table (Fact) | Key Field | Cardinality | Cross-Filter Direction | Active Status |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `dim_date` | `fact_sales` | `date_key` -> `order_date_key` | **1-to-Many (1:*)** | Single (Dim filters Fact) | **Active** |
| `dim_date` | `fact_sales` | `date_key` -> `ship_date_key` | **1-to-Many (1:*)** | Single (Dim filters Fact) | *Inactive* (Used via `USERELATIONSHIP`) |
| `dim_customers` | `fact_sales` | `customer_id` -> `customer_id` | **1-to-Many (1:*)** | Single (Dim filters Fact) | **Active** |
| `dim_products` | `fact_sales` | `product_id` -> `product_id` | **1-to-Many (1:*)** | Single (Dim filters Fact) | **Active** |
| `dim_regions` | `fact_sales` | `region_id` -> `region_id` | **1-to-Many (1:*)** | Single (Dim filters Fact) | **Active** |

---

## 3. Modeling Best Practices Implemented

1. **Star Schema vs Flat Table**:
   - Reduces data redundancy by up to 65%.
   - Enhances VertiPaq engine compression in Power BI.
   - Prevents Cartesian products and ambiguity during multi-dimensional slice-and-dice.
2. **Surrogate Keys**:
   - Integer date key (`YYYYMMDD`) for high-speed indexing and sorting.
3. **Single Direction Filtering**:
   - Bi-directional filtering is avoided to eliminate circular dependencies, incorrect total aggregations, and high RAM overhead.
4. **Inactive Role-Playing Relationships**:
   - Secondary relationship to `ship_date_key` is maintained as *Inactive* and activated dynamically via `CALCULATE([Total Sales], USERELATIONSHIP(fact_sales[ship_date_key], dim_date[date_key]))`.
5. **Dedicated Measures Table**:
   - All DAX calculations are organized in an explicit `_Measures` table with dedicated display folders (`01_Core_KPIs`, `02_Time_Intelligence`, `03_Customer_Metrics`).
