/*

Data segmentation is grouping the data based on a specific range. To understand the correlation between 2 measures

	[Measure] by [Measure]

	Total no. of products by Sales range

	Total Customers by the age group

*/

-- Segment products into cost ranges & count how many products fall into each segment
with product_segments as 
(select 
product_key,
product_name,
cost,
case when cost < 100 then 'Below 100'
	 when cost between 100 and 500 then '100-500'
	 when cost between 500 and 1000 then '500-100'
	 else 'Above 1000'
end as cost_range
from gold.dim_products)
select 
cost_range,
count(product_key) as total_products
from product_segments
group by cost_range
order by total_products desc


-- Using count of product name instead of key

with product_segments as 
(select 
product_key,
product_name,
cost,
case when cost < 100 then 'Below 100'
	 when cost between 100 and 500 then '100-500'
	 when cost between 500 and 1000 then '500-100'
	 else 'Above 1000'
end as cost_range
from gold.dim_products)
select 
cost_range,
count(product_name) as total_products
from product_segments
group by cost_range
order by total_products desc

/*


Group customers into 3 segments based on their spending behaviour:
	- VIP : Customers with at least 12 months of history amd spending more than 5000
	- Regular : Customers with atleast 12 months of history but spending 5000 or less
	- New : Customers with a lifespan less than 12 months
And find the total no. of customers by each group

*/

with customer_spending as(
select 
c.customer_key,
sum(f.sales_amount) as total_spending,
avg(f.sales_amount) as avg_spend,
max(f.sales_amount) as max_spent,
min(f.sales_amount) as min_spent,
min(f.order_date) as first_order,
max(f.order_date) as last_order,
DATEDIFF(month,min(f.order_date),max(f.order_date)) as lifespan
from gold.fact_sales as f
join gold.dim_customers c
on f.customer_key=c.customer_key
group by c.customer_key)

select customer_segments,
count(customer_key) as total_customers
from
(
select 
customer_key,
total_spending,
avg_spend,
min_spent,
max_spent,
lifespan,
case when lifespan >= 12 and total_spending >5000 then 'vip customers'
	 when lifespan >= 12 and total_spending <=5000 then 'regular customers'
	 else 'new'
end as customer_segments
from customer_spending)t

group by customer_segments
order by total_customers desc