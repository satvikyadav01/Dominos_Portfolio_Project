1.--order volume analysis queries

-- What is the total number of unique orders plaaced so far?
-- How has this order volume changed for month over month and yaer over year?
-- Can we identify peak and off peak ordering days.
-- How do order volumes vary by day of the week (eg: weekends or weekdays)
-- What is the average number of order per customer?
-- Who are the top repeating customer driving the order volume
-- Suggest expected order growth ternds based on historical dates?

Analyst Tasks:-
--1. Count the total number of unique orders(COUNT(DISTINCT order_id)).
--2. Break down order by month and year(GROUP BY EXTRACT(MONTH/ ORDER from order_details)).
--3. Find day-wise order distribution (TO_CHAR(order_date,'day')).
--4. Compute average order per year(COUNT(order_id)/(COUNT(DISTINCT custId)).
--5. Identify repeat customer and their order frequency(HAVING COUNT(order_id)>1).
--6. Use window function to calculate growth month over month %(lag(order_count)over...).
--7. Build a trend projection using cumulative count or forcasting methods.

1.1 select count(distinct order_id ) from orders;

1.2 --STEP 1.Determining monthly order count
    select * from orders;              -- this 5 lines of code returns monthly orders
    select date_trunc('month', order_date) as month,
	count(order_id) as order_count
	from orders
	group by date_trunc('month', order_date);


--STEP 2.Month on Month Data
with monthly_orders as(
    select date_trunc('month', order_date) as month,
	count(order_id) as order_count
	from orders
	group by date_trunc('month', order_date)
)

select month,
    order_count,
    lag(order_count) over(order by month) as prev_month,
    ROUND(100.0*(order_count-lag(order_count) over(order by month))/nullif(lag(order_count)over(order by month),0),2) mom_growth_pct
	from monthly_orders
order by month;

1.3 -- STEP 1 (order by day of week)
select 
  TO_CHAR(order_date,'day') as weekday,
  count(distinct order_id) as total_orders
from orders
group by TO_CHAR(order_date,'day')
order by total_orders;

1.4 --(how do order vary from day of the week)


1.5 -- 
    select count(*)from orders;
	
    select 
	ROUND(count(distinct order_id)*1.0/
	count(distinct custId,2)) as avg_orders_per_customer
	from orders;

1.6 --

     select
	 custId,
	 count(distinct order_id) as order_count
	 from orders
	 group by custId
	 order by order_count desc;

    
1.7 -- CUMULATIVE ORDER TRENDS

   select
   order_date, 
   count(order_id) as daily_orders,
   sum(count(order_id)) over(order by order_date) as cumulative_orders
   from orders
group by order_date
order by order_date;

2.  Total revenue from Pizza Sales

   Stakeholder (Finance taem)
-- Can you calculate total revenue generated from pizza sales,
-- considering price * quantity from each order

Analyst Task: --Join oredr_details with pizza and sum(price * quantity)

select * from order_details;
select * from pizzas;
select sum(od.quantity * p.price) as total_revenue
from order_details od
JOIN pizzas p on od.pizza_id=p.pizza_id;

3.-- Highest priced pizza

Sakeholder(Menu Manager):-- find the highest priced pizza in the menu and 
                         -- confirm its category and size.

select
pt.name,p.size,concat('$', p.price)
from pizzas p
join pizza_types pt on p.pizza_type_id = pt.pizza_type_id
order by p.price desc

4. -- Most common pizza size and orders
select p.size ,count(*) as total_orders
from
order_details od
join pizzas p on od.pizza_id=p.pizza_Id
join pizza_types pt on p.pizza_type_id = pt.pizza_type_id
group by p.size
order by total_orders desc limit 1;

5. -- Top 5 most ordered pizza types

select
p.pizza_id,
sum(od.quantity) as ttal_qty 
from
order_details od
join pizzas p on od.pizza_id = p.pizza_id
join pizza_types pt on pt.pizza_type_id = p.pizza_type_id
group by p.pizza_id
order by total_qty desc
limit 5;

6. -- Total quantity by pizza category

SELECT 
pt.category, 
SUM(od.quantity) AS total_qty
FROM order_details od
JOIN pizzas p ON od.pizza_id = p.pizza_id
JOIN pizza_types pt ON p.pizza_type_id = pt.pizza_type_id
GROUP BY pt.category
ORDER BY total_qty DESC;

7. -- Orders by hour of the day


SELECT 
to_char(order_time::time, 'HH24:00') AS order_hour,
COUNT(*) / COUNT(DISTINCT order_date) AS avg_orders_per_hour
FROM orders
GROUP BY order_hour
ORDER BY order_hour;

8. -- Average Pizzas ordered per day
SELECT 
    ROUND(AVG(daily_total), 0) AS avg_pizzas,
    ROUND(STDDEV(daily_total), 0) AS daily_variance
FROM (
    SELECT o.order_date, SUM(od.quantity) AS daily_total
    FROM orders o
    JOIN order_details od ON o.order_id = od.order_id
    GROUP BY o.order_date
) t;

9. -- Top 3 pizzas by revenue

WITH pizza_revenue AS (
    SELECT 
        pt.name,
        SUM(od.quantity * p.price) AS revenue,
        RANK() OVER(ORDER BY SUM(od.quantity * p.price) DESC) AS rank
    FROM 
        order_details od
    JOIN pizzas p ON od.pizza_id = p.pizza_id
    JOIN pizza_types pt ON p.pizza_type_id = pt.pizza_type_id
    GROUP BY pt.name
)
SELECT 
    name, 
    revenue
FROM 
    pizza_revenue
WHERE 
    rank <= 3;

10. --  Revenue contribution per pizza

SELECT 
    pt.name,
    SUM(od.quantity * p.price) AS revenue,
    ROUND(
        100.0 * SUM(od.quantity * p.price) / 
        SUM(SUM(od.quantity * p.price)) OVER(), 
    2) AS pct_contribution
FROM 
    order_details od
JOIN pizzas p ON od.pizza_id = p.pizza_id
JOIN pizza_types pt ON p.pizza_type_id = pt.pizza_type_id
GROUP BY 
    pt.name
ORDER BY 
    pct_contribution DESC;

11. -- cumulative revenue over time


WITH daily_sales AS (
    SELECT 
        o.order_date,
        SUM(od.quantity * p.price) AS daily_revenue
    FROM 
        orders o
    JOIN order_details od ON o.order_id = od.order_id
    JOIN pizzas p ON od.pizza_id = p.pizza_id
    GROUP BY o.order_date
)
SELECT 
    order_date,
    daily_revenue,
    SUM(daily_revenue) OVER(ORDER BY order_date) AS cumulative_revenue
FROM 
    daily_sales
ORDER BY 
    order_date;

12. --Top 3 pizza by category(revenue-based)

WITH cat_rank AS (
    SELECT 
        pt.category, 
        pt.name,
        SUM(od.quantity * p.price) AS revenue,
        RANK() OVER(PARTITION BY pt.category ORDER BY SUM(od.quantity * p.price) DESC) AS rnk
    FROM order_details od
    JOIN pizzas p ON od.pizza_id = p.pizza_id
    JOIN pizza_types pt ON p.pizza_type_id = pt.pizza_type_id
    GROUP BY pt.category, pt.name
)
SELECT 
    category, 
    name, 
    revenue
FROM cat_rank
WHERE rnk <= 3
ORDER BY category, revenue DESC; 

13 -- Top 10 customers by spending

SELECT
    c.custId,
    c.first_name || ' ' || c.last_name AS name,
    SUM(od.quantity * p.price) AS total_spent
FROM
    customers c
JOIN orders o ON c.custId = o.custId -- Changed 'order' to 'o'
JOIN order_details od ON o.order_id = od.order_id
JOIN pizzas p ON od.pizza_id = p.pizza_id
GROUP BY 
    c.custId, name
ORDER BY 
    total_spent DESC -- Added to get the actual "top" spenders
LIMIT 10;

14. -- Average order by size

SELECT 
    ROUND(AVG(order_size), 0) AS avg_pizzas_per_order
FROM (
    SELECT 
        od.order_id, 
        SUM(od.quantity) AS order_size
    FROM 
        order_details od
    GROUP BY 
        od.order_id
) AS t;

15. -- Seasonal trends.

SELECT 
    EXTRACT(month from order_date) AS month,
    COUNT(order_id) AS total_orders
FROM 
    orders
GROUP BY 
    extract(month from order_date)
ORDER BY 
    month

16. -- Revenue by pizza size

WITH CUST_SPEND AS (
    SELECT 
        C.CUSTID,
        SUM(OD.QUANTITY * P.PRICE) AS TOTAL_SPENT
    FROM CUSTOMERS C
    JOIN ORDERS O ON C.CUSTID = O.CUSTID
    JOIN ORDER_DETAILS OD ON O.ORDER_ID = OD.ORDER_ID
    JOIN PIZZAS P ON OD.PIZZA_ID = P.PIZZA_ID
    GROUP BY C.CUSTID
)
SELECT 
    CASE 
        WHEN TOTAL_SPENT > 1000 THEN 'High Value' 
        ELSE 'Regular' 
    END AS SEGMENT,
    COUNT(*) AS CUSTOMER_COUNT,
    ROUND(AVG(TOTAL_SPENT), 2) AS AVG_SEGMENT_SPEND
FROM CUST_SPEND
GROUP BY SEGMENT;

17. --Repeat customer rates

WITH cust_orders AS (
    SELECT custId, COUNT(DISTINCT order_id) AS order_count
    FROM orders
    GROUP BY custId
)
SELECT 
    ROUND(
        100.0 * SUM(CASE WHEN order_count > 1 THEN 1 ELSE 0 END) / COUNT(*), 
        2
    ) AS repeat_rate
FROM cust_orders;





