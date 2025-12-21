/****************************************************************************************
  OBJECT NAME   : DataWarehouse.FactProductPrice
  OBJECT TYPE   : Fact Table (Historical / Snapshot Fact)

  PURPOSE
  ---------------------------------------------------------------------------------------
  This fact table stores **historical pricing information** for products.
  It captures both **List Price** and **Standard Cost** over time, enabling:
  - Pricing trend analysis
  - Cost and margin analysis
  - Historical reporting of product prices
  - Comparison of cost vs list price over time

  FACT TABLE TYPE
  ---------------------------------------------------------------------------------------
  Historical Fact Table (effectively slowly changing measures)

  FACT TABLE GRAIN
  ---------------------------------------------------------------------------------------
  1 row = 1 product
          for 1 price type (ListPrice / StandardCost)
          for a defined start_date to end_date period

  DIMENSIONS USED
  ---------------------------------------------------------------------------------------
  - DimProduct → Product details (surrogate + natural key)
  - DimDate (via start_date / end_date, optional)

  MEASURES STORED
  ---------------------------------------------------------------------------------------
  - ListPrice
  - StandardCost

****************************************************************************************/

-- ======================================================================================
-- Create FactProductPrice Table
-- ======================================================================================
CREATE TABLE DataWarehouse.FactProductPrice (
    product_price_key INT IDENTITY(1,1) PRIMARY KEY,  -- Surrogate key

    -- Dimension keys
    product_key INT,                                   -- FK to DimProduct
    product_id INT,                                    -- Natural product ID

    -- Price attributes
    price_type NVARCHAR(20),                           -- 'ListPrice' or 'StandardCost'
    start_date DATE,                                   -- Start of price validity
    end_date DATE,                                     -- End of price validity

    -- Measure
    amount DECIMAL(18,4)                               -- Price amount
);
GO

-- ======================================================================================
-- Truncate FactSales before reload (Full Refresh strategy)
-- ======================================================================================
IF OBJECT_ID('DataWarehouse.FactProductPrice', 'U') IS NOT NULL
    TRUNCATE TABLE DataWarehouse.FactProductPrice;
GO
-- ======================================================================================
-- Insert ListPrice Historical Data
-- ======================================================================================
INSERT INTO DataWarehouse.FactProductPrice (
    product_key,
    product_id,
    price_type,
    start_date,
    end_date,
    amount
)
SELECT
    dp.ProductKey,                                     -- Surrogate product key
    pl.ProductID,                                      -- Natural product ID
    'ListPrice' AS price_type,                         -- Price type
    pl.StartDate,
    pl.EndDate,
    pl.ListPrice AS amount
FROM Staging.Product_ListPriceHistory pl
LEFT JOIN DataWarehouse.DimProduct dp
    ON pl.ProductID = dp.ProductID;
GO

-- ======================================================================================
-- Insert StandardCost Historical Data
-- ======================================================================================
INSERT INTO DataWarehouse.FactProductPrice (
    product_key,
    product_id,
    price_type,
    start_date,
    end_date,
    amount
)
SELECT
    dp.ProductKey,                                     -- Surrogate product key
    pc.ProductID,                                      -- Natural product ID
    'StandardCost' AS price_type,                      -- Price type
    pc.StartDate,
    pc.EndDate,
    pc.StandardCost AS amount
FROM Staging.Product_CostHistory pc
LEFT JOIN DataWarehouse.DimProduct dp
    ON pc.ProductID = dp.ProductID;
GO
