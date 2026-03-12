-- Total Revenue
SELECT SUM(revenue) AS total_revenue
FROM sales_data;

-- Total Orders
SELECT COUNT(DISTINCT order_id) AS total_orders
FROM sales_data;

-- Top 10 Product Categories by Revenue
SELECT product_category_name_english,
SUM(revenue) AS total_revenue
FROM sales_data
GROUP BY product_category_name_english
ORDER BY total_revenue DESC
LIMIT 10;

-- Top 10 Customers
SELECT customer_unique_id,
SUM(revenue) AS total_spent
FROM sales_data
GROUP BY customer_unique_id
ORDER BY total_spent DESC
LIMIT 10;

-- Monthly Sales Trend
SELECT DATE_FORMAT(order_purchase_timestamp,'%Y-%m') AS month,
SUM(revenue) AS total_revenue
FROM sales_data
GROUP BY month
ORDER BY month;

-- Orders by State
SELECT customer_state,
COUNT(order_id) AS total_orders
FROM sales_data
GROUP BY customer_state
ORDER BY total_orders DESC;

-- Average Order Value
SELECT 
SUM(revenue)/COUNT(DISTINCT order_id) AS avg_order_value
FROM sales_data;