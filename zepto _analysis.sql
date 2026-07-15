/*==========================================================
                    DATABASE SETUP
==========================================================*/

CREATE DATABASE inventory;

USE inventory;

CREATE TABLE zepto
(
    sku_id INT AUTO_INCREMENT PRIMARY KEY,
    Category VARCHAR(150),
    Name VARCHAR(150) NOT NULL,
    mrp INT,
    discountPercent INT,
    availableQuantity INT,
    discountedSellingPrice DECIMAL(10,2),
    weightInGms INT,
    outOfStock VARCHAR(20),
    quantity INT
);

SELECT *
FROM zepto;


/*==========================================================
                  DATA EXPLORATION
==========================================================*/

-- Total Inventory

SELECT COUNT(*) AS total_inventory
FROM zepto;

-- Unique Categories

SELECT DISTINCT category
FROM zepto
ORDER BY category;

-- Total MRP

SELECT SUM(mrp) AS total_mrp
FROM zepto;

-- Average MRP

SELECT AVG(mrp) AS average_mrp
FROM zepto;

-- Maximum MRP

SELECT MAX(mrp) AS highest_mrp
FROM zepto;

-- Minimum MRP

SELECT MIN(mrp) AS lowest_mrp
FROM zepto;

-- Stock Status

SELECT
outOfStock,
COUNT(*) AS total_products
FROM zepto
GROUP BY outOfStock;


/*==========================================================
                    DATA CLEANING
==========================================================*/

-- Duplicate Product Names

SELECT
name,
COUNT(*) AS total_products
FROM zepto
GROUP BY name
HAVING COUNT(*) > 1;

-- Products having MRP = 0

SELECT *
FROM zepto
WHERE mrp=0
OR discountedSellingPrice=0;

SET SQL_SAFE_UPDATES=0;

DELETE FROM zepto
WHERE mrp=0;

ROLLBACK;

-- Convert Rupees to Paise

UPDATE zepto
SET
mrp=mrp*100,
discountedSellingPrice=discountedSellingPrice*100;

-- Convert Paise to Rupees

UPDATE zepto
SET
mrp=mrp/100,
discountedSellingPrice=discountedSellingPrice/100;

ALTER TABLE zepto
MODIFY mrp INT;


/*==========================================================
                BUSINESS ANALYSIS
==========================================================*/

-- Total Products

SELECT COUNT(*) AS total_products
FROM zepto;

-- Top 10 Expensive Products

SELECT
name,
category,
mrp
FROM zepto
ORDER BY mrp DESC
LIMIT 10;

-- Top 10 Cheapest Products

SELECT
name,
category,
discountedSellingPrice
FROM zepto
ORDER BY discountedSellingPrice
LIMIT 10;

-- Average MRP by Category

SELECT
category,
AVG(mrp) AS average_mrp
FROM zepto
GROUP BY category;

-- Highest Average Discount Category

SELECT
category,
AVG(discountPercent) AS average_discount
FROM zepto
GROUP BY category
ORDER BY average_discount DESC
LIMIT 1;

-- Products Above Category Average Discount

SELECT
name,
category,
discountPercent
FROM zepto z
WHERE discountPercent >
(
SELECT AVG(discountPercent)
FROM zepto
WHERE category=z.category
);

-- Inventory Value

SELECT
category,
SUM(mrp*availableQuantity) AS inventory_value
FROM zepto
GROUP BY category;

-- Product Savings

SELECT
name,
category,
mrp,
discountedSellingPrice,
(mrp-discountedSellingPrice) AS savings
FROM zepto;

-- Top 5 Savings

SELECT
name,
category,
(mrp-discountedSellingPrice) AS savings
FROM zepto
ORDER BY savings DESC
LIMIT 5;


/*==========================================================
                WINDOW FUNCTIONS
==========================================================*/

-- Rank Products

SELECT
name,
category,
mrp,
DENSE_RANK()
OVER(PARTITION BY category ORDER BY mrp DESC)
AS product_rank
FROM zepto;

-- Second Most Expensive Product

WITH ranked_products AS
(
SELECT *,
DENSE_RANK()
OVER(PARTITION BY category ORDER BY mrp DESC) AS rnk
FROM zepto
)

SELECT *
FROM ranked_products
WHERE rnk=2;

-- Top 3 Products

WITH ranked_products AS
(
SELECT *,
ROW_NUMBER()
OVER(PARTITION BY category ORDER BY mrp DESC) AS rn
FROM zepto
)

SELECT *
FROM ranked_products
WHERE rn<=3;


/*==========================================================
                    STOCK ANALYSIS
==========================================================*/

-- Out Of Stock Products

SELECT *
FROM zepto
WHERE outOfStock='true';

-- Out Of Stock Percentage

SELECT
category,
ROUND(
100*SUM(
CASE
WHEN outOfStock='true'
THEN 1
ELSE 0
END
)/COUNT(*),2)
AS out_of_stock_percentage
FROM zepto
GROUP BY category;


/*==========================================================
                ADVANCED SQL
==========================================================*/

-- Products Above Overall Average MRP

SELECT
name,
category,
mrp
FROM zepto
WHERE mrp >
(
SELECT AVG(mrp)
FROM zepto
);

-- Running Total

SELECT
name,
discountedSellingPrice,
SUM(discountedSellingPrice)
OVER(ORDER BY discountedSellingPrice)
AS running_total
FROM zepto;

-- NTILE

SELECT
name,
mrp,
NTILE(4)
OVER(ORDER BY mrp DESC)
AS price_group
FROM zepto;

-- Revenue Potential

SELECT
category,
SUM(discountedSellingPrice*availableQuantity)
AS revenue_potential
FROM zepto
GROUP BY category
ORDER BY revenue_potential DESC;


/*==========================================================
                FINAL BUSINESS SUMMARY
==========================================================*/

SELECT

COUNT(*) AS Total_Products,

ROUND(AVG(mrp),2) AS Average_MRP,

ROUND(AVG(discountPercent),2) AS Average_Discount,

SUM(availableQuantity) AS Total_Available_Quantity,

ROUND(
SUM(discountedSellingPrice*availableQuantity),2
) AS Revenue_Potential

FROM zepto;

-- Category Wise Out Of Stock

SELECT

category,

COUNT(*) AS Total_Products,

SUM(
CASE
WHEN outOfStock='true'
THEN 1
ELSE 0
END
) AS Out_Of_Stock

FROM zepto

GROUP BY category

ORDER BY Out_Of_Stock DESC;