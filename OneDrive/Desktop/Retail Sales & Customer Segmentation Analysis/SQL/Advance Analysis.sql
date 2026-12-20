USE retail_sales_analytics;

# Query 1: Customer sales performance

CREATE OR REPLACE VIEW customer_performance AS
SELECT
    customer_id,
    customer_name,
    segment,
    COUNT(DISTINCT order_id) AS total_orders,
    SUM(sales) AS total_sales,
    SUM(profit) AS total_profit
FROM superstore_sales
GROUP BY customer_id, customer_name, segment;

# Query 2: Product performance

CREATE OR REPLACE VIEW product_performance AS
SELECT
    product_id,
    product_name,
    category,
    sub_category,
    SUM(sales) AS total_sales,
    SUM(profit) AS total_profit,
    SUM(quantity) AS total_quantity
FROM superstore_sales
GROUP BY
    product_id,
    product_name,
    category,
    sub_category;
    
# Query 3: JOIN customer and product performance   
SELECT
    c.customer_id,
    c.customer_name,
    c.total_sales AS customer_revenue,
    p.product_name,
    p.total_sales AS product_revenue
FROM customer_performance c
CROSS JOIN product_performance p
LIMIT 20;

# Query 4: Customer and product purchase details

SELECT
    s.customer_id,
    s.customer_name,
    s.product_name,
    s.category,
    SUM(s.sales) AS purchase_value
FROM superstore_sales s
GROUP BY
    s.customer_id,
    s.customer_name,
    s.product_name,
    s.category
ORDER BY purchase_value DESC
LIMIT 20;

# Query 5: Find customers generating above-average revenue

WITH customer_sales AS (
    SELECT
        customer_id,
        customer_name,
        SUM(sales) AS total_sales
    FROM superstore_sales
    GROUP BY customer_id, customer_name
)

SELECT *
FROM customer_sales
WHERE total_sales > (
    SELECT AVG(total_sales)
    FROM customer_sales
)
ORDER BY total_sales DESC;

# Query 6: Find loss-making subcategories
WITH category_profit AS (
    SELECT
        category,
        sub_category,
        SUM(sales) AS revenue,
        SUM(profit) AS profit
    FROM superstore_sales
    GROUP BY category, sub_category
)

SELECT *
FROM category_profit
WHERE profit < 0
ORDER BY profit ASC;

#Query 7: Calculate yearly sales growth
WITH yearly_sales AS (
    SELECT
        order_year,
        SUM(sales) AS total_sales
    FROM superstore_sales
    GROUP BY order_year
)

SELECT
    order_year,
    ROUND(total_sales, 2) AS total_sales,
    ROUND(
        (total_sales - LAG(total_sales) OVER (
            ORDER BY order_year
        )) /
        NULLIF(
            LAG(total_sales) OVER (
                ORDER BY order_year
            ), 0
        ) * 100,
        2
    ) AS growth_percentage
FROM yearly_sales
ORDER BY order_year;

# Query 8: Rank top customers by sales

SELECT
    customer_id,
    customer_name,
    total_sales,
    RANK() OVER (
        ORDER BY total_sales DESC
    ) AS customer_rank
FROM customer_performance;

# Query 9: Top 3 products in each category
WITH product_rank AS (
    SELECT
        category,
        product_name,
        SUM(sales) AS total_sales,
        ROW_NUMBER() OVER (
            PARTITION BY category
            ORDER BY SUM(sales) DESC
        ) AS product_rank
    FROM superstore_sales
    GROUP BY category, product_name
)

SELECT *
FROM product_rank
WHERE product_rank <= 3
ORDER BY category, product_rank;

# Query 10: Running monthly sales total
WITH monthly_sales AS (
    SELECT
        DATE_FORMAT(order_date, '%Y-%m') AS sales_month,
        SUM(sales) AS total_sales
    FROM superstore_sales
    GROUP BY DATE_FORMAT(order_date, '%Y-%m')
)

SELECT
    sales_month,
    ROUND(total_sales, 2) AS monthly_sales,
    ROUND(
        SUM(total_sales) OVER (
            ORDER BY sales_month
        ), 2
    ) AS cumulative_sales
FROM monthly_sales
ORDER BY sales_month;

# Query 11: Calculate RFM metrics
WITH customer_rfm AS (
    SELECT
        customer_id,
        customer_name,
        DATEDIFF(
            (SELECT MAX(order_date) FROM superstore_sales),
            MAX(order_date)
        ) AS recency,
        COUNT(DISTINCT order_id) AS frequency,
        SUM(sales) AS monetary
    FROM superstore_sales
    GROUP BY customer_id, customer_name
)

SELECT *
FROM customer_rfm
ORDER BY monetary DESC;

# Query 12: Assign RFM scores
WITH customer_rfm AS (
    SELECT
        customer_id,
        customer_name,
        DATEDIFF(
            (SELECT MAX(order_date) FROM superstore_sales),
            MAX(order_date)
        ) AS recency,
        COUNT(DISTINCT order_id) AS frequency,
        SUM(sales) AS monetary
    FROM superstore_sales
    GROUP BY customer_id, customer_name
),

rfm_scores AS (
    SELECT
        *,
        NTILE(5) OVER (
            ORDER BY recency DESC
        ) AS r_score,

        NTILE(5) OVER (
            ORDER BY frequency
        ) AS f_score,

        NTILE(5) OVER (
            ORDER BY monetary
        ) AS m_score

    FROM customer_rfm
)

SELECT
    *,
    CONCAT(r_score, f_score, m_score) AS rfm_score
FROM rfm_scores
ORDER BY monetary DESC;



 
