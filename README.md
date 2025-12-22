# AdventureWorks_DWH

## **Project Overview**

The **AdventureWorks_DWH** project is a **SQL Server-based Data Warehouse** built on the AdventureWorks OLTP database. It implements a **star schema** with dimensions, fact tables, and data marts to support **analytics, reporting, and business intelligence**.

This project demonstrates a **full ETL pipeline**:

1. Load **staging layer** from OLTP sources
2. Build **dimension tables** and **fact tables** in the data warehouse
3. Create **business-friendly data marts** for reporting and analytics

---

## **Project Layers & Components**

### **1. Staging Layer**

* **Purpose:** Temporarily stores raw data from the OLTP database before transformation
* **Script:** `load_staging` stored procedure
* **Key Actions:**

  * Checks if staging tables exist; truncates if they do, or creates them if not
  * Loads data from OLTP tables like `Product`, `Customer`, `SalesOrderHeader`, `Vendor`, `Currency`, `Tax`, etc.

---

### **2. Data Warehouse Layer**

* **Purpose:** Stores transformed, cleaned, and structured data in a **star schema**
* **Components:**

* **2. Dimension Tables**

* **Purpose:** Store descriptive attributes for products, vendors, stores, territories, currency, tax, and dates
* **Scripts:** Dimension creation scripts
---

* **3. Fact Tables**

* **Purpose:** Store measurable business events for analysis
* **Scripts:** Fact creation and population scripts
---

### **3. Data Marts (Business Layer)**

* **Purpose:** Provide **denormalized, business-friendly views** for reporting and analytics
* **Scripts:** Data mart views
* **Key Views:**

  * `Datamart.SalesMart` → Combines `FactSales` with `DimProduct`, `DimStore`, `DimTerritory`, `DimCurrency` for sales reporting
  * `Datamart.InventoryMart` → Combines `FactInventory` with `DimProduct` to calculate inventory valuation and support inventory analytics

---
## **Usage**

1. Execute `Staging.load_staging` to populate the staging layer
2. Run dimension creation scripts to build **Dim tables**
3. Run fact table scripts to populate **Fact tables**
4. Create data mart views for analytics (`SalesMart` and `InventoryMart`)
5. Use the views in **BI tools or SQL queries** for reporting
---
## **Key Features**

* Full ETL pipeline with **staging, DW, and data mart layers**
* **Surrogate keys** for all dimensions
* **Historical & snapshot facts** (Sales, Inventory, Product Prices)
* **Business-friendly data marts** for easy analytics
* Supports **inventory valuation, sales reporting, pricing analysis, and more**

---



