SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT order_line_id) AS unique_order_lines,
    COUNT(*) - COUNT(DISTINCT order_line_id) AS duplicate_order_lines,
    COUNT(*) FILTER (WHERE order_line_id IS NULL) AS missing_order_line_ids
FROM public.ecommerce_orders;

--Q1. What is the overall business performance?
SELECT
    COUNT(*) AS total_order_lines,
    COUNT(DISTINCT order_id) AS total_orders,
    COUNT(DISTINCT customer_id) AS total_customers,
    SUM(quantity) AS total_units_sold,
    COUNT(DISTINCT product_name) AS unique_products,
    COUNT(DISTINCT country) AS countries_coveredss
FROM public.ecommerce_orders;


--Q2. What is the sales performance by currency?
SELECT
    currency,
    COUNT(DISTINCT order_id) AS total_orders,
    COUNT(*) AS total_order_lines,
    SUM(quantity) AS total_units_sold,
    ROUND(SUM(order_total), 2) AS total_sales,
    ROUND(AVG(order_total), 2) AS average_line_value
FROM public.ecommerce_orders
GROUP BY currency
ORDER BY total_sales DESC;

--Q3. What is the monthly sales trend?
SELECT
    currency,
    DATE_TRUNC('month', order_date)::DATE AS sales_month,
    COUNT(DISTINCT order_id) AS total_orders,
    SUM(quantity) AS units_sold,
    ROUND(SUM(order_total), 2) AS monthly_sales
FROM public.ecommerce_orders
WHERE order_date IS NOT NULL
GROUP BY
    currency,
    DATE_TRUNC('month', order_date)::DATE
ORDER BY currency, sales_month;

--Q4. Which product categories generate the highest sales?
SELECT
    currency,
    product_category,
    COUNT(DISTINCT order_id) AS total_orders,
    SUM(quantity) AS units_sold,
    ROUND(SUM(order_total), 2) AS category_sales
FROM public.ecommerce_orders
GROUP BY currency, product_category
ORDER BY currency, category_sales DESC;

--Q5. Which individual products perform best?
SELECT
    currency,
    product_name,
    product_category,
    SUM(quantity) AS units_sold,
    COUNT(DISTINCT order_id) AS total_orders,
    ROUND(SUM(order_total), 2) AS total_sales
FROM public.ecommerce_orders
GROUP BY currency, product_name, product_category
ORDER BY currency, total_sales DESC;

--Q6. Which are the top 10 products in each currency?
WITH product_sales AS (
    SELECT
        currency,
        product_name,
        product_category,
        SUM(quantity) AS units_sold,
        SUM(order_total) AS total_sales
    FROM public.ecommerce_orders
    GROUP BY currency, product_name, product_category
),
ranked_products AS (
    SELECT
        *,
        DENSE_RANK() OVER (
            PARTITION BY currency
            ORDER BY total_sales DESC
        ) AS product_rank
    FROM product_sales
)
SELECT *
FROM ranked_products
WHERE product_rank <= 10
ORDER BY currency, product_rank;

--Q7. Which sales regions perform best?
SELECT
    currency,
    sales_region,
    COUNT(DISTINCT order_id) AS total_orders,
    COUNT(DISTINCT customer_id) AS total_customers,
    ROUND(SUM(order_total), 2) AS total_sales
FROM public.ecommerce_orders
GROUP BY currency, sales_region
ORDER BY currency, total_sales DESC;

--Q8.Which marketing sources generate the highest sales?
SELECT
    currency,
    marketing_source,
    COUNT(DISTINCT order_id) AS total_orders,
    COUNT(DISTINCT customer_id) AS total_customers,
    ROUND(SUM(order_total), 2) AS total_sales
FROM public.ecommerce_orders
GROUP BY currency,marketing_source
ORDER BY currency,total_sales DESC;

--Q9.How do returning and non-returning customers compare?
SELECT
    currency,
    is_returning_customer,
    COUNT(DISTINCT customer_id) AS total_customers,
    COUNT(DISTINCT order_id) AS total_orders,
    ROUND(SUM(order_total), 2) AS total_sales
FROM public.ecommerce_orders
GROUP BY currency, is_returning_customer
ORDER BY currency, total_sales DESC;

--Q10.What is the discount performance by product category?
SELECT
    currency,
    product_category,
    ROUND(AVG(discount_rate) * 100, 2) AS average_discount_percentage,
    ROUND(SUM(subtotal), 2) AS total_subtotal,
    ROUND(SUM(order_total), 2) AS total_order_value
FROM public.ecommerce_orders
GROUP BY currency, product_category
ORDER BY currency, total_order_value DESC;

--Q11.Which categories perform best in each country?
WITH category_country_sales AS (
    SELECT
        currency,
        country,
        product_category,
        SUM(order_total) AS total_sales
    FROM public.ecommerce_orders
    GROUP BY currency, country, product_category
),
category_ranking AS (
    SELECT
        *,
        DENSE_RANK() OVER (
            PARTITION BY currency, country
            ORDER BY total_sales DESC
        ) AS category_rank
    FROM category_country_sales
)
SELECT *
FROM category_ranking
WHERE category_rank = 1
ORDER BY currency, country;