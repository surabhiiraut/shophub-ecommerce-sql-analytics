-- ======================================================
-- PART F - Q25
-- 7-Day Moving Average of Daily Order Count
-- ======================================================

WITH daily_orders AS (
    SELECT 
        DATE(order_purchase_timestamp) AS order_date,
        COUNT(*) AS daily_order_count
    FROM orders
    GROUP BY DATE(order_purchase_timestamp)
)

SELECT 
    order_date,
    daily_order_count,
    ROUND(
        AVG(daily_order_count) OVER (
            ORDER BY order_date
            ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
        ), 2
    ) AS moving_avg_7_days
FROM daily_orders
ORDER BY order_date;

-- ======================================================
-- PART F - Q26
-- Days Gap Between Consecutive Orders Per Customer
-- ======================================================

WITH ordered_customers AS (
    SELECT 
        c.customer_unique_id,
        o.order_purchase_timestamp,
        LAG(o.order_purchase_timestamp) OVER (
            PARTITION BY c.customer_unique_id
            ORDER BY o.order_purchase_timestamp
        ) AS previous_order_date
    FROM customers c
    JOIN orders o
        ON c.customer_id = o.customer_id
)

SELECT 
    customer_unique_id,
    order_purchase_timestamp,
    previous_order_date,
    DATEDIFF(order_purchase_timestamp, previous_order_date) AS gap_in_days
FROM ordered_customers
WHERE previous_order_date IS NOT NULL
ORDER BY customer_unique_id, order_purchase_timestamp;

-- ======================================================
-- PART F - Q27
-- Top 3 Sellers by Revenue Within Each State
-- ======================================================

WITH seller_revenue AS (
    SELECT 
        s.seller_id,
        s.seller_state,
        SUM(op.payment_value) AS total_revenue
    FROM sellers s
    JOIN order_items oi
        ON s.seller_id = oi.seller_id
    JOIN order_payments op
        ON oi.order_id = op.order_id
    GROUP BY 
        s.seller_id,
        s.seller_state
),

ranked_sellers AS (
    SELECT 
        seller_id,
        seller_state,
        total_revenue,
        RANK() OVER (
            PARTITION BY seller_state
            ORDER BY total_revenue DESC
        ) AS revenue_rank
    FROM seller_revenue
)

SELECT 
    seller_id,
    seller_state,
    total_revenue,
    revenue_rank
FROM ranked_sellers
WHERE revenue_rank <= 3
ORDER BY seller_state, revenue_rank;

-- ======================================================
-- PART F - Q28
-- Running Total of Revenue by Date with % of Grand Total
-- ======================================================

WITH daily_revenue AS (
    SELECT 
        DATE(o.order_purchase_timestamp) AS order_date,
        SUM(op.payment_value) AS daily_total_revenue
    FROM orders o
    JOIN order_payments op
        ON o.order_id = op.order_id
    GROUP BY DATE(o.order_purchase_timestamp)
)

SELECT 
    order_date,
    daily_total_revenue,

    -- Running Total
    SUM(daily_total_revenue) OVER (
        ORDER BY order_date
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS running_total_revenue,

    -- Percentage of Grand Total
    ROUND(
        100 * SUM(daily_total_revenue) OVER (
            ORDER BY order_date
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) 
        / SUM(daily_total_revenue) OVER (),
    2) AS percentage_of_total

FROM daily_revenue
ORDER BY order_date;
