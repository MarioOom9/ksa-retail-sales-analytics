-- ============================================================
-- KSA Retail Sales & Customer Analytics
-- Business SQL Analysis
-- SQL Engine: DuckDB
-- Table: sales
-- ============================================================


-- 1. Business KPIs
SELECT
    SUM(total_sales) AS total_revenue,
    COUNT(DISTINCT invoice_id) AS total_transactions,
    ROUND(AVG(total_sales), 2) AS avg_transaction_value,
    ROUND(AVG(customer_satisfaction_score), 2) AS avg_satisfaction
FROM sales;


-- 2. Yearly Sales Performance
SELECT
    year,
    SUM(total_sales) AS revenue,
    COUNT(DISTINCT invoice_id) AS transactions,
    ROUND(AVG(total_sales), 2) AS avg_transaction_value
FROM sales
GROUP BY year
ORDER BY year;


-- 3. Year-over-Year Revenue Growth
WITH yearly_revenue AS (
    SELECT
        year,
        SUM(total_sales) AS revenue
    FROM sales
    GROUP BY year
)

SELECT
    year,
    revenue,
    LAG(revenue) OVER (ORDER BY year) AS previous_year_revenue,
    ROUND(
        (revenue - LAG(revenue) OVER (ORDER BY year))
        * 100.0
        / LAG(revenue) OVER (ORDER BY year),
        2
    ) AS yoy_growth_pct
FROM yearly_revenue
ORDER BY year;


-- 4. City Performance Ranking
WITH city_performance AS (
    SELECT
        city,
        SUM(total_sales) AS revenue,
        COUNT(DISTINCT invoice_id) AS transactions,
        ROUND(AVG(total_sales), 2) AS avg_transaction_value
    FROM sales
    GROUP BY city
)

SELECT
    city,
    revenue,
    transactions,
    avg_transaction_value,
    RANK() OVER (ORDER BY revenue DESC) AS revenue_rank
FROM city_performance
ORDER BY revenue_rank;


-- 5. Product Category Revenue Share
WITH category_revenue AS (
    SELECT
        product_category,
        SUM(total_sales) AS revenue
    FROM sales
    GROUP BY product_category
)

SELECT
    product_category,
    revenue,
    ROUND(
        revenue * 100.0 / SUM(revenue) OVER (),
        2
    ) AS revenue_share_pct
FROM category_revenue
ORDER BY revenue DESC;


-- 6. Top 3 Products Within Each Category
WITH product_performance AS (
    SELECT
        product_category,
        product_name,
        SUM(total_sales) AS revenue,
        COUNT(DISTINCT invoice_id) AS transactions
    FROM sales
    GROUP BY product_category, product_name
),

ranked_products AS (
    SELECT
        product_category,
        product_name,
        revenue,
        transactions,
        ROW_NUMBER() OVER (
            PARTITION BY product_category
            ORDER BY revenue DESC
        ) AS product_rank
    FROM product_performance
)

SELECT
    product_category,
    product_name,
    revenue,
    transactions,
    product_rank
FROM ranked_products
WHERE product_rank <= 3
ORDER BY product_category, product_rank;


-- 7. Transaction Value Segmentation
SELECT
    CASE
        WHEN total_sales <= 958 THEN 'Low Value'
        WHEN total_sales <= 3306 THEN 'Medium Value'
        ELSE 'High Value'
    END AS transaction_segment,

    COUNT(*) AS transactions,
    SUM(total_sales) AS revenue,
    ROUND(AVG(total_sales), 2) AS avg_transaction_value,

    ROUND(
        SUM(total_sales) * 100.0
        / SUM(SUM(total_sales)) OVER (),
        2
    ) AS revenue_share_pct

FROM sales
GROUP BY transaction_segment
ORDER BY revenue DESC;


-- 8. Monthly Running Revenue
WITH monthly_revenue AS (
    SELECT
        year_month,
        SUM(total_sales) AS revenue
    FROM sales
    GROUP BY year_month
)

SELECT
    year_month,
    revenue,
    SUM(revenue) OVER (
        ORDER BY year_month
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS cumulative_revenue
FROM monthly_revenue
ORDER BY year_month;


-- 9. Sales Channel Performance
SELECT
    channel,
    SUM(total_sales) AS revenue,
    COUNT(DISTINCT invoice_id) AS transactions,
    ROUND(AVG(total_sales), 2) AS avg_transaction_value,

    ROUND(
        SUM(total_sales) * 100.0
        / SUM(SUM(total_sales)) OVER (),
        2
    ) AS revenue_share_pct

FROM sales
GROUP BY channel
ORDER BY revenue DESC;


-- 10. Final Data Validation
SELECT
    COUNT(*) AS rows,
    COUNT(DISTINCT invoice_id) AS unique_invoices,
    MIN(invoice_date) AS first_date,
    MAX(invoice_date) AS last_date
FROM sales;
