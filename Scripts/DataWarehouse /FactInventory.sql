/****************************************************************************************
  OBJECT NAME   : DataWarehouse.FactInventory
  OBJECT TYPE   : Fact Table (Snapshot Fact)

  PURPOSE
  ---------------------------------------------------------------------------------------
  This fact table stores **inventory snapshot data** for products at specific locations.
  Each record represents the **quantity on hand** for a product in a specific
  warehouse location (shelf & bin) on a given snapshot date.

  This table enables:
  - Inventory level analysis
  - Stock aging & trend analysis
  - Low-stock and replenishment reporting
  - Product availability tracking

  FACT TABLE TYPE
  ---------------------------------------------------------------------------------------
  Snapshot Fact Table (point-in-time inventory levels)

  FACT TABLE GRAIN
  ---------------------------------------------------------------------------------------
  1 row = Inventory quantity of ONE product
           at ONE location (shelf + bin)
           on ONE snapshot date

  DIMENSIONS USED
  ---------------------------------------------------------------------------------------
  - DimProduct  → Product details
  - (Optional future) DimLocation / DimWarehouse
  - DimDate (via snapshot_date)

  MEASURES STORED
  ---------------------------------------------------------------------------------------
  - Quantity on hand

****************************************************************************************/

-- ======================================================================================
-- Create FactInventory Table
-- ======================================================================================
CREATE TABLE DataWarehouse.FactInventory (
    inventory_key INT IDENTITY(1,1) PRIMARY KEY,  -- Surrogate key

    -- Dimension keys
    product_key INT,                              -- FK to DimProduct
    product_id INT,                               -- Natural key (degenerate)
    location_id INT,                              -- Warehouse / location ID

    -- Location attributes
    shelf NVARCHAR(10),
    bin   NVARCHAR(10),

    -- Measure
    quantity INT,                                 -- Quantity on hand

    -- Snapshot date
    snapshot_date DATE                            -- Inventory snapshot date
);
GO

  -- ======================================================================================
-- Truncate FactSales before reload (Full Refresh strategy)
-- ======================================================================================
IF OBJECT_ID('DataWarehouse.FactInventory', 'U') IS NOT NULL
    TRUNCATE TABLE DataWarehouse.FactInventory;
GO

-- ======================================================================================
-- Load Inventory Snapshot Data
-- ======================================================================================

  
  INSERT INTO DataWarehouse.FactInventory (
    product_key,
    product_id,
    location_id,
    shelf,
    bin,
    quantity,
    snapshot_date
)
SELECT
    dp.ProductKey,                                -- Surrogate product key
    pi.ProductID,                                -- Natural product ID
    pi.LocationID,
    pi.Shelf,
    pi.Bin,
    pi.Quantity,
    CAST(GETDATE() AS DATE) AS snapshot_date      -- Snapshot taken on load date
FROM Staging.Product_Inventory pi

-- Join to Product Dimension
LEFT JOIN DataWarehouse.DimProduct dp
    ON pi.ProductID = dp.ProductID;
GO
