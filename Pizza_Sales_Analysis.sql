-- ============================================
--           PIZZA SALES SQL PROJECT
-- ============================================

CREATE DATABASE pizzahut;

USE pizzahut;


-- ============================================
--               BASIC LEVEL
-- ============================================


-- Q1. Retrieve the total number of orders placed.

SELECT 
    COUNT(order_id) AS total_orders
FROM orders;


-- Q2. Calculate the total revenue generated from pizza sales.

SELECT 
    ROUND(SUM(order_details.quantity * pizzas.price), 2) 
    AS total_revenue
FROM order_details
JOIN pizzas
    ON pizzas.pizza_id = order_details.pizza_id;


-- Q3. Identify the highest-priced pizza.

SELECT 
    pizza_types.name,
    pizzas.price
FROM pizza_types
JOIN pizzas
    ON pizza_types.pizza_type_id = pizzas.pizza_type_id
ORDER BY pizzas.price DESC
LIMIT 1;


-- Q4. Identify the most common pizza size ordered.

SELECT 
    pizzas.size,
    COUNT(order_details.order_details_id) AS order_count
FROM pizzas
JOIN order_details
    ON pizzas.pizza_id = order_details.pizza_id
GROUP BY pizzas.size
ORDER BY order_count DESC
LIMIT 1;


-- Q5. List the top 5 most ordered pizza types 
-- along with their quantities.

SELECT 
    pizza_types.name,
    SUM(order_details.quantity) AS total_quantity
FROM pizza_types
JOIN pizzas
    ON pizza_types.pizza_type_id = pizzas.pizza_type_id
JOIN order_details
    ON order_details.pizza_id = pizzas.pizza_id
GROUP BY pizza_types.name
ORDER BY total_quantity DESC
LIMIT 5;


-- ============================================
--            INTERMEDIATE LEVEL
-- ============================================


-- Q6. Join the necessary tables to find the 
-- total quantity of each pizza category ordered.

SELECT 
    pizza_types.category,
    SUM(order_details.quantity) AS total_quantity
FROM pizza_types
JOIN pizzas
    ON pizza_types.pizza_type_id = pizzas.pizza_type_id
JOIN order_details
    ON pizzas.pizza_id = order_details.pizza_id
GROUP BY pizza_types.category
ORDER BY total_quantity DESC;


-- Q7. Determine the distribution of orders 
-- by hour of the day.

SELECT 
    HOUR(order_time) AS order_hour,
    COUNT(order_id) AS order_count
FROM orders
GROUP BY HOUR(order_time)
ORDER BY order_hour;


-- Q8. Join relevant tables to find the 
-- category-wise distribution of pizzas.

SELECT 
    category,
    COUNT(name) AS pizza_count
FROM pizza_types
GROUP BY category;


-- Q9. Group the orders by date and calculate 
-- the average number of pizzas ordered per day.

SELECT 
    ROUND(AVG(quantity), 2) AS avg_pizzas_per_day
FROM (
    SELECT 
        orders.order_date,
        SUM(order_details.quantity) AS quantity
    FROM orders
    JOIN order_details
        ON orders.order_id = order_details.order_id
    GROUP BY orders.order_date
) AS order_quantity;


-- Q10. Determine the top 3 most ordered 
-- pizza types based on their revenue.

SELECT 
    pizza_types.name,
    ROUND(SUM(order_details.quantity * pizzas.price), 2) 
    AS revenue
FROM pizza_types
JOIN pizzas
    ON pizza_types.pizza_type_id = pizzas.pizza_type_id
JOIN order_details
    ON pizzas.pizza_id = order_details.pizza_id
GROUP BY pizza_types.name
ORDER BY revenue DESC
LIMIT 3;


-- ============================================
--              ADVANCED LEVEL
-- ============================================


-- Q11. Calculate the percentage contribution 
-- of each pizza type to total revenue.

SELECT 
    pizza_types.name,
    ROUND(
        SUM(order_details.quantity * pizzas.price) /
        (SELECT 
            SUM(order_details.quantity * pizzas.price)
         FROM order_details
         JOIN pizzas
            ON pizzas.pizza_id = order_details.pizza_id)
        * 100, 2
    ) AS revenue_percentage
FROM pizza_types
JOIN pizzas
    ON pizza_types.pizza_type_id = pizzas.pizza_type_id
JOIN order_details
    ON pizzas.pizza_id = order_details.pizza_id
GROUP BY pizza_types.name
ORDER BY revenue_percentage DESC;


-- Q12. Analyze the cumulative revenue 
-- generated over time.

SELECT 
    order_date,
    SUM(revenue) OVER(ORDER BY order_date) 
    AS cumulative_revenue
FROM (
    SELECT 
        orders.order_date,
        SUM(order_details.quantity * pizzas.price) AS revenue
    FROM order_details
    JOIN pizzas
        ON order_details.pizza_id = pizzas.pizza_id
    JOIN orders
        ON order_details.order_id = orders.order_id
    GROUP BY orders.order_date
) AS daily_revenue;


-- Q13. Determine the top 3 most ordered 
-- pizza types based on revenue for each 
-- pizza category.

SELECT 
    category,
    name,
    revenue
FROM (
    SELECT 
        pizza_types.category,
        pizza_types.name,
        ROUND(SUM(order_details.quantity * pizzas.price), 2) 
        AS revenue,
        RANK() OVER(
            PARTITION BY pizza_types.category
            ORDER BY SUM(
                order_details.quantity * pizzas.price
            ) DESC
        ) AS ranking
    FROM pizza_types
    JOIN pizzas
        ON pizza_types.pizza_type_id = pizzas.pizza_type_id
    JOIN order_details
        ON pizzas.pizza_id = order_details.pizza_id
    GROUP BY pizza_types.category, pizza_types.name
) AS ranked_pizzas
WHERE ranking <= 3
ORDER BY category, ranking;


-- ============================================
--               END OF PROJECT
-- ============================================