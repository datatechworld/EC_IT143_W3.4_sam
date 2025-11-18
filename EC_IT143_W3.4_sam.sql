/*****************************************************************************************************************
NAME:          EC_IT143_W3.4_sam.sql
PURPOSE:       AdventureWorks SQL queries answering eight assigned business, analytical, and metadata questions.

MODIFICATION LOG:
Ver      Date        Author    Description
-----   ----------   --------  -------------------------------------------------------------------------------
1.0     11/16/2025   SAM       Completed all eight AdventureWorks questions and answers for W3.4 assignment.

RUNTIME:
Varies per query—generally under 1s.

NOTES:
This script contains all eight answers required for Week 3.4.
Each question is properly commented, numbered, and written for the AdventureWorks2019 database.
******************************************************************************************************************/


/*===========================================================
  Q1 — Business User (Marginal Complexity)
  Author: Omet Omeni
  QUESTION:
  What is the name of the customer who made the largest or highest single order?
===========================================================*/
-- A1: Returns the customer who placed the highest-value single order.

SELECT TOP (1)
       p.FirstName + ' ' + p.LastName AS CustomerName,
       soh.TotalDue                    AS LargestSingleOrder
FROM   Sales.SalesOrderHeader AS soh
       INNER JOIN Sales.Customer AS c
               ON soh.CustomerID = c.CustomerID
       INNER JOIN Person.Person AS p
               ON c.PersonID = p.BusinessEntityID
ORDER BY soh.TotalDue DESC;



/*===========================================================
  Q2 — Business User (Marginal Complexity)
  Author: Omet Omeni
  QUESTION:
  How many employees work in the Sales department?
===========================================================*/
-- A2: Counts active employees assigned to the Sales department.

SELECT COUNT(*) AS NumberOfSalesEmployees
FROM   HumanResources.EmployeeDepartmentHistory AS edh
       INNER JOIN HumanResources.Department AS d
               ON edh.DepartmentID = d.DepartmentID
WHERE  d.Name = 'Sales'
       AND edh.EndDate IS NULL;



/*===========================================================
  Q3 — Business User (Moderate Complexity)
  Author: Adikalie Sumah
  QUESTION:
  Which product subcategories generated the highest sales in 2012?
===========================================================*/
-- A3: Summarizes revenue by product subcategory for 2012.

SELECT psc.Name               AS Subcategory,
       SUM(sod.LineTotal)     AS TotalSales
FROM   Sales.SalesOrderDetail AS sod
       INNER JOIN Sales.SalesOrderHeader AS soh
               ON sod.SalesOrderID = soh.SalesOrderID
       INNER JOIN Production.Product AS p
               ON sod.ProductID = p.ProductID
       INNER JOIN Production.ProductSubcategory AS psc
               ON p.ProductSubcategoryID = psc.ProductSubcategoryID
WHERE  YEAR(soh.OrderDate) = 2012
GROUP BY psc.Name
ORDER BY TotalSales DESC;



/*===========================================================
  Q4 — Business User (Moderate Complexity)
  Author: Adikalie Sumah
  QUESTION:
  Which vendors supplied the largest total quantity last year?
===========================================================*/
-- A4: Identifies the latest year with purchase activity and ranks vendors.

SELECT v.Name                AS VendorName,
       SUM(pod.OrderQty)     AS TotalQuantitySupplied
FROM   Purchasing.PurchaseOrderHeader AS poh
       INNER JOIN Purchasing.PurchaseOrderDetail AS pod
               ON poh.PurchaseOrderID = pod.PurchaseOrderID
       INNER JOIN Purchasing.Vendor AS v
               ON poh.VendorID = v.BusinessEntityID
WHERE  YEAR(poh.OrderDate) = (
           SELECT MAX(YEAR(OrderDate))
           FROM   Purchasing.PurchaseOrderHeader
       )
GROUP BY v.Name
ORDER BY TotalQuantitySupplied DESC;



/*===========================================================
  Q5 — Business User (Increased Complexity)
  Author: Stanley Akuttey Mclaude
  QUESTION:
  Management wants insights on touring bike performance in 2013.
  They want:
    * total revenue
    * total quantity sold
    * number of unique customers
  Grouped by month.
===========================================================*/
-- A5: Aggregates monthly metrics for Touring Bikes in 2013.

SELECT FORMAT(soh.OrderDate, 'yyyy-MM') AS OrderMonth,
       SUM(sod.LineTotal)               AS TotalRevenue,
       SUM(sod.OrderQty)                AS TotalQuantity,
       COUNT(DISTINCT soh.CustomerID)   AS UniqueCustomers
FROM   Sales.SalesOrderDetail AS sod
       INNER JOIN Sales.SalesOrderHeader AS soh
               ON sod.SalesOrderID = soh.SalesOrderID
       INNER JOIN Production.Product AS p
               ON sod.ProductID = p.ProductID
       INNER JOIN Production.ProductSubcategory AS psc
               ON p.ProductSubcategoryID = psc.ProductSubcategoryID
WHERE  psc.Name = 'Touring Bikes'
       AND YEAR(soh.OrderDate) = 2013
GROUP BY FORMAT(soh.OrderDate, 'yyyy-MM')
ORDER BY OrderMonth;



/*===========================================================
  Q6 — Business User (Increased Complexity)
  Author: John LeSueur
  QUESTION:
  What were the overall order quantities of the vendors who provided
  the most distinct product types? Also list any vendor whose shipping
  volume significantly decreased during the year.
===========================================================*/
-- A6: Identifies vendors with many product types and checks for major yearly volume drops.

WITH VendorProductCounts AS (
    SELECT v.BusinessEntityID,
           v.Name                       AS VendorName,
           COUNT(DISTINCT p.ProductID)  AS DistinctProducts
    FROM   Purchasing.Vendor AS v
           INNER JOIN Purchasing.ProductVendor AS pv
                   ON v.BusinessEntityID = pv.BusinessEntityID
           INNER JOIN Production.Product AS p
                   ON pv.ProductID = p.ProductID
    GROUP BY v.BusinessEntityID, v.Name
),
VendorOrderQty AS (
    SELECT v.BusinessEntityID,
           YEAR(poh.OrderDate) AS OrderYear,
           SUM(pod.OrderQty)   AS TotalQty
    FROM   Purchasing.Vendor AS v
           INNER JOIN Purchasing.PurchaseOrderHeader AS poh
                   ON v.BusinessEntityID = poh.VendorID
           INNER JOIN Purchasing.PurchaseOrderDetail AS pod
                   ON poh.PurchaseOrderID = pod.PurchaseOrderID
    GROUP BY v.BusinessEntityID, YEAR(poh.OrderDate)
)
SELECT vpc.VendorName,
       vpc.DistinctProducts,
       vo_prev.TotalQty            AS QtyPreviousYear,
       vo_curr.TotalQty            AS QtyCurrentYear,
       CASE
           WHEN vo_prev.TotalQty > 0
                AND (vo_curr.TotalQty / vo_prev.TotalQty) <= 0.50
           THEN 'Significant Decrease'
           ELSE 'Stable'
       END                        AS VolumeTrend
FROM   VendorProductCounts AS vpc
       LEFT JOIN VendorOrderQty AS vo_prev
              ON vpc.BusinessEntityID = vo_prev.BusinessEntityID
                 AND vo_prev.OrderYear = 2012
       LEFT JOIN VendorOrderQty AS vo_curr
              ON vpc.BusinessEntityID = vo_curr.BusinessEntityID
                 AND vo_curr.OrderYear = 2013
ORDER BY vpc.DistinctProducts DESC;



/*===========================================================
  Q7 — Metadata Question
  Author: Stanley Akuttey Mclaude
  QUESTION:
  Using INFORMATION_SCHEMA.COLUMNS, which tables contain a column 
  named BusinessEntityID?
===========================================================*/
-- A7: Searches all schemas for tables containing the column BusinessEntityID.

SELECT TABLE_SCHEMA,
       TABLE_NAME
FROM   INFORMATION_SCHEMA.COLUMNS
WHERE  COLUMN_NAME = 'BusinessEntityID'
ORDER BY TABLE_SCHEMA, TABLE_NAME;



/*===========================================================
  Q8 — Metadata Question
  Author: Olumuyiwa Babajide Sobowale
  QUESTION:
  Name all columns of the Production.Product table together 
  with their data type using INFORMATION_SCHEMA.COLUMNS.
===========================================================*/
-- A8: Displays all columns and datatypes for Production.Product.

SELECT COLUMN_NAME,
       DATA_TYPE
FROM   INFORMATION_SCHEMA.COLUMNS
WHERE  TABLE_SCHEMA = 'Production'
       AND TABLE_NAME = 'Product'
ORDER BY COLUMN_NAME;
