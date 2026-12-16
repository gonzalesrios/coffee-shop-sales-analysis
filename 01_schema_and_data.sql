DROP DATABASE IF EXISTS coffee_shop_db;
CREATE DATABASE coffee_shop_db;
USE coffee_shop_db;
-- in sql we split data into seperate tables not all together like excel spreadsheets --
-- from class i remember that a primary key (pk) is unique and no 2 rows will have the same name/id (ex: first_name, product_id)

-- Customers Table (who is buying from us)
CREATE TABLE  customers (
customer_id INT auto_increment primary key ,
first_name VARCHAR(50) NOT NULL ,
last_name VARCHAR(50) NOT NULL ,
loyalty_member BOOLEAN DEFAULT FALSE ,
signup_date date
);

-- Products Table (menu)
CREATE TABLE products (
product_id INT auto_increment primary key ,
product_name VARCHAR(100) NOT NULL , -- NOT EMPTY = NOT NULL --
category VARCHAR(50) , -- Where it goes: Coffee, Tea, Bakery, etc --
price DECIMAL(5,2) NOT NULL -- Decimal bc its money 0.00 --
);

-- Orders Table (customers to products relationship)
CREATE TABLE orders (
order_id INT auto_increment primary key ,
customer_id INT ,
product_id INT ,
quantity INT NOT NULL ,
order_timestamp DATETIME NOT NULL , 
-- foreign keys are what help point to the primary key of another table
-- help make the connections and see relationships
foreign key (customer_id) REFERENCES customers(customer_id) ,
foreign key (product_id) REFERENCES products(product_id)
);

-- Add rows into customers 
INSERT INTO customers (first_name, last_name, loyalty_member, signup_date) VALUES
('Maya', 'Lin', TRUE, '2026-01-10'),
('Carlos', 'Reyes', TRUE, '2026-02-14'),
('Jordan', 'Taylor', FALSE, NULL),
('Priya', 'Patel', TRUE, '2026-03-01');

-- Add rows into products 
INSERT INTO products (product_name, category, price) VALUES
('Iced Vanilla Latte', 'Coffee', 5.50),
('Drip Coffee', 'Coffee', 3.00),
('Matcha Latte', 'Tea', 5.75),
('Almond Croissant', 'Bakery', 4.25),
('Mexican Bread', 'Bakery', 3.25);

-- Add rows into orders linking customer_id and product_id
INSERT INTO orders (customer_id, product_id, quantity, order_timestamp) VALUES
(1, 1, 1, '2026-10-05 08:15:00'),
(1, 4, 1, '2026-10-05 08:15:00'),
(2, 2, 2, '2026-10-05 08:45:00'),
(3, 3, 1, '2026-10-05 14:20:00'),
(4, 1, 1, '2026-10-06 08:10:00'),
(1, 1, 2, '2026-10-07 08:30:00'),
(2, 2, 1, '2026-10-08 09:05:00'),
(4, 3, 2, '2026-10-13 09:15:00');


