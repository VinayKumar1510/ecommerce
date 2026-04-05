/* ============================================================
   E-COMMERCE DATA ANALYSIS PROJECT
   Author: Vinay Kumar
   Description: SQL queries to analyze revenue, customers,
                products, and business performance.
   ============================================================ */


/* ===============================
   1. OVERALL BUSINESS KPIs
   =============================== */

-- Total Orders, Revenue, AOV, and Customers
SELECT 
    COUNT(DISTINCT order_id) AS total_orders,
    SUM(revenue) AS total_revenue,
    ROUND(SUM(revenue)/COUNT(DISTINCT order_id), 2) AS avg_order_value,
    COUNT(DISTINCT customer_unique_id) AS total_customers
FROM sales_data;



/* ===============================
   2. PRODUCT PERFORMANCE ANALYSIS
   =============================== */

-- Top Product Categories by Revenue and Orders
SELECT 
    product_category_name_english,
    SUM(revenue) AS total_revenue,
    COUNT(DISTINCT order_id) AS total_orders,
    ROUND(SUM(revenue)/COUNT(DISTINCT order_id),2) AS avg_order_value
FROM sales_data
GROUP BY product_category_name_english
ORDER BY total_revenue DESC;



/* ===============================
   3. PARETO ANALYSIS (80/20 RULE)
   =============================== */

-- Identify top contributing categories to total revenue
WITH category_sales AS (
    SELECT 
        product_category_name_english,
        SUM(revenue) AS revenue
    FROM sales_data
    GROUP BY product_category_name_english
),
ranked AS (
    SELECT *,
           SUM(revenue) OVER () AS total_revenue,
           SUM(revenue) OVER (ORDER BY revenue DESC) AS cumulative_revenue
    FROM category_sales
)
SELECT 
    product_category_name_english,
    revenue,
    ROUND((cumulative_revenue / total_revenue) * 100,2) AS cumulative_percentage
FROM ranked;



/* ===============================
   4. CUSTOMER ANALYSIS
   =============================== */

-- Repeat vs One-Time Customers
WITH customer_orders AS (
    SELECT 
        customer_unique_id,
        COUNT(DISTINCT order_id) AS order_count
    FROM sales_data
    GROUP BY customer_unique_id
)
SELECT 
    COUNT(CASE WHEN order_count = 1 THEN 1 END) AS one_time_customers,
    COUNT(CASE WHEN order_count > 1 THEN 1 END) AS repeat_customers
FROM customer_orders;



/* ===============================
   5. CUSTOMER LIFETIME VALUE (CLV)
   =============================== */

-- Total spending and behavior per customer
SELECT 
    customer_unique_id,
    COUNT(DISTINCT order_id) AS total_orders,
    SUM(revenue) AS total_spent,
    ROUND(SUM(revenue)/COUNT(DISTINCT order_id),2) AS avg_order_value
FROM sales_data
GROUP BY customer_unique_id
ORDER BY total_spent DESC;



/* ===============================
   6. CUSTOMER SEGMENTATION
   =============================== */

-- Segment customers based on total spending
WITH customer_spending AS (
    SELECT 
        customer_unique_id,
        SUM(revenue) AS total_spent
    FROM sales_data
    GROUP BY customer_unique_id
)
SELECT 
    customer_unique_id,
    total_spent,
    CASE 
        WHEN total_spent > 10000 THEN 'High Value'
        WHEN total_spent BETWEEN 5000 AND 10000 THEN 'Medium Value'
        ELSE 'Low Value'
    END AS customer_segment
FROM customer_spending;



/* ===============================
   7. SALES TREND ANALYSIS
   =============================== */

-- Monthly Revenue Trend
SELECT 
    DATE_FORMAT(order_purchase_timestamp,'%Y-%m') AS month,
    SUM(revenue) AS total_revenue
FROM sales_data
GROUP BY month
ORDER BY month;



/* ===============================
   8. MONTH-OVER-MONTH GROWTH
   =============================== */

-- Calculate revenue growth percentage month-wise
WITH monthly_sales AS (
    SELECT 
        DATE_FORMAT(order_purchase_timestamp,'%Y-%m') AS month,
        SUM(revenue) AS revenue
    FROM sales_data
    GROUP BY month
)
SELECT 
    month,
    revenue,
    LAG(revenue) OVER (ORDER BY month) AS prev_month_revenue,
    ROUND(
        ((revenue - LAG(revenue) OVER (ORDER BY month)) 
        / LAG(revenue) OVER (ORDER BY month)) * 100, 2
    ) AS growth_percentage
FROM monthly_sales;



/* ===============================
   9. GEOGRAPHICAL ANALYSIS
   =============================== */

-- Orders and Revenue by State with Ranking
SELECT 
    customer_state,
    COUNT(DISTINCT order_id) AS total_orders,
    SUM(revenue) AS total_revenue,
    RANK() OVER (ORDER BY SUM(revenue) DESC) AS state_rank
FROM sales_data
GROUP BY customer_state;



/* ===============================
   10. TOP CUSTOMERS
   =============================== */

-- Top 10 customers by spending
SELECT 
    customer_unique_id,
    SUM(revenue) AS total_spent
FROM sales_data
GROUP BY customer_unique_id
ORDER BY total_spent DESC
LIMIT 10;
