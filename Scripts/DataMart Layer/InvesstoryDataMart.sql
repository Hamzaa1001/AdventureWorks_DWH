/****************************************************************************************
  OBJECT NAME   : Datamart.InventoryMart
  OBJECT TYPE   : Data Mart View (Inventory Analytics Layer)

  PURPOSE
  ---------------------------------------------------------------------------------------
  This view represents the **Inventory Data Mart**, designed to support inventory
  monitoring, valuation, and operational analytics.

  It provides a **denormalized, business-friendly view** of inventory snapshots by
  combining:
    - Inventory fact data
    - Product master and cost information

  The view enables analysis of:
    - Stock levels by location, shelf, and bin
    - Inventory valuation using standard cost
    - Product category-level inventory insights
    - Snapshot-based inventory trends

  SOURCE TABLES
  ---------------------------------------------------------------------------------------
  Fact Table:
    - DataWarehouse.FactInventory

  Dimension Tables:
    - DataWarehouse.DimProduct

  KEY CALCULATIONS
  ---------------------------------------------------------------------------------------
  inventory_value = quantity × product standard cost

  USAGE
  ---------------------------------------------------------------------------------------
  This view is intended for:
    - Inventory dashboards
    - Warehouse and supply chain analysis
    - Stock valuation reporting
    - Operations and planning teams

****************************************************************************************/

-- Create Inventory Data Mart View
CREATE VIEW Datamart.InventoryMart AS
SELECT
    -- Snapshot information
    fi.snapshot_date,
    fi.location_id,
    fi.shelf,
    fi.bin,
    fi.quantity,

    -- Product dimension attributes
    dp.ProductName,
    dp.ProductNumber,
    dp.CategoryName,
    dp.SubcategoryName,
    dp.StandardCost,

    -- Inventory valuation metric
    fi.quantity * dp.StandardCost AS inventory_value

FROM DataWarehouse.FactInventory fi

-- Join Product Dimension
LEFT JOIN DataWarehouse.DimProduct dp
    ON fi.product_key = dp.ProductKey;
GO
