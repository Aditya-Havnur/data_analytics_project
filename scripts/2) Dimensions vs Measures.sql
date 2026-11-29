/* When looking at columns in a table, to categorize it as Dimension or Numeric, look at what the column describes
If it is Numeric or Non-Numeric , If not a numeric column then it is a Dimension
If the column is Numeric, ask if it makes sense to aggregate the column , if Yes then it is a Measure

NOTE Date can be mistaken as a Dimension since it is not numeric, but ages or days can be calucated from it, so it's a Measure
*/

SELECT DISTINCT *
FROM gold.dim_customers


-- TO explore all objects in the Database

SELECT *  FROM INFORMATION_SCHEMA.TABLES

-- TO explore all Columns in the Database

SELECT *  FROM INFORMATION_SCHEMA.COLUMNS

-- To find specific columns in a Table using WHERE

SELECT * FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME= 'dim_customers'


-- Explore all Categories, subcategories & products

SELECT DISTINCT category,subcategory,product_name FROM gold.dim_products
ORDER BY 1,2,3
