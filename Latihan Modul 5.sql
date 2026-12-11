SELECT Name, ListPrice
FROM Product
WHERE ListPrice > (SELECT AVG(ListPrice) FROM Product);

SELECT CustomerID FROM Customer c
WHERE NOT
EXISTS (
SELECT 1 FROM SalesOrder s WHERE s.CustomerID = c.CustomerID
);

SELECT Name, ListPrice, ProductCategoryID
FROM Product p1
WHERE ListPrice = (
SELECT
MAX(ListPrice)
FROM Product p2
WHERE p2.ProductCategoryID = p1.ProductCategoryID
);

SELECT
AVG(OrderTotal)
FROM (
SELECT SalesOrderID,
SUM(LineTotal) as OrderTotal
FROM SalesOrderDetail
GROUP BY SalesOrderID
) AS SubTable;

WITH SalesStats AS (
SELECT SalesPersonID,
SUM(TotalDue) as TotalSales
FROM SalesOrder
WHERE SalesPersonID IS NOT NULL
GROUP BY SalesPersonID
)
SELECT
* FROM SalesStats WHERE TotalSales > 1000000;

WITH RedProducts AS (
SELECT ProductID, Name FROM Product WHERE Color = 'Red'
),
ExpensiveProducts AS (
SELECT ProductID FROM Product WHERE ListPrice > 1000
)
SELECT r.Name
FROM RedProducts r
JOIN ExpensiveProducts e ON r.ProductID = e.ProductID;

WITH Sales23 AS (
SELECT
SUM(TotalDue) as Total FROM SalesOrder WHERE
YEAR(OrderDate) = 2023
), Sales24 AS (
SELECT
SUM(TotalDue) as Total FROM SalesOrder WHERE
YEAR(OrderDate) = 2024
)
SELECT Sales23.Total as Sales2023, Sales24.Total as Sales2024
FROM Sales23, Sales24;

WITH CategoryTree AS (
SELECT ID, ParentID, Name, 0 AS Level
FROM Category WHERE ParentID IS NULL
UNION ALL
SELECT c.ID, c.ParentID, c.Name, ct.Level + 1
FROM Category c
JOIN CategoryTree ct ON c.ParentID = ct.ID
)
SELECT * FROM CategoryTree;

SELECT Name FROM Product WHERE Color = 'Blue'
UNION
SELECT Name FROM Product WHERE Color = 'Yellow';

SELECT CustomerID FROM SalesOrder WHERE
YEAR(OrderDate) = 2022
INTERSECT
SELECT CustomerID FROM SalesOrder WHERE
YEAR(OrderDate) = 2023;

SELECT ProductID FROM Product
EXCEPT
SELECT ProductID FROM SalesOrderDetail;

SELECT
YEAR(OrderDate) as Year,
MONTH(OrderDate) as Month,
SUM(TotalDue) as Total
FROM SalesOrder
GROUP BY ROLLUP(
YEAR(OrderDate),
MONTH(OrderDate));

SELECT ProductID, LocationID,
SUM(Quantity)
FROM ProductInventory
GROUP BY CUBE(ProductID, LocationID);

SELECT
CASE WHEN
GROUPING(
YEAR(OrderDate)) = 1 THEN 'Grand Total' ELSE
CAST(
YEAR(OrderDate) AS VARCHAR) END as Year,
SUM(TotalDue)
FROM SalesOrder
GROUP BY ROLLUP(
YEAR(OrderDate));

SELECT
YEAR(OrderDate), CustomerID,
SUM(TotalDue)
FROM SalesOrder
WHERE
YEAR(OrderDate) = 2023
GROUP BY GROUPING SETS ( (
YEAR(OrderDate)), (CustomerID) );

SELECT SalesOrderID, OrderDate,
ROW_NUMBER() OVER(ORDER BY OrderDate DESC) as Urutan
FROM SalesOrder;

SELECT TerritoryID, SalesPersonID, SalesYTD,
RANK() OVER(PARTITION BY TerritoryID ORDER BY SalesYTD DESC)
as RankWilayah
FROM SalesPerson;

SELECT SalesOrderID, OrderDate, TotalDue,
SUM(TotalDue) OVER(ORDER BY OrderDate ROWS BETWEEN UNBOUNDED
PRECEDING AND CURRENT ROW) as RunningTotal
FROM SalesOrder;

SELECT SalesOrderID, TotalDue,
LAG(TotalDue, 1, 0) OVER(ORDER BY SalesOrderID) as
PreviousOrderAmt,
TotalDue - LAG(TotalDue, 1, 0) OVER(ORDER BY SalesOrderID) as
Diff
FROM SalesOrder;

SELECT Name, ListPrice,
NTILE(4) OVER(ORDER BY ListPrice) as PriceQuartile
FROM Product
WHERE ListPrice > 0;