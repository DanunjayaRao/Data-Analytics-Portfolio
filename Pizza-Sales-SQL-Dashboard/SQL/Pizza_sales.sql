create database pizza;
use pizza;
drop database pizza;
CREATE TABLE orders (
  order_id INTEGER PRIMARY KEY,
  order_date DATE,
  order_time TIME
);

CREATE TABLE pizzas (
   pizza_id VARCHAR(50) PRIMARY KEY,
   pizza_type_id VARCHAR(50),
   size VARCHAR(10),
   price DECIMAL(6,2)
);

CREATE TABLE pizza_types (
    pizza_type_id VARCHAR(50) PRIMARY KEY,
    name VARCHAR(100),
    category VARCHAR(50),
    ingredients TEXT
);


CREATE TABLE order_details (
    order_details_id INT PRIMARY KEY,
    order_id INT,
    pizza_id VARCHAR(50),
    quantity INT,
    FOREIGN KEY (order_id) REFERENCES orders(order_id),
    FOREIGN KEY (pizza_id) REFERENCES pizzas(pizza_id)
);


SELECT * FROM orders LIMIT 5;
select count(*) from orders

SELECT * FROM order_details LIMIT 5;
describe order_details;

SELECT * FROM pizza_types LIMIT 5;
select count(*) from pizza_types
ALTER TABLE pizza_types
DROP COLUMN ingredients;
DESCRIBE pizza_types;
describe pizzas;

-- counts
SELECT 'orders', COUNT(*) FROM orders
UNION ALL
SELECT 'pizzas', COUNT(*) FROM pizzas
UNION ALL
SELECT 'pizza_types', COUNT(*) FROM pizza_types
UNION ALL
SELECT 'order_details', COUNT(*) FROM order_details;

SELECT ROUND(SUM(od.quantity * p.price),2) AS total_revenue
FROM order_details od JOIN pizzas p ON od.pizza_id = p.pizza_id;

-- Average order value (AOV)
WITH ord_rev AS (
  SELECT o.order_id, SUM(od.quantity * p.price) AS rev
  FROM orders o
  JOIN order_details od ON o.order_id = od.order_id
  JOIN pizzas p ON od.pizza_id = p.pizza_id
  GROUP BY o.order_id
)
SELECT ROUND(AVG(rev),2) AS aov FROM ord_rev;

-- Daily sales trend
SELECT order_date,
       ROUND(SUM(od.quantity * p.price),2) AS revenue
FROM orders o
JOIN order_details od ON o.order_id = od.order_id
JOIN pizzas p ON od.pizza_id = p.pizza_id
GROUP BY order_date
ORDER BY order_date;

-- Category revenue
SELECT category,
       ROUND(SUM(od.quantity * p.price),2) AS revenue
FROM order_details od
JOIN pizzas p ON od.pizza_id = p.pizza_id
JOIN pizza_types pt ON p.pizza_type_id = pt.pizza_type_id
GROUP BY category
ORDER BY revenue DESC;

-- Hourly order count 
SELECT HOUR(o.order_time) AS hour,
       COUNT(DISTINCT o.order_id) AS orders
FROM orders o
GROUP BY hour
ORDER BY hour;

-- Top 10 pizzas by revenue
SELECT 
    pt.name AS pizza_name,
    SUM(od.quantity) AS total_quantity,
    ROUND(AVG(p.price), 2) AS avg_price,
    ROUND(SUM(od.quantity * p.price), 2) AS revenue
FROM order_details od
JOIN pizzas p 
    ON od.pizza_id = p.pizza_id
JOIN pizza_types pt 
    ON p.pizza_type_id = pt.pizza_type_id
GROUP BY pt.name
ORDER BY revenue DESC
LIMIT 10;

-- Top 10 pizzas by revenue (break it down by pizza size)
SELECT 
    pt.name AS pizza_name,
    p.size AS size,
    SUM(od.quantity) AS total_quantity,
    ROUND(AVG(p.price), 2) AS price,
    ROUND(SUM(od.quantity * p.price), 2) AS revenue
FROM order_details od
JOIN pizzas p 
    ON od.pizza_id = p.pizza_id
JOIN pizza_types pt 
    ON p.pizza_type_id = pt.pizza_type_id
GROUP BY pt.name, p.size
ORDER BY revenue DESC
LIMIT 10;
