-- ==============================================================================
-- PROJECT: NovaMart Global - Sales Performance & Business Analytics
-- SCRIPT:  01_schema_setup.sql
-- PURPOSE: Star Schema DDL, Tables, Constraints, Keys & Performance Indexes
-- DIALECT: ANSI SQL / PostgreSQL / MySQL / SQL Server compatible
-- ==============================================================================

-- -----------------------------------------------------------------------------
-- 1. DROP EXISTING TABLES (In reverse dependency order)
-- -----------------------------------------------------------------------------
DROP TABLE IF EXISTS fact_sales CASCADE;
DROP TABLE IF EXISTS dim_customers CASCADE;
DROP TABLE IF EXISTS dim_products CASCADE;
DROP TABLE IF EXISTS dim_regions CASCADE;
DROP TABLE IF EXISTS dim_date CASCADE;

-- -----------------------------------------------------------------------------
-- 2. DIMENSION: DATE (Time Dimension for Time-Intelligence & Drilldowns)
-- -----------------------------------------------------------------------------
CREATE TABLE dim_date (
    date_key        INT PRIMARY KEY,              -- Format: YYYYMMDD (e.g. 20240115)
    date            DATE NOT NULL,
    year            INT NOT NULL,
    quarter         VARCHAR(5) NOT NULL,          -- Q1, Q2, Q3, Q4
    year_quarter    VARCHAR(10) NOT NULL,         -- 2024-Q1
    month_number    INT NOT NULL,                 -- 1 to 12
    month_name      VARCHAR(20) NOT NULL,         -- January, February...
    month_short     VARCHAR(5) NOT NULL,          -- Jan, Feb...
    year_month      VARCHAR(7) NOT NULL,          -- 2024-01
    day_of_month    INT NOT NULL,                 -- 1 to 31
    day_name        VARCHAR(15) NOT NULL,         -- Monday, Tuesday...
    day_of_week     INT NOT NULL,                 -- 1 (Mon) to 7 (Sun)
    is_weekend      SMALLINT NOT NULL DEFAULT 0,  -- 1 = Yes, 0 = No
    is_month_end    SMALLINT NOT NULL DEFAULT 0   -- 1 = Yes, 0 = No
);

-- -----------------------------------------------------------------------------
-- 3. DIMENSION: REGIONS (Geographic Dimension)
-- -----------------------------------------------------------------------------
CREATE TABLE dim_regions (
    region_id         VARCHAR(20) PRIMARY KEY,    -- e.g. REG-01
    region_name       VARCHAR(50) NOT NULL,       -- North America, Europe, Asia Pacific
    country           VARCHAR(50) NOT NULL,       -- United States, United Kingdom, India...
    zone              VARCHAR(50) NOT NULL,       -- East, West, Central, South...
    regional_manager  VARCHAR(100) NOT NULL
);

-- -----------------------------------------------------------------------------
-- 4. DIMENSION: PRODUCTS (Catalog & Merchandising Dimension)
-- -----------------------------------------------------------------------------
CREATE TABLE dim_products (
    product_id        VARCHAR(20) PRIMARY KEY,    -- e.g. PRD-1001
    product_name      VARCHAR(150) NOT NULL,
    category          VARCHAR(50) NOT NULL,       -- Technology, Furniture, Office Supplies
    sub_category      VARCHAR(50) NOT NULL,       -- Audio, Displays, Chairs, Paper...
    unit_cost         NUMERIC(10, 2) NOT NULL,    -- Standard Base Cost ($)
    unit_price        NUMERIC(10, 2) NOT NULL     -- Standard Retail Selling Price ($)
);

-- -----------------------------------------------------------------------------
-- 5. DIMENSION: CUSTOMERS (Demographics & Segmentation)
-- -----------------------------------------------------------------------------
CREATE TABLE dim_customers (
    customer_id       VARCHAR(20) PRIMARY KEY,    -- e.g. CUST-1001
    customer_name     VARCHAR(100) NOT NULL,
    email             VARCHAR(150) NOT NULL UNIQUE,
    segment           VARCHAR(50) NOT NULL,       -- Consumer, Corporate, Small Business
    region_id         VARCHAR(20) NOT NULL REFERENCES dim_regions(region_id),
    acquisition_date  DATE NOT NULL
);

-- -----------------------------------------------------------------------------
-- 6. FACT TABLE: SALES (Granular Line-Item Transactions)
-- -----------------------------------------------------------------------------
CREATE TABLE fact_sales (
    sales_id          BIGINT PRIMARY KEY,
    order_id          VARCHAR(30) NOT NULL,
    order_date_key    INT NOT NULL REFERENCES dim_date(date_key),
    ship_date_key     INT NOT NULL REFERENCES dim_date(date_key),
    customer_id       VARCHAR(20) NOT NULL REFERENCES dim_customers(customer_id),
    product_id        VARCHAR(20) NOT NULL REFERENCES dim_products(product_id),
    region_id         VARCHAR(20) NOT NULL REFERENCES dim_regions(region_id),
    sales_channel     VARCHAR(50) NOT NULL,       -- Direct Online, Partner Marketplace, Retail
    ship_mode         VARCHAR(50) NOT NULL,       -- Standard Class, First Class, Same Day
    payment_method    VARCHAR(50) NOT NULL,       -- Credit Card, PayPal, Corporate Net 30
    quantity          INT NOT NULL CHECK (quantity > 0),
    unit_price        NUMERIC(10, 2) NOT NULL,
    unit_cost         NUMERIC(10, 2) NOT NULL,
    discount_percent  NUMERIC(5, 4) NOT NULL DEFAULT 0.0000, -- e.g. 0.1500 for 15%
    gross_revenue     NUMERIC(12, 2) NOT NULL,
    discount_amount   NUMERIC(12, 2) NOT NULL DEFAULT 0.00,
    net_revenue       NUMERIC(12, 2) NOT NULL,
    total_cost        NUMERIC(12, 2) NOT NULL,
    profit            NUMERIC(12, 2) NOT NULL,
    profit_margin_pct NUMERIC(6, 2) NOT NULL,
    shipping_cost     NUMERIC(10, 2) NOT NULL DEFAULT 0.00,
    is_returned       SMALLINT NOT NULL DEFAULT 0, -- 1 = Yes, 0 = No
    return_reason     VARCHAR(100),
    order_status      VARCHAR(30) NOT NULL DEFAULT 'Delivered'
);

-- -----------------------------------------------------------------------------
-- 7. PERFORMANCE INDEXES (Optimized for Star-Schema Joins & Aggregations)
-- -----------------------------------------------------------------------------
CREATE INDEX idx_fact_sales_order_date ON fact_sales(order_date_key);
CREATE INDEX idx_fact_sales_customer   ON fact_sales(customer_id);
CREATE INDEX idx_fact_sales_product    ON fact_sales(product_id);
CREATE INDEX idx_fact_sales_region     ON fact_sales(region_id);
CREATE INDEX idx_fact_sales_channel    ON fact_sales(sales_channel);
CREATE INDEX idx_dim_customers_segment ON dim_customers(segment);
CREATE INDEX idx_dim_products_category ON dim_products(category, sub_category);

-- ==============================================================================
-- Schema creation complete!
-- ==============================================================================
