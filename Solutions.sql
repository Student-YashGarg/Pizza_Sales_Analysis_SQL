select * from pizzas;

/* 1. Retrieve the total number of orders placed.*/
select count(*) as Total_order_placed 
from orders;

/* 2.Calculate the total revenue generated from pizza sales.*/
-- Revenue = Quentity * price
select round( sum(( o.quantity * p.price ) ) ,2 ) as  Revenue 
from order_details o 
join pizzas p 
on o.pizza_id=p.pizza_id;

/* 3.Identify the highest-priced pizza. */
select pt.name  , p.price
from pizza_types pt 
join pizzas p 
on  pt.pizza_type_id = p.pizza_type_id
order by p.price desc 
limit 1;

/* 4. Identify the most common pizza size ordered. */
select p.size ,count(*) as Orders_count
from pizzas p 
join order_details od on p.pizza_id = od.pizza_id
group by p.size 
order by count(*) desc 
limit 1;


/* 5.List the top 5 most ordered pizza types along with their quantities.*/

select pt.name, sum(od.quantity)  as total_quantity
from pizza_types pt
join  pizzas p 
on p.pizza_type_id = pt.pizza_type_id
join order_details od 
on od.pizza_id=p.pizza_id
group by pt.name
order by  total_quantity desc 
limit 5 ;

/* 6. Join the necessary tables to find the total quantity of each pizza category ordered. */
select pt.category ,sum(od.quantity) as total_quantity
from pizza_types pt
join pizzas p 
on p.pizza_type_id=pt.pizza_type_id
join order_details od 
on od.pizza_id=p.pizza_id
group by pt.category 
order by total_quantity desc ;

/* 7.Determine the distribution of orders by hour of the day. */

select hour(order_time) hour ,count(*)  order_count 
from orders
group by hour
order by order_count desc;

/* 8.Join relevant tables to find the category-wise distribution of pizzas.*/
select pt.category ,count(*) 
from pizza_types pt
group by pt.category
order by count(*) desc ;

/* 9. Group the orders by date and calculate the average number of pizzas ordered per day. */
-- first find total pizza per day 
with a as (
	select o.order_date , sum(od.quantity) as daily_total 
    from orders o 
    join order_details od 
    on o.order_id = od.order_id
    group by o.order_date 
    )
 -- now find AVG of daily_total
 select  round(avg(daily_total) ,0) as avg_order_per_day from a  ; 
 
 /* 10. Determine the top 3 most ordered pizza types based on revenue. */
 select pt.name , sum((od.quantity * p.price)) as Revenue
 from pizza_types pt 
 join pizzas p on p.pizza_type_id=pt.pizza_type_id
 join order_details od on p.pizza_id = od.pizza_id
 group by pt.name 
 order by revenue desc
 limit 3;
 
 /* 11. Calculate the percentage contribution of each pizza type to total revenue. */

SELECT 
    pt.name,
    SUM(od.quantity * p.price) AS revenue,
    ROUND(
        SUM(od.quantity * p.price) * 100.0 /
        SUM(SUM(od.quantity * p.price)) OVER (), 
    2) AS percentage
FROM pizza_types pt 
JOIN pizzas p 
    ON p.pizza_type_id = pt.pizza_type_id
JOIN order_details od 
    ON p.pizza_id = od.pizza_id
GROUP BY pt.name;

-- We use OVER() here to get the total revenue across all pizzas in the same query 
-- so we can calculate each pizza’s percentage without losing row-level data.

/* 12. Analyze the cumulative revenue generated over time. */

-- Cumulative revenue is the progressive sum of revenue where each value includes all previous revenues.


-- First Revenue per day

select date,revenue ,
	   sum(revenue) over(order by date) as cumsum_revenue
from  
(select 
	o.order_date as date , 
	sum( od.quantity * p.price) as Revenue
from orders o 
join order_details od on od.order_id=o.order_id
join pizzas p on p.pizza_id=od.pizza_id
group by o.order_date) as sales;

-- “With ORDER BY, SQL iterates row by row and computes the sum of all previous rows plus the current row.” ✅

/* 13.Determine the top 3 most ordered pizza types based on revenue for each pizza category. */

SELECT *
FROM (
    SELECT 
        pt.name,
        pt.category,
        SUM(od.quantity * p.price) AS revenue,
        RANK() OVER (
            PARTITION BY pt.category 
            ORDER BY SUM(od.quantity * p.price) DESC
        ) AS rnk
    FROM pizza_types pt 
    JOIN pizzas p ON p.pizza_type_id = pt.pizza_type_id
    JOIN order_details od ON p.pizza_id = od.pizza_id
    GROUP BY pt.name, pt.category
) t
WHERE rnk <= 3;



    
    






	 
    


