CREATE DATABASE retail_sales_analytics;
USE retail_sales_analytics;

CREATE TABLE superstore_sales (

    row_id INT PRIMARY KEY,

    order_id VARCHAR(30),
    order_date DATE,
    ship_date DATE,
    ship_mode VARCHAR(30),

    customer_id VARCHAR(30),
    customer_name VARCHAR(100),
    segment VARCHAR(30),

    country VARCHAR(100),
    city VARCHAR(100),
    state VARCHAR(100),
    postal_code INT,
    region VARCHAR(30),

    product_id VARCHAR(30),
    category VARCHAR(50),
    sub_category VARCHAR(50),
    product_name VARCHAR(500),

    sales DECIMAL(12,2),
    quantity INT,
    discount DECIMAL(5,2),
    profit DECIMAL(12,4),

    order_year INT,
    order_month INT,
    month_name VARCHAR(20),
    shipping_days INT,
    profit_margin DECIMAL(12,4)

);