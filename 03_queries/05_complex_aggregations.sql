-- ======================================================
-- PART C - Q11
-- Monthly Revenue with Month-over-Month Growth
-- ======================================================
SELECT
m.month_key,
m.total_revenue,
LAG(m.total_revenue) OVER (ORDER BY m.month_key),
ROUND(
(m.total_revenue - LAG(m.total_revenue) OVER (ORDER BY m.month_key))
/ LAG(m.total_revenue) OVER (ORDER BY m.month_key) * 100,
2
)
FROM (
SELECT
DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS month_key,
SUM(op.payment_value) AS total_revenue
FROM orders o
JOIN order_payments op
ON o.order_id = op.order_id
GROUP BY DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m')
) m
ORDER BY m.month_key;

-- ======================================================
-- PART C - Q12
-- Top 10 Products by Revenue in Each Category
-- ======================================================

SELECT *
FROM (
    SELECT
        COALESCE(p.product_category_name, 'Unknown') AS category,
        oi.product_id,
        SUM(oi.price) AS product_revenue,
        DENSE_RANK() OVER (
            PARTITION BY COALESCE(p.product_category_name, 'Unknown')
            ORDER BY SUM(oi.price) DESC
        ) AS revenue_rank
    FROM order_items oi
    JOIN products p
        ON oi.product_id = p.product_id
    GROUP BY
        COALESCE(p.product_category_name, 'Unknown'),
        oi.product_id
) ranked_products
WHERE revenue_rank <= 10
ORDER BY
    category,
    revenue_rank;
    
-- ======================================================    
-- PART C - Q13
-- Customer Lifetime Value (CLV) Segmentation
-- ======================================================    
   SELECT
    customer_segment,
    COUNT(*) AS total_customers
FROM (
    SELECT
        o.customer_id,
        CASE
            WHEN SUM(op.payment_value) < 500 THEN 'Bronze'
            WHEN SUM(op.payment_value) BETWEEN 500 AND 2000 THEN 'Silver'
            ELSE 'Gold'
        END AS customer_segment
    FROM orders o
    JOIN order_payments op
        ON o.order_id = op.order_id
    GROUP BY o.customer_id
) segmented_customers
GROUP BY customer_segment
ORDER BY total_customers DESC;

-- ======================================================
-- PART C - Q14
-- Sales Report with Daily, Weekly, Monthly Subtotals
-- ======================================================

SELECT
    DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS month_key,
    YEARWEEK(o.order_purchase_timestamp) AS week_key,
    DATE(o.order_purchase_timestamp) AS sale_date,
    SUM(op.payment_value) AS revenue
FROM orders o
JOIN order_payments op
    ON o.order_id = op.order_id
GROUP BY
    DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m'),
    YEARWEEK(o.order_purchase_timestamp),
    DATE(o.order_purchase_timestamp)
WITH ROLLUP;


-- ======================================================
-- PART C - Q15
-- Seasonal Pattern Analysis (Top Categories Per Month)
-- ======================================================

SELECT *
FROM (
    SELECT
        DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS month_key,
        COALESCE(p.product_category_name, 'Unknown') AS category,
        SUM(oi.price) AS category_revenue,
        DENSE_RANK() OVER (
            PARTITION BY DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m')
            ORDER BY SUM(oi.price) DESC
        ) AS revenue_rank
    FROM orders o
    JOIN order_items oi
        ON o.order_id = oi.order_id
    JOIN products p
        ON oi.product_id = p.product_id
    GROUP BY
        DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m'),
        COALESCE(p.product_category_name, 'Unknown')
) ranked_categories
WHERE revenue_rank <= 3
ORDER BY
    month_key,
    revenue_rank;
