/*

Cumulative Analysis is aggregating the data progressively over time

[Cumulative Measure] by [Date Dimension
Example 
	Running Total Over a Year
	Moving avg of sales by Month

*/

-- Calculate total sales each month & running total of sales over time

select 
order_date,
total_sales,
-- window function
sum(total_sales) over( order by order_date) as running_total
From
(
Select 
datetrunc(month,order_date) as order_date,
sum(sales_amount) as total_sales
from gold.fact_sales
where order_date is not null
group by datetrunc(month,order_date)
)t








/*
### **The 3 Variants of SUM() in SQL**

| Syntax                           | What it does                                                |
| -------------------------------- | ----------------------------------------------------------- |
| `SUM(sales)`                     | Calculates the grand total. Returns one row.                |
| `SUM(sales) OVER()`              | Calculates the grand total and repeats it across every row. |
| `SUM(sales) OVER(ORDER BY date)` | Calculates a running total, accumulating row by row.        |

**Remember:**

1. `SUM()` → Give me the total.
2. `SUM() OVER()` → Give me the total without collapsing my rows.
3. `SUM() OVER(ORDER BY date)` → Give me the cumulative total.

**Bonus:**

`PARTITION BY YEAR(date)` → Divide data by year and reset the running total for each year.

That's the concept!
*/


-- Running total sales over year

-- partitioning using datetrunc function
select 
order_date,
total_sales,
-- window function
sum(total_sales) over(partition by datetrunc(year,order_date) order by order_date) as running_total
From
(
Select 
datetrunc(month,order_date) as order_date,
sum(sales_amount) as total_sales
from gold.fact_sales
where order_date is not null
group by datetrunc(month,order_date)
)t

-- partitioning using year function
select 
order_date,
total_sales,
-- window function
sum(total_sales) over(partition by year(order_date) order by order_date) as running_total
From
(
Select 
datetrunc(month,order_date) as order_date,
sum(sales_amount) as total_sales
from gold.fact_sales
where order_date is not null
group by datetrunc(month,order_date)
)t


select 
order_date,
total_sales,
sum(total_sales) over (order by datetrunc(year,order_date)) as running_total
from
(
select 
datetrunc(year,order_date) as order_date,
sum(sales_amount) as total_sales
from gold.fact_sales
where order_date is not null
group by datetrunc(year,order_date)
)t

--calculating moving average 

select 
order_date,
total_sales,
sum(total_sales) over (order by datetrunc(year,order_date)) as running_total,
AVG(avg_price) over( order by datetrunc(year,order_date)) as moving_average
from
(
select 
datetrunc(year,order_date) as order_date,
sum(sales_amount) as total_sales,
AVG(price) as avg_price
from gold.fact_sales
where order_date is not null
group by datetrunc(year,order_date)
)t