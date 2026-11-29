/*

Part-to-whole analyis is how an individual part is performing compared to the Overall
to understand which category has the greatest impact on business

[Measure]/[Total Measure] * 100/ [Dimension]

(Sales/Total Sales) * 100 by Category

(Quantity/ Total Quantity) * 100 by Country

*/

-- Which categories contribute the most to overall sales?
with category_sales as(
select  
category,
sum(sales_amount) as total_sales
from gold.fact_sales f 
left join gold.dim_products p
on f.product_key=p.product_key
group by p.category)

select 
category,
total_sales,
sum(total_sales) over() as overall_sales,
concat(round((cast(total_sales as float)/sum(total_sales) over())*100,2),'%')as percentage_of_total
--cast(total_sales as float)/sum(total_sales)*100 as percentage_of_total
from category_sales






/*


The reason you **cannot simply use&#x20;**`SUM(total_sales)`**&#x20;is that it aggregates rows, whereas you want to preserve individual category rows while calculating the overall total.**

Imagine your CTE produces:

| Category    | Total sales |
| ----------- | ----------- |
| Bikes       | 10,000      |
| Clothing    | 3,000       |
| Accessories | 2,000       |

**If you use&#x20;**`SUM(total_sales)`

```
SUM(total_sales)
```

- SQL aggregates the values into one total: 15,000.
- It collapses the rows (unless you GROUP BY).
- You cannot directly display each category alongside that aggregate without grouping.

**If you use&#x20;**`SUM(total_sales) OVER()`

```
SUM(total_sales) OVER()
```

- SQL calculates the same grand total: 15,000.
- But preserves all three category rows.
- You can divide each category's sales by 15,000.

**What you should remember:**

- `SUM()` → Calculate the total.
- `SUM() OVER()` → Calculate the total without collapsing individual rows.

You need the second because you're calculating each category's percentage contribution while retaining every category in your result.

*/