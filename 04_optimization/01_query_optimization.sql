-- ======================================================
-- PART G - Q30
-- Query optimization through indexing
-- ======================================================

EXPLAIN ANALYZE
SELECT
    c.customer_id,
    COUNT(DISTINCT o.order_id),
    SUM(op.payment_value)
FROM customers c
LEFT JOIN orders o
    ON c.customer_id = o.customer_id
LEFT JOIN order_payments op
    ON o.order_id = op.order_id
GROUP BY c.customer_id;

CREATE INDEX idx_orders_customer ON orders(customer_id);
CREATE INDEX idx_payments_order ON order_payments(order_id);


EXPLAIN ANALYZE
SELECT
    oi1.product_id,
    oi2.product_id,
    COUNT(*)
FROM order_items oi1
JOIN order_items oi2
    ON oi1.order_id = oi2.order_id
    AND oi1.product_id < oi2.product_id
GROUP BY
    oi1.product_id,
    oi2.product_id
HAVING COUNT(*) > 5;

CREATE INDEX idx_orderitems_order_product
ON order_items(order_id, product_id);


EXPLAIN ANALYZE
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

CREATE INDEX idx_orderitems_seller_order
ON order_items(seller_id, order_id);