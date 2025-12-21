/****************************************************************************************
  OBJECT NAME   : DataWarehouse.FactSales
  OBJECT TYPE   : Fact Table (Transactional / Sales)

  PURPOSE
  ---------------------------------------------------------------------------------------
  This fact table stores **sales transaction metrics** at the
  **SalesOrderDetail (line item) grain**.

  Each row represents:
      → ONE product sold
      → IN ONE sales order
      → ON ONE order date

  It connects to multiple **dimension tables** using surrogate keys
  to support fast analytical queries (STAR SCHEMA).

  FACT TABLE GRAIN
  ---------------------------------------------------------------------------------------
  1 row = 1 SalesOrderDetail (product-level transaction)

  DIMENSIONS USED
  ---------------------------------------------------------------------------------------
  - DimDate        → Order Date, Ship Date
  - DimProduct     → Product details
  - DimStore       → Store / Sales Person
  - DimTerritory   → Sales Territory
  - DimCurrency    → Currency context


****************************************************************************************/

-- ======================================================================================
-- Create FactSales Table
-- ======================================================================================
CREATE TABLE DataWarehouse.FactSales (
    sales_key BIGINT IDENTITY(1,1) PRIMARY KEY,   -- Surrogate primary key

    -- Date foreign keys (linked to DimDate)
    order_date_key INT NOT NULL,
    ship_date_key  INT NULL,

    -- Dimension foreign keys
    product_key   INT NOT NULL,
    store_key     INT NULL,
    territory_key INT NULL,
    currency_key  INT NULL,

    -- Degenerate dimensions (kept in fact table)
    sales_order_id        INT NOT NULL,
    sales_order_detail_id INT NOT NULL,

    -- Measures (facts)
    order_qty             INT,
    unit_price            DECIMAL(18,2),
    unit_price_discount   DECIMAL(18,2),
    line_total            DECIMAL(18,2),
    tax_amt               DECIMAL(18,2),
    freight               DECIMAL(18,2),
    total_due             DECIMAL(18,2)
);
GO

-- ======================================================================================
-- Truncate FactSales before reload (Full Refresh strategy)
-- ======================================================================================
IF OBJECT_ID('DataWarehouse.FactSales', 'U') IS NOT NULL
    TRUNCATE TABLE DataWarehouse.FactSales;
GO

-- ======================================================================================
-- Load FactSales Data
-- ======================================================================================
INSERT INTO DataWarehouse.FactSales (
    order_date_key,
    ship_date_key,
    product_key,
    store_key,
    territory_key,
    currency_key,
    sales_order_id,
    sales_order_detail_id,
    order_qty,
    unit_price,
    unit_price_discount,
    line_total,
    tax_amt,
    freight,
    total_due
)
SELECT
    -- Date dimension keys
    dd_order.DateKey AS order_date_key,
    dd_ship.DateKey  AS ship_date_key,

    -- Dimension surrogate keys
    dp.ProductKey,
    ds.store_key,
    dt.TerritoryKey,
    dc.CurrencyKey,

    -- Degenerate dimensions
    sod.SalesOrderID,
    sod.SalesOrderDetailID,

    -- Measures
    sod.OrderQty,
    sod.UnitPrice,
    sod.UnitPriceDiscount,
    sod.LineTotal,
    soh.TaxAmt,
    soh.Freight,
    soh.TotalDue

FROM Staging.Sales_OrderDetail sod

-- Join order header for header-level attributes
JOIN Staging.Sales_OrderHeader soh
    ON sod.SalesOrderID = soh.SalesOrderID

-- Product dimension lookup
LEFT JOIN DataWarehouse.DimProduct dp
    ON sod.ProductID = dp.ProductID

-- Store / Sales Person dimension lookup
LEFT JOIN DataWarehouse.DimStore ds
    ON soh.SalesPersonID = ds.sales_person_id

-- Territory dimension lookup
LEFT JOIN DataWarehouse.DimTerritory dt
    ON soh.TerritoryID = dt.TerritoryID

-- Currency dimension lookup
LEFT JOIN DataWarehouse.DimCurrency dc
    ON soh.CurrencyRateID = dc.CurrencyRateID

-- Order Date dimension lookup
LEFT JOIN DataWarehouse.DimDate dd_order
    ON CAST(soh.OrderDate AS DATE) = dd_order.FullDate

-- Ship Date dimension lookup
LEFT JOIN DataWarehouse.DimDate dd_ship
    ON CAST(soh.ShipDate AS DATE) = dd_ship.FullDate;
GO
