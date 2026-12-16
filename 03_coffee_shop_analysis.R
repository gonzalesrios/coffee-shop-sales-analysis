
# ==============================================================================
#
# HOW THIS CONNECTS TO OUR SQL FILES:
#   - File 01 (01_schema_and_data.sql) created 3 tables: customers, products, orders.
#   - File 02 (02_business_queries.sql) asked business questions using SQL.
#   - File 03 (THIS FILE) loads those same 3 tables into a mini SQL database
#     inside R, runs our exact SQL queries, and draws charts with ggplot2.

# R BASICS CHEAT SHEET (FOR BEGINNERS):
#   #     -> Starts a comment (just like '--' in SQL). R ignores these notes.
#   <-    -> The "assignment arrow" (like '='). Saves data into a named box.
#            Example: x <- 5 means "save the number 5 inside a box named x".
#   c()   -> Stands for "combine". Groups items into a list/column.
#            Example: c(1, 2, 3) makes a column with 1, 2, and 3.

# QUICK CHEAT SHEET: SQL vs. PYTHON vs. R (Beginner Translation Guide)
# 1. LEAVE A NOTE FOR YOURSELF (Comments)
#    - SQL:    -- note
#    - Python: # note
#    - R:      # note
#
# 2. SAVE SOMETHING IN A BOX (Variables / Aliases)
#    - SQL:    AS total_sales
#    - Python: total_sales = 22
#    - R:      total_sales <- 22   (Uses a little '<-' arrow instead of '=')
#
# 3. MAKE A LIST OF THINGS
#    - SQL:    ('Latte', 'Tea')
#    - Python: ['Latte', 'Tea']
#    - R:      c("Latte", "Tea")   ('c' stands for "combine")
#
# 4. BLANK / EMPTY CELL
#    - SQL:    NULL
#    - Python: None  (or NaN in pandas)
#    - R:      NA                  ('NA' stands for "Not Available")
#
# 5. OPEN A TOOL / APP (Databases & Packages)
#    - SQL:    USE coffee_shop_db;
#    - Python: import pandas
#    - R:      library(ggplot2)
#
# 6. DRAW A CHART
#    - SQL:    (Can't draw charts directly!)
#    - Python: matplotlib / seaborn
#    - R:      ggplot2

# ==============================================================================

# ------------------------------------------------------------------------------
# PART 1: Open our R apps (called "packages")
# In Python, you write: import sqlite3, matplotlib
# In R, you write:      library(...)
# ------------------------------------------------------------------------------
library(DBI)      # Lets R talk to a database
library(RSQLite)  # A mini SQL database built right into R (no password needed!)
library(ggplot2)  # R's chart-maker (like matplotlib in Python)


# ------------------------------------------------------------------------------
# PART 2: Turn on our mini SQL database
# In R, '<-' is just an equals sign (=). It saves things into a named box.
# Here we start a database in memory and name our connection 'con'.
# ------------------------------------------------------------------------------
con <- dbConnect(RSQLite::SQLite(), ":memory:")


# ------------------------------------------------------------------------------
# PART 3: Put our 3 SQL tables into R
# In Python (pandas), a table is called a DataFrame.
# In R, a table is called a data.frame — exact same thing!
# c(...) just means "combine these items into a column."
# ------------------------------------------------------------------------------

# Table 1: customers (1 = TRUE / loyalty member, 0 = FALSE / guest, NA = NULL)
customers <- data.frame(
  customer_id    = c(1, 2, 3, 4),
  first_name     = c("Maya", "Carlos", "Jordan", "Priya"),
  last_name      = c("Lin", "Reyes", "Taylor", "Patel"),
  loyalty_member = c(1, 1, 0, 1),
  signup_date    = c("2026-01-10", "2026-02-14", NA, "2026-03-01")
)

# Table 2: products
products <- data.frame(
  product_id   = c(1, 2, 3, 4, 5),
  product_name = c("Iced Vanilla Latte", "Drip Coffee", "Matcha Latte", "Almond Croissant", "Mexican Bread"),
  category     = c("Coffee", "Coffee", "Tea", "Bakery", "Bakery"),
  price        = c(5.50, 3.00, 5.75, 4.25, 3.25)
)

# Table 3: orders
orders <- data.frame(
  order_id        = c(1, 2, 3, 4, 5, 6, 7, 8),
  customer_id     = c(1, 1, 2, 3, 4, 1, 2, 4),
  product_id      = c(1, 4, 2, 3, 1, 1, 2, 3),
  quantity        = c(1, 1, 2, 1, 1, 2, 1, 2),
  order_timestamp = c(
    "2026-10-05 08:15:00", "2026-10-05 08:15:00", "2026-10-05 08:45:00",
    "2026-10-05 14:20:00", "2026-10-06 08:10:00", "2026-10-07 08:30:00",
    "2026-10-08 09:05:00", "2026-10-13 09:15:00"
  )
)

# Copy those 3 tables into our SQL database ('con') so we can run SQL on them!
dbWriteTable(con, "customers", customers)
dbWriteTable(con, "products", products)
dbWriteTable(con, "orders", orders)


# ==============================================================================
# CHART 1: Which drink or pastry made the most money? (From SQL Query 1)
# ==============================================================================

# Step 1A: Run your exact SQL Query 1 and save the answer in 'top_drinks'
top_drinks <- dbGetQuery(con, "
  SELECT
      p.product_name,
      p.category,
      SUM(o.quantity) AS total_units_sold,
      SUM(o.quantity * p.price) AS total_revenue
  FROM orders o
  JOIN products p ON o.product_id = p.product_id
  GROUP BY p.product_name, p.category
  ORDER BY total_revenue DESC;
")

# Show the numbers in the bottom box
print(top_drinks)

# Step 1B: Build Chart 1
# Think of ggplot like stacking LEGO blocks with '+' signs:
#   1. ggplot(...) -> Pick the table and what goes on the bottom (x) and side (y)
#   2. geom_col()  -> Draw bars
#   3. labs(...)   -> Add the title and labels
chart_1 <- ggplot(top_drinks, aes(x = product_name, y = total_revenue, fill = category)) +
  geom_col() +
  labs(
    title = "Chart 1: Money Made by Each Menu Item",
    x = "Menu Item",
    y = "Total Money Made ($)",
    fill = "Category"
  ) +
  theme_minimal()

# Open a brand-new pop-up window just for Chart 1, draw it, and save it as a picture!
dev.new()
print(chart_1)
ggsave("chart1_revenue_by_product.png", plot = chart_1, width = 7, height = 4)


# ==============================================================================
# CHART 2: What hour of the day is the busiest? (From SQL Query 3)
# ==============================================================================

# Step 2A: Run SQL Query 3
# (Tiny note: SQLite uses strftime('%H', ...) to grab the hour instead of MySQL's HOUR())
busy_hours <- dbGetQuery(con, "
  SELECT 
      CAST(strftime('%H', order_timestamp) AS INTEGER) AS hour_of_day,
      COUNT(order_id) AS number_of_orders
  FROM orders
  GROUP BY hour_of_day
  ORDER BY hour_of_day ASC;
")

print(busy_hours)

# Step 2B: Build Chart 2
# factor(hour_of_day) just tells R: "Treat 8, 9, and 14 as separate hour labels!"
chart_2 <- ggplot(busy_hours, aes(x = factor(hour_of_day), y = number_of_orders)) +
  geom_col(fill = "#6F4E37") +  # '#6F4E37' is coffee-brown!
  labs(
    title = "Chart 2: Orders by Hour of the Day",
    x = "Hour of Day (8 = 8 AM, 9 = 9 AM, 14 = 2 PM)",
    y = "Number of Orders"
  ) +
  theme_minimal()

# Open a SECOND pop-up window so it doesn't cover Chart 1!
dev.new()
print(chart_2)
ggsave("chart2_orders_by_hour.png", plot = chart_2, width = 7, height = 4)


# ==============================================================================
# CHART 3: Do Loyalty Members spend more than Guests? (From SQL Query 6)
# ==============================================================================

# Step 3A: Run SQL Query 6
# CASE WHEN turns 1 into 'Loyalty Member' and 0 into 'Guest' so the chart is easy to read.
loyalty_sales <- dbGetQuery(con, "
  SELECT 
      CASE 
          WHEN c.loyalty_member = 1 THEN 'Loyalty Member'
          ELSE 'Guest (Non-Member)'
      END AS customer_type,
      SUM(o.quantity * p.price) AS total_spent
  FROM orders o
  JOIN customers c ON o.customer_id = c.customer_id
  JOIN products p ON o.product_id = p.product_id
  GROUP BY customer_type
  ORDER BY total_spent DESC;
")

print(loyalty_sales)

# Step 3B: Build Chart 3
chart_3 <- ggplot(loyalty_sales, aes(x = customer_type, y = total_spent, fill = customer_type)) +
  geom_col(width = 0.45) +
  labs(
    title = "Chart 3: Money Spent by Loyalty Members vs. Guests",
    x = "Customer Type",
    y = "Total Money Made ($)",
    fill = "Customer Type"
  ) +
  theme_minimal()

# Open a THIRD pop-up window so all 3 charts stay open at the same time!
dev.new()
print(chart_3)
ggsave("chart3_loyalty_vs_guests.png", plot = chart_3, width = 7, height = 4)


# ------------------------------------------------------------------------------
# PART 4: Hang up the database connection when finished
# ------------------------------------------------------------------------------
dbDisconnect(con)
