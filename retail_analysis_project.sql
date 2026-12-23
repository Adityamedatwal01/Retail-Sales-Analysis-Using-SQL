USE RETAIL_ANALYTICS;
SELECT * FROM SALES_TRANSACTION;

-- 1    Write a query to identify the number of duplicates in "sales_transaction" table. 
-- Also, create a separate table containing the unique values and remove the the original table from the databases 
-- and replace the name of the new table with the original name. 

SELECT Transaction_ID, COUNT(*) 
FROM sales_transaction 
GROUP BY Transaction_ID
HAVING COUNT(*) > 1;



-- 2   Write a query to identify the discrepancies in the price of the same product in 
-- "sales_transaction" and "product_inventory" tables. Also, update those discrepancies to match the price in both the tables.

SELECT * FROM SALES_TRANSACTION;
SELECT * FROM PRODUCT_INVENTORY;
SET SQL_SAFE_UPDATES = 0;
UPDATE sales_transaction
SET price = (
  SELECT pi.price
  FROM product_inventory pi
  WHERE sales_transaction.productid = pi.product_id
)
-- it checks same product id and different price if both are true then update 
WHERE EXISTS (
  SELECT 1
  FROM product_inventory pi
  WHERE sales_transaction.productid = pi.PRODUCT_ID AND sales_transaction.price <> pi.price
);



-- 3   Write a SQL query to identify the null values in the dataset and replace those by “Unknown”.

SELECT
    SUM(Customer_ID IS NULL) AS CustomerID_Nulls,
    SUM(Age IS NULL) AS Age_Nulls,
    SUM(Gender IS NULL) AS Gender_Nulls,
    SUM(Location IS NULL) AS Location_Nulls,
    SUM(JoinDate IS NULL) AS JoinDate_Nulls
FROM customer_profiles;


--  4   Write a SQL query to clean the DATE column in the dataset. Create a separate table and change the data type 
-- of the date column as it is in TEXT format and name it as you wish to. Remove the original table from the database.
-- Change the name of the new table and replace it with the original name of the table. 

CREATE TABLE new_table AS
SELECT
    Transaction_ID,
    CustomerID,
    ProductID,
    QuantityPurchased,
    TransactionDate,
    Price,
    STR_TO_DATE(TransactionDate, '%d/%m/%y') AS TransactionDate_updated
FROM sales_transaction;

DROP TABLE sales_transaction;

RENAME TABLE new_table TO sales_transaction;

SELECT * FROM sales_transaction;


-- 4   Write a SQL query to summarize the total sales and quantities sold per product by the company.

SELECT ProductID, SUM(QuantityPurchased) AS TotalUnitsSold, 
SUM(QuantityPurchased*Price) AS TotalSales FROM sales_transaction
GROUP BY ProductID ORDER BY TotalSales DESC;


-- 6  Write a SQL query to count the number of transactions per customer to understand purchase frequency.
SELECT * FROM sales_transaction;
SELECT CustomerID, COUNT(Transaction_ID) AS NumberOfTransactions
 FROM sales_transaction
 GROUP BY CustomerID ORDER BY NumberOfTransactions DESC;  
 
 -- 7  Write a SQL query to evaluate the performance of the product categories based on the total 
 -- sales which help us understand the product categories which needs to be promoted in the marketing campaigns. 
 -- using “Sales_transaction” and "product_inventory" table.

 SELECT P.Category, ROUND(SUM(S.QuantityPurchased),2) AS TotalUnitsSold, 
ROUND(SUM(S.Price),2) AS TotalSales FROM sales_transaction S
JOIN product_inventory P 
ON P.Product_ID = S.ProductID
GROUP BY P.Category ORDER BY TotalSales, TotalUnitsSold;


-- 8  Write a SQL query to find the top 10 products with the highest total sales revenue from the sales transactions. 
-- This will help the company to identify the High sales products which needs to be focused to increase the revenue of the company. 

SELECT ProductID, SUM(QuantityPurchased*Price) AS TotalRevenue
FROM sales_transaction
GROUP BY ProductID ORDER BY TotalRevenue DESC
LIMIT 10;

-- 9 Write a SQL query to find the ten products with the least amount of units sold from the sales transactions, 
-- provided that at least one unit was sold for those products. 

SELECT ProductID, SUM(QuantityPurchased) AS TotalUnitsSold FROM sales_transaction
GROUP BY ProductID ORDER BY TotalUnitsSold DESC
LIMIT 10;


-- 10  Write a SQL query to identify the sales trend to understand the revenue pattern of the company.

SELECT TransactionDate AS DATETRANS, SUM(Transaction_ID) AS Transaction_count,
SUM(QuantityPurchased) AS TotalUnitsSold, SUM(QuantityPurchased*Price) AS TotalSales
FROM sales_transaction
GROUP BY DATETRANS ORDER BY DATETRANS DESC;


-- 11  Write a SQL query to understand the month on month growth rate of sales of the company which will help understand the growth trend of the company. 

WITH CTE AS (
    SELECT MONTH(TransactionDate) AS month,
    ROUND(SUM(QuantityPurchased*Price),2) AS TOTAL_SALES
    FROM sales_transaction
    GROUP BY month
)

SELECT 
  month, 
  TOTAL_SALES,
  ROUND(LAG(TOTAL_SALES) OVER(ORDER BY month), 2) AS previous_month_sales,
  ROUND((TOTAL_SALES - LAG(TOTAL_SALES) OVER(ORDER BY month)) / 
        LAG(TOTAL_SALES) OVER(ORDER BY month) * 100, 2) AS mom_growth_percentage
FROM CTE
ORDER BY month;

-- 12  Write a SQL query that describes the number of transaction along with the total amount spent by 
-- each customer which are on the higher side and will help us understand the customers who are the high 
-- frequency purchase customers in the company.

SELECT CustomerID, COUNT(Transaction_ID) as NumberOfTransactions, sum(QuantityPurchased*Price) as TotalSpent
from sales_transaction GROUP BY CustomerID HAVING COUNT(Transaction_ID) > 10 AND sum(QuantityPurchased*Price) > 1000
ORDER BY SUM(QuantityPurchased*Price) DESC;

-- 13  Write a SQL query that describes the number of transaction along with the total amount spent by each customer, 
-- which will help us understand the customers who are occasional customers or have low purchase frequency in the company.

SELECT CustomerID, COUNT(QuantityPurchased) AS NumberOfTransactions,
SUM(QuantityPurchased*Price) AS TotalSpent
FROM sales_transaction GROUP BY CustomerID HAVING COUNT(QuantityPurchased) <= 2
ORDER BY COUNT(QuantityPurchased) ASC, SUM(QuantityPurchased*Price) DESC;

-- 14  Write a SQL query that describes the total number of purchases made by each customer 
-- against each productID to understand the repeat customers in the company.

SELECT
    CustomerID,
    ProductID,
    COUNT(*) AS TimesPurchased
FROM sales_transaction
GROUP BY CustomerID, ProductID
HAVING COUNT(*) > 1
ORDER BY TimesPurchased DESC;


-- 15  Write a SQL query that describes the duration between the first and the last purchase of the customer in that particular 
-- company to understand the loyalty of the customer.

SELECT
    CustomerID,
    MIN(TransactionDate_updated) AS FirstPurchase,
    MAX(TransactionDate_updated) AS LastPurchase,
    DATEDIFF(
        MAX(TransactionDate_updated),
        MIN(TransactionDate_updated)
    ) AS DaysBetweenPurchases
FROM sales_transaction
GROUP BY CustomerID
HAVING DATEDIFF(
    MAX(TransactionDate_updated),
    MIN(TransactionDate_updated)
) > 0
ORDER BY DaysBetweenPurchases DESC;

-- 16  Write an SQL query that segments customers based on the total quantity of products they have purchased. 
-- Also, count the number of customers in each segment which will help us target a particular segment for marketing.

DROP TABLE IF EXISTS customer_segment;

CREATE TABLE customer_segment AS
SELECT
    CustomerSegment,
    COUNT(*) AS TotalCustomers
FROM (
    SELECT
        C.Customer_ID,
        CASE
            WHEN SUM(S.QuantityPurchased) BETWEEN 1 AND 10 THEN 'Low'
            WHEN SUM(S.QuantityPurchased) BETWEEN 11 AND 30 THEN 'Med'
            WHEN SUM(S.QuantityPurchased) > 30 THEN 'High'
        END AS CustomerSegment
    FROM customer_profiles C
    JOIN sales_transaction S
        ON C.Customer_ID = S.CustomerID
    GROUP BY C.Customer_ID
) AS T
GROUP BY CustomerSegment;

SELECT *
FROM customer_segment;
