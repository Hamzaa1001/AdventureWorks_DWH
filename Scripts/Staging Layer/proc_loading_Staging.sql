/*
===============================================================================
Stored Procedure: load_Staging (Staging Layer Load)
===============================================================================
Script Purpose:
    This stored procedure populates the 'Staging' schema in the AdventureWorks_DWH database 
    from the source OLTP database AdventureWorks2025. It handles all staging tables for 
    products, sales, vendors, and currency-related data. 

    Key actions performed:
    - Checks if each staging table exists.
    - If a table exists, it truncates the table to remove old data.
    - If a table does not exist, it creates the table using `SELECT ... INTO`.
    - Loads data from the corresponding source tables in AdventureWorks2025.

Tables Affected:
    - Staging.Production_Product
    - Staging.Product_Category
    - Staging.Product_Model
    - Staging.Product_Inventory
    - Staging.UnitMeasure
    - Staging.Product_CostHistory
    - Staging.Product_ListPriceHistory
    - Staging.Product_Subcategory
    - Staging.Vendor
    - Staging.Product_Vendor
    - Staging.Sales_Customer
    - Staging.Sales_OrderHeader
    - Staging.Sales_OrderDetail
    - Staging.Sales_Territory
    - Staging.Sales_Store
    - Staging.CountryRegionCurrency
    - Staging.Currency
    - Staging.CurrencyRate
    - Staging.Tax_Rate

Parameters:
    - None

Usage:
    EXEC Staging.load_Staging;

Notes:
    - This procedure ensures that the staging layer always contains fresh data from 
      the source OLTP tables.
    - It is intended to be used as the first step in an ETL process, before loading 
      data into the data warehouse's dimensional and fact tables.
===============================================================================
*/




CREATE OR ALTER PROCEDURE Staging.load_Staging AS 
BEGIN


USE AdventureWorks_DWH;
GO

-- Production_Product
IF OBJECT_ID('Staging.Production_Product', 'U') IS NOT NULL
BEGIN
    TRUNCATE TABLE Staging.Production_Product;
END
ELSE
BEGIN
    SELECT
        ProductID,
        Name,
        ProductNumber,
        FinishedGoodsFlag,
        Color,
        SafetyStockLevel,
        ReorderPoint,
        StandardCost,
        ListPrice,
        Size,
        SizeUnitMeasureCode,
        WeightUnitMeasureCode,
        Weight,
        DaysToManufacture,
        ProductLine,
        Class,
        Style,
        ProductSubcategoryID,
        ProductModelID,
        SellStartDate,
        SellEndDate,
        DiscontinuedDate
    INTO Staging.Production_Product
    FROM AdventureWorks2025.Production.Product;
END
GO

-- Product_Category
IF OBJECT_ID('Staging.Product_Category', 'U') IS NOT NULL
BEGIN
    TRUNCATE TABLE Staging.Product_Category;
END
ELSE
BEGIN
    SELECT 
        ProductCategoryID,
        Name
    INTO Staging.Product_Category
    FROM AdventureWorks2025.Production.ProductCategory;
END
GO

-- Product_Model
IF OBJECT_ID('Staging.Product_Model', 'U') IS NOT NULL
BEGIN
    TRUNCATE TABLE Staging.Product_Model;
END
ELSE
BEGIN
    SELECT 
        ProductModelID,
        Name
    INTO Staging.Product_Model
    FROM AdventureWorks2025.Production.ProductModel;
END
GO

-- Product_Inventory
IF OBJECT_ID('Staging.Product_Inventory', 'U') IS NOT NULL
BEGIN
    TRUNCATE TABLE Staging.Product_Inventory;
END
ELSE
BEGIN
    SELECT 
        ProductID,
        LocationID,
        Shelf,
        Bin,
        Quantity
    INTO Staging.Product_Inventory
    FROM AdventureWorks2025.Production.ProductInventory;
END
GO

-- UnitMeasure
IF OBJECT_ID('Staging.UnitMeasure', 'U') IS NOT NULL
BEGIN
    TRUNCATE TABLE Staging.UnitMeasure;
END
ELSE
BEGIN
    SELECT 
        UnitMeasureCode,
        Name
    INTO Staging.UnitMeasure
    FROM AdventureWorks2025.Production.UnitMeasure;
END
GO

-- Product_CostHistory
IF OBJECT_ID('Staging.Product_CostHistory', 'U') IS NOT NULL
BEGIN
    TRUNCATE TABLE Staging.Product_CostHistory;
END
ELSE
BEGIN
    SELECT 
        ProductID,
        StartDate,
        EndDate,
        StandardCost
    INTO Staging.Product_CostHistory
    FROM AdventureWorks2025.Production.ProductCostHistory;
END
GO

-- Product_ListPriceHistory
IF OBJECT_ID('Staging.Product_ListPriceHistory', 'U') IS NOT NULL
BEGIN
    TRUNCATE TABLE Staging.Product_ListPriceHistory;
END
ELSE
BEGIN
    SELECT 
        ProductID,
        StartDate,
        EndDate,
        ListPrice
    INTO Staging.Product_ListPriceHistory
    FROM AdventureWorks2025.Production.ProductListPriceHistory;
END
GO

-- Product_Subcategory
IF OBJECT_ID('Staging.Product_Subcategory', 'U') IS NOT NULL
BEGIN
    TRUNCATE TABLE Staging.Product_Subcategory;
END
ELSE
BEGIN
    SELECT 
        ProductSubcategoryID,
        ProductCategoryID,
        Name
    INTO Staging.Product_Subcategory
    FROM AdventureWorks2025.Production.ProductSubcategory;
END
GO

-- Vendor
IF OBJECT_ID('Staging.Vendor', 'U') IS NOT NULL
BEGIN
    TRUNCATE TABLE Staging.Vendor;
END
ELSE
BEGIN
    SELECT 
        BusinessEntityID,
        AccountNumber,
        Name,
        CreditRating
    INTO Staging.Vendor
    FROM AdventureWorks2025.Purchasing.Vendor;
END
GO

-- Product_Vendor
IF OBJECT_ID('Staging.Product_Vendor', 'U') IS NOT NULL
BEGIN
    TRUNCATE TABLE Staging.Product_Vendor;
END
ELSE
BEGIN
    SELECT *
    INTO Staging.Product_Vendor
    FROM AdventureWorks2025.Purchasing.ProductVendor;
END
GO

-- Sales_Customer
IF OBJECT_ID('Staging.Sales_Customer', 'U') IS NOT NULL
BEGIN
    TRUNCATE TABLE Staging.Sales_Customer;
END
ELSE
BEGIN
    SELECT *
    INTO Staging.Sales_Customer
    FROM AdventureWorks2025.Sales.Customer;
END
GO

-- Sales_OrderHeader
IF OBJECT_ID('Staging.Sales_OrderHeader', 'U') IS NOT NULL
BEGIN
    TRUNCATE TABLE Staging.Sales_OrderHeader;
END
ELSE
BEGIN
    SELECT *
    INTO Staging.Sales_OrderHeader
    FROM AdventureWorks2025.Sales.SalesOrderHeader;
END
GO

-- Sales_OrderDetail
IF OBJECT_ID('Staging.Sales_OrderDetail', 'U') IS NOT NULL
BEGIN
    TRUNCATE TABLE Staging.Sales_OrderDetail;
END
ELSE
BEGIN
    SELECT *
    INTO Staging.Sales_OrderDetail
    FROM AdventureWorks2025.Sales.SalesOrderDetail;
END
GO

-- Sales_Territory
IF OBJECT_ID('Staging.Sales_Territory', 'U') IS NOT NULL
BEGIN
    TRUNCATE TABLE Staging.Sales_Territory;
END
ELSE
BEGIN
    SELECT *
    INTO Staging.Sales_Territory
    FROM AdventureWorks2025.Sales.SalesTerritory;
END
GO

-- Sales_Store
IF OBJECT_ID('Staging.Sales_Store', 'U') IS NOT NULL
BEGIN
    TRUNCATE TABLE Staging.Sales_Store;
END
ELSE
BEGIN
    SELECT 
        BusinessEntityID,
        Name,
        SalesPersonID
    INTO Staging.Sales_Store
    FROM AdventureWorks2025.Sales.Store;
END
GO

-- CountryRegionCurrency
IF OBJECT_ID('Staging.CountryRegionCurrency', 'U') IS NOT NULL
BEGIN
    TRUNCATE TABLE Staging.CountryRegionCurrency;
END
ELSE
BEGIN
    SELECT *
    INTO Staging.CountaryRegionCurrency
    FROM AdventureWorks2025.Sales.CountryRegionCurrency;
END
GO

-- Currency
IF OBJECT_ID('Staging.Currency', 'U') IS NOT NULL
BEGIN
    TRUNCATE TABLE Staging.Currency;
END
ELSE
BEGIN
    SELECT *
    INTO Staging.Currency
    FROM AdventureWorks2025.Sales.Currency;
END
GO

-- CurrencyRate
IF OBJECT_ID('Staging.CurrencyRate', 'U') IS NOT NULL
BEGIN
    TRUNCATE TABLE Staging.CurrencyRate;
END
ELSE
BEGIN
    SELECT *
    INTO Staging.CurrencyRate
    FROM AdventureWorks2025.Sales.CurrencyRate;
END
GO

-- Tax_Rate
IF OBJECT_ID('Staging.Tax_Rate', 'U') IS NOT NULL
BEGIN
    TRUNCATE TABLE Staging.Tax_Rate;
END
ELSE
BEGIN
    SELECT *
    INTO Staging.Tax_Rate
    FROM AdventureWorks2025.Sales.SalesTaxRate;
END
GO


END
