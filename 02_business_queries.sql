USE coffee_shop_db;
SELECT * FROM orders;

-- Query 1 (Best selling items by total revenue)
-- I will use the table 'products' and 'orders'
-- I am using JOIN to join orders and products
SELECT
	p.product_name ,
    p.category , 
    SUM(o.quantity) AS  total_units_sold ,
    SUM(o.quantity * p.price) AS total_revenue
FROM orders o
JOIN products p ON o.product_id = p.product_id
GROUP BY p.product_name, p.category
ORDER BY total_revenue DESC;

-- Query 2: How many total items has each category (drink/food) sold?
-- 'orders' has product_id not drink names or pastry names
-- JOIN will connect 'orders' and 'products' to group by category
-- SUM will help add the quantities and revenue
-- GROUP BY show me the multiplicaiton or math calculated
-- ORDER BY descending from highest amount made to the lowest
SELECT
	p.category ,
    SUM(o.quantity) AS total_cups_or_items_sold ,
    SUM(o.quantity * p.price) AS total_money_made
FROM orders o
JOIN products p ON o.product_id = p.product_id
GROUP BY p.category
ORDER BY total_money_made DESC;

-- Query 3: What time of the day is the business the busiest? 
-- Could help a manager know when to schedule the most baristas
-- HOUR() pulls the hour (0-23) out of the timestamp ; ex: 09:00 AM = hour : 9
-- COUNT() counts how many orders were taken during that hour
SELECT 
	HOUR(order_timestamp) AS hour_of_day ,
    COUNT(order_id) AS number_of_orders
FROM orders  -- its from the table 'orders'
GROUP BY hour_of_day
ORDER BY number_of_orders DESC;

-- Query 4: Checking for orders that are missing/incomplete or left open
-- I expect 0 rows or nothing to come back 
-- I need to be able to check for NULL/BLANK 
SELECT
	order_id ,
    customer_id ,
    product_id
FROM orders
WHERE customer_id IS NULL
OR product_id IS NULL;

-- Query 5: Which product is hardly order or ever ordered? 
-- In case I am trying to stop ordering something that isn't selling or ever order to remove it 
-- LEFT JOIN keeps all products on the left side (products) in case it has no match on the 'orders' table
-- WHERE items that have $0 in sales
-- I could start by checking what hasn't sold monthly and then in 3 months to see 
-- From my schema and data file which one has not been purchased
SELECT
	p.product_id ,
    p.product_name ,
    p.category ,
    p.price
FROM products p
LEFT JOIN orders o ON p.product_id = o.product_id
WHERE o.order_id IS NULL;

-- Query 6: How many times has each customer ordered (members and non-members)
-- See repeat buyers vs. one-time visitors
-- LEFT JOIN keep all customers table info
-- COUNT() counts how many orders each person placed
-- GROUP BY groups all rows for the same customer into 1 line that tells us how many times
SELECT
	c.first_name ,
    c.last_name ,
    c.loyalty_member ,
    COUNT(o.order_id) AS times_visited
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id , c.first_name , c.last_name , c.loyalty_member
ORDER BY times_visited DESC;

-- Query 6B: Are loyalty members visiting often, or do we need a promo to bring them in?
-- Looking at members only and how many days they visited
-- Want to see when was the last date they came in to send a "MISS YOU coupon/offer to bring them back in
-- WHERE c.loyalty_member = TRUE
SELECT
	c.first_name ,
    c.last_name ,
    COUNT(DISTINCT DATE(o.order_timestamp)) AS distinct_days_visited ,
    MAX(DATE(o.order_timestamp)) AS last_visit_date
FROM customers c 
LEFT JOIN orders o ON c.customer_id = o.customer_id
WHERE c.loyalty_member = TRUE
GROUP BY c.customer_id , c.first_name , c.last_name 
ORDER BY last_visit_date ASC;

-- Query 6C: How many times did loyalty members vist in a specific month (EX:OCT 2026)
SELECT 
	c.first_name ,
    c.last_name ,
    COUNT(o.order_id) AS orders_in_october,
    MAX(o.order_timestamp) AS last_visit_in_october
FROM customers c
LEFT JOIN orders o
	ON c.customer_id = o.customer_id
    AND MONTH(o.order_timestamp) = 10
    AND YEAR(o.order_timestamp) = 2026
WHERE c.loyalty_member = TRUE
GROUP BY c.customer_id, c.first_name , c.last_name
ORDER BY orders_in_october ASC;

-- Note: These are wrapped in /* */ comments so they don't break the script
-- these columns don't exist in our tables yet!

-- Query 7 (FUTURE): Profit per Menu Item (Selling Price minus Ingredient Cost)
-- Right now I can only track 'price' (what customers pay).
-- Adding a 'cost_to_make' column to 'products' would let us see which drinks
-- actually make the highest profit after paying for milk, beans, and cups.
/*
SELECT 
    product_name,
    price,
    cost_to_make,
    (price - cost_to_make) AS profit_per_item
FROM products
ORDER BY profit_per_item DESC;
*/


-- Query 8 (FUTURE): Low Stock / Restock Alert
-- If we add a 'stock_count' column to 'products', the manager can run this every morning
-- to see which items have fewer than 10 left and need to be restocked.
/*
SELECT 
    product_name,
    category,
    stock_count
FROM products
WHERE stock_count < 10
ORDER BY stock_count ASC;
*/






    