-- Date Exploration

--Identify the earliest & the lates dates(boundaries).
-- Understand the scope of data and the timespan

-- Find the date of the first & last Order date
SELECT 
MIN(order_date) AS first_order_date,
MAX(order_date) AS last_order_date,
DATEDIFF(year,MIN(order_date),MAX(order_date)) AS order_range
FROM gold.fact_sales

/* Measure Exploration - Calculate the key metric of the business(Big Numbers) 
- Highest Level of Aggregation | Lowest level of details


1) Find the total Sales

2) Find how many items are sold

3) Find the average selling price

4) Find the Total no. of Orders

5) Find the Total no. of products

6) Find the Total no. of customers

7) Find the Total no. of customers that has placed an Order

*/

SELECT * FROM gold.fact_sales

--1) Find the total Sales

SELECT SUM(sales_amount) AS total_sales FROM gold.fact_sales

--2) Find how many items are sold

SELECT SUM(quantity) AS total_quantity FROM gold.fact_sales

--3) Find the average selling price

SELECT AVG(price) AS avg_price FROM gold.fact_sales

--4) Find the Total no. of Orders

SELECT COUNT(order_number) AS total_orders FROM gold.fact_sales

SELECT COUNT(DISTINCT(order_number)) AS unique_orders FROM gold.fact_sales
-- 27659 unique orders & 60398 total orders implying a lot of orders have been re-ordered or repeated

--5) Find the Total no. of products

SELECT COUNT(product_name) AS total_products FROM gold.dim_products

-- 6) Find the Total no. of customers

SELECT COUNT(customer_key) AS total_customers FROM gold.dim_customers

-- 7) Find the Total no. of customers that has placed an Order

-- All the customers who placed an order, the number is going to be the same as count of all customers

-- Generate a Report that shows all the key metrics of the business

SELECT 'Total Sales' AS measure_name, SUM(sales_amount) AS total_sales FROM gold.fact_sales
UNION ALL
SELECT'Total Quantity', SUM(quantity) AS total_quantity FROM gold.fact_sales
UNION ALL
SELECT 'Average Price',AVG(price) AS avg_price FROM gold.fact_sales
UNION ALL
SELECT 'Total Nr. Orders',COUNT(DISTINCT(order_number)) AS unique_orders FROM gold.fact_sales
UNION ALL
SELECT 'Total Nr. Products', COUNT(product_name) AS total_products FROM gold.dim_products
UNION ALL
SELECT 'Total Nr. Customers', COUNT(customer_key) AS total_customers FROM gold.dim_customers