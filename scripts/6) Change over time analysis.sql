/*

Change-over-time Trend Analysis tells how a measure evolves over time.
Helps track trends and identify seasonality in the data

Example [Measure] by [Date Dimension]

	Total Sales By Year
	Average Cost By Month

*/

-- Analyze the sales performance over time

select * from gold.fact_sales

select
YEAR(order_date) as order_year,
SUM(sales_amount) as total_sales,
RANK() over( order by sum(sales_amount) desc) as ranked
from gold.fact_sales
where order_date is not null
group by YEAR(order_date)
order by ranked desc

-- Counting customers(Distinct) for each year

select
YEAR(order_date) as order_year,
SUM(sales_amount) as total_sales,
COUNT(distinct(customer_key)) as total_customers,
COUNT(customer_key) as repeated_customers
from gold.fact_sales
where order_date is not null
group by YEAR(order_date)
order by YEAR(order_date)

-- Including total quantity

select
YEAR(order_date) as order_year,
SUM(sales_amount) as total_sales,
COUNT(distinct(customer_key)) as total_customers,
COUNT(customer_key) as repeated_customers,
SUM(quantity) as total_quantity
from gold.fact_sales
where order_date is not null
group by YEAR(order_date)
order by YEAR(order_date)

-- Checking Month & Year  wise

select
YEAR(order_date) as order_year,
Month(order_date) as order_month,
SUM(sales_amount) as total_sales,
COUNT(distinct(customer_key)) as total_customers,
COUNT(customer_key) as repeated_customers,
SUM(quantity) as total_quantity
from gold.fact_sales
where order_date is not null
group by YEAR(order_date) ,Month(order_date)
order by YEAR(order_date) ,Month(order_date)

-- Datetrunc sets the date to the starting point of the argument,
-- Example datetrunc(Month,25-11-26) --> 25-11-01
--  datetrunc(Year,25-11-26) --> 25-01-26

select
Datetrunc(month,order_date) as order_date,
SUM(sales_amount) as total_sales,
COUNT(distinct(customer_key)) as total_customers,
COUNT(customer_key) as repeated_customers,
SUM(quantity) as total_quantity
from gold.fact_sales
where order_date is not null
group by Datetrunc(month,order_date)
order by Datetrunc(month,order_date)

-- Formatting by month NAME instead of figures

select
FORMAT(order_date,'yyyy-MMM') as order_date,
SUM(sales_amount) as total_sales,
COUNT(distinct(customer_key)) as total_customers,
COUNT(customer_key) as repeated_customers,
SUM(quantity) as total_quantity
from gold.fact_sales
where order_date is not null
group by FORMAT(order_date,'yyyy-MMM')
order by FORMAT(order_date,'yyyy-MMM')

