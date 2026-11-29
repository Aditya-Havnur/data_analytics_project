/*
Ranking Analysis is ordering the value of Dimensions by Measure
Like Top N performers | Bottom N Performers

Rank [Dimension] by [Measure]
Example
	Ranking Countries bby total Sale
	Top 5 products By Quantity
	Bottom & Top 3 customers by Total
*/

-- Which 5 products generate the highest revenue

Select top 5
p.product_name,
sum(f.sales_amount) as total_revenue
from gold.fact_sales f 
left join gold.dim_products p
on p.product_key=f.product_key
group by p.product_name
order by total_revenue desc

-- Which 5 products generate the lowest  revenue

Select top 5
p.product_name,
sum(f.sales_amount) as total_revenue
from gold.fact_sales f 
left join gold.dim_products p
on p.product_key=f.product_key
group by p.product_name
order by total_revenue asc

-- Best & worst subcategories

Select top 5
p.subcategory,
sum(f.sales_amount) as total_revenue
from gold.fact_sales f 
left join gold.dim_products p
on p.product_key=f.product_key
group by p.subcategory
order by total_revenue desc

Select top 5
p.subcategory,
sum(f.sales_amount) as total_revenue
from gold.fact_sales f 
left join gold.dim_products p
on p.product_key=f.product_key
group by p.subcategory
order by total_revenue asc

-- Using the row_ number to rank best & worst products

select * from
(
Select 
p.product_name,
sum(f.sales_amount) as total_revenue,
ROW_NUMBER() over(order by sum(f.sales_amount) desc) as rank_products
from gold.fact_sales f 
left join gold.dim_products p
on p.product_key=f.product_key
group by p.product_name
)t
where rank_products<=5

select * from gold.dim_products
select * from gold.fact_sales

-- Using partition by
    SELECT
        p.product_name,
        SUM(f.sales_amount) OVER(
            PARTITION BY p.product_name
        ) AS total_revenue
    FROM gold.fact_sales f
    LEFT JOIN gold.dim_products p
        ON p.product_key = f.product_key

-- Using the parition by instead of group by , but it takes 3 CTEs to perform the same task
WITH product_sales AS
(
    SELECT
        p.product_key,
        p.product_name,
        SUM(f.sales_amount) OVER(
            PARTITION BY p.product_key
        ) AS total_revenue
    FROM gold.fact_sales f
    LEFT JOIN gold.dim_products p
        ON p.product_key = f.product_key
),
unique_products AS
(
    SELECT DISTINCT
        product_key,
        product_name,
        total_revenue
    FROM product_sales
),
ranked_products AS
(
    SELECT *,
        ROW_NUMBER() OVER(
            ORDER BY total_revenue DESC
        ) AS rank_products
    FROM unique_products
)
SELECT *
FROM ranked_products;




-- Find the top 10 customers who have generated the highest revenue And 3 customers with the fewest orders place

Select top 10
c.customer_key,
c.first_name,
c.last_name,
sum(f.sales_amount) as total_revenue
from gold.fact_sales f 
left join gold.dim_customers c
on c.customer_key=f.customer_key
group by
c.customer_key,
c.first_name,
c.last_name
order by total_revenue desc

-- Ranking them
Select * from
(Select
c.customer_key,
c.first_name,
c.last_name,
sum(f.sales_amount) as total_sales,
rank() over (order by sum(f.sales_amount) desc) as ranked_customers
from gold.fact_sales f 
left join gold.dim_customers c
on c.customer_key=f.customer_key
group by
c.customer_key,
c.first_name,
c.last_name
)t
where ranked_customers<=10



-- Lowest 3 customers  with fewest orders placed (using GROUP BY)

Select top 3
c.customer_key,
c.first_name,
c.last_name,
count(distinct order_number) as total_orders
from gold.fact_sales f 
left join gold.dim_customers c
on c.customer_key=f.customer_key
group by
c.customer_key,
c.first_name,
c.last_name
order by total_orders asc

/*
# SQL: GROUP BY vs PARTITION BY vs Window Functions

The most important thing I learned from these concepts is that GROUP BY and PARTITION BY can both group data for calculations, but they behave differently.

Let's break everything down with examples, including when to use them, when they don't work, and why.

## 1. GROUP BY – Combining rows into one row per group

What it does:

`GROUP BY` combines rows that have the same value in a particular column and allows us to perform aggregate calculations on those groups.

For example, suppose we have a sales table:

| customer\_id | sales\_amount |
| ---				| --- |
| 101				| 500 |
| 101				| 300 |
| 102				| 200 |
| 102				| 400 |
| 103				| 600 |

Query:

sql

```sql
SELECT
    customer_id,
    SUM(sales_amount) AS total_sales
FROM sales
GROUP BY customer_id;
```

Output:

| customer\_id | total\_sales |
| ---			| --- |
| 101			| 800 |
| 102			| 600 |
| 103			| 600 |

What happened?

- Customer 101 had two transactions, so SQL combined them and calculated 800.
- Customer 102 had two transactions, so SQL combined them and calculated 600.
- Customer 103 had one transaction, so the total is 600.

Notice that we went from 5 rows to 3 rows.

When to use GROUP BY:

- When you want one row per customer, product, category, country, etc.
- When you want to calculate total revenue, average sales, number of orders, etc. for each group.
- When you want to reduce multiple records into a summarized result.

When it doesn't work and why:

You cannot select a regular column alongside an aggregate without either:

- Including that column in `GROUP BY`, or
- Applying an aggregate function to it.

For example, this is invalid:

sql

```sql

SELECT
    customer_id,
    sales_amount,
    SUM(sales_amount)
FROM sales
GROUP BY customer_id;

```

Why?

Because SQL doesn't know which individual `sales_amount` to display for each customer when multiple transactions exist.

__________________________________________________________________________________________________________________________________

## 2. PARTITION BY – Calculating within groups without removing rows

What it does:

`PARTITION BY` divides rows into groups for window calculations, but unlike `GROUP BY`, it does not collapse the rows.

Let's use the same sales table.

Query:

sql

```sql

SELECT
    customer_id,
    sales_amount,
    SUM(sales_amount) OVER (
        PARTITION BY customer_id
    ) AS total_sales
FROM sales;

```

Output:

 customer_id   sales_amount      total_sales 

| 101           | 500				| 800 |
| 101			| 300				| 800 |
| 102		    | 200				| 600 |
| 102			| 400				| 600 |
| 103			| 600				| 600 |

What happened?

- SQL divided the records by customer ID.
- It calculated the total sales for each customer.
- It displayed the total alongside every original transaction.
- It retained all 5 rows.

Notice that customer 101 appears twice, but their total sales (800) is displayed in both rows.

When to use PARTITION BY:

- When you want to calculate total sales per customer but retain individual transactions.
- When you want to calculate average sales per category while keeping individual product records.
- When you want to compare individual transactions against their customer's average or total.
- When you want to rank records separately within different groups.

When it doesn't work and why:

`PARTITION BY` cannot be used as a direct replacement for `GROUP BY` when you want one summarized row per group.

For example:

sql

```sql

SELECT
    customer_id,
    SUM(sales_amount) OVER (
        PARTITION BY customer_id
    ) AS total_sales
FROM sales;

```

This does NOT return one row per customer. It retains every original transaction.

If you want one row per customer, you would need an additional step, such as `DISTINCT`, or use `GROUP BY`.

__________________________________________________________________________________________________________________________________

## 3. Window Functions – Performing calculations across rows

What they do:

Window functions perform calculations across a set of related rows without collapsing the result into one row per group.

Some common window functions:

| Function | Purpose |
| --- | --- |
| `RANK()` | Assigns a rank, leaving gaps after ties |
| `DENSE_RANK()` | Assigns a rank without gaps |
| `ROW_NUMBER()` | Assigns a unique sequential number |
| `SUM() OVER()` | Calculates a running or group total |
| `AVG() OVER()` | Calculates an average across a window |
| `LAG()` | Accesses a previous row's value |
| `LEAD()` | Accesses a following row's value |

### Understanding RANK()

Suppose you want to rank individual transactions based on their sales amount.

sql

```sql
SELECT
    customer_id,
    sales_amount,
    RANK() OVER (
        ORDER BY sales_amount DESC
    ) AS sales_rank
FROM sales;
```

Output:

| customer_id | sales_amount | sales_rank |

| 103			| 600			| 1 |
| 101			| 500			| 2 |
| 102			| 400			| 3 |
| 101			| 300			| 4 |
| 102			| 200			| 5 |

Notice that we're ranking individual transactions, not customers.

### Understanding PARTITION BY with RANK()

Now suppose you want to rank transactions separately for each customer.

sql

```sql

SELECT
    customer_id,
    sales_amount,
    RANK() OVER (
        PARTITION BY customer_id
        ORDER BY sales_amount DESC
    ) AS sales_rank
FROM sales;

```

Output:

| customer\_id | sales\_amount | sales\_rank |
| --- | --- | --- |
| 101 | 500 | 1 |
| 101 | 300 | 2 |
| 102 | 400 | 1 |
| 102 | 200 | 2 |
| 103 | 600 | 1 |

What happened?

- Customer 101's transactions are ranked separately.
- Customer 102's transactions are ranked separately.
- Customer 103's transactions are ranked separately.

The ranking restarts for every customer.

### When do window functions not work?

There are a few important limitations to understand.

1. You cannot use window functions directly in WHERE in SQL Server.

For example:

sql

```sql
SELECT
    customer_id,
    sales_amount,
    RANK() OVER (
        ORDER BY sales_amount DESC
    ) AS sales_rank
FROM sales
WHERE sales_rank <= 10;
```

This gives an error because `WHERE` is logically evaluated before the SELECT list, where the window function is calculated.

Solution: Use a CTE or subquery.

sql

```sql

WITH ranked_sales AS
(
    SELECT
        customer_id,
        sales_amount,
        RANK() OVER (
            ORDER BY sales_amount DESC
        ) AS sales_rank
    FROM sales
)
SELECT *
FROM ranked_sales
WHERE sales_rank <= 10;

```

2. PARTITION BY does not automatically aggregate or remove duplicate rows.

This is the confusion we discussed earlier.

For example:

sql

```sql
RANK() OVER (
    PARTITION BY customer_id
    ORDER BY sales_amount DESC
)
```

This ranks transactions within each customer. It does not calculate total customer revenue.

For total customer revenue, you first need a windowed SUM:

sql

```sql
SUM(sales_amount) OVER (
    PARTITION BY customer_id
)
```

## 4. The important distinction: GROUP BY vs PARTITION BY

Let's put them side by side.

| Feature | GROUP BY | PARTITION BY |
| --- | --- | --- |
| Combines rows? | Yes | No |
| Reduces row count? | Usually yes | No |
| Calculates aggregates? | Yes | Yes, with window aggregates |
| Retains individual records? | No, not in the grouped result | Yes |
| Can be used with RANK()? | Yes, in a query that ranks the grouped result | Yes, inside the window definition |

## 5. Your actual example: Top 10 customers by revenue

Let's look at the two approaches we discussed.

Approach A: Using GROUP BY

sql

```sql
WITH customer_sales AS
(
    SELECT
        customer_id,
        SUM(sales_amount) AS total_sales
    FROM sales
    GROUP BY customer_id
)
SELECT *,
    RANK() OVER (
        ORDER BY total_sales DESC
    ) AS customer_rank
FROM customer_sales;
```

Here:

1. GROUP BY calculates total sales per customer.
2. RANK ranks customers against each other.
3. Every customer appears once.

Approach B: Using PARTITION BY

sql

```sql
WITH customer_sales AS
(
    SELECT
        customer_id,
        SUM(sales_amount) OVER (
            PARTITION BY customer_id
        ) AS total_sales
    FROM sales
),
ranked_customers AS
(
    SELECT *,
        RANK() OVER (
            ORDER BY total_sales DESC
        ) AS customer_rank
    FROM customer_sales
)
SELECT DISTINCT *
FROM ranked_customers
WHERE customer_rank <= 10;
```

Here:

1. PARTITION BY calculates total sales per customer.
2. Original transaction rows are retained.
3. RANK ranks all customers' totals against each other.
4. DISTINCT removes duplicate customer records.

Both approaches can produce the same customer-level result, but the GROUP BY approach is simpler for this particular task.

## 6. Quick revision sheet

## Remember these 6 rules

1. GROUP BY = Summarisation
   Multiple rows become one row per group.
2. PARTITION BY = Separation
   Divides rows into groups for calculations while retaining original rows.
3. ORDER BY inside OVER() = Sorting
   Determines the order used by ranking and other order-sensitive window functions.
4. RANK() = Ranking
   Assigns ranks to rows based on the specified ordering.
5. PARTITION BY inside RANK() = Restarting ranks
   Each partition gets its own ranking sequence.
6. CTE / Subquery = Filtering window results
   Use these when you need to filter by a calculated window-function result in SQL Server.

## 7. Test yourself

These questions will help you check whether you've understood the concepts.

SQL knowledge check

0/5 answered

1. You want one row per product with its total revenue. What would you use?

GROUP BY

PARTITION BY

RANK()

2. You want to display every transaction along with the customer's total revenue. What would you use?

GROUP BY

SUM() OVER (PARTITION BY customer\_id)

RANK()

3. You want to rank all customers based on their total revenue. Should you partition RANK() by customer\_id?

Yes

No

4. You want to find the top 3 products within each category. What would you use?

RANK() OVER (ORDER BY revenue DESC)

RANK() OVER (PARTITION BY category ORDER BY revenue DESC)

GROUP BY category only

5. Why can't you directly filter RANK() using WHERE in SQL Server?

RANK() cannot be filtered

WHERE is evaluated before the window function in the SELECT list

RANK() only works with GROUP BY

 Check my answers

My final advice: Don't memorise GROUP BY and PARTITION BY as two ways of doing the same thing. Remember their output:

- GROUP BY changes the number of rows.
- PARTITION BY preserves the number of rows.
- Window functions perform calculations across those rows.

Once you understand what happens to the rows, choosing the correct SQL technique becomes much easier.
*/