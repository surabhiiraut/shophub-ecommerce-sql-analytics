-- ======================================================
-- PART E - Q21
-- Customers Who Spent More Than the Average Customer in Their State
-- ======================================================


WITH customer_spend AS (
    SELECT 
        c.customer_id,
        c.customer_state,
        SUM(op.payment_value) AS total_spent
    FROM customers c
    JOIN orders o 
        ON c.customer_id = o.customer_id
    JOIN order_payments op 
        ON o.order_id = op.order_id
    GROUP BY c.customer_id, c.customer_state
),

state_average AS (
    SELECT 
        customer_state,
        AVG(total_spent) AS avg_state_spent
    FROM customer_spend
    GROUP BY customer_state
)

SELECT 
    cs.customer_id,
    cs.customer_state,
    cs.total_spent,
    sa.avg_state_spent
FROM customer_spend cs
JOIN state_average sa 
    ON cs.customer_state = sa.customer_state
WHERE cs.total_spent > sa.avg_state_spent
ORDER BY cs.total_spent DESC;

-- customers from state

WITH customer_spend AS (
    SELECT 
        c.customer_id,
        c.customer_state,
        SUM(op.payment_value) AS total_spent
    FROM customers c
    JOIN orders o ON c.customer_id = o.customer_id
    JOIN order_payments op ON o.order_id = op.order_id
    GROUP BY c.customer_id, c.customer_state
),

state_average AS (
    SELECT 
        customer_state,
        AVG(total_spent) AS avg_state_spent
    FROM customer_spend
    GROUP BY customer_state
),

above_avg AS (
    SELECT 
        cs.customer_state
    FROM customer_spend cs
    JOIN state_average sa 
        ON cs.customer_state = sa.customer_state
    WHERE cs.total_spent > sa.avg_state_spent
)

SELECT 
    customer_state,
    COUNT(*) AS customer_count
FROM above_avg
GROUP BY customer_state
ORDER BY customer_count DESC;

-- ======================================================
-- PART E - Q22
-- 2nd Highest Revenue Product in Each Category
-- ======================================================

WITH product_revenue AS (
    SELECT 
        p.product_id,
        p.product_category_name,
        SUM(op.payment_value) AS total_revenue
    FROM products p
    JOIN order_items oi 
        ON p.product_id = oi.product_id
    JOIN order_payments op 
        ON oi.order_id = op.order_id
    WHERE p.product_category_name IS NOT NULL
    GROUP BY 
        p.product_id,
        p.product_category_name
),

ranked_products AS (
    SELECT 
        product_id,
        product_category_name,
        total_revenue,
        DENSE_RANK() OVER (
            PARTITION BY product_category_name
            ORDER BY total_revenue DESC
        ) AS revenue_rank
    FROM product_revenue
)

SELECT 
    product_category_name,
    product_id,
    total_revenue
FROM ranked_products
WHERE revenue_rank = 2
ORDER BY product_category_name;

-- ======================================================
-- PART E - Q23
-- Recursive CTE Demonstration (Simulated Category Hierarchy)
-- ======================================================

WITH RECURSIVE category_tree AS (
    -- Base level
    SELECT 
        product_category_name AS category,
        NULL AS parent_category,
        1 AS level
    FROM products
    WHERE product_category_name IS NOT NULL
    GROUP BY product_category_name

    UNION ALL

    -- Recursive part (demonstration only)
    SELECT 
        category,
        parent_category,
        level + 1
    FROM category_tree
    WHERE level < 1
)

SELECT *
FROM category_tree;

-- ======================================================
-- PART E - Q24
-- Customers with 3+ Consecutive Purchase Months
-- ======================================================

WITH customer_months AS (
    SELECT DISTINCT
        c.customer_unique_id,
        YEAR(o.order_purchase_timestamp) * 12 
            + MONTH(o.order_purchase_timestamp) AS month_index
    FROM customers c
    JOIN orders o 
        ON c.customer_id = o.customer_id
),

ranked_months AS (
    SELECT 
        customer_unique_id,
        month_index,
        ROW_NUMBER() OVER (
            PARTITION BY customer_unique_id 
            ORDER BY month_index
        ) AS rn
    FROM customer_months
),

streak_groups AS (
    SELECT
        customer_unique_id,
        month_index,
        (month_index - rn) AS streak_group
    FROM ranked_months
)

SELECT
    customer_unique_id,
    COUNT(*) AS consecutive_months
FROM streak_groups
GROUP BY 
    customer_unique_id,
    streak_group
HAVING COUNT(*) >= 3
ORDER BY consecutive_months DESC;