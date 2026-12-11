SELECT
d.Name AS DepartmentName,
s.Name AS ShiftName
FROM HumanResources.Department AS d
CROSS JOIN HumanResources.Shift AS s;

SELECT
p.Name AS ProductName,
pc.Name AS CategoryName
FROM Production.Product AS p
JOIN Production.ProductSubcategory AS ps ON p.ProductSubcategoryID =
ps.ProductSubcategoryID
JOIN Production.ProductCategory AS pc ON ps.ProductCategoryID =
pc.ProductCategoryID;

SELECT
c.CustomerID,
soh.SalesOrderID
FROM Sales.Customer AS c
LEFT JOIN Sales.SalesOrderHeader AS soh ON c.CustomerID =
soh.CustomerID;

SELECT
c.CustomerID,
soh.SalesOrderID,
soh.OrderDate
FROM Sales.Customer AS c
LEFT JOIN Sales.SalesOrderHeader AS soh
ON c.CustomerID = soh.CustomerID AND
YEAR(soh.OrderDate) = 2011;

SELECT
Emp.BusinessEntityID AS EmployeeID,
Mgr.BusinessEntityID AS ManagerID
FROM HumanResources.EmployeeDemo AS Emp
LEFT JOIN HumanResources.EmployeeDemo AS Mgr
ON Emp.ManagerID = Mgr.EmployeeID;

SELECT
p.Name,
od.OrderQty,
c.Category
FROM Sales.SalesOrderDetail AS od
JOIN Production.Product AS p ON od.ProductID = p.ProductID
JOIN (VALUES (1, 10, 'Small'), (11, 100, 'Large')) AS c(MinQ, MaxQ,
Category)
ON od.OrderQty BETWEEN c.MinQ AND c.MaxQ
WHERE od.SalesOrderID = 43659;

SELECT
od.SalesOrderID,
sop.CardType
-- Asumsi kolom fiktif atau ambil data offer
FROM Sales.SalesOrderDetail AS od
JOIN Sales.SpecialOfferProduct AS sop
ON od.ProductID = sop.ProductID
AND od.SpecialOfferID = sop.SpecialOfferID;

SELECT
ps.Name AS Subcategory,
top_products.Name,
top_products.ListPrice
FROM Production.ProductSubcategory AS ps
CROSS APPLY (
SELECT TOP(3) Name, ListPrice
FROM Production.Product
WHERE ProductSubcategoryID = ps.ProductSubcategoryID
-- Korelasi
ORDER BY ListPrice DESC
) AS top_products;

SELECT
ps.Name AS Subcategory,
top_products.Name
FROM Production.ProductSubcategory AS ps
OUTER APPLY (
SELECT TOP(3) Name
FROM Production.Product
WHERE ProductSubcategoryID = ps.ProductSubcategoryID
ORDER BY ListPrice DESC
) AS top_products;

SELECT
soh.SalesOrderID,
calc.DaysDiff,
calc.Status
FROM Sales.SalesOrderHeader AS soh
CROSS APPLY (
SELECT
DATEDIFF(day, OrderDate, ShipDate) AS DaysDiff,
CASE WHEN
DATEDIFF(day, OrderDate, ShipDate) > 7 THEN
'Late' ELSE 'OnTime' END AS Status
) AS calc;

- Hanya jalan di SQL Server 2016+
SELECT p.Name, tags.value
FROM Production.Product AS p
CROSS APPLY
STRING_SPLIT(p.Color, ',') AS tags
-- Asumsi Color bisa
multivalue (simulasi)
WHERE p.Color IS NOT NULL;

SELECT TerritoryID, [2011], [2012], [2013]
FROM (
SELECT TerritoryID,
YEAR(OrderDate) AS OrderYear, TotalDue
FROM Sales.SalesOrderHeader
) AS SourceTable
PIVOT (
SUM(TotalDue)
FOR OrderYear IN ([2011], [2012], [2013])
) AS PivotTable;

SELECT Gender, [M] AS Married, [S] AS Single
FROM (
SELECT Gender, MaritalStatus, BusinessEntityID
FROM HumanResources.Employee
) AS Source
PIVOT (
COUNT(BusinessEntityID)
FOR MaritalStatus IN ([M], [S])
) AS Pvt;

SELECT TerritoryID,
ISNULL([2011], 0) AS Sales2011,
ISNULL([2012], 0) AS Sales2012
FROM (
-- Source Query
SELECT TerritoryID,
YEAR(OrderDate) AS OrderYear, TotalDue
FROM Sales.SalesOrderHeader
) AS Src
PIVOT (SUM(TotalDue) FOR OrderYear IN ([2011], [2012])
) AS Pvt;

SELECT
* FROM Sales.SalesOrderHeader
PIVOT (SUM(TotalDue) FOR YEAR(OrderDate) IN ([2011])) AS pvt


SELECT TerritoryID, [North America], [Europe], [Pacific]
INTO #SalesSummary
FROM (
SELECT TerritoryID, st.Group AS Region, TotalDue
FROM Sales.SalesOrderHeader soh
JOIN Sales.SalesTerritory st ON soh.TerritoryID = st.TerritoryID ) AS Src
PIVOT (SUM(TotalDue) FOR Region IN ([North America], [Europe],
[Pacific])
) AS Pvt;
SELECT
* FROM #SalesSummary;

SELECT TerritoryID, RegionName, SalesAmount
FROM #SalesSummary
UNPIVOT (
SalesAmount FOR RegionName IN ([North America], [Europe],
[Pacific])
) AS Unpvt;

SELECT ProductID, PriceType, Amount
FROM (
SELECT ProductID, StandardCost, ListPrice
FROM Production.Product
) AS p
UNPIVOT (
Amount FOR PriceType IN (StandardCost, ListPrice)
) AS unpvt;

SELECT
pc.Name AS CategoryName,
TopProds.ProductName,
TopProds.TotalQty,
CatStats.GrandTotalSales
FROM Production.ProductCategory AS pc
JOIN (
SELECT pc.ProductCategoryID,
SUM(od.LineTotal) AS GrandTotalSales
FROM Production.ProductCategory pc
JOIN Production.ProductSubcategory ps ON pc.ProductCategoryID =
ps.ProductCategoryID
JOIN Production.Product p ON ps.ProductSubcategoryID =
p.ProductSubcategoryID
JOIN Sales.SalesOrderDetail od ON p.ProductID = od.ProductID
GROUP BY pc.ProductCategoryID
) AS CatStats ON pc.ProductCategoryID = CatStats.ProductCategoryID
-- Apply untuk Top 2 Produk
CROSS APPLY (
SELECT TOP(2) p.Name AS ProductName,
SUM(od.OrderQty) AS TotalQty
FROM Production.ProductSubcategory ps
JOIN Production.Product p ON ps.ProductSubcategoryID =
p.ProductSubcategoryID
JOIN Sales.SalesOrderDetail od ON p.ProductID = od.ProductID
WHERE ps.ProductCategoryID = pc.ProductCategoryID
GROUP BY p.Name
ORDER BY TotalQty DESC
) AS TopProds;

