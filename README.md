# Coffee Shop Sales and Loyalty Analysis (SQL and R)

## Why I Built This Project
I am a beginner learning data analysis from scratch, and I wanted to build my very first complete project using SQL and R. 
I wanted to act like a real coffee shop owner and answer everyday business questions. I was curious about which drinks make the most money, when the shop gets busiest, whether any data is missing, and how much loyalty members spend compared to regular guests.

## What Is Inside This Repository
* **01_schema_and_data.sql**: Builds a database from scratch with three connected tables (`customers`, `products`, and `orders`). It uses primary keys and foreign keys so orders connect cleanly to customers and menu items without repeating the same information over and over.
* **02_business_queries.sql**: Answers my main business questions using SQL (`JOIN`, `LEFT JOIN`, `GROUP BY`, `SUM`, `COUNT`, `HOUR`, `MONTH`, and `YEAR`). It also checks for blank `NULL` values, looks for menu items with zero sales, tracks when loyalty members last visited, and saves future query ideas for columns like `cost_to_make` and `stock_count`.
* **03_coffee_shop_analysis.R**: Connects R to a self contained SQL database (`DBI` and `RSQLite`), runs the business queries inside R, and uses `ggplot2` to create three separate bar charts.

## What I Was Curious About and What I Found

### 1. Which drink or pastry brings in the most money?
Even though the Matcha Latte costs the most per cup at $5.75, the Iced Vanilla Latte sold more total cups (4 units). That made the Iced Vanilla Latte the highest earning item on the menu at $22.00.

![Money Made by Each Menu Item](chart1_revenue_by_product.png)

### 2. What time of day do we need the most workers?
Pulling the hour from every order timestamp showed a clear morning rush between 8:00 AM and 9:00 AM, followed by a quiet afternoon. A shop manager could use this information to schedule more baristas in the morning and fewer workers around 2:00 PM.

![Orders by Hour of the Day](chart2_orders_by_hour.png)

### 3. Do loyalty members spend more than regular guests?
Comparing total spending between loyalty members and regular guests showed that loyalty members bring in most of the coffee shop sales. This shows why sending a friendly coupon to members who have not visited in a while can help keep them coming back.

![Money Spent by Loyalty Members vs. Guests](chart3_loyalty_vs_guests.png)

### 4. Is our data clean, and is anything on the menu not selling?
* **Missing Data Check (Query 4):** I checked the orders table and confirmed that zero orders are missing a customer ID or a product ID.
* **Zero Sales Check (Query 5):** By using a `LEFT JOIN` from `products` to `orders`, I found that **Mexican Bread ($3.25)** has zero recorded orders so far. This is a helpful way for a manager to spot items that are not selling and decide whether to promote them or take them off the menu.

## How I Would Explain This Project in an Interview
I built this project as a true beginner with no prior job experience in data. My goal was to practice connecting SQL and R from start to finish while thinking like a coffee shop manager asking practical everyday questions:

* **Why I split data into 3 tables instead of 1 big spreadsheet:** If we kept everything in one giant list, we would have to retype a customer's full name and a drink's price on every single order. Splitting `customers`, `products`, and `orders` into separate tables and linking them with ID numbers keeps the data neat. It also means that if a drink's price goes up later, we only have to update it in one place.
* **Why I used `LEFT JOIN` instead of a regular `JOIN` in Queries 5 and 6:** A regular `JOIN` hides rows that do not have a match. Using a `LEFT JOIN` kept every menu item and every loyalty member visible in my results. That is how I caught that Mexican Bread had zero sales and saw which loyalty members did not visit in October.
* **Why I used both SQL and R:** SQL is great for organizing tables, checking for missing data, and doing the math behind the scenes. R let me take those answers and turn them into simple visual charts that anyone on a team can understand right away.

## Tools I Used (All Free)
* **MySQL Workbench** ([dev.mysql.com](https://dev.mysql.com/downloads/workbench/)): Used to build the database tables and run the SQL business queries.
* **R and Visual Studio Code** ([cran.r-project.org](https://cran.r-project.org/) and [code.visualstudio.com](https://code.visualstudio.com/)): Used to connect SQL to R and generate the three bar charts.

## What I Would Add Next (Future Ideas)
Because this is a small practice dataset meant for learning, there are several real world questions a coffee shop manager would ask every week or month that I would love to build into a second version:

* **Ingredient costs (`cost_to_make`):** Right now the database only tracks what customers pay (`price`). Adding what each drink or pastry costs to make would show which menu items actually bring in the highest real profit after paying for milk, coffee beans, cups, and ingredients.
* **How much stock is left (`stock_count`):** Tracking how many pastries, milk cartons, or bags of beans are currently on hand would let a manager check inventory every morning and get an alert before running out of popular items.
* **Daily, weekly, biweekly, and monthly sales reports:** Growing from 8 practice orders to several months of data would let me group sales by day, week, every two weeks, and month. That would make it easy to spot slow Tuesdays, busy weekend mornings, or seasonal changes.
* **Total monthly or quaterly foot traffic (members compared to new walk in guests):** Right now Query 6C only checks how many times loyalty members visited during a single month like October 2026. If we collect a few more months of orders, I would expand this query to count how many total people came in each month or quarter and compare loyalty members against regular walk in guests. That would help a manager see whether the shop is growing because regulars keep coming back or because new people are walking through the door.
