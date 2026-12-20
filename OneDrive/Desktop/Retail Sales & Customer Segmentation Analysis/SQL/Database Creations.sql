SELECT * FROM retail_sales_analytics.superstore_sales;

# total records
SELECT COUNT(*) AS total_records
FROM superstore_sales;

# total sales
SELECT ROUND(SUM(sales), 2) AS total_sales
FROM superstore_sales;

# Total prpfit
SELECT ROUND(SUM(profit), 2) AS total_profit
FROM superstore_sales;

# Unique customer
SELECT COUNT(DISTINCT customer_id) AS total_customers
FROM superstore_sales;

# check duplicate records
SELECT row_id, COUNT(*) AS duplicate_count
FROM superstore_sales
GROUP BY row_id
HAVING COUNT(*) > 1;

# Which are the top 10 products by sales?
SELECT
    product_name,
    ROUND(SUM(sales), 2) AS total_sales
FROM superstore_sales
GROUP BY product_name
ORDER BY total_sales DESC
LIMIT 10;

# Which product categories generate the highest profit?
SELECT
    category,
    ROUND(SUM(sales), 2) AS revenue,
    ROUND(SUM(profit), 2) AS total_profit
FROM superstore_sales
GROUP BY category
ORDER BY total_profit DESC;

# Which customer segments generate the most revenue?
SELECT
    segment,
    COUNT(DISTINCT customer_id) AS customers,
    ROUND(SUM(sales), 2) AS revenue,
    ROUND(SUM(profit), 2) AS profit
FROM superstore_sales
GROUP BY segment
ORDER BY revenue DESC;

# Which regions generate the highest sales?
SELECT
    region,
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit
FROM superstore_sales
GROUP BY region
ORDER BY total_sales DESC;

# Find the top 10 customers by revenue.
SELECT
    customer_id,
    customer_name,
    ROUND(SUM(sales), 2) AS total_revenue
FROM superstore_sales
GROUP BY customer_id, customer_name
ORDER BY total_revenue DESC
LIMIT 10;

# Which products are generating losses?
SELECT
    product_name,
    SUM(sales) AS revenue,
    SUM(profit) AS profit
FROM superstore_sales
GROUP BY product_name
HAVING SUM(profit) < 0
ORDER BY profit ASC;

# Analyze discount impact on profitability.
SELECT
    discount,
    COUNT(*) AS transactions,
    ROUND(SUM(sales), 2) AS sales,
    ROUND(SUM(profit), 2) AS profit
FROM superstore_sales
GROUP BY discount
ORDER BY discount;

# Calculate monthly sales performance.
SELECT
    order_year,
    order_month,
    month_name,
    ROUND(SUM(sales), 2) AS monthly_sales
FROM superstore_sales
GROUP BY order_year, order_month, month_name
ORDER BY order_year, order_month;

# Find average shipping time by shipping mode.

SELECT
    ship_mode,
    ROUND(AVG(shipping_days), 2) AS avg_shipping_days,
    COUNT(DISTINCT order_id) AS total_orders
FROM superstore_sales
GROUP BY ship_mode
ORDER BY avg_shipping_days;

# Find the most profitable subcategories.

SELECT
    sub_category,
    ROUND(SUM(sales), 2) AS sales,
    ROUND(SUM(profit), 2) AS profit,
    ROUND(
        SUM(profit) / NULLIF(SUM(sales), 0) * 100,
        2
    ) AS profit_margin
FROM superstore_sales
GROUP BY sub_category
ORDER BY profit DESC;

