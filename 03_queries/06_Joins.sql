-- ======================================================
-- PART D - Q16
-- Customer 360-Degree View
-- ======================================================

SELECT
    c.customer_id,
    c.customer_city,
    c.customer_state,

    COUNT(DISTINCT o.order_id) AS total_orders,

    SUM(op.payment_value) AS total_revenue,

    ROUND(SUM(op.payment_value) / COUNT(DISTINCT o.order_id), 2) AS avg_order_value,

    ROUND(AVG(r.review_score), 2) AS avg_review_score,

    COUNT(DISTINCT oi.product_id) AS unique_products_purchased,

    MIN(o.order_purchase_timestamp) AS first_order_date,
    MAX(o.order_purchase_timestamp) AS last_order_date,

    DATEDIFF(CURDATE(), MAX(o.order_purchase_timestamp)) AS days_since_last_order,

    CASE
        WHEN COUNT(DISTINCT o.order_id) > 1 THEN 'Repeat'
        ELSE 'One-Time'
    END AS customer_type

FROM customers c

LEFT JOIN orders o
    ON c.customer_id = o.customer_id

LEFT JOIN order_items oi
    ON o.order_id = oi.order_id

LEFT JOIN order_payments op
    ON o.order_id = op.order_id

LEFT JOIN order_reviews r
    ON o.order_id = r.order_id

GROUP BY
    c.customer_id,
    c.customer_city,
    c.customer_state

ORDER BY total_revenue DESC;

-- ======================================================
-- PART D - Q17
-- Customers Who Bought Electronics but Never Books
-- ======================================================

SELECT DISTINCT c.customer_id
FROM customers c

JOIN orders o
    ON c.customer_id = o.customer_id

JOIN order_items oi
    ON o.order_id = oi.order_id

JOIN products p
    ON oi.product_id = p.product_id

WHERE p.product_category_name = 'eletrodomesticos'

AND c.customer_id NOT IN (

    SELECT DISTINCT c2.customer_id
    FROM customers c2
    JOIN orders o2
        ON c2.customer_id = o2.customer_id
    JOIN order_items oi2
        ON o2.order_id = oi2.order_id
    JOIN products p2
        ON oi2.product_id = p2.product_id
    WHERE p2.product_category_name = 'livros'
);
    
-- ======================================================
-- PART D - Q18
-- Seller's Best-Selling Product in Each Category
-- ======================================================

SELECT
    seller_id,
    category,
    product_id,
    product_revenue
FROM (
    SELECT
        s.seller_id,
        COALESCE(p.product_category_name, 'Unknown') AS category,
        oi.product_id,
        SUM(oi.price) AS product_revenue,

        DENSE_RANK() OVER (
            PARTITION BY s.seller_id,
                         COALESCE(p.product_category_name, 'Unknown')
            ORDER BY SUM(oi.price) DESC
        ) AS revenue_rank

    FROM order_items oi

    JOIN sellers s
        ON oi.seller_id = s.seller_id

    JOIN products p
        ON oi.product_id = p.product_id

    GROUP BY
        s.seller_id,
        COALESCE(p.product_category_name, 'Unknown'),
        oi.product_id

) ranked_seller_products

WHERE revenue_rank = 1

ORDER BY seller_id, category;

-- ======================================================
-- PART D - Q19
-- Products Frequently Bought Together
-- ======================================================

SELECT
    oi1.product_id AS product_1,
    oi2.product_id AS product_2,
    COUNT(*) AS times_bought_together
FROM order_items oi1

JOIN order_items oi2
    ON oi1.order_id = oi2.order_id
    AND oi1.product_id < oi2.product_id

GROUP BY
    oi1.product_id,
    oi2.product_id

HAVING COUNT(*) > 5

ORDER BY times_bought_together DESC;

-- ======================================================
-- PART D - Q20
-- Delayed Orders
-- ======================================================

SELECT 
    o.order_id,
    c.customer_unique_id,
    s.seller_id,
    o.order_purchase_timestamp,
    o.order_estimated_delivery_date,
    o.order_delivered_customer_date,
    
    DATEDIFF(
        o.order_delivered_customer_date,
        o.order_estimated_delivery_date
    ) AS delay_days,

    CASE 
        WHEN DATEDIFF(o.order_delivered_customer_date, o.order_estimated_delivery_date) BETWEEN 1 AND 3 THEN 'Minor Delay'
        WHEN DATEDIFF(o.order_delivered_customer_date, o.order_estimated_delivery_date) BETWEEN 4 AND 7 THEN 'Moderate Delay'
        WHEN DATEDIFF(o.order_delivered_customer_date, o.order_estimated_delivery_date) BETWEEN 8 AND 30 THEN 'Severe Delay'
        WHEN DATEDIFF(o.order_delivered_customer_date, o.order_estimated_delivery_date) > 30 THEN 'Critical Delay'
    END AS delay_category

FROM orders o
JOIN customers c 
    ON o.customer_id = c.customer_id
JOIN order_items oi 
    ON o.order_id = oi.order_id
JOIN sellers s 
    ON oi.seller_id = s.seller_id

WHERE o.order_delivered_customer_date IS NOT NULL
  AND o.order_delivered_customer_date > o.order_estimated_delivery_date

ORDER BY delay_days DESC;

