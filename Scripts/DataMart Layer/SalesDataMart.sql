/****************************************************************************************
  OBJECT NAME   : Datamart.SalesMart
  OBJECT TYPE   : Data Mart View (Business Consumption Layer)

  PURPOSE
  ---------------------------------------------------------------------------------------
  This view represents the **Sales Data Mart**, designed for reporting, analytics,
  and BI tools (Power BI / Tableau / Excel).

  It provides a **business-friendly, denormalized view** of sales data by combining:
    - Sales facts
    - Product details
    - Store information
    - Territory and geography
    - Currency information

  This view is optimized for:
    - Sales performance analysis
    - Revenue reporting
    - Product category insights
    - Regional and territorial analysis
    - Currency-based reporting

  ---------------------------------------------------------------------------------------
  Fact Table:
    - DataWarehouse.FactSales

  Dimension Tables:
    - DataWarehouse.DimProduct
    - DataWarehouse.DimStore
    - DataWarehouse.DimTerritory
    - DataWarehouse.DimCurrency

  USAGE
  ---------------------------------------------------------------------------------------
  This view should be used directly by:
    - BI dashboards
    - Reporting queries
    - Ad-hoc analysis
    - Data analysts and business users

****************************************************************************************/

-- Drop existing view if it exists
IF OBJECT_ID('Datamart.SalesMart', 'V') IS NOT NULL
    DROP VIEW Datamart.SalesMart;
GO

-- Create Sales Data Mart View
CREATE VIEW Datamart.SalesMart AS
SELECT
    -- Sales measures
    fs.order_date_key,
    fs.sales_order_id,
    fs.order_qty,
    fs.unit_price,
    fs.line_total,

    -- Product dimension attributes
    dp.ProductName,
    dp.ProductNumber,
    dp.CategoryName,
    dp.SubcategoryName,

    -- Store dimension attributes
    ds.store_name,
    ds.sales_person_id,

    -- Territory dimension attributes
    dt.TerritoryName,
    dt.CountryRegionCode,
    dt.TerritoryGroup,

    -- Currency dimension attributes
    dc.CurrencyCode

FROM DataWarehouse.FactSales fs

-- Join Product Dimension
LEFT JOIN DataWarehouse.DimProduct dp
    ON fs.product_key = dp.ProductKey

-- Join Store Dimension
LEFT JOIN DataWarehouse.DimStore ds
    ON fs.store_key = ds.store_key

-- Join Territory Dimension
LEFT JOIN DataWarehouse.DimTerritory dt
    ON fs.territory_key = dt.TerritoryKey

-- Join Currency Dimension
LEFT JOIN DataWarehouse.DimCurrency dc
    ON fs.currency_key = dc.CurrencyKey;
GO
