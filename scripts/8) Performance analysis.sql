/* Performance Analysis - Is comparing the current value to a target value
	[Current Measure] - [Target Measure]
	Current Year Sales - Previous Year Sales (YoY Analysis)

*/

-- Analyze the yearly performance of produts by comparing each product's sales to both its average sales
-- performance and the previous year's sales

With yearly_product_sales as(
select
year(f.order_date) as order_year,
p.product_name,
sum(f.sales_amount) as current_sales
from gold.fact_sales as f
left join gold.dim_products p
on f.product_key=p.product_key
where order_date is not null
group by 
year(f.order_date),
p.product_name
)																	--1) Grouped Sum average
select 
 order_year,
 product_name,
 current_sales,
 avg(current_sales) over(partition by  product_name) as avg_sales,  -- 2) Avg partitioned
 current_sales- avg(current_sales) over(partition by  product_name)  as diff_avg,
 Case when current_sales- avg(current_sales) over(partition by  product_name)< 0 then 'above avg'
	  when current_sales- avg(current_sales) over(partition by  product_name)> 0 then 'below avg'
	  else 'avg'
end as avg_change,
lag(current_sales) over(partition by product_name order by order_year) as py,   --3) Lag function
case when current_sales - lag(current_sales) over(partition by product_name order by order_year) > 0 then 'Increase'
	 when current_sales - lag(current_sales) over(partition by product_name order by order_year) < 0 then 'Decrease'
	 else 'No change'
end as 'YoY changes'
 from yearly_product_sales
 order by product_name, order_year


 /*

1) Grouped sum average = First all the product names are categorised and the summed aggregation is done

2) Avg partitioned = Since we want average values for each year for the SAME product , we partition by the same product
					 The logic is Partition only by the value you want to be partioned by ,
					 since there are same type of products sold each year, we partition it by product name

3) Lag function = To get previous year values again within the same window, PARTITION it by product but WHICH previous
				  value should be acquired, for that we have to sort the data & ORDER Them by Order-date

 */